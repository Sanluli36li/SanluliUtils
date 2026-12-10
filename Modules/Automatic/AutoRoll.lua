local ADDON_NAME, SanluliUtils = ...

local Module = SanluliUtils:NewModule("automatic.autoRoll")
local L = SanluliUtils.Locale

local STRING_LOOT_ROLL_INELIGIBLE_REASON_AFFIX = "LOOT_ROLL_INELIGIBLE_REASON"

local CONFIG_ENABLE = "enable"
local CONFIG_METHOD = "method"

local LOCALE_MESSAGE_TRANSMOG = "automatic.autoRoll.message.transmog"
local LOCALE_MESSAGE_GREED = "automatic.autoRoll.message.greed"
local LOCALE_MESSAGE_PASS = "automatic.autoRoll.message.pass"

local ROLL_FRAME_SCAN_COUNT = 8        -- 骰子框体命名范围 GroupLootFrame1..N (暴雪当前使用 4 个)
local ANSWERED_ROLL_CACHE_LIMIT = 500  -- 已投掷 rollID 记录的容量上限

-- 已由本插件自动投掷的 rollID
-- 部分副本尾王击杀后会有过场动画, 期间投掷的骰子框体可能在动画结束后才被显示出来。
-- 暴雪的框体只会因为收到 CANCEL_LOOT_ROLL 而关闭 (OnUpdate 只刷新计时器, 不会隐藏),
-- 这类"迟到"的框体永远等不到该事件, 会一直留在屏幕上且无法点击, 需要主动走暴雪的移除流程关掉。
-- 注意: 不要直接增删 GroupLootContainer.waitingRolls, 那是滚动队列, RemoveFrame 会
-- 从中取出下一条重新 AddRoll, 外部改动会让队列轮转对不上号。
local answeredRolls = {}
local answeredCount = 0

-- 走暴雪自身的移除流程关闭框体(而非直接 Hide), 保证 GroupLootContainer 的队列与布局同步
local function CloseRollFrame(frame)
    if type(GroupLootFrame_Remove) == "function" then
        GroupLootFrame_Remove(frame)
    elseif frame then
        frame:Hide()
    end
end

local function CloseAnsweredRollFrames(rollID)
    for i = 1, ROLL_FRAME_SCAN_COUNT do
        local frame = _G["GroupLootFrame"..i]
        if frame then
            local frameRollID = frame.rollID
            if frameRollID and (rollID == nil or frameRollID == rollID) and answeredRolls[frameRollID] then
                CloseRollFrame(frame)
            end
        end
    end
end

local function AutoRoll(rollID, rollType)
    if answeredCount >= ANSWERED_ROLL_CACHE_LIMIT then
        wipe(answeredRolls)
        answeredCount = 0
    end
    if not answeredRolls[rollID] then
        answeredRolls[rollID] = true
        answeredCount = answeredCount + 1
    end

    RollOnLoot(rollID, rollType)

    CloseAnsweredRollFrames(rollID)
end

-- 兜底: 框体在骰子结束之后才被显示时, 显示后立即关闭
if type(GroupLootFrame_OnShow) == "function" then
    hooksecurefunc("GroupLootFrame_OnShow", function(frame)
        local rollID = frame and frame.rollID
        if rollID and answeredRolls[rollID] then
            CloseRollFrame(frame)
        end
    end)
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
                    AutoRoll(rollID, 4)     -- 幻化
                    SanluliUtils:Print(L[LOCALE_MESSAGE_TRANSMOG]:format(itemLink)..reasonText)
                elseif canGreed then
                    AutoRoll(rollID, 2)     -- 贪婪
                    SanluliUtils:Print(L[LOCALE_MESSAGE_GREED]:format(itemLink)..reasonText)
                else
                    -- 既不能幻化也不能贪婪, 只剩放弃, 主动放弃以省去等待
                    AutoRoll(rollID, 0)     -- 放弃
                    SanluliUtils:Print(L[LOCALE_MESSAGE_PASS]:format(itemLink)..reasonText)
                end
            else
                AutoRoll(rollID, 0)         -- 放弃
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
