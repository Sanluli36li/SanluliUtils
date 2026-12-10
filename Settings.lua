local ADDON_NAME, SanluliUtils = ...

local Module = SanluliUtils:NewModule("settings")
local L = SanluliUtils.Locale

local BATTLE_TAG = (IsBNLogin() and BNet_GetTruncatedBattleTag(select(2, BNGetInfo()))) or "BattleTag"
local CHARACTER_NAME = UnitName("player")
local REALM_NAME = GetRealmName()
local _, classFilename, _ = UnitClass("player")
local PLAYER_CLASS_COLOR = "|c"..C_ClassColor.GetClassColor(classFilename):GenerateHexColor()

local LibBlzSettings = LibStub("LibBlzSettings-1.0")

local CONTROL_TYPE = LibBlzSettings.CONTROL_TYPE
local SETTING_TYPE = LibBlzSettings.SETTING_TYPE

local settings = {
    name = ADDON_NAME,
    database = "SanluliUtilsDB",
    settings = {
        {
            -- 自动修理
            controlType = CONTROL_TYPE.CHECKBOX_AND_DROPDOWN,
            settingType = SETTING_TYPE.ADDON_VARIABLE,
            name = L["automatic.autoRepair.title"],
            tooltip = L["automatic.autoRepair.tooltip"],
            key = "automatic.autoRepair.enable",
            default = true,
            dropdown = {
                settingType = SETTING_TYPE.ADDON_VARIABLE,
                key = "automatic.autoRepair.funds",
                default = 2,
                options = {
                    { L["automatic.autoRepair.funds.personal.title"], L["automatic.autoRepair.funds.personal.tooltip"] },
                    { L["automatic.autoRepair.funds.guild.title"], L["automatic.autoRepair.funds.guild.tooltip"] },
                }
            }
        },
        {
            -- 自动出售垃圾
            controlType = CONTROL_TYPE.CHECKBOX_AND_DROPDOWN,
            settingType = SETTING_TYPE.ADDON_VARIABLE,
            name = L["automatic.autoSellJunk.title"],
            tooltip = L["automatic.autoSellJunk.tooltip"],
            key = "automatic.autoSellJunk.enable",
            default = true,
            dropdown = {
                settingType = SETTING_TYPE.ADDON_VARIABLE,
                key = "automatic.autoSellJunk.method",
                default = 1,
                options = {
                    { L["automatic.autoSellJunk.method.12Items.title"], L["automatic.autoSellJunk.method.12Items.tooltip"] },
                    { L["automatic.autoSellJunk.method.allItems.title"], L["automatic.autoSellJunk.method.allItems.tooltip"] },
                    { L["automatic.autoSellJunk.method.blizzard.title"], L["automatic.autoSellJunk.method.blizzard.tooltip"] }
                }
            }
        },
        {
            -- 自动输入确认内容
            controlType = CONTROL_TYPE.CHECKBOX,
            settingType = SETTING_TYPE.ADDON_VARIABLE,
            name = L["automatic.autoInputConfirm.title"],
            tooltip = L["automatic.autoInputConfirm.tooltip"],
            key = "automatic.autoInputConfirm.enable",
            default = false
        },
        {
            -- 自动贪婪
            controlType = CONTROL_TYPE.CHECKBOX_AND_DROPDOWN,
            settingType = SETTING_TYPE.ADDON_VARIABLE,
            name = L["automatic.autoRoll.title"],
            tooltip = L["automatic.autoRoll.tooltip"],
            key = "automatic.autoRoll.enable",
            default = false,
            dropdown = {
                settingType = SETTING_TYPE.ADDON_VARIABLE,
                key = "automatic.autoRoll.method",
                default = 1,
                options = {
                    { L["automatic.autoRoll.method.greed.title"], L["automatic.autoRoll.method.greed.tooltip"] },
                    { L["automatic.autoRoll.method.pass.title"], L["automatic.autoRoll.method.pass.tooltip"] }
                }
            },
        },
        {
            -- 更快的自动拾取
            controlType = CONTROL_TYPE.CHECKBOX,
            settingType = SETTING_TYPE.ADDON_VARIABLE,
            name = L["automatic.fasterAutoLoot.title"],
            tooltip = L["automatic.fasterAutoLoot.tooltip"],
            key = "automatic.fasterAutoLoot.enable",
            default = true
        },
        {
            -- 自动战斗日志
            controlType = CONTROL_TYPE.CHECKBOX,
            settingType = SETTING_TYPE.ADDON_VARIABLE,
            name = L["automatic.autoCombatlog.title"],
            tooltip = L["automatic.autoCombatlog.tooltip"],
            key = "automatic.autoCombatlog.enable",
            default = false,
            subSettings = {
                {
                    -- 团队副本难度
                    controlType = CONTROL_TYPE.CHECKBOX_AND_DROPDOWN,
                    settingType = SETTING_TYPE.ADDON_VARIABLE,
                    name = L["automatic.autoCombatlog.raid.title"],
                    tooltip = L["automatic.autoCombatlog.raid.tooltip"],
                    key = "automatic.autoCombatlog.raid",
                    default = true,
                    dropdown = {
                        settingType = SETTING_TYPE.ADDON_VARIABLE,
                        key = "automatic.autoCombatlog.raid.difficulty",
                        default = 4,
                        options = {
                            { L["automatic.autoCombatlog.difficulty.all"] },
                            { L["automatic.autoCombatlog.difficulty.normal"] },
                            { L["automatic.autoCombatlog.difficulty.heroic"] },
                            { L["automatic.autoCombatlog.difficulty.mythicRaid"] },
                        }
                    }
                },
                {
                    -- 地下城难度
                    controlType = CONTROL_TYPE.CHECKBOX_AND_DROPDOWN,
                    settingType = SETTING_TYPE.ADDON_VARIABLE,
                    name = L["automatic.autoCombatlog.dungeon.title"],
                    tooltip = L["automatic.autoCombatlog.dungeon.tooltip"],
                    key = "automatic.autoCombatlog.dungeon",
                    default = false,
                    dropdown = {
                        settingType = SETTING_TYPE.ADDON_VARIABLE,
                        key = "automatic.autoCombatlog.dungeon.difficulty",
                        default = 4,
                        options = {
                            { L["automatic.autoCombatlog.difficulty.all"] },
                            { L["automatic.autoCombatlog.difficulty.heroic"] },
                            { L["automatic.autoCombatlog.difficulty.mythic"] },
                            { L["automatic.autoCombatlog.difficulty.mythicPlus"] },
                        }
                    }
                }
            }
        },
        {
            -- 自动取消队伍申请
            controlType = CONTROL_TYPE.CHECKBOX,
            settingType = SETTING_TYPE.ADDON_VARIABLE,
            name = L["automatic.autoCancelLFGApplication.title"],
            tooltip = L["automatic.autoCancelLFGApplication.tooltip"],
            key = "automatic.autoCancelLFGApplication.enable",
            default = true
        },
        {
            -- 自动脱下传送装备
            controlType = CONTROL_TYPE.CHECKBOX,
            settingType = SETTING_TYPE.ADDON_VARIABLE,
            name = L["automatic.unequipTeleportEquipment.title"],
            tooltip = L["automatic.unequipTeleportEquipment.tooltip"],
            key = "automatic.unequipTeleportEquipment.enable",
            default = true
        },
        {
            controlType = CONTROL_TYPE.SECTION_HEADER,
            name = L["blizzardui.title"]
        },
        {
            -- 同步动作条设置
            controlType = CONTROL_TYPE.CHECKBOX,
            settingType = SETTING_TYPE.ADDON_VARIABLE,
            name = L["blizzardui.sync.actionBar.title"],
            tooltip = L["blizzardui.sync.actionBar.tooltip"],
            key = "blizzardui.sync.actionBar.enable",
            default = false,
            onValueChanged = function (value)
                if value then
                    SanluliUtils.Modules["blizzardui.sync"]:SaveActionBarCVars()
                end
            end
        },
        {
            -- 同步团队框体配置
            controlType = CONTROL_TYPE.CHECKBOX,
            settingType = SETTING_TYPE.ADDON_VARIABLE,
            name = L["blizzardui.sync.raidFrame.title"],
            tooltip = L["blizzardui.sync.raidFrame.tooltip"],
            key = "blizzardui.sync.raidFrame.enable",
            default = false,
            onValueChanged = function (value)
                if value then
                    SanluliUtils.Modules["blizzardui.sync"]:SaveRaidFrameCVars()
                end
            end
        },
        {
            -- 总是显示额外能量条状态
            controlType = CONTROL_TYPE.CHECKBOX,
            settingType = SETTING_TYPE.ADDON_VARIABLE,
            name = L["blizzardui.forceShowPowerBarAltStatus.title"],
            tooltip = L["blizzardui.forceShowPowerBarAltStatus.tooltip"],
            key = "blizzardui.forceShowPowerBarAltStatus.enable",
            default = true
        },
        {
            controlType = CONTROL_TYPE.SECTION_HEADER,
            name = L["blizzardui.actionBar.title"]
        },
        {
            -- 隐藏动作条按钮名称
            controlType = CONTROL_TYPE.CHECKBOX,
            settingType = SETTING_TYPE.ADDON_VARIABLE,
            name = L["blizzardui.actionBar.hideName.title"],
            tooltip = L["blizzardui.actionBar.hideName.tooltip"],
            key = "blizzardui.actionBar.hideName",
            default = false,
            onValueChanged = function (value)
                SanluliUtils.Modules["blizzardui.actionBar"]:SetActionBarNameDisplay(not value)
            end,
        },
        {
            -- 隐藏动作条快捷键
            controlType = CONTROL_TYPE.CHECKBOX,
            settingType = SETTING_TYPE.ADDON_VARIABLE,
            name = L["blizzardui.actionBar.hideHotkey.title"],
            tooltip = L["blizzardui.actionBar.hideHotkey.tooltip"] ,
            key = "blizzardui.actionBar.hideHotkey",
            default = false,
            onValueChanged = function (value)
                SanluliUtils.Modules["blizzardui.actionBar"]:SetActionBarHotKeyDisplay(not value)
            end,
        }
    },
    subCategorys = {
        {
            name = L["social.title"],
            settings = {
                {
                    -- 聊天链接增强
                    controlType = CONTROL_TYPE.CHECKBOX,
                    settingType = SETTING_TYPE.ADDON_VARIABLE,
                    name = L["social.chat.hyperlinkEnhance.title"],
                    tooltip = L["social.chat.hyperlinkEnhance.tooltip"],
                    key = "social.chat.hyperlinkEnhance.enable",
                    default = true,
                    subSettings = {
                        {
                            -- 显示图标
                            controlType = CONTROL_TYPE.CHECKBOX,
                            settingType = SETTING_TYPE.ADDON_VARIABLE,
                            name = L["social.chat.hyperlinkEnhance.displayIcon.title"],
                            tooltip = L["social.chat.hyperlinkEnhance.displayIcon.tooltip"],
                            key = "social.chat.hyperlinkEnhance.displayIcon",
                            default = true
                        },
                        {
                            -- 显示物品等级
                            controlType = CONTROL_TYPE.CHECKBOX,
                            settingType = SETTING_TYPE.ADDON_VARIABLE,
                            name = L["social.chat.hyperlinkEnhance.displayItemLevel.title"],
                            tooltip = L["social.chat.hyperlinkEnhance.displayItemLevel.tooltip"],
                            key = "social.chat.hyperlinkEnhance.displayItemLevel",
                            default = true
                        },
                        {
                            -- 显示物品分类
                            controlType = CONTROL_TYPE.CHECKBOX,
                            settingType = SETTING_TYPE.ADDON_VARIABLE,
                            name = L["social.chat.hyperlinkEnhance.displayItemType.title"],
                            tooltip = L["social.chat.hyperlinkEnhance.displayItemType.tooltip"],
                            key = "social.chat.hyperlinkEnhance.displayItemType",
                            default = true
                        },
                        {
                            -- 显示插槽
                            controlType = CONTROL_TYPE.CHECKBOX,
                            settingType = SETTING_TYPE.ADDON_VARIABLE,
                            name = L["social.chat.hyperlinkEnhance.displaySockets.title"],
                            tooltip = L["social.chat.hyperlinkEnhance.displaySockets.tooltip"],
                            key = "social.chat.hyperlinkEnhance.displaySockets",
                            default = false
                        },
                        {
                            -- 应用于公会新闻
                            controlType = CONTROL_TYPE.CHECKBOX,
                            settingType = SETTING_TYPE.ADDON_VARIABLE,
                            name = L["social.chat.hyperlinkEnhance.applyToGuildNews.title"],
                            tooltip = L["social.chat.hyperlinkEnhance.applyToGuildNews.tooltip"],
                            key = "social.chat.hyperlinkEnhance.applyToGuildNews",
                            default = true,
                        },
                    }
                },
                {
                    -- Tab快速切换聊天频道
                    controlType = CONTROL_TYPE.CHECKBOX,
                    settingType = SETTING_TYPE.ADDON_VARIABLE,
                    name = L["social.chat.tabSwitch.title"],
                    tooltip = L["social.chat.tabSwitch.tooltip"],
                    key = "social.chat.tabSwitch.enable",
                    default = true
                },
                --[[ 战网聊天名称格式: 已停用
                     该功能只能通过替换暴雪全局函数 GetBNPlayerLink 实现, 而它返回的链接会被暴雪
                     自己的聊天/好友列表代码引用, 替换后这些调用方会被标记污染, 点击链接里的
                     邀请、密语等受保护动作会失败, 无法在不污染的前提下实现, 因此关闭此开关.
                     实现代码保留在 Modules\Social\BattleNetPlayerLink.lua
                {
                    -- 战网聊天名称格式
                    controlType = CONTROL_TYPE.CHECKBOX_AND_DROPDOWN,
                    settingType = SETTING_TYPE.ADDON_VARIABLE,
                    name = L["social.chat.bnPlayerLink.title"],
                    tooltip = L["social.chat.bnPlayerLink.tooltip"],
                    key = "social.chat.bnPlayerLink.enable",
                    default = true,
                    dropdown = {
                        settingType = SETTING_TYPE.ADDON_VARIABLE,
                        key = "social.chat.bnPlayerLink.format",
                        default = 3,
                        options = {
                            { BATTLE_TAG },
                            { PLAYER_CLASS_COLOR..BATTLE_TAG..FONT_COLOR_CODE_CLOSE },
                            { BATTLE_TAG..PLAYER_CLASS_COLOR.."("..CHARACTER_NAME..")"..FONT_COLOR_CODE_CLOSE },
                            { BATTLE_TAG..PLAYER_CLASS_COLOR.."("..CHARACTER_NAME.."-"..REALM_NAME..")"..FONT_COLOR_CODE_CLOSE },
                            { PLAYER_CLASS_COLOR..CHARACTER_NAME..FONT_COLOR_CODE_CLOSE},
                            { PLAYER_CLASS_COLOR..CHARACTER_NAME.."-"..REALM_NAME..FONT_COLOR_CODE_CLOSE}
                        }
                    }
                },
                ]]
                {
                    controlType = CONTROL_TYPE.SECTION_HEADER,
                    name = L["social.friendsList.title"],
                },
                {
                    -- 角色名职业染色
                    controlType = CONTROL_TYPE.CHECKBOX,
                    settingType = SETTING_TYPE.ADDON_VARIABLE,
                    name = L["social.friendsList.characterNameClassColor.title"],
                    tooltip = L["social.friendsList.characterNameClassColor.tooltip"],
                    key = "social.friendsList.characterNameClassColor.enable",
                    default = true,
                    subSettings = {
                        {
                            -- 只包含相同版本
                            controlType = CONTROL_TYPE.CHECKBOX,
                            settingType = SETTING_TYPE.ADDON_VARIABLE,
                            name = L["social.friendsList.characterNameClassColor.sameProjectId.title"],
                            tooltip = L["social.friendsList.characterNameClassColor.sameProjectId.tooltip"],
                            key = "social.friendsList.characterNameClassColor.sameProjectId",
                            default = true
                        }
                    }
                },
                {
                    -- 隐藏好友真实姓名
                    controlType = CONTROL_TYPE.CHECKBOX,
                    settingType = SETTING_TYPE.ADDON_VARIABLE,
                    name = L["social.privacyMode.hideBattleNetFriendsRealName.title"],
                    tooltip = L["social.privacyMode.hideBattleNetFriendsRealName.tooltip"],
                    key = "social.privacyMode.hideBattleNetFriendsRealName.enable",
                    default = false,
                    onValueChanged = function (value)
                        SanluliUtils.Modules["social.privacyMode"]:ApplyNameMasking(value)
                    end
                },
                {
                    -- 隐藏战网昵称后缀
                    controlType = CONTROL_TYPE.CHECKBOX_AND_DROPDOWN,
                    settingType = SETTING_TYPE.ADDON_VARIABLE,
                    name = L["social.privacyMode.hideBattleNetTagSuffix.title"],
                    tooltip = L["social.privacyMode.hideBattleNetTagSuffix.tooltip"],
                    key = "social.privacyMode.hideBattleNetTagSuffix.enable",
                    default = false,
                    dropdown = {
                        settingType = SETTING_TYPE.ADDON_VARIABLE,
                        key = "social.privacyMode.hideBattleNetTagSuffix.method",
                        default = 1,
                        options = {
                            { BATTLE_TAG },
                            { BATTLE_TAG.."#0000" }
                        },
                        onValueChanged = function (value)
                            SanluliUtils.Modules["social.privacyMode"]:SetBattleTagHideStatus(value)
                        end
                    },
                    onValueChanged = function (value)
                        if value then
                            SanluliUtils.Modules["social.privacyMode"]:SetBattleTagHideStatus(SanluliUtils:GetConfig("social.privacyMode.hideBattleNetTagSuffix.method"))
                        else
                            SanluliUtils.Modules["social.privacyMode"]:SetBattleTagHideStatus(0)
                        end
                    end
                }
            }
        },
        {
            name = L["addons.title"],
            settings = {
                {
                    controlType = CONTROL_TYPE.SECTION_HEADER,
                    name = L["addons.simulationcraft.title"],
                    isVisible = function ()
                        return C_AddOns.DoesAddOnExist("SimulationCraft")
                    end
                },
                {
                    controlType = CONTROL_TYPE.CHECKBOX,
                    settingType = SETTING_TYPE.ADDON_VARIABLE,
                    name = L["addons.simulationcraft.forceHideMinimap.title"],
                    key = "addons.simulationcraft.forceHideMinimap",
                    default = true,
                    onValueChanged = function (value)
                        if not SanluliUtils.Modules.addons.SetSimulationCraftMinimap(not value) then
                            SanluliUtils:Print(L["addons.simulationcraft.missingLib"])
                        end
                    end,
                    isVisible = function ()
                        return C_AddOns.DoesAddOnExist("SimulationCraft")
                    end
                }
            }
        },
        {
            name = L["client.title"],
            settings = {
                {
                    -- 反和谐 (仅简体中文客户端)
                    controlType = CONTROL_TYPE.CHECKBOX,
                    settingType = SETTING_TYPE.PROXY,
                    name = L["client.overrideArchive.disable.title"],
                    tooltip = L["client.overrideArchive.disable.tooltip"],
                    key = "client.overrideArchive.disable",
                    getValue = function()
                        return not GetCVarBool("overrideArchive")
                    end,
                    setValue = function(value)
                        if value then
                            SetCVar("overrideArchive", "0")
                            SanluliUtils:Print(L["client.disabledOverrideArchive.message.disabled"])
                        else
                            SetCVar("overrideArchive", "1")
                            SanluliUtils:Print(L["client.disabledOverrideArchive.message.enabled"])
                        end
                    end,
                    isVisible = function()
                        return GetLocale() == "zhCN"
                    end
                },
                {
                    -- 降低暴力表现 (除简体中文外的客户端)
                    controlType = CONTROL_TYPE.CHECKBOX,
                    settingType = SETTING_TYPE.PROXY,
                    name = L["client.overrideArchive.enable.title"],
                    tooltip = L["client.overrideArchive.enable.tooltip"],
                    key = "client.overrideArchive.enable",
                    getValue = function()
                        return GetCVarBool("overrideArchive")
                    end,
                    setValue = function(value)
                        if value then
                            SetCVar("overrideArchive", "1")
                            SanluliUtils:Print(L["client.disabledOverrideArchive.message.enabled"])
                        else
                            SetCVar("overrideArchive", "0")
                            SanluliUtils:Print(L["client.disabledOverrideArchive.message.disabled"])
                        end
                    end,
                    isVisible = function()
                        return GetLocale() ~= "zhCN"
                    end
                },
                {
                    -- 语言过滤器 (因简体中文客户端无法修改此选项, 提供一个修改按钮 (因为国服解锁了也改不了, 所以此选项仅在中国大陆地区以外生效))
                    controlType = CONTROL_TYPE.CHECKBOX,
                    settingType = SETTING_TYPE.PROXY,
                    name = L["client.profanityFilter.title"],
                    tooltip = OPTION_TOOLTIP_PROFANITY_FILTER,
                    key = "client.profanityFilter",
                    getValue = function()
                        return GetCVarBool("profanityFilter")
                    end,
                    setValue = function(value)
                        if value then
                            SetCVar("profanityFilter", 1)
                        else
                            SetCVar("profanityFilter", 0)
                        end
                    end,
                    isVisible = function()
                        return GetCVar("portal") ~= "CN" and GetLocale() == "zhCN"
                    end
                },
                --[[
                {
                    -- 禁用暴雪插件性能分析 https://x.com/Luckyone961/status/1843256715917050331
                    -- 2025/05/04: 由于暴雪在11.1.5中强制启用性能分析, 故已失效 https://x.com/Luckyone961/status/1914795096324907492
                    controlType = CONTROL_TYPE.CHECKBOX,
                    settingType = SETTING_TYPE.ADDON_VARIABLE,
                    name = L["client.blzAddonProfiler.disable.title"],
                    tooltip = L["client.blzAddonProfiler.disable.tooltip"],
                    key = "client.blzAddonProfiler.disable",
                    default = false,
                    onValueChanged = function(value)
                        SanluliUtils.Modules.client:SetAddOnsProfiler(not value, true)
                    end,
                },
                ]]
                --[[
                {
                    -- 区域误导
                    -- 2025/03/18: 此功能疑似在11.1.0版本失效，需要观察
                    -- 2025/03/26: 目前无法通过ConsoleExec("portal US")修改客户端地区了，此功能已经失效，移除
                    controlType = CONTROL_TYPE.CHECKBOX,
                    settingType = SETTING_TYPE.ADDON_VARIABLE,
                    name = L["client.regionDeceive.title"],
                    tooltip = L["client.regionDeceive.tooltip"],
                    key = "client.regionDeceive.enable",
                    default = false,
                    onValueChanged = function(value)
                        SanluliUtils.Modules.client:SetRegionDeceive(value, true)
                    end,
                    isVisible = function()
                        return SanluliUtils.client.PORTAL_CURRENT == "CN"
                    end,
                    subSettings = {
                        {
                            controlType = CONTROL_TYPE.CHECKBOX,
                            settingType = SETTING_TYPE.ADDON_VARIABLE,
                            name = L["client.regionDeceive.differentRegionFix.title"],
                            tooltip = L["client.regionDeceive.differentRegionFix.tooltip"],
                            key = "client.regionDeceive.differentRegionFix",
                            default = true
                        },
                        {
                            controlType = CONTROL_TYPE.CHECKBOX,
                            settingType = SETTING_TYPE.ADDON_VARIABLE,
                            name = L["client.profanityFilter.title"],
                            tooltip = L["client.profanityFilter.tooltip"],
                            key = "client.profanityFilter",
                            default = false,
                            onValueChanged = function(value)
                                SanluliUtils.Modules.client:SetProfanityFilter(value, true)
                            end
                        }
                    }
                },
                ]]
                --[[
                {
                    -- 成就屏蔽修复 (针对国服回归后的新语言过滤器, 部分日期有些获得的成就发不出去, 尝试修复)
                    -- 2025/04/17: 已确定国服修复了这个问题, 移除
                    controlType = CONTROL_TYPE.CHECKBOX,
                    settingType = SETTING_TYPE.ADDON_VARIABLE,
                    name = L["client.profanityFilter.achievementDataInject.title"],
                    tooltip = L["client.profanityFilter.achievementDataInject.tooltip"],
                    key = "client.profanityFilter.achievementDataInject",
                    default = true,
                    isVisible = function()
                        return GetCVar("portal") == "CN"
                    end
                },
                ]]
                --[[
                {
                    -- 坐骑链接修复 https://github.com/Stanzilla/WoWUIBugs/issues/699
                    -- 2025/03/17: 暴雪已于11.1.0.58819中修复此bug, 故移除此功能
                    controlType = CONTROL_TYPE.CHECKBOX,
                    settingType = SETTING_TYPE.ADDON_VARIABLE,
                    name = L["client.mountLinkFix.title"],
                    tooltip = L["client.mountLinkFix.tooltip"],
                    key = "client.mountLinkFix",
                    default = true,
                },
                ]]
                --[[
                {
                    -- 公会卡顿修复 https://github.com/Stanzilla/WoWUIBugs/issues/683
                    -- 2025/03/17: 暴雪于11.0.7.57637已修复此bug, 故移除此功能
                    controlType = CONTROL_TYPE.CHECKBOX,
                    settingType = SETTING_TYPE.ADDON_VARIABLE,
                    name = L["client.guildNewsFilter.title"],
                    tooltip = L["client.guildNewsFilter.tooltip"],
                    key = "client.guildNewsFix",
                    default = true,
                },
                ]]
                --[[
                {
                    -- 背包卡顿修复 https://github.com/Stanzilla/WoWUIBugs/issues/732
                    -- 2025/11/08: 在11.2.5中, 此功能会有严重污染, 故移除此功能(尚不明确是否已修复)
                    controlType = CONTROL_TYPE.CHECKBOX,
                    settingType = SETTING_TYPE.ADDON_VARIABLE,
                    name = "背包卡顿修复",
                    tooltip = "缓解在战斗中当打开背包时严重掉帧的问题",
                    key = "client.bugfix.bagUpdateCooldown.enable",
                    default = true,
                    onValueChanged = function(value)
                        SanluliUtils:Print("设置已更改，重载界面后生效")
                    end,
                },
                ]]
            }
        }
    }
}

-- 旧配置键迁移
-- 这两项原先直接把完整键当作配置键 (模块名恰好等于完整键), 与 Core 拼接 module.."."..key 的规则冲突,
-- 现统一改成完整键 + ".enable"; 迁移旧值, 避免老用户已保存的开关被重置成默认值
local LEGACY_KEYS = {
    ["blizzardui.forceShowPowerBarAltStatus.enable"] = "blizzardui.forceShowPowerBarAltStatus",
    ["client.bugfix.bagUpdateCooldown.enable"] = "client.bugfix.bagUpdateCooldown",
}
local function MigrateLegacyKeys()
    local db = SanluliUtils.Database
    if not db then return end
    for newKey, oldKey in pairs(LEGACY_KEYS) do
        if db[newKey] == nil and db[oldKey] ~= nil then
            db[newKey] = db[oldKey]
            db[oldKey] = nil
        end
    end
end

local function Register()
    MigrateLegacyKeys()
    LibBlzSettings:RegisterVerticalSettingsTable(ADDON_NAME, settings)
end


function Module:OnLoad()
    Register()
end
