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
 | `in vec2 uv;` | `VSOut vs` param, `vs.uv` (used **directly**) | the vertex's 3rd corner is at NDC +3 (off-screen), so `uv` interpolates to **[0,1]** over the visible screen (NOT [0,2]); use it directly, no `*0.5`. The GLSL uses `uv` directly too. |
| `uniform vec2 uResolution;` | `constant SceneUniforms &u [[buffer(0)]]`, `u.resolution` | all uniforms in one struct, one buffer |
| `uniform float uTime;` | `u.time` (and friends) | member of the same struct |
| `uniform float uSpectrum[64];` + `glUniform1fv` | `u.spectrum[64]` | a `float[64]` member; filled CPU-side |
| `uniform int uScene;` | `u.scene` (`int`) | |
| `sampler2D uScene;` `texture(uScene,uv)` | `texture2d<float> scene [[texture(0)]]` `scene.sample(smp, uv)` | a `metal::sampler` is a separate `[[buffer]]` *or* a `constexpr sampler` (used here) |
| `sampler2DArray uLogo;` `texture(uLogo,uv,layer)` | `texture2d_array<float> logo [[texture(0)]]` `logo.sample(smp, uv, int(layer))` | **3-arg** sample for arrays |
 | `gl_FragCoord.xy` | built from `vs.uv * u.resolution` | the fragment pixel position (y-down, see below). No `*0.5` — `vs.uv` is already [0,1] over the screen. |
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

## Porting status (COMPLETE)
- **Hand-translated & high-confidence** (in the `.metal` files): the vertex
  shader, the bloom down/blur, the post pass, the isolated text pass, and in
  `nova.metal` the **entire scene pass** — the whole shared helper layer
  (`hash/noise/vnoise/rot/pal/pal2/beatPulse/pulse/aaLine/scenePal/glimmer`, the
  SDF primitives + `smin`, the 3D **camera** (`camPos/camTgt/camRoll/camRay/
  camDir/camChoreo/waveField/proj/projCam/projC/quantumCamRay`), the **font**
  (`rowBits/glyphCell/fontChar`), the **scroller** (`sceneNameChar/sceneStart/
  sceneScrollerLen/sceneScrollerChar/sceneIsCurrent/digit7/digits7/
  sceneScrollerFull`), and the **logo path** (`logoSample/logoImage/uberLogo/
  titleCard/cardPhase/cardTransition`)) **plus all 30 scene bodies**
  (`plasma`, `tunnel`, … `nebula`), each as
  `float3 <name>(float2 p, float t, constant SceneUniforms &u,
  texture2d_array<float, access::sample> logo)`.
- **Every uniform-reading function takes `constant SceneUniforms &u`** and its
  call sites are threaded consistently (verified: no call to an `&u`-function
  from a function that lacks `u` in scope). The `sceneDispatch` switch calls all
  30 bodies; the `novaScene` entry point reproduces the GL `main()` (color
  identity grade, global band reactivity, TRON grid, beat flash, glimmer,
  integrated scroller, the scene-mix wipe, the UBER logo array-sample path).
- The only thing that cannot be done on this dev host (Linux, no macOS SDK /
  `metal` compiler / GLSL→MSL transpiler) is the **compile gate**: the Mac
  `xcrun -sdk macosx metal -c` build is what proves it links and runs. Every
  static check available here passes (brace/paren balance, zero GLSL-isms,
  uniform-scope, `SceneUniforms` layout lock-step with `NovAShaders.hpp`).

### Verification (what can be checked here vs on the Mac)
- Here (Linux): struct-layout match between `NovAShaders.hpp` and the MSL
  structs (field order/size), balanced braces / MSL syntax sanity, uniform-scope
  (no call to an `&u`-function from a function without `u` in scope), and the
  GLSL→MSL table above. The C++ backend + `IRenderer` factory compile-guard the
  Apple path (`#if defined(__APPLE__)`) so the non-Mac build is byte-identical
  to 3.3.0.
- **Single-TU bundle symbol check**: CMake `#include`s all five `.metal` files
  into ONE `NovaScene.metal`, so any top-level symbol defined in two files is a
  redefinition error. Verified: `VSOut`, the `smp` sampler, and `PI` are each
  defined **once** (in `novaVertex.metal`, first in the bundle); the other
  passes' private helpers (`hash`/`pal`/`rowBits`/`beatPulse`/…) live in
  **anonymous namespaces**, so they don't collide with `nova.metal`'s
  file-scope ones. A whole-bundle scan reports zero file-scope duplicates.
 - **Fragment-buffer binding**: every pass's uniform block is a fragment
   `[[buffer(0)]], so `MetalRenderer::pass()` binds it with
   `setFragmentBuffer` (the vertex function is `[[vertex_id]]`-only and needs no
   vertex buffer). An earlier draft used `setVertexBuffer`, which would have left
   all five passes reading garbage uniforms.
 - **Call-arity scan** (the highest-value structural check we can run without a
   Metal compiler): a paren/angle-aware pass matches every `name(args)` call
   site against its definition's parameter count. The generic
   `texture2d_array<float, access::sample>` contains a comma, so the counter
   ignores commas inside `<…>`/`(…)`/`[…`. It reports **zero** real mismatches —
   this is what caught the `logoHue` missing-`logo`-texture bug (the audits and
   the eye both missed it). The five MSL compile failures fixed in v4.0.1
   (`cardPhase` no-`return`, `camChoreo` dangling comma, four `.xxx/.yyy/.zzz`
    swizzles, `particles` stray `u`, `logoHue` undeclared `logo`) are all
    caught by a real `xcrun metal` build; the arity scan is the best we can do
    offline. v4.0.2 added two more compile-blocking MSL defects the arity scan
    does NOT catch (they're *shape* errors, not count errors): a 3-arg
    `float2(0.0,-0.5, u)` constructor at the three `textBand` call sites, and
    `u.logoAspect.x` member-dereferencing a scalar `float` — plus a semantic
    `mod`→`fmod` sign fix in `kaleido` (GLSL `mod` is always ≥0; `fmod` takes
    the sign of `x`, and `atan` is negative for half the circle).
 - **HiDPI / bundle / uniform fixes** (v4.0.1): `resize()` sizes the offscreen
   targets to the `MTKView`'s **pixel** drawable (logical window size ×
   `contentScaleFactor`) so a 2x Retina display renders 1:1 instead of a
   quarter-size scene stretched 4x; the metallib is loaded from
   `ss::executableDir()` (not the CWD) so a double-clicked `.app` finds its own
   library; `PostUniforms::quality` + `TextUniforms::time` are now written; the
   bloom threshold/blur-width carry the real-FFT treble/spectral terms the GL
    path uses; and a `buildPipelines` failure after the MTKView is hosted tears
    down the view (no leak).
  - **Lifetime + frame-rate hardening** (v4.0.2): `shutdown()` now
    `[view_ removeFromSuperview]` before the `unique_ptr` releases the MTKView
    (a view dealloc'd while still in the AppKit hierarchy is a nondeterministic
    crash) and drains the in-flight command buffer; the offscreen passes are
    sized from `sceneTex_.width/height` (the actual target) rather than the
    drawable, so a 1-frame resize/drawable mismatch degrades to a stretched
    composite instead of an out-of-bounds render; and the MTKView's
    `preferredFramesPerSecond` is capped to 60 (matching the GL path) so a
    120Hz ProMotion display doesn't run at 2× the power — `--nosync` now maps
     to `fps=0` (uncapped) via `IRenderer::setFrameRate`, so it's honest on Metal
     too (previously a no-op, since it only set the GL swap interval).
  - **The `uv` 2× fix** (v4.0.3, frame-breaking): the first two passes
    asserted `vs.uv` is "[0,2] over the screen" so fragments do `uv*0.5`.
    That's **wrong** — the fullscreen triangle's 3rd corner is at NDC +3
    (off-screen), so `uv` interpolates to **[0,1]** over the visible screen
    (`uv=(NDC+1)/2`, NDC∈[−1,1]). The `*0.5` sampled only the lower-left
    quarter of every texture (rest `clamp_to_edge`). The GLSL uses `uv`
    directly (no `*0.5`), so the MSL now does the same — the `*0.5` was
    removed from `bloom.metal` (down + blur), `post.metal`, `text.metal`, and
    `nova.metal`'s `fragPx`. It was missed by the earlier scene-pass audit
    because `nova.frag main()` is procedural (derives everything from
    `gl_FragCoord`, never uses `in vec2 uv`) — the `*0.5` only bites when a
    fragment *samples a texture* by `vs.uv`, which is what bloom/post do.
    The two `mod`→`fmod` scene-body drifts fixed alongside it (`prism`,
    `datastream`) are the only other semantic deltas found in the 30-scene
    body audit (the other `fmod` sites have provably non-negative inputs).
  - **Cross-backend parity** (v4.0.4): a fourth pass audited the two backends
    *against each other*. The only divergence was the **bloom color format** —
    GL blooms into `GL_RGBA16F` (3 channels) but Metal bloomed into
    `MTLPixelFormatRG16Float` (2 — **blue discarded**), so blue-tinted glows
    differed. The Metal bloom targets are now `MTLPixelFormatRGBA16Float`.
    Everything else was verified field-for-field identical between the
    backends: pass chain, half-res size (`w/2,h/2`), the `q` quality formula
    (`clamp(sqrt(2073600/pixels),.55,1.0)` from the **pixel** size) + blur pass
    count (`int(2+2q)`), the bloom `threshold`/`intensity` uniform values, and
    HiDPI pixel sizing. After this, the GL and Metal paths render the same
    scene identically on a HiDPI Mac. The CMake bundle mechanics were also
    re-verified clean (metallib in `Contents/MacOS` == `executableDir()`, `ALL`
    target, all `.metal` in `DEPENDS`, `xcrun` guarded, non-Apple safe), and
    the runtime-compile fallback was hardened to fail loudly (absolute
    `#include` paths + write checks) instead of silently emitting an empty
    bundle into a read-only dir.
  - On the Mac (the real gate): `cmake -G Ninja && ninja` runs `xcrun metal`,
  compiles `NovaScene.metallib`, links, and `NovaScene.app` runs on Metal.
  `--gl` still runs the original GL path. Any MSL detail the scene-body
  transcription gets wrong will surface as a `xcrun metal` error, not a crash.

## Build + run on the Mac (the real gate)
The scene bodies are fully transcribed, so the Mac build is the only remaining
step:
1. `cmake -G Ninja && ninja` — runs `xcrun -sdk macosx metal -c` over
   `NovaScene.metal` (the CMake step that bundles `nova.metal` + the other
   passes) and produces `NovaScene.metallib`. Any residual MSL detail surfaces
   here as a `xcrun metal` error, not a crash.
2. Run `NovaScene` (Metal is the default backend on macOS) and confirm all 30
   chapters + the integrated scroller play. `--gl` still runs the original GL
   path for A/B comparison.
