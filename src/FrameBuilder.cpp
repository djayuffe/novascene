#include "FrameBuilder.hpp"
#include "Font.hpp"
namespace ss {
namespace {
struct V3 { float x, y, z; };
V3 sub(V3 a, V3 b) { return {a.x - b.x, a.y - b.y, a.z - b.z}; }
V3 cross(V3 a, V3 b) { return {a.y * b.z - a.z * b.y, a.z * b.x - a.x * b.z, a.x * b.y - a.y * b.x}; }
V3 norm(V3 a) { const float l = std::sqrt(a.x * a.x + a.y * a.y + a.z * a.z); return {a.x / l, a.y / l, a.z / l}; }
constexpr const char* kGreets = "GREETS TO AGA  RUNAR  STIAN  HAVARD  THOMAS   *   NOVASCENE SHOCK SCENE GLORIOUS   *   CODE BY ULF BERTILSSON   *   ";
constexpr const char* kStrings[8] = {"NOVASCENE", "GLORIOUS", "UBER", "AGA", "RUNAR", "STIAN", "HAVARD", "THOMAS"};
}
FrameBuilder::FrameBuilder(float seed) : seed_(seed) { writeText(0); }
void FrameBuilder::writeText(int scene) {
  auto put = [&](int x, int y, std::string_view s) { for (size_t i = 0; i < s.size() && x + int(i) < kTextW; ++i) { const int ch = s[i] - 32; text_[y * kTextW + x + int(i)] = uint8_t(ch >= 0 && ch < 64 ? ch : 0); } };
  if (textScene_ < 0) {
    put(0, 0, kGreets); greetLen_ = int(std::strlen(kGreets));
    for (int c = 0; c < 64; ++c) for (int r = 0; r < 7; ++r) text_[(2 + r) * kTextW + c] = kFont[c][r];
    int x = 0; for (int i = 0; i < Timeline::kSceneCount; ++i) { const std::string n = std::string(Timeline::name(SceneId(i))) + "  *  "; put(x, 1, n); x += int(n.size()); }
    tickLen_ = std::min(x, kTextW);
    for (int i = 0; i < 8; ++i) { put(i * 16, 9, kStrings[i]); text_[9 * kTextW + i * 16 + 15] = uint8_t(std::strlen(kStrings[i])); }
  }
  curStart_ = 0; for (int i = 0; i < scene; ++i) curStart_ += int(std::strlen(Timeline::name(SceneId(i)))) + 5;
  const std::string_view n = Timeline::name(SceneId(scene)); curLen_ = int(n.size());
  std::fill_n(text_ + 9 * kTextW + 8 * 16, 16, uint8_t(0)); put(8 * 16, 9, n.substr(0, 15)); text_[9 * kTextW + 8 * 16 + 15] = uint8_t(std::min<size_t>(n.size(), 15));
  textScene_ = scene; in_.textDirty = true;
}
void FrameBuilder::slot(int x, int y, int cells, const std::string& s) {
  uint8_t* d = text_ + y * kTextW + x; const int n = std::min(int(s.size()), cells - 1);
  for (int i = 0; i < cells - 1; ++i) { const int ch = i < n ? std::toupper(static_cast<unsigned char>(s[size_t(i)])) - 32 : 0; d[i] = uint8_t(ch > 0 && ch < 64 ? ch : 0); }
  d[cells - 1] = uint8_t(n); uiDirty_ = true;
}
void FrameBuilder::setUi(const Ui& u) {
  for (int i = 0; i < 12; ++i) if (u.line[size_t(i)] != ui_.line[size_t(i)]) slot(i * 42, 12, 42, u.line[size_t(i)]);
  if (u.now != ui_.now) slot(0, 13, 64, u.now);
  if (u.help != ui_.help) slot(64, 13, 64, u.help);
  if (u.status != ui_.status) slot(128, 13, 64, u.status);
  ui_ = u;
}
const FrameInput& FrameBuilder::build(const MusicalControls& c, const SceneState& s, double dt, int sw, int sh, int ow, int oh, float q) {
  in_.textDirty = textScene_ != int(s.current) || in_.text == nullptr || uiDirty_; uiDirty_ = false;
  if (textScene_ != int(s.current)) writeText(int(s.current));
  // Phases are integrated, never "time * speed": a changing speed must not teleport the picture.
  eSmooth_ += (c.energy - eSmooth_) * float(1.0 - std::exp(-dt * 4.0));
  energy_ += dt * (.55 + .9 * eSmooth_); bass_ += dt * c.bass; kick_ += dt * (.12 + 1.1 * c.kick); spin_ += dt * (.30 + .45 * eSmooth_ + .5 * c.drop);
  constexpr double wrap = 4096.0 * 6.283185307179586;   // keeps float precision on very long runs
  for (double* p : {&energy_, &bass_, &kick_, &spin_}) if (*p > wrap) *p -= wrap;
  FrameBlock& b = in_.block;
  const float t = float(c.seconds);
  b.res = {float(sw), float(sh), float(ow), float(oh)};
  b.clock = {t, c.beat, c.beatPhase, seed_};
  b.hit = {c.kick, c.snare, c.hat, c.drop};
  b.tone = {c.bass, c.melody, eSmooth_, c.pan};
  b.band = {c.low, c.mid, c.high, c.stereo};
  b.show = {s.mix, s.sectionPulse, s.local, q};
  b.ids = {float(int(s.current)), float(int(s.previous)), float(Timeline::kSceneCount), float((int(s.current) * 5 + 1) % 6)};
  b.logo = {float(cards_), aspect_, cards_ > 0 ? 1.f : 0.f, hud_ ? 1.f : 0.f};
  b.flow = {float(energy_), float(bass_), float(kick_), float(spin_)};
  b.txt = {float(greetLen_), float(tickLen_), float(curStart_), float(curLen_)};
  const float a = float(spin_) * .4f, R = 3.2f - .5f * c.drop, roll = .05f * std::sin(float(energy_) * .23f) + .05f * c.kick * std::exp(-5.f * c.beatPhase) + .04f * c.pan;
  const V3 ro{std::sin(a) * R, 1.f + .3f * std::sin(float(energy_) * .17f), std::cos(a) * R}, f = norm(sub({0, .1f, 0}, ro)), r = norm(cross(f, {0, 1, 0})), u = cross(r, f);
  b.camP = {ro.x, ro.y, ro.z, roll}; b.camR = {r.x, r.y, r.z, float(std::clamp(dt, 0.0, .1))}; b.camU = {u.x, u.y, u.z, s.transitionSpeed}; b.camF = {f.x, f.y, f.z, 1.5f + .1f * c.kick};
  b.menu = {ui_.open, float(ui_.selected), float(ui_.lines), ui_.nowShown}; b.deck = {ui_.bpmA, ui_.bpmB, ui_.fade, float(ui_.state)};
  std::copy_n(c.spectrum, 64, b.spec); std::copy_n(c.wave, 128, b.wave);
  histAcc_ += dt;
  if (histAcc_ > 1.0 / 30.0) {
    histAcc_ = std::fmod(histAcc_, 1.0 / 30.0);
    std::memmove(hist_ + kHistW, hist_, sizeof(uint16_t) * kHistW * (kHistH - 1));
    for (int i = 0; i < kHistW; ++i) { const float v = (c.spectrum[std::max(0, i - 1)] + 2.f * c.spectrum[i] + c.spectrum[std::min(63, i + 1)]) * .25f; hist_[i] = uint16_t(clamp01(v) * 65535.f); }
  }
  in_.dt = dt; in_.simOnly = false;
  in_.text = text_; in_.history = hist_;
  return in_;
}
double SmoothClock::update(double a, double dt) {
  if (t_ < 0.0 || std::fabs(a - t_) > .12) return t_ = a;   // start, seek or loop: follow at once
  t_ += dt; t_ += (a - t_) * std::min(1.0, dt * 4.0);
  return t_;
}
float ResolutionGovernor::update(double dt) {
  if (dt > .25) return scale_;                              // stall (drag, sleep), not GPU load
  avg_ = avg_ == 0 ? dt : avg_ + (dt - avg_) * .08;
  ++frames_;
  if (avg_ > target_ * 1.18) {
    good_ = 0;
    if (frames_ > 24 && scale_ > .5f) { scale_ = std::max(.5f, scale_ * .86f); frames_ = 0; wait_ = std::min(3600, wait_ * 2); }
  } else if (avg_ < target_ * 1.05 && scale_ < 1.f && ++good_ > wait_) { scale_ = std::min(1.f, scale_ * 1.09f); good_ = 0; frames_ = 0; }
  return scale_;
}
}
