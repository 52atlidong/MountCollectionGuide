local _, guide = ...
local logIndex, generation = nil, 0

local function read(fn, expected, ...)
    if type(fn) ~= "function" then return end
    local ok, value = pcall(fn, ...)
    if ok then return guide.Read(value, expected) end
end

function guide.InvalidateQuestLog()
    generation, logIndex = generation + 1, nil
end

local function activeQuest(name)
    if not C_QuestLog then return end
    if not logIndex then
        logIndex = {}
        local count = read(C_QuestLog.GetNumQuestLogEntries, "number")
        for i = 1, count or 0 do
            local info = read(C_QuestLog.GetInfo, "table", i)
            local title = info and guide.Read(info.title, "string")
            local id = info and guide.Read(info.questID, "number")
            if title and id and id > 0 and guide.Read(info.isHeader, "boolean") == false then
                if logIndex[title] == nil then logIndex[title] = id
                elseif logIndex[title] ~= id then logIndex[title] = false end
            end
        end
    end
    return logIndex[name] or nil
end

-- MCL's quest table is keyed by journal mount ID, unlike its spell-keyed coordinate data.
-- Read only the data; MCL is never a navigation target.
function guide.ResolveQuests(mount, journal)
    if journal.questGeneration == generation then return end
    journal.questGeneration = generation
    journal.quests, journal.questOrigin = journal.linkedQuests, "图鉴链接"
    journal.questPoint, journal.questReference = nil, nil
    local records = guide.Read(MCL_GUIDE_QUEST_DATA, "table")
    local record = records and guide.Read(records[mount.id], "table")
    local id = record and guide.Read(record.questId, "number")
    if id then id = guide.PositiveID(id) end
    if not next(journal.quests) then
        local name = journal.questName
        if id then
            local title = read(C_QuestLog and C_QuestLog.GetTitleForQuestID, "string", id)
            title = (title and title ~= "" and title) or name or guide.Read(record.quest, "string")
            journal.quests = { [id] = title or "任务" }
            journal.questOrigin = "MCL 任务资料"
            journal.questReference = mount.sourceType ~= 2 and not journal.sourceKinds.quest
        elseif name then
            local activeID = activeQuest(name)
            if activeID then
                journal.quests = { [activeID] = name }
                journal.questOrigin = "任务日志同名匹配"
            end
        end
    end
    if not id or not journal.quests[id] or journal.questReference then return end
    local mapID = guide.Read(record.m, "number")
    if not mapID or mapID <= 0 then return end
    local point = { name = journal.targetName or journal.quests[id], mapID = mapID }
    local x, y = guide.Read(record.x, "number"), guide.Read(record.y, "number")
    if x and y and x >= 0 and x <= 100 and y >= 0 and y <= 100 then point.x, point.y = x, y end
    journal.questPoint = point
end

local function openChain(id)
    local db, characters, frame = BtWQuestsDatabase, BtWQuestsCharacters, BtWQuestsFrame
    if not (db and characters and frame and db.GetQuestItem and characters.GetPlayer
        and frame.SelectCharacter and frame.SelectItem) then return end
    local player = characters:GetPlayer()
    if not player then return end
    local entry = db:GetQuestItem(id, player)
    if not (entry and entry.item and entry.item.type == "chain") then return end
    frame:Show()
    frame:SelectCharacter(player)
    frame:SelectItem(entry.item)
    if frame:IsShown() then return frame end
end

-- A failed or missing integration falls through to the next available viewer.
function guide.OpenQuest(id, name)
    if InCombatLockdown and InCombatLockdown() then return nil, "战斗结束后再查看任务。" end
    if id then
        local ok, panel = pcall(openChain, id)
        if ok and panel then return panel end
        local index = read(C_QuestLog and C_QuestLog.GetLogIndexForQuestID, "number", id)
        if index and index > 0 then
            local tracker = EllesmereUIQuestTracker
            if tracker and type(tracker.ShowQuestDetails) == "function"
                and pcall(tracker.ShowQuestDetails, id) and EUI_QuestDetails and EUI_QuestDetails:IsShown() then
                return EUI_QuestDetails
            end
            if QuestMapFrame_OpenToQuestDetails and pcall(QuestMapFrame_OpenToQuestDetails, id)
                and WorldMapFrame and WorldMapFrame:IsShown() then return WorldMapFrame end
        end
    end
    local prefix = GetLocale() == "zhCN" and "https://www.wowhead.com/cn/" or "https://www.wowhead.com/"
    if id then return nil, "没有可打开的任务面板，已提供任务链接。", prefix .. "quest=" .. id end
    if name and name ~= "" then
        local query = name:gsub("[^%w%-_%.~]", function(char) return ("%%%02X"):format(char:byte()) end)
        return nil, "仅有任务名称，已提供任务搜索链接。", prefix .. "search?q=" .. query
    end
    return nil, "图鉴暂未提供任务名称或编号。"
end
