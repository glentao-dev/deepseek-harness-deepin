#!/usr/bin/env bash
# DeepSeek Harness Deepin/Linux bundle - system-wide installer (needs sudo).
set -euo pipefail

BUNDLE_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
VERSION="$(cat "$BUNDLE_DIR/VERSION" 2>/dev/null || echo unknown)"
RUNTIME_SRC="$BUNDLE_DIR/payload/runtime"
PREFIX="${DSH_SYSTEM_PREFIX:-/opt/deepseek-harness}"
BIN_DIR="${DSH_SYSTEM_BIN_DIR:-/usr/local/bin}"
DESKTOP_DIR="${DSH_SYSTEM_DESKTOP_DIR:-/usr/share/applications}"
ICON_DIR="${DSH_SYSTEM_ICON_DIR:-/usr/share/icons/hicolor/scalable/apps}"
ICON_FILE="$ICON_DIR/deepseek-harness.svg"
DESKTOP_FILE="$DESKTOP_DIR/deepseek-harness.desktop"
MARKER="$PREFIX/.dsh-bundle-marker"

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

if [[ $EUID -eq 0 ]]; then
  SUDO=""
else
  if ! command -v sudo >/dev/null 2>&1; then
    echo "错误：系统级安装需要 sudo，但当前系统没有 sudo。" >&2
    exit 1
  fi
  SUDO="sudo"
  echo "系统级安装需要管理员权限，请输入本机用户密码。"
  $SUDO -v
fi

echo "DeepSeek Harness 系统级安装开始：v$VERSION"
echo "运行时目录：$PREFIX"
echo "命令目录：$BIN_DIR"

if $SUDO test -d "$PREFIX" && $SUDO test -n "$($SUDO ls -A "$PREFIX" 2>/dev/null)" && ! $SUDO test -f "$MARKER"; then
  echo "错误：目标目录已有内容且不是本安装包创建的：$PREFIX" >&2
  echo "请设置 DSH_SYSTEM_PREFIX 指向空目录，或先备份/移走原目录。" >&2
  exit 1
fi

$SUDO mkdir -p "$PREFIX" "$BIN_DIR" "$DESKTOP_DIR" "$ICON_DIR"
if $SUDO test -f "$MARKER" && $SUDO test -x "$PREFIX/node/bin/node" && $SUDO test -e "$PREFIX/node_modules/.bin/dsh"; then
  echo "检测到已有运行时，跳过复制。"
else
  $SUDO cp -a --no-preserve=timestamps "$RUNTIME_SRC/." "$PREFIX/"
fi
printf 'DeepSeek Harness bundle v%s\ninstalled_at=%s\ninstall_type=system\n' \
  "$VERSION" "$(date -Is 2>/dev/null || true)" | $SUDO tee "$MARKER" >/dev/null

TMP_BIN="$(mktemp -d)"
trap 'rm -rf -- "$TMP_BIN"' EXIT
sed "s|@PREFIX@|$PREFIX|g" "$BUNDLE_DIR/scripts/dsh-cli.sh.in" > "$TMP_BIN/dsh"
sed "s|@PREFIX@|$PREFIX|g" "$BUNDLE_DIR/scripts/launcher.sh.in" > "$TMP_BIN/deepseek-harness"
sed -e "s|@BINDIR@|$BIN_DIR|g" -e "s|@ICON@|deepseek-harness|g" \
  "$BUNDLE_DIR/scripts/deepseek-harness.desktop.in" > "$TMP_BIN/deepseek-harness.desktop"
$SUDO install -m 0755 "$TMP_BIN/dsh" "$BIN_DIR/dsh"
$SUDO install -m 0755 "$TMP_BIN/deepseek-harness" "$BIN_DIR/deepseek-harness"
$SUDO install -m 0644 "$TMP_BIN/deepseek-harness.desktop" "$DESKTOP_FILE"
$SUDO install -m 0644 "$BUNDLE_DIR/assets/deepseek-harness.svg" "$ICON_FILE"

if command -v update-desktop-database >/dev/null 2>&1; then
  $SUDO update-desktop-database "$DESKTOP_DIR" >/dev/null 2>&1 || true
fi
if command -v gtk-update-icon-cache >/dev/null 2>&1; then
  $SUDO gtk-update-icon-cache -f -t "$(dirname -- "$(dirname -- "$ICON_DIR")")" >/dev/null 2>&1 || true
fi

echo
echo "系统级安装完成。"
echo "CLI 验证："
"$BIN_DIR/dsh" --version || true
echo
echo "启动方式："
echo "  1. 在 deepin 应用菜单搜索 DeepSeek Harness"
echo "  2. 或执行命令：deepseek-harness"
echo "  3. 或终端执行：dsh web"
echo
echo "首次使用：在 Web UI 的 设置 → 模型 中填写自己的 API Key。用户数据位于 ~/.dsh。"
