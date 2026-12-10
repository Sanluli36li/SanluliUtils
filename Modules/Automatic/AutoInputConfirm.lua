local ADDON_NAME, SanluliUtils = ...

local Module = SanluliUtils:NewModule("automatic.autoInputConfirm")
local L = SanluliUtils.Locale

local CONFIG_ENABLE = "enable"

-- 需要自动填写确认文案的弹窗
-- 注意: 这些弹窗及其内置字符串会随版本增删, 取不到时直接跳过, 不能假设一定存在
local CONFIRM_STRINGS = {
    ["CONFIRM_AZERITE_EMPOWERED_RESPEC_EXPENSIVE"] = _G["CONFIRM_AZERITE_EMPOWERED_RESPEC_STRING"],   -- BfA 特质装高价重铸
    ["DELETE_GOOD_ITEM"] = _G["DELETE_ITEM_CONFIRM_STRING"],                                        -- 删除物品
    ["DELETE_GOOD_QUEST_ITEM"] = _G["DELETE_ITEM_CONFIRM_STRING"],                                  -- 删除任务物品
    ["CONFIRM_DESTROY_COMMUNITY"] = _G["COMMUNITIES_DELETE_CONFIRM_STRING"],                        -- 删除社区
    ["UNLEARN_SKILL"] = _G["UNLEARN_SKILL_CONFIRMATION"],                                           -- 忘却专业
    ["CONFIRM_RAF_REMOVE_RECRUIT"] = _G["REMOVE_RECRUIT_CONFIRM_STRING"],                           -- 移除战友招募
}

local function FillConfirmText(self, confirmString)
    if not Module:GetConfig(CONFIG_ENABLE) then return end
    if type(self.GetEditBox) ~= "function" then return end

    local editBox = self:GetEditBox()
    if editBox then
        editBox:SetText(confirmString)
    end
end

local function HookConfirmDialog(dialogName, confirmString)
    local dialog = StaticPopupDialogs and StaticPopupDialogs[dialogName]

    -- 弹窗已随版本移除 / 确认文案取不到时静默跳过, 不能在加载阶段报错
    if not dialog or type(confirmString) ~= "string" then return end

    if type(dialog.OnShow) == "function" then
        hooksecurefunc(dialog, "OnShow", function(self)
            FillConfirmText(self, confirmString)
        end)
    else
        -- 该弹窗没有内置 OnShow, 直接补一个
        dialog.OnShow = function(self)
            FillConfirmText(self, confirmString)
        end
    end
end

for dialogName, confirmString in pairs(CONFIRM_STRINGS) do
    HookConfirmDialog(dialogName, confirmString)
end
