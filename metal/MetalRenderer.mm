// Same pass graph as src/Renderer.cpp. The shaders in metal/generated are produced
// from shaders/*.frag by tools/gen_msl.sh, so both backends run the same source.
#import <Metal/Metal.h>
#import <QuartzCore/CAMetalLayer.h>
#include "MetalRenderer.hpp"
#include "SceneGraph.hpp"
#include <SDL.h>
#include <SDL_metal.h>
#if !__has_feature(objc_arc)
#error "MetalRenderer.mm needs -fobjc-arc"
#endif
namespace ss {
namespace { constexpr int kLevels = 6, kInFlight = 3; using Tex = id<MTLTexture>; using PSO = id<MTLRenderPipelineState>; }
struct MetalRenderer::Impl {
  SDL_MetalView view{}; SDL_Window* win{}; CAMetalLayer* layer = nil;
  id<MTLDevice> dev = nil; id<MTLCommandQueue> queue = nil; dispatch_semaphore_t gate = nil;
  id<MTLSamplerState> smp = nil; NSMutableDictionary<NSString*, id<MTLLibrary>>* libs = nil;
  std::array<PSO, size_t(Timeline::kSceneCount)> scene{};
  std::array<PSO, size_t(Timeline::kSceneCount)> points{}; std::array<PSO, 32> sim{};
  struct State { Tex t[2] = {nil, nil}; int cur = 0; bool live = false; } buf[kBufCount]; SimClock clock; int flowOwner = -1;
  PSO comp = nil, down0 = nil, down = nil, up = nil, post = nil;
  Tex a = nil, b = nil, mix[2] = {nil, nil}, bloom[kLevels] = {}, logo = nil, shot = nil;
  Tex text[kInFlight] = {}, hist[kInFlight] = {}; bool textStale[kInFlight] = {true, true, true};
  int cur = 0, last = -1; unsigned frame = 0; bool fresh = true;

  Tex target(MTLPixelFormat f, int w, int h) {
    MTLTextureDescriptor* t = [MTLTextureDescriptor texture2DDescriptorWithPixelFormat:f width:NSUInteger(w) height:NSUInteger(h) mipmapped:NO];
    t.usage = MTLTextureUsageRenderTarget | MTLTextureUsageShaderRead; t.storageMode = MTLStorageModePrivate; return [dev newTextureWithDescriptor:t];
  }
  bool fit(__strong Tex& t, MTLPixelFormat f, int w, int h) { if (t && int(t.width) == w && int(t.height) == h) return false; t = target(f, w, h); return true; }
  id<MTLFunction> fn(id<MTLLibrary> lib, const char* name, int chapter) {
    MTLFunctionConstantValues* k = [MTLFunctionConstantValues new]; [k setConstantValue:&chapter type:MTLDataTypeInt atIndex:0];
    NSError* e = nil; id<MTLFunction> f = [lib newFunctionWithName:@(name) constantValues:k error:&e];
    if (!f) std::cerr << "Metal function " << name << ": " << (e ? e.localizedDescription.UTF8String : "missing") << '\n';
    return f;
  }
  PSO pipeline(const char* frag, int sceneId, MTLPixelFormat fmt, bool add = false, const char* vert = "fullscreen_vs") {
    MTLRenderPipelineDescriptor* p = [MTLRenderPipelineDescriptor new];
    p.vertexFunction = fn(library(vert), vert, sceneId); p.fragmentFunction = fn(library(frag), frag, sceneId);
    if (!p.vertexFunction || !p.fragmentFunction) return nil;
    MTLRenderPipelineColorAttachmentDescriptor* c = p.colorAttachments[0]; c.pixelFormat = fmt;
    if (add) { c.blendingEnabled = YES; c.sourceRGBBlendFactor = c.destinationRGBBlendFactor = MTLBlendFactorOne; c.sourceAlphaBlendFactor = c.destinationAlphaBlendFactor = MTLBlendFactorOne; }
    NSError* e = nil; PSO r = [dev newRenderPipelineStateWithDescriptor:p error:&e];
    if (!r) std::cerr << "Metal pipeline " << frag << '/' << sceneId << ": " << (e ? e.localizedDescription.UTF8String : "?") << '\n';
    return r;
  }
  std::filesystem::path res;
  // One precompiled library when the build had the Metal toolchain, else the bundled MSL source.
  id<MTLLibrary> library(const char* name) {
    if (id<MTLLibrary> all = libs[@"all"]) return all;
    NSString* key = @(name); if (id<MTLLibrary> l = libs[key]) return l;
    NSError* e = nil; NSString* src = [NSString stringWithContentsOfFile:@((res / "metal" / (std::string(name) + ".metal")).c_str()) encoding:NSUTF8StringEncoding error:&e];
    id<MTLLibrary> l = src ? [dev newLibraryWithSource:src options:nil error:&e] : nil;
    if (!l) { std::cerr << "Metal library " << name << ": " << (e ? e.localizedDescription.UTF8String : "?") << '\n'; return nil; }
    libs[key] = l; return l;
  }
  void pass(id<MTLCommandBuffer> cb, PSO p, Tex dst, const FrameBlock& blk, std::initializer_list<Tex> tex, bool load = false, PSO quads = nil, int quadCount = 0) {
    MTLRenderPassDescriptor* r = [MTLRenderPassDescriptor renderPassDescriptor];
    r.colorAttachments[0].texture = dst; r.colorAttachments[0].loadAction = load ? MTLLoadActionLoad : MTLLoadActionDontCare; r.colorAttachments[0].storeAction = MTLStoreActionStore;
    id<MTLRenderCommandEncoder> e = [cb renderCommandEncoderWithDescriptor:r];
    [e setRenderPipelineState:p]; [e setFragmentBytes:&blk length:sizeof blk atIndex:0];   // < 4 KB: copied, no buffer to race on
    [e setFragmentTexture:text[frame % kInFlight] atIndex:1]; NSUInteger i = 2;
    for (Tex t : tex) { [e setFragmentTexture:t atIndex:i]; [e setFragmentSamplerState:smp atIndex:i]; ++i; }
    [e drawPrimitives:MTLPrimitiveTypeTriangle vertexStart:0 vertexCount:3];
    if (quads) {
      [e setRenderPipelineState:quads]; [e setVertexBytes:&blk length:sizeof blk atIndex:0];
      [e setVertexTexture:now(kPPos) atIndex:4]; [e setVertexTexture:now(kPVel) atIndex:5];
      [e drawPrimitives:MTLPrimitiveTypeTriangle vertexStart:0 vertexCount:NSUInteger(quadCount) * 6];
    }
    [e endEncoding];
  }
  Tex now(int i) const { return buf[i].t[buf[i].cur]; }
  void clear(id<MTLCommandBuffer> cb, Tex t) {
    MTLRenderPassDescriptor* r = [MTLRenderPassDescriptor renderPassDescriptor]; r.colorAttachments[0].texture = t; r.colorAttachments[0].loadAction = MTLLoadActionClear;
    r.colorAttachments[0].clearColor = MTLClearColorMake(0, 0, 0, 0); r.colorAttachments[0].storeAction = MTLStoreActionStore; [[cb renderCommandEncoderWithDescriptor:r] endEncoding];
  }
  void simulate(id<MTLCommandBuffer> cb, int id, int steps, const FrameBlock& blk) {
    if (simOf(id) == Sim::None) return;
    const bool flow = simOf(id) == Sim::Flow;
    for (int i = 0; i < kBufCount; ++i) if (usesBuf(id, i)) {
      int w = 0, h = 0; bufSize(i, blk.res.z / blk.res.w, w, h); bool wipe = !buf[i].live || (flow && flowOwner != id);
      for (int k = 0; k < 2; ++k) wipe |= fit(buf[i].t[k], isFloat32(i) ? MTLPixelFormatRGBA32Float : MTLPixelFormatRGBA16Float, w, h);
      if (wipe) for (int k = 0; k < 2; ++k) clear(cb, buf[i].t[k]);
      buf[i].live = true;
    }
    if (flow) flowOwner = id;
    while (steps-- > 0) stepSim(id, [&](int variant, int dst, std::initializer_list<int> src) {
      Tex in[2] = {nil, nil}; int n = 0; for (int i : src) in[n++] = now(i);
      pass(cb, sim[size_t(variant)], buf[dst].t[buf[dst].cur ^ 1], blk, {in[0], in[1] ? in[1] : in[0]}); buf[dst].cur ^= 1; });
  }
  void drawScene(id<MTLCommandBuffer> cb, int id, Tex dst, Tex history, const FrameBlock& blk) {
    Tex state = now(viewOf(id)); pass(cb, scene[size_t(id)], dst, blk, {logo, history, state ? state : history}, false, quadsOf(id) ? points[size_t(id)] : nil, quadsOf(id));
  }
};
MetalRenderer::MetalRenderer() : d_(std::make_unique<Impl>()) {}
MetalRenderer::~MetalRenderer() { shutdown(); }
bool MetalRenderer::init(SDL_Window* win, const std::filesystem::path& res, bool vsync) {
  @autoreleasepool {
    Impl& d = *d_; d.win = win; d.res = res; d.dev = MTLCreateSystemDefaultDevice(); if (!d.dev) return false;
    d.view = SDL_Metal_CreateView(win); if (!d.view) { std::cerr << "SDL_Metal_CreateView: " << SDL_GetError() << '\n'; return false; }
    d.layer = (__bridge CAMetalLayer*)SDL_Metal_GetLayer(d.view); d.layer.device = d.dev; d.layer.pixelFormat = MTLPixelFormatBGRA8Unorm;
    d.layer.framebufferOnly = YES; d.layer.maximumDrawableCount = kInFlight; d.layer.displaySyncEnabled = vsync ? YES : NO;
    d.queue = [d.dev newCommandQueue]; d.gate = dispatch_semaphore_create(kInFlight); d.libs = [NSMutableDictionary dictionary];
    MTLSamplerDescriptor* s = [MTLSamplerDescriptor new]; s.minFilter = s.magFilter = MTLSamplerMinMagFilterLinear; s.sAddressMode = s.tAddressMode = MTLSamplerAddressModeClampToEdge; d.smp = [d.dev newSamplerStateWithDescriptor:s];
    if (const auto lib = res / "NovaScene.metallib"; std::filesystem::exists(lib)) {
      NSError* e = nil; id<MTLLibrary> l = [d.dev newLibraryWithURL:[NSURL fileURLWithPath:@(lib.c_str())] error:&e];
      if (l) d.libs[@"all"] = l; else std::cerr << "NovaScene.metallib: " << e.localizedDescription.UTF8String << ", compiling from source\n";
    }
    const MTLPixelFormat hdr = MTLPixelFormatRGBA16Float, blm = MTLPixelFormatRG11B10Float;
    d.comp = d.pipeline("composite_fs", 0, hdr); d.down0 = d.pipeline("bloom_down_fs", 1, blm); d.down = d.pipeline("bloom_down_fs", 0, blm);
    d.up = d.pipeline("bloom_up_fs", 0, blm, true); d.post = d.pipeline("post_fs", 0, MTLPixelFormatBGRA8Unorm);
    if (!d.comp || !d.down0 || !d.down || !d.up || !d.post || !d.library("scene_fs") || !d.library("points_vs") || !d.library("points_fs")) return false;
    for (int v : kSimVariants) if (!(d.sim[size_t(v)] = d.pipeline("sim_fs", v, v == 6 || v == 7 ? MTLPixelFormatRGBA32Float : hdr))) return false;
    // One specialised pipeline per chapter, built on all cores.
    Impl* pd = d_.get(); __block std::atomic<int>* bad = new std::atomic<int>(0);
    dispatch_apply(size_t(Timeline::kSceneCount), dispatch_get_global_queue(QOS_CLASS_USER_INITIATED, 0), ^(size_t i) { @autoreleasepool { PSO p = pd->pipeline("scene_fs", int(i), hdr); pd->scene[i] = p; if (!p) bad->fetch_add(1);
      if (quadsOf(int(i))) { PSO q = pd->pipeline("points_fs", int(i), hdr, true, "points_vs"); pd->points[i] = q; if (!q) bad->fetch_add(1); } } });
    const int failed = bad->load(); delete bad; if (failed) return false;
    for (int i = 0; i < kInFlight; ++i) {
      MTLTextureDescriptor* t = [MTLTextureDescriptor texture2DDescriptorWithPixelFormat:MTLPixelFormatR8Uint width:kTextW height:kTextH mipmapped:NO]; d.text[i] = [d.dev newTextureWithDescriptor:t];
      t = [MTLTextureDescriptor texture2DDescriptorWithPixelFormat:MTLPixelFormatR16Unorm width:kHistW height:kHistH mipmapped:NO]; d.hist[i] = [d.dev newTextureWithDescriptor:t];
    }
    std::cout << "Metal on " << d.dev.name.UTF8String << (d.libs[@"all"] ? "" : " (shaders compiled at launch)") << '\n';
    return true;
  }
}
void MetalRenderer::shutdown() {
  if (!d_ || !d_->dev) return;
  @autoreleasepool {
    for (int i = 0; i < kInFlight && d_->gate; ++i) dispatch_semaphore_wait(d_->gate, DISPATCH_TIME_FOREVER);   // let the GPU finish
    for (int i = 0; i < kInFlight && d_->gate; ++i) dispatch_semaphore_signal(d_->gate);
    SDL_MetalView v = d_->view; d_ = std::make_unique<Impl>(); if (v) SDL_Metal_DestroyView(v);
  }
}
void MetalRenderer::drawableSize(int& w, int& h) const { SDL_Metal_GetDrawableSize(d_->win, &w, &h); w = std::max(1, w); h = std::max(1, h); }
void MetalRenderer::setLogos(const LogoSet& s) {
  @autoreleasepool {
    Impl& d = *d_; MTLTextureDescriptor* t = [MTLTextureDescriptor new]; t.textureType = MTLTextureType2DArray; t.pixelFormat = MTLPixelFormatRGBA8Unorm;
    t.width = NSUInteger(std::max(1, s.w)); t.height = NSUInteger(std::max(1, s.h)); t.arrayLength = std::max<size_t>(1, s.rgba.size()); d.logo = [d.dev newTextureWithDescriptor:t];
    for (size_t i = 0; i < s.rgba.size(); ++i) [d.logo replaceRegion:MTLRegionMake2D(0, 0, t.width, t.height) mipmapLevel:0 slice:i withBytes:s.rgba[i].data() bytesPerRow:t.width * 4 bytesPerImage:0];
  }
}
void MetalRenderer::draw(const FrameInput& in, std::vector<uint8_t>* capture) {
  @autoreleasepool {
    Impl& d = *d_; FrameBlock b = in.block; const int sw = int(b.res.x), sh = int(b.res.y), ow = int(b.res.z), oh = int(b.res.w);
    if (!d.logo) setLogos({});
    if (in.textDirty) for (bool& s : d.textStale) s = true;
    d.layer.drawableSize = CGSizeMake(ow, oh);
    id<CAMetalDrawable> out = capture || in.simOnly ? nil : [d.layer nextDrawable]; if (!out && !capture && !in.simOnly) return;   // window hidden
    dispatch_semaphore_wait(d.gate, DISPATCH_TIME_FOREVER);
    const unsigned slot = ++d.frame % kInFlight;
    if (d.textStale[slot]) { [d.text[slot] replaceRegion:MTLRegionMake2D(0, 0, kTextW, kTextH) mipmapLevel:0 withBytes:in.text bytesPerRow:kTextW]; d.textStale[slot] = false; }
    [d.hist[slot] replaceRegion:MTLRegionMake2D(0, 0, kHistW, kHistH) mipmapLevel:0 withBytes:in.history bytesPerRow:kHistW * 2];
    const MTLPixelFormat hdr = MTLPixelFormatRGBA16Float;
    d.fit(d.a, hdr, sw, sh); if (d.fit(d.mix[0], hdr, ow, oh)) { d.mix[1] = d.target(hdr, ow, oh); d.fresh = true; }
    for (int i = 0; i < kLevels; ++i) d.fit(d.bloom[i], MTLPixelFormatRG11B10Float, std::max(1, ow >> (i + 1)), std::max(1, oh >> (i + 1)));
    id<MTLCommandBuffer> cb = [d.queue commandBuffer];
    const bool cut = int(b.ids.x) != d.last && !(b.show.x < .999f && b.ids.x != b.ids.y); d.last = int(b.ids.x);
    const bool mixing = b.show.x < .999f && b.ids.x != b.ids.y;
    const int cur = std::clamp(int(b.ids.x), 0, Timeline::kSceneCount - 1), old = std::clamp(int(b.ids.y), 0, Timeline::kSceneCount - 1), steps = d.clock.steps(in.dt);
    if (mixing) d.simulate(cb, old, steps, b);
    d.simulate(cb, cur, steps, b);
    for (int i = 0; i < kBufCount; ++i) d.buf[i].live = d.buf[i].live && (usesBuf(cur, i) || (mixing && usesBuf(old, i)));
    dispatch_semaphore_t gate = d.gate; [cb addCompletedHandler:^(id<MTLCommandBuffer>) { dispatch_semaphore_signal(gate); }];
    if (in.simOnly) { [cb commit]; return; }
    if (d.fresh || cut) { for (Tex t : {d.mix[0], d.mix[1]}) { MTLRenderPassDescriptor* r = [MTLRenderPassDescriptor renderPassDescriptor]; r.colorAttachments[0].texture = t; r.colorAttachments[0].loadAction = MTLLoadActionClear; r.colorAttachments[0].storeAction = MTLStoreActionStore; [[cb renderCommandEncoderWithDescriptor:r] endEncoding]; } d.fresh = false; }
    if (mixing) { d.fit(d.b, hdr, sw, sh); const float local = b.show.z; b.show.z = 1.f; d.drawScene(cb, old, d.b, d.hist[slot], b); b.show.z = local; } else b.show.x = 1.f;
    d.drawScene(cb, cur, d.a, d.hist[slot], b);
    const int prev = d.cur; d.cur ^= 1;
    d.pass(cb, d.comp, d.mix[d.cur], b, {d.a, mixing ? d.b : d.a, d.mix[prev]});
    for (int i = 0; i < kLevels; ++i) d.pass(cb, i ? d.down : d.down0, d.bloom[i], b, {i ? d.bloom[i - 1] : d.mix[d.cur]});
    for (int i = kLevels - 1; i > 0; --i) d.pass(cb, d.up, d.bloom[i - 1], b, {d.bloom[i]}, true);
    if (capture && (!d.shot || int(d.shot.width) != ow || int(d.shot.height) != oh)) d.shot = d.target(MTLPixelFormatBGRA8Unorm, ow, oh);
    d.pass(cb, d.post, capture ? d.shot : out.texture, b, {d.mix[d.cur], d.bloom[0]});
    id<MTLBuffer> back = nil; const NSUInteger row = (NSUInteger(ow) * 4 + 255) & ~NSUInteger(255);
    if (capture) { back = [d.dev newBufferWithLength:row * NSUInteger(oh) options:MTLResourceStorageModeShared]; id<MTLBlitCommandEncoder> e = [cb blitCommandEncoder];
      [e copyFromTexture:d.shot sourceSlice:0 sourceLevel:0 sourceOrigin:MTLOriginMake(0, 0, 0) sourceSize:MTLSizeMake(NSUInteger(ow), NSUInteger(oh), 1) toBuffer:back destinationOffset:0 destinationBytesPerRow:row destinationBytesPerImage:row * NSUInteger(oh)]; [e endEncoding]; }
    else [cb presentDrawable:out];
    [cb commit];
    if (capture) { [cb waitUntilCompleted]; if (cb.error) std::cerr << "Metal: " << cb.error.localizedDescription.UTF8String << '\n';
      capture->resize(size_t(ow) * size_t(oh) * 4); const uint8_t* s = static_cast<const uint8_t*>(back.contents);
      for (int y = 0; y < oh; ++y) for (int x = 0; x < ow; ++x) { const uint8_t* p = s + size_t(y) * row + size_t(x) * 4; uint8_t* q = capture->data() + (size_t(y) * size_t(ow) + size_t(x)) * 4; q[0] = p[2]; q[1] = p[1]; q[2] = p[0]; q[3] = 255; } }
  }
}
}
