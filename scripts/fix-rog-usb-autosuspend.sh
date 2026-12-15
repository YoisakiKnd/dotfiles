#!/usr/bin/env bash
set -euo pipefail

# 禁用 ASUS ROG Harpe Ace Mini（有线 0b05:1b63 / Omni 无线接收器 0b05:1ace）的 USB 自动挂起，
# 减少 Linux 下出现 error -32 / -71 或断连的问题。

RULE_FILE="/etc/udev/rules.d/99-rog-mouse-no-autosuspend.rules"

cat <<'EOF' > "$RULE_FILE"
# Disable USB autosuspend for ASUS ROG Harpe Ace Mini & ROG Omni Receiver
ACTION=="add|change", SUBSYSTEM=="usb", ATTR{idVendor}=="0b05", ATTR{idProduct}=="1ace", TEST=="power/control", ATTR{power/control}="on"
ACTION=="add|change", SUBSYSTEM=="usb", ATTR{idVendor}=="0b05", ATTR{idProduct}=="1b63", TEST=="power/control", ATTR{power/control}="on"
EOF

chmod 644 "$RULE_FILE"
udevadm control --reload-rules
udevadm trigger --subsystem-match=usb --attr-match=idVendor=0b05

echo "已写入并生效：$RULE_FILE"
