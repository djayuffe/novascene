#pragma once
#include "Sync.hpp"
namespace ss {
enum class SceneId:int{Boot,Plasma,Tunnel,Metaballs,Voxel,Particles,Fractal,Grid,Raymarch,Kaleido,Rotozoom,Fire,Interference,VectorStorm,Credits,Finale,Count};
struct SceneState{SceneId current{SceneId::Boot},previous{SceneId::Boot};int index{},section{};float local{},mix{1},sectionPulse{};};
class Timeline{public:SceneState evaluate(const MusicalControls&c)const;static const char* name(SceneId);};
}
