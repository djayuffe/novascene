# NovaScene

A compact C++20 / macOS / OpenGL demoscene production directed around S3M tracker
state. NovaScene reads tracker order/pattern/row information from libopenmpt and
turns that musical structure into deterministic scene cuts, transitions,
envelopes and procedural shader motion — and it now runs **24 synchronized
chapters** through a two-pass OpenGL pipeline (scene → FBO → bloom/CRT post).

Copyright (c) 2026 Ulf Bertilsson. Code is MIT licensed; bundled third-party
dependencies and optional music stay under their own licenses.

## Effects and production logic

The show is arranged as 24 synchronized chapters (3 tracker orders each):

1. **Boot** — phosphor logo, star noise, scope rings, progress bar.
2. **Plasma** — interference plasma + palette sweeps, bass highlight layer.
3. **Tunnel** — checker/rib tunnel, bass-reactive speed, kick seam pulse.
4. **Metaballs** — 12-ball implicit field, snare threshold pulses.
5. **Voxel** — 110-slab heightfield flight, kick elevation energy.
6. **Particles** — 64-orbit vector galaxy, hat density, stereo spread.
7. **Fractal** — Julia zoom/breathe, orbit-trap glow, melody color phase.
8. **Grid** — perspective neon floor + sun, energy-driven scroll.
9. **Raymarch** — SDF torus + sphere, kick-driven lighting.
10. **Kaleido** — 8-way mirror chamber, hat shimmer.
11. **Rotozoom** — anti-aliased checker/rotozoomer, rings.
12. **Fire** — multi-octave procedural flame wall, snare sparks.
13. **Interference** — dual-source ripple field.
14. **VectorStorm** — 18 vector-line bursts + oscilloscope + greets band.
15. **Credits** — scrolling greets + two-column name block + bars.
16. **Finale** — tunnel + particles + kaleido + roto recombined + ring flash.
17. **Starfield** — 90-warp hyperspace streaks, energy throttle.
18. **Fluid** — 5-blob metaball field + FBM noise, snare flash.
19. **Icosahedron** — SDF icosahedron raymarch, fresnel + kick.
20. **Warp** — 5-iteration FBM domain warp, bass glow.
21. **Prism** — 3-segment spectral prism, energy throttle, kick core.
22. **Lissajous** — 40-point Lissajous orbit + scope line, melody drive.
23. **Orbits** — 6-planet orbital system, bass + kick.
24. **Datastream** — 26-column digital-rain, high-band flicker.

A global scroller overlay (rails + FBM back-glow), a procedural FBM grain and
post-grade material polish, plus prism glyph panels and a music-reactive vector
glyph rain run on top of every chapter.

Short order-locked dissolve/wipe transitions join the chapters (per-scene wipe
speed). The audio thread exposes atomic tracker snapshots **and** a packed
band-impulse word (low/mid/high/level); `SyncEngine` converts those into
decaying kick, snare, hat, bass, melody, low/mid/high band and section
controls. `Timeline` uses tracker orders, not wall-clock guesses, so seeking
and tempo changes stay visually coherent.

## Rendering pipeline

Two-pass OpenGL 3.3 (3.2 Core on Apple), **true HDR**:

- **Pass 1** — the 24-scene procedural shader renders **unbounded HDR light**
  into an RGBA8 FBO. The three raymarched scenes (Fractal, Raymarch,
  Icosahedron) are genuine 3D: a `camRay` orbiting + dollying camera,
  signed-distance raymarching, **soft shadows**, **ambient occlusion**, and a
  3-light rig (warm key + cool fill + rim) with fresnel. **Fractal is a pure
  3D raymarched Mandelbulb** (power-8, orbit-trap coloring) — not a 2D Julia
  slice. Adaptive `uQuality` scales iteration counts (voxel, particles,
  fractal, raymarch, icosahedron, starfield, lissajous, orbits) by drawable
  pixel count.
- **Pass 2** — a post shader samples the scene texture and does the **HDR
  pipeline**: radial chromatic aberration, a soft-threshold 8-tap diagonal
  bloom (kick-scaled), scanlines, a subtle CRT scan modulation, a vignette, an
  **ACES filmic tone map** of the unbounded light, gentle saturation and a
  final gamma.

The renderer caches every uniform location at init, builds the fullscreen
triangle from a real VBO (not `gl_VertexID`), and rebuilds the FBO only on
resize.

## 3D objects, lighting and translation
Every raymarched scene carries a moving camera (orbit angle + height bob =
translation), a per-scene key light that travels with the music, soft shadows
(`softShadow`, up to 8 shadow steps), 5-tap ambient occlusion (`calcAO`), and
a fresnel rim. The Mandelbulb, the torus+sphere (Raymarch) and the
icosahedron+orbiting-sphere (Icosahedron) all share the `light3` rig and the
`mapPrim`/`mapMandel`/`mapIco` SDF maps, so shadow/AO normals stay consistent.

## Dependencies
CMake 3.20+, C++20, SDL2, libopenmpt + pkg-config, OpenGL 3.3.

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
ESC quit; SPACE pause/resume; LEFT/RIGHT seek ±10 s; HOME restart; F1 debug
telemetry; F borderless fullscreen.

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
(Apple Silicon or Intel). It uses Apple OpenGL 3.2 Core / GLSL 150,
bundle-relative resources, SDL2 and libopenmpt.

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
- `Left` / `Right` — seek 10 seconds
- `Home` — restart
- `Esc` — quit

The packaging pass bundles non-system dynamic libraries inside the `.app` so the
distributed app does not normally require Homebrew on the destination Mac.

## Repository hygiene

Local `.s3m` files, build directories, generated apps and debug symbol bundles
are intentionally ignored. Use the fetcher or runtime argument to supply music
locally; do not assume the MIT license covers the tracker module.
