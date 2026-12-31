local _, guide = ...

-- Relative effort on a 0-100 scale. Only probabilities labelled as such are observations.
-- Keep these profiles independent of the player's changing inventory and progress.
guide.SourceWeights = {
    rank = { 22, 70 },
    vendor = { 12, "前往商人处购买" }, treasure = { 35, "按宝藏来源估算，前置条件待核实" },
    quest = { 30, "完成任务" }, discovery = { 35, "探索解锁" },
    reputation = { 50, "积累声望" }, achievement = { 48, "完成成就" },
    profession = { 52, "专业与材料" }, drop = { 62, "随机掉落，概率未知" },
    event = { 68, "受活动时间限制" }, trading = { 74, "等待商栈轮换" },
    blackmarket = { 88, "黑市轮换与竞价" }, pvp = { 85, "竞技挑战" },
    promotion = { 82, "受活动资格限制" }, card = { 86, "兑换码来源有限" },
    shop = { 32, "需确认商城在售状态" }, faction = { 80, "需使用对应阵营角色" },
    covenant = { 70, "需切换盟约" }, level = { 32, "提升角色等级" },
    learn = { 3, "使用背包中的坐骑物品" },
}

-- Spell IDs, not journal IDs. Only apply a weight to its matching acquisition step.
-- Material locations and drop samples are documented in README.md.
guide.DifficultyWeights = {
    [318051] = { achievement = { 68, "等待剧目轮换并完成演出" } },
    -- Remaining challenge at the final rank, then effort from rank one.
    [1264643] = { rank = { 55, 88 } },
    [1264621] = { rank = { 38, 72 } },
    [1261576] = {
        treasure = { 16, "进入洞穴开启仪式颅骨" },
        materials = {
            { itemID = 259361, name = "邪恶精华", amount = 1000, warbound = true,
                chance = 23091 / 53097, sample = "邪恶的白骨卫士",
                point = { name = "邪恶精华刷取区", mapID = 2437, x = 45.84, y = 40.15 } },
        },
    },
    [1261360] = {
        treasure = { 16, "集齐四件信物后开启秘窖" },
        materials = {
            { itemID = 259219, name = "熊牙", amount = 1, weight = 24,
                point = { name = "熊牙", mapID = 2437, x = 32.69, y = 83.49 } },
            { itemID = 259223, name = "山猫爪", amount = 1, weight = 24,
                point = { name = "山猫爪", mapID = 2437, x = 34.54, y = 33.48 } },
            { itemID = 259220, name = "龙鹰羽毛", amount = 1, weight = 24,
                point = { name = "龙鹰羽毛", mapID = 2437, x = 54.77, y = 22.40 } },
            { itemID = 259221, name = "鹰爪", amount = 1, weight = 24,
                point = { name = "鹰爪", mapID = 2437, x = 51.57, y = 84.91 } },
        },
        method = "与瓮互动，击败召出的守护者",
    },
    [1253938] = {
        treasure = { 14, "将碎片带到奇异的大锅" },
        materials = {
            { itemID = 260531, name = "结晶树脂碎片", amount = 150, weight = 49,
                point = { name = "河底的泰达希尔树脂", mapID = 2413, x = 39.68, y = 20.90 } },
        },
        method = "沿河潜水采集树脂",
    },
    [1260354] = { treasure = { 24, "先取真菌棒槌，再敲响菌丝锣" } },
    [1261583] = { treasure = { 26, "躲避闪电，穿过洞穴迷宫" } },
    [1297404] = { achievement = { 88, "第 2 赛季单人击败双问号难度的宿敌" } },
    [1297405] = { drop = { 94, "史诗团队副本首领乌拉特克" } },
    [1297407] = { drop = { 78, "梦魇难度狩猎，参与召唤拉尔卡拉并击败它" } },
}

-- Balancing anchors, not conversions or assumed earnings per hour.
local currencyUnits = { [1166] = 5000, [1813] = 2500, [2815] = 10000, [3316] = 8000, [3392] = 1800 }
local function costWeight(amount, unit)
    if not amount or amount <= 0 then return end
    return math.max(14, math.min(90, 52 + 16 * math.log(amount / unit) / math.log(10)))
end

function guide.PriceWeight(kind, amount, currencyID)
    if kind == "gold" then return costWeight(amount, 10000) end
    if kind == "item" then return costWeight(amount, 50) end
    local unit = currencyUnits[currencyID]
    if unit then return costWeight(amount, unit) end
    return 52
end

local groups = {
    challenge = { "achievement", 86, "赛季或高难度挑战成就" },
    raidAchievement = { "achievement", 72, "地下城或团队副本成就" },
    pvpAchievement = { "achievement", 78, "对战成就" },
    collection = { "achievement", 76, "坐骑收集成就" },
    exploration = { "achievement", 40, "探索成就" },
    mythic = { "drop", 78, "史诗难度掉落" },
    holidayDrop = { "drop", 76, "节日限定掉落" },
    holidayVendor = { "vendor", 60, "节日商人" },
    worldQuest = { "quest", 43, "等待世界任务开放" },
}

-- Keep the DB2 snapshot separate from manual adjustments and live progress.
local defaults = { __index = guide.SourceWeights }
function guide.WeightsFor(spellID, route, metadata)
    local profile = guide.DifficultyWeights[spellID] or {}
    if profile.initialized then return profile end
    if spellID then guide.DifficultyWeights[spellID] = profile end
    local entry = guide.WeightIndex[spellID]
    if entry then
        profile.mountID, profile.group, profile.prices, profile.gate = entry[1], entry[2], entry[3], entry.gate
        local group = groups[profile.group]
        if group then
            profile.source = group[1]
            if not profile[profile.source] then profile[profile.source] = { group[2], group[3] } end
        elseif guide.SourceWeights[profile.group] then
            profile.source = profile.group
        end
    end
    profile.gate = guide.RenownGates[spellID] or profile.gate
    profile.dropChance = profile.dropChance or (metadata and metadata.dropChance)
    local level = (route and route.renownLevel) or (profile.gate and profile.gate.renownLevel)
    if level then profile.renownWeight = math.min(85, 40 + 1.6 * level) end
    profile.initialized = true
    return setmetatable(profile, defaults)
end

for spellID in pairs(guide.WeightIndex) do
    guide.WeightsFor(spellID, guide.Routes[spellID] or guide.ReferenceRoutes[spellID], guide.MountMetadata[spellID])
end
