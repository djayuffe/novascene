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
  ss::Timeline timeline;
  ss::MusicalControls controls;
  controls.order = 6;
  controls.row = 32;
  auto state = timeline.evaluate(controls);
  CHECK(state.current == ss::SceneId::Tunnel);
  CHECK(state.local > .16f && state.local < .17f);

  controls.order = 45;
  controls.row = 0;
  state = timeline.evaluate(controls);
  CHECK(state.current == ss::SceneId::Finale);

  ss::SyncEngine sync;
  ss::TrackerSnapshot snapshot{};
  snapshot.tempo = 125;
  snapshot.speed = 6;
  const auto initial = sync.update(snapshot, .016);
  CHECK(initial.beatPhase >= 0.0f && initial.beatPhase <= 1.0f);

  snapshot.row = 4;
  snapshot.serial = 1;
  const auto transient = sync.update(snapshot, .016);
  CHECK(transient.kick > .9f);
  return 0;
}
