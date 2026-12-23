#!/usr/bin/env bash
# Build DeepSeek Harness Deepin/Linux offline bundle, .deb and SHA256SUMS.
set -euo pipefail

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
VERSION="${DSH_VERSION:-$(cat "$ROOT/VERSION")}"
NODE_VERSION="${NODE_VERSION:-24.24.0}"
DEB_VERSION="$(printf '%s' "$VERSION" | tr '-' '~')"
BUNDLE_NAME="deepseek-harness-deepin-$VERSION"
DIST="$ROOT/dist"
BUILD="$ROOT/build"
BUNDLE="$DIST/$BUNDLE_NAME"
RUNTIME="$BUNDLE/payload/runtime"
TARBALL="$DIST/$BUNDLE_NAME-linux-x64.tar.gz"
DEB="$DIST/deepseek-harness-deepin_${DEB_VERSION}_amd64.deb"

mkdir -p "$DIST" "$BUILD"
rm -rf -- "$BUNDLE" "$BUILD/deb-root"
mkdir -p "$BUNDLE"

echo "==> Staging bundle files"
cp -a "$ROOT/README.md" "$ROOT/LICENSE" "$ROOT/VERSION" "$ROOT/manifest.txt" \
  "$ROOT/install.sh" "$ROOT/install-system.sh" \
  "$ROOT/uninstall.sh" "$ROOT/uninstall-system.sh" \
  "$ROOT/assets" "$ROOT/scripts" "$ROOT/packaging" "$BUNDLE/"
chmod 0755 "$BUNDLE"/install*.sh "$BUNDLE"/uninstall*.sh

echo "==> Staging runtime (Node $NODE_VERSION + @deepseek-ai/dsh@$VERSION)"
mkdir -p "$RUNTIME"
if [[ -n "${DSH_RUNTIME_CACHE:-}" ]]; then
  CACHE="$DSH_RUNTIME_CACHE"
  if [[ ! -x "$CACHE/node/bin/node" || ! -e "$CACHE/node_modules/.bin/dsh" ]]; then
    echo "错误：DSH_RUNTIME_CACHE 不完整：$CACHE" >&2
    exit 1
  fi
  CACHED_VERSION="$("$CACHE/node/bin/node" -p "require('$CACHE/node_modules/@deepseek-ai/dsh/package.json').version" 2>/dev/null || true)"
  if [[ "$CACHED_VERSION" != "$VERSION" ]]; then
    echo "错误：缓存中的 dsh 版本是 '$CACHED_VERSION'，与目标版本 '$VERSION' 不一致" >&2
    exit 1
  fi
  cp -a "$CACHE/node" "$RUNTIME/node"
  cp -a "$CACHE/node_modules" "$RUNTIME/node_modules"
  cp -a "$CACHE/package.json" "$CACHE/package-lock.json" "$RUNTIME/" 2>/dev/null || true
else
  NODE_TARBALL="node-v$NODE_VERSION-linux-x64.tar.xz"
  NODE_URL="https://nodejs.org/dist/v$NODE_VERSION/$NODE_TARBALL"
  if [[ ! -f "$BUILD/$NODE_TARBALL" ]]; then
    echo "    下载 $NODE_URL"
    curl -fL --retry 3 -o "$BUILD/$NODE_TARBALL" "$NODE_URL"
  fi
  mkdir -p "$RUNTIME/node"
  tar -xJf "$BUILD/$NODE_TARBALL" -C "$RUNTIME/node" --strip-components=1
  export PATH="$RUNTIME/node/bin:$PATH"
  cat > "$RUNTIME/package.json" <<JSON
{
  "name": "deepseek-harness-deepin-runtime",
  "private": true,
  "dependencies": {
    "@deepseek-ai/dsh": "$VERSION"
  }
}
JSON
  (
    cd "$RUNTIME"
    npm install --omit=dev --no-audit --no-fund
  )
fi

INSTALLED_DSH_VERSION="$("$RUNTIME/node/bin/node" -p "require('$RUNTIME/node_modules/@deepseek-ai/dsh/package.json').version")"
if [[ "$INSTALLED_DSH_VERSION" != "$VERSION" ]]; then
  echo "错误：运行时 dsh 版本 '$INSTALLED_DSH_VERSION' 与目标 '$VERSION' 不一致" >&2
  exit 1
fi
echo "    dsh $INSTALLED_DSH_VERSION, node $("$RUNTIME/node/bin/node" --version)"

echo "==> Building tarball"
tar -czf "$TARBALL" -C "$DIST" "$BUNDLE_NAME"

echo "==> Building .deb"
DEBROOT="$BUILD/deb-root"
mkdir -p \
  "$DEBROOT/DEBIAN" \
  "$DEBROOT/opt/deepseek-harness" \
  "$DEBROOT/usr/local/bin" \
  "$DEBROOT/usr/share/applications" \
  "$DEBROOT/usr/share/icons/hicolor/scalable/apps" \
  "$DEBROOT/usr/share/doc/deepseek-harness-deepin"

cp -a "$RUNTIME/." "$DEBROOT/opt/deepseek-harness/"
printf 'DeepSeek Harness bundle v%s\ninstall_type=deb\n' "$VERSION" \
  > "$DEBROOT/opt/deepseek-harness/.dsh-bundle-marker"

sed "s|@PREFIX@|/opt/deepseek-harness|g" "$ROOT/scripts/launcher.sh.in" > "$DEBROOT/usr/local/bin/deepseek-harness"
sed "s|@PREFIX@|/opt/deepseek-harness|g" "$ROOT/scripts/dsh-cli.sh.in" > "$DEBROOT/usr/local/bin/dsh"
chmod 0755 "$DEBROOT/usr/local/bin/deepseek-harness" "$DEBROOT/usr/local/bin/dsh"

sed -e "s|@BINDIR@|/usr/local/bin|g" -e "s|@ICON@|deepseek-harness|g" \
  "$ROOT/scripts/deepseek-harness.desktop.in" \
  > "$DEBROOT/usr/share/applications/deepseek-harness.desktop"
chmod 0644 "$DEBROOT/usr/share/applications/deepseek-harness.desktop"
install -m 0644 "$ROOT/assets/deepseek-harness.svg" \
  "$DEBROOT/usr/share/icons/hicolor/scalable/apps/deepseek-harness.svg"

install -m 0644 "$ROOT/README.md" "$DEBROOT/usr/share/doc/deepseek-harness-deepin/README.md"
install -m 0644 "$ROOT/LICENSE" "$DEBROOT/usr/share/doc/deepseek-harness-deepin/LICENSE"
cat > "$DEBROOT/usr/share/doc/deepseek-harness-deepin/copyright" <<EOF
Format: https://www.debian.org/doc/packaging-manuals/copyright-format/1.0/
Upstream-Name: DeepSeek Harness
Upstream-Contact: https://github.com/deepseek-ai/deepseek-harness
Source: https://registry.npmjs.org/@deepseek-ai/dsh

Files: *
Copyright: 2026 DeepSeek
License: MIT

Files: packaging*
Copyright: 2026 glentao-dev
License: MIT
EOF
{
  echo "deepseek-harness-deepin ($DEB_VERSION) unstable; urgency=medium"
  echo
  echo "  * Initial release: Node.js $NODE_VERSION + @deepseek-ai/dsh $VERSION."
  echo "  * Deepin/Linux desktop launcher and dsh CLI."
  echo
  echo " -- glentao-dev <glentao-dev@users.noreply.github.com>  $(date -R)"
} | gzip -9n > "$DEBROOT/usr/share/doc/deepseek-harness-deepin/changelog.gz"

for f in control postinst prerm postrm; do
  cp "$ROOT/packaging/deb/DEBIAN/$f" "$DEBROOT/DEBIAN/$f"
done
chmod 0644 "$DEBROOT/DEBIAN/control"
chmod 0755 "$DEBROOT/DEBIAN/postinst" "$DEBROOT/DEBIAN/prerm" "$DEBROOT/DEBIAN/postrm"
INSTALLED_SIZE="$(du -sk --exclude=DEBIAN "$DEBROOT" | cut -f1)"
sed -i -e "s|@VERSION@|$DEB_VERSION|g" -e "s|@INSTALLED_SIZE@|$INSTALLED_SIZE|g" \
  "$DEBROOT/DEBIAN/control"
dpkg-deb -Zxz -z3 --root-owner-group --build "$DEBROOT" "$DEB"

echo "==> Checksums"
( cd "$DIST" && sha256sum "$(basename "$TARBALL")" "$(basename "$DEB")" > SHA256SUMS )

echo
echo "Done:"
ls -lh "$TARBALL" "$DEB" "$DIST/SHA256SUMS"
