// MetalRenderer.cpp - the METAL backend. Mirrors the GL Renderer.cpp 1:1 in
// behavior (pass order, bloom chain, logo handling, debug modes) but uses an
// MTKView + MTLDevice/CommandQueue/RenderPipelineState instead of GL.
//
// Build: on macOS the CMake step runs
//     xcrun -sdk macosx metal NovaScene.metal -c -o NovaScene.metallib
// (NovaScene.metal is the #include bundle of the individual .metal files).
// This file loads that .metallib (falling back to compiling the .metal source
// at runtime via newLibraryWithSource) and builds one render pipeline state
// per (fragment function, color pixel format), all sharing novaVertex.
//
// The MTKView (a C++ subclass below) drives the per-frame callback; each frame
// encodes the identical pass chain the GL draw() runs:
//     scene -> RGBA16F offscreen
//     bloom down -> RG16F half-res (A)
//     blur H<->V ping-pong A<->B (quality-scaled pass count)
//     post -> MTKView drawable (BGRA8Unorm)
// Uniforms are written into one MTLBuffer per pass (the C++ structs from
// NovAShaders.hpp) - the same layout the .metal files bind, so there is no
// CPU/GPU mismatch.
#if defined(__APPLE__)
#import <Cocoa/Cocoa.h>
#import <MetalKit/MetalKit.h>
#include "MetalRenderer.hpp"
#include <iostream>
#include <vector>
#include <algorithm>
#include <cstdlib>
#include <random>
#include <chrono>
#include <fstream>
#include <SDL.h>
#include <SDL_syswm.h>   // SDL_GetWindowWMInfo -> the host NSWindow (Metal path)
#include "Common.hpp"    // ss::executableDir() -> the metallib next to the executable (bundle-safe)
// stb_image - the one and only place the impl is compiled in (decode logo JPGs).
#define STB_IMAGE_IMPLEMENTATION
#include "stb_image.h"

namespace ss {
namespace {
  // Locate the MSL bundle. Prefer the CMake-generated shaderDir/NovaScene.metal
  // (the #include of the individual .metal files); if absent, emit one here.
  // Returns the path to a source file that `newLibraryWithSource` can compile
  // (empty if none). Prefers a pre-bundled `NovaScene.metal`; otherwise emits
  // `NovaScene.metal.gen` with ABSOLUTE #include paths (so the metal compiler
  // resolves them regardless of CWD). Fails loudly (returns empty) if the
  // component .metal files are missing or the output dir is not writable —
  // never returns a path to a file that doesn't exist.
  std::filesystem::path bundlePath(const std::filesystem::path& shaderDir) {
    const auto p = shaderDir / "NovaScene.metal";
    if (std::filesystem::exists(p)) return p;
    // The component .metal files live next to each other; locate the dir that
    // actually contains them (shaderDir, or its parent if the components are
    // one level up).
    const char* names[] = {"novaVertex.metal", "nova.metal", "bloom.metal",
                           "post.metal", "text.metal"};
    std::filesystem::path compDir = shaderDir;
    if (!std::filesystem::exists(compDir / names[0]) &&
        std::filesystem::exists(shaderDir.parent_path() / names[0]))
      compDir = shaderDir.parent_path();
    for (const char* n : names)
      if (!std::filesystem::exists(compDir / n)) {
        std::cerr << "Metal: runtime-compile fallback missing "
                  << (compDir / n).string() << "\n";
        return {};
      }
    const auto out = shaderDir / "NovaScene.metal.gen";
    std::ofstream f(out, std::ios::binary);
    if (!f) { std::cerr << "Metal: cannot write " << out.string()
                        << " (read-only?)\n"; return {}; }
    for (const char* n : names)
      f << "\n#include \"" << (compDir / n).string() << "\"\n";
    f.flush();
    if (!f) { std::cerr << "Metal: failed writing " << out.string() << "\n";
              return {}; }
    return out;
  }
  std::string slurp(const std::filesystem::path& p) {
    std::ifstream f(p, std::ios::binary);
    return std::string((std::istreambuf_iterator<char>(f)), {});
  }
}

// The MTKView subclass. Holds a back-pointer to the C++ MetalRenderer and
// forwards each display frame into its render(). MTKView calls these on the
// main thread (its internal CVDisplayLink / timer).
@interface NovaMTKView : MTKView
@property (nonatomic, assign) ss::MetalRenderer* owner;
@end
@implementation NovaMTKView
// (The MTKView itself does not forward; the NovaMetalBridge delegate does.
//  This subclass only exists to hold the `owner` back-pointer the bridge sets.)
@end

// A thin ObjC object the view can hold that just calls back into C++. This
// keeps the C++ class free of ObjC runtime symbols while still being the MTKView
// delegate. (The view retains the bridge for its lifetime.)
@interface NovaMetalBridge : NSObject <MTKViewDelegate>
- (instancetype)initWithOwner:(ss::MetalRenderer*)owner;
- (void)drawableSizeWillChange:(MTKView*)view size:(CGSize)size;
- (void)drawInMTKView:(MTKView*)view;
@end
@implementation NovaMetalBridge { ss::MetalRenderer* owner_; }
- (instancetype)initWithOwner:(ss::MetalRenderer*)owner {
  if (self = [super init]) { owner_ = owner; }
  return self;
}
- (void)drawableSizeWillChange:(MTKView*)view size:(CGSize)size {
  owner_->onResize(int(size.width), int(size.height));
}
- (void)drawInMTKView:(MTKView*)view { owner_->renderFrame(view); }
@end

MetalRenderer::~MetalRenderer(){ shutdown(); }
bool MetalRenderer::decodeCard(const std::filesystem::path& p, int& w, int& h,
                               std::vector<unsigned char>& out){
  int comp = 0;
  unsigned char* px = stbi_load(p.string().c_str(), &w, &h, &comp, 3);   // force RGB
  if (!px || w < 2 || h < 2) { if (px) stbi_image_free(px); return false; }
  out.assign(px, px + size_t(w) * h * 3);
  stbi_image_free(px);
  return true;
}
void MetalRenderer::shutdown(){
  if (view_) {
    view_.delegate = nullptr;
    [view_ removeFromSuperview];   // detach BEFORE ARC releases it (#5: a view
                                   // dealloc'd while still in the AppKit
                                   // hierarchy can crash on a later layout pass)
  }
  if (cb_) [cb_ waitUntilCompleted];   // drain the GPU before releasing refs (#2)
  view_.reset();
  device_ = queue_ = cb_ = nullptr;
  scenePS_ = postPS_ = downPS_ = blurPS_ = textPS_ = nullptr;
  sceneTex_ = bloomTexA_ = bloomTexB_ = nullptr;
  logoTex_ = nullptr;
  sceneU_ = postU_ = downU_ = blurU_ = textU_ = nullptr;
}
// Build one render pipeline state for a given fragment function name + the
// offscreen (RGBA16F) or drawable (BGRA8Unorm) color format. All passes share
// the novaVertex vertex function.
static id<MTLRenderPipelineState> makePS(id<MTLDevice> dev, id<MTLLibrary> lib,
                                         const char* frag, MTLPixelFormat fmt){
  auto vs = [lib functionWithName:[NSString stringWithUTF8String:"novaVertex"]];
  auto fs = [lib functionWithName:[NSString stringWithUTF8String:frag]];
  auto d = [MTLRenderPipelineDescriptor new];
  d.vertexFunction = vs;
  d.fragmentFunction = fs;
  [d.colorAttachments[0] setPixelFormat:fmt];
  d.colorAttachments[0].isBlendEnabled = NO;
  NSError* err = nullptr;
  auto ps = [dev newRenderPipelineStateWithDescriptor:d error:&err];
  if (!ps) { std::cerr << "Metal: pipeline '" << frag << "' failed: "
                       << (err ? [err.localizedDescription UTF8String] : "?") << "\n"; }
  return ps;
}
bool MetalRenderer::buildPipelines(const std::filesystem::path& shaderDir){
  // Load the library: prefer the pre-compiled NovaScene.metallib next to the
  // bundle; else compile the .metal source at runtime.
  id<MTLLibrary> lib = nullptr;
  // The metallib ships NEXT TO THE EXECUTABLE (Contents/MacOS for a bundle),
  // so resolve it from the executable dir, not the CWD — a double-clicked .app
  // launches with CWD="/" and would otherwise never find its own library.
  // (C-H1) The runtime-compile fallback reads the real shaderDir App passed.
  const std::filesystem::path metallib = ss::executableDir() / "NovaScene.metallib";
  if (std::filesystem::exists(metallib)) {
    NSURL* url = [[NSURL alloc] initFileURLWithPath:
                   [NSString stringWithUTF8String:metallib.string().c_str()]];
    lib = [device_ newLibraryWithURL:url error:nil];
  }
  if (!lib) {
    const auto src = bundlePath(shaderDir);
    if (src.empty()) {
      std::cerr << "Metal: no pre-built NovaScene.metallib and the runtime-compile "
                   "fallback could not be assembled (see messages above).\n";
      return false;
    }
    const std::string code = slurp(src);
    lib = [device_ newLibraryWithSource:
             [NSString stringWithUTF8String:code.c_str()]
                                options:nullptr error:nil];
  }
  if (!lib) { std::cerr << "Metal: could not load MSL library.\n"; return false; }
  const MTLPixelFormat offscreen = MTLPixelFormatRGBA16Float;
  const MTLPixelFormat drawable  = MTLPixelFormatBGRA8Unorm;
  scenePS_ = makePS(device_, lib, "novaScene", offscreen);
  postPS_  = makePS(device_, lib, "novaPost",  drawable);
  // RGBA16F (3 color channels) to match the GL bloom FBO (GL_RGBA16F). RG16F
  // would discard the blue channel at every down/blur pass, so a blue-tinted
  // glow would differ from the GL reference. (Cross-backend parity.)
  downPS_  = makePS(device_, lib, "novaBloomDown", MTLPixelFormatRGBA16Float);
  blurPS_  = makePS(device_, lib, "novaBloomBlur", MTLPixelFormatRGBA16Float);
  textPS_  = makePS(device_, lib, "novaText",  drawable);
  return scenePS_ && postPS_ && downPS_ && blurPS_ && textPS_;
}
bool MetalRenderer::init(SDL_Window* win, const std::filesystem::path& shaderDir){
  try {
    device_ = MTLCreateSystemDefaultDevice();
    if (!device_) { std::cerr << "Metal: no MTLDevice (no GPU?)\n"; return false; }
    queue_ = [device_ newCommandQueue];
    // Parent the MTKView into the SDL window's REAL content view so it is
    // actually hosted (an unparented view never displays and gets no display
    // link). SDL_GetWindowWMInfo hands us the underlying NSWindow; its
    // contentView (the SDL content view) is where the MTKView lives. The view
    // is autoresizing-tracked so it follows window resizes (App also calls
    // resize() on SDL_WINDOWEVENT_SIZE_CHANGED to match the offscreen targets).
    SDL_SysWMinfo wm;
    SDL_zero(wm);
    if (SDL_GetWindowWMInfo(win, &wm) != SDL_TRUE ||
        wm.info.cocoa.window == nil) {
      std::cerr << "Metal: could not get the host NSWindow from the SDL window\n";
      return false;
    }
    NSWindow* host = (NSWindow*)wm.info.cocoa.window;
    NSView* content = [host contentView];
    NSRect r = [content bounds];
    if (r.size.width < 1 || r.size.height < 1) r = NSMakeRect(0, 0, 1280, 720);
    view_ = [[NovaMTKView alloc] initWithFrame:r];
    if (!view_) { std::cerr << "Metal: MTKView alloc failed.\n"; return false; }
    // Late error path (buildPipelines fail after the view is hosted) must not
    // leak the view/buffers - detach and reset them, same as shutdown().
    auto cleanup = [this, content]() {
      if (view_) {
        view_.delegate = nullptr;
        [view_ removeFromSuperview];
        view_ = nullptr;
      }
      sceneU_ = postU_ = downU_ = blurU_ = textU_ = nullptr;
      scenePS_ = postPS_ = downPS_ = blurPS_ = textPS_ = nullptr;
      (void)content;
    };
    view_.device = device_;
    view_.colorPixelFormat = MTLPixelFormatBGRA8Unorm;
    view_.owner = this;
    view_.autoresizingMask = NSViewWidthSizable | NSViewHeightSizable;
    view_.preferredFramesPerSecond = 60;   // cap ProMotion 120Hz to match the
                                            // GL path's vsync'd 60fps (#10).
                                            // --nosync overrides this to 0.
    [content addSubview:view_];
    auto* bridge = [[NovaMetalBridge alloc] initWithOwner:this];
    view_.delegate = bridge;
    bridge.delegate = view_;
    // Per-pass uniform buffers (sized to the C++ structs, one each).
    sceneU_ = [device_ newBufferWithLength:sizeof(SceneUniforms) options:0];
    postU_  = [device_ newBufferWithLength:sizeof(PostUniforms) options:0];
    downU_  = [device_ newBufferWithLength:sizeof(DownUniforms) options:0];
    blurU_  = [device_ newBufferWithLength:sizeof(BlurUniforms) options:0];
    textU_  = [device_ newBufferWithLength:sizeof(TextUniforms) options:0];
    if (!buildPipelines(shaderDir)) { cleanup(); return false; }
    makeTargets();
    // Per-run seed (mirrors the GL Renderer).
    std::random_device rd;
    const uint32_t a = rd();
    const uint32_t b = uint32_t(std::chrono::steady_clock::now().time_since_epoch().count());
    std::mt19937 rng(a ^ uint32_t(b << 1));
    seed_ = float(rng() % 1000) / 1000.0f;
    std::cout << "Metal device: " << [device_.name UTF8String] << "\n";
    return true;
  } catch (const std::exception& e) {
    std::cerr << "Metal: " << e.what() << "\n";
    return false;
  }
}
void MetalRenderer::makeTargets(){
  destroyTargets();
  const int W = std::max(1, w_), H = std::max(1, h_);
  auto desc = [MTLTextureDescriptor texture2DDescriptorWithPixelFormat:
                 MTLPixelFormatRGBA16Float width:W height:H mipmapped:NO];
  desc.usage = MTLTextureUsageRenderTarget | MTLTextureUsageShaderRead;
  sceneTex_ = [device_ newTextureWithDescriptor:desc];
  bw_ = std::max(1, W / 2); bh_ = std::max(1, H / 2);
  auto bdesc = [MTLTextureDescriptor texture2DDescriptorWithPixelFormat:
                  MTLPixelFormatRGBA16Float width:bw_ height:bh_ mipmapped:NO];
  bdesc.usage = MTLTextureUsageRenderTarget | MTLTextureUsageShaderRead;
  bloomTexA_ = [device_ newTextureWithDescriptor:bdesc];
  bloomTexB_ = [device_ newTextureWithDescriptor:bdesc];
}
void MetalRenderer::destroyTargets(){ sceneTex_ = bloomTexA_ = bloomTexB_ = nullptr; }
void MetalRenderer::onResize(int w, int h){ resize(w, h); }
void MetalRenderer::setFrameRate(int fps){
  // fps <= 0 = uncapped (--nosync); otherwise cap the MTKView's display link so
  // a 120Hz ProMotion display doesn't render at 2x the GL path's rate.
  if (view_) view_.preferredFramesPerSecond = fps > 0 ? fps : 0;
}
void MetalRenderer::resize(int w, int h){
  // The MTKView's drawable is PIXEL size: the autoresizing view is laid out to
  // the content view's logical bounds, then AppKit multiplies by
  // contentScaleFactor (2x on Retina). The offscreen targets MUST be sized to
  // that pixel drawable (renderFrame reads mv.drawableSize), not the logical
  // window size App passes. Without this, HiDPI renders a quarter-size scene
  // stretched 4x and --no-hidpi is silently ignored. (C-H1/C-H2)
  float scale = 1.0f;
  if (view_) {
    NSView* sv = (NSView*)view_;
    scale = [sv contentScaleFactor];
    if (scale < 1.0f) scale = 1.0f;
  }
  const int nw = std::max(1, int(std::max(1, w) * scale));
  const int nh = std::max(1, int(std::max(1, h) * scale));
  if (nw == w_ && nh == h_) return;
  w_ = nw; h_ = nh;
  makeTargets();
}
// The per-frame GPU work (called by the MTKView each display frame). Encodes
// the identical pass chain to Renderer::draw() in the GL backend. The latest
// uniforms were stashed into the CPU buffers by draw().
void MetalRenderer::renderFrame(id<MTKView> mv){
  id<MTLDrawable> drawable = [mv nextDrawable];
  if (!drawable) return;
  cb_ = [queue_ commandBuffer];
  // Size the OFFSCREEN passes from the targets' own dimensions, not the
  // drawable. If a resize fires between makeTargets and this frame, the
  // targets and the drawable can differ by one frame; sizing the pass from the
  // target guarantees the viewport never writes out of bounds (a drawable
  // mismatch degrades to a stretched post-composite, never an OOB render).
  // (#3) The scene/post resolution uniform is the SAME value, so draw() no
  // longer needs to write it (#1: one owner per field).
  const int W = int(std::max(1, direct_ ? drawable.texture.width : sceneTex_.width));
  const int H = int(std::max(1, direct_ ? drawable.texture.height : sceneTex_.height));
  const float pixels = float(std::max(1,W)) * float(std::max(1,H));
  const float q = std::clamp(std::sqrt(2073600.0f / std::max(1.0f, pixels)), 0.55f, 1.0f);
  // Re-fill the quality-dependent uniforms each frame (cheap; keeps the frame
  // accurate if the window resizes mid-run).
  auto* su = (SceneUniforms*)sceneU_.contents;
  su->resolution[0] = float(W); su->resolution[1] = float(H); su->quality = q;
  auto* pu = (PostUniforms*)postU_.contents;
  pu->resolution[0] = float(W); pu->resolution[1] = float(H);
  pu->quality = q;   // was never set -> uninitialized buffer (B-H1)
  auto* tu = (TextUniforms*)textU_.contents;
  tu->resolution[0] = float(W); tu->resolution[1] = float(H);

  // Helper: encode one fullscreen pass (shared vertex function, no vertex
  // buffers - the triangle comes from [[vertex_id]]).
  auto pass = [&](id<MTLRenderPipelineState> ps, id<MTLTexture> color,
                  int vw, int vh, id<MTLBuffer> uniform,
                  id<MTLTexture> tex0, id<MTLTexture> tex1) {
    auto rd = [MTLRenderPassDescriptor renderPassDescriptor];
    [rd.colorAttachments[0] setTexture:color];
    [rd.colorAttachments[0] setLoadAction:MTLLoadActionClear];
    [rd.colorAttachments[0] setStoreAction:MTLStoreActionStore];
    [rd.colorAttachments[0] setClearColor:MTLClearColorMake(0,0,0,1)];
    auto enc = [cb_ renderCommandEncoderWithDescriptor:rd];
    [enc setViewportOriginX:0 originY:0 zIndexRangeMin:0 zIndexRangeMax:1
              width:float(vw) height:float(vh)];
    [enc setRenderPipelineState:ps];
    // The per-pass uniform block is a FRAGMENT buffer ([[buffer(0)]] on the
    // fragment function); the vertex function is [[vertex_id]]-only, so the
    // uniform must be bound with setFragmentBuffer, not setVertexBuffer.
    [enc setFragmentBuffer:uniform offset:0 atIndex:0];
    if (tex0) [enc setFragmentTexture:tex0 atIndex:0];
    if (tex1) [enc setFragmentTexture:tex1 atIndex:1];
    [enc drawPrimitives:MTLPrimitiveTypeTriangle vertexStart:0 vertexCount:3];
    [enc endEncoding];
  };

  if (solid_) {
    auto rd = [MTLRenderPassDescriptor renderPassDescriptor];
    [rd.colorAttachments[0] setTexture:drawable.texture];
    [rd.colorAttachments[0] setLoadAction:MTLLoadActionClear];
    [rd.colorAttachments[0] setStoreAction:MTLStoreActionStore];
    [rd.colorAttachments[0] setClearColor:MTLClearColorMake(0.2,0.5,0.9,1)];
    auto enc = [cb_ renderCommandEncoderWithDescriptor:rd];
    [enc endEncoding];
    [cb_ presentDrawable:drawable];
    [cb_ commit];
    return;
  }
  if (text_) {
    pass(textPS_, drawable.texture, W, H, textU_, nullptr, nullptr);
    [cb_ presentDrawable:drawable];
    [cb_ commit];
    return;
  }
  // Pass 1: scene -> offscreen RGBA16F (or straight to the drawable in direct).
  const id<MTLTexture> sceneTarget = direct_ ? drawable.texture : sceneTex_;
  pass(scenePS_, sceneTarget, W, H, sceneU_, logoTex_, nullptr);
  if (direct_) { [cb_ presentDrawable:drawable]; [cb_ commit]; return; }
  // Pass 1b: threshold + 2x downsample the scene into bloom A (half-res). The
  // threshold + blur width were computed in draw() from the real FFT (they
  // include the treble/spectral terms the GL path uses) and stashed here.
  auto* du = (DownUniforms*)downU_.contents;
  du->threshold = bloomThreshold_;
  pass(downPS_, bloomTexA_, bw_, bh_, downU_, sceneTex_, nullptr);
  // Pass 1c: ping-pong the separable Gaussian blur A<->B (quality-scaled count).
  const int passes = int(2 + 2 * q);   // 3..4 H+V passes (mirrors the GL logic)
  for (int i = 0; i < passes; ++i) {
    const bool toB = (i % 2 == 0);
    const id<MTLTexture> src = toB ? bloomTexA_ : bloomTexB_;
    const id<MTLTexture> dst = toB ? bloomTexB_ : bloomTexA_;
    auto* bu = (BlurUniforms*)blurU_.contents;
    bu->texel[0] = 1.0f / float(bw_);
    bu->texel[1] = 1.0f / float(bh_);
    bu->dir = toB ? 0.0f : 1.0f;
    bu->intensity = bloomIntensity_;
    pass(blurPS_, dst, bw_, bh_, blurU_, src, nullptr);
  }
  // Pass 2: post -> drawable (composites the finished bloom A).
  const id<MTLTexture> bloomOut = bloomTexA_;   // even pass count -> A
  pass(postPS_, drawable.texture, W, H, postU_, sceneTex_, bloomOut);
  [cb_ presentDrawable:drawable];
  [cb_ commit];
}
void MetalRenderer::draw(const MusicalControls& c, const SceneState& s){
  // In the MTKView-driven model the GPU work happens in renderFrame (the
  // display link). draw() just stashes the latest per-frame data into the CPU
   // uniform buffers so the next frame uses them (the MTKView fires at 60/120Hz
   // independently of the SDL loop cadence).
   auto* su = (SceneUniforms*)sceneU_.contents;
   // resolution is written by renderFrame (the sole owner) from the actual
   // target/drawable size; draw() only stashes the music/scene data. (#1)
   su->time = float(c.seconds); su->beat = c.beat; su->beatPhase = c.beatPhase;
  su->kick = c.kick; su->snare = c.snare; su->hat = c.hat; su->bass = c.bass;
  su->melody = c.melody; su->energy = c.energy; su->drop = c.drop; su->mix = s.mix;
  su->section = s.sectionPulse; su->local = s.local;
  su->scene = int(s.current); su->prevScene = int(s.previous);
  su->transition = s.transitionSpeed; su->stereo = c.stereo; su->low = c.low;
  su->mid = c.mid; su->high = c.high; su->seed = seed_;
  for (int b = 0; b < kSpectrumBins; ++b) su->spectrum[b] = c.spectrum[b];
  su->pan = c.pan;
  su->logoValid = logoTex_ ? 1 : 0;
  su->logoCount = float(logoCount_ > 0 ? logoCount_ : 1);
   su->logoAspect = logoAspect_;
   auto* pu = (PostUniforms*)postU_.contents;
   pu->time = float(c.seconds); pu->kick = c.kick; pu->snare = c.snare;   // resolution+quality in renderFrame
  pu->energy = c.energy; pu->beat = c.beat; pu->bass = c.bass;   // quality set in renderFrame (q is per-drawable)
  auto* tu = (TextUniforms*)textU_.contents;
  tu->time = float(c.seconds);   // --text scroll/hue drive (was never set -> frozen)
  // Bloom threshold + blur width, computed here from the real FFT (the only
  // place c.spectrum is available) and stashed so renderFrame uses identical
  // values to the GL path (Renderer.cpp:431-472).
  float specSum = 0.0f, trebleSum = 0.0f;
  for (int b = 0; b < kSpectrumBins; ++b) {
    specSum += c.spectrum[b];
    if (b >= kSpectrumBins / 2) trebleSum += c.spectrum[b];
  }
  const float specAvg = specSum / float(kSpectrumBins);
  const float treble = trebleSum / float(kSpectrumBins / 2);
  const float specOn = (specSum > 1e-4f) ? 1.0f : 0.0f;
  bloomThreshold_ = 0.55f - 0.10f * c.energy - 0.06f * specOn * treble;
  bloomIntensity_ = 1.6f * (0.7f + 0.6f * c.bass + 0.5f * c.kick + 0.4f * specOn * specAvg);
}
bool MetalRenderer::loadLogo(const std::filesystem::path& p){
  if (!device_) { std::cerr << "[logo] no Metal device.\n"; return false; }
  int w = 0, h = 0; std::vector<unsigned char> px;
  if (!decodeCard(p, w, h, px)) {
    std::cerr << "[logo] could not decode " << p.string()
              << " - using shader-drawn UBER logo.\n";
    return false;
  }
  logoAspect_ = float(w) / float(h);
  logoCount_ = 1;
  logoTex_ = [device_ newTextureWithDescriptor:
      [MTLTextureDescriptor texture2DArrayDescriptorWithPixelFormat:
          MTLPixelFormatRGB8Unorm width:w height:h arrayLength:1 mipmapped:NO]];
  [logoTex_ replaceRegion:MTLRegion3DMake(0,0,0, w,h,1) mipmapLevel:0
       textureSlice:0 withBytes:px.data() bytesPerRow:size_t(w)*3];
  std::cout << "[logo] loaded " << p.filename().string() << " (" << w << "x" << h << ").\n";
  return true;
}
bool MetalRenderer::loadLogoSequence(const std::filesystem::path& dir){
  if (!device_) { std::cerr << "[logo] no Metal device.\n"; return false; }
  if (!std::filesystem::exists(dir)) {
    std::cerr << "[logo] sequence dir not found: " << dir.string() << "\n";
    return false;
  }
  std::vector<std::filesystem::path> files;
  for (const auto& e : std::filesystem::directory_iterator(dir)) {
    if (!e.is_regular_file()) continue;
    const std::string ext = e.path().extension().string();
    if (ext != ".jpg" && ext != ".jpeg" && ext != ".png") continue;
    const std::string f = e.path().filename().string();
    const bool isCard = f.find("_1920x1080") != std::string::npos
        || (f.find(".jpg") != std::string::npos && f.rfind("UBER_", 0) == 0 && f.size() < 16);
    if (isCard) files.push_back(e.path());
  }
  std::sort(files.begin(), files.end(),
      [](const std::filesystem::path& a, const std::filesystem::path& b){
        return a.filename().string() < b.filename().string();});
  if (files.empty()) { std::cerr << "[logo] no UBER cards in " << dir.string() << "\n"; return false; }
  int w = 0, h = 0; std::vector<std::vector<unsigned char>> bufs;
  for (const auto& f : files) {
    int fw = 0, fh = 0; std::vector<unsigned char> b;
    if (!decodeCard(f, fw, fh, b)) continue;
    if (bufs.empty()) { w = fw; h = fh; }
    else if (fw != w || fh != h) {
      std::cerr << "[logo] skipping " << f.filename().string() << " (size mismatch)\n";
      continue;
    }
    bufs.push_back(std::move(b));
  }
  const int n = int(bufs.size());
  if (n == 0) return false;
  if (n == 1) return loadLogo(files.front());
  logoAspect_ = float(w) / float(h);
  logoCount_ = n;
  logoTex_ = [device_ newTextureWithDescriptor:
      [MTLTextureDescriptor texture2DArrayDescriptorWithPixelFormat:
          MTLPixelFormatRGB8Unorm width:w height:h arrayLength:n mipmapped:NO]];
  for (int i = 0; i < n; ++i)
    [logoTex_ replaceRegion:MTLRegion3DMake(0,0,i, w,h,1) mipmapLevel:0
         textureSlice:0 withBytes:bufs[size_t(i)].data() bytesPerRow:size_t(w)*3];
  std::cout << "[logo] loaded " << n << " UBER opener cards (" << w << "x" << h << ").\n";
  return true;
}
}
#endif   // __APPLE__
