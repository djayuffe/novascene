#include "Timeline.hpp"
namespace ss {
const char* Timeline::name(SceneId s){
  static constexpr const char*n[]= {
    "PLASMA","TUNNEL","METABALLS","VOXEL","PARTICLES","FRACTAL","GRID","RAYMARCH","KALEIDO","ROTOZOOM",
    "FIRE","INTERFERENCE","VECTORSTORM","CREDITS","FINALE",
    "STARFIELD","FLUID","ICOSAHEDRON","WARP","PRISM","LISSAJOUS","ORBITS","DATASTREAM","QUANTUM",
    "MIRROR","GALAXY","BLOOM","WAVEFORM","SPECTRUM","NEBULA"
  };
  return n[std::clamp(int(s),0,int(SceneId::Count)-1)];
}
int Timeline::ordersFor(int sceneIndex){
  // The opener (Plasma) is a short 1-order chapter; every other chapter is 3.
  return sceneIndex==0?1:kOrdersPerScene;
}
int Timeline::startOrderFor(int sceneIndex){
  // Cumulative order at which scene `sceneIndex` begins.
  int o=0;
  for(int k=0;k<std::max(0,sceneIndex);k++) o+=ordersFor(k);
  return o;
}
int Timeline::sceneIndexForOrder(int order){
  // Inverse of startOrderFor: which scene a given order belongs to.
  int count=std::max(1,kSceneCount);
  for(int i=count-1;i>=0;i--){
    if(order>=startOrderFor(i))return i;
  }
  return 0;
}
namespace {
// Cumulative order offsets: scene i begins at startOrder[i].
int startOrder(int i){
  int o=0;
  for(int k=0;k<i;k++) o+=Timeline::ordersFor(k);
  return o;
}
}
SceneState Timeline::evaluate(const MusicalControls&c)const{
  const int count=int(SceneId::Count);
  int idx=0;
  if(c.order>0){
    // Walk the per-scene order lengths to find which scene c.order falls in.
    idx=count-1;
    for(int i=0;i<count;i++){
      if(c.order<startOrder(i)+ordersFor(i)){ idx=i; break; }
    }
  }else{
    // Visual-only fallback: ~17s per chapter.
    idx=std::clamp(int(c.seconds/17.0),0,count-1);
  }
  SceneState s;
  s.index=idx;
  s.section=idx;
  s.current=SceneId(idx);
  s.previous=SceneId(std::max(0,idx-1));
  const int span=ordersFor(idx);
  const int sceneOrder=c.order>0?c.order-startOrder(idx):0;
  const float f=clamp01((float(sceneOrder)+float(c.row)/64.0f)/float(span));
  s.local=clamp01(f);
  s.mix=(idx==0)?1.0f:smooth(0.0f,0.075f,f);
  s.sectionPulse=1.0f-smooth(0.0f,0.20f,f);
  // Faster, punchier wipes for high-energy scenes; slower for calm ones.
  switch(s.current){
    case SceneId::Plasma:
    case SceneId::Particles:
    case SceneId::Fractal:
    case SceneId::Starfield:
    case SceneId::Warp:
    case SceneId::Datastream: s.transitionSpeed=1.35f;break;
    case SceneId::Bloom: s.transitionSpeed=1.35f;break;   // burst finale: punchy
    case SceneId::Waveform: s.transitionSpeed=1.2f;break; // audio-reactive: snappy
    case SceneId::Spectrum: s.transitionSpeed=1.0f;break; // waterfall: smooth flow
    case SceneId::Nebula: s.transitionSpeed=0.85f;break;  // volumetric: slow drift
    case SceneId::Credits:
    case SceneId::Finale: s.transitionSpeed=0.7f;break;
    case SceneId::Galaxy: s.transitionSpeed=0.8f;break;   // slow majestic drift
    default: s.transitionSpeed=1.0f;break;
  }
  return s;
}
}
