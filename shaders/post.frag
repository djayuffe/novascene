#version 410
in vec2 uv; out vec4 fragColor;
uniform vec2 uResolution; uniform float uTime,uKick,uSnare,uEnergy,uBeat,uQuality;
uniform sampler2D uScene;
#define PI 3.14159265359
float hash21(vec2 p){return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453123);}
vec3 pal2(float t){return .5+.5*cos(6.28318*(vec3(.33,.50,.10)+t*vec3(1.,.9,.7)));}
// Beat pulse: 1 on the beat, decaying through it (matches nova.frag's shape).
float beatPulse(){return exp(-5.5*uBeat);}
// ACES filmic tone map (unbounded input -> [0,1]).
vec3 aces(vec3 x){return clamp((x*(2.51*x+.03))/(x*(2.43*x+.59)+.14),0.,1.);}
void main(){
 vec2 p=(gl_FragCoord.xy*2.-uResolution)/uResolution.y;
 vec2 uv0=gl_FragCoord.xy/uResolution;
 // Chromatic aberration (radial, pulses harder on kick).
 float ca=.0016*length(p)*(1.0+1.5*uKick);
 vec3 c;
 c.r=texture(uScene,uv0+vec2(ca,ca*.5)).r;
 c.g=texture(uScene,uv0).g;
 c.b=texture(uScene,uv0-vec2(ca,ca*.5)).b;
  // HDR bloom: soft-threshold the bright parts, 8-tap diagonal blur. The
  // threshold adapts to the frame's energy (brighter frames bloom a touch less
  // so the frame doesn't wash out on a drop, dimmer frames bloom more so cores
  // still glow) - a gentle dynamic knee.
  vec3 b=vec3(0);
  float thr=.55-.10*uEnergy;                 // adaptive: .55 dim -> .45 bright
  float r=max(uResolution.x,uResolution.y)*.0016;
  for(int i=0;i<8;i++){
   float a=6.28318*float(i)/8.;
   vec2 o=vec2(cos(a),sin(a))*r;
   vec3 s=texture(uScene,uv0+o).rgb;
   s=max(s-vec3(thr),vec3(0.))*1.7;
   b+=s;
  }
  b*=.125;
  // Anamorphic bloom: a wider horizontal streak (a second, elongated pass) so
  // bright cores flare anamorphically left/right (a lens-flare look). Cheaper
  // than a full 2-pass: reuse the same taps along a stretched x offset.
  vec3 an=vec3(0);
  for(int i=0;i<8;i++){
   float a=6.28318*float(i)/8.;
   vec2 o=vec2(cos(a)*r*4.0, sin(a)*r*.6);    // stretched horizontally
   vec3 s=texture(uScene,uv0+o).rgb;
   s=max(s-vec3(thr),vec3(0.))*1.7;
   an+=s;
  }
   an*=.125;
   // Second, WIDER bloom scale: a larger tap radius gives a soft, wide halo
   // (the classic "progressive" bloom's second scale) so cores glow broadly,
   // not just as a tight sparkle. Same adaptive threshold, kick-scaled.
   vec3 bw=vec3(0);
   float rw=r*2.6;                              // wider radius for the halo
   for(int i=0;i<8;i++){
    float a=6.28318*float(i)/8.0+0.39;          // offset so taps don't alias the first scale
    vec2 o=vec2(cos(a),sin(a))*rw;
    vec3 s=texture(uScene,uv0+o).rgb;
    s=max(s-vec3(thr),vec3(0.))*1.7;
    bw+=s;
   }
   bw*=.125;
   c+=b*(.6+.6*uKick);                          // tight sparkle
   c+=bw*(.35+.5*uKick);                        // wide soft halo
   c+=an*(.35+.5*uKick)*vec3(1.0,.85,.7);      // warm anamorphic streak
 // God rays: radial anamorphic streaks from the center, beat-driven.
 vec2 toC=uv0-vec2(.5);
 float rays=0.0;
 for(int i=0;i<5;i++){
  float a=6.28318*float(i)/5.0+uTime*.15;
  vec2 dir=vec2(cos(a),sin(a));
  rays+=exp(-abs(dot(normalize(toC+1e-4),dir))*3.5)*exp(-length(toC)*2.0);
 }
 c+=vec3(.3,.5,.9)*rays*(.05+.12*uEnergy+ .1*uBeat);
 // Lens flare: anamorphic horizontal streak + ghost dots along the axis.
 vec2 fl=toC;
 c+=vec3(.4,.6,1.)*exp(-abs(fl.y)*220.0)*exp(-abs(fl.x)*3.0)*(.1+.3*uKick);
 for(int i=1;i<4;i++){
  float fi=float(i);
  vec2 g=vec2(.5)-fl*fi*.5;
  c+=pal2(uTime*.05+fi*.2)*exp(-120.0*dot(g,g))*(.15+.35*uKick)/fi;
 }
 // Scanlines + subtle CRT modulation
 float sl=1.-.05*smoothstep(.4,.6,fract(gl_FragCoord.y*1.5));
 c*=sl;
 float scan=.985+.015*sin(gl_FragCoord.y*PI);
 c*=scan;
 // Vignette
 float vig=1.-.18*dot(p,p);
 c*=max(.4,vig);
 // Animated film grain (very subtle, flickers with time).
 float grain=(hash21(gl_FragCoord.xy+floor(uTime*60.0))-.5)*.03;
 c+=vec3(grain);
  // ---- HDR handling ----
  // Exposure: a base exposure + a music-reactive lift so the frame brightens
  // on energetic passages (the show "pops" on the drop). Then a soft
  // highlight roll-off BEFORE the ACES tone-map preserves detail in the bright
  // areas (the bloom/glint cores don't just clip to white) - a Reinhard-ish
  // knee that tames the >1.0 HDR peaks while keeping their color.
  float exposure=1.20*(1.0+0.18*uEnergy+0.10*beatPulse());
  vec3 h=c*exposure;
  // Highlight roll-off: compress the >1.0 peaks with a smooth knee at ~1.0.
  h=h*(1.0+0.25*h)/(1.0+0.35*h);   // soft HDR knee (keeps hue, tames clipping)
  // Tone map (ACES) + gentle saturation + gamma.
  c=aces(h);
  c=mix(vec3(dot(c,vec3(.299,.587,.114))),c,1.08);
  c=pow(max(c,vec3(0.)),vec3(.92));
  // Beat flash: a brief white lift on strong beats.
  c+=vec3(1.)*uKick*uBeat*.06;
  fragColor=vec4(c,1);
}
