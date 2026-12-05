-- Picker: chooses which line (and which emote) to use.
--
-- Lines tied to a class, race or faction ("lore" lines) and common lines are
-- drawn from separate pools: common lines are far more numerous and would
-- otherwise drown out the lore ones. The player sets how often the lore pool
-- is preferred when both have something to offer.

local _, ns = ...

local RECENT_MAX = 8
local recent = {}   -- category -> list of recently used texts

-- A small lore pool said as often as the player asked would repeat the same
-- few lines over and over: below this many lines, it is chosen less often,
-- in proportion to its size.
local LORE_FULL_POOL = 8

-- Share of references among the common lines, in percent.
local FUN_SHARE = 30

-- Returns `preferred` with the given chance (in percent), `other` otherwise;
-- whichever is not empty when the other one is.
local function Choose(preferred, other, chance)
    if #preferred == 0 then return other end
    if #other == 0 then return preferred end
    return (math.random() * 100 < chance) and preferred or other
end

local function Matches(filter, value)
    if filter == nil then return true end
    if type(filter) == "table" then
        for _, item in ipairs(filter) do
            if item == value then return true end
        end
        return false
    end
    return filter == value
end

function ns.Eligible(entry, who)
    return Matches(entry.class, who.class)
        and Matches(entry.race, who.race)
        and Matches(entry.faction, who.faction)
        and (not entry.fun or ns.db.fun)
end

local function IsLore(entry)
    return entry.class ~= nil or entry.race ~= nil or entry.faction ~= nil
end

-- A part of a line between braces names the target and can be left out:
-- "Thank you{, %t}." is said "Thank you, Arthas." or "Thank you.".
-- A line that names the target outside braces cannot be said without it.
local function NeedsTarget(entry)
    return entry.text and entry.text:gsub("%b{}", ""):find("%t", 1, true) ~= nil
end

-- Replaces %t and %n, keeping the parts between braces only when there is a
-- target to name. Names are escaped so that a "%" in them cannot be read as
-- a pattern.
function ns.Fill(text, targetName)
    local function escape(s) return (s:gsub("%%", "%%%%")) end
    local playerName = UnitName("player") or ""
    text = text:gsub("%b{}", function(part) return targetName and part:sub(2, -2) or "" end)
    text = text:gsub("%%n", escape(playerName))
    if targetName then text = text:gsub("%%t", escape(targetName)) end
    return text
end

-- Picks one entry from `pool`, avoiding the ones used recently in this
-- category as long as there is something else to choose from.
local function PickFresh(category, pool)
    local used = recent[category] or {}
    recent[category] = used
    local fresh = {}
    for _, entry in ipairs(pool) do
        local key = entry.text or entry.token
        local seen = false
        for _, old in ipairs(used) do
            if old == key then seen = true break end
        end
        if not seen then fresh[#fresh + 1] = entry end
    end
    if #fresh == 0 then fresh = pool end
    local entry = fresh[math.random(#fresh)]
    table.insert(used, 1, entry.text or entry.token)
    local keep = math.min(RECENT_MAX, math.floor(#pool / 2))
    for i = #used, keep + 1, -1 do used[i] = nil end
    return entry
end

-- Returns the text of a line for `category`, ready to send, or nil when no
-- line fits. The target is named only if the player chose so; lines that
-- cannot be said without naming it are then left out.
function ns.PickLine(category, targetName)
    if not ns.db.nameTarget then targetName = nil end
    local who = ns.Player()
    local lore, common = {}, {}
    local function Consider(entry)
        if not ns.Eligible(entry, who) then return end
        if NeedsTarget(entry) and not targetName then return end
        if IsLore(entry) then lore[#lore + 1] = entry else common[#common + 1] = entry end
    end
    for _, entry in ipairs(ns.ActiveEntries(category, "lines")) do Consider(entry) end

    local pool = Choose(lore, common, ns.db.loreRatio * math.min(1, #lore / LORE_FULL_POOL))
    if #pool == 0 then return nil end
    -- Within common lines, references keep a fixed share, so that they stay
    -- a surprise however many of them there are.
    local plain, fun = {}, {}
    for _, entry in ipairs(pool) do
        if entry.fun then fun[#fun + 1] = entry else plain[#plain + 1] = entry end
    end
    pool = Choose(fun, plain, FUN_SHARE)
    return ns.Fill(PickFresh(category, pool).text, targetName)
end

-- Returns an emote for `category`: either { token = "ROAR" } for a game
-- emote, or { text = "..." } for a written one, or nil. Game emotes always
-- face the target, as when the player types them; written emotes name it
-- only if the player chose so, like lines.
function ns.PickEmote(category, targetName)
    if not ns.db.nameTarget then targetName = nil end
    local who = ns.Player()
    local pool = {}
    for _, entry in ipairs(ns.ActiveEntries(category, "emotes")) do
        if ns.Eligible(entry, who) and (targetName or not NeedsTarget(entry)) then
            pool[#pool + 1] = entry
        end
    end
    if #pool == 0 then return nil end
    local entry = PickFresh("emote:" .. category, pool)
    if entry.token then return { token = entry.token } end
    return { text = ns.Fill(entry.text, targetName) }
end
