-- Options panel, in the game's Options > AddOns window.
-- Built from basic templates (check buttons and plain buttons) so that it
-- does not depend on widgets that differ from one client to another.

local _, ns = ...
local L = ns.L

local panel
local refreshers = {}

-- `text` may be a function, for a tooltip that shows the current state.
local function Tooltip(widget, text)
    if not text then return end
    widget:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetText(type(text) == "function" and text() or text, nil, nil, nil, nil, true)
        GameTooltip:Show()
    end)
    widget:SetScript("OnLeave", GameTooltip_Hide)
end

local function CheckBox(parent, label, tip, get, set)
    local box = CreateFrame("CheckButton", nil, parent, "UICheckButtonTemplate")
    box:SetSize(26, 26)
    if label then
        local text = box:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
        text:SetPoint("LEFT", box, "RIGHT", 2, 0)
        text:SetText(label)
    end
    box:SetScript("OnClick", ns.Protect("options", function(self) set(self:GetChecked() and true or false) end))
    Tooltip(box, tip)
    refreshers[#refreshers + 1] = function() box:SetChecked(get()) end
    return box
end

-- A value with "-" and "+" buttons on each side.
local function Stepper(parent, get, set, min, max, step, format, tip)
    local frame = CreateFrame("Frame", nil, parent)
    frame:SetSize(96, 22)
    local value = frame:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
    value:SetPoint("CENTER")
    local function Change(delta)
        set(math.max(min, math.min(max, get() + delta)))
        value:SetText(format(get()))
    end
    local minus = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
    minus:SetSize(24, 22)
    minus:SetPoint("LEFT")
    minus:SetText("-")
    minus:SetScript("OnClick", ns.Protect("options", function() Change(-step) end))
    local plus = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
    plus:SetSize(24, 22)
    plus:SetPoint("RIGHT")
    plus:SetText("+")
    plus:SetScript("OnClick", ns.Protect("options", function() Change(step) end))
    Tooltip(minus, tip)
    Tooltip(plus, tip)
    refreshers[#refreshers + 1] = function() value:SetText(format(get())) end
    return frame
end

-- A button that cycles through a list of values each time it is clicked.
local function Cycler(parent, values, labels, get, set, tip)
    local button = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
    button:SetSize(90, 22)
    local function Show() button:SetText(labels[get()] or get()) end
    button:SetScript("OnClick", ns.Protect("options", function()
        local current = get()
        local nextIndex = 1
        for i, v in ipairs(values) do
            if v == current then nextIndex = i % #values + 1 end
        end
        set(values[nextIndex])
        Show()
    end))
    Tooltip(button, tip)
    refreshers[#refreshers + 1] = Show
    return button
end

local function Percent(v) return v .. "%" end
local function Seconds(v) return L.SECONDS:format(v) end

local CHANNEL_LABELS = {
    SAY = L.CHANNEL_SAY,
    YELL = L.CHANNEL_YELL,
    WHISPER = L.CHANNEL_WHISPER,
    NONE = L.CHANNEL_NONE,
}

-- The channel tooltip: what each channel of the category means, the
-- current one highlighted.
local function ChannelTip(category, get)
    return function()
        local lines = { L.CHANNEL_TIP, "" }
        for _, channel in ipairs(ns.CHANNELS[category]) do
            local text = CHANNEL_LABELS[channel] .. L.COLON .. L["CHANNEL_DESC_" .. channel]
            lines[#lines + 1] = (channel == get() and "|cff00ff00" or "|cffaaaaaa") .. text .. "|r"
        end
        return table.concat(lines, "\n")
    end
end

-- Column positions of the category table.
local COLUMNS = { name = 16, on = 190, chance = 230, channel = 340, emote = 445, cooldown = 490, test = 600 }

local function CategoryRow(parent, category, y)
    local settings = function() return ns.db.categories[category] end

    local name = parent:CreateFontString(nil, "ARTWORK", "GameFontNormal")
    name:SetPoint("TOPLEFT", COLUMNS.name, y)
    name:SetText(ns.CategoryName(category))
    local desc = parent:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    desc:SetPoint("TOPLEFT", name, "BOTTOMLEFT", 0, -2)
    desc:SetWidth(170)
    desc:SetJustifyH("LEFT")
    desc:SetText(L["CAT_DESC_" .. category])

    local on = CheckBox(parent, nil, L.CATEGORY_ON_TIP,
        function() return settings().enabled end,
        function(v) settings().enabled = v end)
    on:SetPoint("TOPLEFT", COLUMNS.on, y + 4)

    local chance = Stepper(parent,
        function() return settings().chance end,
        function(v) settings().chance = v end,
        0, 100, 5, Percent, L.CHANCE_TIP)
    chance:SetPoint("TOPLEFT", COLUMNS.chance, y + 2)

    -- With the "NONE" channel, the emote is always performed: its box is then
    -- shown checked and cannot be changed.
    local emote = CheckBox(parent, nil, L.EMOTE_TIP,
        function() return settings().emote end,
        function(v) settings().emote = v end)
    emote:SetPoint("TOPLEFT", COLUMNS.emote, y + 4)
    local function ShowEmote()
        local emoteOnly = settings().channel == "NONE"
        emote:SetChecked(emoteOnly or settings().emote)
        emote:SetEnabled(not emoteOnly)
    end
    refreshers[#refreshers + 1] = ShowEmote

    local channel = Cycler(parent, ns.CHANNELS[category], CHANNEL_LABELS,
        function() return settings().channel end,
        function(v) settings().channel = v ShowEmote() end,
        ChannelTip(category, function() return settings().channel end))
    channel:SetPoint("TOPLEFT", COLUMNS.channel, y + 2)

    local cooldown = Stepper(parent,
        function() return settings().cooldown end,
        function(v) settings().cooldown = v end,
        0, 600, 5, Seconds, L.COOLDOWN_TIP)
    cooldown:SetPoint("TOPLEFT", COLUMNS.cooldown, y + 2)

    local test = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
    test:SetSize(70, 22)
    test:SetPoint("TOPLEFT", COLUMNS.test, y + 2)
    test:SetText(L.TEST)
    test:SetScript("OnClick", ns.Protect("options", function() ns.Preview(category) end))
    Tooltip(test, L.TEST_TIP)
end

function ns.CreateOptions()
    if panel then return end
    panel = CreateFrame("Frame")
    panel.name = "Barks"

    local title = panel:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
    title:SetPoint("TOPLEFT", 16, -16)
    title:SetText("Barks")

    local subtitle = panel:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    subtitle:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -8)
    subtitle:SetWidth(420)
    subtitle:SetJustifyH("LEFT")
    subtitle:SetText(L.OPTIONS_SUBTITLE)

    local editor = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
    editor:SetSize(190, 24)
    editor:SetPoint("TOPRIGHT", -16, -14)
    editor:SetText(L.OPEN_EDITOR)
    editor:SetScript("OnClick", ns.Protect("options", function() ns.OpenEditor() end))
    Tooltip(editor, L.OPEN_EDITOR_TIP)

    local y = -78
    local function GlobalCheck(label, tip, key)
        local box = CheckBox(panel, label, tip,
            function() return ns.db[key] end,
            function(v) ns.db[key] = v end)
        box:SetPoint("TOPLEFT", 16, y)
        y = y - 28
    end
    GlobalCheck(L.ENABLE, L.ENABLE_TIP, "enabled")
    GlobalCheck(L.USE_DEFAULTS, L.USE_DEFAULTS_TIP, "useDefaults")
    GlobalCheck(L.FUN, L.FUN_TIP, "fun")
    GlobalCheck(L.NAME_TARGET, L.NAME_TARGET_TIP, "nameTarget")
    GlobalCheck(L.THANK_GROUP, L.THANK_GROUP_TIP, "thankGroup")

    local ratioLabel = panel:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
    ratioLabel:SetPoint("TOPLEFT", 22, y - 6)
    ratioLabel:SetText(L.LORE_RATIO)
    local ratio = Stepper(panel,
        function() return ns.db.loreRatio end,
        function(v) ns.db.loreRatio = v end,
        0, 100, 10, Percent, L.LORE_RATIO_TIP)
    ratio:SetPoint("LEFT", ratioLabel, "RIGHT", 12, 0)
    y = y - 44

    local headers = {
        { COLUMNS.name, L.HEADER_CATEGORY },
        { COLUMNS.on, L.HEADER_ON },
        { COLUMNS.chance + 20, L.HEADER_CHANCE },
        { COLUMNS.channel + 20, L.HEADER_CHANNEL },
        { COLUMNS.emote - 4, L.HEADER_EMOTE },
        { COLUMNS.cooldown + 20, L.HEADER_COOLDOWN },
    }
    for _, header in ipairs(headers) do
        local text = panel:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
        text:SetPoint("TOPLEFT", header[1], y)
        text:SetText(header[2])
    end
    y = y - 22

    for _, category in ipairs(ns.CATEGORIES) do
        CategoryRow(panel, category, y)
        y = y - 52
    end

    local footer = panel:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    footer:SetPoint("TOPLEFT", 16, y - 8)
    footer:SetWidth(620)
    footer:SetJustifyH("LEFT")
    footer:SetText(L.OPTIONS_FOOTER)

    panel:SetScript("OnShow", function()
        for _, refresh in ipairs(refreshers) do refresh() end
    end)

    if Settings and Settings.RegisterCanvasLayoutCategory then
        local category = Settings.RegisterCanvasLayoutCategory(panel, panel.name)
        Settings.RegisterAddOnCategory(category)
        ns.settingsCategory = category
    elseif InterfaceOptions_AddCategory then
        InterfaceOptions_AddCategory(panel)
    end
end

function ns.OpenOptions()
    if ns.settingsCategory and Settings and Settings.OpenToCategory then
        Settings.OpenToCategory(ns.settingsCategory:GetID())
    elseif InterfaceOptionsFrame_OpenToCategory and panel then
        InterfaceOptionsFrame_OpenToCategory(panel)
        InterfaceOptionsFrame_OpenToCategory(panel)
    end
end
