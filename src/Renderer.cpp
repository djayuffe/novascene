#include "Renderer.hpp"
#include <SDL.h>
namespace ss {
namespace {
constexpr const char* kPrefix =
    "#version 410 core\n#define LOC(n) layout(location=n)\n#define BLOCK(n) layout(std140)\n#define TEX(n)\n";
GLuint compile(GLenum type, const std::string& src, const std::string& what) {
  const GLuint s = glCreateShader(type); const char* p = src.c_str();
  glShaderSource(s, 1, &p, nullptr); glCompileShader(s);
  GLint ok = 0; glGetShaderiv(s, GL_COMPILE_STATUS, &ok);
  if (!ok) { char log[4096]{}; glGetShaderInfoLog(s, sizeof log, nullptr, log); glDeleteShader(s); throw std::runtime_error(what + ": " + log); }
  return s;
}
}
GLuint Renderer::program(const std::string& frag, int id) {
  const std::string common = "#define SCENE_ID " + std::to_string(id) + "\n", lib = readText(dir_ / "common.glsl");
  const GLuint vs = compile(GL_VERTEX_SHADER, kPrefix + common + "#define VERTEX_STAGE\n" + lib + readText(dir_ / "fullscreen.vert"), "fullscreen.vert");
  GLuint fs = 0;
  try { fs = compile(GL_FRAGMENT_SHADER, kPrefix + common + lib + readText(dir_ / frag), frag); } catch (...) { glDeleteShader(vs); throw; }
  const GLuint p = glCreateProgram();
  glAttachShader(p, vs); glAttachShader(p, fs); glLinkProgram(p);
  glDetachShader(p, vs); glDetachShader(p, fs); glDeleteShader(vs); glDeleteShader(fs);
  GLint ok = 0; glGetProgramiv(p, GL_LINK_STATUS, &ok);
  if (!ok) { char log[4096]{}; glGetProgramInfoLog(p, sizeof log, nullptr, log); glDeleteProgram(p); throw std::runtime_error(frag + " link: " + log); }
  const GLuint blk = glGetUniformBlockIndex(p, "Frame");
  if (blk != GL_INVALID_INDEX) {
    GLint size = 0; glGetActiveUniformBlockiv(p, blk, GL_UNIFORM_BLOCK_DATA_SIZE, &size);
    if (size != GLint(sizeof(FrameBlock))) { glDeleteProgram(p); throw std::runtime_error(frag + ": Frame block size does not match FrameBlock"); }
    glUniformBlockBinding(p, blk, 0);
  }
  // Units match TEX(n) in the shaders, which are also the Metal texture indices.
  glUseProgram(p);
  for (auto [n, u] : {std::pair{"uText", 1}, {"uLogo", 2}, {"uHist", 3}, {"uA", 2}, {"uB", 3}, {"uPrev", 4}, {"uSrc", 2}, {"uBloom", 3}})
    if (const GLint l = glGetUniformLocation(p, n); l >= 0) glUniform1i(l, u);
  return p;
}
GLuint Renderer::sceneProgram(int i) {
  GLuint& p = scene_[size_t(std::clamp(i, 0, Timeline::kSceneCount - 1))];
  if (!p) p = program("scene.frag", i);
  return p;
}
void Renderer::drop(Target& t) { if (t.fbo) glDeleteFramebuffers(1, &t.fbo); if (t.tex) glDeleteTextures(1, &t.tex); t = {}; }
void Renderer::resize(Target& t, int w, int h, GLenum fmt) {
  if (t.w == w && t.h == h) return;
  drop(t); t.w = w; t.h = h;
  glGenTextures(1, &t.tex); glActiveTexture(GL_TEXTURE0); glBindTexture(GL_TEXTURE_2D, t.tex);
  glTexImage2D(GL_TEXTURE_2D, 0, GLint(fmt), w, h, 0, fmt == GL_R11F_G11F_B10F ? GL_RGB : GL_RGBA, GL_HALF_FLOAT, nullptr);
  for (auto [k, v] : {std::pair{GL_TEXTURE_MIN_FILTER, GL_LINEAR}, {GL_TEXTURE_MAG_FILTER, GL_LINEAR}, {GL_TEXTURE_WRAP_S, GL_CLAMP_TO_EDGE}, {GL_TEXTURE_WRAP_T, GL_CLAMP_TO_EDGE}})
    glTexParameteri(GL_TEXTURE_2D, GLenum(k), v);
  glGenFramebuffers(1, &t.fbo); glBindFramebuffer(GL_FRAMEBUFFER, t.fbo);
  glFramebufferTexture2D(GL_FRAMEBUFFER, GL_COLOR_ATTACHMENT0, GL_TEXTURE_2D, t.tex, 0);
  if (glCheckFramebufferStatus(GL_FRAMEBUFFER) != GL_FRAMEBUFFER_COMPLETE) throw std::runtime_error("framebuffer incomplete");
}
bool Renderer::init(SDL_Window* win, const std::filesystem::path& res, bool vsync) {
  try {
    win_ = win; dir_ = res / "shaders"; live_ = true;
    if (SDL_GL_SetSwapInterval(vsync ? 1 : 0) != 0 && vsync) std::cerr << "Swap interval unavailable: " << SDL_GetError() << '\n';
    std::cout << "OpenGL " << reinterpret_cast<const char*>(glGetString(GL_VERSION)) << " on " << reinterpret_cast<const char*>(glGetString(GL_RENDERER)) << '\n';
    glGenVertexArrays(1, &vao_); glBindVertexArray(vao_);
    glGenBuffers(1, &ubo_); glBindBuffer(GL_UNIFORM_BUFFER, ubo_); glBufferData(GL_UNIFORM_BUFFER, sizeof(FrameBlock), nullptr, GL_STREAM_DRAW);
    glDisable(GL_DEPTH_TEST); glDisable(GL_DITHER);
    auto tex2 = [](GLuint& t, GLint ifmt, int w, int h, GLenum fmt, GLenum type, GLint filter) {
      glGenTextures(1, &t); glBindTexture(GL_TEXTURE_2D, t); glTexImage2D(GL_TEXTURE_2D, 0, ifmt, w, h, 0, fmt, type, nullptr);
      glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MIN_FILTER, filter); glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MAG_FILTER, filter);
      glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_WRAP_S, GL_CLAMP_TO_EDGE); glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_WRAP_T, GL_CLAMP_TO_EDGE); };
    glPixelStorei(GL_UNPACK_ALIGNMENT, 1); glPixelStorei(GL_PACK_ALIGNMENT, 1);
    tex2(text_, GL_R8UI, kTextW, kTextH, GL_RED_INTEGER, GL_UNSIGNED_BYTE, GL_NEAREST);
    tex2(hist_, GL_R16, kHistW, kHistH, GL_RED, GL_UNSIGNED_SHORT, GL_LINEAR);
    comp_ = program("composite.frag", 0); down0_ = program("bloom_down.frag", 1); down_ = program("bloom_down.frag", 0); up_ = program("bloom_up.frag", 0); post_ = program("post.frag", 0);
    for (int i = 0; i < Timeline::kSceneCount; ++i) sceneProgram(i);   // up front, so no chapter cut ever hitches
    return true;
  } catch (const std::exception& e) { std::cerr << "OpenGL renderer: " << e.what() << '\n'; return false; }
}
void Renderer::shutdown() {
  if (!live_) return;
  live_ = false;
  for (GLuint& p : scene_) if (p) { glDeleteProgram(p); p = 0; }
  for (GLuint* p : {&comp_, &down0_, &down_, &up_, &post_}) if (*p) { glDeleteProgram(*p); *p = 0; }
  for (GLuint* t : {&text_, &hist_, &logo_}) if (*t) { glDeleteTextures(1, t); *t = 0; }
  if (ubo_) glDeleteBuffers(1, &ubo_);
  if (vao_) glDeleteVertexArrays(1, &vao_);
  ubo_ = vao_ = 0; drop(a_); drop(b_); drop(mix_[0]); drop(mix_[1]); for (auto& t : bloom_) drop(t);
}
void Renderer::drawableSize(int& w, int& h) const { SDL_GL_GetDrawableSize(win_, &w, &h); w = std::max(1, w); h = std::max(1, h); }
void Renderer::setLogos(const LogoSet& s) {
  if (logo_) { glDeleteTextures(1, &logo_); logo_ = 0; }
  if (s.empty()) return;
  glGenTextures(1, &logo_); glActiveTexture(GL_TEXTURE0); glBindTexture(GL_TEXTURE_2D_ARRAY, logo_);
  glTexImage3D(GL_TEXTURE_2D_ARRAY, 0, GL_RGBA8, s.w, s.h, GLsizei(s.rgba.size()), 0, GL_RGBA, GL_UNSIGNED_BYTE, nullptr);
  for (size_t i = 0; i < s.rgba.size(); ++i) glTexSubImage3D(GL_TEXTURE_2D_ARRAY, 0, 0, 0, GLint(i), s.w, s.h, 1, GL_RGBA, GL_UNSIGNED_BYTE, s.rgba[i].data());
  glTexParameteri(GL_TEXTURE_2D_ARRAY, GL_TEXTURE_MIN_FILTER, GL_LINEAR); glTexParameteri(GL_TEXTURE_2D_ARRAY, GL_TEXTURE_MAG_FILTER, GL_LINEAR);
  glTexParameteri(GL_TEXTURE_2D_ARRAY, GL_TEXTURE_WRAP_S, GL_CLAMP_TO_EDGE); glTexParameteri(GL_TEXTURE_2D_ARRAY, GL_TEXTURE_WRAP_T, GL_CLAMP_TO_EDGE);
}
void Renderer::pass(GLuint prog, const Target* dst, int w, int h, std::initializer_list<GLuint> tex) {
  glBindFramebuffer(GL_FRAMEBUFFER, dst ? dst->fbo : 0); glViewport(0, 0, w, h); glUseProgram(prog);
  GLenum u = GL_TEXTURE2; for (GLuint t : tex) { glActiveTexture(u++); glBindTexture(GL_TEXTURE_2D, t); }
  glDrawArrays(GL_TRIANGLES, 0, 3);
}
void Renderer::draw(const FrameInput& in, std::vector<uint8_t>* capture) {
  FrameBlock b = in.block;
  const int sw = int(b.res.x), sh = int(b.res.y), ow = int(b.res.z), oh = int(b.res.w);
  if (mix_[0].w != ow || mix_[0].h != oh) histValid_ = false;
  resize(a_, sw, sh, GL_RGBA16F); resize(mix_[0], ow, oh, GL_RGBA16F); resize(mix_[1], ow, oh, GL_RGBA16F);
  for (int i = 0; i < kLevels; ++i) resize(bloom_[i], std::max(1, ow >> (i + 1)), std::max(1, oh >> (i + 1)), GL_R11F_G11F_B10F);
  if (!histValid_) { for (auto& m : mix_) { glBindFramebuffer(GL_FRAMEBUFFER, m.fbo); glClearColor(0, 0, 0, 1); glClear(GL_COLOR_BUFFER_BIT); } histValid_ = true; }
  auto upload = [&] { glBindBuffer(GL_UNIFORM_BUFFER, ubo_); glBufferData(GL_UNIFORM_BUFFER, sizeof b, nullptr, GL_STREAM_DRAW); glBufferSubData(GL_UNIFORM_BUFFER, 0, sizeof b, &b); glBindBufferBase(GL_UNIFORM_BUFFER, 0, ubo_); };
  glActiveTexture(GL_TEXTURE1); glBindTexture(GL_TEXTURE_2D, text_);
  if (in.textDirty) glTexSubImage2D(GL_TEXTURE_2D, 0, 0, 0, kTextW, kTextH, GL_RED_INTEGER, GL_UNSIGNED_BYTE, in.text);
  glActiveTexture(GL_TEXTURE3); glBindTexture(GL_TEXTURE_2D, hist_);
  glTexSubImage2D(GL_TEXTURE_2D, 0, 0, 0, kHistW, kHistH, GL_RED, GL_UNSIGNED_SHORT, in.history);
  auto scene = [&](int id, Target& t) {
    glActiveTexture(GL_TEXTURE3); glBindTexture(GL_TEXTURE_2D, hist_);
    glActiveTexture(GL_TEXTURE2); glBindTexture(GL_TEXTURE_2D, 0); glBindTexture(GL_TEXTURE_2D_ARRAY, logo_);
    pass(sceneProgram(id), &t, sw, sh, {}); };
  const bool mixing = b.show.x < .999f && b.ids.x != b.ids.y;
  if (mixing) {                                   // the outgoing chapter holds its final state
    resize(b_, sw, sh, GL_RGBA16F); const float local = b.show.z; b.show.z = 1.f; upload(); scene(int(b.ids.y), b_); b.show.z = local;
  } else b.show.x = 1.f;
  upload(); scene(int(b.ids.x), a_);
  if (!mixing && int(b.ids.x) != last_) { glBindFramebuffer(GL_FRAMEBUFFER, mix_[cur_].fbo); glClearColor(0, 0, 0, 1); glClear(GL_COLOR_BUFFER_BIT); }   // hard cut: no trails from elsewhere
  last_ = int(b.ids.x);
  const int prev = cur_; cur_ ^= 1;
  pass(comp_, &mix_[cur_], ow, oh, {a_.tex, mixing ? b_.tex : a_.tex, mix_[prev].tex});
  for (int i = 0; i < kLevels; ++i) pass(i ? down_ : down0_, &bloom_[i], bloom_[i].w, bloom_[i].h, {i ? bloom_[i - 1].tex : mix_[cur_].tex});
  glEnable(GL_BLEND); glBlendFunc(GL_ONE, GL_ONE);
  for (int i = kLevels - 1; i > 0; --i) pass(up_, &bloom_[i - 1], bloom_[i - 1].w, bloom_[i - 1].h, {bloom_[i].tex});
  glDisable(GL_BLEND);
  pass(post_, nullptr, ow, oh, {mix_[cur_].tex, bloom_[0].tex});
  if (const GLenum e = glGetError(); e != GL_NO_ERROR) { static bool once = false; if (!once) std::cerr << "GL error 0x" << std::hex << e << std::dec << '\n'; once = true; }
  if (capture) {
    capture->resize(size_t(ow) * size_t(oh) * 4); std::vector<uint8_t> tmp(capture->size());
    glReadPixels(0, 0, ow, oh, GL_RGBA, GL_UNSIGNED_BYTE, tmp.data());
    const size_t row = size_t(ow) * 4; for (int y = 0; y < oh; ++y) std::copy_n(tmp.data() + size_t(oh - 1 - y) * row, row, capture->data() + size_t(y) * row);
  }
  SDL_GL_SwapWindow(win_);
}
}
