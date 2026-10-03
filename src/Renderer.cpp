#include "Renderer.hpp"
namespace ss {
Renderer::~Renderer(){if(prog_)glDeleteProgram(prog_);if(vao_)glDeleteVertexArrays(1,&vao_);}
GLuint Renderer::compile(GLenum t,const std::string&s){GLuint x=glCreateShader(t);const char*p=s.c_str();glShaderSource(x,1,&p,nullptr);glCompileShader(x);GLint ok=0;glGetShaderiv(x,GL_COMPILE_STATUS,&ok);if(!ok){char b[4096]{};glGetShaderInfoLog(x,4096,nullptr,b);glDeleteShader(x);throw std::runtime_error(b);}return x;}
GLint Renderer::loc(const char*n)const{return glGetUniformLocation(prog_,n);}
bool Renderer::init(const std::filesystem::path&d){try{auto vs=compile(GL_VERTEX_SHADER,readText(d/"fullscreen.vert"));auto fs=compile(GL_FRAGMENT_SHADER,readText(d/"demo.frag"));prog_=glCreateProgram();glAttachShader(prog_,vs);glAttachShader(prog_,fs);glLinkProgram(prog_);glDeleteShader(vs);glDeleteShader(fs);GLint ok=0;glGetProgramiv(prog_,GL_LINK_STATUS,&ok);if(!ok){char b[4096]{};glGetProgramInfoLog(prog_,4096,nullptr,b);throw std::runtime_error(b);}glGenVertexArrays(1,&vao_);
#define U(field,name) u_.field=loc(name)
U(resolution,"uResolution");U(time,"uTime");U(beat,"uBeat");U(beatPhase,"uBeatPhase");U(kick,"uKick");U(snare,"uSnare");U(hat,"uHat");U(bass,"uBass");U(melody,"uMelody");U(energy,"uEnergy");U(drop,"uDrop");U(mix,"uMix");U(section,"uSection");U(local,"uLocal");U(quality,"uQuality");U(scene,"uScene");U(prevScene,"uPrevScene");
#undef U
return true;}catch(const std::exception&e){std::cerr<<"Renderer: "<<e.what()<<"\n";return false;}}
void Renderer::draw(const MusicalControls&c,const SceneState&s){glViewport(0,0,w_,h_);glDisable(GL_DEPTH_TEST);glDisable(GL_BLEND);glUseProgram(prog_);
const float pixels=float(w_)*float(h_);const float q=std::clamp(std::sqrt(2073600.0f/std::max(1.0f,pixels)),.55f,1.0f);
glUniform2f(u_.resolution,float(w_),float(h_));glUniform1f(u_.time,float(c.seconds));glUniform1f(u_.beat,c.beat);glUniform1f(u_.beatPhase,c.beatPhase);glUniform1f(u_.kick,c.kick);glUniform1f(u_.snare,c.snare);glUniform1f(u_.hat,c.hat);glUniform1f(u_.bass,c.bass);glUniform1f(u_.melody,c.melody);glUniform1f(u_.energy,c.energy);glUniform1f(u_.drop,c.drop);glUniform1f(u_.mix,s.mix);glUniform1f(u_.section,s.sectionPulse);glUniform1f(u_.local,s.local);glUniform1f(u_.quality,q);glUniform1i(u_.scene,int(s.current));glUniform1i(u_.prevScene,int(s.previous));glBindVertexArray(vao_);glDrawArrays(GL_TRIANGLES,0,3);}
}
