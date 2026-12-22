#include "Mixer.hpp"
namespace ss {
Mixer::~Mixer() {
  if (Deck* d = inbox_.exchange(nullptr)) retire(d);
  if (a_) retire(a_);
  if (b_) retire(b_);
  collect();
}
void Mixer::retire(Deck* d) { d->next = dead_.load(); while (!dead_.compare_exchange_weak(d->next, d)) {} }
void Mixer::collect() { for (Deck* d = dead_.exchange(nullptr); d;) { Deck* n = d->next; openmpt_module_destroy(d->m); delete d; d = n; } }
void Mixer::play(openmpt_module* m, const TrackInfo& info, int track, Mode mode) {
  Deck* d = new Deck; d->m = m; d->info = info; d->track = track; d->mode = mode;
  openmpt_module_set_repeat_count(m, -1);
  openmpt_module_ctl_set_floatingpoint(m, "play.tempo_factor", 1.0);
  prime(*d, info.bpm);
  if (Deck* old = inbox_.exchange(d)) retire(old);   // a newer choice replaces one not picked up yet
}
AudioImpulse Mixer::impulse() {
  const AudioFeatures& f = out_.latest(); AudioImpulse i;
  i.kick = kick_.exchange(0.f); i.snare = snare_.exchange(0.f); i.hat = hat_.exchange(0.f);
  i.low = f.low; i.mid = f.mid; i.high = f.high; i.level = f.level; i.bass = f.low; i.melody = f.mid;
  return i;
}
bool Mixer::pull(Deck& d, float* out, int n) {
  if (std::fabs(d.factor - d.applied) > 2e-5) { openmpt_module_ctl_set_floatingpoint(d.m, "play.tempo_factor", d.factor); d.applied = d.factor; }
  const size_t got = openmpt_module_read_interleaved_float_stereo(d.m, rate_, size_t(n), out);
  std::fill(out + got * 2, out + size_t(n) * 2, 0.f);
  const int o = openmpt_module_get_current_order(d.m), r = openmpt_module_get_current_row(d.m);
  d.sinceRow += n; d.sinceBeat += n;
  if (o == d.order && r == d.row) return false;
  if (d.row >= 0) ++d.rows;
  d.order = o; d.row = r; d.sinceRow = 0; d.pattern = openmpt_module_get_current_pattern(d.m);
  d.speed = std::max(1, int(openmpt_module_get_current_speed(d.m)));
  const double t = openmpt_module_get_current_tempo2(d.m); if (t >= 20.0) d.tempo = t;
  const int B = d.info.beatRows; if (d.rows > 0 && ++d.beatRow >= B) { d.beatRow = 0; ++d.beatCount; d.sinceBeat = 0; }
  d.len[size_t(d.rows % B)] = rate_ * 2.5 * d.speed / d.tempo; if (++d.known >= B) d.beatLen = std::accumulate(d.len.begin(), d.len.begin() + B, 0.0);
  return true;
}
void Mixer::start(Deck& b) {
  openmpt_module_set_position_order_row(b.m, b.info.inOrder, b.info.inRow);
  b.order = b.row = -1; b.rows = 0; b.sinceRow = 0; prime(b, b.info.inBpm);
  a_->beatRow = 0; ++a_->beatCount; a_->sinceBeat = 0;     // this row is a beat, whatever was counted before
  // Bring B to A's tempo, using half or double time if that is closer.
  double r = bpm(*a_) / std::max(30.0, b.info.inBpm); ratio_ = 1.0;
  while (r > 1.41422) { r *= .5; ratio_ *= 2.0; }       // B beats per A beat = 1 / ratio_
  while (r < .70710) { r *= 2.0; ratio_ *= .5; }
  b.factor = r; const double off = std::fabs(std::log2(r));
  fadeBeats_ = b.mode == Mode::Cut ? 1.0 : off < .11 ? 16.0 : off < .22 ? 8.0 : 4.0;   // the further apart, the shorter the overlap
  beatA_ = double(a_->beatCount); beatB_ = 0.0; state_ = 2;
}
void Mixer::render(float* out, int frames) {
  if (Deck* d = inbox_.exchange(nullptr)) {
    if (!a_) { a_ = d; a_->factor = 1.0; }
    else if (state_ == 2) { retire(a_); a_ = b_; b_ = d; state_ = 1; }   // chosen mid-mix: finish that mix now, queue this
    else { if (b_) retire(b_); b_ = d; state_ = 1; }
   
  }
  if (!a_) { std::fill_n(out, size_t(frames) * 2, 0.f); return; }
  if (const double s = seek_.exchange(0.0); s != 0.0) { openmpt_module_set_position_seconds(a_->m, std::max(0.0, openmpt_module_get_position_seconds(a_->m) + s)); }
  if (restart_.exchange(false)) { openmpt_module_set_position_order_row(a_->m, 0, 0); }
  float ba[kChunk * 2], bb[kChunk * 2]; double err = 0.0; float w = 0.f;
  for (int at = 0; at < frames; at += kChunk) {
    const int n = std::min(kChunk, frames - at); float* o = out + size_t(at) * 2;
    const bool rowA = pull(*a_, ba, n);
    if (rowA && state_ == 1) {
      const int beat = a_->info.beatRows; const bool cut = b_->mode == Mode::Cut;
      if (onGrid(*a_, cut ? a_->info.beatOffset : a_->info.barOffset, cut ? beat : 4 * beat)) start(*b_);
    }
    // One-pole pair at 170 Hz; high = input - low, so an unmixed deck passes through bit for bit.
    const float k = 1.f - std::exp(-2.f * kPi * 170.f / float(rate_));
    auto mix = [&](Deck& d, const float* in, float gl, float gh, bool add) {
      for (int i = 0; i < n; ++i) for (int c = 0; c < 2; ++c) {
        const float x = in[2 * i + c] * d.info.gain; float* z = d.lo[c]; z[0] += k * (x - z[0]); z[1] += k * (z[0] - z[1]);
        const float y = gl == gh ? x * gh : z[1] * gl + (x - z[1]) * gh; o[2 * i + c] = add ? o[2 * i + c] + y : y; } };
    if (state_ == 2) {
      pull(*b_, bb, n);
      // Phase lock: compare beats played by each deck since the start and trim B by up to 2 %.
      const double ea = beats(*a_) - beatA_, eb = (beats(*b_) - beatB_) * ratio_; err = ea - eb;
      const double base = bpm(*a_) / (ratio_ * bpm(*b_) / b_->factor);
      b_->factor = std::clamp(base, .5, 2.0) * (1.0 + std::clamp(err * .5, -.02, .02));
      w = float(std::clamp(ea / fadeBeats_, 0.0, 1.0));
      const float s = w * w * (3.f - 2.f * w), hb = std::sin(s * kPi * .5f), ha = std::cos(s * kPi * .5f);
      const float swap = clamp01((w - .5f) * float(fadeBeats_) + .5f), lb = std::sin(swap * kPi * .5f), la = std::cos(swap * kPi * .5f);   // one bass line at a time, handed over in a beat
      mix(*a_, ba, la * std::min(1.f, 1.2f * (1.f - w) * 2.f), ha, false); mix(*b_, bb, lb, hb, true);
      if (w >= 1.f) { retire(a_); a_ = b_; b_ = nullptr; state_ = 0; }
    } else {
      mix(*a_, ba, 1.f, 1.f, false);
      if (a_->factor != 1.0) {                       // ease back to the tempo it was written in, over about 16 beats
        const double step = std::exp(-double(n) / rate_ * bpm(*a_) / 60.0 / 5.0); a_->factor = 1.0 + (a_->factor - 1.0) * step; if (std::fabs(a_->factor - 1.0) < 2e-4) a_->factor = 1.0; }
    }
  }
  for (int i = 0; i < frames * 2; ++i) { const float x = out[i], m = std::fabs(x); if (m > .8f) out[i] = std::copysign(.8f + .2f * std::tanh((m - .8f) * 5.f), x); }   // soft ceiling
  const auto on = analyzer_.process(out, frames);
  auto raise = [](std::atomic<float>& a, float v) { if (v > 0.f) { float c = a.load(std::memory_order_relaxed); while (c < v && !a.compare_exchange_weak(c, v)) {} } };
  raise(kick_, on.kick); raise(snare_, on.snare); raise(hat_, on.hat); out_.publish(analyzer_.features());
  played_ += frames; const Deck& d = state_ == 2 && w > .5f ? *b_ : *a_;   // the picture follows the deck that owns the bass
  const double row = rowFrames(d) / rate_;
  TrackerSnapshot t; t.seconds = double(played_) / rate_; t.order = d.order; t.pattern = d.pattern; t.row = std::max(0, d.row); t.speed = d.speed; t.tempo = int(std::lround(d.tempo * d.factor));
  t.serial = serial_.fetch_add(1) + 1; t.rowSeconds = row; t.rowStart = t.seconds - double(d.sinceRow) / rate_; t.beatRows = d.info.beatRows; t.beatOffset = d.info.beatOffset; t.rowsPlayed = d.rows; t.deck = d.track; snap_.publish(t);
  const bool past = a_->order > a_->info.outOrder || (a_->order == a_->info.outOrder && a_->row >= a_->info.outRow - 4 * a_->info.beatRows);
  MixStatus q; q.state = state_; q.progress = w; q.bpmA = float(bpm(*a_)); q.bpmB = b_ ? float(state_ == 2 ? bpm(*b_) : b_->info.inBpm) : 0.f; q.phaseError = float(err); q.track = (state_ == 2 ? b_ : a_)->track;
  q.wantNext = state_ == 0 && past; status_.publish(q);
}
}
