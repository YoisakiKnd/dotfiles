#!/bin/sh
# qsd backlight watcher — only emits "<brightness> <max>" when value changes
dev=""
for d in /sys/class/backlight/*; do [ -d "$d" ] && dev=$d && break; done
[ -z "$dev" ] && exit 0

prev=""
while :; do
  read b < "$dev/brightness" 2>/dev/null
  read m < "$dev/max_brightness" 2>/dev/null
  if [ -n "$b" ] && [ -n "$m" ] && [ "$b" != "$prev" ]; then
    prev="$b"
    printf '%s %s\n' "$b" "$m"
  fi
  sleep 0.25
done
