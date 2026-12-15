# qsd — Quickshell 桌面外壳（niri 版）

> 主色固定 `#a6d189`（鼠尾草绿）· 暗夜磨砂风格 · 字体 Maple Mono NF CN
> Fedora 45 / niri 26.04 / 2560×1600@165Hz（缩放 1.5）/ Quickshell 0.2.1

---

## 一、已实现的模块

| 模块 | 文件 | 说明 |
| --- | --- | --- |
| 顶栏 | `components/Bar.qml` | 悬浮胶囊顶栏：工作区胶囊、窗口标题、居中时钟、媒体、CPU/内存、托盘、音量、亮度、网络、电池、通知、设置 |
| 控制中心 | `components/ControlCenter.qml` | **左上角叶子按钮**打开，面板位于左侧；Wi-Fi 开关/扫描/连接、蓝牙开关/设备连接、勿扰、功耗模式（有 PPD 时）、音量/麦克风/亮度滑块、锁屏/挂起/注销/重启/关机（危险操作二次确认） |
| 系统设置 | `components/SettingsPanel.qml` + `Settings*.qml` + `Settings.qml` / `Switch.qml` / `ToggleRow.qml` / `ActionPill.qml` | **右上角齿轮按钮**打开居中 960×704 的「系统设置」窗口：左侧分类栏 + 右侧页面（Flickable）：<br>· **外观**：GTK 深色偏好、GTK/图标/字体信息、光标大小（−/+ 实时写 niri/gsettings）、Quickshell 主题信息<br>· **显示**：当前输出信息、模式/刷新率、缩放、旋转、VRR（`niri msg output` 临时应用）<br>· **声音**：输出/麦克风音量与静音、输出/输入设备切换（`wpctl set-default`）、打开 pavucontrol<br>· **网络**：当前连接信息 + IP、Wi-Fi 开关/扫描/连接/密码输入/断开<br>· **蓝牙**：适配器开关、已配对设备连接/断开、bluetoothctl 配对提示<br>· **电源**：电池状态/健康/容量、电源模式（PPD 可用时）、锁屏与空闲信息、立即锁屏/挂起<br>· **顶栏与界面**：顶栏模块开关、天气开关与城市、快捷操作（重载/清空/恢复默认/打开配置目录）<br>· **关于**：系统/内核/CPU/GPU/内存/磁盘/运行时间/版本信息、常用快捷键、维护操作 |
| 仪表盘 | `components/Dashboard.qml` | 大时钟 + 天气（wttr.in）、月历、CPU/内存/GPU/磁盘/网络/风扇/电池监控、MPRIS 媒体卡片 |
| 应用启动器 | `components/Launcher.qml` | 毛玻璃面板，搜索 DesktopEntries，↑↓ 选择、Enter 启动、Esc/点击外部关闭 |
| 剪贴板历史 | `components/ClipboardPanel.qml` + `Clip.qml` | 读取 `cliphist list`，搜索过滤、点击/Enter 复制、清空历史；替代原 `fuzzel --dmenu` 方案 |
| 通知中心 | `components/NotificationCenter.qml` + `NotificationPopups.qml` + `Notify.qml` | 接管 `org.freedesktop.Notifications`：右上角 toast、历史列表、勿扰、清除、操作按钮、重载不重复弹窗 |
| OSD | `components/Osd.qml` | 音量/麦克风/亮度调节底部居中进度条（1.6 秒自动隐藏） |
| 锁屏 | `components/LockScreen.qml` + `pam/qsd-lock` | WlSessionLock + PAM 密码认证；暗色壁纸 + 大时钟 + 密码框；**已启用并实测可用** |
| 点击外部关闭 | `components/Backdrop.qml` | 面板打开时的半透明遮罩，点击空白关闭 |
| 数据服务 | `Niri.qml`、`Metrics.qml`、`Notify.qml`、`Clip.qml`、`UiState.qml`、`Theme.qml`、`Config.qml` | niri `event-stream`、系统指标/天气、通知、剪贴板、全局状态、主题/配置 |
| 脚本 | `scripts/monitor.sh`、`brightness-watch.sh`、`weather.sh` | 系统指标、亮度监视、天气获取 |

## 二、配色与设计语言

- 主色 `#a6d189`；高亮 `#bde6a1`；辅色 `#81c8be` / `#85c1dc` / `#ca9ee6` / `#e5c890` / `#ef9f76` / `#e78284`
- 表面 `#0f1310` / `#141916` / `#1f2722` / `#26322b`；文字 `#eef5ee` / `#bfd0c3` / `#7c8e80`
- 毛玻璃：半透明表面 + niri layer-rule `background-effect { blur true }`，命名空间：`qs-bar`、`qs-panel`、`qs-launcher`、`qs-clipboard`、`qs-notify`、`qs-osd`
- 圆角：顶栏 14、面板/剪贴板 16、启动器 18、OSD 18、卡片 14
- 字体：`Maple Mono NF CN`（Nerd Font 图标）、`Noto Color Emoji`

## 三、操作方式

### 快捷键（niri config）
- `Mod+D`：启动器
- `Mod+Shift+C`：剪贴板历史（Quickshell 面板）
- `Mod+Shift+X`：控制中心
- `Mod+Shift+N`：通知中心
- `Mod+Shift+M`：仪表盘
- `Super+Alt+L`：锁屏（Quickshell 锁屏；`swayidle` 600s 空闲与休眠前也调用同一命令）
- 其它原有快捷键不变（`Mod+O` 概览、`Mod+Shift+S` 选区截图、媒体键仍用 `playerctl` 等）

### 鼠标
- 顶栏：点击工作区切换；**左上角叶子图标 → 控制中心**（面板在左侧）；**右上角齿轮 → 系统设置**（居中大窗口）；音量/亮度/网络/电池 → 控制中心；时钟/CPU/内存 → 仪表盘；铃铛 → 通知中心；`Esc` 或点击窗口外部关闭
- 系统设置：左侧分类栏切换页面；部分设置（顶栏模块、天气城市、光标大小）自动保存到 `~/.config/quickshell/qsd/settings.json`；显示页的修改通过 `niri msg output` 临时生效；页面内按钮提供各自反馈
- 音量：左键控制中心，右键静音，滚轮 ±5%；亮度滚轮 ±5%
- 托盘：左键激活、右键 secondaryActivate、滚轮 scroll
- 控制中心：未知加密 Wi-Fi 弹出密码框（`nmcli device wifi connect ...` 连接）；蓝牙设备点击连接/断开；关机/重启/注销需 2.8 秒内二次点击确认
- 剪贴板面板：↑↓ 选择、Enter 复制、Esc 关闭、右上角清空

### IPC 命令
```sh
qs -c qsd ipc call launcher toggle
qs -c qsd ipc call clipboard toggle
qs -c qsd ipc call control toggle
qs -c qsd ipc call dashboard toggle
qs -c qsd ipc call notifs toggle
qs -c qsd ipc call settings toggle          # 打开/关闭系统设置
qs -c qsd ipc call settings open display    # 直接打开某个分类：appearance/display/sound/network/bluetooth/power/bar/about
qs -c qsd ipc call osd show volume 0.5
qs -c qsd ipc call lock lock         # 锁屏
qs -c qsd ipc call lock status       # locked=... secure=...
qs -c qsd ipc call lock forceUnlock  # 应急解锁（TTY / 本地 shell）
qs -c qsd ipc call shell close
qs -c qsd ipc call shell reload
```

## 四、安装与软件包变更

Quickshell 由 Fedora 官方源 RPM 解包到用户目录：
- `~/.local/opt/quickshell/usr/`
- 包装脚本 `~/.local/bin/quickshell`、`~/.local/bin/qs`（设置 `QML_IMPORT_PATH` / `LD_LIBRARY_PATH`）
- 有 sudo 权限后建议：`sudo dnf install -y quickshell`，随后可删除 `~/.local/bin/quickshell` 与 `~/.local/bin/qs`

### 已卸载（由 Quickshell / 现有组件替代）
| 包 | 替代情况 |
| --- | --- |
| waybar | 由 `Bar.qml` 替代 |
| mako | 由 `Notify.qml` + 通知弹窗/中心替代 |
| fuzzel | 启动器与剪贴板选单均由 Quickshell 替代 |
| network-manager-applet（含 nm-connection-editor） | 顶栏网络状态 + 控制中心 Wi-Fi 管理替代；nm-applet 自启动已移除 |
| blueman | 控制中心开关/连接已配对蓝牙替代；配对新设备用 `bluetoothctl` |
| swaylock | 由 `LockScreen.qml`（WlSessionLock + PAM）替代 |

同时被 dnf 自动移除的依赖：`playerctl` 之外还有 `glibmm2.4`、`cairomm`、`libsigc++20`、`fcft`、`nanosvg`、`jsoncpp`、`libmpdclient`、`spdlog`、`fontawesome-7-*`、`libical`、`bluez-obexd`、`nm-connection-editor` 等（均为上述包的依赖）。
**`playerctl` 因被 dnf 判定为无主依赖而误删，已重新显式安装**（媒体键绑定仍需要）。

旧配置已打包备份到 `~/qsd-migrated-configs-20261214.tar.gz`（含 waybar/mako/fuzzel/swaylock 配置及对应 ChloSettings targets），原目录已清理。

### 仍在使用的原组件（保留）
`swayidle`（空闲/休眠前锁屏 + 关闭屏幕）、`swaybg`（壁纸）、`playerctl`（媒体键）、`brightnessctl`、`wl-clipboard` + `cliphist`、`libnotify`、`grim`/`slurp`、`pavucontrol`、`fcitx5` 等。

### niri 配置改动（`~/.config/niri/config.kdl`）
- `spawn-at-startup`：新增 `/home/<user>/.local/bin/quickshell -n -c qsd`；`swaybg` 壁纸为 `/home/<user>/Pictures/Wallpapers/qsd-sage.jpg`；`swayidle` 的空闲/休眠前命令改为 `/home/<user>/.local/bin/qs -c qsd ipc call lock lock`；移除 `nm-applet`、`blueman-applet` 自启动
- 移除 `waybar` / `notifications`（mako）的 layer-rule，新增 `qs-bar` / `qs-panel` / `qs-launcher` / `qs-clipboard` / `qs-notify` / `qs-osd` 圆角 + 毛玻璃规则
- 窗口浮窗规则移除 `nm-connection-editor`、`blueman-manager`
- 快捷键：`Mod+D`、`Mod+Shift+C`、`Mod+Shift+X`、`Mod+Shift+N`、`Mod+Shift+M`、`Super+Alt+L`
- 备份：`~/.config/niri/config.kdl.bak-qsd-*`、`config.kdl.bak-qsd2-*`
- ChloSettings：已执行 `apply-preset sage-obsidian --sync`；waybar/mako/fuzzel/swaylock 的 target 已随旧配置备份并移除，仅保留 `niri-colors` 与未安装的 `terminal-toml`

## 五、锁屏说明

- PAM 配置文件：`~/.config/quickshell/qsd/pam/qsd-lock`，内容仅 `auth required pam_unix.so`
- 实测流程：`ipc call lock lock` → `locked=true secure=true` → 输入密码 Enter → PAM `Authenticated successfully` → 自动解锁
- **应急解锁**：从 TTY / 本地 shell 执行 `qs -c qsd ipc call lock forceUnlock`（或 `pkill quickshell` 后重新启动 Quickshell 也可解除；注意锁屏进程退出时 niri 可能保留纯色锁屏，优先用 `forceUnlock`）
- 锁屏期间不要手动 kill Quickshell；日常不要随意修改 QML（watchFiles 会自动重载）
- 关闭 Quickshell 锁屏：`Config.qml` 中 `enableQuickshellLock: false` 并恢复 `swaylock`（需重装 `sudo dnf install swaylock`）

## 六、常用自定义

- 天气城市/开关/顶栏模块开关：**右上角齿轮 → 系统设置 → 顶栏与界面**，自动保存到 `~/.config/quickshell/qsd/settings.json`（修改城市后会自动刷新天气）
- 天气刷新间隔：`components/Config.qml` 的 `weatherIntervalMin`
- 光标大小/主题：**系统设置 → 外观**；光标大小 − / + 步进 4px（24–72），由 `scripts/set-cursor-size.sh` 同步修改 niri `xcursor-size`、`XCURSOR_SIZE`、`~/.config/environment.d/50-cursor.conf`、`gsettings` 并重载 niri
- 系统显示/声音/网络/蓝牙/电源：分别在系统设置对应分类中管理；另有 `scripts/appearance-info.sh`、`scripts/sysinfo.sh` 供外观与关于页面读取系统信息
- 颜色/圆角/字体/尺寸：`components/Theme.qml`
- 壁纸：`~/Pictures/Wallpapers/qsd-sage.jpg`（原 `2612.jpeg` 未删除）；swaybg 换图后同步改 `LockScreen.qml` 的 `wallpaper`

## 七、回退方法

1. 重装已卸载的组件（按需）：
   ```sh
   sudo dnf install -y waybar mako fuzzel network-manager-applet blueman swaylock
   ```
2. 恢复旧配置备份：`tar xzf ~/qsd-migrated-configs-20261214.tar.gz -C ~/.config`
3. 恢复 niri 配置：`cp ~/.config/niri/config.kdl.bak-qsd-* ~/.config/niri/config.kdl && niri msg action load-config-file`
   并重新启动 waybar/mako（或下次登录生效）。
4. 删除 Quickshell 配置：`rm -rf ~/.config/quickshell/qsd`。

## 八、已知限制

- **托盘**：仅左键激活、右键 secondaryActivate、滚轮 scroll，未渲染 DBus 原生菜单；nm-applet/blueman 已移除，因此托盘不再有它们
- **蓝牙**：控制中心可开关适配器、连接/断开已配对设备；配对新设备请用 `bluetoothctl`（原 blueman-manager 已删）
- **Wi-Fi**：未知加密网络通过 `nmcli` 密码框连接；企业认证/隐藏网络/编辑已有连接请用 `nmcli`（`nm-connection-editor` 已删）
- **功耗模式**：本机 `power-profiles-daemon` 未启用，磁贴自动隐藏
- **天气**：依赖 `wttr.in`，城市在 `Config.qml` 配置；无网络时显示“天气暂不可用”
- **通知历史**：仅内存保存（重载通过 `keepOnReload` 恢复，不重复弹 toast）
- **剪贴板**：历史数据库仍由 `cliphist` 管理；面板只做搜索/复制/清空，不提供单条删除
- **playerctl**：因 dnf 自动清理曾被移除，现已显式重装；媒体键绑定仍依赖它

## 九、追加清理记录（GNOME 应用 → 非 GNOME 替代）

### 已卸载的 GNOME 软件（共 8 个，29 个包 / 释放约 223 MiB）
`loupe`（图片查看）、`papers`（文档/PDF）、`decibels`（音频播放）、`showtime`（视频播放）、`ptyxis`（终端）、`snapshot`（相机）、`orca`（屏幕阅读器）、`sushi`（Nautilus 预览器）
自动移除的依赖包括 `webkitgtk6.0`、`javascriptcoregtk6.0`、`gweather-locations`、`libgweather`、`gtksourceview5`、`vte291*`、`libportal-gtk4`、`python3-brlapi/louis` 等。

### 替代与默认关联
- 图片：安装 **imv**（Wayland 图片查看器）；在 `~/.local/share/applications/imv.desktop` 放了一个 `NoDisplay=false` 的覆盖项，可在 Quickshell 启动器搜索到；`image/*`（png/jpeg/gif/webp/bmp/tiff/avif/jxl/svg/heif/qoi…）默认全部指向 `imv.desktop`
- 音频：`audio/mpeg`、`audio/wav` 默认改为 **VLC**（`audio/flac` 原本就是 VLC）
- 视频：保持 VLC；PDF：保持 Obsidian / WPS PDF；终端：保持 congminal
- 摄像头不用，未安装 guvcview

### 鼠标光标放大
- 原尺寸 36 → **48**（`congmiao-cursors`）
- niri `cursor { xcursor-size 48 }`；`environment` 增加 `XCURSOR_SIZE "48"`、`XCURSOR_THEME "congmiao-cursors"`
- `gsettings org.gnome.desktop.interface cursor-size 48`（cursor-theme 已是 congmiao-cursors）
- `~/.config/environment.d/50-cursor.conf` 写入 `XCURSOR_THEME=congmiao-cursors`、`XCURSOR_SIZE=48`（下次登录对 systemd 用户环境生效）
- 已打开的旧应用（Firefox、XWayland 应用等）可能要重启或重新登录后才会采用新尺寸；niri 自身光标已随 reload 立即生效

### 追加：卸载 udiskie
- 已卸载 `udiskie`、`python3-udiskie`、`python3-docopt`（释放 842 KiB），并移除 niri 中 `spawn-at-startup "udiskie" "--tray"`
- U 盘不再自动挂载、顶栏无 udiskie 托盘图标；仍可通过 Thunar 侧栏点击挂载（`udisks2` + `gvfs` + `thunar-volman` 保留）或 `udisksctl mount -b /dev/sdX1`
