#pragma once
// MetalRenderer.hpp - the METAL rendering backend, a drop-in sibling of the
// OpenGL `Renderer`. Same public surface (init/resize/draw/shutdown + the
// direct/solid/text debug modes + logo loading) so App can run either backend
// through one small abstract view (src/IRenderer.hpp).
//
// Architecture (mirrors the GL Renderer 1:1):
//   scene pass  -> offscreen full-res texture   (novaScene)
//   bloom down  -> half-res FLOAT (R16F) texture (novaBloomDown)
//   blur H<->V  -> ping-pong two half-res FLOAT textures (novaBloomBlur)
//   post pass   -> MTKView drawable             (novaPost)
// The MTKView drives the per-frame callback (mtkView:drawableSizeWillChange /
// drawInMTKView). All MSL sources live in metal/ and are compiled with xcrun
// -sdk macosx metal (see CMakeLists) into NovaScene.metal (a #include bundle).
//
// This file is guarded by __APPLE__ so the GL build path is byte-identical on
// non-Mac platforms.

#include <memory>
#include <filesystem>
#include "Timeline.hpp"

#if defined(__APPLE__)
#import <Metal/Metal.h>
#import <MetalKit/MetalKit.h>
#import "NovAShaders.hpp"   // SceneUniforms / PostUniforms / DownUniforms / BlurUniforms / TextUniforms
#endif

namespace ss {

#if defined(__APPLE__)
class MetalRenderer {
public:
  ~MetalRenderer();
  // Create the MTKView (parented to the given SDL window's content view), the
  // MTLDevice, command queue, and compile the pipeline states from the .metal
  // sources. shaderDir is the directory containing NovaScene.metal (the
  // CMake-generated bundle of the individual .metal files).
  bool init(SDL_Window* win, const std::filesystem::path& shaderDir);
  void shutdown();
  void resize(int w, int h);
  void draw(const MusicalControls& c, const SceneState& s);
  void setDirect(bool d) { direct_ = d; }
  void setSolid(bool d)  { solid_  = d; }
  void setText(bool d)   { text_   = d; }
  void setFrameRate(int fps) override;   // caps ProMotion 120Hz; fps<=0 = uncapped
  bool textMode() const { return text_; }
  bool loadLogo(const std::filesystem::path& p);
  bool loadLogoSequence(const std::filesystem::path& dir);
  bool hasLogo() const { return logoTex_ != nullptr; }
private:
#if defined(__APPLE__)
  // MTKView callbacks (forwarded by the NovaMetalBridge delegate object).
  void renderFrame(id<MTKView> view);
  void onResize(int w, int h);
  bool buildPipelines(const std::filesystem::path& shaderDir);
  void makeTargets();
  void destroyTargets();
  static bool decodeCard(const std::filesystem::path& p, int& w, int& h,
                         std::vector<unsigned char>& out);

  id<MTLDevice> device_ = nullptr;
  id<MTLCommandQueue> queue_ = nullptr;
  id<MTLCommandBuffer> cb_ = nullptr;
  id<MTLRenderPipelineState> scenePS_ = nullptr;
  id<MTLRenderPipelineState> postPS_ = nullptr;
  id<MTLRenderPipelineState> downPS_ = nullptr;
  id<MTLRenderPipelineState> blurPS_ = nullptr;
  id<MTLRenderPipelineState> textPS_ = nullptr;

  // Offscreen targets.
  id<MTLTexture> sceneTex_ = nullptr;
  id<MTLTexture> bloomTexA_ = nullptr;
  id<MTLTexture> bloomTexB_ = nullptr;
  int bw_ = 1, bh_ = 1;

  // UBER logo 2D texture array (one layer per card).
  id<MTLTexture> logoTex_ = nullptr;
  float logoAspect_ = 16.0f / 9.0f;
  int logoCount_ = 0;

  // Per-frame CPU uniform blocks (one MTLBuffer per pass; filled in draw()).
  id<MTLBuffer> sceneU_ = nullptr;
  id<MTLBuffer> postU_ = nullptr;
  id<MTLBuffer> downU_ = nullptr;
  id<MTLBuffer> blurU_ = nullptr;
  id<MTLBuffer> textU_ = nullptr;

  int w_ = 1280, h_ = 720;
  float seed_ = 0.5f;
  // Bloom threshold + blur width, computed in draw() from the real FFT (they
  // carry the treble/spectral terms the GL path uses) and stashed so
  // renderFrame applies identical values without re-deriving them.
  float bloomThreshold_ = 0.55f;
  float bloomIntensity_ = 1.6f;
  bool direct_ = false, solid_ = false, text_ = false;
  bool diagDone_ = false;
  std::unique_ptr<MTKView> view_ = nullptr;
#endif
};
#endif   // __APPLE__
}
