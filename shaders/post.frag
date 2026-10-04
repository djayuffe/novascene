#version 410
in vec2 uv; out vec4 fragColor;
uniform vec2 uResolution; uniform float uTime,uKick,uSnare,uEnergy,uBeat,uQuality,uBass;
uniform sampler2D uScene;
uniform sampler2D uBloom;     // pre-bloomed half-res texture (true multi-pass)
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
  // True multi-pass bloom: the C++ renders the scene to a half-res FLOAT bloom
  // FBO (threshold+downsample), then ping-pongs a separable Gaussian blur a few
  // times to widen the glow. uBloom is that finished, pre-bloomed texture.
  // This is far higher quality (a real isotropic Gaussian, HDR preserved) and
  // cheaper (constant 9 taps/pixel vs 3x8 in-pass taps) than the old in-pass
  // approximation. The bloom is band-driven: the bass broadens it, the kick
  // flares it, and the energy lifts the composite.
  vec3 bl=texture(uBloom,uv0).rgb;
  // Two bloom strengths: a tight core (sampled a touch tighter) + the wide halo
  // (the full blurred texture). This recovers the "progressive" two-scale look
  // the old in-pass bloom had, now from a real blur.
  vec3 blTight=texture(uBloom,uv0+ (uv0-vec2(.5))*0.06).rgb;   // pull-in = tighter
  vec3 bloom=bl*(.5+.6*uKick)+blTight*(.3+.4*uKick);
  bloom*= (0.8+0.4*uEnergy+0.5*uBass);     // bass broadens, energy lifts
  // Anamorphic streak: sample the bloom texture stretched horizontally so bright
  // cores flare left/right (a lens-flare look), warm-tinted, kick-scaled.
  vec3 an=texture(uBloom,uv0+vec2((uv0.x-.5)*.14,(uv0.y-.5)*.02)).rgb;
  c+=bloom;
  c+=an*(.35+.5*uKick)*vec3(1.0,.85,.7);   // warm anamorphic streak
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
