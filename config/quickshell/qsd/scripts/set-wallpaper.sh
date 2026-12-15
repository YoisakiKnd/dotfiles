#!/bin/sh
# 切换桌面壁纸（swaybg 立即生效 + 同步写入 niri config.kdl 持久化）
img="$1"
[ -n "$img" ] && [ -f "$img" ] || { echo "invalid wallpaper"; exit 1; }

# 更新 niri config.kdl 中的 swaybg 自启路径
python3 - "$img" <<'PY'
import os, re, subprocess, sys
img = sys.argv[1]
cfg = os.path.expanduser("~/.config/niri/config.kdl")
if not os.path.exists(cfg):
    sys.exit(0)
text = open(cfg, "r", encoding="utf-8").read()
new_text, n = re.subn(
    r'(spawn-at-startup\s+"swaybg"\s+"-i"\s+)"[^"]+"',
    lambda m: m.group(1) + '"' + img + '"',
    text,
    count=1,
)
if n > 0 and new_text != text:
    tmp = cfg + ".qsd-wp.tmp"
    with open(tmp, "w", encoding="utf-8") as f:
        f.write(new_text)
    if subprocess.run(["niri", "validate", "-c", tmp], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL).returncode == 0:
        os.replace(tmp, cfg)
    else:
        os.remove(tmp)
PY

# 平滑替换 swaybg（先起新进程再杀旧进程，减少黑屏闪烁）
old_pids=$(pgrep -x swaybg 2>/dev/null || true)
niri msg action spawn -- swaybg -i "$img" -m fill >/dev/null 2>&1 || (nohup swaybg -i "$img" -m fill >/dev/null 2>&1 &)
sleep 0.25
if [ -n "$old_pids" ]; then
    for p in $old_pids; do kill "$p" 2>/dev/null || true; done
fi
echo "ok"
