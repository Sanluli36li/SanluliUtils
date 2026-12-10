local ADDON_NAME, SanluliUtils = ...

local Module = SanluliUtils:NewModule("social.chat.hyperlinkEnhance")
local L = SanluliUtils.Locale

local CONFIG_ENABLE = "enable"
local CONFIG_DISPLAY_ICON = "displayIcon"
local CONFIG_DISPLAY_ITEM_LEVEL = "displayItemLevel"
local CONFIG_DISPLAY_ITEM_TYPE = "displayItemType"
local CONFIG_DISPLAY_SOCKETS = "displaySockets"
local CONFIG_APPLY_TO_GUILD_NEWS = "applyToGuildNews"

-- "物品等级 %d" => "物品等级 %d+", 提前算好: 既避免每条消息每个链接重复拼一遍,
-- 也避免 gsub 的第二个返回值 (替换次数) 被当成 strfind 的 init 参数传进去
local ITEM_LEVEL_PATTERN = ITEM_LEVEL:gsub("%%d", "%%d+")

local TOOLTIP_CACHE_LIMIT = 300
local tooltipCache = {}
local tooltipCacheCount = 0

-- 同一个物品链接解析出的 tooltip 数据是稳定的, 按 itemString 缓存:
-- C_TooltipInfo.GetHyperlink 会把整个 tooltip 构造一遍, 每条聊天消息每个链接都调一次开销很大
local function GetItemTooltipData(itemLink, metaData)
    local data = tooltipCache[metaData]
    if data then
        return data
    end

    local tooltipInfo = C_TooltipInfo.GetHyperlink(itemLink)
    if not tooltipInfo or tooltipInfo.type ~= Enum.TooltipDataType.Item or not tooltipInfo.lines then
        -- 没拿到有效数据时不缓存, 之后还能再试
        return
    end

    data = { canUse = true }
    for _, line in ipairs(tooltipInfo.lines) do
        if line.type == Enum.TooltipDataLineType.ItemBinding then
            data.bonding = line.bonding
        elseif line.type == Enum.TooltipDataLineType.GemSocket then
            -- 插槽信息: 这里只记录图标, 显示与否交给 displaySockets 决定, 避免缓存被设置影响
            data.socketIcons = data.socketIcons or {}
            if line.gemIcon then
                data.socketIcons[#data.socketIcons + 1] = line.gemIcon
            elseif line.socketType then
                data.socketIcons[#data.socketIcons + 1] = string.format("Interface\\ItemSocketingFrame\\UI-EmptySocket-%s", line.socketType)
            end
        elseif line.type == Enum.TooltipDataLineType.UsageRequirement
            and line.requirementType == Enum.TooltipDataUsageRequirementType.RaceClass
            and line.usable == false then
            -- 职业/种族限制不可用
            data.canUse = false
        elseif line.leftText and strfind(line.leftText, ITEM_LEVEL_PATTERN) then
            local i, j = strfind(line.leftText, "%d+")
            if i then
                data.itemLevel = tonumber(strsub(line.leftText, i, j)) or data.itemLevel
            end
        end
    end

    if tooltipCacheCount >= TOOLTIP_CACHE_LIMIT then
        -- 简单的整表清空, 够用且不用维护 LRU
        tooltipCache = {}
        tooltipCacheCount = 0
    end
    tooltipCache[metaData] = data
    tooltipCacheCount = tooltipCacheCount + 1

    return data
end

local function HandleItemLink(itemLink)
    local color, metaData, itemName = itemLink:match("\124c([\\a-zA-Z0-9:]+)\124Hitem:([^\124]+)\124h(%b[])\124h\124r")
    local sourceItemName = strsub(itemName, 2, -2)
    local sourceItemNameWithoutIcon = sourceItemName:gsub("\124.*", "")
    local name, _, itemQuality, itemLevel, itemMinLevel, itemType, itemSubType, _, itemEquipLoc, itemTexture, _, classID, subclassID, bindType, expacID, setID, isCraftingReagent = C_Item.GetItemInfo(itemLink)
    local displayItemName = sourceItemNameWithoutIcon

    if not name then return end

    local bonding
    local canUse = true
    local sockets = ""

    local tooltipData = GetItemTooltipData(itemLink, metaData)
    if tooltipData then
        bonding = tooltipData.bonding
        canUse = tooltipData.canUse
        if tooltipData.itemLevel then
            itemLevel = tooltipData.itemLevel
        end
        if Module:GetConfig(CONFIG_DISPLAY_SOCKETS) and tooltipData.socketIcons then
            for _, icon in ipairs(tooltipData.socketIcons) do
                sockets = sockets.."|T"..icon..":12:12:0:0|t"
            end
        end
    end

    if sockets ~= "" then
        sockets = sockets.." "
    end

    -- 物品分类
    if Module:GetConfig(CONFIG_DISPLAY_ITEM_TYPE) then
        local displayType
        if classID == Enum.ItemClass.Armor then
            -- 护甲
            if subclassID == Enum.ItemArmorSubclass.Generic or itemEquipLoc == "INVTYPE_CLOAK" then
                -- 护甲->杂项/背部(所有披风都是布甲类型, 需要特判): 装备栏位
                displayType = _G[itemEquipLoc]
            elseif subclassID == Enum.ItemArmorSubclass.Shield then
                -- 护甲->盾牌: 盾牌
                displayType = itemSubType
            else
                -- 其他: 护甲类型和装备栏位
                displayType = itemSubType.."||".._G[itemEquipLoc]
            end
        elseif classID == Enum.ItemClass.Tradegoods and subclassID == 11 then
            -- 制造材料
            displayType = PROFESSIONS_MODIFIED_CRAFTING_REAGENT_BASIC
        elseif (
            (classID == Enum.ItemClass.Consumable and subclassID == Enum.ItemConsumableSubclass.Other) or                                           -- 消耗品->其他
            (classID == Enum.ItemClass.Gem and subclassID ~= Enum.ItemGemSubclass.Artifactrelic) or                                                 -- 宝石 (不包括军团神器圣物)
            classID == Enum.ItemClass.ItemEnhancement or                                                                                            -- 物品强化
            (classID == Enum.ItemClass.Miscellaneous and subclassID == Enum.ItemMiscellaneousSubclass.Junk and itemQuality > Enum.ItemQuality.Poor) -- 非破烂品质垃圾
        ) then
            displayType = itemType
        else
            displayType = itemSubType or itemType
        end

        if displayType and (
            classID == Enum.ItemClass.Weapon or
            classID == Enum.ItemClass.Armor or
            classID == Enum.ItemClass.Profession or
            (classID == Enum.ItemClass.Miscellaneous and Enum.ItemMiscellaneousSubclass.Junk and itemQuality >= Enum.ItemQuality.Epic)  -- 杂项->垃圾 (史诗品质以上) (套装兑换物)
        ) then
            if bonding == 7 then
                -- 装备后绑定
                displayType = "|cffffffffBoE|r||"..displayType
            elseif bonding == 10 then
                -- 装备前战团绑定
                -- displayType = "|cff00ccffWuE|r||"..displayType
            end
        end

        if displayType then
            displayItemName = "("..displayType..")"..displayItemName
        end
    end

    -- 重新格式化钥石物品
    --[[
        注:
        钥石有两种格式 分别为"|Hitem:XXXX|h[史诗钥石]|h"的物品形式以及"|Hkeystone:XXXX|h[钥石：XXXX(10)]"的钥石形式
        但将背包中的钥石链接至聊天框会自动转化为钥石格式而非物品格式
        物品格式的钥石链接仅在获得钥石时或与林多尔米对话更换或降低钥石时使用
        此处代码将统一两种链接的显示效果 (钥石格式的链接显然要直观不少)
    ]]
    if classID == Enum.ItemClass.Reagent and subclassID == Enum.ItemReagentSubclass.Keystone then
        local data = strsplittable(":", metaData)
        if tonumber(data[16]) and tonumber(data[18]) then
            local mapName = C_ChallengeMode.GetMapUIInfo(tonumber(data[16]))
            if mapName then
                displayItemName = CHALLENGE_MODE_KEYSTONE_HYPERLINK:format(mapName, tonumber(data[18]))
            end
        end
    end

    -- 物品染色
    if C_Item.IsCosmeticItem(itemLink) then
        -- 装饰品
        color = "ffff80ff"
    elseif
        bonding == Enum.TooltipDataItemBinding.Account or                   -- 战团绑定
        bonding == Enum.TooltipDataItemBinding.BnetAccount or               -- 战网通行证绑定 (疑似弃用)
        bonding == Enum.TooltipDataItemBinding.BindToBnetAccount or         -- 绑定至战团 (为什么会有这么多种?)
        bonding == Enum.TooltipDataItemBinding.AccountUntilEquipped or      -- 装备前战团绑定
        bonding == Enum.TooltipDataItemBinding.BindToAccountUntilEquipped   -- 装备前战团绑定 (为什么会有这么多种?)
    then
        -- 战团绑定/装备前战团绑定的物品
        color = "ff00ccff"
    elseif not canUse then
        -- 不能使用的物品 (例如其他职业的套装)
        color = "ffff2020"
    end

    -- 物品等级 (仅武器、护甲、专业装备展示物品等级; 并排除装饰品)
    if Module:GetConfig(CONFIG_DISPLAY_ITEM_LEVEL) and (
        classID == Enum.ItemClass.Weapon or                                                                                                         -- 武器
        classID == Enum.ItemClass.Armor or                                                                                                          -- 护甲
        classID == Enum.ItemClass.Profession or                                                                                                     -- 专业装备
        (classID == Enum.ItemClass.Gem and subclassID == Enum.ItemGemSubclass.Artifactrelic) or                                                     -- 神器圣物
        (classID == Enum.ItemClass.Miscellaneous and subclassID == Enum.ItemMiscellaneousSubclass.Junk and itemQuality >= Enum.ItemQuality.Epic)    -- 杂项->垃圾 (史诗品质以上) (套装兑换物)
    ) and not C_Item.IsCosmeticItem(itemLink) then
        displayItemName = itemLevel..":"..displayItemName
    end

    local newItemLink = "|c"..color.."|H".."item:"..metaData.."|h".."["..sourceItemName:gsub(sourceItemNameWithoutIcon:gsub("[%(%)%.%%%+%-%*%?%[%^%$%]]", "%%%1"), displayItemName).."]".."|h".."|r"

    -- 物品图标
    if Module:GetConfig(CONFIG_DISPLAY_ICON) and itemTexture then
        newItemLink = "|T"..itemTexture..":12:12:1:0|t"..newItemLink
    end

    -- 插槽图标
    if Module:GetConfig(CONFIG_DISPLAY_SOCKETS) then
        newItemLink = newItemLink..sockets
    end

    return newItemLink
end

local function chatFilter(chatFrame, event, message, ...)
    if not Module:GetConfig(CONFIG_ENABLE) then return end
    local newMessage = message
    :gsub("\124c[\\a-zA-Z0-9:]+\124Hitem:[^\124]+\124h%b[]\124h\124r", HandleItemLink)
    :gsub("(\124c[\\a-zA-Z0-9:]+\124Hkeystone:([0-9]+):[^\124]+\124h(%b[])\124h\124r)", function(link, itemIDStr, keystoneName)
        -- 史诗钥石
        if Module:GetConfig(CONFIG_DISPLAY_ICON) then
            local itemID = tonumber(itemIDStr)
            local name, _, itemQuality, itemLevel, itemMinLevel, itemType, itemSubType, _, itemEquipLoc, itemTexture = C_Item.GetItemInfo(itemID)

            if itemTexture then
                return "|T"..itemTexture..":12:12:1:0|t"..link
            end
        end
    end):gsub("(\124c[\\a-zA-Z0-9:]+\124Hcurrency:([0-9]+):[^\124]+\124h(%b[])\124h\124r)", function(link, currencyIDLink, currencyName)
        -- 货币
        if Module:GetConfig(CONFIG_DISPLAY_ICON) then
            local info = C_CurrencyInfo.GetCurrencyInfoFromLink(link)

            if info and info.iconFileID then
                return "|T"..info.iconFileID..":12:12:1:0|t"..link
            end
        end
    end):gsub("(\124c[\\a-zA-Z0-9:]+\124Hspell:[^\124]+\124h(%b[])\124h\124r)", function(link, spellName)
        -- 法术
        if Module:GetConfig(CONFIG_DISPLAY_ICON) then
            local info = C_Spell.GetSpellInfo(link)

            if info and info.iconID then
                return "|T"..info.iconID..":12:12:1:0|t"..link
            end
        end
    end):gsub("(\124c[\\a-zA-Z0-9:]+\124Hmount:([0-9]+):[^\124]+\124h(%b[])\124h\124r)", function(link, spellIDStr, spellName)
        -- 坐骑
        if Module:GetConfig(CONFIG_DISPLAY_ICON) then
            local spellID = tonumber(spellIDStr)
            local spellInfo = C_Spell.GetSpellInfo(spellID)

            if spellInfo and spellInfo.iconID then
                return "|T"..spellInfo.iconID..":12:12:1:0|t"..link
            end
        end
    end)

    return false, newMessage, ...
end
ChatFrame_AddMessageEventFilter("CHAT_MSG_SAY", chatFilter)                     -- 说
ChatFrame_AddMessageEventFilter("CHAT_MSG_EMOTE", chatFilter)                   -- 表情
ChatFrame_AddMessageEventFilter("CHAT_MSG_YELL", chatFilter)                    -- 大喊
ChatFrame_AddMessageEventFilter("CHAT_MSG_GUILD", chatFilter)                   -- 公会聊天
-- ChatFrame_AddMessageEventFilter("CHAT_MSG_OFFICER", chatFilter)              -- 官员聊天 (官员聊天的内容为受保护的字符串 插件无法读取到其内容, 故无法替换)
ChatFrame_AddMessageEventFilter("CHAT_MSG_WHISPER", chatFilter)                 -- 悄悄话
ChatFrame_AddMessageEventFilter("CHAT_MSG_WHISPER_INFORM", chatFilter)          -- 悄悄话
ChatFrame_AddMessageEventFilter("CHAT_MSG_BN_WHISPER", chatFilter)              -- 战网昵称密语
ChatFrame_AddMessageEventFilter("CHAT_MSG_BN_WHISPER_INFORM", chatFilter)       -- 战网昵称密语
ChatFrame_AddMessageEventFilter("CHAT_MSG_PARTY", chatFilter)                   -- 小队
ChatFrame_AddMessageEventFilter("CHAT_MSG_PARTY_LEADER", chatFilter)            -- 小队队长
ChatFrame_AddMessageEventFilter("CHAT_MSG_RAID", chatFilter)                    -- 团队
ChatFrame_AddMessageEventFilter("CHAT_MSG_RAID_LEADER", chatFilter)             -- 团队领袖
ChatFrame_AddMessageEventFilter("CHAT_MSG_INSTANCE_CHAT", chatFilter)           -- 副本
ChatFrame_AddMessageEventFilter("CHAT_MSG_INSTANCE_CHAT_LEADER", chatFilter)    -- 副本向导
ChatFrame_AddMessageEventFilter("CHAT_MSG_CHANNEL", chatFilter)                 -- 频道
ChatFrame_AddMessageEventFilter("CHAT_MSG_LOOT", chatFilter)                    -- 物品拾取
ChatFrame_AddMessageEventFilter("CHAT_MSG_CURRENCY", chatFilter)                -- 货币
ChatFrame_AddMessageEventFilter("CHAT_MSG_GUILD_ITEM_LOOTED", chatFilter)       -- 公会物品拾取

hooksecurefunc("GuildNewsButton_SetText", function(button, text_color, text, text1, text2, ...)
    if not Module:GetConfig(CONFIG_APPLY_TO_GUILD_NEWS) then return end

    if text2 and type(text2) == "string" then
        text2 = text2:gsub("\124c[\\a-zA-Z0-9:]+\124Hitem:[^\124]+\124h%b[]\124h\124r", HandleItemLink)
        button.text:SetFormattedText(text, text1, text2, ...)
    end
end)
