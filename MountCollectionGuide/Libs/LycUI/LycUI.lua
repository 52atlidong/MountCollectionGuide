-- May be loaded by the standalone addon or by several embedded copies.
local REVISION = 1
local library = _G.LycUI or {}
if (library.revision or 0) >= REVISION then return end

local defaults = {
    background = { .035, .035, .043, 1 },
    foreground = { .98, .98, .98, 1 },
    card = { .095, .095, .106, 1 },
    primary = { .96, .96, .96, 1 },
    primaryForeground = { .09, .09, .1, 1 },
    secondary = { .155, .155, .165, 1 },
    mutedForeground = { .65, .65, .69, 1 },
    accent = { .21, .21, .24, 1 },
    border = { .18, .18, .2, 1 },
    input = { .27, .27, .3, 1 },
    ring = { .72, .72, .75, 1 },
    destructive = { 1, .47, .47, 1 },
    success = { .37, .87, .72, 1 },
    warning = { .98, .76, .36, 1 },
    transparent = { 0, 0, 0, 0 },
}
local sizes = { xs = 20, sm = 24, default = 30, lg = 36 }
-- Background, foreground, outline, hover background.
local variants = {
    default = { "primary", "primaryForeground", "primary", "foreground" },
    secondary = { "secondary", "foreground", "secondary", "accent" },
    outline = { "card", "foreground", "input", "secondary" },
    ghost = { "transparent", "foreground", "transparent", "secondary" },
    destructive = { "secondary", "destructive", "secondary", "accent" },
    link = { "transparent", "primary", "transparent", "transparent" },
    success = { "secondary", "success", "secondary" },
    warning = { "secondary", "warning", "secondary" },
    muted = { "secondary", "mutedForeground", "secondary" },
}

-- Rounded corners built from thin strips. No texture paths or addon name assumptions.
local function layer(frame, level, inset)
    local pieces = {}
    local function strip(anchor, dx, dy)
        local t = frame:CreateTexture(nil, "BACKGROUND", nil, level)
        if anchor then
            t:SetPoint(anchor .. "LEFT", frame, anchor .. "LEFT", dx, dy)
            t:SetPoint(anchor .. "RIGHT", frame, anchor .. "RIGHT", -dx, dy)
            t:SetHeight(1)
        else
            t:SetPoint("TOPLEFT", frame, "TOPLEFT", inset, -3)
            t:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -inset, 3)
        end
        pieces[#pieces + 1] = t
    end
    strip()
    for i = inset, 2 do
        local dx = i == inset and 3 or (1 + inset)
        strip("TOP", dx, -i)
        strip("BOTTOM", dx, i)
    end
    return function(color)
        for _, t in ipairs(pieces) do t:SetColorTexture(unpack(color)) end
    end
end

local function surface(frame)
    local border, fill = layer(frame, 0, 0), layer(frame, 1, 1)
    function frame:SetSurface(color, edge)
        border(edge or color)
        fill(color)
    end
end

function library:New(overrides)
    local colors = {}
    for key, value in pairs(defaults) do colors[key] = { unpack(value) } end
    for key, value in pairs(overrides or {}) do colors[key] = { unpack(value) } end
    local ui = { colors = colors }

    function ui.Label(parent, opts)
        opts = opts or {}
        local label = parent:CreateFontString(nil, "OVERLAY", opts.font or "GameFontHighlight")
        label:SetJustifyH(opts.align or "LEFT")
        label:SetTextColor(unpack(opts.color or colors.foreground))
        if opts.text then label:SetText(opts.text) end
        return label
    end

    function ui.Card(parent, opts)
        opts = opts or {}
        local card = CreateFrame("Frame", opts.name, parent)
        surface(card)
        card:SetSurface(opts.background or colors.card, opts.border or colors.border)
        return card
    end

    function ui.Dialog(parent, opts)
        local dialog = ui.Card(parent, opts)
        dialog:SetSize(opts.width, opts.height)
        dialog:SetPoint("CENTER")
        dialog:SetFrameStrata("DIALOG")
        dialog:SetToplevel(true)
        dialog:EnableMouse(true)
        if opts.name then table.insert(UISpecialFrames, opts.name) end
        dialog:Hide()
        return dialog
    end

    function ui.Separator(parent)
        local line = parent:CreateTexture(nil, "ARTWORK")
        line:SetColorTexture(unpack(colors.border))
        line:SetHeight(1)
        return line
    end

    local function control(parent, opts, interactive)
        local item = CreateFrame(interactive and "Button" or "Frame", opts.name, parent)
        item:SetHeight(sizes[opts.size or (interactive and "default" or "xs")])
        if opts.width then item:SetWidth(opts.width) end
        surface(item)
        item.label = ui.Label(item, { font = opts.font or "GameFontHighlightSmall", align = "CENTER" })
        item.label:SetPoint("LEFT", 3, 0)
        item.label:SetPoint("RIGHT", -3, 0)
        item.label:SetWordWrap(false)
        item.label:SetText(opts.text or "")
        local variant, hovered = opts.variant or "default", false
        local function update()
            local style = variants[item.active and "default" or variant]
            local enabled = not interactive or item:IsEnabled()
            local bg = hovered and enabled and style[4] or style[1]
            item:SetSurface(colors[bg], colors[style[3]])
            item.label:SetTextColor(unpack(colors[style[2]]))
            item:SetAlpha(enabled and 1 or .45)
        end
        function item:SetVariant(value)
            variant = value
            update()
        end
        function item:SetActive(active)
            self.active = active
            update()
        end
        if interactive then
            local function hover(active)
                hovered = active
                update()
            end
            item:SetScript("OnEnter", function() hover(true) end)
            item:SetScript("OnLeave", function() hover(false) end)
            item:SetScript("OnHide", function() hover(false) end)
            item:SetScript("OnEnable", update)
            item:SetScript("OnDisable", update)
            item:SetScript("OnClick", opts.onClick)
        end
        update()
        return item
    end

    function ui.Button(parent, opts) return control(parent, opts or {}, true) end
    function ui.Badge(parent, opts) return control(parent, opts or {}, false) end

    function ui.Select(parent, opts)
        local value = opts.value
        local button = ui.Button(parent, {
            variant = "outline", size = opts.size, width = opts.width, text = opts.title,
            onClick = function(self)
                MenuUtil.CreateContextMenu(self, function(_, menu)
                    menu:CreateTitle(opts.title)
                    for _, option in ipairs(opts.options) do
                        local key, name = option[1], option[2]
                        menu:CreateRadio(name, function() return value == key end, function()
                            self:SetSelection(key)
                            if opts.onChange then opts.onChange(key) end
                        end)
                    end
                end)
            end,
        })
        function button:SetSelection(key)
            value = key
            for _, option in ipairs(opts.options) do
                if option[1] == key then
                    self.label:SetText(opts.title .. " · " .. option[2])
                    self:SetActive(key ~= nil)
                    break
                end
            end
        end
        button:SetSelection(value)
        return button
    end

    function ui.Input(parent, opts)
        opts = opts or {}
        local input = CreateFrame("EditBox", opts.name, parent)
        input:SetAutoFocus(false)
        input:SetFontObject(opts.font or "GameFontHighlightSmall")
        input:SetTextColor(unpack(colors.foreground))
        input:SetHeight(sizes[opts.size or "default"])
        if opts.width then input:SetWidth(opts.width) end
        if opts.maxLetters then input:SetMaxLetters(opts.maxLetters) end
        input:SetTextInsets(8, opts.clearable and 26 or 8, 0, 0)
        surface(input)
        input:SetSurface(colors.background, colors.input)
        input:SetScript("OnEditFocusGained", function(self) self:SetSurface(colors.background, colors.ring) end)
        input:SetScript("OnEditFocusLost", function(self) self:SetSurface(colors.background, colors.input) end)
        input:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
        local hint = ui.Label(input, {
            text = opts.placeholder or "", color = colors.mutedForeground, font = "GameFontHighlightSmall",
        })
        hint:SetPoint("LEFT", 8, 0)
        local clear
        if opts.clearable then
            clear = ui.Button(input, { text = "×", variant = "ghost", width = 20, size = "xs",
                onClick = function() input:SetText("") end })
            clear:SetPoint("RIGHT", -3, 0)
            clear:Hide()
        end
        input:SetScript("OnTextChanged", function(self, userInput)
            local empty = (self:GetText() or "") == ""
            hint:SetShown(empty)
            if clear then clear:SetShown(not empty) end
            if opts.onChange then opts.onChange(self, userInput) end
        end)
        return input
    end

    function ui.Progress(parent, opts)
        opts = opts or {}
        local bar = CreateFrame("StatusBar", nil, parent)
        bar:SetHeight(opts.height or 4)
        bar:SetStatusBarTexture("Interface\\Buttons\\WHITE8X8")
        bar:SetStatusBarColor(unpack(opts.color or colors.primary))
        local track = bar:CreateTexture(nil, "BACKGROUND")
        track:SetAllPoints()
        track:SetColorTexture(unpack(colors.secondary))
        function bar:SetProgress(value, total)
            self:SetMinMaxValues(0, math.max(1, total))
            self:SetValue(math.min(math.max(0, value), total))
        end
        bar:SetProgress(0, 1)
        return bar
    end

    return ui
end

library.revision = REVISION
_G.LycUI = library
