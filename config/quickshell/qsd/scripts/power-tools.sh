#!/bin/sh
# 本机硬件/护眼/外设小工具（ASUS 键盘背光、ACPI 功耗模式、80% 电池上限、wlsunset 护眼色温、G-Helper）
cmd="$1"
case "$cmd" in
  info)
    prof=$(cat /sys/firmware/acpi/platform_profile 2>/dev/null || echo "--")
    limit=$(cat /sys/class/power_supply/BAT*/charge_control_end_threshold 2>/dev/null | head -1)
    [ -z "$limit" ] && limit="--"
    kbd_cur=$(brightnessctl -d asus::kbd_backlight g 2>/dev/null || echo -1)
    kbd_max=$(brightnessctl -d asus::kbd_backlight m 2>/dev/null || echo 3)
    night=0
    pgrep -x wlsunset >/dev/null 2>&1 && night=1
    printf 'profile=%s\ncharge_limit=%s\nkbd_cur=%s\nkbd_max=%s\nnight=%s\n' \
      "$prof" "$limit" "$kbd_cur" "$kbd_max" "$night"
    ;;
  kbd)
    lvl="$2"
    brightnessctl -d asus::kbd_backlight set "$lvl" >/dev/null 2>&1
    echo "ok"
    ;;
  night)
    mode="$2"
    temp="${3:-4000}"
    pkill -x wlsunset 2>/dev/null || true
    if [ "$mode" = "on" ]; then
      t_hi=$((temp + 1))
      niri msg action spawn -- wlsunset -t "$temp" -T "$t_hi" >/dev/null 2>&1 || (nohup wlsunset -t "$temp" -T "$t_hi" >/dev/null 2>&1 &)
    fi
    echo "ok"
    ;;
  ghelper)
    if [ -x "$HOME/Applications/GHelper-Linux-x86_64.AppImage" ]; then
      niri msg action spawn -- "$HOME/Applications/GHelper-Linux-x86_64.AppImage" >/dev/null 2>&1 || true
    fi
    echo "ok"
    ;;
esac
