# Fedora 45 + Niri Dotfiles (Sage Obsidian `#a6d189`)

> 环境概述：Fedora 45 / Niri 26.04 + NVIDIA dGPU (Wayland)  
> 注：`nvim` 配置独立维护于 [`YoisakiKnd/nvim`](https://github.com/YoisakiKnd/nvim)，本仓库不包含 `nvim`。  
> 仓库已脱敏：个人用户路径与本机硬件指纹已替换为 `<user>` / `$HOME` / 通用占位值。

## 目录结构

- `config/` -> `~/.config/`
  - `niri/`：Niri 桌面配置（布局、键位、`cliphist` 剪贴板、`blueman`/`udiskie` 托盘、Wayscriber 标注、`#a6d189` 渐变聚焦环）
  - `waybar/`：状态栏模块与 Sage Obsidian (`#a6d189`) 样式
  - `fuzzel/`：`Mod+D` 应用启动器与 `Mod+Shift+C` 剪贴板搜索
  - `mako/`：桌面通知样式
  - `swaylock/`：锁屏壁纸与指示环样式
  - `congminal/`：`congminal` 终端、`teleaf` 专用配置与 Zsh shell integration（`Maple Mono NF CN` + 16 色高对比度调色板）
  - `fcitx5/`：Fcitx5 外观与输入法列表（不含词库与运行缓存）
  - `environment.d/`：PATH、locale (`zh_CN.UTF-8`) 与 Fcitx5 环境变量
  - `gtk-3.0/`、`gtk-4.0/`：深色主题偏好
  - `user-dirs.*`：Home 英文目录锁定
- `local/` -> `~/.local/`
  - `bin/prismlauncher`：解包版 Prism Launcher 启动封装
  - `share/applications/`：自建桌面启动项（`congminal`、`teleaf`、`teamspeak`、`linuxqq-wayland-fix`、`prismlauncher-AM`）
  - `share/fcitx5/themes/congmiao-cyber/`：Fcitx5 主题
- `home/` -> `~/`（`.zshrc`、`.zprofile`、`.bashrc`、`.bash_profile`、`.gitconfig` 模板）
- `etc/` -> `/etc/`（`greetd` `tuigreet` + `ter-132n` 高分屏缩放修复、NVIDIA Niri 显存池配置、`nvidia-pm` 挂起、`rtw89`/`sysctl`/`zram`/`journald`/`coredump` 调优）
- `scripts/`：[`optimize-fedora.sh`](scripts/optimize-fedora.sh)、[`system-cleanup-and-greetd.sh`](scripts/system-cleanup-and-greetd.sh)、[`fix-greetd-and-suspend.sh`](scripts/fix-greetd-and-suspend.sh)
- `docs/`：[`fedora-niri-notes.md`](docs/fedora-niri-notes.md)、[`color-scheme-a6d189.md`](docs/color-scheme-a6d189.md)
