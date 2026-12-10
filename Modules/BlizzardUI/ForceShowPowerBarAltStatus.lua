local ADDON_NAME, SanluliUtils = ...

local Module = SanluliUtils:NewModule("blizzardui.forceShowPowerBarAltStatus")
local L = SanluliUtils.Locale

-- 设置项的完整键是 blizzardui.forceShowPowerBarAltStatus.enable
local CONFIG_ENABLE = "enable"

hooksecurefunc(PlayerPowerBarAltStatusFrame, "Hide", function(self)
    if Module:GetConfig(CONFIG_ENABLE) then
        self:Show()
    end
end)