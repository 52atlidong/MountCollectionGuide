# 艾泽拉斯坐骑指南 · MountCollectionGuide

《魔兽世界》正式服坐骑收藏插件。输入 `/mcg`，默认查看当前资料片尚未获得的坐骑，按剩余难度从低到高排列。选中一只，就能查看还差哪些条件、去哪里获取。

适配正式服 **12.1.7**（接口 `120107`） · 简体中文 · 作者 LYC

## 安装

1. [下载 ZIP](https://github.com/52atlidong/MountCollectionGuide/archive/refs/heads/main.zip) 并解压。
2. 将内层包含 `MountCollectionGuide.toc` 的 **MountCollectionGuide** 文件夹复制到 `World of Warcraft/_retail_/Interface/AddOns/`。
3. 重启游戏，启用「艾泽拉斯坐骑指南 By LYC」，输入 `/mcg`。无需安装其他插件。

## 试一试

| 游戏命令 | 可以查看 |
| --- | --- |
| `/mcg 雷鼓哑炮火箭` | 购买所需的名望、金币和商人位置 |
| `/mcg 邪恶精华` | 材料缺口、刷取地点和同一子账号下的角色库存 |
| `/mcg 1264184` | 威拉诺兹之嗣的兑换条件，点击「标记商人」导航 |
| `/mcg 1264643` | 脱缰野马飞弹的[搏击俱乐部等级要求](https://www.wowhead.com/spell=1264643/ballistic-bronco)、当前等级和金币缺口 |
| `/mcg 61584` | 关联坐骑、成就进度和可展开的子条件 |

点击「加入收藏」给坐骑加星，在「收藏」中集中查看。支持按资料片和来源筛选。左下角显示当前筛选范围内的收藏进度。点击任务名可查看任务，安装 BtWQuests 后还能打开已收录的任务链。

**综合难度**根据当前进度、材料缺口和已知掉率估算，分数越低，剩余工作量越少。其他角色的库存取自最近一次登录记录，仅供规划。只有确认无法再获取的坐骑才标为「绝版」，资料不全时保留已知地点和线索。

[使用详解与数据来源](docs/guide.md) · [难度算法](docs/guide.md#难度排序) · [LycUI 组件库](MountCollectionGuide/Libs/LycUI/README.md)
