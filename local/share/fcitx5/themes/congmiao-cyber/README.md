# Congmiao Cyber Fcitx5 主题

与「葱喵」2K GRUB 主题及 Q 版铸币大头鼠标指针配套的 Fcitx5 经典界面（ClassicUI）主题，采用深空暗紫半透底板、葱绿×樱花粉霓虹渐变描边，并在右上角趴有一枚葱喵铸币大头角标。

## 包含文件
- `theme.conf`：Fcitx5 ClassicUI 主题配置（支持 DPI 缩放与模糊背景）
- `panel.png` / `menu_panel.png`：候选框与托盘右键菜单九宫格底板
- `highlight.png`：选中候选词与菜单高亮胶囊条
- `congmiao_badge.png`：右上角葱喵铸币大头角标（如需纯简洁无角标，可删除 `theme.conf` 中的 `Overlay=` 行）
- `prev.png` / `next.png` / `arrow.png` / `radio.png`：翻页、子菜单与单选指示图标
- `install.sh`：一键安装与可选自动启用脚本

## 安装与启用（Fedora / 通用 Linux）
```bash
tar -xzf congmiao-fcitx5.tar.gz
cd congmiao-cyber
./install.sh --apply
```
也可不加 `--apply`，手动打开 **Fcitx5 配置 → 附加组件 → 经典用户界面（Classic User Interface）→ 主题 / 深色主题**，选择 **Congmiao Cyber** 后应用即可。

> **KDE Wayland 提示**：若桌面使用 Kimpanel 面板组件，请切回 Fcitx5 自带的 ClassicUI 才能显示自定义皮肤。
