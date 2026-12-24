# Architecture

## Threads

**Audio callback** (never waits for another thread): `Mixer` renders one or two decks, `SpectrumAnalyzer`
runs, results go out through lock-free `TripleBuffer`s, onsets through atomics that the render
thread consumes with `exchange`. New decks arrive, and finished ones leave, by atomic pointer.

**Worker:** loads and analyses the next module.

**Main thread:** events, `SyncEngine` (envelopes, beat phase), `Director` (chapter),
`FrameBuilder` (uniform block), renderer.

## Audio analysis (`src/Spectrum.cpp`)
1024-point real FFT, Stockham radix-2 on 512 complex values, four lanes wide through
`src/Simd.hpp` (NEON / SSE2 / scalar). 64 log-spaced bands from 40 Hz to 16 kHz with
automatic gain. Kick, snare and hat come from spectral flux in their own bands, measured
against each band's recent hits.

## Beat matching
`analyze` (`src/Library.cpp`) plays a module about a thousand times faster than real time. A module's
rows are an exact time grid, so only one question is open: which rows are beats. Autocorrelation of
the onsets per row gives rows per beat; the strongest row gives the phase, and the bar. It also
finds loudness and the bars to mix in and out at.

`Mixer` (`src/Mixer.cpp`) then:
1. waits for the first row of a bar on the playing deck, and starts the new deck there (1 ms steps);
2. sets the new deck's `play.tempo_factor`, which changes tempo but not pitch, to match, at half or
   double time if that is closer;
3. trims it by up to 2 % while the crossfade runs so that both decks have played the same number of beats;
4. swaps the bass halfway, then eases back to the tempo the track was written in.

The overlap is 16, 8 or 4 beats, shorter the further apart the tempos are.

## Time
- `SmoothClock` follows the audio position without its 10 ms steps.
- Beat phase comes from the row and the analysed beat length, interpolated inside the row.
- Speeds that depend on music are **integrated** in `FrameBuilder` (`uFlow`, `uBassFlow`,
  `uKickFlow`, `uSpin`). Never write `uTime*(a+uBass)` in a shader: the picture jumps
  whenever the bass changes, by more the longer the show has run.
- `Director` counts rows played, not song position, and cuts at the first new pattern after 32 beats.

## Rendering
One graph, two backends (`src/Renderer.cpp`, `metal/MetalRenderer.mm`):

    simulation                      fixed 60 Hz steps, only while its chapter shows
    chapter A, and B while mixing   RGBA16F, dynamic resolution
    composite                       RGBA16F, native: FXAA, shock waves, transition, trails
    bloom                           6 levels, 13-tap down, 3x3 tent up, R11G11B10F
    post                            aberration, streak, ghosts, shafts, bokeh, tone map, HUD

`shaders/scene.frag` is compiled once per chapter with `kScene` constant, so each program
contains one effect. `ResolutionGovernor` lowers only the chapter resolution under load.

## Simulations and bodies
`src/SceneGraph.hpp` lists what each chapter needs; both backends execute it.

- **Fluid, Fire:** incompressible Navier-Stokes on a 256-row grid: RK2 semi-Lagrangian advection,
  vorticity confinement, 28 Jacobi pressure sweeps, projection. Fire adds buoyancy, cooling and soot.
  Dye and heat ride on a 512-row grid.
- **Interference:** the 2D wave equation, 4 substeps per step, nine-point Laplacian, absorbing border.
- **Particles:** 65536 bodies with position and velocity in float textures.
- **Quantum box:** psi lives in a 1280 x 801 float texture, 80 slices of 160 x 80 plus one row that stores
  the last measurement. Real and imaginary part leapfrog at dt 0.28. Particles use the solver's own
  current between cells, so the cloud stays distributed as |psi|^2 to within a few percent.
- **Eigenstate tables:** a 2048 x 4 float texture with r R(r) and the normalised Legendre function for the
  current state and the next. The volume is evaluated from these per pixel; there is no 3D grid.
- **State:** one 32-bit float buffer shared by Gray-Scott, the Schrodinger equation (real and imaginary
  part leapfrogged, absorbing border), the double pendula, ice growth, the superfluid and the
  sparks. It is cleared when its owner changes, so two neighbouring chapters must not both use it.
- **Prism:** beam tracing. Glass patches are refracted by Snell's law at 18 wavelengths; brightness
  is patch area over landing area.
- **Mirror ball:** lamp to facet to wall, for every facet and four lamps.
- **Starfield, Galaxy, Fireworks, embers:** closed-form 3D motion evaluated per body.

`shaders/points.vert` draws bodies as quads stretched over the shutter time, additively, on top
of the chapter image.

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
4. Add a row to `docs/SCENE_STORYBOARD.md`, then `tools/screenshots.sh build/nova N` for the README picture.
