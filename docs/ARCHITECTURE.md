# Architecture

## Threads
**Audio callback:** decodes S3M to stereo float and publishes position/order/pattern/row. It performs no heap allocation.  
**Main/render:** handles SDL events, derives musical envelopes, directs scenes and submits OpenGL.

## Why tracker-native synchronization
Elapsed seconds drift conceptually when tracker tempo/speed commands change. Orders/rows remain the compositional coordinates of the module, so chapter changes use them. Seconds remain useful for continuous animation phase.

## Rendering
All effects share a fullscreen triangle. `uScene` selects the active algorithm and `uPrevScene` retains continuity during transitions. Common musical uniforms modulate geometry, brightness and motion. Text is rendered inside the fragment shader with a compact 5x7 bitmap font and a deterministic message table, avoiding texture uploads or font dependencies while still producing readable scroller content.

## Failure modes
Missing S3M: visual-only fallback. Invalid module: same fallback. Shader compile/link failure: fail-fast. Audio device failure: module closes and fallback remains available.

## v3 rendering/optimization pass

The renderer now caches every shader uniform location at program initialization instead of querying locations every frame. The fragment pipeline has an adaptive `uQuality` derived from drawable pixel count; iteration-heavy voxel, particle, Julia/orbit-trap and SDF raymarch effects reduce bounded work above 1080p while preserving timing and composition.

Transitions are deliberately short and, critically, the previous scene is evaluated only while a transition is active. Once `uMix` reaches 1.0 the shader evaluates only the current scene, avoiding the former permanent ~2x scene cost. Scene transitions use deterministic directional wipes, coarse dither breakup and a narrow energy seam rather than a plain fade.

Global grading is performed once after scene composition: soft exponential highlight compression, mild saturation lift, vignette, scan modulation and gamma shaping. Individual effects provide linear-ish HDR values and transient highlights before this common grade.

Effect improvements include warped/highlight plasma, camera-offset ribbed tunnel, adaptive voxel traversal, quality-bounded particle galaxy, Julia orbit traps and animated zoom, quality-bounded SDF marching, anti-aliased roto geometry, multilayer procedural fire, and transient-aware finale compositing.
