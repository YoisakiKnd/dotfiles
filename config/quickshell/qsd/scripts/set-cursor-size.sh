#!/bin/sh
# 动态调整鼠标光标大小：同步 niri 配置 / environment.d / gsettings 并热重载 niri
size="$1"
case "$size" in
  ''|*[!0-9]*) echo "invalid size"; exit 1 ;;
esac
if [ "$size" -lt 16 ] || [ "$size" -gt 96 ]; then
  echo "size out of range (16-96)"
  exit 1
fi

cfg="$HOME/.config/niri/config.kdl"
if [ -f "$cfg" ]; then
  tmp="$cfg.qsd-cursor.$$"
  sed -E "s/^(    xcursor-size )[0-9]+/\1$size/" "$cfg" > "$tmp" && mv "$tmp" "$cfg"
  sed -E "s/^(    XCURSOR_SIZE )\"[0-9]+\"/\1\"$size\"/" "$cfg" > "$tmp" && mv "$tmp" "$cfg"
fi

mkdir -p "$HOME/.config/environment.d"
printf 'XCURSOR_THEME=congmiao-cursors\nXCURSOR_SIZE=%s\n' "$size" > "$HOME/.config/environment.d/50-cursor.conf"

gsettings set org.gnome.desktop.interface cursor-size "$size" 2>/dev/null || true
niri msg action load-config-file >/dev/null 2>&1 || true
echo "cursor size -> $size"
