#!/usr/bin/env bash
set -euo pipefail

THEME_NAME="congmiao-cyber"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DEST="${HOME}/.local/share/fcitx5/themes/${THEME_NAME}"
APPLY_CFG=0

for arg in "$@"; do
  case "$arg" in
    --system)
      if [[ $EUID -ne 0 ]]; then
        echo "请使用 sudo 运行 --system 安装。"
        exit 1
      fi
      DEST="/usr/share/fcitx5/themes/${THEME_NAME}"
      ;;
    --apply)
      APPLY_CFG=1
      ;;
  esac
done

mkdir -p "$(dirname "${DEST}")"
rm -rf "${DEST}"
cp -a "${SCRIPT_DIR}" "${DEST}"
echo "已安装葱喵 Fcitx5 主题到: ${DEST}"

if [[ "${APPLY_CFG}" -eq 1 ]]; then
  CFG="${HOME}/.config/fcitx5/conf/classicui.conf"
  mkdir -p "$(dirname "${CFG}")"
  if [[ -f "${CFG}" ]]; then
    cp "${CFG}" "${CFG}.bak.congmiao"
  fi
  touch "${CFG}"
  for key in Theme DarkTheme; do
    if grep -q "^${key}=" "${CFG}"; then
      sed -i "s|^${key}=.*|${key}=${THEME_NAME}|" "${CFG}"
    else
      echo "${key}=${THEME_NAME}" >> "${CFG}"
    fi
  done
  echo "已更新 ${CFG}（原配置已备份为 classicui.conf.bak.congmiao）。"
  if command -v fcitx5-remote >/dev/null 2>&1; then
    fcitx5-remote -r || true
  fi
fi

echo "你也可以在「Fcitx5 配置 -> 附加组件 -> 经典用户界面 -> 主题」中选择 Congmiao Cyber。"
