#pragma once
// What each chapter needs besides its fragment shader. Shared by both backends,
// so the simulation and geometry passes cannot drift apart.
#include "Timeline.hpp"
namespace ss {
enum Buf { kVel, kPrs, kDye, kWave, kPVel, kPPos, kState, kPsi, kVol, kOrb, kBufCount };
enum class Sim { None, Flow, Wave, Particles, React, Schrodinger, Pendulum, Ice, Condensate, Spark, Quantum, Orbital };
inline constexpr int kSimH = 256, kDyeH = 512, kParticleSide = 256, kJacobi = 28, kWaveSteps = 4, kStateH = 480, kReactSteps = 10, kPsiSteps = 12, kIceSteps = 9, kSparkSteps = 18, kBoxSteps = 6;
// Variants of shaders/sim.frag; +16 selects the fire model.
inline constexpr int kSimVariants[] = {0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 20, 32, 33, 34, 35, 36, 37};
inline constexpr size_t kSimSlots = 40;

inline Sim simOf(int scene) {
  switch (SceneId(scene)) {
    case SceneId::Fire: case SceneId::Fluid: return Sim::Flow;
    case SceneId::Interference: return Sim::Wave;
    case SceneId::Particles: return Sim::Particles;
    case SceneId::Turing: return Sim::React;
    case SceneId::WaveFunction: return Sim::Schrodinger;
    case SceneId::Pendula: return Sim::Pendulum;
    case SceneId::Dendrite: return Sim::Ice;
    case SceneId::Superfluid: return Sim::Condensate;
    case SceneId::Lichtenberg: return Sim::Spark;
    case SceneId::PilotWave: return Sim::Quantum;
    case SceneId::Eigenstate: return Sim::Orbital;
    default: return Sim::None;
  }
}
inline bool isFloat32(int b) { return b == kPVel || b == kPPos || b == kState || b == kPsi || b == kOrb; }
inline bool isFloat32Pass(int variant) { return (variant >= 6 && variant <= 15) || (variant >= 32 && variant != 34); }   // what those passes write
inline void bufSize(int b, float aspect, int& w, int& h) {
  if (b == kPVel || b == kPPos) { w = h = kParticleSide; return; }
  if (b == kOrb) { w = 2048; h = 4; return; }
  if (b == kPsi || b == kVol) { w = 1280; h = 801; return; }   // 80 slices of 160 x 80, plus a row for the measurement
  h = b == kDye || b == kWave ? kDyeH : kSimH;
  if (b == kWave) h = 384;
  if (b == kState) h = kStateH;
  w = std::clamp(int(std::lround(float(h) * aspect)) & ~1, 16, 4 * h);
}
// Quads drawn by shaders/points.vert on top of the chapter image.
inline int quadsOf(int scene) {
  switch (SceneId(scene)) {
    case SceneId::Particles: case SceneId::PilotWave: return kParticleSide * kParticleSide;
    case SceneId::Prism: return 112 * 64 * 18;   // glass patches x wavelengths
    case SceneId::Galaxy: return 62000;
    case SceneId::Fireworks: return 10 * 1200 * 2;
    case SceneId::Starfield: return 9000;
    case SceneId::Credits: case SceneId::Finale: return 2600;
    case SceneId::MirrorBall: return 22 * 44 * 4 * 2;
    case SceneId::Fire: return 700;
    default: return 0;
  }
}
// run(variant, destination, {sources}) draws one pass and makes the destination current.
template <class Run> void stepSim(int scene, Run&& run) {
  const int f = SceneId(scene) == SceneId::Fire ? 16 : 0;
  switch (simOf(scene)) {
    case Sim::Flow:                       // stable fluids: advect + force, project, carry the dye
      run(0 + f, kVel, {kVel, kDye}); run(1, kPrs, {kVel, kPrs});
      for (int i = 0; i < kJacobi; ++i) run(2, kPrs, {kPrs});
      run(3, kVel, {kVel, kPrs}); run(4 + f, kDye, {kDye, kVel}); break;
    case Sim::Wave: for (int i = 0; i < kWaveSteps; ++i) run(5, kWave, {kWave}); break;
    case Sim::Particles: run(6, kPVel, {kPPos, kPVel}); run(7, kPPos, {kPPos, kPVel}); break;
    case Sim::React: for (int i = 0; i < kReactSteps; ++i) run(8, kState, {kState}); break;
    case Sim::Schrodinger: for (int i = 0; i < kPsiSteps; ++i) { run(9, kState, {kState}); run(10, kState, {kState}); } break;
    case Sim::Ice: for (int i = 0; i < kIceSteps; ++i) run(12, kState, {kState}); break;
    case Sim::Condensate: for (int i = 0; i < kPsiSteps; ++i) { run(13, kState, {kState}); run(14, kState, {kState}); } break;
    case Sim::Spark: for (int i = 0; i < kSparkSteps; ++i) run(15, kState, {kState}); break;
    case Sim::Quantum:
      for (int i = 0; i < kBoxSteps; ++i) {   // particles move every third step, on the current of that moment
        run(32, kPsi, {kPsi, kPPos}); run(33, kPsi, {kPsi});
        if (i == 2) run(35, kPVel, {kPPos, kPVel});
        if (i % 3 == 2) run(36, kPPos, {kPPos, kPsi});
      }
      run(34, kVol, {kPsi, kVol}); break;
    case Sim::Orbital: run(37, kOrb, {kOrb}); break;
    case Sim::Pendulum: run(11, kState, {kState}); break;
    case Sim::None: break;
  }
}
inline bool usesBuf(int scene, int b) {
  switch (simOf(scene)) {
    case Sim::Flow: return b == kVel || b == kPrs || b == kDye;
    case Sim::Wave: return b == kWave;
    case Sim::Particles: return b == kPVel || b == kPPos;
    case Sim::Orbital: return b == kOrb;
    case Sim::Quantum: return b == kPsi || b == kVol || b == kPVel || b == kPPos;
    case Sim::React: case Sim::Schrodinger: case Sim::Pendulum: case Sim::Ice: case Sim::Condensate: case Sim::Spark: return b == kState;
    default: return false;
  }
}
// The buffer scene.frag reads as uSim.
inline int viewOf(int scene) { return usesBuf(scene, kOrb) ? kOrb : usesBuf(scene, kVol) ? kVol : usesBuf(scene, kState) ? kState : simOf(scene) == Sim::Wave ? kWave : kDye; }
// Fixed 60 Hz steps, independent of the display rate.
class SimClock {
public:
  int steps(double dt) { acc_ = std::min(acc_ + dt, 3.0 / 60.0); const int n = int(acc_ * 60.0 + 1e-6); acc_ -= n / 60.0; return n; }
private:
  double acc_{};
};
}
