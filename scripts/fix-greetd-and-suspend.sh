#!/usr/bin/env bash
set -euo pipefail

if [[ ${EUID} -ne 0 ]]; then
  echo "错误：需要 root 权限，请运行："
  echo "  sudo bash $0"
  exit 1
fi

echo "==> [1/3] 修复 greetd (tuigreet) 开机只占 1/4 屏幕问题"
grubby --update-kernel=ALL --args="fbcon=nodefer"

CONSOLE_FONT="latarcyrheb-sun32"
if [[ -f /usr/lib/kbd/consolefonts/ter-132n.psf.gz ]]; then
  CONSOLE_FONT="ter-132n"
fi

cat <<EOF > /etc/vconsole.conf
KEYMAP="us"
FONT="${CONSOLE_FONT}"
EOF

mkdir -p /etc/systemd/system/greetd.service.d
cat <<EOF > /etc/systemd/system/greetd.service.d/vconsole-font.conf
[Unit]
After=systemd-vconsole-setup.service

[Service]
ExecStartPre=-/usr/bin/setfont -C /dev/tty1 ${CONSOLE_FONT}
EOF

systemctl daemon-reload

echo "==> [2/3] 修复合盖休眠睡死（切换 NVIDIA 为用户态 VT 切换挂起方案）"
cat <<'EOF' > /etc/modprobe.d/nvidia-pm.conf
# Preserve VRAM in /var/tmp and use nvidia-suspend/resume services (VT switch before suspend)
options nvidia NVreg_PreserveVideoMemoryAllocations=1 NVreg_TemporaryFilePath=/var/tmp NVreg_UseKernelSuspendNotifiers=0
EOF

systemctl enable nvidia-suspend.service nvidia-resume.service nvidia-hibernate.service

echo "==> [3/3] 校验已写入的配置"
echo "--- /etc/modprobe.d/nvidia-pm.conf ---"
cat /etc/modprobe.d/nvidia-pm.conf
echo "--- /etc/systemd/system/greetd.service.d/vconsole-font.conf ---"
cat /etc/systemd/system/greetd.service.d/vconsole-font.conf
echo "--- GRUB 默认内核参数 ---"
grubby --info=DEFAULT | grep -E '^(kernel|args)='
echo ""
echo "全部写入完成！请重启电脑后核对："
echo "  1. 开机 greetd (tuigreet) 是否全屏正常缩放；"
echo "  2. 终端执行 grep -E 'UseKernelSuspendNotifiers|PreserveVideoMemoryAllocations' /proc/driver/nvidia/params"
echo "     确认 UseKernelSuspendNotifiers 为 0、PreserveVideoMemoryAllocations 为 1，再测试合盖休眠唤醒。"
