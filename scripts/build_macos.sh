#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"; cd "$ROOT"
command -v xcrun >/dev/null || { echo "Xcode Command Line Tools required: xcode-select --install" >&2; exit 2; }
command -v brew >/dev/null || { echo "Homebrew required: https://brew.sh" >&2; exit 2; }
for p in cmake ninja pkg-config sdl2 libopenmpt; do brew list --versions "$p" >/dev/null 2>&1 || brew install "$p"; done
if [[ ! -f assets/music.s3m ]]; then
  echo "assets/music.s3m absent; attempting Starshine fetch..."
  python3 assets/fetch_starshine.py || echo "Fetch unavailable; visual-only build will still be produced."
fi
./scripts/make_macos_icon.sh
ARCHS="${SHOCKSCENE_ARCHS:-$(uname -m)}"
# Homebrew bottles are built against the current supported macOS SDK baseline.
# Do not claim an older deployment target than the dylibs we actually link.
# By default, target the running macOS version. Advanced release builders may
# override this only when all dependency binaries support that lower target.
HOST_MACOS="$(sw_vers -productVersion)"
DEPLOY="${SHOCKSCENE_DEPLOYMENT_TARGET:-${HOST_MACOS}}"
echo "macOS deployment target: $DEPLOY"
rm -rf build-macos
cmake -S . -B build-macos -G Ninja -DCMAKE_BUILD_TYPE=Release \
  -DCMAKE_OSX_DEPLOYMENT_TARGET="$DEPLOY" -DCMAKE_OSX_ARCHITECTURES="$ARCHS" \
  -DCMAKE_EXPORT_COMPILE_COMMANDS=ON
cmake --build build-macos --parallel
ctest --test-dir build-macos --output-on-failure
APP="build-macos/ShockScene.app"; [[ -d "$APP" ]] || { echo "Missing $APP" >&2; exit 3; }
./scripts/bundle_macos_deps.sh "$APP"
shopt -s nullglob
for lib in "$APP"/Contents/Frameworks/*; do [[ -f "$lib" ]] && codesign --force --sign - "$lib"; done
codesign --force --sign - "$APP"
codesign --verify --deep --strict --verbose=2 "$APP"
spctl --assess --type execute --verbose=2 "$APP" || echo "Gatekeeper assessment is expected to reject ad-hoc unsigned distribution builds."
echo "Built: $ROOT/$APP"
