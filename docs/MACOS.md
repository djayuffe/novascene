# macOS port

NovaScene builds as a native macOS `.app` bundle on Apple Silicon and Intel Macs.

## Requirements

- macOS 11 or newer
- Xcode Command Line Tools (`xcode-select --install`)
- Homebrew

The build script installs/checks: CMake, pkg-config, SDL2 and libopenmpt.

## One-command build

```sh
./scripts/build_macos.sh
open build-macos/NovaScene.app
```

For a distributable ad-hoc-signed ZIP:

```sh
./scripts/package_macos.sh
```

Output: `dist/NovaScene-macOS.zip` and SHA-256 sidecar.

## Bundle layout

`NovaScene.app/Contents/MacOS/NovaScene` is the executable. Shaders live in `Contents/Resources/shaders` (GLSL) and `Contents/Resources/metal` (MSL). Modules in `assets/music/` at build time are copied to `Contents/Resources/assets/music`; `package_macos.sh` leaves them out unless `NOVA_BUNDLE_MUSIC=1`.

The runtime resolves resources relative to the application bundle, so Finder launching does not depend on the current working directory.

## Graphics

Metal is the default. `--gl` selects the OpenGL 4.1 backend, which is also used if Metal fails to start.

With Xcode installed the build ships a precompiled `NovaScene.metallib`. With only the Command
Line Tools there is no Metal compiler, so the app compiles the bundled MSL at launch: same
picture, slower first start.

## Signing

The script performs ad-hoc signing (`codesign -s -`) for local use. Public distribution outside the App Store requires your Developer ID Application identity plus notarization; replace the ad-hoc signing step with your certificate and notarization workflow.

## Packaging notes

- `NOVA_ARCHS="arm64;x86_64" ./scripts/build_macos.sh` builds Universal 2 if every dependency has both slices.
- `NOVA_DEPLOYMENT_TARGET` overrides the default target (the running macOS).
- Non-system dylibs are copied to `Contents/Frameworks` and rewritten to `@rpath`.
