#!/bin/sh
. /etc/os-release 2>/dev/null
printf 'os=%s\n' "$PRETTY_NAME"
printf 'kernel=%s\n' "$(uname -r)"
printf 'host=%s\n' "$(hostname)"
printf 'cpu=%s\n' "$(lscpu 2>/dev/null | awk -F: '/Model name/{sub(/^ +/,"",$2); print $2; exit}')"
gpu=$(nvidia-smi --query-gpu=name --format=csv,noheader 2>/dev/null | head -1)
if [ -z "$gpu" ]; then
  gpu=$(lspci 2>/dev/null | awk -F: '/VGA compatible/{sub(/^ /,"",$3); print $3; exit}')
fi
printf 'gpu=%s\n' "$gpu"
printf 'uptime=%s\n' "$(uptime -p 2>/dev/null | sed 's/^up //')"
printf 'niri=%s\n' "$(niri --version 2>/dev/null | head -1)"
qsbin=$(command -v quickshell 2>/dev/null)
[ -z "$qsbin" ] && [ -x "$HOME/.local/bin/quickshell" ] && qsbin="$HOME/.local/bin/quickshell"
printf 'quickshell=%s\n' "$("$qsbin" --version 2>/dev/null | head -1)"
