#pragma once
#include "Sync.hpp"
namespace ss {
enum class SceneId:int{
  // Boot dropped - the show now opens on Plasma. 24 chapters.
  Plasma,Tunnel,Metaballs,Voxel,Particles,Fractal,Grid,Raymarch,Kaleido,
  Rotozoom,Fire,Interference,VectorStorm,Credits,Finale,
  Starfield,Fluid,Icosahedron,Warp,Prism,Lissajous,Orbits,Datastream,Quantum,
   Mirror,Galaxy,Bloom,Waveform,Spectrum,Nebula,Count
};
struct SceneState{
  SceneId current{SceneId::Plasma},previous{SceneId::Plasma};
  int index{},section{};
  float local{},mix{1.f},sectionPulse{};
  float transitionSpeed{1.f}; // per-scene wipe rate
};
class Timeline{
public:
  SceneState evaluate(const MusicalControls&c)const;
  static const char* name(SceneId s);
  static constexpr int kOrdersPerScene=3;
  static constexpr int kSceneCount=int(SceneId::Count);
  // Orders occupied by a scene (Plasma is the short opener).
  static int ordersFor(int sceneIndex);
  // The cumulative order at which scene `sceneIndex` begins (used by the
  // scene-skip hotkey to seek the module straight to a chapter).
  static int startOrderFor(int sceneIndex);
  // The scene index that a given tracker order falls in (the inverse of
  // startOrderFor). Used by the scene-skip hotkey to find the current chapter.
  static int sceneIndexForOrder(int order);
};
}
