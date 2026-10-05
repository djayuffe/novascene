#pragma once
// IRenderer.hpp - the minimal abstract surface App.cpp needs from a renderer,
// so it can run EITHER the OpenGL backend (Renderer) or the Metal backend
// (MetalRenderer) through one pointer. Both backends implement this interface;
// a factory (makeRenderer) picks the default for the platform (Metal on macOS,
// OpenGL elsewhere) and App never knows which one it has.
#include <memory>
#include <filesystem>
#include "Timeline.hpp"

struct SDL_Window;   // forward decl (both backends take the SDL window in init)

namespace ss {
class IRenderer {
public:
  virtual ~IRenderer() = default;
  // Delete GPU resources while the window/context is still alive. Idempotent.
  virtual void shutdown() = 0;
  // Initialize the backend. shaderDir holds the compiled MSL (Metal) or the
  // GLSL .frag/.vert files (GL). win is the live SDL window.
  virtual bool init(SDL_Window* win, const std::filesystem::path& shaderDir) = 0;
  virtual void resize(int w, int h) = 0;
  virtual void draw(const MusicalControls& c, const SceneState& s) = 0;
  virtual void setDirect(bool d) = 0;
  virtual void setSolid(bool d) = 0;
  virtual void setText(bool d) = 0;
  // Cap the frame rate. fps <= 0 means uncapped (for --nosync). The GL backend
  // handles this via SDL_GL_SetSwapInterval (no-op here); the Metal backend maps
  // it to the MTKView's preferredFramesPerSecond so ProMotion 120Hz is capped
  // to match the GL path and --nosync is honest on Metal too.
  virtual void setFrameRate(int fps) {}
  virtual bool textMode() const = 0;
  virtual bool loadLogo(const std::filesystem::path& p) = 0;
  virtual bool loadLogoSequence(const std::filesystem::path& dir) = 0;
  virtual bool hasLogo() const = 0;
};

// Factory: Metal on macOS (the new default), OpenGL elsewhere. Returns nullptr
// if the chosen backend could not be constructed. The caller owns the result.
std::unique_ptr<IRenderer> makeRenderer(bool preferMetal);

}
