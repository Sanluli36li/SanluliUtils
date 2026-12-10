local ADDON_NAME, SanluliUtils = ...

local Module = SanluliUtils:NewModule("blizzardui.forceShowPowerBarAltStatus")
local L = SanluliUtils.Locale

-- 对应设置项 client/blizzardui 里的 "blizzardui.forceShowPowerBarAltStatus"
local CONFIG_ENABLE = "forceShowPowerBarAltStatus"

hooksecurefunc(PlayerPowerBarAltStatusFrame, "Hide", function(self)
    if Module:GetConfig(CONFIG_ENABLE) then
        self:Show()
    end
end)