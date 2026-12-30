local _, guide = ...

function guide.OpenAchievement(id)
    local open = ShowAchievementFrameForAchievement or OpenAchievementFrameToAchievement
    if not open then return "当前客户端无法打开成就面板。" end
    local ok = pcall(open, id)
    if not ok or not (AchievementFrame and AchievementFrame:IsShown()) then
        return "无法打开成就 #" .. id .. "。"
    end
end

function guide.OpenMountJournal(mountID)
    if not (SetCollectionsJournalShown and COLLECTIONS_JOURNAL_TAB_INDEX_MOUNTS) then
        return "当前客户端无法打开坐骑图鉴。"
    end
    local shown = pcall(SetCollectionsJournalShown, true, COLLECTIONS_JOURNAL_TAB_INDEX_MOUNTS)
    if not shown or not (MountJournal and MountJournal:IsShown() and MountJournal_SelectByMountID) then
        return "无法打开坐骑图鉴。"
    end
    local selected = pcall(MountJournal_SelectByMountID, mountID)
    if not selected then return "图鉴无法显示这只坐骑。" end
end

function guide.WowheadURL(mount)
    local prefix = GetLocale() == "zhCN" and "https://www.wowhead.com/cn/" or "https://www.wowhead.com/"
    if mount.itemID then return prefix .. "item=" .. mount.itemID end
    if mount.spellID > 0 then return prefix .. "spell=" .. mount.spellID end
end

local mapNames = {}

function guide.MapName(mapID)
    if not mapID then return end
    if mapNames[mapID] then return mapNames[mapID] end
    local ok, info = pcall(C_Map.GetMapInfo, mapID)
    info = ok and guide.Read(info, "table")
    local name = info and guide.Read(info.name, "string")
    if name and name ~= "" then mapNames[mapID] = name end
    return mapNames[mapID]
end

local function openMap(mapID)
    if OpenWorldMap then
        OpenWorldMap(mapID)
    elseif WorldMapFrame then
        if not WorldMapFrame:IsShown() then ShowUIPanel(WorldMapFrame) end
        WorldMapFrame:SetMapID(mapID)
    end
end

local vendorPinTemplate = "MountCollectionGuideVendorPinTemplate"
local vendorPinProvider

local function refreshVendorPin(vendor)
    local map = WorldMapFrame
    if not (map and map.AddDataProvider and MapCanvasDataProviderMixin) then return false end
    if not vendorPinProvider then
        if not vendor then return false end
        vendorPinProvider = CreateFromMixins(MapCanvasDataProviderMixin)
        function vendorPinProvider:RemoveAllData()
            self:GetMap():RemoveAllPinsByTemplate(vendorPinTemplate)
        end
        function vendorPinProvider:RefreshAllData()
            self:RemoveAllData()
            local target = self.vendor
            local owner = self:GetMap()
            if not target or owner:GetMapID() ~= target.mapID then return end
            local pin = owner:AcquirePin(vendorPinTemplate)
            pin:SetPosition(target.x / 100, target.y / 100)
            pin:SetMouseMotionEnabled(true)
            pin:SetScript("OnEnter", function(widget)
                GameTooltip:SetOwner(widget, "ANCHOR_RIGHT")
                GameTooltip:SetText(target.name)
                GameTooltip:AddLine(("%.2f, %.2f"):format(target.x, target.y), 1, 1, 1)
                GameTooltip:Show()
            end)
            pin:SetScript("OnLeave", function(widget)
                if GameTooltip:IsOwned(widget) then GameTooltip:Hide() end
            end)
        end
        map:AddDataProvider(vendorPinProvider)
    end
    vendorPinProvider.vendor = vendor
    vendorPinProvider:RefreshAllData()
    return vendor ~= nil and map:GetMapID() == vendor.mapID
end

local function setWaypoint(mapID, point)
    if not C_Map.CanSetUserWaypointOnMap(mapID) then return false end
    local ok = pcall(C_Map.SetUserWaypoint, UiMapPoint.CreateFromVector2D(mapID, point))
    if not ok then return false end
    local active = C_Map.GetUserWaypoint()
    active = guide.Read(active, "table")
    if not active or guide.Read(active.uiMapID, "number") ~= mapID then return false end
    local position = guide.Read(active.position, "table")
    local x, y = position and guide.Read(position.x, "number"), position and guide.Read(position.y, "number")
    if not x or not y or math.abs(x - point.x) > .0001 or math.abs(y - point.y) > .0001 then return false end
    if C_SuperTrack and C_SuperTrack.SetSuperTrackedUserWaypoint then
        C_SuperTrack.SetSuperTrackedUserWaypoint(true)
    end
    return true
end

function guide.MarkMap(target)
    local mapID = target.mapID
    if not mapID then return "暂无可用的地图。" end
    if not (target.x and target.y) then
        openMap(mapID)
        return "已打开 " .. (guide.MapName(mapID) or target.name) .. " 地图。"
    end

    local point = CreateVector2D(target.x / 100, target.y / 100)
    if setWaypoint(mapID, point) then
        refreshVendorPin(nil)
        openMap(mapID)
        return "已标记 " .. target.name
    end
    if target.parentMapID then
        local worldID, world = C_Map.GetWorldPosFromMapPos(mapID, point)
        if guide.Read(worldID, "number") and guide.Read(world, "table") then
            local parentID, position = C_Map.GetMapPosFromWorldPos(worldID, world, target.parentMapID)
            if guide.Read(parentID, "number") == target.parentMapID
                and guide.Read(position, "table") and setWaypoint(parentID, position) then
                refreshVendorPin(nil)
                openMap(parentID)
                return "已在区域地图标记 " .. target.name
            end
        end
    end
    if TomTom and TomTom.AddWaypoint then
        local ok = pcall(TomTom.AddWaypoint, TomTom, mapID, target.x / 100, target.y / 100, {
            title = target.name, from = "MountCollectionGuide", persistent = false,
        })
        if ok then
            refreshVendorPin(nil)
            openMap(mapID)
            return "已创建 TomTom 标记。"
        end
    end
    openMap(mapID)
    if refreshVendorPin(target) then return "已在地图标记 " .. target.name end
    return ("当前地图无法设置导航点。坐标 %.2f, %.2f。"):format(target.x, target.y)
end
