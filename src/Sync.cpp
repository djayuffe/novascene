#include "Sync.hpp"
namespace ss {
void SyncEngine::trigger(SyncEventType t,float a){switch(t){
  case SyncEventType::Kick:kick_=std::max(kick_,a);break;
  case SyncEventType::Snare:snare_=std::max(snare_,a);break;
  case SyncEventType::Hat:hat_=std::max(hat_,a);break;
  case SyncEventType::Bass:bass_=std::max(bass_,a);break;
  case SyncEventType::Melody:melody_=std::max(melody_,a);break;
  case SyncEventType::Section:drop_=1.f;break;
  case SyncEventType::Beat:beatClock_=0.0;break;
  default:break;}}
MusicalControls SyncEngine::update(const TrackerSnapshot&s,const AudioImpulse&imp,double dt){
  kick_=decay(kick_,dt,11.f);snare_=decay(snare_,dt,9.f);hat_=decay(hat_,dt,16.f);
  bass_=decay(bass_,dt,6.f);melody_=decay(melody_,dt,4.5f);drop_=decay(drop_,dt,2.4f);
  low_=decay(low_,dt,8.f);mid_=decay(mid_,dt,7.f);high_=decay(high_,dt,12.f);
  low_=std::max(low_,imp.low);mid_=std::max(mid_,imp.mid);high_=std::max(high_,imp.high);
  if(first_){prev_=s;first_=false;beatClock_=0.0;lastBeatRow_=s.row;}
  else if(s.serial!=prev_.serial){
    if(imp.rowChanged){
      if(imp.kick>0.05f)kick_=std::max(kick_,imp.kick);
      if(imp.snare>0.05f)snare_=std::max(snare_,imp.snare);
      if(imp.hat>0.05f)hat_=std::max(hat_,imp.hat);
      bass_=std::max(bass_,imp.bass*0.85f);
      melody_=std::max(melody_,imp.melody);
      const BeatMark m{imp.rowChanged?s.row:0,imp.kick,imp.snare,imp.hat,imp.bass,imp.melody};
      ring_[ringIdx_]=m;ringIdx_=(ringIdx_+1)&15;
    }
    if(s.pattern!=prev_.pattern||s.order!=prev_.order)drop_=1.f;
    if(s.tempo>30&&s.tempo<999)bpm_=double(s.tempo);
    prev_=s;
  }
  const double rowSeconds=2.5*std::max(1,s.speed)/std::max(32,s.tempo);
  double rowPhase=rowSeconds>0?std::fmod(s.seconds,rowSeconds)/rowSeconds:0.0;
  // Beat clock from tracker rows: 4 rows per beat; advance phase from row movement.
  const double beatSeconds=4.0*rowSeconds;
  double beatPhase;
  if(beatSeconds>0.0){
    if(s.row!=lastBeatRow_){
      int fwd=s.row-lastBeatRow_;
      if(fwd<0)fwd+=64;
      beatClock_+=fwd/4.0;
      lastBeatRow_=s.row;
    }
    if(beatClock_<0.0)beatClock_=0.0;
    if(beatClock_>4.0)beatClock_-=4.0;
    beatPhase=std::fmod(beatClock_,1.0);
  }else beatPhase=rowPhase;
  MusicalControls c;
  c.seconds=s.seconds;c.order=s.order;c.pattern=s.pattern;c.row=s.row;
  c.beatPhase=float(beatPhase);
  c.beat=std::pow(1.0f-c.beatPhase,6.0f);
  c.kick=kick_;c.snare=snare_;c.hat=hat_;c.bass=bass_;c.melody=melody_;c.drop=drop_;
  c.low=low_;c.mid=mid_;c.high=high_;
  c.stereo=clamp01(imp.level*0.5f);
  const float noise=0.02f;
  c.energy=clamp01(0.30f*kick_+0.16f*snare_+0.10f*hat_+0.20f*bass_+0.22f*melody_+noise);
  return c;
}
}
