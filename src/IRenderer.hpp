#pragma once
// Implemented by the OpenGL and the Metal backend. App never knows which one it has.
#include "FrameBlock.hpp"
#include "LogoCards.hpp"
struct SDL_Window;
namespace ss {
class IRenderer {
public:
  virtual ~IRenderer() = default;
  virtual bool init(SDL_Window* win, const std::filesystem::path& resources, bool vsync) = 0;
  virtual void shutdown() = 0;                          // idempotent; call before the window dies
  virtual void drawableSize(int& w, int& h) const = 0;  // pixels
  virtual void setLogos(const LogoSet& s) = 0;
  // Renders and presents one frame. Targets follow block.res. capture: RGBA8, top row first.
  virtual void draw(const FrameInput& in, std::vector<uint8_t>* capture = nullptr) = 0;
  virtual const char* name() const = 0;
};
std::unique_ptr<IRenderer> makeRenderer(bool metal);
}
