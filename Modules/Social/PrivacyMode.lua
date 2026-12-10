local ADDON_NAME, SanluliUtils = ...

local Module = SanluliUtils:NewModule("social.privacyMode")
local L = SanluliUtils.Locale

local CONFIG_HIDE_BATTLE_NET_TAG_SUFFIX = "hideBattleNetTagSuffix.enable"
local CONFIG_HIDE_BATTLE_NET_TAG_SUFFIX_METHOD = "hideBattleNetTagSuffix.method"
local CONFIG_HIDE_BATTLE_NET_FRIENDS_REAL_NAME = "hideBattleNetFriendsRealName.enable"
local CONFIG_HIDE_BATTLE_NET_FRIENDS_REAL_NAME_ORIGINAL = "hideBattleNetFriendsRealName.original"

-- 客户端自带的姓名遮罩开关
-- Interface\AddOns\Blizzard_SharedXML\AccountUtil.lua 中 BNet_GetAccountNameForDisplay / BNet_GetBNetAccountName
-- 会按好友等级读取这两个 CVar 决定是否遮罩, 好友列表 / 右键菜单 / 快速加入等显示位置都会自动生效
local NAME_MASKING_CVARS = {
    "realIDNameMasking",    -- 实名好友 (RealID) 的姓名
    "battleTagNameMasking", -- 战网昵称
}

local function ReadCVar(cvar)
    local ok, value = pcall(GetCVar, cvar)
    if ok then
        return value
    end
end

local function WriteCVar(cvar, value)
    pcall(SetCVar, cvar, value)
end

function Module:SetBattleTagHideStatus(value)
    if value == 0 then
        local _, battleTag = BNGetInfo();
        if battleTag then
            local symbol = string.find(battleTag, "#")
            if symbol  then
                local suffix = string.sub(battleTag, symbol);
                battleTag = string.sub(battleTag, 1, symbol - 1).."|cff416380"..suffix.."|r";
            end
            FriendsFrameBattlenetFrame.Tag:SetText(battleTag)
        end
    elseif value == 1 then
        local _, battleTag = BNGetInfo();
        if battleTag then
            local symbol = string.find(battleTag, "#")
            if symbol then
                battleTag = string.sub(battleTag, 1, symbol - 1)
            end
            FriendsFrameBattlenetFrame.Tag:SetText(battleTag)
        end
    elseif value == 2 then
        local _, battleTag = BNGetInfo();
        if battleTag then
            local symbol = string.find(battleTag, "#")
            if symbol then
                battleTag = string.sub(battleTag, 1, symbol - 1).."|cff416380#0000|r"
            end
            FriendsFrameBattlenetFrame.Tag:SetText(battleTag)
        end
    end
end

-- 客户端是否支持姓名遮罩 (旧版本没有这些 CVar)
function Module:IsNameMaskingSupported()
    if self.supportsNameMasking == nil then
        self.supportsNameMasking = false
        for _, cvar in ipairs(NAME_MASKING_CVARS) do
            if ReadCVar(cvar) then
                self.supportsNameMasking = true
                break
            end
        end
    end
    return self.supportsNameMasking
end

-- 记录插件改动前的原始值, 关闭功能时还原, 避免覆盖用户自己在游戏设置里做的选择
function Module:SaveOriginalNameMaskingCVars()
    if self:GetConfig(CONFIG_HIDE_BATTLE_NET_FRIENDS_REAL_NAME_ORIGINAL) then
        return
    end

    local original = {}
    for _, cvar in ipairs(NAME_MASKING_CVARS) do
        local value = ReadCVar(cvar)
        if value then
            original[cvar] = value
        end
    end
    if next(original) then
        self:SetConfig(CONFIG_HIDE_BATTLE_NET_FRIENDS_REAL_NAME_ORIGINAL, original)
    end
end

function Module:SetNameMasking(enabled)
    if not self:IsNameMaskingSupported() then
        return false
    end

    if enabled then
        self:SaveOriginalNameMaskingCVars()
        local applied = false
        for _, cvar in ipairs(NAME_MASKING_CVARS) do
            if ReadCVar(cvar) then
                WriteCVar(cvar, "1")
                -- 有些 CVar 对插件只读, 写不进去就当不支持, 避免出现假开关
                if ReadCVar(cvar) == "1" then
                    applied = true
                end
            end
        end
        return applied
    end

    local original = self:GetConfig(CONFIG_HIDE_BATTLE_NET_FRIENDS_REAL_NAME_ORIGINAL)
    if not original then
        -- 插件没改过, 不要去动用户自己在游戏设置里的选择
        return false
    end

    for cvar, value in pairs(original) do
        if ReadCVar(cvar) then
            WriteCVar(cvar, value)
        end
    end
    self:SetConfig(CONFIG_HIDE_BATTLE_NET_FRIENDS_REAL_NAME_ORIGINAL, false)

    return true
end

function Module:ApplyNameMasking(enabled)
    if enabled == nil then
        enabled = self:GetConfig(CONFIG_HIDE_BATTLE_NET_FRIENDS_REAL_NAME)
    end

    if enabled then
        if not self:SetNameMasking(true) then
            -- 客户端不支持, 关掉开关避免出现设置了却没有效果的假开关
            self:SetConfig(CONFIG_HIDE_BATTLE_NET_FRIENDS_REAL_NAME, false)
            SanluliUtils:Print(L["social.privacyMode.hideBattleNetFriendsRealName.unsupported"])
            return
        end
    else
        self:SetNameMasking(false)
    end

    -- 遮罩只影响之后的显示, 好友列表已打开时刷新一下
    if FriendsFrame and FriendsFrame:IsShown() and type(_G["FriendsFrame_Update"]) == "function" then
        FriendsFrame_Update()
    end
end

function Module:AfterLogin()
    self:ApplyNameMasking()
end

-- 隐藏战网昵称后缀
hooksecurefunc("FriendsFrame_CheckBattlenetStatus", function(self)
    if Module:GetConfig(CONFIG_HIDE_BATTLE_NET_TAG_SUFFIX) then
        Module:SetBattleTagHideStatus(Module:GetConfig(CONFIG_HIDE_BATTLE_NET_TAG_SUFFIX_METHOD))
    end
end)
