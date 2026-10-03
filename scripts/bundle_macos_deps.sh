#!/usr/bin/env bash
set -euo pipefail
APP="${1:?usage: bundle_macos_deps.sh path/to/ShockScene.app}"
BIN="$APP/Contents/MacOS/ShockScene"; FW="$APP/Contents/Frameworks"
mkdir -p "$FW"; [[ -x "$BIN" ]] || { echo "Missing executable: $BIN" >&2; exit 2; }
shopt -s nullglob
is_system() { [[ "$1" == /System/Library/* || "$1" == /usr/lib/* || "$1" == @* ]]; }
copy_dep() {
  local dep="$1" base dst
  is_system "$dep" && return 0; [[ -f "$dep" ]] || return 0
  base="$(basename "$dep")"; dst="$FW/$base"
  if [[ ! -f "$dst" ]]; then cp -L "$dep" "$dst"; chmod u+w "$dst"; install_name_tool -id "@rpath/$base" "$dst" || true; fi
}
scan_one() { local obj="$1" dep; while IFS= read -r dep; do copy_dep "$dep"; done < <(otool -L "$obj" | tail -n +2 | awk '{print $1}'); }
scan_one "$BIN"
for _ in {1..8}; do
  libs=("$FW"/*); before=${#libs[@]}
  for lib in "${libs[@]}"; do [[ -f "$lib" ]] && scan_one "$lib"; done
  libs=("$FW"/*); after=${#libs[@]}; [[ "$before" == "$after" ]] && break
done
rewrite_one() {
  local obj="$1" dep base
  while IFS= read -r dep; do
    is_system "$dep" && continue; base="$(basename "$dep")"
    [[ -f "$FW/$base" ]] && install_name_tool -change "$dep" "@rpath/$base" "$obj"
  done < <(otool -L "$obj" | tail -n +2 | awk '{print $1}')
}
rewrite_one "$BIN"; libs=("$FW"/*); for lib in "${libs[@]}"; do [[ -f "$lib" ]] && rewrite_one "$lib"; done
printf 'Bundled libraries:\n'; printf '%s\n' "${libs[@]}"
