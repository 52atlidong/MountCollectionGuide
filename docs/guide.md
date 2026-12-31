# 使用详解与数据来源

[返回首页](../README.md)

## 用法

- 首次使用默认选中「未获得」「跟随当前资料片」和「来源 · 全部」。同一子账号的角色共享上次手动选择的筛选标签、资料片和来源，重载或重新登录后自动恢复。搜索词不写入存档。
- 选择「跟随当前资料片」后，插件会随服务器切换资料片。用搜索框或 `/mcg 坐骑名` 搜索时，若仅其他资料片有结果，会临时搜索全部资料片并提示。清空搜索后恢复当前资料片。手动选择「全部」或指定资料片可固定搜索范围。
- 可按物品编号搜索，例如 `/mcg 275660`。除内置物品外，也会通过游戏图鉴的 `C_MountJournal.GetMountFromItem` 查询对应坐骑。是否已获得以游戏图鉴为准。
- 左下角显示「已获得数 / 符合条件的坐骑总数」，随搜索、资料片、来源和收藏筛选更新。切换「全部」和「未获得」时统计范围保持一致，临时坐骑不计入进度。
- 在坐骑详情中点击「加入收藏」即可加星。左侧「收藏」只显示手动加星的坐骑，可用搜索、资料片和来源缩小范围。星标随插件存档保存，同一子账号下的角色共享。点击「取消收藏」保留原有的商人、地点和成就备注。
- 「商人未知」筛选图鉴归为商人购买、当前缺少可确认商人的坐骑，以及手动标记商人未知的坐骑。
- 右侧详情面板并排显示获取资料和 3D 模型。滚动资料时模型保持可见，支持按钮和滚轮缩放。快速切换时，待选择稳定后加载最后一只，来回切换可复用最近三只模型。「图鉴」打开系统坐骑图鉴并选中当前坐骑。「Wowhead」提供可复制的物品页或法术页地址。
- 成就条目显示名称、ID 和完成状态。插件分帧建立成就索引，可以根据图鉴链接、成就奖励或名称关联。点击青绿色成就名可进入系统成就面板。点击「关联成就」后，可以输入成就 ID 或粘贴成就链接。
- 「编辑商人」可写入中文名、地点及地图坐标。「使用当前位置」可填充角色所在地图与坐标。「标为未知」会保存该标记，「恢复来源」恢复图鉴或内置资料。
- 详情按来源显示已有资料，例如任务名称、等级和条件，商人的价格和购买条件，掉落的副本和难度，宝藏名称和入口，以及商栈的兑换价格。点击青绿色的任务名、宝藏名、商人名、掉落目标或入口可标记对应点位。点击可识别的地区名称可直接打开该区域地图。同名区域按资料片匹配，例如两个版本的永歌森林。「编辑地点」可补录坐标。
- 地图标记优先使用原生导航点，也可以在所选地图绘制图标。启用 MCL 时可读取它提供的坐标。
- 通过指南打开地图、坐骑图鉴或成就时，指南留在系统面板后方。关闭系统面板后可继续查看选中的坐骑。

简体中文客户端优先使用图鉴名称，其次尝试法术中文名、已核实的路线名称和对应物品中文名。纯英文且缺少中文名的坐骑，以及尚无正式名称的 PH 占位条目会从列表排除。商栈坐骑的详情会收起通用商人和空成就栏，保留已有的个人标注。

已核实的临时坐骑可在「全部」或「临时坐骑」来源筛选中查询。例如迅捷幽灵龙鹰用于死亡后跑尸，对应条目会标为「临时坐骑」。[幽灵龙鹰资料](https://warcraft.wiki.gg/wiki/Swift_Spectral_Dragonhawk)

## 追溯所需条件

选择任意未获得坐骑，在右侧「所需条件」查看进度、难度和数据来源。可以用坐骑、法术、关联成就、任务链接、内置物品、商人、货币或阵营的编号搜索。地图标记和商人编辑仍在条件卡下方。

- 试用 `/mcg 雷鼓哑炮火箭`。插件会对照名望 8 和 500 金币列出当前值与缺口，最后列出购买商人。进度包含实际购买这一步。
- 试用 `/mcg 邪恶精华` 或 `/mcg 259361`。宝藏材料会显示已持有数量、目标和缺口。点击材料名称可复制 Wowhead 链接，点击「标记地点」可前往刷取区。宝藏材料优先读取背包和个人银行，邪恶精华还包括游戏可见的战团银行。其他角色的库存按上次记录单独列出。银行数据不可读时仅列背包，背包数量也不可读时显示未知。
- 试用 `/mcg 61584`。点击「展开」可查看成就说明、子条件、计数和任务编号，子成就可以继续展开。最多显示六层，遇到循环会停止展开。点击成就名可在系统面板中核对。
- 背包里已有对应坐骑物品时，优先提示使用该物品。成就或任务已完成但图鉴尚未获得时，按已知路线检查兑换物，或者提示核对获奖角色的邮件、背包和银行。插件无法读取已删除的邮件或还原历史兑换记录。
- 奖励成就按账号核对，购买路线的个人成就按本角色核对。手动关联和未确认的成就线索标为「仅供参考」，不会影响总进度。
- 名望、声望、盟约、金币、货币、背包兑换物品、阵营、图鉴中的明确任务链接、任务等级和金币价格会尽可能读取实时状态。兑换物的购买判定以当前背包为准，其他存放位置在「角色明细」中核对。图鉴只有文字时保留原文，无法确认的条件标为「待核实」。
- 仅对图鉴明确标为绝版或内置资料已确认绝版的坐骑显示「绝版」。赛季结束、背包没有单件兑换物或图鉴只写暂不可用时，不能据此判定永久绝版。获取资格不明时，左侧优先显示已知位置，详情保留核对原因和可用地图标记。没有地点线索时显示「未知」。图鉴对当前角色隐藏的坐骑单独标为「角色受限」。无法区分多条路线时不合计进度和难度。
- 所有列表条目都有条件卡。缺少可靠资料时会给出已知线索及核对入口。第三方记录可能落后于当前补丁，请优先核对游戏中的实际要求。

## 邪气鞍座兑换

用 `/mcg 100332` 查勇猛的战驹，用 `/mcg 邪气鞍座` 查同类兑换。联盟精兵 II（5823）和部落精兵 II（5824）的奖励物品都是[邪气鞍座 #103533](https://www.wowhead.com/cn/item=103533)。成就是鞍座来源之一。鞍座拾取绑定，请在获奖角色上核对背包、银行和邮件。获得当季坐骑后，再填满一次评级 PvP 进度可以再获得鞍座。

- 联盟前往暴风城旧城区的[通灵领主赛普](https://thewowdb.com/npc/world/necrolord-sipe-73190/)（77.0，65.9），用 1 个鞍座兑换[邪恶战驹的缰绳](https://warcraft.wiki.gg/wiki/Reins_of_the_Vicious_War_Steed)，再使用物品。
- 部落前往奥格瑞玛力量谷的[亡灵卫兵奈萨里安](https://thewowdb.com/npc/world/deathguard-netharian-73151/)（41.7，73.2），对应物品为[邪恶战狼的号角](https://warcraft.wiki.gg/wiki/Horn_of_the_Vicious_War_Wolf)。

兑换清单参考 [Wowhead 鞍座指南](https://www.wowhead.com/cn/guide/vicious-saddle-mounts-warcraft-pvp)与 [Warcraft Wiki 兑换表](https://warcraft.wiki.gg/wiki/Vicious_Saddle)。新赛季结束后需单独核实商人是否上架。

## 同子账号库存

输入 `/mcg 心能` 或 `/mcg anima`，也可以点击指南右上角的「心能总览」。按余额从高到低排列，支持搜角色、服务器、滚轮翻页和「只看可换箱」。合计始终覆盖全部已知角色。每个角色只记最近一次登录时的活动盟约余额，旧记录可能没有盟约名。未记录的余额显示「未知」，不计入合计。离线角色的变动需重新登录后才会更新。

在奥利波斯二楼转移之环飞行点附近找[奥·达拉](https://www.wowhead.com/cn/npc=182864)，每 1000 贮藏心能兑换一个[旅行者的心能宝箱](https://www.wowhead.com/cn/item=188198)。箱数按各个角色分别取整再相加，不计已买的箱子。用目标角色在想充值的盟约下打开箱子。「标记奥·达拉」会在地图上标出兑换位置。

在所需条件中点「角色明细」，可查看持有该材料、兑换物品或角色货币的其他角色、服务器和最后记录时间。试用 `/mcg 259361`。未登录过的角色没有记录。使用同一台电脑、同一魔兽子账号，启用插件后让各角色分别登录一次即可，指南窗口可保持关闭。

- 插件通过 [SavedVariables](https://warcraft.wiki.gg/wiki/SavedVariables) 保存坐骑条件涉及的数量。进入世界、背包或货币变化、银行开关和退出角色时更新。只读取本机当前子账号的存档，离线记录可能过期，不扫描邮件、拍卖行或其他角色的实时背包。
- 已知合计包含本角色背包、个人银行、其他角色的已知个人库存和战团银行。战团银行可能跨子账号共享，只算一次。明细内另列不含战团银行的同子账号个人库存。无法读取的项目不计入合计。游戏标记为战团共享的货币只显示一次。
- 邪恶精华会按记录提示调齐后是否足够。其他角色的数量仅供规划，转移前不计为已满足，也不会降低难度。单件兑换物的历史记录不能证明本角色仍有兑换资格。

## 商人坐标

在「所需条件」点「标记商人」。有多个地点时点「选择地点」，只有入口坐标时点「标记入口」，再按提示进入。地点随阵营、盟约、活动和时间线变化。手动标注优先，恢复默认后重新使用内置地点。

例如 `/mcg 17454` 可定位到丹莫罗（56.2，46.2）的[米利·羽哨](https://warcraft.wiki.gg/wiki/Milli_Featherwhistle)。侏儒免声望，其他联盟种族需要诺莫瑞根崇拜。可用商人名或 NPC 编号 `7955` 查找相关坐骑。

### 维迪卡尔

正式服 12.1.7.71586 的[地图楼层表](https://wago.tools/db2/UiMapGroupMember?build=12.1.7.71586)为三个停靠点分别分配了上下层地图。两位商人都在上层。插件能识别当前甲板时自动匹配，在船外或地图不可读时点「选择地点」，按飞船停靠区域标记。光铸德莱尼起始区域的同名地图不参与自动匹配。

| 停靠区域 | 上层 / 下层地图 | 可敬的托兰（6 只废墟游荡者） | 守备官嘉兰娜（光铸战争机甲） |
| --- | --- | --- | --- |
| 克罗库恩 | 831 / 832 | 68.1，56.9 | 43.26，74.43 |
| 艾瑞达斯 | 883 / 884 | 66.2，57.8 | 44.6，67.0 |
| 安托兰废土 | 886 / 887 | 56.6，30.2 | 63.0，63.6 |

坐标核对见 AllTheThings 的[托兰](https://github.com/ATTWoWAddon/AllTheThings/blob/77c97b0a891aeb77974f8615c174242817d39e6b/.contrib/.db/standard/02%20-%20Outdoor%20Zones/08%20Broken%20Isles/2%20-%20Argus/1%20-%20Vindicaar.lua#L796-L801)和[嘉兰娜](https://github.com/ATTWoWAddon/AllTheThings/blob/77c97b0a891aeb77974f8615c174242817d39e6b/.contrib/.db/standard/02%20-%20Outdoor%20Zones/08%20Broken%20Isles/2%20-%20Argus/1%20-%20Vindicaar.lua#L708-L713)。克罗库恩采用 [Blizzplanet 的托兰记录](https://warcraft.blizzplanet.com/world-of-warcraft-housing-decor-locations/)与 [Blizzard Watch 的嘉兰娜记录](https://blizzardwatch.com/2026/10/08/decor-12-1-5/)。

若上层找不到托兰，[玩家反馈](https://www.wowhead.com/npc=127151/toraan-the-revered#comments)提示要检查当前角色的[光与影之子](https://www.wowhead.com/cn/quest=47743)任务进度。任务涉及克罗库恩维迪卡尔上层的[图拉扬](https://github.com/ATTWoWAddon/AllTheThings/blob/77c97b0a891aeb77974f8615c174242817d39e6b/.contrib/.db/standard/02%20-%20Outdoor%20Zones/08%20Broken%20Isles/2%20-%20Argus/1%20-%20Vindicaar.lua#L513-L517)。未完成或进度不可读时显示任务链接，难度暂列未知。此线索只用于排查商人可见性，不计入购买进度。

### 购买和学习条件

**德拉诺要塞（12.1.7.71586）**　[枯皮悬崖践踏者](https://warcraft.wiki.gg/wiki/Witherhide_Cliffstomper)和[石牙斗猪](https://warcraft.wiki.gg/wiki/Rocktusk_Battleboar)分别售价 20,000 和 10,000 金。[两位商人](https://www.wowhead.com/guide/vanity-collections/mounts-from-the-garrison)在 3 级要塞市政厅内。「标记商人」指向内部位置。已有要塞可用要塞炉石返回。尚未建立时，完成德拉诺开场后点「标记起点」找到[联盟维伦](https://www.wowhead.com/quest=34582/finding-a-foothold)或[部落德雷克塔尔](https://www.wowhead.com/quest=33815/a-song-of-frost-and-fire)。已完成起始任务则继续后续任务。

难度按[本角色的德拉诺要塞等级](https://warcraft.wiki.gg/wiki/API_C_Garrison.GetGarrisonInfo)估算自建路线。低于 3 级时，这一步按 32 加上 30 乘以缺少等级的比例计分。等级不可读时显示未知。可换已有 3 级要塞的角色直接购买。[玩家反馈](https://www.wowhead.com/npc=95470/trader-araanda)也可尝试拜访同阵营队长的要塞，插件无法确认访客购买资格。

- [8 只龙麒](https://www.wowhead.com/guide/lotr-dragonflight-mount-manuscript-guide-17891)均适用龙希尔豁免。其他联盟角色需要[黑卫营](https://www.wowhead.com/cn/faction=2524)崇拜，其他部落角色需要[暗爪营](https://www.wowhead.com/cn/faction=2523)崇拜。正式服 12.1.7 实际商店中，[威严的重装龙麒](https://www.wowhead.com/cn/item=198811)和[迅捷的重装龙麒](https://www.wowhead.com/cn/item=198810)的红字列出了这项要求，物品表中的声望字段却为空。可用龙希尔角色直接购买，重装和护卫款标价 80 金币，其余 4 款标价 40 金币。
- [银色锦标赛](https://www.wowhead.com/guide/world-events/championing-the-argent-tournament)的十个主城分别检查本角色出战资格和对应主城声望。每城两款坐骑分别需要 100 枚冠军的徽记，或 [500 金币加 5 枚徽记](https://www.wowhead.com/item=46758)。[西风幼龙](https://www.wowhead.com/spell=88741)区分联盟巴拉丁典狱官与部落地狱咆哮近卫军。
- [炽蓝仙野](https://www.wowhead.com/cn/guide/shadowlands-mount-guide-10510)的冬脉符文牡鹿、幽影镰角虫需要魅夜王庭崇敬，魔化冬脉符文牡鹿、活力炽蓝蛾需要玛拉斯缪斯崇敬。四款各需 5000 贮藏心能，前两款另需 [5 份感激之礼](https://www.wowhead.com/item=183053)。
- [云端翔龙骑士团](https://www.wowhead.com/cn/news/mists-of-pandaria-order-of-the-cloud-serpent-205395)崇拜后可通过任务获得一只，其他颜色可找[飒安·红鳞](https://warcraft.wiki.gg/wiki/San_Redscale)购买。[奥术师的魔刃豹](https://www.wowhead.com/item=142436)按物品学习条件提示堕夜精灵崇拜。

[商人表](../MountCollectionGuide/VendorData.lua)按法术编号关联商人和地图。核对使用 12.1.7.71586 的 [Mount](https://wago.tools/db2/Mount?build=12.1.7.71586) 和 [UiMap](https://wago.tools/db2/UiMap?build=12.1.7.71586)、[WoWthing 数据](https://github.com/ThingEngineering/wowthing-data/tree/c8d808b71e23d8304231287a88811721d2ac2820)（CC0）、[AllTheThings](https://github.com/DFortun81/AllTheThings/tree/77c97b0a891aeb77974f8615c174242817d39e6b/.contrib/.db/standard)（[MIT 许可](../MountCollectionGuide/AllTheThings-MIT.txt)）、Warcraft Wiki 和 Wowhead。

- [阿提库斯](https://www.wowhead.com/cn/npc=159238)只适用于通灵领主。以[无畏的暮行者](https://warcraft.wiki.gg/wiki/Dauntless_Duskrunner)为例，其他盟约使用各自的盟约功能。
- 图鉴只写任务时也可能有商人路线，见[霍尔伦克](https://www.wowhead.com/cn/npc=23489)、[雷诺·杰克逊](https://www.wowhead.com/npc=226250)和[地精疾行器](https://www.wowhead.com/item=229974)。[冬泉霜刃豹](https://www.wowhead.com/quest=29034)按任务追踪。
- [佐·图鲁](https://www.wowhead.com/guide/raids/manaforge-omega/manaforge-vandals-renown)位于卡雷什。[奇闻之境](https://www.method.gg/guides/talebound-vendor-location-and-rewards-wow-midnight-patch-12-1-7)使用活动商店。圣骑士职业大厅的[达尔弗斯](https://www.wowhead.com/npc=99976)与[心之密室](https://www.wowhead.com/quest=53406)中的拉希奥只标入口。

## 时空漫游商人与限时成就

`/mcg 1264184` 可查看威拉诺兹之嗣。点击购买条件旁的「标记商人」或「商人购买」中的青绿色坐标即可标记。按正式服图鉴整理了 29 只时空漫游兑换坐骑。其中 8 只通用兑换坐骑按本期排期、区服周重置和角色阵营选择商人，其余保留指定资料片的商人。排期不明时，通用兑换会列出各资料片点位，请按游戏日历选择。阵营不明时同时列出联盟和部落的地点。个人标注优先。坐标参考 [Method 商人位置汇总](https://www.method.gg/guides/all-world-of-warcraft-timewalking-vendor-locations)、[Wowhead 经典旧世](https://www.wowhead.com/cn/guide/world-events/classic-timewalking)和 [Wowhead 永恒岛](https://www.wowhead.com/guide/events/mists-of-pandaria-timewalking-weekly-bonus-event-guide)。

`/mcg 64207` 可查看永恒鹦鹉玛奇特的「紊乱时间流之主 VI」成就。活动共八周，任意四个不同的活动周取得时间流精通即可。每周完成四个时空漫游地下城。插件按游戏区服和下次周重置时间估算剩余活动周数（含本周）。3/4 表示还差一周，不说明本周是否已计入。分类字段仅作图鉴说明。活动尚未开始、已经结束或剩余周数不足时停止为这条途径评分，保留未来兑换可能。

本期日程依据[国服公告](https://wow.blizzard.cn/news/24315283/index.html)、[美服公告](https://worldofwarcraft.blizzard.com/en-us/news/24315283/)、[欧服公告](https://worldofwarcraft.blizzard.com/en-gb/news/24315283/)、[台服公告](https://news.blizzard.com/zh-tw/article/24315283/12-3-1-28)及[韩服公告](https://worldofwarcraft.blizzard.com/ko-kr/news/24315283)。国服为 2026 年 12 月 3 日至 2027 年 1 月 28 日，具体开关时间以游戏日历为准。

## 查看任务与任务链

在「所需条件」中点击青绿色任务名或「查看任务」。成就展开后，如果子条件带有任务编号，也可直接点击。下方来源卡保留原有的地图标记入口。

1. 已启用 [BtWQuests](https://www.curseforge.com/wow/addons/btw-quests) 并收录了当前角色可用的任务链时，打开对应的任务链。部分资料片需要该插件的额外数据包。
2. 找不到任务链时，已接任务优先使用 EllesmereUIQuestTracker 的任务详情。该接口不可用时尝试系统任务日志。
3. 未接任务或当前没有可用面板时，提供可复制的 Wowhead 任务链接。只有名称且任务日志中无法唯一匹配时，点「搜索任务」可复制搜索链接。战斗中暂缓打开面板。

任务编号优先取自图鉴链接，缺失时尝试读取本机 MCL 的 `MCL_GUIDE_QUEST_DATA`，再按任务日志中的唯一同名条目匹配。MCL 只补充资料，不跳转到 MCL 界面。仅由 MCL 关联、且图鉴未列为任务来源的条目只作参考。可按任务编号搜索。所有第三方对接均可选。

## 版本更新核对流程

1. 核对本机正式服版本和接口号。用同一正式服构建导出英文 Mount、Faction、Achievement、ItemEffect、ItemXItemEffect、[ItemSparse](https://wago.tools/db2/ItemSparse)、[UiMap](https://wago.tools/db2/UiMap)、[Covenant](https://wago.tools/db2/Covenant) 和简中 Mount、[RenownRewards](https://wago.tools/db2/RenownRewards)。简中两表分别命名为 `MountCN.csv` 和 `RenownRewardsCN.csv`，其余文件以表名加 `.csv` 命名。
2. 在仓库根目录运行 `python3 -B tools/review_mounts.py 数据目录 新的临时目录 --build 12.1.7.71586`，将版本号换成本次构建。工具在新目录生成两个候选索引、奖励关系表、候选基准和 `review.csv`。它按图鉴编号比对名称、法术、来源、条件编号、价格、学习物品限制和成就关联。比对基准记录数据变化，不代表所有门槛已查明。
3. 逐条打开清单的 Wowhead 法术、物品及成就链接，沿商人、任务链、成就奖励或掉落查到实际获取步骤。核对同商人的其他款式、阵营与种族豁免、声望或名望、盟约、角色和账号范围、所有费用、掉率、活动日期与后续兑换。另查上次待核实项及换季活动，即使表中没有变化。物品声望原值只提供线索，空值不能证明没有门槛。
4. 用游戏提示、暴雪公告或 Warcraft Wiki 交叉核实。在清单记录核实状态、已证实条件、待查事项和证据链接。将关键依据和未决项保留在本页或相应数据文件。不同路线分别说明，缺少证据时保留位置并标为待核实，避免直接判断简单或绝版。
5. 更新路线、坐标、难度及索引，运行下方离线检查和 `python3 tools/audit_vendors.py 数据目录 输出.csv --check-reputation --check-renown`。物品声望检查只保证至少一条匹配，名望奖励另按阵营编号与等级核对。测试双方阵营、豁免、进度不足、达标、数据不可读及快捷标记。检查完变更后再用候选 `mount-baseline.tsv` 更新 `tools/` 下的基准。原始表和工作清单留在仓库外。

## 绝版与返场核对

在「来源」中可筛选「绝版」「未开放」「临时坐骑」「黑市」等。绝版表示正式服当前没有已知的新获取途径。已获得的坐骑保留获得状态，背包里已有坐骑物品时优先提示学习。限时、地区专属或旧资格不明时保留核实提示，已知地点仅供查证。

12.1.7.71586 共筛查 1,716 条图鉴记录。模拟账号没有旧资格、背包无兑换物时，86 条归为绝版，另有 5 条按旧资格分支处理、9 条未确认正式开放、11 条为临时坐骑。数字包含图鉴中同名的不同编号，不能直接与某个角色的列表数量比较。未命中移除线索的记录仍需核对具体条件。

- [拳手的健壮穆山兽](https://warcraft.wiki.gg/wiki/Brawler%27s_Burly_Mushan_Beast)在 7.0.3 移除，[布鲁斯](https://warcraft.wiki.gg/wiki/Bruce_%28mount%29)在 9.0.1 移除。[拳手的健壮蜥蜴](https://warcraftmounts.com/mounts/brawlersburlybasilisk.php)曾允许第 3 赛季 8 级玩家补购。检测到成就 #11565 或 #11566、或无法读取时，显示旧商人的位置供核实。四种熊猫人凤凰同理，检查[白银挑战成就 #6375](https://www.wowhead.com/achievement=6375)及先祖凤凰蛋。
- 核对[地心之战收官奖励](https://worldofwarcraft.blizzard.com/en-us/news/24257262)和[至暗之夜第 1 赛季结束公告](https://worldofwarcraft.blizzard.com/en-gb/news/24293280)。区分角斗士专属奖励、邪气鞍座和迷时鞍座。旧团本限时奖励、挑战模式、前夕任务和赛季排名的具体依据见 [Data.lua](../MountCollectionGuide/Data.lua) 的 RetiredSources 与[历史奖励清单](https://www.warcraftmounts.com/retired.php)。
- [黑市轮换](https://www.warcraftmounts.com/bmah.php)包括迅捷祖利安猛虎、拉扎什迅猛龙、被感染的始祖幼龙、雄壮商队雷龙、黑曜石灭世者、金色皇家圣甲虫和[熔火恶犬](https://www.warcraftmounts.com/mount.php?mountid=648)。[烬鬃战马](https://www.warcraftmounts.com/mounts/cindermanecharger.php)按商栈轮换处理。插件无法保证当前上架。
- [熊猫人之谜幻境新生](https://worldofwarcraft.blizzard.com/en-us/news/24123573)与[军团再临幻境新生](https://worldofwarcraft.blizzard.com/en-us/news/24249607)的旧活动已结束，返场情况待核实。另对照[未开放与地区限定记录](https://www.warcraftmounts.com/unimplementedgallery.php)、[冬狼](https://warcraft.wiki.gg/wiki/Horn_of_the_Winter_Wolf)、[黑色北极熊](https://warcraft.wiki.gg/wiki/Reins_of_the_Black_Polar_Bear)及[主教的雷象](https://www.warcraftmounts.com/mounts/exarchselekk.php)的职业限制。未开放只表示未找到该编号的正式开放记录。

更新时将同构建的 Mount.csv、MountCN.csv、[Warcraft Mounts 已移除清单](https://www.warcraftmounts.com/retired.php)的网页源文件 `retired.html` 及解压的 [WoWthing 数据](https://github.com/ThingEngineering/wowthing-data)目录 `wowthing-data-main/mounts` 放在仓库外的同一数据目录。在装有 lupa 的环境运行 `python3 -B tools/audit_availability.py 数据目录 核对结果.csv`。脚本用英文名称和图鉴编号分别筛查，导出全部记录、候选来源、处理结果和 Wowhead 链接。遇到未处理的移除线索会报错。逐一核实同名不同编号、旧资格、返场和地区差异后再维护数据，不直接将外部清单转为绝版标记。

## 名望奖励核对

正式服 12.1.7.71586 的 1,399 条名望记录中，本次为 68 只坐骑核对了两阵营显示的名望条件。用奖励表的 CovenantID 关联 Covenant.FactionID，再比对 Level 与实际生成的条件行。没有 MountID 的旧记录需要人工核对名称、物品提示、商人及任务线，在 `tools/audit_vendors.py` 的 `TEXT_REWARDS` 登记图鉴编号。工具会提示新增的未关联坐骑线索、缺失或重复的名望行和等级变化。仅提到商人、交易系统或任务的奖励仍需逐条查证。

- [小食嗅探者](https://www.wowhead.com/cn/item=205207)的奖励记录 #989 未填 MountID。购买需要峈姆鼹鼠人名望 18 和 800 巨龙群岛补给，进度分别计算。可搜索物品编号或阵营名。天蓝萤光螨按[邃渊协盟名望 23](https://www.warcraftmounts.com/mount.php?mountid=1766)核对，同商人的地面坐骑只需 19。
- [各阵营坐骑清单](https://www.warcraftmounts.com/reputation.php)用于交叉检查。梦境守望者的两只梦麋要求名望 17，另六只的名望 18 仅限[购买路线](https://warcraft.wiki.gg/wiki/Talisa_Whisperbloom)，也可开宝箱。暗影国度只读取[当前盟约名望](https://warcraft.wiki.gg/wiki/API_C_CovenantSanctumUI.GetRenownLevel)，其他盟约显示未知。[重装凋腐荒牛](https://warcraft.wiki.gg/wiki/Armored_Plaguerot_Tauralus)的补购费用仅供参考。
- [至暗之夜坐骑攻略](https://www.wowhead.com/guide/lotr-midnight-mount-guide-31520)与奖励表用于核对飞蛾收集、狩猎和地下堡进度。飞蛾按收集组解锁等级计算，实际收集数量需在游戏中确认。地下堡的 #1624、#1850 暂作历史解锁线索，换季复核在售资格。霸业风暴的旧奖励不直接套用为当前兑换门槛。

## 全坐骑权重库

[AcquisitionIndex.lua](../MountCollectionGuide/AcquisitionIndex.lua) 独立保存获取方式。用下文同版本的英文 Mount、Achievement、[ItemEffect](https://wago.tools/db2/ItemEffect/csv?build=12.1.7.71586) 和 [ItemXItemEffect](https://wago.tools/db2/ItemXItemEffect/csv?build=12.1.7.71586) 表，沿学习效果反查物品，再比对成就奖励。1,716 条记录中，1,633 条关联到学习物品，153 条能直接匹配成就奖励物品，50 条有邪气鞍座兑换路线。没有直接匹配时，保留图鉴及手工路线。成对奖励或多奖励成就可能只列一个物品，不能仅凭编号不同就推断需要兑换。

将上述四个 CSV 按表名放在同一目录，运行 `python3 -B tools/build_acquisition_index.py /path/to/tables --build 12.1.7.71586 --audit /tmp/mount-audit.csv`。检查报告中的 `review-reward` 和 `review-achievement` 表示仍需核实奖励关系。数据库不写入个人进度。

[WeightIndex.lua](../MountCollectionGuide/WeightIndex.lua) 覆盖正式服 `12.1.7.71586` 的 1,716 条坐骑记录，按法术编号索引，对应 1,716 个不同的图鉴编号。数据来自 Wago 导出的 [Mount](https://wago.tools/db2/Mount/csv?build=12.1.7.71586)、[Faction](https://wago.tools/db2/Faction/csv?build=12.1.7.71586) 和 [Achievement](https://wago.tools/db2/Achievement/csv?build=12.1.7.71586) 三张客户端表。目录仍以游戏返回的名称、收藏状态与筛选条件为准，表中含占位、临时和已绝版记录。

- 439 条含可拆分的标价，102 条通过唯一成就标题和坐骑奖励名双重匹配，100 条可定位声望、名望或特殊等级门槛。各类可重叠。另有 83 条 MountTracker 坐骑掉率和手工核实的材料、路线与难度调整。
- 记录按图鉴来源及成就类别划分。史诗掉落、节日掉落、探索成就、收集成就及赛季挑战可采用不同基准。没有可靠依据的条目保留未知状态或只列出可核对的途径。没有逐只实测获取时间。新增坐骑即使尚未录入快照，也会在建目录时按法术编号创建权重记录。
- 新版本维护时，将同一版本的英文表保存为 `Mount.csv`、`Faction.csv`、`Achievement.csv`，放在同一目录。运行 `python3 tools/build_weight_index.py /path/to/Mount.csv --build 12.1.7.71586` 生成索引，复核记录总数、价格数量和测试断言。独立调整写入 `DifficultyData.lua`，不修改生成文件。

## 难度排序

每只坐骑按法术编号建立权重记录，列表和详情共用同一份实时评分。分数衡量剩余工作量，不能换算为耗时或掉落概率。优先使用 [DifficultyData.lua](../MountCollectionGuide/DifficultyData.lua) 的专属条件、资料库的掉率和已知价格，缺少独立资料时使用来源估值。插件运行时不访问网站。

| 条件 | 估计方式 |
| --- | --- |
| 已满足、仅供参考 | 已满足记 0 分。参考项不参与总数和评分 |
| 有掉率样本的材料 | 用剩余数量除以样本掉率得到刷取量指标。每增加一个数量级加 22 分，从 12 分起，封顶 95。单次掉落数量和刷新速度不同，不能用它推断击杀次数 |
| 其他已核实材料 | `满缺口权重 × (0.25 + 0.75 × √缺口比例)` |
| 金币、货币或兑换物品 | 按价格和同类资源的参考量计算满缺口权重，随缺口比例降低。缺少同类基准时满缺口取 52 分。缺口归零后只计算剩余条件 |
| 声望、名望 | 普通声望按各阶段所需的声望点数估算。名望按剩余等级比例估算。可读取本级进度时扣除已完成部分 |
| 搏击俱乐部等特殊等级 | 从 1 级起按剩余等级比例的平方根降分，保留最后一段挑战的难度。达标后此项记 0 分 |
| 坐骑直接掉落 | 使用 MountTracker 记录的掉率，每降低一个数量级加 28 分，从 22 分起，最高 100 分。缺少掉率和专属资料时估计 62 分 |
| 账号奖励成就 | 未完成时按可读的直接子条件平均进度，最多减去基础分的 75%。个人条件、仅供参考或数据不完整时不推算部分进度。展开子项不重复计分 |
| 剩余动作 | 使用坐骑专属权重或来源估值，例如前往商人 12 分、任务 30 分、前置待核实的宝藏 35 分 |

每个待办条件的分数为 `s`。累积难度为 `100 × (1 − ∏(1 − s / 100))`，综合分为最难单项与累积难度的平均值，四舍五入。相同数量的条件中，高难度条件贡献更大。五档分界为 20、40、60、80。绝版、角色受限、来源不确定、收藏完成等状态仍单独显示。

例如妖祟邪羽飞鹰，持有 0、900、1000 个邪恶精华时，分别为 87、67、16 分。若背包已有未学习的宝藏坐骑物品，仅提示学习。游戏返回的物品和进度数据会随角色变化。

### 权重参考

- [丝柔烁光蛾](https://www.wowhead.com/cn/item=180748)需要在泊星剧场参与七场不同演出，完成账号成就[炽蓝仙野的舞台](https://warcraft.wiki.gg/wiki/Ardenweald%27s_a_Stage)，再用 5000 贮藏心能向[文书大师萨洛恩](https://warcraft.wiki.gg/wiki/Master_Clerk_Salorn)购买。点击「标记商人」可定位到炽蓝仙野（43.1，47.1）。到附近可输入 `/targetexact 文书大师萨洛恩`。按[剧场活动机制](https://www.wowhead.com/guide/star-lake-amphitheater-ardenweald-night-fae)，法夜玩家开启后其他盟约也能参与。插件将轮换演出的初始难度估为 68 分，随成就进度降低。
- [脱缰野马飞弹](https://www.wowhead.com/spell=1264643/ballistic-bronco)要求搏击俱乐部 8 级和 10000 金币，进击的布鲁诺要求 6 级和 4000 金币。按[搏击挑战机制](https://www.wowhead.com/guide/events/brawlers-guild-strategy-guide)分别设置 55–88 分、38–72 分的未达标区间。这些分值是插件估值。联盟读取阵营 2767，部落读取 2766，使用[特殊等级接口](https://warcraft.wiki.gg/wiki/API%3AC_GossipInfo.GetFriendshipReputationRanks)和[本级进度](https://warcraft.wiki.gg/wiki/API%3AC_GossipInfo.GetFriendshipReputation)，等级顺序参照 [FriendshipRepReaction](https://wago.tools/db2/FriendshipRepReaction/csv?build=12.1.7.71586)。等级不可读时保留要求并显示未知。
- [普通声望](https://warcraft.wiki.gg/wiki/Exalted)从中立到崇拜共需 42000 点，其中崇敬到崇拜占 21000 点。插件读取[当前声望](https://warcraft.wiki.gg/wiki/API%3AC_Reputation.GetFactionDataByID)及[名望](https://warcraft.wiki.gg/wiki/API%3AC_MajorFactions.GetMajorFactionData)的本级进度，缺少分段数据时只按已确认的等级估算。
- [妖祟邪羽飞鹰](https://www.wowhead.com/cn/item=257444/妖祟邪羽飞鹰)需要 1000 个[邪恶精华](https://www.wowhead.com/item=259361/vile-essence)。选用邪恶的白骨卫士掉落样本（23091 / 53097，约 43.5%），仅用来衡量刷材料的难度，不代表全部怪物或坐骑本身的掉率。
- [先祖战熊](https://www.wowhead.com/item=257223/ancestral-war-bear)需要四件信物。[赤红孢子滑翔者](https://www.wowhead.com/cn/item=252017/赤红孢子滑翔者)需要 150 个[结晶树脂碎片](https://www.wowhead.com/item=260531/crystallized-resin-fragment)。材料编号和坐标对照本机 HandyNotes: Midnight v177 的祖阿曼及哈籁恩达尔区域记录。
- [哈籁恩达尔宝藏](https://www.wowhead.com/cn/guide/midnight/harandar-rares-treasures-locations-tips-rewards)和[虚空风暴洞穴](https://www.wowhead.com/item=257446/reins-of-the-insatiable-shredclaw)分别涉及敲锣和闪电迷宫。
- 至暗之夜第 2 赛季的[宿敌单人挑战](https://www.wowhead.com/guide/midnight/delves-season-2-nemesis-boss-aztarec)、[史诗乌拉特克](https://www.wowhead.com/item=275658/primeval-skyfriend)和[拉尔卡拉](https://www.wowhead.com/cn/item=275659/妖焰劫掠者)采用独立的难度估值，赛季更替后需复核。
- 手工路线和赛季专用兑换信息优先。图鉴快照对同一商人路线的多件材料分别计数，重复的阵营价格只计一次。内置路线和图鉴都未给出价格时，单一商人路线可使用本机 MCL 的 `MCL_GUIDE_CURRENCY_DATA` 单项参考价格。不会打开 MCL。银行读取参数见 [C_Item.GetItemCount](https://warcraft.wiki.gg/wiki/C_Item.GetItemCount)。

## 共享组件

插件内置 [LycUI](../MountCollectionGuide/Libs/LycUI/README.md)。可将 `Libs/LycUI` 单独安装给其他插件使用。组件用原生 Lua 实现，参考 shadcn/ui 的主题、变体和组合方式。坐骑插件单独安装即可运行。

## 数据与核对

获得状态、成就名称、成就进度和可用的坐骑来源来自游戏。手工路线包括银端惊惧之翼、阴森绽翼兽、灰白酸喉者、雷鼓哑炮火箭、猩红龙鹰、璀璨的瓣翼鸟和猎捕手的狂怒。名望、货币和成就进度分别显示。手动关联会作为个人备注保存。

12.1.x 的补充编号参照本机 Mount Collection Log 3.14.8 的补丁列表和坐骑索引（`core/data.lua`、`guide/GuideData.lua`）。内置 24 组法术与物品编号，另有 14 个物品由客户端解析坐骑编号。只在缺少资料片归属时补充「至暗之夜」。补充目录无需安装 MCL，也不会打开 MCL。

[猎捕手的狂怒 #275660](https://www.wowhead.com/cn/item=275660) 对应[法术 #1297408](https://www.wowhead.com/cn/spell=1297408/猎捕手的狂怒)。需要[猎捕手的旅程](https://www.wowhead.com/cn/faction=2808/猎捕手的旅程)达到 10 级，并花费 2250 [痛苦残渣](https://www.wowhead.com/cn/currency=3392)。商人[构造体瓦诺雷](https://www.wowhead.com/cn/npc=252956/构造体瓦诺雷)位于银月城（55.7，65.9）。等级或货币数量不可读时显示未知。

资料片、部分区域、坐标和掉率数据来自 MountTracker v0.14.0。另从[同版本数据表](https://github.com/lucas-fsousa/MountTracker/tree/v0.14.0/Data)提取了 189 条参考路线（70 条奖励成就、119 条商人或声望路线），以及安其拉开门事件的 3 个绝版法术编号。手工路线优先。哈籁提的阵营编号另据 [Wowhead #2704](https://www.wowhead.com/cn/faction=2704) 补充。缺少资料片数据的坐骑归入「资料片未知」。[数据来源与 MIT 许可](https://github.com/lucas-fsousa/MountTracker/tree/v0.14.0)

- 6 款配色和 16 款往季奖励可用[第 2 赛季迷时鞍座 #279396](https://www.wowhead.com/item=279396/timelost-saddle)兑换。往季清单见[迷时鞍座](https://warcraft.wiki.gg/wiki/Timelost_Saddle)、[灾殃腐食者](https://www.wowhead.com/item=262620)和[伤愈腐食者](https://www.wowhead.com/item=262621)。获取来源见[国服赛季公告](https://wow.blizzard.cn/news/24315651/)和[钥石神话成就 #63690](https://www.wowhead.com/achievement=63690/)。[林多尔米](https://warcraft.wiki.gg/wiki/Lindormi)的标记在银月城（42.1，58.8）。可用 `/mcg 279396` 核对。兑换判定只看当前角色的背包，成就完成或其他角色有记录均不能确认当前角色仍持有鞍座。赛季更替时要复核物品编号及供应情况。
- [第 1 赛季 PvP 钳嘴蜥](https://warcraft.wiki.gg/wiki/Vicious_Snaplizard)的原始赛季途径已结束，保留后续兑换的可能性。暂不参与难度排序。
- 格里恩路线的购买成就见 [晋升之路奖励表](https://www.wowhead.com/guide/kyrian-covenant-path-of-ascension)。宾基罗斯位于极乐堡上层，内置标记依据 NPC 地图记录及 [极乐堡地图指南](https://www.wowhead.com/cn/guide/elysian-hold-kyrian-covenant-sanctum)。
- 雷鼓哑炮火箭的商人、名望和售价见 [雷鼓哑炮火箭](https://www.wowhead.com/cn/item=229945/雷鼓哑炮火箭)。老枪安多的位置见 [旅店商人坐标](https://www.wowsaga.com/news/wow-housing-best-tips-guide)。
- 猩红龙鹰的成就见 [Midnight Glyph Hunter](https://www.wowhead.com/achievement=61584/midnight-glyph-hunter)。
- 璀璨的瓣翼鸟的奖励成就为「点亮夜晚」#62386。[奖励成就](https://www.wowhead.com/cn/achievement=62386/点亮夜晚)
- 部分宝藏点位见 [妖祟邪羽飞鹰](https://www.wowhead.com/cn/item=257444/妖祟邪羽飞鹰)、[先祖战熊](https://www.wowhead.com/item=257223/ancestral-war-bear)和[虚空风暴洞穴入口](https://www.wowhead.com/item=257446/reins-of-the-insatiable-shredclaw)。

## 离线检查

核对商人时，在装有 Python 和 `lupa` 的环境运行 `python3 tools/audit_vendors.py 数据目录 商人坐标核对.csv`。目录需包含同版本的英文 `Mount.csv`、简体中文 `MountCN.csv` 和 `UiMap.csv`。脚本模拟两阵营的图鉴、来源卡和快捷标记，检查地图编号与坐标范围。12.1.7.71586 图鉴明确列出商人的 504 条可显示记录中，490 条可标商人，4 条可标入口，5 条仅核实旧资格，3 条仅保留历史位置，1 条改为黑市，1 条已绝版。另有 59 条补充商人路线。离线检查无法确认 NPC 在当前任务阶段是否出现。

在仓库根目录使用 Lua 5.1 运行 `lua tests/requirements.lua`。脚本模拟图鉴、角色数据与控件，检查路线、未知值、来源筛选、条件展开和共享库加载。正式服仍需验证实际字体、锚点、地图、事件和存档。
