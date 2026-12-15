#!/bin/sh
# 列出 ~/Pictures/Wallpapers 中的壁纸文件
dir="$HOME/Pictures/Wallpapers"
[ -d "$dir" ] || exit 0
find "$dir" -maxdepth 2 -type f \( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' -o -iname '*.webp' \) | sort
