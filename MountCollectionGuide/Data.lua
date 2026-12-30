local _, guide = ...

guide.Title = "艾泽拉斯坐骑指南 By LYC"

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

local spectralDragonhawk = "死亡后跑尸时临时使用，无法加入坐骑收藏。"
guide.TemporaryMounts = {
    [1238827] = spectralDragonhawk,
    [1289395] = spectralDragonhawk,
}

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

-- Entries are indexed by mount spell ID. The achievement and currency belong to the stated route.
guide.Routes = {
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
