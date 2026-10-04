# NovaScene

A compact C++20 / macOS / OpenGL demoscene production directed around S3M tracker
state. NovaScene reads tracker order/pattern/row information from libopenmpt and
turns that musical structure into deterministic scene cuts, transitions,
envelopes and procedural shader motion — and it runs **24 synchronized
chapters** through a two-pass OpenGL 4.1 / GLSL 4.10 pipeline (scene → FBO →
HDR post). The opener cycles a **20-card UBER logo sequence** (pre-rendered,
cycled with distinct transition effects, audio-reactive pacing, per-run
variation, glimmer, and per-scene color identity).

Copyright (c) 2026 Ulf Bertilsson. Code is MIT licensed; bundled third-party
dependencies and optional music stay under their own licenses.

## Effects and production logic

  The show opens on **Plasma** (the UBER logo opener) and runs **30
  synchronized chapters**. Plasma is a short 1-order opener; every other chapter
  is 3 tracker orders.

1. **Plasma** — the UBER logo opener: the 20-card pre-rendered logo sequence
   (cycled with distinct per-pair transition effects, audio-reactive pacing,
   arrival pop, hue-tinted plasma), over a 3-layer domain-warped plasma
   background that fades in from black (short opener).
2. **Tunnel** — 3D perspective tunnel, vanishing-point core, forward shock ring.
3. **Metaballs** — depth-scaled 3D ball field, snare fracture shock + debris.
4. **Voxel** — perspective heightfield, camera bob on kick, craters, sky.
5. **Particles** — 3D particle galaxy (real depths), kick burst.
6. **Fractal** — pure-3D raymarched Mandelbulb, lighting/shadow/AO, debris.
7. **Grid** — perspective neon floor + sun + sky/stars, kick shock ring.
8. **Raymarch** — SDF torus + sphere, 3-light rig, soft shadow, AO, fresnel.
9. **Kaleido** — 4-depth nested mirror chamber, shock + debris.
10. **Rotozoom** — 4 stacked checker planes at depth (parallax), kick shock.
11. **Fire** — 3-depth flame layers + rising embers, snare shock.
12. **Interference** — 3-depth dual-source ripple field, shock.
13. **VectorStorm** — layered-depth vector lines + oscilloscope + greets.
14. **Credits** — scroller + two-column name block + subtle TRON floor.
15. **Finale** — tunnel + particles + kaleido + roto + TRON grid + full debris storm.
16. **Starfield** — 90-warp hyperspace streaks + tint, energy throttle.
17. **Fluid** — 7-blob field + FBM + caustics, snare flash.
18. **Icosahedron** — SDF icosahedron + orbiting sphere, 3-light rig, shadow/AO.
19. **Warp** — 5-iteration FBM domain warp, 2 octaves, bass glow.
20. **Prism** — 3-segment spectral prism, energy throttle, kick core.
21. **Lissajous** — 40-point Lissajous orbit + scope line, melody drive.
22. **Orbits** — 6-planet 3D ellipses + corona, bass + kick.
23. **Datastream** — 26-column digital-rain with falling glyphs, high-band flicker.
 24. **Quantum** — Quantum Solar Simulator: a pulsing HDR sun (god rays)
     with a rotating 3-lobe torus-knot "sacred structure" (full 3D light/shadow/
     AO), a gravitational well bending parallax dust toward the sun, a pulsing
     entanglement lattice warp-bent by the bass, an energy nebula, and a
     kick/snare debris storm.
 25. **Mirror** — an 8-way mirror kaleido chamber: 3D wireframe cube + octahedron
     inside one mirrored slice, repeated into a symmetric mandala. The mandala
     rotates with the bass and flares on the kick; the mirror seams glow.
 26. **Galaxy** — a rotating spiral galaxy: two logarithmic arms of hashed,
     twinkling stars at real depths winding with the bass, plus a bright warm
     galactic core and a parallax field of background stars.
 27. **Bloom** — the fireworks/starburst finale: 4 staggered seeded bursts,
     each a ring of particles flung outward (with gravity droop) + trailing
     embers + a core flash + an expanding shock ring, detonated on the kick,
     over a subtle starfield.
 28. **Waveform** — the integrated audio-reactive finale: a 3D spectrum-bar
     wall whose bars are driven by the **real FFT spectrum** (one bar per
     frequency bin), a live oscilloscope waveform line, a mirrored "water"
     reflection, and a horizon sun. This is where the music becomes the picture.
  29. **Spectrum** — a full-screen, audio-reactive **3D spectrum waterfall**:
      64 frequency columns (bass → treble) whose heights are the **real FFT
      amplitudes**, rolling back in depth like an oscilloscope-on-steroids,
      color-coded by frequency (bass warm, treble cool) and intensity, with
      blooming tops and a "water" reflection.
 30. **Nebula** — a 3D **raymarched FBM nebula** driven by the real FFT: the
      **bass** swells the cloud's scale, the **treble** sharpens its filament
      detail, **energy** sets brightness, and the **kick** flares the core. The
      audio-choreographed camera flies through it, a star field floats in the
      background, and the heart blooms. The volumetric finale.

 **Every chapter is more 3D**: a single **shared 3D camera** that is itself
 **audio-choreographed** (the real FFT drives its orbit speed, radius/doll-in on
 a drop, height on the bass, and a treble shimmer; the stereo **pan** leans it
 toward the dominant channel) projects all layers through the same view basis
 and field of view with correct `1/z` perspective and camera-motion parallax —
 the layered scenes (Plasma, Tunnel, Metaballs, Particles, Grid, Kaleido,
 Rotozoom, Fire,
Interference, Starfield, VectorStorm) are sampled at real depths. The
raymarched scenes carry full 3D lighting.
**The layers interact**: a shared gravity warp toward the sun
(`gravityWarp`) and a shared kick shock deformation (`kickDeform`) bend every
layer coherently toward the attractor and push them apart on the beat, so the
layers visibly interact rather than just stacking.

**Destructive physics** is global: `shock()` (expanding beat rings) and
`debris()` (deterministic particle shards flung on kick/snare) run in the key
scenes, so impacts visibly break the scene apart. A **TRON-style wireframe
parallel scroller** (glowing floor + ceiling grids, a central light blade and
sweeping light lanes) is a global overlay that fades in on section drops and
pulses with the beat (strongest in the Finale).

A global scroller overlay (rails + FBM back-glow), a procedural FBM grain and
post-grade material polish, plus prism glyph panels and a music-reactive vector
glyph rain run on top of every chapter.

**Arty / flow / demoscene**: a spiraling `vortex` filament overlay and
`lightLanes` racing light lanes (both global, wired into Credits and the
Finale), and a demoscene **title card** (`titleCard`) — a centered
"NOVASCENE / GLORIOUS" object with a beat-pulsing glow. The scroller text uses
a crisp anti-aliased `fontChar` at a fixed character advance (readable, not a
smeared band).

 Short order-locked dissolve/wipe transitions join the chapters (per-scene wipe
 speed). The audio thread exposes atomic tracker snapshots **and** a packed
 band-impulse word (low/mid/high/level); `SyncEngine` converts those into
 decaying kick, snare, hat, bass, melody, low/mid/high band and section
 controls. It also runs a **real 256-point FFT** on the mono mixdown (Hann
 windowed, radix-2, alloc-free in the audio callback) and log-bins the 128
 magnitudes into **64 spectrum bands** — the true per-frequency spectrum that
 drives the Waveform + Spectrum + Nebula scenes and the band-aware bloom — and
 a **stereo-pan** value (-1..1) from the per-channel level comparison, which the
 shared camera uses to lean toward the dominant channel (the "stereo image").
 The camera is itself **audio-choreographed**: the real FFT drives its orbit
 speed (energy), its doll-in on a drop, its height on the bass, and a treble
 shimmer. `Timeline` uses tracker orders, not wall-clock guesses, so seeking
 and tempo changes stay visually coherent.

## Rendering pipeline

Two-pass OpenGL 4.1 Core / GLSL 4.10, **true HDR**:

- **Pass 1** — the 28-scene procedural shader renders **unbounded HDR light**
  into an RGBA8 FBO. The three raymarched scenes (Fractal, Raymarch,
  Icosahedron) are genuine 3D: an orbiting + dollying camera, signed-distance
  raymarching, **soft shadows**, **ambient occlusion**, and a 3-light rig (warm
  key + cool fill + rim) with fresnel. **Fractal is a pure 3D raymarched
  Mandelbulb** (power-8, orbit-trap coloring) — not a 2D Julia slice. The shared
  3D camera is computed **once per frame** and reused by every scene (cached
  `projC`/`camDir`). Adaptive `uQuality` scales iteration counts by drawable
  pixel count.
- **Pass 1b/1c** — **true multi-pass bloom**: the scene is thresholded +
  downsampled into a half-res **float** FBO (so the >1.0 HDR peaks survive),
  then a separable 9-tap Gaussian blur is ping-ponged between two half-res FBOs
  a few times (quality-scaled, band-driven width) to widen the glow — a real
  isotropic progressive bloom, far higher quality and cheaper than the old
  in-pass approximation.
- **Pass 2** — a post shader composites the pre-bloomed texture + does the
  **HDR pipeline**: kick-pulsed radial chromatic aberration, the **multi-pass
  bloom** (tight core + wide halo + a warm **anamorphic** streak, bass/energy/
  kick-driven), **god rays**, an **anamorphic lens flare** with ghost dots,
  scanlines, a subtle CRT scan modulation, a vignette, animated film grain, a
  **music-reactive exposure + soft highlight roll-off** (preserves color in the
  bright cores), an **ACES filmic tone map** of the unbounded light, gentle
  saturation, a beat flash and a final gamma.

Global effect layers run on top of every chapter: a **glimmer** (twinkling
sparkle glints that fire only on already-bright areas, beat-pulsed, per-scene
 tuned), a **per-scene color identity** (`scenePal` — each of the 30 scenes has
 its own distinct hue, graded onto the scene), **destructive physics**
(`shock()` beat rings + `debris()` particle shards), a **TRON 3D HDR grid**
scroller, a **vortex** + **lightLanes** overlay, and a **demoscene title card**.
A **per-run seed** (`uSeed`, fresh each launch) offsets the palettes, noise
fields, and glimmer so every play varies.

The renderer caches every uniform location at init, builds the fullscreen
triangle from `gl_VertexID` with an empty VAO, and rebuilds the FBO only on
resize (a per-frame size check early-returns when unchanged).

## 3D objects, lighting and translation
Every raymarched scene carries a moving camera (orbit angle + height bob =
translation), a per-scene key light that travels with the music, soft shadows
(`softShadow`, up to 8 shadow steps), 5-tap ambient occlusion (`calcAO`), and
a fresnel rim. The Mandelbulb, the torus+sphere (Raymarch) and the
icosahedron+orbiting-sphere (Icosahedron) all share the `light3` rig and the
`mapPrim`/`mapMandel`/`mapIco` SDF maps, so shadow/AO normals stay consistent.

## The UBER logo opener

The Plasma chapter opens on the **UBER logo sequence**: all 20 pre-rendered
`1920x1080` cards from `UBER_Fullscreen_Logo_Pack/` are uploaded as a single 2D
texture array and cycled through over the opener (each card holds 1/20 of the
chapter). Features:

- **Distinct transition per card-pair** — a feathered cross-dissolve with a
  different effect chosen by card index (vertical wipe, radial iris, horizontal
  shutter, diagonal sweep, noise dissolve, shockwave ring).
- **Audio-reactive pacing** — the cut rate breathes with `uEnergy`/`uKick`
  (monotonic; no card skipped or duplicated).
- **Arrival pop** — a punchy scale + brightness flash the instant each card
  cuts in.
- **Ken-Burns drift + beat/kick scale + RGB chromatic aberration** — each card
  has its own living camera move; it breathes and splits its colors on the beat.
- **Hue integration** — the plasma background + the logo's glow/debris are tinted
  toward the active card's dominant color, so the effect layers and the hero are
  color-coordinated.
- **Fades in from black** over the first 20% and hands off to the show in the
  last 15%.

With no cards available (or `--no-logo`), a shader-drawn UBER wordmark is used
instead. CMake copies only the `1920x1080` cards into the bundle (the pack's
large "original" composition PNGs are skipped).

## Command-line flags

```
NovaScene [music.s3m] [--direct] [--solid] [--text]
              [--logo DIR|FILE] [--no-logo] [--no-hidpi] [--nosync]
```

- `--logo DIR` — load a directory of UBER cards (the whole sequence, cycled).
- `--logo FILE` — load a single card image (JPG/PNG) as the opener.
- `--no-logo` — force the shader-drawn UBER wordmark (no image).
- `--direct` — render the scene straight to screen (skip FBO + post) for
  isolating pipeline issues.
- `--solid` — fill the screen with solid blue (prove the GL/present path).
- `--text` — render only the text layer (font/scroller/title/greetings) on
  black, to isolate the text pipeline.
- `--no-hidpi` — render at logical (not Retina 2×) resolution: a big
  performance win on Mac Retina displays (the shaders are
  resolution-independent).
- `--nosync` — disable vsync for maximum FPS (the image may tear). vsync is on
  by default.

## Dependencies
CMake 3.20+, C++20, SDL2, libopenmpt + pkg-config, OpenGL 4.1 Core.

macOS: `brew install cmake sdl2 libopenmpt pkg-config`

Debian/Ubuntu: `sudo apt install build-essential cmake libsdl2-dev libopenmpt-dev pkg-config libgl-dev`

## Install the production S3M
The target is Purple Motion / Future Crew — **Starshine** (1993). A reproducible
fetcher is included:

```sh
python3 assets/fetch_starshine.py
```

It downloads the public Modland mirror copy and refuses the result unless the
S3M `SCRM` signature is present. You can instead put any compatible module at
`assets/music.s3m` or pass its path on the command line.

## Build/run
```sh
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build -j
ctest --test-dir build --output-on-failure
cd build && ./nova
```

Without `assets/music.s3m`, the app still starts in deterministic visual-only
mode (a synthesized beat pulse drives the scenes). For a local music run, fetch
the module or pass any compatible S3M path:

```sh
./build/nova /path/to/module.s3m
```

 ## Controls
 ESC quit; SPACE pause/resume; **N / P skip to next / previous scene** (chapter,
 seeks the module by tracker order); LEFT/RIGHT seek ±10 s; HOME restart; F1
 debug telemetry; F borderless fullscreen.

 A persistent **scroller** at the bottom of the frame lists all 30 chapter names
 (separated by `*`) and **highlights the current chapter** (warm color +
 underline, pulsing on the beat), so you always know where you are. Pressing N/P
 flashes the scroller to confirm the skip.

## Architecture
SDL audio owns libopenmpt mutation. The audio callback also runs a single-pass
band analysis (one-pole low/mid/high filters + peak) and publishes an atomic
packed band word plus the tracker row. The render thread reads the atomic
tracker snapshot and the band word, `SyncEngine` derives decaying musical
controls (with a tracker-row beat clock), `Timeline` selects scenes from
tracker orders, and the `Renderer` runs the two-pass pipeline.

At startup `Analyzer` writes `NovaScene-S3M-ANALYSIS.md` for the loaded module.
Missing music intentionally enters deterministic visual-only mode rather than
crashing.

## Native macOS build

The project builds as a native Retina-aware `NovaScene.app` on macOS 11+
(Apple Silicon or Intel). It requests an OpenGL 4.1 Core context (the macOS
Metal GL driver reports 4.1 / GLSL 4.10) with bundle-relative resources, SDL2
and libopenmpt.

```sh
./scripts/build_macos.sh
open build-macos/NovaScene.app
```

Create an ad-hoc-signed distributable ZIP with `./scripts/package_macos.sh`.
See `docs/MACOS.md`.

### macOS/runtime controls

- `F` — toggle borderless fullscreen
- `F1` — debug/telemetry title
- `Space` — pause/resume
- `N` / `P` — skip to next / previous scene (seeks the module by tracker order)
- `Left` / `Right` — seek 10 seconds
- `Home` — restart
- `Esc` — quit

The packaging pass bundles non-system dynamic libraries inside the `.app` so the
distributed app does not normally require Homebrew on the destination Mac.

## Repository hygiene

Local `.s3m` files, build directories, generated apps and debug symbol bundles
are intentionally ignored. Use the fetcher or runtime argument to supply music
locally; do not assume the MIT license covers the tracker module.
