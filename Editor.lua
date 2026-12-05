-- Editor: the window where the player sees, adds, changes and removes the
-- reactions of each category, built-in ones included. Open it with
-- /barks reactions or from the options. It can be moved and resized, and
-- remembers where it was.

local _, ns = ...
local L = ns.L
local UI = ns.UI

local WIDTH, HEIGHT = 960, 640
local MIN_WIDTH, MIN_HEIGHT = 840, 560
local FORM_WIDTH = 330
local ROW_HEIGHT = 34

local frame
local state = {
    category = "battlecry",
    kind = "lines",
    selected = nil,   -- item of ns.Reactions being edited, nil for a new one
    draft = nil,
}

------------------------------------------------------------------------------
-- Drafts
------------------------------------------------------------------------------

local function NewDraft()
    return { mode = "text", text = "", token = nil, class = {}, race = {}, faction = {}, fun = false }
end

local function DraftFrom(entry)
    local draft = NewDraft()
    draft.mode = entry.token and "token" or "text"
    draft.text = entry.text or ""
    draft.token = entry.token
    for _, key in ipairs(ns.FILTER_KEYS) do
        draft[key] = { unpack(ns.FilterList(entry[key])) }
    end
    draft.fun = entry.fun and true or false
    return draft
end

local function EntryFrom(draft)
    local entry = { fun = draft.fun }
    if state.kind == "emotes" and draft.mode == "token" then
        entry.token = draft.token or ""
    else
        entry.text = draft.text
    end
    for _, key in ipairs(ns.FILTER_KEYS) do entry[key] = draft[key] end
    return entry
end

------------------------------------------------------------------------------
-- Descriptions
------------------------------------------------------------------------------

local function FilterSummary(key, values)
    if #values == 0 then return L.ALL end
    local names = {}
    for _, value in ipairs(values) do names[#names + 1] = ns.FilterName(key, value) end
    return table.concat(names, ", ")
end

local function TokenName(token)
    return L["EMOTE_" .. token] or token
end

-- First line of a row: what is said or done.
local function EntryText(entry)
    if entry.token then return "|cffffd100" .. L.GAME_EMOTE .. ":|r " .. TokenName(entry.token) end
    return entry.text
end

-- Second line of a row: where the reaction comes from and when it is used.
local function EntryInfo(item)
    local parts = { item.builtin and L.BUILTIN or L.OWN }
    for _, key in ipairs(ns.FILTER_KEYS) do
        local values = ns.FilterList(item.entry[key])
        if #values > 0 then parts[#parts + 1] = FilterSummary(key, values) end
    end
    if item.entry.fun then parts[#parts + 1] = L.REFERENCE end
    return table.concat(parts, "  ·  ")
end

------------------------------------------------------------------------------
-- Chooser: a small list under a button, to pick one value or several
------------------------------------------------------------------------------

local chooser

-- options: { { value = ..., label = ... }, ... }; a nil value stands for
-- "all" and clears the others. `selected` is a list of values, changed in
-- place; `onChange` runs after every click.
local function OpenChooser(anchor, options, selected, multiple, onChange)
    if chooser and chooser:IsShown() and chooser.anchor == anchor then
        chooser:Hide()
        return
    end
    if not chooser then
        chooser = CreateFrame("Frame", nil, frame, "BackdropTemplate")
        chooser:SetFrameStrata("DIALOG")
        chooser:SetBackdrop({
            bgFile = "Interface\\Tooltips\\UI-Tooltip-Background",
            edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
            tile = true, tileSize = 16, edgeSize = 16,
            insets = { left = 4, right = 4, top = 4, bottom = 4 },
        })
        chooser:SetBackdropColor(0, 0, 0, 0.95)
        chooser:EnableMouse(true)
        chooser.boxes = {}
    end
    chooser.anchor = anchor

    local function IsSelected(value)
        if value == nil then return #selected == 0 end
        for _, v in ipairs(selected) do
            if v == value then return true end
        end
        return false
    end

    local function Refresh()
        for _, box in ipairs(chooser.boxes) do
            if box:IsShown() then box:SetChecked(IsSelected(box.value)) end
        end
    end

    local function Toggle(value)
        if value == nil then
            wipe(selected)
        elseif not multiple then
            wipe(selected)
            selected[1] = value
        elseif IsSelected(value) then
            for i = #selected, 1, -1 do
                if selected[i] == value then table.remove(selected, i) end
            end
        else
            selected[#selected + 1] = value
        end
        Refresh()
        onChange()
        if not multiple then chooser:Hide() end
    end

    for i, option in ipairs(options) do
        local box = chooser.boxes[i]
        if not box then
            box = UI.CheckBox(chooser, "", function() Toggle(box.value) end)
            box:SetPoint("TOPLEFT", 8, -8 - (i - 1) * 22)
            chooser.boxes[i] = box
        end
        box.value = option.value
        box.label:SetText(option.label)
        box:Show()
    end
    for i = #options + 1, #chooser.boxes do chooser.boxes[i]:Hide() end

    chooser:SetSize(240, 16 + #options * 22)
    chooser:ClearAllPoints()
    chooser:SetPoint("TOPLEFT", anchor, "BOTTOMLEFT", 0, -2)
    Refresh()
    chooser:Show()
end

local function CloseChooser()
    if chooser then chooser:Hide() end
end

-- "All" first, the player's own value second, then every other value in
-- alphabetical order of their names.
local function FilterOptions(key)
    local own = ns.Player()[key]
    local options = { { value = nil, label = L.ALL } }
    if own then
        options[#options + 1] = { value = own, label = ns.FilterName(key, own) .. " |cff888888(" .. L.YOUR_CHARACTER .. ")|r" }
    end
    local others = {}
    for _, value in ipairs(ns.FILTERS[key]) do
        if value ~= own then others[#others + 1] = { value = value, label = ns.FilterName(key, value) } end
    end
    table.sort(others, function(a, b) return a.label < b.label end)
    for _, option in ipairs(others) do options[#options + 1] = option end
    return options
end

local function TokenOptions()
    local options = {}
    for _, token in ipairs(ns.EMOTE_TOKENS) do
        options[#options + 1] = { value = token, label = TokenName(token) }
    end
    table.sort(options, function(a, b) return a.label < b.label end)
    return options
end

------------------------------------------------------------------------------
-- Window
------------------------------------------------------------------------------

local Refresh, LoadForm

local function SaveGeometry()
    local point, _, relativePoint, x, y = frame:GetPoint()
    local window = ns.db.window
    window.point, window.relativePoint, window.x, window.y = point, relativePoint, x, y
    window.width = math.floor(frame:GetWidth() + 0.5)
    window.height = math.floor(frame:GetHeight() + 0.5)
end

local function RestoreGeometry()
    local window = ns.db.window
    local maxWidth, maxHeight = UIParent:GetWidth(), UIParent:GetHeight()
    UI.SetResizeBounds(frame, MIN_WIDTH, MIN_HEIGHT, maxWidth, maxHeight)
    local width = math.min(math.max(window.width or WIDTH, MIN_WIDTH), maxWidth)
    local height = math.min(math.max(window.height or HEIGHT, MIN_HEIGHT), maxHeight)
    frame:SetSize(width, height)
    frame:ClearAllPoints()
    if window.point then
        frame:SetPoint(window.point, UIParent, window.relativePoint, window.x, window.y)
    else
        frame:SetPoint("CENTER")
    end
end

local function SetStatus(text, isError)
    frame.status:SetText(text or "")
    if isError then
        frame.status:SetTextColor(1, 0.3, 0.3)
    else
        frame.status:SetTextColor(0.4, 1, 0.4)
    end
end

-- Places the visible widgets of the form one under the other.
local function LayoutForm()
    local form = frame.form
    local y = 0
    for _, widget in ipairs(form.order) do
        if widget:IsShown() then
            widget:ClearAllPoints()
            widget:SetPoint("TOPLEFT", form, "TOPLEFT", widget.indent or 0, -y)
            y = y + widget:GetHeight() + (widget.gap or 6)
        end
    end
end

local function UpdatePreview()
    local form, draft = frame.form, state.draft
    local entry = EntryFrom(draft)
    if entry.token then
        form.previewWith:SetText(entry.token ~= "" and (L.GAME_EMOTE_PREVIEW):format(TokenName(entry.token)) or "")
        form.previewWithout:SetText("")
        form.previewWithout:Hide()
    else
        local sample = (UnitExists("target") and UnitName("target")) or L.SAMPLE_NAME
        local prefix = state.kind == "emotes" and ((UnitName("player") or "") .. " ") or ""
        local text = strtrim(entry.text or "")
        local without
        if text:gsub("%b{}", ""):find("%t", 1, true) then
            without = "|cff888888" .. L.PREVIEW_NOT_SAID .. "|r"
        else
            without = prefix .. ns.Fill(text, nil)
        end
        form.previewWith:SetText(L.PREVIEW_WITH .. " " .. prefix .. ns.Fill(text, sample))
        form.previewWithout:SetText(L.PREVIEW_WITHOUT .. " " .. without)
        form.previewWithout:Show()
    end
    form.previewWith:SetHeight(form.previewWith:GetStringHeight() + 2)
    form.previewWithout:SetHeight(form.previewWithout:GetStringHeight() + 2)
    LayoutForm()
end

-- Shows the draft in the form.
LoadForm = function()
    local form, draft = frame.form, state.draft
    CloseChooser()
    local emotes = state.kind == "emotes"
    local token = emotes and draft.mode == "token"

    form.title:SetText(state.selected and L.EDIT_REACTION or L.NEW_REACTION)
    form.written:SetShown(emotes)
    form.game:SetShown(emotes)
    form.written:SetChecked(not token)
    form.game:SetChecked(token)
    form.tokenButton:SetShown(token)
    form.tokenButton:SetText(draft.token and TokenName(draft.token) or L.CHOOSE_EMOTE)
    form.textLabel:SetShown(not token)
    form.edit:SetShown(not token)
    form.edit:SetText(draft.text or "")
    form.edit:SetCursorPosition(0)
    form.help:SetShown(not token)
    form.help:SetText(emotes and L.TEXT_HELP_EMOTES or L.TEXT_HELP_LINES)
    form.help:SetHeight(form.help:GetStringHeight() + 2)
    for _, key in ipairs(ns.FILTER_KEYS) do
        form.filters[key]:SetText(L["FILTER_" .. key] .. ": " .. FilterSummary(key, draft[key]))
    end
    form.reference:SetShown(not emotes)
    form.reference:SetChecked(draft.fun)
    form.save:SetText(state.selected and L.SAVE or L.ADD)
    UpdatePreview()
end

local function Select(item)
    state.selected = item
    state.draft = item and DraftFrom(item.entry) or NewDraft()
    SetStatus(nil)
    LoadForm()
    frame.list:Redraw()
end

Refresh = function(keepOffset)
    frame.items = ns.Reactions(state.category, state.kind)
    frame.list:SetItems(frame.items, keepOffset)
    for category, button in pairs(frame.categoryButtons) do
        if category == state.category then button:LockHighlight() else button:UnlockHighlight() end
    end
    for kind, button in pairs(frame.kindButtons) do
        if kind == state.kind then button:LockHighlight() else button:UnlockHighlight() end
    end
    local notes = {}
    if ns.BuiltinsOff(state.category, state.kind) then notes[#notes + 1] = L.BUILTINS_REMOVED_NOTE end
    if not ns.db.useDefaults then notes[#notes + 1] = L.BUILTINS_OFF_NOTE end
    frame.count:SetText(L.COUNT:format(#frame.items) .. (#notes > 0 and ("  |cffff8040" .. table.concat(notes, " ") .. "|r") or ""))
end

local function Save()
    local entry = EntryFrom(state.draft)
    local problem
    if state.selected then
        problem = ns.UpdateReaction(state.category, state.kind, state.selected, entry)
    else
        problem = ns.AddReaction(state.category, state.kind, entry)
    end
    if problem then
        SetStatus(problem, true)
        return
    end
    local wasEditing = state.selected ~= nil
    Select(nil)
    Refresh(true)
    frame.list:Reveal(#frame.items)
    SetStatus(wasEditing and L.SAVED or L.ADDED_REACTION)
end

local function BuildRow(row)
    row:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight", "ADD")
    row.selectedMark = row:CreateTexture(nil, "BACKGROUND")
    row.selectedMark:SetAllPoints()
    row.selectedMark:SetColorTexture(1, 0.82, 0, 0.15)
    row.text = UI.Text(row, "GameFontHighlight")
    row.text:SetPoint("TOPLEFT", 6, -3)
    row.text:SetPoint("RIGHT", -28, 0)
    row.text:SetWordWrap(false)
    row.info = UI.Text(row, "GameFontDisableSmall")
    row.info:SetPoint("TOPLEFT", row.text, "BOTTOMLEFT", 0, -3)
    row.info:SetPoint("RIGHT", -28, 0)
    row.info:SetWordWrap(false)
    row.remove = CreateFrame("Button", nil, row)
    row.remove:SetSize(20, 20)
    row.remove:SetPoint("RIGHT", -4, 0)
    row.remove:SetNormalTexture("Interface\\Buttons\\UI-GroupLoot-Pass-Up")
    row.remove:SetHighlightTexture("Interface\\Buttons\\UI-GroupLoot-Pass-Highlight")
    row.remove:SetPushedTexture("Interface\\Buttons\\UI-GroupLoot-Pass-Down")
    UI.Tooltip(row.remove, L.REMOVE_TIP)
    row.remove:SetScript("OnClick", ns.Protect("reactions window", function()
        local item = row.item
        if not item then return end
        local editing = state.selected and state.selected.entry == item.entry
        ns.RemoveReaction(state.category, state.kind, item)
        if editing then Select(nil) end
        Refresh(true)
        SetStatus(L.REMOVED_REACTION)
    end))
    row:SetScript("OnClick", ns.Protect("reactions window", function() if row.item then Select(row.item) end end))
end

local function FillRow(row, item)
    row.text:SetText(EntryText(item.entry))
    row.info:SetText(EntryInfo(item))
    row.selectedMark:SetShown(state.selected ~= nil and state.selected.entry == item.entry)
end

local function BuildForm()
    local form = CreateFrame("Frame", nil, frame)
    form:SetPoint("TOPRIGHT", -20, -72)
    form:SetPoint("BOTTOMRIGHT", -20, 44)
    form:SetWidth(FORM_WIDTH)
    frame.form = form
    form.order = {}
    local function Add(widget, gap, indent)
        widget.gap, widget.indent = gap, indent
        form.order[#form.order + 1] = widget
        return widget
    end

    form.title = Add(UI.Text(form, "GameFontNormalLarge"), 10)
    form.title:SetSize(FORM_WIDTH, 20)

    form.written = Add(UI.CheckBox(form, L.WRITTEN_EMOTE, function()
        state.draft.mode = "text"
        LoadForm()
    end, L.WRITTEN_EMOTE_TIP), 0)
    form.game = Add(UI.CheckBox(form, L.GAME_EMOTE, function()
        state.draft.mode = "token"
        LoadForm()
    end, L.GAME_EMOTE_TIP), 8)

    form.tokenButton = Add(UI.Button(form, L.CHOOSE_EMOTE, 220, nil, L.CHOOSE_EMOTE_TIP), 10, 4)
    form.tokenButton:SetScript("OnClick", ns.Protect("reactions window", function(self)
        local selected = { state.draft.token }
        OpenChooser(self, TokenOptions(), selected, false, function()
            state.draft.token = selected[1]
            self:SetText(state.draft.token and TokenName(state.draft.token) or L.CHOOSE_EMOTE)
            UpdatePreview()
        end)
    end))

    form.textLabel = Add(UI.Text(form, "GameFontNormal"), 2)
    form.textLabel:SetSize(FORM_WIDTH, 16)
    form.textLabel:SetText(L.TEXT_LABEL)

    local edit = CreateFrame("EditBox", nil, form, "InputBoxTemplate")
    edit:SetSize(FORM_WIDTH - 10, 22)
    edit:SetAutoFocus(false)
    edit:SetMaxLetters(255)
    edit:SetScript("OnTextChanged", ns.Protect("reactions window", function(self, userInput)
        if userInput then
            state.draft.text = self:GetText()
            UpdatePreview()
        end
    end))
    edit:SetScript("OnEnterPressed", ns.Protect("reactions window", function(self)
        self:ClearFocus()
        Save()
    end))
    edit:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
    form.edit = Add(edit, 4, 6)

    form.help = Add(UI.Text(form, "GameFontHighlightSmall"), 10)
    form.help:SetWidth(FORM_WIDTH)
    form.help:SetWordWrap(true)

    form.filters = {}
    for _, key in ipairs(ns.FILTER_KEYS) do
        local button = Add(UI.Button(form, "", FORM_WIDTH - 10), 4, 4)
        button:GetFontString():SetWidth(FORM_WIDTH - 30)
        button:GetFontString():SetWordWrap(false)
        button:SetScript("OnClick", ns.Protect("reactions window", function(self)
            OpenChooser(self, FilterOptions(key), state.draft[key], true, function()
                self:SetText(L["FILTER_" .. key] .. ": " .. FilterSummary(key, state.draft[key]))
            end)
        end))
        UI.Tooltip(button, L.FILTER_TIP)
        form.filters[key] = button
    end

    form.reference = Add(UI.CheckBox(form, L.REFERENCE, function(checked)
        state.draft.fun = checked
    end, L.REFERENCE_TIP), 10)

    form.previewTitle = Add(UI.Text(form, "GameFontNormal"), 2)
    form.previewTitle:SetSize(FORM_WIDTH, 16)
    form.previewTitle:SetText(L.PREVIEW_TITLE)
    form.previewWith = Add(UI.Text(form, "GameFontHighlightSmall"), 2)
    form.previewWith:SetWidth(FORM_WIDTH)
    form.previewWith:SetWordWrap(true)
    form.previewWithout = Add(UI.Text(form, "GameFontHighlightSmall"), 12)
    form.previewWithout:SetWidth(FORM_WIDTH)
    form.previewWithout:SetWordWrap(true)

    local buttons = Add(CreateFrame("Frame", nil, form), 8)
    buttons:SetSize(FORM_WIDTH, 22)
    form.save = UI.Button(buttons, L.ADD, 110, Save, function()
        return state.selected and L.SAVE_TIP or L.ADD_TIP
    end)
    form.save:SetPoint("LEFT")
    form.new = UI.Button(buttons, L.NEW, 110, function() Select(nil) end, L.NEW_TIP)
    form.new:SetPoint("LEFT", form.save, "RIGHT", 8, 0)

    frame.status = Add(UI.Text(form, "GameFontHighlightSmall"), 0)
    frame.status:SetWidth(FORM_WIDTH)
    frame.status:SetHeight(28)
    frame.status:SetWordWrap(true)
end

local function Create()
    frame = CreateFrame("Frame", "BarksReactionsFrame", UIParent, "BackdropTemplate")
    frame:SetFrameStrata("HIGH")
    frame:SetToplevel(true)
    frame:SetMovable(true)
    frame:SetResizable(true)
    frame:SetClampedToScreen(true)
    frame:EnableMouse(true)
    frame:SetBackdrop({
        bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background",
        edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border",
        tile = true, tileSize = 32, edgeSize = 32,
        insets = { left = 11, right = 12, top = 12, bottom = 11 },
    })
    frame:Hide()
    tinsert(UISpecialFrames, frame:GetName())

    local title = UI.Text(frame, "GameFontNormalLarge", "CENTER")
    title:SetPoint("TOP", 0, -18)
    title:SetText(L.EDITOR_TITLE)

    local close = CreateFrame("Button", nil, frame, "UIPanelCloseButton")
    close:SetPoint("TOPRIGHT", -6, -6)

    -- The top of the window drags it.
    local drag = CreateFrame("Frame", nil, frame)
    drag:SetPoint("TOPLEFT", 12, -8)
    drag:SetPoint("TOPRIGHT", -40, -8)
    drag:SetHeight(28)
    drag:EnableMouse(true)
    drag:RegisterForDrag("LeftButton")
    drag:SetScript("OnDragStart", ns.Protect("reactions window", function() frame:StartMoving() end))
    drag:SetScript("OnDragStop", ns.Protect("reactions window", function()
        frame:StopMovingOrSizing()
        SaveGeometry()
    end))

    -- Category and kind selectors.
    frame.categoryButtons = {}
    local previous
    for _, category in ipairs(ns.CATEGORIES) do
        local button = UI.Button(frame, ns.CategoryName(category), 104, function()
            state.category = category
            Select(nil)
            Refresh()
        end, L["CAT_DESC_" .. category])
        if previous then
            button:SetPoint("LEFT", previous, "RIGHT", 4, 0)
        else
            button:SetPoint("TOPLEFT", 20, -42)
        end
        frame.categoryButtons[category] = button
        previous = button
    end
    frame.kindButtons = {}
    for i, kind in ipairs(ns.KINDS) do
        local button = UI.Button(frame, L["REACTION_KIND_" .. kind], 100, function()
            state.kind = kind
            Select(nil)
            Refresh()
        end, L["REACTION_KIND_TIP_" .. kind])
        button:SetPoint("LEFT", previous, "RIGHT", i == 1 and 24 or 4, 0)
        frame.kindButtons[kind] = button
        previous = button
    end

    -- The list, on a darker inset.
    local inset = CreateFrame("Frame", nil, frame, "BackdropTemplate")
    inset:SetPoint("TOPLEFT", 18, -72)
    inset:SetPoint("BOTTOMRIGHT", -(FORM_WIDTH + 40), 44)
    inset:SetBackdrop({
        bgFile = "Interface\\Tooltips\\UI-Tooltip-Background",
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        tile = true, tileSize = 16, edgeSize = 16,
        insets = { left = 4, right = 4, top = 4, bottom = 4 },
    })
    inset:SetBackdropColor(0, 0, 0, 0.6)
    frame.list = UI.ScrollList(inset, ROW_HEIGHT, BuildRow, FillRow, 2)
    frame.list:SetPoint("TOPLEFT", 6, -6)
    frame.list:SetPoint("BOTTOMRIGHT", -6, 6)

    BuildForm()

    -- Bottom bar.
    local restore = UI.Button(frame, L.RESTORE_BUILTINS, 210, function()
        ns.RestoreBuiltins(state.category, state.kind)
        Refresh(true)
        SetStatus(L.BUILTINS_RESTORED)
    end, L.RESTORE_BUILTINS_TIP)
    restore:SetPoint("BOTTOMLEFT", 20, 16)
    local removeAll = UI.Button(frame, L.REMOVE_BUILTINS, 210, function()
        ns.RemoveBuiltins(state.category, state.kind)
        if state.selected and state.selected.builtin then Select(nil) end
        Refresh()
        SetStatus(L.BUILTINS_REMOVED)
    end, L.REMOVE_BUILTINS_TIP)
    removeAll:SetPoint("LEFT", restore, "RIGHT", 8, 0)
    frame.count = UI.Text(frame, "GameFontHighlightSmall")
    frame.count:SetPoint("BOTTOMRIGHT", -28, 14)
    frame.count:SetSize(FORM_WIDTH, 28)
    frame.count:SetJustifyV("BOTTOM")
    frame.count:SetWordWrap(true)

    UI.ResizeGrip(frame, SaveGeometry)
    frame:SetScript("OnHide", CloseChooser)
    frame:SetScript("OnShow", function() Refresh(true) end)

    RestoreGeometry()
end

function ns.OpenEditor(category)
    if not frame then Create() end
    if category then state.category = category end
    if not state.draft then state.draft = NewDraft() end
    frame:Show()
    frame:Raise()
    Refresh(true)
    LoadForm()
end

function ns.ToggleEditor()
    if frame and frame:IsShown() then frame:Hide() else ns.OpenEditor() end
end
