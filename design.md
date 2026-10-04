# NovaScene — Complete Production Design

## Mission
A directed mid/late-1990s PC demoscene production built around Scream Tracker 3
music, expanded to a 24-chapter show with a modern two-pass OpenGL pipeline.
Tracker state is authoritative: order/pattern/row drives chapter selection and
seeking remains synchronized.

## Runtime
C++20 + SDL2 + OpenGL 4.1 Core / GLSL 4.10 + libopenmpt. Audio callback owns
module playback and a single-pass band analysis; the render thread consumes
atomic tracker state + a packed band word. Visual-only deterministic fallback
remains available.

## Direction and effect vocabulary
   Thirty chapters: the UBER logo-sequence plasma opener, checker/rib
   tunnel, metaballs, voxel heightfield, particle galaxy/vector field, Mandelbulb
   fractal, perspective grid, SDF raymarch torus/sphere, kaleidoscope,
   rotozoomer/checkerboard, procedural fire, interference/ripple field,
   vector-storm oscilloscope, credits/greetings block, composite finale, plus
    fourteen advanced chapters: hyperspace starfield, fluid FBM field, SDF
    icosahedron, domain-warp, spectral prism, Lissajous orbits, multi-planet
    orbits, a digital-rain datastream, the Quantum Solar Simulator, an 8-way
    mirror kaleido chamber with 3D wireframe objects, a spiral galaxy of hashed
    twinkling stars, a fireworks/starburst finale, an integrated audio-reactive
    waveform, a full-screen real-FFT spectrum waterfall, and a 3D raymarched
    real-FFT nebula. Each chapter reacts independently to
    kick/snare/hat/bass/melody/low/mid/high band and section impulses and carries
    its own color identity (per-scene palette, graded onto the scene). The audio
    thread runs a real 256-point FFT (64 log-binned bands) plus a stereo-pan
    that drives the Waveform + Spectrum + Nebula scenes, the band-aware bloom,
    AND the shared camera itself: the camera is audio-choreographed (FFT energy
    = orbit speed, drop = doll-in, bass = height, treble = shimmer, stereo-pan =
    lean toward the dominant channel) on top of the music-reactive kick "doll
    in" FOV.

The opener cycles the 20 pre-rendered UBER logo cards (2D texture array) with
distinct per-pair transition effects, audio-reactive pacing, an arrival pop,
and hue integration with the plasma background.

 Transitions are short music-locked diagonal/dissolve wipes with per-scene wipe
 speeds; the finale combines prior vocabulary. The bloom is a **true multi-pass
 pipeline**: the scene is thresholded + downsampled into a half-res float FBO,
 then a separable Gaussian blur is ping-ponged between two half-res FBOs to
 widen the glow (a real isotropic progressive bloom, band-driven width). The
 post pass composites it and adds radial chromatic aberration, a tight + wide
 bloom and a warm anamorphic streak (all kick/bass/energy-scaled), god rays, a
 subtle CRT scan, vignette, ACES-style tone map and gamma — presentation without
 a VHS filter. The 3D camera path is computed once per frame and shared by every
 scene (cached `projC`/`camDir`).

## Music
Default target: Purple Motion / Future Crew — Starshine (S3M, 1993). The runtime
accepts any libopenmpt-compatible module. `assets/fetch_starshine.py` downloads
the default module from a documented public mirror and verifies that the result
is an S3M before installation. Music is not silently replaced by a fake asset.

## Controls
ESC quit; SPACE pause; LEFT/RIGHT seek ±10 s; HOME restart; F1 telemetry; F
fullscreen. High-DPI resize and vsync supported.

## Completion criteria
 All 30 scenes are implemented and wired; music playback/seek/pause works;
tracker-native state controls the timeline; the band-impulse audio analysis is
live (not row-inferred); the two-pass FBO bloom/CRT pipeline renders; generated
art is procedural and deterministic; credits/greetings are rendered (scroller +
two-column name block); startup analysis writes `NovaScene-S3M-ANALYSIS.md`;
 tests cover timeline/sync (27-scene ordering, impulse, decay, band, drop);
build has no TODO/stub functions; music acquisition is reproducible and
validated.
