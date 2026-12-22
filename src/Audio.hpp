#pragma once
#include "Spectrum.hpp"
#include <SDL.h>
#include <libopenmpt/libopenmpt.h>
namespace ss {
class AudioPlayer{
public:
  ~AudioPlayer(){close();}
  bool open(const std::filesystem::path&p);
  void close();
  void play(bool yes);
  // Seeks are requests: only the audio thread touches the module once it plays.
  void seek(double sec);
  void seekOrder(int order,int row=0);
  TrackerSnapshot snapshot()const;
  AudioImpulse impulse();                 // consumes pending onsets; one reader
  const AudioFeatures& features(){return out_.latest();}
  double duration()const{return duration_;}
  int orders()const{return orders_;}
  bool valid()const{return mod_!=nullptr;}
private:
  static void callback(void*,Uint8*,int);
  void render(float*out,int frames);
  openmpt_module*mod_{};SDL_AudioDeviceID dev_{};int rate_{48000};double duration_{};int orders_{};
  std::atomic<double>seconds_{};std::atomic<int>order_{},pattern_{},row_{},speed_{6},tempo_{125};
  std::atomic<uint64_t>serial_{};
  std::atomic<double>seekSec_{-1.0};std::atomic<int>seekPos_{-1};
  std::atomic<float>kick_{},snare_{},hat_{};
  SpectrumAnalyzer analyzer_;TripleBuffer<AudioFeatures>out_;
};
}
