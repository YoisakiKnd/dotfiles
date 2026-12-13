#!/usr/bin/env bash
set -euo pipefail

if [[ ${EUID} -ne 0 ]]; then
  echo "错误：需要 root 权限，请使用以下命令运行："
  echo "  sudo bash $0"
  exit 1
fi

echo "==> [1/9] 修复 Realtek rtw89 Wi-Fi (rtw89) Wi-Fi 省电/ASPM 报错刷屏"
cat <<'EOF' > /etc/modprobe.d/rtw89.conf
# Fix Realtek rtw89 Wi-Fi firmware power-save & PCIe ASPM error spam
options rtw89_core disable_ps_mode=Y
options rtw89_pci disable_aspm_l1ss=Y disable_aspm_l1=Y
EOF

echo "==> [2/9] 配置 NVIDIA S0ix 现代待机与显存转存路径 (/var/tmp)"
cat <<'EOF' > /etc/modprobe.d/nvidia-pm.conf
# Enable S0ix modern standby support and store preserved VRAM on disk instead of /tmp tmpfs
options nvidia NVreg_EnableS0ixPowerManagement=1 NVreg_TemporaryFilePath=/var/tmp
EOF

echo "==> [3/9] 优化 ZRAM 压缩算法 (zstd) 与容量上限"
cat <<'EOF' > /etc/systemd/zram-generator.conf
[zram0]
zram-size = min(ram, 16384)
compression-algorithm = zstd
EOF

echo "==> [4/9] 启用 TCP BBR 模块与桌面/ZRAM sysctl 调优"
cat <<'EOF' > /etc/modules-load.d/tcp_bbr.conf
tcp_bbr
EOF
modprobe tcp_bbr

cat <<'EOF' > /etc/sysctl.d/99-desktop-tuning.conf
# ZRAM-oriented VM tuning (ZRAM desktop RAM + zstd ZRAM)
vm.swappiness = 120
vm.page-cluster = 0
vm.watermark_boost_factor = 0
vm.watermark_scale_factor = 125

# Raise inotify watcher limit for IDEs / dev tooling
fs.inotify.max_user_watches = 524288

# TCP BBR congestion control
net.core.default_qdisc = fq
net.ipv4.tcp_congestion_control = bbr
EOF
sysctl --system > /dev/null

echo "==> [5/9] 限制 systemd-journald 日志空间上限 (200M) 并清理旧日志"
mkdir -p /etc/systemd/journald.conf.d
cat <<'EOF' > /etc/systemd/journald.conf.d/99-size.conf
[Journal]
SystemMaxUse=200M
EOF
systemctl restart systemd-journald
journalctl --vacuum-size=200M

echo "==> [6/9] 为 /etc/fstab 中的 Btrfs 挂载点追加 noatime"
python3 - <<'PY'
import pathlib, shutil, subprocess, sys, time

fstab = pathlib.Path("/etc/fstab")
orig = fstab.read_text(encoding="utf-8")
lines = orig.splitlines(keepends=True)
changed = False
new_lines = []

for line in lines:
    stripped = line.strip()
    if not stripped or stripped.startswith("#"):
        new_lines.append(line)
        continue
    parts = stripped.split()
    if len(parts) >= 4 and parts[2] == "btrfs":
        opts = parts[3].split(",")
        if "noatime" not in opts:
            # Replace relatime/atime if present, otherwise append noatime
            opts = [o for o in opts if o not in ("relatime", "atime", "strictatime")]
            opts.append("noatime")
            parts[3] = ",".join(opts)
            # Reconstruct preserving newline
            ending = "\n" if line.endswith("\n") else ""
            new_lines.append(" ".join(parts) + ending)
            changed = True
            continue
    new_lines.append(line)

if changed:
    backup = pathlib.Path(f"/etc/fstab.bak.{int(time.time())}")
    shutil.copy2(fstab, backup)
    fstab.write_text("".join(new_lines), encoding="utf-8")
    res = subprocess.run(["findmnt", "--verify", "--tab-file", str(fstab)], capture_output=True, text=True)
    if res.returncode != 0:
        print("findmnt 校验失败，正在自动还原 /etc/fstab：", file=sys.stderr)
        print(res.stdout, res.stderr, file=sys.stderr)
        shutil.copy2(backup, fstab)
        sys.exit(1)
    print(f"已更新 /etc/fstab（备份保存在 {backup}）并校验通过。")
else:
    print("/etc/fstab 中的 Btrfs 挂载点已包含 noatime，跳过。")
PY
systemctl daemon-reload

echo "==> [7/9] 添加内核参数 iommu=pt（缓解 NVMe 唤醒 AMD-Vi IO_PAGE_FAULT）"
grubby --update-kernel=ALL --args="iommu=pt"

echo "==> [8/9] 禁用开机阻塞与非本机平台冗余服务"
SERVICES=(
  NetworkManager-wait-online.service
  thermald.service
  intel_lpmd.service
  mcelog.service
  vboxservice.service
  vmtoolsd.service
)
for svc in "${SERVICES[@]}"; do
  if systemctl list-unit-files "$svc" --no-legend 2>/dev/null | grep -q "^${svc}"; then
    systemctl disable "$svc" 2>/dev/null || true
  fi
done

echo "==> [9/9] 优化 DNF5 并发下载数 (max_parallel_downloads=10)"
if ! grep -qE '^\s*max_parallel_downloads\s*=' /etc/dnf/dnf.conf; then
  printf '\nmax_parallel_downloads=10\n' >> /etc/dnf/dnf.conf
fi

echo ""
echo "================ 校验结果 ================"
sysctl vm.swappiness vm.page-cluster vm.watermark_boost_factor vm.watermark_scale_factor \
  fs.inotify.max_user_watches net.core.default_qdisc net.ipv4.tcp_congestion_control
echo "--- GRUB 默认内核参数 ---"
grubby --info=DEFAULT | grep -E '^(kernel|args)='
echo "--- Btrfs fstab ---"
grep 'btrfs' /etc/fstab
echo "--- Journald 磁盘占用 ---"
journalctl --disk-usage
echo "=========================================="
echo "完成！其中 sysctl / journald / DNF5 / 服务禁用已立即生效；"
echo "rtw89、NVIDIA S0ix/VRAM 路径、ZRAM zstd、iommu=pt 和 Btrfs noatime 将在下次重启后生效。"
