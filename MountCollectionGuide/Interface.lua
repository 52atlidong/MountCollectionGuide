local addonName, guide = ...

local ui = guide.UI
local colors = ui.colors
local ACCENT, TEXT, MUTED = colors.success, colors.foreground, colors.mutedForeground
local BASE, PANEL, HOVER, SELECTED = colors.background, colors.card, colors.secondary, colors.accent
local MAIN_WIDTH, MAIN_HEIGHT = 1240, 642
local MOUNT_ROW_COUNT, MOUNT_ROW_HEIGHT, MOUNT_ROW_STEP, MOUNT_LIST_TOP = 13, 28, 31, 101
local DETAIL_BUTTON_WIDTH, DETAIL_BUTTON_GAP = 86, 6
local PREVIEW_WIDTH, PREVIEW_DELAY = 320, .22
local PREVIEW_CACHE_SIZE, SEARCH_DELAY = 3, .10
local PREVIEW_DISTANCE, MIN_PREVIEW_DISTANCE, MAX_PREVIEW_DISTANCE = 2.1, 1, 5
local PREVIEW_ZOOM_STEP = 1.2

local window, editor, linkDialog, animaDialog
local companionPanels, watchedPanels = {}, {}
local escapeRegistered = false
local catalog, results = nil, {}
local searchTimer
local selected, filter
local catalogFilters = {}
local renderRows, renderDetails, refreshResults, openEditor
local filters = {
    { "all", "全部", 60 },
    { "missing", "未获得", 74 },
    { "favorites", "收藏", 74 },
    { "unknown", "商人未知", 82 },
}

local function frame(parent, name, background)
    return ui.Card(parent, { name = name, background = background })
end

local function text(parent, font, color)
    return ui.Label(parent, { font = font, color = color })
end

local function button(parent, title, width, action, variant)
    return ui.Button(parent, { text = title, width = width, onClick = action, size = "sm", variant = variant or "outline" })
end

local function openWindow(panel)
    panel:SetShown(true)
    panel:Raise()
end

local function feedback(message)
    window.feedback:SetText(message or "")
end

local function setEscapeClosesGuide(enabled)
    if escapeRegistered == enabled then return end
    escapeRegistered = enabled
    local name = window:GetName()
    if enabled then
        tinsert(UISpecialFrames, name)
    else
        for i, frameName in ipairs(UISpecialFrames) do
            if frameName == name then
                table.remove(UISpecialFrames, i)
                break
            end
        end
    end
end

local function showBehind(panel)
    if not panel or not panel:IsShown() then return end
    companionPanels[panel] = true
    window:SetFrameStrata("LOW")
    setEscapeClosesGuide(false)
    if watchedPanels[panel] then return end
    watchedPanels[panel] = true
    panel:HookScript("OnHide", function(self)
        if not companionPanels[self] then return end
        companionPanels[self] = nil
        if next(companionPanels) then return end
        window:SetFrameStrata("DIALOG")
        -- A game panel can close partway through the current Escape key press.
        C_Timer.After(0, function()
            if not next(companionPanels) then setEscapeClosesGuide(true) end
        end)
    end)
end

local function openSystemPanel(errorMessage, panel)
    if errorMessage then feedback(errorMessage) else showBehind(panel) end
end

local function openAcquisitionMap(point)
    local message = guide.MarkMap(point)
    feedback(message)
    if WorldMapFrame and WorldMapFrame:IsShown() then
        print("|cff3bd1b5" .. guide.Title .. "|r  " .. message)
        showBehind(WorldMapFrame)
    end
end

local function showWowhead(url)
    if not url then return end
    if not linkDialog then
        local dialog = ui.Dialog(UIParent, { name = "MountCollectionGuideWowheadDialog", width = 458, height = 111 })
        local title = text(dialog, "GameFontNormalLarge", ACCENT)
        title:SetPoint("TOPLEFT", 16, -13)
        title:SetText("Wowhead 链接")
        local close = button(dialog, "关闭", 56, function() dialog:Hide() end)
        close:SetPoint("TOPRIGHT", -12, -8)
        local field = ui.Input(dialog, { width = 416, size = "sm" })
        field:SetPoint("TOPLEFT", 19, -44)
        field:SetAutoFocus(false)
        field:SetScript("OnEscapePressed", function() dialog:Hide() end)
        field:SetScript("OnEnterPressed", function(self) self:HighlightText() end)
        local hint = text(dialog, "GameFontHighlightSmall", MUTED)
        hint:SetPoint("BOTTOMLEFT", 16, 14)
        hint:SetText("链接已选中，按 Ctrl+C 复制。")
        dialog:SetScript("OnHide", function() field:ClearFocus() end)
        dialog.field = field
        linkDialog = dialog
    end
    linkDialog.field:SetText(url)
    openWindow(linkDialog)
    linkDialog.field:SetFocus()
    linkDialog.field:HighlightText()
end

local function filterMenu(parent, key, caption, options)
    local items = { { nil, "全部" } }
    local saved = guide.savedFilters[key]
    if key == "expansion" then
        -- An absent preference follows the server. An explicit "all" must survive reload.
        items[#items + 1] = { "current", "跟随当前资料片" }
        if saved ~= "all" then catalogFilters.expansion = "current" end
    end
    for _, option in ipairs(options) do
        items[#items + 1] = option
        if saved == option[1] then catalogFilters[key] = saved end
    end
    return ui.Select(parent, { title = caption, options = items, value = catalogFilters[key], width = 150, size = "sm",
        onChange = function(value)
            catalogFilters[key] = value
            guide.savedFilters[key] = value or "all"
            feedback()
            refreshResults(true)
        end })
end

local function formatMountStatus(mount)
    if mount.temporary then return "临时坐骑", MUTED end
    if mount.collected == true then return "已获得", ACCENT end
    if mount.collected == false then return "未获得", MUTED end
    return "获得状态未知", MUTED
end

local function createMountRow(parent)
    local row = CreateFrame("Button", nil, parent, "BackdropTemplate")
    row:SetHeight(MOUNT_ROW_HEIGHT)
    row:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8" })
    row:SetBackdropColor(unpack(PANEL))
    row.icon = row:CreateTexture(nil, "ARTWORK")
    row.icon:SetPoint("LEFT", 5, 0)
    row.icon:SetSize(20, 20)
    row.name = text(row, "GameFontHighlightSmall")
    row.name:SetPoint("LEFT", row.icon, "RIGHT", 7, 0)
    row.name:SetWordWrap(false)
    row.status = text(row, "GameFontHighlightSmall", MUTED)
    row.status:SetPoint("RIGHT", -7, 0)
    row.status:SetJustifyH("RIGHT")
    row.status:SetWordWrap(false)
    row.name:SetPoint("RIGHT", row.status, "LEFT", -6, 0)
    row:SetScript("OnEnter", function(self)
        if self.mount and self.mount ~= selected then self:SetBackdropColor(unpack(HOVER)) end
    end)
    row:SetScript("OnLeave", function(self)
        self:SetBackdropColor(unpack(self.mount == selected and SELECTED or PANEL))
    end)
    row:SetScript("OnClick", function(self)
        if not self.mount then return end
        selected = self.mount
        feedback()
        renderRows()
        renderDetails(true)
    end)
    return row
end

renderRows = function()
    local offset = math.floor(window.slider:GetValue())
    for i, row in ipairs(window.rows) do
        local mount = results[offset + i]
        row.mount = mount
        row:SetShown(mount ~= nil)
        if mount then
            local status, color = formatMountStatus(mount)
            if mount.collected == false and not mount.temporary then
                status = mount.locationHint or mount.difficultyLabel
                color = colors[mount.difficultyTone] or TEXT
            end
            row.icon:SetTexture(mount.icon)
            row.name:SetText(guide.IsFavorite(mount.id) and ("|cfffac25c★|r " .. mount.name) or mount.name)
            row.status:SetText(status)
            row.status:SetWidth(mount.locationHint and 104 or 72)
            row.status:SetTextColor(unpack(color))
            row:SetBackdropColor(unpack(mount == selected and SELECTED or PANEL))
        end
    end
end

local function createSourceRow(card)
    local row = CreateFrame("Button", nil, card)
    row.label = text(row, "GameFontHighlight")
    row.label:SetPoint("TOPLEFT")
    row.label:SetPoint("TOPRIGHT")
    row.label:SetWordWrap(true)
    row:SetScript("OnClick", function(self)
        if self.point then openAcquisitionMap(self.point) end
    end)
    row:SetScript("OnEnter", function(self)
        if not self.point then return end
        self.label:SetTextColor(unpack(TEXT))
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetText(guide.LocationText(self.point, true), unpack(ACCENT))
        GameTooltip:AddLine(self.point.x and "点击在地图上标记" or "点击打开区域地图", 1, 1, 1)
        GameTooltip:Show()
    end)
    row:SetScript("OnLeave", function(self)
        if self.point then self.label:SetTextColor(unpack(ACCENT)) end
        if GameTooltip:IsOwned(self) then GameTooltip:Hide() end
    end)
    return row
end

local function createSourceCard(view, kind)
    local card = frame(view, nil, BASE)
    local heading = text(card, "GameFontHighlight", ACCENT)
    heading:SetPoint("TOPLEFT", 10, -10)
    heading:SetText(guide.SourceDescription({ [kind] = true }))
    card.rows = {}
    local controls = {}
    card.controls = controls
    if kind == "vendor" then
        controls.editVendor = button(card, "编辑商人", DETAIL_BUTTON_WIDTH, openEditor)
        controls.unknownVendor = button(card, "标为未知", DETAIL_BUTTON_WIDTH, function()
            guide.SetMerchant(selected.id, false)
            feedback("已标记商人未知。")
            refreshResults()
        end)
        controls.restoreVendor = button(card, "恢复来源", DETAIL_BUTTON_WIDTH, function()
            guide.SetMerchant(selected.id, nil)
            feedback("已恢复资料来源。")
            refreshResults()
        end)
    end
    controls.editLocation = button(card, "编辑地点", DETAIL_BUTTON_WIDTH, function() openEditor("location", card.editPoint) end)
    controls.restoreLocation = button(card, "恢复地点", DETAIL_BUTTON_WIDTH, function()
        guide.SetLocation(selected.id, nil)
        feedback("已恢复地点。")
        refreshResults()
    end)
    return card
end

local function renderSourceCard(view, section, detail, top)
    local card = view.sourceCards[section.kind]
    if not card then
        card = createSourceCard(view, section.kind)
        view.sourceCards[section.kind] = card
    end
    card:ClearAllPoints()
    card:SetPoint("TOPLEFT", view, "TOPLEFT", 0, top)
    card:SetPoint("TOPRIGHT", view, "TOPRIGHT", 0, top)
    card:Show()

    local y = -32
    for i, entry in ipairs(section.rows) do
        local row = card.rows[i] or createSourceRow(card)
        card.rows[i] = row
        row.point = entry.point and entry.point.mapID and entry.point or nil
        row:ClearAllPoints()
        row:SetPoint("TOPLEFT", card, "TOPLEFT", 9, y)
        row:SetPoint("TOPRIGHT", card, "TOPRIGHT", -9, y)
        local value = entry.value or ""
        if entry.label then value = value == "" and entry.label or (entry.label .. "：" .. value) end
        row.label:SetText(value)
        row.label:SetTextColor(unpack(row.point and ACCENT or (i == 1 and TEXT or MUTED)))
        row:EnableMouse(row.point ~= nil)
        row:Show()
        local height = math.max(20, row.label:GetStringHeight() + 5)
        row:SetHeight(height)
        y = y - height
    end
    for i = #section.rows + 1, #card.rows do
        card.rows[i].point = nil
        card.rows[i]:Hide()
    end

    card.editPoint = section.editLocation
    local controls = card.controls
    local x = 9
    local function place(control, visible)
        if not control then return end
        control:SetShown(visible)
        if not visible then return end
        control:ClearAllPoints()
        control:SetPoint("TOPLEFT", card, "TOPLEFT", x, y - 3)
        x = x + DETAIL_BUTTON_WIDTH + DETAIL_BUTTON_GAP
    end
    place(controls.editVendor, true)
    place(controls.unknownVendor, true)
    place(controls.restoreVendor, detail.vendorOverride)
    place(controls.editLocation, card.editPoint ~= nil)
    place(controls.restoreLocation, card.editPoint ~= nil and detail.locationOverride)
    if x > 9 then y = y - 28 end

    card:SetHeight(-y + 6)
    return top - card:GetHeight() - 8
end

local function cancelPreview(preview)
    if preview.timer then preview.timer:Cancel() end
    preview.timer, preview.pendingID = nil, nil
end

local function updateZoomControls(preview, distance)
    preview.zoomOut:SetEnabled(distance < MAX_PREVIEW_DISTANCE)
    preview.zoomIn:SetEnabled(distance > MIN_PREVIEW_DISTANCE)
end

local function setPreviewDistance(preview, distance)
    distance = math.max(MIN_PREVIEW_DISTANCE, math.min(MAX_PREVIEW_DISTANCE, distance))
    preview.model.distance = distance
    preview.model:SetCamDistanceScale(distance)
    updateZoomControls(preview, distance)
end

local function createPreviewModel(preview)
    local model = CreateFrame("PlayerModel", nil, preview)
    model:SetPoint("TOPLEFT", 4, -32)
    model:SetPoint("BOTTOMRIGHT", -4, 36)
    model:SetKeepModelOnHide(true)
    model:SetPortraitZoom(0)
    model:Hide()
    model:EnableMouseWheel(true)
    model:SetScript("OnMouseWheel", function(self, delta)
        if self:IsShown() then setPreviewDistance(preview, self.distance / PREVIEW_ZOOM_STEP ^ delta) end
    end)
    return model
end

local function showPreviewModel(preview, model)
    if preview.model ~= model then preview.model:Hide() end
    if model then
        preview.model = model
        model:Show()
        updateZoomControls(preview, model.distance)
    end
    preview.zoom:SetShown(model ~= nil)
    preview.icon:SetShown(model == nil)
    preview.status:SetShown(model == nil)
end

local function renderPreview(preview, mount, displayID)
    preview:SetShown(mount ~= nil)
    if not mount then
        cancelPreview(preview)
        return
    end
    preview.icon:SetTexture(mount.icon)
    if preview.timer and preview.pendingID == displayID then return end
    cancelPreview(preview)

    local models = preview.models
    for i, model in ipairs(models) do
        if displayID and model.displayID == displayID then
            table.remove(models, i)
            table.insert(models, 1, model)
            showPreviewModel(preview, model)
            return
        end
    end

    showPreviewModel(preview)
    if not displayID or displayID <= 0 then
        preview.status:SetText("图鉴未提供预览模型")
        return
    end
    if preview.failedID == displayID then
        preview.status:SetText("无法加载预览模型")
        return
    end

    preview.status:SetText("加载模型…")
    preview.pendingID = displayID
    preview.timer = C_Timer.NewTimer(PREVIEW_DELAY, function()
        preview.timer, preview.pendingID = nil, nil
        if not window:IsShown() or not preview:IsShown() then return end

        local model = models[#models]
        if model.displayID and #models < PREVIEW_CACHE_SIZE then
            model = createPreviewModel(preview)
        else
            table.remove(models)
        end
        local loaded = pcall(model.SetDisplayInfo, model, displayID)
        model.displayID = loaded and displayID or nil
        if loaded then
            model:SetCamera(2)
            model:SetPosition(0, 0, 0)
            model:RefreshCamera()
            model.distance = PREVIEW_DISTANCE
            model:SetCamDistanceScale(model.distance)
            model:SetFacing(.4)
            table.insert(models, 1, model)
            preview.failedID = nil
            showPreviewModel(preview, model)
        else
            model:ClearModel()
            table.insert(models, model)
            preview.failedID = displayID
            preview.status:SetText("无法加载预览模型")
        end
    end)
end

renderDetails = function(resetScroll)
    local view = window.view
    local summary = window.summary
    local mount = selected
    if resetScroll then window.detailScroll:SetVerticalScroll(0) end
    if window.achievementEditorID and (not mount or window.achievementEditorID ~= mount.id) then
        window.achievementEditorID = nil
        view.achievementInput:SetText("")
        view.achievementInput:ClearFocus()
    end
    summary:SetShown(mount ~= nil)
    window.detailScroll:SetShown(mount ~= nil)
    window.noSelection:SetShown(mount == nil)
    if not mount then
        window.detail = nil
        renderPreview(window.preview)
        return
    end

    local detail = guide.Detail(mount)
    window.detail = detail
    renderPreview(window.preview, mount, detail.displayID)
    summary.name:SetText(mount.name)
    summary.icon:SetTexture(mount.icon)
    local favorite = guide.IsFavorite(mount.id)
    summary.favorite.label:SetText(favorite and "取消收藏" or "加入收藏")
    summary.favorite:SetActive(favorite)
    local mountStatus, color = formatMountStatus(mount)
    summary.metadata:SetText(("%s · 坐骑 #%d · 法术 #%d"):format(mountStatus, mount.id, mount.spellID))
    summary.metadata:SetTextColor(unpack(color))
    view.classification:SetText(guide.ExpansionNames[mount.expansion] .. "  ·  "
        .. guide.SourceDescription(detail.sourceKinds))
    local y = view.requirements:Render(mount.id, detail.report)
    summary.wowhead:SetEnabled(guide.WowheadURL(mount) ~= nil)
    for _, card in pairs(view.sourceCards) do card:Hide() end
    local sections, notes = guide.SourceSections(mount, detail)
    for _, section in ipairs(sections) do
        if #section.rows > 0 or section.editLocation then y = renderSourceCard(view, section, detail, y) end
    end

    local canLinkAchievement = detail.report.hasAchievements or not (detail.sourceKinds.trading or detail.sourceKinds.temporary)
    local editing = canLinkAchievement and window.achievementEditorID == mount.id
    view.achievementInput:SetShown(editing)
    view.achievementAdd:SetShown(editing)
    view.achievementEdit:SetShown(canLinkAchievement and not editing)
    if editing then
        view.achievementInput:ClearAllPoints()
        view.achievementInput:SetPoint("TOPLEFT", 5, y - 1)
        y = y - 33
    elseif canLinkAchievement then
        view.achievementEdit:ClearAllPoints()
        view.achievementEdit:SetPoint("TOPLEFT", 0, y)
        y = y - 32
    end

    view.sourceHeading:SetShown(notes ~= "")
    view.source:SetShown(notes ~= "")
    if notes ~= "" then
        view.sourceHeading:ClearAllPoints()
        view.sourceHeading:SetPoint("TOPLEFT", 0, y)
        view.source:SetText(notes)
        y = y - 24 - view.source:GetStringHeight()
    end
    view:SetHeight(math.max(window.detailScroll:GetHeight(), -y))
end

refreshResults = function(resetScroll)
    local selectedID = selected and selected.id
    selected = nil
    local query = guide.Trim(window.search:GetText() or "")
    local options = { expansion = catalogFilters.expansion, source = catalogFilters.source }
    local followCurrent = options.expansion == "current"
    if followCurrent then options.expansion = guide.CurrentExpansion() end
    local collected, total
    results, collected, total = guide.Filter(catalog, query, filter, options)
    -- Widen only an empty search result. Keep the default intact for the next query.
    if followCurrent then
        local menu = window.expansionMenu
        local expansionName = guide.ExpansionNames[options.expansion]
        if options.expansion and query ~= "" and #results == 0 then
            local wider, widerCollected, widerTotal = guide.Filter(catalog, query, filter, { source = options.source })
            if #wider > 0 or (total == 0 and widerTotal > 0) then
                results, collected, total = wider, widerCollected, widerTotal
                feedback("当前资料片没有匹配项，已搜索全部资料片。")
                expansionName = nil
            end
        end
        menu.label:SetText("资料片 · " .. (expansionName or "全部"))
        menu:SetActive(expansionName ~= nil)
    end
    local selectedIndex
    for i, mount in ipairs(results) do
        if mount.id == selectedID then
            selected, selectedIndex = mount, i
            break
        end
    end
    if not selected then selected, selectedIndex = results[1], 1 end
    local slider = window.slider
    slider:SetMinMaxValues(0, math.max(0, #results - #window.rows))
    slider:SetShown(#results > #window.rows)
    if resetScroll then slider:SetValue(math.max(0, (selectedIndex or 1) - #window.rows)) end
    window.count:SetText(("已获得 %d / %d 只坐骑"):format(collected, total))
    local complete = filter == "missing" and total > 0 and collected == total
    local emptyText = "没有匹配的坐骑。"
    if complete then
        emptyText = "符合条件的坐骑已全部获得。"
    elseif filter == "favorites" then
        emptyText = "当前筛选下没有收藏。\n在坐骑详情中点击「加入收藏」。"
    end
    window.noResults:SetText(emptyText)
    window.noResults:SetShown(#results == 0)
    if selectedID ~= (selected and selected.id) then window.achievementInput:SetText("") end
    if editor and editor:IsShown() and (not selected or selected.id ~= editor.mountID) then editor:Hide() end
    renderRows()
    renderDetails(resetScroll or selectedID ~= (selected and selected.id))
end

local function addAchievement(self)
    if not selected then return end
    local id = guide.AchievementID(self:GetText() or "")
    if not id or not guide.Achievement(id) then
        feedback("请输入有效的成就 ID 或成就链接。")
        return
    end
    guide.SetAchievement(selected.id, id, true)
    window.achievementEditorID = nil
    self:SetText("")
    self:ClearFocus()
    feedback("已关联成就 #" .. id .. "。")
    refreshResults()
end

local function createEditor()
    local dialog = ui.Dialog(UIParent, { name = "MountCollectionGuideMerchantEditor", width = 390, height = 270 })
    dialog.title = text(dialog, "GameFontNormalLarge", ACCENT)
    dialog.title:SetPoint("TOPLEFT", 16, -16)

    dialog.fields = {}
    local labels = {
        { "name", "商人中文名", 207 },
        { "location", "地点", 207 },
        { "mapID", "地图 ID", 86 },
        { "x", "坐标 X（0–100）", 86 },
        { "y", "坐标 Y（0–100）", 86 },
    }
    for i, field in ipairs(labels) do
        local key, label, width = unpack(field)
        local caption = text(dialog, "GameFontHighlightSmall", MUTED)
        caption:SetPoint("TOPLEFT", 16, -50 - (i - 1) * 29)
        caption:SetText(label)
        if key == "name" then dialog.nameLabel = caption end
        local entry = ui.Input(dialog, { width = width, size = "sm" })
        entry:SetPoint("LEFT", dialog, "TOPLEFT", 148, -55 - (i - 1) * 29)
        entry:SetAutoFocus(false)
        entry:SetMaxLetters((key == "name" or key == "location") and 96 or 16)
        entry:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
        entry:SetScript("OnEnterPressed", function(self) self:ClearFocus() end)
        dialog.fields[key] = entry
    end
    dialog.message = text(dialog, "GameFontHighlightSmall", ACCENT)
    dialog.message:SetPoint("BOTTOMLEFT", 16, 47)
    local current = button(dialog, "使用当前位置", 106, function()
        local map = guide.Read(C_Map.GetBestMapForUnit("player"), "number")
        local pos = map and guide.Read(C_Map.GetPlayerMapPosition(map, "player"), "table")
        if not pos then dialog.message:SetText("当前地图无法读取角色坐标。"); return end
        local x, y = pos:GetXY()
        x, y = guide.Read(x, "number"), guide.Read(y, "number")
        if not x or not y then dialog.message:SetText("当前地图无法读取角色坐标。"); return end
        dialog.fields.mapID:SetText(tostring(map))
        dialog.fields.location:SetText(guide.MapName(map) or "")
        dialog.fields.x:SetText(("%.2f"):format(x * 100))
        dialog.fields.y:SetText(("%.2f"):format(y * 100))
        dialog.message:SetText("")
    end)
    current:SetPoint("BOTTOMLEFT", 16, 14)
    local cancel = button(dialog, "取消", 66, function() dialog:Hide() end)
    cancel:SetPoint("BOTTOMRIGHT", -16, 14)
    local save = button(dialog, "保存", 66, function()
        local fields = dialog.fields
        local name, location = guide.Trim(fields.name:GetText()), guide.Trim(fields.location:GetText())
        local rawMap = guide.Trim(fields.mapID:GetText())
        local rawX, rawY = guide.Trim(fields.x:GetText()), guide.Trim(fields.y:GetText())
        local map, x, y = guide.PositiveID(rawMap), tonumber(rawX), tonumber(rawY)
        if name == "" then dialog.message:SetText("请输入名称。"); return end
        if rawMap ~= "" and not guide.MapName(map) then dialog.message:SetText("请输入有效的地图 ID。"); return end
        if (rawX ~= "" or rawY ~= "") and not (map and x and y and x >= 0 and x <= 100 and y >= 0 and y <= 100) then
            dialog.message:SetText("坐标需要有效地图 ID 和一对 0–100 的数字。")
            return
        end
        local previous = dialog.previous
        local samePosition = previous and previous.mapID == map and previous.x == x and previous.y == y
        local point = {
            name = name, location = location ~= "" and location or nil, mapID = map, x = x, y = y,
            parentMapID = samePosition and previous.parentMapID or nil,
            npcID = previous and previous.name == name and previous.npcID or nil,
        }
        if dialog.isLocation then
            guide.SetLocation(dialog.mountID, point)
            feedback("已保存获取地点。")
        else
            guide.SetMerchant(dialog.mountID, point)
            feedback("已保存商人资料。")
        end
        dialog:Hide()
        refreshResults()
    end)
    save:SetVariant("default")
    save:SetPoint("RIGHT", cancel, "LEFT", -8, 0)
    dialog:Hide()
    return dialog
end

openEditor = function(mode, point)
    if not selected then return end
    editor = editor or createEditor()
    editor.mountID = selected.id
    editor.isLocation = mode == "location"
    editor.title:SetText(editor.isLocation and "编辑获取地点" or "编辑商人")
    editor.nameLabel:SetText(editor.isLocation and "地点名称" or "商人中文名")
    if editor.isLocation then
        editor.previous = point
    else
        editor.previous = window.detail.vendor
    end
    editor.message:SetText("")
    for key, field in pairs(editor.fields) do
        local value = editor.previous and editor.previous[key]
        field:SetText(value and tostring(value) or "")
    end
    openWindow(editor)
end

local function showAnima()
    if animaDialog then
        animaDialog.search:SetText("")
        animaDialog.onlyBoxes:SetActive(false)
        animaDialog:Refresh(1)
        openWindow(animaDialog)
        return
    end
    local panel = ui.Dialog(UIParent, { name = "MountCollectionGuideAnima", width = 584, height = 490 })
    animaDialog = panel
    panel:SetClampedToScreen(true)
    panel:SetMovable(true)
    panel:RegisterForDrag("LeftButton")
    panel:SetScript("OnDragStart", function() panel:StartMoving() end)
    panel:SetScript("OnDragStop", function() panel:StopMovingOrSizing() end)
    local function label(x, y, width, color, align, font)
        local line = ui.Label(panel, { color = color, align = align, font = font or "GameFontHighlightSmall" })
        line:SetPoint("TOPLEFT", x, -y)
        line:SetWidth(width)
        line:SetWordWrap(false)
        return line
    end
    label(16, 14, 320, ACCENT, "LEFT", "GameFontNormalLarge"):SetText("贮藏心能 · 角色总览")
    button(panel, "关闭", 56, function() panel:Hide() end):SetPoint("TOPRIGHT", -14, -10)
    panel.summary = label(16, 44, 552, TEXT, "LEFT", "GameFontHighlight")
    panel.search = ui.Input(panel, { placeholder = "搜索角色或服务器", width = 320, size = "sm",
        clearable = true, onChange = function() panel:Refresh(1) end })
    panel.search:SetPoint("TOPLEFT", 16, -70)
    panel.onlyBoxes = button(panel, "只看可换箱", 102, function(self)
        self:SetActive(not self.active)
        panel:Refresh(1)
    end)
    panel.onlyBoxes:SetPoint("TOPLEFT", 344, -70)
    button(panel, "标记奥·达拉", 114, function()
        local message = guide.MarkMap({ name = "奥·达拉", mapID = 1671, x = 59.95, y = 70.6 })
        print("|cff3bd1b5" .. guide.Title .. "|r  " .. message)
        if WorldMapFrame and WorldMapFrame:IsShown() then
            panel:Hide()
            if window and window:IsShown() then showBehind(WorldMapFrame) end
        end
    end):SetPoint("TOPLEFT", 454, -70)

    local columns = {
        { "角色 · 服务器", 16, 193 }, { "盟约", 213, 70 }, { "心能", 286, 65, "RIGHT" },
        { "可换箱", 357, 55, "RIGHT" }, { "记录时间", 421, 147, "RIGHT" },
    }
    local covenants = { "格里恩", "温西尔", "法夜", "通灵领主" }
    for _, col in ipairs(columns) do label(col[2], 109, col[3], MUTED, col[4]):SetText(col[1]) end
    local rule = ui.Separator(panel)
    rule:SetPoint("TOPLEFT", 16, -129)
    rule:SetPoint("TOPRIGHT", -16, -129)
    local pageSize, page = 10, 1
    panel.rows = {}
    for i = 1, pageSize do
        local cells = {}
        for j, col in ipairs(columns) do
            cells[j] = label(col[2], 138 + (i - 1) * 26, col[3], j == 5 and MUTED or TEXT, col[4])
        end
        panel.rows[i] = cells
    end
    panel.empty = label(16, 233, 552, MUTED, "CENTER")
    panel.page = label(16, 405, 350, MUTED)
    panel.previous = button(panel, "上一页", 76, function() panel:Refresh(page - 1) end)
    panel.previous:SetPoint("TOPRIGHT", -100, -398)
    panel.nextPage = button(panel, "下一页", 76, function() panel:Refresh(page + 1) end)
    panel.nextPage:SetPoint("TOPRIGHT", -16, -398)
    panel:EnableMouseWheel(true)
    panel:SetScript("OnMouseWheel", function(_, delta) panel:Refresh(page + (delta > 0 and -1 or 1)) end)
    label(16, 437, 552, MUTED):SetText("同子账号角色登录后自动记录，仅显示上次记录时的当前盟约。")
    label(16, 460, 552, MUTED):SetText("奥利波斯二楼飞行点旁，每个角色每 1000 心能可换一箱，零头不能合并。")
    function panel:Refresh(requested)
        local data, matches = guide.AnimaOverview(), {}
        local key = guide.Trim(self.search:GetText() or ""):lower()
        for _, row in ipairs(data.rows) do
            if (not self.onlyBoxes.active or (row.boxes or 0) > 0) and row.label:lower():find(key, 1, true) then
                matches[#matches + 1] = row
            end
        end
        self.summary:SetText(("全部已知合计 %d 心能  ·  可换 %d 箱  ·  已记录 %d / %d 个角色")
            :format(data.total, data.boxes, data.known, #data.rows))
        local pages = math.max(1, math.ceil(#matches / pageSize))
        page = math.min(pages, math.max(1, requested or page))
        self.page:SetText(("符合条件 %d 个角色   ·   第 %d / %d 页"):format(#matches, page, pages))
        self.previous:SetEnabled(page > 1)
        self.nextPage:SetEnabled(page < pages)
        self.empty:SetText(#matches == 0 and "没有符合条件的角色" or "")
        for i, cells in ipairs(self.rows) do
            local row = matches[(page - 1) * pageSize + i]
            for _, cell in ipairs(cells) do cell:SetShown(row ~= nil) end
            if row then
                cells[1]:SetText(row.label)
                cells[1]:SetTextColor(unpack(row.current and ACCENT or TEXT))
                cells[2]:SetText(covenants[row.covenantID] or "—")
                cells[3]:SetText(row.quantity or "未知")
                cells[4]:SetText(row.boxes or "—")
                cells[4]:SetTextColor(unpack((row.boxes or 0) > 0 and ACCENT or MUTED))
                cells[5]:SetText(row.current and "当前角色" or row.stamp or "暂无记录")
            end
        end
    end
    panel:Refresh()
    openWindow(panel)
end

local function buildWindow()
    local panel = frame(UIParent, "MountCollectionGuideFrame", BASE)
    panel:SetSize(MAIN_WIDTH, MAIN_HEIGHT)
    panel:SetPoint("CENTER")
    panel:SetFrameStrata("DIALOG")
    panel:SetMovable(true)
    panel:SetClampedToScreen(true)
    panel:EnableMouse(true)
    local header = CreateFrame("Frame", nil, panel)
    header:SetPoint("TOPLEFT", 0, 0)
    header:SetPoint("TOPRIGHT", 0, 0)
    header:SetHeight(43)
    header:EnableMouse(true)
    header:RegisterForDrag("LeftButton")
    header:SetScript("OnDragStart", function() panel:StartMoving() end)
    header:SetScript("OnDragStop", function() panel:StopMovingOrSizing() end)
    local title = text(header, "GameFontNormalLarge", ACCENT)
    title:SetPoint("LEFT", 16, 0)
    title:SetText(guide.Title)
    local close = button(header, "关闭", 56, function() panel:Hide() end)
    close:SetPoint("RIGHT", -12, 0)
    button(header, "心能总览", 86, showAnima):SetPoint("RIGHT", close, "LEFT", -6, 0)

    local left = frame(panel, nil, PANEL)
    left:SetPoint("TOPLEFT", 12, -44)
    left:SetPoint("BOTTOMLEFT", 12, 44)
    left:SetWidth(326)
    local search = ui.Input(left, { placeholder = "搜索坐骑、商人或编号", size = "sm", clearable = true })
    search:SetPoint("TOPLEFT", 10, -10)
    search:SetPoint("TOPRIGHT", -10, -10)
    panel.search = search
    panel.filterButtons = {}
    local x = 10
    for _, option in ipairs(filters) do
        local key, caption, width = unpack(option)
        local control = button(left, caption, width, function()
            filter = key
            guide.savedFilters.tab = key
            for buttonKey, item in pairs(panel.filterButtons) do item:SetActive(key == buttonKey) end
            feedback()
            refreshResults(true)
        end)
        control:SetPoint("TOPLEFT", x, -42)
        panel.filterButtons[key] = control
        x = x + width + 5
    end
    local savedTab = guide.savedFilters.tab
    filter = panel.filterButtons[savedTab] and savedTab or "missing"
    panel.filterButtons[filter]:SetActive(true)

    local expansionMenu = filterMenu(left, "expansion", "资料片", guide.Expansions)
    panel.expansionMenu = expansionMenu
    expansionMenu:SetPoint("TOPLEFT", 10, -71)
    local sourceMenu = filterMenu(left, "source", "来源", guide.Sources)
    panel.sourceMenu = sourceMenu
    sourceMenu:SetPoint("LEFT", expansionMenu, "RIGHT", 5, 0)

    panel.rows = {}
    for i = 1, MOUNT_ROW_COUNT do
        local row = createMountRow(left)
        row:SetPoint("TOPLEFT", 9, -MOUNT_LIST_TOP - (i - 1) * MOUNT_ROW_STEP)
        row:SetPoint("RIGHT", left, "RIGHT", -22, 0)
        panel.rows[i] = row
    end
    local slider = CreateFrame("Slider", nil, left)
    slider:SetPoint("TOPRIGHT", -7, -MOUNT_LIST_TOP)
    slider:SetSize(8, (MOUNT_ROW_COUNT - 1) * MOUNT_ROW_STEP + MOUNT_ROW_HEIGHT)
    slider:SetOrientation("VERTICAL")
    slider:SetValueStep(1)
    slider:SetObeyStepOnDrag(true)
    local thumb = slider:CreateTexture(nil, "ARTWORK")
    thumb:SetColorTexture(unpack(ACCENT))
    thumb:SetSize(4, 22)
    slider:SetThumbTexture(thumb)
    slider:SetMinMaxValues(0, 0)
    slider:SetValue(0)
    slider:SetScript("OnValueChanged", renderRows)
    panel.slider = slider
    left:EnableMouseWheel(true)
    left:SetScript("OnMouseWheel", function(_, delta)
        local low, high = slider:GetMinMaxValues()
        slider:SetValue(math.min(high, math.max(low, slider:GetValue() - delta * 3)))
    end)
    panel.count = text(left, "GameFontHighlightSmall", MUTED)
    panel.count:SetPoint("BOTTOMLEFT", 10, 11)
    local sortOrder = text(left, "GameFontHighlightSmall", MUTED)
    sortOrder:SetPoint("BOTTOMRIGHT", -10, 11)
    sortOrder:SetText("由易到难")
    panel.noResults = text(left, "GameFontHighlight", MUTED)
    panel.noResults:SetPoint("TOPLEFT", 12, -MOUNT_LIST_TOP - 11)
    panel.noResults:SetPoint("RIGHT", left, "RIGHT", -12, 0)

    local right = frame(panel, nil, PANEL)
    right:SetPoint("TOPLEFT", left, "TOPRIGHT", 10, 0)
    right:SetPoint("BOTTOMRIGHT", panel, "BOTTOMRIGHT", -12, 44)
    panel.noSelection = text(right, "GameFontHighlight", MUTED)
    panel.noSelection:SetPoint("TOPLEFT", 15, -16)
    panel.noSelection:SetText("选择一只坐骑查看资料。")

    local summary = CreateFrame("Frame", nil, right)
    summary:SetPoint("TOPLEFT", 13, -12)
    summary:SetPoint("TOPRIGHT", -13, -12)
    summary:SetHeight(44)
    panel.summary = summary
    summary.wowhead = button(summary, "Wowhead", DETAIL_BUTTON_WIDTH, function()
        if selected then showWowhead(guide.WowheadURL(selected)) end
    end)
    summary.wowhead:SetPoint("RIGHT")
    local journal = button(summary, "图鉴", DETAIL_BUTTON_WIDTH, function()
        if selected then openSystemPanel(guide.OpenMountJournal(selected.id), CollectionsJournal or MountJournal) end
    end)
    journal:SetPoint("RIGHT", summary.wowhead, "LEFT", -DETAIL_BUTTON_GAP, 0)
    summary.favorite = button(summary, "加入收藏", DETAIL_BUTTON_WIDTH, function()
        if not selected then return end
        guide.SetFavorite(selected.id, not guide.IsFavorite(selected.id))
        if filter == "favorites" then
            refreshResults(true)
        else
            renderRows()
            renderDetails()
        end
    end)
    summary.favorite:SetPoint("RIGHT", journal, "LEFT", -DETAIL_BUTTON_GAP, 0)
    summary.icon = summary:CreateTexture(nil, "ARTWORK")
    summary.icon:SetPoint("LEFT")
    summary.icon:SetSize(42, 42)
    local actionsInset = 3 * DETAIL_BUTTON_WIDTH + 2 * DETAIL_BUTTON_GAP + 12
    summary.name = text(summary, "GameFontNormalLarge", TEXT)
    summary.name:SetPoint("TOPLEFT", summary.icon, "TOPRIGHT", 10, -2)
    summary.name:SetPoint("TOPRIGHT", -actionsInset, -3)
    summary.name:SetWordWrap(false)
    summary.metadata = text(summary, "GameFontHighlightSmall", MUTED)
    summary.metadata:SetPoint("BOTTOMLEFT", summary.icon, "BOTTOMRIGHT", 10, 3)
    summary.metadata:SetPoint("BOTTOMRIGHT", -actionsInset, 4)
    summary.metadata:SetWordWrap(false)

    local preview = frame(right, nil, BASE)
    preview:SetPoint("TOPRIGHT", summary, "BOTTOMRIGHT", 0, -12)
    preview:SetPoint("BOTTOMRIGHT", right, "BOTTOMRIGHT", -13, 12)
    preview:SetWidth(PREVIEW_WIDTH)
    panel.preview = preview
    local previewTitle = text(preview, "GameFontHighlight", ACCENT)
    previewTitle:SetPoint("TOPLEFT", 12, -10)
    previewTitle:SetText("坐骑预览")
    preview.model = createPreviewModel(preview)
    preview.models = { preview.model }
    preview.icon = preview:CreateTexture(nil, "ARTWORK")
    preview.icon:SetPoint("CENTER")
    preview.icon:SetSize(54, 54)
    preview.status = text(preview, "GameFontHighlightSmall", MUTED)
    preview.status:SetPoint("TOP", preview.icon, "BOTTOM", 0, -10)
    preview.zoom = CreateFrame("Frame", nil, preview)
    preview.zoom:SetSize(3 * DETAIL_BUTTON_WIDTH + 2 * DETAIL_BUTTON_GAP, 24)
    preview.zoom:SetPoint("BOTTOM", 0, 8)
    preview.zoom:Hide()
    preview.zoomOut = button(preview.zoom, "缩小", DETAIL_BUTTON_WIDTH, function()
        setPreviewDistance(preview, preview.model.distance * PREVIEW_ZOOM_STEP)
    end)
    preview.zoomOut:SetPoint("LEFT")
    local reset = button(preview.zoom, "重置", DETAIL_BUTTON_WIDTH, function()
        setPreviewDistance(preview, PREVIEW_DISTANCE)
    end)
    reset:SetPoint("CENTER")
    preview.zoomIn = button(preview.zoom, "放大", DETAIL_BUTTON_WIDTH, function()
        setPreviewDistance(preview, preview.model.distance / PREVIEW_ZOOM_STEP)
    end)
    preview.zoomIn:SetPoint("RIGHT")

    local scroll = CreateFrame("ScrollFrame", nil, right, "UIPanelScrollFrameTemplate")
    scroll:SetPoint("TOPLEFT", summary, "BOTTOMLEFT", 0, -12)
    scroll:SetPoint("BOTTOMRIGHT", preview, "BOTTOMLEFT", -29, 0)
    panel.detailScroll = scroll
    local view = CreateFrame("Frame", nil, scroll)
    view:SetSize(scroll:GetSize())
    scroll:SetScrollChild(view)
    panel.view = view
    view.classification = text(view, "GameFontHighlightSmall", MUTED)
    view.classification:SetPoint("TOPLEFT", 0, -3)
    view.classification:SetPoint("TOPRIGHT", 0, -3)
    view.classification:SetWordWrap(false)
    view.requirements = guide.CreateRequirementView(view, {
        open = function(id) openSystemPanel(guide.OpenAchievement(id), AchievementFrame) end,
        material = function(id) showWowhead(guide.WowheadURL({ itemID = id })) end,
        mark = openAcquisitionMap,
        quest = function(id, name)
            local panel, message, url = guide.OpenQuest(id, name)
            feedback(message)
            if panel then showBehind(panel) end
            if url then showWowhead(url) end
        end,
        refresh = function() renderDetails() end,
        unlink = function(id)
            guide.SetAchievement(selected.id, id, false)
            feedback("已移除手动关联。")
            refreshResults()
        end,
    })
    view.sourceCards = {}
    local achievementInput = ui.Input(view, {
        width = 238, size = "sm", maxLetters = 255, placeholder = "输入成就 ID 或粘贴成就链接",
    })
    achievementInput:SetScript("OnEscapePressed", function(self)
        self:ClearFocus()
        self:SetText("")
        window.achievementEditorID = nil
        renderDetails()
    end)
    achievementInput:SetScript("OnEnterPressed", addAchievement)
    view.achievementEdit = button(view, "关联成就", DETAIL_BUTTON_WIDTH, function()
        window.achievementEditorID = selected.id
        feedback()
        renderDetails()
        achievementInput:SetFocus()
    end)
    local add = button(view, "保存关联", DETAIL_BUTTON_WIDTH, function() addAchievement(achievementInput) end)
    add:SetVariant("default")
    add:SetPoint("LEFT", achievementInput, "RIGHT", DETAIL_BUTTON_GAP, 0)
    view.achievementAdd = add
    view.achievementInput = achievementInput
    panel.achievementInput = achievementInput

    view.sourceHeading = text(view, "GameFontHighlight", ACCENT)
    view.sourceHeading:SetText("图鉴补充")
    view.source = text(view, "GameFontHighlightSmall", MUTED)
    view.source:SetPoint("TOPLEFT", view.sourceHeading, "BOTTOMLEFT", 0, -6)
    view.source:SetWidth(view:GetWidth())
    view.source:SetWordWrap(true)
    view.source:SetSpacing(3)

    panel.feedback = text(panel, "GameFontHighlightSmall", ACCENT)
    panel.feedback:SetPoint("BOTTOMLEFT", 14, 15)
    panel.feedback:SetPoint("RIGHT", panel, "RIGHT", -14, 0)
    panel:SetScript("OnHide", function()
        cancelPreview(preview)
        if editor then editor:Hide() end
        if linkDialog then linkDialog:Hide() end
    end)
    local function fitWindow()
        local width, height = UIParent:GetSize()
        if width > 24 and height > 24 then
            panel:SetScale(math.min(1, (width - 24) / MAIN_WIDTH, (height - 24) / MAIN_HEIGHT))
        end
    end
    panel:SetScript("OnShow", fitWindow)
    panel:Hide()
    return panel
end

local function show(query)
    window = window or buildWindow()
    if not next(companionPanels) then setEscapeClosesGuide(true) end
    if not catalog or #catalog == 0 then catalog = guide.BuildCatalog() end
    if searchTimer then
        searchTimer:Cancel()
        searchTimer = nil
    end
    openWindow(window)
    if query ~= "" then
        feedback()
        window.settingSearch = true
        window.search:SetText(query)
        window.settingSearch = nil
    end
    refreshResults(true)
    guide.StartAchievementIndex(function()
        if not window:IsShown() then return end
        refreshResults()
    end)
end

local refreshPending = false
local events = CreateFrame("Frame")
events:RegisterEvent("ADDON_LOADED")
events:SetScript("OnEvent", function(self, event, argument)
    if event == "ADDON_LOADED" then
        if argument ~= addonName then return end
        guide.InitSavedData()
        self:UnregisterEvent("ADDON_LOADED")
        self:RegisterEvent("NEW_MOUNT_ADDED")
        self:RegisterEvent("ACHIEVEMENT_EARNED")
        self:RegisterEvent("CRITERIA_UPDATE")
        self:RegisterEvent("QUEST_TURNED_IN")
        self:RegisterEvent("QUEST_ACCEPTED")
        self:RegisterEvent("QUEST_REMOVED")
        self:RegisterEvent("PLAYER_LEVEL_UP")
        self:RegisterEvent("UPDATE_FACTION")
        self:RegisterEvent("BAG_UPDATE_DELAYED")
        self:RegisterEvent("BANKFRAME_OPENED")
        self:RegisterEvent("BANKFRAME_CLOSED")
        self:RegisterEvent("PLAYER_LOGOUT")
        self:RegisterEvent("CURRENCY_DISPLAY_UPDATE")
        self:RegisterEvent("PLAYER_MONEY")
        self:RegisterEvent("MAJOR_FACTION_RENOWN_LEVEL_CHANGED")
        self:RegisterEvent("COVENANT_SANCTUM_RENOWN_LEVEL_CHANGED")
        self:RegisterEvent("COVENANT_CHOSEN")
        self:RegisterEvent("GARRISON_UPDATE")
        self:RegisterEvent("ZONE_CHANGED_NEW_AREA")
        self:RegisterEvent("ZONE_CHANGED_INDOORS")
        self:RegisterEvent("ZONE_CHANGED")
        self:RegisterEvent("PLAYER_ENTERING_WORLD")
        return
    end
    if event:match("^ZONE_CHANGED") then
        local vendor = window and window.detail and window.detail.vendor
        if vendor and guide.VindicaarUpperDeck[vendor.mapID] and window:IsShown() then renderDetails(false) end
        return
    end
    guide.InventoryEvent(event)
    if animaDialog and animaDialog:IsShown() and (event == "CURRENCY_DISPLAY_UPDATE"
        or event == "COVENANT_CHOSEN" or event == "PLAYER_ENTERING_WORLD") then
        animaDialog:Refresh()
    end
    if event == "PLAYER_LOGOUT" then return end
    if event == "NEW_MOUNT_ADDED" then catalog = nil end
    local progressChanged
    if event == "CRITERIA_UPDATE" or event == "ACHIEVEMENT_EARNED" or event == "PLAYER_ENTERING_WORLD" then
        progressChanged = guide.InvalidateAchievementProgress()
    end
    if event == "PLAYER_ENTERING_WORLD" or event:match("^QUEST_") then guide.InvalidateQuestLog() end
    if not window or not window:IsShown() then return end
    if event == "NEW_MOUNT_ADDED" then
        catalog = guide.BuildCatalog()
        refreshResults(true)
    elseif event == "CRITERIA_UPDATE" then
        if (progressChanged or (window.detail and window.detail.report.hasAchievements)) and not self.criteriaPending then
            self.criteriaPending = true
            C_Timer.After(.5, function()
                self.criteriaPending = nil
                if window:IsShown() then refreshResults() end
            end)
        end
    elseif event == "COVENANT_CHOSEN" then
        refreshResults()
    elseif not refreshPending then
        refreshPending = true
        C_Timer.After(.15, function()
            refreshPending = false
            if window and window:IsShown() then refreshResults() end
        end)
    end
end)

SLASH_MOUNTCOLLECTIONGUIDE1 = "/mcg"
SlashCmdList.MOUNTCOLLECTIONGUIDE = function(input)
    local query = guide.Trim(input or "")
    if query == "心能" or query:lower() == "anima" then return showAnima() end
    if window and window:IsShown() and query == "" then
        window:Hide()
        return
    end
    local newWindow = not window
    show(query)
    if newWindow then
        window.search:HookScript("OnTextChanged", function()
            if window.settingSearch then return end
            feedback()
            if searchTimer then searchTimer:Cancel() end
            searchTimer = C_Timer.NewTimer(SEARCH_DELAY, function()
                searchTimer = nil
                if window:IsShown() then refreshResults(true) end
            end)
        end)
        window.search:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
    end
end
