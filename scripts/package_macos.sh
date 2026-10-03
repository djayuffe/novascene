#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"; cd "$ROOT"
./scripts/build_macos.sh
rm -rf dist && mkdir -p dist
cp -R build-macos/NovaScene.app dist/
# Preserve resource forks and bundle metadata.
ditto -c -k --sequesterRsrc --keepParent dist/NovaScene.app dist/NovaScene-macOS.zip
shasum -a 256 dist/NovaScene-macOS.zip > dist/NovaScene-macOS.zip.sha256
/usr/bin/du -sh dist/NovaScene.app dist/NovaScene-macOS.zip
printf 'Package: %s\n' "$ROOT/dist/NovaScene-macOS.zip"
