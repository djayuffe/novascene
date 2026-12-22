#include "Renderer.hpp"
#if defined(NOVA_METAL)
#include "MetalRenderer.hpp"
#endif
namespace ss {
std::unique_ptr<IRenderer> makeRenderer(bool metal){
#if defined(NOVA_METAL)
  if(metal)return std::make_unique<MetalRenderer>();
#endif
  (void)metal;return std::make_unique<Renderer>();
}
}
