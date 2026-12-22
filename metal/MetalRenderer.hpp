#pragma once
// Metal backend. Plain C++ header: every Objective-C type stays in the .mm file.
#include "IRenderer.hpp"
namespace ss {
class MetalRenderer final : public IRenderer {
public:
  MetalRenderer(); ~MetalRenderer() override;
  bool init(SDL_Window*, const std::filesystem::path&, bool vsync) override;
  void shutdown() override;
  void drawableSize(int& w, int& h) const override;
  void setLogos(const LogoSet&) override;
  void draw(const FrameInput&, std::vector<uint8_t>*) override;
  const char* name() const override { return "Metal"; }
private:
  struct Impl; std::unique_ptr<Impl> d_;
};
}
