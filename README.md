# Fedora 45 + Niri + Quickshell Dotfiles (Sage Obsidian `#a6d189`)

> 环境概述：Fedora 45 / Niri 26.04 / Quickshell 0.2.1 (`qsd`) + NVIDIA dGPU (Wayland)  
> 注：`nvim` 配置独立维护于 [`YoisakiKnd/nvim`](https://github.com/YoisakiKnd/nvim)，本仓库不包含 `nvim`。  
> 仓库已脱敏：个人用户路径与本机硬件指纹已替换为 `<user>` / `$HOME` / 通用占位值。

## 目录结构

- `config/` -> `~/.config/`
  - `quickshell/qsd/`：自建 Quickshell 桌面外壳（悬浮毛玻璃顶栏、动态渐变工作区、托盘悬停提示、控制中心、居中仪表盘、应用启动器、剪贴板面板、通知弹窗与中心、OSD、PAM 原生锁屏，以及 8 页实时系统设置：壁纸画廊/主题色板/Niri 布局与输入/多屏与护眼色温/PipeWire 应用混音器/蓝牙扫描配对/ASUS 键盘背光与空闲策略/主机名片关于页）
  - `niri/`：Niri 桌面配置（布局、键位、Quickshell `qs-*` 毛玻璃图层规则、`congminal` 终端毛玻璃、NVIDIA `disable-cursor-plane`、`cliphist` 剪贴板、Wayscriber 标注、`#a6d189 -> #81c8be` 渐变聚焦环）
  - `gtk-3.0/`、`gtk-4.0/`：深色主题偏好、光标配置与 Sage Obsidian (`#a6d189`) `gtk.css` 配色覆盖
  - `congminal/`：`congminal` 终端、`teleaf` 专用配置与 Zsh shell integration（`Maple Mono NF CN` + 16 色高对比度调色板）
  - `fcitx5/`：Fcitx5 外观与输入法列表（不含词库与运行缓存）
  - `environment.d/`：PATH、locale (`zh_CN.UTF-8`)、光标尺寸 (`50-cursor.conf`) 与 Fcitx5 环境变量
  - `user-dirs.*`：Home 英文目录锁定
  - `waybar/`、`fuzzel/`、`mako/`、`swaylock/`：保留的旧版经典组件配置归档（现已由 `quickshell/qsd/` 统一替代）
- `local/` -> `~/.local/`
  - `bin/prismlauncher`：解包版 Prism Launcher 启动封装
  - `share/applications/`：自建桌面启动项（`congminal`、`teleaf`、`teamspeak`、`linuxqq-wayland-fix`、`prismlauncher-AM`）
  - `share/fcitx5/themes/congmiao-cyber/`：Fcitx5 主题
- `home/` -> `~/`（`.zshrc`、`.zprofile`、`.bashrc`、`.bash_profile`、`.gitconfig` 模板）
- `etc/` -> `/etc/`（`greetd` `tuigreet` + `ter-132n` 高分屏缩放修复、NVIDIA Niri 显存池配置、`nvidia-pm` 挂起、`rtw89`/`sysctl`/`zram`/`journald`/`coredump` 调优）
- `scripts/`：[`optimize-fedora.sh`](scripts/optimize-fedora.sh)、[`system-cleanup-and-greetd.sh`](scripts/system-cleanup-and-greetd.sh)、[`fix-greetd-and-suspend.sh`](scripts/fix-greetd-and-suspend.sh)、[`fix-rog-usb-autosuspend.sh`](scripts/fix-rog-usb-autosuspend.sh)
- `docs/`：[`fedora-niri-notes.md`](docs/fedora-niri-notes.md)、[`color-scheme-a6d189.md`](docs/color-scheme-a6d189.md)
