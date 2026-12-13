# Sage Obsidian (`#a6d189`) 高对比度桌面配色方案

> 核心锚点色：**`#a6d189`**（Sage Green / 鼠尾草绿）  
> 风格定位：深黑曜石底色 + 高对比度冷绿/青绿语义配色，兼顾夜间护眼与文字锐利可读性。

---

## 1. 核心色板与 WCAG 对比度参考

### 底色与表面层级（Obsidian Dark）

| 角色 | Hex | RGBA（用于半透明组件） | 用途 |
| :--- | :--- | :--- | :--- |
| **深底色 `bg_deep`** | `#0f1310` | `rgba(15, 19, 16, ...)` | 终端背景、Niri Overview 背景、Swaylock 指示盘内底、Tooltip 底色 |
| **主底色 `bg_base`** | `#141916` | `rgba(20, 25, 22, 0.88)` | Waybar 栏体、Fuzzel 菜单、Mako 通知弹窗 |
| **卡片/控件 `bg_surf`** | `#1f2722` | `rgba(31, 39, 34, 0.85)` | Waybar 胶囊模块、非激活面板底色 |
| **选中/悬浮 `bg_sel`** | `#26322b` | — | Fuzzel 选中行、Mako 进度条填充、预编辑背景 |
| **次级边框 `bg_muted_border`** | `#2d3831` | — | Niri 非激活窗口边框 (`inactive-color`) |
| **终端选区 `bg_term_sel`** | `#2a3c30` | — | 终端鼠标/键盘高亮选区背景 |

### 文字与反白前景色

| 角色 | Hex | 相对 `#141916` 对比度 | 相对 `#0f1310` 对比度 | 用途 |
| :--- | :--- | :--- | :--- | :--- |
| **主文字 `fg_primary`** | `#eef5ee` | **16.04 : 1** | **16.89 : 1** | 正文、终端默认前景、通知正文、Fuzzel 输入字 |
| **次文字 `fg_secondary`** | `#bfd0c3` | **11.04 : 1** | — | Waybar 当前窗口标题、ANSI 普通白（7 号色） |
| **弱化字 `fg_muted`** | `#7c8e80` | **5.12 : 1** | — | 占位提示、计数器、静音/非激活工作区图标 |
| **亮色底反白字 `fg_on_accent`** | `#0d120e` | 相对 `#a6d189` **10.90 : 1** | 相对 `#e78284` **7.14 : 1** | 激活工作区胶囊内文字、终端光标反白字、高危告警文字 |

### 语义强调色（全部满足高对比度可读）

| 角色 | Hex | 相对 `#141916` 对比度 | 用途 |
| :--- | :--- | :--- | :--- |
| **主强调色（鼠尾草绿）** | `#a6d189` | **10.25 : 1** | Niri 主焦点边框起点、终端光标、Fuzzel 提示符/边框/匹配字、Mako 边框、内存/电池正常色 |
| **亮强调色（薄荷绿）** | `#bde6a1` | **12.71 : 1** | Fuzzel 选中行匹配高亮、Swaylock 按键高亮、终端亮绿 |
| **辅强调色（青碧/Teal）** | `#81c8be` | **9.27 : 1** | Niri 主焦点边框渐变终点、Waybar 激活胶囊渐变终点、网络模块、Swaylock 校验环 |
| **晴空蓝（Sky）** | `#85c1dc` | **9.03 : 1** | Waybar 音量模块、终端 ANSI 蓝色 |
| **暖金黄（Gold）** | `#e5c890` | **11.01 : 1** | Waybar 亮度、电量警告（`warning`）、Swaylock 清空提示环、终端黄色 |
| **浅杏橙（Peach）** | `#ef9f76` | **8.38 : 1** | Waybar 性能模式图标 |
| **柔紫（Lavender）** | `#ca9ee6` | **8.09 : 1** | Waybar CPU 模块、终端品红/紫色 |
| **珊瑚红（Coral）** | `#e78284` | **6.71 : 1** | 高紧急通知边框、电池严重低电量、断网、密码错误环、终端红色 |

---

## 2. 终端 16 色 ANSI 调色板（`congminal`）

| 索引 | 颜色名 | 普通色 (0–7) | 亮色 (8–15) |
| :--- | :--- | :--- | :--- |
| 0 / 8 | Black / Bright Black | `#1c241f` | `#5a6b5e` |
| 1 / 9 | Red / Bright Red | `#e78284` | `#f39b9d` |
| 2 / 10 | Green / Bright Green | `#a6d189` | `#bde6a1` |
| 3 / 11 | Yellow / Bright Yellow | `#e5c890` | `#f2d9a6` |
| 4 / 12 | Blue / Bright Blue | `#85c1dc` | `#a6d8ef` |
| 5 / 13 | Magenta / Bright Magenta | `#ca9ee6` | `#dab8f0` |
| 6 / 14 | Cyan / Bright Cyan | `#81c8be` | `#9ee2d8` |
| 7 / 15 | White / Bright White | `#bfd0c3` | `#eef5ee` |

- `foreground`: `#eef5ee`
- `background`: `#0f1310`
- `cursor`: `#a6d189`（`cursor-text`: `#0d120e`）
- `selection-background`: `#2a3c30`
- `preedit-background`: `#26322b`

---

## 3. 已同步应用本配色的组件文件

1. **Niri**：[`~/.config/niri/config.kdl`](~/.config/niri/config.kdl)
   - 窗口聚焦边框渐变：`#a6d189` -> `#81c8be`（45°），非激活边框：`#2d3831`
   - Overview 背景：`#0f1310`
2. **Waybar**：[`~/.config/waybar/style.css`](~/.config/waybar/style.css)
   - 深黑曜石半透明栏体 + `#a6d189` 细边框；激活工作区为 `#a6d189 -> #81c8be` 渐变配 `#0d120e` 深色字
3. **Fuzzel**：[`~/.config/fuzzel/fuzzel.ini`](~/.config/fuzzel/fuzzel.ini)
   - `#141916f2` 高不透明底色 + `#eef5ee` 主字 + `#a6d189` 边框与匹配高亮 + `#bde6a1` 选中匹配字
4. **Mako**：[`~/.config/mako/config`](~/.config/mako/config)
   - `#141916f2` 底色、`#eef5ee` 文字、`#a6d189` 边框，高紧急通知为 `#e78284` 边框
5. **Swaylock**：[`~/.config/swaylock/config`](~/.config/swaylock/config)
   - `#0f1310dd` 指示盘底色、`#a6d189` 待机环、`#bde6a1` 按键高亮、`#81c8be` 验证环、`#e5c890` 清空环、`#e78284` 错误环
6. **Congminal / Teleaf**：[`~/.config/congminal/congminal.toml`](~/.config/congminal/congminal.toml) & [`~/.config/congminal/teleaf.toml`](~/.config/congminal/teleaf.toml)
   - 启用 `[appearance] theme = "dark"`, `command-marks = true` 与上述完整 `[colors]` 高对比度调色板

---

## 4. 以后如果新配其他软件（如 Neovim / Starship / Bat / btop）直接抄这里

```ini
# 通用速贴变量
bg_deep   = "#0f1310"
bg_base   = "#141916"
bg_surf   = "#1f2722"
bg_sel    = "#26322b"
border    = "#2d3831"
fg        = "#eef5ee"
fg_dim    = "#bfd0c3"
muted     = "#7c8e80"
accent    = "#a6d189"
accent_hi = "#bde6a1"
teal      = "#81c8be"
blue      = "#85c1dc"
yellow    = "#e5c890"
orange    = "#ef9f76"
purple    = "#ca9ee6"
red       = "#e78284"
on_accent = "#0d120e"
```
