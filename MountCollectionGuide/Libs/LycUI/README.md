# LycUI

供魔兽世界正式服插件使用的原生 Lua 组件。组件设计参考 [shadcn/ui 设计原则](https://ui.shadcn.com/docs) 和[主题语义](https://ui.shadcn.com/docs/theming)。默认使用 Zinc 风格深色背景、浅色主按钮、细边框、圆角和输入焦点描边。使用客户端字体和原生菜单，无需浏览器或构建步骤。

## 接入

任选一种方式。

- 独立安装时，把包含 `LycUI.toc` 的 `LycUI` 目录放进 `Interface/AddOns/`，在使用方的清单中声明 `## Dependencies: LycUI`。
- 随插件打包时，复制 `LycUI.lua`，在使用方清单中把 `Libs\LycUI\LycUI.lua` 排在使用它的文件前。可以同时声明 `## OptionalDeps: LycUI`。

仅注册一个全局表 `LycUI`。同一修订版重复加载不会重复初始化，旧副本不会覆盖新版。每个插件创建自己的主题实例。组件的父对象、锚点、生命周期和数据由使用方管理。

```lua
local _, addon = ...
local ui = LycUI:New({ primary = { .37, .87, .72, 1 } })
addon.UI = ui
local card = ui.Card(UIParent)
card:SetSize(300, 106)
card:SetPoint("CENTER")
local title = ui.Label(card, { text = "收藏进度" })
title:SetPoint("TOPLEFT", 14, -14)
local bar = ui.Progress(card)
bar:SetPoint("TOPLEFT", 14, -42)
bar:SetPoint("TOPRIGHT", -14, -42)
bar:SetProgress(2, 5)
local close = ui.Button(card, {
    text = "关闭", width = 64, size = "sm", variant = "outline",
    onClick = function() card:Hide() end,
})
close:SetPoint("BOTTOMRIGHT", -14, 12)
```

## 接口

统一使用 `ui.组件名(parent, options)`，返回原生控件。颜色取自 `ui.colors`，用 0 到 1 的 RGBA 数组覆盖。尺寸 `xs / sm / default / lg` 的高度分别为 20、24、30、36。未指定宽度时请同时锚定左右边缘。

| 组件 | 常用参数及方法 |
| --- | --- |
| Card | `name, background, border`，可调用 `SetSurface(background, border)` |
| Dialog | 同 Card，另需 `width, height`。默认居中隐藏，命名后支持 Esc 关闭 |
| Label | `text, font, color, align`，返回 FontString |
| Button | `text, variant, width, size, onClick`，支持 `SetEnabled`、`SetActive`、`SetVariant`、`label:SetText` |
| Badge | 使用 Button 同款外观，默认 xs，无点击事件 |
| Select | `title, options, value, width, size, onChange`，选项为有序的 `{键, 名称}` 列表，`SetSelection(key)` 静默更新 |
| Input | `placeholder, clearable, maxLetters, width, size, onChange`，回调参数为输入框和用户输入标识，附加监听用 `HookScript` |
| Separator | 高度为 1 的水平分隔线，锚定左右边缘 |
| Progress | `height, color`，通过 `SetProgress(current, total)` 更新 |

Button 与 Badge 支持 `default`、`secondary`、`outline`、`ghost`、`destructive`、`link`、`success`、`warning`、`muted`。组件源文件为 `LycUI.lua`，不读取坐骑数据或用户存档。
