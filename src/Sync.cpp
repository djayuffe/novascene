#include "Sync.hpp"
namespace ss {
float SyncEngine::decay(float v,double dt,float hz){return v*std::exp(float(-dt)*hz);}
void SyncEngine::trigger(SyncEventType t,float a){switch(t){case SyncEventType::Kick:kick_=std::max(kick_,a);break;case SyncEventType::Snare:snare_=std::max(snare_,a);break;case SyncEventType::Hat:hat_=std::max(hat_,a);break;case SyncEventType::Bass:bass_=std::max(bass_,a);break;case SyncEventType::Melody:melody_=std::max(melody_,a);break;case SyncEventType::Section:drop_=1.f;break;default:break;}}
MusicalControls SyncEngine::update(const TrackerSnapshot&s,double dt){
 kick_=decay(kick_,dt,12);snare_=decay(snare_,dt,10);hat_=decay(hat_,dt,18);bass_=decay(bass_,dt,7);melody_=decay(melody_,dt,5);drop_=decay(drop_,dt,2.5);
 if(first_){prev_=s;first_=false;} else if(s.serial!=prev_.serial){
   if(s.row!=prev_.row){int q=s.row&15;if((s.row&3)==0) kick_=1.f; if(q==4||q==12) snare_=1.f; if((s.row&1)==0) hat_=std::max(hat_,.38f); bass_=std::max(bass_,.35f);}
   if(s.pattern!=prev_.pattern||s.order!=prev_.order) drop_=1.f;
   prev_=s;
 }
 double rowSeconds=2.5*std::max(1,s.speed)/std::max(32,s.tempo); double phase=rowSeconds>0?std::fmod(s.seconds,rowSeconds)/rowSeconds:0;
 MusicalControls c; c.seconds=s.seconds;c.order=s.order;c.pattern=s.pattern;c.row=s.row;c.beatPhase=float(phase);c.beat=std::pow(1.f-c.beatPhase,5.f);c.kick=kick_;c.snare=snare_;c.hat=hat_;c.bass=bass_;c.melody=melody_;c.drop=drop_;c.energy=clamp01(.32f*kick_+.18f*snare_+.12f*hat_+.18f*bass_+.2f*melody_+.2f);return c;
}
}
