# Architecture

## Threads
**Audio callback** (never allocates, never locks): libopenmpt decodes, `SpectrumAnalyzer`
runs, features go out through a lock-free `TripleBuffer`, onsets through atomics that the
render thread consumes with `exchange`. Seeks are requests; only this thread touches the module.

**Main thread:** events, `SyncEngine` (envelopes, beat phase), `Timeline` (chapter),
`FrameBuilder` (uniform block), renderer.

## Audio analysis (`src/Spectrum.cpp`)
1024-point real FFT, Stockham radix-2 on 512 complex values, four lanes wide through
`src/Simd.hpp` (NEON / SSE2 / scalar). 64 log-spaced bands from 40 Hz to 16 kHz with
automatic gain. Kick, snare and hat come from spectral flux in their own bands, measured
against each band's recent hits.

## Time
- `SmoothClock` follows the audio position without its 10 ms steps.
- Beat phase comes from the tracker row, interpolated inside the row.
- Speeds that depend on music are **integrated** in `FrameBuilder` (`uFlow`, `uBassFlow`,
  `uKickFlow`, `uSpin`). Never write `uTime*(a+uBass)` in a shader: the picture jumps
  whenever the bass changes, by more the longer the show has run.
- `Timeline::setSongOrders` fits all chapters into the loaded module and cuts on 16-row boundaries.

## Rendering
One graph, two backends (`src/Renderer.cpp`, `metal/MetalRenderer.mm`):

    chapter A, and B while mixing   RGBA16F, dynamic resolution
    composite                       RGBA16F, native: transition + feedback trails
    bloom                           6 levels, 13-tap down, 3x3 tent up, R11G11B10F
    post                            aberration, streak, ghosts, tone map, grain, HUD

`shaders/scene.frag` is compiled once per chapter with `kScene` constant, so each program
contains one effect. `ResolutionGovernor` lowers only the chapter resolution under load.

## Shaders: one source
`shaders/*` is the only hand-written shader code. `tools/gen_msl.sh` turns it into
`metal/generated/*.metal` (glslang, then SPIRV-Cross). Run it after every shader change;
`--check` validates both targets and runs in CI.

`FrameBlock` (`src/FrameBlock.hpp`) and `uniform Frame` (`shaders/common.glsl`) must match.
The OpenGL backend refuses to start if their sizes differ.

## Adding a chapter
1. Append it to `SceneId` and `Timeline::name` (at most 15 characters, `A-Z 0-9`).
2. Add the function and a `case` in `scene.frag`; for raymarching add a branch in `map()`.
3. `tools/gen_msl.sh`, build, `nova --capture out --chapter N`.
