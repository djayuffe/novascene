# ShockScene — Complete Production Design

## Mission
A directed mid/late-1990s PC demoscene production built around Scream Tracker 3 music. Tracker state is authoritative: order/pattern/row drives chapter selection and seeking remains synchronized.

## Runtime
C++20 + SDL2 + OpenGL 3.3 + libopenmpt. Audio callback owns module playback; the render thread consumes atomic tracker state. Visual-only deterministic fallback remains available.

## Direction and effect vocabulary
Fifteen chapters: phosphor boot/logo, palette plasma, checker/rib tunnel, metaballs, voxel heightfield, particle galaxy/vector field, Julia fractal, perspective grid, SDF raymarch object, kaleidoscope, rotozoomer/checkerboard, procedural fire, interference/ripple field, scrolling greets/credits, and a composite finale. Each chapter reacts independently to kick/snare/hat/bass/melody/section impulses.

Transitions are short music-locked diagonal/dissolve wipes; the finale combines prior vocabulary. Presentation adds scanline persistence, vignette and controlled palette response without reducing the production to a VHS filter.

## Music
Default target: Purple Motion / Future Crew — Starshine (S3M, 1993). The runtime accepts any libopenmpt-compatible module. `assets/fetch_starshine.py` downloads the default module from a documented public mirror and verifies that the result is an S3M before installation. Music is not silently replaced by a fake asset.

## Controls
ESC quit; SPACE pause; LEFT/RIGHT seek ±10s; HOME restart; F1 telemetry. High-DPI resize and vsync supported.

## Completion criteria
All 15 scenes are implemented and wired; music playback/seek/pause works; tracker-native state controls timeline; generated art is procedural and deterministic; credits/greetings are rendered; startup analysis writes `docs/S3M_ANALYSIS.md`; tests cover timeline/sync; build has no TODO/stub functions; music acquisition is reproducible and validated.
