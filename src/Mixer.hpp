#pragma once
// Two decks with beat matching. render() belongs to the audio thread; everything
// else may be called from one other thread.
#include "Library.hpp"
#include <array>
#include "Spectrum.hpp"
namespace ss {
struct MixStatus { int state{}; float progress{}, bpmA{}, bpmB{}, phaseError{}; int track{-1}; bool wantNext{}; };   // state: 0 single, 1 waiting for the bar, 2 mixing
class Mixer {
public:
  enum class Mode { Mix, Cut };                    // Mix: beat-matched crossfade from the next bar. Cut: on the next beat.
  explicit Mixer(int rate = 48000) { setRate(rate); }
  ~Mixer();
  void setRate(int r) { rate_ = r; analyzer_.reset(r); }
  // Takes ownership of m. The first track starts at once.
  void play(openmpt_module* m, const TrackInfo& info, int track, Mode mode);
  void seekBy(double seconds) { seek_.store(seconds); }
  void restart() { restart_ = true; }
  void collect();                                  // frees finished decks, off the audio thread
  void render(float* stereo, int frames);
  TrackerSnapshot snapshot() const { return const_cast<Mixer*>(this)->snap_.latest(); }
  MixStatus status() const { return const_cast<Mixer*>(this)->status_.latest(); }
  AudioImpulse impulse();                          // consumes pending onsets
  const AudioFeatures& features() { return out_.latest(); }
private:
  struct Deck {
    openmpt_module* m{}; TrackInfo info; int track{}; Mode mode{};
    double factor{1.0}, applied{1.0};              // tempo, pitch untouched
    int order{-1}, row{-1}, pattern{}, speed{6}; double tempo{125.0};
    int64_t rows{}, sinceRow{};                    // rows played; frames since the last one
    // Tempo and phase are taken per beat, not per row, so swung modules have a steady tempo.
    std::array<double, 32> len{}; int beatRow{}, known{}; int64_t beatCount{}, sinceBeat{}; double beatLen{};   // unscaled frames
    float lo[2][2]{};                              // crossover state
    Deck* next{};
  };

  double rowFrames(const Deck& d) const { return rate_ * 2.5 * d.speed / d.tempo / d.factor; }
  double beats(const Deck& d) const { return double(d.beatCount) + std::min(1.0, double(d.sinceBeat) * d.factor / d.beatLen); }
  double bpm(const Deck& d) const { return 60.0 * rate_ / d.beatLen * d.factor; }
  void prime(Deck& d, double bpm) const { d.beatLen = 60.0 * rate_ / bpm; d.len.fill(d.beatLen / d.info.beatRows); d.beatRow = d.known = 0; d.beatCount = d.sinceBeat = 0; }
  static bool onGrid(const Deck& d, int offset, int every) { return ((d.row - offset) % every + every) % every == 0; }
  bool pull(Deck& d, float* out, int n);           // true when a new row began
  void start(Deck& b);
  void retire(Deck* d);
  static constexpr int kChunk = 48;                // 1 ms: resolution of the start on the bar
  int rate_{48000}; Deck *a_{}, *b_{}; int state_{}; double ratio_{1}, beatA_{}, beatB_{}, fadeBeats_{16}; int64_t played_{};

  std::atomic<Deck*> inbox_{}, dead_{}; std::atomic<double> seek_{0.0}; std::atomic<bool> restart_{};
  std::atomic<float> kick_{}, snare_{}, hat_{}; std::atomic<uint64_t> serial_{};
  SpectrumAnalyzer analyzer_; TripleBuffer<AudioFeatures> out_; TripleBuffer<TrackerSnapshot> snap_; TripleBuffer<MixStatus> status_;
};
}
