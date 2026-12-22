#pragma once
// The playlist, and the beat analysis that lets two modules be mixed.
#include "Common.hpp"
#include <libopenmpt/libopenmpt.h>
namespace ss {
// A tracker module carries its own exact time grid: the row. What it does not say is
// which rows are beats. analyze() plays the module faster than real time and finds out.
struct TrackInfo {
  int beatRows{4}, beatOffset{0}, barOffset{0};   // rows per beat; first beat row; first bar row (mod 4 beats)
  double bpm{125.0};                              // at the typical row length
  double inBpm{125.0};                            // where it is mixed in; tempo can change along the way
  int inOrder{0}, inRow{0};                       // first full bar worth mixing in at
  int outOrder{1 << 20}, outRow{0};               // bar where the way out should start
  float gain{1.f};                                // loudness match
  double seconds{};
  int channels{}, orders{};
};
struct Track { std::filesystem::path path; std::string name; std::optional<TrackInfo> info; };
class Library {
public:
  // A file, or every module in a directory in name order. Returns the index of the first one added (or found), -1 if none.
  int add(const std::filesystem::path& p);
  const std::vector<Track>& tracks() const { return tracks_; }
  int size() const { return int(tracks_.size()); }
  void setInfo(int i, const TrackInfo& t) { tracks_[size_t(i)].info = t; }
private:
  std::vector<Track> tracks_;
};
openmpt_module* loadModule(const std::filesystem::path& p);
std::optional<TrackInfo> analyze(const std::filesystem::path& p);
}
