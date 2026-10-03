# v1.3.2

- Implemented the previously declared but missing `Analyzer::writeReport`, fixing the final undefined-symbol link failure on arm64 macOS.
- Release tests now use always-active checks instead of `assert`, so `-DNDEBUG` cannot silently disable the tests or create unused-variable warnings.
- macOS deployment target now defaults to the running OS and flows into `Info.plist`; removed the conflicting hard-coded 11.0 target. This matches Homebrew-bottle reality unless the builder deliberately supplies dependencies compatible with an older target.
- Retains the v1.3.1 libopenmpt 0.8.9 const-correct metadata fix and Apple OpenGL warning suppression.

# Changelog

## 1.3.0 — macOS hardening

- Fixed invalid inline Apple preprocessor directives in `App.cpp` that could block compilation.
- Added checked OpenGL attribute/context creation and useful startup GL/GLSL diagnostics.
- Added borderless fullscreen (`F`) and cleaner debug-title toggling.
- Reduced SDL audio callback size from 1024 to 512 frames for lower sync latency.
- Tracker speed and tempo now update from libopenmpt during playback.
- Hardened seeking and audio-device error handling.
- Added native 1024px application artwork and deterministic `.icns` generation.
- Added bundle `@rpath` configuration.
- Added recursive non-system dylib collection into `Contents/Frameworks` and install-name rewriting.
- Embedded dylibs are ad-hoc signed before the app bundle.
- Added configurable architecture/deployment target build variables and Universal 2 instructions.
- Kept GLSL 150 / OpenGL 3.2 Core for Apple compatibility.

## 1.3.2 macOS build fix
- Fixed libopenmpt 0.8.9 metadata const-correctness in Analyzer.cpp.
- Silenced expected Apple OpenGL deprecation annotations with GL_SILENCE_DEPRECATION.
- Expanded core tests so assert-only values do not trigger Release/NDEBUG unused-variable warnings.
