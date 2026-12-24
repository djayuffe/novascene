#include "DemoMusic.hpp"
#include "FrameBuilder.hpp"
#include "SceneGraph.hpp"
#include "Simd.hpp"
#include "Spectrum.hpp"
#include <cmath>
#include <thread>
#include <iostream>

namespace {
bool check(bool condition, const char* expression, int line) {
  if (condition) return true;
  std::cerr << "CHECK failed at line " << line << ": " << expression << '\n';
  return false;
}
}

#define CHECK(expr) do { if (!check(static_cast<bool>(expr), #expr, __LINE__)) return 1; } while (false)

int main(int argc, char** argv) {
  using namespace ss;
  // --- Names ---
  for (int i = 0; i < Timeline::kSceneCount; ++i) { const std::string n = Timeline::name(SceneId(i)); CHECK(!n.empty() && n.size() <= 15); for (int k = 0; k < i; ++k) CHECK(n != Timeline::name(SceneId(k))); }

  // --- Director: in order, cuts on pattern starts, unaffected by seeks and track changes ---
  for (int beat : {4, 8, 6}) for (double row : {.06, .12, .15}) {
    Director d; TrackerSnapshot s; s.beatRows = beat; s.rowSeconds = row; int last = -1; float local = 0; int64_t since = 0;
    for (int64_t r = 0; r < 64 * 300; ++r) for (int k = 0; k < 2; ++k) {
      s.rowsPlayed = r; s.row = int(r % 64); s.order = int(r / 64); s.seconds = (double(r) + .5 * k) * row;
      const auto o = d.update(s, .5f * float(k));
      CHECK(o.local >= 0 && o.local < 1 && o.mix >= 0 && o.mix <= 1);
      if (o.index != last) { if (last >= 0) { CHECK(o.index == (last + 1) % Timeline::kSceneCount); CHECK(int(o.previous) == last); CHECK(s.row % 16 == 0); CHECK(r - since >= 32 * beat - 20 && r - since <= 32 * beat + 80); } last = o.index; local = 0; since = r; }
      CHECK(o.local >= local); local = o.local;
    }
  }
  {
    Director d; TrackerSnapshot s; for (int r = 0; r < 60; ++r) { s.rowsPlayed = s.row = r; d.update(s, 0); }
    const float before = d.update(s, 0).local; s.order = 17; s.row = 5; s.rowsPlayed += 1; const auto o = d.update(s, 0); CHECK(o.index == 0 && o.local - before < .03f);   // seek
    s.deck = 3; s.rowsPlayed = 0; s.row = 0; s.order = 0; CHECK(std::fabs(d.update(s, 0).local - o.local) < .001f);   // other track
    d.jump(-1); auto j = d.update(s, 0); CHECK(j.index == Timeline::kSceneCount - 1 && int(j.previous) == 0 && j.mix < .01f);
    d.jump(0); CHECK(d.update(s, 0).index == 0);
  }

  // --- Sync: envelopes, and a beat phase that ramps through any beat length ---
  {
    SyncEngine e; TrackerSnapshot s; AudioImpulse hit; hit.kick = .9f; hit.low = .5f; hit.level = 1; const auto a = e.update(s, hit, .016); CHECK(a.kick > .8f && a.low > .4f);
    auto b = a; for (int i = 0; i < 30; ++i) b = e.update(s, {}, .016); CHECK(b.kick < .1f && b.energy >= 0 && b.energy <= 1);
    s.order = 1; CHECK(e.update(s, {}, .016).drop > .99f);
  }
  for (int beat : {3, 4, 6, 8}) {
    SyncEngine e; float prev = -1; int wraps = 0; const double row = .1;
    for (double t = 0; t < beat * row * 4 - 1e-6; t += 1.0 / 240) {
      TrackerSnapshot s; const int r = int(t / row); s.seconds = t; s.row = (r + 2) % 64; s.beatRows = beat; s.beatOffset = 2; s.rowSeconds = row; s.rowStart = r * row;
      const auto c = e.update(s, {}, 1.0 / 240); CHECK(std::fabs(double(c.beatPhase) - std::fmod(t / (row * beat), 1.0)) < .01); if (c.beatPhase < prev) ++wraps; prev = c.beatPhase;
    }
    CHECK(wraps == 3);
  }

  // --- FFT against a direct DFT, then band placement ---
  {
    static float x[ss::kFftSize], m[ss::kFftSize / 2]; ss::RealFft fft;
    for (int i = 0; i < ss::kFftSize; ++i) x[i] = .7f * std::sin(2.f * ss::kPi * 40.f * float(i) / 1024.f) + .2f * std::cos(2.f * ss::kPi * 211.3f * float(i) / 1024.f) + .05f * float((i * 7919) % 101) / 101.f;
    fft.magnitudes(x, m);
    double worst = 0;
    for (int k = 0; k < ss::kFftSize / 2; ++k) {
      double re = 0, im = 0;
      for (int i = 0; i < ss::kFftSize; ++i) { const double w = .5 - .5 * std::cos(2 * 3.14159265358979 * i / 1024.), a = -2 * 3.14159265358979 * k * i / 1024.; re += double(x[i]) * w * std::cos(a); im += double(x[i]) * w * std::sin(a); }
      worst = std::max(worst, std::fabs(std::sqrt(re * re + im * im) * 4 / 1024 - double(m[k])));
    }
    CHECK(worst < 2e-5);
    CHECK(m[40] > .68f && m[40] < .73f);
  }
  {
    ss::SpectrumAnalyzer a; float prevBand = -1;
    for (float hz : {60.f, 250.f, 1000.f, 4000.f, 12000.f}) {
      a.reset(48000); std::vector<float> st(1024);
      for (int b = 0, n = 0; b < 8; ++b) { for (int i = 0; i < 512; ++i, ++n) st[size_t(2 * i)] = st[size_t(2 * i + 1)] = .5f * std::sin(2.f * ss::kPi * hz * float(n) / 48000.f); a.process(st.data(), 512); }
      const float* s = a.features().spectrum; if (argc > 1) std::printf("%g Hz -> band %d\n", double(hz), int(std::max_element(s, s + 64) - s));
      const auto peak = float(std::max_element(s, s + 64) - s);
      CHECK(std::fabs(peak - 64.f * std::log(hz / 40.f) / std::log(400.f)) < 4.f);   // log spaced
      CHECK(peak > prevBand); prevBand = peak; CHECK(std::fabs(a.features().pan) < .01f);
    }
  }
  // --- Onsets: a 2 Hz kick drum is counted once per hit; silence and a steady tone are not ---
  {
    ss::SpectrumAnalyzer a; a.reset(48000); int kicks = 0; std::vector<float> st(1024);
    for (int b = 0, n = 0; b < 48000 * 4 / 512; ++b) { for (int i = 0; i < 512; ++i, ++n) { const float t = float(n % 24000) / 48000.f; st[size_t(2 * i)] = st[size_t(2 * i + 1)] = .8f * std::exp(-t * 14.f) * std::sin(2.f * ss::kPi * 62.f * t); } if (a.process(st.data(), 512).kick > 0) ++kicks; }
    CHECK(kicks >= 7 && kicks <= 9);
    a.reset(48000); kicks = 0; for (int b = 0, n = 0; b < 300; ++b) { for (int i = 0; i < 512; ++i, ++n) st[size_t(2 * i)] = st[size_t(2 * i + 1)] = .3f * std::sin(2.f * ss::kPi * 80.f * float(n) / 48000.f); const auto o = a.process(st.data(), 512); if (b > 4 && o.kick > 0) ++kicks; }
    CHECK(kicks == 0);
    std::fill(st.begin(), st.end(), 0.f); a.reset(48000); for (int b = 0; b < 50; ++b) { const auto o = a.process(st.data(), 512); CHECK(o.kick == 0 && o.snare == 0 && o.hat == 0); }
    for (float v : a.features().spectrum) CHECK(v == 0.f);
    for (int i = 0; i < 512; ++i) { st[size_t(2 * i)] = 0; st[size_t(2 * i + 1)] = .5f; }
    for (int b = 0; b < 200; ++b) a.process(st.data(), 509);   // odd block size exercises the scalar tail
    CHECK(a.features().pan > .9f);
  }
  // --- Lock-free handoff never tears ---
  {
    struct P { int v[64]{}; }; static ss::TripleBuffer<P> tb; std::atomic<bool> stop{false}; bool ok = true; int last = 0;
    std::thread w([&] { for (int i = 1; i < 200000; ++i) { P p; std::fill(std::begin(p.v), std::end(p.v), i); tb.publish(p); } stop = true; });
    while (!stop) { const P& p = tb.latest(); for (int v : p.v) ok &= v == p.v[0]; ok &= p.v[0] >= last; last = p.v[0]; }
    w.join(); CHECK(ok); CHECK(tb.latest().v[0] == 199999);
  }
  // --- Smooth clock: stepped input, even output; seeks followed at once ---
  {
    ss::SmoothClock k; double t = 0, prev = k.update(0, 0); double lo = 1, hi = 0;
    for (int f = 0; f < 600; ++f) { t += 1.0 / 60; const double v = k.update(std::floor(t / .010667) * .010667, 1.0 / 60); if (f > 60) { lo = std::min(lo, v - prev); hi = std::max(hi, v - prev); } prev = v; }
    CHECK(hi - lo < .0012); CHECK(k.update(50, 1.0 / 60) == 50);
  }
  // --- Resolution governor: drops under load, recovers, ignores stalls ---
  {
    ss::ResolutionGovernor g; for (int i = 0; i < 200; ++i) g.update(.030);
    CHECK(g.scale() < .7f && g.scale() >= .5f);
    for (int i = 0; i < 60000; ++i) g.update(1.0 / 60);
    CHECK(g.scale() == 1.f); g.update(3.0); CHECK(g.scale() == 1.f);
  }
  // --- Simulation graph: 60 steps per second at any display rate; every pass stays inside its buffers ---
  for (double hz : {24.0, 60.0, 75.0, 120.0, 144.0}) { ss::SimClock k; int n = 0; for (int i = 0; i < int(hz) * 10; ++i) n += k.steps(1.0 / hz); CHECK(std::abs(n - 600) <= 1); CHECK(k.steps(0) == 0); }
  { ss::SimClock k; CHECK(k.steps(5.0) == 3); }
  for (int id = 0; id < ss::Timeline::kSceneCount; ++id) {
    int passes = 0; bool legal = true; bool wrote[ss::kBufCount]{};
    ss::stepSim(id, [&](int variant, int dst, std::initializer_list<int> src) {
      ++passes; wrote[dst] = true; legal &= ss::usesBuf(id, dst); for (int b : src) legal &= ss::usesBuf(id, b);
      legal &= std::find(std::begin(ss::kSimVariants), std::end(ss::kSimVariants), variant) != std::end(ss::kSimVariants); });
    CHECK(legal);
    CHECK((passes > 0) == (ss::simOf(id) != ss::Sim::None));
    for (int b = 0; b < ss::kBufCount; ++b) CHECK(wrote[b] == ss::usesBuf(id, b));
  }
  for (int id = 0; id < ss::Timeline::kSceneCount; ++id) CHECK(!(ss::usesBuf(id, ss::kState) && ss::usesBuf((id + 1) % ss::Timeline::kSceneCount, ss::kState)));   // neighbours cross-fade
  {   // the beat count rises by one per beat and survives the phase wrap
    ss::FrameBuilder b(0); ss::MusicalControls c; ss::SceneState s; float last = -1;
    for (int i = 0; i < 400; ++i) { c.beatPhase = float(i % 25) / 25.f; const float n = b.build(c, s, 1 / 50.f, 64, 36, 64, 36, 1.f).block.txt.y; CHECK(n > last && n - last < 1.5f); last = n; }
    CHECK(last > 15.9f && last < 16.f);
  }
  // --- Scroll text ---
  {
    ss::FrameBuilder b(0); ss::MusicalControls c; ss::SceneState s; const auto& in = b.build(c, s, 0, 64, 36, 64, 36, 1.f);
    CHECK(in.text[0] == 'U' - 32 && in.text[3] == 'R' - 32 && int(in.block.txt.x) == 7);
    b.setScroll(""); CHECK(int(b.build(c, s, 0, 64, 36, 64, 36, 1.f).block.txt.x) == 7);
    b.setScroll("hi"); CHECK(b.build(c, s, 0, 64, 36, 64, 36, 1.f).textDirty && in.text[0] == 'H' - 32 && int(in.block.txt.x) == 5);
    b.setScroll(std::string(4000, 'x')); CHECK(int(b.build(c, s, 0, 64, 36, 64, 36, 1.f).block.txt.x) <= ss::kTextW && in.text[2 * ss::kTextW + 'A' - 32] != 0);
  }
  // --- Phases stay continuous when the energy jumps late in the show ---
  {
    ss::FrameBuilder b(.5f); ss::MusicalControls c; ss::SceneState s; float prev = 0;
    for (int f = 0; f < 20000; ++f) { c.energy = c.bass = float((f / 7) % 2); c.kick = float((f / 11) % 2); const auto& in = b.build(c, s, 1.0 / 60, 64, 36, 64, 36, 1.f); if (f) CHECK(std::fabs(in.block.flow.x - prev) < .05f); prev = in.block.flow.x; }
  }
  if (argc > 1 && std::string(argv[1]) == "--bench") {
    static float x[ss::kFftSize], m[ss::kFftSize / 2]; for (int i = 0; i < ss::kFftSize; ++i) x[i] = std::sin(float(i) * .3f);
    ss::RealFft fft; const auto a = std::chrono::steady_clock::now(); for (int i = 0; i < 100000; ++i) { x[i & 1023] += 1e-6f; fft.magnitudes(x, m); }
    std::printf("%s 1024-point real FFT: %.2f us\n", SS_SIMD_NAME, std::chrono::duration<double, std::micro>(std::chrono::steady_clock::now() - a).count() / 1e5);
  }
  return 0;
}
