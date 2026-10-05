#include "App.hpp"
#include "Renderer.hpp"   // GL symbols (glGetString/GL_VERSION) used on the --gl path

namespace ss {
namespace {
void setGlAttribute(SDL_GLattr attr, int value, const char* name) {
  if (SDL_GL_SetAttribute(attr, value) != 0) {
    throw std::runtime_error(std::string("SDL_GL_SetAttribute(") + name + "): " + SDL_GetError());
  }
}
}

void App::shutdown() {
  audio_.close();
  // Delete GPU resources while the context is still current - they are owned
  // by the context and must not outlive it (deleting after
  // SDL_GL_DeleteContext is undefined behavior). renderer_->shutdown() is
  // idempotent and is a no-op for the Metal backend (ARC + MTKView teardown).
  if (renderer_) renderer_->shutdown();
  if (gl_) { SDL_GL_DeleteContext(gl_); gl_ = nullptr; }
  if (win_) { SDL_DestroyWindow(win_); win_ = nullptr; }
  SDL_Quit();
}

void App::title(const MusicalControls& c, const SceneState& s, double fps) {
  if (!debug_ || !win_) return;
  char b[512];
  std::snprintf(b, sizeof(b),
      "NovaScene | %.1f FPS | %.2fs | O/P/R %d/%d/%d | %s | E %.2f K %.2f S %.2f H %.2f B %.2f M %.2f",
      fps, c.seconds, c.order, c.pattern, c.row, Timeline::name(s.current),
      c.energy, c.kick, c.snare, c.hat, c.bass, c.melody);
  SDL_SetWindowTitle(win_, b);
}

int App::run(int argc, char** argv) {
  const auto resources = resourceRoot();
  bool direct = false, solid = false, text = false;
  std::filesystem::path music, logo;
  bool noLogo = false;
  bool noHidpi = false;   // render at logical (not Retina 2x) resolution: big perf win
  bool noSync = false;    // disable vsync for maximum FPS (can tear)
  // Backend selection: Metal is the new default on macOS; --gl forces the
  // original OpenGL path (a safety net). On non-Mac platforms there is no Metal
  // so this is always OpenGL.
  bool forceGL = false;
  {
    std::vector<std::string> args(argv + 1, argv + argc);
    std::vector<std::string> positional;
    for (size_t i = 0; i < args.size(); ++i) {
      const std::string a = args[i];   // copy, not reference (avoids aliasing past ++i)
      if (a == "--direct") direct = true;
      else if (a == "--solid") solid = true;
      else if (a == "--text") text = true;
      else if (a == "--no-logo") noLogo = true;
      else if (a == "--no-hidpi") noHidpi = true;
      else if (a == "--nosync") noSync = true;
      else if (a == "--gl") forceGL = true;   // force the original OpenGL backend
      else if (a == "--logo") {
        if (i + 1 >= args.size()) {
          std::cerr << "Error: --logo requires a file path argument\n";
          return 2;
        }
        logo = std::filesystem::path(args[++i]);
      }
      else if (a == "--help" || a == "-h") {
        std::cout << "Usage: NovaScene [music.s3m] [--direct] [--solid] [--text]\n"
                   << "                  [--logo CARD.jpg] [--no-logo]\n"
                   << "                  [--no-hidpi] [--nosync]\n"
                   << "  --direct   render scene straight to screen (skip FBO + post)\n"
                   << "  --solid    fill screen with solid blue (prove GL/present path)\n"
                   << "  --text     render ONLY the text layer (font/scroller/title/\n"
                   << "             greetings) big + bright on black - isolate the text\n"
                   << "  --logo     use a pre-rendered UBER logo card (JPG/PNG) as the\n"
                   << "              UBER opener (default: UBER_06_neon_glitch...jpg if\n"
                   << "              present in UBER_Fullscreen_Logo_Pack/)\n"
                   << "  --no-logo  force the shader-drawn UBER wordmark (no image)\n"
                    << "  --no-hidpi render at logical (not Retina 2x) resolution: big\n"
                    << "             performance win on Mac Retina displays\n"
                     << "  --nosync   disable vsync for maximum FPS (image may tear)\n"
                     << "  --gl       force the original OpenGL backend (Metal is the\n"
                     << "             default on macOS; use --gl as a fallback)\n"
                     << "Hotkeys: SPACE play/pause  N/P next/previous scene (skip chapter)\n"
                    << "          LEFT/RIGHT seek 10s  HOME restart  F fullscreen  F1 info\n";
        return 0;
      } else positional.push_back(std::move(a));
    }
    music = !positional.empty() ? std::filesystem::path(positional.front())
                                  : resources / "assets/music.s3m";
    // Default UBER logo: the whole pack directory (all 20 cards, cycled by the
    // opener), if present. A --logo arg may name a directory (sequence) or a
    // single file (one card).
    if (!noLogo && logo.empty()) {
      const auto pack = resources / "UBER_Fullscreen_Logo_Pack";
      if (std::filesystem::is_directory(pack)) logo = pack;
    }
  }

  if (SDL_Init(SDL_INIT_VIDEO | SDL_INIT_AUDIO | SDL_INIT_TIMER) != 0) {
    std::cerr << "SDL_Init: " << SDL_GetError() << '\n';
    return 1;
  }

  try {
    // Backend choice: Metal on macOS (the new default), OpenGL everywhere else
    // or when --gl is passed. The GL backend needs a GL context + an
    // SDL_WINDOW_OPENGL window; Metal needs neither (its MTKView manages its
    // own CAMetalLayer), so we only set the GL attributes / create the GL
    // context on the OpenGL path.
    useMetal_ = false;
#if defined(__APPLE__)
    if (!forceGL) useMetal_ = true;
#else
    (void)forceGL;   // no Metal on non-Mac platforms; the flag is a no-op
#endif
    if (useMetal_) {
      // Metal: plain (non-GL) resizable window; the MTKView renders into it.
      Uint32 winFlags = SDL_WINDOW_RESIZABLE;
      if (!noHidpi) winFlags |= SDL_WINDOW_ALLOW_HIGHDPI;
      win_ = SDL_CreateWindow("NovaScene", SDL_WINDOWPOS_CENTERED, SDL_WINDOWPOS_CENTERED,
                              1280, 720, winFlags);
      if (!win_) throw std::runtime_error(std::string("SDL_CreateWindow: ") + SDL_GetError());
      std::cout << "Resources: " << resources << "\nBackend: Metal (MTKView)\n";
    } else {
// Request an OpenGL 4.1 core context so the shaders can declare #version 410
// (GLSL 4.10) - the modern, strictly-defined language version. The Metal/GL
// driver on macOS reports 4.1; requesting 4.1 gives the full 4.10 GLSL feature
// set (robust int/array semantics) instead of the 1.50-era profile the 3.2
// context was returning.
#if defined(__APPLE__)
      setGlAttribute(SDL_GL_CONTEXT_MAJOR_VERSION, 4, "major");
      setGlAttribute(SDL_GL_CONTEXT_MINOR_VERSION, 1, "minor");
      setGlAttribute(SDL_GL_CONTEXT_FLAGS, SDL_GL_CONTEXT_FORWARD_COMPATIBLE_FLAG, "flags");
#else
      setGlAttribute(SDL_GL_CONTEXT_MAJOR_VERSION, 4, "major");
      setGlAttribute(SDL_GL_CONTEXT_MINOR_VERSION, 1, "minor");
#endif
      setGlAttribute(SDL_GL_CONTEXT_PROFILE_MASK, SDL_GL_CONTEXT_PROFILE_CORE, "profile");
      setGlAttribute(SDL_GL_DOUBLEBUFFER, 1, "doublebuffer");
      setGlAttribute(SDL_GL_DEPTH_SIZE, 0, "depth");
      setGlAttribute(SDL_GL_STENCIL_SIZE, 0, "stencil");

      // ALLOW_HIGHDPI makes SDL render at the Retina backing scale (2x on Mac),
      // i.e. 4x the pixels. --no-hidpi drops it so we render at logical resolution
      // for a big performance win (the shaders are resolution-independent).
      Uint32 winFlags = SDL_WINDOW_OPENGL | SDL_WINDOW_RESIZABLE;
      if (!noHidpi) winFlags |= SDL_WINDOW_ALLOW_HIGHDPI;
      win_ = SDL_CreateWindow("NovaScene", SDL_WINDOWPOS_CENTERED, SDL_WINDOWPOS_CENTERED,
                              1280, 720, winFlags);
      if (!win_) throw std::runtime_error(std::string("SDL_CreateWindow: ") + SDL_GetError());

      gl_ = SDL_GL_CreateContext(win_);
      if (!gl_) throw std::runtime_error(std::string("SDL_GL_CreateContext: ") + SDL_GetError());
      if (SDL_GL_MakeCurrent(win_, gl_) != 0)
        throw std::runtime_error(std::string("SDL_GL_MakeCurrent: ") + SDL_GetError());
      // vsync on by default (smooth, no tearing); --nosync disables it for max FPS.
      const int swapInterval = noSync ? 0 : 1;
      if (SDL_GL_SetSwapInterval(swapInterval) != 0)
        std::cerr << "Warning: swap interval unavailable: " << SDL_GetError() << '\n';

      std::cout << "Resources: " << resources << '\n'
                << "OpenGL: " << reinterpret_cast<const char*>(glGetString(GL_VERSION)) << '\n'
                << "GLSL: " << reinterpret_cast<const char*>(glGetString(GL_SHADING_LANGUAGE_VERSION)) << '\n';
    }

    // Construct the chosen backend (Metal on macOS by default, GL otherwise).
    renderer_ = makeRenderer(useMetal_);
    renderer_->setDirect(direct);
    renderer_->setSolid(solid);
    renderer_->setText(text);
    // --nosync: uncapped frame rate. On Metal this sets the MTKView's
    // preferredFramesPerSecond to 0 (the default is a 60Hz cap so ProMotion
    // 120Hz doesn't run at 2x the GL path's rate); on GL it's a no-op (vsync
    // is already handled by SDL_GL_SetSwapInterval above).
    renderer_->setFrameRate(noSync ? 0 : 60);
    if (!solid && !renderer_->init(win_, resources / "shaders"))
      throw std::runtime_error("renderer initialization failed");

    // Optional pre-rendered UBER logo cards for the opener (best-effort). A
    // directory loads the whole sequence (cycled by the opener); a file loads a
    // single card.
    if (!solid && !text && !logo.empty()) {
      if (std::filesystem::is_directory(logo)) renderer_->loadLogoSequence(logo);
      else renderer_->loadLogo(logo);
    }

    if (auto a = Analyzer::inspect(music)) {
      const auto report = std::filesystem::temp_directory_path() / "NovaScene-S3M-ANALYSIS.md";
      Analyzer::writeReport(report, *a);
      std::cout << "Loaded " << a->title << " duration=" << a->duration << " orders=" << a->orders << '\n';
    }
    if (!audio_.open(music)) std::cerr << "Running visual-only; pass path to an S3M file.\n";

    bool quit = false;
    auto last = std::chrono::steady_clock::now();
    double avg = .016;
    double visualTime = 0.0;
    while (!quit) {
      SDL_Event e;
      while (SDL_PollEvent(&e)) {
        if (e.type == SDL_QUIT) quit = true;
        if (e.type == SDL_KEYDOWN && e.key.repeat == 0) {
          switch (e.key.keysym.sym) {
            case SDLK_ESCAPE: quit = true; break;
            case SDLK_SPACE: paused_ = !paused_; audio_.play(!paused_); break;
            case SDLK_F1: debug_ = !debug_; if (!debug_) SDL_SetWindowTitle(win_, "NovaScene"); break;
            case SDLK_LEFT: audio_.seek(std::max(0.0, audio_.snapshot().seconds - 10.0)); break;
            case SDLK_RIGHT: audio_.seek(audio_.snapshot().seconds + 10.0); break;
            case SDLK_HOME: audio_.seek(0.0); visualTime = 0.0; break;
            case SDLK_n: skipScene_ = +1; break;   // next scene (skip forward)
            case SDLK_p: skipScene_ = -1; break;   // previous scene (skip back)
            case SDLK_f: {
              const Uint32 flags = SDL_GetWindowFlags(win_);
              SDL_SetWindowFullscreen(win_, (flags & SDL_WINDOW_FULLSCREEN_DESKTOP) ? 0 : SDL_WINDOW_FULLSCREEN_DESKTOP);
              break;
            }
            default: break;
          }
        }
      }

      const auto now = std::chrono::steady_clock::now();
      double dt = std::chrono::duration<double>(now - last).count();
      last = now;
      dt = std::clamp(dt, 0.0, .1);
      avg = avg * .95 + dt * .05;
      if (!paused_) visualTime += dt;

      auto snap = audio_.snapshot();
      // Scene-skip (N/P): jump the playback to the (next|previous) chapter.
      // With a real module we seek by the chapter's START ORDER (seekOrder
      // routes it through the audio thread and computes the exact second); in
      // visual-only mode we just step the synthesized order so the scroller +
      // scene advance. A brief flash confirms the skip.
      if (skipScene_ != 0) {
        const int dir = skipScene_;
        const int cur = snap.order > 0
            ? ss::Timeline::sceneIndexForOrder(snap.order)
            : std::clamp(int(snap.seconds / 17.0), 0, ss::Timeline::kSceneCount - 1);
        const int count = ss::Timeline::kSceneCount;
        const int nxt = std::clamp(cur + dir, 0, count - 1);
        if (audio_.valid()) {
          audio_.seekOrder(ss::Timeline::startOrderFor(nxt));
        } else {
          visualTime = ss::Timeline::startOrderFor(nxt) * 18.0;   // 1 order ~18s in visual mode
        }
        flashScene_ = 0.5;                                        // 0.5s confirm flash
        skipScene_ = 0;
      }
      if (flashScene_ > 0.0) flashScene_ -= dt;
      AudioImpulse imp;
      if (!audio_.valid()) {
        snap.seconds = visualTime;
        snap.order = int(visualTime / 18.0) * 4;
        snap.row = int(std::fmod(visualTime, 18.0) / 18.0 * 64.0);
        snap.serial++;
        // Visual-only: synthesize a gentle pulse from the beat clock.
        const float beat = std::pow(1.0f - std::fmod(float(visualTime), 0.5f) * 2.0f, 4.0f);
        imp.kick = beat;
        imp.hat = beat * 0.5f;
        imp.bass = beat * 0.6f;
        imp.melody = 0.3f + 0.2f * std::sin(float(visualTime) * 0.7f);
        imp.low = imp.kick;
        imp.mid = imp.melody;
        imp.high = imp.hat;
        imp.level = 0.4f;
        imp.rowChanged = true;
      } else {
        imp = audio_.impulse();
      }
      auto c = sync_.update(snap, imp, dt);
      // Publish the real FFT spectrum into the controls (the Waveform +
      // Spectrum scenes read it). If audio is valid, copy the 64 bands from the
      // audio thread (under its mutex); otherwise leave the spectrum at zero
      // (the scenes fall back to their music-only modulation).
       if (audio_.valid()) {
         audio_.spectrum(c.spectrum);
         c.pan = audio_.pan();   // stereo image (-1..1) for pan-reactive scenes
       }
        auto s = timeline_.evaluate(c);
        int w = 1, h = 1;
        // GL: the drawable is the SDL GL window (pixel size). Metal: pass the
        // LOGICAL window size; MetalRenderer::resize() multiplies by the
        // MTKView's contentScaleFactor to get the pixel drawable the display
        // link renders into (offscreen targets must match that, not logical).
        if (useMetal_) {
          SDL_GetWindowSize(win_, &w, &h);
        } else {
          SDL_GL_GetDrawableSize(win_, &w, &h);
        }
        renderer_->resize(w, h);
        // Scene-skip confirm: briefly boost the section pulse so the frame (and
        // the scroller highlight) flashes bright on the skip.
        if (flashScene_ > 0.0) s.sectionPulse = std::max(s.sectionPulse, float(flashScene_));
        renderer_->draw(c, s);
       if (useMetal_) {
        // Metal: the MTKView presents its own drawable from the display link;
        // there is no SDL_GL_SwapWindow. (presentDrawable is in renderFrame.)
      } else {
        SDL_GL_SwapWindow(win_);
      }
       title(c, s, 1.0 / std::max(avg, 1e-6));
    }
  } catch (const std::exception& e) {
    std::cerr << "NovaScene: " << e.what() << '\n';
    shutdown();
    return 2;
  }

  shutdown();
  return 0;
}
}
