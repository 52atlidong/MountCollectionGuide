local _, guide = ...

guide.Title = "艾泽拉斯坐骑指南 By LYC"

-- Retail only. The journal still lists historical vendors and quest text.
-- Recheck on each Brawler's Guild return. Evidence in docs/guide.md.
guide.RetiredSources = {
    [142641] = {
        reason = "搏击俱乐部第 1、2 赛季奖励已移除",
        history = "第 1 赛季达到 10 级或第 2 赛季达到 8 级后购买。7.0.3 移除，图鉴的 1,500 金为旧售价。",
    },
    [230844] = {
        reason = "搏击俱乐部第 3 赛季已结束",
        history = "当季达到 8 级后购买。新赛季等级无法解锁，旧资格能否补购待核实。",
        priorRanks = { 11565, 11566 },
        recheck = "第 3 赛季 8 级",
    },
    [289639] = {
        reason = "搏击俱乐部第 4 赛季任务线已移除",
        history = "原为谋杀谜案任务线的最终奖励，9.0.1 移除。",
    },
}

-- Retail 12.1.7.71586. Link only reviewed spells, never all rewards with a
-- similar name, seller or season. A later season can reintroduce a route.
local function retired(spells, reason, history)
    local record = { reason = reason, history = history }
    for _, spell in ipairs(spells) do guide.RetiredSources[spell] = record end
end
local function gladiators(expansion, spells)
    for season, spell in ipairs(spells) do
        retired({ spell }, ("%s第 %d 赛季角斗士奖励已结束"):format(expansion, season),
            "仅限当季角斗士奖励，不能使用邪气鞍座兑换。")
    end
end
gladiators("德拉诺之王", { 186828, 189043, 189044 })
gladiators("军团再临", { 227986, 227988, 227989, 227991, 227994, 227995, 243201 })
gladiators("争霸艾泽拉斯", { 262022, 262023, 262024, 262027 })
gladiators("暗影国度", { 332400, 353036, 365559, 370346 })
gladiators("巨龙时代", { 377071, 408977, 425416, 424539 })
gladiators("地心之战", { 449466, 466144, 472157 })
gladiators("至暗之夜", { 1262840 })

retired({ 148396 }, "库卡隆战狼的限时成就已结束", "原需在指定期限内击败加尔鲁什·地狱咆哮。")
retired({ 189999 }, "林地守卫者的限时任务已移除", "原需击败英雄或史诗阿克蒙德，完成「黑暗之水」。")
retired({ 253639 }, "紫罗兰魔翼鸦的限时任务已移除", "原需击败英雄或史诗寂灭者阿古斯，完成「泰坦之血」。")
retired({ 302143 }, "纯净的虚空之翼的限时任务已移除", "原需击败英雄或史诗恩佐斯，完成「失落的巨龙军团」。")
retired({ 359545 }, "蟹化的扎雷骁骑的限时任务已移除", "原需击败英雄或史诗典狱长，完成「主要动机」。")
retired({ 1242272 }, "皇家虚空之翼的限时奖励已结束", "原需在至暗之夜上线前击败英雄或史诗迪门修斯。")
retired({ 439138 }, "巨龙时代觉醒团队副本奖励已结束", "原为觉醒团队副本限时成就奖励。")
retired({ 171848 }, "德拉诺挑战模式已移除", "原需完成所有德拉诺地下城挑战模式白银或以上评级。")
retired({ 171845 }, "艾泽拉斯摩托争霸奖励已结束", "原为部落获胜后的限时登录奖励。")
retired({ 272472, 274610 }, "荆棘战争限时任务已移除", "原为争霸艾泽拉斯前夕阵营任务奖励。")
retired({ 1268949 }, "至暗之夜第 1 赛季地下堡挑战已结束", "原需在当季独自击败难度 ?? 的努雷乌斯。")
retired({ 1301775 }, "至暗之夜第 1 赛季排名奖励已结束", "原需当季大秘境评分进入所在地区前 1%。")
for _, spell in ipairs({ 129552, 132117, 132118, 132119 }) do
    guide.RetiredSources[spell] = {
        reason = "熊猫人之谜挑战模式已移除",
        history = "原需白银挑战成就，凭先祖凤凰蛋兑换。幻境新生的至尊凤凰是另一只坐骑。",
        priorRanks = { 6375 }, recheck = "熊猫人之谜白银挑战", token = 90045,
    }
end

-- The original event or promotion ended. No claim of permanent removal.
guide.LimitedSources = {}
local function limited(spells, hint)
    for _, spell in ipairs(spells) do guide.LimitedSources[spell] = hint end
end
limited({
    123182, 127178, 127209, 127213, 435044, 435082, 435084, 435108, 435107, 435103, 435109,
    435115, 435118, 435123, 435128, 435127, 435126, 435124, 435125, 435131, 435133, 435145,
    435146, 435147, 435149, 435150, 435153, 435160, 435161, 441794, 446017, 446022,
}, "熊猫人之谜幻境新生已结束，返场途径待核实。")
limited({
    1229276, 1229283, 1229288, 1235513, 1238729, 1250482, 1250879, 1250880, 1250881,
    1250882, 1250884, 1250886, 1251255, 1251265, 1251279, 1251281, 1251283, 1251284,
    1251295, 1251297, 1251298, 1251300, 1251305, 1251307, 1251309, 1251311, 1251396,
    1251397, 1251398, 1251399, 1251400, 1253129, 1253130, 1255264, 1255431, 1255456,
    1255463, 1255467, 1255471, 1255475, 1255477, 1255478, 1255480, 1255482,
}, "军团再临幻境新生已结束，返场途径待核实。")
limited({ 441324, 441325 }, "地心之战前夕活动已结束，原商人位置仅供核对。")
limited({ 1282471 }, "装饰决斗限时供应，需核对活动是否开放和商人库存。")
limited({ 278966, 431992 }, "炉石传说周年活动已结束，返场途径待核实。")
limited({ 254812, 300154, 437162, 457656, 471696 }, "霸业风暴为限时活动，需核对返场时间及当期商店。")
limited({ 463133 }, "魔兽世界二十周年成就活动已结束，返场途径待核实。")
limited({ 121820, 149801 }, "旧版战友招募奖励，当前招募能否获得请核对奖励清单。")
limited({ 134573, 341821, 446352, 454682, 463025, 465235, 466811, 466812, 466838, 466845,
    1234971, 1245604 }, "原商城或订阅活动为限时供应，请核对所在地区的当前商品。")
limited({ 232405, 348162, 386452, 1227076, 1236262, 1241429, 1270520 },
    "原限时活动已结束，尚未确认新的领取方式。")
limited({ 459784, 464443, 1216542 }, "地区限定活动，请核对本地区公告及账号领取资格。")

-- These routes supersede even an explicit Legacy flag in the journal.
guide.ReplacementSources = {
    [24242] = "blackmarket", [24252] = "blackmarket", [60021] = "blackmarket",
    [170347] = "blackmarket", [264058] = "blackmarket", [294197] = "blackmarket", [428060] = "blackmarket",
    [171847] = "trading", [75973] = "trading", [107203] = "trading", [1250288] = "trading",
    [73629] = "class",
}
-- Old database rows without a confirmed public release are distinct from
-- retired rewards. Do not infer availability from a similarly named mount.
for _, spell in ipairs({ 581, 8980, 10790, 18363, 49378, 59572, 60136, 60140, 64656 }) do
    guide.ReplacementSources[spell] = "unreleased"
end
guide.ReplacementHints = {
    blackmarket = "留意黑市拍卖行的轮换拍品，成交价不固定。",
    trading = "查看本月商栈清单，未上架时等待轮换。",
    class = "使用德莱尼圣骑士，查看职业技能书和圣骑士训练师。",
    unreleased = "图鉴保留了旧记录，尚未确认这个编号曾向玩家开放。",
}

guide.SaddleVendors = {
    Alliance = { name = "通灵领主赛普", npcID = 73190, location = "暴风城 · 旧城区", mapID = 84, x = 77, y = 65.9 },
    Horde = { name = "亡灵卫兵奈萨里安", npcID = 73151, location = "奥格瑞玛 · 力量谷", mapID = 85, x = 41.7, y = 73.2 },
}

-- Published regional end dates, anchored at UTC midnight. The actual boundary
-- comes from the client's weekly reset, not the local computer's time zone.
local asia = { dates = "2026/12/03 至 2027/01/28", endDay = 1801094400 }
guide.WeeklyEvents = {
    [64207] = {
        spellID = 1323203, weeks = 8, required = 4,
        rotation = { "BfA", "Shadowlands", "Dragonflight", "Classic", "TBC", "WotLK", "Cataclysm", "MoP" },
        method = "每周完成 4 个时空漫游地下城，获得时间流精通。每周最多计一次。",
        regions = {
            [1] = { dates = "2026/12/01 至 2027/01/26", endDay = 1800921600 },
            [3] = { dates = "2026/12/02 至 2027/01/27", endDay = 1801008000 },
            [2] = asia, [4] = asia, [5] = asia,
        },
    },
}

-- Retail Mount.SourceText by spell. A badge price alone does not identify a vendor.
guide.TimewalkingSpells = {
    [408654] = "any", [471538] = "any", [1226144] = "any", [1264184] = "any",
    [1261668] = "any", [1261671] = "any", [1261677] = "any", [1261681] = "any",
    [452643] = "Classic", [194464] = "TBC", [452645] = "TBC",
    [142910] = "WotLK", [468353] = "WotLK", [1214946] = "Cataclysm",
    [127165] = "MoP", [1214974] = "MoP",
    [294568] = "WoD", [294569] = "WoD", [1214920] = "WoD",
    [359013] = "Legion", [1214940] = "Legion",
    [1237631] = "BfA", [1237703] = "BfA",
    [332482] = "Shadowlands", [1263369] = "Shadowlands",
    [1263387] = "Shadowlands", [1264988] = "Shadowlands",
    [350220] = "Dragonflight", [404018] = "Dragonflight",
}

guide.TimewalkingLocations = {
    Classic = {
        { name = "波巴多姆", side = "Alliance", location = "暴风城", mapID = 84, x = 56, y = 19 },
        { name = "波巴多姆", side = "Horde", location = "奥格瑞玛", mapID = 85, x = 52.8, y = 83 },
    },
    TBC = { { name = "凯普丽", location = "沙塔斯城", mapID = 111, x = 54.6, y = 39.6 } },
    WotLK = { { name = "奥金", location = "达拉然（诺森德）", mapID = 125, x = 51, y = 47.6 } },
    Cataclysm = {
        { name = "琪雅科", side = "Alliance", location = "暴风城", mapID = 84, x = 76.6, y = 16.6 },
        { name = "琪雅科", side = "Horde", location = "奥格瑞玛", mapID = 85, x = 52, y = 41.6 },
    },
    MoP = { { name = "织雾者夏儿", location = "永恒岛", mapID = 554, x = 43, y = 55.4 } },
    WoD = {
        { name = "滕普拉", side = "Alliance", location = "暴风之盾", mapID = 622, x = 37.2, y = 72.6 },
        { name = "克洛努斯", side = "Horde", location = "战争之矛", mapID = 624, x = 42.8, y = 54.6 },
    },
    Legion = { { name = "阿莉多米", location = "达拉然（破碎群岛）", mapID = 627, x = 68.8, y = 49.6 } },
    BfA = {
        { name = "彻布鲁", side = "Alliance", location = "伯拉勒斯港", mapID = 1161, x = 70.9, y = 17.2 },
        { name = "彻布鲁", side = "Horde", location = "达萨罗", mapID = 1165, x = 46, y = 94.9 },
    },
    Shadowlands = { { name = "收藏家塔·斯泰德", location = "奥利波斯", mapID = 1670, x = 56.24, y = 64.13 } },
    Dragonflight = { { name = "希丹", location = "瓦德拉肯", mapID = 2112, x = 81.4, y = 47.3 } },
}

guide.VendorNames = {
    ["Ando the Gat"] = "老枪安多",
    ["Binkiros"] = "宾基罗斯",
    ["Construct V'anore"] = "构造体瓦诺雷",
}

-- 12.1.x additions missing from the MountTracker snapshot. Spell ID -> teaching item.
-- Numeric references checked against MCL's patch lists and guide data (see README).
guide.MidnightItems = {
    [1266211] = 275302,
    [1292668] = 273838,
    [1296670] = 275433,
    [1296672] = 275432,
    [1297216] = 275653,
    [1297217] = 275654,
    [1297220] = 275652,
    [1297224] = 275656,
    [1297404] = 275657,
    [1297405] = 275658,
    [1297407] = 275659,
    [1297408] = 275660,
    [1298808] = 276162,
    [1299961] = 276549,
    [1299963] = 276551,
    [1299965] = 276553,
    [1300776] = 276804,
    [1300777] = 276801,
    [1300778] = 276802,
    [1300779] = 276803,
    [1301070] = 276881,
    [1301074] = 276882,
    [1301775] = 277192,
    [1323203] = 287513,
}

-- Resolve these 12.1.5 / 12.1.7 items through the client. Preserve prior expansion data.
guide.MidnightExtraItems = {
    275756, 276926, 282414, 283363,
    223284, 235554, 235659, 238900, 243597, 268362, 275255, 282271, 282272, 282278,
}

guide.TemporaryMounts = {}
for _, spell in ipairs({ 55164, 194046, 239363, 302794, 302795, 302796, 302797, 372995, 1238827, 1289395, 1295958 }) do
    guide.TemporaryMounts[spell] = "死亡后跑尸时临时使用，无法加入坐骑收藏。"
end

guide.AcquisitionLocations = {
    [1253938] = {
        itemID = 252017,
        points = { { name = "奇异的大锅", mapID = 2413, x = 40.64, y = 28.02 } },
    },
    [1260354] = {
        itemID = 256423,
        points = {
            { name = "菌丝锣旁的宝藏", mapID = 2413, x = 46.65, y = 67.78 },
            { name = "真菌棒槌", mapID = 2413, x = 41.30, y = 67.90 },
        },
    },
    [1261360] = {
        itemID = 257223,
        points = { { name = "光荣战士的秘窖", mapID = 2437, x = 46.83, y = 81.86 } },
    },
    [1261576] = {
        itemID = 257444,
        points = {
            { name = "颅骨所在洞穴入口", entrance = true, mapID = 2437, x = 44.23, y = 43.50 },
            { name = "被遗弃的仪式颅骨", mapID = 2437, x = 44.72, y = 44.10 },
        },
    },
    [1261583] = {
        itemID = 257446,
        points = { { name = "宝藏洞穴入口", entrance = true, mapID = 2405, x = 48.91, y = 78.34 } },
    },
}

local binkiros = {
    name = "宾基罗斯",
    npcID = 171973,
    location = "晋升堡垒 · 极乐堡上层",
    mapID = 1707,
    parentMapID = 1533,
    x = 31.5,
    y = 47.5,
}

local ando = {
    name = "老枪安多",
    npcID = 235621,
    location = "解放安德麦（团队副本）· 旅店二楼",
    mapID = 2406,
    x = 43.3,
    y = 51.9,
}

-- Retail 12.1.7 RenownRewards -> Covenant.FactionID. The journal often
-- publishes only the price. Older rewards may name several mounts in prose
-- without a MountID. Keep these links explicit, independent of vendor IDs.
guide.RenownGates = {}
local function renown(spell, reward, expansion, faction, name, level, hint)
    guide.RenownGates[spell] = {
        rewardID = reward, expansion = expansion, factionID = faction,
        factionName = name, renownLevel = level, hint = hint,
    }
end
renown(374247, 796, "Dragonflight", 2503, "马鲁克半人马", 9, "还需完成以「苦闷的新兵」开头的任务线")
renown(408653, 970, "Dragonflight", 2564, "峈姆鼹鼠人", 3, "解锁峈姆以物易物，向庞佐兑换")
renown(408655, 989, "Dragonflight", 2564, "峈姆鼹鼠人", 18)
renown(423873, 1041, "Dragonflight", 2574, "梦境守望者", 17)
renown(423891, 1041, "Dragonflight", 2574, "梦境守望者", 17)
for _, spell in ipairs({ 423871, 423877, 424479, 424482, 426955, 427043 }) do
    renown(spell, 1072, "Dragonflight", 2574, "梦境守望者", 18)
    guide.RenownGates[spell].alternate = "也可开启梦境之种宝箱，名望和费用仅限购买路线"
end
renown(449418, 1226, "TWW", 2590, "多恩诺嘉尔议会", 18)
renown(447057, 1355, "TWW", 2590, "多恩诺嘉尔议会", 23)
renown(449269, 1110, "TWW", 2594, "邃渊协盟", 19)
renown(448978, 1145, "TWW", 2570, "陨圣峪阿拉希人", 21)
renown(448939, 1380, "TWW", 2570, "陨圣峪阿拉希人", 23)
renown(447957, 1181, "TWW", 2600, "斩离之丝", 22)
renown(447185, 1387, "TWW", 2600, "斩离之丝", 23)
-- Each set has 40 moths. Use collection unlocks, not minimap visibility.
renown(1270675, 1696, "Midnight", 2704, "哈籁提", 4, "解锁第二组飞蛾，收集共 50 只后找养蛾人威塔姆")
renown(447173, 1703, "Midnight", 2704, "哈籁提", 9, "解锁最后一组飞蛾，收集共 120 只后找养蛾人威塔姆")
renown(1261322, 1674, "Midnight", 2710, "银月宫廷", 17)
renown(1261336, 1727, "Midnight", 2764, "狩猎：第1赛季", 5)
renown(1292668, 1949, "Midnight", 2772, "祖尔加拉的部队", 10, "前往阿塔乌特克地窟找杜加尔开启任务线")
renown(1300778, 1878, "Midnight", 2772, "祖尔加拉的部队", 17)
renown(1299963, 1880, "Midnight", 2772, "祖尔加拉的部队", 19)

-- Shadowlands uses the active covenant's renown, not major faction progress.
local function covenantRewards(id, faction, name, rewards)
    for level, pair in pairs(rewards) do
        local spell, reward = pair[1], pair[2]
        renown(spell, reward, "Shadowlands", faction, name, level)
        local gate = guide.RenownGates[spell]
        gate.renownCovenant = id
        gate.direct = level == 39 or level == 45
    end
end
covenantRewards(1, 2407, "格里恩", {
    [23] = {334398, 228}, [39] = {334403, 109}, [45] = {353875, 503}, [70] = {353880, 553},
})
covenantRewards(2, 2413, "温西尔", {
    [23] = {332927, 230}, [39] = {333021, 158}, [45] = {353872, 450}, [70] = {353866, 556},
})
covenantRewards(3, 2465, "法夜", {
    [23] = {332243, 216}, [39] = {332246, 62}, [45] = {353856, 349}, [70] = {353857, 555},
})
covenantRewards(4, 2410, "通灵领主", {
    [23] = {332456, 229}, [39] = {332464, 210}, [45] = {353883, 401}, [70] = {353884, 554},
})

-- Unlocks tied to a particular season need independent confirmation for resale.
guide.SeasonalRenown = {
    [1268924] = { rewardID = 1624, name = "地下堡第 1 赛季", level = 5 },
    [1298808] = { rewardID = 1850, name = "地下堡第 2 赛季", level = 5 },
}

-- Entries are indexed by mount spell ID. The achievement and currency belong to the stated route.
guide.Routes = {
    [334398] = { currencyID = 1813, amount = 5000 },
    [332927] = { currencyID = 1813, amount = 5000 },
    [332243] = { currencyID = 1813, amount = 5000 },
    [332456] = { currencyID = 1813, amount = 5000 },
    [318051] = {
        mountName = "丝柔烁光蛾", itemID = 180748, expansion = "Shadowlands",
        achievementID = 14353, achievementName = "炽蓝仙野的舞台", accountWide = true,
        achievementHint = "参与泊星剧场的 7 场不同演出。法夜玩家开启演出后，其他盟约也可参与。",
        currencyID = 1813, amount = 5000,
        vendor = { name = "文书大师萨洛恩", npcID = 163714, location = "炽蓝仙野 · 泊星剧场",
            mapID = 1565, x = 43.1, y = 47.1, hint = "在泊星剧场附近输入 /targetexact 文书大师萨洛恩" },
    },
    [1297408] = {
        mountName = "猎捕手的狂怒", itemID = guide.MidnightItems[1297408],
        vendor = { name = "构造体瓦诺雷", npcID = 252956, location = "银月城", mapID = 2393, x = 55.7, y = 65.9 },
        factionID = 2808, factionName = "猎捕手的旅程", renownLabel = "等级", renownLevel = 10,
        currencyID = 3392, currencyName = "痛苦残渣", amount = 2250,
    },
    [312777] = {
        covenantID = 1, achievementID = 14858, vendor = binkiros,
        currencyID = 1813, amount = 2500, itemID = 181316,
    },
    [336039] = {
        covenantID = 1, achievementID = 14853, vendor = binkiros,
        currencyID = 1813, amount = 2500, itemID = 181300,
    },
    [334365] = {
        covenantID = 1, achievementID = 14860, vendor = binkiros,
        currencyID = 1813, amount = 2500, itemID = 180726,
    },
    [466012] = {
        vendor = ando, factionID = 2685, renownLevel = 8, gold = 500, itemID = 229945,
    },
    [1261298] = {
        achievementID = 61584,
        achievementReward = true,
        itemID = 257145,
    },
    [1253924] = {
        achievementID = 62386,
        achievementReward = true,
        itemID = 252011,
    },
}

-- Argent Tournament city mounts. The personal Champion achievement tracks
-- the right to represent that city separately from its reputation.
local function tournament(city, factionID, championID, sealsOnly, goldAndSeals)
    for _, spell in ipairs({ sealsOnly, goldAndSeals }) do
        guide.Routes[spell] = {
            expansion = "WotLK", factionID = factionID, factionName = city, standing = 8,
            achievementID = championID, achievementHint = "在银色锦标赛中取得代表该主城出战的资格。",
            currencyID = 241, currencyName = "冠军的徽记", amount = spell == sealsOnly and 100 or 5,
            gold = spell == goldAndSeals and 500 or nil,
        }
    end
end
tournament("暴风城", 72, 2781, 63232, 65640)
tournament("达纳苏斯", 69, 2777, 63637, 65638)
tournament("铁炉堡", 47, 2780, 63636, 65643)
tournament("诺莫瑞根", 54, 2779, 63638, 65642)
tournament("埃索达", 930, 2778, 63639, 65637)
tournament("奥格瑞玛", 76, 2783, 63640, 65646)
tournament("暗矛巨魔", 530, 2784, 63635, 65644)
tournament("银月城", 911, 2785, 63642, 65639)
tournament("雷霆崖", 81, 2786, 63641, 65641)
tournament("幽暗城", 68, 2787, 63643, 65645)

for _, spell in ipairs({ 332245, 340503, 332248, 342667 }) do
    local court = spell == 332245 or spell == 340503
    guide.Routes[spell] = {
        expansion = "Shadowlands", standing = 7,
        factionID = court and 2464 or 2463, factionName = court and "魅夜王庭" or "玛拉斯缪斯",
        currencyID = 1813, amount = 5000,
        extraPrice = court and { currencyID = 1885, currencyName = "感激之礼", amount = 5 } or nil,
    }
end

-- These learn items also have quest sources. Do not make a purchase mandatory.
local serpent = { factionID = 1271, factionName = "云端翔龙骑士团", standing = 8 }
guide.LearnReputation = {
    [113199] = serpent, [123992] = serpent, [123993] = serpent,
    [230987] = { factionID = 1859, factionName = "堕夜精灵", standing = 8 },
}

-- The journal's vendor category also contains training and assembly rewards.
guide.NonVendorSources = {
    [17229] = { kind = "quest", hint = "完成冬泉谷任务「飞速成长」" },
    [48778] = { kind = "quest", hint = "完成死亡骑士职业任务，学习召唤死亡战马" },
    [171617] = { kind = "quest", hint = "完成德拉诺要塞兽栏的冰蹄牛训练任务" },
    [428068] = { kind = "discovery", hint = "在重访的恐怖幻象中取得车架并收集零件组装" },
}

guide.Stitchmasters = { [312777] = true, [336039] = true, [334365] = true, [336064] = true }
guide.StitchmastersRoute = {
    covenantID = 4, factionID = 2462, factionName = "缝合大师", standing = 8,
    currencyID = 1813, amount = 5000,
    vendor = { name = "阿提库斯", npcID = 159238, location = "兵主之座", mapID = 1698, x = 48.8, y = 15,
        hint = "需在通灵领主盟约解锁憎恶工厂。" },
}

-- Talebound has a separate reward shop, accessible without visiting an NPC on a Retail map.
for amount, spells in pairs({
    [2000] = { 1226531, 1282274, 1313280, 1313284, 1313363 },
    [3000] = { 448849, 1217340, 1218014, 1235820 },
    [4000] = { 1296315 },
}) do
    for _, spell in ipairs(spells) do
        guide.Routes[spell] = {
            currencyID = 3361, currencyName = "缚银", amount = amount,
            vendor = { name = "笔尖", location = "奇闻之境 · 棘坟镇", hint = "可直接打开游戏菜单中的奇闻之境商店。" },
        }
    end
end
