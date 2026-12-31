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
    line = line:gsub("\r$", "")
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
-- The optional DB2 audit supplies real journal rows instead of synthetic fixtures.
local audit = ...
if type(audit) == "function" then return audit(guide, mount) end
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
local itemLinks, saddleRoutes, directRewards = 0, 0, 0
for spell, entry in pairs(guide.WeightIndex) do
    local data = guide.AcquisitionIndex[spell]
    assert(data and data.mountID == entry[1] and data.source)
    if data.saddle then saddleRoutes = saddleRoutes + 1 end
    if data.items then
        itemLinks = itemLinks + 1
        for _, id in ipairs(data.items) do
            if id == data.rewardItemID then directRewards = directRewards + 1 end
            inventory[id] = 0
        end
    end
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
for spell in pairs(guide.AcquisitionIndex) do assert(guide.WeightIndex[spell]) end
assert(itemLinks == 1633 and saddleRoutes == 50 and directRewards == 153)
inventory[103533] = 0
inventory[90045] = 0
rows[24252].raw, rows[60021].raw, rows[73629].raw = "绝版", "绝版", "绝版"
rows[264058].kind, rows[264058].raw = 3, "商人出售：塔路图|n地区：祖达萨|n价格：5000000金币"
rows[1257081].kind, rows[1257081].raw = 6, "成就：“至暗之夜”钥石传奇：第一赛季"
rows[17454].kind, rows[17454].side, rows[17454].raw = 3, 1, "商人出售：米利·羽哨|n地区：丹莫罗|n价格：1金币"
rows[408655].kind, rows[408655].raw = 3, "商人出售：哈洛维·玛尔|n地区：查拉雷克洞窟|n价格：800|Hcurrency:2003|h|h"
rows[171616].kind, rows[171616].raw = 3, "商人出售：商人阿兰达|n地区：坠落之月|n价格：20000金币"
rows[171628].kind, rows[171628].raw = 3, "商人出售：商人达拉克|n地区：霜寒晶壁|n价格：10000金币"
for _, spell in ipairs({ 242305, 253004, 253005, 253006, 253007, 253008 }) do
    rows[spell].kind, rows[spell].raw = 3, "商人出售：可敬的托兰|n地区：阿古斯|n阵营：阿古斯防卫军 - 崇拜|n价格：10000金币"
end
rows[239013].kind, rows[239013].raw = 3, "商人出售：守备官嘉兰娜|n地区：阿古斯|n价格：625000金币"
rows[142641].kind, rows[142641].raw = 3, "商人出售：保尔·诺斯|n地区：搏击竞技场|n价格：1500金币"
rows[230844].kind, rows[230844].raw = 3, "商人出售：奎肯布什|n地区：矿道地铁|n价格：4000金币"
rows[289639].kind, rows[289639].raw = 2, "任务：完成搏击俱乐部任务线"
rows[384963].kind, rows[384963].raw = 3, "商人出售：特雷什|n商人出售：泰萨拉什"
rows[385115].kind, rows[385115].raw = 3, "商人出售：特雷什|n地区：禁忌离岛|n价格：80金币|n商人出售：泰萨拉什|n地区：瓦德拉肯|n价格：80金币"
for spell, points in pairs(guide.VendorIndex) do
    assert(guide.AcquisitionIndex[spell] and #points > 0)
    for _, point in ipairs(points) do
        assert(point.name and point.mapID > 0 and point.x > 0 and point.x < 100 and point.y > 0 and point.y < 100)
        assert(not point.entrance or point.hint)
    end
end
rows[100332].kind, rows[100332].side, rows[100332].raw = 6, 1, "成就：联盟精兵II|n分类：评级战场"
rows[100333].kind, rows[100333].side, rows[100333].raw = 6, 0, "成就：部落精兵II|n分类：评级战场"
rows[327407].side, rows[327408].side = 1, 0
rows[318051].raw = "商人出售：文书大师萨洛恩|n地区：炽蓝仙野|n价格：5000|Hcurrency:1813|h|h"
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
do
    local previous, cash, faction, completed = C_Garrison, money, UnitFactionGroup, C_QuestLog.IsQuestFlaggedCompleted
    money = 105707 * 10000
    local id, rank = 171616, 0
    C_Garrison = { GetGarrisonInfo = function(kind) assert(kind == 2) return rank end }
    local start = get(id, "garrison")
    assert(start.state == "missing" and start.point.mapID == 539 and start.questID == 34582)
    assert(get(id, "cost").required == 20000 and get(171628, "cost").required == 10000)
    assert(get(id, "vendor").point.npcID == 95470 and report(id).complete == 1 and report(id).total == 3)
    C_QuestLog.IsQuestFlaggedCompleted = function(q) return q == 34582 end
    assert(not get(id, "garrison").point)
    C_QuestLog.IsQuestFlaggedCompleted = completed
    local score = report(id).score
    for n = 1, 3 do
        rank = n
        assert(not get(id, "garrison").point and report(id).score < score)
        score = report(id).score
        if n < 3 then assert(score > 40 and get(id, "garrison").origin:find("建筑师桌")) end
    end
    assert(score == 12 and report(id).complete == 2 and get(171628, "garrison").state == "met")
    rank = -999
    assert(report(id).label == "未知" and get(id, "cost").state == "met" and get(id, "vendor").point)
    rank = nil
    C_Garrison.HasGarrison = function(kind) return kind ~= 2 end
    UnitFactionGroup = function() return "Horde" end
    local horde = guide.Filter(guide.BuildCatalog(), "116667", "missing")[1]
    local via = {}
    for _, row in ipairs(guide.Detail(horde).report.rows) do via[row.kind] = row end
    assert(via.garrison.current == 0 and via.garrison.point.mapID == 525 and via.garrison.questID == 33815)
    assert(via.vendor.point.mapID == 590 and via.vendor.point.npcID == 95471)
    C_Garrison, money, UnitFactionGroup = previous, cash, faction
    assert(report(id).label == "未知" and not guide.TownHallMounts[171626])
end
do
    local map, quest, rep, cash = C_Map.GetBestMapForUnit, C_QuestLog.IsQuestFlaggedCompleted, C_Reputation, money
    local area, done = 887, false
    money = 105707 * 10000
    C_Reputation = { GetFactionDataByID = function() return { reaction = 8 } end }
    function C_Map.GetBestMapForUnit() return area end
    function C_QuestLog.IsQuestFlaggedCompleted(id) if id == 47743 then return done end end
    for _, spell in ipairs({ 242305, 253004, 253005, 253006, 253007, 253008 }) do
        local step = get(spell, "quest")
        assert(step.reference and step.questID == 47743 and step.title:find("未完成"))
        assert(report(spell).label == "未知" and report(spell).complete == 2 and report(spell).total == 3)
        for _, pos in ipairs({ { 831, 68.1, 56.9 }, { 883, 66.2, 57.8 }, { 886, 56.6, 30.2 } }) do
            for floor = 0, 1 do
                area = pos[1] + floor
                local point = get(spell, "vendor").point
                assert(point.npcID == 127151 and point.mapID == pos[1] and point.x == pos[2] and point.y == pos[3])
                assert(guide.Detail(byID[spell]).vendor == point)
            end
        end
    end
    assert(get(239013, "vendor").point.npcID == 127120 and not report(239013).uncertain)
    done = -999
    assert(get(253008, "quest").title:find("进度未知"))
    done = true
    assert(report(253008).score == 12 and report(253008).complete == 2)
    for _, id in ipairs({ 940, 941, 84, -999 }) do
        area = id
        local vendor = get(253008, "vendor")
        assert(not vendor.point and #vendor.choices == 3)
    end
    C_Map.GetBestMapForUnit, C_QuestLog.IsQuestFlaggedCompleted, C_Reputation, money = map, quest, rep, cash
end
do
    local id = 408655
    local major, oldLevel, oldCurrency = C_MajorFactions, level, currency
    local m = byID[id]
    assert(m.expansion == "Dragonflight" and m.itemID == 205207)
    for _, query in ipairs({"峈姆鼹鼠人", "2564", "205207"}) do
        assert(#guide.Filter({m}, query, "missing", {source = "reputation", expansion = "Dragonflight"}) == 1)
    end
    level, currency = 1, 5447
    local rep, cost, vendor = get(id, "renown"), get(id, "cost"), get(id, "vendor")
    assert(rep.factionID == 2564 and rep.required == 18 and rep.title:find("还差 17") and rep.origin:find("#989"))
    assert(cost.currencyID == 2003 and cost.required == 800 and cost.current == 5447 and cost.state == "met")
    assert(vendor.point.npcID == 202468 and report(id).complete == 1 and report(id).total == 3)
    assert(#report(id).rows == 3) -- No duplicate journal price or generic reputation action.
    local start = report(id).score
    assert(start > 60 and report(id).summary:find("提升名望"))
    level = 17
    local last = report(id).score
    assert(last > 20 and last < start)
    level = 18
    assert(report(id).score == 12 and report(id).complete == 2 and get(id, "renown").state == "met")
    level = -999
    assert(report(id).label == "未知" and get(id, "vendor").point.npcID == 202468)
    C_MajorFactions = { GetMajorFactionData = function(factionID)
        assert(factionID == 2564)
        return { isUnlocked = false, renownLevel = 18 }
    end }
    assert(get(id, "renown").state == "unknown" and report(id).label == "未知")
    C_MajorFactions = nil
    assert(get(id, "renown").title:find("峈姆鼹鼠人") and report(id).label == "未知")
    C_MajorFactions, level, currency = major, oldLevel, oldCurrency
    for spell, gate in pairs(guide.RenownGates) do
        local row = get(spell, "renown")
        assert(not guide.WeightIndex[spell].gate and row.factionID == gate.factionID and row.required == gate.renownLevel)
    end
    assert(get(423873, "renown").required == 17 and get(423891, "renown").required == 17)
    assert(get(423871, "renown").required == 18 and report(423871).summary:find("宝箱"))
    assert(get(447176, "renown").required == 23 and get(449269, "renown").required == 19)
    assert(get(1261322, "renown").required == 17 and get(1292668, "renown").required == 10)
    assert(get(1268924, "renown").reference and report(1268924).label == "未知")
    C_CovenantSanctumUI = { GetRenownLevel = function() return 45 end }
    assert(get(334398, "renown").state == "met" and get(334398, "cost").required == 5000)
    assert(get(353880, "renown").state == "missing" and get(332456, "renown").state == "unknown")
    assert(not guide.Detail(byID[353875]).sourceKinds.drop and report(353875).total == 1)
    C_CovenantSanctumUI = nil
end
do
    local race, faction, rep = UnitRace, UnitFactionGroup, C_Reputation
    local id = 17454
    assert(byID[id].expansion == "Classic" and get(id, "vendor").point.npcID == 7955)
    assert(#guide.Filter(catalog, "米利·羽哨", "missing") == 9)
    assert(#guide.Filter(catalog, "#7955", "missing") == 9)
    assert(get(id, "reputation").state == "unknown")
    UnitRace = function() return "人类", "Human" end
    assert(get(id, "reputation").state == "missing" and report(id).score > 12)
    C_Reputation = { GetFactionDataByID = function(fid) assert(fid == 54) return { reaction = 8 } end }
    assert(get(id, "reputation").state == "met" and report(id).score == 12)
    C_Reputation = rep
    UnitRace = function() return "侏儒", "Gnome" end
    assert(get(id, "reputation").state == "met" and report(id).score == 12)
    guide.SetMerchant(id, false)
    assert(not get(id, "vendor").point)
    guide.SetMerchant(id, { name = "自定商人", mapID = 88, x = 14, y = 21 })
    assert(get(id, "vendor").point.mapID == 88)
    guide.SetMerchant(id, nil)
    assert(get(id, "vendor").point.mapID == 27)
    assert(guide.VendorPoints(1264643)[1].mapID == 500)
    UnitFactionGroup = function() return "Horde" end
    assert(guide.VendorPoints(1264643)[1].mapID == 503)
    UnitRace, UnitFactionGroup = race, faction
end
do
    local race, faction, rep = UnitRace, UnitFactionGroup, C_Reputation
    local spell, standing, last = 385115, 4, nil
    local drakes = { 384963, 385115, 385131, 385134, 394216, 394218, 394219, 394220 }
    local filters = { expansion = "Dragonflight", source = "reputation" }
    UnitRace = function() return "人类", "Human" end
    C_Reputation = { GetFactionDataByID = function(id)
        last = id
        return { reaction = standing }
    end }
    for i, id in ipairs(drakes) do
        local r = report(id)
        assert(r.label == "困难" and r.total == 3 and r.complete == 1 and last == 2524)
        assert(get(id, "reputation").title:find("黑卫营") and get(id, "reputation").required == 8)
        assert(get(id, "cost").required == (i <= 4 and 80 or 40))
        assert(#get(id, "vendor").choices == 2)
    end
    for _, key in ipairs({ "黑卫营", "暗爪营", "#2523", "#2524" }) do
        assert(#guide.Filter(catalog, key, "missing", filters) == 8)
    end
    assert(guide.Filter(catalog, "198811", "missing", filters)[1].spellID == spell)
    assert(guide.Filter(catalog, "198810", "missing", filters)[1].spellID == 385134)
    local first = report(spell).score
    UnitFactionGroup = function() return "Horde" end
    standing = 7
    assert(get(spell, "reputation").title:find("暗爪营") and last == 2523)
    assert(report(spell).score < first and report(spell).score > 20)
    standing = 8
    assert(report(spell).score == 12 and report(spell).complete == 2)
    standing = -999
    assert(report(spell).label == "未知" and get(spell, "reputation").state == "unknown")
    UnitFactionGroup = function() return "Neutral" end
    last = nil
    assert(report(spell).label == "未知" and not last)
    UnitRace = function() return "龙希尔", "Dracthyr" end
    assert(get(spell, "reputation").state == "met" and report(spell).score == 12 and not last)
    UnitRace = function() return nil end
    assert(report(spell).label == "未知")
    UnitRace, UnitFactionGroup, C_Reputation = race, faction, rep
end
do
    for id = 65637, 65646 do
        assert(get(id, "reputation").required == 8 and get(id, "achievement").state == "missing")
        local costs = {}
        for _, row in ipairs(report(id).rows) do
            if row.kind == "cost" then costs[row.currencyID or row.costType] = row.required end
        end
        assert(costs[241] == 5 and costs.gold == 500)
    end
    assert(get(63232, "cost").required == 100 and get(63232, "reputation").factionID == 72)
    assert(get(88741, "reputation").factionID == 1177 and get(88741, "vendor").point.npcID == 47328)
    assert(get(88741, "cost").required == 200)
    assert(get(230987, "reputation").factionID == 1859 and not guide.Detail(byID[230987]).showMerchant)
    assert(get(113199, "reputation").factionID == 1271 and get(113199, "vendor").point.npcID == 58414)
    for _, id in ipairs({ 332245, 332248, 340503, 342667 }) do
        assert(get(id, "reputation").required == 7 and get(id, "cost").required == 5000)
        assert(get(id, "vendor").point.mapID == 1565)
        local fees = {}
        for _, row in ipairs(report(id).rows) do if row.currencyID then fees[row.currencyID] = row.required end end
        assert(fees[1885] == ((id == 332245 or id == 340503) and 5 or nil))
    end
end
do
    local previous = covenant
    covenant = 4
    assert(#guide.Filter(catalog, "阿提库斯", "missing") == 4)
    for spell in pairs(guide.Stitchmasters) do
        assert(get(spell, "vendor").point.mapID == 1698)
        assert(get(spell, "reputation").state == "missing" and get(spell, "cost").title:find("5000"))
    end
    covenant = 3
    assert(not guide.Detail(byID[336064]).showMerchant and not guide.Detail(byID[312777]).showMerchant)
    covenant = previous
    assert(get(312777, "vendor").point.npcID == 171973)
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
do
    local getInfo, faction, cash = GetAchievementInfo, UnitFactionGroup, money
    local oldRank
    function GetAchievementInfo(id, index)
        if id == 11565 or id == 11566 then
            if oldRank == -1 then return nil end
            return id, "第 3 赛季", 0, id == oldRank
        end
        return getInfo(id, index)
    end
    money = 6357 * 10000
    for _, id in ipairs({142641, 230844, 289639}) do
        local m = byID[id]
        local detail = guide.Detail(m)
        local cards, notes = guide.SourceSections(m, detail)
        assert(detail.report.label == "绝版" and get(id, "legacy").title:find("搏击俱乐部"))
        assert(not detail.showMerchant and not detail.vendor and not detail.route and #detail.locations == 0)
        assert(#cards == 1 and cards[1].kind == "legacy" and notes == "" and not cards[1].rows[1].point)
        assert(#guide.Filter({m}, "", "missing", {source = "vendor"}) == 0)
        assert(#guide.Filter({m}, "", "missing", {source = "legacy"}) == 1)
    end
    assert(#guide.Filter(catalog, "98405", "missing", {source = "legacy"}) == 1)
    assert(not get(25863, "legacy").title:find("搏击俱乐部"))
    inventory[98405] = 1
    assert(get(142641, "learn").itemID == 98405 and not report(142641).unavailable)
    inventory[98405] = 0
    for _, rank in ipairs({11565, 11566, -1}) do
        oldRank = rank
        UnitFactionGroup = function() return rank == 11566 and "Horde" or "Alliance" end
        local m = guide.Filter(guide.BuildCatalog(), "142403", "missing")[1]
        local d = guide.Detail(m)
        assert(d.report.label == "未知" and d.showMerchant and d.report.summary:find("补购"))
        assert(#d.report.rows == 1 and d.report.rows[1].point.npcID == (rank == 11566 and 68364 or 68363))
        local cards = guide.SourceSections(m, d)
        assert(cards[1].rows[1].value:find("补购") and cards[1].rows[2].point)
    end
    GetAchievementInfo, UnitFactionGroup, money = getInfo, faction, cash
end
for _, id in ipairs({90017, 90018}) do
    assert(report(id).label == "未知" and byID[id].locationHint == "测试地区")
end
do
    local info, race, class = GetAchievementInfo, UnitRace, UnitClass
    GetAchievementInfo = function(id) return id, "旧赛季成就", 0, false end
    for spell in pairs(guide.RetiredSources) do
        local d = guide.Detail(byID[spell])
        assert(d.report.label == "绝版" and not d.showMerchant and #d.locations == 0, spell)
        assert(not get(spell, "legacy").title:find("安其拉"))
    end
    inventory[90045] = 1
    assert(report(129552).label == "未知" and get(129552, "vendor").point.npcID == 66973)
    inventory[90045] = 0
    assert(report(1262840).label == "绝版" and not report(1266211).unavailable)
    for spell in pairs(guide.LimitedSources) do
        assert(report(spell).label == "未知" and not report(spell).unavailable, spell)
    end
    assert(get(441324, "vendor").point.mapID == 627)
    for spell, kind in pairs(guide.ReplacementSources) do
        local d = guide.Detail(byID[spell])
        assert(d.sourceKinds[kind] and not d.showMerchant and #d.locations == 0, spell)
        if kind == "unreleased" then
            assert(d.report.label == "未开放")
        elseif kind ~= "class" then
            assert(not d.report.unavailable and get(spell, kind).state == "action", spell)
        end
    end
    assert(#guide.Filter(catalog, "19902", "missing", {source = "blackmarket"}) == 1)
    assert(#report(264058).rows == 1 and get(264058, "blackmarket").title:find("竞拍"))
    UnitRace = function() return "德莱尼", "Draenei" end
    UnitClass = function() return "圣骑士", "PALADIN" end
    assert(get(73629, "faction").state == "met" and not report(73629).unavailable)
    GetAchievementInfo, UnitRace, UnitClass = info, race, class
end
for _, id in ipairs({1261629, 1261648}) do
    assert(report(id).label == "未知" and not report(id).multiple and get(id, "pvp").title:find("已结束"))
end
local exchanges = guide.Filter(catalog, "279396", "missing", midnightVendors)
assert(#exchanges == 8)
assert(#guide.Filter(catalog, "279396", "missing", {source = "vendor"}) == 22)
assert(get(1257081, "cost").itemID == 279396 and get(1257081, "achievement").reference)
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
assert(get(1297404, "achievement").achievementID == 63333 and report(1297404).uncertain)
assert(get(1297404, "delivery").itemID == 275657)
account = false
assert(report(1297404).score == 88 and report(1297405).score == 94 and report(1297407).score == 78)
account = true
assert(get(288587, "cost").score > get(17454, "cost").score)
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
    assert(get(88741, "reputation").factionID == 1178 and guide.VendorPoints(88741)[1].npcID == 48531)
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
    local id, oldCurrency = 318051, currency
    local num, info = GetAchievementNumCriteria, GetAchievementInfo
    local shows = 0
    function GetAchievementNumCriteria() return 7 end
    function GetAchievementCriteriaInfo(_, i) return "演出" .. i, 1, i <= shows, 0, 1 end
    currency, account = 40974, false
    local mount = byID[id]
    assert(mount.itemID == 180748 and mount.expansion == "Shadowlands")
    local options = { expansion = "Shadowlands", source = "vendor" }
    for _, query in ipairs({"180748", "14353", "163714", "文书大师萨洛恩"}) do
        assert(guide.Filter({mount}, query, "missing", options)[1] == mount)
    end
    local detail = guide.Detail(mount)
    local first, target = detail.report, get(id, "vendor").point
    assert(not detail.sourceKinds.reputation and not first.multiple)
    assert(first.total == 3 and first.complete == 1 and #first.rows == 3 and first.score == 70)
    assert(first.score == mount.difficulty and get(id, "achievement").achievementID == 14353)
    assert(get(id, "cost").currencyID == 1813 and get(id, "cost").required == 5000)
    assert(target.mapID == 1565 and target.x == 43.1 and target.y == 47.1)
    assert(get(id, "vendor").origin:find("/targetexact 文书大师萨洛恩"))
    local link = guide.SourceSections(mount, detail)[1].rows[1]
    assert(link.point == target and link.value:find("43.10, 47.10", 1, true))
    shows = 4
    guide.InvalidateAchievementProgress()
    assert(get(id, "achievement").progress == 4/7 and report(id).score < first.score)
    account = true
    assert(not personal and report(id).complete == 2 and report(id).score == 12)
    function GetAchievementInfo() return nil end
    assert(report(id).label == "未知" and get(id, "achievement").title:find("炽蓝仙野的舞台"))
    GetAchievementInfo, GetAchievementNumCriteria, GetAchievementCriteriaInfo = info, num, originalCriteria
    guide.InvalidateAchievementProgress()
    currency = oldCurrency
    guide.SetMerchant(id, false)
    assert(not get(id, "vendor").point)
    guide.SetMerchant(id, { name = "自定商人", mapID = 88, x = 14, y = 21 })
    assert(get(id, "vendor").point.mapID == 88)
    guide.SetMerchant(id, nil)
    assert(get(466012, "vendor").point.npcID == 235621 and not get(90016, "vendor").point)
end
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
assert(#report(1261298).rows == 2 and report(1261298).rows[1].manual)
assert(get(1261298, "delivery").itemID == 257145)
guide.SetAchievement(1261298, 61584, false)
assert(not report(1261298).rows[1].manual)
do
    local horse, wolf = 100332, 100333
    local playerSide, oldAccount, oldPersonal = UnitFactionGroup, account, personal
    account, personal = true, false
    local result = report(horse)
    local clue = get(horse, "achievement")
    assert(clue.achievementID == 5823 and clue.reference and clue.origin:find("其他角色"))
    assert(result.label == "未知" and result.complete == 1 and result.summary:find("邪气鞍座"))
    assert(get(horse, "cost").itemID == 103533 and get(horse, "cost").state == "unknown")
    assert(get(horse, "vendor").point.mapID == 84 and get(horse, "vendor").point.x == 77)
    assert(get(wolf, "achievement").achievementID == 5824 and get(wolf, "vendor").point.mapID == 85)
    assert(get(327407, "vendor").point.npcID == 73190 and get(327408, "vendor").point.npcID == 73151)
    assert(#guide.Filter(catalog, "邪气鞍座", "missing") == 50)
    assert(#guide.Filter(catalog, "103533", "missing", {source = "vendor"}) == 50)
    assert(guide.Filter(catalog, "70909", "missing")[1].spellID == horse)
    account, inventory[103533] = false, 1
    assert(report(horse).score == 12 and get(horse, "cost").state == "met")
    assert(get(horse, "achievement").reference and report(horse).complete == 2 and report(horse).total == 3)
    assert(get(wolf, "faction").state == "missing")
    UnitFactionGroup = function() return "Horde" end
    assert(get(horse, "faction").state == "missing" and report(wolf).score == 12)
    inventory[103533], UnitFactionGroup, account, personal = 0, playerSide, oldAccount, oldPersonal

    local held, scans = 70909, 0
    C_Container = {
        GetContainerNumSlots = function(bag) return bag == 0 and 1 or 0 end,
        GetContainerItemID = function() scans = scans + 1 return held end,
    }
    assert(get(horse, "learn").itemID == 70909 and report(horse).score == 3 and scans == 1)
    held = -999
    guide.InventoryEvent("BAG_UPDATE_DELAYED")
    assert(report(horse).label == "未知" and scans == 2)
    held = 257145
    guide.InventoryEvent("BAG_UPDATE_DELAYED")
    assert(get(1261298, "learn").itemID == held and scans == 3)
    C_Container = nil
    guide.InventoryEvent("BAG_UPDATE_DELAYED")
    assert(report(90005).uncertain and get(90005, "delivery").state == "unknown")
    for _, mountInfo in ipairs(all) do
        local r = report(mountInfo.id)
        assert(r.label ~= "已满足", mountInfo.id)
    end
end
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
    local currencyInfo, previousCurrency = C_CurrencyInfo.GetCurrencyInfo, currency
    local ledger = { B = { label = "收藏者-二区", currencies = { [1813] = { quantity = 99999 } } } }
    for i = 1, 25 do
        ledger["alt" .. i] = { label = ("角色%02d-一区"):format(i),
            currencies = { [1813] = { quantity = i == 1 and 3241 or 999, updated = now } } }
    end
    ledger.zero = { label = "空角色-一区", currencies = { [1813] = { quantity = 0 } } }
    ledger.unknown = { label = "未记录-一区" }
    MountCollectionGuideDB.inventory = ledger
    function C_CurrencyInfo.GetCurrencyInfo() return { quantity = currency, isAccountWide = false } end
    currency = 1700
    local overview = guide.AnimaOverview()
    assert(#overview.rows == 28 and overview.known == 27 and overview.total == 3241 + 1700 + 24 * 999)
    assert(overview.boxes == 4 and overview.rows[2].current and overview.rows[27].quantity == 0)
    assert(overview.rows[28].quantity == nil)
    SlashCmdList.MOUNTCOLLECTIONGUIDE("心能")
    local panel = MountCollectionGuideAnima
    assert(not MountCollectionGuideFrame and panel:IsShown() and panel.rows[1][1]:GetText() == "角色01-一区")
    panel.scripts.OnMouseWheel(panel, -1)
    panel.nextPage.scripts.OnClick()
    assert(panel.page:GetText():find("第 3 / 3 页") and not panel.rows[9][1]:IsShown())
    panel.onlyBoxes.scripts.OnClick(panel.onlyBoxes)
    assert(panel.page:GetText():find("符合条件 2 个角色") and not panel.rows[3][1]:IsShown())
    panel.search:SetText("二区")
    panel.search.scripts.OnTextChanged(panel.search, true)
    assert(panel.rows[1][1]:GetText() == "收藏者-二区" and not panel.rows[2][1]:IsShown())
    currency = 0
    handler("CURRENCY_DISPLAY_UPDATE")
    assert(ledger.B.currencies[1813].quantity == 0 and ledger.B.currencies[1813].covenantID == covenant)
    assert(panel.empty:GetText() ~= "")
    currency = -999
    assert(guide.AnimaOverview().known == 26)
    panel:Hide()
    SlashCmdList.MOUNTCOLLECTIONGUIDE("anima")
    assert(panel:IsShown() and panel.rows[1][1]:IsShown() and not panel.onlyBoxes.active)
    panel:Hide()
    C_CurrencyInfo.GetCurrencyInfo, currency, MountCollectionGuideDB.inventory = currencyInfo, previousCurrency, saved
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
local function checkVendorMarker(query, expectedMap, x, y)
    SlashCmdList.MOUNTCOLLECTIONGUIDE(query)
    waypoint, pin = nil, nil
    function C_Map.CanSetUserWaypointOnMap() return true end
    for _, button in ipairs(widgets) do
        local row = button.parent
        if row and row.quest == button and button:IsShown() and row:IsShown() and button.label:GetText() == "标记商人" then
            button.scripts.OnClick()
            break
        end
    end
    assert(mapID == expectedMap and waypoint.position.x == x / 100 and waypoint.position.y == y / 100)
    function C_Map.CanSetUserWaypointOnMap() return false end
    local link = MountCollectionGuideFrame.view.sourceCards.vendor.rows[1]
    link.scripts.OnClick(link)
    assert(pin.x == x / 100 and pin.y == y / 100)
end
checkVendorMarker("17454", 27, 56.2, 46.2)
checkVendorMarker("205207", 2133, 56.5, 55.6)
checkVendorMarker("116655", 582, 30, 34.4)
function C_Map.CanSetUserWaypointOnMap() return true end
for _, button in ipairs(widgets) do
    local row = button.parent
    if row and row.quest == button and button:IsShown() and row:IsShown() and button.label:GetText() == "标记起点" then
        button.scripts.OnClick()
        break
    end
end
assert(mapID == 539 and waypoint.position.x == .27 and waypoint.position.y == .08)
function C_Map.CanSetUserWaypointOnMap() return false end
do
    local choices, previous = {}, MenuUtil
    MenuUtil = { CreateContextMenu = function(_, build)
        build(nil, { CreateTitle = function() end, CreateButton = function(_, label, callback)
            assert(label ~= "")
            choices[#choices + 1] = callback
        end })
    end }
    SlashCmdList.MOUNTCOLLECTIONGUIDE("384963")
    for _, button in ipairs(widgets) do
        local row = button.parent
        if row and row.quest == button and button:IsShown() and row:IsShown() and button.label:GetText() == "选择地点" then
            button.scripts.OnClick(button)
            break
        end
    end
    assert(#choices == 2)
    function C_Map.CanSetUserWaypointOnMap() return true end
    choices[1]()
    assert(mapID == 2151)
    choices[2]()
    assert(mapID == 2112)
    MenuUtil = previous
end
checkVendorMarker("318051", 1565, 43.1, 47.1)
do
    local map, area = C_Map.GetBestMapForUnit, 887
    function C_Map.GetBestMapForUnit() return area end
    checkVendorMarker("253008", 886, 56.6, 30.2)
    area = 883
    for _, obj in ipairs(widgets) do
        if obj.scripts.OnEvent then obj.scripts.OnEvent(obj, "ZONE_CHANGED_NEW_AREA") end
    end
    assert(MountCollectionGuideFrame.detail.vendor.mapID == 883)
    checkVendorMarker("253008", 883, 66.2, 57.8)
    area = 832
    checkVendorMarker("253008", 831, 68.1, 56.9)
    checkVendorMarker("239013", 831, 43.26, 74.43)
    C_Map.GetBestMapForUnit = map
end
checkVendorMarker("100332", 84, 77, 65.9)
checkVendorMarker("100333", 85, 41.7, 73.2)
do
    function GetCurrentRegion() return 5 end
    function GetServerTime() return 1801094400 - 4 * 604800 - 3600 end
    C_DateAndTime = { GetSecondsUntilWeeklyReset = function() return 3600 end }
    checkVendorMarker("1264184", 84, 56, 19)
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
-- Recreate the UI with only SavedVariables carried over for filter choices.
local function reloadGuide()
    frame:Hide()
    guide.InitSavedData()
    assert(loadfile(root .. "Interface.lua"))(name, guide)
    SlashCmdList.MOUNTCOLLECTIONGUIDE("")
    frame = MountCollectionGuideFrame
end
local function choose(control, label)
    local choices = {}
    MenuUtil = { CreateContextMenu = function(_, build)
        build(nil, { CreateTitle = noop, CreateRadio = function(_, title, _, selectOption)
            choices[title] = selectOption
        end })
    end }
    control.scripts.OnClick(control)
    MenuUtil = nil
    assert(choices[label])()
end
choose(frame.expansionMenu, "至暗之夜")
reloadGuide()
typeSearch("777777")
assert(not frame.rows[1].mount and frame.expansionMenu.label:GetText() == "资料片 · 至暗之夜")
assert(frame.count:GetText() == "已获得 0 / 0 只坐骑" and frame.noResults:GetText():find("没有匹配"))
typeSearch("")
choose(frame.expansionMenu, "暗影国度")
choose(frame.sourceMenu, "商人购买")
guide.SetFavorite(318051, true)
frame.filterButtons.favorites.scripts.OnClick()
reloadGuide()
assert(frame.filterButtons.favorites.active and frame.expansionMenu.label:GetText() == "资料片 · 暗影国度")
assert(frame.sourceMenu.label:GetText() == "来源 · 商人购买")
assert(frame.rows[1].mount.id == 318051 and frame.count:GetText() == "已获得 0 / 1 只坐骑")
choose(frame.expansionMenu, "全部")
choose(frame.sourceMenu, "全部")
frame.filterButtons.all.scripts.OnClick()
reloadGuide()
assert(frame.filterButtons.all.active and frame.expansionMenu.label:GetText() == "资料片 · 全部")
assert(frame.sourceMenu.label:GetText() == "来源 · 全部")
frame.filterButtons.missing.scripts.OnClick()
choose(frame.expansionMenu, "跟随当前资料片")
typeSearch("777777")
assert(frame.expansionMenu.label:GetText() == "资料片 · 全部")
assert(MountCollectionGuideDB.filters.expansion == "current")
function GetServerExpansionLevel() return 10 end
reloadGuide()
assert(frame.search:GetText() == "" and frame.expansionMenu.label:GetText() == "资料片 · 地心之战")
MountCollectionGuideDB.filters = { tab = "annotated", expansion = "obsolete", source = "obsolete" }
reloadGuide()
assert(frame.filterButtons.missing.active and frame.expansionMenu.label:GetText() == "资料片 · 地心之战")
assert(frame.sourceMenu.label:GetText() == "来源 · 全部" and guide.IsFavorite(318051))
assert(MountCollectionGuideDB.notes[90001].achievements[77] and MountCollectionGuideDB.inventory.A)
print(("PASS: %d routes, %d missing mounts, filters, source cards, nested achievements and UI"):format(routes, #all))
