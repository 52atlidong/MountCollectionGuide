local _, guide = ...

guide.Expansions = {
    { "Classic", "经典旧世" },
    { "TBC", "燃烧的远征" },
    { "WotLK", "巫妖王之怒" },
    { "Cataclysm", "大地的裂变" },
    { "MoP", "熊猫人之谜" },
    { "WoD", "德拉诺之王" },
    { "Legion", "军团再临" },
    { "BfA", "争霸艾泽拉斯" },
    { "Shadowlands", "暗影国度" },
    { "Dragonflight", "巨龙时代" },
    { "TWW", "地心之战" },
    { "Midnight", "至暗之夜" },
    { "Unknown", "资料片未知" },
}

guide.Sources = {
    { "vendor", "商人购买" },
    { "reputation", "声望／名望" },
    { "achievement", "成就奖励" },
    { "drop", "掉落" },
    { "quest", "任务" },
    { "treasure", "宝藏" },
    { "profession", "专业制造" },
    { "event", "世界事件" },
    { "pvp", "PvP" },
    { "trading", "商栈" },
    { "blackmarket", "黑市" },
    { "promotion", "促销活动" },
    { "shop", "游戏商城" },
    { "card", "集换式卡牌" },
    { "discovery", "探索发现" },
    { "legacy", "绝版" },
    { "temporary", "临时坐骑" },
    { "other", "其他来源" },
    { "unknown", "来源未知" },
}

guide.ExpansionNames = {}
for _, option in ipairs(guide.Expansions) do guide.ExpansionNames[option[1]] = option[2] end

function guide.CurrentExpansion()
    local ok, level = pcall(GetServerExpansionLevel)
    level = ok and guide.Read(level, "number")
    -- Retail can report 0 briefly during the initial login.
    if not level or level <= 0 then level = guide.Read(LE_EXPANSION_LEVEL_CURRENT, "number") end
    if not level or level <= 0 then return "Midnight" end
    local option = guide.Expansions[level + 1]
    if option and option[1] ~= "Unknown" then return option[1] end
end

guide.SourceFieldKinds = {
    vendor = "vendor", ["商人"] = "vendor", ["商人出售"] = "vendor", ["出售"] = "vendor",
    faction = "reputation", renown = "reputation", reputation = "reputation",
    ["阵营"] = "reputation", ["声望"] = "reputation", ["名望"] = "reputation",
    achievement = "achievement", ["成就"] = "achievement", ["成就奖励"] = "achievement",
    drop = "drop", ["掉落"] = "drop", ["掉落自"] = "drop",
    quest = "quest", ["任务"] = "quest", ["任务奖励"] = "quest", ["世界任务"] = "quest", ["world quest"] = "quest",
    treasure = "treasure", ["宝藏"] = "treasure",
    profession = "profession", ["专业"] = "profession", ["专业制造"] = "profession",
    event = "event", holiday = "event", ["world event"] = "event",
    ["活动"] = "event", ["节日"] = "event", ["世界事件"] = "event",
    pvp = "pvp", ["玩家对战"] = "pvp",
    ["trading post"] = "trading", ["商栈"] = "trading",
    ["black market"] = "blackmarket", ["黑市"] = "blackmarket",
    promotion = "promotion", ["促销"] = "promotion", ["促销活动"] = "promotion",
    shop = "shop", ["in-game shop"] = "shop", ["游戏商城"] = "shop", ["商城"] = "shop",
    ["trading card game"] = "card", ["集换式卡牌"] = "card",
    discovery = "discovery", ["发现"] = "discovery", ["探索"] = "discovery",
    legacy = "legacy", ["绝版"] = "legacy", ["已绝版"] = "legacy", ["已绝版坐骑"] = "legacy",
    ["永久绝版"] = "legacy", ["该坐骑已绝版"] = "legacy",
    ["不可获取"] = "unknown", ["暂不可获取"] = "unknown", ["已移除"] = "unknown",
    ["不再可用"] = "unknown", ["已无法获得"] = "unknown", ["该坐骑已无法获得"] = "unknown",
    ["无法获得"] = "unknown", ["不再提供"] = "unknown", ["no longer obtainable"] = "unknown",
    ["no longer available"] = "unknown", ["this mount is no longer available"] = "unknown",
}

local nativeSourceKinds = { "drop", "quest", "vendor", "profession", nil, "achievement",
    "event", "promotion", "card", "shop", "discovery" }

local function readMap(mapID)
    if not mapID then return end
    local ok, info = pcall(C_Map.GetMapInfo, mapID)
    if ok then return guide.Read(info, "table") end
end

function guide.ActiveCovenant()
    if not (C_Covenants and C_Covenants.GetActiveCovenantID) then return end
    local ok, id = pcall(C_Covenants.GetActiveCovenantID)
    if ok then return guide.Read(id, "number") end
end

local function applicableRoute(mount, covenantID)
    local route = mount.route
    if route and (not route.covenantID or route.covenantID == covenantID) then return route end
end

function guide.SourceKindsFor(mount, journal, covenantID)
    if mount.temporary then return { temporary = true } end
    local nativeType = mount.sourceType
    local label = nativeType and guide.Read(_G["BATTLE_PET_SOURCE_" .. nativeType], "string")
    local nativeLabel = label and guide.SourceFieldKinds[label:lower()]
    if journal.sourceKinds.legacy or nativeLabel == "legacy" or guide.LegacyMounts[mount.spellID] then
        return { legacy = true }
    end
    if guide.EndedPvP[mount.spellID] and not journal.sourceKinds.vendor then return { pvp = true } end
    if guide.TimewalkingSpells[mount.spellID] then return { vendor = true } end
    local route = applicableRoute(mount, covenantID)
    local gate = mount.weights.gate
    local gated = gate and (gate.factionID or gate.factionBySide)
    if route and route.achievementReward then return { achievement = true } end
    if route and (route.vendor or route.standing or route.renownLevel or route.amount or route.gold) then
        return { vendor = true, reputation = route.standing ~= nil or route.renownLevel ~= nil
            or gated ~= nil or journal.sourceKinds.reputation == true }
    end

    local kinds = {}
    if nativeType and nativeType > 0 then
        local kind = nativeSourceKinds[nativeType] or nativeLabel
        kinds[kind or "other"] = true
    end
    for kind in pairs(journal.sourceKinds) do kinds[kind] = true end
    if next(journal.linkedQuests) and not next(kinds) then kinds.quest = true end
    local meta = mount.metadata
    if meta and meta.reputation and (not meta.covenants or covenantID == 4) then
        kinds.vendor, kinds.reputation = true, true
    end
    if guide.AcquisitionLocations[mount.spellID] then kinds.treasure = true end
    if kinds.treasure then kinds.drop = nil end
    if not next(kinds) and meta and meta.dropChance then kinds.drop = true end
    if not next(kinds) and mount.weights.source then kinds[mount.weights.source] = true end
    if gated then
        kinds.reputation = true
        if mount.weights.source == "vendor" then kinds.vendor = true end
    end
    if not next(kinds) then kinds.unknown = true end
    return kinds
end

function guide.SourceDescription(kinds)
    local names = {}
    for _, option in ipairs(guide.Sources) do
        if kinds[option[1]] then names[#names + 1] = option[2] end
    end
    return table.concat(names, "、")
end

local function normalName(name)
    local readable = guide.Read(name, "string")
    return readable and guide.Trim(readable):lower()
end

local function mapLineage(mapID, inInstance, names)
    local ids, zoneID = {}, nil
    for _ = 1, 12 do
        if not mapID or mapID == 0 or ids[mapID] then break end
        local info = readMap(mapID)
        local kind = info and guide.Read(info.mapType, "number")
        if kind and (kind <= 2 or (inInstance and kind == 3 and next(ids))) then break end
        ids[mapID] = true
        if names and info then
            local name = normalName(info.name)
            if name and name ~= "" then names[name] = true end
        end
        if kind == 3 then
            zoneID = mapID
            break
        end
        mapID = info and guide.Read(info.parentMapID, "number")
    end
    return ids, zoneID
end

local function mapGroup(mapID)
    if not (mapID and C_Map.GetMapGroupID) then return end
    local ok, group = pcall(C_Map.GetMapGroupID, mapID)
    if ok then
        group = guide.Read(group, "number")
        if group and group > 0 then return group end
    end
end

function guide.CurrentRegion()
    local ok, id = pcall(C_Map.GetBestMapForUnit, "player")
    local mapID = ok and guide.Read(id, "number")
    local names = {}
    local inInstance = IsInInstance and guide.Read(IsInInstance(), "boolean") == true
    local ids, zoneID = mapLineage(mapID, inInstance, names)
    local zone = GetRealZoneText and guide.Read(GetRealZoneText(), "string")
    local subZone = GetSubZoneText and guide.Read(GetSubZoneText(), "string")
    local mapInfo = readMap(mapID)
    local mapName = mapInfo and guide.Read(mapInfo.name, "string")
    local function add(name)
        local key = normalName(name)
        if key and key ~= "" then names[key] = true end
    end
    add(zone)
    add(subZone)
    if GetZoneText then add(GetZoneText()) end
    return {
        ids = ids, names = names, zoneID = zoneID,
        inInstance = inInstance, group = inInstance and mapGroup(mapID),
        caption = (zone and zone ~= "" and zone) or mapName or "区域未知",
    }
end

function guide.LocationMetadata(mount, covenantID)
    local metadata = mount.metadata
    if metadata and metadata.covenants and covenantID ~= 4 then return metadata.covenants[covenantID] end
    return metadata
end

local function matchesMap(mapID, region)
    if region.ids[mapID] then return true end
    if region.inInstance then return region.group ~= nil and mapGroup(mapID) == region.group end
    local _, zoneID = mapLineage(mapID)
    return region.zoneID ~= nil and zoneID == region.zoneID
end

function guide.MatchesRegion(mount, manual, place, journal, region, covenantID, walk)
    if walk then
        for _, point in ipairs(walk.points) do
            if matchesMap(point.mapID, region) then return true end
        end
        return false
    end
    local vendor = type(manual) == "table" and manual
    local route = applicableRoute(mount, covenantID)
    local meta = guide.LocationMetadata(mount, covenantID)
    local mapID = (place and (place.mapID or guide.MapForLocationName(place.location, mount.expansion)))
        or (vendor and vendor.mapID) or (route and route.vendor and route.vendor.mapID)
        or (journal.questPoint and journal.questPoint.mapID)
        or (meta and (meta.mapID or guide.MapForLocationName(meta.zone, mount.expansion)))
    if mapID then return matchesMap(mapID, region) end
    local location = (place and place.location) or (vendor and vendor.location) or (meta and meta.zone)
    if location and region.names[normalName(location)] then return true end
    for _, zone in ipairs(journal.zones) do
        if region.names[normalName(zone)] then return true end
    end
    return false
end
