# Changelog

## v5.7.0

### Added
- Chapter 53, Eigenstate: ten exact hydrogen wave functions with n from 5 to 12, evaluated per pixel instead
  of on a grid. Glass shells of equal probability, a cutaway with contour lines, and coherent transitions
  that follow the dipole selection rules and beat at the true (slowed-down) energy difference.
- README gallery with a 1920x1080 screenshot of every chapter, rebuilt by `tools/screenshots.sh`.
- `--frames N` sets how long `--capture` runs before it takes the picture.

## v5.6.0

### Added
- Chapter 52, Pilot wave: the Schrodinger equation solved in a 160 x 80 x 80 box and drawn as a lit volume.
  The scroll text is solid: glass walls for two bars, attractive wells for two bars.
- 65,536 particles follow the probability current (Bohmian mechanics). Every bar one of them is picked as
  a measurement, the wave collapses there and the cloud is pulled in.
- A running beat count for shaders (`uCount`).

### Fixed
- Lightspeed pulses and Superfluid stirring used the beat pulse where they needed the beat count.

## v5.5.0

### Added
- Seven chapters (45-51): Wormhole, Dendrite, Lightspeed, Superfluid, Sol geometry, Lichtenberg, Hydrogen.
- Solvers for phase-field solidification, the Gross-Pitaevskii equation and dielectric breakdown. All three
  use the scroll text as seed, obstacle or electrode.

## v5.4.0

### Added
- Eight chapters (37-44): Turing, Hyperbolic, Wave function, Hopf fibres, Double pendula, Phason,
  120-cell, Honeycomb. Three run new solvers: reaction-diffusion, the Schrodinger equation and
  Runge-Kutta pendula, all in 32-bit float.
- `--scroll TEXT` sets the scroll text.

### Changed
- Every scroller says UBER, including the ticker, which used to list the chapters.
- In Turing and Wave function the scroll text is part of the simulation.

## v5.3.0

### Added
- A playlist of 16 scene modules (`assets/fetch_music.py`), folders and files on the command line, drag and drop.
- Music list (M), next/previous track, automix, `--track`, `--list`, `--no-mix`.
- Beat analysis, and beat-matched mixing between two decks: starts on the bar, tempo matched
  without changing pitch, phase locked, bass swapped halfway.
- HUD: track and BPM, mix progress with the measured offset.

### Changed
- Chapters follow the beats played instead of the song position. Seeking or changing track no
  longer jumps the picture, and N/P no longer moves the music.
- The beat used by the visuals comes from the analysis, not from "four rows".
- `package_macos.sh` leaves the modules out unless `NOVA_BUNDLE_MUSIC=1`.

### Removed
- The module report file and `fetch_starshine.py`.

## v5.2.0

Chapters that imitated their subject now compute it.

### Changed
- Fluid and Fire run a Navier-Stokes solver; they were warped sines and scrolling noise.
- Interference solves the wave equation; it was two cosines.
- Particles are 65536 simulated bodies; they were dots painted on spheres.
- Starfield, Galaxy, Fireworks and embers are 3D bodies with real motion.
- Prism traces refracted light by wavelength. Mirror ball reflects its lamps off its own facets.
- Metaballs use an inverse-square field. Nebula marches absorption toward its star.
- Orbits follow Kepler's third law. Glenz bounces on a parabola.

### Added
- Simulation and geometry passes in both backends, described once in `src/SceneGraph.hpp`.

### Removed
- The cell-pattern star, spark and streak code.

## v5.1.0

### Added
- Edge antialiasing, light shafts, beat shock waves and picture-lit bokeh for every chapter.
- Thin-film iridescence on the chrome chapters.

### Changed
- Voxel is now a neon canyon over a wet street. Interference, Starfield, Fluid, Prism and
  Lissajous are redrawn.
- Richer light, colour or framing in most other chapters; Copper has vector balls, Orbits an
  asteroid belt.

### Fixed
- Studio light boxes no longer appear on the mirror floor of Metaballs and Raymarch.
- Starfield streaks were cut at cell edges; Spectrum terrain showed steps; Cavern walls blew out.

### Removed
- Superseded archives and the 4.x design document.

## v5.0.0

### Fixed
- macOS configure failed (`TARGET_BUNDLE_EXECUTABLE_DIR` is not a CMake expression).
- OpenGL shaders did not compile: binary literals, `vec2 = float`, `vec3`/`float` mismatches.
- The Metal backend did not compile (Objective-C++ in a .cpp file, non-existent APIs and pixel
  format, no `IRenderer` base, a failing `static_assert`). Rewritten; its shaders are now generated.
- Kick, snare and hat could never fire with music: the baseline was raised to the current level
  before the comparison, and the "row changed" flag compared a value with itself.
- Data race on the spectrum; the audio callback took a mutex; seeks could be lost.
- "Log-spaced" bands were linear. Band filters reported only the last sample of each block.
- `time * (speed + bass)` phases made scenes jump, more so the longer the show ran.
- Beat phase moved in four steps per beat.
- Bloom sampled a quarter of the screen away, and showed a half-blurred buffer above 1080p.
- The "HDR" scene buffer was 8-bit on OpenGL.
- The ticker covered the lower third of the screen; the progress bar was off-screen and always empty.
- AO and shadows of the fractal, icosahedron and knot used another object's distance field.
- Modules shorter than 88 orders never reached the later chapters.
- N/P landed on the wrong chapter without music, and approximated by time with it.

### Added
- Six chapters: Copper, Twister, Black hole, Cavern, Ocean, Glenz. The other 30 are redrawn.
- Six chapter transitions, feedback trails, 6-level bloom, lens ghosts, chapter cards.
- Real oscilloscope trace and spectrum history. Dynamic resolution. `--capture`, `--chapter`, HUD key.
- Audio integration test; Linux CI that renders every chapter.

### Changed
- SIMD audio analysis (NEON / SSE2). One uniform block, camera on the CPU, one program per chapter.

### Removed
- `--direct`, `--solid`, `--text`.

Older versions: [docs/CHANGELOG-1-4.md](docs/CHANGELOG-1-4.md)
