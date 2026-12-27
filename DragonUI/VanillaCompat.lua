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
stub("UpdatePaperdollStats", function(prefix, index)
    local function setRow(i, label, value, tip, tip2)
        local row = _G[prefix .. i]
        if not row then return end
        local lbl = _G[prefix .. i .. "Label"]
        local txt = _G[prefix .. i .. "StatText"]
        if lbl then lbl:SetText(label .. ":") end
        if txt then txt:SetText(value) end
        row.tooltip = tip or (label .. " " .. tostring(value))
        row.tooltip2 = tip2
        row:Show()
    end

    local function colorNum(base, eff, pos, neg)
        if pos and neg then
            if abs(neg) > pos then
                return RED_FONT_COLOR_CODE .. eff .. FONT_COLOR_CODE_CLOSE
            elseif pos > 0 then
                return GREEN_FONT_COLOR_CODE .. eff .. FONT_COLOR_CODE_CLOSE
            end
        end
        return tostring(eff)
    end

    local used = 0
    if index == "PLAYERSTAT_BASE_STATS" then
        local names = { "Strength", "Agility", "Stamina", "Intellect", "Spirit" }
        for i = 1, 5 do
            if _G.UnitStat then
                local base, eff, pos, neg = UnitStat("player", i)
                local text = colorNum(base, eff, pos, neg)
                local tip = names[i] .. " " .. eff
                if (pos or 0) ~= 0 or (neg or 0) ~= 0 then
                    tip = tip .. " (" .. base
                    if (pos or 0) > 0 then tip = tip .. GREEN_FONT_COLOR_CODE .. " +" .. pos .. FONT_COLOR_CODE_CLOSE end
                    if (neg or 0) < 0 then tip = tip .. " " .. RED_FONT_COLOR_CODE .. neg .. FONT_COLOR_CODE_CLOSE end
                    tip = tip .. ")"
                end
                setRow(i, names[i], text, tip)
                used = i
            end
        end
        if _G.UnitArmor then
            local base, eff, _, pos, neg = UnitArmor("player")
            setRow(6, "Armor", colorNum(base, eff, pos, neg), "Armor " .. eff)
            used = 6
        end
    elseif index == "PLAYERSTAT_MELEE_COMBAT" then
        if _G.UnitDamage then
            local minDmg, maxDmg = UnitDamage("player")
            setRow(1, "Damage", string.format("%.0f - %.0f", minDmg or 0, maxDmg or 0))
            used = 1
        end
        if _G.UnitAttackSpeed then
            local speed = UnitAttackSpeed("player")
            setRow(2, "Speed", string.format("%.2f", speed or 0))
            used = 2
        end
        if _G.UnitAttackPower then
            local base, pos, neg = UnitAttackPower("player")
            local total = (base or 0) + (pos or 0) + (neg or 0)
            setRow(3, "Power", colorNum(base, total, pos, neg))
            used = 3
        end
        if _G.GetCritChance then
            setRow(4, "Crit Chance", string.format("%.2f%%", GetCritChance() or 0))
            used = 4
        end
    elseif index == "PLAYERSTAT_RANGED_COMBAT" then
        if _G.UnitRangedDamage then
            local speed, minDmg, maxDmg = UnitRangedDamage("player")
            if speed and speed > 0 then
                setRow(1, "Damage", string.format("%.0f - %.0f", minDmg or 0, maxDmg or 0))
                setRow(2, "Speed", string.format("%.2f", speed))
                used = 2
            end
        end
        if used > 0 and _G.UnitRangedAttackPower then
            local base, pos, neg = UnitRangedAttackPower("player")
            local total = (base or 0) + (pos or 0) + (neg or 0)
            setRow(3, "Power", colorNum(base, total, pos, neg))
            used = 3
        end
        if used > 0 and _G.GetRangedCritChance then
            setRow(4, "Crit Chance", string.format("%.2f%%", GetRangedCritChance() or 0))
            used = 4
        end
    elseif index == "PLAYERSTAT_SPELL_COMBAT" then
        local bestDmg = 0
        if _G.GetSpellBonusDamage then
            for s = 2, 7 do
                local v = GetSpellBonusDamage(s) or 0
                if v > bestDmg then bestDmg = v end
            end
        end
        setRow(1, "Bonus Damage", tostring(bestDmg))
        used = 1
        if _G.GetSpellBonusHealing then
            setRow(2, "Bonus Healing", tostring(GetSpellBonusHealing() or 0))
            used = 2
        end
        if _G.GetSpellCritChance then
            local bestCrit = 0
            for s = 2, 7 do
                local v = GetSpellCritChance(s) or 0
                if v > bestCrit then bestCrit = v end
            end
            setRow(3, "Crit Chance", string.format("%.2f%%", bestCrit))
            used = 3
        end
    elseif index == "PLAYERSTAT_DEFENSES" then
        if _G.UnitArmor then
            local base, eff, _, pos, neg = UnitArmor("player")
            setRow(1, "Armor", colorNum(base, eff, pos, neg))
            used = 1
        end
        if _G.UnitDefense then
            local base, mod = UnitDefense("player")
            setRow(2, "Defense", tostring((base or 0) + (mod or 0)))
            used = 2
        end
        if _G.GetDodgeChance then
            setRow(3, "Dodge", string.format("%.2f%%", GetDodgeChance() or 0))
            used = 3
        end
        if _G.GetParryChance then
            setRow(4, "Parry", string.format("%.2f%%", GetParryChance() or 0))
            used = 4
        end
        if _G.GetBlockChance then
            setRow(5, "Block", string.format("%.2f%%", GetBlockChance() or 0))
            used = 5
        end
    end

    for i = used + 1, 6 do
        local row = _G[prefix .. i]
        if row then row:Hide() end
    end
end)
stub("GetRealNumPartyMembers", function()
    return (_G.GetNumPartyMembers and _G.GetNumPartyMembers()) or 0
end)
stub("PartyMemberFrame_UpdateAssignedRoles", noop)
stub("PartyMemberFrame_UpdateOnlineStatus", noop)
stub("WorldMap_ToggleSizeUp", noop)
stub("FloatingChatFrame_OnMouseScroll", noop)
stub("GetArenaTeam", noop)
stub("UnitCastingInfo", function(unit)
    if _G.C_Spell and _G.C_Spell.UnitCastingInfo then
        local name, displayName, texture, startTime, endTime, isTradeskill, castID, notInterruptible, spellID =
            _G.C_Spell.UnitCastingInfo(unit)
        if not name then return nil end
        return name, "", displayName, texture, startTime, endTime, isTradeskill, castID, notInterruptible, spellID
    end
end)
stub("UnitChannelInfo", function(unit)
    if _G.C_Spell and _G.C_Spell.UnitChannelInfo then
        local name, displayName, texture, startTime, endTime, isTradeskill, notInterruptible, spellID =
            _G.C_Spell.UnitChannelInfo(unit)
        if not name then return nil end
        return name, "", displayName, texture, startTime, endTime, isTradeskill, notInterruptible, spellID
    end
end)
stub("UnitFrame_UpdateTooltip", noop)
stub("UnitThreatSituation", returnZero)
stub("UnitDetailedThreatSituation", noop)
stub("InspectFrame_UnitChanged", noop)
stub("WorldMap_ToggleSizeDown", noop)
stub("WorldMapFrame_SetMiniMode", noop)
stub("WorldMapFrame_SetOpacity", noop)
stub("WorldMapFrame_SelectQuestFrame", noop)
stub("WorldMapQuestShowObjectives_Toggle", noop)
stub("WorldMapQuestShowObjectives_AdjustPosition", noop)
stub("WorldMapFrame_UpdateQuests", noop)
stub("WorldMapFrame_DisplayQuestPOI", noop)
stub("WorldMapFrame_SetMapName", noop)
stub("WorldMapFrame_DisplayQuests", noop)
stub("WatchFrame_GetCurrentMapQuests", noop)
stub("WorldMapQuestPOI_OnClick", noop)
stub("WorldMapUnit_Update", noop)
stub("WorldMapUnit_OnEnter", noop)
stub("GetLFGDungeonInfo", noop)
stub("GetContainerNumFreeSlots", function(bag)
    if _G.C_Container and _G.C_Container.GetContainerNumFreeSlots then
        return _G.C_Container.GetContainerNumFreeSlots(bag)
    end
    return 0, 0
end)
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
    LFD_LEVEL_FORMAT_RANGE = "(%d - %d)",
    LFD_LEVEL_FORMAT_SINGLE = "(%d)",
    QUEST_DASH = "- ",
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
