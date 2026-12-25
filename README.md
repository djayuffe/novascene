# NovaScene

A music-driven demo for macOS (Metal or OpenGL 4.1) and Linux (OpenGL 4.1): 53 chapters,
with classic scene modules mixed beat by beat, and lit by their real spectrum.

![Eigenstate: exact hydrogen wave functions, cut open](docs/screenshots/53-eigenstate.jpg)

- **Computed, not imitated:** Navier-Stokes fire and fluid, a 3D Schrodinger solver, ray-traced black hole
  and wormhole, superfluid vortices, ice growth, hyperbolic and Sol geometry.
- **Beat-matched music:** two decks, bar-aligned starts, tempo matched without changing pitch.
- **One shader source** for Metal and OpenGL, HDR bloom, and a resolution governor that holds the frame rate.

[Build](#build-and-run) · [Controls](#controls) · [Options](#options) · [The effects](#the-effects) · [Docs](#more)

## Build and run

Clone the project first:

```sh
git clone https://github.com/djayuffe/novascene.git
cd novascene
```

macOS:

```sh
./scripts/build_macos.sh
open build-macos/NovaScene.app
```

Linux:

```sh
sudo apt install build-essential cmake pkg-config libsdl2-dev libopenmpt-dev libgl-dev
cmake -S . -B build && cmake --build build -j && ctest --test-dir build
./build/nova path/to/module.s3m
```

`python3 assets/fetch_music.py` fetches the playlist: 16 modules by Purple Motion, Skaven, Captain,
Jester, Lizardking, Elwood, Necros, Radix and Jogeir Liljedahl (the macOS build script does this for
you). Your own modules work too: pass files or folders, put them in `assets/music/`, or drop them on
the window. Any format libopenmpt reads will do.

## Controls

| Key | |
|---|---|
| M or Tab | music list: arrows, Enter mixes in, Shift+Enter cuts |
| ] / [ | mix to the next / previous track |
| A | automix on/off |
| N / P | next / previous chapter |
| Space | pause |
| Left / Right, Home | seek 10 s, restart the track |
| H | HUD on/off |
| F, F1, Esc | fullscreen, telemetry, quit |

## Options

| Option | |
|---|---|
| `--chapter N` | start at chapter N |
| `--scroll TEXT` | scroll text (default UBER) |
| `--track N` | start with track N |
| `--list` | print the tracks with BPM |
| `--no-mix` | no automatic mixing |
| `--fullscreen` | start in fullscreen |
| `--size WxH` | window or capture size |
| `--no-hud` | hide the HUD |
| `--logo PATH` | your own logo picture, or a folder of them |
| `--no-logo` | drawn wordmark instead of the logo pictures |
| `--no-hidpi` | render at window points, not pixels |
| `--nosync` | no vertical sync |
| `--gl` | OpenGL instead of Metal (macOS) |
| `--capture DIR` | render every chapter to a PPM and print timings |
| `--frames N` | with `--capture`: frames to run before the picture |

The show contains flashing lights and fast cuts.

<!-- gallery -->
## The effects

Click a picture for the full 1920x1080 frame.

<table>
<tr>
<td width="33%" valign="top"><a href="docs/screenshots/01-plasma.jpg"><img src="docs/screenshots/thumbs/01-plasma.jpg" width="270" alt="Plasma"></a><br><b>1. Plasma</b><br><sub>UBER cards over a domain-warped plasma, five card hand-overs, light sweep</sub></td>
<td width="33%" valign="top"><a href="docs/screenshots/02-tunnel.jpg"><img src="docs/screenshots/thumbs/02-tunnel.jpg" width="270" alt="Tunnel"></a><br><b>2. Tunnel</b><br><sub>Morphing round/square tunnel, panels lit by the spectrum</sub></td>
<td width="33%" valign="top"><a href="docs/screenshots/03-metaballs.jpg"><img src="docs/screenshots/thumbs/03-metaballs.jpg" width="270" alt="Metaballs"></a><br><b>3. Metaballs</b><br><sub>Inverse-square field isosurface in chrome, mirror floor</sub></td>
</tr>
<tr>
<td width="33%" valign="top"><a href="docs/screenshots/04-voxel-city.jpg"><img src="docs/screenshots/thumbs/04-voxel-city.jpg" width="270" alt="Voxel city"></a><br><b>4. Voxel city</b><br><sub>Neon canyon over a wet, reflecting street, with traffic</sub></td>
<td width="33%" valign="top"><a href="docs/screenshots/05-particles.jpg"><img src="docs/screenshots/thumbs/05-particles.jpg" width="270" alt="Particles"></a><br><b>5. Particles</b><br><sub>65536 simulated bodies morphing between five shapes</sub></td>
<td width="33%" valign="top"><a href="docs/screenshots/06-fractal.jpg"><img src="docs/screenshots/thumbs/06-fractal.jpg" width="270" alt="Fractal"></a><br><b>6. Fractal</b><br><sub>Mandelbulb, power moves with the bass, orbit-trap core</sub></td>
</tr>
<tr>
<td width="33%" valign="top"><a href="docs/screenshots/07-grid.jpg"><img src="docs/screenshots/thumbs/07-grid.jpg" width="270" alt="Grid"></a><br><b>7. Grid</b><br><sub>Synthwave sun, ridgelines, equalizer floor</sub></td>
<td width="33%" valign="top"><a href="docs/screenshots/08-raymarch.jpg"><img src="docs/screenshots/thumbs/08-raymarch.jpg" width="270" alt="Raymarch"></a><br><b>8. Raymarch</b><br><sub>Interlocked chrome rings, shadows, AO, reflection</sub></td>
<td width="33%" valign="top"><a href="docs/screenshots/09-kaleido.jpg"><img src="docs/screenshots/thumbs/09-kaleido.jpg" width="270" alt="Kaleido"></a><br><b>9. Kaleido</b><br><sub>Eight-fold folded filigree</sub></td>
</tr>
<tr>
<td width="33%" valign="top"><a href="docs/screenshots/10-rotozoom.jpg"><img src="docs/screenshots/thumbs/10-rotozoom.jpg" width="270" alt="Rotozoom"></a><br><b>10. Rotozoom</b><br><sub>Three layers of XOR and Truchet tiles</sub></td>
<td width="33%" valign="top"><a href="docs/screenshots/11-fire.jpg"><img src="docs/screenshots/thumbs/11-fire.jpg" width="270" alt="Fire"></a><br><b>11. Fire</b><br><sub>Simulated flame with buoyancy and soot, embers</sub></td>
<td width="33%" valign="top"><a href="docs/screenshots/12-interference.jpg"><img src="docs/screenshots/thumbs/12-interference.jpg" width="270" alt="Interference"></a><br><b>12. Interference</b><br><sub>Simulated waves from two moving sources, in liquid chrome</sub></td>
</tr>
<tr>
<td width="33%" valign="top"><a href="docs/screenshots/13-vectorstorm.jpg"><img src="docs/screenshots/thumbs/13-vectorstorm.jpg" width="270" alt="Vectorstorm"></a><br><b>13. Vectorstorm</b><br><sub>Nested wireframe icosahedra, lasers, live scope</sub></td>
<td width="33%" valign="top"><a href="docs/screenshots/14-credits.jpg"><img src="docs/screenshots/thumbs/14-credits.jpg" width="270" alt="Credits"></a><br><b>14. Credits</b><br><sub>Title, greetings, mirrored sine scroller</sub></td>
<td width="33%" valign="top"><a href="docs/screenshots/15-finale.jpg"><img src="docs/screenshots/thumbs/15-finale.jpg" width="270" alt="Finale"></a><br><b>15. Finale</b><br><sub>Tunnel, kaleidoscope, starburst, chrome title</sub></td>
</tr>
<tr>
<td width="33%" valign="top"><a href="docs/screenshots/16-starfield.jpg"><img src="docs/screenshots/thumbs/16-starfield.jpg" width="270" alt="Starfield"></a><br><b>16. Starfield</b><br><sub>Flight through 9000 stars, streaks follow the beat</sub></td>
<td width="33%" valign="top"><a href="docs/screenshots/17-fluid.jpg"><img src="docs/screenshots/thumbs/17-fluid.jpg" width="270" alt="Fluid"></a><br><b>17. Fluid</b><br><sub>Navier-Stokes dye from four jets, stirred by the kick</sub></td>
<td width="33%" valign="top"><a href="docs/screenshots/18-icosahedron.jpg"><img src="docs/screenshots/thumbs/18-icosahedron.jpg" width="270" alt="Icosahedron"></a><br><b>18. Icosahedron</b><br><sub>Open frame around a glowing core</sub></td>
</tr>
<tr>
<td width="33%" valign="top"><a href="docs/screenshots/19-warp.jpg"><img src="docs/screenshots/thumbs/19-warp.jpg" width="270" alt="Warp"></a><br><b>19. Warp</b><br><sub>Triple domain-warped noise</sub></td>
<td width="33%" valign="top"><a href="docs/screenshots/20-prism.jpg"><img src="docs/screenshots/thumbs/20-prism.jpg" width="270" alt="Prism"></a><br><b>20. Prism</b><br><sub>Refracted caustics at 18 wavelengths</sub></td>
<td width="33%" valign="top"><a href="docs/screenshots/21-lissajous.jpg"><img src="docs/screenshots/thumbs/21-lissajous.jpg" width="270" alt="Lissajous"></a><br><b>21. Lissajous</b><br><sub>Three 3D ribbons with light pulses and trails</sub></td>
</tr>
<tr>
<td width="33%" valign="top"><a href="docs/screenshots/22-orbits.jpg"><img src="docs/screenshots/thumbs/22-orbits.jpg" width="270" alt="Orbits"></a><br><b>22. Orbits</b><br><sub>Sun with corona, six planets and a belt on Kepler periods</sub></td>
<td width="33%" valign="top"><a href="docs/screenshots/23-datastream.jpg"><img src="docs/screenshots/thumbs/23-datastream.jpg" width="270" alt="Datastream"></a><br><b>23. Datastream</b><br><sub>Four-depth glyph rain</sub></td>
<td width="33%" valign="top"><a href="docs/screenshots/24-quantum.jpg"><img src="docs/screenshots/thumbs/24-quantum.jpg" width="270" alt="Quantum"></a><br><b>24. Quantum</b><br><sub>Iridescent trefoil knot by a sun</sub></td>
</tr>
<tr>
<td width="33%" valign="top"><a href="docs/screenshots/25-mirror-ball.jpg"><img src="docs/screenshots/thumbs/25-mirror-ball.jpg" width="270" alt="Mirror ball"></a><br><b>25. Mirror ball</b><br><sub>Every light spot reflected from a real facet</sub></td>
<td width="33%" valign="top"><a href="docs/screenshots/26-galaxy.jpg"><img src="docs/screenshots/thumbs/26-galaxy.jpg" width="270" alt="Galaxy"></a><br><b>26. Galaxy</b><br><sub>62000 stars and gas clouds in density waves</sub></td>
<td width="33%" valign="top"><a href="docs/screenshots/27-fireworks.jpg"><img src="docs/screenshots/thumbs/27-fireworks.jpg" width="270" alt="Fireworks"></a><br><b>27. Fireworks</b><br><sub>Ballistic sparks with drag, skyline, water</sub></td>
</tr>
<tr>
<td width="33%" valign="top"><a href="docs/screenshots/28-waveform.jpg"><img src="docs/screenshots/thumbs/28-waveform.jpg" width="270" alt="Waveform"></a><br><b>28. Waveform</b><br><sub>Real scope trace and LED spectrum</sub></td>
<td width="33%" valign="top"><a href="docs/screenshots/29-spectrum.jpg"><img src="docs/screenshots/thumbs/29-spectrum.jpg" width="270" alt="Spectrum"></a><br><b>29. Spectrum</b><br><sub>Two seconds of real spectrum history as terrain</sub></td>
<td width="33%" valign="top"><a href="docs/screenshots/30-nebula.jpg"><img src="docs/screenshots/thumbs/30-nebula.jpg" width="270" alt="Nebula"></a><br><b>30. Nebula</b><br><sub>Volumetric flight, light marched from the star</sub></td>
</tr>
<tr>
<td width="33%" valign="top"><a href="docs/screenshots/31-copper.jpg"><img src="docs/screenshots/thumbs/31-copper.jpg" width="270" alt="Copper"></a><br><b>31. Copper</b><br><sub>C64/Amiga raster bars, sine scroller, vector balls</sub></td>
<td width="33%" valign="top"><a href="docs/screenshots/32-twister.jpg"><img src="docs/screenshots/thumbs/32-twister.jpg" width="270" alt="Twister"></a><br><b>32. Twister</b><br><sub>Three checkered twisters</sub></td>
<td width="33%" valign="top"><a href="docs/screenshots/33-black-hole.jpg"><img src="docs/screenshots/thumbs/33-black-hole.jpg" width="270" alt="Black hole"></a><br><b>33. Black hole</b><br><sub>Ray-traced Schwarzschild lensing, Doppler-lit disk</sub></td>
</tr>
<tr>
<td width="33%" valign="top"><a href="docs/screenshots/34-cavern.jpg"><img src="docs/screenshots/thumbs/34-cavern.jpg" width="270" alt="Cavern"></a><br><b>34. Cavern</b><br><sub>Flight through a gyroid cave</sub></td>
<td width="33%" valign="top"><a href="docs/screenshots/35-ocean.jpg"><img src="docs/screenshots/thumbs/35-ocean.jpg" width="270" alt="Ocean"></a><br><b>35. Ocean</b><br><sub>Sunset sea, Fresnel, sun glitter</sub></td>
<td width="33%" valign="top"><a href="docs/screenshots/36-glenz.jpg"><img src="docs/screenshots/thumbs/36-glenz.jpg" width="270" alt="Glenz"></a><br><b>36. Glenz</b><br><sub>Bouncing translucent icosahedra</sub></td>
</tr>
<tr>
<td width="33%" valign="top"><a href="docs/screenshots/37-turing.jpg"><img src="docs/screenshots/thumbs/37-turing.jpg" width="270" alt="Turing"></a><br><b>37. Turing</b><br><sub>Gray-Scott reaction-diffusion grown from the scroll text</sub></td>
<td width="33%" valign="top"><a href="docs/screenshots/38-hyperbolic.jpg"><img src="docs/screenshots/thumbs/38-hyperbolic.jpg" width="270" alt="Hyperbolic"></a><br><b>38. Hyperbolic</b><br><sub>{7,3} tiling in the band model, the scroller moves by an isometry</sub></td>
<td width="33%" valign="top"><a href="docs/screenshots/39-wave-function.jpg"><img src="docs/screenshots/thumbs/39-wave-function.jpg" width="270" alt="Wave function"></a><br><b>39. Wave function</b><br><sub>Schrodinger equation; the scroll text is a potential the wave refracts through</sub></td>
</tr>
<tr>
<td width="33%" valign="top"><a href="docs/screenshots/40-hopf-fibres.jpg"><img src="docs/screenshots/thumbs/40-hopf-fibres.jpg" width="270" alt="Hopf fibres"></a><br><b>40. Hopf fibres</b><br><sub>Linked great circles of the 3-sphere, stereographic projection</sub></td>
<td width="33%" valign="top"><a href="docs/screenshots/41-double-pendula.jpg"><img src="docs/screenshots/thumbs/41-double-pendula.jpg" width="270" alt="Double pendula"></a><br><b>41. Double pendula</b><br><sub>One chaotic pendulum per texel, fifteen of them drawn</sub></td>
<td width="33%" valign="top"><a href="docs/screenshots/42-phason.jpg"><img src="docs/screenshots/thumbs/42-phason.jpg" width="270" alt="Phason"></a><br><b>42. Phason</b><br><sub>Penrose rhombs from five sliding grids; tiles really flip</sub></td>
</tr>
<tr>
<td width="33%" valign="top"><a href="docs/screenshots/43-120-cell.jpg"><img src="docs/screenshots/thumbs/43-120-cell.jpg" width="270" alt="120-cell"></a><br><b>43. 120-cell</b><br><sub>The 4D polytope turning, folded by its symmetry group</sub></td>
<td width="33%" valign="top"><a href="docs/screenshots/44-honeycomb.jpg"><img src="docs/screenshots/thumbs/44-honeycomb.jpg" width="270" alt="Honeycomb"></a><br><b>44. Honeycomb</b><br><sub>Flight through {5,3,4}, geodesic rays in hyperbolic space</sub></td>
<td width="33%" valign="top"><a href="docs/screenshots/45-wormhole.jpg"><img src="docs/screenshots/thumbs/45-wormhole.jpg" width="270" alt="Wormhole"></a><br><b>45. Wormhole</b><br><sub>Ellis wormhole, ray-traced null geodesics, the camera flies through to a second sky</sub></td>
</tr>
<tr>
<td width="33%" valign="top"><a href="docs/screenshots/46-dendrite.jpg"><img src="docs/screenshots/thumbs/46-dendrite.jpg" width="270" alt="Dendrite"></a><br><b>46. Dendrite</b><br><sub>Kobayashi phase-field ice growing from the scroll text, then melting</sub></td>
<td width="33%" valign="top"><a href="docs/screenshots/47-lightspeed.jpg"><img src="docs/screenshots/thumbs/47-lightspeed.jpg" width="270" alt="Lightspeed"></a><br><b>47. Lightspeed</b><br><sub>Lattice flight at up to 0.975 c: exact aberration, Doppler, beaming</sub></td>
<td width="33%" valign="top"><a href="docs/screenshots/48-superfluid.jpg"><img src="docs/screenshots/thumbs/48-superfluid.jpg" width="270" alt="Superfluid"></a><br><b>48. Superfluid</b><br><sub>Gross-Pitaevskii condensate; moving letters shed quantised vortices</sub></td>
</tr>
<tr>
<td width="33%" valign="top"><a href="docs/screenshots/49-sol-geometry.jpg"><img src="docs/screenshots/thumbs/49-sol-geometry.jpg" width="270" alt="Sol geometry"></a><br><b>49. Sol geometry</b><br><sub>Geodesic rays in Thurston's Sol geometry</sub></td>
<td width="33%" valign="top"><a href="docs/screenshots/50-lichtenberg.jpg"><img src="docs/screenshots/thumbs/50-lichtenberg.jpg" width="270" alt="Lichtenberg"></a><br><b>50. Lichtenberg</b><br><sub>Dielectric breakdown: sparks from the letters along a solved potential</sub></td>
<td width="33%" valign="top"><a href="docs/screenshots/51-hydrogen.jpg"><img src="docs/screenshots/thumbs/51-hydrogen.jpg" width="270" alt="Hydrogen"></a><br><b>51. Hydrogen</b><br><sub>Volume-rendered superpositions of exact eigenstates</sub></td>
</tr>
<tr>
<td width="33%" valign="top"><a href="docs/screenshots/52-pilot-wave.jpg"><img src="docs/screenshots/thumbs/52-pilot-wave.jpg" width="270" alt="Pilot wave"></a><br><b>52. Pilot wave</b><br><sub>3D Schrodinger equation around solid scroll-text letters, 65,536 Bohmian particles, a measurement every bar</sub></td>
<td width="33%" valign="top"><a href="docs/screenshots/53-eigenstate.jpg"><img src="docs/screenshots/thumbs/53-eigenstate.jpg" width="270" alt="Eigenstate"></a><br><b>53. Eigenstate</b><br><sub>Exact hydrogen states up to n = 12, cut open, driven from one to the next by laser light</sub></td>
</tr>
</table>
<!-- /gallery -->

## More

- [Storyboard](docs/SCENE_STORYBOARD.md): all chapters
- [Architecture](docs/ARCHITECTURE.md): threads, audio analysis, render graph, adding a chapter
- [macOS](docs/MACOS.md): bundle, signing, packaging
- [Changelog](CHANGELOG.md)

## License

[MIT](LICENSE), copyright (c) 2026 Ulf Bertilsson. Dependencies and music keep their own licenses, see
[NOTICE](NOTICE.md).
