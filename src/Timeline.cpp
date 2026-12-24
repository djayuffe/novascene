#include "Timeline.hpp"
namespace ss {
const char* Timeline::name(SceneId s){
  static constexpr const char*n[]={
    "PLASMA","TUNNEL","METABALLS","VOXEL CITY","PARTICLES","FRACTAL","GRID","RAYMARCH","KALEIDO","ROTOZOOM",
    "FIRE","INTERFERENCE","VECTORSTORM","CREDITS","FINALE",
    "STARFIELD","FLUID","ICOSAHEDRON","WARP","PRISM","LISSAJOUS","ORBITS","DATASTREAM","QUANTUM",
    "MIRROR BALL","GALAXY","FIREWORKS","WAVEFORM","SPECTRUM","NEBULA",
    "COPPER","TWISTER","BLACK HOLE","CAVERN","OCEAN","GLENZ",
    "TURING","HYPERBOLIC","WAVE FUNCTION","HOPF FIBRES","DOUBLE PENDULA","PHASON","120-CELL","HONEYCOMB",
    "WORMHOLE","DENDRITE","LIGHTSPEED","SUPERFLUID","SOL GEOMETRY","LICHTENBERG","HYDROGEN","PILOT WAVE","EIGENSTATE"};
  static_assert(std::size(n)==size_t(SceneId::Count));
  return n[std::clamp(int(s),0,kSceneCount-1)];
}
float Timeline::transitionSpeed(SceneId s){
  switch(s){
    case SceneId::Plasma:case SceneId::Particles:case SceneId::Fractal:case SceneId::Starfield:case SceneId::Warp:
    case SceneId::Datastream:case SceneId::Fireworks:case SceneId::Copper:return 1.35f;
    case SceneId::Waveform:case SceneId::Twister:case SceneId::Glenz:return 1.2f;
    case SceneId::Nebula:case SceneId::Blackhole:case SceneId::Ocean:return 0.85f;
    case SceneId::Galaxy:return 0.8f;
    case SceneId::Credits:case SceneId::Finale:return 0.7f;
    default:return 1.f;
  }
}
SceneState Timeline::still(int i,float local){
  SceneState s;s.index=std::clamp(i,0,kSceneCount-1);s.current=SceneId(s.index);s.previous=SceneId(std::max(0,s.index-1));s.local=local;return s;
}
void Director::jump(int i){want_=((i%Timeline::kSceneCount)+Timeline::kSceneCount)%Timeline::kSceneCount;force_=true;}
void Director::begin(int i,const TrackerSnapshot&s){
  prev_=first_?i:cur_;cur_=i;elapsed_=0.0;
  target_=Timeline::kBeatsPerScene*std::max(1,s.beatRows)+(64-s.row%64)%64;   // up to where a 64-row pattern would end
}
SceneState Director::update(const TrackerSnapshot&s,float inRow){
  const double pos=double(s.rowsPlayed)+double(inRow);const bool same=s.deck==deck_&&!first_;
  if(same){const double d=pos-last_;if(d>0.0&&d<32.0)elapsed_+=d;}
  const bool pattern=!first_&&(s.order!=order_||!same);
  if(first_&&!force_)begin(0,s);
  else if(force_)begin(want_,s);
  else if((pattern&&elapsed_>=target_-20.0)||(elapsed_>=target_+12.0&&s.row%16==0))begin((cur_+1)%Timeline::kSceneCount,s);
  const bool opening=first_;first_=false;force_=false;last_=pos;order_=s.order;deck_=s.deck;
  if(opening)prev_=cur_;
  SceneState o;o.index=cur_;o.current=SceneId(cur_);o.previous=SceneId(prev_);o.local=float(std::min(0.999,elapsed_/target_));
  o.transitionSpeed=Timeline::transitionSpeed(o.current);
  const float beats=float(elapsed_/std::max(1,s.beatRows));
  o.mix=prev_==cur_?1.f:smooth(0.f,2.f/o.transitionSpeed,beats);o.sectionPulse=1.f-smooth(0.f,4.f,beats);
  return o;
}
}
