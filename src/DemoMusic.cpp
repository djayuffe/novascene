#include "DemoMusic.hpp"
namespace ss::demo {
Frame at(double t,double dt){
  Frame f;const long rows=long(t/kRow);
  f.snap={t,int(rows/64),int(rows/64),int(rows%64),6,125,uint64_t(rows)+1};f.snap.rowSeconds=kRow;f.snap.rowStart=double(rows)*kRow;f.snap.rowsPlayed=rows;
  const double beat=t/(4*kRow),bar=beat/4;const float ph=float(beat-std::floor(beat));const int b=int(std::floor(beat))&3;
  auto crossed=[&](double period,double off){return std::floor((t-off)/period)!=std::floor((t-dt-off)/period);};
  AudioImpulse&i=f.imp;
  if(crossed(4*kRow,0)&&(b==0||b==2||(b==3&&(int(bar)&1))))i.kick=1.f;
  if(crossed(8*kRow,4*kRow))i.snare=.85f;
  if(crossed(2*kRow,0))i.hat=.6f;
  const float k=std::exp(-ph*5.f)*(b==1?.35f:1.f),mel=.45f+.25f*std::sin(float(t)*.9f)+.15f*std::sin(float(t)*2.3f);
  i.low=.75f*k;i.bass=.6f*k+.1f;i.mid=mel;i.melody=mel*.8f;i.high=.5f*std::exp(-std::fmod(float(beat)*2.f,1.f)*7.f);i.level=.55f;
  for(int n=0;n<kSpectrumBins;++n){
    const float x=float(n)/63.f,ta=float(t);
    float v=k*std::exp(-x*x*60.f)*.95f+i.high*.7f*std::exp(-(x-.9f)*(x-.9f)*40.f);
    for(int h=0;h<5;++h){const float c=.16f+.15f*float(h)+.05f*std::sin(ta*(.6f+.23f*float(h))+float(h)*2.f);v+=mel*(.95f-.12f*float(h))*std::exp(-(x-c)*(x-c)*900.f)*(.6f+.4f*std::sin(ta*(3.f+float(h))));}
    f.feat.spectrum[n]=clamp01(v+.10f*(1.f-x)*(.6f+.4f*std::sin(ta*7.f+float(n)*1.7f)));
  }
  for(int n=0;n<kWaveSize;++n){const float x=float(n)/float(kWaveSize)*2.f*kPi;f.feat.wave[n]=std::clamp(.55f*k*std::sin(x*2.f)+.30f*mel*std::sin(x*5.f+.3f)+.15f*i.high*std::sin(x*23.f),-1.f,1.f);}
  f.feat.low=i.low;f.feat.mid=i.mid;f.feat.high=i.high;f.feat.level=i.level;f.feat.pan=.25f*std::sin(float(t)*.4f);
  return f;
}
}
