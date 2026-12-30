local _, guide = ...

local function readAPI(fn, valueType, ...)
    if not fn then return end
    local ok, value = pcall(fn, ...)
    if ok then return guide.Read(value, valueType) end
end

local function status(done)
    if done == nil then return "unknown" end
    return done and "met" or "missing"
end

local function add(report, kind, title, origin, state)
    local row = { kind = kind, title = title, origin = origin, state = state or "action" }
    report.rows[#report.rows + 1] = row
    return row
end

local function quantity(report, kind, name, origin, current, required, costType)
    local row = add(report, kind, name, origin, "unknown")
    row.current, row.required, row.resource, row.costType = current, required, name, costType
    if current == nil then
        row.title = ("%s · 需要 %d · 当前未知"):format(name, required)
        if kind == "cost" or kind == "renown" or kind == "rank" then
            report.uncertain = report.uncertain or (name .. "的当前进度不可读，请核实购买条件。")
        end
    else
        row.state = status(current >= required)
        row.title = ("%s · %d / %d"):format(name, current, required)
        if current < required then row.title = row.title .. (" · 还差 %d"):format(required - current) end
    end
    return row
end

local function treasureMaterials(report, profile)
    for _, material in ipairs(profile.materials) do
        local id = material.itemID
        local stock = guide.ItemStock(id)
        local bags = stock.bags
        local total = bags and (bags + (stock.bank or 0) + (material.warbound and stock.shared or 0))
        local source = "Wowhead 物品 #" .. id
        if total and total > bags and bags < material.amount then
            source = source .. " · 开启前请取出银行中的材料"
        end
        local row = quantity(report, "material", material.name, source, total, material.amount)
        row.stock, row.warbound = stock, material.warbound
        row.itemID, row.point, row.chance, row.weight = id, material.point, material.chance, material.weight
        if row.state == "unknown" then
            report.uncertain = report.uncertain or "材料数量暂不可读，无法评估剩余难度。"
        end
        if row.state ~= "met" then
            if material.sample then
                row.origin = row.origin .. ("\n%s掉落样本约 %.1f%%，其他怪物可能不同"):format(material.sample, material.chance * 100)
            elseif profile.method then
                row.origin = row.origin .. "\n" .. profile.method
            end
        end
    end
end

-- Cache only the direct criteria of pending account rewards. Nested rows stay lazy.
local progressCache = {}
function guide.InvalidateAchievementProgress()
    local hadProgress = next(progressCache) ~= nil
    progressCache = {}
    return hadProgress
end

local function achievementProgress(id)
    if progressCache[id] ~= nil then return progressCache[id] or nil end
    progressCache[id] = false
    local count = readAPI(GetAchievementNumCriteria, "number", id)
    if not count or count < 1 then return end
    local sum = 0
    for index = 1, count do
        local ok, _, _, done, current, required = pcall(GetAchievementCriteriaInfo, id, index)
        if not ok then return end
        done = guide.Read(done, "boolean")
        if done == nil then return end
        current, required = guide.Read(current, "number"), guide.Read(required, "number")
        if done then
            sum = sum + 1
        elseif current and required and required > 1 and current > 0 and current < required then
            sum = sum + current / required
        end
    end
    if sum > 0 and sum < count then
        progressCache[id] = sum / count
        return progressCache[id]
    end
end

local function achievement(report, id, origin, personal, reference, manual)
    if report.achievements[id] then return end
    local info = guide.Achievement(id) or { name = "成就名称暂不可读" }
    local done = info.completed
    if personal then
        done = info.earnedByMe
        if done == nil and info.completed == false then done = false end
    end
    local scope = personal and "本角色" or "账号"
    local progress = done == nil and "进度未知" or (done and "已完成" or "未完成")
    if personal and not done and info.completed then progress = progress .. "（账号已完成）" end
    local row = add(report, "achievement", info.name .. "  #" .. id, origin .. " · " .. scope .. progress, status(done))
    row.achievementID, row.description, row.reference = id, info.description, reference
    if done == false and not reference and not personal then row.progress = achievementProgress(id) end
    row.manual = manual and manual[id] == true
    report.achievements[id], report.hasAchievements = true, true
end

local function eventWeeksLeft(event)
    local region = readAPI(GetCurrentRegion, "number")
    local schedule = event.regions[region]
    local now = readAPI(GetServerTime, "number")
    local reset = readAPI(C_DateAndTime and C_DateAndTime.GetSecondsUntilWeeklyReset, "number")
    local week = 7 * 86400
    if schedule and now and reset and reset > 0 and reset <= week then
        -- Match the announced final day to the nearest regional weekly reset.
        return 1 + math.floor((schedule.endDay - now - reset) / week + .5), schedule
    end
    return nil, schedule
end

function guide.TimewalkingVendors(mount, note)
    local key = guide.TimewalkingSpells[mount.spellID]
    if not key or (note and (note.vendor ~= nil or note.acquisitionLocation)) then return end
    local event = guide.WeeklyEvents[64207]
    local left = eventWeeksLeft(event)
    local current = left and event.rotation[event.weeks - left + 1]
    if key == "any" then key = current end
    local side = readAPI(UnitFactionGroup, "string", "player")
    local knownSide = side == "Alliance" or side == "Horde"
    local points, labels = {}, {}
    for _, expansion in ipairs(guide.Expansions) do
        local id, title = unpack(expansion)
        if not key or key == id then
            for _, point in ipairs(guide.TimewalkingLocations[id] or {}) do
                if not point.side or not knownSide or point.side == side then
                    local label = current == id and ("本周 · " .. title) or title
                    if point.side and not knownSide then
                        label = label .. (point.side == "Alliance" and " · 联盟" or " · 部落")
                    end
                    points[#points + 1], labels[#labels + 1] = point, label
                end
            end
        end
    end
    if #points == 0 then return end
    return { points = points, labels = labels, current = current ~= nil and key == current,
        primary = #points == 1 and points[1] or nil }
end

local function weeklyReward(report, mount)
    local gate = mount.weights.gate
    local event = gate and guide.WeeklyEvents[gate.achievementID]
    if not event or event.spellID ~= mount.spellID then return end
    local row
    for _, candidate in ipairs(report.rows) do
        if candidate.achievementID == gate.achievementID and not candidate.reference then row = candidate end
    end
    if not row or row.state == "met" then return end
    local left, schedule = eventWeeksLeft(event)
    if schedule then row.origin = row.origin .. "\n活动日期 " .. schedule.dates end
    local ok, _, _, _, count, required = pcall(GetAchievementCriteriaInfo, row.achievementID, 1)
    count = ok and guide.Read(count, "number")
    local needed
    if count and guide.Read(required, "number") == event.required and count >= 0 and count < event.required then
        needed = event.required - count
        row.progress = count / event.required
        row.title = row.title .. (" · %d/%d 周"):format(count, event.required)
        row.weekReason = ("还需 %d 个不同的活动周"):format(needed)
    end
    if not left then
        report.uncertain = "活动时间暂不可读，请核对游戏日历。"
    elseif left <= 0 then
        report.uncertain = "本期紊乱时间流已结束，后续兑换途径待确认。"
    elseif left > event.weeks then
        report.uncertain = "本期紊乱时间流尚未开始。"
    else
        row.origin = row.origin .. (" · 剩余 %d 周（含本周）\n%s"):format(left, event.method)
        if needed and needed > left then
            report.uncertain = "本期剩余周数不足，后续兑换途径待确认。"
        end
    end
    if report.uncertain then row.reference = true end
end

local standings = { "仇恨", "敌对", "敌意", "中立", "友善", "尊敬", "崇敬", "崇拜" }

local function levelProgress(row, value, low, high)
    if row.state == "missing" and value and low and high and low <= value and value < high then
        row.progress = (value - low) / (high - low)
        row.origin = row.origin .. (" · 本级 %d/%d"):format(value - low, high - low)
    end
end

local function rankRequirement(report, route, id, origin)
    local api = C_GossipInfo
    local ranks = id and readAPI(api and api.GetFriendshipReputationRanks, "table", id)
    local current = ranks and guide.Read(ranks.currentLevel, "number")
    local maximum = ranks and guide.Read(ranks.maxLevel, "number")
    if current and (current < 1 or (maximum and (current > maximum or maximum < route.friendshipRank))) then
        current = nil
    end
    local name = route.factionBySide and "搏击俱乐部等级" or (id == 2472 and "档案员卷宗等级" or "阵营等级")
    local row = quantity(report, "rank", name, origin .. (id and " · 阵营 #" .. id or " · 阵营待确认"),
        current, route.friendshipRank)
    if row.state ~= "missing" then return end
    local info = readAPI(api and api.GetFriendshipReputation, "table", id)
    local value = info and guide.Read(info.standing, "number")
    local low = info and guide.Read(info.reactionThreshold, "number")
    local high = info and guide.Read(info.nextThreshold, "number")
    levelProgress(row, value, low, high)
end

local function purchase(report, route, origin, side, skipPrice)
    local id = route.factionID or (route.factionBySide and route.factionBySide[side])
    if route.friendshipRank then
        rankRequirement(report, route, id, origin)
    elseif route.renownLevel then
        local info = id and readAPI(C_MajorFactions and C_MajorFactions.GetMajorFactionData, "table", id)
        local name = (info and guide.Read(info.name, "string")) or route.factionName
            or (id == 2685 and "加乐宫会员奖励俱乐部") or "主要阵营"
        local row = quantity(report, "renown", name .. (route.renownLabel or "名望"), origin .. (id and " · 阵营 #" .. id or ""),
            info and guide.Read(info.renownLevel, "number"), route.renownLevel)
        if info then
            levelProgress(row, guide.Read(info.renownReputationEarned, "number"), 0, guide.Read(info.renownLevelThreshold, "number"))
        end
    elseif route.standing then
        local info = id and readAPI(C_Reputation and C_Reputation.GetFactionDataByID, "table", id)
        local current = info and guide.Read(info.reaction, "number")
        local name = (info and guide.Read(info.name, "string")) or "阵营声望"
        local row = add(report, "reputation", ("%s · %s / %s"):format(name, standings[current] or "未知",
            standings[route.standing]), origin .. (id and " · 阵营 #" .. id or ""), "unknown")
        if standings[current] then
            row.state = status(current >= route.standing)
            row.current, row.required = current, route.standing
            levelProgress(row, guide.Read(info.currentStanding, "number"), guide.Read(info.currentReactionThreshold, "number"),
                guide.Read(info.nextReactionThreshold, "number"))
        else
            report.uncertain = report.uncertain or "声望进度不可读，请核实购买条件。"
        end
    end
    if skipPrice then return end
    if route.currencyID then
        local info = readAPI(C_CurrencyInfo and C_CurrencyInfo.GetCurrencyInfo, "table", route.currencyID)
        local name = (info and guide.Read(info.name, "string")) or route.currencyName
            or (route.currencyID == 1813 and "贮藏心能") or "货币"
        local row = quantity(report, "cost", name, origin .. " · 货币 #" .. route.currencyID,
            info and guide.Read(info.quantity, "number"), route.amount, "currency")
        row.currencyID = route.currencyID
        row.accountWide = guide.CurrencyScope(route.currencyID, info)
    end
    if route.costItemID then
        local item = route.costItemID
        local name = route.tokenName or readAPI(C_Item and C_Item.GetItemNameByID, "string", item) or "兑换物品"
        local stock = guide.ItemStock(item)
        local count = stock.bags
        local source = origin .. " · 背包物品 #" .. item
        local row
        -- An empty bag cannot distinguish unused, spent, banked or unearned tokens.
        if count == nil or (route.amount == 1 and count == 0) then
            report.uncertain = "兑换资格未知，请核对持有物品和商人库存。"
            local reason = count == nil and "背包数量不可读" or "当前角色背包未找到，无法判断是否已兑换"
            row = add(report, "cost", ("需要 %d 个%s"):format(route.amount, name), source .. " · " .. reason, "unknown")
        else
            row = quantity(report, "cost", name, source, count, route.amount, "item")
        end
        row.itemID, row.stock = item, stock
    end
    if route.gold then
        local copper = readAPI(GetMoney, "number")
        quantity(report, "cost", "金币", origin .. " · 角色持有", copper and math.floor(copper / 10000), route.gold, "gold")
    end
end

-- Use only a single price for an unambiguous vendor route without a journal price.
function guide.SupplementalPrice(spellID)
    local db = guide.Read(MCL_GUIDE_CURRENCY_DATA, "table")
    local prices = db and guide.Read(db[spellID], "table")
    if not prices or #prices ~= 1 then return end
    local price = guide.Read(prices[1], "table")
    if not price then return end
    local kind = guide.Read(price.type, "string")
    local amount = guide.Read(price.amount, "number")
    if not amount or amount <= 0 or amount ~= math.floor(amount) then return end
    if kind == "gold" and amount % 10000 == 0 then return { gold = amount / 10000 } end
    local id = guide.Read(price.id, "number")
    if not id or not guide.PositiveID(id) then return end
    if kind == "currency" then return { currencyID = id, amount = amount } end
    if kind == "item" then return { costItemID = id, amount = amount } end
end

local actions = {
    vendor = "向商人购买", drop = "击败掉落目标并取得坐骑", treasure = "找到并开启宝藏",
    quest = "完成奖励任务", profession = "通过专业制造获取", achievement = "完成奖励成就",
    reputation = "达到所需声望或名望", event = "在世界事件期间参与活动", pvp = "达成 PvP 奖励要求",
    trading = "等待商栈上架并兑换", blackmarket = "等待黑市上架并竞拍", promotion = "满足活动资格并领取",
    shop = "确认商城在售并购买", card = "凭有效卡牌兑换码领取", discovery = "完成探索解锁",
}

local fieldLabels = {
    requirement = "前置要求", level = "等级", price = "费用", difficulty = "难度", instance = "副本",
    skill = "技能等级", materials = "材料", recipe = "配方", time = "开放时间", season = "赛季", rating = "评级",
}

-- A collection of journal links does not say whether the routes are alternatives.
local function multipleSources(kinds, journal)
    local count = 0
    for key in pairs(actions) do
        if kinds[key] and key ~= "reputation" and key ~= "event"
            and not (key == "vendor" and kinds.trading) then count = count + 1 end
    end
    local quest = next(journal.quests)
    return count > 1 or (quest and next(journal.quests, quest) ~= nil)
end

local function journalSteps(report, mount, journal, kinds, route, note)
    local targets = {}
    for _, field in ipairs(journal.fields) do
        local key, value = field.key, field.value
        if key and value then
            local label = fieldLabels[key]
            if label then
                report.fields[key] = true
                local gold = key == "price" and guide.PositiveID(value:gsub(",", ""):match("^(%d+)%s*金币$"))
                local level = key == "level" and guide.PositiveID(value:match("^(%d+)$") or value:match("^(%d+)%s*级$"))
                local sameGold = gold and report.prices and #report.prices == 1 and report.prices[1].gold == gold
                if gold and not report.prices and not (route and (route.gold or route.amount)) then
                    purchase(report, { gold = gold }, "图鉴价格")
                    report.hasPrice = true
                elseif level and kinds.quest then
                    quantity(report, "level", "角色等级", "图鉴任务等级", readAPI(UnitLevel, "number", "player"), level)
                elseif not sameGold then
                    local row = add(report, key, label .. "：" .. value, "图鉴原文", "unknown")
                    if key == "price" and (report.prices or (route and (route.amount or route.gold))) then row.reference = true end
                end
            elseif actions[key] then
                targets[key] = targets[key] and (targets[key] .. "、" .. value) or value
            elseif not (key == "zone" or key == "legacy" or key == "category") then
                add(report, "unknown", field.text, "图鉴原文", "unknown")
            end
        elseif not key and field.text then
            add(report, "unknown", field.text, "图鉴原文", "unknown")
        end
    end
    if report.prices and not report.hasPrice then
        for _, price in ipairs(report.prices) do
            purchase(report, price, "正式服图鉴 #" .. mount.weights.mountID)
        end
        report.hasPrice = true
    elseif not route and kinds.vendor and not kinds.trading and not report.multiple
        and not report.uncertain and not report.fields.price then
        local price = guide.SupplementalPrice(mount.spellID)
        if price then
            purchase(report, price, "MCL 参考价格")
            report.hasPrice = true
        end
    end
    local quests = {}
    for id in pairs(journal.quests) do quests[#quests + 1] = id end
    table.sort(quests)
    for _, id in ipairs(quests) do
        local name = journal.quests[id]
        local done = readAPI(C_QuestLog and C_QuestLog.IsQuestFlaggedCompleted, "boolean", id)
        local row = add(report, "quest", (journal.questReference and "关联任务：" or "完成任务：") .. name .. "  #" .. id,
            journal.questOrigin .. " · 本角色", status(done))
        row.questID, row.questName, row.reference = id, name, journal.questReference
        if journal.questReference then
            row.origin = row.origin .. (done == nil and "进度未知" or (done and "已完成" or "未完成"))
        end
    end
    for _, option in ipairs(guide.Sources) do
        local key = option[1]
        local action = kinds[key] and actions[key]
        local target, source = targets[key], "坐骑图鉴"
        if (key == "achievement" and report.hasReward) or (key == "quest" and next(journal.quests))
            or (key == "reputation" and (report.hasStanding or (route and (route.renownLevel or route.standing))))
            or (key == "vendor" and kinds.trading and not route) then
            action = nil
        end
        if action then
            if key == "vendor" then
                local manual = note and note.vendor
                local walk = guide.TimewalkingVendors(mount, note)
                report.timewalking = walk
                if manual == false then
                    target, source = "商人未知", "个人标注"
                elseif type(manual) == "table" and type(manual.name) == "string" then
                    target, source = manual.name, "个人标注"
                elseif walk and walk.primary then
                    target = walk.primary.name
                    source = walk.labels[1] .. (walk.current and " · " or "漫游周开放 · ") .. walk.primary.location
                elseif walk then
                    target = "时空漫游商人"
                    source = "请按游戏日历和阵营选择下方商人，点击坐标标记"
                elseif route and route.vendor then
                    target, source = route.vendor.name, "内置路线"
                    if route.tokenAchievementID then source = "银月城或时间流" end
                    if route.vendor.npcID then source = source .. " · 商人 #" .. route.vendor.npcID end
                elseif not target and route then
                    source = "MountTracker · 商人待核实"
                end
            elseif key == "treasure" and not target then
                local acquisition = guide.AcquisitionLocations[mount.spellID]
                for _, point in ipairs(acquisition and acquisition.points or {}) do
                    if not point.entrance then target, source = point.name, "内置地点" end
                end
            elseif key == "reputation" and not target and mount.metadata and mount.metadata.reputation then
                source = "MountTracker · 等级待核实"
            end
            if not target and (key == "drop" or key == "treasure" or key == "quest") then
                target = journal.zones[1] or "目标待核实"
                if not journal.zones[1] and mount.metadata and mount.metadata.dropChance and key == "drop" then
                    source = "MountTracker"
                end
            end
            if key == "vendor" and report.uncertain then action = "核对商人" end
            local row = add(report, key, action .. (target and "：" .. target or ""), source)
            if key == "reputation" and kinds.vendor and journal.sourceKinds.reputation then
                row.state = "unknown"
                report.uncertain = report.uncertain or "图鉴列出了声望或等级要求，当前进度待核实。"
            end
            if key == "quest" then row.questName = journal.questName or nil end
            if key == "vendor" and report.uncertain then row.reference = true end
            if key == "vendor" then
                row.unpriced = not (report.hasPrice or (route and (route.amount or route.gold)))
                row.point = report.timewalking and report.timewalking.primary
            end
            if key == "drop" and mount.weights.dropChance then
                row.chance = mount.weights.dropChance
                row.origin = source .. " · 掉率来自 MountTracker"
            end
        end
    end
end

function guide.Requirements(mount, journal, kinds, covenantID, note)
    local report = { rows = {}, fields = {}, achievements = {} }
    local route = mount.route
    local manual = note and type(note.achievements) == "table" and note.achievements
    if kinds.legacy or mount.temporary then
        local event = guide.LegacyMounts[mount.spellID]
        report.unavailable = mount.temporary or (event and "安其拉开门事件已结束" or "图鉴标记为绝版")
        add(report, "legacy", report.unavailable, event and "MountTracker" or (mount.temporary and "内置资料" or "坐骑图鉴"), "unavailable")
    elseif kinds.treasure and mount.collected == false and mount.itemID
        and (readAPI(C_Item and C_Item.GetItemCount, "number", mount.itemID) or 0) > 0 then
        add(report, "learn", "使用背包中的坐骑物品", "背包物品 #" .. mount.itemID)
    elseif guide.EndedPvP[mount.spellID] and not journal.sourceKinds.vendor then
        report.uncertain = "原赛季奖励已结束，后续兑换途径未知。"
        add(report, "pvp", guide.EndedPvP[mount.spellID] .. "已结束", "评级 PvP 赛季奖励", "unknown")
    else
        if journal.sourceKinds.unknown then report.uncertain = "图鉴未确认当前可用的获取途径。" end
        report.multiple = not route and multipleSources(kinds, journal)
        if kinds.vendor and not kinds.trading and not report.multiple and not report.uncertain
            and not guide.Routes[mount.spellID] and not (route and route.tokenAchievementID) then
            report.prices = mount.weights.prices
        end
        local gate = mount.weights.gate
        local side
        if mount.faction or (route and route.factionBySide) or (gate and gate.factionBySide) then
            side = readAPI(UnitFactionGroup, "string", "player")
        end
        if mount.faction == 0 or mount.faction == 1 then
            local required = mount.faction == 0 and "Horde" or "Alliance"
            local row = add(report, "faction", mount.faction == 0 and "使用部落角色" or "使用联盟角色", "图鉴阵营限制", "unknown")
            if side then row.state = status(side == required) end
        end
        if route then
            local origin = route == guide.ReferenceRoutes[mount.spellID] and "MountTracker" or "内置路线"
            if route.covenantID then
                local row = add(report, "covenant", "加入格里恩 · 晋升之路", origin, "unknown")
                if covenantID then row.state = status(covenantID == route.covenantID) end
            end
            if route.achievementID then
                report.hasReward = route.achievementReward
                achievement(report, route.achievementID, origin .. (route.achievementReward and " · 奖励" or " · 购买条件"),
                    not route.achievementReward, false, manual)
            end
            if route.tokenAchievementID then
                origin = "至暗之夜第 2 赛季"
                achievement(report, route.tokenAchievementID, "迷时鞍座来源 · 赛季评分 3600", false, true, manual)
            end
            purchase(report, route, origin, side, report.prices ~= nil)
        end
        if gate and (gate.factionID or gate.factionBySide) and not (route and (route.renownLevel or route.standing)) then
            purchase(report, gate, "正式服图鉴 #" .. mount.weights.mountID, side)
            report.hasStanding = true
        end
        if journal.rewardAchievementID and not route then
            report.hasReward = true
            achievement(report, journal.rewardAchievementID, "游戏成就奖励匹配", false, false, manual)
        elseif not route and kinds.achievement and gate and gate.achievementReward then
            report.hasReward = true
            achievement(report, gate.achievementID, "正式服图鉴与成就奖励匹配", false, false, manual)
        elseif not route and kinds.achievement and mount.sourceType == 6 then
            local id = next(journal.achievementIDs)
            if id and not next(journal.achievementIDs, id) then
                report.hasReward = true
                achievement(report, id, "图鉴成就奖励", false, false, manual)
            end
        end
        weeklyReward(report, mount)
        if kinds.treasure and mount.weights.materials then treasureMaterials(report, mount.weights) end
        journalSteps(report, mount, journal, kinds, route, note)
        if route and route.covenantID and route.vendor and not kinds.vendor then
            add(report, "vendor", "向商人购买：" .. route.vendor.name, "内置路线 · 格里恩")
            report.multiple = not kinds.unknown
        end
        if #report.rows == 0 or (not route and (kinds.unknown or kinds.other) and not next(journal.quests)
            and not next(journal.sourceKinds) and not report.hasReward) then
            local zone = journal.zones[1] or (mount.metadata and mount.metadata.zone)
            add(report, "unknown", "获取条件尚未核实，请查看图鉴或 Wowhead", (zone and "地点线索 · " .. zone)
                or ("坐骑图鉴 #" .. mount.id), "unknown")
        end
    end

    local ids = {}
    for id in pairs(journal.achievementIDs) do ids[#ids + 1] = id end
    for id, linked in pairs(manual or {}) do
        if type(id) == "number" and linked == true and not journal.achievementIDs[id] then ids[#ids + 1] = id end
    end
    table.sort(ids)
    for _, id in ipairs(ids) do
        achievement(report, id, journal.achievementIDs[id] and "图鉴关联" or "手动关联", false, true, manual)
    end
    return guide.RateRequirements(report, mount)
end

-- Fetch one level only, when a player expands that achievement.
function guide.AchievementCriteria(id)
    local count = readAPI(GetAchievementNumCriteria, "number", id)
    local rows = {}
    for index = 1, count or 0 do
        local ok, title, kind, done, current, required, _, _, asset, _, criteriaID =
            pcall(GetAchievementCriteriaInfo, id, index)
        if ok then
            title, kind = guide.Read(title, "string"), guide.Read(kind, "number")
            done, asset = guide.Read(done, "boolean"), guide.Read(asset, "number")
            current, required = guide.Read(current, "number"), guide.Read(required, "number")
            criteriaID = guide.Read(criteriaID, "number")
            local child = kind == 8 and asset and asset > 0 and asset or nil
            if not title or title == "" then
                local info = child and guide.Achievement(child)
                title = info and info.name or "子条件 " .. index
            end
            if child then title = title .. "  #" .. child end
            if kind == 27 and asset and asset > 0 then title = title .. " · 任务 #" .. asset end
            if current and required and required > 1 then title = title .. (" · %d / %d"):format(current, required) end
            rows[index] = { title = title, state = status(done), achievementID = child, current = current, required = required,
                origin = "成就 #" .. id .. (criteriaID and " · 条件 #" .. criteriaID or "") }
            if kind == 27 and asset and asset > 0 then rows[index].questID = asset end
        else
            rows[index] = { title = "子条件暂不可读", state = "unknown", origin = "成就 #" .. id }
        end
        guide.RateCriterion(rows[index])
    end
    return rows
end
