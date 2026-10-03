# macOS port

ShockScene 1.2 builds as a native macOS `.app` bundle on Apple Silicon and Intel Macs.

## Requirements

- macOS 11 or newer
- Xcode Command Line Tools (`xcode-select --install`)
- Homebrew

The build script installs/checks: CMake, pkg-config, SDL2 and libopenmpt.

## One-command build

```sh
./scripts/build_macos.sh
open build-macos/ShockScene.app
```

For a distributable ad-hoc-signed ZIP:

```sh
./scripts/package_macos.sh
```

Output: `dist/ShockScene-macOS.zip` and SHA-256 sidecar.

## Bundle layout

`ShockScene.app/Contents/MacOS/ShockScene` is the executable. GLSL lives in `Contents/Resources/shaders`. If `assets/music.s3m` exists at configure/build time it is embedded as `Contents/Resources/assets/music.s3m`.

The runtime resolves resources relative to the application bundle, so Finder launching does not depend on the current working directory.

## OpenGL

Apple's OpenGL implementation is deprecated but remains available. The port requests Apple's supported forward-compatible OpenGL 3.2 Core Profile. The demo shaders target GLSL 150-compatible functionality and do not require post-3.2 APIs.

## Signing

The script performs ad-hoc signing (`codesign -s -`) for local use. Public distribution outside the App Store requires your Developer ID Application identity plus notarization; replace the ad-hoc signing step with your certificate and notarization workflow.

## v1.3 release hardening

- Native Apple OpenGL 3.2 Core / GLSL 150 path.
- Retina drawable-size rendering.
- `F` toggles borderless desktop fullscreen; F1 toggles telemetry title.
- Build fails with actionable SDL/OpenGL errors instead of silently continuing.
- Tracker speed and tempo are sampled from libopenmpt every audio callback.
- 512-frame audio callback reduces synchronization latency versus the previous 1024-frame buffer.
- Packaging recursively copies non-system dylibs into `Contents/Frameworks` and rewrites install names to `@rpath`, removing normal Homebrew runtime dependencies from the distributed app.
- `SHOCKSCENE_ARCHS="arm64;x86_64" ./scripts/build_macos.sh` requests a Universal 2 build when all dependencies contain both slices. Native `arm64` is the default on Apple Silicon.
- `SHOCKSCENE_DEPLOYMENT_TARGET` can override the default running-macOS deployment target, but only when every linked dependency supports the requested lower version.

For public distribution, replace ad-hoc signing with a Developer ID Application identity and notarize the final ZIP/app. The included scripts intentionally do not assume access to private signing credentials.
