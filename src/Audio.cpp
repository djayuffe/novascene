#include "Audio.hpp"
namespace ss {
AudioPlayer::Loaded AudioPlayer::load(std::filesystem::path p, std::optional<TrackInfo> known) {
  Loaded l; l.info = known ? known : analyze(p); if (l.info) l.m = loadModule(p); return l;
}
bool AudioPlayer::open(Library& lib, int track) {
  close(); lib_ = &lib; if (track < 0 || track >= lib.size()) return false;
  const Track& t = lib.tracks()[size_t(track)]; Loaded l = load(t.path, t.info);
  if (!l.m) { std::cerr << "Cannot play " << t.path << '\n'; return false; }
  lib.setInfo(track, *l.info);
  SDL_AudioSpec want{}, got{}; want.freq = 48000; want.format = AUDIO_F32SYS; want.channels = 2; want.samples = 512; want.userdata = this;
  want.callback = [](void* u, Uint8* s, int len) { static_cast<AudioPlayer*>(u)->mix_->render(reinterpret_cast<float*>(s), len / int(2 * sizeof(float))); };
  mix_ = std::make_unique<Mixer>();
  dev_ = SDL_OpenAudioDevice(nullptr, 0, &want, &got, SDL_AUDIO_ALLOW_FREQUENCY_CHANGE);
  if (!dev_) { std::cerr << "SDL_OpenAudioDevice: " << SDL_GetError() << '\n'; openmpt_module_destroy(l.m); mix_.reset(); return false; }
  mix_->setRate(got.freq); mix_->play(l.m, *l.info, track, Mixer::Mode::Cut); SDL_PauseAudioDevice(dev_, 0);
  return true;
}
void AudioPlayer::close() {
  if (job_.valid()) { Loaded l = job_.get(); if (l.m) openmpt_module_destroy(l.m); }
  if (dev_) { SDL_CloseAudioDevice(dev_); dev_ = 0; }   // returns after the last callback has finished
  mix_.reset(); loading_ = queued_ = asked_ = -1;
}
void AudioPlayer::choose(int track, Mixer::Mode mode) {
  if (!dev_ || track < 0 || track >= lib_->size()) return;
  if (job_.valid()) { queued_ = track; queuedMode_ = mode; return; }
  const Track& t = lib_->tracks()[size_t(track)]; loading_ = track; mode_ = mode;
  job_ = std::async(std::launch::async, &AudioPlayer::load, t.path, t.info);
}
void AudioPlayer::poll(bool autoMix) {
  if (!dev_) return;
  mix_->collect();
  if (job_.valid() && job_.wait_for(std::chrono::seconds(0)) == std::future_status::ready) {
    Loaded l = job_.get(); const int t = loading_; loading_ = -1;
    if (l.m) { lib_->setInfo(t, *l.info); if (queued_ < 0) mix_->play(l.m, *l.info, t, mode_); else openmpt_module_destroy(l.m); }
    else std::cerr << "Cannot play " << lib_->tracks()[size_t(t)].path << '\n';
    if (queued_ >= 0) { const int q = queued_; queued_ = -1; choose(q, queuedMode_); }
  }
  const MixStatus s = mix_->status();
  if (!s.wantNext) asked_ = -1;
  else if (autoMix && lib_->size() > 1 && loading_ < 0 && asked_ != s.track) { asked_ = s.track; choose((s.track + 1) % lib_->size(), Mixer::Mode::Mix); }
}
}
