#pragma once
#include "Sync.hpp"
namespace ss {
enum class SceneId:int{
  Boot,Plasma,Tunnel,Metaballs,Voxel,Particles,Fractal,Grid,Raymarch,Kaleido,
  Rotozoom,Fire,Interference,VectorStorm,Credits,Finale,
  // Advanced chapters (24-scene production):
  Starfield,Fluid,Icosahedron,Warp,Prism,Lissajous,Orbits,Datastream,Count
};
struct SceneState{
  SceneId current{SceneId::Boot},previous{SceneId::Boot};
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
};
}
