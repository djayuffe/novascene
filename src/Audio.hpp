#pragma once
#include "Sync.hpp"
#include <SDL.h>
#include <libopenmpt/libopenmpt.h>
#include <mutex>
namespace ss {
class AudioPlayer{
public:
  ~AudioPlayer();
  bool open(const std::filesystem::path&p);
  void close();
  void play(bool yes);
  void seek(double sec);
  // Seek to the start of a tracker ORDER (the scene-skip hotkey uses this to
  // jump straight to a chapter). Routes through the audio thread (libopenmpt is
  // single-threaded): we compute the second for the order there and call
  // openmpt_module_set_position_seconds in one atomic step. `order` is clamped
  // to [0, orders-1].
  void seekOrder(int order);
  TrackerSnapshot snapshot()const;
  AudioImpulse impulse()const;
  // The current 64-band log-spaced FFT spectrum (0..1 per bin), copied from the
  // audio thread under a mutex (a 64-float copy - negligible). This is the real
  // per-frequency spectrum (a 256-point FFT on the mono mixdown), used by the
  // Waveform + Spectrum scenes. The low bins are bass, the high bins treble.
  void spectrum(float* out64)const;
  // The current stereo-pan (-1 = left, 0 = center, +1 = right), smoothed, copied
  // from the audio thread under the same mutex as the spectrum. A mono file
  // stays centered (0); a stereo file shows which channel dominates.
  float pan()const;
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
   // Real FFT spectrum: the audio thread computes a 256-point FFT on the mono
   // mixdown each callback, log-bins the 128 magnitudes into 64 bands, and
   // stores them. The render thread copies them via spectrum() under specMu_
   // (a 64-float copy - a mutex is the simplest correct cross-thread handoff).
   mutable std::mutex specMu_;
    float spec_[kSpectrumBins]{};        // published spectrum (audio thread writes)
    float specHold_[kSpectrumBins]{};    // per-bin peak-hold state (audio thread only)
    float pan_{0.0f};                    // published stereo-pan (-1..1)
    float panHold_{0.0f};                // smoothed pan (audio thread only)
   };
}
