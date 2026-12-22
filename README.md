# NovaScene

A music-driven demo for macOS (Metal or OpenGL 4.1) and Linux (OpenGL 4.1): 36 chapters,
directed by an S3M tracker module and lit by its real spectrum.

Copyright (c) 2026 Ulf Bertilsson. MIT licensed; dependencies and music keep their own licenses.

## Build and run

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

Without a module the show runs on a built-in beat. `python3 assets/fetch_starshine.py` fetches
the intended one (Purple Motion, *Starshine*).

## Controls

| Key | |
|---|---|
| N / P | next / previous chapter |
| Space | pause |
| Left / Right, Home | seek 10 s, restart |
| H | HUD on/off |
| F, F1, Esc | fullscreen, telemetry, quit |

## Options

`--chapter N` `--fullscreen` `--size WxH` `--no-hud` `--logo PATH` `--no-logo` `--no-hidpi`
`--nosync` `--gl` (macOS) `--capture DIR` (renders every chapter to a PPM and prints timings)

The show contains flashing lights and fast cuts.

## More

- [Storyboard](docs/SCENE_STORYBOARD.md): all chapters
- [Architecture](docs/ARCHITECTURE.md): threads, audio analysis, render graph, adding a chapter
- [macOS](docs/MACOS.md): bundle, signing, packaging
