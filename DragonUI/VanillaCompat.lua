local _, ns = ...
local _G = getfenv(0)

local _, _, _, toc = GetBuildInfo()
ns.isVanilla = (tonumber(toc) or 11200) < 20000

if not ns.isVanilla then
    return
end

local function stub(name, fn)
    if not _G[name] then
        _G[name] = fn
    end
end

local function returnFalse()
    return false
end

local function returnZero()
    return 0
end

local function returnOne()
    return 1
end

local function noop() end

stub("InCombatLockdown", returnFalse)
stub("RegisterStateDriver", noop)
stub("UnregisterStateDriver", noop)
stub("RegisterAttributeDriver", noop)
stub("UnregisterAttributeDriver", noop)
stub("SecureHandlerWrapScript", noop)
stub("SecureHandlerSetFrameRef", noop)
stub("SecureHandlerExecute", noop)
stub("CanExitVehicle", returnFalse)
stub("IsVehicleAimAngleAdjustable", returnFalse)
stub("UnitHasVehicleUI", returnFalse)
stub("UnitInVehicle", returnFalse)
stub("UnitUsingVehicle", returnFalse)
stub("UnitControllingVehicle", returnFalse)
stub("GetNumCompanions", returnZero)
stub("GetCompanionInfo", noop)
stub("GetNumGlyphSockets", returnZero)
stub("GetGlyphSocketInfo", noop)
stub("GetNumTalentGroups", returnOne)
stub("GetActiveTalentGroup", returnOne)
stub("InterfaceOptions_AddCategory", noop)
stub("InterfaceOptionsFrame_OpenToCategory", noop)
stub("SetModifiedClick", noop)
stub("SaveBindings", noop)
stub("GetCurrentBindingSet", returnOne)
stub("GetModifiedClick", function()
    return "NONE"
end)
stub("GetNumArenaOpponents", returnZero)
stub("GetActionBarPage", returnOne)
stub("GetCurrentMapAreaID", returnZero)
stub("GetRealNumRaidMembers", function()
    return (_G.GetNumRaidMembers and _G.GetNumRaidMembers()) or 0
end)
stub("UnitGroupRolesAssigned", function()
    return "NONE"
end)
stub("ChatFrame_AddMessageEventFilter", noop)
stub("ChatEdit_InsertLink", noop)
stub("PlayerFrame_ToPlayerArt", noop)
stub("PlayerFrame_ToVehicleArt", noop)
stub("UnitFramePortrait_Update", noop)
stub("UpdatePaperdollStats", noop)
stub("GetRealNumPartyMembers", function()
    return (_G.GetNumPartyMembers and _G.GetNumPartyMembers()) or 0
end)
stub("PartyMemberFrame_UpdateAssignedRoles", noop)
stub("PartyMemberFrame_UpdateOnlineStatus", noop)
stub("WorldMap_ToggleSizeUp", noop)
stub("FloatingChatFrame_OnMouseScroll", noop)
stub("GetArenaTeam", noop)
stub("UnitCastingInfo", noop)
stub("UnitChannelInfo", noop)
stub("UnitFrame_UpdateTooltip", noop)
stub("UnitThreatSituation", returnZero)
stub("UnitDetailedThreatSituation", noop)
stub("InspectFrame_UnitChanged", noop)
stub("WorldMap_ToggleSizeDown", noop)
stub("WorldMapFrame_SetMiniMode", noop)
stub("WorldMapFrame_SetOpacity", noop)
stub("BuffFrame_UpdateAllBuffAnchors", noop)
stub("DebuffButton_UpdateAnchors", noop)
stub("LFDSearchStatus_Update", noop)
stub("GetNumDungeonMapLevels", returnZero)
stub("AuraButton_Update", noop)
stub("GetQuestDifficultyColor", function(level)
    if _G.GetDifficultyColor then
        return _G.GetDifficultyColor(level)
    end
    return { r = 1.0, g = 0.82, b = 0.0 }
end)
stub("FCF_FadeInChatFrame", noop)
stub("FCF_FadeOutChatFrame", noop)
stub("AutoCastShine_AutoCastStart", noop)
stub("AutoCastShine_AutoCastStop", noop)
stub("CalendarGetDate", noop)

if not _G.UIPARENT_MANAGED_FRAME_POSITIONS then
    _G.UIPARENT_MANAGED_FRAME_POSITIONS = {}
end

local stringDefaults = {
    SHIFT_KEY_TEXT = "SHIFT",
    CTRL_KEY_TEXT = "CTRL",
    ALT_KEY_TEXT = "ALT",
    AUTO_SELF_CAST_KEY_TEXT = "Self Cast Key",
    ALT_KEY = "ALT",
    CTRL_KEY = "CTRL",
    SHIFT_KEY = "SHIFT",
    NONE_KEY = "None",
    QUEST_POI_COMPLETE_SWAP = "",
    OBJECTIVES_TRACKER_LABEL = "Objectives",
    STAT_FORMAT = "%s:",
    FEATURE_BECOMES_AVAILABLE_AT_LEVEL = "Available at level %d.",
    PAPERDOLLFRAME_TOOLTIP_FORMAT = "%s",
    RESISTANCE_TOOLTIP_SUBTEXT = "Reduces %s damage taken from level %d enemies by %d%%.",
    PLAYERSTAT_BASE_STATS = "Base Stats",
    PLAYERSTAT_MELEE_COMBAT = "Melee",
    PLAYERSTAT_RANGED_COMBAT = "Ranged",
    PLAYERSTAT_SPELL_COMBAT = "Spell",
    PLAYERSTAT_DEFENSES = "Defense",
}
for k, v in pairs(stringDefaults) do
    if not _G[k] then
        _G[k] = v
    end
end

if not _G.NUM_SHAPESHIFT_SLOTS then
    _G.NUM_SHAPESHIFT_SLOTS = 10
end
if not _G.NUM_POSSESS_SLOTS then
    _G.NUM_POSSESS_SLOTS = 10
end
if not _G.BUFF_ACTUAL_DISPLAY then
    _G.BUFF_ACTUAL_DISPLAY = 16
end
if not _G.DEBUFF_ACTUAL_DISPLAY then
    _G.DEBUFF_ACTUAL_DISPLAY = 16
end
if not _G.BUFF_MAX_DISPLAY then
    _G.BUFF_MAX_DISPLAY = 32
end
if not _G.DEBUFF_MAX_DISPLAY then
    _G.DEBUFF_MAX_DISPLAY = 16
end

if _G.UIDropDownMenu_SetWidth then
    local origSetWidth = _G.UIDropDownMenu_SetWidth
    _G.UIDropDownMenu_SetWidth = function(a, b, ...)
        if type(a) == "table" and type(b) == "number" then
            return origSetWidth(b, a, ...)
        end
        return origSetWidth(a, b, ...)
    end
end

if _G.UIDropDownMenu_SetText then
    local origSetText = _G.UIDropDownMenu_SetText
    _G.UIDropDownMenu_SetText = function(a, b, ...)
        if type(a) == "table" and type(b) == "string" then
            return origSetText(b, a, ...)
        end
        return origSetText(a, b, ...)
    end
end

if _G.ActionButton_GetPagedID then
    local origGetPagedID = _G.ActionButton_GetPagedID
    _G.ActionButton_GetPagedID = function(button)
        local btn = button or this
        if btn and btn.dragonUIActionID then
            return btn.dragonUIActionID
        end
        if not btn or not btn:GetParent() then
            local fallbackID = btn and btn.GetID and btn:GetID() or 1
            return fallbackID > 0 and fallbackID or 1
        end
        local id = origGetPagedID(btn)
        if not id or id < 1 then
            return 1
        end
        return id
    end
end
