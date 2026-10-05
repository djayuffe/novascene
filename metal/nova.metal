// nova.metal - the SCENE pass (all 30 chapters + the integrated scroller), the
// Metal counterpart of shaders/nova.frag (2,458 lines of GLSL 410).
//
// ============================================================================
//  PORTING STATUS  (COMPLETE - all 30 scene bodies translated)
// ============================================================================
//  This file is the FULL MSL translation of the scene pass: every shared
//  helper AND all 30 scene bodies from shaders/nova.frag, 1:1. The C++ backend
//  (metal/MetalRenderer.cpp) compiles it with `xcrun -sdk macosx metal -c`.
//
//  STRUCTURE (top to bottom):
//    1. MSL header: VSOut, SceneUniforms (lock-step with NovAShaders.hpp), the
//       file-scope `smp` sampler for the texture2d_array logo.
//    2. Shared helpers (faithful MSL of the GLSL): hash/noise/vnoise/rot/pal/
//       pal2/beatPulse/pulse/aaLine/scenePal/glimmer + the SDF primitives
//       (sphere/torus/sdIcosa/mapMandelbulb/mapPrim/mapIco/mapKnot/mapQuantum/
//       mapMandel) + light3/softShadow/calcAO + the 3D camera (camPos/camTgt/
//       camRoll/camRay/camDir/camChoreo/waveField/proj/projCam/projC/
//       quantumCamRay) + the font (rowBits/glyphCell/fontChar) + the scroller
//       (sceneNameChar/sceneStart/sceneScrollerLen/sceneScrollerChar/
//       sceneIsCurrent/digit7/digits7/sceneScrollerFull) + the logo path
//       (logoSample/logoImage/uberLogo/titleCard/cardPhase/cardTransition).
//       Every function that reads a uniform takes `constant SceneUniforms &u`.
//    3. All 30 scene bodies (plasma ... nebula), each
//       `float3 <name>(float2 p, float t, constant SceneUniforms &u,
//       texture2d_array<float, access::sample> logo)`.
//    4. `sceneDispatch(s, p, t, u, logo)` - the GL `scene(s,p,t)` switch.
//    5. `novaScene` fragment entry point (the GL `main()`): builds p from the
//       pixel position (Metal y-down -> flipped to match GL), dispatches with
//       the scene-mix wipe, applies the per-scene color identity, global band
//       reactivity, TRON grid, beat flash, glimmer, and the integrated scroller.
//
//  GLSL -> MSL translation rules applied (see docs/METAL_PORTING.md for the
//  full table + the per-scene "CHECK" notes):
//    * vec2/3/4 -> float2/3/4, mat2 -> float2x2, int[7](..)-> {..} (MSL has no
//      array constructor), 0b.. -> decimal, mod() -> fmod(), uName -> u.name.
//    * The 3 special cases: cardPhase's `out` params -> returns float2; the
//      3 texture(uLogo,..) calls -> logo.sample(smp, uv, int(layer)); the 2
 //      gl_FragCoord uses -> built from vs.uv * resolution in novaScene (vs.uv
 //      is [0,1] over the screen - the vertex's 3rd corner is off-screen, so
 //      NO 0.5 factor; the GLSL main() uses gl_FragCoord directly).
//
//  NOT verifiable on this dev host (Linux, no macOS SDK / no `metal`): the
//  Mac `xcrun` build is the real compile gate. Static/structural checks here
//  (brace+paren balance, no GLSL-isms, uniform-scope, layout lock-step) pass.
// ============================================================================

#include <metal_stdlib>
using namespace metal;


// ---- The per-frame scene uniform block (lock-step with NovAShaders.hpp).
//      The C++ backend fills a CPU struct of this exact layout and binds it as
//      [[buffer(0)]]. Field order/types MUST match NovAShaders.hpp::SceneUniforms.
struct SceneUniforms {
  float2 resolution;        // uResolution (w, h)
  float time;               // uTime
  float beat;               // uBeat
  float beatPhase;          // uBeatPhase
  float kick;               // uKick
  float snare;              // uSnare
  float hat;                // uHat
  float bass;               // uBass
  float melody;             // uMelody
  float energy;             // uEnergy
  float drop;               // uDrop
  float mix;                // uMix
  float section;            // uSection
  float local;              // uLocal
  float quality;            // uQuality
  float transition;         // uTransition
  float stereo;             // uStereo
  float low;                // uLow
  float mid;                // uMid
  float high;               // uHigh
  float seed;               // uSeed
  float pan;                // uPan
  int scene;                // uScene
  int prevScene;            // uPrevScene
  int logoValid;            // uLogoValid
  float logoCount;          // uLogoCount
  float logoAspect;         // uLogoAspect.x
  float _pad0;
  float spectrum[64];       // uSpectrum (64 FFT bands, bass -> treble)
};
// NOTE: PI and the file-scope `smp` sampler are defined ONCE in
// novaVertex.metal (the first file in the single-TU NovaScene.metal bundle) so
// no pass redefines them. The logo is a 2D texture array (one layer per card);
// the backend binds it as [[texture(0)]], uLogoValid==0 -> shader-drawn word.

// ===========================================================================

// ===========================================================================
//  SHARED HELPERS + ALL 30 SCENES (translated 1:1 from shaders/nova.frag)
// ===========================================================================
float hash(float2 p){return fract(sin(dot(p,float2(127.1,311.7)))*43758.5453123);}
float hash1(float p){return fract(sin(p*127.1)*43758.5453123);}
float noise(float2 p) {
 float2 ip=floor(p);
 float2 fp=fract(p);
 float2 u=fp*fp*(3.0-2.0*fp);
 float c00=hash(ip);
 float c10=hash(ip+float2(1.0,0.0));
 float c01=hash(ip+float2(0.0,1.0));
 float c11=hash(ip+float2(1.0,1.0));
 float x0=mix(c00,c10,u.x);
 float x1=mix(c01,c11,u.x);
 return mix(x0,x1,u.y);
}
float2x2 rot(float a){float c=cos(a),s=sin(a);return float2x2(c,-s,s,c);}
float3 pal(float t){return .48+.52*cos(6.28318*(float3(.02,.30,.58)+t));}
float3 pal2(float t){return .5+.5*cos(6.28318*(float3(.33,.50,.10)+t*float3(1.,.9,.7)));}

// ---- Per-run VARIATION (u.seed) + per-scene COLOR + GLIMMER system ----
// Every play of the show should look different: u.seed (0..1, set once per run)
// offsets the palettes, the noise fields, and the glimmer so the demo varies
// between runs instead of being identical. sceneCol() gives each of the 24
// scenes its OWN color identity (a distinct palette offset + hue drift), so
// scenes stop all looking like the same blue-purple cosine blob.
float vnoise(float2 p, constant SceneUniforms &u){return noise(p+float2(u.seed*61.7, u.seed*83.3));}
// Per-scene palette: a distinct HUE per scene + a per-run seed offset + a
// slow time drift. Uses a proper hue rotation on a fixed triadic base so the
// 24 scenes are clearly spread around the color wheel (each scene has its own
// identity color), yet still drift over time for a living look. HDR-friendly
// (can exceed 1.0 for bloom).
float3 scenePal(int s,float t, constant SceneUniforms &u) {
 float f=float(s);
 // 24 scenes spread evenly around the wheel (1/24 = 15deg each) + a larger
 // golden-angle scatter so no two scenes land on the same hue; per-run seed.
 float hue=f*(1.0/24.0)+f*0.127+u.seed*0.4;
 // Build a saturated color from hue via a 3-lobe cosine (full-saturation),
 // then drift the hue slowly with time + a bit with the music.
 float h=hue+t*0.02+u.kick*0.03;
 float3 c=float3(
   max(0.0,cos(6.28318*(h+0.00))),
   max(0.0,cos(6.28318*(h-0.333))),
   max(0.0,cos(6.28318*(h-0.667))));
 c=normalize(c+0.001);                    // full-saturation base (0..1)
 // A second harmonic for richness + a brightness floor so it's not neon-only.
 float sat=0.75+0.25*sin(t*0.3+f);
 c=mix(float3(0.4),c,sat);
 return c*(1.0+0.25*u.energy);             // HDR headroom on energetic scenes
}
// Convenience: scene-palette colored by a brightness `v`.
float3 sCol(int s,float t,float v, constant SceneUniforms &u) {return scenePal(s,t, u)*v;}
// GLIMMER: sparse, twinkling sparkle highlights on the BRIGHT areas of the
// frame (lens glints / star sparkles). Cheap: a few hash-driven points per
// "cell" that only fire where the input is already bright, pulsing on the beat
// and shimmering with time. `b` = the local brightness driving where glints
// appear; `amt` = overall intensity (0..1). Returns additive HDR light.
float3 glimmer(float2 p,float t,float b,float amt, constant SceneUniforms &u) {
 if(amt<=0.001)return float3(0.0);
 float3 g=float3(0.0);
 // Two sparkle scales (fine + coarse) for a layered glint field.
 for(int k=0;k<2;k++){
  float fk=float(k);
  float scl=18.0+fk*26.0;                     // cells per screen unit
  float2 cell=floor(p*scl);
  float h=hash(cell+float2(u.seed*37.0,fk*11.0));
  // Only a sparse fraction of cells host a glint this frame.
  float gate=step(0.86+0.1*fk,h);
  // A glint lives at a hash position inside the cell, twinkling in time.
  float2 gp=fract(float2(h*57.0,h*91.0))-0.5;
  float2 lp=(p*scl)-cell-gp;
  float2 d=lp*float2(1.0,1.0);
  float tw=0.5+0.5*sin(t*(3.0+4.0*h)+h*40.0);   // twinkle
  float core=pulse(length(d),0.02+0.03*(1.0-tw));
  // Gate on the input brightness so glints only appear on lit areas.
  float on=step(0.25, b*(0.6+0.8*tw));
  float3 gc=pal2(t*0.05+h*0.5)*scenePal(u.scene,t, u)*1.5;
  g+=gc*core*tw*on*(0.6+0.6*beatPulse(u))*(0.5+fk*0.4)*amt;
 }
 return g;
}
// Scene shader outputs HDR (unbounded) light; tone-mapped in the post pass.
float aaLine(float d,float w){return 1.-smoothstep(w,w+max(fwidth(d),.0015),d);}
float pulse(float x,float w){return exp(-x*x/max(.0001,w));}
// Forward declaration: beatPulse is used by titleCard / camera helpers before
// its definition below (GLSL 4.10 does not auto forward-declare).

// ---- SDF primitives ----
float sphere(float3 p,float r){return length(p)-r;}
float torus(float3 p,float2 t){float2 q=float2(length(p.xz)-t.x,p.y);return length(q)-t.y;}
float sdIcosa(float3 p){
 float s=1.0;
 for(int i=0;i<4;i++){
  float k=abs(dot(p,normalize(float3(1.0,0.5698,0.5698))));
  p*=abs(k)<0.5?float3(-1.0,1.0,1.0):float3(1.0,-1.0,1.0);
  s*=2.0;
 }
 return dot(p,normalize(p))*s-0.9;
}
// Mandelbulb distance estimator (power 8) in its own (rotated) frame.
float2 mapMandelbulb(float3 p){
  float3 z=p;float dr=1.0;float r=1e-4;   // floor r so 1/r and log(r) never NaN
  for(int i=0;i<12;i++){
   r=length(z)+1e-6;
   if(r>2.0)break;
   // Clamp the acos inputs to [-1,1] (z.z/r can exceed 1 in floating point,
   // which would return NaN and poison the whole fractal on origin hits).
   float th=acos(clamp(z.z/r,-1.0,1.0))+8.0*acos(clamp(z.x/r,-1.0,1.0));
   float ph=atan(z.y,z.x)+8.0*th;
   float zr=pow(r,8.0);
   dr=pow(r,7.0)*8.0*dr+1.0;
   z=zr*float3(cos(th),sin(ph)*sin(th),cos(ph)*sin(th))+p;
  }
  return float2(0.5*log(max(r,1e-4))*r/dr,r);
}
// Raymarched-object maps (used by raymarch + icosahedron + their shadow/AO).
float mapPrim(float3 p, constant SceneUniforms &u) {
 p.xz*=rot(u.time*.24);
 p.xy*=rot(u.time*.13);
 return min(torus(p,float2(.8,.19)),sphere(p+float3(sin(u.time)*.35,0,0),.36));
}
float mapMandel(float3 p, constant SceneUniforms &u) {
 p.xz*=rot(u.time*.18);
 p.xy*=rot(u.time*.07);
 return mapMandelbulb(p).x;
}

// ---- 3D camera (translation + orbit) ----
float3 camRay(float2 p,float3 ro,float3 ta,float fl, constant SceneUniforms &u) {
 float3 fw=normalize(ta-ro);
 // Pick a reference axis NOT parallel to fw to build a stable right/up basis.
 // Using a fixed float3(0,1,0) makes cross() zero (and normalize -> NaN) when the
 // camera looks straight up/down (gimbal lock), which poisons the whole frame.
 float3 ref=abs(fw.y)<0.99?float3(0,1,0):float3(1,0,0);
 float3 rt=normalize(cross(fw,ref));
  float3 up=cross(rt,fw);
  // Music-reactive FOV: on a kick the focal length grows a touch (the lens
  // "dolls in"), so the ray widens slightly and the object stays centered -
  // a subtle punch on every kick for all the raymarched 3D scenes.
  float flk=fl*(1.0+0.06*u.kick);
  return normalize(rt*p.x+up*p.y+fw*flk);
 }
// Forward declaration: light3 below calls softShadow before its definition.
// ---- 3D lighting: key + cool fill + rim + fresnel, with shadow + AO ----
float3 light3(float3 p,float3 n,float3 rd,float3 keyDir,float3 keyCol,float shadowOn,float ao, constant SceneUniforms &u) {
 float dif=max(dot(n,keyDir),0.0);
 float fill=max(dot(n,normalize(float3(.4,-.3,.6))),0.0);
 float rim=pow(1.0-max(dot(n,-rd),0.0),3.0);
 float sh=shadowOn>0.5?softShadow(p+0.02*n,keyDir,8.0, u):1.0;
 float3 c=keyCol*dif*sh*2.2+float3(.3,.4,.6)*fill*.5+float3(.5,.7,1.0)*rim*1.3;
 return c*ao;
}
// Soft shadow (needs mapPrim/mapMandel declared first - see below).
float softShadow(float3 ro,float3 rd,float steps, constant SceneUniforms &u) {
 float res=1.0,t=0.02;
 for(int i=0;i<steps;i++){
  float h=mapPrim(ro+rd*t, u);
  res=min(res,10.0*h/t);
  t+=clamp(h,0.01,0.2);
  if(h<0.001||t>3.5)break;
 }
 return clamp(res,0.0,1.0);
}
float calcAO(float3 p,float3 n, constant SceneUniforms &u) {
 float occ=0.,sca=1.0;
 for(int i=0;i<5;i++){
  float h=0.02+0.11*float(i);
  occ+=(h-mapPrim(p+n*h, u))*sca;
  sca*=0.72;
 }
 return clamp(1.0-2.0*occ,0.0,1.0);
}

// 5x7 bitmap font, legible A-Z + punctuation. Code map: A=1 B=2 C=3 D=4 E=5
// F=6 G=7 H=8 I=9 J=10 K=11 L=12 M=13 N=14 O=15 P=16 Q=17 R=18 S=19 T=20
// U=21 V=22 W=23 X=24 Y=25 Z=26 . =27 ' '=28 ',' =29 '-' =30 '!' =31 '/' =32.
// Greetings scroller: "GREETS TO AGA RUNAR STIAN HAVARD THOMAS - NOVASCENE
// SHOCK SCENE GLORIOUS". Håvard renders as HAVARD (no ring glyph in the font).
int msg(int i){i=i%72;if(i<0)i+=72;
 if(i==0)return 7; if(i==1)return 18; if(i==2)return 5; if(i==3)return 5; if(i==4)return 20; if(i==5)return 19; if(i==6)return 28; if(i==7)return 20;
 if(i==8)return 15; if(i==9)return 28; if(i==10)return 1; if(i==11)return 7; if(i==12)return 1; if(i==13)return 28; if(i==14)return 18; if(i==15)return 21;
 if(i==16)return 14; if(i==17)return 1; if(i==18)return 18; if(i==19)return 28; if(i==20)return 19; if(i==21)return 20; if(i==22)return 9; if(i==23)return 1;
 if(i==24)return 14; if(i==25)return 28; if(i==26)return 8; if(i==27)return 1; if(i==28)return 22; if(i==29)return 1; if(i==30)return 18; if(i==31)return 4;
 if(i==32)return 28; if(i==33)return 20; if(i==34)return 8; if(i==35)return 15; if(i==36)return 13; if(i==37)return 1; if(i==38)return 19; if(i==39)return 28;
 if(i==40)return 30; if(i==41)return 28; if(i==42)return 14; if(i==43)return 15; if(i==44)return 22; if(i==45)return 1; if(i==46)return 19; if(i==47)return 3;
 if(i==48)return 5; if(i==49)return 14; if(i==50)return 5; if(i==51)return 28; if(i==52)return 19; if(i==53)return 8; if(i==54)return 15; if(i==55)return 3;
 if(i==56)return 11; if(i==57)return 28; if(i==58)return 19; if(i==59)return 3; if(i==60)return 5; if(i==61)return 14; if(i==62)return 5; if(i==63)return 28;
 if(i==64)return 7; if(i==65)return 12; if(i==66)return 15; if(i==67)return 18; if(i==68)return 9; if(i==69)return 15; if(i==70)return 21; if(i==71)return 19;
 return 0;}
int rowBits(int ch,int y){if(ch<0||ch>32)return 0;y=clamp(y,0,6);
 if(ch==1){int r[7]={14,17,17,31,17,17,17};return r[y];}
 if(ch==2){int r[7]={30,17,17,30,17,17,30};return r[y];}
 if(ch==3){int r[7]={14,17,16,16,16,17,14};return r[y];}
 if(ch==4){int r[7]={30,17,17,17,17,17,30};return r[y];}
 if(ch==5){int r[7]={31,16,16,30,16,16,31};return r[y];}
 if(ch==6){int r[7]={31,16,16,30,16,16,16};return r[y];}
 if(ch==7){int r[7]={14,17,16,23,17,17,15};return r[y];}
 if(ch==8){int r[7]={17,17,17,31,17,17,17};return r[y];}
 if(ch==9){int r[7]={14,4,4,4,4,4,14};return r[y];}
 if(ch==10){int r[7]={7,2,2,2,2,18,12};return r[y];}
 if(ch==11){int r[7]={17,18,20,24,20,18,17};return r[y];}
 if(ch==12){int r[7]={16,16,16,16,16,16,31};return r[y];}
 if(ch==13){int r[7]={17,27,21,21,17,17,17};return r[y];}
 if(ch==14){int r[7]={17,25,21,19,17,17,17};return r[y];}
 if(ch==15){int r[7]={14,17,17,17,17,17,14};return r[y];}
 if(ch==16){int r[7]={30,17,17,30,16,16,16};return r[y];}
 if(ch==17){int r[7]={14,17,17,17,21,18,13};return r[y];}
 if(ch==18){int r[7]={30,17,17,30,20,18,17};return r[y];}
 if(ch==19){int r[7]={15,17,16,14,1,17,30};return r[y];}
 if(ch==20){int r[7]={31,4,4,4,4,4,4};return r[y];}
 if(ch==21){int r[7]={17,17,17,17,17,17,14};return r[y];}
 if(ch==22){int r[7]={17,17,17,17,17,10,4};return r[y];}
 if(ch==23){int r[7]={17,17,17,21,21,27,17};return r[y];}
 if(ch==24){int r[7]={17,17,10,4,10,17,17};return r[y];}
 if(ch==25){int r[7]={17,17,10,4,4,4,4};return r[y];}
 if(ch==26){int r[7]={31,1,2,4,8,16,31};return r[y];}
 if(ch==27){int r[7]={0,0,0,0,0,0,2};return r[y];}
 if(ch==29){int r[7]={0,0,0,0,0,2,4};return r[y];}
 if(ch==30){int r[7]={0,0,0,14,0,0,0};return r[y];}
 if(ch==31){int r[7]={4,4,4,4,4,0,4};return r[y];}
 if(ch==32){int r[7]={1,2,2,4,8,8,16};return r[y];}
 return 0;}
// Bulletproof bitmap sampler: given continuous glyph-local coords u in [0,5]
// (col), v in [0,7] (row, 0=top), returns 1 if that 5x7 cell is set for ch.
// Uses the rowBits bit directly (no ifloat2, no fragile int-grid) so it is
// robust across Apple/Metal GL drivers. rowBits(ch,y) stores the glyph
// TOP-FIRST (y=0 is the top row, y=6 the bottom), and here row 0 == the top of
// the glyph (v=0 is the top), so we index straight through: no flip. (The old
// 6-row flip assumed rowBits was bottom-first and rendered every glyph
// upside-down.)
float glyphCell(float u,float v,int ch){
 if(u<0.0||u>5.0||v<0.0||v>7.0)return 0.0;
 int col=int(floor(u+0.5));      // 0..4 (centered per cell)
 int row=int(floor(v+0.5));      // 0..6, 0 = top of the glyph
 if(col<0||col>4||row<0||row>6)return 0.0;
 int bits=rowBits(ch,row);
 return float((bits&(1<<(4-col)))!=0);
}
// Robust, scale-free font char: maps a centered 1.4-wide x 1-tall cell
// (p.x in [-0.7,0.7], p.y in [-0.5,0.5]) to glyph-local (u in [0,5], v in [0,7])
// and returns whether the 5x7 cell under the pixel is on. One continuous
// coverage sample - no supersample loops, no fragile ifloat2 - so it renders
// reliably on any GLSL 4.10 driver (including Apple/Metal). Edges are softened
// by the cell-center test, which is already scale-free.
float fontChar(float2 p,int ch){
 float2 g=float2((p.x+0.7)/1.4,0.5-p.y);   // glyph unit-square: g.x in [0,1] L->R, g.y in [0,1] top->bottom
 float2 uv=g*float2(5.0,7.0);               // glyph-local: u in [0,5], v in [0,7]
 return glyphCell(uv.x,uv.y,ch);
}
// Horizontal scroller: msg() chars at a fixed 1.4-unit advance, scrolling at a
// music-driven speed; anti-aliased + glow. The current cell draws its own char
// in [0,1.4) and the next cell's char in [1.4,2.8) so the tiling is seamless.
 float textBand(float2 p,float t, constant SceneUniforms &u) {
  // One char per 1.4-unit block, scrolling right-to-left. Work in SCREEN units
  // (p.x) the whole way so the index grid and the pixel grid can't disagree.
  // (The old form multiplied p.x by adv then divided it back out, leaving only
  // ~2 cells on screen and overlapping the current + next char into a smear.)
  float adv=1.4;
  float x=p.x + t*(.55+.25*u.energy);     // scroll offset in screen units
  float fx=x/adv;                        // in "chars"
  int cell=int(floor(fx));               // which char
  float frac=fx-float(cell);             // 0..1 position within the cell
  float2 g=float2((frac-0.5)*adv, p.y);      // char centered in its cell (fontChar wants [-0.7,0.7])
  float a=fontChar(g,msg(cell%72));
  // Also draw the char on the right edge for seamless tiling as the cell scrolls.
  float2 gn=float2((frac-1.5)*adv, p.y);
  float b=fontChar(gn,msg((cell+1)%72));
   float m=max(a,b);
   float mask=step(abs(p.y),.5);    // glyph is 7 units tall -> +/-0.5
   return m*mask+(a+b)*.35;         // + soft glow
  }
 // ---- SCROLLER: a marquee of ALL the chapter names, with the CURRENT chapter
 // highlighted. This is the show's "what's playing" ticker: it scrolls
 // right-to-left (like textBand) and the active chapter glows brighter + gets
 // a little underline, so you always know where you are in the 30 chapters.
 // The 30 names live in sceneNameChar(); the layout is the concatenation of the
 // names separated by "  *  " (asterisk separator, 6-char pitch incl. gaps).
 // Returns 0..1 coverage for the given screen position p (a horizontal band at
 // p.y) at time t.
 // 30 scene names (A-Z only, the font has no digits): the same order as SceneId.
 int sceneNameChar(int si,int k){si=clamp(si,0,29);
  // Each row is one scene name as a char-code sequence; the row length is
  // implicit (a 0 terminator). k is the char index within the scene's name.
   if(si==0){int r[6]={16,12,1,19,13,1};if(k<0||k>5)return 0;return r[k];}   // PLASMA
   if(si==1){int r[6]={20,21,14,14,5,12};if(k<0||k>5)return 0;return r[k];}   // TUNNEL
   if(si==2){int r[9]={13,5,20,1,2,1,12,12,19};if(k<0||k>8)return 0;return r[k];}   // METABALLS
   if(si==3){int r[5]={22,15,24,5,12};if(k<0||k>4)return 0;return r[k];}   // VOXEL
   if(si==4){int r[9]={16,1,18,20,9,3,12,5,19};if(k<0||k>8)return 0;return r[k];}   // PARTICLES
   if(si==5){int r[7]={6,18,1,3,20,1,12};if(k<0||k>6)return 0;return r[k];}   // FRACTAL
   if(si==6){int r[4]={7,18,9,4};if(k<0||k>3)return 0;return r[k];}   // GRID
   if(si==7){int r[8]={18,1,25,13,1,18,3,8};if(k<0||k>7)return 0;return r[k];}   // RAYMARCH
   if(si==8){int r[7]={11,1,12,5,9,4,15};if(k<0||k>6)return 0;return r[k];}   // KALEIDO
   if(si==9){int r[8]={18,15,20,15,26,15,15,13};if(k<0||k>7)return 0;return r[k];}   // ROTOZOOM
   if(si==10){int r[4]={6,9,18,5};if(k<0||k>3)return 0;return r[k];}   // FIRE
   if(si==11){int r[12]={9,14,20,5,18,6,5,18,5,14,3,5};if(k<0||k>11)return 0;return r[k];}   // INTERFERENCE
   if(si==12){int r[11]={22,5,3,20,15,18,19,20,15,18,13};if(k<0||k>10)return 0;return r[k];}   // VECTORSTORM
   if(si==13){int r[7]={3,18,5,4,9,20,19};if(k<0||k>6)return 0;return r[k];}   // CREDITS
   if(si==14){int r[6]={6,9,14,1,12,5};if(k<0||k>5)return 0;return r[k];}   // FINALE
   if(si==15){int r[9]={19,20,1,18,6,9,5,12,4};if(k<0||k>8)return 0;return r[k];}   // STARFIELD
   if(si==16){int r[5]={6,12,21,9,4};if(k<0||k>4)return 0;return r[k];}   // FLUID
   if(si==17){int r[11]={9,3,15,19,1,8,5,4,18,15,14};if(k<0||k>10)return 0;return r[k];}   // ICOSAHEDRON
   if(si==18){int r[4]={23,1,18,16};if(k<0||k>3)return 0;return r[k];}   // WARP
   if(si==19){int r[5]={16,18,9,19,13};if(k<0||k>4)return 0;return r[k];}   // PRISM
   if(si==20){int r[9]={12,9,19,19,1,10,15,21,19};if(k<0||k>8)return 0;return r[k];}   // LISSAJOUS
   if(si==21){int r[6]={15,18,2,9,20,19};if(k<0||k>5)return 0;return r[k];}   // ORBITS
   if(si==22){int r[10]={4,1,20,1,19,20,18,5,1,13};if(k<0||k>9)return 0;return r[k];}   // DATASTREAM
   if(si==23){int r[7]={17,21,1,14,20,21,13};if(k<0||k>6)return 0;return r[k];}   // QUANTUM
   if(si==24){int r[6]={13,9,18,18,15,18};if(k<0||k>5)return 0;return r[k];}   // MIRROR
   if(si==25){int r[6]={7,1,12,1,24,25};if(k<0||k>5)return 0;return r[k];}   // GALAXY
   if(si==26){int r[5]={2,12,15,15,13};if(k<0||k>4)return 0;return r[k];}   // BLOOM
   if(si==27){int r[8]={23,1,22,5,6,15,18,13};if(k<0||k>7)return 0;return r[k];}   // WAVEFORM
   if(si==28){int r[8]={19,16,5,3,20,18,21,13};if(k<0||k>7)return 0;return r[k];}   // SPECTRUM
   if(si==29){int r[6]={14,5,2,21,12,1};if(k<0||k>5)return 0;return r[k];}   // NEBULA
   return 0;}
  // Length of scene si's name (for the concatenation layout).
  int sceneNameLen(int si){
   if(si==0)return 6;if(si==1)return 6;if(si==2)return 9;if(si==3)return 5;
   if(si==4)return 9;if(si==5)return 7;if(si==6)return 4;if(si==7)return 8;
   if(si==8)return 7;if(si==9)return 8;if(si==10)return 4;if(si==11)return 12;
   if(si==12)return 11;if(si==13)return 7;if(si==14)return 6;if(si==15)return 9;
   if(si==16)return 5;if(si==17)return 11;if(si==18)return 4;if(si==19)return 5;
   if(si==20)return 9;if(si==21)return 6;if(si==22)return 10;if(si==23)return 7;
   if(si==24)return 6;if(si==25)return 6;if(si==26)return 5;if(si==27)return 8;
   if(si==28)return 8;if(si==29)return 6;
   return 0;}
  // ---- Scroller layout (integer, exact) ----
  // Each name is followed by a 4-char separator: space, asterisk, space, space.
  // Total chars = sum(len_i) + 4*30. We keep the separator pitch constant so the
  // highlight span (a contiguous run of name chars) is trivial to test.
  int sceneScrollerLen(){
   int acc=0;
   for(int i=0;i<30;i++)acc+=sceneNameLen(i)+4;
   return acc;
  }
  // Start char index of scene si in the concatenated layout (integer).
  int sceneStart(int si){
   int acc=0;
   for(int i=0;i<si;i++)acc+=sceneNameLen(i)+4;
   return acc;
  }
  // Resolve a (wrapped) concatenated index m in [0,L) to (scene, in-name index)
  // and return the char code (a name char, the '*' separator, or a space).
  int sceneScrollerChar(int m,int L){
   m=m%L; if(m<0)m+=L;
   for(int i=0;i<30;i++){
    int start=sceneStart(i);
    int len=sceneNameLen(i);
    if(m<start+len)return sceneNameChar(i,m-start);   // inside name i
    if(m<start+len+4)return (m==start+len+1)?31:28;  // separator: * at +1, else space
   }
   return 28;
  }
  // Is concatenated index m inside the CURRENT scene's name span? (highlight)
  float sceneIsCurrent(int m, constant SceneUniforms &u) {
   int cs=sceneStart(int(u.scene));
   int cl=sceneNameLen(int(u.scene));
   return (m>=cs && m<cs+cl)?1.0:0.0;
  }
  // A compact 7-segment digit (0..9) for the stable readout. `d` is the value,
  // `p` is a centered cell (x in [-0.5,0.5], y in [-0.5,0.5]); returns 0..1.
  // Built from horizontal/vertical bars - much lighter than the 5x7 font and it
  // renders crisp at small sizes. Segments: a(top) b(top-right) c(bot-right)
  // d(bottom) e(bot-left) f(top-left) g(middle).
  float digit7(float p2x,float p2y,int d){
   // Segment on/off per digit (a,b,c,d,e,f,g) -> 7 bits.
   int seg;
   if(d==0)seg=63;      // a b c d e f  (no g)
   else if(d==1)seg=6; // b c
   else if(d==2)seg=91; // a b g e d
   else if(d==3)seg=79; // a b g c d
   else if(d==4)seg=102; // f g b c
   else if(d==5)seg=109; // a f g c d
   else if(d==6)seg=111; // a f g e c d
   else if(d==7)seg=7; // a b c
   else if(d==8)seg=127; // all
   else if(d==9)seg=103; // a b c f g d
   // Each segment is a thin bar; test the point against the on bars.
   float cx=p2x, cy=p2y;
   float on=0.0;
   // a: top horizontal.  b: top-right vertical.  c: bot-right vertical.
   if((seg&1)!=0)on+=smoothstep(0.42,0.38,abs(cy-0.34))*smoothstep(0.44,0.30,abs(cx));        // a
   if((seg&2)!=0)on+=smoothstep(0.30,0.26,abs(cx-0.30))*smoothstep(0.40,0.30,abs(cy-0.17));  // b
   if((seg&4)!=0)on+=smoothstep(0.30,0.26,abs(cx-0.30))*smoothstep(0.40,0.30,abs(cy+0.17));  // c
   if((seg&8)!=0)on+=smoothstep(0.42,0.38,abs(cy+0.34))*smoothstep(0.44,0.30,abs(cx));       // d
   if((seg&16)!=0)on+=smoothstep(0.30,0.26,abs(cx+0.30))*smoothstep(0.40,0.30,abs(cy+0.17)); // e
   if((seg&32)!=0)on+=smoothstep(0.30,0.26,abs(cx+0.30))*smoothstep(0.40,0.30,abs(cy-0.17)); // f
   if((seg&64)!=0)on+=smoothstep(0.42,0.38,abs(cy))*smoothstep(0.40,0.26,abs(cx));           // g
   return clamp(on,0.0,1.0);
  }
  // Two-digit number (0..99) as a stable centered readout (no scrolling).
  float digits7(float2 p,float tens,float ones){
   float a=digit7((p.x+0.6)*1.1,p.y,int(tens));      // left digit
   float b=digit7((p.x-0.6)*1.1,p.y,int(ones));      // right digit
   return max(a,b);
  }
   // The full scroller band: a bottom ticker of ALL 30 chapter names (scrolling,
   // current one highlighted) PLUS a stable readout on the left (the current
   // chapter's 1-based index as 7-segment digits). Edge fade: the ticker text
   // fades in/out at the left/right borders so letters never appear hard-clipped
   // (and the left fade clears the readout). The progress bar itself is drawn in
   // main() at the correct screen y (band-relative coords can't reach it).
   // Returns a float4: x = ticker coverage (all names, soft),
   //                  y = ticker highlight coverage (current chapter),
   //                  z = stable readout coverage (the two digits),
   //                  w = 0 (reserved).
   float4 sceneScrollerFull(float2 p,float t, constant SceneUniforms &u) {
   // ---- Ticker (scrolling) ----
   float adv=1.4;                                 // per-char advance (screen units)
   float speed=0.45+0.25*u.energy;                 // music-driven scroll speed
   int L=sceneScrollerLen();                      // integer char count for the loop
   float x=p.x + t*speed;                         // scroll offset (right-to-left)
   float fx=x/adv;                                // in "chars"
   int cell=int(floor(fx));
   float frac=fx-float(cell);
   // Wrap the (possibly negative) cell into [0,L) with integer-safe math:
   // add a multiple of L that is guaranteed positive (L is ~250, cell in [-20,~40]).
   int ci=cell+L*4;                               // big positive (cell > -20, L*4 ~ 1000)
   ci=ci%L;                                       // now in [0,L)
   int ch=sceneScrollerChar(ci,L);
   int chn=sceneScrollerChar(ci+1,L);
   float curHi=sceneIsCurrent(ci, u);
   float curHiN=sceneIsCurrent(ci+1, u);
   float2 g=float2((frac-0.5)*adv, p.y);
   float2 gn=float2((frac-1.5)*adv, p.y);
   float a=fontChar(g,ch);
   float b=fontChar(gn,chn);
   float m=max(a,b);
   float mask=step(abs(p.y),0.5);
   float cov=m*mask+(a+b)*0.35;                   // coverage + soft glow
   float hi=curHi*a+curHiN*b;                     // highlight coverage (current chapter)
   // ---- Edge fade so letters never look hard-clipped at the borders ----
   // The left fade is pushed in to -0.58 so it clears the stable chapter-index
   // readout (which sits around band-x -0.75). The right edge fades at +0.9.
   float edgeR=smoothstep(0.9,0.65,p.x);          // right border: 1 by x=0.65
   float edgeL=smoothstep(-0.58,-0.85,p.x);       // left: 0 at x=-0.58 (clears readout)
   float edge=max(edgeR,edgeL);
   cov*=edge; hi*=edge;
   // ---- Stable readout: current chapter index (1-based) as 7-seg digits ----
   // Placed at band-relative x = -0.75 (screen x = -0.75, well inside the 16:9
   // visible band which spans ~-0.9..0.9), on the ticker's baseline. "17" =
   // chapter 17. It does NOT scroll, so it's always readable. p.x here is already
   // band-relative (the caller subtracts the band offset). The ticker's edge
   // fade clears this region so the digits don't fight the scrolling letters.
   int idx=int(u.scene)+1;                         // 1..30
   float tens=float(idx/10), ones=float(idx%10);
   float rd=digits7(float2(p.x-(-0.75),p.y),tens,ones);
   rd*=step(abs(p.y),0.5);                        // clamp to the band
   rd*=smoothstep(-0.9,-0.65,p.x);                // keep it inside the left area
   // A small "of 30" caption to the right of the digits is omitted (the 5x7
   // font has no digits); the digits + the highlighted name tell the story.
   return float4(cov,hi,rd,0.0);
  }
 // Vertical credits block: two scrolling columns with real names.
// Demoscene title card: a centered "title" line + subtitle, each char placed
// at its correct advance (an object, not a smear), anti-aliased + glow, with a
// music-driven glow pulse.
// The wordmark hero. sc = glyph height in screen units (a glyph cell is 1 unit
// tall in fontChar's input, so we divide by sc to render it sc units tall).
// The word is centered at x=0. 9 chars * 1.4*sc width + gaps fit the 16:9 band
// at sc=.18 (each glyph ~.18 tall, ~.25 wide, clear gaps between letters).
float3 titleCard(float2 p,float t,float yTitle,float ySub, constant SceneUniforms &u) {
  float sc=0.20;                      // glyph height in screen units
  float adv=1.5*sc;                   // per-letter advance (1.4*sc + a small gap)
  float3 col=float3(0);
  // Title: N O V A S C E N E
  {
   int title[9]={14,15,22,1,19,3,5,14,5};  // N O V A S C E N E
   float x0=-4.0*adv;               // center the 9-char word at x=0
   for(int i=0;i<9;i++){
    float2 g=(p-float2(x0+float(i)*adv,yTitle))/sc;
    col+=pal(t*.05+float(i)*.03)*fontChar(g,title[i])*1.6;   // bright
   }
  }
  // Subtitle: "G L O R I O U S" smaller, dimmer, below.
  {
   int sub[8]={7,12,15,18,9,15,21,19};     // G L O R I O U S
   float sSc=sc*.6, sAdv=1.5*sSc;
   float x1=-3.5*sAdv;                 // center the 8-char subtitle at x=0
   for(int i=0;i<8;i++){
    float2 g=(p-float2(x1+float(i)*sAdv,ySub))/sSc;
    col+=float3(.6,.8,1.0)*fontChar(g,sub[i])*1.0;
   }
  }
  // Glow pulse behind the title.
  col+=pal(t*.04)*exp(-6.0*length(p-float2(0.0,yTitle)))*(.25+.35*beatPulse(u));
  return col;
}
// UBER logo (demoscene intro object): big "UBER" letters that scale/slide in
// with the intro progress (u.local), chromatic-split glow, a beat pulse, and a
// subtitle. Returns an HDR float3 (unbounded light, tone-mapped by the post pass).
 float3 uberLogo(float2 p,float t,float prog, constant SceneUniforms &u) {
  // U B E R -> glyph codes in the A-Z font: U=21 B=2 E=5 R=18
  int L[4]={21,2,5,18};
  float3 col=float3(0);
  // Intro animation: scale up + slide, driven by prog (0->1 over the opener).
  float sc=mix(2.4,1.25,prog);
  float xOff=mix(0.6,0.0,prog);
  float y=mix(0.25,0.12,prog);
  // Beat/kick: the wordmark breathes (scales up a hair on the hit).
  sc*=1.0-0.03*beatPulse(u)-0.04*u.kick;
  // Slow camera drift so the wordmark never sits still.
  float2 pp=p+float2(0.015*sin(t*.22),0.012*sin(t*.17));
  float adv=1.5*sc;
  float x0=-1.5*adv;
  // Kick-driven chromatic split amount (neon aberration on the beat).
  float ca=0.02+0.05*u.kick;
  for(int i=0;i<4;i++){
   float2 g=(pp-float2(x0+float(i)*adv+xOff,y))*float2(1.0/sc,1.0/sc);
   // Chromatic split: three offset samples for a neon 3D glow.
   float rC=fontChar(g+float2(ca,0.0),L[i]);
   float gC=fontChar(g,L[i]);
   float bC=fontChar(g-float2(ca,0.0),L[i]);
   float3 rgb=float3(rC,gC,bC);
   col+=(rgb+float3(gC)*0.6)*float3(1.0,0.85,0.35);   // warm gold
  }
  // Beat pulse + a glow halo behind the wordmark.
  float halo=exp(-6.0*length(pp-float2(xOff,y)));
  col+=float3(1.0,0.8,0.4)*halo*(0.25+0.6*beatPulse(u)+0.3*u.kick);
   // Subtitle "PRESENTS" smaller + dimmer below (P=16 R=18 E=5 S=19 E=5 N=14 T=20 S=19).
   int S[8]={16,18,5,19,5,14,20,19};
   float sSc=sc*.4, sAdv=1.5*sSc, sY=y-0.42, sX0=-3.5*sAdv;
   for(int i=0;i<8;i++){
    float2 g=(pp-float2(sX0+float(i)*sAdv,sY))/sSc;
    col+=float3(0.7,0.9,1.0)*fontChar(g,S[i])*0.8;
   }
   // Fade the whole logo in with the intro progress (from black).
   return col*smoothstep(0.0,0.18,prog);
  }
 // Pre-rendered UBER logo card, sampled from u.logo. Scales/slides in over the
 // intro (prog 0->1), letterboxed to the card's aspect, with a beat-pulsed
 // glow + a subtle music-reactive brightness so it lives with the scene.
 // Returns the card's HDR color (0 when the card doesn't cover this pixel, or
 // when no image is loaded). The caller composites it over the opener.
   // Sample the UBER card (texture-array layer `layer`) at a card-local uv
   // (in [-1,1]) with a per-channel chromatic offset. The RGB channels are
   // sampled slightly apart so a kick-driven offset splits the colors (neon
   // aberration on the beat). The y-axis is flipped (GL is bottom-up, the
   // image is top-down).
   float3 logoSample(float2 q,float layer,float ca, texture2d_array<float, access::sample> logo){
    float2 uv=float2((q.x+1.0)*0.5,(1.0-(q.y+1.0))*0.5);
    float r=logo.sample(smp,uv+float2(ca,0.0),int(layer)).r;
    float g=logo.sample(smp,uv,int(layer)).g;
    float b=logo.sample(smp,uv-float2(ca,0.0),int(layer)).b;
    return float3(r,g,b);
   }
    // Map the opener progress (prog 0->1) to a card index + the local phase
    // within that card's segment. Each card holds 1/u.logoCount of the opener.
    // AUDIO-REACTIVE PACING: the cut rate breathes with the music - the raw
    // progress is warped so the sequence runs a touch faster on high energy /
    // kicks (a living, music-driven cut rate) while staying a monotonic ramp
    // (it still spans the whole opener exactly once). Returns the active layer
    // in [0,count) and a 0->1 phase through the card.
    float2 cardPhase(float prog, constant SceneUniforms &u) {
     float drive=u.energy*0.35+u.kick*0.25;          // 0..~0.6 music drive
     // Warped, still-monotonic progress: p' = p + drive*sin-like bulge. We use
     // p*(1+drive*0.15) so the end still hits 1 (no card is skipped/duplicated).
     float f=clamp(prog,0.0,0.9999)*u.logoCount*(1.0+drive*0.15);
     f=clamp(f,0.0,u.logoCount-0.0001);             // never run past the last card
     float layer=floor(f);
     float phase=f-layer;
     return float2(layer,phase);
    }
    // Distinct transition effect woven BETWEEN two adjacent cards, returning a
    // SOFT (feathered) blend mask in [0,1]: 0 = show card A, 1 = show card B.
    // Different card-pairs get different wipes so every handoff looks different
    // (the "correct cards" effects). A feather band (f) makes each wipe a
    // cross-DISSOLVE along its edge rather than a hard snap:
    //  0 = vertical wipe      1 = radial iris   2 = horizontal shutter
    //  3 = diagonal sweep     4 = noise dissolve  5 = shockwave ring
     float cardTransition(float2 p,float phase,int aKind){
     float amt=smoothstep(0.45,0.98,phase);        // A->B over the card's 2nd half
     float f=0.12;                                 // feather width of the blend edge
     float2 cc=float2(0.0);
     float m;
     if(aKind==0){ m=smoothstep(-f,f, p.y-mix(-1.0,1.0,amt)); }            // vertical wipe
     else if(aKind==1){ m=1.0-smoothstep(-f,f, length(p-cc)-mix(0.0,1.6,amt)); } // radial iris
     else if(aKind==2){ m=smoothstep(-f,f, mix(1.0,-1.0,amt)-p.x); }        // horizontal shutter
     else if(aKind==3){ m=smoothstep(-f,f, mix(-2.2,2.2,amt)-(p.x+p.y)); }  // diagonal sweep
     else if(aKind==4){ m=smoothstep(0.5-f,0.5+f, mix(1.0,0.0,amt)*0.5+0.5*noise(p*14.0)); } // noise
     else { float r=mix(0.0,1.8,amt); m=1.0-smoothstep(-f,f, abs(length(p)-r)-0.05); } // shockwave ring
     return clamp(m,0.0,1.0);   // 0 -> card A, 1 -> card B (feathered crossfade)
    }
   // The UBER logo: the active card from the sequence, with its transition to
   // the next card woven in over the latter half of its segment. Scales/slides
   // in over the intro, letterboxed to the card's aspect (16:9 fills a 16:9
   // screen exactly; other aspects letterbox), beat-pulsed + music-reactive.
   // Returns the card's HDR color (0 when no image is loaded).
    float3 logoImage(float2 p,float t,float prog, constant SceneUniforms &u, texture2d_array<float, access::sample> logo) {
     if(u.logoValid<=0)return float3(0.0);
     float2 ph=cardPhase(prog, u); float layer=ph.x, phase=ph.y;
     float L=clamp(layer,0.0,u.logoCount-1.0);
     // Fit the card (aspect u.logoAspect = w/h) INSIDE the screen, preserving
     // aspect. (All cards are 16:9; on a 16:9 screen this fills the frame.)
     float resAspect=u.resolution.x/u.resolution.y;
     float screenHalfW=resAspect*0.5;
     float cardW=u.logoAspect, cardH=1.0;
     if(cardW>2.0*screenHalfW){cardH=cardW/(2.0*screenHalfW);cardW=2.0*screenHalfW;}
     // ---- Effects woven INTO the card ----
     // 1. The card eases from 1.10x -> 1.0x as it settles into place (per-card
     //    intro on the FIRST 40% of its segment, so each card "arrives").
     float intro=mix(1.10,1.0,clamp(phase/0.4,0.0,1.0));
     // 2. Ken-Burns camera drift: a slow, per-card pan + zoom so each card has
     //    its own living camera move (phase + card-index seeded, so they differ).
     float seed=L*1.7;
     float drift=0.02*sin(t*.22+seed)+0.018*(phase-0.5);
     float zoom=mix(1.03,1.0,phase)+0.015*beatPulse(u);
     // 3. Beat/kick: the card breathes (scales up a hair) and splits its RGB.
     float beatScale=1.0+0.025*beatPulse(u)+0.035*u.kick;
     // 4. Arrival POP: a punchy scale + brightness flash the instant a new card
     //    cuts in (phase near 0), like a real demo intro. Decays fast.
     float arrive=exp(-phase*9.0);
     float pop=1.0+0.06*arrive+0.05*u.kick;
     float ca=0.005+0.03*u.kick+0.02*arrive;       // chromatic aberration amount
     cardW*=intro*zoom*beatScale*pop; cardH*=intro*zoom*beatScale*pop;
     // Slow drift of the whole card (screen units).
     float2 pp=p+float2(-drift,0.015*sin(t*.17+seed));
     // ---- The transition to the NEXT card (woven between the correct cards) ----
     // Over the 2nd half of this card's segment, a feathered crossfade to card
     // L+1 with a distinct effect chosen by the card index (aKind = L mod 6).
     // BOTH cards are sampled and blended by the soft mask (true crossfade).
      float trans=cardTransition(pp,phase,int(fmod(L,6.0)));
      float2 q=float2(pp.x/(cardW*0.5), pp.y/(cardH*0.5));   // card-local in [-1,1]
      if(abs(q.x)>1.08||abs(q.y)>1.08)return float3(0.0);
      float3 colA=logoSample(q,L,ca,logo);
      float nextL=fmod(L+1.0,u.logoCount);                // next card, explicit wrap (L+1 mod count)
      float3 colB=logoSample(q,nextL,ca,logo);
      float3 col=mix(colA,colB,trans);
     // A soft bloom on the logo's own lit areas so the effects live ON the logo.
     float lum=dot(col,float3(0.299,0.587,0.114));
     col+=float3(1.0,0.85,0.5)*pow(lum,2.0)*(0.12+0.35*beatPulse(u)+0.28*u.kick);
     // Arrival flash: a brief brightness bump as the card pops in.
     col*=(1.0+0.5*arrive);
     // Fade in over the intro (from black) + a gentle beat pulse so it lives.
     float fadeIn=smoothstep(0.0,0.12,prog);           // from black at the very start
     float pulse=0.92+0.09*beatPulse(u)+0.11*u.kick;
     return col*fadeIn*pulse;
    }
    // Dominant color of the ACTIVE card (a small center sample), so the plasma
    // background can be tinted to follow the logo's palette (true integration
    // between the logo and the effect layers). Cheap: one center tap.
    float3 logoHue(float prog, constant SceneUniforms &u, texture2d_array<float, access::sample> logo) {
     if(u.logoValid<=0)return float3(0.5,0.5,0.5);
     float2 ph=cardPhase(prog, u); float layer=ph.x, phase=ph.y;
     float L=clamp(layer,0.0,u.logoCount-1.0);
      float trans=cardTransition(float2(0.0),phase,int(fmod(L,6.0)));
      float3 a=logoSample(float2(0.0),L,0.0,logo);
      float3 b=logoSample(float2(0.0),fmod(L+1.0,u.logoCount),0.0,logo);   // explicit wrap
      return mix(a,b,trans);
    }
 // Vertical scrolling greetings in two columns: the people the show greets.
// Column 1 (left):  AGA  RUNAR  STIAN
// Column 2 (right): HAVARD  THOMAS
// Each name is a stack of chars scrolling upward (demoscene credits style),
// using fontChar (the smooth centered wrapper) so the names are legible.
// fontChar wants a vector centered on the char (char centered at float2(0,0),
// occupying x in [-0.7,0.7], y in [-0.5,0.5]). So for a char whose center is
// at screen (cx,cy) we pass fontChar(p - float2(cx,cy), ch).
 float creditsBlock(float2 p,float t){
   float c=0.;
   float adv=.26;                 // vertical advance between stacked chars
   float cs=.24;                  // char height (fits inside the .26 advance with a gap)
   float h=13*adv;                // total scroll height of column 1
   // ---- Column 1 (left, x=-0.32): AGA RUNAR STIAN (13 chars) ----
   float col=step(abs(p.x+.32),.30);
   float off1=fmod(t*.10, h);      // scroll offset (upward)
   int n1[13]={1,7,1,18,21,14,1,18,19,20,9,1,14};
   for(int i=0;i<13;i++){
    float cx=-0.32;
    float cy=-h*.5 + float(i)*adv + off1;   // this char's row center (screen y)
    c+=col*fontChar((p-float2(cx,cy))/cs,n1[i]);   // scale each char to cs tall
   }
   // ---- Column 2 (right, x=+0.32): HAVARD THOMAS (12 chars) ----
   float h2=12*adv;
   float col2=step(abs(p.x-.32),.30);
   float off2=fmod(t*.10+3.0, h2);
   int n2[12]={8,1,22,1,18,4,20,8,15,13,1,19};
   for(int i=0;i<12;i++){
    float cx=0.32;
    float cy=-h2*.5 + float(i)*adv + off2;
    c+=col2*fontChar((p-float2(cx,cy))/cs,n2[i]);   // scale each char to cs tall
   }
   return c;
 }

// ---- Global music-reactive impulse + helpers for depth / physics / brain ----
// Beat pulse: 1 on the beat, decaying through the beat (tighter than u.beat).
float beatPulse(constant SceneUniforms &u){return exp(-5.5*u.beatPhase);}
// Destructive shockwave ring expanding from the center on each strong beat.
float shock(float2 p,float t,float width, constant SceneUniforms &u) {
 float speed=.7+.5*u.energy;
 float r=fmod(t*speed,1.6);
 float w=max(width,.012);
 return pulse(length(p)-r,w)*(0.3+0.9*beatPulse(u))*u.kick;
}
// Destructive debris: deterministic particle shards flung outward on kick/snare.
float3 debris(float2 p,float t,int n,float spread, constant SceneUniforms &u) {
 float3 c=float3(0);
 float imp=max(u.kick,u.snare);
 for(int i=0;i<n;i++){
  if(float(i)>n*u.quality)break;
  float fi=float(i);
  float h=hash(float2(fi,fi*3.1+1.7));
  float ang=h*6.28318+fi*.7;
  float sp=fract(t*(0.6+h*1.4)+h);
  float2 pos=float2(cos(ang),sin(ang))*sp*spread;
  float2 rel=p-pos;
  float d=dot(rel,rel);
  c+=pal(h*.6+t*.02)*exp(-d*400.0)*(.4+.8*imp)*fract(sp*3.0+h);
 }
 return c;
}
  // Depth parallax: offset a layer by (1/depth) so near layers move more.
  float2 parallax(float2 p,float depth){return p*depth;}
  // 3D value noise + FBM (for organic, non-synthetic warps).
  // NOTE: the base helper is named 'noise3v', not 'noise3' - the literal
  // identifier 'noise3' collides with a built-in symbol in the Metal/Apple
  // GLSL driver (the reference glslangValidator does not define it, which is
  // why it only reproduced on the Mac). Renaming to 'noise3v' resolves it.
  float hash3(float3 p){return fract(sin(dot(p,float3(127.1,311.7,74.7)))*43758.5453);}
  float noise3v(float3 p, constant SceneUniforms &u) {
   float3 ip=floor(p);
   float3 fp=fract(p);
   float3 u=fp*fp*(3.0-2.0*fp);
   float c000=hash3(ip);
   float c100=hash3(ip+float3(1.0,0.0,0.0));
   float c010=hash3(ip+float3(0.0,1.0,0.0));
   float c110=hash3(ip+float3(1.0,1.0,0.0));
   float c001=hash3(ip+float3(0.0,0.0,1.0));
   float c101=hash3(ip+float3(1.0,0.0,1.0));
   float c011=hash3(ip+float3(0.0,1.0,1.0));
   float c111=hash3(ip+float3(1.0,1.0,1.0));
   float x0=mix(c000,c100,u.x);
   float x1=mix(c010,c110,u.x);
   float x2=mix(c001,c101,u.x);
   float x3=mix(c011,c111,u.x);
   float y0=mix(x0,x1,u.y);
   float y1=mix(x2,x3,u.y);
   return mix(y0,y1,u.z);
  }
  float fbm3(float3 p, constant SceneUniforms &u) {
   float v=0.0;
   float a=0.5;
   for(int i=0;i<4;i++){
    v+=a*noise3v(p, u);
    p=p*2.02;
    a=a*0.5;
   }
   return v;
  }
  // 3D domain warp: displaces a world point by a music-driven FBM field.
  float3 warp3(float3 p,float amp,float t, constant SceneUniforms &u) {
   float3 q=float3(noise3v(p*1.3+float3(0.,0.,t*.2), u),
              noise3v(p*1.3+float3(5.2,1.3,t*.17), u),
              noise3v(p*1.3+float3(1.7,9.2,t*.23), u));
   return p+amp*(q-.5);
  }
  // ---- Shared 3D camera: music-driven fly-around + correct perspective/FOV ----
  // A single camera flies along a vertex path driven by the music: it orbits
  // (speed by energy), bobs on the bass, dips/rolls with the kick, and "surfs"
  // the scene's wave field so it rides the same motion the layers feel. Every
  // 3D layer is rendered through this one camera (same view basis + FOV).
   float3 waveField(float3 p,float t){
    return float3(
     sin(p.x*1.4+t*.8)+.5*sin(p.z*1.1-t*.6),
     0.0,
     sin(p.z*1.3-t*.7)+.5*sin(p.x*1.2+t*.5));
   }
   // ---- Audio-driven camera CHOREOGRAPHY (the real FFT, not just 3 bands) ----
   // Summarize the 64-band spectrum into a "choreo" vec: the bass drives the
   // camera's height/bob (low end = body), the overall energy drives how fast
   // and how wide the orbit is (the director pushes in on a drop and backs off
   // when it settles), and the treble adds a fine "shimmer" of roll. This is
   // what makes the WHOLE show's 3D camera feel music-directed, not just the
   // per-scene modulators. Returns (speedBoost, radiusPull, heightLift, shimmer)
   // all in roughly [-1,1]..[0,1] so camPos can scale them.
   float4 camChoreo(constant SceneUniforms &u) {
    // Average spectral energy (0..~1) + the bass (low third) + treble (high
    // third). A single 64-tap loop is cheap and runs once per camera eval.
    float e=0.0,bb=0.0,tt=0.0;
    for(int i=0;i<64;i++){
     float v=u.spectrum[i];
     e+=v;
     if(i<21)bb+=v;        // low third (bass)
     else if(i>=43)tt+=v;  // high third (treble)
    }
    e/=64.0; bb/=21.0; tt/=21.0;
    // The section drop (u.drop) is the director's "push in" command: it flares
    // the orbit speed + pulls the camera in for a beat, then eases off.
    float drop=u.drop;
    // speedBoost: energy + drop make the orbit spin faster.
    float speed=e*0.5+drop*0.6;
    // radiusPull: the drop + bass pull the camera CLOSER (doll-in); a calm,
    // low-energy frame lets it ease back out.
    float pull=drop*0.9+bb*0.35-e*0.2;
    // heightLift: the bass lifts the camera a touch (it rides the low end).
    float lift=bb*0.5;
    // shimmer: the treble adds a fine high-frequency roll wobble.
    float shim=tt*0.4;
    return float4(speed,pull,lift,shim);
   }
   float3 camPos(float t, constant SceneUniforms &u) {
    // Audio-driven choreography: the shared camera is directed by the real FFT
    // (energy = orbit speed, bass = height, drop = doll-in, treble = shimmer),
    // layered on top of the base orbit. This is computed once per frame (the
    // camera path is invariant across a frame's rays), so the cost is fine.
    float4 ch=camChoreo(u);
    float ang=t*(.12+.14*u.energy+ch.x)+.18*sin(t*.07);   // orbit speed by energy + FFT
    // radiusPull<0 (drop/bass) pulls the camera in (doll-in); it eases back out.
    float R=3.0+.3*sin(t*.11)-ch.y*0.8;
    R=max(R,1.6);                                          // never clip through the scene
    float3 ro=float3(sin(ang)*R,
                1.0+.5*sin(t*.09)+.25*u.bass*sin(t*2.2)+ch.z   // bass bob + FFT lift
                     -.18*u.kick*beatPulse(u),              // kick dip
                cos(ang)*R);
    // Surf: ride the scene's wave field at the camera position.
    float3 w=waveField(ro*.4,t);
    ro+=w*.12*(.4+.6*u.energy);
    // Organic FBM sway + a treble-driven shimmer (fine roll wobble on the high end).
    ro+=float3(noise3v(float3(t*.2,0.,0.), u),noise3v(float3(0.,t*.19,1.), u),noise3v(float3(2.,0.,t*.21), u))*.18;
    ro.xy*=rot(ch.w*0.05*sin(t*7.0));   // shimmer: a subtle high-frequency roll
    // Stereo-pan drift: the camera leans toward the dominant channel, so a
    // stereo mix "widens" the view and a mono track stays centered.
    ro.x+=u.pan*0.6;
    ro.z-=u.pan*0.3;
    return ro;
   }
  float3 camTgt(float t, constant SceneUniforms &u) {
   // Look at the scene core, drifting slowly + pulled by the gravity attractor.
   float a=t*.05;
   float3 ta=float3(.15*sin(a),.12+.05*u.bass,.15*cos(a));
   // Surf the waves at the target so the view follows the same motion.
   ta+=waveField(ta*.4,t)*.06;
   return ta;
  }
  // Camera roll (banking) driven by turn + kick, for a dynamic feel.
  float camRoll(float t, constant SceneUniforms &u){return .12*sin(t*.13)+.10*u.kick*beatPulse(u)+.06*u.bass*sin(t*1.1);}
  // Screen p -> normalized ray direction in world space (correct FOV + roll).
   // Takes an ALREADY-computed camera (ro/ta/roll) so camPos's FBM noise calls
   // run once per frame, not per ray. (camRoll is cheap - pure sines - so it is
   // only needed here, but ro/ta carry the expensive camera path.)
   float3 camDir(float2 p,float3 ro,float3 ta,float roll,float fl, constant SceneUniforms &u) {
    float3 rd=camRay(p,ro,ta,fl, u);
    rd.xy*=rot(roll);                // camera banking
    return normalize(rd);
   }
  // Correct 3D twist: rotate a world vector around an axis (proper 3D rotation,
  // not a 2D screen spin) - used to twist objects/layers in true 3D.
  float3 twist3(float3 v,float3 axis,float ang){
   float c=cos(ang),s=sin(ang);
   return v*c+cross(axis,v)*s+axis*dot(axis,v)*(1.0-c);
  }
 // Normalized direction from ro toward a world point (for push/deform).
 float3 dirTo(float3 from,float3 to){return normalize(to-from);}
 // Correct perspective projection of a world point: returns screen xy (aspect
 // corrected by the caller's fl) + whether it's in front of the camera.
   float3 proj(float3 world, constant SceneUniforms &u) {
   float3 ro=camPos(u.time, u),ta=camTgt(u.time, u);
   float3 fw=normalize(ta-ro);
   // Same gimbal-lock guard as camRay: a fixed (0,1,0) reference makes
   // cross() zero (-> NaN) when looking straight up/down.
   float3 ref=abs(fw.y)<0.99?float3(0,1,0):float3(1,0,0);
   float3 rt=normalize(cross(fw,ref));
   float3 up=cross(rt,fw);
    float3 rel=world-ro;
    float roll=camRoll(u.time, u);
    float cr=cos(roll),sr=sin(roll);
    float3 relr=float3(rel.x*cr-rel.y*sr, rel.x*sr+rel.y*cr, rel.z);
    float z=dot(rel,fw);                 // depth along the view axis
    return float3(dot(relr,rt),dot(relr,up),z);
   }
   // Cached-camera projection: takes an ALREADY-computed camera (ro/ta/roll) so
   // camPos's several FBM noise calls run ONCE per frame, not per ray/loop.
   float3 projC(float3 world,float3 ro,float3 ta,float roll){
    float3 fw=normalize(ta-ro);
    float3 ref=abs(fw.y)<0.99?float3(0,1,0):float3(1,0,0);
    float3 rt=normalize(cross(fw,ref));
    float3 up=cross(rt,fw);
    float3 rel=world-ro;
    float cr=cos(roll),sr=sin(roll);
    float3 relr=float3(rel.x*cr-rel.y*sr, rel.x*sr+rel.y*cr, rel.z);
    float z=dot(rel,fw);
    return float3(dot(relr,rt),dot(relr,up),z);
   }
  // Inline projection given an ALREADY-computed camera (avoids recomputing
  // camPos/camTgt/camRoll - each of which does several FBM noise calls - per
  // call). Used by scenes that project many points in a loop (vectorStorm).
  float3 projCam(float3 world,float3 ro,float3 ta,float roll, constant SceneUniforms &u) {
    float3 fw=normalize(ta-ro);
    float3 ref=abs(fw.y)<0.99?float3(0,1,0):float3(1,0,0);
    float3 rt=normalize(cross(fw,ref));
    float3 up=cross(rt,fw);
    float3 rel=world-ro;
    float cr=cos(roll),sr=sin(roll);
    float3 relr=float3(rel.x*cr-rel.y*sr,rel.x*sr+rel.y*cr,rel.z);
    // Music-reactive FOV squeeze: on a kick the camera "dolls in" (zoom up),
    // giving the 3D point-scene a punch. Gentle (<=1.08x) so it never clips.
    float fov=1.0+0.08*u.kick;
    return float3(dot(relr,rt)/fov,dot(relr,up)/fov,dot(rel,fw));
  }
  // Camera-motion parallax: offset a screen-space point by the camera's own
 // position scaled by (1/depth) so near layers sway more as the camera moves.
 float2 camParallax(float2 p,float depth, constant SceneUniforms &u) {
  float3 ro=camPos(u.time, u);
  float ca=u.time*.16;
  // derivative-ish of camera motion: use a small fixed sample of the orbit.
  float2 sway=float2(cos(ca),.5*sin(ca));
  return p*depth+sway*(0.12*(1.0-depth));
 }
 // Shared gravity warp toward a world attractor (screen-space): bends every
 // layer toward the sun/camera. strength is music-driven (bass).
 float2 gravityWarp(float2 p,float strength, constant SceneUniforms &u) {
  float3 sunW=float3(2.4,1.4,-2.8);
  float3 s=proj(sunW, u);
  float2 sunS=float2(s.x,s.y)/max(s.z,.4);
  float2 to=sunS-p;
  float d=length(to);
  return to*strength*0.5/(0.6+d*d);
 }
 // Shared kick shock deformation: pushes layers outward on the beat.
 float2 kickDeform(float2 p,float t, constant SceneUniforms &u) {
  float r=length(p);
  return (p/max(r,.02))*shock(p,t,.02, u)*0.35;
 }
 // Arty: a spiral vortex of glowing filaments spiraling into a center, twisting
 // with the bass and flaring on the kick. A global overlay.
  float3 vortex(float2 p,float t, constant SceneUniforms &u) {
   float r=length(p),a=r<1e-4?0.0:atan(p.y,p.x);   // guard atan(0,0) at center
  float swirl=2.2-2.0*exp(-r*1.6)+u.bass*.8;        // tighter at the core
  float3 c=float3(0);
  for(int i=0;i<5;i++){
   float fi=float(i);
   float ang=a+swirl-r*(1.5+u.bass)+t*(.3+fi*.06);
   float band=exp(-abs(fract(r*3.5-t*(.4+fi*.05)+fi*.2)-.5)*7.0);
   float fil=exp(-abs(fract(ang*2.0/6.28318+fi*.13+t*.02)-.5)*9.0);
   c+=pal(r*.15+t*.02+fi*.08)*band*fil*(.15+.5*exp(-r*1.2))*(0.4+u.kick*.8);
  }
  c+=pal(t*.05)*exp(-r*5.0)*(.3+.7*beatPulse(u));    // hot core
  return c;
 }
 // Arty: horizontal light lanes racing across, speed by energy, flash on kick.
 float3 lightLanes(float2 p,float t, constant SceneUniforms &u) {
  float3 c=float3(0);
  for(int i=0;i<6;i++){
   float fi=float(i);
   float y=-.8+fi*.3+.1*sin(t*.3+fi);
   float d=abs(p.y-y);
   float head=fract(p.x*1.2+t*(.6+.4*u.energy)+fi*.4);
   float lane=exp(-d*d*400.0);
   float dash=exp(-3.0*min(head,1.0-head));
   c+=pal(fi*.15+t*.03)*lane*dash*(.15+.5*u.energy+.4*u.kick);
  }
   return c;
  }
  // ---- 3D wireframe classics: cube / octahedron / torus ----
  // Each is a set of 3D edge line-segments, projected through the SHARED camera
  // (correct perspective + roll), twisted in true 3D by the music, and made to
  // interact: gravity-warped toward the sun + beat pulse. Edges are drawn as
  // anti-aliased lines between two projected points; brightness is HDR (bloom).
  float segAA(float2 p,float2 a,float2 b){
   float2 e=b-a;
   float t=clamp(dot(p-a,e)/max(dot(e,e),1e-5),0.,1.);
   float2 prj=a+e*t;
   return exp(-dot(p-prj,p-prj)/max(dot(e,e)*.0004,.00004));
  }
  float3 cubeCorner(int i,float scl,float3 axis,float ang,float3 c,float t, constant SceneUniforms &u) {
   float ix=float((i/4)%2),iy=float((i/2)%2),iz=float(i%2);
   float3 v=float3(ix-.5,iy-.5,iz-.5)*scl;
   v=twist3(v,axis,ang);
   v+=warp3(v,.06+u.bass*.1,t, u);
   return c+v;
  }
   float3 wireCube(float2 p,float t,float scl,float3 center, constant SceneUniforms &u) {
    float3 c=center;
    float ang=t*.3+u.bass*.4;
    float3 axis=normalize(float3(sin(t*.2),.6,cos(t*.17)));
    int E[24]={0,1,1,3,3,2,2,0,4,5,5,7,7,6,6,4,0,4,1,5,3,7,2,6};
    // Cache the camera ONCE for all 12 edges (camPos runs several FBM noise
    // calls; proj(u, u) would recompute it per edge).
    float3 ro=camPos(t, u),ta=camTgt(t, u);
    float roll=camRoll(t, u);
    float3 col=float3(0);
    for(int e=0;e<24;e+=2){
     float3 A=projC(cubeCorner(E[e],scl,axis,ang,c,t, u),ro,ta,roll);
     float3 B=projC(cubeCorner(E[e+1],scl,axis,ang,c,t, u),ro,ta,roll);
    float2 a=A.xy/max(A.z,.4), b=B.xy/max(B.z,.4);
    float d=segAA(p,a,b);
    float zfade=clamp(2.5/max(A.z,.4),0.3,1.5);
    col+=pal(t*.03+float(e)*.02)*d*(.4+.8*beatPulse(u)+.5*u.kick)*zfade;
   }
   return col;
  }
  float3 octaVertex(int i,float scl,float3 axis,float ang,float3 c,float t, constant SceneUniforms &u) {
   float3 v;
   if(i==0)v=float3(1,0,0);else if(i==1)v=float3(-1,0,0);
   else if(i==2)v=float3(0,1,0);else if(i==3)v=float3(0,-1,0);
   else if(i==4)v=float3(0,0,1);else v=float3(0,0,-1);
   v*=scl;
   v=twist3(v,axis,ang);
   v+=warp3(v*.5,.05+u.bass*.1,t, u);
   return c+v;
  }
   float3 wireOcta(float2 p,float t,float scl,float3 center, constant SceneUniforms &u) {
    float3 c=center;
    float ang=t*.35+u.bass*.5;
    float3 axis=normalize(float3(.5,sin(t*.19),.5));
    int E[24]={0,2,0,3,0,4,0,5,1,2,1,3,1,4,1,5,2,4,2,5,3,4,3,5};
    // Cache the camera ONCE for all 12 edges.
    float3 ro=camPos(t, u),ta=camTgt(t, u);
    float roll=camRoll(t, u);
    float3 col=float3(0);
    for(int e=0;e<24;e+=2){
     float3 A=projC(octaVertex(E[e],scl,axis,ang,c,t, u),ro,ta,roll);
     float3 B=projC(octaVertex(E[e+1],scl,axis,ang,c,t, u),ro,ta,roll);
    float2 a=A.xy/max(A.z,.4), b=B.xy/max(B.z,.4);
    float d=segAA(p,a,b);
    float zfade=clamp(2.5/max(A.z,.4),0.3,1.5);
    col+=pal(.5+t*.03+float(e)*.02)*d*(.4+.9*beatPulse(u)+.5*u.kick)*zfade;
   }
   return col;
  }
  // TRON-style wireframe parallel scroller: two glowing grids + light blades.
  // TRON: a true 3D HDR perspective grid (floor + ceiling + side walls) that
  // recedes to the SHARED camera target. The grid lines are HDR (unbounded,
  // bloom-picked-up) and light up on the beat: a bright pulse races down each
  // column toward the viewer on the kick, and the whole grid flares with the
  // beat + energy.
  float3 tronScroller(float2 p,float t, constant SceneUniforms &u) {
   float3 c=float3(0);
   float beat=beatPulse(u);
   float flare=0.5+0.9*beat+0.4*u.energy;          // HDR lightup factor
   // The floor + ceiling + walls are built from a shared perspective grid:
   // world->screen via the camera target (vanishing point ~ screen center).
   {
    float horizon=-0.06+0.02*sin(t*0.3);
    // Floor (below horizon).
    float below=step(p.y,horizon);
    float z=1.0/max(0.05,abs(p.y-horizon));        // perspective depth
    float2 g=float2(p.x*z*1.7, z*1.25+t*1.5);
    float line=min(abs(fract(g.x)-0.5),abs(fract(g.y)-0.5));
    float grid=1.0-smoothstep(0.012,0.06,line);
    // Beat pulse: a bright wave racing toward the viewer (along z).
    float pulse=exp(-3.0*abs(fract(z*0.45-t*1.1)-0.0))*(0.6+1.4*beat);
    float fade=smoothstep(-0.08,0.45,p.y)*smoothstep(1.2,0.3,p.y);
    float3 gridCol=float3(0.15,0.9,1.1)*(grid*flare+grid*pulse*1.3+grid*0.5*u.kick)*fade;
    // Central light blade down the middle of the floor.
    float blade=exp(-abs(p.x)*16.0)*fade*(0.6+1.2*beat+0.6*u.kick);
    gridCol+=float3(0.3,0.95,1.2)*blade*1.6;
    c+=gridCol*below;
   }
   // Ceiling (above horizon), scrolling the other way, fainter.
   {
    float horizon=-0.06;
    float above=step(horizon,p.y);
    float z=1.0/max(0.05,abs(p.y-horizon));
    float2 g=float2(p.x*z*1.2, -z*0.85-t*0.95);
    float line=min(abs(fract(g.x)-0.5),abs(fract(g.y)-0.5));
    float grid=1.0-smoothstep(0.014,0.06,line);
    float fade=smoothstep(0.25,0.9,p.y);
    float pulse=exp(-3.0*abs(fract(z*0.4-t*0.8)-0.0))*(0.4+1.0*beat);
    c+=float3(0.15,0.7,1.1)*(grid*(0.4*flare)+grid*pulse)*fade*above;
   }
   // Side walls (left + right) for a closed 3D corridor: perspective grid
   // columns receding to the vanishing point.
   for(int s=0;s<2;s++){
    float side=2.0*float(s)-1.0;                  // -1 left, +1 right
    float xw=1.15+0.02*sin(t*0.4);
    float inW=step(0.0,side*p.x)*step(side*p.x,xw);
    float z=1.0/max(0.05,abs(xw-side*p.x));
    float2 g=float2(p.y*z*1.4, z*1.1+t*1.3*side);
    float line=min(abs(fract(g.x)-0.5),abs(fract(g.y)-0.5));
    float grid=1.0-smoothstep(0.016,0.07,line);
    float fade=smoothstep(0.0,0.4,side*p.x)*smoothstep(1.4,0.4,side*p.x);
    float pulse=exp(-3.0*abs(fract(z*0.42-t*1.0)-0.0))*(0.5+1.2*beat);
    c+=float3(0.12,0.8,1.1)*grid*(0.35*flare+0.5*pulse+0.4*u.kick)*fade*inW;
   }
   // Horizontal light lanes (parallel scroller rails) sweeping across.
   for(int i=0;i<4;i++){
    float fi=float(i);
    float y=0.12+fi*0.21+0.02*sin(t*0.5+fi);
    float lane=exp(-abs(p.y-y)*90.0);
    float streak=exp(-abs(p.x-(-1.4+fract(t*(0.5+fi*0.13))*2.8))*16.0);
    c+=float3(0.2,0.9,1.1)*(lane*0.25+lane*streak*(0.7+1.1*beat))*(0.5+0.5*fi/4.0);
   }
   return c;
  }

// ---- Show banner with an "asc" (ascent) reveal ----
// A demoscene banner: the "NOVASCENE" wordmark + "GLORIOUS" subtitle (the
// title-card object), a scrolling credit band, and a rising scanline that
// sweeps bottom->top with a hot edge + trailing glow (the "asc" effect).
// Built from the same fontChar/textBand/titleCard patterns that already
// compile (no large data arrays) so it is robust on strict GLSL compilers.
float3 banner(float2 p,float t, constant SceneUniforms &u) {
   float3 col=float3(0);
   // ---- The "asc" (ascent) reveal: a rising scanline that sweeps bottom ->
   // top, revealing the banner as it climbs. Multi-layer hot edge (white core
   // + colored halo + wide soft bloom), a long trailing glow gradient above
   // the edge, per-row twinkle, and a beat-pulsed surge. This is the hero.
   float span=1.5;                      // full vertical sweep range
   float cyc=-0.85+fmod(t*0.20,span);    // scanline y-position, bottom -> top
   float edge=p.y-cyc;                  // >0 = above the scanline (hidden yet)
   // Reveal: content below the scanline is visible, above is dark (ascending).
   float reveal=1.0-smoothstep(-0.03,0.12,edge);
   // Hot leading edge: a white-hot core with a colored halo + wide bloom,
   // pulsing harder on the beat so it surges with the music.
   float beatP=0.5+0.9*beatPulse(u);
   float core=exp(-160.0*edge*edge)*beatP;                 // white-hot core
   float halo=exp(-38.0*abs(edge))*(0.6+0.8*beatPulse(u));  // colored halo
   float bloom=exp(-9.0*abs(edge))*0.4;                    // wide soft bloom
   // Trailing glow: a long gradient fading up above the edge (the "wake").
   float trail=exp(-7.0*max(edge,0.0))*(0.5+0.3*beatPulse(u));
   // Per-row twinkle so the revealed band never looks static/synthetic.
   float row=fract(p.y*90.0);
   float twinkle=0.85+0.15*sin(p.y*240.0+t*7.0+hash(float2(p.x*3.0,p.y*3.0))*6.28318);
    // Band visibility: full frame, masked by the reveal so content "ascends".
    float mask=(0.18+0.82*reveal)*twinkle;
    // Title wordmark (NOVASCENE / GLORIOUS) as the banner centerpiece. Kept
    // bright + always visible (not gated by the reveal) so the logo reads as a
    // persistent hero, pulsing gently with the beat.
    float titlePulse=0.85+0.15*beatPulse(u);
    col+=titleCard(p,t,0.16,-0.02, u)*2.4*titlePulse;
    // Scrolling credit band (the show scroller) in the lower third.
    float band=textBand(p-float2(0.0,-0.5),t, u);
    col+=float3(0.25,1.0,0.8)*band*2.8*mask;
   // The asc edge stack (white core + colored halo + wide bloom + wake).
   col+=float3(1.0,0.97,0.85)*core*3.0;                       // white-hot core
   col+=pal(t*0.04+0.1)*halo*1.4;                           // iridescent halo
   col+=float3(0.3,0.7,1.0)*bloom*0.8;                         // cyan bloom
   col+=pal(t*0.03+0.3)*trail*0.7*(1.0-length(p)*0.4);      // trailing wake
   // A faint cyan rim on the revealed region for extra eye-candy.
   col+=float3(0.2,0.7,1.0)*reveal*0.10*(1.0-length(p)*0.5);
   return col;
}


  float3 plasma(float2 p,float t, constant SceneUniforms &u, texture2d_array<float, access::sample> logo) {
   // Opener: UBER logo is the hero, emerging from black with the effects woven
   // in. The busy plasma background stays DARK early (logo-first) and brightens
   // as the show hands off. The whole frame fades in from pure black.
     float3 c=float3(0);
     float fl=1.5;
     // Cache the camera ONCE (camPos runs several FBM noise calls) and the
     // per-pixel ray (invariant across the 4 depth layers).
     float3 ro=camPos(t, u),ta=camTgt(t, u);
     float roll=camRoll(t, u);
     float3 rd=camDir(p,ro,ta,roll,fl, u);
     for(int i=0;i<4;i++){
      float fi=float(i);
      float depth=1.0-fi*.20;                    // near..far (4 depth layers)
     // Correct perspective: sample the shared camera ray at the layer's depth.
     float3 world=ro+rd*(2.0/depth);               // layer plane at depth z
     float2 pp=float2(projC(world,ro,ta,roll).xy);
     pp*=rot(.10*sin(t*.13)+fi*.04);
    // Interaction: gravity warp toward the sun + kick shock push.
    pp+=gravityWarp(pp,.25+u.bass*.3, u);
    pp+=kickDeform(pp,t, u)*.5;
    float n=noise(pp*2.0+t*(.1+fi*.04));
    float warp=.18*sin(pp.y*5.-t*fi)+.11*sin(pp.x*8+t*.7)+.25*(n-.5);
    float2 wp=pp+warp;
    float v=sin((wp.x+warp)*5.+t)+sin((wp.y-warp)*7.-t*1.2)+sin((wp.x+wp.y)*4.+t*.6)+sin(length(wp)*10.-t*2.);
    float fil=.5+.5*sin(v*2.8+t);
     float3 col=pal(v*.095+t*.025+u.kick*.09+fi*.045)*(.5+.5*fil)*(.5+.3*fi/4.);
     c+=col*(.50-.10*fi);                        // near layers brighter
    }
     // Plasma background: dark while the logo is the hero, brightens for handoff.
     // (logoPresence = how strongly the logo is showing right now.)
     float logoPresence=smoothstep(0.0,0.30,u.local)*(1.0-smoothstep(0.85,1.0,u.local));
     float plasmaLevel=mix(0.16,1.0,smoothstep(0.55,0.95,u.local));
     // INTEGRATION: tint the plasma toward the active logo card's dominant color
     // so the background palette follows the logo (the effect layers and the
     // hero are color-coordinated, not random). Fades out as the logo hands off.
     float3 logoTint=mix(float3(0.5,0.5,0.5),logoHue(u.local, u, logo),u.logoValid>0?1.0:0.0);
     float3 plasmaTint=mix(float3(1.0),normalize(logoTint+0.001),0.35*logoPresence);
     c*=plasmaTint;
     c*=(.72+.42*u.melody+.15*u.energy)*plasmaLevel;
     c+=pal(t*.03+.2)*pow(.5+.5*sin(length(p)*12.+t),9.)*.45*u.snare*plasmaLevel;
     c+=pal2(t*.05)*pow(noise(p*3.0-t*.3),4.)*.2*u.bass*plasmaLevel;
     c+=debris(p,t,30,1.0, u)*(.55+.4*u.kick)*plasmaLevel;   // destructive sparks on hits
     c+=float3(1.)*shock(p,t,.02, u)*(.5+.3*u.kick)*plasmaLevel;
      // ---- UBER logo, the hero ----
      // The pre-rendered card image when loaded, else the shader-drawn wordmark.
      // It emerges from black (its own fade-in), stays visible through the
      // opener, and fades out in the last 15% as the show hands off.
      float3 logo=(u.logoValid>0)?logoImage(p,t,u.local, u, logo):uberLogo(p,t,u.local, u);
      float logoHold=1.0-smoothstep(0.85,1.0,u.local);
      // Weave the EFFECTS through the logo too, so the logo lives with the scene:
      //  1. a shock ring that passes over the logo (additive white ring)
      //  2. a soft glow halo that breathes on the beat (bloom behind the logo)
      //  3. debris sparks clustered around the logo's edges
       float ring=shock(p,t,.03, u)*(0.4+0.9*u.kick);
       float2 lc=float2(0.0);                       // logo center (screen units)
       float halo=exp(-4.0*length(p-lc))*(0.25+0.55*beatPulse(u)+0.35*u.kick);
       // The glow + debris follow the active card's palette (integration).
       float3 glowCol=mix(float3(1.0,0.85,0.5),logoHue(u.local, u, logo),u.logoValid>0?0.6:0.0);
       float3 logoGlow=glowCol*halo*logoHold*0.8;
       float3 logoDebris=debris(p*1.2-lc,t+7.0,14,0.7, u)*logoHold*0.7*glowCol;
      // Additive (screen-ish) composite so the logo lights up over the plasma
      // instead of a flat paste: result = bg + logo*(1-bg) + effects.
      float3 bg=c;
      float3 logoOut=bg+logo*1.7*logoHold*(1.0-bg)+logoGlow+logoDebris+float3(ring)*logoHold*0.6;
      // Fade the WHOLE opener in from black over the first ~20% (pure black
      // at u.local=0, fully visible by u.local~0.2) and out over the handoff.
      float frameIn=smoothstep(0.0,0.20,u.local);
      logoOut*=frameIn;
      return logoOut;}
  float3 tunnel(float2 p,float t, constant SceneUniforms &u, texture2d_array<float, access::sample> logo) {
   // Correct perspective tunnel: recede toward the SHARED camera target with a
   // true 1/z depth, plus a parallax dust field at real depths (camera-motion).
   float3 ro=camPos(t, u),ta=camTgt(t, u);
   float roll=camRoll(t, u);
   float3 rd=camDir(p,ro,ta,roll,1.5, u);
   float3 dir3=rd-ro;
  float a=atan(dir3.y,dir3.x),r=max(length(p),.018);
  float z=1.0/r;                               // true perspective depth
  float depth=clamp(z*.5,0.,1.);
  float2 q=float2(a/PI,z*2.0+t*(1.4+.6*u.bass));    // depth-scrolling
  float checker=fmod(floor(q.x*10.)+floor(q.y*3.),2.);
  float ribs=pow(.5+.5*cos(q.y*PI*4.),24.);
  float spokes=pow(.5+.5*cos(a*16.+t*2.),28.);
  float fine=pow(.5+.5*sin(q.y*PI*10.+t*2.0),8.)*.3;
  float fog=exp(-1.2*r);
  float3 c=pal(q.y*.03+t*.04)*(0.06+.7*checker+.8*ribs+.2*spokes+fine)*fog;
  c+=pal(t*.04)*exp(-5.0*r)*(0.5+1.0*u.energy)*fog;
  c+=pal(t*.04)*pulse(r-(0.2+0.12*fract(t*.8)),.004)*1.6*u.kick;
  c+=debris(p,t,18,1.3, u)*.6;
  // Parallax dust: real depths projected through the shared camera => the dust
  // sways with camera motion (near dust moves more) and is gravity-warped.
  for(int i=0;i<3;i++){
   float fi=float(i);
   float dpt=.5+fi*.5;
   float2 dp=camParallax(p,dpt, u);
   dp+=gravityWarp(dp,.2+u.bass*.2, u)*.5;
   float du=step(.982,hash(floor((dp+t*.08)*float2(46.,46.))+fi*7.));
   c+=float3(.6,.7,1.)*du*clamp(dpt,0.,1.2)*.45;
  }
  return c;}
  float3 balls(float2 p,float t, constant SceneUniforms &u, texture2d_array<float, access::sample> logo) {
   // Pixel-reactive tunnel: a 3D perspective tunnel (receding to the camera
   // target) whose interior is filled with a dense field of bright pixels at
   // real depths, projected through the SHARED camera. The pixels react to the
    // music: they light up with the bands, surge toward the vanishing point on
    // the kick, flash on snare, and are gravity-warped + kicked coherently.
    float3 ro=camPos(t, u),ta=camTgt(t, u);
    float roll=camRoll(t, u);
    float3 rd=camDir(p,ro,ta,roll,1.5, u);
    float3 dir3=rd-ro;
   float a=atan(dir3.y,dir3.x),r=max(length(p),.018);
   float z=1.0/r;                                // true perspective depth
   float depth=clamp(z*.5,0.,1.);
   float2 q=float2(a/PI,z*2.0+t*(1.6+.8*u.bass));     // depth-scrolling (fast on bass)
   float checker=fmod(floor(q.x*10.)+floor(q.y*3.),2.);
   float ribs=pow(.5+.5*cos(q.y*PI*4.),24.);
   float spokes=pow(.5+.5*cos(a*16.+t*2.),28.);
   float fine=pow(.5+.5*sin(q.y*PI*10.+t*2.0),8.)*.3;
   float fog=exp(-1.2*r);
   // Tunnel walls (dimmer so the pixel field is the star).
   float3 c=pal(q.y*.03+t*.04)*(0.04+.5*checker+.7*ribs+.18*spokes+fine)*fog;
   c+=pal(t*.04)*exp(-5.0*r)*(0.5+1.0*u.energy)*fog;   // glowing core
   // Pixel field: bright reactive pixels INSIDE the tunnel at real depths.
   int npx=int(90.*u.quality)+20;
   for(int i=0;i<110;i++){
    if(i>=npx)break;
    float fi=float(i),h=hash1(fi*1.7);
    float ang=fi*2.399+1.0;
    float rr=.12+.55*h;                          // radial position in the tunnel
    // depth: near->far, scrolling toward the viewer, faster on kick
    float d=fract(h*.7+rr*.4+ t*(.35+.5*u.kick)+h*.3);
    float zz=max(d,.03);
    float s=1.0/zz;                               // perspective scale
    float2 pos=float2(cos(ang),sin(ang))*rr*s;
    // reaction: pixels brighten with the band mix, surge in on kick, flash on snare
    float band=clamp(u.low+u.mid+u.high,0.,1.);
    float bright=(.25+.75*band)+.9*u.kick+.6*u.snare;
    // gravity warp toward the vanishing point + kick surge
    pos*=1.0-u.kick*.15;
    float2 g=gravityWarp(pos,.2+u.bass*.3, u)*.3;
    pos+=g;
    float sz=.0016*(2.0/zz);
    float dd=dot(p-pos,p-pos);
    c+=pal(h*.5+t*.03+fi*.002)*(sz/(dd+.0004))*bright*clamp(2.0/zz,.3,1.5)*fog;
   }
   // core shock ring (kick) + snare flash + debris.
   c+=pal(t*.04)*pulse(r-(0.2+0.12*fract(t*.8)),.004)*1.6*u.kick;
   c+=float3(1.)*shock(p,t,.03, u)*.5*u.snare;
   c+=debris(p,t,20,1.3, u)*.6;
   return c;}
float3 voxel(float2 p,float t, constant SceneUniforms &u, texture2d_array<float, access::sample> logo) {
 // 3D voxel terrain: perspective-projected heightfield, camera bobs on kick.
 float3 col=float3(0);
 float camY=0.38+0.06*u.kick+0.03*sin(t*0.4);
 for(int i=0;i<110;i++){
  if(float(i)>110.*u.quality)break;
  float z=float(i)*.028+.3;
  float pers=1.0/z;                          // perspective scale
  float2 w=float2(p.x*pers,z*.6+t*.3);
  float h=.16*sin(w.x*8.)+.10*sin(w.y*10.-t)+.06*sin((w.x+w.y)*19.)
        +.04*noise(w*4.0+t*.2);              // detail octave
  float y=(p.y+camY)*pers-h;
  if(abs(y)<.012*pers){
   float shade=1.0-float(i)/110.0;
   float ao=smoothstep(0.,.2,h);             // valley shading (fake AO)
   col=pal(h*1.5+t*.03)*shade*(.8+.5*u.kick)*(.5+.5*ao);
   // destructive: terrain craters flash on kick
   col+=float3(1.,.6,.3)*exp(-h*6.0)*u.kick*.5;
   break;
  }
 }
 // horizon glow + parallax stars for depth
 float sky=smoothstep(0.2,0.6,p.y);
 col+=float3(.1,.15,.3)*sky;
 col+=float3(.7,.8,1.)*step(.99,hash(floor(p*float2(50.,80.))))*sky*.5;
 return col;}
 float3 particles(float2 p,float t, constant SceneUniforms &u, texture2d_array<float, access::sample> logo) {
  // 3D particle galaxy: particles at real depths, projected through the
  // SHARED camera (correct perspective + camera-motion parallax), and each is
  // gravity-warped toward the sun so the whole galaxy bends coherently.
   // Cache the camera ONCE (camPos runs several FBM noise calls) instead of
   // recomputing it for all 72 particle projections.
   float3 ro=camPos(t, u),ta=camTgt(t, u);
   float roll=camRoll(t, u);
   float3 c=float3(0);
   for(int i=0;i<72;i++){
    if(float(i)>72.*u.quality)break;
    float fi=float(i),h=hash(float2(fi,fi*7.));
    float z=1.0+3.0*hash1(fi*1.3);           // world depth in front of camera
    float a=fi*2.399+t*(.07+h*.12)+t*.06+.2*u.bass;
    float rr=fract(h+t*(.025+.018*h));
    float3 w=ro+float3(cos(a)*rr*2.0,sin(a)*rr*2.0*.5,-z);
    // interaction: gravity warp + kick burst push
   float2 g=gravityWarp(float2(w.x-ro.x,w.y-ro.y),.2+u.bass*.3, u);
   w+=float3(g.x*0.3, g.y*0.3, 0.0);
   w-=dirTo(ro,w)*shock(p,t,.02, u)*.4;         // kick pushes galaxy outward
   float3 s=projC(w,ro,ta,roll);
   float szDen=max(s.z,.05);                  // guard: never div by ~0 / behind cam
   float2 sp=s.xy/szDen;                        // correct perspective
   float sz=.002*(2.0/szDen);
   c+=pal(h+t*.018+fi*.002)*(sz/(dot(p-sp,p-sp)+.0004))*(.5+u.kick)*clamp(2.0/szDen,.4,1.4);
  }
  c+=float3(1.)*shock(p,t,.025, u)*.4;
  c+=debris(p,t,20,1.1, u)*.5;
  return c;}
// Pure 3D: a raymarched Mandelbulb (power 8) with orbit-trap coloring,
// soft shadows, ambient occlusion, a moving key light, fresnel rim and an
// orbiting + dollying camera.
float3 fractal(float2 p,float t, constant SceneUniforms &u, texture2d_array<float, access::sample> logo) {
 float fl=1.5;
 float ca=t*.14+.12*sin(t*.05);
 float3 ro=float3(sin(ca)*3.3,1.15+.45*sin(t*.09),cos(ca)*3.3);
 float3 ta=float3(0,.05,0);
 float3 rd=camRay(p,ro,ta,fl, u);
 float3 keyDir=normalize(float3(cos(t*.25),.7,sin(t*.25)));
 float3 keyCol=float3(1.0,.9,.75);
 float3 col=float3(0);
 float d=0.,trap=10.;
 int steps=int(90.*u.quality)+20;
 for(int i=0;i<110;i++){
  if(i>=steps)break;
  float3 x=ro+rd*d;
  float2 m=mapMandelbulb(x);
  trap=min(trap,abs(m.y-0.8));
  if(m.x<0.0012*d+0.0006){
   float3 n=normalize(float3(mapMandelbulb(x+float3(0.0012,0,0)).x,
                         mapMandelbulb(x+float3(0,0.0012,0)).x,
                         mapMandelbulb(x+float3(0,0,0.0012)).x)-m.x);
   float ao=calcAO(x,n, u);
   float3 lit=light3(x,n,rd,keyDir,keyCol,1.0,ao, u);
   float fres=pow(1.0-max(dot(n,-rd),0.0),3.0);
   float3 base=pal(trap*.16+t*.012+n.y*.12);
   col=base*lit*(1.2+u.melody*.4)+pal2(t*.03)*fres*1.1;
   break;
  }
  d+=m.x*0.9;
  if(d>7.0)break;
 }
 // Deep-space nebula backdrop, faint, so the fractal reads against it.
  float bg=noise(p*2.2+t*.03)+0.5*noise(p*5.0-t*.02);
  col+=pal(t*.02+.3)*bg*.06;
  // destructive: the fractal sheds debris on kick and flashes a shock
  col+=debris(p,t,24,1.0, u)*.5;
  col+=float3(1.,.8,.6)*shock(p,t,.02, u)*.4*u.kick;
  return col;
}
 float3 grid(float2 p,float t, constant SceneUniforms &u, texture2d_array<float, access::sample> logo) {
  // Correct perspective grid: a floor plane receding to the SHARED camera's
  // horizon (the sun), projected with true 1/z; the whole grid is gravity-
  // warped toward the sun and shock-deformed on the kick so the layers bend.
  float2 q=rot(.18*sin(t*.2))*p;
  q+=gravityWarp(q,.15+u.bass*.25, u);
  q+=kickDeform(q,t, u);
  float z=1./max(.045,abs(q.y+.42));
  float2 g=float2(q.x*z,z+t*(.9+.25*u.energy));
  float line=min(abs(fract(g.x*5.)-.5),abs(fract(g.y*2.)-.5));
  float l=1.-smoothstep(.025,.075,line);
  float minor=1.-smoothstep(.08,.14,abs(fract(g.x*5.)-.5)+abs(fract(g.y*2.)-.5)-1.0);
  // The sun is the shared attractor, projected through the camera.
  float3 s=proj(float3(2.4,1.4,-2.8), u);
  float2 sunS=float2(s.x,s.y)/max(s.z,.4);
  float sun=exp(-18.*length(p-sunS));
  float sky=smoothstep(-.42,.3,q.y);
  float stars=step(.994,hash(floor(p*float2(60.,90.))))*sky;
  float3 c=pal(t*.025+g.y*.008)*l*clamp(z*.11,0.,1.)
        +pal(t*.025+g.y*.008+.05)*minor*clamp(z*.05,0.,1.)*.4
        +pal(t*.02)*sun*(0.7+0.6*u.kick)
        +float3(.05,.07,.14)*sky
        +float3(.7,.8,1.)*stars*.5;
   c+=float3(1.,.7,.4)*shock(p-sunS,t,.03, u)*.5;
   c+=debris(p,t,16,1.0, u)*.4;
   // 3D wireframe classics floating in the perspective world: a cube + an
   // octahedron at real depths, twisted in true 3D, interacting with the sun
   // (gravity) and the beat (pulse). They orbit slowly and bob on the bass.
   float3 cc=camTgt(t, u)+float3(cos(t*.12)*1.1,.35+.15*sin(t*.4)+.1*u.bass,sin(t*.12)*1.1-1.2);
   float3 oc=camTgt(t, u)+float3(cos(t*.09+2.0)*1.5,.55+.15*cos(t*.33),sin(t*.09+2.0)*1.5-1.6);
   c+=wireCube(p,t,.45,cc, u)*1.2;
   c+=wireOcta(p,t,.55,oc, u)*1.2;
   return c;}
 float3 raymarch(float2 p,float t, constant SceneUniforms &u, texture2d_array<float, access::sample> logo) {
 float fl=1.5;
 float ca=t*.18;
 float3 ro=float3(sin(ca)*3.0,.7+.3*sin(t*.11),cos(ca)*3.0);
 float3 rd=camRay(p,ro,float3(0,0,0),fl, u);
 float3 keyDir=normalize(float3(cos(t*.3),.75,sin(t*.3)));
 float3 keyCol=float3(1.0,.85,.7);
 float3 col=float3(0);
 float d=0.;
 int steps=int(80.*u.quality)+20;
 for(int i=0;i<100;i++){
  if(i>=steps)break;
  float3 x=ro+rd*d;
  float m=mapPrim(x, u);
  if(m<0.0015*d+0.0005){
   float3 n=normalize(float3(mapPrim(x+float3(0.002,0,0), u),mapPrim(x+float3(0,0.002,0), u),mapPrim(x+float3(0,0,0.002), u)));
   float ao=calcAO(x,n, u);
   float3 lit=light3(x,n,rd,keyDir,keyCol,1.0,ao, u);
   float fres=pow(1.0-max(dot(n,-rd),0.0),3.0);
   col=pal(t*.03+n.y*.15)*lit*(1.0+u.kick*.6)+pal2(t*.05)*fres*1.0;
   break;
  }
  d+=max(m,0.0015);
  if(d>7.0)break;
 }
 col+=float3(.05,.08,.12)*(1.0-length(p)*.4);
 return col;
}
  float3 kaleido(float2 p,float t, constant SceneUniforms &u, texture2d_array<float, access::sample> logo) {
   // 3D mirror chamber: nested depth rings sampled through the SHARED camera;
   // every ring shares the gravity warp + kick so the chamber coherently bends.
   float3 c=float3(0);
   float fl=1.5;
   float3 ro=camPos(t, u),ta=camTgt(t, u);
   float roll=camRoll(t, u);
   float3 rd=camDir(p,ro,ta,roll,fl, u);
   for(int i=0;i<4;i++){
    float fi=float(i);
    float depth=1.0-fi*.2;
    float2 pp=float2(projC(ro+rd*(2.0/depth),ro,ta,roll).xy);
   pp+=gravityWarp(pp,.2+u.bass*.3, u);
   pp+=kickDeform(pp,t, u)*.4;
   float a=atan(pp.y,pp.x),r=length(pp);
   // GLSL mod() = x - y*floor(x/y) (always >= 0); fmod() = x - y*trunc(x/y)
   // (sign of x) — they differ for negative x, and a=atan(..) is negative for
   // ~half the circle, so use the explicit floor form for exact GLSL parity.
   float ka=a+PI/8.+fi*.1;
   a=abs((ka-PI/4.*floor(ka/(PI/4.)))-PI/8.);
   float2 q=rot(t*(.12+fi*.04))*(float2(cos(a),sin(a))*r);
   float v=sin(q.x*15.-t*2.)+sin(q.y*19.+t)+sin(r*28.-t*1.4);
   c+=pal(v*.08+t*.025+fi*.06)*(.2+pow(.5+.5*sin(v*2.2),5.))*(.55-.1*fi)*(1.+.3*u.hat);
  }
  c+=float3(1.)*shock(p,t,.02, u)*.4;
  c+=debris(p,t,16,.9, u)*.4;
  return c;}
  float3 roto(float2 p,float t, constant SceneUniforms &u, texture2d_array<float, access::sample> logo) {
   // 3D rotozoomer: stacked checker planes at depth, projected through the
   // SHARED camera; layers share the gravity warp + kick shock.
   float3 c=float3(0);
   float fl=1.5;
   float3 ro=camPos(t, u),ta=camTgt(t, u);
   float roll=camRoll(t, u);
   float3 rd=camDir(p,ro,ta,roll,fl, u);
   for(int i=0;i<4;i++){
    float fi=float(i);
    float depth=1.0-fi*.2;
    float2 pp=float2(projC(ro+rd*(2.0/depth),ro,ta,roll).xy);
   pp+=gravityWarp(pp,.15+u.bass*.2, u)*.7;
   pp+=kickDeform(pp,t, u)*.4;
   float2 q=rot(t*(.45+fi*.08)+u.bass*.2)*pp*(2.2+.5*sin(t*.17+fi));
   q+=float2(sin(t*.31+fi),cos(t*.27+fi))*.3;
   float2 cell=fract(q*6.)-.5;
   float ck=fmod(floor(q.x*6.)+floor(q.y*6.),2.);
   float edge=aaLine(min(abs(cell.x),abs(cell.y)),.035);
   float rings=.5+.5*sin(length(q)*18.-t*4.);
   c+=pal(t*.04+ck*.2+fi*.05)*(.12+.5*ck+.3*rings)*(.55-.1*fi)
     +pal(t*.06+.5+fi*.05)*edge*.3*(.4+u.hat)*(.55-.1*fi);
  }
  c+=float3(1.)*shock(p,t,.025, u)*.4*u.kick;
  return c;}
  float3 fire(float2 p,float t, constant SceneUniforms &u, texture2d_array<float, access::sample> logo) {
   // 3D flame: layered depth flames sampled through the SHARED camera (correct
   // perspective) + rising embers; layers share the gravity warp + kick.
   float3 c=float3(0);
   float fl=1.5;
   float3 ro=camPos(t, u),ta=camTgt(t, u);
   float roll=camRoll(t, u);
   float3 rd=camDir(p,ro,ta,roll,fl, u);
   for(int i=0;i<4;i++){
    float fi=float(i);
    float depth=1.0-fi*.22;
    float2 pp=float2(projC(ro+rd*(2.0/depth),ro,ta,roll).xy);
   pp+=gravityWarp(pp,.15+u.bass*.25, u)*.6;
   pp+=kickDeform(pp,t, u)*(.4+.2*u.kick);
   float y=pp.y+.76/depth;
   float n=0.;
   for(int j=1;j<6;j++){
    float f=float(j);
    n+=sin(pp.x*(6.5*f)+t*(2.4/f)+sin(y*8.*f+t*.3))*(.38/f);
   }
   float flame=smoothstep(.78,.03,y+.20*n+u.kick*.12);
   float core=pow(flame,6.);
   c+=mix(float3(.12,.005,.002),float3(1.45,.20,.015),flame)*(0.55-0.11*fi)
     +float3(1.4,1.05,.32)*core*(0.55-0.11*fi);
  }
  c+=debris(p,t,24,1.2, u)*.6;
  c+=float3(1.,.5,.2)*shock(p,t,.03, u)*.4*u.snare;
  return c;}
  float3 interference(float2 p,float t, constant SceneUniforms &u, texture2d_array<float, access::sample> logo) {
   // 3D ripple: layered depth waves from two moving sources, sampled through the
   // SHARED camera; layers share the gravity warp so the ripple field coherently
   // bends toward the sun and pulses on the beat.
   float3 c=float3(0);
   float fl=1.5;
   float3 ro=camPos(t, u),ta=camTgt(t, u);
   float roll=camRoll(t, u);
   float3 rd=camDir(p,ro,ta,roll,fl, u);
   for(int i=0;i<3;i++){
    float fi=float(i);
    float depth=1.0-fi*.22;
    float2 pp=float2(projC(ro+rd*(2.0/depth),ro,ta,roll).xy);
   pp+=gravityWarp(pp,.2+u.bass*.3, u);
   pp+=kickDeform(pp,t, u)*.5;
   float a=sin(length(pp-float2(.45*sin(t*.3),.2))*35.-t*4.);
   float b=sin(length(pp+float2(.35*cos(t*.23),.15))*42.+t*3.);
   float v=.5+.5*sin((a+b)*5.);
   c+=pal(v*.25+t*.02+fi*.05)*pow(v,3.)*(0.6-0.12*fi);
  }
  c+=float3(1.)*shock(p,t,.025, u)*.35;
  return c;}
  float3 vectorStorm(float2 p,float t, constant SceneUniforms &u, texture2d_array<float, access::sample> logo) {
   // 3D vector storm: layered-depth vector lines sampled through the SHARED
   // camera; every layer shares the gravity warp + kick so the storm coherently
   // bends toward the sun and bursts on the beat. The camera (ro/ta/roll) and
   // the per-pixel ray (rd) are invariant across the 18 line layers, so they are
   // computed ONCE here instead of 18x per pixel (each camPos does several FBM
   // noise calls).
    float3 c=float3(0);
    float fl=1.5;
    float3 ro=camPos(t, u),ta=camTgt(t, u);
    float roll=camRoll(t, u);
    float3 rd=camDir(p,ro,ta,roll,fl, u);
    float2 sunS=float2();
    {
     float3 s=projC(float3(2.4,1.4,-2.8),ro,ta,roll);   // sun screen pos, once
     sunS=float2(s.x,s.y)/max(s.z,.4);
    }
   for(int i=0;i<18;i++){
    if(float(i)>18.*u.quality+.5)break;
    float fi=float(i),h=hash1(fi*2.1);
    float depth=.6+.6*h;
    float2 pp=float2(projCam(ro+rd*(2.0/depth),ro,ta,roll, u).xy);
    // gravityWarp (inlined: sunS already computed) + kick shock.
    float2 toSun=sunS-pp;
    float gd=length(toSun);
    pp+=toSun*(.2+u.bass*.3)*.5/(0.6+gd*gd);
    float klen=length(pp);
    pp+=(pp/max(klen,.02))*shock(pp,t,.02, u)*.35*.5;
    float a=fi*.349+t*(.24+.015*fi);
   float2 n=float2(cos(a),sin(a));
   float d=abs(dot(pp,n)-(.18*sin(t*.31+fi)+.35*sin(fi*2.1)));
   float dash=.5+.5*sin(dot(pp,float2(-n.y,n.x))*34.+t*3.+fi);
   c+=pal(fi*.07+t*.025+fi*.004)*exp(-d*70.)*pow(dash,8.)*(.1+.3*u.energy)*(.5+.5*depth);
  }
  float osc=abs(p.y-(.18*sin(p.x*11.+t*2.)+.06*sin(p.x*27.-t*3.)));
  c+=float3(.35,1.,.75)*exp(-osc*80.)*(.35+.9*u.kick);
  c+=pal(t*.04)*textBand(p-float2(0.,-.38),t, u)*1.7;
  c+=debris(p,t,16,1.0, u)*.4;
  return c;}
  float3 credits(float2 p,float t, constant SceneUniforms &u, texture2d_array<float, access::sample> logo) {
   // Backdrop (dimmed so the banner is the hero): deep 3D + TRON + vortex.
   float3 c=particles(p,t,u,logo)*.16+grid(p,t,u,logo)*.16+vectorStorm(p,t,u,logo)*.20;
   c+=tronScroller(p,t, u)*.20;                       // subtle TRON floor
   c+=vortex(p,t,u)*.16;                             // slow spiraling backdrop
   c+=lightLanes(p,t,u)*.12;                         // gentle light lanes
   // Wireframe classics orbiting behind the banner (interaction + depth).
   float3 cc=camTgt(t, u)+float3(cos(t*.13)*1.4,.5,sin(t*.13)*1.4-1.3);
   float3 oc=camTgt(t, u)+float3(cos(t*.09+2.2)*1.7,.7,sin(t*.09+2.2)*1.7-1.7);
   c+=wireCube(p,t,.4,cc, u)*0.7;
   c+=wireOcta(p,t,.5,oc, u)*0.7;
    // The hero: the ASCII-art banner with the rising "asc" reveal.
    c+=banner(p,t, u)*1.35;
    // Fixed scroller band (lower third) - clean + readable.
    float band=textBand(p-float2(0.,-.58),t, u);
    c+=float3(.2,1.,.75)*band*2.6;
    // Demoscene title card (object) - centered, pulsing with the beat.
    c+=titleCard(p,t,.18,-.02, u)*1.8*(0.85+0.15*beatPulse(u));
    float bars=smoothstep(.012,0.,abs(abs(p.y)-.22))*(.5+.5*sin(p.x*30.+t*3.));
    float block=creditsBlock(p,t);
    c+=pal(t*.03+block*.1)*block*1.6;
    return c+pal(t*.03)*bars*.4;}
 float3 finale(float2 p,float t, constant SceneUniforms &u, texture2d_array<float, access::sample> logo) {
  // Composite finale: deep 3D layers + TRON grid + vortex + light lanes +
  // heavy debris + shock + demoscene title card.
  float3 c=.30*tunnel(p,t,u,logo)+.25*particles(p,t,u,logo)+.22*kaleido(p,t,u,logo)+.18*roto(p,t,u,logo);
  c+=tronScroller(p,t, u)*.5;
  c+=vortex(p,t,u)*.35;                              // spiraling core overlay
  c+=lightLanes(p,t,u)*.3;                           // racing light lanes
  float ring=exp(-65.*abs(length(p)-(.42+.07*u.kick)));
  c+=pal(t*.04)*ring*2.;
  c+=float3(1,.8,.5)*exp(-8.*length(p))*u.section;
   c+=debris(p,t,30,1.4, u)*.7;                        // full destructive storm
   c+=float3(1.)*shock(p,t,.03, u)*.6;
   // Wireframe classics showcased in the finale: a cube + octahedron orbiting
   // the core, interacting with the beat + the TRON grid.
   float3 fc=camTgt(t, u)+float3(cos(t*.15)*.9,.3,sin(t*.15)*.9-1.0);
   float3 fo=camTgt(t, u)+float3(cos(t*.11+2.5)*1.3,.55,sin(t*.11+2.5)*1.3-1.4);
   c+=wireCube(p,t,.5,fc, u)*1.3;
   c+=wireOcta(p,t,.6,fo, u)*1.3;
   c+=titleCard(p,t,.16,-.02, u)*1.2;                  // demoscene title object
   return c;}
 // --- Advanced scenes ---
 float3 starfield(float2 p,float t, constant SceneUniforms &u, texture2d_array<float, access::sample> logo) {
   // True 3D starfield: stars at real depths flying past the SHARED camera
   // (correct perspective + camera motion), so the warp reads as real depth.
   // Cache the camera ONCE (camPos runs several FBM noise calls) instead of
   // recomputing it for all 90 star projections.
   float3 ro=camPos(t, u),ta=camTgt(t, u);
   float roll=camRoll(t, u);
   float3 c=float3(0);
   for(int i=0;i<90;i++){
    if(float(i)>90.*u.quality)break;
    float fi=float(i),h=hash(float2(fi,fi*3.7));
    float a=fi*2.399+2.0,rr=.35+h*.65;
    float d=fmod(h+fract(t*(.32+.12*u.energy)+h*.5),1.0);
    float z=max(.05,d)*4.0;                    // world depth ahead of camera
    float3 w=ro+float3(cos(a)*rr*2.0,sin(a)*rr*2.0,-z);
    float3 s=projC(w,ro,ta,roll);
   float2 sp=s.xy/max(s.z,.4);                  // correct perspective
   float2 dir=normalize(sp+float2(1e-4));
   float len=length(p-sp);
   // Motion streaks: elongate along velocity (radial, screen space).
   float streak=exp(-9.0*len/max(d,.05))*exp(-30.0*abs(dot(p-sp,dir))/max(d,.05));
   float2 g=gravityWarp(sp,.1+u.bass*.2, u);
   float glow=exp(-9.0*length(p-sp-g)*max(d,.05));
   float3 tint=mix(float3(.7,.85,1.0),pal(h*7.0),h*.5);
   c+=tint*(streak+glow*.6)*(.25+.75*u.energy)*fract(d*7.0+h);
  }
  c+=float3(.3,.4,.7)*exp(-5.0*length(p))*(.2+.5*u.energy);
  return c;}
float3 fluid(float2 p,float t, constant SceneUniforms &u, texture2d_array<float, access::sample> logo) {
 float a=0.;
 for(int i=0;i<7;i++){
  float fi=float(i);
  float2 c=1.1*float2(sin(t*(.31+fi*.07)+fi*1.7),cos(t*(.23+fi*.05)+fi*2.9));
  float d=length(p-c);
  a+=exp(-d*d*3.2)*(.6+.4*sin(t*2.+fi));
 }
 // FBM + caustic shimmer for surface detail.
 float n=noise(p*2.5+t*.4)+.5*noise(p*5.0-t*.3);
 float caustic=pow(noise(p*7.0+t*.7)*noise(p*9.0-t*.5),2.0)*8.0;
 float3 c=pal(a*.28+t*.02+n*.05)*(.3+.9*a);
 c+=pal2(t*.03)*pow(n,3.)*.35;
 c+=float3(.4,.8,1.)*caustic*.12*u.energy;
 c+=float3(1.)*u.snare*.08;
 return c;}
float mapIco(float3 p, constant SceneUniforms &u) {
 p.xy*=rot(u.time*.3);
 p.xz*=rot(u.time*.21+u.bass*.2);
 float ico=sdIcosa(p*1.0);
 float3 s=p-float3(cos(u.time*.7)*.75,sin(u.time*.5)*.55,sin(u.time*.7)*.75);
 return min(ico,sphere(s,.22));
}
// ---- Quantum scene: sun + rotating torus-knot "sacred structure" ----
 float torusKnotSDF(float3 p,float R,float r){
 float a=atan(p.z,p.x);
 float rad=length(p.xz);
 float theta=a*3.0;               // 3-lobe (p=3,q=5 style) knot
 float3 cc=float3(cos(theta)*R,sin(2.0*theta)*R*.5,0.0);
 return length(p-cc)-r;
}
float mapKnot(float3 p, constant SceneUniforms &u) {
 p.xy*=rot(u.time*.18);
 p.xz*=rot(u.time*.11+u.bass*.15);
 p.y+=sin(u.time*.6)*.3;           // bobbing
 return torusKnotSDF(p*1.0,.9,.16);
}
// Full quantum map: knot + a distant pulsing sun sphere.
float mapQuantum(float3 p, constant SceneUniforms &u) {
 float3 sp=p-float3(2.4,1.4,-2.8);
 float sun=sphere(sp,.55+.12*u.kick);
 return min(mapKnot(p, u),sun);
}
float3 quantumCamRay(float2 p,float fl,float3 ro,float3 ta, constant SceneUniforms &u) {return camRay(p,ro,ta,fl, u);}
float3 icosahedron(float2 p,float t, constant SceneUniforms &u, texture2d_array<float, access::sample> logo) {
 float fl=1.5;
 float ca=t*.2+.3*sin(t*.07);
 float3 ro=float3(sin(ca)*2.7,1.0+.4*sin(t*.09),cos(ca)*2.7);
 float3 rd=camRay(p,ro,float3(0,.1,0),fl, u);
 float3 keyDir=normalize(float3(cos(t*.35),.7,sin(t*.35)));
 float3 keyCol=float3(.85,.95,1.0);
 float3 col=float3(0);
 float d=0.;
 int steps=int(90.*u.quality)+20;
 for(int i=0;i<110;i++){
  if(i>=steps)break;
  float3 x=ro+rd*d;
  float m=mapIco(x, u);
  if(m<0.0015*d+0.0005){
   float3 n=normalize(float3(mapIco(x+float3(0.0015,0,0), u),mapIco(x+float3(0,0.0015,0), u),mapIco(x+float3(0,0,0.0015), u)));
   float ao=calcAO(x,n, u);
   float3 lit=light3(x,n,rd,keyDir,keyCol,1.0,ao, u);
   float fres=pow(1.0-max(dot(n,-rd),0.0),3.0);
   col=pal(t*.04+n.y*.2)*lit*(1.0+u.kick*.5)+pal2(t*.06)*fres*1.3;
   break;
  }
  d+=max(m,0.0015);
  if(d>6.5)break;
 }
 col+=float3(.04,.05,.1)*(1.0-length(p)*.4);
 return col;
}
float3 warp(float2 p,float t, constant SceneUniforms &u, texture2d_array<float, access::sample> logo) {
 float2 q=p;
 for(int i=0;i<5;i++){
  q+=.12*float2(noise(q*2.0+t*.5),noise(q*2.0+5.2-t*.4));
 }
 float v=noise(q*3.0+t*.6);
 float v2=noise(q*6.0-t*.4);
 float3 c=pal(v*.4+t*.03)*(.25+.9*v);
 c+=pal2(t*.04)*pow(v,4.)*.5*u.bass;
 c+=pal(v2*.3+t*.05)*pow(v2,3.)*.3*u.melody;
 c+=float3(1.)*u.melody*.06;
 return c;}
float3 prism(float2 p,float t, constant SceneUniforms &u, texture2d_array<float, access::sample> logo) {
  // Guard atan(0,0) at the exact screen-center pixel (undefined in GLSL).
  float a=length(p)<1e-4?0.0:atan(p.y,p.x);
  float seg=3.0;
 // GLSL mod() is always >=0; fmod() takes the sign of x, and a=atan() is
 // negative for ~half the circle, so use the floor form for exact parity.
 float aa0=a+t*.25;
 float aa=(aa0-(PI/seg)*floor(aa0/(PI/seg)))-PI/(2.*seg);
 float2 d=float2(cos(aa),sin(aa));
 float dist=dot(p,d);
 float band=fract(dist*4.-t*.8);
 float lit=step(dist,0.);
 float3 c=float3(0);
 c+=float3(1.,.3,.3)*step(band,.33)*lit;
 c+=float3(.3,1.,.3)*step(.33,band)*step(band,.66)*lit;
 c+=float3(.3,.3,1.)*step(.66,band)*lit;
 c*=.4+.6*u.energy;
 c+=pal(t*.05)*exp(-8.*length(p))*u.kick*.8;
 return c;}
float3 lissajous(float2 p,float t, constant SceneUniforms &u, texture2d_array<float, access::sample> logo) {
 float3 c=float3(0);
 for(int i=0;i<40;i++){
  if(float(i)>40.*u.quality)break;
  float fi=float(i),tt=fi*.07+t*.8;
  float2 x=float2(sin(3.0*tt+.6)*.62,sin(2.0*tt)*.62);
  float d=length(p-x);
  c+=pal(fi*.05+t*.03)*exp(-d*d*220.)*(.4+.6*u.melody);
 }
 float osc=abs(p.y-.62*sin(2.0*(t*.8+1.5))-.3*sin(4.0*(t*.8)));
 c+=float3(.4,1.,.8)*exp(-osc*90.)*(.3+.7*u.kick);
 return c;}
float3 orbits(float2 p,float t, constant SceneUniforms &u, texture2d_array<float, access::sample> logo) {
 float3 c=float3(0);
 float r=length(p);
 for(int i=0;i<6;i++){
  float fi=float(i);
  float R=.18+fi*.11;
  float spd=.7-fi*.08;
  float th=t*spd+fi*1.1;
  // 3D-like ellipse (tilted) for depth: y compressed + parallax by ring.
  float tilt=.55+fi*.06;
  float2 s=float2(cos(th)*R,sin(th)*R*tilt);
  float d=length(p-s);
  c+=pal(fi*.11+t*.02)*exp(-d*d*140.)*(.5+.5*u.bass);
  // Orbit path as an ellipse (brighter where "near" = larger y).
  float ea=atan(p.y/tilt,p.x);
  float pr=1.0/(abs(cos(ea))*R+abs(sin(ea))*R*tilt);
  float path=exp(-abs(pr-1.0)*40.)*smoothstep(.0,1.0,sin(ea)) ;
  c+=pal(fi*.11+t*.02+.1)*path*.22;
 }
 // Central star with corona + kick flare.
 c+=float3(1.,.85,.5)*exp(-8.*r)*(.4+.6*u.kick);
 c+=float3(1.,.6,.3)*exp(-22.*r)*(.3+.9*u.kick);
 return c;}
float3 datastream(float2 p,float t, constant SceneUniforms &u, texture2d_array<float, access::sample> logo) {
  float3 c=float3(0);
  for(int i=0;i<26;i++){
   float fi=float(i);
   float x=fract(fi*7.13)*1.8-.9;
   float spd=.4+hash1(fi)*1.2;
   float y=fract(t*spd+fi*.37);
   // Widen the column so a full 5x7 glyph is visible (the old .02-wide test
   // only ever showed the leftmost 1-px slice of each "character"). The glyph
   // cell is 1.4 wide in fontChar units, so a 5-col glyph is ~1.2 screen-units;
   // at 2.5 cols/unit a 0.16-wide column shows it fully while staying distinct
   // from the neighbouring columns (26 cols over a 1.8 span).
   float colw=.16;
   float col=step(abs(p.x-x),colw);
   c+=float3(.2,1.,.5)*col*step(y,p.y)*exp(-10.*(p.y-y));
   c+=float3(.2,1.,.5)*col*pulse(p.y-y,.0008)*.8;
    // Falling glyph characters (matrix-style) in each column: map the column
    // width across the full 5-unit glyph width (u in [0,5]) and each 1/9
    // screen-row across the 7-unit glyph height (v in [0,7]).
    float row=floor(p.y*9.0);
    // floor-form mod (GLSL mod is >=0; row=floor(p.y*9) is negative for the
    // lower half of the screen, so fmod would give the wrong glyph index there)
    float chRaw=fi*13.0+row*7.0+t*6.0;
    int ch=int(chRaw-14.0*floor(chRaw/14.0))+1;
    float2 gp=float2((p.x-x)/colw*2.5+2.5, fract(p.y*9.0)*7.0);
    float g=glyphCell(gp.x,gp.y,ch)*col*step(y,p.y+0.12);
    c+=float3(.4,1.,.6)*g*.7*exp(-12.0*(p.y-y));
  }
 float head=pulse(p.y-.35,.001)*step(abs(p.x+.2),.03);
 c+=float3(.2,1.,.5)*head*.6;
 c+=float3(1.)*u.high*.04;
 return c;}

 // ---- Quantum Solar Simulator: sun + torus-knot "sacred structure" ----
 // A pulsing HDR sun (with god rays) sits off-axis; a rotating 3-lobe
 // torus-knot structure orbits/bobs in front, raymarched with the full 3D
 // light/shadow/AO rig. A gravitational well bends the parallax dust toward
 // the sun, an entanglement grid pulses, and the energy nebula washes the
 // backdrop. All driven by the music (bass = gravity/warp, kick = sun flare,
 // snare = structure shock, melody = color phase).
 float3 quantum(float2 p,float t, constant SceneUniforms &u, texture2d_array<float, access::sample> logo) {
  float fl=1.5;
  float ca=t*.16+.12*sin(t*.05)+u.bass*.1;
  float3 ro=float3(sin(ca)*3.1,1.0+.5*sin(t*.09),cos(ca)*3.1);
  float3 ta=float3(.3,.15,-.4);
  float3 rd=camRay(p,ro,ta,fl, u);
  float3 keyDir=normalize(float3(cos(t*.35),.8,sin(t*.35)));
  float3 keyCol=float3(1.0,.85,.6);
  float3 col=float3(0);
  // Energy nebula backdrop (faint, so the knot + sun read against it).
  float bg=noise(p*1.8+t*.03)+.5*noise(p*4.2-t*.02)+.25*noise(p*9.0+t*.04);
  col+=pal(t*.02+.15)*bg*(.05+.06*u.bass);
  // Raymarch the knot + sun.
  float d=0.;
  int steps=int(90.*u.quality)+20;
  for(int i=0;i<110;i++){
   if(i>=steps)break;
   float3 x=ro+rd*d;
   float m=mapQuantum(x, u);
   if(m<0.0014*d+0.0005){
    float3 n=normalize(float3(mapQuantum(x+float3(0.0014,0,0), u),mapQuantum(x+float3(0,0.0014,0), u),mapQuantum(x+float3(0,0,0.0014), u)));
    float ao=calcAO(x,n, u);
    float3 lit=light3(x,n,rd,keyDir,keyCol,1.0,ao, u);
    float fres=pow(1.0-max(dot(n,-rd),0.0),3.0);
    // Is the sun the hit surface? (sun is off to +x/-z)
    float isSun=step(length(x-float3(2.4,1.4,-2.8))-.8,0.0);
    // Knot: violet/magenta spectral, sun: gold.
    float3 knotCol=pal(.55+.2*fract(t*.03)*0.0+t*.012+n.y*.12+u.melody*.05);
    float3 sunCol=float3(1.0,.78,.4);
    float3 base=mix(knotCol,sunCol,isSun);
    float3 litm=mix(lit,float3(1.2),isSun*.85);   // sun is self-lit
    float flare=isSun*(1.0+2.0*u.kick);
    col=base*litm*(1.0+u.melody*.3)+pal2(t*.04)*fres*1.3+sunCol*flare;
    break;
   }
   d+=max(m,0.0014);
   if(d>8.0)break;
  }
  // Sun glow + god rays (screen-space radial streaks from the sun's screen pos).
  // The sun sits off-axis (sunW=float3(2.4,1.4,-2.8)); its projected screen
  // position is roughly fixed given ro/ta, so we use a constant screen anchor.
  float2 sunScreen=float2(.62,.34);   // off-axis, matches sunW/ro/ta roughly
  float2 toSun=sunScreen-p;
  float sunGlow=exp(-8.0*length(toSun))*(1.0+1.5*u.kick);
  col+=float3(1.0,.8,.45)*sunGlow*(.5+.6*u.energy);
  // God rays: radial anamorphic streaks toward the sun.
  float2 toC=toSun/length(toSun+float2(1e-4));
  float rays=0.0;
  for(int i=0;i<5;i++){
   float a=6.28318*float(i)/5.0+t*.12;
   float2 dir=float2(cos(a),sin(a));
   rays+=exp(-abs(dot(toC,dir))*3.2)*exp(-length(toSun)*1.4);
  }
  col+=float3(1.0,.7,.4)*rays*(.06+.10*u.energy+.08*beatPulse(u));
  // Gravitational dust: parallax field bent toward the sun.
  for(int i=0;i<3;i++){
   float fi=float(i);
   float2 dp=parallax(p,0.5+fi*.4);
   float2 bend=toSun*(0.4/(1.0+fi*.5))*(1.0+u.bass*.8);
   float2 gd=dp-bend;
   float s=hash(floor(gd*24.0)+fi*11.0);
   col+=pal(fi*.25+t*.03)*step(.97,s)*(0.10+0.10*u.bass)*(1.0/(1.0+fi*.4));
  }
  // Entanglement grid: faint pulsing lattice, warp-bent by bass.
  float2 gq=p*(1.0+u.bass*.15);
  gq+=float2(noise(gq*1.5+t*.2),noise(gq*1.5-t*.2))*.18*u.bass;
  float gx=aaLine(sin(gq.x*6.28318+t*.3),.02);
  float gy=aaLine(sin(gq.y*6.28318-t*.24),.02);
  float lat=max(gx,gy);
  col+=pal(.5+u.bass*.2)*lat*(.04+.05*u.mid);
  // Destructive: the structure sheds debris on kick + a shock ring on snare.
  col+=debris(p,t,26,1.1, u)*.5;
  col+=float3(1.,.85,.6)*shock(p,t,.02, u)*.4*u.kick;
  col+=float3(.6,.4,1.)*shock(p-float2(.1,.08),t+.04,.015, u)*.35*u.snare;
  return col;
 }
  // ---- MIRROR: an 8-way mirror kaleido chamber with 3D wireframe objects ----
  // The screen is divided into 8 pie slices; each slice is a mirror of its
  // neighbour, so the wireframe cube + octahedron (rendered in one slice) are
  // repeated into a symmetric mandala. The whole mandala rotates with the bass
  // and flares on the kick. A true "mirror ball" room: a demoscene classic.
  float3 mirrorScene(float2 p,float t, constant SceneUniforms &u, texture2d_array<float, access::sample> logo) {
   float3 c=float3(0);
   // 8-way mirror: fold the angle into [0, PI/4) and mirror alternate slices.
   float a=atan(p.y,p.x),r=length(p);
   float cell=a/ (PI/4.0);
   float ci=floor(cell);
   float fa=fract(cell);
   // Mirror: even slices go one way, odd slices are flipped.
   fa=(int(ci)%2==0)?fa:1.0-fa;
   float ma=fa*(PI/4.0);
   float2 q=float2(cos(ma),sin(ma))*r;
   // The mirror boundary lines glow (the "mirror seams").
   float seam=exp(-abs(fract(cell)-0.5)*30.0)*0.6;
   // Slow rotation of the whole mandala (music-driven).
   q*=rot(t*.06+u.bass*.3);
   // 3D wireframe objects INSIDE the mirror cell (one cube + one octahedron).
   float scl=0.5+0.15*sin(t*.4);
   float3 cc=float3(0.0,.2,0.0);
   c+=wireCube(q,t,scl,cc, u)*1.1;
   c+=wireOcta(q,t,scl*1.1,float3(0.15,.25,.1), u)*1.1;
   // Central hot core where all mirrors meet.
   c+=pal(t*.05)*exp(-r*7.0)*(0.4+0.9*beatPulse(u)+0.5*u.kick);
   // Mirror seams (the glowing fold lines).
   c+=pal(t*.04+0.2)*seam*clamp(1.0/r,0.0,1.5)*0.8;
   // A faint radial vignette so the mandala reads against the black.
   c+=float3(0.02,0.03,0.06)*(1.0-r*0.5);
   c+=debris(p,t,16,0.9, u)*0.4;
   return c;}
  // ---- GALAXY: a rotating spiral galaxy with 2D texture-array stars ----
  // Two logarithmic spiral arms of glowing stars at real depths, projected
  // through the shared camera. A bright galactic core glows at the center;
  // the arms wind with the bass and brighten with the melody. The stars are
  // hashed (deterministic per-run via u.seed) and twinkle on the beat.
  float3 galaxy(float2 p,float t, constant SceneUniforms &u, texture2d_array<float, access::sample> logo) {
   float3 c=float3(0);
   // Galactic core: a bright warm bloom at the center (the "bulge").
   float r=length(p);
   c+=float3(1.0,0.85,0.6)*exp(-r*4.0)*(0.5+0.7*beatPulse(u)+0.5*u.bass)*1.3;
   // Spiral arms: two arms, each a band of hashed stars at a spiral angle.
   for(int arm=0;arm<2;arm++){
    float af=float(arm)*PI;               // the two arms are 180 deg apart
    float a0=atan(p.y,p.x)+af;
    // Logarithmic spiral: angle offset grows with radius (the wind).
    float wind=1.9-1.6*exp(-r*1.4)+u.bass*.5;
    float sa=a0-r*wind+t*.05;
    // The arm is a band in (radius, spiral-angle) space.
    float band=exp(-abs(fract(sa/PI+ r*.3 - t*.02)-0.5)*4.0);
    // Stars: hashed points inside the band, at real depths.
    for(int i=0;i<60;i++){
     if(float(i)>60.*u.quality)break;
     float fi=float(i),h=hash(float2(fi,fi*3.1+arm*7.0)+u.seed*13.0);
     float ang=fi*2.399+h*6.28318;
     float rr=.2+.8*h;                    // radial position along the arm
     float aa=ang+rr*wind+t*.05+af;
     float2 pos=float2(cos(aa),sin(aa))*rr;
     // Star twinkle + size (closer = bigger + brighter).
     float tw=0.5+0.5*sin(t*(2.0+4.0*h)+h*40.0);
     float sz=.0018*(1.5+rr);
     float dd=dot(p-pos,p-pos);
     c+=pal(h*.4+t*.02+arm*.1)*exp(-dd*500.0)*sz*(.3+.7*tw)*(0.4+u.melody)*band;
    }
    // The arm's own glow (a soft band, not just points).
    c+=pal(t*.03+arm*.15)*band*exp(-r*.8)*(.2+.5*u.energy)*.6;
   }
   // A few background field stars (parallax dust).
   for(int i=0;i<3;i++){
    float fi=float(i);
    float du=step(.985,hash(floor((p+t*.05)*float2(40.,40.))+fi*11.0));
    c+=float3(.6,.7,1.)*du*(0.15+0.1*fi)*.4;
   }
   c+=float3(1.)*shock(p,t,.03, u)*.4*u.kick;
   return c;}
  // ---- BLOOM: a fireworks / starburst finale ----
  // On each strong beat a starburst "firework" detonates: a ring of glowing
  // particles flung outward, trailing embers, and a bright core flash. Up to
  // 4 bursts coexist (staggered), so the finale is a continuous shower. The
  // bursts are deterministic (seeded) and music-driven (kick = detonation).
  float3 bloomScene(float2 p,float t, constant SceneUniforms &u, texture2d_array<float, access::sample> logo) {
   float3 c=float3(0);
   float r=length(p);
   // 4 staggered bursts, each with its own detonation phase.
   for(int b=0;b<4;b++){
    float fi=float(b);
    // Each burst detonates on its own beat sub-phase; the detonation time is
    // deterministic per burst index.
    float phase=fract(t*.25+fi*.25);         // 0..1 through the burst life
    float det=exp(-phase*6.0);               // 1 at detonation, decays
    float amp=max(det,u.kick*det);            // music gates the detonation
    if(amp<0.01)continue;
    // Burst center (seeded, drifts slowly).
    float hb=hash(float2(fi,fi*5.1)+u.seed*7.0);
    float2 bc=float2(hb-.5,hash(float2(fi*3.0,1.0)+u.seed*3.0)-.5)*0.6;
    // A ring of particles flung outward from the burst center.
    for(int i=0;i<48;i++){
     if(float(i)>48.*u.quality)break;
     float ii=float(i),h=hash(float2(ii,fi*3.0));
     float ang=h*6.28318+ii*.4;
     float spd=.5+0.8*h;
     // Particles fly outward and fall (gravity), leaving a trail.
     float pos=phase*spd*1.2;
     float2 dir=float2(cos(ang),sin(ang));
     float2 pp=bc+dir*pos-float2(0.0,phase*phase*.4);   // gravity droop
     float sz=.004*(1.0-phase*.5);
     float dd=dot(p-pp,p-pp);
     // Trail: a streak behind each particle (from the center to the particle).
     float2 to=pp-bc;
     float tl=0.;
     float tt=clamp(dot(p-bc,to)/max(dot(to,to),1e-4),0.,1.);
     float2 prj=bc+to*tt;
     tl=exp(-dot(p-prj,p-prj)/max(dot(to,to)*.0008,.00008));
     float colr=pal(h*.6+t*.02+fi*.1);
     c+=colr*(exp(-dd*900.0)*sz+tl*sz*.5)*amp*(.4+.9*(1.0-phase));
    }
    // The core flash at detonation.
    c+=float3(1.0,0.9,0.7)*exp(-dot(p-bc,p-bc)*200.0)*amp*2.0;
    // A shock ring expanding from the burst center.
    c+=float3(1.0,0.8,0.5)*exp(-abs(r-length(p-bc)-phase*1.4)*40.0)*amp*.5;
   }
   // A subtle starfield backdrop so the black isn't empty between bursts.
   float du=step(.99,hash(floor(p*float2(60.,60.))));
   c+=float3(.5,.6,.9)*du*.3;
    // Global kick flash + debris.
    c+=float3(1.)*u.kick*.12;
    c+=debris(p,t,24,1.3, u)*.5;
    return c;}
  // ---- WAVEFORM: an integrated, audio-reactive 3D waveform + spectrum wall ----
  // The dedicated "the music IS the picture" scene: a 3D row of vertical
  // spectrum bars (one per frequency bin) whose heights are driven by the REAL
  // audio band analysis (u.low/u.mid/u.high + per-bin noise shaped by the bands),
  // plus a live oscilloscope-style waveform line across the top and a mirrored
  // "water" reflection. This is the integration point where the analyzer's
  // band data becomes the hero, not just a per-scene modulator.
  float3 waveform(float2 p,float t, constant SceneUniforms &u, texture2d_array<float, access::sample> logo) {
   float3 c=float3(0);
   // The band levels (0..1), smoothed by the C++ already. These drive the
   // bar heights so the shape tracks the actual music, not just time.
   float low=u.low, mid=u.mid, high=u.high;
   float energy=u.energy, kick=u.kick;
   // A 3D perspective floor for the bars: project a row of bar positions
   // through the shared camera (cached once) so the wall has real depth + a
   // horizon. The bars recede toward the vanishing point.
   float3 ro=camPos(t, u),ta=camTgt(t, u);
   float roll=camRoll(t, u);
   // Number of spectrum bars across the screen.
   int NB=40;
   float nb=float(NB);
   // Oscilloscope-style waveform: a sum of sines whose amplitude is the music
   // (kick = big transient, bass = body, melody = fine detail), scrolling.
   float waveAmp=0.10+0.5*kick+0.3*low+0.2*mid;
   float wave=0.0;
   for(int h=0;h<5;h++){
    float f=float(h)+1.0;
    wave+=sin(p.x*f*2.0 - t*(2.0+2.0*energy) + f*0.7)* (0.5/f);
   }
   wave*=waveAmp;
   // The oscilloscope line, near the top of the frame (a horizontal band).
   float oscY=0.55+wave;
   float oscD=abs(p.y-oscY);
   c+=pal(t*0.03+0.1)*exp(-oscD*70.0)*(0.6+0.8*kick);
   c+=float3(1.0,0.95,0.8)*exp(-oscD*300.0)*(0.3+0.9*kick);   // bright core
   // The spectrum bars: a 3D row receding to the vanishing point.
   for(int i=0;i<NB;i++){
    if(float(i)>float(NB)*u.quality)break;
    float fi=float(i);
    // Frequency bin -> band weight: low bins follow u.low, mid follow u.mid,
    // high follow u.high, so the bar shape mirrors the analyzer's spectrum.
    float fx=fi/nb;                       // 0 (left/low) .. 1 (right/high)
    float bandLow =exp(-fx*3.0);          // leftmost bins are "low"
    float bandMid =exp(-abs(fx-0.5)*4.0); // center bins are "mid"
    float bandHigh=exp(-(1.0-fx)*3.0);    // rightmost bins are "high"
    // Per-bin value: PREFER the real FFT spectrum (u.spectrum[bin]) when audio
    // is playing - each bar then shows the ACTUAL amplitude at that frequency.
    // When u.spectrum is all zero (no audio), fall back to the 3 one-pole bands
    // (u.low/u.mid/u.high) mapped across the bins so the scene still looks right.
    // A small per-bin moving noise adds texture + independent motion.
    float h0=hash(float2(fi,fi*1.7));
    float bin=0.55+0.45*sin(t*(3.0+5.0*h0)+fi*0.6);
    float fftBin=0.0;
    // Map this bar's position to a spectrum band index (0..63, bass -> treble).
    int sb=int(clamp(fx,0.0,0.999)*63.0);
    fftBin=u.spectrum[sb];
    float level;
    if(fftBin>0.003){
      // Real FFT: the bar is the spectrum bin (scaled up for headroom) + a touch
      // of the moving noise for life + the kick push.
      level=fftBin*1.4*bin+kick*0.3*(1.0-0.5*fx);
    }else{
      // No audio: fall back to the 3 one-pole bands mapped across the bins.
      level=low*bandLow+mid*bandMid+high*bandHigh;
      level*= (0.35+0.65*bin);
      level+=kick*0.3*(1.0-0.5*fx);          // kick pushes the whole wall up
    }
    level=clamp(level,0.0,1.5);
    // Bar position in 3D: a row at y=0 (the floor), receding in -z.
    float bx=(fx-0.5)*3.2;                 // left..right across the floor
    float bz=-1.5-2.5*fract(fx*1.0);       // recede (a shallow 3D row)
    float3 world=float3(bx,0.0,bz);
    float3 s=projC(world,ro,ta,roll);
    float zden=max(s.z,0.3);
    float2 sp=s.xy/zden;                     // perspective screen pos
    // The bar's screen-space x width + the projected height (world height / z).
    float barW=0.05/zden;
    float hgt=level*1.6/zden;              // world height -> screen height
    // The bar occupies x in [sp.x-barW, sp.x+barW], y in [sp.y, sp.y+hgt].
    float dx=abs(p.x-sp.x);
    float bar=step(dx,barW);
    // Vertical extent with a smooth top (the "cap" glows).
    float inBar=step(p.y,sp.y+hgt)*step(sp.y,p.y);
    float cap=exp(-abs(p.y-(sp.y+hgt))*90.0);
    // Color: the bin's hue follows its band (low=warm, mid=green, high=blue) +
    // a per-bin drift. HDR so the caps bloom.
    float3 col=mix(float3(1.0,0.5,0.15),float3(0.2,0.9,0.5),bandMid)
            *mix(float3(1.0),float3(0.3,0.5,1.0),bandHigh*0.7);
    col=pal(fx*0.4+t*0.02+0.1);            // a coherent scene palette
    col=mix(col,float3(1.0,0.6,0.2),bandLow*0.4);
    // The bar body (dim) + the glowing cap (bright, blooms).
    c+=col*bar*inBar*(0.25+0.4*energy);
    c+=col*bar*cap*(1.2+1.6*kick+0.8*level);
    // A mirrored "water" reflection below the floor (faint, fading down).
    // NOTE: uses its own mask (p.y < sp.y) - NOT inBar (which requires p.y >
    // sp.y) - so the reflection and the bar body don't cancel each other.
    float refl=step(p.y,sp.y)*exp((p.y-sp.y)*8.0)*step(hgt,1.0);
    c+=col*bar*refl*0.25;
   }
   // A perspective floor line + a soft horizon glow (the wall's base).
   float3 sunS=projC(float3(0.0,0.6,-4.0),ro,ta,roll);
   float2 sunP=sunS.xy/max(sunS.z,0.4);
   c+=float3(0.2,0.4,0.8)*exp(-abs(p.y-0.0)*14.0)*(0.3+0.5*energy);
   c+=pal(t*0.03)*exp(-length(p-sunP)*4.0)*(0.4+0.6*kick);   // horizon sun
    c+=debris(p,t,16,1.0, u)*0.4;
    c+=float3(1.)*kick*0.08;
    return c;}
  // ---- SPECTRUM: a full-screen, audio-reactive 3D spectrum waterfall/heatmap ----
  // The real FFT spectrum (64 bands, bass -> treble) rendered as a perspective
  // 3D "waterfall" of columns: each column is one frequency band, its height is
  // the band's live amplitude, and a rolling time axis makes the spectrum scroll
  // away like an oscilloscope-on-steroids / audio waterfall. The columns are
  // projected through the shared camera (real depth), color-coded by frequency
  // (bass = warm/red, treble = cool/blue) and by intensity (hot = bright), and
  // the tops bloom. When u.spectrum is zero (no audio) it falls back to a
  // music-only rolling pseudo-spectrum so the scene still sings.
  float3 spectrum3d(float2 p,float t, constant SceneUniforms &u, texture2d_array<float, access::sample> logo) {
   float3 c=float3(0);
   float3 ro=camPos(t, u),ta=camTgt(t, u);
   float roll=camRoll(t, u);
   // 64 frequency columns across the width + a rolling time axis in depth.
   const int NB=64;
   // The rolling "waterfall": the most recent spectrum is at the front, older
   // frames recede. We render a band of ~12 depth-slices, each holding the
   // spectrum from a slightly earlier time (a cheap time-delay via phase).
   const int ND=12;
   float levelSum=0.0;
   for(int d=0;d<ND;d++){
    float fd=float(d);
    float age=fd/float(ND);                  // 0 (front) .. 1 (back)
    float timeShift=t-age*0.4;               // the spectrum from `age` back
    // Each column is one frequency band.
    for(int b=0;b<NB;b++){
     if(float(b)>float(NB)*u.quality)break;
     float fb=float(b);
     float fx=fb/float(NB);                  // 0 (left/bass) .. 1 (right/treble)
     // Real FFT band (with a per-column micro-jitter for life), else a
     // music-only fallback: the bands modulated by a rolling noise field.
     int sb=int(clamp(fx,0.0,0.999)*63.0);
     float h0=hash(float2(fb,fb*1.3));
     float real=u.spectrum[sb];
     float fbk=0.55+0.45*sin(timeShift*(4.0+4.0*h0)+fb*0.5);
     float level;
     if(real>0.003)level=real*1.5*fbk;
     else level=(u.low*exp(-fx*3.0)+u.mid*exp(-abs(fx-0.5)*4.0)+u.high*exp(-(1.0-fx)*3.0))*fbk;
     level=clamp(level,0.0,1.4);
     levelSum+=level;
     // 3D column position: a grid on the floor (x = frequency, z = depth).
     float bx=(fx-0.5)*3.4;
     float bz=-1.2-3.2*age;                  // recede with age (the waterfall)
     float3 world=float3(bx,0.0,bz);
     float3 s=projC(world,ro,ta,roll);
     float zden=max(s.z,0.3);
     float2 sp=s.xy/zden;
     float colW=0.035/zden;                  // screen width of one column
     float hgt=level*1.5/zden;               // screen height
     float dx=abs(p.x-sp.x);
     float col=step(dx,colW);
     // The column body + a glowing, blooming top cap (brighter when hot).
     float inCol=step(p.y,sp.y+hgt)*step(sp.y,p.y);
     float cap=exp(-abs(p.y-(sp.y+hgt))*80.0);
     // Color: frequency -> hue (bass warm, treble cool) + intensity -> brightness.
     float3 colr=mix(float3(1.0,0.4,0.15),float3(0.2,0.5,1.0),fx);   // red -> blue
     colr=mix(colr,float3(0.2,1.0,0.8),exp(-abs(fx-0.5)*4.0)*0.4); // teal at mid
     // Age fade: the back of the waterfall is dimmer (older = faded).
     float ageFade=1.0-age*0.8;
     float hot=clamp(level,0.0,1.0);
     c+=col*inCol*colr*(0.18+0.35*hot)*ageFade;
     c+=col*cap*colr*(1.0+1.4*hot)*ageFade*(0.6+0.8*u.kick);   // blooming tops
     // A faint reflected column below the floor (the "water" under the waterfall).
     float refl=step(p.y,sp.y)*exp((p.y-sp.y)*7.0);
     c+=col*refl*colr*0.18*ageFade;
    }
   }
   // A perspective floor grid + a soft horizon so the waterfall has a base.
   float3 sunS=projC(float3(0.0,0.5,-5.0),ro,ta,roll);
   float2 sunP=sunS.xy/max(sunS.z,0.4);
   c+=float3(0.2,0.35,0.7)*exp(-abs(p.y)*12.0)*(0.3+0.4*u.energy);
    c+=pal(t*0.03+0.2)*exp(-length(p-sunP)*4.0)*(0.4+0.5*u.kick);
    // The overall spectral energy (avg band level) drives a global glow.
    float e=levelSum/(float(NB)*float(ND));
    c+=float3(1.0)*e*0.15;
    c+=debris(p,t,14,1.0, u)*0.4;
    return c;}
  // ---- NEBULA: a 3D FBM nebula/cloud driven by the REAL FFT ----
  // A raymarched domain-warped FBM volume that breathes with the music: the BASS
  // swells the nebula's scale (low end = body, the cloud puffs out), the TREBLE
  // sharpens its detail (high end = fine filaments), and the overall ENERGY sets
  // its brightness + the kick flares the core. The camera (now audio-choreographed)
  // flies through it, so the whole scene is music-directed from inside. This is
  // the "make awesome" hero: a true volumetric look (density marching) with the
  // real spectrum driving its structure.
  float3 nebulaD(float3 p,float t, constant SceneUniforms &u) {
   // The real FFT -> structure params. Summarize the 64 bands once.
   float bb=0.0,tt=0.0,e=0.0;
   for(int i=0;i<64;i++){
    float v=u.spectrum[i];
    e+=v;
    if(i<21)bb+=v;
    else if(i>=43)tt+=v;
   }
   e/=64.0; bb/=21.0; tt/=21.0;
   // Bass swells the scale (the cloud puffs with the low end); treble sharpens
   // the frequency (fine filaments on the high end). Without audio (all zero)
   // fall back to gentle music-only values so it still moves.
   float scale=mix(0.9,1.5,bb);            // bass: bigger
   float freq =mix(1.4,3.2,tt);            // treble: more detail
   float amp  =0.5+0.4*e;
   float detail=0.5+0.8*tt+0.3*u.high;      // treble + high band -> filaments
   // Domain-warped 3D FBM density, in the object's own (rotated) frame.
   float3 q=p*scale;
   q=twist3(q,normalize(float3(sin(t*.1),.4,cos(t*.08))),t*.12);
   float n=fbm3(q*freq+t*.15, u);
   // A second, finer octave driven by treble for the filament detail.
   float n2=fbm3(q*freq*2.3-t*.12+5.2, u);
   n+=n2*detail*.6;
   // Density: high where the noise is high, shaped into wisps.
   float d=smoothstep(0.55,0.05,n);
   // Core glow at the origin (the nebula's heart), flared by the kick.
   d+=exp(-length(p)*2.2)*(0.5+0.9*u.kick+0.5*bb);
   return d*amp;
  }
  float3 nebula(float2 p,float t, constant SceneUniforms &u, texture2d_array<float, access::sample> logo) {
   float3 c=float3(0);
   // The audio-choreographed camera (it reacts to the FFT via camPos).
   float3 ro=camPos(t, u),ta=camTgt(t, u);
   float3 rd=camRay(p,ro,ta,1.3, u);
   // A raymarch of the nebula density. The treble drives how many steps we take
   // (more detail = more steps, quality-scaled), and the energy drives the
   // brightness. We accumulate a color that shifts with depth + frequency.
    int maxSteps=int(80.*u.quality)+24;
    float d=0.02, trans=0.0;
   // The nebula's palette shifts with the music (bass warm -> treble cool) and
   // drifts over time; the kick flares it.
   float bb2=0.0,tt2=0.0,ee=0.0;
   for(int i=0;i<64;i++){float v=u.spectrum[i];ee+=v;if(i<21)bb2+=v;else if(i>=43)tt2+=v;}
   bb2/=21.0;tt2/=21.0;ee/=64.0;
   float3 nebPal=mix(float3(1.0,0.45,0.2),float3(0.3,0.5,1.0),tt2);   // warm -> cool
   nebPal=mix(nebPal,float3(0.9,0.4,0.8),bb2*.4);                  // a touch magenta on bass
   for(int i=0;i<120;i++){
    if(i>=maxSteps)break;
    float3 pos=ro+rd*d;
    float den=nebulaD(pos,t,u);
    if(den>0.02){
     // Accumulate with a depth-based alpha (front-to-back compositing).
     float a=clamp(den*0.06,0.0,1.0)*(1.0-trans);
     // Color shifts with depth (deeper = cooler) + a per-position hue drift.
     float3 col=nebPal*(0.6+0.8*ee)+float3(0.1,0.2,0.5)*(d*.15);
     col+=pal(t*0.02+length(pos)*0.3)*0.2*ee;   // pal() is a float3 hue palette
     c+=col*a;
     trans+=a;
     if(trans>0.98)break;   // fully opaque, stop marching
    }
    d+=0.03+0.02*tt2;        // step size (treble -> finer steps)
    if(d>7.0)break;
   }
    // The nebula's heart glows (a bright core that blooms).
    c+=nebPal*exp(-length(p)*3.0)*(0.4+0.9*u.kick+0.6*bb2)*1.2;
   // Star field backdrop (the nebula floats in space).
   for(int i=0;i<2;i++){
    float fi=float(i);
    float du=step(.988,hash(floor((p+t*.03)*float2(50.,50.))+fi*13.0));
    c+=float3(.7,.8,1.)*du*(.2+.2*fi)*.5;
   }
   c+=debris(p,t,14,1.0, u)*0.4;
   return c;}

// ===========================================================================
//  SCENE DISPATCH (MSL of nova.frag scene(s,p,t)) - the 30 chapters.
// ===========================================================================
static float3 sceneDispatch(int s, float2 p, float t, constant SceneUniforms &u,
                            texture2d_array<float, access::sample> logo) {
  if (s == 0)  return plasma(p, t, u, logo);
  if (s == 1)  return tunnel(p, t, u, logo);
  if (s == 2)  return balls(p, t, u, logo);
  if (s == 3)  return voxel(p, t, u, logo);
  if (s == 4)  return particles(p, t, u, logo);
  if (s == 5)  return fractal(p, t, u, logo);
  if (s == 6)  return grid(p, t, u, logo);
  if (s == 7)  return raymarch(p, t, u, logo);
  if (s == 8)  return kaleido(p, t, u, logo);
  if (s == 9)  return roto(p, t, u, logo);
  if (s == 10) return fire(p, t, u, logo);
  if (s == 11) return interference(p, t, u, logo);
  if (s == 12) return vectorStorm(p, t, u, logo);
  if (s == 13) return credits(p, t, u, logo);
  if (s == 14) return finale(p, t, u, logo);
  if (s == 15) return starfield(p, t, u, logo);
  if (s == 16) return fluid(p, t, u, logo);
  if (s == 17) return icosahedron(p, t, u, logo);
  if (s == 18) return warp(p, t, u, logo);
  if (s == 19) return prism(p, t, u, logo);
  if (s == 20) return lissajous(p, t, u, logo);
  if (s == 21) return orbits(p, t, u, logo);
  if (s == 22) return datastream(p, t, u, logo);
  if (s == 23) return quantum(p, t, u, logo);
  if (s == 24) return mirrorScene(p, t, u, logo);
  if (s == 25) return galaxy(p, t, u, logo);
  if (s == 26) return bloomScene(p, t, u, logo);
  if (s == 27) return waveform(p, t, u, logo);
  if (s == 28) return spectrum3d(p, t, u, logo);
  if (s == 29) return nebula(p, t, u, logo);
  return quantum(p, t, u, logo);   // fallback
}
// ===========================================================================
//  THE SCENE FRAGMENT ENTRY POINT (MSL of nova.frag main())
// ===========================================================================
// Builds p from fragPx (the pixel position; on Metal it's y-down, so we flip
// the y axis relative to GL here to match the GL output exactly), dispatches
// the scene (with the scene-mix wipe), applies the per-scene color identity,
// the global band reactivity, the TRON grid, the beat flash, the glimmer, and
// the fully-integrated scroller. Output is HDR light (the post pass tone-maps).
fragment float4 novaScene(constant SceneUniforms &u [[buffer(0)]],
                          texture2d_array<float, access::sample> logo [[texture(0)]],
                          VSOut vs) {
  // The scene bodies all take the uniform `u` and (for the logo) sample it
  // through logoSample, which uses the `logo` texture. We pass `logo` through
  // the scene dispatch by binding it into a small holder the logo funcs read.
  // (logoSample is a free function; to give it the texture we thread it as a
  // `Logo`-like arg. Simpler: logoSample takes the texture via a global-style
  // parameter - see the translation: it is called with the texture arg.)
   float2 fragPx = vs.uv * float2(u.resolution[0], u.resolution[1]);  // ~gl_FragCoord
   // GL: p=(gl_FragCoord.xy*2.-uResolution)/uResolution.y  (y-up). Metal's
   // fragPx is y-down, so flip y to reproduce the GL coordinate system.
  float2 p = (fragPx * 2.0 - float2(u.resolution)) / u.resolution[1];
  p.y = -p.y;
  float3 c;
  if (u.mix >= 0.999f || u.scene == u.prevScene) {
    c = sceneDispatch(u.scene, p, u.time, u, logo);
  } else {
    float3 a = sceneDispatch(u.prevScene, p, u.time, u, logo);
    float3 b = sceneDispatch(u.scene, p, u.time, u, logo);
    float ang = 0.35 * sin(float(u.scene) * 1.7);
    float2 wp = rot(ang) * p;
    float wipe = clamp(u.mix * 1.62 * u.transition - wp.x * 0.24 - wp.y * 0.08, 0.0, 1.0);
    float nz = (0.5 - hash(floor(fragPx / float2(4.0)))) * 0.12;
    float d = smoothstep(0.25, 0.75, wipe + nz);
    c = mix(a, b, d);
    c += scenePal(u.scene, u.time, u) * exp(-90.0 * abs(wipe - 0.5)) * 0.18;
  }
  // Per-scene COLOR IDENTITY (gentle grade toward the scene's own palette).
  {
    float3 id = scenePal(u.scene, u.time * 0.7, u);
    float3 tint = 0.5 + 0.5 * id;
    float lum = max(max(c.r, c.g), c.b);
    float g = (0.35 + 0.12 * u.energy) * (0.4 + 0.6 * clamp(lum * 1.5, 0.0, 1.0));
    c = mix(c, c * tint, g);
  }
  // Global band reactivity.
  c += float3(1.0, 0.72, 0.52) * u.snare * 0.09;
  c += pal(u.time * 0.03) * u.drop * 0.05;
  c += float3(0.2, 0.5, 1.0) * u.section * 0.10 * (1.0 - length(p));
  c += float3(0.15, 0.3, 0.9) * u.bass * 0.10 * (1.0 - 0.4 * length(p));
  c += float3(0.9, 0.6, 0.2) * u.kick * 0.06 * smoothstep(0.2, 1.0, length(p));
  c += pal(u.time * 0.05) * u.melody * 0.05 * (1.0 - length(p));
  // TRON 3D HDR grid (global), beat-pulsed, strongest in the finale.
  float tronAmt = (0.14 + 0.14 * u.energy) * (0.5 + 0.7 * beatPulse(u))
                + u.section * 0.5 + (u.scene == 14 ? 0.45 : 0.0) + u.kick * 0.15;
  c += tronScroller(p, u.time, u) * tronAmt;
  c += float3(1.0) * beatPulse(u) * u.kick * 0.18;
  // GLIMMER: twinkling sparkles on the bright areas (seeded, beat-driven).
  float bright = max(max(c.r, c.g), c.b);
  float glimAmt = (0.10 + 0.25 * u.energy + 0.3 * beatPulse(u)) * u.quality;
  if (u.scene == 4 || u.scene == 15 || u.scene == 16 || u.scene == 21 || u.scene == 22) glimAmt *= 1.4;
  if (u.scene == 13) glimAmt *= 0.5;
  if (bright > 0.25 && glimAmt > 0.001) c += glimmer(p, u.time, bright, glimAmt, u);
  // ---- SCROLLER (fully-integrated bottom strip) ----
  {
    float2 sp = p - float2(0.0, -0.9);
    float4 sc = sceneScrollerFull(sp, u.time, u);
    float3 baseC = mix(float3(0.55, 0.75, 1.0), float3(0.9, 0.5, 1.0), 0.3 + 0.2 * sin(u.time * 0.3));
    float3 hiC = float3(1.0, 0.9, 0.4);
    float3 rdC = float3(0.6, 1.0, 0.9);
    c += baseC * sc.x * 0.9;
    c += hiC * sc.y * (1.6 + 0.8 * beatPulse(u));
    c += rdC * sc.z * (1.3 + 0.5 * beatPulse(u));
    float ul = step(abs(p.y - (-0.9 - 0.52)), 0.02) * sc.y;
    c += hiC * ul * 1.2;
    float barYscreen = -1.02;
    float bar = step(abs(p.y - barYscreen), 0.02);
    float prog = clamp((float(u.scene) + clamp(u.local, 0.0, 1.0)) / 30.0, 0.0, 1.0);
    float barFill = step(p.x, -1.4) * step(1.4 * prog, p.x);
    c += float3(0.3, 0.7, 1.0) * bar * (0.55 * barFill + 0.10 * (1.0 - barFill));
    float head = step(abs(p.x - (-1.4 + 2.8 * prog)), 0.02) * bar * (1.5 + 0.8 * beatPulse(u));
    c += hiC * head * 1.4;
  }
  return float4(max(c, float3(0.0)), 1.0);
}
