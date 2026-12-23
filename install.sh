#!/usr/bin/env bash
# DeepSeek Harness Deepin/Linux bundle - user-level installer (no sudo).
set -euo pipefail

BUNDLE_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
VERSION="$(cat "$BUNDLE_DIR/VERSION" 2>/dev/null || echo unknown)"
RUNTIME_SRC="$BUNDLE_DIR/payload/runtime"
PREFIX="${DSH_INSTALL_PREFIX:-$HOME/.local/share/deepseek-harness}"
BIN_DIR="${DSH_BIN_DIR:-$HOME/.local/bin}"
DATA_HOME="${XDG_DATA_HOME:-$HOME/.local/share}"
DESKTOP_DIR="${DSH_DESKTOP_DIR:-$DATA_HOME/applications}"
ICON_DIR="${DSH_ICON_DIR:-$DATA_HOME/icons/hicolor/scalable/apps}"
ICON_FILE="$ICON_DIR/deepseek-harness.svg"
DESKTOP_FILE="$DESKTOP_DIR/deepseek-harness.desktop"
MARKER="$PREFIX/.dsh-bundle-marker"

echo "DeepSeek Harness 用户级安装开始：v$VERSION"
echo "运行时目录：$PREFIX"
echo "命令目录：$BIN_DIR"

if [[ "$(uname -s)" != "Linux" ]]; then
  echo "错误：此安装包只支持 Linux。" >&2
  exit 1
fi

if [[ "$(uname -m)" != "x86_64" ]]; then
  echo "错误：此安装包为 x86_64 架构，当前架构是 $(uname -m)。" >&2
  exit 1
fi

if [[ ! -x "$RUNTIME_SRC/node/bin/node" || ! -e "$RUNTIME_SRC/node_modules/.bin/dsh" ]]; then
  echo "错误：运行时不完整，找不到 $RUNTIME_SRC/node/bin/node 或 node_modules/.bin/dsh" >&2
  exit 1
fi

if [[ -e "$PREFIX" && -n "$(ls -A "$PREFIX" 2>/dev/null || true)" && ! -f "$MARKER" ]]; then
  echo "错误：目标目录已有内容且不是本安装包创建的：$PREFIX" >&2
  echo "请设置 DSH_INSTALL_PREFIX 指向空目录，或先备份/移走原目录。" >&2
  exit 1
fi

mkdir -p "$PREFIX" "$BIN_DIR" "$DESKTOP_DIR" "$ICON_DIR"

if [[ -f "$MARKER" && -x "$PREFIX/node/bin/node" && -e "$PREFIX/node_modules/.bin/dsh" ]]; then
  echo "检测到已有运行时，跳过复制。"
else
  cp -a --no-preserve=timestamps "$RUNTIME_SRC/." "$PREFIX/"
fi
printf 'DeepSeek Harness bundle v%s\ninstalled_at=%s\ninstall_type=user\n' \
  "$VERSION" "$(date -Is 2>/dev/null || true)" > "$MARKER"

sed "s|@PREFIX@|$PREFIX|g" "$BUNDLE_DIR/scripts/dsh-cli.sh.in" > "$BIN_DIR/dsh"
sed "s|@PREFIX@|$PREFIX|g" "$BUNDLE_DIR/scripts/launcher.sh.in" > "$BIN_DIR/deepseek-harness"
chmod 0755 "$BIN_DIR/dsh" "$BIN_DIR/deepseek-harness"

cp -a "$BUNDLE_DIR/assets/deepseek-harness.svg" "$ICON_FILE"
sed -e "s|@BINDIR@|$BIN_DIR|g" -e "s|@ICON@|deepseek-harness|g" \
  "$BUNDLE_DIR/scripts/deepseek-harness.desktop.in" > "$DESKTOP_FILE"
chmod 0644 "$DESKTOP_FILE"

if command -v update-desktop-database >/dev/null 2>&1; then
  update-desktop-database "$DESKTOP_DIR" >/dev/null 2>&1 || true
fi

echo
echo "安装完成。"
echo "CLI 验证："
"$BIN_DIR/dsh" --version || true
echo
echo "启动方式："
echo "  1. 在 deepin 应用菜单搜索 DeepSeek Harness"
echo "  2. 或执行命令：$BIN_DIR/deepseek-harness"
echo "  3. 或终端执行：dsh web（若提示找不到命令，请确认 $BIN_DIR 在 PATH 中）"
echo
echo "首次使用：在 Web UI 的 设置 → 模型 中填写自己的 API Key。用户数据位于 ~/.dsh。"
