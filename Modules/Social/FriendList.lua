local ADDON_NAME, SanluliUtils = ...

local Module = SanluliUtils:NewModule("social.friendsList")
local L = SanluliUtils.Locale

local CONFIG_FRIEND_LIST_CHARACTER_NAME_CLASS_COLOR = "characterNameClassColor.enable"
local CONFIG_FRIEND_LIST_CHARACTER_NAME_CLASS_COLOR_SAME_PROJECT_ID = "characterNameClassColor.sameProjectId"

local CLASSES_COLORS = {}   -- 职业颜色表

for i = 1, GetNumClasses(), 1 do
    local classNameLocalization, className, classId = GetClassInfo(i)
    CLASSES_COLORS[classNameLocalization] = "|c"..C_ClassColor.GetClassColor(className):GenerateHexColor()
end

local function ClassColoredText(text, className)
    if className and CLASSES_COLORS[className] then
        return CLASSES_COLORS[className]..text..FONT_COLOR_CODE_CLOSE
    else
        return text
    end
end

hooksecurefunc("FriendsFrame_UpdateFriendButton", function(button, elementData)
    if not Module:GetConfig(CONFIG_FRIEND_LIST_CHARACTER_NAME_CLASS_COLOR) then
        return
    end

    local id = button.id

    if button.buttonType == FRIENDS_BUTTON_TYPE_WOW then
        -- 游戏好友: 与暴雪一致, 只有在线好友才带等级和职业
        local info = C_FriendList.GetFriendInfoByIndex(id)
        if info and info.connected and info.name and info.className and info.level then
            button.name:SetText(ClassColoredText(info.name, info.className)..", "..format(FRIENDS_LEVEL_TEMPLATE, info.level, info.className))
        end
    elseif button.buttonType == FRIENDS_BUTTON_TYPE_BNET then
        -- 战网好友: 完全按暴雪 FriendsFrame_GetBNetAccountNameAndStatus 的拼法,
        -- 只把括号里角色名的颜色换成职业色, 其余 (遮罩名、赛季图标、色盲标记、颜色分段) 保持原生
        local accountInfo = C_BattleNet.GetFriendAccountInfo(id)
        if not accountInfo then
            return
        end

        local gameAccountInfo = accountInfo.gameAccountInfo
        local nameText = BNet_GetBNetAccountName(accountInfo)
        local characterName = FriendsFrame_GetFormattedCharacterName(gameAccountInfo.characterName, nil, gameAccountInfo.clientProgram, gameAccountInfo.timerunningSeasonID)
        if not characterName or characterName == "" then
            return
        end

        if gameAccountInfo.clientProgram == BNET_CLIENT_WOW and CanCooperateWithGameAccount(accountInfo) then
            local colorCode = FRIENDS_WOW_NAME_COLOR_CODE
            -- sameProjectId 开启时 (默认) 只给相同版本的角色名染色, 其他版本保持暴雪的其它游戏颜色
            if (not Module:GetConfig(CONFIG_FRIEND_LIST_CHARACTER_NAME_CLASS_COLOR_SAME_PROJECT_ID) or gameAccountInfo.wowProjectID == WOW_PROJECT_ID)
                and CLASSES_COLORS[gameAccountInfo.className] then
                colorCode = CLASSES_COLORS[gameAccountInfo.className]
            end
            button.name:SetText(nameText.." "..colorCode.."("..characterName..")"..FONT_COLOR_CODE_CLOSE)
        else
            -- 不能合作的账号: 暴雪在色盲模式下会追加标记, 且用的是未格式化的角色名, 这里保持一致
            if GetCVarBool("colorblindMode") then
                characterName = (gameAccountInfo.characterName or "")..CANNOT_COOPERATE_LABEL
            end
            button.name:SetText(nameText.." "..FRIENDS_OTHER_NAME_COLOR_CODE.."("..characterName..")"..FONT_COLOR_CODE_CLOSE)
        end
    end
end)
