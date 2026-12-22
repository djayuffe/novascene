#pragma once
// Allocation-free audio analysis for the SDL callback: a SIMD 1024-point real
// FFT, 64 true log-frequency bands, and spectral-flux onsets (kick/snare/hat).
#include "Sync.hpp"
namespace ss {
inline constexpr int kFftSize = 1024;
class RealFft {
public:
  RealFft();
  // in: kFftSize samples; mag: kFftSize/2 bin magnitudes, a full-scale sine reads ~1.
  void magnitudes(const float* in, float* mag);
private:
  static constexpr int H = kFftSize / 2;
  alignas(16) float window_[kFftSize], twr_[H], twi_[H], ur_[H], ui_[H];
  alignas(16) float ar_[H], ai_[H], br_[H], bi_[H];
};
struct AudioFeatures {
  float spectrum[kSpectrumBins]{};
  float wave[kWaveSize]{};
  float low{}, mid{}, high{}, level{}, pan{};
};
class SpectrumAnalyzer {
public:
  void reset(int sampleRate);
  // Feed interleaved stereo; returns onset strengths found in this block.
  struct Onsets { float kick{}, snare{}, hat{}; };
  Onsets process(const float* stereo, int frames);
  const AudioFeatures& features() const { return f_; }
private:
  struct Detector { float prev{}, mean{}, top{}, hold{}; float step(float e, float dt, float minimum); };
  RealFft fft_;
  float ring_[kFftSize]{}; int pos_{};
  float lin_[kFftSize]{}, mag_[kFftSize / 2]{};
  int lo_[kSpectrumBins]{}, hi_[kSpectrumBins]{}; float frac_[kSpectrumBins]{};
  float agc_{0.05f}, rate_{48000.f};
  Detector kick_, snare_, hat_;
  AudioFeatures f_;
};
// Single-producer single-consumer latest-value handoff. Neither side ever waits.
template <class T> class TripleBuffer {
public:
  void publish(const T& v) { buf_[w_] = v; w_ = mid_.exchange(w_ | 4, std::memory_order_acq_rel) & 3; }
  const T& latest() {
    if (mid_.load(std::memory_order_relaxed) & 4) r_ = mid_.exchange(r_, std::memory_order_acq_rel) & 3;
    return buf_[r_];
  }
private:
  T buf_[3]{}; int w_{0}, r_{1}; std::atomic<int> mid_{2};
};
}
