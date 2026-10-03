#include "Audio.hpp"
namespace ss {
AudioPlayer::~AudioPlayer(){ close(); }

bool AudioPlayer::open(const std::filesystem::path& p) {
  close();
  std::ifstream f(p, std::ios::binary);
  if (!f) { std::cerr << "Missing music: " << p << '\n'; return false; }
  std::vector<char> d((std::istreambuf_iterator<char>(f)), {});
  if (d.size() < 48 || std::memcmp(d.data() + 44, "SCRM", 4) != 0)
    std::cerr << "Warning: input does not have an S3M SCRM signature: " << p << '\n';
  mod_ = openmpt_module_create_from_memory2(
      d.data(), d.size(), nullptr, nullptr, nullptr, nullptr, nullptr, nullptr, nullptr);
  if (!mod_) { std::cerr << "libopenmpt rejected: " << p << '\n'; return false; }
  duration_ = openmpt_module_get_duration_seconds(mod_);

  SDL_AudioSpec want{}, got{};
  want.freq = rate_; want.format = AUDIO_F32SYS; want.channels = 2; want.samples = 512;
  want.callback = &AudioPlayer::callback; want.userdata = this;
  dev_ = SDL_OpenAudioDevice(nullptr, 0, &want, &got, SDL_AUDIO_ALLOW_FREQUENCY_CHANGE);
  if (!dev_) { std::cerr << "SDL_OpenAudioDevice: " << SDL_GetError() << '\n'; close(); return false; }
  if (got.format != AUDIO_F32SYS || got.channels != 2) {
    std::cerr << "Unsupported audio format returned by SDL\n"; close(); return false;
  }
  rate_ = got.freq;
  seconds_.store(0.0); order_.store(0); pattern_.store(0); row_.store(0); serial_.store(0);
  SDL_PauseAudioDevice(dev_, 0);
  return true;
}

void AudioPlayer::close() {
  if (dev_) { SDL_CloseAudioDevice(dev_); dev_ = 0; }
  if (mod_) { openmpt_module_destroy(mod_); mod_ = nullptr; }
  duration_ = 0.0;
}
void AudioPlayer::play(bool yes) { if (dev_) SDL_PauseAudioDevice(dev_, yes ? 0 : 1); }
void AudioPlayer::seek(double s) {
  if (!mod_) return;
  if (dev_) SDL_LockAudioDevice(dev_);
  openmpt_module_set_position_seconds(mod_, std::clamp(s, 0.0, duration_));
  seconds_.store(openmpt_module_get_position_seconds(mod_));
  if (dev_) SDL_UnlockAudioDevice(dev_);
}
TrackerSnapshot AudioPlayer::snapshot() const { return {seconds_.load(),order_.load(),pattern_.load(),row_.load(),speed_.load(),tempo_.load(),serial_.load()}; }
void AudioPlayer::callback(void* u, Uint8* stream, int len) { auto* self=static_cast<AudioPlayer*>(u); self->render(reinterpret_cast<float*>(stream), len/int(sizeof(float)*2)); }
void AudioPlayer::render(float* out, int frames) {
  if (!mod_) { std::fill(out, out+frames*2, 0); return; }
  const size_t n = openmpt_module_read_interleaved_float_stereo(mod_, rate_, size_t(frames), out);
  if (n < size_t(frames)) std::fill(out+n*2, out+frames*2, 0.f);
  seconds_.store(openmpt_module_get_position_seconds(mod_));
  order_.store(int(openmpt_module_get_current_order(mod_)));
  pattern_.store(int(openmpt_module_get_current_pattern(mod_)));
  row_.store(int(openmpt_module_get_current_row(mod_)));
  speed_.store(int(openmpt_module_get_current_speed(mod_)));
  tempo_.store(int(std::lround(openmpt_module_get_current_tempo2(mod_))));
  serial_.fetch_add(1);
}
}
