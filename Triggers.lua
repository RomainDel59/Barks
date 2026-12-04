-- Triggers: decides when there is something to say.
--
-- Battle cries, blessings and heals start from the player's action buttons:
-- a hook on UseAction runs inside the key press or click, which is what lets
-- the line be said at once. Thanks start from the combat log, when another
-- player puts a buff on the player.
--
-- Barks does not keep a list of spells. Whether a friendly spell is a blessing
-- or a heal is learned from the combat log the first time the player casts it:
-- a spell that heals is a heal, a spell that only applies a buff is a blessing.

local _, ns = ...

-- Melee and ranged auto-attacks, which the game does not flag as harmful.
local AUTO_ATTACKS = {
    [6603] = true,  -- Attack
    [75] = true,    -- Auto Shot
    [5019] = true,  -- Shoot (wands)
}

local THANKS_PER_PLAYER = 300  -- seconds before the same player is thanked again

local fightCried = false   -- whether this fight already had its battle cry roll
local thanked = {}         -- source GUID -> time of the last thanks

local function SpellFromAction(slot)
    local kind, id = GetActionInfo(slot)
    if kind == "spell" then return id end
    if kind == "macro" and GetMacroSpell then return GetMacroSpell(id) end
    return nil
end

local function ShortName(unitOrName, isUnit)
    local name = isUnit and UnitName(unitOrName) or unitOrName
    if not name then return nil end
    return Ambiguate and Ambiguate(name, "short") or name:match("^[^-]+")
end

------------------------------------------------------------------------------
-- Action buttons
------------------------------------------------------------------------------

local function OnOffensiveAction(spellID, unit)
    unit = unit or "target"
    if fightCried then return end
    if not UnitExists(unit) or not UnitCanAttack("player", unit) or UnitIsDeadOrGhost(unit) then return end
    if not ns.JustCast(spellID) then return end
    fightCried = true
    ns.Speak("battlecry", { target = ShortName(unit, true), unit = unit, hardware = true })
end

local function OnFriendlyAction(spellID, unit)
    if not unit then
        if UnitExists("target") and UnitCanAssist("player", "target") then unit = "target" else return end
    end
    if not UnitIsPlayer(unit) or UnitIsUnit(unit, "player") then return end
    local kind = ns.SpellKind(ns.SpellName(spellID))
    if kind ~= "blessing" and kind ~= "heal" then return end
    if not ns.JustCast(spellID) then return end
    ns.Speak(kind, {
        target = ShortName(unit, true),
        whisperTo = GetUnitName(unit, true),
        unit = unit,
        hardware = true,
    })
end

local function OnUseAction(slot, unit)
    ns.Flush()
    if not ns.db or not ns.db.enabled then return end
    local spellID = SpellFromAction(slot)
    if not spellID then return end
    if type(unit) ~= "string" then unit = nil end
    if AUTO_ATTACKS[spellID] or ns.IsHarmful(spellID) then
        OnOffensiveAction(spellID, unit)
    elseif ns.IsHelpful(spellID) then
        OnFriendlyAction(spellID, unit)
    end
end

ns.On("PLAYER_REGEN_ENABLED", function()
    fightCried = false
end)

------------------------------------------------------------------------------
-- Combat log: learning spells, and thanks
------------------------------------------------------------------------------

local function IsFriendlyPlayer(flags)
    return bit.band(flags, COMBATLOG_OBJECT_TYPE_PLAYER) ~= 0
        and bit.band(flags, COMBATLOG_OBJECT_REACTION_FRIENDLY) ~= 0
end

local function InMyGroup(guid, name)
    if IsGUIDInGroup then return IsGUIDInGroup(guid) end
    local short = ShortName(name)
    return short and (UnitInParty(short) or UnitInRaid(short)) and true or false
end

local function Learn(spellName, kind)
    if not spellName or ns.db.overrides[spellName] then return end
    local known = ns.db.learned[spellName]
    -- Healing evidence always wins: a heal over time applies a buff before
    -- its first tick, and must not stay recorded as a blessing.
    if kind == "heal" or known == nil then ns.db.learned[spellName] = kind end
end

local function OnCombatLog()
    local _, subevent, _, sourceGUID, sourceName, sourceFlags, _, destGUID, _, destFlags, _,
        _, spellName, _, auraType = CombatLogGetCurrentEventInfo()
    local me = UnitGUID("player")

    if sourceGUID == me then
        if subevent == "SPELL_HEAL" or subevent == "SPELL_PERIODIC_HEAL" then
            if bit.band(destFlags, COMBATLOG_OBJECT_REACTION_FRIENDLY) ~= 0 then Learn(spellName, "heal") end
        elseif (subevent == "SPELL_AURA_APPLIED" or subevent == "SPELL_AURA_REFRESH") and auraType == "BUFF" then
            if bit.band(destFlags, COMBATLOG_OBJECT_REACTION_FRIENDLY) ~= 0 then Learn(spellName, "blessing") end
        end
        return
    end

    if destGUID ~= me or auraType ~= "BUFF" then return end
    if subevent ~= "SPELL_AURA_APPLIED" and subevent ~= "SPELL_AURA_REFRESH" then return end
    if not sourceGUID or not sourceName or not IsFriendlyPlayer(sourceFlags) then return end
    if not ns.db.thankGroup and InMyGroup(sourceGUID, sourceName) then return end
    local now = GetTime()
    if thanked[sourceGUID] and now - thanked[sourceGUID] < THANKS_PER_PLAYER then return end
    if ns.Speak("thanks", { target = ShortName(sourceName), whisperTo = sourceName, unit = "none", hardware = false }) then
        thanked[sourceGUID] = now
    end
end

ns.On("COMBAT_LOG_EVENT_UNFILTERED", function()
    if ns.db then OnCombatLog() end
end)

function ns.OnLogin()
    hooksecurefunc("UseAction", OnUseAction)
    ns.StartListening()
    if ns.CreateOptions then ns.CreateOptions() end
end
