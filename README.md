# NovaScene

A music-driven demo for macOS (Metal or OpenGL 4.1) and Linux (OpenGL 4.1): 51 chapters,
with classic scene modules mixed beat by beat, and lit by their real spectrum.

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

`--track N` `--list` (tracks with BPM) `--no-mix` `--chapter N` `--scroll TEXT` `--fullscreen` `--size WxH` `--no-hud` `--logo PATH` `--no-logo` `--no-hidpi`
`--nosync` `--gl` (macOS) `--capture DIR` (renders every chapter to a PPM and prints timings)

The show contains flashing lights and fast cuts.

## More

- [Storyboard](docs/SCENE_STORYBOARD.md): all chapters
- [Architecture](docs/ARCHITECTURE.md): threads, audio analysis, render graph, adding a chapter
- [macOS](docs/MACOS.md): bundle, signing, packaging
