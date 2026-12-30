# 使用详解与数据来源

[返回首页](../README.md)

## 用法

- 登录或重载后首次打开，默认选中「未收藏」和服务器当前资料片。在搜索框或用 `/mcg 坐骑名` 搜索时，如果默认资料片没有匹配项，其他资料片有结果，会临时切到「全部」并提示。清空搜索后恢复当前资料片。手动指定的资料片、来源、区域和收藏状态始终保留。
- 可按物品编号搜索，例如 `/mcg 275660`。除内置物品外，也会通过游戏图鉴的 `C_MountJournal.GetMountFromItem` 查询对应坐骑。收藏状态以游戏图鉴为准。
- 资料片、获取来源和「仅当前区域」可以与搜索一起使用。开启区域筛选后，切换区域或副本会自动更新结果。
- 「已标注」筛选有内置攻略或个人备注的坐骑。「商人未知」筛选图鉴归为商人购买、当前缺少可确认商人的坐骑，以及手动标记商人未知的坐骑。
- 右侧详情面板并排显示获取资料和 3D 模型。滚动资料时模型保持可见，支持按钮和滚轮缩放。快速切换时，待选择稳定后加载最后一只，来回切换可复用最近三只模型。「图鉴」打开系统坐骑图鉴并选中当前坐骑。「Wowhead」提供可复制的物品页或法术页地址。
- 成就条目显示名称、ID 和完成状态。插件分帧建立成就索引，可以根据图鉴链接、成就奖励或名称关联。点击青绿色成就名可进入系统成就面板。点击「关联成就」后，可以输入成就 ID 或粘贴成就链接。
- 「编辑商人」可写入中文名、地点及地图坐标。「使用当前位置」可填充角色所在地图与坐标。「标为未知」会保存该标记，「恢复来源」恢复图鉴或内置资料。
- 详情按来源显示已有资料，例如任务名称、等级和条件，商人的价格和购买条件，掉落的副本和难度，宝藏名称和入口，以及商栈的兑换价格。点击青绿色的任务名、宝藏名、商人名、掉落目标或入口可标记对应点位。点击可识别的地区名称可直接打开该区域地图。同名区域按资料片匹配，例如两个版本的永歌森林。「编辑地点」可补录坐标。
- 地图标记优先使用原生导航点，也可以在所选地图绘制图标。启用 MCL 时可读取它提供的坐标。
- 通过指南打开地图、坐骑图鉴或成就时，指南留在系统面板后方。关闭系统面板后可继续查看选中的坐骑。

简体中文客户端优先使用图鉴名称，其次尝试法术中文名、已核实的路线名称和对应物品中文名。纯英文且缺少中文名的坐骑，以及尚无正式名称的 PH 占位条目会从列表排除。商栈坐骑的详情会收起通用商人和空成就栏，保留已有的个人标注。

已核实的临时坐骑可在「全部」或「临时坐骑」来源筛选中查询。例如迅捷幽灵龙鹰用于死亡后跑尸，对应条目会标为「不可收藏」。[幽灵龙鹰资料](https://warcraft.wiki.gg/wiki/Swift_Spectral_Dragonhawk)

## 追溯所需条件

选择任意未收藏坐骑，在右侧「所需条件」查看进度、难度和数据来源。可以用坐骑、法术、关联成就、任务链接、内置物品、商人、货币或阵营的编号搜索。地图标记和商人编辑仍在条件卡下方。

- 试用 `/mcg 雷鼓哑炮火箭`。插件会对照名望 8 和 500 金币列出当前值与缺口，最后列出购买商人。进度包含实际购买这一步。
- 试用 `/mcg 邪恶精华` 或 `/mcg 259361`。宝藏材料会显示已持有数量、目标和缺口。点击材料名称可复制 Wowhead 链接，点击「标记地点」可前往刷取区。宝藏材料优先读取背包和个人银行，邪恶精华还包括游戏可见的战团银行。其他角色的库存按上次记录单独列出。银行数据不可读时仅列背包，背包数量也不可读时显示未知。
- 试用 `/mcg 61584`。点击「展开」可查看成就说明、子条件、计数和任务编号，子成就可以继续展开。最多显示六层，遇到循环会停止展开。点击成就名可在系统面板中核对。
- 奖励成就按账号核对，购买路线的个人成就按本角色核对。手动关联和未确认的成就线索标为「仅供参考」，不会影响总进度。
- 名望、声望、盟约、金币、货币、背包兑换物品、阵营、图鉴中的明确任务链接、任务等级和金币价格会尽可能读取实时状态。兑换物的购买判定以当前背包为准，其他存放位置在「角色明细」中核对。图鉴只有文字时保留原文，无法确认的条件标为「待核实」。
- 仅对图鉴明确标为绝版或内置资料已确认绝版的坐骑显示「绝版」。赛季结束、背包没有单件兑换物或图鉴只写暂不可用时，不能据此判定永久绝版。获取资格不明时，左侧优先显示已知位置，详情保留核对原因和可用地图标记。没有地点线索时显示「未知」。图鉴对当前角色隐藏的坐骑单独标为「角色受限」。无法区分多条路线时不合计进度和难度。
- 所有列表条目都有条件卡。缺少可靠资料时会给出已知线索及核对入口。第三方记录可能落后于当前补丁，请优先核对游戏中的实际要求。

## 同子账号库存

在所需条件中点「角色明细」，可查看持有该材料、兑换物品或角色货币的其他角色、服务器和最后记录时间。试用 `/mcg 259361`。未登录过的角色没有记录。使用同一台电脑、同一魔兽子账号，启用插件后让各角色分别登录一次即可，指南窗口可保持关闭。

- 插件通过 [SavedVariables](https://warcraft.wiki.gg/wiki/SavedVariables) 保存坐骑条件涉及的数量。进入世界、背包或货币变化、银行开关和退出角色时更新。只读取本机当前子账号的存档，离线记录可能过期，不扫描邮件、拍卖行或其他角色的实时背包。
- 已知合计包含本角色背包、个人银行、其他角色的已知个人库存和战团银行。战团银行可能跨子账号共享，只算一次。明细内另列不含战团银行的同子账号个人库存。无法读取的项目不计入合计。游戏标记为战团共享的货币只显示一次。
- 邪恶精华会按记录提示调齐后是否足够。其他角色的数量仅供规划，转移前不计为已满足，也不会降低难度。单件兑换物的历史记录不能证明本角色仍有兑换资格。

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

## 全坐骑权重库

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

收藏状态、成就名称、成就进度和可用的坐骑来源来自游戏。手工路线包括银端惊惧之翼、阴森绽翼兽、灰白酸喉者、雷鼓哑炮火箭、猩红龙鹰、璀璨的瓣翼鸟和猎捕手的狂怒。名望、货币和成就进度分别显示。手动关联会作为个人备注保存。

12.1.x 的补充编号参照本机 Mount Collection Log 3.14.8 的补丁列表和坐骑索引（`core/data.lua`、`guide/GuideData.lua`）。内置 24 组法术与物品编号，另有 14 个物品由客户端解析坐骑编号。只在缺少资料片归属时补充「至暗之夜」。补充目录无需安装 MCL，也不会打开 MCL。

[猎捕手的狂怒 #275660](https://www.wowhead.com/cn/item=275660) 对应[法术 #1297408](https://www.wowhead.com/cn/spell=1297408/猎捕手的狂怒)。需要[猎捕手的旅程](https://www.wowhead.com/cn/faction=2808/猎捕手的旅程)达到 10 级，并花费 2250 [痛苦残渣](https://www.wowhead.com/cn/currency=3392)。商人[构造体瓦诺雷](https://www.wowhead.com/cn/npc=252956/构造体瓦诺雷)位于银月城（55.7，65.9）。等级或货币数量不可读时显示未知。

资料片、部分区域、坐标和掉率数据来自 MountTracker v0.14.0。另从[同版本数据表](https://github.com/lucas-fsousa/MountTracker/tree/v0.14.0/Data)提取了 189 条参考路线（70 条奖励成就、119 条商人或声望路线），以及安其拉开门事件的 3 个绝版法术编号。手工路线优先。哈籁提的阵营编号另据 [Wowhead #2704](https://www.wowhead.com/cn/faction=2704) 补充。缺少资料片数据的坐骑归入「资料片未知」。区域筛选优先匹配地图 ID，缺少 ID 时按可确认的图鉴区域名匹配。[数据来源与 MIT 许可](https://github.com/lucas-fsousa/MountTracker/tree/v0.14.0)

- 高收益切割坦克等六款坐骑使用[第 2 赛季迷时鞍座 #279396](https://www.wowhead.com/item=279396/timelost-saddle)。获取来源见[国服赛季公告](https://wow.blizzard.cn/news/24315651/)和[钥石神话成就 #63690](https://www.wowhead.com/achievement=63690/)。[林多尔米](https://warcraft.wiki.gg/wiki/Lindormi)的标记在银月城（42.1，58.8）。可用 `/mcg 279396` 核对。兑换判定只看当前角色的背包，成就完成或其他角色有记录均不能确认当前角色仍持有鞍座。赛季更替时要复核物品编号及供应情况。
- [第 1 赛季 PvP 钳嘴蜥](https://warcraft.wiki.gg/wiki/Vicious_Snaplizard)的原始赛季途径已结束，保留后续兑换的可能性。暂不参与难度排序。
- 格里恩路线的购买成就见 [晋升之路奖励表](https://www.wowhead.com/guide/kyrian-covenant-path-of-ascension)。宾基罗斯位于极乐堡上层，内置标记依据 NPC 地图记录及 [极乐堡地图指南](https://www.wowhead.com/cn/guide/elysian-hold-kyrian-covenant-sanctum)。
- 雷鼓哑炮火箭的商人、名望和售价见 [雷鼓哑炮火箭](https://www.wowhead.com/cn/item=229945/雷鼓哑炮火箭)。老枪安多的位置见 [旅店商人坐标](https://www.wowsaga.com/news/wow-housing-best-tips-guide)。
- 猩红龙鹰的成就见 [Midnight Glyph Hunter](https://www.wowhead.com/achievement=61584/midnight-glyph-hunter)。
- 璀璨的瓣翼鸟的奖励成就为「点亮夜晚」#62386。[奖励成就](https://www.wowhead.com/cn/achievement=62386/点亮夜晚)
- 部分宝藏点位见 [妖祟邪羽飞鹰](https://www.wowhead.com/cn/item=257444/妖祟邪羽飞鹰)、[先祖战熊](https://www.wowhead.com/item=257223/ancestral-war-bear)和[虚空风暴洞穴入口](https://www.wowhead.com/item=257446/reins-of-the-insatiable-shredclaw)。

## 离线检查

在仓库根目录使用 Lua 5.1 运行 `lua tests/requirements.lua`。脚本模拟图鉴、角色数据与控件，检查路线、未知值、来源筛选、条件展开和共享库加载。正式服仍需验证实际字体、锚点、地图、事件和存档。
