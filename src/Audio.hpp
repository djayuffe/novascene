#pragma once
#include "Sync.hpp"
#include <SDL.h>
#include <libopenmpt/libopenmpt.h>
namespace ss {
class AudioPlayer{
public:
  ~AudioPlayer();
  bool open(const std::filesystem::path&p);
  void close();
  void play(bool yes);
  void seek(double sec);
  TrackerSnapshot snapshot()const;
  AudioImpulse impulse()const;
  double duration()const{return duration_;}
  bool valid()const{return mod_!=nullptr;}
private:
  static void callback(void*,Uint8*,int);
  void render(float*out,int frames);
  // One pass of band analysis over `n` stereo frames (audio-thread, alloc-free).
  static void analyze(float*st,int n,float*low,float*mid,float*high,float*level);
  openmpt_module*mod_{};SDL_AudioDeviceID dev_{};int rate_{48000};double duration_{};
  std::atomic<double>seconds_{};std::atomic<int>order_{},pattern_{},row_{},speed_{6},tempo_{125};
  std::atomic<uint64_t>serial_{};
  // Band detectors (audio thread writes, render thread reads via atomic load of a packed word).
  static constexpr int kBandBits=8;
  std::atomic<uint32_t>bands_{};  // bits [7:0] low, [15:8] mid, [23:16] high, [31:24] level (0..1 * 255)
  std::atomic<int>impRow_{-1};    // row of the most recent impulse burst
  // Onset baselines: written on the SDL audio thread (render), read on the
  // render thread (impulse). Plain floats here were a data race (UB); make
  // them atomic (relaxed access - they are per-frame advisory values).
  std::atomic<float>lowPrev_{},midPrev_{},highPrev_{};
  // Seek requests are routed to the audio thread (openmpt is single-threaded);
  // -1 = no pending request.
  std::atomic<double>seekReq_{-1.0};
};
}
