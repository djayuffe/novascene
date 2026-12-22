#include "DemoMusic.hpp"
#include "FrameBuilder.hpp"
#include "Simd.hpp"
#include "Spectrum.hpp"
#include <thread>
#include <cmath>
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
  // 36 scenes. Plasma is the short 1-order opener.
  // 24 core + Mirror + Galaxy + Bloom + Waveform + Spectrum + Nebula (the
  // expansion scenes).
  CHECK(ss::Timeline::kSceneCount == 36);
  CHECK(ss::Timeline::kOrdersPerScene == 3);
  CHECK(ss::Timeline::ordersFor(0) == 1);   // Plasma short
  CHECK(ss::Timeline::ordersFor(1) == 3);   // Tunnel normal

  ss::Timeline timeline;
  ss::MusicalControls controls{};

  // Order 0 -> Plasma (first scene, short).
  controls.order = 0; controls.row = 0;
  auto state = timeline.evaluate(controls);
  CHECK(state.current == ss::SceneId::Plasma);
  CHECK(state.index == 0);

  // Order 1 -> Tunnel (Plasma took order 0 only).
  controls.order = 1; controls.row = 0;
  state = timeline.evaluate(controls);
  CHECK(state.current == ss::SceneId::Tunnel);
  CHECK(state.index == 1);

  // Order 4 -> Metaballs (Tunnel spans orders 1-3).
  controls.order = 4; controls.row = 0;
  state = timeline.evaluate(controls);
  CHECK(state.current == ss::SceneId::Metaballs);
  CHECK(state.index == 2);

  // Scene 2 (Metaballs) starts at order 4, spans 3 orders: local at row 32 = (0+0.5)/3.
  controls.order = 4; controls.row = 32;
  state = timeline.evaluate(controls);
  CHECK(state.current == ss::SceneId::Metaballs);
  CHECK(state.local > .16f && state.local < .17f);

  // Order 6 -> Metaballs (third order of that chapter), row 63 -> near end of chapter.
  controls.order = 6; controls.row = 63;
  state = timeline.evaluate(controls);
  CHECK(state.current == ss::SceneId::Metaballs);
  CHECK(state.mix > 0.99f);

  // Finale is scene index 14, starts at order 1+3*13 = 40.
  controls.order = 40; controls.row = 0;
  state = timeline.evaluate(controls);
  CHECK(state.current == ss::SceneId::Finale);
  CHECK(state.index == 14);

  // Starfield is scene index 15, starts at order 43.
  controls.order = 43; controls.row = 0;
  state = timeline.evaluate(controls);
  CHECK(state.current == ss::SceneId::Starfield);
  CHECK(state.index == 15);

  // Datastream is index 22, starts at order 1+3*21 = 64.
  controls.order = 64; controls.row = 0;
  state = timeline.evaluate(controls);
  CHECK(state.current == ss::SceneId::Datastream);
  CHECK(state.index == 22);

  // Quantum is the last scene (index 23), starts at order 1+3*22 = 67.
  controls.order = 67; controls.row = 0;
  state = timeline.evaluate(controls);
  CHECK(state.current == ss::SceneId::Quantum);
  CHECK(state.index == 23);

  // Order far beyond clamps to the last scene.
  controls.order = 200; controls.row = 0;
  state = timeline.evaluate(controls);
  CHECK(state.current == ss::SceneId::Glenz);

  // Local progress within a 3-order scene: order 4 = Metaballs sceneOrder 0, row 32 -> (0+.5)/3.
  controls.order = 4; controls.row = 32;
  state = timeline.evaluate(controls);
  CHECK(state.current == ss::SceneId::Metaballs);
  CHECK(state.local > .16f && state.local < .17f);
  // And at row 64-ish (end of that order): order 5 = sceneOrder 1, row 32 -> (1+.5)/3 = 0.5.
  controls.order = 5; controls.row = 32;
  state = timeline.evaluate(controls);
  CHECK(state.current == ss::SceneId::Metaballs);
  CHECK(state.local > .49f && state.local < .51f);

  // Mix: first scene = 1.0.
  controls.order = 0; controls.row = 16;
  state = timeline.evaluate(controls);
  CHECK(state.mix == 1.0f);

  // Transition speed varies by scene (Plasma is fast).
  controls.order = 0; controls.row = 0;
  state = timeline.evaluate(controls);
  CHECK(state.transitionSpeed > 1.2f);

  // Sync: beat phase in [0,1].
  ss::SyncEngine sync;
  ss::TrackerSnapshot snap{};
  snap.tempo = 125;
  snap.speed = 6;
  ss::AudioImpulse imp{};
  const auto initial = sync.update(snap, imp, .016);
  CHECK(initial.beatPhase >= 0.0f && initial.beatPhase <= 1.0f);

  // Sync: a kick impulse on a new row raises the kick control.
  snap.row = 4;
  snap.serial = 1;
  imp.kick = 1.0f;
  imp.rowChanged = true;
  const auto transient = sync.update(snap, imp, .016);
  CHECK(transient.kick > .9f);

  // Sync: decay - after a kick, with no new impulse, kick falls.
  ss::AudioImpulse imp2{};
  ss::TrackerSnapshot snap2 = snap;
  snap2.serial = 2;
  snap2.row = 5;
  const auto decayed = sync.update(snap2, imp2, .5);
  CHECK(decayed.kick < transient.kick);

  // Sync: band levels flow through.
  ss::AudioImpulse imp3{};
  imp3.low = 0.8f; imp3.mid = 0.4f; imp3.high = 0.6f; imp3.rowChanged = true;
  ss::TrackerSnapshot snap3 = snap2;
  snap3.serial = 3;
  snap3.row = 6;
  const auto banded = sync.update(snap3, imp3, .016);
  CHECK(banded.low > 0.7f);
  CHECK(banded.high > 0.5f);

  // Sync: pattern change triggers drop.
  ss::AudioImpulse imp4{};
  ss::TrackerSnapshot snap4 = snap3;
  snap4.serial = 4;
  snap4.pattern = 1;
  const auto dropped = sync.update(snap4, imp4, .016);
  CHECK(dropped.drop > 0.9f);

  // Sync: energy in [0,1].
  CHECK(banded.energy >= 0.0f && banded.energy <= 1.0f);

  // Scene name table covers every scene.
  for (int i = 0; i < ss::Timeline::kSceneCount; i++) {
    const char* n = ss::Timeline::name(ss::SceneId(i));
    CHECK(n != nullptr && std::string(n).size() > 0);
  }

  // Expansion scenes are appended after Quantum (index 23, order 67).
  // Mirror (24) starts order 70, Galaxy (25) order 73, Bloom (26) order 76.
  controls.order = 70; controls.row = 0;
  state = timeline.evaluate(controls);
  CHECK(state.current == ss::SceneId::Mirror);
  CHECK(state.index == 24);

  controls.order = 73; controls.row = 0;
  state = timeline.evaluate(controls);
  CHECK(state.current == ss::SceneId::Galaxy);
  CHECK(state.index == 25);
  // Galaxy uses the slow majestic transition speed.
  CHECK(state.transitionSpeed < 0.9f);

  controls.order = 76; controls.row = 0;
  state = timeline.evaluate(controls);
  CHECK(state.current == ss::SceneId::Bloom);
  CHECK(state.index == 26);
  CHECK(state.transitionSpeed > 1.2f);   // Bloom: punchy finale

  // Waveform (27) starts order 1+3*26 = 79, the audio-reactive finale.
  controls.order = 79; controls.row = 0;
  state = timeline.evaluate(controls);
  CHECK(state.current == ss::SceneId::Waveform);
  CHECK(state.index == 27);
  CHECK(state.transitionSpeed > 1.1f);   // snappy

  // Spectrum (28) starts order 1+3*27 = 82, the FFT waterfall finale.
  controls.order = 82; controls.row = 0;
  state = timeline.evaluate(controls);
  CHECK(state.current == ss::SceneId::Spectrum);
  CHECK(state.index == 28);
  CHECK(state.transitionSpeed < 1.1f);   // smooth flow

  // Nebula (29) starts order 1+3*28 = 85, the real-FFT volumetric finale.
  controls.order = 85; controls.row = 0;
  state = timeline.evaluate(controls);
  // startOrderFor / sceneIndexForOrder are the inverse pair the scene-skip
  // hotkey uses: scene i begins at startOrderFor(i), and walking that order back
  // gives scene i.
  CHECK(ss::Timeline::startOrderFor(0) == 0);
  CHECK(ss::Timeline::startOrderFor(1) == 1);     // Plasma is 1 order
  CHECK(ss::Timeline::startOrderFor(29) == 85);   // Nebula
  for (int i = 0; i < ss::Timeline::kSceneCount; i++) {
    const int o = ss::Timeline::startOrderFor(i);
    CHECK(ss::Timeline::sceneIndexForOrder(o) == i);   // round-trip
  }
  // A mid-scene order resolves to its scene (start order + 1 is still the same
  // 3-order chapter).
  CHECK(ss::Timeline::sceneIndexForOrder(86) == 29);   // Nebula spans 85..87
  CHECK(ss::Timeline::sceneIndexForOrder(5) == 2);     // Metaballs spans 4..6
  CHECK(ss::Timeline::sceneIndexForOrder(2) == 1);     // order 2 is still Tunnel (1..3)
  CHECK(state.current == ss::SceneId::Nebula);
  CHECK(state.index == 29);
  CHECK(state.transitionSpeed < 0.9f);   // slow volumetric drift


  // --- Fitted timeline: any realistic module length reaches every chapter, in order ---
  for (int n : {9, 20, 37, 64, 105, 106, 107, 180, 255}) {
    ss::Timeline fit; fit.setSongOrders(n);
    CHECK(fit.startQuarter(0) == 0 && fit.startQuarter(ss::Timeline::kSceneCount) == n * 4);
    int seen = -1; float lastLocal = 0.f;
    for (int o = 0; o < n; ++o) for (int r = 0; r < 64; ++r) {
      ss::MusicalControls c; c.order = o; c.row = r; c.beatPhase = float(r & 3) * .25f;
      const auto s = fit.evaluate(c);
      CHECK(s.index == seen || s.index == seen + 1);
      CHECK(s.index != seen || s.local >= lastLocal);
      if (s.index != seen) CHECK(r % 16 == 0);
      seen = s.index; lastLocal = s.local;
    }
    CHECK(seen == ss::Timeline::kSceneCount - 1);
    for (int i = 0; i < ss::Timeline::kSceneCount; ++i) { const int q = fit.startQuarter(i); CHECK(fit.sceneAt(q / 4, (q % 4) * 16) == i); }
  }

  // --- Beat phase is a ramp inside each row, not four steps ---
  {
    ss::SyncEngine e; float prev = -1.f; double t = 0; int distinct = 0;
    for (int f = 0; f < 27; ++f, t += 1.0 / 60) { ss::TrackerSnapshot s{t, 0, 0, int(t / .12), 6, 125, 1}; const auto c = e.update(s, {}, 1.0 / 60); if (c.beatPhase > prev) ++distinct; prev = c.beatPhase; }
    CHECK(distinct >= 26);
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
