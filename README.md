# 艾泽拉斯坐骑指南 · MountCollectionGuide

《魔兽世界》正式服坐骑收藏插件。首次输入 `/mcg`，默认查看当前资料片尚未获得的坐骑，之后会记住你选择的筛选标签、资料片和来源。列表按剩余难度从低到高排列，选中坐骑即可查看所需条件和获取地点。

适配正式服 **12.1.7**（接口 `120107`） · 简体中文 · 作者 LYC

## 安装

1. [下载 ZIP](https://github.com/52atlidong/MountCollectionGuide/archive/refs/heads/main.zip) 并解压。
2. 将内层包含 `MountCollectionGuide.toc` 的 **MountCollectionGuide** 文件夹复制到 `World of Warcraft/_retail_/Interface/AddOns/`。
3. 重启游戏，启用「艾泽拉斯坐骑指南 By LYC」，输入 `/mcg`。无需安装其他插件。

## 试一试

| 游戏命令 | 可以查看 |
| --- | --- |
| `/mcg 心能` | 各角色贮藏心能、已知合计和可兑换箱数，可按角色或服务器查找 |
| `/mcg 雷鼓哑炮火箭` | 购买所需的名望、金币和商人位置 |
| `/mcg 205207` | 小食嗅探者的峈姆鼹鼠人名望、巨龙群岛补给和商人标记 |
| `/mcg 116655` | 枯皮悬崖践踏者的[要塞等级要求](https://www.wowhead.com/guide/vanity-collections/mounts-from-the-garrison)、建造任务起点和市政厅商人 |
| `/mcg 253008` | 棕色废墟游荡者的声望要求和[维迪卡尔各停靠点的商人位置](docs/guide.md#维迪卡尔) |
| `/mcg 17454` | 原色机械陆行鸟的种族与声望要求，点击「标记商人」前往丹莫罗 |
| `/mcg 198811` | 威严的重装龙麒的龙希尔豁免、对应阵营声望和两处商人位置 |
| `/mcg 邪恶精华` | 材料缺口、刷取地点和同一子账号下的角色库存 |
| `/mcg 1264184` | 威拉诺兹之嗣的兑换条件，点击「标记商人」导航 |
| `/mcg 100332` | 勇猛的战驹所需的邪气鞍座、兑换商人和学习物品 |
| `/mcg 318051` | 丝柔烁光蛾的[七场演出成就](https://www.wowhead.com/cn/achievement=14353)、心能缺口和[文书大师萨洛恩的位置](https://www.wowhead.com/cn/npc=163714) |
| `/mcg 1264643` | 脱缰野马飞弹的[搏击俱乐部等级要求](https://www.wowhead.com/spell=1264643/ballistic-bronco)、当前等级和金币缺口 |
| `/mcg 61584` | 关联坐骑、成就进度和可展开的子条件 |

点击「加入收藏」给坐骑加星，在「收藏」中集中查看。支持按资料片和来源筛选。左下角显示当前筛选范围内的收藏进度。点击任务名可查看任务，安装 BtWQuests 后还能打开已收录的任务链。

[获取方式数据库](MountCollectionGuide/AcquisitionIndex.lua)关联图鉴、成就奖励和学习物品。成就已完成但尚未获得坐骑时，插件会提示核对奖励、兑换或使用背包中的物品。

**综合难度**根据当前进度、材料缺口和已知掉率估算，分数越低，剩余工作量越少。其他角色的库存取自最近一次登录记录，仅供规划。[绝版与返场核对](docs/guide.md#绝版与返场核对)区分旧赛季资格、限时活动和替代来源。资料不全时保留已知地点和线索。

[商人坐标](docs/guide.md#商人坐标) · [名望奖励核对](docs/guide.md#名望奖励核对) · [使用详解](docs/guide.md) · [难度算法](docs/guide.md#难度排序) · [版本更新核对流程](docs/guide.md#版本更新核对流程) · [LycUI 组件库](MountCollectionGuide/Libs/LycUI/README.md)
