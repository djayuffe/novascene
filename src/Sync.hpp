#pragma once
#include "Common.hpp"
namespace ss {
enum class SyncEventType:uint8_t{Order,Pattern,Row,Beat,StrongBeat,Note,Kick,Snare,Hat,Bass,Melody,Section};
struct SyncEvent{SyncEventType type{}; int a{}; int b{}; double time{};};
struct TrackerSnapshot{double seconds{}; int order{},pattern{},row{},speed{6},tempo{125}; uint64_t serial{};};
// Audio-band impulses published by the audio callback (0..1), plus row deltas.
struct AudioImpulse{float kick{},snare{},hat{},bass{},melody{},low{},mid{},high{},level{}; bool rowChanged{};};
// One beat of tracker history: row and the impulse that fired on it.
struct BeatMark{int row{}; float kick{},snare{},hat{},bass{},melody{};};
// Number of spectrum bands passed to the renderer (must match
// AudioPlayer::kSpectrumBins). The Waveform + Spectrum scenes read this.
constexpr int kSpectrumBins=64;
struct MusicalControls{
  float beat{},beatPhase{},kick{},snare{},hat{},bass{},melody{},energy{},stereo{},low{},mid{},high{},transition{},drop{};
  int order{},pattern{},row{};
  double seconds{};
  float spectrum[kSpectrumBins]{};   // real FFT bands (0..1, bass->treble)
  float pan{};                        // stereo-pan (-1=left .. +1=right, 0=center)
};
class SyncEngine{
public:
  MusicalControls update(const TrackerSnapshot&s,const AudioImpulse&imp,double dt);
  void trigger(SyncEventType t,float amount=1.f);
private:
  TrackerSnapshot prev_{}; bool first_{true};
  float kick_{},snare_{},hat_{},bass_{},melody_{},drop_{},low_{},mid_{},high_{};
  double beatClock_{}; int lastBeatRow_{-1}; double bpm_{125.0};
  std::array<BeatMark,16> ring_{}; int ringIdx_{0};
  static float decay(float v,double dt,float hz){return v*std::exp(float(-dt)*hz);}
};
}
