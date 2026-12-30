-- Run with Lua 5.1 from the repository root. No game or third-party modules needed.
local guide = {}
local name = "MountCollectionGuide"
local money, level, account, personal, covenant, currency = 3000000, 6, true, false, 1, 2300
local rows, ids = {}, {}
local function mount(spell, kind, raw, extra)
    local r = extra or {}
    r.kind, r.raw = kind, raw
    ids[#ids + 1] = spell
    rows[spell] = r
end

function GetLocale() return "zhCN" end
function issecretvalue(value) return value == -999 end
function GetMoney() return money end
function UnitFactionGroup() return "Alliance" end
function UnitLevel() return 75 end
function GetAchievementInfo(id, index)
    if index then return 1234, "成就", 0, true, nil, nil, nil, nil, nil, nil, "坐骑：索引坐骑" end
    return id, "成就" .. id, 0, account, nil, nil, nil, "完成以下项目", nil, nil, nil, nil, personal
end
function GetAchievementNumCriteria() return 3 end
function GetAchievementCriteriaInfo(id, i)
    if i == 1 then return "子成就", 8, false, 0, 1, nil, 0, id == 77 and 61584 or 77, nil, 55 end
    if i == 2 then return "任务", 27, true, 2, 2, nil, 0, 88 end
    error("unavailable")
end
C_Map = { GetMapInfo = function(id) return { name = "地图" .. id, mapType = 3 } end }
C_Covenants = { GetActiveCovenantID = function() return covenant end }
C_CurrencyInfo = { GetCurrencyInfo = function() return { quantity = currency } end }
local saddles = 0
local inventory = { [259361] = 0, [260531] = 0, [259219] = 0, [259220] = 0, [259221] = 0, [259223] = 0,
    [257444] = 0, [257223] = 0, [257446] = 0, [252017] = 0, [256423] = 0 }
local bankedEssence, personalEssence = 0, 0
C_Item = { GetItemCount = function(id, bank, uses, reagent, warband)
    if id == 279396 then return saddles end
    if id == 259361 and bank and inventory[id] ~= -999 then
        assert(uses == false and reagent)
        return inventory[id] + personalEssence + (warband and bankedEssence or 0)
    end
    if inventory[id] ~= nil then return inventory[id] end
    return 30
end }
C_Reputation = { GetFactionDataByID = function(id) return { name = "声望" .. id, reaction = 6 } end }
C_MajorFactions = { GetMajorFactionData = function() return { renownLevel = level } end }
C_QuestLog = { IsQuestFlaggedCompleted = function(id) return id == 88 end }
C_MountJournal = {
    GetMountIDs = function() return ids end,
    GetMountFromItem = function(id)
        if id == 275660 then return 3032 end
        if id == 275659 then return 1297407 end
        if id == 283363 then return 92001 end
        if id == 777777 then return 90003 end
        if id == 275756 then return -999 end
        if id == 276926 then error("not cached") end
    end,
    GetMountInfoByID = function(id)
        local r = rows[id]
        return r.name or "坐骑" .. id, r.spellID or id, 134400, false, true, r.kind, false, r.side ~= nil, r.side,
            r.hidden or false, r.collected or false
    end,
    GetMountInfoExtraByID = function(id) return nil, nil, rows[id].raw end,
}
C_Timer = { After = function(_, callback) callback() end }
SlashCmdList, UISpecialFrames, tinsert = {}, {}, table.insert

-- Minimal widget harness. Run the actual slash command and expansion callbacks.
local widgets = {}
local methods = {}
local function noop() end
local function widget(kind, key, parent)
    local obj = { key = key, parent = parent, scripts = {}, shown = true }
    widgets[#widgets + 1] = obj
    if key then _G[key] = obj end
    return setmetatable(obj, { __index = function(_, method)
        if methods[method] then return methods[method] end
        if method:match("^Set") or method:match("^Enable") or method:match("^Register") then return noop end
    end })
end
CreateFrame = widget
UIParent = widget()
function methods:CreateTexture() return widget() end
function methods:CreateFontString() return widget(nil, nil, self) end
function methods:SetText(t) self.value = t end
function methods:GetText() return self.value or "" end
function methods:GetSize() return 1440, 900 end
function methods:GetName() return self.key end
function methods:GetWidth() return 450 end
function methods:GetHeight() return self.height or 400 end
function methods:SetHeight(h) self.height = h end
function methods:GetStringHeight() return 15 end
function methods:SetScript(k, fn) self.scripts[k] = fn end
methods.HookScript = methods.SetScript
function methods:IsEnabled() return true end
function methods:IsShown() return self.shown end
function methods:Show() self.shown = true end
function methods:Hide() self.shown = false end
function methods:SetShown(v) self.shown = v end
function methods:GetValue() return 0 end
methods.Raise, methods.ClearAllPoints, methods.ClearFocus, methods.HighlightText = noop, noop, noop, noop

local root = name .. "/"
for line in io.lines(root .. name .. ".toc") do
    if line:match("%.lua$") then
        local path = root .. line:gsub("\\", "/")
        assert(loadfile(path))(name, guide)
    end
end
local original = LycUI.New
assert(loadfile(root .. "Libs/LycUI/LycUI.lua"))("LycUI", {})
assert(original == LycUI.New)
local second = LycUI:New()
second.colors.primary[1] = 0
assert(guide.UI.colors.primary[1] ~= 0)
MountCollectionGuideDB = { notes = { [90001] = { achievements = { [77] = true } } } }
guide.InitSavedData()
local routes = 0
for _, set in ipairs({ guide.Routes, guide.ReferenceRoutes }) do
    for spell, route in pairs(set) do
        assert(not rows[spell])
        assert(not route.amount or route.currencyID or route.costItemID)
        assert(not route.renownLevel or route.factionID)
        if spell == 1297408 then
            -- Direct item lookup works even when the journal did not enumerate this entry.
            rows[3032] = { name = "Preyhunter's Fury", spellID = spell, kind = 3, raw = "商人出售：构造体瓦诺雷" }
        else
            mount(spell, route.achievementReward and 6 or 3, "")
        end
        routes = routes + 1
    end
end
mount(90001, 0, "")
mount(90002, 3, "|cffffffff绝版|r|n商人：旧商人")
mount(90003, 1, "掉落：龙王|n副本：黑塔|n难度：史诗", { hidden = true })
mount(90004, 2, "任务：|Hquest:88:80|h[测试]|h|n等级：80")
mount(90005, 6, "成就：|Hachievement:99:0|h[成就]|h")
mount(90006, 3, "商人：柯林|n售价：1,000|TInterface\\MoneyFrame\\UI-GoldIcon:0|t")
mount(90007, 0, "来源：Legacy")
mount(90008, 3, "商栈|n价格：800 商贩标币")
mount(90009, 1, "掉落：古龙", { side = 0 })
mount(90010, 3, "商人：老枪安多", { collected = true })
mount(90011, 6, "", { name = "索引坐骑" })
mount(90012, 1, "掉落：首领|n商人：商贩|n价格：500金币")
mount(90013, 3, "商人：商贩|n价格：500 积分")
mount(90014, 0, "来源：已绝版")
mount(90015, 0, "任务奖励：测试任务|n要求：完成前置任务")
mount(90016, 3, "商人：老枪安多|n地区：测试地区")
mount(90017, 3, "暂不可获取。|n商人：商贩|n地区：测试地区")
mount(90018, 0, "来源：已无法获得。|n地区：测试地区")
mount(90019, 3, "商人出售：新商人|n阵营：新挑战（等级 9）|n价格：500金币")
mount(1261648, 6, 'PvP：“至暗之夜”第1赛季|n评级竞技场和评级战场赛季奖励')
mount(1261629, 6, "PvP: Midnight Season 1")
mount(25863, 0, "")
mount(1238827, 0, "")
mount(1261576, 1, "宝藏：被遗弃的仪式颅骨")
for source = 0, 14 do mount(91000 + source, source, "") end
for spell in pairs(guide.MidnightItems) do
    if spell == 1323203 then
        mount(spell, 6, "成就：紊乱时间流之主 VI|n分类：时空漫游")
    elseif spell ~= 1297408 then
        mount(spell, spell == 1297404 and 6 or 1, "")
    end
end
mount(92001, 6, "")
local journalIDs, indexed, priced = {}, 0, 0
for spell, entry in pairs(guide.WeightIndex) do
    assert(not journalIDs[entry[1]])
    journalIDs[entry[1]] = spell
    local profile = guide.DifficultyWeights[spell]
    assert(profile.mountID == entry[1] and (profile.source or profile.group == "unknown"))
    indexed = indexed + 1
    if profile.prices then
        priced = priced + 1
        for _, price in ipairs(profile.prices) do
            assert((price.gold and price.gold > 0) or
                (price.amount > 0 and (price.costItemID or price.currencyID)))
        end
    end
    if not rows[spell] and spell ~= 1297408 and not guide.TemporaryMounts[spell] then mount(spell, 0, "") end
end
assert(indexed == 1716 and priced == 439 and journalIDs[2786] == 1261576)
rows[1264184].kind, rows[1264184].raw = 3, "商人出售：任意时空漫游商人|n价格：5000|Hcurrency:1166|h|h"
rows[452643].kind, rows[452643].raw = 3, "商人出售：波巴多姆|n地区：塔纳利斯"
rows[1264643].kind = 7
rows[1264643].raw = "商人出售：尤拉妮|n地区：比兹莫搏击俱乐部|n商人出售：缇娅娜·夜永"
    .. "|n地区：搏击竞技场|n阵营：搏击俱乐部（等级 8）|n价格：10000金币"
for spell in pairs(guide.MountMetadata) do assert(guide.WeightIndex[spell]) end
print(("Weight index: %d spells, %d priced mounts"):format(indexed, priced))
local catalog, byID = guide.BuildCatalog(), {}
local all, ownedCount, collectionSize = guide.Filter(catalog, "", "missing")
assert(#all == #ids - 2 + 1) -- one collected, one temporary, one resolved by item
assert(ownedCount == 1 and collectionSize == #all + 1)
for i, m in ipairs(all) do
    byID[m.id] = m
    assert(m.weights == guide.DifficultyWeights[m.spellID] and m.weights.vendor[1] > 0)
    local detail = guide.Detail(m)
    assert(#detail.report.rows > 0 and m.difficulty == detail.report.score)
    if i > 1 then assert(all[i - 1].difficulty <= m.difficulty) end
    for _, row in ipairs(detail.report.rows) do
        assert(row.title and row.origin and row.label and row.tone)
    end
    guide.SourceSections(m, detail)
end
local function report(id) return guide.Detail(byID[id]).report end
local function get(id, kind)
    for _, row in ipairs(report(id).rows) do if row.kind == kind then return row end end
    error(("missing %s on %d"):format(kind, id))
end
local midnight = { expansion = "Midnight" }
for spell, itemID in pairs(guide.MidnightItems) do
    local matches = guide.Filter(catalog, tostring(itemID), "missing", midnight)
    assert(#matches == 1 and matches[1].spellID == spell)
end
assert(guide.Filter(catalog, "283363", "missing", midnight)[1].id == 92001)
assert(guide.Filter(catalog, "#777777", "missing")[1].id == 90003)
assert(#guide.Filter(catalog, "#777777", "missing", midnight) == 0)
local midnightVendors = { expansion = "Midnight", source = "vendor" }
for _, query in ipairs({"猎捕手的狂怒", "1297408", "#275660", "构造体瓦诺雷", "252956", "2808"}) do
    local matches = guide.Filter(catalog, query, "missing", midnightVendors)
    assert(#matches == 1 and matches[1].id == 3032)
end
local fury = guide.Detail(byID[3032])
assert(fury.vendor.x == 55.7 and fury.vendor.y == 65.9 and fury.locations[1].mapID == 2393)
assert(guide.WowheadURL(byID[3032]) == "https://www.wowhead.com/cn/item=275660")
assert(get(3032, "renown").title:find("猎捕手的旅程等级") and get(3032, "renown").required == 10)
assert(get(3032, "cost").title:find("痛苦残渣") and get(3032, "cost").required == 2250)
assert(get(3032, "renown").state == "missing" and get(3032, "cost").state == "met")
level, currency = 10, 2000
assert(get(3032, "renown").state == "met" and get(3032, "cost").title:find("还差 250"))
level, currency = -999, -999
assert(get(3032, "renown").state == "unknown" and get(3032, "cost").state == "unknown")
level, currency = 6, 2300
rows[3032].collected = true
assert(#guide.Filter(guide.BuildCatalog(), "275660", "missing", midnight) == 0)
rows[3032].collected = false
local lookup = C_MountJournal.GetMountFromItem
ids[#ids + 1] = 3032
assert(#guide.Filter(guide.BuildCatalog(), "275660", "missing", midnight) == 1)
C_MountJournal.GetMountFromItem = nil
assert(#guide.Filter(guide.BuildCatalog(), "275660", "missing", midnight) == 1)
rows[3032].collected = -999
assert(#guide.Filter(guide.BuildCatalog(), "275660", "missing", midnight) == 0)
rows[3032].collected, ids[#ids] = false, nil
C_MountJournal.GetMountFromItem = lookup
guide.MountMetadata[92001] = { expansion = "TWW" }
assert(#guide.Filter(guide.BuildCatalog(), "283363", "missing", midnight) == 0)
guide.MountMetadata[92001] = nil
assert(report(90001).label == "未知" and get(90001, "achievement").reference)
for _, id in ipairs({90002, 90007, 90014, 25863}) do
    assert(report(id).label == "绝版" and not byID[id].locationHint)
end
for _, id in ipairs({90017, 90018}) do
    assert(report(id).label == "未知" and byID[id].locationHint == "测试地区")
end
for _, id in ipairs({1261629, 1261648}) do
    assert(report(id).label == "未知" and not report(id).multiple and get(id, "pvp").title:find("已结束"))
end
local exchanges = guide.Filter(catalog, "279396", "missing", midnightVendors)
assert(#exchanges == 6)
for _, m in ipairs(exchanges) do
    local r = report(m.id)
    assert(m.locationHint == "银月城" and r.label == "未知" and r.score > 100)
    assert(r.summary:find("42.10, 58.80") and get(m.id, "cost").state == "unknown")
    assert(get(m.id, "achievement").reference and not get(m.id, "cost").reason)
end
guide.SetLocation(1296759, { name = "测试点", location = "自定地点", mapID = 77, x = 30, y = 40 })
assert(report(1296759).location == "自定地点")
guide.SetLocation(1296759, nil)
saddles = -999
assert(report(1296759).label == "未知" and get(1296759, "cost").origin:find("不可读"))
saddles = 1
assert(get(1296759, "cost").state == "met" and report(1296759).score <= 100)
assert(not guide.Filter(catalog, "1296759", "missing")[1].locationHint)
saddles = 0
assert(report(90003).label == "角色受限" and get(90003, "instance").title:find("黑塔"))
assert(get(90004, "quest").state == "met" and get(90004, "level").state == "missing")
assert(get(90005, "achievement").state == "met")
assert(get(90006, "cost").required == 1000)
assert(get(90008, "trading") and get(90009, "faction").state == "missing")
assert(report(90012).multiple and report(90012).label == "多来源")
assert(get(90013, "price").state == "unknown")
assert(get(90015, "quest").title:find("测试任务"))
assert(get(90004, "quest").questID == 88)
local numberOfMatches = 1
function C_QuestLog.GetNumQuestLogEntries() return numberOfMatches end
function C_QuestLog.GetInfo(i) return { title = "测试任务", questID = 76540 + i, isHeader = false } end
guide.InvalidateQuestLog()
assert(get(90015, "quest").questID == 76541)
numberOfMatches = 2
guide.InvalidateQuestLog()
assert(not get(90015, "quest").questID)
MCL_GUIDE_QUEST_DATA = {
    [90015] = { questId = 76543, quest = "Test Quest", m = 2339, x = 45, y = 31 },
    [90004] = { questId = 76544, quest = "Other", m = 88 },
}
guide.InvalidateQuestLog()
assert(get(90015, "quest").questID == 76543 and guide.Detail(byID[90015]).locations[1].x == 45)
assert(get(90004, "quest").questID == 88 and not byID[90004].journal.questPoint)
assert(#guide.Filter(catalog, "76543", "missing", { source = "quest" }) == 1)
MCL_GUIDE_QUEST_DATA = nil
guide.InvalidateQuestLog()
assert(not get(90015, "quest").questID and not byID[90015].journal.questPoint)
local _, _, url = guide.OpenQuest(nil, "测试 任务")
assert(url:find("search?q=", 1, true) and url:find("%20", 1, true))
local player, chain = {}, { type = "chain", id = 42 }
local chosen, opened
BtWQuestsCharacters = { GetPlayer = function() return player end }
BtWQuestsDatabase = { GetQuestItem = function(_, id, character)
    if id == 88 and character == player then return { item = chain } end
end }
BtWQuestsFrame = widget()
function BtWQuestsFrame:SelectCharacter(character) chosen = character end
function BtWQuestsFrame:SelectItem(item) opened = item end
assert(guide.OpenQuest(88) == BtWQuestsFrame and chosen == player and opened == chain)
EUI_QuestDetails = widget()
function C_QuestLog.GetLogIndexForQuestID(id) if id == 89 then return 7 end end
EllesmereUIQuestTracker = { ShowQuestDetails = function(id) opened = id end }
assert(guide.OpenQuest(89) == EUI_QuestDetails and opened == 89)
local _, _, taskURL = guide.OpenQuest(90)
assert(taskURL:find("quest=90", 1, true))
WorldMapFrame = widget()
EllesmereUIQuestTracker.ShowQuestDetails = function() error("tracker unavailable") end
function QuestMapFrame_OpenToQuestDetails(id) opened = id end
assert(guide.OpenQuest(89) == WorldMapFrame)
function InCombatLockdown() return true end
assert(not guide.OpenQuest(88))
InCombatLockdown = nil
BtWQuestsCharacters, BtWQuestsDatabase, BtWQuestsFrame = nil, nil, nil
EllesmereUIQuestTracker, EUI_QuestDetails, WorldMapFrame, QuestMapFrame_OpenToQuestDetails = nil, nil, nil, nil
assert(report(17481).score < report(71342).score)
guide.SetMerchant(90016, {name = "新商人", mapID = 55})
guide.SetLocation(90016, {name = "新地点", mapID = 88, x = 25, y = 25})
guide.InitSavedData()
assert(get(90016, "vendor").title:find("新商人") and guide.Detail(byID[90016]).locations[1].mapID == 88)
guide.SetMerchant(90016, false)
assert(get(90016, "vendor").title:find("未知"))
guide.SetLocation(90016, nil)
guide.SetMerchant(90016, nil)
assert(not MountCollectionGuideDB.notes[90016])
local eagle = 1261576
local materials = get(eagle, "material")
assert(materials.itemID == 259361 and materials.required == 1000 and materials.current == 0)
assert(materials.point.mapID == 2437 and materials.origin:find("白骨卫士") and materials.chance < .44)
assert(report(eagle).total == 2 and report(eagle).label == "极难" and get(eagle, "treasure").score == 16)
assert(guide.Filter(catalog, "邪恶精华", "missing", midnight)[1].spellID == eagle)
assert(guide.Filter(catalog, "259361", "missing", {source = "treasure"})[1].spellID == eagle)
local previous = 101
for _, n in ipairs({0, 500, 900, 999, 1000}) do
    inventory[259361] = n
    local r = report(eagle)
    print(("邪恶精华 %d/1000 · %s · %s"):format(n, r.label, r.summary))
    assert(r.score < previous and (n == 1000 or r.summary:find("还差 " .. (1000 - n))))
    previous = r.score
    local found = guide.Filter(catalog, "257444", "missing", midnight)[1]
    assert(found.difficulty == r.score and found.difficultyLabel == r.label)
end
assert(report(eagle).complete == 1 and report(eagle).score == 16)
inventory[259361], bankedEssence = 100, 900
assert(report(eagle).score == 16 and get(eagle, "material").origin:find("取出"))
bankedEssence, inventory[259361] = 0, -999
assert(report(eagle).label == "未知" and report(eagle).location and get(eagle, "material").state == "unknown")
inventory[259361], inventory[257444] = 0, 1
assert(report(eagle).total == 1 and get(eagle, "learn").score == 3)
inventory[257444] = 0
assert(report(1261360).total == 5 and report(1261360).complete == 0)
previous = report(1261360).score
for _, id in ipairs({259219, 259220, 259221, 259223}) do
    inventory[id] = 1
    assert(report(1261360).score < previous)
    previous = report(1261360).score
end
assert(report(1261360).complete == 4 and report(1261360).score == 16)
assert(get(1253938, "material").required == 150)
inventory[260531] = 150
assert(report(1253938).score == 14)
assert(report(1261583).summary:find("闪电") and report(1260354).summary:find("菌丝锣"))
assert(get(1297404, "achievement").achievementID == 63333 and report(1297404).score == 0)
account = false
assert(report(1297404).score == 88 and report(1297405).score == 94 and report(1297407).score == 78)
account = true
assert(report(288587).score > report(142641).score)
assert(get(447151, "cost").required == 900 and get(447151, "cost").origin:find("225557"))
assert(guide.Filter(catalog, "225557", "missing")[1].spellID == 447151)
assert(get(374048, "renown").required == 25)
do
    local originalMoney, originalFaction = money, UnitFactionGroup
    local spell, rank, within, lastID = 1264643, 1, 0
    money = 153238 * 10000
    assert(report(spell).label == "未知" and get(spell, "rank").state == "unknown")
    assert(report(90019).label == "未知" and get(90019, "reputation").title:find("新挑战"))
    C_GossipInfo = {
        GetFriendshipReputationRanks = function(id)
            lastID = id
            return { currentLevel = rank, maxLevel = id == 2472 and 6 or 8 }
        end,
        GetFriendshipReputation = function()
            return { standing = 6000 + within, reactionThreshold = 6000, nextThreshold = 7000 }
        end,
    }
    local first = report(spell)
    assert(lastID == 2767 and first.complete == 1 and first.total == 3 and #first.rows == 3)
    assert(first.label == "极难" and first.summary:find("搏击俱乐部等级 1/8"))
    assert(first.score > report(1264621).score and get(1264621, "rank").required == 6)
    local previous = first.score
    for n = 2, 7 do
        rank = n
        local r = report(spell)
        assert(r.score < previous and r.score > 60 and r.complete == 1)
        previous = r.score
    end
    assert(previous == 69 and report(1264621).score == 12)
    within = 750
    assert(get(spell, "rank").progress == .75 and report(spell).score < previous)
    local filtered = guide.Filter(catalog, "1264643", "missing", {source = "reputation"})
    assert(#filtered == 1 and filtered[1].difficulty == report(spell).score)
    assert(#guide.Filter({byID[spell]}, "2766", "missing", {source = "vendor"}) == 1)
    rank = 8
    assert(report(spell).score == 12 and report(spell).complete == 2)
    money = 0
    assert(get(spell, "cost").required == 10000 and report(spell).score > 12)
    function UnitFactionGroup() return "Horde" end
    assert(get(spell, "rank").state == "met" and lastID == 2766)
    rank = -999
    assert(report(spell).label == "未知")
    rank = 5
    assert(get(347251, "rank").required == 6 and lastID == 2472)
    assert(get(34896, "reputation").origin:find("#941"))
    function UnitFactionGroup() return "Neutral" end
    assert(report(spell).label == "未知" and report(34896).label == "未知")
    money, UnitFactionGroup, C_GossipInfo = originalMoney, originalFaction, nil
    assert(get(39315, "reputation").origin:find("#978") and get(39315, "cost").required == 70)
    assert(get(190977, "reputation").origin:find("#1847"))
    assert(get(1282936, "renown").required == 8 and get(1282936, "renown").origin:find("#2792"))
    for _, id in ipairs({129918, 130137, 130138, 171634, 171839}) do
        assert(get(id, "reputation").required == 8)
    end
    local oldRep, oldMajor = C_Reputation, C_MajorFactions
    local standing, earned = 21000, 0
    C_Reputation = { GetFactionDataByID = function()
        return { reaction = 7, currentStanding = standing, currentReactionThreshold = 21000, nextReactionThreshold = 42000 }
    end }
    C_MajorFactions = { GetMajorFactionData = function()
        return { renownLevel = 7, renownReputationEarned = earned, renownLevelThreshold = 2500 }
    end }
    local start = get(1282936, "renown").score
    assert(get(34896, "reputation").score == 46)
    standing, earned = 31500, 2000
    assert(get(34896, "reputation").score == 34 and get(1282936, "renown").score < start)
    standing, earned = -999, -999
    assert(get(34896, "reputation").score == 46 and get(1282936, "renown").score == start)
    C_Reputation, C_MajorFactions = oldRep, oldMajor
end
assert(get(1261336, "cost").currencyID == 3392 and get(1261336, "cost").required == 2000)
local parts = {}
for _, row in ipairs(report(376875).rows) do
    if row.kind == "cost" then parts[#parts + 1] = row.required end
end
assert(table.concat(parts, ",") == "2,2,750")
MCL_GUIDE_CURRENCY_DATA = {
    [90016] = { { type = "currency", id = 3316, amount = 8000 } },
    [90006] = { { type = "gold", id = 0, amount = 50000 } },
    [3032] = { { type = "currency", id = 3316, amount = 50 } },
    [1297408] = { { type = "currency", id = 3316, amount = 50 } },
    [1261576] = { { type = "item", id = 259361, amount = 1000 } },
}
assert(get(90016, "cost").required == 8000 and get(90016, "cost").origin:find("MCL"))
assert(get(90006, "cost").required == 1000 and get(3032, "cost").required == 2250)
assert(report(eagle).total == 2)
MCL_GUIDE_CURRENCY_DATA[90016][1].amount = -999
assert(get(90016, "vendor").unpriced)
MCL_GUIDE_CURRENCY_DATA = nil
local originalCriteria = GetAchievementCriteriaInfo
local step, calls = 0, 0
function GetAchievementCriteriaInfo(id, index)
    calls = calls + 1
    return "目标", 1, index <= step, 0, 1
end
account = false
guide.InvalidateAchievementProgress()
local initial = report(1261298).score
assert(initial == 48 and report(1261298).score == initial and calls == 3)
step = 2
assert(guide.InvalidateAchievementProgress())
local partial = report(1261298)
assert(partial.score == 24 and partial.total == 1 and partial.complete == 0)
assert(report(90001).label == "未知" and calls == 6)
account, GetAchievementCriteriaInfo = true, originalCriteria
guide.InvalidateAchievementProgress()
do
    local num = GetAchievementNumCriteria
    local region, progress, nextReset = 5, 3, 1801094400 - 4 * 604800
    function GetCurrentRegion() return region end
    function GetServerTime() return nextReset - 3600 end
    C_DateAndTime = { GetSecondsUntilWeeklyReset = function() return 3600 end }
    local spell, faction, previous = 1264184, UnitFactionGroup, currency
    currency = 5331
    local vendor = get(spell, "vendor")
    assert(vendor.title:find("波巴多姆") and vendor.origin:find("本周") and vendor.point.mapID == 84)
    assert(report(spell).complete == 1 and report(spell).total == 2)
    local covered = 0
    for id in pairs(guide.TimewalkingSpells) do
        assert(get(id, "vendor").point and get(id, "cost").required == 5000)
        assert(report(id).total == 2 and not report(id).multiple)
        covered = covered + 1
    end
    assert(covered == 29)
    local sections = guide.SourceSections(byID[spell], guide.Detail(byID[spell]))
    assert(sections[1].rows[1].point == vendor.point and sections[1].rows[1].value:find("56.00, 19.00", 1, true))
    local options = { source = "vendor" }
    assert(#guide.Filter({byID[spell]}, "波巴多姆", "missing", options) == 1)
    function UnitFactionGroup() return "Horde" end
    assert(#guide.Filter({byID[spell]}, "暴风城", "missing", options) == 0)
    assert(#guide.Filter({byID[spell]}, "奥格瑞玛", "missing", options) == 1)
    assert(get(spell, "vendor").point.mapID == 85 and get(294568, "vendor").point.mapID == 624)
    function UnitFactionGroup() return "Neutral" end
    assert(not get(spell, "vendor").point and #guide.Detail(byID[spell]).locations == 2)
    UnitFactionGroup, currency = faction, previous
    nextReset = nextReset + 604800
    assert(get(spell, "vendor").point.mapID == 111 and get(452643, "vendor").point.mapID == 84)
    assert(not report(452643).timewalking.current)
    nextReset = nextReset - 604800
    guide.SetMerchant(spell, false)
    assert(not get(spell, "vendor").point and get(spell, "vendor").title:find("商人未知"))
    guide.SetMerchant(spell, nil)
    guide.SetLocation(spell, { name = "自定地点", mapID = 77, x = 30, y = 40 })
    assert(guide.Detail(byID[spell]).locations[1].mapID == 77 and not get(spell, "vendor").point)
    guide.SetLocation(spell, nil)
    function GetAchievementNumCriteria() return 1 end
    function GetAchievementCriteriaInfo() return "活动周数", 1, false, progress, 4 end
    account = false
    local bird = 1323203
    local weekly = report(bird)
    assert(weekly.total == 1 and weekly.rows[1].title:find("3/4 周") and weekly.summary:find("还需 1"))
    assert(weekly.rows[1].origin:find("剩余 5 周") and weekly.rows[1].origin:find("2027/01/28"))
    nextReset = 1801094400
    assert(report(bird).score <= 100 and report(bird).rows[1].origin:find("剩余 1 周"))
    progress = 2
    assert(report(bird).summary:find("周数不足"))
    progress, nextReset = 3, 1801094400 + 604800
    local choices = guide.SourceSections(byID[spell], guide.Detail(byID[spell]))[1].rows
    assert(not get(spell, "vendor").point and #choices == 11 and choices[1].value:find("游戏日历"))
    for i = 2, #choices do assert(choices[i].point.x and choices[i].point.y and choices[i].point.mapID) end
    local expired = report(bird)
    assert(expired.summary:find("已结束") and expired.label == "未知" and not expired.rows[1].score)
    account = true
    assert(report(bird).complete == 1)
    account, region = false, 1
    assert(report(bird).rows[1].origin:find("2027/01/26"))
    region = -999
    assert(report(bird).label == "未知")
    GetAchievementNumCriteria, GetAchievementCriteriaInfo = num, originalCriteria
    GetCurrentRegion, GetServerTime, C_DateAndTime = nil, nil, nil
    account = true
    guide.InvalidateAchievementProgress()
end
assert(get(300151, "reputation").title:find("2401") and get(300151, "cost").current == 30)
assert(get(312777, "achievement").state == "missing" and get(1261298, "achievement").state == "met")
assert(get(466012, "cost").title:find("还差 200") and get(466012, "renown").title:find("还差 2"))
local before = report(466012).score
level, money = 8, 5000000
assert(report(466012).score < before and report(466012).complete == 2)
level, money, currency = -999, -999, -999
assert(get(466012, "renown").state == "unknown" and get(466012, "cost").state == "unknown")
assert(get(312777, "cost").state == "unknown")
local sub = guide.AchievementCriteria(61584)
assert(sub[1].achievementID == 77 and sub[2].questID == 88 and sub[3].state == "unknown")
do
    local vendors = { source = "vendor" }
    local missing, owned, total = guide.Filter(catalog, "老枪安多", "missing", vendors)
    local matches, allOwned, allTotal = guide.Filter(catalog, "老枪安多", "all", vendors)
    assert(owned == 1 and total == #missing + 1 and #matches == total)
    assert(allOwned == owned and allTotal == total)
    assert(#guide.Filter(catalog, "", "favorites") == 0)
    guide.SetFavorite(90016, true)
    guide.SetFavorite(90010, true)
    guide.SetFavorite(90001, true)
    guide.InitSavedData()
    local favorites, markedOwned, markedTotal = guide.Filter(catalog, "老枪安多", "favorites", vendors)
    assert(markedOwned == 1 and markedTotal == 2 and #favorites == 2)
    assert(#guide.Filter(catalog, "老枪安多", "favorites", {source = "quest"}) == 0)
    guide.SetFavorite(90001, false)
    assert(guide.notes[90001].achievements[77] and not guide.IsFavorite(90001))
    guide.SetMerchant(90016, false)
    guide.SetMerchant(90016, nil)
    assert(guide.IsFavorite(90016))
    guide.SetFavorite(90016, false)
    guide.SetFavorite(90010, false)
    assert(not guide.notes[90016] and not guide.notes[90010])
end
assert(#guide.Filter(catalog, "229945", "missing") == 1)
assert(#guide.Filter(catalog, "88", "missing") >= 1)
function GetCategoryList() return { 1 } end
function GetCategoryNumAchievements() return 1 end
guide.StartAchievementIndex(noop)
assert(get(90011, "achievement").achievementID == 1234)
guide.SetAchievement(1261298, 61584, true)
assert(#report(1261298).rows == 1 and report(1261298).rows[1].manual)
guide.SetAchievement(1261298, 61584, false)
assert(not report(1261298).rows[1].manual)
-- Simulate switching characters with the guide closed. Never save shared storage per character.
do
    local playerGUID, realm, now = "A", "一区", 1800000000
    function UnitGUID() return playerGUID end
    function UnitFullName() return "收藏者", realm end
    function GetServerTime() return now end
    function date(_, t) return "记录时间" .. t end
    function C_CurrencyInfo.GetCurrencyInfo(id) return { quantity = currency, isAccountWide = id == 1813 } end
    local handler
    for _, obj in ipairs(widgets) do
        if obj.scripts.OnEvent then handler = function(event) obj.scripts.OnEvent(obj, event) end end
    end
    assert(handler and not MountCollectionGuideFrame)
    inventory[259361], personalEssence, bankedEssence = 400, 70, 300
    currency, saddles = 250, 1
    handler("PLAYER_ENTERING_WORLD")
    local saved = MountCollectionGuideDB.inventory
    assert(saved.A.items[259361].bags == 400 and saved.A.items[259361].bank == 70)
    assert(not saved.A.items[259361].shared and not saved.A.currencies[1813])
    assert(saved.A.currencies[3392].quantity == 250)
    inventory[259361], now = 500, now + 1
    handler("BAG_UPDATE_DELAYED")
    inventory[259361], currency = -999, -999
    handler("PLAYER_LOGOUT")
    assert(saved.A.items[259361].bags == 500 and saved.A.currencies[3392].quantity == 250)
    playerGUID, realm, now = "B", "二区", now + 1
    inventory[259361], personalEssence, currency, saddles = 150, 50, 500, 0
    guide.InitSavedData()
    handler("PLAYER_ENTERING_WORLD")
    local row = get(eagle, "material")
    assert(row.current == 500 and row.state == "missing" and report(eagle).score == 81)
    assert(row.inventory.otherCount == 570 and row.inventory.personalTotal == 770)
    assert(row.inventory.knownTotal == 1070 and row.inventory.characters == 1)
    assert(row.inventory.summary:find("调齐后足够"))
    assert(row.inventory.details:find("收藏者%-一区") and not row.inventory.details:find("二区"))
    assert(row.inventory.details:find("记录时间1800000001"))
    assert(get(3032, "cost").inventory.knownTotal == 750)
    assert(not get(312777, "cost").inventory and get(312777, "cost").origin:find("战团共享"))
    assert(get(1296759, "cost").inventory.otherCount == 1 and report(1296759).label == "未知")
    inventory[259361] = -999
    assert(get(eagle, "material").inventory.knownTotal == nil)
    inventory[259361], personalEssence, currency = 0, 0, 0
    handler("BANKFRAME_CLOSED")
    handler("CURRENCY_DISPLAY_UPDATE")
    assert(saved.B.items[259361].bags == 0 and saved.B.currencies[3392].quantity == 0)
    playerGUID, realm = "A", "一区"
    assert(get(eagle, "material").inventory.otherCount == 0)
    playerGUID, realm, bankedEssence = "B", "二区", 0
    assert(get(eagle, "material").inventory.otherCount == 570)
    assert(MountCollectionGuideDB.notes[90001].achievements[77])
end
function GetServerExpansionLevel() return 10 end
assert(guide.CurrentExpansion() == "TWW")
function GetServerExpansionLevel() return 11 end
SlashCmdList.MOUNTCOLLECTIONGUIDE("")
assert(MountCollectionGuideFrame.filterButtons.missing.active)
assert(MountCollectionGuideFrame.expansionMenu.label:GetText() == "资料片 · 至暗之夜")
for _, row in ipairs(MountCollectionGuideFrame.rows) do
    if row.mount then assert(row.mount.expansion == "Midnight" and row.mount.collected == false) end
end
SlashCmdList.MOUNTCOLLECTIONGUIDE("1261298")
local card = MountCollectionGuideFrame.view.requirements
local function expand(id)
    for _, button in ipairs(widgets) do
        local row = button.parent
        if row and row.id == id and row.toggle == button and button:IsShown() then
            button.scripts.OnClick()
            return
        end
    end
    error("missing expand button")
end
expand(61584)
expand(77)
assert(card.expanded["/61584/77"])
local clickedQuest
local function clickQuest()
    for _, button in ipairs(widgets) do
        local row = button.parent
        if row and row.questID == 88 and row.quest == button and row:IsShown() and button:IsShown() then
            button.scripts.OnClick()
            return true
        end
    end
end
local originalOpen = guide.OpenQuest
guide.OpenQuest = function(id) clickedQuest = id end
assert(clickQuest() and clickedQuest == 88)
guide.OpenQuest = originalOpen
SlashCmdList.MOUNTCOLLECTIONGUIDE("259361")
local marked, originalMark = nil, guide.MarkMap
guide.MarkMap = function(point) marked = point end
for _, button in ipairs(widgets) do
    local row = button.parent
    if row and row.itemID == 259361 and row.quest == button and button:IsShown() and row:IsShown() then
        assert(row.stockToggle:IsShown() and row.stockText:GetText():find("其他角色记录 570"))
        row.stockToggle.scripts.OnClick()
        assert(row.stockText:GetText():find("收藏者%-一区"))
        row.stockToggle.scripts.OnClick()
        assert(not row.stockText:GetText():find("收藏者%-一区"))
        button.scripts.OnClick()
        row.link.scripts.OnClick()
        break
    end
end
assert(marked and marked.x == 45.84 and marked.mapID == 2437)
assert(MountCollectionGuideWowheadDialog.field:GetText():find("item=259361"))
guide.MarkMap = originalMark
local waypoint, pin, mapID
function CreateVector2D(x, y) return { x = x, y = y } end
UiMapPoint = { CreateFromVector2D = function(id, pos) return { uiMapID = id, position = pos } end }
function C_Map.CanSetUserWaypointOnMap() return true end
function C_Map.SetUserWaypoint(point) waypoint = point end
function C_Map.GetUserWaypoint() return waypoint end
function OpenWorldMap(id) mapID = id end
assert(guide.MarkMap(marked):find("已标记") and mapID == 2437 and waypoint.position.x == marked.x / 100)
function C_Map.CanSetUserWaypointOnMap() return false end
WorldMapFrame = widget()
function WorldMapFrame:GetMapID() return mapID end
function WorldMapFrame:AddDataProvider(provider) provider.GetMap = function() return self end end
function WorldMapFrame:RemoveAllPinsByTemplate() pin = nil end
function WorldMapFrame:AcquirePin()
    local marker = widget()
    function marker:SetPosition(x, y) pin = { x = x, y = y } end
    return marker
end
MapCanvasDataProviderMixin = {}
function CreateFromMixins() return {} end
assert(guide.MarkMap(marked):find("已在地图标记") and pin.y == marked.y / 100)
do
    function GetCurrentRegion() return 5 end
    function GetServerTime() return 1801094400 - 4 * 604800 - 3600 end
    C_DateAndTime = { GetSecondsUntilWeeklyReset = function() return 3600 end }
    SlashCmdList.MOUNTCOLLECTIONGUIDE("1264184")
    function C_Map.CanSetUserWaypointOnMap() return true end
    for _, button in ipairs(widgets) do
        local row = button.parent
        if row and row.quest == button and button:IsShown() and row:IsShown() and button.label:GetText() == "标记商人" then
            button.scripts.OnClick()
            break
        end
    end
    assert(mapID == 84 and waypoint.position.x == .56 and waypoint.position.y == .19)
    function C_Map.CanSetUserWaypointOnMap() return false end
    local link = MountCollectionGuideFrame.view.sourceCards.vendor.rows[1]
    link.scripts.OnClick(link)
    assert(pin.x == .56 and pin.y == .19)
    GetCurrentRegion, GetServerTime, C_DateAndTime = nil, nil, nil
end
WorldMapFrame = nil
card:Render(90002, report(90002))
assert(not clickQuest())
for _, m in ipairs(all) do card:Render(m.id, report(m.id)) end
SlashCmdList.MOUNTCOLLECTIONGUIDE("90002")
assert(MountCollectionGuideFrame.expansionMenu.label:GetText() == "资料片 · 全部")
assert(not next(card.expanded))
SlashCmdList.MOUNTCOLLECTIONGUIDE("275660")
local frame = MountCollectionGuideFrame
assert(frame.rows[1].mount.id == 3032 and frame.expansionMenu.label:GetText() == "资料片 · 至暗之夜")
assert(#frame.rows == 13 and frame.count:GetText() == "已获得 0 / 1 只坐骑")
assert(frame.filterButtons.favorites.label:GetText() == "收藏")
local favorite = frame.summary.favorite
assert(favorite.label:GetText() == "加入收藏")
favorite.scripts.OnClick()
assert(guide.IsFavorite(3032) and favorite.label:GetText() == "取消收藏")
assert(frame.rows[1].name:GetText():find("★") and frame.rows[1].mount.collected == false)
frame.filterButtons.favorites.scripts.OnClick()
assert(frame.rows[1].mount.id == 3032 and frame.count:GetText() == "已获得 0 / 1 只坐骑")
favorite.scripts.OnClick()
assert(not guide.IsFavorite(3032) and not frame.rows[1].mount and frame.noResults:IsShown())
assert(frame.noResults:GetText():find("加入收藏"))
frame.filterButtons.missing.scripts.OnClick()
assert(not frame.rows[1].name:GetText():find("★") and not favorite.active)
function C_Timer.NewTimer(_, callback) callback() end
local function typeSearch(value)
    frame.search:SetText(value)
    frame.search.scripts.OnTextChanged()
end
typeSearch("777777")
assert(frame.rows[1].mount.id == 90003 and frame.expansionMenu.label:GetText() == "资料片 · 全部")
assert(frame.count:GetText() == "已获得 0 / 1 只坐骑")
typeSearch("90010")
assert(frame.count:GetText() == "已获得 1 / 1 只坐骑" and frame.noResults:IsShown())
assert(frame.noResults:GetText():find("全部获得"))
frame.filterButtons.all.scripts.OnClick()
assert(frame.rows[1].mount.id == 90010 and frame.count:GetText() == "已获得 1 / 1 只坐骑")
frame.filterButtons.missing.scripts.OnClick()
typeSearch("275660")
rows[3032].collected = true
for _, obj in ipairs(widgets) do
    if obj.scripts.OnEvent then obj.scripts.OnEvent(obj, "NEW_MOUNT_ADDED") end
end
assert(frame.count:GetText() == "已获得 1 / 1 只坐骑" and not frame.rows[1].mount)
assert(frame.expansionMenu.label:GetText() == "资料片 · 至暗之夜")
typeSearch("")
assert(frame.expansionMenu.label:GetText() == "资料片 · 至暗之夜")
frame.expansionChosen = true
typeSearch("777777")
assert(not frame.rows[1].mount and frame.expansionMenu.label:GetText() == "资料片 · 至暗之夜")
assert(frame.count:GetText() == "已获得 0 / 0 只坐骑" and frame.noResults:GetText():find("没有匹配"))
print(("PASS: %d routes, %d missing mounts, filters, source cards, nested achievements and UI"):format(routes, #all))
