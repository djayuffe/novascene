#pragma once
#include "Mixer.hpp"
#include <SDL.h>
#include <future>
namespace ss {
// SDL output for the mixer, plus the background loading that feeds it.
class AudioPlayer {
public:
  ~AudioPlayer() { close(); }
  bool open(Library& lib, int track);              // analyses and starts one track
  void close();
  void play(bool yes) { if (dev_) SDL_PauseAudioDevice(dev_, yes ? 0 : 1); }
  void choose(int track, Mixer::Mode mode);        // loads and analyses on a worker, then hands over
  void poll(bool autoMix);                         // call once per frame
  int loading() const { return loading_; }
  Mixer& mixer() { return *mix_; }
  bool valid() const { return dev_ != 0; }
private:
  struct Loaded { openmpt_module* m{}; std::optional<TrackInfo> info; };
  static Loaded load(std::filesystem::path p, std::optional<TrackInfo> known);
  Library* lib_{}; std::unique_ptr<Mixer> mix_; SDL_AudioDeviceID dev_{};
  std::future<Loaded> job_; int loading_{-1}, queued_{-1}, asked_{-1}; Mixer::Mode mode_{}, queuedMode_{};
};
}
