-- Triggers: decides when there is something to say.
--
-- Battle cries, blessings and heals start from the player's action buttons:
-- a hook on UseAction runs inside the key press or click, which is what lets
-- the line be said at once. Thanks start when a buff cast by another player
-- appears on the player (UNIT_AURA). Replies to thanks start when a player the
-- character just buffed or healed thanks them, in /say, in a whisper or with
-- the game's /thank or /bow: only then, so that an ordinary conversation is
-- left alone.
--
-- The game does not let addons read the combat log, and Barks does not keep a
-- list of spells: whether a friendly spell is a blessing or a heal is learned
-- the first time the player casts it. A spell whose description says that it
-- heals is a heal. Otherwise Barks looks at the target just after the cast:
-- a spell that raised the target's health is a heal (when the game shows it,
-- which it seldom does); one that left a buff from the player on it is a
-- blessing.
--
-- In combat or in instances, the game may hand addons some values as secrets,
-- which cannot be read, or refuse to show them at all: Barks then treats them
-- as unknown.

local _, ns = ...
local Log = ns.Log

-- Melee and ranged auto-attacks, which the game does not flag as harmful.
local AUTO_ATTACKS = {
    [6603] = true,  -- Attack
    [75] = true,    -- Auto Shot
    [5019] = true,  -- Shoot (wands)
}

local PER_PLAYER = 300         -- seconds before the same player is thanked, or answered, again
local HELP_MEMORY = 60         -- seconds a player the character helped may thank them
local LEARN_DELAY = 0.5        -- seconds between the end of a cast and the look at its target
local CAST_LIFETIME = 15       -- seconds a pressed spell may take to be cast

local fightCried = false   -- whether this fight already had its battle cry roll
local thanked = {}         -- source GUID -> time of the last thanks
local helped = {}          -- short name -> time the player last buffed or healed them
local pendingHelp          -- the friendly spell just pressed, see NoteHelped
local lastSent             -- the last spell the game sent, see UNIT_SPELLCAST_SENT
local welcomed = {}        -- GUID -> time of the last reply to their thanks
local watched = {}         -- spell ID -> the cast being learned, see WatchCast
local described = {}       -- spell name -> true once its description was logged

local NotSecret = ns.NotSecret

local function SpellFromAction(slot)
    local kind, id = GetActionInfo(slot)
    if kind == "spell" then return id end
    if kind == "macro" and GetMacroSpell then return GetMacroSpell(id) end
    return nil
end

local function ShortName(unitOrName, isUnit)
    local name = NotSecret(isUnit and UnitName(unitOrName) or unitOrName)
    if type(name) ~= "string" then return nil end
    return Ambiguate and Ambiguate(name, "short") or name:match("^[^-]+")
end

------------------------------------------------------------------------------
-- Learning friendly spells
------------------------------------------------------------------------------

local function Learn(spellName, kind)
    if not spellName or ns.db.overrides[spellName] then return end
    local known = ns.db.learned[spellName]
    -- Healing evidence always wins: a heal over time also leaves a buff, and
    -- may be cast on a target at full health; once seen healing, it is a heal.
    if (kind == "heal" or known == nil) and known ~= kind then
        ns.db.learned[spellName] = kind
        Log.Info("Learned %s as a %s", spellName, kind)
    end
end

-- Reads an aura with `get`, a C_UnitAuras function. When auras are secret,
-- these functions raise an error instead of returning: the aura then reads as
-- hidden, and the first return value is false.
local function ReadAura(get, ...)
    local ok, aura = pcall(get, ...)
    if not ok then return false end
    return true, aura
end

-- Whether `unit` carries a buff of `spellID` cast by the player, or nil when
-- the game keeps it secret.
local function HasMyBuff(unit, spellID)
    if not (C_UnitAuras and C_UnitAuras.GetAuraDataByIndex) then return nil end
    for i = 1, 255 do
        local readable, aura = ReadAura(C_UnitAuras.GetAuraDataByIndex, unit, i, "HELPFUL|PLAYER")
        if not readable then return nil end
        if not aura then return false end
        local id = NotSecret(aura.spellId)
        if id == nil then return nil end
        if id == spellID then return true end
    end
    return false
end

local function Health(unit)
    return NotSecret(UnitHealth(unit))
end

-- Notes a friendly spell the player just pressed, with its target's health,
-- so that the target can be looked at once the cast is over.
local function WatchCast(spellID, unit)
    local spellName = ns.SpellName(spellID)
    if not spellName or ns.SpellKind(spellName) == "heal" or ns.db.overrides[spellName] then return end
    local description = ns.SpellDescription(spellID)
    if description and ns.DescribesHeal(description) then
        Learn(spellName, "heal")
        return
    end
    if not described[spellName] and not ns.db.learned[spellName] then
        described[spellName] = true
        Log.Debug("%s: its description does not say it heals: %s", spellName, tostring(description))
    end
    if not unit then
        unit = (UnitExists("target") and UnitCanAssist("player", "target")) and "target" or "player"
    end
    local guid = NotSecret(UnitGUID(unit))
    if not guid then
        Log.Debug("%s not learned: the game hides its target here", spellName)
        return
    end
    watched[spellID] = { unit = unit, guid = guid, health = Health(unit), name = spellName, time = GetTime() }
end

local function LookAtTarget(spellID, cast)
    if NotSecret(UnitGUID(cast.unit)) ~= cast.guid then
        Log.Debug("%s not learned: its target changed", cast.name)
        return
    end
    local health = Health(cast.unit)
    if health and cast.health and health > cast.health then
        Learn(cast.name, "heal")
        return
    end
    local buffed = HasMyBuff(cast.unit, spellID)
    if buffed == nil then
        Log.Debug("%s not learned: the game hides its target's buffs here", cast.name)
    elseif buffed then
        Learn(cast.name, "blessing")
    elseif health and cast.health then
        Learn(cast.name, "heal")
    else
        Log.Debug("%s not learned: the game hides its target's health here", cast.name)
    end
end

ns.On("UNIT_SPELLCAST_SUCCEEDED", function(unit, _, spellID)
    if unit ~= "player" then return end
    spellID = NotSecret(spellID)
    local cast = spellID and watched[spellID]
    if not cast then return end
    watched[spellID] = nil
    if GetTime() - cast.time > CAST_LIFETIME then return end
    C_Timer.After(LEARN_DELAY, ns.Protect("learning " .. cast.name, function() LookAtTarget(spellID, cast) end))
end)

------------------------------------------------------------------------------
-- Action buttons
------------------------------------------------------------------------------

local function OnOffensiveAction(spellID, unit)
    unit = unit or "target"
    if fightCried then return end
    if not UnitExists(unit) or not UnitCanAttack("player", unit) or UnitIsDeadOrGhost(unit) then
        Log.Debug("Battle cry skipped: %s is not a living enemy", unit)
        return
    end
    if not ns.JustCast(spellID) then
        Log.Debug("Battle cry skipped: %s did not start (out of range, cooldown, no resource...)", tostring(ns.SpellName(spellID)))
        return
    end
    fightCried = true
    Log.Debug("Fight started by %s on %s", tostring(ns.SpellName(spellID)), tostring(ShortName(unit, true)))
    ns.Speak("battlecry", { target = ShortName(unit, true), unit = unit, hardware = true })
end

local function Helped(name)
    if not name then return end
    local now = GetTime()
    for other, time in pairs(helped) do
        if now - time > HELP_MEMORY then helped[other] = nil end
    end
    helped[name] = now
end

-- Remembers who the player just buffed or healed, who may thank them. The
-- spell may go to someone else than the unit pressed for (a macro, a click on
-- a group frame): the game names who it goes to when it sends it, which may
-- come before or after the press is handled here. Until then, or when the
-- game keeps that name secret, the unit pressed for stands in.
local function NoteHelped(spellID, unit)
    local name = ShortName(unit, true)
    if lastSent and lastSent.spellID == spellID and GetTime() - lastSent.time < 1 then
        name = lastSent.target or name
        lastSent = nil
    else
        pendingHelp = { spellID = spellID, name = name, time = GetTime() }
    end
    Helped(name)
end

ns.On("UNIT_SPELLCAST_SENT", function(unit, target, _, spellID)
    if unit ~= "player" then return end
    spellID, target = NotSecret(spellID), NotSecret(target)
    target = type(target) == "string" and target ~= "" and ShortName(target) or nil
    local pending = pendingHelp
    pendingHelp = nil
    if pending and pending.spellID == spellID and GetTime() - pending.time < 1 then
        if target and target ~= pending.name then
            if pending.name then helped[pending.name] = nil end
            Helped(target)
            Log.Debug("%s went to %s, not to %s", tostring(ns.SpellName(spellID)), target, tostring(pending.name))
        end
    else
        lastSent = { spellID = spellID, target = target, time = GetTime() }
    end
end)

local function OnFriendlyAction(spellID, unit)
    local spellName = ns.SpellName(spellID)
    if not unit then
        if UnitExists("target") and UnitCanAssist("player", "target") then
            unit = "target"
        else
            Log.Debug("%s: no friendly target", tostring(spellName))
            return
        end
    end
    if not UnitIsPlayer(unit) or UnitIsUnit(unit, "player") then
        Log.Debug("%s: the target is not another player", tostring(spellName))
        return
    end
    local kind = ns.SpellKind(spellName)
    if kind == "ignore" then
        Log.Debug("%s: set to ignore", tostring(spellName))
        return
    end
    if not ns.JustCast(spellID) then
        Log.Debug("%s did not start (out of range, cooldown, no resource...)", tostring(spellName))
        return
    end
    NoteHelped(spellID, unit)
    if kind ~= "blessing" and kind ~= "heal" then
        Log.Debug("%s: not learned yet, Barks learns it from this cast", tostring(spellName))
        return
    end
    ns.Speak(kind, {
        target = ShortName(unit, true),
        whisperTo = NotSecret(GetUnitName(unit, true)),
        unit = unit,
        hardware = true,
    })
end

local function OnUseAction(slot, unit)
    ns.Flush()
    if not ns.db then return end
    local spellID = SpellFromAction(slot)
    if not spellID then return end
    if type(unit) ~= "string" then unit = nil end
    if AUTO_ATTACKS[spellID] or ns.IsHarmful(spellID) then
        if not ns.db.enabled then return end
        if not fightCried then Log.Debug("Offensive action: %s", tostring(ns.SpellName(spellID))) end
        OnOffensiveAction(spellID, unit)
    elseif ns.IsHelpful(spellID) then
        if not ns.HasRange(spellID) then
            -- A spell that only affects the player, such as a seal: neither a
            -- blessing nor a heal for someone else. Older versions could learn
            -- one as a blessing, which is forgotten here.
            local spellName = ns.SpellName(spellID)
            if spellName and ns.db.learned[spellName] then
                ns.db.learned[spellName] = nil
                Log.Info("Forgot %s: it only affects you", spellName)
            end
            return
        end
        WatchCast(spellID, unit)
        if not ns.db.enabled then return end
        Log.Debug("Friendly action: %s", tostring(ns.SpellName(spellID)))
        OnFriendlyAction(spellID, unit)
    end
end

ns.On("PLAYER_REGEN_ENABLED", function()
    if fightCried then Log.Debug("Fight over") end
    fightCried = false
end)

------------------------------------------------------------------------------
-- Thanks: buffs cast on the player by other players
------------------------------------------------------------------------------

-- Thanks the caster of `aura`, a buff that just appeared on the player, if it
-- is another friendly player. The game only names the caster when it has a
-- unit for them (target, group, nameplate...).
local function OnBuffReceived(aura)
    if not NotSecret(aura.isHelpful) then return end
    local spellName = NotSecret(aura.name) or "(hidden)"
    local source = NotSecret(aura.sourceUnit)
    if not source then
        Log.Debug("Buff %s received, from a caster the game does not name", spellName)
        return
    end
    if UnitIsUnit(source, "player") or not UnitIsPlayer(source) or not UnitIsFriend("player", source) then return end
    local guid = NotSecret(UnitGUID(source))
    local name = NotSecret(GetUnitName(source, true))
    if not guid or not name then return end
    if not ns.db.thankGroup and (UnitInParty(source) or UnitInRaid(source)) then
        Log.Debug("Thanks skipped: %s from %s, a group member", spellName, name)
        return
    end
    local now = GetTime()
    if thanked[guid] and now - thanked[guid] < PER_PLAYER then
        Log.Debug("Thanks skipped: %s already thanked %ds ago", name, now - thanked[guid])
        return
    end
    Log.Debug("Buff %s received from %s", spellName, name)
    if ns.Speak("thanks", { target = ShortName(name), whisperTo = name, unit = "none", hardware = false }) then
        thanked[guid] = now
    end
end

-- The list `info[key]` of a UNIT_AURA event, or an empty one when the game
-- keeps it secret.
local function AuraList(info, key)
    local list = NotSecret(info[key])
    return type(list) == "table" and list or {}
end

ns.On("UNIT_AURA", function(unit, info)
    if unit ~= "player" or not ns.db or type(info) ~= "table" then return end
    local full = info.isFullUpdate
    -- A secret flag means the game hides what changed: nothing to read.
    if full ~= nil and NotSecret(full) == nil then return end
    if full then return end
    for _, aura in ipairs(AuraList(info, "addedAuras")) do
        if type(NotSecret(aura)) == "table" then OnBuffReceived(aura) end
    end
    -- A buff renewed by its caster counts too, as it did not end in between.
    if C_UnitAuras and C_UnitAuras.GetAuraDataByAuraInstanceID then
        for _, id in ipairs(AuraList(info, "updatedAuraInstanceIDs")) do
            id = NotSecret(id)
            if id then
                local readable, aura = ReadAura(C_UnitAuras.GetAuraDataByAuraInstanceID, "player", id)
                if readable and type(NotSecret(aura)) == "table" then OnBuffReceived(aura) end
            end
        end
    end
end)

------------------------------------------------------------------------------
-- Replies to thanks from players the character just helped
------------------------------------------------------------------------------

-- `how` is "say", "whisper" or "emote". A reply to a whisper is whispered.
-- Two players with Barks who helped each other answer each other's thanks
-- once, then the per-player wait stops the exchange.
local function OnThanked(how, text, sender, guid)
    text, sender, guid = NotSecret(text), NotSecret(sender), NotSecret(guid)
    if not ns.db or type(text) ~= "string" or type(sender) ~= "string" or not guid then return end
    local now = GetTime()
    local name = ShortName(sender)
    if not name or not helped[name] or now - helped[name] > HELP_MEMORY then return end
    if how == "emote" then
        if not ns.EmoteThanksMe(text) then
            Log.Debug("Emote from %s, not taken for thanks: %s", sender, text)
            return
        end
    elseif not ns.SaysThanks(text) then
        return
    end
    if welcomed[guid] and now - welcomed[guid] < PER_PLAYER then
        Log.Debug("Reply skipped: %s already answered %ds ago", sender, now - welcomed[guid])
        return
    end
    if not ns.db.enabled then return end
    Log.Debug("Thanked by %s (%s)", sender, how)
    local unit = UnitTokenFromGUID and NotSecret(UnitTokenFromGUID(guid))
    if ns.Speak("welcome", {
        target = ShortName(sender),
        whisperTo = sender,
        channel = how == "whisper" and "WHISPER" or nil,
        unit = unit or "none",
        hardware = false,
    }) then
        welcomed[guid] = now
    end
end

local function OnChat(how)
    -- The sender's GUID is the 12th argument of chat events.
    return function(text, sender, _, _, _, _, _, _, _, _, _, guid)
        OnThanked(how, text, sender, guid)
    end
end
ns.On("CHAT_MSG_SAY", OnChat("say"))
ns.On("CHAT_MSG_WHISPER", OnChat("whisper"))
ns.On("CHAT_MSG_TEXT_EMOTE", OnChat("emote"))

------------------------------------------------------------------------------
-- Actions the game refused
------------------------------------------------------------------------------

-- The game blocks some functions to addons, with a message of its own that
-- does not say which: the journal keeps it.
local function OnRefused(event)
    return function(addon, action)
        if addon == ns.ADDON_NAME then Log.Error("The game refused %s to Barks (%s)", tostring(action), event) end
    end
end
ns.On("ADDON_ACTION_FORBIDDEN", OnRefused("ADDON_ACTION_FORBIDDEN"))
ns.On("ADDON_ACTION_BLOCKED", OnRefused("ADDON_ACTION_BLOCKED"))

function ns.OnLogin()
    hooksecurefunc("UseAction", ns.Protect("action button", OnUseAction))
    ns.StartListening()
    if ns.CreateOptions then ns.CreateOptions() end
end
