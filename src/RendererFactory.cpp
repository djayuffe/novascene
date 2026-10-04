// RendererFactory.cpp - picks the render backend. On macOS the default is the
// new Metal backend (preferMetal=true); elsewhere (or if Metal is unavailable)
// it falls back to the original OpenGL backend, which is left byte-for-byte
// untouched as a safety net. The factory returns an IRenderer so App is
// backend-agnostic.
#include "IRenderer.hpp"
#include "Renderer.hpp"
#if defined(__APPLE__)
#include "MetalRenderer.hpp"
#endif
namespace ss {
std::unique_ptr<IRenderer> makeRenderer(bool preferMetal) {
#if defined(__APPLE__)
  if (preferMetal) {
    // Defer init to the caller's window (init takes the SDL_Window); here we
    // just construct. The caller invokes ->init(...) right after.
    return std::make_unique<MetalRenderer>();
  }
#else
  (void)preferMetal;   // no Metal on non-Mac platforms; always OpenGL
#endif
  return std::make_unique<Renderer>();
}
}
