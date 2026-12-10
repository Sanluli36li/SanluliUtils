local ADDON_NAME, SanluliUtils = ...

local Module = SanluliUtils:NewModule("automatic.autoRoll")
local L = SanluliUtils.Locale

local STRING_LOOT_ROLL_INELIGIBLE_REASON_AFFIX = "LOOT_ROLL_INELIGIBLE_REASON"

local CONFIG_ENABLE = "enable"
local CONFIG_METHOD = "method"

local LOCALE_MESSAGE_TRANSMOG = "automatic.autoRoll.message.transmog"
local LOCALE_MESSAGE_GREED = "automatic.autoRoll.message.greed"
local LOCALE_MESSAGE_PASS = "automatic.autoRoll.message.pass"

local function removeWaitingRolls(rollID)
    -- waitingRolls 为暴雪内部字段, 缺失时直接跳过, 避免报错
    local container = GroupLootContainer
    local waitingRolls = container and container.waitingRolls
    if type(waitingRolls) ~= "table" then return end

    for i = #waitingRolls, 1, -1 do
        local entry = waitingRolls[i]
        if entry == rollID or (type(entry) == "table" and entry.rollID == rollID) then
            table.remove(waitingRolls, i)
        end
    end
end

local function HandleLootRoll(rollID)
    if Module:GetConfig(CONFIG_ENABLE) then
        local texture, name, count, quality, bindOnPickUp, canNeed, canGreed, canDisenchant, reasonNeed, reasonGreed, reasonDisenchant, deSkillRequired, canTransmog = GetLootRollItemInfo(rollID)
        local itemLink = GetLootRollItemLink(rollID)

        -- 骰子已失效时中止, 避免对无效 rollID 调用 RollOnLoot
        if not itemLink then return end

        if not canNeed then
            local reasonText = ""
            if _G[STRING_LOOT_ROLL_INELIGIBLE_REASON_AFFIX..reasonNeed] then
                reasonText = "(".._G[STRING_LOOT_ROLL_INELIGIBLE_REASON_AFFIX..reasonNeed]..")"
            end

            if Module:GetConfig(CONFIG_METHOD) == 1 then
                if canTransmog then
                    removeWaitingRolls(rollID)
                    RollOnLoot(rollID, 4)   -- 幻化
                    SanluliUtils:Print(L[LOCALE_MESSAGE_TRANSMOG]:format(itemLink)..reasonText)
                elseif canGreed then
                    removeWaitingRolls(rollID)
                    RollOnLoot(rollID, 2)   -- 贪婪
                    SanluliUtils:Print(L[LOCALE_MESSAGE_GREED]:format(itemLink)..reasonText)
                else
                    -- 既不能幻化也不能贪婪, 只剩放弃, 主动放弃以省去等待
                    removeWaitingRolls(rollID)
                    RollOnLoot(rollID, 0)   -- 放弃
                    SanluliUtils:Print(L[LOCALE_MESSAGE_PASS]:format(itemLink)..reasonText)
                end
            else
                removeWaitingRolls(rollID)
                RollOnLoot(rollID, 0)       -- 放弃
                SanluliUtils:Print(L[LOCALE_MESSAGE_PASS]:format(itemLink)..reasonText)
            end
        end
    end
end

function Module:START_LOOT_ROLL(rollID, rollTime, lootHandle)
    if Module:GetConfig(CONFIG_ENABLE) then
        HandleLootRoll(rollID)
    end
end
Module:RegisterEvent("START_LOOT_ROLL")