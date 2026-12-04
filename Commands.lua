-- Slash commands: /barks

local _, ns = ...
local L = ns.L

local ALIASES = {
    battlecry = "battlecry", cry = "battlecry", cri = "battlecry",
    thanks = "thanks", thank = "thanks", merci = "thanks",
    blessing = "blessing", bless = "blessing", benediction = "blessing", ["bénédiction"] = "blessing",
    heal = "heal", healing = "heal", soin = "heal", soins = "heal",
}

local VALID = {
    class = { "WARRIOR", "PALADIN", "HUNTER", "ROGUE", "PRIEST", "SHAMAN", "MAGE", "WARLOCK", "DRUID" },
    race = { "Human", "Dwarf", "NightElf", "Gnome", "Orc", "Scourge", "Tauren", "Troll", "BloodElf", "Draenei" },
    faction = { "Alliance", "Horde" },
}
local RACE_ALIASES = { undead = "Scourge", forsaken = "Scourge", nightelf = "NightElf", bloodelf = "BloodElf" }

local function Category(word)
    local category = word and ALIASES[word:lower()]
    if not category then
        ns.Print(L.UNKNOWN_CATEGORY:format(word or "", table.concat(ns.CATEGORIES, ", ")))
    end
    return category
end

-- Finds the canonical token for a filter value, ignoring case.
local function FilterValue(key, value)
    local lowered = value:lower()
    if key == "race" and RACE_ALIASES[lowered] then return RACE_ALIASES[lowered] end
    for _, valid in ipairs(VALID[key]) do
        if valid:lower() == lowered then return valid end
    end
    ns.Print(L.UNKNOWN_FILTER:format(value, key, table.concat(VALID[key], ", ")))
    return nil
end

function ns.Preview(category)
    ns.Print(L.PREVIEW:format(ns.CategoryName(category)))
    local any = false
    for _ = 1, 5 do
        local text = ns.PickLine(category, UnitName("target") or UnitName("player"))
        if text then
            any = true
            DEFAULT_CHAT_FRAME:AddMessage("  |cffffffff" .. text .. "|r")
        end
    end
    if not any then ns.Print(L.NO_LINE) end
end

local function Add(rest)
    local word, text = rest:match("^(%S+)%s*(.*)$")
    local category = Category(word)
    if not category then return end
    local entry = {}
    while true do
        local key, value, remainder = text:match("^(%a+)=(%S+)%s*(.*)$")
        if not key or not VALID[key:lower()] then break end
        key = key:lower()
        local values = {}
        for item in value:gmatch("[^,]+") do
            local token = FilterValue(key, item)
            if not token then return end
            values[#values + 1] = token
        end
        entry[key] = (#values == 1) and values[1] or values
        text = remainder
    end
    if text == "" then ns.Print(L.MISSING_TEXT) return end
    entry.text = text
    table.insert(ns.db.custom[category], entry)
    ns.Print(L.ADDED:format(ns.CategoryName(category)))
end

local function Describe(entry)
    local filters = {}
    for _, key in ipairs({ "class", "race", "faction" }) do
        local value = entry[key]
        if value then
            filters[#filters + 1] = key .. "=" .. (type(value) == "table" and table.concat(value, ",") or value)
        end
    end
    local prefix = #filters > 0 and ("|cff888888[" .. table.concat(filters, " ") .. "]|r ") or ""
    return prefix .. entry.text
end

local function List(word)
    local category = Category(word)
    if not category then return end
    local lines = ns.db.custom[category]
    if #lines == 0 then ns.Print(L.CUSTOM_EMPTY:format(ns.CategoryName(category))) return end
    ns.Print(L.CUSTOM_LIST:format(ns.CategoryName(category)))
    for i, entry in ipairs(lines) do
        DEFAULT_CHAT_FRAME:AddMessage(("  %d. %s"):format(i, Describe(entry)))
    end
end

local function Remove(rest)
    local word, number = rest:match("^(%S+)%s+(%S+)")
    local category = Category(word or rest)
    if not category then return end
    local index = tonumber(number)
    local lines = ns.db.custom[category]
    if not index or not lines[index] then
        ns.Print(L.NO_SUCH_LINE:format(tostring(number), ns.CategoryName(category)))
        return
    end
    table.remove(lines, index)
    ns.Print(L.REMOVED:format(ns.CategoryName(category)))
end

local function Spells()
    local names = {}
    for name in pairs(ns.db.learned) do names[name] = true end
    for name in pairs(ns.db.overrides) do names[name] = true end
    local sorted = {}
    for name in pairs(names) do sorted[#sorted + 1] = name end
    if #sorted == 0 then ns.Print(L.SPELLS_EMPTY) return end
    table.sort(sorted)
    ns.Print(L.SPELLS_HEADER)
    for _, name in ipairs(sorted) do
        local override = ns.db.overrides[name]
        local kind = override or ns.db.learned[name]
        local how = override and L.SPELL_SET_SUFFIX or L.SPELL_LEARNED_SUFFIX
        DEFAULT_CHAT_FRAME:AddMessage(("  %s: %s |cff888888(%s)|r"):format(name, L["KIND_" .. kind] or kind, how))
    end
end

local function Learn(rest)
    local kind, name = rest:match("^(%S+)%s+(.+)$")
    kind = kind and kind:lower()
    if kind ~= "blessing" and kind ~= "heal" and kind ~= "ignore" then
        ns.Print(L.UNKNOWN_KIND:format(kind or ""))
        return
    end
    ns.db.overrides[name] = kind
    ns.Print(L.SPELL_SET:format(name, L["KIND_" .. kind]))
end

local function Forget(name)
    ns.db.overrides[name] = nil
    ns.db.learned[name] = nil
    ns.Print(L.SPELL_FORGOTTEN:format(name))
end

-- Typing a command, or running it from a macro, is a key press: lines asked
-- for this way can always be said at once.
local function Say(word)
    local category = Category(word)
    if not category then return end
    local unit = UnitExists("target") and "target" or nil
    local said = ns.Speak(category, {
        target = unit and UnitName(unit) or nil,
        whisperTo = unit and UnitIsPlayer(unit) and GetUnitName(unit, true) or nil,
        unit = unit,
        hardware = true,
        force = true,
    })
    if not said then ns.Print(L.NO_LINE) end
end

local function Help()
    for _, line in ipairs(L.HELP) do DEFAULT_CHAT_FRAME:AddMessage(line) end
end

SLASH_BARKS1 = "/barks"
SlashCmdList.BARKS = function(input)
    input = strtrim(input or "")
    local command, rest = input:match("^(%S*)%s*(.-)$")
    command = command:lower()
    if command == "" then
        ns.OpenOptions()
    elseif command == "on" or command == "off" then
        ns.db.enabled = (command == "on")
        ns.Print(ns.db.enabled and L.ENABLED or L.DISABLED)
    elseif command == "test" then
        local category = Category(rest)
        if category then ns.Preview(category) end
    elseif command == "say" then
        Say(rest)
    elseif command == "add" then
        Add(rest)
    elseif command == "list" then
        List(rest)
    elseif command == "remove" then
        Remove(rest)
    elseif command == "spells" then
        Spells()
    elseif command == "learn" then
        Learn(rest)
    elseif command == "forget" and rest ~= "" then
        Forget(rest)
    else
        Help()
    end
end
