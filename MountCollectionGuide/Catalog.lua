local _, guide = ...
local isSecret = issecretvalue
local achievementIndex, buildingAchievementIndex
local ACHIEVEMENTS_PER_BATCH = 64

function guide.Read(value, valueType)
    if type(value) == valueType and not (isSecret and isSecret(value)) then
        return value
    end
end

function guide.Trim(text)
    return text:match("^%s*(.-)%s*$")
end

function guide.PositiveID(text)
    local id = tonumber(text)
    if id and id > 0 and id <= 2147483647 and id == math.floor(id) then return id end
end

function guide.InitSavedData()
    if type(MountCollectionGuideDB) ~= "table" then MountCollectionGuideDB = {} end
    local db = MountCollectionGuideDB
    if type(db.notes) ~= "table" then db.notes = {} end
    if type(db.filters) ~= "table" then db.filters = {} end
    guide.notes = db.notes
    guide.savedFilters = db.filters
end

local function notesFor(mountID)
    local note = guide.notes[mountID]
    if type(note) == "table" then return note end
end

local function writeNotes(mountID)
    local note = notesFor(mountID) or {}
    guide.notes[mountID] = note
    return note
end

function guide.IsFavorite(mountID)
    local note = notesFor(mountID)
    return note ~= nil and note.favorite == true
end

function guide.SetFavorite(mountID, favorite)
    local note = writeNotes(mountID)
    note.favorite = favorite and true or nil
    if not next(note) then guide.notes[mountID] = nil end
end

function guide.SetMerchant(mountID, merchant)
    local note = writeNotes(mountID)
    note.vendor = merchant
    if not next(note) then guide.notes[mountID] = nil end
end

function guide.SetLocation(mountID, location)
    local note = writeNotes(mountID)
    note.acquisitionLocation = location
    if not next(note) then guide.notes[mountID] = nil end
end

function guide.SetAchievement(mountID, id, linked)
    local note = writeNotes(mountID)
    if type(note.achievements) ~= "table" then note.achievements = {} end
    note.achievements[id] = linked and true or nil
    if not next(note.achievements) then note.achievements = nil end
    if not next(note) then guide.notes[mountID] = nil end
end

function guide.Achievement(id)
    local ok, actualID, name, _, completed, _, _, _, description, _, _, _, _, earnedByMe =
        pcall(GetAchievementInfo, id)
    if not ok or guide.Read(actualID, "number") ~= id then return end
    name = guide.Read(name, "string")
    if not name or name == "" then return end
    return {
        id = id, name = name, description = guide.Read(description, "string"),
        completed = guide.Read(completed, "boolean"),
        earnedByMe = guide.Read(earnedByMe, "boolean"),
    }
end

function guide.AchievementID(text)
    return guide.PositiveID(text:match("|Hachievement:(%d+):") or guide.Trim(text):match("^(%d+)$"))
end

local function visibleText(raw)
    return (raw:gsub("|H.-|h(.-)|h", "%1"):gsub("|T.-|t", ""):gsub("|A.-|a", "")
        :gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""):gsub("|n", "\n"))
end

local function nameKey(value)
    return guide.Trim(value):gsub("^%[(.*)%]$", "%1"):lower()
end

local function indexUnique(index, key, id)
    if key == "" then return end
    if index[key] == nil then
        index[key] = id
    elseif index[key] ~= id then
        index[key] = false
    end
end

local mountRewardLabels = { mount = true, ["坐骑"] = true, ["坐騎"] = true }

function guide.StartAchievementIndex(onReady)
    if achievementIndex or buildingAchievementIndex or not (GetCategoryList and GetCategoryNumAchievements) then return end
    local categories = guide.Read(GetCategoryList(), "table")
    if not categories or #categories == 0 then return end

    buildingAchievementIndex = true
    local data = { names = {}, rewards = {} }
    local categoryIndex, entryIndex, count = 1, 1, nil
    local function scanBatch()
        for _ = 1, ACHIEVEMENTS_PER_BATCH do
            local category = categories[categoryIndex]
            if not category then
                buildingAchievementIndex = false
                if next(data.names) then
                    achievementIndex = data
                    onReady()
                end
                return
            end
            if count == nil then count = guide.Read(GetCategoryNumAchievements(category, true), "number") or 0 end
            if entryIndex > count then
                categoryIndex, entryIndex, count = categoryIndex + 1, 1, nil
            else
                local id, name, _, _, _, _, _, _, _, _, reward = GetAchievementInfo(category, entryIndex)
                id, name, reward = guide.Read(id, "number"), guide.Read(name, "string"), guide.Read(reward, "string")
                if id and name then indexUnique(data.names, nameKey(name), id) end
                if id and reward and reward ~= "" then
                    local label, value = visibleText(reward):gsub("：", ":", 1):match("^%s*([^:]+):%s*([^\n]+)%s*$")
                    if label and mountRewardLabels[nameKey(label)] then
                        indexUnique(data.rewards, nameKey(value), id)
                    end
                end
                entryIndex = entryIndex + 1
            end
        end
        C_Timer.After(0, scanBatch)
    end
    C_Timer.After(0, scanBatch)
end

local vendorLabels = { vendor = true, ["商人"] = true, ["商人出售"] = true, ["出售"] = true }
local zoneLabels = { zone = true, location = true, ["地区"] = true, ["区域"] = true, ["地点"] = true }
local achievementLabels = { achievement = true, ["成就"] = true, ["成就奖励"] = true }
local detailFields = {
    category = "category", ["分类"] = "category",
    instance = "instance", dungeon = "instance", raid = "instance", ["副本"] = "instance",
    ["地下城"] = "instance", ["团队副本"] = "instance",
    difficulty = "difficulty", ["难度"] = "difficulty",
    cost = "price", price = "price", ["价格"] = "price", ["售价"] = "price",
    ["花费"] = "price", ["兑换价格"] = "price",
    requirement = "requirement", requirements = "requirement", ["需要"] = "requirement",
    ["条件"] = "requirement", ["要求"] = "requirement", ["前置条件"] = "requirement",
    recipe = "recipe", ["配方"] = "recipe", ["图纸"] = "recipe",
    skill = "skill", ["技能"] = "skill", ["技能等级"] = "skill",
    materials = "materials", ["材料"] = "materials",
    season = "season", ["赛季"] = "season", rating = "rating", ["评级"] = "rating",
    ["等级"] = "level", level = "level",
    date = "time", availability = "time", ["开放时间"] = "time", ["时间"] = "time",
}

local function readJournal(mountID)
    local ok, displayID, _, raw = pcall(C_MountJournal.GetMountInfoExtraByID, mountID)
    raw = (ok and guide.Read(raw, "string")) or ""
    raw = raw:gsub("|T([^|]+)|t", function(icon)
        local path = icon:lower()
        if path:find("moneyframe", 1, true) then
            if path:find("gold", 1, true) then return "金币" end
            if path:find("silver", 1, true) then return "银币" end
            if path:find("copper", 1, true) then return "铜币" end
        end
        return ""
    end)
    local journal = { linkedQuests = {}, achievementIDs = {}, achievementNames = {}, sourceKinds = {}, zones = {}, fields = {},
        displayID = ok and guide.Read(displayID, "number") or nil }
    for id in raw:gmatch("|Hachievement:(%d+):") do
        local achievementID = guide.PositiveID(id)
        if achievementID then journal.achievementIDs[achievementID] = true end
    end
    for id, label in raw:gmatch("|Hquest:(%d+)[^|]*|h(.-)|h") do
        local questID = guide.PositiveID(id)
        if questID then journal.linkedQuests[questID] = visibleText(label):gsub("^%[(.*)%]$", "%1") end
    end
    local name, location
    local chinese = GetLocale() == "zhCN"
    for line in visibleText(raw):gmatch("[^\n]+") do
        local plain = guide.Trim(line):lower():gsub("[%.!]$", ""):gsub("。$", "")
        local label, value = line:gsub("：", ":", 1):match("^%s*([^:]+):%s*(.-)%s*$")
        if label and value ~= "" then
            label = guide.Trim(label):lower()
            local sourceKind = guide.SourceFieldKinds[label]
            if label == "来源" or label == "source" then
                sourceKind = guide.SourceFieldKinds[value:lower():gsub("[%.!]$", ""):gsub("。$", "")]
            end
            if sourceKind then journal.sourceKinds[sourceKind] = true end
            local field = { key = sourceKind or (zoneLabels[label] and "zone") or detailFields[label],
                value = value, text = line }
            journal.fields[#journal.fields + 1] = field
            if sourceKind == "quest" then
                if journal.questName == nil then journal.questName = value
                elseif journal.questName ~= value then journal.questName = false end
            end
            if (sourceKind == "treasure" or sourceKind == "drop" or sourceKind == "quest") and not journal.targetName then
                journal.targetName = value
            end
            if vendorLabels[label] then
                local localized = (chinese and guide.VendorNames[value]) or value
                field.value = localized
                if chinese and not localized:find("[\128-\255]") then
                    journal.unlocalizedVendor = true
                    field.value = nil
                elseif not name or name == localized then
                    name = localized
                else
                    journal.multipleVendors = true
                end
            elseif zoneLabels[label] then
                location = location or value
                journal.zones[#journal.zones + 1] = value
            elseif achievementLabels[label] then
                journal.achievementNames[#journal.achievementNames + 1] = nameKey(value)
            end
        else
            local sourceKind = guide.SourceFieldKinds[plain]
            if sourceKind then
                journal.sourceKinds[sourceKind] = true
            elseif guide.Trim(line) ~= "" then
                journal.fields[#journal.fields + 1] = { text = line }
            end
        end
    end
    if name and journal.unlocalizedVendor then journal.multipleVendors = true end
    if name and not journal.multipleVendors then journal.vendor = { name = name, location = location } end
    return journal
end

local function getJournal(mount)
    if not mount.journal then mount.journal = readJournal(mount.id) end
    guide.ResolveQuests(mount, mount.journal)
    return mount.journal
end

local function journalAchievementIDs(mount, journal)
    local entry = mount.acquisition
    if entry and entry.achievementID then
        journal.achievementIDs[entry.achievementID] = true
        if entry.rewardItemID and entry.items and not mount.route then
            for _, item in ipairs(entry.items) do
                if item == entry.rewardItemID then
                    journal.rewardAchievementID = entry.achievementID
                    journal.sourceKinds.achievement = true
                    return journal.achievementIDs
                end
            end
        end
    end
    if achievementIndex and not journal.achievementsResolved then
        journal.achievementsResolved = true
        if not (mount.route and mount.route.achievementReward) then
            if mount.rewardName and (mount.sourceType == 6 or journal.sourceKinds.achievement
                or ((not mount.sourceType or mount.sourceType == 0) and not next(journal.sourceKinds))) then
                local rewardID = achievementIndex.rewards[mount.rewardName]
                if rewardID then
                    journal.achievementIDs[rewardID] = true
                    journal.rewardAchievementID = rewardID
                    journal.sourceKinds.achievement = true
                    return journal.achievementIDs
                end
            end
            if next(journal.achievementIDs) then return journal.achievementIDs end
            for _, name in ipairs(journal.achievementNames) do
                local id = achievementIndex.names[name]
                if id then journal.achievementIDs[id] = true end
            end
        end
    end
    return journal.achievementIDs
end

local function merchantOverride(note)
    local vendor = note and note.vendor
    if vendor == false or (type(vendor) == "table" and type(vendor.name) == "string") then
        return vendor
    end
end

local function locationOverride(note)
    local point = note and note.acquisitionLocation
    if type(point) == "table" and type(point.name) == "string" then return point end
end

local function isPlaceholder(name)
    return name:find("^%s*%[[Pp][Hh]%]") ~= nil or name:find("^%s*%([Pp][Hh]%)") ~= nil
end

local function hasChinese(name)
    return name:find("[\228-\233][\128-\191][\128-\191]") ~= nil
end

local function localizedMountName(name, spellID, placeholder, route, itemID)
    if not placeholder and hasChinese(name) then return name end
    if spellID and C_Spell and C_Spell.GetSpellName then
        local ok, localized = pcall(C_Spell.GetSpellName, spellID)
        localized = ok and guide.Read(localized, "string")
        if localized and hasChinese(localized) and not isPlaceholder(localized) then return localized end
    end
    if route and route.mountName then return route.mountName end
    if itemID and C_Item and C_Item.GetItemNameByID then
        local ok, itemName = pcall(C_Item.GetItemNameByID, itemID)
        itemName = ok and guide.Read(itemName, "string")
        if itemName and hasChinese(itemName) and not isPlaceholder(itemName) then return itemName end
    end
end

local function resolveMountID(lookup, id)
    if not lookup or not id then return end
    local ok, value = pcall(lookup, id)
    local mountID = ok and guide.Read(value, "number")
    if mountID then return guide.PositiveID(mountID) end
end

-- Index the journal once per rebuild. An item match alone never implies ownership.
local function catalogIDs()
    local ids, seen, extraItems = {}, {}, {}
    local function include(id)
        if id and not seen[id] then
            seen[id] = true
            ids[#ids + 1] = id
        end
    end
    for _, id in ipairs(C_MountJournal.GetMountIDs() or {}) do
        include(guide.Read(id, "number"))
    end
    for spellID, itemID in pairs(guide.MidnightItems) do
        include(resolveMountID(C_MountJournal.GetMountFromItem, itemID)
            or resolveMountID(C_MountJournal.GetMountFromSpell, spellID))
    end
    for _, itemID in ipairs(guide.MidnightExtraItems) do
        local id = resolveMountID(C_MountJournal.GetMountFromItem, itemID)
        if id then
            include(id)
            extraItems[id] = itemID
        end
    end
    return ids, extraItems
end

local function saddleRoute(entry, faction)
    if not entry or not entry.saddle then return end
    local side = entry.saddle
    if side == "journal" then
        side = faction == 0 and "Horde" or (faction == 1 and "Alliance")
        if not side and UnitFactionGroup then
            local ok, playerSide = pcall(UnitFactionGroup, "player")
            side = ok and guide.Read(playerSide, "string")
        end
    end
    return {
        costItemID = 103533, tokenName = "邪气鞍座", amount = 1,
        vendor = guide.SaddleVendors[side], saddle = true, tokenAchievementID = entry.achievementID,
    }
end

function guide.BuildCatalog()
    local mounts = {}
    local rewardNames = {}
    local chinese = GetLocale() == "zhCN"
    local ids, extraItems = catalogIDs()
    for _, mountID in ipairs(ids) do
        local ok, name, spellID, icon, _, _, sourceType, _, factionSpecific, faction, hidden, collected =
            pcall(C_MountJournal.GetMountInfoByID, mountID)
        name = ok and guide.Read(name, "string")
        if ok then
            name = name or ""
            spellID = guide.Read(spellID, "number")
            local acquisition = guide.AcquisitionIndex and guide.AcquisitionIndex[spellID]
            local side = guide.Read(factionSpecific, "boolean") and guide.Read(faction, "number") or nil
            local route = guide.Routes[spellID] or saddleRoute(acquisition, side)
            local entry = guide.WeightIndex[spellID]
            local sideGate = entry and entry.gate and entry.gate.factionBySide
            local reference = not guide.NonVendorSources[spellID] and guide.ReferenceRoutes[spellID]
            -- A one-sided legacy route cannot replace both current journal vendors.
            if not route and reference and not guide.TimewalkingSpells[spellID] and not (sideGate and reference.factionID) then
                route = reference
            end
            local location = guide.AcquisitionLocations[spellID]
            local midnightItem = guide.MidnightItems[spellID] or extraItems[mountID]
            local itemID = (route and route.itemID) or (location and location.itemID) or midnightItem
                or (acquisition and acquisition.items and acquisition.items[1])
            local placeholder = isPlaceholder(name)
            local shownName = name
            if chinese and (name ~= "" or spellID) then
                shownName = localizedMountName(name, spellID, placeholder, route, itemID)
            end
            if shownName and shownName ~= "" then
                local metadata = guide.MountMetadata[spellID]
                local renown = guide.RenownGates[spellID]
                local points = not (route and route.vendor) and guide.VendorPoints and guide.VendorPoints(spellID)
                local merchant = points and points[1]
                local racial = merchant and guide.VendorReputation[merchant.npcID]
                local rewardName = nameKey(shownName)
                indexUnique(rewardNames, rewardName, mountID)
                mounts[#mounts + 1] = {
                    id = mountID, name = shownName, spellID = spellID or 0,
                    journalName = shownName ~= name and name or nil,
                    placeholder = placeholder and shownName == name,
                    icon = guide.Read(icon, "number") or 134400,
                    sourceType = guide.Read(sourceType, "number"),
                    collected = guide.Read(collected, "boolean"),
                    hidden = guide.Read(hidden, "boolean"),
                    route = route, itemID = itemID, acquisition = acquisition,
                    vendorPoints = points, vendorGate = racial,
                    weights = guide.WeightsFor(spellID, route, metadata),
                    faction = side,
                    metadata = metadata,
                    expansion = (route and route.expansion) or (renown and renown.expansion) or (metadata and metadata.expansion)
                        or (midnightItem and "Midnight") or (racial and racial.expansion) or "Unknown",
                    rewardName = rewardName,
                    temporary = guide.TemporaryMounts[spellID],
                }
            end
        end
    end
    for _, mount in ipairs(mounts) do
        if not rewardNames[mount.rewardName] then mount.rewardName = nil end
    end
    return mounts
end

local function matchesFilters(mount, manual, vendor, filter, options, covenantID)
    if filter == "favorites" and not guide.IsFavorite(mount.id) then return false end
    if filter == "unknown" and (guide.RetiredSources[mount.spellID] or guide.ReplacementSources[mount.spellID]) then return false end
    if filter == "unknown" and manual ~= false
        and (vendor or mount.sourceType ~= 3 or getJournal(mount).multipleVendors
            or not guide.SourceKindsFor(mount, getJournal(mount), covenantID).vendor) then return false end
    if options.expansion and mount.expansion ~= options.expansion then return false end
    if options.source then
        local journal = getJournal(mount)
        journalAchievementIDs(mount, journal)
        if not guide.SourceKindsFor(mount, journal, covenantID)[options.source] then return false end
    end
    return true
end

local function resolvedVendor(mount, route, journal, manual)
    if manual == false then return end
    return manual or (route and route.vendor) or (mount.vendorPoints and mount.vendorPoints[1])
        or (journal and journal.vendor)
end

local function describeLocation(report, locations, journal)
    if not report.showLocation or (report.timewalking and not report.timewalking.primary) then return end
    local point = locations[1]
    if #locations > 1 and guide.VindicaarUpperDeck[point.mapID] then
        report.location = "维迪卡尔上层"
        return
    end
    local zone = point and (point.location or guide.MapName(point.mapID)) or journal.zones[1]
    local position = point and guide.LocationText(point, true)
    report.location = zone or (point and point.mapID and ("地图 #" .. point.mapID)) or (point and point.name)
    if report.location then
        report.summary = "位置：" .. (position or zone) .. "。\n" .. report.summary
    end
end

local function matchesReputation(rule, id, key)
    if rule.bySide then
        return matchesReputation(rule.bySide.Alliance, id, key) or matchesReputation(rule.bySide.Horde, id, key)
    end
    if id then return rule.factionID == id end
    return rule.factionName:find(key, 1, true) ~= nil
end

local function matchesWeight(mount, id, key)
    local gate = mount.weights.gate
    if not id and gate and gate.factionName and gate.factionName:find(key, 1, true) then return true end
    if id then
        local items = mount.acquisition and mount.acquisition.items
        if items then
            for i = 2, #items do if items[i] == id then return true end end
        end
        if gate and (gate.achievementID == id or gate.factionID == id) then return true end
        local sides = gate and gate.factionBySide
        if sides and (sides.Alliance == id or sides.Horde == id) then return true end
        if mount.weights.prices then
            for _, price in ipairs(mount.weights.prices) do
                if price.currencyID == id or price.costItemID == id then return true end
            end
        end
    end
    local materials = mount.weights.materials
    if not materials then return false end
    for _, material in ipairs(materials) do
        if material.itemID == id or (not id and material.name:lower():find(key, 1, true)) then return true end
    end
end

local function matchesTimewalking(walk, key)
    if not walk then return false end
    for _, point in ipairs(walk.points) do
        if point.name:find(key, 1, true) or point.location:find(key, 1, true) then return true end
    end
    return false
end

function guide.Filter(mounts, search, filter, options)
    local list = {}
    local collected, total = 0, 0
    local key = guide.Trim(search):lower()
    local id = guide.PositiveID(key:match("^#?(%d+)$"))
    local itemMountID = resolveMountID(C_MountJournal.GetMountFromItem, id)
    options = options or {}
    local covenantID = guide.ActiveCovenant()
    for _, mount in ipairs(mounts) do
        local note = notesFor(mount.id)
        local manual = merchantOverride(note)
        local route = guide.RouteFor(mount, covenantID)
        local vendor = resolvedVendor(mount, route, nil, manual)
        if not vendor and manual ~= false and mount.sourceType == 3 and (key ~= "" or filter == "unknown") then
            vendor = getJournal(mount).vendor
        end
        local manualIDs = note and type(note.achievements) == "table" and note.achievements
        local match = key == "" or matchesWeight(mount, id, key)
            or (id and vendor and vendor.npcID == id)
            or (mount.vendorGate and matchesReputation(mount.vendorGate, id, key))
            or (id and (mount.id == id or mount.spellID == id or mount.itemID == id or mount.id == itemMountID
            or (route and (route.achievementID == id or route.tokenAchievementID == id or route.currencyID == id
                or (route.extraPrice and route.extraPrice.currencyID == id)
                or route.factionID == id or route.costItemID == id or (route.vendor and route.vendor.npcID == id)))
            or (manualIDs and manualIDs[id])
            or getJournal(mount).quests[id] or journalAchievementIDs(mount, getJournal(mount))[id]))
            or (not id and (mount.name:lower():find(key, 1, true)
            or (mount.journalName and mount.journalName:lower():find(key, 1, true))
            or (vendor and vendor.name:lower():find(key, 1, true))
            or (route and route.tokenName and route.tokenName:lower():find(key, 1, true))
            or matchesTimewalking(guide.TimewalkingVendors(mount, note), key)))
        if not match and manual == nil and mount.vendorPoints then
            for _, point in ipairs(mount.vendorPoints) do
                if (id and id == point.npcID) or (not id and point.name:lower():find(key, 1, true)) then
                    match = true
                    break
                end
            end
        end
        local included = match and matchesFilters(mount, manual, vendor, filter, options, covenantID)
        -- The missing tab hides acquired mounts without changing the collection goal.
        if included and not mount.temporary then
            total = total + 1
            if mount.collected then collected = collected + 1 end
        end
        if included and (filter ~= "missing" or (mount.collected == false and not mount.temporary)) then
            local journal = getJournal(mount)
            journalAchievementIDs(mount, journal)
            local kinds = guide.SourceKindsFor(mount, journal, covenantID)
            local report = guide.Requirements(mount, journal, kinds, covenantID, note)
            if report.showLocation then
                local points = report.timewalking and report.timewalking.points
                    or guide.LocationCandidates(mount, resolvedVendor(mount, route, journal, manual),
                    locationOverride(note), journal, covenantID, type(manual) == "table")
                describeLocation(report, points, journal)
            end
            mount.difficulty, mount.difficultyNote = report.score, report.summary
            mount.difficultyLabel, mount.difficultyTone = report.label, report.tone
            mount.locationHint = report.location
            list[#list + 1] = mount
        end
    end
    table.sort(list, function(a, b)
        if a.difficulty ~= b.difficulty then return a.difficulty < b.difficulty end
        if a.name ~= b.name then return a.name < b.name end
        return a.id < b.id
    end)
    return list, collected, total
end

function guide.Detail(mount)
    local journal = getJournal(mount)
    local covenantID = guide.ActiveCovenant()
    local route = guide.RouteFor(mount, covenantID)
    local note = notesFor(mount.id)
    local overrides = merchantOverride(note)
    local vendor = resolvedVendor(mount, route, journal, overrides)

    journalAchievementIDs(mount, journal)
    local status
    if overrides == false then
        status = "商人未知 · 手动标记"
    elseif not vendor and journal.multipleVendors then
        status = "图鉴列出多个商人"
    elseif not vendor and (mount.sourceType == 3 or journal.unlocalizedVendor) then
        status = "商人未知"
    elseif not vendor then
        status = "当前资料未列出商人"
    end
    local sourceKinds = guide.SourceKindsFor(mount, journal, covenantID)
    local personalLocation = locationOverride(note)
    local manualVendor = type(overrides) == "table"
    local report = guide.Requirements(mount, journal, sourceKinds, covenantID, note)
    local walk = report.timewalking
    if walk and walk.primary then vendor = walk.primary end
    local hideOriginal = sourceKinds.legacy or guide.ReplacementSources[mount.spellID]
    local locations = walk and walk.points or (not mount.temporary and not hideOriginal
        and guide.LocationCandidates(mount, vendor, personalLocation, journal, covenantID, manualVendor)) or {}
    -- Use the same resolved destination as the source card, respecting personal overrides.
    local point = #locations == 1 and locations[1]
    if point and vendor and point.npcID == vendor.npcID and guide.VindicaarUpperDeck[point.mapID]
        and not personalLocation and not manualVendor then
        vendor = point
    end
    if vendor and point and point.name == vendor.name and point.mapID and point.x and point.y
        and (point == vendor or (not point.entrance and not report.multiple)) then
        for _, row in ipairs(report.rows) do
            if row.kind == "vendor" then row.point = point end
        end
    elseif #locations > 1 and (locations == mount.vendorPoints or walk) then
        for _, row in ipairs(report.rows) do
            if row.kind == "vendor" then row.choices = locations end
        end
    end
    guide.AttachInventory(report)
    describeLocation(report, locations, journal)
    local explicit = journal.sourceKinds
    local showMerchant = walk ~= nil or overrides ~= nil or ((route or mount.vendorPoints) and sourceKinds.vendor)
        or (not sourceKinds.trading and sourceKinds.vendor == true
            and (explicit.vendor or (not next(explicit) and not sourceKinds.reputation)))
    if hideOriginal then showMerchant, vendor, route = false, nil, nil end
    return {
        journal = journal,
        vendor = vendor, vendorOverride = overrides ~= nil, showMerchant = showMerchant == true,
        vendorStatus = status, route = route,
        report = report,
        locations = locations, locationOverride = personalLocation ~= nil,
        displayID = journal.displayID,
        sourceKinds = sourceKinds,
    }
end
