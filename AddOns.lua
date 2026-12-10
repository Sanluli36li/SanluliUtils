local ADDON_NAME, SanluliUtils = ...
local Module = SanluliUtils:NewModule("addons")
local L = SanluliUtils.Locale

-- Simc 的小地图按钮是它自带的 LibDBIcon-1.0 在管理, 这里只借用同一个库
local function GetLibDBIcon()
    if not LibStub then return end
    return LibStub("LibDBIcon-1.0", true)
end

-- 返回是否真的生效: LibDBIcon 或 Simc 的按钮不在时返回 false, 由调用方决定是否提示
function Module.SetSimulationCraftMinimap(value)
    local lib = GetLibDBIcon()
    if not lib then
        return false
    end

    if lib.IsRegistered and not lib:IsRegistered("SimulationCraft") then
        return false
    end

    if value then
        lib:Show("SimulationCraft")
    else
        lib:Hide("SimulationCraft")
    end

    return true
end

function Module:PLAYER_ENTERING_WORLD()
    if Module:GetConfig("simulationcraft.forceHideMinimap") then
        if not Module.SetSimulationCraftMinimap(false) then
            SanluliUtils:Print(L["addons.simulationcraft.missingLib"])
        end
    end
    self:UnregisterEvent("PLAYER_ENTERING_WORLD")
end

Module:RegisterEvent("PLAYER_ENTERING_WORLD")
