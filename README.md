# ShockScene OpenGL Demo

A compact C++20/macOS OpenGL demoscene production directed around S3M tracker
state. ShockScene reads tracker order/pattern/row information from libopenmpt
and turns that musical structure into deterministic scene cuts, transitions,
envelopes and procedural shader motion.

Copyright (c) 2026 Ulf Bertilsson. Code is MIT licensed; bundled third-party
dependencies and optional music stay under their own licenses.

## Effects and production logic

The show is arranged as 15 synchronized chapters:

- boot/logo reveal with tracker-locked ramp timing;
- interference plasma and palette sweeps driven by beat and section energy;
- reciprocal tunnel with bass-reactive twist and center pull;
- metaball field with snare-triggered threshold pulses;
- voxel-style heightfield with order-progress camera travel;
- particle/vector galaxy with hat density and stereo spread response;
- Julia/fractal scene with melody-reactive iteration and color phase;
- perspective grid and horizon sweep;
- SDF raymarch object with kick-driven scale and lighting;
- kaleidoscope mirror chamber;
- rotozoomer textureless pattern scene;
- procedural fire and heat shimmer;
- interference/ripple wave scene;
- readable bitmap-font text scroller/greetings;
- vector-storm oscilloscope scene with dashed line bursts;
- procedural FBM texture, grain, scroller rails and post-grade material polish;
- prism glyph panels and music-reactive vector glyph rain;
- scrolling credits;
- composite finale that layers the strongest motifs.

Short order-locked dissolve/wipe transitions join the chapters. The audio
thread exposes atomic tracker snapshots; `SyncEngine` converts those snapshots
into decaying kick, snare, hat, bass, melody and section controls. `Timeline`
uses tracker orders, not wall-clock guesses, so seeking and tempo changes stay
visually coherent.

## Dependencies
CMake 3.20+, C++20, SDL2, libopenmpt + pkg-config, OpenGL 3.3.

macOS: `brew install cmake sdl2 libopenmpt pkg-config`

Debian/Ubuntu: `sudo apt install build-essential cmake libsdl2-dev libopenmpt-dev pkg-config libgl-dev`

## Install the production S3M
The target is Purple Motion / Future Crew — **Starshine** (1993). A reproducible fetcher is included:

```sh
python3 assets/fetch_starshine.py
```

It downloads the public Modland mirror copy and refuses the result unless the S3M `SCRM` signature is present. You can instead put any compatible module at `assets/music.s3m` or pass its path on the command line.

## Build/run
```sh
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build -j
ctest --test-dir build --output-on-failure
cd build && ./shockscene
```

Without `assets/music.s3m`, the app still starts in deterministic visual-only
mode. For a local music run, fetch the module or pass any compatible S3M path:

```sh
./build/shockscene /path/to/module.s3m
```

## Controls
ESC quit; SPACE pause/resume; LEFT/RIGHT seek ±10 s; HOME restart; F1 debug telemetry.

## Architecture
SDL audio owns libopenmpt mutation. Atomic order/pattern/row snapshots feed `SyncEngine`, which produces decaying musical controls. `Timeline` selects scenes from tracker orders, so tempo changes and seeking do not desynchronize chapter cuts. `Renderer` draws a fullscreen procedural production with a tiny CPU/state footprint.

At startup `Analyzer` writes `docs/S3M_ANALYSIS.md` for the loaded module. Missing music intentionally enters deterministic visual-only mode rather than crashing.

## Visual/performance upgrade

This revision focuses on maximizing spectacle per millisecond rather than simply increasing shader instruction count. It adds cached uniforms, adaptive expensive-loop budgets, single-scene rendering outside transition windows, filmic global grading, anti-aliased procedural edges, richer camera choreography and substantially upgraded plasma/tunnel/fractal/raymarch/roto/fire treatments. Tracker timing remains deterministic and unchanged by rendering quality.

## Native macOS build

The project now builds as a native Retina-aware `ShockScene.app` on macOS 11+ (Apple Silicon or Intel). It uses Apple OpenGL 3.2 Core/GLSL 150, bundle-relative resources, SDL2 and libopenmpt.

```sh
./scripts/build_macos.sh
open build-macos/ShockScene.app
```

Create an ad-hoc-signed distributable ZIP with `./scripts/package_macos.sh`. See `docs/MACOS.md`.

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
