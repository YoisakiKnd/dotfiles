# Fedora 45 + Niri 桌面与系统设置速查备忘

> 更新日期：2026-12-13  
> 主机环境：ASUS Laptop（2560x1600 @ 165Hz，缩放 `1.5`）/ NVIDIA dGPU（直连独显，`renderD*`）/ Wayland（Niri 26.04）

---

## 1. 配置文件路径总览

| 用途 | 配置文件路径 | 说明 |
| :--- | :--- | :--- |
| **Niri 桌面总配置** | `~/.config/niri/config.kdl` | 键位、显示器、缩放、鼠标、壁纸、自启、圆角/模糊 |
| **Waybar 状态栏** | `~/.config/waybar/config.jsonc` & `style.css` | 顶部栏模块与 Sage Obsidian (`#a6d189`) 高对比度配色样式 |
| **Fuzzel 启动器** | `~/.config/fuzzel/fuzzel.ini` | `Mod+D` 呼出的应用菜单 |
| **Mako 通知弹窗** | `~/.config/mako/config` | 右上角通知样式与超时 |
| **Swaylock 锁屏** | `~/.config/swaylock/config` | 锁屏壁纸与圆环配色 |
| **终端 `congminal`** | `~/.config/congminal/congminal.toml` | 全局终端字体与字号 |
| **Teleaf 专用终端配置** | `~/.config/congminal/teleaf.toml` | 启动 Teleaf 时的窗口尺寸与工作目录 |
| **桌面环境变量** | `~/.config/environment.d/` | `10-local-bin.conf`（PATH）与 `fcitx5.conf`（输入法） |
| **Home 英文目录** | `~/.config/user-dirs.dirs` & `user-dirs.locale` | 锁定为英文目录与 `en_US` |
| **桌面应用启动项** | `~/.local/share/applications/` | 手工软件与 AppImage 的 `.desktop` |
| **Prism Launcher** | `~/.local/share/PrismLauncher/prismlauncher.cfg` | MC 启动器全局设置与默认 Java / JVM 参数 |
| **系统优化脚本** | `~/Workspace/optimize-fedora.sh` | 9 项系统底层优化脚本 |
| **桌面配色方案** | `~/Workspace/color-scheme-a6d189.md` | 以 `#a6d189` 为核心的高对比度色板与组件映射 |

---

## 2. Niri 常用操作与容易忘的快捷键

> `Mod` 键即 `Super`（Win 键）。以下均对应 `~/.config/niri/config.kdl` 当前配置。

### 程序与系统
- `Mod + Return` 或 `Mod + T`：打开终端 `congminal`
- `Mod + D`：打开应用启动器 `fuzzel`
- `Mod + E`：打开文件管理器 `thunar`
- `Mod + O`：开关全局概览（Overview）
- `Mod + Q`：关闭当前窗口
- `Mod + Shift + /`：打开 Niri 快捷键提示面板
- `Super + Alt + L`：立即锁屏（`swaylock`）
- `Mod + Shift + P`：熄屏（`power-off-monitors`）
- `Mod + Shift + E` / `Ctrl + Alt + Delete`：退出 Niri 会话
- `Mod + Esc`：切换快捷键抑制（远程桌面/游戏抢键时用）

### 截图与屏幕标注
- `Print`：Niri 交互式截图（保存到 `~/Pictures/Screenshots/`，`Screenshot from %Y-%m-%d %H-%M-%S.png`）
- `Ctrl + Print`：截取整个屏幕
- `Alt + Print`：截取当前窗口
- `Mod + Shift + S`：选区截图并直接复制到剪贴板（`grim + slurp + wl-copy`）
- `Mod + Shift + D`：开关 Wayscriber 屏幕标注层（`wayscriber --daemon-toggle`）
- `Mod + Shift + A`：开关标注层并冻结当前画面（适合标注静止画面）
- `Mod + Shift + Ctrl + D`：清除 Wayscriber 已保存的标注会话
- Wayscriber 由 `spawn-at-startup "wayscriber" "-d"` 常驻后台，托盘图标在 Waybar 右侧；不做标注时它在 overlay 层不存在、无额外占用

### 窗口、列宽与布局
- `Mod + 方向键` 或 `Mod + H/J/K/L`：切换焦点（左右切列，上下切列内窗口）
- `Mod + Ctrl + 方向键` 或 `Mod + Ctrl + H/J/K/L`：移动窗口/列
- `Mod + R` / `Mod + Shift + R`：在预设列宽（`1/3`、`1/2`、`2/3`、`0.85`）间正/反循环
- `Mod + -` / `Mod + =`：列宽微调 `-10%` / `+10%`
- `Mod + Shift + -` / `Mod + Shift + =`：窗口高度微调 `-10%` / `+10%`
- `Mod + F`：当前列最大化（保留边距与 Bar）
- `Mod + M`：窗口铺满边缘
- `Mod + Shift + F`：真全屏
- `Mod + Ctrl + F`：将列扩展到当前可用宽度
- `Mod + C`：当前列居中
- `Mod + V`：切换窗口浮动 / 平铺
- `Mod + Shift + V`：在浮动层与平铺层之间切换焦点
- `Mod + W`：切换当前列为标签页模式（Tabbed）
- `Mod + [` / `Mod + ]`（或 `Mod + ,` / `Mod + .`）：把窗口合并进相邻列 / 从列中拆出

### 工作区与多屏
- `Mod + 1~9`：切换到工作区 1~9（`Mod + Ctrl + 1~9` 把当前列移过去）
- `Mod + U` / `Mod + I`（或 `Mod + PageDown` / `PageUp`、或 `Mod + 滚轮`）：上下切换工作区
- `Mod + Shift + 方向键`：切换显示器焦点（`Mod + Shift + Ctrl + 方向键` 移动列到另一块屏幕）

---

## 3. Niri 平时很少改、但改起来要找地方的设置

### 换壁纸（桌面 + 锁屏两处）
1. **桌面壁纸**在 `~/.config/niri/config.kdl` 的 `swaybg` 自启行：
   ```kdl
   spawn-at-startup "swaybg" "-i" "~/Pictures/Wallpapers/wallpaper.jpg" "-m" "fill"
   ```
   改完后不用重启，直接终端重拉一次 `swaybg` 即可生效：
   ```bash
   pkill swaybg; nohup swaybg -i ~/Pictures/Wallpapers/你的新壁纸.jpg -m fill >/dev/null 2>&1 &
   ```
2. **锁屏壁纸**在 `~/.config/swaylock/config` 第 1 行：
   ```ini
   image=~/Pictures/Wallpapers/wallpaper.jpg
   ```

### 鼠标加速 / 屏幕刷新率与缩放 / 会话环境变量
均在 `~/.config/niri/config.kdl`：
- 鼠标已关闭加速：`mouse { accel-profile "flat" }`
- 内屏设置：`output "eDP-1" { mode "2560x1600@165.000"; scale 1.5; }`
- `environment {}` 已固定桌面环境变量：`LANG "zh_CN.UTF-8"`、`QT_QPA_PLATFORM "wayland;xcb"`、Fcitx5 输入法变量及 `ELECTRON_OZONE_PLATFORM_HINT "auto"`
- Niri 改完 `config.kdl` 大部分配置会热重载（无需重启会话）。

### 锁屏与息屏时间
在 `~/.config/niri/config.kdl` 的 `swayidle` 启动行：
- 无操作 **600 秒（10 分钟）** 自动 `swaylock -f`
- 无操作 **900 秒（15 分钟）** 关闭屏幕（`niri msg action power-off-monitors`）
- 休眠前（`before-sleep`）自动 `swaylock -f`

### 刷新 Waybar / Mako 配置
```bash
# 重载 waybar
pkill waybar; nohup waybar >/dev/null 2>&1 &

# 重载 mako 通知配置
makoctl reload
```

---

## 4. 终端（congminal）、字体、PATH 与中文目录

### 终端字体与字号
- 主配置：`~/.config/congminal/congminal.toml`
  - 字体列表：`["Maple Mono NF CN", "Maple Mono NF", "Maple Mono CN", "Maple Mono"]`
  - 字号：`size = 16`，`line-height = 1.0`，`ligatures = true`
- Teleaf 专用配置：`~/.config/congminal/teleaf.toml`（`120x36` 窗口直接拉起 `~/.local/bin/teleaf`）
- 附：Waybar、Fuzzel、Mako、Swaylock 也统一使用了 `Maple Mono NF CN`。

### 命令行快捷入口（`~/.local/bin/`）
`~/.config/environment.d/10-local-bin.conf` 和 `~/.bashrc` 都已把 `~/.local/bin` 加入 `PATH`，目前里面有：
- `agy`、`appman`、`uv`、`uvx`
- `congminal`、`congminal-ssh-helper`
- `floorp`、`linuxqq`、`lmstudio`、`localsend`、`rustdesk`
- `prismlauncher`（封装脚本，指向解包后的二进制）
- `teamspeak` -> `~/Applications/TeamSpeak3-Client-linux_amd64/ts3client_runscript.sh`
- `teleaf` -> `~/Applications/teleaf-0.3.4-linux-x86_64/teleaf`

### Home 英文目录保持
- `~/.config/user-dirs.locale` 为 `en_US`
- `~/.config/user-dirs.dirs` 全部指向 `$HOME/Desktop`、`$HOME/Downloads` 等英文目录。若系统更新后意外重建，可执行：
  ```bash
  LC_ALL=en_US.UTF-8 xdg-user-dirs-update --force
  ```

---

## 5. Java（SDKMAN）与 Prism Launcher（Minecraft）

### SDKMAN 多版本 Java
- 安装目录：`~/.sdkman/candidates/java/`
- 已安装 Zulu JDK：
  - `8.0.514.0+1-zulu`
  - `17.0.21.1+2-zulu`
  - `21.0.13.1+2-zulu`（当前 `current` 默认版本）
- 常用命令（如果当前终端未自动加载 `sdk`，先 `source ~/.sdkman/bin/sdkman-init.sh`）：
  ```bash
  sdk list java
  sdk use java 17.0.21.1+2-zulu       # 仅当前终端切换
  sdk default java 21.0.13.1+2-zulu  # 修改默认版本
  ```

### Prism Launcher 特殊改动备忘
1. **AppImage 解包运行**：`appman` 原本的 AppImage 存在 `sharun` 路径问题，已解包到 `~/Applications/prismlauncher/app`，并通过 `~/.local/bin/prismlauncher` 启动。
2. **Forge 1.19.2 校验报错绕过**：Fedora 的 `zlib-ng-compat` 压缩输出与上游 SHA1 不一致，导致 `client-*-slim.jar` / `extra.jar` 校验失败。已在 `~/.local/share/PrismLauncher/prismlauncher.cfg` 中加上：
   ```ini
   JvmArgs="-Dforgewrapper.skipHashCheck=true"
   ```
   若某个实例单独覆盖了 JVM 参数，也记得把 `-Dforgewrapper.skipHashCheck=true` 填进该实例设置。
3. **“未找到 Java 检查器库”**：检查 `~/.local/share/PrismLauncher/prismlauncher.cfg` 或对应实例中的 `JavaPath` 是否指向 `~/.sdkman/candidates/java/.../bin/java`，以及 `~/Applications/prismlauncher/app` 目录完整性。

---

## 6. 手工软件、AppImage 与桌面菜单图标

### 手工软件统一存放目录
`~/Applications/`：
- `TeamSpeak3-Client-linux_amd64`
- `teleaf-0.3.4-linux-x86_64`
- `prismlauncher`
- `floorp`、`linuxqq`、`lmstudio`、`localsend`、`rustdesk`、`appman`

### QQ（Wayland 修复启动项）
- 使用 `~/.local/share/applications/linuxqq-wayland-fix.desktop`：
  ```ini
  Exec=env QQ_WAYLAND_FIX_QQ=~/.local/bin/linuxqq /usr/bin/linuxqq-wayland-fix %U
  ```
  如果以后重装 `linuxqq` 导致快捷方式恢复默认，优先用 **QQ（Wayland修复版）** 启动，否则 Wayland 下屏幕共享/剪贴板会异常。

### 修改 `.desktop` 或图标后刷新缓存
```bash
update-desktop-database ~/.local/share/applications
gtk-update-icon-cache -f -t ~/.local/share/icons/hicolor
```

---

## 7. 系统优化脚本改动清单（`~/Workspace/optimize-fedora.sh`）

脚本以 `root` 写入了以下 9 项系统级配置，以后排查驱动、磁盘或内存问题可对照这里回退：

| 项目 | 改动文件 / 命令 | 作用 |
| :--- | :--- | :--- |
| 1. Realtek Wi-Fi 防刷屏 | `/etc/modprobe.d/rtw89.conf` | `rtw89_core disable_ps_mode=Y`、`rtw89_pci disable_aspm_l1ss=Y disable_aspm_l1=Y` |
| 2. NVIDIA 待机与显存 | `/etc/modprobe.d/nvidia-pm.conf` | `NVreg_EnableS0ixPowerManagement=1 NVreg_TemporaryFilePath=/var/tmp`（省下 `/tmp` 内存） |
| 3. ZRAM 压缩 | `/etc/systemd/zram-generator.conf` | `zram-size = min(ram, 16384)` + `compression-algorithm = zstd` |
| 4. BBR 与内存调优 | `/etc/modules-load.d/tcp_bbr.conf` & `/etc/sysctl.d/99-desktop-tuning.conf` | `vm.swappiness=120`、`page-cluster=0`、`inotify=524288`、`fq + bbr` |
| 5. 日志大小限制 | `/etc/systemd/journald.conf.d/99-size.conf` | `SystemMaxUse=200M` |
| 6. Btrfs 减少写入 | `/etc/fstab`（自动备份 `/etc/fstab.bak.*`） | 为所有 `btrfs` 挂载追加 `noatime` |
| 7. AMD IOMMU 透传 | `grubby --update-kernel=ALL --args="iommu=pt"` | 缓解 NVMe 唤醒 `IO_PAGE_FAULT` |
| 8. 禁用冗余服务 | `systemctl disable ...` | `NetworkManager-wait-online`、`thermald`、`intel_lpmd`、`mcelog`、`vboxservice`、`vmtoolsd` |
| 9. DNF5 并发加速 | `/etc/dnf/dnf.conf` | `max_parallel_downloads=10` |

### 常用检查命令
```bash
zramctl                                         # 看 ZRAM 大小与 zstd 压缩比
sysctl vm.swappiness net.ipv4.tcp_congestion_control
grubby --info=DEFAULT | grep -E '^(kernel|args)='
journalctl --disk-usage                         # 看日志空间占用
nvidia-smi                                      # 看独显驱动与进程显存占用
```

---

## 8. 已知问题排查备忘：Floorp 看视频黑闪

- **现状**：Floorp（`v12.21.4`）走原生 Wayland + NVIDIA `620.73.04`（`renderD*`），但系统目前用的是 `ffmpeg-free`，未安装 `libva-nvidia-driver`（未启用 RPM Fusion）。
- **快速对照（强制走 XWayland）**：
  ```bash
  MOZ_ENABLE_WAYLAND=0 floorp
  ```
- **Floorp `about:config` 关键排查项**（改完重启浏览器测试）：
  - `widget.dmabuf.enabled` -> `false`
  - `media.hardware-video-decoding.enabled` -> `false`
  - `gfx.webrender.compositor` -> `false`
- **Niri 官方 NVIDIA 提示文档**：`/usr/share/doc/niri/wiki/Nvidia.md`（已写入 `/etc/nvidia/nvidia-application-profiles-rc.d/50-limit-free-buffer-pool-in-wayland-compositors.json`，配置 `GLVidHeapReuseRatio: 0`）。

---

## 9. 屏幕亮度调节修复备忘（独显直连，已固化生效）

- **问题现象**：`gpu_mux_mode=0` 下默认挂载 `nvidia_wmi_ec_backlight` 空转，调亮度无视觉变化。
- **当前状态**：已在 `/etc/kernel/cmdline` 中固化 `acpi_backlight=native` 并生效，背光设备已切为 NVIDIA 原生 **`nvidia_0`**（范围 `0~100`）。
- **内核参数维护 / 回退命令**：
  ```bash
  sudo grubby --update-kernel=ALL --args="acpi_backlight=native"
  # 需回退时：
  sudo grubby --update-kernel=ALL --remove-args="acpi_backlight=native"
  ```

---

## 10. 后续清理与 `greetd` HiDPI 缩放修复备忘

- **Greetd (`tuigreet`) 缩放修复**：
  - 安装 `terminus-fonts-console`，[`/etc/vconsole.conf`](/etc/vconsole.conf) 设为 `FONT="ter-132n"`（`16x32` 2x 高分屏字体）。
  - [`/etc/greetd/config.toml`](/etc/greetd/config.toml) 固定 `vt = 1`，并在 [`/etc/systemd/system/greetd.service.d/vconsole-font.conf`](/etc/systemd/system/greetd.service.d/vconsole-font.conf) 添加 `ExecStartPre=-/usr/bin/setfont -C /dev/tty1 ter-132n`。
- **Coredump 上限与网络**：
  - [`/etc/systemd/coredump.conf.d/99-limit.conf`](/etc/systemd/coredump.conf.d/99-limit.conf) 限制转储占用上限 `MaxUse=100M`。
  - `pppoe-ppp0` 已关闭自动重连（`nmcli connection modify pppoe-ppp0 connection.autoconnect no`）。
- **GNOME 卸载说明**：
  - 已通过 [`~/Workspace/system-cleanup-and-greetd.sh`](~/Workspace/system-cleanup-and-greetd.sh) 卸载 GNOME Shell / GDM 等组件，解除 `gnome-shell` 锁定的原文件备份在 `/etc/dnf/fedora-workstation.protected.bak`，保留了 `xdg-desktop-portal-gnome`。
