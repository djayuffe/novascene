#pragma once
#include "Sync.hpp"
namespace ss {
enum class SceneId:int{
  Plasma,Tunnel,Metaballs,Voxel,Particles,Fractal,Grid,Raymarch,Kaleido,
  Rotozoom,Fire,Interference,VectorStorm,Credits,Finale,
  Starfield,Fluid,Icosahedron,Warp,Prism,Lissajous,Orbits,Datastream,Quantum,
  MirrorBall,Galaxy,Fireworks,Waveform,Spectrum,Nebula,
  Copper,Twister,Blackhole,Cavern,Ocean,Glenz,
  Turing,Hyperbolic,WaveFunction,Hopf,Pendula,Phason,Cell120,Honeycomb,
  Wormhole,Dendrite,Lightspeed,Superfluid,Sol,Lichtenberg,Hydrogen,PilotWave,Eigenstate,Count
};
struct SceneState{
  SceneId current{SceneId::Plasma},previous{SceneId::Plasma};
  int index{};
  float local{},mix{1.f},sectionPulse{};
  float transitionSpeed{1.f};
};
namespace Timeline{
inline constexpr int kSceneCount=int(SceneId::Count);
inline constexpr int kBeatsPerScene=32;     // at least; the cut waits for the next pattern
const char* name(SceneId s);
float transitionSpeed(SceneId s);
SceneState still(int scene,float local);    // a chapter with no transition running
}
// Decides which chapter shows. It counts the rows that were actually played, so seeking or
// changing track never makes the picture jump, and it cuts where the music starts a new pattern.
class Director{
public:
  SceneState update(const TrackerSnapshot&s,float inRow);
  void jump(int scene);
  int scene()const{return cur_;}
private:
  void begin(int scene,const TrackerSnapshot&s);
  int cur_{0},prev_{0},order_{-1},deck_{-1};double last_{},elapsed_{},target_{};bool first_{true},force_{};int want_{};
};
}
