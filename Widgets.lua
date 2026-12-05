-- Widgets: a scrolling list, a resize grip and a few small builders, drawn
-- with the game's own textures and fonts. Lists only create the rows they
-- show, so they stay light however long they grow.

local _, ns = ...

local UI = {}
ns.UI = UI

-- Sets how small and how large a resizable frame may become, with whichever
-- function the client offers.
function UI.SetResizeBounds(frame, minWidth, minHeight, maxWidth, maxHeight)
    if frame.SetResizeBounds then
        frame:SetResizeBounds(minWidth, minHeight, maxWidth, maxHeight)
    elseif frame.SetMinResize then
        frame:SetMinResize(minWidth, minHeight)
        if frame.SetMaxResize then frame:SetMaxResize(maxWidth, maxHeight) end
    end
end

-- `text` may be a function, for a tooltip that shows the current state.
function UI.Tooltip(widget, text)
    if not text then return end
    widget:HookScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetText(type(text) == "function" and text() or text, nil, nil, nil, nil, true)
        GameTooltip:Show()
    end)
    widget:HookScript("OnLeave", GameTooltip_Hide)
end

function UI.Text(parent, font, justify)
    local text = parent:CreateFontString(nil, "ARTWORK", font or "GameFontHighlight")
    text:SetJustifyH(justify or "LEFT")
    return text
end

function UI.Button(parent, label, width, onClick, tip)
    local button = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
    button:SetSize(width or 100, 22)
    button:SetText(label)
    if onClick then button:SetScript("OnClick", ns.Protect("button " .. tostring(label), onClick)) end
    UI.Tooltip(button, tip)
    return button
end

function UI.CheckBox(parent, label, onClick, tip)
    local box = CreateFrame("CheckButton", nil, parent, "UICheckButtonTemplate")
    box:SetSize(24, 24)
    box.label = UI.Text(box)
    box.label:SetPoint("LEFT", box, "RIGHT", 2, 0)
    box.label:SetText(label or "")
    box:SetScript("OnClick", ns.Protect("check box " .. tostring(label), function(self)
        onClick(self:GetChecked() and true or false)
    end))
    UI.Tooltip(box, tip)
    return box
end

-- Thin vertical scroll bar with the game's knob, driven by a list.
local function ScrollBar(parent, onScroll)
    local track = CreateFrame("Slider", nil, parent)
    track:SetWidth(12)
    track:SetOrientation("VERTICAL")
    local back = track:CreateTexture(nil, "BACKGROUND")
    back:SetAllPoints()
    back:SetColorTexture(0, 0, 0, 0.35)
    track:SetThumbTexture("Interface\\Buttons\\UI-ScrollBar-Knob")
    local thumb = track:GetThumbTexture()
    thumb:SetSize(18, 24)
    track:SetMinMaxValues(0, 0)
    track:SetValueStep(1)
    if track.SetObeyStepOnDrag then track:SetObeyStepOnDrag(true) end
    local muted = false
    track:SetScript("OnValueChanged", function(_, value)
        if not muted then onScroll(math.floor(value + 0.5)) end
    end)

    -- Sets the range and the value. The client places the thumb only when the
    -- value changes, so the value goes to the other end and back, silently.
    function track.Sync(_, value, maxValue)
        if maxValue then track:SetMinMaxValues(0, maxValue) end
        local low, high = track:GetMinMaxValues()
        value = math.max(low, math.min(high, value or track:GetValue()))
        muted = true
        track:SetValue(value == high and low or high)
        track:SetValue(value)
        muted = false
    end
    track:SetScript("OnSizeChanged", function() track:Sync() end)
    track:SetScript("OnShow", function() track:Sync() end)
    return track
end

-- Virtualized list: only the visible rows exist. `build(row)` creates a
-- row's widgets once; `fill(row, item, index)` shows an item in it.
function UI.ScrollList(parent, rowHeight, build, fill, spacing)
    local list = CreateFrame("Frame", nil, parent)
    list.rowHeight = rowHeight
    list.spacing = spacing or 2
    list.items = {}
    list.rows = {}
    list.offset = 0

    list.content = CreateFrame("Frame", nil, list)
    list.content:SetPoint("TOPLEFT")
    list.content:SetPoint("BOTTOMRIGHT", -16, 0)

    local function VisibleCount()
        local height = list:GetHeight() or 0
        return math.max(1, math.floor((height + list.spacing) / (rowHeight + list.spacing)))
    end

    function list.Redraw()
        local count = VisibleCount()
        for i = 1, count do
            local row = list.rows[i]
            if not row then
                row = CreateFrame("Button", nil, list.content)
                row:SetHeight(rowHeight)
                row:SetPoint("TOPLEFT", 0, -(i - 1) * (rowHeight + list.spacing))
                row:SetPoint("TOPRIGHT", 0, -(i - 1) * (rowHeight + list.spacing))
                row:EnableMouseWheel(true)
                row:SetScript("OnMouseWheel", function(_, delta) list:Scroll(-delta) end)
                build(row)
                list.rows[i] = row
            end
            local index = list.offset + i
            local item = list.items[index]
            if item ~= nil then
                row:Show()
                row.item, row.index = item, index
                fill(row, item, index)
            else
                row:Hide()
                row.item, row.index = nil, nil
            end
        end
        for i = count + 1, #list.rows do list.rows[i]:Hide() end
        local maxOffset = math.max(0, #list.items - count)
        list.scrollBar:SetShown(maxOffset > 0)
        list.scrollBar:Sync(list.offset, maxOffset)
    end

    -- A wheel notch moves one row.
    function list.Scroll(_, delta)
        local maxOffset = math.max(0, #list.items - VisibleCount())
        local offset = math.max(0, math.min(maxOffset, list.offset + delta))
        if offset ~= list.offset then
            list.offset = offset
            list:Redraw()
        end
    end

    function list.SetItems(_, items, keepOffset)
        list.items = items or {}
        if not keepOffset then list.offset = 0 end
        local maxOffset = math.max(0, #list.items - VisibleCount())
        list.offset = math.min(list.offset, maxOffset)
        list:Redraw()
    end

    -- Scrolls so that the item at `index` is visible.
    function list.Reveal(_, index)
        local count = VisibleCount()
        if index <= list.offset then
            list.offset = index - 1
        elseif index > list.offset + count then
            list.offset = index - count
        end
        list:Redraw()
    end

    list.scrollBar = ScrollBar(list, function(value)
        if value ~= list.offset then
            list.offset = value
            list:Redraw()
        end
    end)
    list.scrollBar:SetPoint("TOPRIGHT")
    list.scrollBar:SetPoint("BOTTOMRIGHT")

    list:EnableMouseWheel(true)
    list:SetScript("OnMouseWheel", function(_, delta) list:Scroll(-delta) end)
    list:SetScript("OnSizeChanged", function() list:Redraw() end)
    return list
end

-- The game's size grabber in the bottom right corner of a resizable frame.
-- `onResized` runs once the button is released.
function UI.ResizeGrip(frame, onResized)
    local grip = CreateFrame("Button", nil, frame)
    grip:SetSize(16, 16)
    grip:SetPoint("BOTTOMRIGHT", -6, 6)
    grip:SetFrameLevel(frame:GetFrameLevel() + 20)
    grip:SetNormalTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Up")
    grip:SetHighlightTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Highlight")
    grip:SetPushedTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Down")
    grip:SetScript("OnMouseDown", function(_, button)
        if button == "LeftButton" then frame:StartSizing("BOTTOMRIGHT") end
    end)
    grip:SetScript("OnMouseUp", function()
        frame:StopMovingOrSizing()
        if onResized then onResized() end
    end)
    return grip
end
