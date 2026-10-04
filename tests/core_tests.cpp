#include "Timeline.hpp"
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

int main() {
  // 30 scenes (Boot dropped). Plasma is the short 1-order opener.
  // 24 core + Mirror + Galaxy + Bloom + Waveform + Spectrum + Nebula (the
  // expansion scenes).
  CHECK(ss::Timeline::kSceneCount == 30);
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

  // Order far beyond clamps to the last scene (now Nebula, the finale).
  controls.order = 200; controls.row = 0;
  state = timeline.evaluate(controls);
  CHECK(state.current == ss::SceneId::Nebula);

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

  // Scene name table covers all 30.
  for (int i = 0; i < 30; i++) {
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

  return 0;
}
