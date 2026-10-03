#pragma once
#include "Timeline.hpp"
#if defined(__APPLE__)
#include <OpenGL/gl3.h>
#else
#define GL_GLEXT_PROTOTYPES 1
#include <SDL_opengl.h>
#endif
namespace ss {
class Renderer {
public:
  ~Renderer();
  // Delete GL resources while the context is still current. Must be called
  // BEFORE SDL_GL_DeleteContext (see App::shutdown). Idempotent.
  void shutdown();
  bool init(const std::filesystem::path& shaderDir);
  void resize(int w, int h);
  void draw(const MusicalControls& c, const SceneState& s);
  // Render the scene directly to the default framebuffer (bypasses the FBO +
  // post pass). Used to isolate whether a black screen is in the FBO/post
  // pipeline or in the scene/context itself.
  void setDirect(bool d) { direct_ = d; }
  // Fill the screen with a solid color (no shaders). Proves the window / GL
  // context / present path works. If this is black, the fault is NOT in the
  // shaders.
  void setSolid(bool d) { solid_ = d; }
private:
  struct Uniforms {
    GLint resolution{-1}, time{-1}, beat{-1}, beatPhase{-1}, kick{-1}, snare{-1}, hat{-1},
          bass{-1}, melody{-1}, energy{-1}, drop{-1}, mix{-1}, section{-1}, local{-1},
          quality{-1}, scene{-1}, prevScene{-1}, transition{-1}, stereo{-1},
          low{-1}, mid{-1}, high{-1};
  } u_;
  struct PostUniforms { GLint resolution{-1}, sceneTex{-1}, time{-1}, kick{-1}, snare{-1}, energy{-1}, beat{-1}, quality{-1}; } p_;
  GLuint sceneProg_{}; GLuint postProg_{}; GLuint vao_{}; GLuint vbo_{};
  GLuint sceneFbo_{}; GLuint sceneTex_{}; GLuint sceneRbo_{};
  int w_{1280}, h_{720};
  bool diagDone_{false};
  bool direct_{false};
  bool solid_{false};
  static const char* glErrorName(GLenum e);
  static GLuint compile(GLenum, const std::string&);
  static GLuint link(GLuint, GLuint, const char*);
  GLint loc(GLuint prog, const char* n) const;
  void makeFbo();
  void destroyFbo();
};
}
