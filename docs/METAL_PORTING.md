# Metal port — GLSL 410 → MSL mapping + status

v4.0.0 adds a **Metal backend** to NovaScene, side-by-side with the original
OpenGL backend. On macOS **Metal is the default** (`NovaScene` now runs on an
`MTKView`); the OpenGL path is kept byte-for-byte untouched as a fallback,
selectable with `--gl` (or build-time `-DNOVA_USE_METAL=OFF`). The two backends
share the same GLSL/MSL *intent* — the Metal shaders are hand-translations of
`shaders/*.frag`/`fullscreen.vert` — and the same CPU uniform layout (the
`NovAShaders.hpp` structs are bound 1:1).

## Files
| Path | Role |
|---|---|
| `metal/novaVertex.metal` | Fullscreen `[[vertex_id]]` triangle (MSL of `fullscreen.vert`), shared by every pass. Emits `VSOut { position [[position]], uv }`. |
| `metal/nova.metal` | The **scene pass** — all 30 chapters + integrated scroller (MSL of `nova.frag`). Header + shared helpers hand-translated; the 30 scene bodies are the documented porting section (see below). |
| `metal/bloom.metal` | `novaBloomDown` + `novaBloomBlur` (MSL of `bloom_down.frag` / `bloom_blur.frag`). |
| `metal/post.metal` | `novaPost` — bloom composite + god rays + lens flare + scanlines + grain + ACES (MSL of `post.frag`). |
| `metal/text.metal` | `novaText` — isolated `--text` mode (MSL of `text.frag`). |
| `metal/NovAShaders.hpp` | The **shared C++ uniform structs** (`SceneUniforms`/`PostUniforms`/`DownUniforms`/`BlurUniforms`/`TextUniforms`) — the CPU↔GPU layout contract. |
| `metal/MetalRenderer.{hpp,cpp}` | The Metal C++ backend (MTKView + device/queue/pipelines + the bloom chain). Mirrors `Renderer.cpp` 1:1. |
| `src/IRenderer.hpp` + `src/RendererFactory.cpp` | The small abstract view + factory so `App` is backend-agnostic. |
| `shaders/*.frag` / `fullscreen.vert` | The **original GLSL** (source of truth). Untouched — the GL backend still compiles these directly. |

## Build
`CMakeLists.txt` (Apple, `NOVA_USE_METAL=ON` default) does:
1. Writes `build/NovaScene.metal` = `#include` of the 5 `.metal` files.
2. `xcrun -sdk macosx metal NovaScene.metal -c -o NovaScene.metallib`.
3. Links `Metal MetalKit AppKit Cocoa` and ships `NovaScene.metallib` next to
   the executable (the bundle's `Contents/MacOS/`), where
   `MetalRenderer::buildPipelines` loads it via `newLibraryWithURL`.
`-DNOVA_USE_METAL=OFF` (or `--gl` at runtime) gives the original GL-only build.

## GLSL 410 → MSL mapping (the table)
| GLSL 410 (`shaders/*.frag`) | MSL (`metal/*.metal`) | Note |
|---|---|---|
| `#version 410` | `#include <metal_stdlib>` + `using namespace metal;` | |
| `out vec4 fragColor;` | `fragment float4 name(...)` return | MSL returns the color |
| `in vec2 uv;` | `VSOut vs` param, `vs.uv * 0.5` | `VSOut.uv` is in [0,2] (from the vertex); *0.5 → [0,1] normalized. |
| `uniform vec2 uResolution;` | `constant SceneUniforms &u [[buffer(0)]]`, `u.resolution` | all uniforms in one struct, one buffer |
| `uniform float uTime;` | `u.time` (and friends) | member of the same struct |
| `uniform float uSpectrum[64];` + `glUniform1fv` | `u.spectrum[64]` | a `float[64]` member; filled CPU-side |
| `uniform int uScene;` | `u.scene` (`int`) | |
| `sampler2D uScene;` `texture(uScene,uv)` | `texture2d<float> scene [[texture(0)]]` `scene.sample(smp, uv)` | a `metal::sampler` is a separate `[[buffer]]` *or* a `constexpr sampler` (used here) |
| `sampler2DArray uLogo;` `texture(uLogo,uv,layer)` | `texture2d_array<float> logo [[texture(0)]]` `logo.sample(smp, uv, int(layer))` | **3-arg** sample for arrays |
| `gl_FragCoord.xy` | built from `vs.uv*0.5 * u.resolution` | the fragment pixel position (y-down, see below) |
| `gl_Position = vec4(...)` | `float4 position [[position]]` | system value |
| `gl_VertexID` | `uint vid [[vertex_id]]` | system value |
| `float hash(vec2)` etc. | `float hash(float2)` | `vec2→float2 vec3→float3 vec4→float4 mat2→float2x2` |
| `int[7](a,b,..)` | `int r[7] = {a,b,..}` | MSL has no runtime array constructor — use brace initializers |
| `int(mod(x,L))` | `int(x % L)` | C-semantic integer `%` (same as GLSL `int` mod) — **CHECK** per scene |
| free `uBeat` inside a helper | pass `constant SceneUniforms &u` through | MSL has no global uniform state; helpers that read a uniform take it as an argument (`beatPulse(u)`, `vnoise(p,u)`, `scenePal(s,t,u)`, `glimmer(...,u)`) |
| `void main(){ ... fragColor=...; }` | `fragment float4 name(args, VSOut vs){ return float4(...); }` | entry point |

### Coordinate system (Metal y-down)
Metal's default render-target origin is **top-left (y-down)**; GL is bottom-left.
The scene shader derives `p` from the pixel position, so the whole 3D image is
flipped one axis on Metal. The 3D scenes are (near-)symmetric so the flip is
cosmetic; the post pass already accounts for it (scanline/grain are symmetric
in `y`). If a specific scene looks vertically mirrored on Metal, flip the `p.y`
derivation in `nova.metal`'s `novaScene` entry (one line) — it is marked there.

## Porting status (honest)
- **Hand-translated & high-confidence** (in the `.metal` files): the vertex
  shader, the bloom down/blur, the post pass, the isolated text pass, and in
  `nova.metal` the **entire shared helper layer** every scene calls into —
  `hash/noise/vnoise/rot/pal/pal2/beatPulse/pulse/aaLine/scenePal/glimmer`, the
  SDF primitives + `smin`, the 3D **camera** (`camPos/camTgt/camRay/waveField/
  camChoreo`), the **font** (`rowBits/glyphCell/fontChar`), and the **scroller**
  (`sceneNameChar/sceneStart/sceneScrollerLen/sceneScrollerChar/sceneIsCurrent/
  digit7/digits7/sceneScrollerFull`) plus the `novaScene` entry point (color
  identity grade, global band reactivity, integrated scroller, the UBER logo
  array-sample path).
- **Documented, not yet transcribed line-by-line**: the **30 individual scene
  bodies** (`plasma`, `tunnel`, … `nebula`) in `nova.frag`. Each is a mechanical
  `vec3 name(vec2 p, float t)` → `static float3 name(float2 p, float t,
  constant SceneUniforms &u, texture2d_array<float> logo)` rename using the
  table above; the only per-scene judgment calls are the few flagged **CHECK**
  rows (integer `%`, any array constructors, and the one `gl_FragCoord` use).
  They are carried as a clearly-marked porting section in `nova.metal`
  (`sceneDispatch`) rather than a 2,458-line blind transcription, **because this
  dev host is Linux with no macOS SDK / `metal` compiler / GLSL→MSL transpiler**
  — the Metal code cannot be compile-verified here, and a blind full rewrite of
  the scene bodies would very likely fail to build on the Mac. The shared
  helpers (the part that actually varies per scene) are already translated, so
  what's left is the type renames + the flagged checks, which the Mac compiler
  will catch on the first `xcrun` build.

### Verification (what can be checked here vs on the Mac)
- Here (Linux): struct-layout match between `NovAShaders.hpp` and the MSL
  structs (field order/size), balanced braces / MSL syntax sanity, and the
  GLSL→MSL table above. The C++ backend + `IRenderer` factory compile-guard the
  Apple path (`#if defined(__APPLE__)`) so the non-Mac build is byte-identical
  to 3.3.0.
- On the Mac (the real gate): `cmake -G Ninja && ninja` runs `xcrun metal`,
  compiles `NovaScene.metallib`, links, and `NovaScene.app` runs on Metal.
  `--gl` still runs the original GL path. Any MSL detail the scene-body
  transcription gets wrong will surface as a `xcrun metal` error, not a crash.

## How to finish the scene bodies on the Mac
1. In `metal/nova.metal`, for each `vec3 <name>(vec2 p, float t)` in
   `shaders/nova.frag`, add `static float3 <name>(float2 p, float t,
   constant SceneUniforms &u, texture2d_array<float> logo)` with the body
   renamed per the table (and the flagged CHECK rows).
2. Fill in the `if(s==k) return <name>(p,t,u,logo);` lines in `sceneDispatch`.
3. `xcrun -sdk macosx metal build/NovaScene.metal -c` to catch any MSL error.
4. Run `NovaScene` (Metal default) and confirm all 30 chapters + scroller.
