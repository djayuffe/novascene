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
  bands_.store(0); impRow_.store(-1);
  lowPrev_.store(0.0f); midPrev_.store(0.0f); highPrev_.store(0.0f);
  seekReq_.store(-1.0);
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
  // Publish the request; the AUDIO thread performs the actual
  // openmpt_module_set_position_seconds. libopenmpt objects are not
  // thread-safe, and the audio thread is the only one allowed to touch the
  // module. SDL_LockAudioDevice would only stop NEW callbacks, not serialize
  // against one already in flight - so the lock does NOT give us the safety
  // we need. Routing through the audio thread is the correct fix.
  if (!mod_) return;
  seekReq_.store(std::clamp(s, 0.0, duration_));
}
TrackerSnapshot AudioPlayer::snapshot() const {
  return {seconds_.load(),order_.load(),pattern_.load(),row_.load(),speed_.load(),tempo_.load(),serial_.load()};
}
AudioImpulse AudioPlayer::impulse() const {
  const uint32_t b = bands_.load(std::memory_order_acquire);
  AudioImpulse imp;
  imp.low = float((b & 0xFFu)) * (1.0f / 255.0f);
  imp.mid = float(((b >> 8) & 0xFFu)) * (1.0f / 255.0f);
  imp.high = float(((b >> 16) & 0xFFu)) * (1.0f / 255.0f);
  imp.level = float(((b >> 24) & 0xFFu)) * (1.0f / 255.0f);
  // Onset: band rises above an adaptive threshold => impulse on this row.
  // The baselines are written by the audio thread, so load them atomically
  // once (they are advisory per-frame values, no ordering needed).
  const int r = row_.load();
  imp.rowChanged = (r != impRow_.load());
  const float thr = 0.045f;
  const float hold = 0.22f;
  const float lp = lowPrev_.load();
  const float mp = midPrev_.load();
  const float hp = highPrev_.load();
  imp.kick = imp.low > (lp + thr) && imp.low > hold ? std::min(1.0f, imp.low * 1.4f) : 0.0f;
  imp.snare = imp.mid > (mp + thr) && imp.mid > hold ? std::min(1.0f, imp.mid * 1.3f) : 0.0f;
  imp.hat = imp.high > (hp + thr) && imp.high > hold * 0.6f ? std::min(1.0f, imp.high * 1.2f) : 0.0f;
  imp.bass = imp.low > hold * 0.5f ? imp.low : 0.0f;
  imp.melody = imp.mid * 0.9f;
  return imp;
}

void AudioPlayer::callback(void* u, Uint8* stream, int len) {
  auto* self = static_cast<AudioPlayer*>(u);
  // SDL guarantees len is a multiple of the frame size, but guard anyway: a
  // negative or misaligned len would make frames negative / OOB in render().
  const int frames = (len > 0) ? len / (int(sizeof(float) * 2)) : 0;
  self->render(reinterpret_cast<float*>(stream), frames);
}

void AudioPlayer::analyze(float* st, int n, float* low, float* mid, float* high, float* level) {
  // Simple one-pole band filters, no allocation, single pass over stereo frames.
  float lpL = 0.0f, lpR = 0.0f, mpL = 0.0f, mpR = 0.0f, hpL = 0.0f, hpR = 0.0f;
  const float aL = 0.08f, aH = 0.35f;
  double peak = 0.0;
  for (int i = 0; i < n * 2; i += 2) {
    const float l = st[i], r = st[i + 1];
    lpL += aL * (l - lpL); mpL = l - lpL; hpL += aH * (mpL - hpL);
    lpR += aL * (r - lpR); mpR = r - lpR; hpR += aH * (mpR - hpR);
    const float a = std::fabs(l); if (a > peak) peak = a;
  }
  *low = std::fabs(lpL + lpR) * 0.5f * 14.0f;
  *mid = std::fabs(mpL + mpR) * 0.5f * 8.0f;
  *high = std::fabs(hpL + hpR) * 0.5f * 10.0f;
  *level = float(peak) * 2.0f;
}

void AudioPlayer::render(float* out, int frames) {
  if (frames <= 0) return;
  if (!mod_) { std::fill(out, out + frames * 2, 0); return; }
  // Apply any pending seek request HERE, on the audio thread, so the openmpt
  // module is only ever touched from one thread (its thread-safety contract).
  if (double target = seekReq_.load(); target >= 0.0) {
    openmpt_module_set_position_seconds(mod_, target);
    seekReq_.store(-1.0);
  }
  const size_t n = openmpt_module_read_interleaved_float_stereo(mod_, rate_, size_t(frames), out);
  if (n < size_t(frames)) std::fill(out + n * 2, out + frames * 2, 0.0f);
  float lo{}, mid{}, hi{}, lvl{};
  analyze(out, int(n), &lo, &mid, &hi, &lvl);
  lo = clamp01(lo); mid = clamp01(mid); hi = clamp01(hi); lvl = clamp01(lvl);
  // Update adaptive onset baselines (attack fast, release slow). Atomic store
  // - the render thread reads these via .load() in impulse().
  const float rel = 0.15f;
  const float lprev = lowPrev_.load();
  lowPrev_.store(lo > lprev ? lo : lprev * (1.0f - rel) + lo * rel);
  const float mprev = midPrev_.load();
  midPrev_.store(mid > mprev ? mid : mprev * (1.0f - rel) + mid * rel);
  const float hprev = highPrev_.load();
  highPrev_.store(hi > hprev ? hi : hprev * (1.0f - rel) + hi * rel);
  const int r = int(openmpt_module_get_current_row(mod_));
  seconds_.store(openmpt_module_get_position_seconds(mod_));
  order_.store(int(openmpt_module_get_current_order(mod_)));
  pattern_.store(int(openmpt_module_get_current_pattern(mod_)));
  row_.store(r);
  speed_.store(int(openmpt_module_get_current_speed(mod_)));
  tempo_.store(int(std::lround(openmpt_module_get_current_tempo2(mod_))));
  impRow_.store(r);
  const uint32_t pack =
      uint32_t(lo * 255.0f) |
      (uint32_t(mid * 255.0f) << 8) |
      (uint32_t(hi * 255.0f) << 16) |
      (uint32_t(lvl * 255.0f) << 24);
  bands_.store(pack, std::memory_order_release);
  serial_.fetch_add(1);
}
}
