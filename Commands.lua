-- Slash commands: /barks

local _, ns = ...
local L = ns.L

local ALIASES = {
    battlecry = "battlecry", cry = "battlecry", cri = "battlecry",
    thanks = "thanks", thank = "thanks", merci = "thanks",
    blessing = "blessing", bless = "blessing", benediction = "blessing", ["bénédiction"] = "blessing",
    heal = "heal", healing = "heal", soin = "heal", soins = "heal",
    welcome = "welcome", politeness = "welcome", politesse = "welcome",
}

local function Category(word)
    local category = word and ALIASES[word:lower()]
    if not category then
        ns.Print(L.UNKNOWN_CATEGORY:format(word or "", table.concat(ns.CATEGORIES, ", ")))
    end
    return category
end

-- Shows a few lines of `category`, or a few emotes when the category only
-- performs emotes.
function ns.Preview(category)
    ns.Print(L.PREVIEW:format(ns.CategoryName(category)))
    local emoteOnly = ns.db.categories[category].channel == "NONE"
    local target = ns.NotSecret(UnitName("target")) or UnitName("player")
    local any = false
    for _ = 1, 5 do
        local text
        if emoteOnly then
            local emote = ns.PickEmote(category, target)
            if emote and emote.token then
                text = L.GAME_EMOTE_PREVIEW:format(L["EMOTE_" .. emote.token] or emote.token)
            elseif emote then
                text = UnitName("player") .. " " .. emote.text
            end
        else
            text = ns.PickLine(category, target)
        end
        if text then
            any = true
            DEFAULT_CHAT_FRAME:AddMessage("  |cffffffff" .. text .. "|r")
        end
    end
    if not any then ns.Print(emoteOnly and L.NO_EMOTE or L.NO_LINE) end
end

-- Reads "<category> [class=X] [race=Y] [faction=Z] [ref=yes] [token=BOW] <text>"
-- into a new reaction of `kind`.
local function Add(kind, rest)
    local word, text = rest:match("^(%S+)%s*(.*)$")
    local category = Category(word)
    if not category then return end
    local entry = {}
    while true do
        local key, value, remainder = text:match("^(%a+)=(%S+)%s*(.*)$")
        if not key then break end
        key = key:lower()
        if ns.FILTERS[key] then
            local values = {}
            for item in value:gmatch("[^,]+") do
                local token = ns.FilterValue(key, item)
                if not token then
                    ns.Print(L.UNKNOWN_FILTER:format(item, key, table.concat(ns.FILTERS[key], ", ")))
                    return
                end
                values[#values + 1] = token
            end
            entry[key] = values
        elseif key == "ref" and kind == "lines" then
            entry.fun = value:lower() ~= "no"
        elseif key == "token" and kind == "emotes" then
            entry.token = value:upper()
        else
            break
        end
        text = remainder
    end
    if not entry.token then
        if text == "" then ns.Print(L.MISSING_TEXT) return end
        entry.text = text
    end
    local problem = ns.AddReaction(category, kind, entry)
    if problem then ns.Print(problem) return end
    ns.Print(L["ADDED_" .. kind]:format(ns.CategoryName(category)))
end

local function Describe(entry)
    local filters = {}
    for _, key in ipairs(ns.FILTER_KEYS) do
        local values = ns.FilterList(entry[key])
        if #values > 0 then filters[#filters + 1] = key .. "=" .. table.concat(values, ",") end
    end
    if entry.fun then filters[#filters + 1] = "ref=yes" end
    local prefix = #filters > 0 and ("|cff888888[" .. table.concat(filters, " ") .. "]|r ") or ""
    return prefix .. (entry.token and ("token=" .. entry.token) or entry.text)
end

-- The player's own reactions of `kind`, in the order they were added.
local function Own(category, kind)
    local own = {}
    for _, item in ipairs(ns.Reactions(category, kind)) do
        if not item.builtin then own[#own + 1] = item end
    end
    return own
end

local function List(kind, word)
    local category = Category(word)
    if not category then return end
    local own = Own(category, kind)
    if #own == 0 then ns.Print(L["CUSTOM_EMPTY_" .. kind]:format(ns.CategoryName(category))) return end
    ns.Print(L["CUSTOM_LIST_" .. kind]:format(ns.CategoryName(category)))
    for i, item in ipairs(own) do
        DEFAULT_CHAT_FRAME:AddMessage(("  %d. %s"):format(i, Describe(item.entry)))
    end
end

local function Remove(kind, rest)
    local word, number = rest:match("^(%S+)%s+(%S+)")
    local category = Category(word or rest)
    if not category then return end
    local item = Own(category, kind)[tonumber(number) or 0]
    if not item then
        ns.Print(L.NO_SUCH_LINE:format(tostring(number), ns.CategoryName(category)))
        return
    end
    ns.RemoveReaction(category, kind, item)
    ns.Print(L["REMOVED_" .. kind]:format(ns.CategoryName(category)))
end

-- "/barks emote add|list|remove ...": the same commands for emotes.
local function Emote(rest)
    local sub, args = rest:match("^(%S*)%s*(.-)$")
    sub = sub:lower()
    if sub == "add" then
        Add("emotes", args)
    elseif sub == "list" then
        List("emotes", args)
    elseif sub == "remove" then
        Remove("emotes", args)
    else
        ns.Print(L.EMOTE_USAGE)
    end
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
    if not name or (kind ~= "blessing" and kind ~= "heal" and kind ~= "ignore") then
        ns.Print(L.UNKNOWN_KIND:format(kind or ""))
        return
    end
    ns.db.overrides[name] = kind
    ns.Log.Info("%s set to %s by the player", name, kind)
    ns.Print(L.SPELL_SET:format(name, L["KIND_" .. kind]))
end

local function Forget(name)
    ns.db.overrides[name] = nil
    ns.db.learned[name] = nil
    ns.Log.Info("%s forgotten by the player", name)
    ns.Print(L.SPELL_FORGOTTEN:format(name))
end

-- Shows the last entries of the journal, or clears it.
local function ShowLog(rest)
    if rest:lower() == "clear" then
        ns.Log.Clear()
        ns.Print(L.LOG_CLEARED)
        return
    end
    local count = tonumber(rest) or 20
    local entries = ns.Log.Tail(count)
    if #entries == 0 then ns.Print(L.LOG_EMPTY) return end
    ns.Print(L.LOG_HEADER:format(#entries))
    for _, entry in ipairs(entries) do DEFAULT_CHAT_FRAME:AddMessage("  |cffaaaaaa" .. entry .. "|r") end
end

local function ToggleDebug()
    ns.Log.SetDebug(not ns.Log.IsDebug())
    ns.Log.Info("Debug mode %s", ns.Log.IsDebug() and "on" or "off")
    ns.Print(ns.Log.IsDebug() and L.DEBUG_ON or L.DEBUG_OFF)
end

-- Typing a command, or running it from a macro, is a key press: lines asked
-- for this way can always be said at once.
local function Say(word)
    local category = Category(word)
    if not category then return end
    local unit = UnitExists("target") and "target" or nil
    local said = ns.Speak(category, {
        target = unit and ns.NotSecret(UnitName(unit)) or nil,
        whisperTo = unit and UnitIsPlayer(unit) and ns.NotSecret(GetUnitName(unit, true)) or nil,
        unit = unit,
        hardware = true,
        force = true,
    })
    if not said then ns.Print(ns.db.categories[category].channel == "NONE" and L.NO_EMOTE or L.NO_LINE) end
end

local function Help()
    for _, line in ipairs(L.HELP) do DEFAULT_CHAT_FRAME:AddMessage(line) end
end

local function Run(input)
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
    elseif command == "reactions" or command == "lines" then
        ns.ToggleEditor()
    elseif command == "add" then
        Add("lines", rest)
    elseif command == "list" then
        List("lines", rest)
    elseif command == "remove" then
        Remove("lines", rest)
    elseif command == "emote" then
        Emote(rest)
    elseif command == "spells" then
        Spells()
    elseif command == "learn" then
        Learn(rest)
    elseif command == "forget" and rest ~= "" then
        Forget(rest)
    elseif command == "log" then
        ShowLog(rest)
    elseif command == "debug" then
        ToggleDebug()
    else
        Help()
    end
end

SLASH_BARKS1 = "/barks"
SlashCmdList.BARKS = ns.Protect("command", Run)
