# NovaScene

A compact C++20 / macOS / OpenGL demoscene production directed around S3M tracker
state. NovaScene reads tracker order/pattern/row information from libopenmpt and
turns that musical structure into deterministic scene cuts, transitions,
envelopes and procedural shader motion — and it now runs **24 synchronized
chapters** through a two-pass OpenGL pipeline (scene → FBO → bloom/CRT post).

Copyright (c) 2026 Ulf Bertilsson. Code is MIT licensed; bundled third-party
dependencies and optional music stay under their own licenses.

## Effects and production logic

The show opens on Plasma (the old Boot chapter was dropped) and runs **24
synchronized chapters**. Plasma is a short 1-order opener; every other chapter
is 3 tracker orders.

1. **Plasma** — 3-layer domain-warped plasma, depth parallax (short opener).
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
24. **Quantum** — Quantum Solar Simulator finale: a pulsing HDR sun (god rays)
    with a rotating 3-lobe torus-knot "sacred structure" (full 3D light/shadow/
    AO), a gravitational well bending parallax dust toward the sun, a pulsing
    entanglement lattice warp-bent by the bass, an energy nebula, and a
    kick/snare debris storm.

**Every chapter is more 3D**: a single **shared 3D camera** (orbiting +
bobbing) projects all layers through the same view basis and field of view
with correct `1/z` perspective and camera-motion parallax — the layered scenes
(Plasma, Tunnel, Metaballs, Particles, Grid, Kaleido, Rotozoom, Fire,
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
  pipeline**: kick-pulsed radial chromatic aberration, a soft-threshold 8-tap
  diagonal bloom (kick-scaled), **god rays**, an **anamorphic lens flare** with
  ghost dots, scanlines, a subtle CRT scan modulation, a vignette, animated
  film grain, an **ACES filmic tone map** of the unbounded light, gentle
  saturation, a beat flash and a final gamma.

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
