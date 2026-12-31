local _, guide = ...

local sourceLayouts = {
    { "vendor", "商人", "商人位置", { "reputation", "price", "requirement" } },
    { "treasure", "宝藏", "宝藏位置", { "requirement" } },
    { "drop", "掉落", "掉落地点", { "instance", "difficulty", "requirement" } },
    { "quest", "任务", "任务地点", { "level", "requirement" } },
    { "achievement", "成就", nil, { "requirement" } },
    { "reputation", "声望／名望", "阵营地点", { "requirement", "price" } },
    { "profession", "专业", "专业地点", { "skill", "recipe", "materials", "requirement" } },
    { "event", "世界事件", "活动地点", { "time", "requirement", "price" } },
    { "pvp", "PvP", nil, { "season", "rating", "requirement", "price" } },
    { "trading", "商栈", nil, { "price", "time", "requirement" }, "随商栈轮换" },
    { "blackmarket", "黑市", "黑市地点", { "price", "time" }, "随黑市轮换" },
    { "promotion", "促销活动", nil, { "time", "requirement" } },
    { "shop", "游戏商城" },
    { "card", "集换式卡牌" },
    { "discovery", "探索发现", "地点" },
    { "legacy", "绝版", nil, { "season", "time", "requirement" }, "原获取途径已绝版" },
    { "other", "其他来源", "地点", { "requirement" } },
    { "unknown", "来源未知", "地点", { "requirement" } },
}

local sourceTargetLabels = { treasure = "宝藏名称", drop = "掉落目标", quest = "任务名称" }
local sourceFieldLabels = {
    reputation = "声望／名望", price = "价格", requirement = "条件",
    instance = "副本", difficulty = "难度", level = "等级",
    skill = "技能等级", recipe = "配方", materials = "材料",
    time = "时间", season = "赛季", rating = "评级",
}

local function addSourceRow(section, label, value, point)
    section.rows[#section.rows + 1] = { label = label, value = value, point = point }
end

local function showSourceLayout(kind, detail)
    local kinds, explicit = detail.sourceKinds, detail.journal.sourceKinds
    if kind == "vendor" then return detail.showMerchant end
    if kind == "reputation" then return kinds.reputation and not detail.showMerchant end
    if kind == "achievement" then return kinds.achievement and not kinds.trading and not detail.showMerchant end
    return kinds[kind] and (explicit[kind] or not next(explicit))
end

function guide.SourceSections(mount, detail)
    if mount.temporary then
        return { { kind = "temporary", rows = { { label = "用途", value = mount.temporary } } } }, ""
    end
    local retired = guide.RetiredSources[mount.spellID]
    if retired and detail.sourceKinds.legacy then
        return { { kind = "legacy", rows = { { label = "历史条件", value = retired.history } } } }, ""
    end
    local replacement = guide.ReplacementSources[mount.spellID]
    if replacement then
        return {}, ""
    end
    local sections, usedFields, usedPoints = {}, {}, {}
    local journal, points = detail.journal, detail.locations
    local walk = detail.report.timewalking
    local locationSection

    local function takeFields(key)
        local found = {}
        for i, field in ipairs(journal.fields) do
            if field.key == key and not usedFields[i] then
                usedFields[i] = true
                if field.value then found[#found + 1] = field.value end
            end
        end
        return found
    end

    local function targetPoint(section, name)
        if not section.locationLabel then return end
        for i, point in ipairs(points) do
            local exact = point.name:lower() == name:lower()
            local personal = detail.locationOverride and section == locationSection and section.targetName == name
            if not usedPoints[i] and not point.entrance and point.x and point.y and (exact or personal) then
                usedPoints[i] = true
                return point
            end
        end
    end

    for _, layout in ipairs(sourceLayouts) do
        local kind, title, locationLabel, keys, status = unpack(layout, 1, 5)
        if showSourceLayout(kind, detail) then
            local section = { kind = kind, rows = {}, locationLabel = locationLabel }
            sections[#sections + 1] = section
            if locationLabel and not locationSection then locationSection = section end
            local targets = takeFields(kind)
            if kind == "vendor" then
                if guide.LimitedSources[mount.spellID] then
                    takeFields("price")
                    addSourceRow(section, "历史位置", "活动开放与商品库存待核实")
                elseif detail.sourceKinds.recheck then
                    takeFields("price")
                    addSourceRow(section, "历史条件", retired.history)
                end
                if walk then
                    takeFields("zone")
                    if not walk.current then
                        addSourceRow(section, nil, "商人仅在对应的时空漫游周出现，请核对游戏日历。")
                    end
                    for i, point in ipairs(points) do
                        addSourceRow(section, walk.labels[i], guide.LocationText(point, true), point)
                    end
                    section.editLocation = walk.primary or { name = "时空漫游商人" }
                elseif detail.vendor then
                    local vendor = detail.vendor
                    local id = vendor.npcID and ("  #" .. vendor.npcID) or ""
                    section.targetName = vendor.name
                    local point
                    if #points == 1 or not guide.VindicaarUpperDeck[vendor.mapID] then
                        point = targetPoint(section, vendor.name)
                    end
                    local coords = point and (" · %.2f, %.2f"):format(point.x, point.y) or ""
                    addSourceRow(section, title, vendor.name .. id .. coords, point)
                elseif detail.vendorOverride or #targets == 0 then
                    addSourceRow(section, title, detail.vendorStatus)
                else
                    for _, name in ipairs(targets) do addSourceRow(section, title, name, targetPoint(section, name)) end
                    if journal.unlocalizedVendor then addSourceRow(section, title, "另有商人名称待确认") end
                end
            elseif kind ~= "achievement" or not detail.report.hasAchievements then
                local single = locationLabel and #points == 1 and points[1]
                if #targets == 0 and single and not single.entrance and single.name ~= mount.name then
                    targets[1] = single.name
                end
                section.targetName = targets[1]
                local targetLabel = sourceTargetLabels[kind]
                for _, name in ipairs(targets) do
                    addSourceRow(section, targetLabel or title, name, targetPoint(section, name))
                end
                if #targets == 0 then
                    if status then
                        addSourceRow(section, nil, status)
                    elseif targetLabel then
                        addSourceRow(section, targetLabel, "名称未知")
                    end
                end
            end
            if kind == "trading" and not detail.showMerchant then takeFields("vendor") end
            if kind == "drop" and mount.metadata and mount.metadata.dropChance then
                addSourceRow(section, "记录掉率", ("%.2f%%"):format(mount.metadata.dropChance * 100))
            end
            for _, key in ipairs(keys or {}) do
                local values = takeFields(key)
                if not detail.report.fields[key] then
                    for _, value in ipairs(values) do addSourceRow(section, sourceFieldLabels[key], value) end
                end
            end
        end
    end

    if #sections == 0 then
        sections[1] = { kind = "unknown", rows = {}, locationLabel = "地点" }
        locationSection = sections[1]
    end
    if not locationSection and (detail.locationOverride or (detail.report.showLocation and #points > 0)) then
        locationSection = sections[1]
    end
    if locationSection and not walk then
        local section = locationSection
        local primary
        for _, row in ipairs(section.rows) do
            if row.point then
                primary = row.point
                break
            end
        end
        local zones = takeFields("zone")
        local single = #points == 1 and points[1] or nil
        local reference = primary or single
        local sharedMap = points[1] and points[1].mapID
        for i = 2, #points do
            if points[i].mapID ~= sharedMap then
                sharedMap = nil
                break
            end
        end
        local region = reference and reference.location
        local regionMap = reference and reference.mapID or sharedMap
        if not region then
            regionMap = guide.MapForLocationName(zones[1], mount.expansion) or regionMap
            region = guide.MapName(regionMap) or zones[1]
        end
        if region then
            if single and not single.x then usedPoints[1] = true end
            addSourceRow(section, "地区", region, regionMap and { name = region, mapID = regionMap })
        end
        local seenRegions = {}
        if region then seenRegions[region] = true end
        if not (reference and reference.location) then
            for _, zone in ipairs(zones) do
                local mapID = guide.MapForLocationName(zone, mount.expansion)
                local name = guide.MapName(mapID) or zone
                if not seenRegions[name] then
                    seenRegions[name] = true
                    addSourceRow(section, "地区", name, mapID and { name = name, mapID = mapID })
                end
            end
        end
        for i, point in ipairs(points) do
            if not usedPoints[i] then
                local position = guide.LocationText(point, true, point.name == section.targetName)
                addSourceRow(section, point.entrance and "入口" or (section.locationLabel or "地点"), position, point)
            end
        end
        section.editLocation = primary or (single and not single.entrance and single)
            or { name = section.targetName or mount.name, location = region, mapID = regionMap }
    end
    if detail.report.hasAchievements then takeFields("achievement") end
    local notes = {}
    for i, field in ipairs(journal.fields) do
        if not usedFields[i] then notes[#notes + 1] = field.text end
    end
    return sections, table.concat(notes, "\n")
end
