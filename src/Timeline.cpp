#include "Timeline.hpp"
namespace ss {
const char* Timeline::name(SceneId s){static constexpr const char*n[]={"BOOT","PLASMA","TUNNEL","METABALLS","VOXEL","PARTICLES","FRACTAL","GRID","RAYMARCH","KALEIDO","ROTOZOOM","FIRE","INTERFERENCE","VECTORSTORM","CREDITS","FINALE"};return n[std::clamp(int(s),0,int(SceneId::Count)-1)];}
SceneState Timeline::evaluate(const MusicalControls&c)const{const int raw=(c.order>0)?(c.order/3):int(c.seconds/17.0);const int idx=std::clamp(raw,0,int(SceneId::Count)-1);SceneState s;s.index=idx;s.section=raw;s.current=SceneId(idx);s.previous=SceneId(std::max(0,idx-1));const float f=(float(c.order%3)+float(c.row)/64.f)/3.f;s.local=clamp01(f);s.mix=(idx==0)?1.f:smooth(0.f,.075f,f);s.sectionPulse=1.f-smooth(0.f,.20f,f);return s;}
}
