#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"; cd "$ROOT"
./scripts/build_macos.sh
rm -rf dist && mkdir -p dist
cp -R build-macos/ShockScene.app dist/
# Preserve resource forks and bundle metadata.
ditto -c -k --sequesterRsrc --keepParent dist/ShockScene.app dist/ShockScene-macOS.zip
shasum -a 256 dist/ShockScene-macOS.zip > dist/ShockScene-macOS.zip.sha256
/usr/bin/du -sh dist/ShockScene.app dist/ShockScene-macOS.zip
printf 'Package: %s\n' "$ROOT/dist/ShockScene-macOS.zip"
