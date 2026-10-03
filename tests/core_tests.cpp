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
  // Timeline: 24 scenes, 3 orders each.
  CHECK(ss::Timeline::kSceneCount == 24);
  CHECK(ss::Timeline::kOrdersPerScene == 3);

  ss::Timeline timeline;
  ss::MusicalControls controls{};

  // Order 0 -> Boot.
  controls.order = 0; controls.row = 0;
  auto state = timeline.evaluate(controls);
  CHECK(state.current == ss::SceneId::Boot);
  CHECK(state.index == 0);

  // Order 6 -> Tunnel (scene 2, orders 6-8).
  controls.order = 6; controls.row = 32;
  state = timeline.evaluate(controls);
  CHECK(state.current == ss::SceneId::Tunnel);
  CHECK(state.index == 2);
  CHECK(state.local > .16f && state.local < .17f);

  // Order 45 -> wraps into clamped range (scene 15 Finale at 45/3=15).
  controls.order = 45; controls.row = 0;
  state = timeline.evaluate(controls);
  CHECK(state.current == ss::SceneId::Finale);
  CHECK(state.index == 15);

  // Order 48 -> first advanced scene (Starfield, index 16).
  controls.order = 48; controls.row = 0;
  state = timeline.evaluate(controls);
  CHECK(state.current == ss::SceneId::Starfield);
  CHECK(state.index == 16);

  // Order 69 -> last scene (Datastream, index 23).
  controls.order = 69; controls.row = 0;
  state = timeline.evaluate(controls);
  CHECK(state.current == ss::SceneId::Datastream);
  CHECK(state.index == 23);

  // Order 72 -> clamped to last scene.
  controls.order = 72; controls.row = 0;
  state = timeline.evaluate(controls);
  CHECK(state.current == ss::SceneId::Datastream);

  // Local progress within a scene: order 50 (50%3=2) row 32 -> (2+0.5)/3 = 0.833.
  controls.order = 50; controls.row = 32;
  state = timeline.evaluate(controls);
  CHECK(state.local > .82f && state.local < .84f);

  // Mix: first scene = 1.0.
  controls.order = 0; controls.row = 16;
  state = timeline.evaluate(controls);
  CHECK(state.mix == 1.0f);

  // Mix: mid-scene of a later scene is ramped (smooth 0..0.075).
  controls.order = 6; controls.row = 63;
  state = timeline.evaluate(controls);
  CHECK(state.mix > 0.99f);

  // Transition speed varies by scene.
  controls.order = 3; controls.row = 0; // Plasma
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

  // Sync: decay — after a kick, with no new impulse, kick falls.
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

  // Scene name table covers all 24.
  for (int i = 0; i < 24; i++) {
    const char* n = ss::Timeline::name(ss::SceneId(i));
    CHECK(n != nullptr && std::string(n).size() > 0);
  }

  return 0;
}
