-- Speech: sends lines and emotes to the chat.
--
-- Outside instances, the game only lets an addon /say or /yell from inside a
-- key press or a mouse click made by the player (a "hardware event").
-- Battle cries, blessings and heals come from the player's own button presses,
-- so they are sent at once. Thanks are a reaction to someone else's spell:
-- whispers go out at once, as whispers are not restricted, while /say waits in
-- a queue for the player's next key press or click, and is dropped if none
-- comes soon enough, so that a thank-you never arrives a minute late.

local _, ns = ...
local L = ns.L

local QUEUE_LIFETIME = 6  -- seconds a queued message waits for a key press
local queue = {}
local lastSpoken = {}     -- category -> time of the last line

local function SendChat(text, channel, target)
    if C_ChatInfo and C_ChatInfo.SendChatMessage then
        C_ChatInfo.SendChatMessage(text, channel, nil, target)
    else
        SendChatMessage(text, channel, nil, target)
    end
end

local function Perform(message)
    if message.token then
        DoEmote(message.token, message.unit or "none")
    elseif message.channel then
        SendChat(message.text, message.channel, message.target)
    end
end

-- Whether a message has to wait for a key press to be allowed.
local function NeedsHardware(message)
    if message.channel == "WHISPER" then return false end
    return not IsInInstance()
end

-- Sends `messages` now if allowed, otherwise queues them for the next key
-- press. `hardware` is true when the caller runs inside a key press or click.
function ns.Deliver(messages, hardware)
    local expires = GetTime() + QUEUE_LIFETIME
    for _, message in ipairs(messages) do
        if hardware or not NeedsHardware(message) then
            Perform(message)
        else
            message.expires = expires
            queue[#queue + 1] = message
        end
    end
end

-- Sends whatever is waiting. Must only be called from a key press or click.
function ns.Flush()
    if #queue == 0 then return end
    local now = GetTime()
    local pending = queue
    queue = {}
    for _, message in ipairs(pending) do
        if message.expires > now then Perform(message) end
    end
end

-- Speaks a line of `category`, if the dice and the cooldown allow it.
-- context fields:
--   target    name to put in place of %t
--   whisperTo full name to whisper to, when the channel is a whisper
--   unit      unit the emote is aimed at
--   hardware  true when called from a key press or click
--   force     true to ignore the chance, the cooldown and the on/off switches
-- Returns true when something was said.
function ns.Speak(category, context)
    local db = ns.db
    local settings = db.categories[category]
    if not settings then return false end
    if not context.force then
        if not db.enabled or not settings.enabled then return false end
        if GetTime() - (lastSpoken[category] or -math.huge) < settings.cooldown then return false end
        if math.random(100) > settings.chance then return false end
    end

    local text = ns.PickLine(category, context.target)
    if not text then return false end
    lastSpoken[category] = GetTime()

    local messages = {}
    if settings.emote then
        local emote = ns.PickEmote(category, context.target)
        if emote and emote.token then
            messages[#messages + 1] = { token = emote.token, unit = context.unit }
        elseif emote then
            messages[#messages + 1] = { text = emote.text, channel = "EMOTE" }
        end
    end

    local channel = settings.channel
    if channel == "WHISPER" and not context.whisperTo then channel = "SAY" end
    messages[#messages + 1] = { text = text, channel = channel, target = channel == "WHISPER" and context.whisperTo or nil }

    ns.Deliver(messages, context.hardware)
    return true
end

------------------------------------------------------------------------------
-- Listening for the player's key presses and clicks
------------------------------------------------------------------------------

-- A frame that sees every key press and lets it through untouched, so that
-- queued lines can go out on the next key press, movement keys included.
-- Letting keys through cannot be switched on during combat, so if the
-- interface loads in combat the listener waits for combat to end.
local listener

local function StartKeyboardListener()
    if listener then return end
    if InCombatLockdown() then
        ns.Print(L.KEYBOARD_DEFERRED)
        ns.On("PLAYER_REGEN_ENABLED", StartKeyboardListener)
        return
    end
    listener = CreateFrame("Frame")
    listener:SetSize(1, 1)
    listener:EnableKeyboard(true)
    listener:SetPropagateKeyboardInput(true)
    listener:SetScript("OnKeyDown", ns.Flush)
end

function ns.StartListening()
    StartKeyboardListener()
    WorldFrame:HookScript("OnMouseDown", ns.Flush)
end
