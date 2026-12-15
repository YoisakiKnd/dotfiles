#!/usr/bin/env python3
"""读取/安全修改 ~/.config/niri/config.kdl 并热重载（修改前先 niri validate 校验）"""
import os
import re
import subprocess
import sys

CFG = os.path.expanduser("~/.config/niri/config.kdl")


def read_cfg():
    if not os.path.exists(CFG):
        return ""
    with open(CFG, "r", encoding="utf-8") as f:
        return f.read()


def write_and_reload(new_text):
    tmp = CFG + ".qsd-edit.tmp"
    with open(tmp, "w", encoding="utf-8") as f:
        f.write(new_text)
    chk = subprocess.run(["niri", "validate", "-c", tmp], capture_output=True, text=True)
    if chk.returncode != 0:
        os.remove(tmp)
        print("ERR:" + (chk.stderr.strip() or "niri validate failed"))
        sys.exit(1)
    os.replace(tmp, CFG)
    subprocess.run(["niri", "msg", "action", "load-config-file"], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)


def get_block(text, header):
    m = re.search(rf'(^[ \t]*{header}\s*\{{)(.*?)(^[ \t]*\}})', text, re.M | re.S)
    return m


def cmd_get():
    t = read_cfg()
    out = {}

    m = re.search(r'^\s*gaps\s+(\d+)', t, re.M)
    out["gaps"] = m.group(1) if m else "10"

    m = re.search(r'^\s*geometry-corner-radius\s+(\d+)', t, re.M)
    out["corner_radius"] = m.group(1) if m else "10"

    m = re.search(r'match app-id=r#"\^congminal\$"#.*?opacity\s+([0-9.]+)', t, re.S)
    out["term_opacity"] = m.group(1) if m else "1.0"

    m = re.search(r'animations\s*\{[^}]*?slowdown\s+([0-9.]+)', t, re.S)
    out["slowdown"] = m.group(1) if m else "1.0"

    m = re.search(r'mouse\s*\{[^}]*?accel-profile\s+"([^"]+)"', t, re.S)
    out["mouse_accel"] = m.group(1) if m else "adaptive"

    tp = get_block(t, "touchpad")
    tp_body = tp.group(2) if tp else ""
    out["tap"] = "1" if re.search(r'^\s*tap\b', tp_body, re.M) else "0"
    out["natural_scroll"] = "1" if re.search(r'^\s*natural-scroll\b', tp_body, re.M) else "0"
    out["dwt"] = "1" if re.search(r'^\s*dwt\b', tp_body, re.M) else "0"

    m = re.search(r'spawn-at-startup\s+"swayidle".*?"timeout"\s+"(\d+)".*?"timeout"\s+"(\d+)"', t)
    if m:
        out["lock_min"] = str(round(int(m.group(1)) / 60))
        out["off_min"] = str(round(int(m.group(2)) / 60))
    else:
        out["lock_min"] = "0"
        out["off_min"] = "0"

    for k, v in out.items():
        print(f"{k}={v}")


def restart_swayidle(lock_min, off_min):
    subprocess.run(["pkill", "-x", "swayidle"], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    if lock_min <= 0 and off_min <= 0:
        return
    lock_cmd = os.path.expanduser("~/.local/bin/qs") + " -c qsd ipc call lock lock"
    cmd = ["niri", "msg", "action", "spawn", "--", "swayidle", "-w"]
    if lock_min > 0:
        cmd += ["timeout", str(lock_min * 60), lock_cmd]
    if off_min > 0:
        cmd += ["timeout", str(off_min * 60), "niri msg action power-off-monitors"]
    cmd += ["before-sleep", lock_cmd]
    subprocess.run(cmd, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)


def cmd_set(key, val):
    t = read_cfg()
    if not t:
        sys.exit(1)

    if key == "gaps":
        v = max(0, min(32, int(val)))
        t, n = re.subn(r'^(\s*gaps\s+)\d+', rf'\g<1>{v}', t, count=1, flags=re.M)
        if n == 0:
            sys.exit(1)
        write_and_reload(t)

    elif key == "corner_radius":
        v = max(0, min(28, int(val)))
        # 修改第一个全局 window-rule 的 geometry-corner-radius
        t, n = re.subn(
            r'(window-rule\s*\{\s*\n\s*geometry-corner-radius\s+)\d+',
            rf'\g<1>{v}',
            t,
            count=1,
        )
        if n == 0:
            sys.exit(1)
        write_and_reload(t)

    elif key == "term_opacity":
        v = max(0.5, min(1.0, float(val)))
        t, n = re.subn(
            r'(match app-id=r#"\^congminal\$"#.*?opacity\s+)[0-9.]+',
            rf'\g<1>{v:.2f}',
            t,
            count=1,
            flags=re.S,
        )
        if n == 0:
            sys.exit(1)
        write_and_reload(t)

    elif key == "slowdown":
        v = max(0.2, min(2.5, float(val)))
        t, n = re.subn(
            r'(animations\s*\{[^}]*?slowdown\s+)[0-9.]+',
            rf'\g<1>{v:.2f}',
            t,
            count=1,
            flags=re.S,
        )
        if n == 0:
            sys.exit(1)
        write_and_reload(t)

    elif key == "mouse_accel":
        if val not in ("flat", "adaptive"):
            sys.exit(1)
        t, n = re.subn(
            r'(mouse\s*\{[^}]*?accel-profile\s+)"[^"]+"',
            rf'\g<1>"{val}"',
            t,
            count=1,
            flags=re.S,
        )
        if n == 0:
            sys.exit(1)
        write_and_reload(t)

    elif key in ("tap", "natural_scroll", "dwt"):
        flag = {"tap": "tap", "natural_scroll": "natural-scroll", "dwt": "dwt"}[key]
        on = val in ("1", "true", "on")
        m = get_block(t, "touchpad")
        if not m:
            sys.exit(1)
        body = m.group(2)
        lines = [ln for ln in body.splitlines() if ln.strip() != flag]
        if on:
            lines.append("        " + flag)
        new_body = "\n".join(lines) + "\n"
        t = t[:m.start(2)] + new_body + t[m.end(2):]
        write_and_reload(t)

    elif key == "idle":
        # val = "<lock_min>,<off_min>"
        parts = val.split(",")
        lock_m = max(0, int(parts[0]))
        off_m = max(0, int(parts[1])) if len(parts) > 1 else 0
        if lock_m > 0 and off_m > 0 and off_m <= lock_m:
            off_m = lock_m + 5
        if lock_m == 0 and off_m == 0:
            new_line = '// spawn-at-startup "swayidle" (disabled)'
        else:
            lock_cmd = os.path.expanduser("~/.local/bin/qs") + " -c qsd ipc call lock lock"
            segs = ['spawn-at-startup', '"swayidle"', '"-w"']
            if lock_m > 0:
                segs += ['"timeout"', f'"{lock_m * 60}"', f'"{lock_cmd}"']
            if off_m > 0:
                segs += ['"timeout"', f'"{off_m * 60}"', '"niri msg action power-off-monitors"']
            segs += ['"before-sleep"', f'"{lock_cmd}"']
            new_line = " ".join(segs)
        t, n = re.subn(r'^(?://\s*)?spawn-at-startup\s+"swayidle".*$', new_line, t, count=1, flags=re.M)
        if n == 0:
            sys.exit(1)
        write_and_reload(t)
        restart_swayidle(lock_m, off_m)

    print("ok")


if __name__ == "__main__":
    if len(sys.argv) < 2:
        sys.exit(1)
    if sys.argv[1] == "get":
        cmd_get()
    elif sys.argv[1] == "set" and len(sys.argv) >= 4:
        cmd_set(sys.argv[2], sys.argv[3])
    else:
        sys.exit(1)
