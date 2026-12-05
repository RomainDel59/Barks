-- Log: a journal of what Barks does, for players and for bug reports.
--
-- Entries are kept in the saved variables (BarksDB.log), so that they can be
-- read in the game with /barks log, or outside it after a /reload or a logout,
-- in WTF/Account/<account>/SavedVariables/Barks.lua. The log is a bounded
-- ring: the oldest entries are dropped first.
--
-- Errors, warnings and notable events are always kept. Debug entries, which
-- explain every decision (why a line was said or not), are only kept, and
-- shown in the chat, while the debug mode is on (/barks debug).

local _, ns = ...
local L = ns.L

local Log = {}
ns.Log = Log

local MAX_ENTRIES = 2000
local TRIM_CHUNK = 200   -- the ring may exceed its size by this much before trimming
local CHAT_COLORS = { DEBUG = "888888", WARN = "ffd200", ERROR = "ff4040" }

local pending = {}   -- entries written before the saved variables are loaded
local storage        -- BarksDB.log, once loaded
local session = 0

-- Formats like string.format, but a wrong format never hides the message.
local function Format(message, ...)
    if select("#", ...) == 0 then return tostring(message) end
    local args = { ... }
    for i = 1, select("#", ...) do
        if args[i] == nil then args[i] = "nil" end
    end
    local ok, text = pcall(string.format, message, unpack(args, 1, select("#", ...)))
    if ok then return text end
    local parts = { tostring(message) }
    for i = 1, select("#", ...) do parts[#parts + 1] = tostring(args[i]) end
    return table.concat(parts, " | ")
end

local function Store(entry)
    if not storage then
        pending[#pending + 1] = entry
        return
    end
    local entries = storage.entries
    entries[#entries + 1] = entry
    if #entries > MAX_ENTRIES + TRIM_CHUNK then
        local kept = {}
        for i = #entries - MAX_ENTRIES + 1, #entries do kept[#kept + 1] = entries[i] end
        storage.entries = kept
    end
end

local function Write(level, message, ...)
    if level == "DEBUG" and not Log.IsDebug() then return end
    local text = Format(message, ...)
    Store(("%s #%d %s %s"):format(date("%Y-%m-%d %H:%M:%S"), session, level, text))
    local color = CHAT_COLORS[level]
    if color and DEFAULT_CHAT_FRAME then
        local firstLine = text:match("^[^\n]*")
        if level == "ERROR" then firstLine = firstLine .. " " .. L.SEE_LOG end
        DEFAULT_CHAT_FRAME:AddMessage(("|cff%sBarks %s|r: %s"):format(color, level:lower(), firstLine))
    end
end

-- Attaches the saved ring, once the saved variables are loaded.
function Log.Attach(saved)
    saved.entries = saved.entries or {}
    saved.session = (saved.session or 0) + 1
    session = saved.session
    storage = saved
    for _, entry in ipairs(pending) do Store(entry) end
    pending = {}
end

function Log.SetDebug(enabled)
    if storage then storage.debug = enabled and true or nil end
end

function Log.IsDebug()
    return storage and storage.debug or false
end

function Log.Clear()
    if storage then storage.entries = {} end
end

-- Returns the last `count` entries, oldest first.
function Log.Tail(count)
    local entries = storage and storage.entries or pending
    local result = {}
    for i = math.max(1, #entries - count + 1), #entries do result[#result + 1] = entries[i] end
    return result
end

function Log.Debug(message, ...) Write("DEBUG", message, ...) end
function Log.Info(message, ...) Write("INFO", message, ...) end
function Log.Warn(message, ...) Write("WARN", message, ...) end
function Log.Error(message, ...) Write("ERROR", message, ...) end

------------------------------------------------------------------------------
-- Protected calls
------------------------------------------------------------------------------

local failures = {}   -- "context|first line" -> occurrences

-- An error is logged in full the first time, then counted, so that one that
-- repeats on every event does not flood the log or the chat.
local function Report(context, message)
    local key = context .. "|" .. (message:match("^[^\n]*") or "")
    local count = (failures[key] or 0) + 1
    failures[key] = count
    if count == 1 then
        Log.Error("%s failed: %s", context, message)
    elseif count % 100 == 0 then
        Log.Error("%s failed %d times (last: %s)", context, count, message:match("^[^\n]*"))
    end
end

-- Runs fn(...) protected: an error is logged with its call stack instead of
-- interrupting the game. Running protected keeps the key press or click the
-- call comes from, so lines can still be said at once.
function ns.SafeCall(context, fn, ...)
    local args, count = { ... }, select("#", ...)
    local ok, result = xpcall(function() return fn(unpack(args, 1, count)) end, function(err)
        return tostring(err) .. "\n" .. (debugstack and debugstack(2, 12, 0) or "")
    end)
    if not ok then
        Report(context, result)
        return nil
    end
    return result
end

-- Returns a protected version of fn, for scripts and hooks.
function ns.Protect(context, fn)
    return function(...) return ns.SafeCall(context, fn, ...) end
end
