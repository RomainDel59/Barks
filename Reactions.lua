-- Reactions: the lines and emotes Barks may use.
--
-- Built-in reactions stay in the addon's files, so that the ones added by a
-- later version reach every player. What the player removes from them is
-- remembered by its text, and the player's own reactions are saved apart.
-- The picker, the editor window and the slash commands all go through here.

local _, ns = ...
local L = ns.L

ns.KINDS = { "lines", "emotes" }

ns.FILTER_KEYS = { "class", "race", "faction" }
ns.FILTERS = {
    class = { "WARRIOR", "PALADIN", "HUNTER", "ROGUE", "PRIEST", "SHAMAN", "MAGE", "WARLOCK", "DRUID" },
    race = { "Human", "Dwarf", "NightElf", "Gnome", "Draenei", "Orc", "Scourge", "Tauren", "Troll", "BloodElf" },
    faction = { "Alliance", "Horde" },
}
local ALIASES = { undead = "Scourge", forsaken = "Scourge" }

-- Game emotes a reaction may play (DoEmote tokens). They always face the
-- target, as they do when the player types them.
ns.EMOTE_TOKENS = {
    "APPLAUD", "BOW", "CHARGE", "CHEER", "CLAP", "FLEX", "GLARE", "GREET", "HAIL",
    "KNEEL", "NOD", "PRAY", "ROAR", "SALUTE", "SMILE", "THANK", "WAVE", "WELCOME",
}

-- The longest text the chat accepts.
local MAX_LENGTH = 255

local function Contains(list, value)
    for _, item in ipairs(list) do
        if item == value then return true end
    end
    return false
end

-- Finds the token of a filter value typed by the player, ignoring case;
-- nil when there is none.
function ns.FilterValue(key, value)
    local lowered = value:lower()
    if key == "race" and ALIASES[lowered] then return ALIASES[lowered] end
    for _, valid in ipairs(ns.FILTERS[key]) do
        if valid:lower() == lowered then return valid end
    end
    return nil
end

-- Name of a filter value in the player's language.
function ns.FilterName(key, value)
    return L[key:upper() .. "_" .. value] or value
end

-- The values of a filter as a list, whether it holds one value or several.
function ns.FilterList(value)
    if value == nil then return {} end
    if type(value) == "table" then return value end
    return { value }
end

-- Returns an error message when the entry cannot be saved, nil otherwise.
function ns.ValidateEntry(kind, entry)
    if entry.token == "" then
        return L.NO_EMOTE_CHOSEN
    elseif entry.token then
        if kind ~= "emotes" or not Contains(ns.EMOTE_TOKENS, entry.token) then
            return L.UNKNOWN_EMOTE:format(tostring(entry.token))
        end
    else
        local text = entry.text and strtrim(entry.text) or ""
        if text == "" then return L.EMPTY_TEXT end
        if #text > MAX_LENGTH then return L.TEXT_TOO_LONG:format(MAX_LENGTH) end
        if text:gsub("%b{}", ""):find("[{}]") then return L.UNBALANCED_BRACES end
    end
    for _, key in ipairs(ns.FILTER_KEYS) do
        for _, value in ipairs(ns.FilterList(entry[key])) do
            if not Contains(ns.FILTERS[key], value) then
                return L.UNKNOWN_FILTER:format(tostring(value), key, table.concat(ns.FILTERS[key], ", "))
            end
        end
    end
    return nil
end

-- What identifies a built-in reaction among the player's removals.
function ns.EntryKey(entry)
    return entry.token and ("token:" .. entry.token) or entry.text
end

local function Builtins(category, kind)
    if kind == "emotes" then return ns.BuiltinEmotes(category) end
    return ns.BuiltinLines(category)
end

local function Custom(category, kind)
    if kind == "emotes" then return ns.db.customEmotes[category] end
    return ns.db.custom[category]
end

-- Whether the player removed every built-in reaction of this kind, those of
-- later versions included.
function ns.BuiltinsOff(category, kind)
    return ns.db.builtinOff[category][kind] and true or false
end

-- Every reaction the player keeps, as { entry = ..., builtin = true } for a
-- built-in one or { entry = ... } for one of the player's own.
function ns.Reactions(category, kind)
    local items = {}
    if not ns.BuiltinsOff(category, kind) then
        local removed = ns.db.removed[category][kind]
        for _, entry in ipairs(Builtins(category, kind)) do
            if not removed[ns.EntryKey(entry)] then
                items[#items + 1] = { entry = entry, builtin = true }
            end
        end
    end
    for _, entry in ipairs(Custom(category, kind)) do
        items[#items + 1] = { entry = entry }
    end
    return items
end

-- The reactions the picker may use: the ones the player keeps, without the
-- built-in ones when the options turn them off.
function ns.ActiveEntries(category, kind)
    local entries = {}
    for _, item in ipairs(ns.Reactions(category, kind)) do
        if not item.builtin or ns.db.useDefaults then entries[#entries + 1] = item.entry end
    end
    return entries
end

-- Copies the fields of an entry that are saved, dropping the empty ones.
local function Clean(entry)
    local copy = { text = entry.text and strtrim(entry.text) or nil, token = entry.token }
    if copy.token then copy.text = nil end
    for _, key in ipairs(ns.FILTER_KEYS) do
        local values = ns.FilterList(entry[key])
        if #values == 1 then
            copy[key] = values[1]
        elseif #values > 1 then
            copy[key] = { unpack(values) }
        end
    end
    if entry.fun and not copy.token then copy.fun = true end
    return copy
end

-- Adds one of the player's own reactions. Returns an error message, or nil.
function ns.AddReaction(category, kind, entry)
    local problem = ns.ValidateEntry(kind, entry)
    if problem then return problem end
    local saved = Clean(entry)
    table.insert(Custom(category, kind), saved)
    ns.Log.Info("Added to %s %s: %s", category, kind, ns.EntryKey(saved))
    return nil
end

-- Where one of the player's own reactions is now. Found by the entry itself,
-- since removing another reaction moves the ones after it.
local function IndexOf(category, kind, item)
    local list = Custom(category, kind)
    for index, entry in ipairs(list) do
        if entry == item.entry then return index end
    end
    return nil
end

-- Removes a reaction listed by ns.Reactions.
function ns.RemoveReaction(category, kind, item)
    if item.builtin then
        ns.db.removed[category][kind][ns.EntryKey(item.entry)] = true
    else
        local index = IndexOf(category, kind, item)
        if index then table.remove(Custom(category, kind), index) end
    end
    ns.Log.Info("Removed from %s %s (%s): %s", category, kind, item.builtin and "built-in" or "own", ns.EntryKey(item.entry))
end

-- Replaces a reaction listed by ns.Reactions. A changed built-in reaction
-- becomes one of the player's own. Returns an error message, or nil.
function ns.UpdateReaction(category, kind, item, entry)
    local problem = ns.ValidateEntry(kind, entry)
    if problem then return problem end
    ns.Log.Info("Changed in %s %s: %s", category, kind, ns.EntryKey(item.entry))
    if item.builtin then
        ns.RemoveReaction(category, kind, item)
        table.insert(Custom(category, kind), Clean(entry))
    else
        local index = IndexOf(category, kind, item)
        if index then
            Custom(category, kind)[index] = Clean(entry)
        else
            table.insert(Custom(category, kind), Clean(entry))
        end
    end
    return nil
end

-- Brings back every built-in reaction of this kind.
function ns.RestoreBuiltins(category, kind)
    wipe(ns.db.removed[category][kind])
    ns.db.builtinOff[category][kind] = false
    ns.Log.Info("Built-in %s %s restored", category, kind)
end

-- Removes every built-in reaction of this kind, those of later versions too.
function ns.RemoveBuiltins(category, kind)
    ns.db.builtinOff[category][kind] = true
    ns.Log.Info("Built-in %s %s removed", category, kind)
end
