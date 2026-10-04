#pragma once
#include "Timeline.hpp"
#include "IRenderer.hpp"
#if defined(__APPLE__)
#include <OpenGL/gl3.h>
#else
#define GL_GLEXT_PROTOTYPES 1
#include <SDL_opengl.h>
#endif
namespace ss {
// The OpenGL backend. Implements IRenderer (src/IRenderer.hpp) so App can run
// it side-by-side with the Metal backend through one pointer. Its public
// surface is unchanged from 3.3.0 - only the `: public IRenderer` base was added.
class Renderer : public IRenderer {
public:
  ~Renderer() override;
  // Delete GL resources while the context is still current. Must be called
  // BEFORE SDL_GL_DeleteContext (see App::shutdown). Idempotent.
  void shutdown() override;
  // The IRenderer::init takes the SDL window (the GL backend ignores it - the
  // context was already created by App via SDL_GL_*); it keeps the 3.3.0
  // single-arg init for the shaderDir.
  bool init(SDL_Window* win, const std::filesystem::path& shaderDir) override;
  bool init(const std::filesystem::path& shaderDir);
  void resize(int w, int h) override;
  void draw(const MusicalControls& c, const SceneState& s) override;
  // Render the scene directly to the default framebuffer (bypasses the FBO +
  // post pass). Used to isolate whether a black screen is in the FBO/post
  // pipeline or in the scene/context itself.
  void setDirect(bool d) override { direct_ = d; }
  // Fill the screen with a solid color (no shaders). Proves the window / GL
  // context / present path works. If this is black, the fault is NOT in the
  // shaders.
  void setSolid(bool d) override { solid_ = d; }
  // Isolated text mode: render ONLY the font / scroller / title card /
  // greeting columns (big + bright on black), no scene / no post pass. Used to
  // verify the text pipeline in isolation on the GPU.
  void setText(bool d) override { text_ = d; }
  bool textMode() const override { return text_; }
  // Load a pre-rendered UBER logo card (JPG/PNG) to show as the UBER opener.
  // Returns false (and leaves the shader-drawn logo in use) if the file is
  // missing or undecodable. Best-effort: never throws.
  bool loadLogo(const std::filesystem::path& p) override;
  // Load a SEQUENCE of UBER logo cards from a directory (all UBER_*.jpg/png,
  // sorted) into a 2D texture array so the opener cycles through them. Falls
  // back to loadLogo(single) behavior if only one card is found. Best-effort.
  bool loadLogoSequence(const std::filesystem::path& dir) override;
  bool hasLogo() const override { return logoTex_ != 0; }
private:
  struct Uniforms {
    GLint resolution{-1}, time{-1}, beat{-1}, beatPhase{-1}, kick{-1}, snare{-1}, hat{-1},
          bass{-1}, melody{-1}, energy{-1}, drop{-1}, mix{-1}, section{-1}, local{-1},
          quality{-1}, scene{-1}, prevScene{-1}, transition{-1}, stereo{-1},
            low{-1}, mid{-1}, high{-1}, seed{-1}, spectrum{-1}, pan{-1};
   } u_;
  struct PostUniforms { GLint resolution{-1}, sceneTex{-1}, bloomTex{-1}, time{-1}, kick{-1}, snare{-1}, energy{-1}, beat{-1}, quality{-1}, bass{-1}; } p_;
  struct DownUniforms { GLint sceneTex{-1}, threshold{-1}; } d_;
  struct BlurUniforms { GLint bloomTex{-1}, texel{-1}, dir{-1}, intensity{-1}; } bl_;
  struct TextUniforms { GLint resolution{-1}, time{-1}; } t_;
  GLuint sceneProg_{}; GLuint postProg_{}; GLuint textProg_{};
  GLuint downProg_{}; GLuint blurProg_{};
  GLuint vao_{}; GLuint vbo_{};
  GLuint sceneFbo_{}; GLuint sceneTex_{}; GLuint sceneRbo_{};
  // True multi-pass bloom: two ping-pong half-res FLOAT FBOs. bloomFboA_ holds
  // the thresholded downsample; the blur passes swap A<->B to widen the glow.
  GLuint bloomFboA_{}; GLuint bloomFboB_{};
  GLuint bloomTexA_{}; GLuint bloomTexB_{};
  int bw_{1}, bh_{1};   // bloom (half-res) dimensions
  // Pre-rendered UBER logo cards as a 2D texture array (uLogo). One layer per
  // card; logoCount_ = how many cards are loaded; logoAspect_ = w/h of the
  // cards (all 1920x1080 = 16:9).
  GLuint logoTex_{}; float logoAspect_{16.0f/9.0f}; int logoCount_{0};
  GLint u_logo{-1}, u_logoValid{-1}, u_logoAspect{-1}, u_logoCount{-1};
  // Shared decode helper for a single card into an RGB buffer (used by both
  // loadLogo and loadLogoSequence). Returns false on failure.
  static bool decodeCard(const std::filesystem::path& p, int& w, int& h,
                         std::vector<unsigned char>& out);
  int w_{1280}, h_{720};
  float seed_{0.5f};   // per-run variation seed (set once at init)
  bool diagDone_{false};
  bool direct_{false};
  bool solid_{false};
  bool text_{false};
  static const char* glErrorName(GLenum e);
  static GLuint compile(GLenum, const std::string&);
  static GLuint link(GLuint, GLuint, const char*);
  GLint loc(GLuint prog, const char* n) const;
  void makeFbo();
  void destroyFbo();
  void makeBloomFbos();
  void destroyBloomFbos();
};
}
