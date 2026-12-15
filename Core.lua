-- Core: saved settings, event dispatch, and thin wrappers around the game API
-- so the rest of the addon works whether the client exposes the modern
-- C_Spell / C_ChatInfo namespaces or only the older global functions.

local addonName, ns = ...
local L = ns.L

ns.ADDON_NAME = addonName

ns.CATEGORIES = { "battlecry", "thanks", "blessing", "heal", "welcome" }

-- Channels each category may use. Whispering only makes sense when there is a
-- player to whisper to, so battle cries cannot be whispered. "NONE" leaves the
-- line out: the character only performs an emote.
ns.CHANNELS = {
    battlecry = { "SAY", "YELL", "NONE" },
    thanks = { "SAY", "WHISPER", "NONE" },
    blessing = { "SAY", "WHISPER", "NONE" },
    heal = { "SAY", "WHISPER", "NONE" },
    welcome = { "SAY", "WHISPER", "NONE" },
}

local DEFAULTS = {
    enabled = true,
    useDefaults = true,
    fun = true,
    nameTarget = true,   -- say the target's name in lines; emotes always name it
    loreRatio = 60,      -- percent
    thankGroup = false,
    categories = {
        battlecry = { enabled = true, chance = 10, channel = "SAY", emote = false, cooldown = 60 },
        thanks = { enabled = true, chance = 100, channel = "SAY", emote = false, cooldown = 10 },
        blessing = { enabled = true, chance = 50, channel = "SAY", emote = false, cooldown = 30 },
        heal = { enabled = true, chance = 20, channel = "SAY", emote = false, cooldown = 30 },
        welcome = { enabled = true, chance = 100, channel = "SAY", emote = false, cooldown = 10 },
    },
    custom = { battlecry = {}, thanks = {}, blessing = {}, heal = {}, welcome = {} },        -- the player's own lines
    customEmotes = { battlecry = {}, thanks = {}, blessing = {}, heal = {}, welcome = {} },  -- the player's own emotes
    -- Built-in reactions the player removed, by text (or "token:" .. token)
    removed = {
        battlecry = { lines = {}, emotes = {} }, thanks = { lines = {}, emotes = {} },
        blessing = { lines = {}, emotes = {} }, heal = { lines = {}, emotes = {} },
        welcome = { lines = {}, emotes = {} },
    },
    -- Kinds whose built-in reactions the player removed altogether, later ones included
    builtinOff = {
        battlecry = { lines = false, emotes = false }, thanks = { lines = false, emotes = false },
        blessing = { lines = false, emotes = false }, heal = { lines = false, emotes = false },
        welcome = { lines = false, emotes = false },
    },
    window = {},         -- position and size of the reactions window
    log = {},            -- the journal kept by Log.lua
    learned = {},        -- spell name -> "blessing" | "heal", learned from the player's casts
    overrides = {},      -- spell name -> "blessing" | "heal" | "ignore", set by the player
}

-- Fills in every missing key of `target` from `defaults`, recursively, without
-- touching the values the player already has.
local function ApplyDefaults(target, defaults)
    for key, value in pairs(defaults) do
        if type(value) == "table" then
            if type(target[key]) ~= "table" then target[key] = {} end
            ApplyDefaults(target[key], value)
        elseif target[key] == nil then
            target[key] = value
        end
    end
end

-- In combat or in instances, the game may hand addons a value as a secret:
-- reading, comparing or joining it raises an error. A secret reads as nil, so
-- that callers skip it as they skip a missing value.
function ns.NotSecret(value)
    if issecretvalue and issecretvalue(value) then return nil end
    return value
end

function ns.Print(message)
    DEFAULT_CHAT_FRAME:AddMessage("|cffe6b85cBarks|r: " .. tostring(message))
end

function ns.CategoryName(category)
    return L["CAT_" .. category] or category
end

-- The player's class, race and faction, as the tokens used by line filters
-- (for example "PALADIN", "NightElf", "Alliance").
function ns.Player()
    if not ns.who then
        local _, class = UnitClass("player")
        local _, race = UnitRace("player")
        local faction = UnitFactionGroup("player")
        ns.who = { class = class, race = race, faction = faction }
    end
    return ns.who
end

------------------------------------------------------------------------------
-- Spell API wrappers
------------------------------------------------------------------------------

function ns.SpellName(spellID)
    if C_Spell and C_Spell.GetSpellName then return C_Spell.GetSpellName(spellID) end
    return (GetSpellInfo(spellID))
end

-- Wrappers below read what the game says about the player's spells. In
-- combat, the game may keep any of it secret: a secret answer reads as nil,
-- the same as a client that does not know.
local NotSecret = ns.NotSecret

-- Whether the game says yes: a true answer that is not secret.
local function Yes(answer)
    return NotSecret(answer) and true or false
end

function ns.IsHelpful(spellID)
    if C_Spell and C_Spell.IsSpellHelpful then return Yes(C_Spell.IsSpellHelpful(spellID)) end
    local name = ns.SpellName(spellID)
    return name and IsHelpfulSpell and Yes(IsHelpfulSpell(name)) or false
end

function ns.IsHarmful(spellID)
    if C_Spell and C_Spell.IsSpellHarmful then return Yes(C_Spell.IsSpellHarmful(spellID)) end
    local name = ns.SpellName(spellID)
    return name and IsHarmfulSpell and Yes(IsHarmfulSpell(name)) or false
end

-- Whether the spell can be cast on someone else: spells that only affect
-- the caster, such as seals, have no range. True when the client cannot tell.
function ns.HasRange(spellID)
    local hasRange = (C_Spell and C_Spell.SpellHasRange) or SpellHasRange
    if not hasRange then return true end
    local ok, result = pcall(hasRange, spellID)
    if not ok then return true end
    result = NotSecret(result)
    if result == nil then return true end
    return result and true or false
end

-- The spell's description, as its tooltip shows it, or nil.
function ns.SpellDescription(spellID)
    local describe = (C_Spell and C_Spell.GetSpellDescription) or GetSpellDescription
    if not describe then return nil end
    local ok, text = pcall(describe, spellID)
    text = ok and NotSecret(text) or nil
    if type(text) ~= "string" or text == "" then return nil end
    return text
end

function ns.IsCurrent(spellID)
    if C_Spell and C_Spell.IsCurrentSpell then return Yes(C_Spell.IsCurrentSpell(spellID)) end
    return IsCurrentSpell and Yes(IsCurrentSpell(spellID)) or false
end

-- Returns the start time and duration of the spell's cooldown (or of the
-- global cooldown it triggered), or nil when the game keeps them secret.
function ns.Cooldown(spellID)
    local start, duration
    if C_Spell and C_Spell.GetSpellCooldown then
        local info = C_Spell.GetSpellCooldown(spellID)
        if not info then return 0, 0 end
        start, duration = info.startTime, info.duration
    else
        start, duration = GetSpellCooldown(spellID)
    end
    if (start ~= nil and NotSecret(start) == nil) or (duration ~= nil and NotSecret(duration) == nil) then
        return nil
    end
    return start or 0, duration or 0
end

-- Whether pressing a button for this spell has just started it: it is being
-- cast, it is queued or toggled on, or its cooldown started this instant.
-- A press that failed (out of range, not enough mana, still on cooldown)
-- matches none of these. When the game keeps the answer secret, the spell
-- counts as not started, so that nothing is said for a cast that failed.
function ns.JustCast(spellID)
    if ns.IsCurrent(spellID) then return true end
    local name = ns.SpellName(spellID)
    if name then
        local casting = NotSecret(UnitCastingInfo("player"))
        local channeling = NotSecret(UnitChannelInfo("player"))
        if casting == name or channeling == name then return true end
    end
    local start, duration = ns.Cooldown(spellID)
    if not start then return false end
    return duration > 0 and (GetTime() - start) < 0.3
end

-- What the player's spell is, for Barks: "blessing", "heal", "ignore", or nil
-- when it does not know yet. A choice made by the player wins over what
-- Barks learned by itself.
function ns.SpellKind(name)
    if not name then return nil end
    return ns.db.overrides[name] or ns.db.learned[name]
end

------------------------------------------------------------------------------
-- Events
------------------------------------------------------------------------------

local handlers = {}   -- event -> list of handlers
ns.handlers = handlers

-- Every handler runs protected, so that an error is logged and does not keep
-- the other handlers of the event from running.
local events = CreateFrame("Frame")
events:SetScript("OnEvent", function(_, event, ...)
    for _, handler in ipairs(handlers[event] or {}) do
        ns.SafeCall("event " .. event, handler, ...)
    end
end)

function ns.On(event, handler)
    if not handlers[event] then
        -- An event the client does not know is logged instead of breaking the addon.
        if not pcall(events.RegisterEvent, events, event) then
            ns.Log.Warn("Event %s is not available on this client", event)
            return
        end
        handlers[event] = {}
    end
    table.insert(handlers[event], handler)
end

local function AddonVersion()
    local get = (C_AddOns and C_AddOns.GetAddOnMetadata) or GetAddOnMetadata
    return get and get(addonName, "Version") or "?"
end

ns.On("ADDON_LOADED", function(name)
    if name ~= addonName then return end
    BarksDB = BarksDB or {}
    ApplyDefaults(BarksDB, DEFAULTS)
    ns.db = BarksDB
    ns.Log.Attach(BarksDB.log)
    local version, build, _, interface = GetBuildInfo()
    ns.Log.Info("Barks %s loaded: client %s (build %s, interface %s), locale %s",
        AddonVersion(), tostring(version), tostring(build), tostring(interface), GetLocale())
    if ns.OnLoaded then ns.OnLoaded() end
end)

ns.On("PLAYER_LOGIN", function()
    ns.who = nil
    local who = ns.Player()
    ns.Log.Info("Logged in as %s %s (%s); enabled: %s, name target: %s, references: %s, built-in reactions: %s",
        tostring(who.race), tostring(who.class), tostring(who.faction), tostring(ns.db.enabled),
        tostring(ns.db.nameTarget), tostring(ns.db.fun), tostring(ns.db.useDefaults))
    if ns.OnLogin then ns.OnLogin() end
end)
