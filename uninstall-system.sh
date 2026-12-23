#!/usr/bin/env bash
# DeepSeek Harness Deepin/Linux bundle - system-wide uninstaller.
set -euo pipefail

PREFIX="${DSH_SYSTEM_PREFIX:-/opt/deepseek-harness}"
BIN_DIR="${DSH_SYSTEM_BIN_DIR:-/usr/local/bin}"
DESKTOP_DIR="${DSH_SYSTEM_DESKTOP_DIR:-/usr/share/applications}"
ICON_DIR="${DSH_SYSTEM_ICON_DIR:-/usr/share/icons/hicolor/scalable/apps}"
DESKTOP_FILE="$DESKTOP_DIR/deepseek-harness.desktop"
ICON_FILE="$ICON_DIR/deepseek-harness.svg"
MARKER="$PREFIX/.dsh-bundle-marker"

if [[ $EUID -eq 0 ]]; then
  SUDO=""
else
  if ! command -v sudo >/dev/null 2>&1; then
    echo "错误：系统级卸载需要 sudo，但当前系统没有 sudo。" >&2
    exit 1
  fi
  SUDO="sudo"
  echo "系统级卸载需要管理员权限，请输入本机用户密码。"
  $SUDO -v
fi

if ! $SUDO test -f "$MARKER"; then
  echo "未检测到本安装包创建的系统级 DeepSeek Harness：$PREFIX" >&2
  exit 1
fi

echo "将删除："
echo "  $BIN_DIR/dsh"
echo "  $BIN_DIR/deepseek-harness"
echo "  $DESKTOP_FILE"
echo "  $ICON_FILE"
echo "  $PREFIX"
echo
echo "不会删除 ~/.dsh 中的会话、配置、凭据和插件数据。"
if [[ "${DSH_UNINSTALL_YES:-0}" != "1" ]]; then
  read -r -p "确认卸载请输入 yes: " CONFIRM
  if [[ "$CONFIRM" != "yes" ]]; then
    echo "已取消。"
    exit 0
  fi
fi

$SUDO rm -f "$BIN_DIR/dsh" "$BIN_DIR/deepseek-harness" "$DESKTOP_FILE" "$ICON_FILE"
$SUDO rm -rf -- "$PREFIX"
if command -v update-desktop-database >/dev/null 2>&1; then
  $SUDO update-desktop-database "$DESKTOP_DIR" >/dev/null 2>&1 || true
fi
echo "系统级 DeepSeek Harness 已卸载。"
