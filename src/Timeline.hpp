#pragma once
#include "Sync.hpp"
namespace ss {
enum class SceneId:int{
  Plasma,Tunnel,Metaballs,Voxel,Particles,Fractal,Grid,Raymarch,Kaleido,
  Rotozoom,Fire,Interference,VectorStorm,Credits,Finale,
  Starfield,Fluid,Icosahedron,Warp,Prism,Lissajous,Orbits,Datastream,Quantum,
  Mirror,Galaxy,Bloom,Waveform,Spectrum,Nebula,
  Copper,Twister,Blackhole,Cavern,Ocean,Glenz,Count
};
struct SceneState{
  SceneId current{SceneId::Plasma},previous{SceneId::Plasma};
  int index{};
  float local{},mix{1.f},sectionPulse{};
  float transitionSpeed{1.f};
};
class Timeline{
public:
  static constexpr int kOrdersPerScene=3;
  static constexpr int kSceneCount=int(SceneId::Count);
  static constexpr int kNativeOrders=1+(kSceneCount-1)*kOrdersPerScene;
  // Fit all chapters into a module of n orders, cutting on 16-row boundaries.
  // 0 = native layout (Plasma 1 order, every other chapter 3).
  void setSongOrders(int n);
  SceneState evaluate(const MusicalControls&c)const;
  // Chapter start in quarter orders (16 rows), for the fitted layout.
  int startQuarter(int scene)const;
  int sceneAt(int order,int row)const;
  static const char* name(SceneId s);
  static int ordersFor(int sceneIndex);
  static int startOrderFor(int sceneIndex);
  static int sceneIndexForOrder(int order);
private:
  int song_{0};
};
}
