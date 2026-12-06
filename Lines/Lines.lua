-- Registry of the built-in lines.
--
-- Each language file calls ns.RegisterLines(locale, data). For every category,
-- `data` holds:
--   common = { "text", ... }   lines anyone may say
--   fun    = { "text", ... }   pop-culture references, which the player can turn off
--   { class = "PALADIN", "text", ... }                    lines for one class
--   { race = "NightElf", "text", ... }                    lines for one race
--   { class = "PRIEST", race = { "Human", "Dwarf" }, ... } both must match
--   { faction = "Horde", "text", ... }                    lines for one faction
-- `class`, `race` and `faction` take a single token or a list of tokens.
--   { class = "PALADIN", fun = true, "text", ... }        references for one class
--
-- data.emotes has the same shape. In it, a `tokens` list names built-in
-- emotes (as used by DoEmote, for example "ROAR"), and plain strings are
-- custom emotes, written after the character's name ("raises a weapon.").
--
-- In any text, %t stands for the target's name and %n for the player's name.
-- In a line, the part that names the target goes between braces, so that the
-- line can still be said when the player chose not to name the target:
-- "Thank you{, %t}." is said "Thank you, Arthas." or "Thank you.". What is
-- left must read as a whole sentence; a line that cannot do without the name
-- keeps %t outside braces, and is left out when the target is not named.
-- Written emotes follow the same rule. Game emotes (tokens) always face the
-- target, as they do when the player types them.
--
-- Two lists tell Barks when another player thanks the character:
--   thankWords  = { "thanks", ... }     words of thanks, in lower case, found
--                                       as whole words in /say or whispers
--   thankEmotes = { "thanks you", ... } what the game writes, in lower case,
--                                       when a player uses /thank or /bow
--                                       on you
-- Every language loaded adds its own, so that thanks written in English are
-- also understood on a client in another language.
--
--   healWords = { "%f[%a]heals?%f[%A]", ... }  Lua patterns, in lower case,
--                                             that find a heal in the
--                                             description of a spell
-- The game hides the health of players from addons, so a spell is known to
-- heal by what its description says.

local _, ns = ...

ns.lineData = {}

function ns.RegisterLines(locale, data)
    ns.lineData[locale] = data
end

local function Copy(group, entry)
    entry.class = group.class
    entry.race = group.race
    entry.faction = group.faction
    entry.fun = group.fun
    return entry
end

-- Turns one category of a language file into a flat list of entries:
-- { text = "...", class = ..., race = ..., faction = ..., fun = true }
-- or, for built-in emotes, { token = "ROAR", ... }.
local function Flatten(category)
    local entries = {}
    if not category then return entries end
    for _, text in ipairs(category.common or {}) do
        entries[#entries + 1] = { text = text }
    end
    for _, text in ipairs(category.fun or {}) do
        entries[#entries + 1] = { text = text, fun = true }
    end
    for _, token in ipairs(category.tokens or {}) do
        entries[#entries + 1] = { token = token }
    end
    for _, group in ipairs(category) do
        for _, text in ipairs(group) do
            entries[#entries + 1] = Copy(group, { text = text })
        end
        for _, token in ipairs(group.tokens or {}) do
            entries[#entries + 1] = Copy(group, { token = token })
        end
    end
    return entries
end

local cache = {}

local function ActiveData()
    return ns.lineData[GetLocale()] or ns.lineData.enUS
end

function ns.BuiltinLines(category)
    local key = "lines:" .. category
    if not cache[key] then cache[key] = Flatten(ActiveData()[category]) end
    return cache[key]
end

function ns.BuiltinEmotes(category)
    local key = "emotes:" .. category
    if not cache[key] then
        local emotes = ActiveData().emotes or {}
        cache[key] = Flatten(emotes[category])
    end
    return cache[key]
end

local function Collect(key)
    local found = {}
    for _, data in pairs(ns.lineData) do
        for _, item in ipairs(data[key] or {}) do found[#found + 1] = item end
    end
    return found
end

local thankWords

-- Whether `text`, said or whispered, holds a word of thanks.
function ns.SaysThanks(text)
    if not thankWords then
        thankWords = {}
        for _, word in ipairs(Collect("thankWords")) do thankWords[word] = true end
    end
    for word in text:lower():gmatch("%w+") do
        if thankWords[word] then return true end
    end
    return false
end

-- Whether `text`, the description of a spell, says that it heals.
function ns.DescribesHeal(text)
    text = text:lower()
    for _, pattern in ipairs(Collect("healWords")) do
        if text:find(pattern) then return true end
    end
    return false
end

-- Whether `text`, an emote of the game, thanks the player.
function ns.EmoteThanksMe(text)
    text = text:lower()
    for _, phrase in ipairs(Collect("thankEmotes")) do
        if text:find(phrase, 1, true) then return true end
    end
    return false
end
