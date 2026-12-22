#include "Timeline.hpp"
namespace ss {
const char* Timeline::name(SceneId s){
  static constexpr const char*n[]={
    "PLASMA","TUNNEL","METABALLS","VOXEL CITY","PARTICLES","FRACTAL","GRID","RAYMARCH","KALEIDO","ROTOZOOM",
    "FIRE","INTERFERENCE","VECTORSTORM","CREDITS","FINALE",
    "STARFIELD","FLUID","ICOSAHEDRON","WARP","PRISM","LISSAJOUS","ORBITS","DATASTREAM","QUANTUM",
    "MIRROR BALL","GALAXY","FIREWORKS","WAVEFORM","SPECTRUM","NEBULA",
    "COPPER","TWISTER","BLACK HOLE","CAVERN","OCEAN","GLENZ"};
  static_assert(std::size(n)==size_t(SceneId::Count));
  return n[std::clamp(int(s),0,kSceneCount-1)];
}
int Timeline::ordersFor(int i){return i==0?1:kOrdersPerScene;}
int Timeline::startOrderFor(int i){return i<=0?0:1+(i-1)*kOrdersPerScene;}
int Timeline::sceneIndexForOrder(int o){return o<1?0:std::min(kSceneCount-1,1+(o-1)/kOrdersPerScene);}
void Timeline::setSongOrders(int n){song_=(n*4>=kSceneCount&&n!=kNativeOrders)?n:0;}
int Timeline::startQuarter(int i)const{
  i=std::clamp(i,0,kSceneCount);
  if(!song_)return i==kSceneCount?kNativeOrders*4:startOrderFor(i)*4;
  // Every chapter keeps at least one quarter, the rest is shared by native length.
  const int spare=song_*4-kSceneCount;
  const int native=i==kSceneCount?kNativeOrders:startOrderFor(i);
  return i+int(std::lround(double(spare)*native/kNativeOrders));
}
int Timeline::sceneAt(int order,int row)const{
  const int q=std::max(0,order)*4+std::clamp(row,0,63)/16;
  int i=kSceneCount-1;while(i>0&&q<startQuarter(i))--i;
  return i;
}
SceneState Timeline::evaluate(const MusicalControls&c)const{
  SceneState s;const int i=sceneAt(c.order,c.row);
  const float a=float(startQuarter(i)),z=float(startQuarter(i+1));
  // Row position including the fraction inside the row, so uLocal is a smooth ramp.
  const float sub=std::fmod(c.beatPhase*4.f,1.f);
  const float q=float(c.order)*4.f+(float(std::clamp(c.row,0,63))+sub)/16.f;
  const float f=clamp01((q-a)/(z-a));
  s.index=i;s.current=SceneId(i);s.previous=SceneId(std::max(0,i-1));s.local=f;
  switch(s.current){
    case SceneId::Plasma:case SceneId::Particles:case SceneId::Fractal:case SceneId::Starfield:case SceneId::Warp:
    case SceneId::Datastream:case SceneId::Bloom:case SceneId::Copper:s.transitionSpeed=1.35f;break;
    case SceneId::Waveform:case SceneId::Twister:case SceneId::Glenz:s.transitionSpeed=1.2f;break;
    case SceneId::Nebula:case SceneId::Blackhole:case SceneId::Ocean:s.transitionSpeed=0.85f;break;
    case SceneId::Galaxy:s.transitionSpeed=0.8f;break;
    case SceneId::Credits:case SceneId::Finale:s.transitionSpeed=0.7f;break;
    default:break;
  }
  // Eight rows of transition at speed 1, never more than a third of a short chapter.
  const float len=std::min(0.5f/s.transitionSpeed,(z-a)*0.33f);
  s.mix=i==0?1.f:smooth(0.f,len,q-a);
  s.sectionPulse=1.f-smooth(0.f,std::min(1.f,(z-a)*0.5f),q-a);
  return s;
}
}
