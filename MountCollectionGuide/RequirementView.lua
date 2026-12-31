local _, guide = ...
local ui = LycUI:New()
guide.UI = ui
local colors = ui.colors
local MAX_DEPTH = 6

local function createRow(card, callbacks)
    local row = CreateFrame("Frame", nil, card)
    row.line = ui.Separator(row)
    row.line:SetPoint("TOPLEFT")
    row.line:SetPoint("TOPRIGHT")
    row.badge = ui.Badge(row, { width = 82 })
    row.badge:SetPoint("TOPLEFT", 0, -8)
    row.link = CreateFrame("Button", nil, row)
    row.link:SetPoint("TOPLEFT", 91, -9)
    row.title = ui.Label(row.link)
    row.title:SetPoint("TOPLEFT")
    row.title:SetPoint("TOPRIGHT")
    row.title:SetWordWrap(true)
    local function open()
        if row.id then callbacks.open(row.id)
        elseif row.itemID then callbacks.material(row.itemID)
        elseif row.questID or row.questName then callbacks.quest(row.questID, row.questName) end
    end
    row.link:SetScript("OnClick", open)
    row.quest = ui.Button(row, { text = "查看任务", size = "xs", width = 84, variant = "outline", onClick = function(self)
        if row.choices then
            MenuUtil.CreateContextMenu(self, function(_, menu)
                menu:CreateTitle("选择商人位置")
                for _, point in ipairs(row.choices) do
                    menu:CreateButton(guide.LocationText(point, true), function() callbacks.mark(point) end)
                end
            end)
        elseif row.point then callbacks.mark(row.point) else open() end
    end })
    row.quest:SetPoint("TOPRIGHT", 0, -8)
    row.note = ui.Label(row, { font = "GameFontHighlightSmall", color = colors.mutedForeground })
    row.note:SetPoint("TOPLEFT", row.link, "BOTTOMLEFT", 0, -3)
    row.note:SetPoint("RIGHT", row, "RIGHT", 0, 0)
    row.note:SetWordWrap(true)
    row.stockText = ui.Label(row, { font = "GameFontHighlightSmall", color = colors.foreground })
    row.stockText:SetPoint("TOPLEFT", row.note, "BOTTOMLEFT", 0, -6)
    row.stockText:SetPoint("RIGHT", row, "RIGHT", 0, 0)
    row.stockText:SetWordWrap(true)
    row.stockToggle = ui.Button(row, { size = "xs", width = 82, variant = "outline", onClick = function()
        if not row.stockKey then return end
        card.expanded[row.stockKey] = not card.expanded[row.stockKey]
        callbacks.refresh()
    end })
    row.stockToggle:SetPoint("TOPLEFT", row.stockText, "TOPLEFT", -91, 0)
    row.toggle = ui.Button(row, { size = "xs", width = 48, variant = "outline", onClick = function()
        card.expanded[row.key] = not card.expanded[row.key]
        callbacks.refresh()
    end })
    row.toggle:SetPoint("TOPRIGHT", 0, -8)
    row.unlink = ui.Button(row, { text = "移除", size = "xs", width = 46, variant = "destructive",
        onClick = function() callbacks.unlink(row.id) end })
    return row
end

local function bind(card, row, item, depth, key, expanded, canExpand, y)
    row.key, row.id = key, item.achievementID
    row.questID, row.questName = item.questID, item.questName
    row.itemID, row.point, row.choices = item.itemID, item.point, item.choices
    local isQuest = row.questID ~= nil or row.questName ~= nil
    local hasAction = isQuest or row.point ~= nil or row.choices ~= nil
    local linked = row.id ~= nil or isQuest or row.itemID ~= nil
    row.quest:SetShown(hasAction)
    local marker = item.markerLabel or (item.kind == "vendor" and "标记商人" or "标记地点")
    if row.point and row.point.entrance then marker = "标记入口" end
    row.quest.label:SetText(row.choices and "选择地点" or (row.point and marker) or (row.questID and "查看任务" or "搜索任务"))
    row:ClearAllPoints()
    row:SetPoint("TOPLEFT", 12 + depth * 14, y)
    row:SetPoint("TOPRIGHT", -12, y)
    row:Show()
    row.toggle:SetShown(canExpand)
    row.toggle.label:SetText(expanded and "收起" or "展开")
    row.unlink:SetShown(item.manual == true)
    row.unlink:ClearAllPoints()
    row.unlink:SetPoint("TOPRIGHT", canExpand and -52 or 0, -8)
    local width = (canExpand and 54 or 0) + (item.manual and 52 or 0) + (hasAction and 90 or 0)
    row.link:SetPoint("TOPRIGHT", row, "TOPRIGHT", -width, -9)
    row.link:EnableMouse(linked)
    row.title:SetText(item.title)
    row.title:SetTextColor(unpack(linked and colors.success or colors.foreground))
    local h = math.max(17, row.title:GetStringHeight())
    row.link:SetHeight(h)
    local note = item.origin
    if item.reason and not item.resource then note = note .. " · " .. item.reason end
    if item.score and item.score > 0 then
        note = note .. (" · %s%d 分"):format(item.basis and (item.basis .. " ") or "", item.score)
    end
    if row.id and not canExpand then note = note .. " · 点击名称查看成就" end
    row.note:SetText(note)
    row.badge.label:SetText(item.label)
    row.badge:SetVariant(item.tone == "neutral" and "secondary" or item.tone)
    local height = h + math.max(14, row.note:GetStringHeight()) + 21
    local inventory = item.inventory
    row.stockKey = inventory and inventory.key
    row.stockToggle:SetShown(inventory ~= nil)
    row.stockText:SetShown(inventory ~= nil)
    if inventory then
        local open = card.expanded[row.stockKey]
        row.stockToggle.label:SetText(open and "收起" or "角色明细")
        row.stockText:SetText(inventory.summary .. (open and ("\n" .. inventory.details) or ""))
        height = height + 6 + math.max(22, row.stockText:GetStringHeight())
    end
    row:SetHeight(height)
    return y - height
end

function guide.CreateRequirementView(view, callbacks)
    local card = ui.Card(view, { background = colors.background })
    card:SetPoint("TOPLEFT", 0, -25)
    card:SetPoint("TOPRIGHT", 0, -25)
    local heading = ui.Label(card)
    heading:SetPoint("TOPLEFT", 12, -12)
    local badge = ui.Badge(card, { width = 86 })
    badge:SetPoint("TOPRIGHT", -12, -9)
    local description = ui.Label(card, { font = "GameFontHighlightSmall", color = colors.mutedForeground })
    description:SetPoint("TOPLEFT", 12, -35)
    description:SetPoint("TOPRIGHT", -12, -35)
    description:SetWordWrap(true)
    local progress = ui.Progress(card, { color = colors.success })
    local pool = {}

    function card:Render(mountID, report)
        if self.mountID ~= mountID then self.mountID, self.expanded = mountID, {} end
        local showProgress = report.total > 0 and not report.unavailable and not report.multiple and not report.uncertain
        heading:SetText(showProgress and ("所需条件   %d / %d"):format(report.complete, report.total) or "所需条件")
        badge:SetVariant(report.tone == "neutral" and "secondary" or report.tone)
        badge.label:SetText(report.label)
        description:SetText(report.summary)
        local y = -43 - math.max(14, description:GetStringHeight())
        progress:SetShown(showProgress)
        if showProgress then
            progress:ClearAllPoints()
            progress:SetPoint("TOPLEFT", 12, y)
            progress:SetPoint("TOPRIGHT", -12, y)
            progress:SetProgress(report.complete, report.total)
            y = y - 14
        end

        local used, path = 0, {}
        local function draw(item, depth, prefix)
            local id = item.achievementID
            local key = id and prefix .. "/" .. id
            local canExpand = id ~= nil and depth < MAX_DEPTH and not path[id]
            local expanded = canExpand and self.expanded[key]
            used = used + 1
            pool[used] = pool[used] or createRow(self, callbacks)
            y = bind(self, pool[used], item, depth, key, expanded, canExpand, y)
            if not expanded then return end
            path[id] = true
            local children = guide.AchievementCriteria(id)
            local info = not item.description and guide.Achievement(id)
            local details = item.description or (info and info.description)
            if (details and details ~= "") or #children == 0 then
                draw({ title = details and details ~= "" and details or "未提供可读取的子条件",
                    origin = "成就 #" .. id, label = "说明", tone = "muted" }, depth + 1, key)
            end
            for _, child in ipairs(children) do draw(child, depth + 1, key) end
            path[id] = nil
        end
        for _, item in ipairs(report.rows) do draw(item, 0, "") end
        for i = used + 1, #pool do pool[i]:Hide() end
        self:SetHeight(-y + 2)
        return -25 - self:GetHeight() - 8
    end
    return card
end
