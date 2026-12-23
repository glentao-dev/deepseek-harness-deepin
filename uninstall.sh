#!/usr/bin/env bash
# DeepSeek Harness Deepin/Linux bundle - user-level uninstaller.
set -euo pipefail

PREFIX="${DSH_INSTALL_PREFIX:-$HOME/.local/share/deepseek-harness}"
BIN_DIR="${DSH_BIN_DIR:-$HOME/.local/bin}"
DATA_HOME="${XDG_DATA_HOME:-$HOME/.local/share}"
DESKTOP_DIR="${DSH_DESKTOP_DIR:-$DATA_HOME/applications}"
ICON_DIR="${DSH_ICON_DIR:-$DATA_HOME/icons/hicolor/scalable/apps}"
DESKTOP_FILE="$DESKTOP_DIR/deepseek-harness.desktop"
ICON_FILE="$ICON_DIR/deepseek-harness.svg"
MARKER="$PREFIX/.dsh-bundle-marker"

if [[ ! -f "$MARKER" ]]; then
  echo "未检测到本安装包创建的用户级 DeepSeek Harness：$PREFIX" >&2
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

rm -f "$BIN_DIR/dsh" "$BIN_DIR/deepseek-harness" "$DESKTOP_FILE" "$ICON_FILE"
rm -rf -- "$PREFIX"
if command -v update-desktop-database >/dev/null 2>&1; then
  update-desktop-database "$DESKTOP_DIR" >/dev/null 2>&1 || true
fi
echo "用户级 DeepSeek Harness 已卸载。"
