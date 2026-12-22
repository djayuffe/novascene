#include "Sync.hpp"
namespace ss {
void SyncEngine::trigger(SyncEventType t,float a){switch(t){
  case SyncEventType::Kick:kick_=std::max(kick_,a);break;
  case SyncEventType::Snare:snare_=std::max(snare_,a);break;
  case SyncEventType::Hat:hat_=std::max(hat_,a);break;
  case SyncEventType::Bass:bass_=std::max(bass_,a);break;
  case SyncEventType::Melody:melody_=std::max(melody_,a);break;
  case SyncEventType::Section:drop_=1.f;break;
  default:break;}}
MusicalControls SyncEngine::update(const TrackerSnapshot&s,const AudioImpulse&imp,double dt){
  kick_=decay(kick_,dt,9.f);snare_=decay(snare_,dt,9.f);hat_=decay(hat_,dt,16.f);
  bass_=decay(bass_,dt,6.f);melody_=decay(melody_,dt,4.5f);drop_=decay(drop_,dt,2.4f);
  low_=decay(low_,dt,8.f);mid_=decay(mid_,dt,7.f);high_=decay(high_,dt,12.f);
  low_=std::max(low_,imp.low);mid_=std::max(mid_,imp.mid);high_=std::max(high_,imp.high);
  // Onsets arrive exactly once each, so they are taken whenever they come,
  // not only on the frame where the tracker row happens to change.
  kick_=std::max(kick_,imp.kick);snare_=std::max(snare_,imp.snare);hat_=std::max(hat_,imp.hat);
  bass_=std::max(bass_,imp.bass*0.85f);melody_=std::max(melody_,imp.melody);
  level_+=(clamp01(imp.level)-level_)*float(1.0-std::exp(-dt*3.0));
  if(first_){first_=false;rowStart_=s.seconds;}
  else{
    if(s.pattern!=prev_.pattern||s.order!=prev_.order)drop_=1.f;
    if(s.row!=prev_.row||s.order!=prev_.order||s.seconds<rowStart_)rowStart_=s.seconds;
  }
  prev_=s;
  // Four rows per beat, interpolated inside the row so the phase is a ramp, not four steps.
  const double rowSeconds=2.5*std::max(1,s.speed)/std::max(32,s.tempo);
  const float inRow=std::min(0.999f,clamp01(float((s.seconds-rowStart_)/rowSeconds)));
  MusicalControls c;
  c.seconds=s.seconds;c.order=s.order;c.pattern=s.pattern;c.row=s.row;
  c.beatPhase=(float(s.row&3)+inRow)*0.25f;
  c.beat=std::pow(1.0f-c.beatPhase,6.0f);
  c.kick=kick_;c.snare=snare_;c.hat=hat_;c.bass=bass_;c.melody=melody_;c.drop=drop_;
  c.low=low_;c.mid=mid_;c.high=high_;c.stereo=clamp01(imp.level);
  c.energy=clamp01(0.55f*level_+0.16f*kick_+0.10f*snare_+0.05f*hat_+0.14f*bass_+0.10f*melody_);
  return c;
}
}
