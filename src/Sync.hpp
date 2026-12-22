#pragma once
#include "Common.hpp"
namespace ss {
enum class SyncEventType:uint8_t{Order,Pattern,Row,Beat,StrongBeat,Note,Kick,Snare,Hat,Bass,Melody,Section};
struct SyncEvent{SyncEventType type{}; int a{}; int b{}; double time{};};
struct TrackerSnapshot{
  double seconds{};                       // time played, never jumps with the song position
  int order{},pattern{},row{},speed{6},tempo{125};uint64_t serial{};
  double rowSeconds{0.12},rowStart{};     // length and start time of the current row
  int beatRows{4},beatOffset{0};          // beat grid found by the analysis
  int64_t rowsPlayed{};int deck{};
};
// Audio-band impulses published by the audio callback (0..1), plus row deltas.
struct AudioImpulse{float kick{},snare{},hat{},bass{},melody{},low{},mid{},high{},level{}; bool rowChanged{};};
// Log-spaced spectrum bands passed to the renderer.
constexpr int kSpectrumBins=64;
constexpr int kWaveSize=128;        // oscilloscope points
struct MusicalControls{
  float beat{},beatPhase{},inRow{},kick{},snare{},hat{},bass{},melody{},energy{},stereo{},low{},mid{},high{},transition{},drop{};
  int order{},pattern{},row{};
  double seconds{};
  float spectrum[kSpectrumBins]{};   // real FFT bands (0..1, bass->treble)
  float wave[kWaveSize]{};           // triggered scope trace (-1..1)
  float pan{};                        // stereo-pan (-1=left .. +1=right, 0=center)
};
class SyncEngine{
public:
  MusicalControls update(const TrackerSnapshot&s,const AudioImpulse&imp,double dt);
  void trigger(SyncEventType t,float amount=1.f);
private:
  TrackerSnapshot prev_{}; bool first_{true};
  float kick_{},snare_{},hat_{},bass_{},melody_{},drop_{},low_{},mid_{},high_{};
  float level_{};
  static float decay(float v,double dt,float hz){return v*std::exp(float(-dt)*hz);}
};
}
