#pragma once
#include "IRenderer.hpp"
#include "SceneGraph.hpp"
#if defined(__APPLE__)
#include <OpenGL/gl3.h>
#else
#define GL_GLEXT_PROTOTYPES 1
#include <SDL_opengl.h>
#endif
namespace ss {
// OpenGL 4.1 core backend.
//   simulation -> chapter image + bodies (RGBA16F)  ->  composite + trails  ->  6-level bloom  ->  post + HUD
class Renderer final : public IRenderer {
public:
  ~Renderer() override { shutdown(); }
  bool init(SDL_Window*, const std::filesystem::path&, bool vsync) override;
  void shutdown() override;
  void drawableSize(int& w, int& h) const override;
  void setLogos(const LogoSet&) override;
  void draw(const FrameInput&, std::vector<uint8_t>*) override;
  const char* name() const override { return "OpenGL"; }
private:
  struct Target { GLuint fbo{}, tex{}; int w{}, h{}; };
  static constexpr int kLevels = 6;
  struct State { Target t[2]; int cur{}; };
  GLuint program(const std::string& frag, int sceneId, const char* vert = "fullscreen.vert");
  void simulate(int scene, int steps, float aspect);
  void drawScene(int scene, const Target& t);
  GLuint sceneProgram(int i);
  static void resize(Target& t, int w, int h, GLenum fmt);
  static void drop(Target& t);
  void pass(GLuint prog, const Target* dst, int w, int h, std::initializer_list<GLuint> tex);
  std::filesystem::path dir_; SDL_Window* win_{}; bool live_{}, histValid_{};
  std::array<GLuint, size_t(Timeline::kSceneCount)> scene_{};
  std::array<GLuint, size_t(Timeline::kSceneCount)> points_{};
  std::array<GLuint, kSimSlots> sim_{};
  State buf_[kBufCount]; SimClock clock_; int owner_[kBufCount]{}; bool simLive_[kBufCount]{};
  GLuint comp_{}, down0_{}, down_{}, up_{}, post_{}, vao_{}, ubo_{}, text_{}, hist_{}, logo_{};
  Target a_, b_, mix_[2], bloom_[kLevels]; int cur_{}, last_{-1};
};
}
