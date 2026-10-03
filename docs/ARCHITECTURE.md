# Architecture

## Threads
**Audio callback:** decodes S3M to stereo float, runs a single-pass band
analysis (one-pole low/mid/high filters + peak) with no heap allocation, and
publishes position/order/pattern/row plus a packed band word (low/mid/high/
level, 8 bits each) and the tracker row to the render thread via atomics.
**Main/render:** handles SDL events, derives musical envelopes from the
tracker snapshot + band impulses, directs scenes, and submits the two-pass
OpenGL pipeline.

## Why tracker-native synchronization
Elapsed seconds drift conceptually when tracker tempo/speed commands change.
Orders/rows remain the compositional coordinates of the module, so chapter
changes use them. Seconds remain useful for continuous animation phase. The
`SyncEngine` additionally keeps a beat clock derived from row movement (4 rows
per beat), so the `uBeat`/`uBeatPhase` envelopes follow the tracker rather than
a wall-clock guess.

## Audio band analysis
`AudioPlayer::analyze` is a single pass over the interleaved stereo frames:
- low band: one-pole low-pass (alpha 0.08) of each channel, averaged;
- mid band: the residual `input - low` (a crude band-pass);
- high band: one-pole low-pass (alpha 0.35) of the mid residual;
- level: the peak absolute sample.

Each band is compared against an adaptive baseline (fast attack, slow release)
to detect onsets. A rising band above `baseline + threshold` on a changed row
is published as a kick (low), snare (mid), or hat (high) impulse. These are
**real audio detections**, not row-inferred placeholders.

## Rendering (two-pass)
All effects share one fullscreen triangle built from a real VBO (3 vertices).
`uScene` selects the active algorithm among 24 chapters and `uPrevScene`
retains continuity during transitions.

- **Pass 1 (scene → FBO):** the procedural shader renders into an RGBA8
  framebuffer (depth renderbuffer attached). `uQuality` is adaptive to the
  drawable pixel count and scales iteration counts for the voxel, particle,
  fractal, raymarch, icosahedron, starfield, Lissajous and orbit scenes.
- **Pass 2 (post → screen):** a post shader samples the scene texture and adds
  radial chromatic aberration, an 8-tap diagonal bloom of bright parts
  (kick-scaled), scanlines, a subtle CRT scan modulation, a vignette, an
  ACES-style tone map and a final gamma.

Uniform locations are cached at program init (never queried per frame). The FBO
is rebuilt only on resize. The previous scene is evaluated only while a
transition is active; once `uMix` reaches 1.0 only the current scene runs.

## Failure modes
Missing S3M: visual-only fallback (synthesized beat pulse). Invalid module:
same fallback. Shader compile/link failure: fail-fast. Audio device failure:
module closes and fallback remains available. FBO incomplete: fail-fast at
init/resize.
