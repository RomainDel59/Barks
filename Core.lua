-- Core: saved settings, event dispatch, and thin wrappers around the game API
-- so the rest of the addon works whether the client exposes the modern
-- C_Spell / C_ChatInfo namespaces or only the older global functions.

local addonName, ns = ...
local L = ns.L

ns.CATEGORIES = { "battlecry", "thanks", "blessing", "heal" }

-- Channels each category may use. Whispering only makes sense when there is a
-- player to whisper to, so battle cries cannot be whispered.
ns.CHANNELS = {
    battlecry = { "SAY", "YELL" },
    thanks = { "WHISPER", "SAY" },
    blessing = { "SAY", "WHISPER" },
    heal = { "SAY", "WHISPER" },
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
        thanks = { enabled = true, chance = 100, channel = "WHISPER", emote = false, cooldown = 10 },
        blessing = { enabled = true, chance = 50, channel = "SAY", emote = false, cooldown = 30 },
        heal = { enabled = true, chance = 20, channel = "SAY", emote = false, cooldown = 30 },
    },
    custom = { battlecry = {}, thanks = {}, blessing = {}, heal = {} },          -- the player's own lines
    customEmotes = { battlecry = {}, thanks = {}, blessing = {}, heal = {} },    -- the player's own emotes
    -- Built-in reactions the player removed, by text (or "token:" .. token)
    removed = {
        battlecry = { lines = {}, emotes = {} }, thanks = { lines = {}, emotes = {} },
        blessing = { lines = {}, emotes = {} }, heal = { lines = {}, emotes = {} },
    },
    -- Kinds whose built-in reactions the player removed altogether, later ones included
    builtinOff = {
        battlecry = { lines = false, emotes = false }, thanks = { lines = false, emotes = false },
        blessing = { lines = false, emotes = false }, heal = { lines = false, emotes = false },
    },
    window = {},         -- position and size of the reactions window
    learned = {},        -- spell name -> "blessing" | "heal", learned from the combat log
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

function ns.IsHelpful(spellID)
    if C_Spell and C_Spell.IsSpellHelpful then return C_Spell.IsSpellHelpful(spellID) and true or false end
    local name = ns.SpellName(spellID)
    return name and IsHelpfulSpell and IsHelpfulSpell(name) and true or false
end

function ns.IsHarmful(spellID)
    if C_Spell and C_Spell.IsSpellHarmful then return C_Spell.IsSpellHarmful(spellID) and true or false end
    local name = ns.SpellName(spellID)
    return name and IsHarmfulSpell and IsHarmfulSpell(name) and true or false
end

function ns.IsCurrent(spellID)
    if C_Spell and C_Spell.IsCurrentSpell then return C_Spell.IsCurrentSpell(spellID) and true or false end
    return IsCurrentSpell and IsCurrentSpell(spellID) and true or false
end

-- Returns the start time and duration of the spell's cooldown (or of the
-- global cooldown it triggered).
function ns.Cooldown(spellID)
    if C_Spell and C_Spell.GetSpellCooldown then
        local info = C_Spell.GetSpellCooldown(spellID)
        if info then return info.startTime or 0, info.duration or 0 end
        return 0, 0
    end
    local start, duration = GetSpellCooldown(spellID)
    return start or 0, duration or 0
end

-- Whether pressing a button for this spell has just started it: it is being
-- cast, it is queued or toggled on, or its cooldown started this instant.
-- A press that failed (out of range, not enough mana, still on cooldown)
-- matches none of these.
function ns.JustCast(spellID)
    if ns.IsCurrent(spellID) then return true end
    local name = ns.SpellName(spellID)
    if name then
        local casting = UnitCastingInfo("player")
        local channeling = UnitChannelInfo("player")
        if casting == name or channeling == name then return true end
    end
    local start, duration = ns.Cooldown(spellID)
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

local handlers = {}
ns.handlers = handlers

local events = CreateFrame("Frame")
events:SetScript("OnEvent", function(_, event, ...)
    local handler = handlers[event]
    if handler then handler(...) end
end)

function ns.On(event, handler)
    if handlers[event] then
        local previous = handlers[event]
        handlers[event] = function(...) previous(...); handler(...) end
    else
        handlers[event] = handler
        events:RegisterEvent(event)
    end
end

ns.On("ADDON_LOADED", function(name)
    if name ~= addonName then return end
    BarksDB = BarksDB or {}
    ApplyDefaults(BarksDB, DEFAULTS)
    ns.db = BarksDB
    if ns.OnLoaded then ns.OnLoaded() end
end)

ns.On("PLAYER_LOGIN", function()
    ns.who = nil
    if ns.OnLogin then ns.OnLogin() end
end)
