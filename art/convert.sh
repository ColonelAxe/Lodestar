#!/bin/sh
# Turns art/png/*.png into game textures. Needs hemtt on the PATH, or set HEMTT.
cd "$(dirname "$0")/.." || exit 1
mkdir -p addons/main/ui
for f in art/png/*.png; do out="addons/main/ui/$(basename "$f" .png).paa"; rm -f "$out"; "${HEMTT:-hemtt}" utils paa convert "$f" "$out" >/dev/null 2>&1 || echo "failed: $f"; done
