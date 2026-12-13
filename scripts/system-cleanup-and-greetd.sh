#!/usr/bin/env bash
set -euo pipefail

if [[ ${EUID} -ne 0 ]]; then
  echo "错误：需要 root 权限，请运行："
  echo "  sudo bash $0"
  exit 1
fi

echo "==> [1/6] 配置 Niri 的 NVIDIA 显存缓冲池限制 (GLVidHeapReuseRatio=0)"
mkdir -p /etc/nvidia/nvidia-application-profiles-rc.d
cat <<'EOF' > /etc/nvidia/nvidia-application-profiles-rc.d/50-limit-free-buffer-pool-in-wayland-compositors.json
{
    "rules": [
        {
            "pattern": {
                "feature": "procname",
                "matches": "niri"
            },
            "profile": "Limit Free Buffer Pool On Wayland Compositors"
        }
    ],
    "profiles": [
        {
            "name": "Limit Free Buffer Pool On Wayland Compositors",
            "settings": [
                {
                    "key": "GLVidHeapReuseRatio",
                    "value": 0
                }
            ]
        }
    ]
}
EOF

echo "==> [2/6] 限制 systemd coredump 空间上限 (100M) 并清理旧转储"
mkdir -p /etc/systemd/coredump.conf.d
cat <<'EOF' > /etc/systemd/coredump.conf.d/99-limit.conf
[Coredump]
MaxUse=100M
EOF
rm -f /var/lib/systemd/coredump/*

echo "==> [3/6] 清理 DNF5 与 PackageKit 系统缓存"
dnf5 clean all || true
rm -rf /var/cache/PackageKit/*

echo "==> [4/6] 安装 32px 高分屏控制台字体并修复 greetd (tuigreet) 缩放"
dnf5 install -y terminus-fonts-console || true

CONSOLE_FONT="latarcyrheb-sun32"
if [[ -f /usr/lib/kbd/consolefonts/ter-132n.psf.gz ]]; then
  CONSOLE_FONT="ter-132n"
fi

cat <<EOF > /etc/vconsole.conf
KEYMAP="us"
FONT="${CONSOLE_FONT}"
EOF

cat <<'EOF' > /etc/greetd/config.toml
[terminal]
vt = 1

[default_session]
command = "tuigreet --time --remember --cmd niri-session"
user = "greetd"
EOF

mkdir -p /etc/systemd/system/greetd.service.d
cat <<EOF > /etc/systemd/system/greetd.service.d/vconsole-font.conf
[Service]
ExecStartPre=-/usr/bin/setfont -C /dev/tty1 ${CONSOLE_FONT}
EOF

systemctl daemon-reload
systemctl restart systemd-vconsole-setup || true

echo "==> [5/6] 解除 gnome-shell 的 protected.d 锁定并卸载 GNOME 桌面相关包"
PROTECTED_FILE="/etc/dnf/protected.d/fedora-workstation.conf"
if [[ -f "${PROTECTED_FILE}" ]] && grep -qx 'gnome-shell' "${PROTECTED_FILE}"; then
  cp -a "${PROTECTED_FILE}" "/etc/dnf/fedora-workstation.protected.bak"
  grep -vx 'gnome-shell' "/etc/dnf/fedora-workstation.protected.bak" > "${PROTECTED_FILE}"
fi

systemctl disable gdm.service 2>/dev/null || true

GNOME_PKGS=(
  gdm
  gnome-shell
  gnome-shell-common
  gnome-shell-extension-appindicator
  gnome-shell-extension-background-logo
  gnome-session
  gnome-session-wayland-session
  gnome-control-center
  gnome-control-center-filesystem
  gnome-settings-daemon
  mutter
  mutter-common
  gnome-backgrounds
  f45-backgrounds-gnome
  f45-backgrounds-gnome-time-of-day
  desktop-backgrounds-gnome
  gnome-online-accounts
  gnome-online-accounts-libs
  gnome-system-monitor
  gnome-text-editor
  gnome-disk-utility
  gnome-calculator
  gnome-bluetooth
  gnome-bluetooth-libs
  localsearch
  tinysparql
  PackageKit
  PackageKit-command-not-found
  PackageKit-glib
  PackageKit-gstreamer-plugin
  PackageKit-gtk3-module
)

# 只删除已安装的包，保留 Niri 录屏/文件选择器依赖的 xdg-desktop-portal-gnome
INSTALLED_TO_REMOVE=()
for pkg in "${GNOME_PKGS[@]}"; do
  if rpm -q "${pkg}" >/dev/null 2>&1; then
    INSTALLED_TO_REMOVE+=("${pkg}")
  fi
done

if (( ${#INSTALLED_TO_REMOVE[@]} > 0 )); then
  dnf5 remove -y "${INSTALLED_TO_REMOVE[@]}"
else
  echo "没有检测到需要移除的 GNOME 包。"
fi

echo "==> [6/6] 校验关键组件是否完整"
rpm -q niri greetd tuigreet xdg-desktop-portal-gnome
echo "完成！重启后即可看到 greetd (tuigreet) 使用 ${CONSOLE_FONT} (2x 高清字体) 且 NVIDIA Niri 显存池配置生效。"
