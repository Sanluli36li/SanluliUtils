local ADDON_NAME, SanluliUtils = ...

local Module = SanluliUtils:NewModule("automatic.autoCancelLFGApplication")
local L = SanluliUtils.Locale

local CONFIG_ENABLE = "enable"

local SCAN_INTERVAL = 1     -- 同一秒内只扫描一次, 避免集合石与暴雪点击钩子重复执行

local lastScanTime = 0

local function LFGCancelInvaildApplications()
    local apps = C_LFGList.GetApplications()
    if type(apps) ~= "table" then return end

    for i = 1, #apps do
        local resultID = apps[i]

        -- 队伍可能已下架或申请结果过期, 这些查询都会返回 nil
        local resultData = C_LFGList.GetSearchResultInfo(resultID)
        local activityIDs = resultData and resultData.activityIDs

        if activityIDs and activityIDs[1] then
            local activityInfo = C_LFGList.GetActivityInfoTable(activityIDs[1])
            local _, appStatus = C_LFGList.GetApplicationInfo(resultID)

            if activityInfo and activityInfo.isMythicPlusActivity and appStatus == "applied" then
                local memberCount = C_LFGList.GetSearchResultMemberCounts(resultID)

                if memberCount then
                    local _, tank, healer, dps = GetLFGRoles()

                    if not (
                        (tank and memberCount.TANK_REMAINING ~= 0) or
                        (healer and memberCount.HEALER_REMAINING ~= 0) or
                        (dps and memberCount.DAMAGER_REMAINING ~= 0)
                    ) then
                        SanluliUtils:Print(string.format(L["automatic.autoCancelLFGApplication.message"], activityInfo.fullName))
                        C_LFGList.CancelApplication(resultID)
                    end
                end
            end
        end
    end
end

local function ScanApplications()
    if not Module:GetConfig(CONFIG_ENABLE) then return end

    local now = GetTime()
    if now - lastScanTime < SCAN_INTERVAL then return end
    lastScanTime = now

    LFGCancelInvaildApplications()
end

-- 集合石插件: 点击队伍条目
local function HookMeetingStone()
    if not C_AddOns.IsAddOnLoaded("MeetingStone") then return end

    -- 插件内部结构可能调整, 取不到时直接放弃, 不影响暴雪原生点击钩子
    local ok, activityList = pcall(function()
        local panel = LibStub("AceAddon-3.0"):GetAddon("MeetingStone"):GetModule("BrowsePanel")
        return panel and panel.ActivityList
    end)

    if not ok or type(activityList) ~= "table" then return end
    if type(activityList.SetCallback) ~= "function" then return end

    pcall(activityList.SetCallback, activityList, "OnItemClick", ScanApplications)
end

function Module:AfterLogin()
    HookMeetingStone()
end

-- 暴雪原生集合石列表的点击回调
if type(LFGListSearchEntry_OnClick) == "function" then
    hooksecurefunc("LFGListSearchEntry_OnClick", ScanApplications)
end
