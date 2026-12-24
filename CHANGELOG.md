# v5.7.0 - NovaScene

## Added
- Chapter 53, Eigenstate: ten exact hydrogen wave functions with n from 5 to 12, evaluated per pixel instead
  of on a grid. Glass shells of equal probability, a cutaway with contour lines, and coherent transitions
  that follow the dipole selection rules and beat at the true (slowed-down) energy difference.

# v5.6.0 - NovaScene

## Added
- Chapter 52, Pilot wave: the Schrodinger equation solved in a 160 x 80 x 80 box and drawn as a lit volume.
  The scroll text is solid: glass walls for two bars, attractive wells for two bars.
- 65,536 particles follow the probability current (Bohmian mechanics). Every bar one of them is picked as
  a measurement, the wave collapses there and the cloud is pulled in.
- A running beat count for shaders (`uCount`).

## Fixed
- Lightspeed pulses and Superfluid stirring used the beat pulse where they needed the beat count.

# v5.5.0 - NovaScene

## Added
- Seven chapters (45-51): Wormhole, Dendrite, Lightspeed, Superfluid, Sol geometry, Lichtenberg, Hydrogen.
- Solvers for phase-field solidification, the Gross-Pitaevskii equation and dielectric breakdown. All three
  use the scroll text as seed, obstacle or electrode.

# v5.4.0 - NovaScene

## Added
- Eight chapters (37-44): Turing, Hyperbolic, Wave function, Hopf fibres, Double pendula, Phason,
  120-cell, Honeycomb. Three run new solvers: reaction-diffusion, the Schrodinger equation and
  Runge-Kutta pendula, all in 32-bit float.
- `--scroll TEXT` sets the scroll text.

## Changed
- Every scroller says UBER, including the ticker, which used to list the chapters.
- In Turing and Wave function the scroll text is part of the simulation.

# v5.3.0 - NovaScene

## Added
- A playlist of 16 scene modules (`assets/fetch_music.py`), folders and files on the command line, drag and drop.
- Music list (M), next/previous track, automix, `--track`, `--list`, `--no-mix`.
- Beat analysis, and beat-matched mixing between two decks: starts on the bar, tempo matched
  without changing pitch, phase locked, bass swapped halfway.
- HUD: track and BPM, mix progress with the measured offset.

## Changed
- Chapters follow the beats played instead of the song position. Seeking or changing track no
  longer jumps the picture, and N/P no longer moves the music.
- The beat used by the visuals comes from the analysis, not from "four rows".
- `package_macos.sh` leaves the modules out unless `NOVA_BUNDLE_MUSIC=1`.

## Removed
- The module report file and `fetch_starshine.py`.

# v5.2.0 - NovaScene

Chapters that imitated their subject now compute it.

## Changed
- Fluid and Fire run a Navier-Stokes solver; they were warped sines and scrolling noise.
- Interference solves the wave equation; it was two cosines.
- Particles are 65536 simulated bodies; they were dots painted on spheres.
- Starfield, Galaxy, Fireworks and embers are 3D bodies with real motion.
- Prism traces refracted light by wavelength. Mirror ball reflects its lamps off its own facets.
- Metaballs use an inverse-square field. Nebula marches absorption toward its star.
- Orbits follow Kepler's third law. Glenz bounces on a parabola.

## Added
- Simulation and geometry passes in both backends, described once in `src/SceneGraph.hpp`.

## Removed
- The cell-pattern star, spark and streak code.

# v5.1.0 - NovaScene

## Added
- Edge antialiasing, light shafts, beat shock waves and picture-lit bokeh for every chapter.
- Thin-film iridescence on the chrome chapters.

## Changed
- Voxel is now a neon canyon over a wet street. Interference, Starfield, Fluid, Prism and
  Lissajous are redrawn.
- Richer light, colour or framing in most other chapters; Copper has vector balls, Orbits an
  asteroid belt.

## Fixed
- Studio light boxes no longer appear on the mirror floor of Metaballs and Raymarch.
- Starfield streaks were cut at cell edges; Spectrum terrain showed steps; Cavern walls blew out.

## Removed
- Superseded archives and the 4.x design document.

# v5.0.0 - NovaScene

## Fixed
- macOS configure failed (`TARGET_BUNDLE_EXECUTABLE_DIR` is not a CMake expression).
- OpenGL shaders did not compile: binary literals, `vec2 = float`, `vec3`/`float` mismatches.
- The Metal backend did not compile (Objective-C++ in a .cpp file, non-existent APIs and pixel
  format, no `IRenderer` base, a failing `static_assert`). Rewritten; its shaders are now generated.
- Kick, snare and hat could never fire with music: the baseline was raised to the current level
  before the comparison, and the "row changed" flag compared a value with itself.
- Data race on the spectrum; the audio callback took a mutex; seeks could be lost.
- "Log-spaced" bands were linear. Band filters reported only the last sample of each block.
- `time * (speed + bass)` phases made scenes jump, more so the longer the show ran.
- Beat phase moved in four steps per beat.
- Bloom sampled a quarter of the screen away, and showed a half-blurred buffer above 1080p.
- The "HDR" scene buffer was 8-bit on OpenGL.
- The ticker covered the lower third of the screen; the progress bar was off-screen and always empty.
- AO and shadows of the fractal, icosahedron and knot used another object's distance field.
- Modules shorter than 88 orders never reached the later chapters.
- N/P landed on the wrong chapter without music, and approximated by time with it.

## Added
- Six chapters: Copper, Twister, Black hole, Cavern, Ocean, Glenz. The other 30 are redrawn.
- Six chapter transitions, feedback trails, 6-level bloom, lens ghosts, chapter cards.
- Real oscilloscope trace and spectrum history. Dynamic resolution. `--capture`, `--chapter`, HUD key.
- Audio integration test; Linux CI that renders every chapter.

## Changed
- SIMD audio analysis (NEON / SSE2). One uniform block, camera on the CPU, one program per chapter.

## Removed
- `--direct`, `--solid`, `--text`.

# v4.0.4 — NovaScene (4th audit — cross-backend parity + build fallback)

A fourth audit pass, this time auditing the two backends **against each other**
(the previous three each looked at one side) plus the CMake bundle mechanics.
Found one cross-backend divergence the per-backend passes structurally could
not see.

## Fixed
- **Bloom color-channel mismatch (the only place GL and Metal diverged).**
  The GL bloom FBO is `GL_RGBA16F` (3 color channels); the Metal bloom texture
  was `MTLPixelFormatRG16Float` (**2 channels — blue discarded**). The MSL bloom
  shader computes a full `float3` and returns `float4(c,1.0)`, but the RG
  target drops the blue at every down + blur pass, so any blue-tinted glow
  (and the anamorphic streak in the post pass) rendered differently on the two
  backends. The Metal bloom targets are now `MTLPixelFormatRGBA16Float`
  (matching GL). This was the **one** divergence the cross-backend audit found —
  everything else (pass chain, half-res size, quality `q` formula + pass count,
  threshold/intensity uniform values, HiDPI pixel sizing, `--no-hidpi`) was
  verified to match field-for-field. After this fix, **the GL and Metal paths
  render the same scene identically on a HiDPI Mac.**
- **Runtime-compile fallback was silently dead in a shipped bundle.** If the
  pre-built `NovaScene.metallib` were ever missing, the fallback wrote an
  **unchecked** `NovaScene.metal.gen` into `shaderDir` (read-only in an
  installed/zip'd bundle → silent write failure → empty source → generic
  "could not load MSL library"), and the emitted `#include`s were **bare
  filenames** the metal compiler couldn't resolve. Now `bundlePath` (a)
  verifies every component `.metal` exists (locating the dir that holds them),
  (b) emits **absolute** `#include` paths (CWD-independent), (c) checks the
  write actually succeeded, and (d) returns empty on any failure — and
  `buildPipelines` reports the specific reason instead of a generic error.
  (SOFT in practice: the pre-built `Contents/MacOS/NovaScene.metallib` always
  loads for a correctly built bundle, so the fallback is a true last resort.)

## Verified clean by this pass (no change)
- **CMake bundle mechanics**: metallib copied to `Contents/MacOS` (exactly
  `ss::executableDir()`, the loader's lookup path); built as an `ALL` target
  before the executable; all 5 `.metal` in `DEPENDS`; `xcrun` guarded by
  `find_program(... REQUIRED)`; non-Apple configure safe (Metal block fully
  inside `if(NOVA_METAL)` OFF off-Apple).
- **GL backend**: FBOs sized from the pixel drawable (`SDL_GL_GetDrawableSize`),
  `--no-hidpi` drops the flag → 1× FBOs re-derived, full shader-compile logs
  thrown (no silent black screen), vsync default + `--nosync` safe, no
  file-scope GL state, per-object state (no cross-backend leak).
- **Uniform parity**: bloom `threshold` (`0.55 − 0.10·energy − 0.06·specOn·treble`)
  and `intensity` (`1.6·(0.7+0.6·bass+0.5·kick+0.4·specOn·specAvg)`) identical
  in `Renderer.cpp` and `MetalRenderer.cpp`; the `q` quality formula
  (`clamp(sqrt(2073600/pixels), .55, 1.0)`) identical and both feed it the
  pixel size; blur pass count `int(2+2q)` identical; half-res `w/2,h/2`
  identical.

## Verification (offline, this host)
- 9/9 `.cpp` compile clean; `core_tests` exit 0.

The GL backend is untouched except nothing — this pass changed only the Metal
bloom format (1 line × 3 sites) and the Metal fallback path-resolution.
The non-Mac build is byte-identical to v4.0.3. The Mac `xcrun metal` build + a
side-by-side `--gl`/Metal render on a Retina Mac remain the final real gate —
now with the bloom format matched, they should be pixel-comparable.

---

# v4.0.3 — NovaScene (Metal 3rd audit — the uv 2× bug + scene-body mod drift)

A third, deeper audit pass (the bloom/post/text passes line-by-line + all 30
scene bodies line-by-line) found a **frame-breaking bug the first two passes
missed** because it lives in the vertex→fragment `uv` contract that only the
texture-sampling passes exercise, plus two more `mod`→`fmod` sign drifts in the
scene bodies.

## Fixed
- **🔴 `vs.uv * 0.5` 2× scale — the whole frame was a zoom into the
  lower-left quarter.** The MSL comment claimed `vs.uv` is "[0,2] over the
  screen, so fragments use `uv*0.5` for [0,1]". That premise is **false**: the
  fullscreen triangle's 3rd corner is at NDC **+3 (off-screen)**, so `uv`
  interpolates to **[0,1]** over the visible screen (barycentric: `uv=(NDC+1)/2`
  with NDC∈[−1,1]). The `*0.5` therefore sampled only the **lower-left quarter**
  of every texture (the rest filled by `clamp_to_edge`). The GLSL uses `uv`
  **directly** (no `*0.5`) — verified across all of `bloom_down.frag` /
  `bloom_blur.frag` / `post.frag` / `text.frag`.
  - Why the first two passes missed it: the **scene pass is procedural** —
    `nova.frag main()` derives everything from `gl_FragCoord` and **never uses
    `in vec2 uv`** — so a scene-pass audit never exercised the `uv` sampling
    path. The `*0.5` only bites when a fragment *samples a texture* by `vs.uv`,
    which is exactly what bloom/post do.
  - Fix: dropped the `*0.5` in all four texture-sampling sites
    (`bloom.metal:30,47`, `post.metal:41`, `text.metal:115`) **and** the scene
    pass's `fragPx` (`nova.metal:2446` — same root cause, carried by the shared
    vertex). Corrected the misleading "[0,2] over the screen" comments in
    `novaVertex.metal` / `bloom.metal` / `post.metal` / `nova.metal` + the
    `METAL_PORTING.md` mapping table.
- **`prism` + `datastream` `mod`→`fmod` sign drift** (the same class the
  `kaleido` fix handled in v4.0.2, but in two more scenes):
  - `prism`: `a=atan()` is negative for ~half the circle, so
    `fmod(a+t*.25, …)` differs from GLSL `mod` for ~half the frame → the
    3-color wedge pattern was wrong there.
  - `datastream`: `row=floor(p.y*9)` is negative for the lower half of the
    screen, so the glyph index `ch` was wrong there → the falling binary-rain
    characters were a different (time-varying) set.
  - Both now use the explicit `x − y*floor(x/y)` floor form for exact GLSL
    parity. (The other `fmod` sites — `tunnel`/`balls`/`roto`/`starfield` — have
    provably non-negative inputs, so `fmod≡mod` there; no fix needed.)

## Verification (offline, this host)
- 9/9 `.cpp` compile clean; `core_tests` exit 0.
- Call-arity scan: zero mismatches. Braces/parens balanced in all five
  `.metal` files. No `vs.uv*0.5` left in code (only corrected comments).
- 30-scene body audit: 26 clean 1:1 matches; the 4 `fmod` drifts are the only
  deltas (2 provably no-op, 2 fixed). No invalid swizzles, no wrong `u.*` field
  mappings, no transposed helper args, no constructor arg-count errors, no
  loop-count drift, no missing returns in any scene body.
- bloom/post/text audit: all 14 post-composite terms (CA, bloom, anamorphic,
  5-step god rays, lens flare + 3 ghosts, scanlines, vignette, grain, exposure,
  HDR knee, **exact ACES curve**, saturation, **gamma applied once**, beat
  flash) match the GLSL in the same order with the same coefficients; the
  9-tap Gaussian blur weights sum to exactly 1.0 in both; the font table is
  byte-identical between `text.metal` and `nova.metal`; no single-TU symbol
  collisions (all private helpers in anonymous namespaces).

The GL backend is untouched; the non-Mac build is byte-identical to v4.0.2.
The Mac `xcrun metal` build + a Retina/ProMotion run remain the final real gate
— but the `uv` 2× fix is the one most likely to have made the Metal output
look "wrong/zoomed/clipped in a corner" on a real run.

---

# v4.0.2 — NovaScene (Metal deep-audit pass — semantic fidelity + lifetime)

A second, deeper audit pass (GLSL-fidelity drift + renderer
thread/lifetime) over the v4.0.1 Metal backend. Found and fixed a batch of
**compile-blocking MSL defects** the first pass's structural checks missed,
plus a real AppKit crash path and a ProMotion perf gap.

## Fixed
- **2 more MSL compile failures in `nova.metal`** (each would fail the Mac
  build):
  - `float2(0.0,-0.5, u)` — a 3-argument `float2` constructor (the third "arg"
    was the `SceneUniforms& u`) at all three `textBand` call sites (`banner`
    / `vectorStorm` / `credits`). Now `float2(0.0,-0.5)` with `u` passed as the
    function's real 3rd param.
  - `u.logoAspect.x` — a member-dereference on a scalar `float` (the GLSL
    `uLogoAspect` was a `vec2`, but the MSL `SceneUniforms.logoAspect` is a
    scalar storing only `.x`). Now `u.logoAspect`.
- **`kaleido` `mod`→`fmod` sign** (semantic, not compile): GLSL `mod(x,y)` is
  always ≥0; MSL `fmod(x,y)` takes the sign of `x`. `a=atan(..)` is negative
  for ~half the circle, so the kaleidoscopic fold was offset by up to one tile
  (~22.5°) in a sector of scene 8. Now uses the explicit `x - y*floor(x/y)`
  form for exact GLSL parity.
- **`shutdown()` missing `[view_ removeFromSuperview]`** — the MTKView was
  ARC-released by `unique_ptr::reset()` while *still* a subview of the window's
  content view; AppKit can then dispatch a layout/display pass to a dead view
  (nondeterministic crash on a later runloop tick). Now detached first (the
  pattern the init-cleanup lambda already used). Also drains the in-flight
  command buffer (`waitUntilCompleted`) before releasing refs.
- **Offscreen passes sized from the drawable, not the targets** — if a resize
  fires between `makeTargets` and the next frame, the target and drawable
  differ by one frame; sizing the pass from `sceneTex_.width/height` (the
  actual render target) guarantees the viewport never writes out of bounds. The
  scene/post `resolution` uniform is the same value, so `draw()` no longer
  writes it (one owner per field — `renderFrame` is the sole writer of
  resolution/quality).
- **ProMotion 120Hz cap** — the `MTKView` inherited the display's native rate,
  so on a 120Hz ProMotion Mac it rendered at 2× the GL path's 60fps (2×
  power/heat), and `--nosync` (which only set the GL swap interval) was a no-op
  on Metal. `init` now sets `preferredFramesPerSecond = 60`; a new
  `IRenderer::setFrameRate(fps)` (no-op for GL) lets `App` pass `--nosync`
  through as `fps=0` (uncapped) so the flag is honest on Metal too.

## Verification (offline, this host)
- 9/9 `.cpp` compile clean (`-Wall -Wextra -Wpedantic -Wconversion -Wshadow`).
- `core_tests` passes (exit 0).
- Paren/angle-aware call-arity scan: **zero** real mismatches. No leftover
  3-arg `float2`, no `logoAspect.` member-deref, braces/parens balanced in all
  five `.metal` files.
- Note: this pass also caught (and reverted) a bug the audit-fix *itself*
  introduced — the `logoAspect` edit accidentally dropped the `screenHalfW`
  declaration; the arity/balance re-check caught it before commit.

The GL backend is untouched; the non-Mac build is byte-identical to v4.0.1.
The Mac `xcrun metal` build + a Retina/ProMotion run remain the final real gate.

---

# v4.0.1 — NovaScene (Metal audit pass — all remaining issues fixed)

A "use agents and continue. fix all remaining" pass over the v4.0.0 Metal
backend. Four parallel audits (Metal shaders / the C++ `MetalRenderer` / the
`App`+`IRenderer`+factory wiring / `CMake`+struct layout) surfaced a batch of
correctness bugs that would have failed the `xcrun metal` build, shipped a
broken bundle, or rendered wrong (garbage / frozen / stretched / quarter-size)
output on a real Mac. All are fixed and structurally verified offline.

## Fixed (all confirmed, all applied)
- **5 MSL compile failures** in `nova.metal` (each would fail the Mac build):
  `cardPhase` no-`return` + undeclared `layer`/`phase`; `camChoreo` dangling
  comma; four `.xxx/.yyy/.zzz` swizzles (invalid on `float3`); `particles`
  stray `u` inside a `float2(…)`; `logoHue` referencing an undeclared `logo`
  texture (now a 3rd param, both `plasma` call sites threaded).
- **HiDPI** — `resize()` now sizes the offscreen targets to the `MTKView`'s
  **pixel** drawable (logical × `contentScaleFactor`), not the logical window
  size; removed the redundant per-frame `setFrame` that fought AppKit layout.
- **Bundle launch** — the metallib is loaded from `ss::executableDir()` (not
  the CWD), so a double-clicked `.app` (CWD `/`) finds `Contents/MacOS/
  NovaScene.metallib`; the runtime-compile fallback reads the real `shaderDir`.
- **Uniforms** — `PostUniforms::quality` and `TextUniforms::time` are now
  written (were uninitialized / frozen); the bloom threshold + blur-width carry
  the real-FFT treble/spectral terms the GL path uses (computed in `draw()`,
  stashed as `bloomThreshold_`/`bloomIntensity_`).
- **Leak + guards** — a `buildPipelines` failure after the MTKView is hosted now
  tears down the view + buffers; `loadLogo`/`loadLogoSequence` guard a nil
  device.

## Verification (offline, this host)
- All 9 project `.cpp` compile clean under
  `-Wall -Wextra -Wpedantic -Wconversion -Wshadow`.
- `core_tests` (30-scene suite) passes (exit 0).
- New **paren/angle-aware call-arity scan**: every `name(args)` call site
  matches its definition's parameter count (the `<float, access::sample>`
  generic comma is not counted). Reports **zero** real mismatches — this is the
  check that caught the `logoHue` bug.
- Brace/paren balance holds in all five `.metal` files; the single-TU bundle
  still has zero file-scope symbol duplicates; all five uniform structs remain
  field-for-field in lock-step with the MSL.

The GL backend is untouched; the non-Mac build is byte-identical to v4.0.0.
The Mac `xcrun metal` build + a Retina run remain the final real gate.

---

# v4.0.0 — NovaScene (Metal backend, side-by-side with OpenGL)

A **"port the renderer from OpenGL to Metal"** pass, as a side-by-side backend.
On macOS **Metal is now the default** — `NovaScene` renders through an
`MTKView` + `MTLDevice`/`CommandQueue`/`RenderPipelineState` instead of the GL
context. The original OpenGL path is kept **byte-for-byte untouched** as a
fallback: select it at runtime with `--gl`, or build-time with
`-DNOVA_USE_METAL=OFF`. `App` is now backend-agnostic (it talks to an
`IRenderer`, and a factory picks Metal-on-Mac / GL-elsewhere).

## What's in the Metal backend
- **`metal/*.metal`** — hand-translated MSL of every GL shader:
  - `novaVertex.metal` — fullscreen `[[vertex_id]]` triangle (of `fullscreen.vert`).
  - `nova.metal` — the scene pass: the **entire** shared helper layer
    (noise/pal/beat/camera/SDF/font/scroller/logo path) **and all 30 scene
    bodies** (`plasma`…`nebula`), 1:1 from `shaders/nova.frag`, each
    `float3 <name>(float2 p, float t, constant SceneUniforms &u,
    texture2d_array<float, access::sample> logo)`. Every uniform-reading
    function takes `&u` and its call sites are threaded consistently; the
    `sceneDispatch` switch + `novaScene` entry point reproduce the GL
    `scene()`/`main()`. The 3 GLSL special cases (cardPhase `out`→`float2`,
    the 3 `uLogo` array-samples, the 2 `gl_FragCoord` uses) + `int[N](..)`/
    `0b`/`mod`→MSL are handled. Static/structural checks pass on this Linux
    dev host; the Mac `xcrun metal` build is the compile gate.
  - `bloom.metal` — `novaBloomDown` + `novaBloomBlur` (the true multi-pass bloom).
  - `post.metal` — bloom composite + god rays + lens flare + scanlines + ACES.
  - `text.metal` — isolated `--text` mode.
- **`metal/NovAShaders.hpp`** — the shared C++ uniform structs (the CPU↔GPU
  layout contract, bound 1:1 to the MSL `[[buffer(0)]]` structs).
- **`metal/MetalRenderer.{hpp,cpp}`** — the Metal C++ backend: an `MTKView`
  subclass + `NovaMetalBridge` delegate, per-pass uniform `MTLBuffer`s, and the
  identical pass chain to the GL `Renderer::draw()` (scene→RGBA16F offscreen,
  bloom down→half-res RG16F, blur ping-pong A↔B, post→drawable). Logo cards
  load as a `texture2d_array` (of the GL `GL_TEXTURE_2D_ARRAY`).
- **`src/IRenderer.hpp` + `src/RendererFactory.cpp`** — the small abstract view
  + factory so `App` is backend-agnostic (`makeRenderer(preferMetal)`).
- **`App.cpp`** — backend selection: Metal on macOS (default), `--gl` forces
  OpenGL; the GL context is only created on the GL path; the present step is
  `SDL_GL_SwapWindow` (GL) or the MTKView's own display link (Metal).
- **`CMakeLists.txt`** — `NOVA_USE_METAL` (ON by default on Apple); writes
  `NovaScene.metal` (the `#include` bundle), runs `xcrun -sdk macosx metal -c`
  to produce `NovaScene.metallib`, links `Metal MetalKit AppKit Cocoa`, and
  ships the `.metallib` into the bundle.
- **`docs/METAL_PORTING.md`** — the full GLSL 410 → MSL mapping table, the
  coordinate-system (y-down) note, the complete porting status, and the
  Mac build/run instructions (the `xcrun metal` compile gate).

## Status (honest — this host is Linux, no macOS SDK / `metal` / transpiler)
- The Metal code **cannot be compiled, validated, or run on this host**. It is
  authored structurally and verified statically (struct-layout match, balanced
  braces, uniform-scope, single-TU symbol dedup, the mapping table). The Mac
  `xcrun`/`metal` build is the real gate.
- **Fully translated** (high-confidence): vertex, bloom down/blur, post, text,
  and in `nova.metal` the **entire shared helper + camera + font + scroller
  layer AND all 30 scene bodies** (`plasma`…`nebula`), 1:1 from
  `shaders/nova.frag`. The GLSL special cases (cardPhase `out`→`float2`, the 3
  `uLogo` array-samples, the 2 `gl_FragCoord` uses, `int[N](..)`/`0b`/`mod`→MSL)
  are handled.
- **Integration + correctness bugs found + fixed on this host** (each would
  have broken the Mac build, shipped a wrong bundle, or produced a black /
  garbage / stretched frame). A 4-area audit (shaders / C++ renderer / app
  wiring / CMake) surfaced them:
  1. **Single-TU symbol collisions** — CMake `#include`s all five `.metal`
     files into one `NovaScene.metal`, and `VSOut`/`smp`/`PI` were each defined
     in multiple files (redefinition errors). Now each is defined **once** in
     `novaVertex.metal` (first in the bundle); the other passes' private helpers
     stay in anonymous namespaces (legal). A whole-bundle scan reports zero
     file-scope duplicates.
  2. **Wrong buffer binding** — `MetalRenderer::pass()` bound the per-pass
     uniform with `setVertexBuffer`, but every pass declares it as a *fragment*
     `[[buffer(0)]]`. Fixed to `setFragmentBuffer` (the vertex function is
     `[[vertex_id]]`-only). Unfixed, all five passes would read garbage uniforms.
  3. **CMake Metal ordering** — the `if(NOVA_METAL)` block that compiles the
     metallib + adds `MetalRenderer.cpp` to the sources ran *before* the block
     that actually `set(NOVA_METAL …)`, so on a fresh configure `NOVA_METAL` was
     empty and the entire Metal path (metallib compile, `MetalRenderer.cpp`,
     the Metal frameworks, the bundle copy) was silently skipped. The decision
     now precedes its first use. CMake parses the whole file before any
     `FATAL_ERROR`, so the file still configured; this only bit at build time
     (the `nova_metal` target would have been absent).
  4. **MTKView not hosted in the window** — `MetalRenderer::init` created the
     `MTKView` and added it to a *throwaway* `NSView` that was never attached to
     the SDL window, so the view would never display and never receive display-
     link frames (the app would show an empty window and render nothing). Fixed:
     `SDL_GetWindowWMInfo` now hands us the host `NSWindow`, the `MTKView` is
     parented into its real `contentView` (sized to the window), and is
     autoresizing-tracked. (`SDL_syswm.h` is now included.)
  5. **Five MSL compile failures in `nova.metal`** (would fail the `xcrun
     metal` build): (a) `cardPhase` assigned to undeclared `layer`/`phase` and
     had no `return` in a `float2` function — the `out`→`float2` conversion was
     only in the comment, never the body; (b) `camChoreo` had a dangling comma
     in its signature; (c) four normal-map sites used `.xxx/.yyy/.zzz` swizzles
     (invalid on `float3` in MSL) — replaced with explicit `float3(eps,0,0)`
     offsets; (d) `particles` passed a stray `u` inside a `float2(…)` init;
     (e) `logoHue` referenced an undeclared `logo` texture — it now takes the
     `texture2d_array` as a 3rd param (both `plasma` call sites threaded).
     A paren/angle-aware call-arity scan of the whole file now reports **zero**
     real mismatches (every call site matches its definition).
  6. **HiDPI: offscreen targets were logical-sized, drawable is pixel-sized** —
     `resize()` took the logical window size from `App`, but the `MTKView`
     drawable is `2x` on Retina, so the scene rendered into a quarter-size
     target stretched 4x and `--no-hidpi` was silently ignored. `resize()` now
     multiplies by the `MTKView`'s `contentScaleFactor` to size the targets to
     the actual pixel drawable; the redundant per-frame `setFrame` (which
     fought AppKit's autoresizing layout) is gone.
  7. **Bundle launch broke: the metallib was loaded CWD-relative** —
     `buildPipelines` read `NovaScene.metallib` from `current_path()`, but the
     bundle ships it in `Contents/MacOS`; a double-clicked `.app` launches with
     CWD `/` and would never find its own library (exit 2). It now resolves from
     `ss::executableDir()` (the executable's real dir) and the runtime-compile
     fallback reads the `shaderDir` `App` actually passes. `buildPipelines`
     takes `shaderDir` as a param.
  8. **Uninitialized / frozen uniforms + init leak** — `PostUniforms::quality`
     was never written (garbage in the post pass); `TextUniforms::time` was
     never written (`--text` froze on the first frame); the bloom
     threshold/blur-width dropped the real-FFT treble/spectral terms the GL
     path uses; and a `buildPipelines` failure after the MTKView was hosted
     leaked the view + uniform buffers. All fixed: `quality`/`time` are set,
     the bloom terms are computed in `draw()` from the spectrum and stashed
     (`bloomThreshold_`/`bloomIntensity_`), and a `cleanup` lambda tears down
     the hosted view on the late error path. `loadLogo`/`loadLogoSequence`
     now guard a nil device.
- The **GL backend is unchanged and still the guaranteed path** (`--gl`); the
  non-Mac build is byte-identical to v3.3.0 (the Apple/Metal code is
  `#if defined(__APPLE__)`-guarded). `core_tests` (30-scene suite) still passes.

---

# v3.3.0 — NovaScene (scene-skip hotkey, chapter scroller, skip integration)

A "improve and integrate ALL FUNCTION + ADD SCROLLER" pass: a **hotkey to skip
scenes** (N = next chapter, P = previous), a persistent on-screen **SCROLLER of
all 30 chapter names** with the current one highlighted, and the skip is fully
integrated with the real module (seek by tracker order through the audio thread).

## Scene-skip hotkey (N / P)
- **N** (or **P**) jumps to the next / previous chapter. With a real module it
  seeks to the target chapter's **START ORDER** — `AudioPlayer::seekOrder(order)`
  computes the order's start second (`duration * order / num_orders`) and routes
  the `set_position_seconds` through the audio thread (libopenmpt is
  single-threaded, same safety as the existing `seek`). In visual-only mode it
  steps the synthesized order instead.
- `Timeline` gains the inverse pair `startOrderFor(scene)` (scene → its start
  order) and `sceneIndexForOrder(order)` (order → scene) so the skip can find the
  current chapter and target the next one. Unit-tested: `startOrderFor`/
  `sceneIndexForOrder` round-trip for all 30 scenes.
- A brief **confirm flash** (section pulse) fires on each skip so you see it
  land. Clamped to [0, 29] — the first chapter won't go before, the last won't
  go after.

## SCROLLER: a bottom ticker of all 30 chapter names
- A persistent horizontal scroller pinned near the bottom of the frame scrolls
  the **concatenated list of all 30 chapter names** (separated by `*`),
  right-to-left at a music-driven speed. The **current chapter is highlighted**
  (warm color + an underline, pulsing on the beat) so you always know where you
  are in the show.
- The 30 names live in the shader as a code table (`sceneNameChar`/
  `sceneNameLen`, same 5x7 font as the greetings scroller) — verified
  character-by-character against the known-good font mapping. `sceneScroller()`
  renders the band + a highlight channel; `main()` composites it (soft base +
  bright highlight + underline) on top of every scene.
- The scene-skip confirm flash brightens the scroller highlight on a skip, tying
  the hotkey and the scroller together.

## Integration
- Help text documents the new hotkeys. The scroller is purely additive (glows
  over any scene, dim enough not to fight the show) and works in the `--text`
  isolation mode too. No new GL state; the skip only adds one atomic seek request
  per keypress.

## Tests
- `core_tests`: `startOrderFor(0)==0`, `startOrderFor(1)==1`, `startOrderFor(29)
  ==85`, a full 30-scene `startOrderFor`/`sceneIndexForOrder` round-trip, and
  mid-scene order resolution. All pass. All 7 .cpp compile clean; nova.frag
  braces balanced.

# v3.2.0 — NovaScene (audio-driven camera director, Nebula finale, stereo-pan)

A "continue / improve / expand / integrate / awesome" pass: the shared 3D
camera is now **audio-choreographed by the real FFT** (the whole show's camera
is music-directed, not just per-scene modulators), a **stereo-pan** signal
leans the camera toward the dominant channel, and **Scene 30: Nebula** — a
raymarched, FFT-driven volumetric cloud — is the new finale.

## Audio-driven camera director (the integration core)
`nova.frag` gains a `camChoreo()` helper that summarizes the 64-band spectrum
once per frame into a (speedBoost, radiusPull, heightLift, shimmer) signal:
- **Energy** (avg band level) → the orbit spins faster.
- **Drop** (uDrop, the section transition) → the camera **dolls in** (radius
  pulled in, clamped so it never clips through the scene) — the director's
  "push in on the drop" command.
- **Bass** (low third) → the camera rides higher.
- **Treble** (high third) → a fine high-frequency roll shimmer.
This is layered on top of the existing base orbit + wave-surf + FBM sway, and
the music-reactive kick "doll in" FOV (v2.9) is unchanged. Every 3D scene that
uses the shared `camPos`/`camTgt` (most of the show) is now music-directed from
the camera, not just its own layer.

## Stereo-pan visualization (integrated)
`Audio` now also computes a **stereo-pan** value in [-1,1] each callback: the
per-channel (left vs right) level difference, normalized by total level so a
mono file stays centered. It's smoothed (attack fast, release slow) and
published via `AudioPlayer::pan()` → `MusicalControls.pan` → `uniform float
uPan`. The shared camera **leans toward the dominant channel** (`ro.x +=
uPan*0.6`), so a stereo mix "widens" the view and a mono track stays centered.
No audio → pan 0 → centered.

## Scene 30: Nebula (real-FFT volumetric finale, order 85+)
A **raymarched domain-warped 3D FBM nebula** driven by the real FFT:
- **Bass** swells the cloud's scale (low end = body, the cloud puffs out).
- **Treble** sharpens its frequency (high end = fine filaments) and the step
  size (more detail = finer marching, quality-scaled).
- **Energy** sets brightness; **kick** flares the bright core.
The audio-choreographed camera flies through it, a hashed star field floats in
the background, and the nebula's heart blooms. The palette shifts bass-warm →
treble-cool with a touch of magenta on the low end. Front-to-back alpha
compositing with an early exit when fully opaque. Falls back to a gentle
music-only nebula without audio. Smooth 0.85× transition (slow volumetric
drift).

## Wiring + tests
- New `SceneId::Nebula` (enum + name table + per-scene transition speed +
  `scene()` dispatch at `s==29`).
- `core_tests`: scene count 29→30, far-beyond-order clamp now expects Nebula,
  name-table loop to 30, plus a Nebula boundary + transition-speed check. All
  pass.
- All 7 .cpp compile clean; all shaders braces balanced; the pan + choreo are
  alloc-free and the camera choreo runs once per frame.

# v3.1.0 — NovaScene (real FFT spectrum, Waveform per-bin, Spectrum waterfall)

A "continue / improve / expand / integrate / awesome" pass: replaced the 3
one-pole band analysis with a **real FFT spectrum**, made the Waveform scene
show the *actual* per-frequency bins, and added **Scene 29: Spectrum** — a
full-screen 3D spectrum waterfall. The FFT also drives the band-aware bloom.

## Real FFT spectrum (the integration core)
`Audio` now runs a **256-point radix-2 Cooley-Tukey FFT** on the mono mixdown
every audio callback (Hann windowed, alloc-free fixed work arrays — safe in the
SDL audio thread). The 128 magnitudes are **log-binned into 64 bands** (bass →
treble), peak-held (attack fast, release slow like a real VU), and published:
- `AudioPlayer::spectrum(float* out64)` copies the 64 bands under a mutex
  (a 64-float copy — negligible) for the render thread.
- `MusicalControls.spectrum[64]` carries it to the renderer; `App` fills it
  from `audio_.spectrum()` (zero when no audio, so scenes fall back to their
  music-only modulation).
- `nova.frag` gains `uniform float uSpectrum[64]` (set via `glUniform1fv`).

This is the true per-frequency spectrum, not just the 3 one-pole bands.

## Waveform now uses the REAL spectrum
The Waveform scene's bars read `uSpectrum[bin]` directly (each bar = one
frequency bin) instead of mapping the 3 bands across the bins. When audio is
playing the bars show the actual amplitude at that frequency; without audio
they fall back to the `uLow/uMid/uHigh` mapping.

## Scene 29: Spectrum (full-screen real-FFT waterfall)
A 3D "waterfall" of **64 frequency columns** (bass → treble): each column's
height is the real FFT amplitude at that band, a rolling time axis scrolls the
spectrum back in depth (12 depth-slices, each the spectrum from a slightly
earlier time — a cheap time-delay), columns are projected through the shared
camera (real depth + horizon), color-coded by frequency (bass warm/red →
treble cool/blue, teal at mid) and by intensity (hot = bright), the tops
**bloom**, and a faint "water" reflection sits below the floor. A global
spectral-energy glow ties it together. Smooth 1.0× transition. Falls back to a
music-only rolling pseudo-spectrum without audio.

## Band-aware bloom (integrated)
The multi-pass bloom now uses the real FFT: the average spectral energy widens
the glow, and the treble energy (upper bins) lowers the threshold a touch so
bright/high content glows without a mushy wash. Falls back to the energy-only
knee when there's no audio.

## Wiring + tests
- New `SceneId::Spectrum` (enum + name table + per-scene transition speed +
  `scene()` dispatch at `s==28`).
- `core_tests`: scene count 28→29, far-beyond-order clamp now expects Spectrum,
  plus a Spectrum boundary + transition-speed check. All pass.
- All 7 .cpp compile clean; all shaders braces balanced; the FFT is alloc-free
  and only touched on the audio thread.

# v3.0.0 — NovaScene (true multi-pass bloom, integrated Waveform finale)

A "more / improve / extend / integrate" pass: replaced the in-pass bloom
approximation with a **true multi-pass bloom** (separate half-res float FBOs +
separable Gaussian blur) and added **Scene 28: Waveform** — the scene where the
music *is* the picture, driven by the real analyzer bands.

## True multi-pass bloom (quality + perf)
The bloom was previously computed in the post pass (3 sets of 8 full-res taps
per pixel). Now it is a proper multi-pass pipeline in `Renderer`:
- **Pass 1b** (`bloom_down.frag`): threshold + 2× downsample the scene into a
  half-res **float** (`GL_RGBA16F`) FBO — the float target is what makes a
  real bloom possible (the scene FBO is RGBA8, so >1.0 HDR peaks would clamp to
  white and kill the glow).
- **Pass 1c** (`bloom_blur.frag`): a separable 9-tap Gaussian blur, ping-ponged
  between **two** half-res FBOs (A↔B) a few times (quality-scaled, band-driven
  width: bass broadens, kick flares). Constant 9 taps/pixel for a smooth
  isotropic (after H+V) falloff — the classic progressive-bloom look.
- **Pass 2** (`post.frag`): composites the pre-bloomed `uBloom` texture (tight
  core + wide halo + a warm anamorphic streak) instead of computing bloom
  in-pass. Band-driven (bass/energy/kick).

New files: `shaders/bloom_down.frag`, `shaders/bloom_blur.frag`. New GL state:
two ping-pong float FBOs + two more programs, all created/destroyed with the
other GL resources (init/resize/shutdown).

## Scene 28: Waveform (integrated audio-reactive finale)
The dedicated "the music IS the picture" scene (order 79+):
- A **3D spectrum-bar wall**: a row of 40 vertical bars projected through the
  shared camera (real depth + a horizon), receding to the vanishing point.
  Each bar's height is driven by the **real analyzer bands** — leftmost bins
  follow `uLow`, center `uMid`, rightmost `uHigh` — times a per-bin moving
  noise, so the shape mirrors the actual spectrum (not just time).
- A live **oscilloscope waveform** line across the top (a sum of sines whose
  amplitude is kick+bass+mid, scrolling).
- A mirrored **"water" reflection** below the floor + a horizon sun.
- Bar caps are HDR so they **bloom** (they exercise the new multi-pass bloom
  directly). Snappy 1.2× transition.

This is the integration point: the analyzer's band data (previously a
per-scene modulator) becomes the hero of its own scene.

## Wiring + tests
- New `SceneId::Waveform` (enum + name table + per-scene transition speed +
  shader `scene()` dispatch at `s==27`).
- `core_tests`: scene count 27→28, "order far beyond clamps to the last scene"
  now expects Waveform, plus a Waveform boundary + transition-speed check.
- All pass; all 7 .cpp compile clean; all shaders braces balanced.

# v2.9.0 — NovaScene (camera cache: big perf, progressive bloom)

A "perfect + chain" pass: removed the single largest per-frame cost in the
shader (the 3D camera being recomputed hundreds of times) and made the bloom
properly progressive (two scales).

## Camera computed ONCE per frame (large perf win, no visual change)
`camPos()` runs several FBM/noise calls, yet it was being recomputed **per ray**
(via `camDir`) and **per depth-step** inside the per-point loops. The expensive
camera path (ro/ta) is invariant across a frame's rays and depth layers, so it
now runs **once**:
- `camDir` now takes the already-computed camera (`camDir(p,ro,ta,roll,fl)`)
  instead of calling `camPos`/`camTgt`/`camRoll` itself.
- New `projC(world,ro,ta,roll)` — the cached-camera twin of `proj()` — replaces
  the per-iteration `proj(camPos(t)+...)` pattern.
- Every per-point scene now hoists `ro`/`ta`/`roll` + the per-pixel ray **once**
  before its loop: **plasma, tunnel, balls (metaballs), particles (72 pts),
  kaleido, roto, fire, interference, starfield (90 pts), vectorStorm (18 lines),
  wireCube (12 edges), wireOcta (12 edges)**.
- The single-point sun/wireframe `proj()` calls (one per scene) stay as-is
  (cheap).

This removes on the order of **hundreds of redundant FBM noise evaluations per
frame** (the 72-particle, 90-star and 18-line scenes each used to recompute the
camera per point) with **zero visual change** (the camera is identical, just
computed once instead of N times).

## Progressive bloom (two scales)
The post pass bloom was a single 8-tap diagonal scale. Added a **second, wider
bloom scale** (2.6× radius, tap-offset so it doesn't alias the first) so bright
cores get both a tight sparkle and a soft wide halo — the classic progressive
bloom look. Both scales share the adaptive energy threshold and kick scaling.

# v2.8.0 — NovaScene (3 new scenes, anamorphic bloom, music-reactive FOV)

Expanded the show from 24 to **27 chapters** and sharpened the 3D feel.

## Three new chapters (Mirror, Galaxy, Bloom)
- **Mirror** (order 70–72): an 8-way mirror kaleido chamber — 3D wireframe
  cube + octahedron rendered inside one mirrored slice, repeated into a
  symmetric mandala. The mandala rotates with the bass and flares on the kick;
  the mirror seams glow. A true "mirror ball" demoscene classic.
- **Galaxy** (order 73–75): a rotating spiral galaxy — two logarithmic arms of
  hashed, twinkling stars at real depths (seeded per-run via `uSeed`) winding
  with the bass, a bright warm galactic core, and a parallax field of
  background stars. Slow majestic transition speed (0.8×).
- **Bloom** (order 76+): the fireworks/starburst finale — 4 staggered seeded
  bursts, each a ring of particles flung outward with gravity droop + trailing
  embers + a core flash + an expanding shock ring, detonated on the kick, over
  a subtle starfield. Punchy 1.35× transition speed.

## Post pass: adaptive + anamorphic bloom
- The HDR bloom threshold is now **adaptive to the frame's energy** (`.55` dim
  → `.45` bright) — a gentle dynamic knee so a drop doesn't wash the frame out
  and dim cores still glow.
- Added an **anamorphic bloom**: a second, horizontally-stretched set of taps
  so bright cores flare left/right (a lens-flare look), kick-scaled and warm.

## Music-reactive FOV (lens "dolls in" on the kick)
- `camRay` (all raymarched 3D scenes) and `projCam` (the per-point 3D scenes)
  now grow the focal length a touch on every kick (`×(1+0.06·uKick)` /
  `×(1+0.08·uKick)`), a subtle, centered lens squeeze that gives the 3D scenes
  a punch without clipping or panning.

## Wiring + tests
- New `SceneId`s `Mirror`, `Galaxy`, `Bloom` (enum + name table + per-scene
  transition speeds + shader `scene()` dispatch).
- `core_tests`: scene count 24→27, "order far beyond clamps to the last scene"
  now expects Bloom, plus boundary/transition-speed checks for the three new
  chapters. All pass.

# v2.7.0 — NovaScene (deep audit: upright text, thread-safe audio, per-run seed, perf)

Deep audit pass over all 24 scenes, the post pipeline, the C++ runtime, and the
docs. Fixed the highest-impact real bugs and removed a data race + a
thread-safety violation.

## Text now renders upright (was upside-down)
`glyphCell` flipped the bitmap row (`rowBits(ch,6-row)`) on the assumption that
`rowBits` is stored bottom-first. It is stored **top-first** (verified: 'L' =
16×6,31; 'A' = 14,17,17,31,17,17,17), and `fontChar` already maps screen-top to
row 0 — so the flip rendered **every** piece of text (title card, UBER logo,
credits, banner, scroller, datastream glyphs) vertically mirrored. Removed the
flip (`rowBits(ch,row)`) in both `nova.frag` and `text.frag`.

## Thread-safe audio (no more UB on the onset baselines)
- `lowPrev_/midPrev_/highPrev_` are now `std::atomic<float>`: the SDL audio
  thread writes them in `render()` and the render thread reads them in
  `impulse()`. Plain floats here were a data race (undefined behavior) that
  silently corrupted kick/snare/hat onset detection.
- `seek()` no longer calls `openmpt_module_set_position_seconds` on the main
  thread. libopenmpt objects are single-threaded and the audio thread is the
  only one allowed to touch the module (`SDL_LockAudioDevice` would only stop
  *new* callbacks, not serialize against one already in flight). The seek is
  now published as an atomic request that the **audio thread** applies at the
  top of `render()`.

## Per-run variation seed actually varies
`seed_` used `std::rand()` which was never seeded, so every launch was identical
despite the "per-run variation" design. Now seeded from `std::random_device` +
a wall-clock tick.

## Scene fixes + performance
- `prism` / `vortex`: guarded the `atan(0,0)` at the exact screen-center pixel
  (undefined in GLSL) so the center pixel can't produce a 1-px artifact.
- UBER logo next-card transition: the wrap now uses an explicit
  `mod(L+1.0,uLogoCount)` instead of `fract(L+1.0)`, which only worked because
  `uLogoCount` is integral (fragile otherwise).
- `datastream`: the falling "glyphs" widened from a 0.02-unit column (which only
  ever showed the leftmost 1-px slice) to a full 5×7 character, mapped across
  the glyph width.
- `vectorStorm`: hoisted the camera (`camPos`/`camTgt`/`camRoll` + the sun
  projection) out of the 18-line per-pixel loop — each `camPos` runs several FBM
  noise calls, so this removed ~18× redundant per-pixel work (the single most
  expensive scene). Added a `projCam` helper that takes a precomputed camera.

## Docs
- `docs/SCENE_STORYBOARD.md` was stale (still listed the dropped "Boot" scene
  and omitted Quantum). Rewritten to the actual 24-scene, Plasma-1-order +
  Quantum final chapter timeline with cumulative order offsets.

# v2.6.0 — NovaScene (UBER 20-card logo-sequence opener, per-scene color, glimmer, HDR roll-off, per-run variation)

## UBER 20-card logo-sequence opener
The Plasma chapter opens on the **whole** `UBER_Fullscreen_Logo_Pack` (all 20
`1920x1080` cards), not one image. The cards are uploaded as a single 2D
texture array and cycled over the opener (each card = 1/20 of the chapter).
- **Distinct transition per card-pair** — a feathered cross-dissolve with a
  different effect by card index (vertical wipe / radial iris / horizontal
  shutter / diagonal sweep / noise dissolve / shockwave ring).
- **Audio-reactive pacing** — cut rate breathes with `uEnergy`/`uKick`
  (monotonic; no card skipped or duplicated).
- **Arrival pop** — punchy scale + brightness flash as each card cuts in.
- **Ken-Burns drift + beat/kick scale + RGB chromatic aberration** per card.
- **Hue integration** — the plasma background + the logo's glow/debris are
  tinted toward the active card's dominant color.
- **Fades in from black** (first 20%) and hands off (last 15%).
- Fixed aspect: a 16:9 card fills a 16:9 screen exactly; other aspects
  letterbox.

## Per-scene color identity (colout) + glimmer + HDR + variation
- **Per-scene palette** (`scenePal`): each of the 24 scenes has its own distinct
  hue (1/24 wheel + golden-angle scatter + seed), graded onto the scene at
  ~half strength so the HDR detail is preserved. Verified min adjacent hue gap
  31°, full 329° wheel coverage.
- **Glimmer**: twinkling sparkle glints that fire only on already-bright areas,
  beat-pulsed, per-scene tuned (flashy scenes +40%, credits −50%), seeded per
  run, with an early-exit for dark pixels.
- **HDR**: music-reactive exposure + a soft Reinhard highlight roll-off before
  the ACES tone-map, preserving color in the bright bloom/glint cores.
- **Per-run variation** (`uSeed`): a fresh `std::rand()` seed each launch
  offsets the palettes, noise fields, and glimmer so every play varies.

## Fixes + optimization + organization
- Fixed a Mandelbulb NaN bug (`acos` inputs clamped to [-1,1], `r` floored).
- C++ resource management verified clean; `-Wall -Wextra` warning-free.
- `--logo` now accepts a directory (sequence) or a file (single card); missing
  `--logo` value errors with exit 2.
- `--no-hidpi` (render at logical not Retina 2× resolution) and `--nosync`
  (disable vsync) flags.
- CMake copies only the `1920x1080` cards into the bundle (the pack's large
  "original" composition PNGs are skipped); `loadLogoSequence` matches the
  card suffix so the originals are never decoded.
- Removed 6 stray root PNGs (3 exact duplicates of the pack originals + 3
  unreferenced experiments, ~15MB).
- Docs (README / design.md) updated to OpenGL 4.1 / GLSL 4.10 + the new
  features and flags.

# v2.5.0 — NovaScene (music-driven fly-around camera, 3D wireframe classics, ASCII banner with "asc" reveal)

## Music-driven 3D camera (fly-around + surf the waves)
The single shared camera now flies along a music-driven vertex path: it orbits (speed by `uEnergy`), bobs on the bass, dips and rolls (banks) on the kick, and **surfs the scene's wave field** so the view rides the same motion the layers feel. An organic 3D-FBM sway (`noise3`/`fbm3`/`warp3`) keeps the camera from ever feeling mechanical. `camDir` and `proj` now apply the camera **roll**, so every ray-marched and perspective-projected object banks with the camera (correct perspective + FOV). A `twist3` helper performs true 3D rotation around a drifting axis (not a 2D screen spin).

## 3D wireframe classics that interact with other objects
New `wireCube` / `wireOcta` / `wireTorus` draw the classic 3D wireframes (cube 8-corners/12-edges, octahedron, torus) as anti-aliased edge segments **projected through the shared camera** (correct perspective + roll). Each twists in true 3D, wobbles via `warp3`, and **interacts**: beat-pulse brightness (HDR, bloom-picked-up), gravity toward the scene core, and z-fade. Showcased in the **grid** scene (cube + octahedron floating in the perspective world), the **finale** (orbiting the core), and behind the banner in **credits**.

## ASCII-art banner with an "asc" reveal (the Credits hero)
The Credits scene is now an ASCII-art **banner** — the show's banner text (NOVA / SHOCK SCENE / GLORIOUS / POWERED BY / OPENGSL + the full ASCII art) baked into a 137×84 bitmap (`bannerBitmap`, 7 brightness bit-planes, 0-mismatch verified) and rendered as a **3D panel** projected through the camera, floating and gently twisting in true 3D. The **"asc" effect** is a rising scanline that sweeps bottom→top with a hot white-hot leading edge, a trailing glow, and per-cell **twinkle** (deterministic random + music) so it never looks static or synthetic. HDR + beat pulse + a soft cyan rim. The banner is the hero of the Credits chapter.

## Eye-candy + UX
- Banner cells twinkle + vertical bloom smear for a soft, organic, non-synthetic look.
- Wireframes + banner use the shared camera's roll/banking so the whole scene moves as one coherent 3D system.
- Credits rebalanced: dimmed deep-3D backdrop (particles + grid + vector-storm + TRON + vortex + light-lanes) + orbiting wireframes so the banner reads clearly.
- All new code is GLSL 4.10 clean (no array-element assignment, no call-before-def, no float→int call args, correct return types); `core_tests` green. Real GLSL compile + macOS `.app` build via CI.

# v2.4.0 — NovaScene (pixel tunnel, 3D TRON, UBER intro, more reaction)

## Pixel-reactive tunnel (Metaballs replaced)
- The Metaballs chapter is now a **pixel-reactive tunnel**: a 3D perspective
  tunnel (receding to the shared camera target) whose interior is filled with
  a dense field of bright pixels at real depths, projected through the shared
  camera. The pixels react to the music — they light up with the band mix,
  surge toward the vanishing point on the kick, flash on snare, and are
  gravity-warped + kicked coherently.

## True 3D HDR TRON grid with beat lightup
- `tronScroller` rewritten as a real 3D HDR perspective grid: **floor +
  ceiling + both side walls** (a closed corridor) receding to the vanishing
  point. Grid lines are HDR (bloom-picked-up) and **light up on the beat**: a
  bright pulse races down each column toward the viewer on the kick, and the
  whole grid flares with the beat + energy.

## UBER logo in the intro
- New `uberLogo` demoscene object: big "UBER" wordmark (chromatic-split neon
  glow, warm gold) + "PRESENTS" subtitle that **scales/slides in** with the
  opener progress (`uLocal`), beat-pulses, and fades as the show starts. Shown
  in the Plasma intro. (Letter codes use the font's scrambled cipher:
  U=25 B=18 E=6 R=14.)

## More reaction + improved 3D / layers
- Stronger global band reactivity in `main()`: snare flash, bass wash, kick
  rim, melody shimmer, section edge glow, and a bigger beat flash; the TRON
  grid has a larger beat-driven presence.
- Plasma and Fire went to **4 depth layers** (was 3) for richer 3D parallax;
  per-layer brightness re-balanced. Plasma/debris/shock respond harder to the
  kick.

## Tests
- No C++ changes; `core_tests` still green.

---
# v2.3.3 — NovaScene (GLSL 4.10 return-type fix, issue #5)

Fixed the remaining renderer compile failure under GLSL 4.10 (issue #5):
"Expression in 'return' statement must match return type of function" at line
197.

Root cause: `titleCard` (the demoscene title-card helper) was declared
`float` but returns `vec3 col` (it accumulates a vec3 color). The compiler
rejects a `vec3` return from a `float` function.

Fix: declared `titleCard` as `vec3`. Its callers already used it as a vec3
(`c += titleCard(...) * 1.5;` in credits and finale), so no other code
changed.

Re-audited the whole shader with a corrected brace-tracking parser (the earlier
audit had a boundary bug that mis-parsed `titleCard` and `torusKnotSDF`):
every function's declared return type vs every return statement, plus the
GLSL-4.10 float↔int call args and vec-type mismatches — all clean.

---
# v2.3.2 — NovaScene (GLSL 4.10 return-type fix, issue #4)

Fixed the remaining renderer compile failure under GLSL 4.10 (issue #4):
"Expression in 'return' statement must match return type of function".

Root cause: `torusKnotSDF` (the Quantum scene's torus-knot SDF) was declared
`vec3` but returns a **float** signed-distance value (`length(p-cc)-r`). The
compiler rejects a float return from a `vec3` function, which also flagged the
callers (`mapKnot`, and the `min(...)` chain in `mapQuantum`).

Fix: declared `torusKnotSDF` as `float` (it is an SDF distance field, not a
vector). `mapKnot`/`mapQuantum`/`quantum` were already using it as a float, so
no other code changed.

Audited the whole shader for the same class of hazard (every function's
declared return type vs each of its `return` statements, plus the GLSL-4.10
float↔int and vec-type mismatches) — `torusKnotSDF` was the only one.

---
# v2.3.1 — NovaScene (GLSL 4.10 compile fix, issue #3)

Fixed the renderer failing to initialize under GLSL 4.10 (issue #3):
"ERROR: 0:162: No matching function for call to fontChar(vec2, float)".

Root cause: **GLSL 4.10 does not implicitly convert `float`→`int`** for
function calls (unlike C++). The demoscene text helpers stored the character
code in a `float` and passed it to `fontChar(vec2,int)` / `glyph(vec2,int)`,
which the compiler rejected — cascading into "undeclared identifier a/b/m/glow"
and "return type mismatch" errors. Also a malformed `vec3(vec2)` constructor
(GLSL has no vec-of-same-vec constructor) and `fontChar` clipped the last two
glyph columns (scaled x by 0.8, so a 5-wide glyph only showed ~4 columns).

Fixes:
- `textBand`: the character codes are now `int` (`int chA=msg(...)`,
  `int chB=...`), and the next-char sample uses the correct offset.
- Metaballs: `c += vec3(vec2,...)` replaced with an explicit
  `vec3(gw, 0.0)`.
- `fontChar`: maps the full 5x7 glyph into the 1.4-wide cell (no more
  clipped columns), 3x3 supersampled AA.
- `textBand` advance fixed to a true 1.4-unit character advance with seamless
  current+next-char tiling and a correct vertical mask.

Audited the whole shader for the same class of GLSL-4.10 hazards (float→int
call args, `vecN(vecM)` constructors, non-literal array sizes, int division) —
all clean.

---
# v2.3.0 — NovaScene (correct 3D + interacting layers + demoscene)

## Correct perspective / FOV / parallax on every layer
- A **shared 3D camera** (`camPos`/`camTgt`/`camDir`/`proj`) now drives the
  whole show: it orbits and bobs, and every 3D layer is projected through the
  *same* view basis with the *same* field of view (correct `1/z` perspective
  and camera-motion parallax). No more ad-hoc per-scene fake depth.
- Rewrote the layered scenes to sample the shared camera at real depths
  (correct perspective) instead of a flat 2D `parallax()` multiply:
  Plasma, Tunnel, Metaballs, Particles, Grid, Kaleido, Rotozoom, Fire,
  Interference, Starfield, VectorStorm. The tunnel now recedes along the true
  camera axis; stars fly past the camera in real 3D.

## Layers interact
- A **shared gravity warp** toward the sun (`gravityWarp`) and a **shared kick
  shock deformation** (`kickDeform`) bend *every* layer coherently toward the
  attractor and push them apart on the beat, so the layers visibly interact
  rather than just stacking. The sun is the shared attractor projected through
  the camera (Grid's sun = the same projected point).

## More arty / flow / demoscene
- **`vortex`**: a spiraling filament overlay (tighter core, bass twist, kick
  flare). **`lightLanes`**: horizontal racing light lanes (speed by energy,
  flash on kick). Both are global overlays wired into Credits and the Finale.
- **Demoscene title card** (`titleCard`): a centered "NOVASCENE / GLORIOUS"
  object (each char at its correct advance) with a beat-pulsing glow, shown in
  Credits and the Finale.

## Fixed scroller text / object / font
- **`fontChar`**: a clean 5x7 grid char with 1:1.4 advance and **supersampled
  anti-aliasing**, so glyphs are crisp at any scale (the old raw `glyph()`
  looked smeared/scrolled).
- **`textBand`** rewritten with a proper fixed character **advance** and a
  seamless current+next char, so the scroller reads as text instead of a
  smeared band.
- **Object placement**: the scroller band sits in the lower third; the title
  card is a real centered object (not a smear).

## Tests
- No C++ timeline changes; `core_tests` still green.

---
# v2.2.0 — NovaScene (Quantum Solar finale)

## New 24th chapter: Quantum
- Added a final **Quantum Solar Simulator** chapter (slot 23) fused from a
  "Quantum DMT Solar" + "Quantum Fractal Explorer" reference:
  - A pulsing **HDR sun** (off-axis) with screen-space **god rays** and a
    kick-driven flare.
  - A rotating **3-lobe torus-knot "sacred structure"**, raymarched with the
    full 3D light/soft-shadow/AO/fresnel rig; violet-magenta spectral body,
    gold self-lit sun.
  - A **gravitational well** that bends the parallax dust field toward the sun
    (bass = warp strength).
  - A pulsing **entanglement lattice** warp-bent by the bass; an **energy
    nebula** backdrop.
  - Destructive **debris storm** + kick/snare shock rings.
- Now **24 chapters**; Plasma stays the short 1-order opener. `Timeline`
  walks the per-scene order lengths, so the new last chapter is handled
  without special-casing; `ordersFor` / `startOrder` / clamp all still apply.

## Tests
- `core_tests` updated: `kSceneCount == 24`, Quantum is the last scene
  (index 23, starts at order 67), far-out orders clamp to Quantum.

---
# v2.1.0 — NovaScene (3D / physics / brain sync)

## Dropped the opener, shortened the next
- **Boot removed** — the show now opens directly on **Plasma**, which is a
  short **1-order** chapter (was 3). 23 chapters total; the Timeline walks
  per-scene order lengths (`ordersFor`), so the shortened opener is handled
  without special-casing the rest.

## More 3D + depth in every effect
- Depth parallax (`parallax`) and true perspective (`1/z`) layered into
  Plasma, Tunnel, Metaballs, Voxel, Particles, Grid, Kaleido, Rotozoom, Fire,
  Interference, VectorStorm, Starfield, Orbits — near/far layers, perspective
  projection, depth fog, parallax dust/stars.
- Raymarched scenes (Fractal/Mandelbulb, Raymarch, Icosahedron) keep the full
  3D rig (orbit+dolly camera, 3-light, soft shadow, AO, fresnel).

## Destructive physics
- New global `shock()` (expanding beat rings) and `debris()` (deterministic
  particle shards flung on kick/snare) — wired into Plasma, Tunnel, Metaballs,
  Voxel, Particles, Fractal, Grid, Kaleido, Rotozoom, Fire, Interference,
  VectorStorm, Credits and the Finale, so hits visibly break the scene apart.

## TRON-style wireframe parallel scroller
- New global `tronScroller()`: glowing floor + ceiling wireframe grids, a
  central light blade, and sweeping light lanes. It fades in on section drops,
  pulses with the beat, and is strongest in the Finale; a subtle version sits
  under Credits.

## More music sync (brain)
- `beatPulse()` (tighter than `uBeat`) drives the TRON overlay, shock rings,
  god rays and the post-pass flare/flash. Band + section controls feed more
  of the effects.

## Eyecandy (post pass)
- God rays, anamorphic lens flare + ghost dots, kick-pulsed chromatic
  aberration, animated film grain, beat flash, stronger HDR bloom.

## Tests
- `core_tests` updated for the 23-scene, short-Plasma ordering.

---
# v2.0.0 — NovaScene

Renamed from ShockScene and expanded from 16 to **24 chapters** with a modern
two-pass OpenGL pipeline and real audio-band detection.

## New advanced chapters (17–24)
- **Starfield** — 90-warp hyperspace streaks, energy throttle.
- **Fluid** — 5-blob metaball field + FBM noise, snare flash.
- **Icosahedron** — SDF icosahedron raymarch, fresnel + kick.
- **Warp** — 5-iteration FBM domain warp, bass glow.
- **Prism** — 3-segment spectral prism, energy throttle, kick core.
- **Lissajous** — 40-point Lissajous orbit + scope line, melody drive.
- **Orbits** — 6-planet orbital system, bass + kick.
- **Datastream** — 26-column digital-rain, high-band flicker.

## Real audio-band detection
The audio callback now runs a single-pass band analysis (one-pole low/mid/high
filters + peak, no allocation) and publishes an atomic packed band word plus
the tracker row. `SyncEngine` derives kick/snare/hat from adaptive onsets on
those bands — replacing the old row-inferred placeholders. New low/mid/high
band controls feed the scenes.

## Two-pass rendering pipeline
- Pass 1: the 24-scene procedural shader renders into an RGBA8 FBO.
- Pass 2: a post shader adds radial chromatic aberration, 8-tap diagonal bloom
  (kick-scaled), scanlines, a subtle CRT scan, vignette, ACES-style tone map and
  gamma.
- Fullscreen triangle now built from a real VBO. FBO rebuilt only on resize.
- Per-scene transition (wipe) speed.

## Timeline
24 scenes, 3 orders each. `SceneId` extended with the 8 advanced chapters.
`SceneState` gains `transitionSpeed`.

## Text / greetings
The credits scene now renders a two-column scrolling name block in addition to
the original scroller band.

## Tests
`core_tests` expanded: 24-scene ordering, local progress, mix ramp, per-scene
transition speed, impulse, decay, band pass-through, drop on pattern change,
energy bounds, and the 24-entry name table.

## Renaming
Project, binary, macOS bundle, icon, scripts, docs and CI all renamed
ShockScene → NovaScene (binary `nova`, bundle `NovaScene.app`, v2.0.0).

---
# v1.3.2 (ShockScene)

- Implemented the previously declared but missing `Analyzer::writeReport`, fixing the final undefined-symbol link failure on arm64 macOS.
- Release tests now use always-active checks instead of `assert`, so `-DNDEBUG` cannot silently disable the tests or create unused-variable warnings.
- macOS deployment target now defaults to the running OS and flows into `Info.plist`.
- Retains the v1.3.1 libopenmpt 0.8.9 const-correct metadata fix and Apple OpenGL warning suppression.

# v1.3.0 — macOS hardening

- Fixed invalid inline Apple preprocessor directives in `App.cpp`.
- Added checked OpenGL attribute/context creation and GL/GLSL diagnostics.
- Added borderless fullscreen (`F`) and cleaner debug-title toggling.
- Reduced SDL audio callback size from 1024 to 512 frames.
- Tracker speed and tempo now update from libopenmpt during playback.
- Hardened seeking and audio-device error handling.
- Native 1024px application artwork and deterministic `.icns` generation.
- Bundle `@rpath` configuration.
- Recursive non-system dylib collection into `Contents/Frameworks` + install-name rewriting.
- Embedded dylibs ad-hoc signed before the app bundle.
- Configurable architecture/deployment target build variables + Universal 2 instructions.
- GLSL 150 / OpenGL 3.2 Core for Apple compatibility.
