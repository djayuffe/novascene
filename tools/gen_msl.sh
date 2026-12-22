#!/usr/bin/env bash
# Regenerates metal/generated/*.metal from shaders/. Needs glslangValidator and spirv-cross
# (brew install glslang spirv-cross / apt install glslang-tools spirv-cross).
#   tools/gen_msl.sh           write
#   tools/gen_msl.sh --check   validate every shader for OpenGL and Metal, fail if the files are stale
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"; S="$ROOT/shaders"; OUT="$ROOT/metal/generated"; T="$(mktemp -d)"; trap 'rm -rf "$T"' EXIT
[[ "${1:-}" == "--check" ]] && { CHECK=1; DST="$T/out"; } || { CHECK=0; DST="$OUT"; }
mkdir -p "$DST"
VK=$'#version 450\n#define LOC(n) layout(location=n)\n#define BLOCK(n) layout(std140,binding=n)\n#define TEX(n) layout(binding=n)\n'
GL=$'#version 410 core\n#define LOC(n) layout(location=n)\n#define BLOCK(n) layout(std140)\n#define TEX(n)\n#define SCENE_ID 0\n'
gen() { # file stage name
  local d=""; [[ $2 == vert ]] && d=$'#define VERTEX_STAGE\n'
  { printf '%s%s' "$GL" "$d"; cat "$S/common.glsl" "$S/$1"; } > "$T/gl.$2"; glslangValidator "$T/gl.$2" > "$T/log" || { cat "$T/log" >&2; exit 1; }
  { printf '%s%s' "$VK" "$d"; cat "$S/common.glsl" "$S/$1"; } > "$T/vk.$2"; glslangValidator -V --target-env vulkan1.0 "$T/vk.$2" -o "$T/x.spv" > "$T/log" || { cat "$T/log" >&2; exit 1; }
  { echo "// Generated from shaders/$1 by tools/gen_msl.sh. Do not edit."
    spirv-cross "$T/x.spv" --msl --msl-version 20100 --msl-decoration-binding --rename-entry-point main "$3" "$2"; } > "$DST/$3.metal"
}
gen fullscreen.vert vert fullscreen_vs
gen points.vert vert points_vs
gen points.frag frag points_fs
for f in scene sim composite bloom_down bloom_up post; do gen $f.frag frag ${f}_fs; done
if [[ $CHECK == 1 ]]; then
  # Comments and temporaries differ between tool versions; the interface must not.
  for f in "$DST"/*.metal; do b="$(basename "$f")"; for x in "$f" "$OUT/$b"; do grep -oE '\[\[(buffer|texture|sampler|function_constant)\([0-9]+\)\]\]' "$x" | sort -u || true; done | sort | uniq -c | awk '$1!=2{bad=1} END{exit bad}' || { echo "stale: $b" >&2; exit 1; }; done
  echo "shaders valid for OpenGL 4.1 and Metal"
fi
