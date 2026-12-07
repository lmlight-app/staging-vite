#!/bin/bash
set -e

STAGING_DIR="$(cd "$(dirname "$0")" && pwd)"
DIST_DIR="${STAGING_DIR}/../dist_vite"

if [ ! -d "$DIST_DIR" ]; then
  echo "Error: dist_vite not found at $DIST_DIR"
  exit 1
fi

echo "Promoting staging-vite → dist_vite"

for f in "$DIST_DIR/scripts/"*; do
  [ -f "$f" ] || continue
  [ -e "$STAGING_DIR/scripts/$(basename "$f")" ] || echo "[WARN] dist_vite/scripts/$(basename "$f") has no copy in staging-vite (staging-vite is the source; bring it over)"
done

cp "$STAGING_DIR/scripts/"*.sh  "$DIST_DIR/scripts/" 2>/dev/null || true
cp "$STAGING_DIR/scripts/"*.ps1 "$DIST_DIR/scripts/" 2>/dev/null || true
cp "$STAGING_DIR/scripts/"*.yml "$DIST_DIR/scripts/" 2>/dev/null || true
cp "$STAGING_DIR/scripts/"*.example "$DIST_DIR/scripts/" 2>/dev/null || true

cd "$DIST_DIR/scripts"
for f in *.sh *.ps1 *.yml *.example; do
  [ -f "$f" ] || continue
  sed -i '' 's|lmlight-app/staging-vite|lmlight-app/dist_vite|g' "$f"
  sed -i '' 's|https://github.com/lmlight-app/dist_vite/releases/latest/download|https://pub-a2cab4360f1748cab5ae1c0f12cddc0a.r2.dev/vite-latest|g' "$f"
  sed -i '' 's|https://github.com/lmlight-app/dist_vite/releases/download/pgvector-latest|https://pub-a2cab4360f1748cab5ae1c0f12cddc0a.r2.dev/vite-latest|g' "$f"
  sed -i '' 's|VERSION_BASE_URL="https://github.com/lmlight-app/dist_vite/releases/download/"|VERSION_BASE_URL="https://pub-a2cab4360f1748cab5ae1c0f12cddc0a.r2.dev/vite-"|' "$f"
  sed -i '' '/^# BEGIN staging-only$/,/^# END staging-only$/d' "$f"
  sed -i '' 's|https://raw.githubusercontent.com/lmlight-app/dist_vite/main/scripts/|https://pub-a2cab4360f1748cab5ae1c0f12cddc0a.r2.dev/vite-scripts/|g' "$f"
done

IW="$DIST_DIR/scripts/install-windows.ps1"
if [ -f "$IW" ]; then
  sed -i '' \
    's|"https://github.com/lmlight-app/dist_vite/releases/latest/download"|"https://pub-a2cab4360f1748cab5ae1c0f12cddc0a.r2.dev/vite-latest"|' \
    "$IW"
  sed -i '' \
    's|https://raw.githubusercontent.com/lmlight-app/dist_vite/main/scripts/install-windows.ps1|https://pub-a2cab4360f1748cab5ae1c0f12cddc0a.r2.dev/vite-scripts/install-windows.ps1|g' \
    "$IW"
fi

echo "Done. Review changes in $DIST_DIR and commit."
