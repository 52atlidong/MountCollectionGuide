local _, guide = ...
local zoneIndex

local eversong = { TBC = 94, Midnight = 2395 }
local silvermoon = { TBC = 110, Midnight = 2393 }
local zulAman = { Midnight = 2437 }
local zoneAliases = {
    ["eversong woods"] = eversong, ["永歌森林"] = eversong,
    ["eversong woods (burning crusade)"] = 94,
    ["silvermoon city"] = silvermoon, ["银月城"] = silvermoon,
    ["zul'aman"] = zulAman, ["祖阿曼"] = zulAman,
    harandar = 2413, voidstorm = 2405, undermine = 2346,
    stormwind = 84, ["stormwind city"] = 84, orgrimmar = 85, suramar = 680,
    nazjatar = 1355, boralus = 1161, bastion = 1533, maldraxxus = 1536,
    ardenweald = 1565, revendreth = 1525, ["emerald dream"] = 2200, ["the emerald dream"] = 2200,
}

function guide.MapForLocationName(name, expansion)
    if not name or name == "" then return end
    local key = guide.Trim(name):lower():gsub("’", "'")
    local alias = zoneAliases[key]
    if alias then
        local id = type(alias) == "table" and alias[expansion] or alias
        if type(id) == "number" and guide.MapName(id) then return id end
        if alias == eversong or alias == silvermoon then return end
    end
    if not zoneIndex then
        zoneIndex = {}
        if C_Map.GetMapChildrenInfo then
            for _, rootID in ipairs({ 946, 947, 1550, 101, 572 }) do
                local ok, maps = pcall(C_Map.GetMapChildrenInfo, rootID, nil, true)
                maps = ok and guide.Read(maps, "table")
                for _, info in ipairs(maps or {}) do
                    info = guide.Read(info, "table")
                    local label = info and guide.Read(info.name, "string")
                    local id = info and guide.Read(info.mapID, "number")
                    local kind = info and guide.Read(info.mapType, "number")
                    if label and label ~= "" and id and kind and kind >= 3 then
                        local mapKey = label:lower():gsub("’", "'")
                        if zoneIndex[mapKey] == nil then zoneIndex[mapKey] = id
                        elseif zoneIndex[mapKey] ~= id then zoneIndex[mapKey] = false end
                    end
                end
            end
        end
    end
    return zoneIndex[key] or nil
end

local function linkedGuideLocations(mount, journal)
    local data = guide.Read(MCL_GUIDE_DATA, "table")
    local records = data and guide.Read(data.mounts, "table")
    local record = records and records[mount.spellID]
    if type(record) ~= "table" or type(record.coords) ~= "table" then return end
    local points, seen = {}, {}
    for _, coord in ipairs(record.coords) do
        if type(coord) == "table" then
            local mapID = guide.Read(coord.m, "number")
            local x, y = guide.Read(coord.x, "number"), guide.Read(coord.y, "number")
            if mapID and x and y and x >= 0 and x <= 100 and y >= 0 and y <= 100 and guide.MapName(mapID) then
                local key = ("%d:%.2f:%.2f"):format(mapID, x, y)
                if not seen[key] then
                    seen[key] = true
                    local name = guide.Read(coord.n, "string") or journal.targetName or mount.name
                    points[#points + 1] = { name = name, entrance = coord.i == true, mapID = mapID, x = x, y = y }
                end
            end
        end
    end
    if #points > 0 then return points end
end

function guide.LocationCandidates(mount, vendor, manualPoint, journal, covenantID, manualVendor)
    if manualPoint then
        local mapID = manualPoint.mapID or guide.MapForLocationName(manualPoint.location, mount.expansion)
        return { {
            name = manualPoint.name, location = manualPoint.location, mapID = mapID,
            x = manualPoint.x, y = manualPoint.y, parentMapID = manualPoint.parentMapID,
        } }
    end

    if vendor and mount.vendorPoints and vendor == mount.vendorPoints[1] then
        -- Resolve at display time. The ship can move without a catalog rebuild.
        if guide.VindicaarUpperDeck[vendor.mapID] then
            local ok, mapID = pcall(C_Map.GetBestMapForUnit, "player")
            local deck = ok and guide.VindicaarUpperDeck[guide.Read(mapID, "number")]
            for _, point in ipairs(mount.vendorPoints) do
                if point.mapID == deck then return { point } end
            end
        end
        return mount.vendorPoints
    end
    if vendor and vendor.mapID and vendor.x and vendor.y then return { vendor } end
    if manualVendor then
        local mapID = vendor.mapID or guide.MapForLocationName(vendor.location, mount.expansion)
        if mapID then return { { name = vendor.name, location = vendor.location, mapID = mapID } } end
    end

    local curated = guide.AcquisitionLocations[mount.spellID]
    if curated then return curated.points end
    if journal.questPoint and guide.MapName(journal.questPoint.mapID) then return { journal.questPoint } end

    local overview = guide.LocationMetadata(mount, covenantID)
    local waypoint = overview and overview.waypoint
    if waypoint and guide.MapName(waypoint.mapID) then
        return { { name = (vendor and vendor.name) or journal.targetName or mount.name,
            mapID = waypoint.mapID, x = waypoint.x, y = waypoint.y } }
    end

    local points = linkedGuideLocations(mount, journal)
    if points then return points end

    local region = (vendor and vendor.location) or journal.zones[1] or (overview and overview.zone)
    local mapID = (vendor and vendor.mapID) or (overview and overview.mapID)
    if not guide.MapName(mapID) then mapID = guide.MapForLocationName(region, mount.expansion) end
    if mapID or region then
        return { { name = journal.targetName or (vendor and vendor.name) or mount.name,
            location = guide.MapName(mapID) or region, mapID = mapID } }
    end
    return {}
end

function guide.LocationText(point, includeCoordinates, omitName)
    local label = point.location or guide.MapName(point.mapID) or (point.mapID and ("地图 #" .. point.mapID))
    local target = not omitName and point.name or ""
    if label and label ~= target then target = target ~= "" and (target .. " · " .. label) or label end
    if includeCoordinates and point.x and point.y then
        target = ("%s · %.2f, %.2f"):format(target, point.x, point.y)
    end
    return target
end
