#include "Audio.hpp"
namespace ss {
bool AudioPlayer::open(const std::filesystem::path&p){
  close();
  std::ifstream f(p,std::ios::binary);
  if(!f){std::cerr<<"Missing music: "<<p<<'\n';return false;}
  const std::vector<char>d((std::istreambuf_iterator<char>(f)),{});
  if(d.size()<48||std::memcmp(d.data()+44,"SCRM",4)!=0)std::cerr<<"Note: not an S3M module: "<<p<<'\n';
  mod_=openmpt_module_create_from_memory2(d.data(),d.size(),nullptr,nullptr,nullptr,nullptr,nullptr,nullptr,nullptr);
  if(!mod_){std::cerr<<"libopenmpt rejected: "<<p<<'\n';return false;}
  duration_=openmpt_module_get_duration_seconds(mod_);orders_=int(openmpt_module_get_num_orders(mod_));
  openmpt_module_set_repeat_count(mod_,-1);   // the show loops with the song
  SDL_AudioSpec want{},got{};
  want.freq=48000;want.format=AUDIO_F32SYS;want.channels=2;want.samples=512;want.callback=&AudioPlayer::callback;want.userdata=this;
  dev_=SDL_OpenAudioDevice(nullptr,0,&want,&got,SDL_AUDIO_ALLOW_FREQUENCY_CHANGE);
  if(!dev_){std::cerr<<"SDL_OpenAudioDevice: "<<SDL_GetError()<<'\n';close();return false;}
  rate_=got.freq;analyzer_.reset(rate_);
  seekSec_=-1.0;seekPos_=-1;kick_=snare_=hat_=0.f;
  SDL_PauseAudioDevice(dev_,0);
  return true;
}
void AudioPlayer::close(){
  if(dev_){SDL_CloseAudioDevice(dev_);dev_=0;}   // returns after the last callback has finished
  if(mod_){openmpt_module_destroy(mod_);mod_=nullptr;}
  duration_=0.0;orders_=0;
}
void AudioPlayer::play(bool yes){if(dev_)SDL_PauseAudioDevice(dev_,yes?0:1);}
void AudioPlayer::seek(double s){if(mod_)seekSec_=std::clamp(s,0.0,std::max(0.0,duration_-0.05));}
void AudioPlayer::seekOrder(int o,int r){if(mod_)seekPos_=std::clamp(o,0,std::max(0,orders_-1))*64+std::clamp(r,0,63);}
TrackerSnapshot AudioPlayer::snapshot()const{return {seconds_,order_,pattern_,row_,speed_,tempo_,serial_};}
AudioImpulse AudioPlayer::impulse(){
  const AudioFeatures&f=out_.latest();AudioImpulse i;
  i.kick=kick_.exchange(0.f);i.snare=snare_.exchange(0.f);i.hat=hat_.exchange(0.f);
  i.low=f.low;i.mid=f.mid;i.high=f.high;i.level=f.level;i.bass=f.low;i.melody=f.mid;
  return i;
}
void AudioPlayer::callback(void*u,Uint8*s,int len){
  static_cast<AudioPlayer*>(u)->render(reinterpret_cast<float*>(s),std::max(0,len)/int(2*sizeof(float)));
}
void AudioPlayer::render(float*out,int frames){
  if(frames<=0)return;
  // exchange, not load + store: a seek that lands in between must not be lost.
  if(const double t=seekSec_.exchange(-1.0);t>=0.0)openmpt_module_set_position_seconds(mod_,t);
  if(const int p=seekPos_.exchange(-1);p>=0)openmpt_module_set_position_order_row(mod_,p/64,p%64);
  const size_t n=openmpt_module_read_interleaved_float_stereo(mod_,rate_,size_t(frames),out);
  std::fill(out+n*2,out+size_t(frames)*2,0.f);
  const auto o=analyzer_.process(out,frames);
  auto raise=[](std::atomic<float>&a,float v){if(v>0.f){float c=a.load(std::memory_order_relaxed);while(c<v&&!a.compare_exchange_weak(c,v)){}}};
  raise(kick_,o.kick);raise(snare_,o.snare);raise(hat_,o.hat);
  out_.publish(analyzer_.features());
  seconds_=openmpt_module_get_position_seconds(mod_);order_=int(openmpt_module_get_current_order(mod_));
  pattern_=int(openmpt_module_get_current_pattern(mod_));row_=int(openmpt_module_get_current_row(mod_));
  speed_=int(openmpt_module_get_current_speed(mod_));tempo_=int(std::lround(openmpt_module_get_current_tempo2(mod_)));
  serial_.fetch_add(1);
}
}
