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
  bool init(const std::filesystem::path& shaderDir);
  void resize(int w,int h){w_=std::max(1,w);h_=std::max(1,h);}
  void draw(const MusicalControls&,const SceneState&);
private:
  struct Uniforms { GLint resolution{-1},time{-1},beat{-1},beatPhase{-1},kick{-1},snare{-1},hat{-1},bass{-1},melody{-1},energy{-1},drop{-1},mix{-1},section{-1},local{-1},quality{-1},scene{-1},prevScene{-1}; } u_;
  GLuint prog_{}; GLuint vao_{}; int w_{1280},h_{720};
  static GLuint compile(GLenum,const std::string&);
  GLint loc(const char*) const;
};
}
