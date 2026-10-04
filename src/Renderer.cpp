#include "Renderer.hpp"
#include <iostream>
#include <vector>
#include <algorithm>
#include <cstdlib>
#include <filesystem>
#include <random>
#include <chrono>
// stb_image (public domain, single header) - the one and only place the
// implementation is compiled in. Used to decode the pre-rendered UBER logo
// card JPGs/PNGs into RGB textures.
#define STB_IMAGE_IMPLEMENTATION
#include "stb_image.h"
namespace ss {
const char* Renderer::glErrorName(GLenum e){
  switch(e){
   case GL_NO_ERROR: return "none";
   case GL_INVALID_ENUM: return "INVALID_ENUM";
   case GL_INVALID_VALUE: return "INVALID_VALUE";
   case GL_INVALID_OPERATION: return "INVALID_OPERATION";
   case GL_OUT_OF_MEMORY: return "OUT_OF_MEMORY";
   case GL_INVALID_FRAMEBUFFER_OPERATION: return "INVALID_FRAMEBUFFER_OPERATION";
   default: return "?";
  }
}
Renderer::~Renderer(){ shutdown(); }
// IRenderer::init - the GL backend ignores the SDL window (App already created
// the GL context via SDL_GL_*); it just delegates to the 3.3.0 single-arg init.
bool Renderer::init(SDL_Window* win, const std::filesystem::path& shaderDir){
  (void)win;
  return init(shaderDir);
}
void Renderer::shutdown(){
  if(sceneProg_){glDeleteProgram(sceneProg_);sceneProg_=0;}
  if(postProg_){glDeleteProgram(postProg_);postProg_=0;}
  if(textProg_){glDeleteProgram(textProg_);textProg_=0;}
  if(downProg_){glDeleteProgram(downProg_);downProg_=0;}
  if(blurProg_){glDeleteProgram(blurProg_);blurProg_=0;}
  if(logoTex_){glDeleteTextures(1,&logoTex_);logoTex_=0;}
  if(vao_){glDeleteVertexArrays(1,&vao_);vao_=0;}
  if(vbo_){glDeleteBuffers(1,&vbo_);vbo_=0;}
  destroyFbo();
  destroyBloomFbos();
}
GLuint Renderer::compile(GLenum t,const std::string&s){
  GLuint x=glCreateShader(t);const char*p=s.c_str();
  glShaderSource(x,1,&p,nullptr);glCompileShader(x);
  GLint ok=0;glGetShaderiv(x,GL_COMPILE_STATUS,&ok);
  if(!ok){char b[4096]{};glGetShaderInfoLog(x,4096,nullptr,b);glDeleteShader(x);throw std::runtime_error(b);}
  return x;
}
GLuint Renderer::link(GLuint vs,GLuint fs,const char*name){
  GLuint p=glCreateProgram();glAttachShader(p,vs);glAttachShader(p,fs);glLinkProgram(p);
  glDeleteShader(vs);glDeleteShader(fs);
  GLint ok=0;glGetProgramiv(p,GL_LINK_STATUS,&ok);
  if(!ok){char b[4096]{};glGetProgramInfoLog(p,4096,nullptr,b);std::string e=std::string(name)+": "+b;throw std::runtime_error(e);}
  return p;
}
GLint Renderer::loc(GLuint prog,const char*n)const{return glGetUniformLocation(prog,n);}
void Renderer::destroyFbo(){
  if(sceneFbo_)glDeleteFramebuffers(1,&sceneFbo_);
  if(sceneTex_)glDeleteTextures(1,&sceneTex_);
  if(sceneRbo_)glDeleteRenderbuffers(1,&sceneRbo_);
  sceneFbo_=sceneTex_=sceneRbo_=0;
}
void Renderer::destroyBloomFbos(){
  if(bloomFboA_)glDeleteFramebuffers(1,&bloomFboA_);
  if(bloomFboB_)glDeleteFramebuffers(1,&bloomFboB_);
  if(bloomTexA_)glDeleteTextures(1,&bloomTexA_);
  if(bloomTexB_)glDeleteTextures(1,&bloomTexB_);
  bloomFboA_=bloomFboB_=bloomTexA_=bloomTexB_=0;
}
void Renderer::makeBloomFbos(){
  destroyBloomFbos();
  // Half-res FLOAT textures so the HDR (>1.0) bloom peaks survive the blur
  // (an RGBA8 target would clamp them to white and kill the glow). The C++
  // threshold+downsamples into A, then ping-pongs A<->B with a separable blur.
  bw_=(w_>1?w_/2:1);
  bh_=(h_>1?h_/2:1);
  const GLenum f=GL_RGBA16F;   // 16-bit float: enough headroom, widely supported
  GLuint tex[2]={0,0};
  GLuint fbo[2]={0,0};
  glGenFramebuffers(2,&bloomFboA_); fbo[0]=bloomFboA_; fbo[1]=bloomFboB_;
  glGenTextures(2,&bloomTexA_);     tex[0]=bloomTexA_; tex[1]=bloomTexB_;
  for(int i=0;i<2;i++){
    glBindTexture(GL_TEXTURE_2D,tex[i]);
    glTexImage2D(GL_TEXTURE_2D,0,f,bw_,bh_,0,GL_RGBA,GL_FLOAT,nullptr);
    glTexParameteri(GL_TEXTURE_2D,GL_TEXTURE_MIN_FILTER,GL_LINEAR);
    glTexParameteri(GL_TEXTURE_2D,GL_TEXTURE_MAG_FILTER,GL_LINEAR);
    glTexParameteri(GL_TEXTURE_2D,GL_TEXTURE_WRAP_S,GL_CLAMP_TO_EDGE);
    glTexParameteri(GL_TEXTURE_2D,GL_TEXTURE_WRAP_T,GL_CLAMP_TO_EDGE);
    glBindFramebuffer(GL_FRAMEBUFFER,fbo[i]);
    glFramebufferTexture2D(GL_FRAMEBUFFER,GL_COLOR_ATTACHMENT0,GL_TEXTURE_2D,tex[i],0);
    if(glCheckFramebufferStatus(GL_FRAMEBUFFER)!=GL_FRAMEBUFFER_COMPLETE)
      throw std::runtime_error("bloom FBO incomplete (no float color texture support?)");
  }
  glBindFramebuffer(GL_FRAMEBUFFER,0);
}
void Renderer::makeFbo(){
  destroyFbo();
  glGenFramebuffers(1,&sceneFbo_);
  glGenTextures(1,&sceneTex_);
  glBindTexture(GL_TEXTURE_2D,sceneTex_);
  glTexImage2D(GL_TEXTURE_2D,0,GL_RGBA8,w_,h_,0,GL_RGBA,GL_UNSIGNED_BYTE,nullptr);
  glTexParameteri(GL_TEXTURE_2D,GL_TEXTURE_MIN_FILTER,GL_LINEAR);
  glTexParameteri(GL_TEXTURE_2D,GL_TEXTURE_MAG_FILTER,GL_LINEAR);
  glTexParameteri(GL_TEXTURE_2D,GL_TEXTURE_WRAP_S,GL_CLAMP_TO_EDGE);
  glTexParameteri(GL_TEXTURE_2D,GL_TEXTURE_WRAP_T,GL_CLAMP_TO_EDGE);
  glGenRenderbuffers(1,&sceneRbo_);
  glBindRenderbuffer(GL_RENDERBUFFER,sceneRbo_);
  glRenderbufferStorage(GL_RENDERBUFFER,GL_DEPTH_COMPONENT16,w_,h_);
  glBindFramebuffer(GL_FRAMEBUFFER,sceneFbo_);
  glFramebufferTexture2D(GL_FRAMEBUFFER,GL_COLOR_ATTACHMENT0,GL_TEXTURE_2D,sceneTex_,0);
  glFramebufferRenderbuffer(GL_FRAMEBUFFER,GL_DEPTH_ATTACHMENT,GL_RENDERBUFFER,sceneRbo_);
  if(glCheckFramebufferStatus(GL_FRAMEBUFFER)!=GL_FRAMEBUFFER_COMPLETE)throw std::runtime_error("FBO incomplete");
   glBindFramebuffer(GL_FRAMEBUFFER,0);
 }
  // Decode a single card (JPG/PNG) with stb_image into a contiguous RGB buffer
  // (3 bytes/pixel, top-down). Shared by loadLogo and loadLogoSequence.
  bool Renderer::decodeCard(const std::filesystem::path&p,int&w,int&h,std::vector<unsigned char>&out){
   int comp=0;
   unsigned char*px=stbi_load(p.string().c_str(),&w,&h,&comp,3);   // force RGB
   if(!px||w<2||h<2){
    if(px)stbi_image_free(px);
    return false;
   }
   out.assign(px,px+size_t(w)*h*3);
   stbi_image_free(px);
   return true;
  }
  // Decode the logo card (JPG/PNG) with stb_image and upload it as a 2D
  // texture ARRAY (1 layer) so the shader's sampler2DArray works uniformly for
  // both a single card and a full sequence. Best-effort: any failure leaves
  // logoTex_==0 so the shader-drawn logo is used instead. Never throws.
  bool Renderer::loadLogo(const std::filesystem::path&p){
   int w=0,h=0;std::vector<unsigned char>px;
   if(!decodeCard(p,w,h,px)){
    std::cerr<<"[logo] could not decode "<<p.string()
             <<" (missing or unsupported) - using shader-drawn UBER logo.\n";
    return false;
   }
   logoAspect_=float(w)/float(h);
   logoCount_=1;
   if(logoTex_){glDeleteTextures(1,&logoTex_);logoTex_=0;}
   glGenTextures(1,&logoTex_);
   glBindTexture(GL_TEXTURE_2D_ARRAY,logoTex_);
   glPixelStorei(GL_UNPACK_ALIGNMENT,1);
   glTexImage3D(GL_TEXTURE_2D_ARRAY,0,GL_RGB8,w,h,1,0,GL_RGB,GL_UNSIGNED_BYTE,px.data());
   glTexParameteri(GL_TEXTURE_2D_ARRAY,GL_TEXTURE_MIN_FILTER,GL_LINEAR);
   glTexParameteri(GL_TEXTURE_2D_ARRAY,GL_TEXTURE_MAG_FILTER,GL_LINEAR);
   glTexParameteri(GL_TEXTURE_2D_ARRAY,GL_TEXTURE_WRAP_S,GL_CLAMP_TO_EDGE);
   glTexParameteri(GL_TEXTURE_2D_ARRAY,GL_TEXTURE_WRAP_T,GL_CLAMP_TO_EDGE);
   glPixelStorei(GL_UNPACK_ALIGNMENT,4);
   std::cout<<"[logo] loaded "<<p.filename().string()<<" ("<<w<<"x"<<h
            <<") as the UBER opener card.\n";
   return true;
  }
  // Scan `dir` for UBER_*.{jpg,png} cards, sort them by filename (so the
  // UBER_01..20 order is preserved), and upload them all as one 2D texture
  // array. All cards are expected to share the same size; the first card's
  // size defines the array (others are rejected if they differ). The sequence
  // is what the opener cycles through. Best-effort: returns false if none
  // decode. Never throws.
  bool Renderer::loadLogoSequence(const std::filesystem::path&dir){
   if(!std::filesystem::exists(dir)){
    std::cerr<<"[logo] sequence dir not found: "<<dir.string()
             <<" - using shader-drawn UBER logo.\n";
    return false;
   }
    // Collect candidate card paths. Only the 1920x1080 fullscreen cards are
    // valid opener content; the pack also ships a few large "original" PNGs
    // (1774x887 / 1536x1024) that are NOT cards - matching the *_1920x1080.*
    // suffix skips them entirely (no wasted decode, no size-mismatch log noise).
    // Files are sorted by name so the UBER_01..20 numbering is the sequence order.
    std::vector<std::filesystem::path>files;
    for(const auto&e:std::filesystem::directory_iterator(dir)){
     if(!e.is_regular_file())continue;
     const std::string f=e.path().filename().string();
     const std::string ext=e.path().extension().string();
     if(ext!=".jpg"&&ext!=".jpeg"&&ext!=".png")continue;
     // Accept the named fullscreen cards (e.g. UBER_06_neon_glitch_1920x1080.jpg).
     // A bare "UBER_<digits>" (no 1920x1080) is treated as a card too, so a
     // user-supplied --logo dir of custom cards still works.
     bool isCard=f.find("_1920x1080")!=std::string::npos
              || (f.find(".jpg")!=std::string::npos&&f.rfind("UBER_",0)==0&&f.size()<16);
     if(isCard)files.push_back(e.path());
    }
    std::sort(files.begin(),files.end(),
     [](const std::filesystem::path&a,const std::filesystem::path&b){
      return a.filename().string()<b.filename().string();});
    if(files.empty()){
     std::cerr<<"[logo] no UBER cards in "<<dir.string()
              <<" - using shader-drawn UBER logo.\n";
     return false;
    }
   // Decode the first card to learn the shared size + aspect.
   int w=0,h=0;std::vector<std::vector<unsigned char>>bufs;
   std::vector<std::string>names;
   for(const auto&f:files){
    int fw=0,fh=0;std::vector<unsigned char>b;
    if(!decodeCard(f,fw,fh,b))continue;
    if(bufs.empty()){w=fw;h=fh;}
    else if(fw!=w||fh!=h){
     std::cerr<<"[logo] skipping "<<f.filename().string()
              <<" ("<<fw<<"x"<<fh<<") - does not match "<<w<<"x"<<h<<".\n";
     continue;
    }
    bufs.push_back(std::move(b));
    names.push_back(f.filename().string());
   }
   const int n=int(bufs.size());
   if(n==0){
    std::cerr<<"[logo] no decodable UBER cards in "<<dir.string()
             <<" - using shader-drawn UBER logo.\n";
    return false;
   }
   if(n==1)return loadLogo(files.front());   // single card: 1-layer array
   logoAspect_=float(w)/float(h);
   logoCount_=n;
   if(logoTex_){glDeleteTextures(1,&logoTex_);logoTex_=0;}
   glGenTextures(1,&logoTex_);
   glBindTexture(GL_TEXTURE_2D_ARRAY,logoTex_);
   glPixelStorei(GL_UNPACK_ALIGNMENT,1);
   glTexImage3D(GL_TEXTURE_2D_ARRAY,0,GL_RGB8,w,h,n,0,GL_RGB,GL_UNSIGNED_BYTE,nullptr);
   for(int i=0;i<n;i++)
    glTexSubImage3D(GL_TEXTURE_2D_ARRAY,0,0,0,i,w,h,1,GL_RGB,GL_UNSIGNED_BYTE,bufs[size_t(i)].data());
   glTexParameteri(GL_TEXTURE_2D_ARRAY,GL_TEXTURE_MIN_FILTER,GL_LINEAR);
   glTexParameteri(GL_TEXTURE_2D_ARRAY,GL_TEXTURE_MAG_FILTER,GL_LINEAR);
   glTexParameteri(GL_TEXTURE_2D_ARRAY,GL_TEXTURE_WRAP_S,GL_CLAMP_TO_EDGE);
   glTexParameteri(GL_TEXTURE_2D_ARRAY,GL_TEXTURE_WRAP_T,GL_CLAMP_TO_EDGE);
   glPixelStorei(GL_UNPACK_ALIGNMENT,4);
   std::cout<<"[logo] loaded "<<n<<" UBER opener cards ("<<w<<"x"<<h<<") from "
            <<dir.filename().string()<<".\n";
   for(int i=0;i<n;i++)std::cout<<"       ["<<i<<"] "<<names[size_t(i)]<<"\n";
   return true;
  }
 bool Renderer::init(const std::filesystem::path&d){
  try{
    auto vs=compile(GL_VERTEX_SHADER,readText(d/"fullscreen.vert"));
    auto fs=compile(GL_FRAGMENT_SHADER,readText(d/"nova.frag"));
    sceneProg_=link(vs,fs,"scene");
     auto vs2=compile(GL_VERTEX_SHADER,readText(d/"fullscreen.vert"));
     auto ps=compile(GL_FRAGMENT_SHADER,readText(d/"post.frag"));
     postProg_=link(vs2,ps,"post");
     // True multi-pass bloom: a threshold+downsample pass and a separable blur
     // pass (ping-ponged between two half-res float FBOs). Both reuse the same
     // fullscreen-vertex program.
     auto psd=compile(GL_FRAGMENT_SHADER,readText(d/"bloom_down.frag"));
     downProg_=link(vs2,psd,"bloom-down");
     auto psb=compile(GL_FRAGMENT_SHADER,readText(d/"bloom_blur.frag"));
     blurProg_=link(vs2,psb,"bloom-blur");
    // Isolated text debug program (--text): renders only the text layer.
    auto vs3=compile(GL_VERTEX_SHADER,readText(d/"fullscreen.vert"));
    auto ts=compile(GL_FRAGMENT_SHADER,readText(d/"text.frag"));
    textProg_=link(vs3,ts,"text");
    t_.resolution=loc(textProg_,"uResolution");
    t_.time=loc(textProg_,"uTime");
    // Minimal VBO+VAO. The vertex shader builds the triangle from gl_VertexID
    // and declares no vertex attributes, so the attribute data is never read -
    // but binding a real (empty) VAO is more robust across Apple/Metal GL
    // drivers than relying on the default VAO 0 with gl_VertexID alone.
    glGenBuffers(1,&vbo_);
    glBindBuffer(GL_ARRAY_BUFFER,vbo_);
    glBufferData(GL_ARRAY_BUFFER,16,nullptr,GL_STATIC_DRAW); // placeholder, unused
    glGenVertexArrays(1,&vao_);
    glBindVertexArray(vao_);
    glBindVertexArray(0);
    // Cache scene uniforms
    #define U(field,name) u_.field=loc(sceneProg_,name)
    U(resolution,"uResolution");U(time,"uTime");U(beat,"uBeat");U(beatPhase,"uBeatPhase");
    U(kick,"uKick");U(snare,"uSnare");U(hat,"uHat");U(bass,"uBass");U(melody,"uMelody");
    U(energy,"uEnergy");U(drop,"uDrop");U(mix,"uMix");U(section,"uSection");U(local,"uLocal");
    U(quality,"uQuality");U(scene,"uScene");U(prevScene,"uPrevScene");
    U(transition,"uTransition");U(stereo,"uStereo");U(low,"uLow");U(mid,"uMid");U(high,"uHigh");
    U(seed,"uSeed");
    U(spectrum,"uSpectrum");
    U(pan,"uPan");
    #undef U
    // Per-run variation seed: a fresh random value every time the app starts,
    // so each play of the show varies (palettes, noise, glimmer all differ).
    // std::rand() is never seeded by default, so seed it from a
    // non-deterministic source first (otherwise every launch is identical).
    // Two independent non-deterministic sources so the seed genuinely varies
    // per launch (a wall-clock tick alone can collide between fast restarts).
    std::random_device rd;
    const uint32_t a=rd();
    const uint32_t b=uint32_t(std::chrono::steady_clock::now().time_since_epoch().count());
    std::mt19937 rng(a^uint32_t(b<<1));
    seed_=float(rng()%1000)/1000.0f;
    u_logo=loc(sceneProg_,"uLogo");
    u_logoValid=loc(sceneProg_,"uLogoValid");
    u_logoAspect=loc(sceneProg_,"uLogoAspect");
    u_logoCount=loc(sceneProg_,"uLogoCount");
    #define P(field,name) p_.field=loc(postProg_,name)
    P(resolution,"uResolution");P(sceneTex,"uScene");P(bloomTex,"uBloom");P(time,"uTime");
    P(kick,"uKick");P(snare,"uSnare");P(energy,"uEnergy");P(beat,"uBeat");P(quality,"uQuality");P(bass,"uBass");
    #undef P
    #define D(field,name) d_.field=loc(downProg_,name)
    D(sceneTex,"uScene");D(threshold,"uThreshold");
    #undef D
    #define B(field,name) bl_.field=loc(blurProg_,name)
    B(bloomTex,"uBloom");B(texel,"uTexel");B(dir,"uDir");B(intensity,"uIntensity");
    #undef B
    makeFbo();
    makeBloomFbos();
    return true;
  }catch(const std::exception&e){std::cerr<<"Renderer: "<<e.what()<<"\n";return false;}
}
void Renderer::resize(int w,int h){
  const int nw=std::max(1,w),nh=std::max(1,h);
  if(nw==w_&&nh==h_)return; // no change: FBO already correct
  w_=nw;h_=nh;
  makeFbo();
  makeBloomFbos();
}
void Renderer::draw(const MusicalControls&c,const SceneState&s){
  const float pixels=float(w_)*float(h_);
  const float q=std::clamp(std::sqrt(2073600.0f/std::max(1.0f,pixels)),.55f,1.0f);
  if(solid_){
    // Prove the window/GL-context/present path: fill the default framebuffer
    // with a known color, no shaders involved.
    glBindFramebuffer(GL_FRAMEBUFFER,0);
    glViewport(0,0,w_,h_);
    glClearColor(0.2f,0.5f,0.9f,1.0f);
    glClear(GL_COLOR_BUFFER_BIT);
    if(!diagDone_){diagDone_=true;
      std::cerr<<"[solid] filled screen with (51,128,229) at viewport "<<w_<<"x"<<h_
                <<". See BLUE => GL/present path OK, fault is in shaders. "
                <<"\n     See BLACK => fault is window/context/present, not shaders.\n";
    }
    return;
  }
  if(text_){
    // Isolated text mode: render ONLY the text layer (font + scroller + title
    // card + greetings), big and bright on black. No scene, no post pass.
    glBindFramebuffer(GL_FRAMEBUFFER,0);
    glViewport(0,0,w_,h_);
    glDisable(GL_DEPTH_TEST);glDisable(GL_BLEND);
    glClearColor(0.0f,0.0f,0.0f,1.0f);
    glClear(GL_COLOR_BUFFER_BIT);
    glUseProgram(textProg_);
    glUniform2f(t_.resolution,float(w_),float(h_));
    glUniform1f(t_.time,float(c.seconds));
    glBindVertexArray(vao_);
    glDrawArrays(GL_TRIANGLES,0,3);
    // One-time readback so a blank text mode is pinpointed (vs. present path).
    // glFlush ensures the draw is committed before we read the back buffer.
    if(!diagDone_){diagDone_=true;
      glFlush();
      const GLenum e=glGetError();
      unsigned char px[4]={0,0,0,0};
      glReadPixels(w_/2,h_/2,1,1,GL_RGBA,GL_UNSIGNED_BYTE,px);
      std::cerr<<"[text] text-mode drawn. glError="<<glErrorName(e)
               <<" centerPixel=("<<(int)px[0]<<","<<(int)px[1]<<","<<(int)px[2]
               <<") size="<<w_<<"x"<<h_
               <<". You should see: A-Z alphabet row (middle), NOVASCENE/"
               "GLORIOUS (center), a green greetings scroller (lower), and two "
               "vertical name columns (far left/right). See NOTHING => font "
               "math is wrong. See ONLY PART => position/scale issue.\n";
    }
    return;
  }
  // DIRECT mode: render the scene straight to the default framebuffer,
  // bypassing the FBO + post pass. Isolates scene/context from the pipeline.
  const GLuint renderTarget = direct_ ? 0 : sceneFbo_;
  // Pass 1: scene -> FBO (or screen in direct mode)
  glBindFramebuffer(GL_FRAMEBUFFER,renderTarget);
  glViewport(0,0,w_,h_);
  glDisable(GL_DEPTH_TEST);glDisable(GL_BLEND);
  // Clear to black so any region the scene doesn't cover is defined (not
  // undefined FBO memory), and the depth buffer is reset for the depth
  // renderbuffer attachment.
  glClearColor(0.0f,0.0f,0.0f,1.0f);
  glClear(GL_COLOR_BUFFER_BIT|GL_DEPTH_BUFFER_BIT);
  glUseProgram(sceneProg_);
  glUniform2f(u_.resolution,float(w_),float(h_));
  glUniform1f(u_.time,float(c.seconds));glUniform1f(u_.beat,c.beat);glUniform1f(u_.beatPhase,c.beatPhase);
  glUniform1f(u_.kick,c.kick);glUniform1f(u_.snare,c.snare);glUniform1f(u_.hat,c.hat);
  glUniform1f(u_.bass,c.bass);glUniform1f(u_.melody,c.melody);glUniform1f(u_.energy,c.energy);
  glUniform1f(u_.drop,c.drop);glUniform1f(u_.mix,s.mix);glUniform1f(u_.section,s.sectionPulse);
  glUniform1f(u_.local,s.local);glUniform1f(u_.quality,q);
  glUniform1i(u_.scene,int(s.current));glUniform1i(u_.prevScene,int(s.previous));
  // uTransition is the scene wipe speed multiplier (the Timeline computes it
  // per scene); it gates the diagonal dissolve in main().
  glUniform1f(u_.transition,s.transitionSpeed);
  glUniform1f(u_.stereo,c.stereo);glUniform1f(u_.low,c.low);glUniform1f(u_.mid,c.mid);glUniform1f(u_.high,c.high);
  glUniform1f(u_.seed,seed_);
  // Real FFT spectrum (64 bands, bass -> treble) for the Waveform + Spectrum
  // scenes. c.spectrum is copied from the audio thread in App (zero when no
  // audio, so the scenes fall back to their music-only modulation).
  if(u_.spectrum>=0)glUniform1fv(u_.spectrum,kSpectrumBins,c.spectrum);
  if(u_.pan>=0)glUniform1f(u_.pan,c.pan);
  // UBER logo cards: bind the 2D texture array (unit 0) and tell the shader
  // how many cards are loaded + their aspect, so the opener cycles the images
  // (else the shader-drawn wordmark).
  if(logoTex_){
    glActiveTexture(GL_TEXTURE0);
    glBindTexture(GL_TEXTURE_2D_ARRAY,logoTex_);
    glUniform1i(u_logo,0);
    glUniform1i(u_logoValid,1);
    glUniform2f(u_logoAspect,logoAspect_,1.0f);
    glUniform1f(u_logoCount,float(logoCount_>0?logoCount_:1));
  }else{
    glUniform1i(u_logoValid,0);
    glUniform1f(u_logoCount,1.0f);
  }
  glBindVertexArray(vao_);   // empty VAO: triangle comes from gl_VertexID
  glDrawArrays(GL_TRIANGLES,0,3);
  // One-time render diagnostic: catch any GL error from pass 1 and report the
  // framebuffer status + a readback pixel, so a black screen is pinpointed.
  if(!diagDone_){
    const GLenum e=glGetError();
    const GLenum fbo=glCheckFramebufferStatus(GL_FRAMEBUFFER);
    unsigned char px[4]={0,0,0,0};
    if(!direct_ || fbo==GL_FRAMEBUFFER_COMPLETE)
     glReadPixels(w_/2,h_/2,1,1,GL_RGBA,GL_UNSIGNED_BYTE,px);
    std::cerr<<"[diag] pass1 mode="<<(direct_?"direct":"fbo")
             <<" glError="<<glErrorName(e)
             <<" fboStatus="<<fbo
             <<" centerPixel=("<<(int)px[0]<<","<<(int)px[1]<<","<<(int)px[2]
             <<") size="<<w_<<"x"<<h_<<"\n";
  }
  if(direct_) return;   // skip the post pass in direct mode
    // ---- True multi-pass bloom (scene -> threshold+downsample -> blur A<->B) ----
    // The bloom is band-aware via the REAL FFT spectrum (c.spectrum): the
    // average spectral energy sets the bloom strength, and the treble energy
    // (upper bins) sharpens it (brighter/higher content -> a touch less
    // threshold so cores glow, but treble keeps it crisp instead of a mushy
    // wash). When there's no audio (spectrum all zero) this falls back to the
    // plain energy-based knee.
    float specSum=0.0f,trebleSum=0.0f;
    for(int b=0;b<kSpectrumBins;b++){specSum+=c.spectrum[b]; if(b>=kSpectrumBins/2)trebleSum+=c.spectrum[b];}
    const float specAvg=specSum/float(kSpectrumBins);            // 0..~1
    const float treble=trebleSum/float(kSpectrumBins/2);
    const float specOn=(specSum>1e-4f)?1.0f:0.0f;                // audio present?
    // Pass 1b: threshold + 2x downsample the scene into bloomFboA_ (half-res,
    // float, so HDR peaks survive). The threshold adapts to energy + the real
    // treble content (brighter frames / more treble bloom a touch less so a
    // drop doesn't wash out).
    const float thr=0.55f-0.10f*c.energy-0.06f*specOn*treble;
   glBindFramebuffer(GL_FRAMEBUFFER,bloomFboA_);
   glViewport(0,0,bw_,bh_);
   glUseProgram(downProg_);
   glActiveTexture(GL_TEXTURE0);
   glBindTexture(GL_TEXTURE_2D,sceneTex_);
   glUniform1i(d_.sceneTex,0);
   glUniform1f(d_.threshold,thr);
   glBindVertexArray(vao_);
   glDrawArrays(GL_TRIANGLES,0,3);
   // Pass 1c: ping-pong the separable Gaussian blur between bloomFboA_/B_ to
   // widen the glow. A few H+V passes at a fixed texel intensity give a smooth
   // isotropic falloff (the classic progressive-bloom look) for a constant 9
   // taps/pixel. The width is band-driven: the bass broadens it, the kick
   // flares it, and the quality scales the pass count down on small windows.
   const float baseInt=1.6f;
   int passes=static_cast<int>(2+2*q);   // 3..4 H+V passes (quality-scaled)
   for(int i=0;i<passes;i++){
    const bool toB=(i%2==0);             // A->B (horizontal), B->A (vertical)
    const GLuint srcTex=toB?bloomTexA_:bloomTexB_;
    const GLuint dstFbo=toB?bloomFboB_:bloomFboA_;
    glBindFramebuffer(GL_FRAMEBUFFER,dstFbo);
    glViewport(0,0,bw_,bh_);
    glUseProgram(blurProg_);
    glActiveTexture(GL_TEXTURE0);
    glBindTexture(GL_TEXTURE_2D,srcTex);
    glUniform1i(bl_.bloomTex,0);
    glUniform2f(bl_.texel,1.0f/float(bw_),1.0f/float(bh_));
    glUniform1f(bl_.dir,toB?0.0f:1.0f);
    // Band-driven width: the bass broadens it, the kick flares it, and the real
    // FFT spectral energy adds a touch (so a dense, bright spectrum blooms
    // wider). Quality scales the pass count down on small windows.
    glUniform1f(bl_.intensity,baseInt*(0.7f+0.6f*c.bass+0.5f*c.kick+0.4f*specOn*specAvg));
    glDrawArrays(GL_TRIANGLES,0,3);
   }
   // Pass 2: post -> screen (composites the finished bloom texture uBloom)
   glBindFramebuffer(GL_FRAMEBUFFER,0);
   glViewport(0,0,w_,h_);
    glUseProgram(postProg_);
    glActiveTexture(GL_TEXTURE0);
    glBindTexture(GL_TEXTURE_2D,sceneTex_);
    glActiveTexture(GL_TEXTURE1);
    glBindTexture(GL_TEXTURE_2D,bloomTexA_);   // finished bloom lives in A (even pass count)
    // If the uScene sampler location is -1 (uniform optimized out / name
    // mismatch), glUniform1i is a no-op and uScene samples the default 1x1
    // BLACK texture -> black screen. Warn loudly if that happens.
    if(p_.sceneTex<0)
     std::cerr<<"[fault] post uScene uniform not found (loc=-1): the post pass "
              "would sample the default black texture.\n";
    glUniform1i(p_.sceneTex,0);
    glUniform1i(p_.bloomTex,1);
   glUniform2f(p_.resolution,float(w_),float(h_));
   glUniform1f(p_.time,float(c.seconds));
   glUniform1f(p_.kick,c.kick);glUniform1f(p_.snare,c.snare);
   glUniform1f(p_.energy,c.energy);glUniform1f(p_.beat,c.beat);glUniform1f(p_.quality,q);
   glUniform1f(p_.bass,c.bass);
    glDrawArrays(GL_TRIANGLES,0,3);
    if(!diagDone_){
     diagDone_=true;
     const GLenum e2=glGetError();
     std::cerr<<"[diag] pass2(post) glError="<<glErrorName(e2)<<"\n";
    }
   }
  }
