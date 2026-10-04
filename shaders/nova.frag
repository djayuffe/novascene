#version 410
out vec4 fragColor; in vec2 uv;
uniform vec2 uResolution;
uniform float uTime,uBeat,uBeatPhase,uKick,uSnare,uHat,uBass,uMelody,uEnergy,uDrop,uMix,uSection,uLocal,uQuality,uTransition,uStereo,uLow,uMid,uHigh;
uniform int uScene,uPrevScene;
uniform float uSeed;   // per-run variation seed (0..1): every play varies
// Real FFT spectrum: 64 log-spaced bands (bass -> treble), 0..1 each. Drives
// the Waveform scene's bars and the Spectrum scene's heatmap. When audio is
// playing this is the actual per-frequency content; without audio it is zero
// and the scenes fall back to their music-only (uLow/uMid/uHigh) modulation.
 uniform float uSpectrum[64];
 // Stereo-pan of the audio (-1 = left, 0 = center, +1 = right), smoothed. The
 // 3D camera drifts toward the dominant channel (the "stereo image" widens the
 // view); mono audio stays centered. Set from the audio thread's per-channel
 // level comparison.
 uniform float uPan;
// Optional pre-rendered UBER logo cards (all 20 in UBER_Fullscreen_Logo_Pack,
// uploaded as a 2D texture array - one layer per card). uLogoValid=0 -> no
// image loaded, fall back to the shader-drawn logo. The opener cycles through
// the cards in order; each gets 1/uLogoCount of the opener, with its own
// transition effect woven between adjacent cards.
uniform sampler2DArray uLogo;
uniform int uLogoValid;
uniform float uLogoCount;   // number of loaded cards (1..20)
uniform vec2 uLogoAspect;   // (w/h) of the cards (they're all 1920x1080 = 16:9)
#define PI 3.14159265359

float hash(vec2 p){return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453123);}
float hash1(float p){return fract(sin(p*127.1)*43758.5453123);}
float noise(vec2 p){
 vec2 ip=floor(p);
 vec2 fp=fract(p);
 vec2 u=fp*fp*(3.0-2.0*fp);
 float c00=hash(ip);
 float c10=hash(ip+vec2(1.0,0.0));
 float c01=hash(ip+vec2(0.0,1.0));
 float c11=hash(ip+vec2(1.0,1.0));
 float x0=mix(c00,c10,u.x);
 float x1=mix(c01,c11,u.x);
 return mix(x0,x1,u.y);
}
mat2 rot(float a){float c=cos(a),s=sin(a);return mat2(c,-s,s,c);}
vec3 pal(float t){return .48+.52*cos(6.28318*(vec3(.02,.30,.58)+t));}
vec3 pal2(float t){return .5+.5*cos(6.28318*(vec3(.33,.50,.10)+t*vec3(1.,.9,.7)));}

// ---- Per-run VARIATION (uSeed) + per-scene COLOR + GLIMMER system ----
// Every play of the show should look different: uSeed (0..1, set once per run)
// offsets the palettes, the noise fields, and the glimmer so the demo varies
// between runs instead of being identical. sceneCol() gives each of the 24
// scenes its OWN color identity (a distinct palette offset + hue drift), so
// scenes stop all looking like the same blue-purple cosine blob.
float vnoise(vec2 p){return noise(p+vec2(uSeed*61.7,uSeed*83.3));}   // seeded noise
// Forward decls: glimmer() below uses pulse() and beatPulse() before their
// definitions (GLSL 4.10 does not auto forward-declare).
float pulse(float x,float w);
float beatPulse();
// Per-scene palette: a distinct HUE per scene + a per-run seed offset + a
// slow time drift. Uses a proper hue rotation on a fixed triadic base so the
// 24 scenes are clearly spread around the color wheel (each scene has its own
// identity color), yet still drift over time for a living look. HDR-friendly
// (can exceed 1.0 for bloom).
vec3 scenePal(int s,float t){
 float f=float(s);
 // 24 scenes spread evenly around the wheel (1/24 = 15deg each) + a larger
 // golden-angle scatter so no two scenes land on the same hue; per-run seed.
 float hue=f*(1.0/24.0)+f*0.127+uSeed*0.4;
 // Build a saturated color from hue via a 3-lobe cosine (full-saturation),
 // then drift the hue slowly with time + a bit with the music.
 float h=hue+t*0.02+uKick*0.03;
 vec3 c=vec3(
   max(0.0,cos(6.28318*(h+0.00))),
   max(0.0,cos(6.28318*(h-0.333))),
   max(0.0,cos(6.28318*(h-0.667))));
 c=normalize(c+0.001);                    // full-saturation base (0..1)
 // A second harmonic for richness + a brightness floor so it's not neon-only.
 float sat=0.75+0.25*sin(t*0.3+f);
 c=mix(vec3(0.4),c,sat);
 return c*(1.0+0.25*uEnergy);             // HDR headroom on energetic scenes
}
// Convenience: scene-palette colored by a brightness `v`.
vec3 sCol(int s,float t,float v){return scenePal(s,t)*v;}
// GLIMMER: sparse, twinkling sparkle highlights on the BRIGHT areas of the
// frame (lens glints / star sparkles). Cheap: a few hash-driven points per
// "cell" that only fire where the input is already bright, pulsing on the beat
// and shimmering with time. `b` = the local brightness driving where glints
// appear; `amt` = overall intensity (0..1). Returns additive HDR light.
vec3 glimmer(vec2 p,float t,float b,float amt){
 if(amt<=0.001)return vec3(0.0);
 vec3 g=vec3(0.0);
 // Two sparkle scales (fine + coarse) for a layered glint field.
 for(int k=0;k<2;k++){
  float fk=float(k);
  float scl=18.0+fk*26.0;                     // cells per screen unit
  vec2 cell=floor(p*scl);
  float h=hash(cell+vec2(uSeed*37.0,fk*11.0));
  // Only a sparse fraction of cells host a glint this frame.
  float gate=step(0.86+0.1*fk,h);
  // A glint lives at a hash position inside the cell, twinkling in time.
  vec2 gp=fract(vec2(h*57.0,h*91.0))-0.5;
  vec2 lp=(p*scl)-cell-gp;
  vec2 d=lp*vec2(1.0,1.0);
  float tw=0.5+0.5*sin(t*(3.0+4.0*h)+h*40.0);   // twinkle
  float core=pulse(length(d),0.02+0.03*(1.0-tw));
  // Gate on the input brightness so glints only appear on lit areas.
  float on=step(0.25, b*(0.6+0.8*tw));
  vec3 gc=pal2(t*0.05+h*0.5)*scenePal(uScene,t)*1.5;
  g+=gc*core*tw*on*(0.6+0.6*beatPulse())*(0.5+fk*0.4)*amt;
 }
 return g;
}
// Scene shader outputs HDR (unbounded) light; tone-mapped in the post pass.
float aaLine(float d,float w){return 1.-smoothstep(w,w+max(fwidth(d),.0015),d);}
float pulse(float x,float w){return exp(-x*x/max(.0001,w));}
// Forward declaration: beatPulse is used by titleCard / camera helpers before
// its definition below (GLSL 4.10 does not auto forward-declare).
float beatPulse();

// ---- SDF primitives ----
float sphere(vec3 p,float r){return length(p)-r;}
float torus(vec3 p,vec2 t){vec2 q=vec2(length(p.xz)-t.x,p.y);return length(q)-t.y;}
float sdIcosa(vec3 p){
 float s=1.0;
 for(int i=0;i<4;i++){
  float k=abs(dot(p,normalize(vec3(1.0,0.5698,0.5698))));
  p*=abs(k)<0.5?vec3(-1.0,1.0,1.0):vec3(1.0,-1.0,1.0);
  s*=2.0;
 }
 return dot(p,normalize(p))*s-0.9;
}
// Mandelbulb distance estimator (power 8) in its own (rotated) frame.
vec2 mapMandelbulb(vec3 p){
  vec3 z=p;float dr=1.0;float r=1e-4;   // floor r so 1/r and log(r) never NaN
  for(int i=0;i<12;i++){
   r=length(z)+1e-6;
   if(r>2.0)break;
   // Clamp the acos inputs to [-1,1] (z.z/r can exceed 1 in floating point,
   // which would return NaN and poison the whole fractal on origin hits).
   float th=acos(clamp(z.z/r,-1.0,1.0))+8.0*acos(clamp(z.x/r,-1.0,1.0));
   float ph=atan(z.y,z.x)+8.0*th;
   float zr=pow(r,8.0);
   dr=pow(r,7.0)*8.0*dr+1.0;
   z=zr*vec3(cos(th),sin(ph)*sin(th),cos(ph)*sin(th))+p;
  }
  return vec2(0.5*log(max(r,1e-4))*r/dr,r);
}
// Raymarched-object maps (used by raymarch + icosahedron + their shadow/AO).
float mapPrim(vec3 p){
 p.xz*=rot(uTime*.24);
 p.xy*=rot(uTime*.13);
 return min(torus(p,vec2(.8,.19)),sphere(p+vec3(sin(uTime)*.35,0,0),.36));
}
float mapMandel(vec3 p){
 p.xz*=rot(uTime*.18);
 p.xy*=rot(uTime*.07);
 return mapMandelbulb(p).x;
}

// ---- 3D camera (translation + orbit) ----
vec3 camRay(vec2 p,vec3 ro,vec3 ta,float fl){
 vec3 fw=normalize(ta-ro);
 // Pick a reference axis NOT parallel to fw to build a stable right/up basis.
 // Using a fixed vec3(0,1,0) makes cross() zero (and normalize -> NaN) when the
 // camera looks straight up/down (gimbal lock), which poisons the whole frame.
 vec3 ref=abs(fw.y)<0.99?vec3(0,1,0):vec3(1,0,0);
 vec3 rt=normalize(cross(fw,ref));
  vec3 up=cross(rt,fw);
  // Music-reactive FOV: on a kick the focal length grows a touch (the lens
  // "dolls in"), so the ray widens slightly and the object stays centered -
  // a subtle punch on every kick for all the raymarched 3D scenes.
  float flk=fl*(1.0+0.06*uKick);
  return normalize(rt*p.x+up*p.y+fw*flk);
 }
// Forward declaration: light3 below calls softShadow before its definition.
float softShadow(vec3 ro,vec3 rd,float steps);
// ---- 3D lighting: key + cool fill + rim + fresnel, with shadow + AO ----
vec3 light3(vec3 p,vec3 n,vec3 rd,vec3 keyDir,vec3 keyCol,float shadowOn,float ao){
 float dif=max(dot(n,keyDir),0.0);
 float fill=max(dot(n,normalize(vec3(.4,-.3,.6))),0.0);
 float rim=pow(1.0-max(dot(n,-rd),0.0),3.0);
 float sh=shadowOn>0.5?softShadow(p+0.02*n,keyDir,8.0):1.0;
 vec3 c=keyCol*dif*sh*2.2+vec3(.3,.4,.6)*fill*.5+vec3(.5,.7,1.0)*rim*1.3;
 return c*ao;
}
// Soft shadow (needs mapPrim/mapMandel declared first - see below).
float softShadow(vec3 ro,vec3 rd,float steps){
 float res=1.0,t=0.02;
 for(int i=0;i<steps;i++){
  float h=mapPrim(ro+rd*t);
  res=min(res,10.0*h/t);
  t+=clamp(h,0.01,0.2);
  if(h<0.001||t>3.5)break;
 }
 return clamp(res,0.0,1.0);
}
float calcAO(vec3 p,vec3 n){
 float occ=0.,sca=1.0;
 for(int i=0;i<5;i++){
  float h=0.02+0.11*float(i);
  occ+=(h-mapPrim(p+n*h))*sca;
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
 if(ch==1){int r[7]=int[7](14,17,17,31,17,17,17);return r[y];}
 if(ch==2){int r[7]=int[7](30,17,17,30,17,17,30);return r[y];}
 if(ch==3){int r[7]=int[7](14,17,16,16,16,17,14);return r[y];}
 if(ch==4){int r[7]=int[7](30,17,17,17,17,17,30);return r[y];}
 if(ch==5){int r[7]=int[7](31,16,16,30,16,16,31);return r[y];}
 if(ch==6){int r[7]=int[7](31,16,16,30,16,16,16);return r[y];}
 if(ch==7){int r[7]=int[7](14,17,16,23,17,17,15);return r[y];}
 if(ch==8){int r[7]=int[7](17,17,17,31,17,17,17);return r[y];}
 if(ch==9){int r[7]=int[7](14,4,4,4,4,4,14);return r[y];}
 if(ch==10){int r[7]=int[7](7,2,2,2,2,18,12);return r[y];}
 if(ch==11){int r[7]=int[7](17,18,20,24,20,18,17);return r[y];}
 if(ch==12){int r[7]=int[7](16,16,16,16,16,16,31);return r[y];}
 if(ch==13){int r[7]=int[7](17,27,21,21,17,17,17);return r[y];}
 if(ch==14){int r[7]=int[7](17,25,21,19,17,17,17);return r[y];}
 if(ch==15){int r[7]=int[7](14,17,17,17,17,17,14);return r[y];}
 if(ch==16){int r[7]=int[7](30,17,17,30,16,16,16);return r[y];}
 if(ch==17){int r[7]=int[7](14,17,17,17,21,18,13);return r[y];}
 if(ch==18){int r[7]=int[7](30,17,17,30,20,18,17);return r[y];}
 if(ch==19){int r[7]=int[7](15,17,16,14,1,17,30);return r[y];}
 if(ch==20){int r[7]=int[7](31,4,4,4,4,4,4);return r[y];}
 if(ch==21){int r[7]=int[7](17,17,17,17,17,17,14);return r[y];}
 if(ch==22){int r[7]=int[7](17,17,17,17,17,10,4);return r[y];}
 if(ch==23){int r[7]=int[7](17,17,17,21,21,27,17);return r[y];}
 if(ch==24){int r[7]=int[7](17,17,10,4,10,17,17);return r[y];}
 if(ch==25){int r[7]=int[7](17,17,10,4,4,4,4);return r[y];}
 if(ch==26){int r[7]=int[7](31,1,2,4,8,16,31);return r[y];}
 if(ch==27){int r[7]=int[7](0,0,0,0,0,0,2);return r[y];}
 if(ch==29){int r[7]=int[7](0,0,0,0,0,2,4);return r[y];}
 if(ch==30){int r[7]=int[7](0,0,0,14,0,0,0);return r[y];}
 if(ch==31){int r[7]=int[7](4,4,4,4,4,0,4);return r[y];}
 if(ch==32){int r[7]=int[7](1,2,2,4,8,8,16);return r[y];}
 return 0;}
// Bulletproof bitmap sampler: given continuous glyph-local coords u in [0,5]
// (col), v in [0,7] (row, 0=top), returns 1 if that 5x7 cell is set for ch.
// Uses the rowBits bit directly (no ivec2, no fragile int-grid) so it is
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
// coverage sample - no supersample loops, no fragile ivec2 - so it renders
// reliably on any GLSL 4.10 driver (including Apple/Metal). Edges are softened
// by the cell-center test, which is already scale-free.
float fontChar(vec2 p,int ch){
 vec2 g=vec2((p.x+0.7)/1.4,0.5-p.y);   // glyph unit-square: g.x in [0,1] L->R, g.y in [0,1] top->bottom
 vec2 uv=g*vec2(5.0,7.0);               // glyph-local: u in [0,5], v in [0,7]
 return glyphCell(uv.x,uv.y,ch);
}
// Horizontal scroller: msg() chars at a fixed 1.4-unit advance, scrolling at a
// music-driven speed; anti-aliased + glow. The current cell draws its own char
// in [0,1.4) and the next cell's char in [1.4,2.8) so the tiling is seamless.
 float textBand(vec2 p,float t){
  // One char per 1.4-unit block, scrolling right-to-left. Work in SCREEN units
  // (p.x) the whole way so the index grid and the pixel grid can't disagree.
  // (The old form multiplied p.x by adv then divided it back out, leaving only
  // ~2 cells on screen and overlapping the current + next char into a smear.)
  float adv=1.4;
  float x=p.x + t*(.55+.25*uEnergy);     // scroll offset in screen units
  float fx=x/adv;                        // in "chars"
  int cell=int(floor(fx));               // which char
  float frac=fx-float(cell);             // 0..1 position within the cell
  vec2 g=vec2((frac-0.5)*adv, p.y);      // char centered in its cell (fontChar wants [-0.7,0.7])
  float a=fontChar(g,msg(cell%72));
  // Also draw the char on the right edge for seamless tiling as the cell scrolls.
  vec2 gn=vec2((frac-1.5)*adv, p.y);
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
   if(si==0){int r[6]=int[6](16,12,1,19,13,1);if(k<0||k>5)return 0;return r[k];}   // PLASMA
   if(si==1){int r[6]=int[6](20,21,14,14,5,12);if(k<0||k>5)return 0;return r[k];}   // TUNNEL
   if(si==2){int r[9]=int[9](13,5,20,1,2,1,12,12,19);if(k<0||k>8)return 0;return r[k];}   // METABALLS
   if(si==3){int r[5]=int[5](22,15,24,5,12);if(k<0||k>4)return 0;return r[k];}   // VOXEL
   if(si==4){int r[9]=int[9](16,1,18,20,9,3,12,5,19);if(k<0||k>8)return 0;return r[k];}   // PARTICLES
   if(si==5){int r[7]=int[7](6,18,1,3,20,1,12);if(k<0||k>6)return 0;return r[k];}   // FRACTAL
   if(si==6){int r[4]=int[4](7,18,9,4);if(k<0||k>3)return 0;return r[k];}   // GRID
   if(si==7){int r[8]=int[8](18,1,25,13,1,18,3,8);if(k<0||k>7)return 0;return r[k];}   // RAYMARCH
   if(si==8){int r[7]=int[7](11,1,12,5,9,4,15);if(k<0||k>6)return 0;return r[k];}   // KALEIDO
   if(si==9){int r[8]=int[8](18,15,20,15,26,15,15,13);if(k<0||k>7)return 0;return r[k];}   // ROTOZOOM
   if(si==10){int r[4]=int[4](6,9,18,5);if(k<0||k>3)return 0;return r[k];}   // FIRE
   if(si==11){int r[12]=int[12](9,14,20,5,18,6,5,18,5,14,3,5);if(k<0||k>11)return 0;return r[k];}   // INTERFERENCE
   if(si==12){int r[11]=int[11](22,5,3,20,15,18,19,20,15,18,13);if(k<0||k>10)return 0;return r[k];}   // VECTORSTORM
   if(si==13){int r[7]=int[7](3,18,5,4,9,20,19);if(k<0||k>6)return 0;return r[k];}   // CREDITS
   if(si==14){int r[6]=int[6](6,9,14,1,12,5);if(k<0||k>5)return 0;return r[k];}   // FINALE
   if(si==15){int r[9]=int[9](19,20,1,18,6,9,5,12,4);if(k<0||k>8)return 0;return r[k];}   // STARFIELD
   if(si==16){int r[5]=int[5](6,12,21,9,4);if(k<0||k>4)return 0;return r[k];}   // FLUID
   if(si==17){int r[11]=int[11](9,3,15,19,1,8,5,4,18,15,14);if(k<0||k>10)return 0;return r[k];}   // ICOSAHEDRON
   if(si==18){int r[4]=int[4](23,1,18,16);if(k<0||k>3)return 0;return r[k];}   // WARP
   if(si==19){int r[5]=int[5](16,18,9,19,13);if(k<0||k>4)return 0;return r[k];}   // PRISM
   if(si==20){int r[9]=int[9](12,9,19,19,1,10,15,21,19);if(k<0||k>8)return 0;return r[k];}   // LISSAJOUS
   if(si==21){int r[6]=int[6](15,18,2,9,20,19);if(k<0||k>5)return 0;return r[k];}   // ORBITS
   if(si==22){int r[10]=int[10](4,1,20,1,19,20,18,5,1,13);if(k<0||k>9)return 0;return r[k];}   // DATASTREAM
   if(si==23){int r[7]=int[7](17,21,1,14,20,21,13);if(k<0||k>6)return 0;return r[k];}   // QUANTUM
   if(si==24){int r[6]=int[6](13,9,18,18,15,18);if(k<0||k>5)return 0;return r[k];}   // MIRROR
   if(si==25){int r[6]=int[6](7,1,12,1,24,25);if(k<0||k>5)return 0;return r[k];}   // GALAXY
   if(si==26){int r[5]=int[5](2,12,15,15,13);if(k<0||k>4)return 0;return r[k];}   // BLOOM
   if(si==27){int r[8]=int[8](23,1,22,5,6,15,18,13);if(k<0||k>7)return 0;return r[k];}   // WAVEFORM
   if(si==28){int r[8]=int[8](19,16,5,3,20,18,21,13);if(k<0||k>7)return 0;return r[k];}   // SPECTRUM
   if(si==29){int r[6]=int[6](14,5,2,21,12,1);if(k<0||k>5)return 0;return r[k];}   // NEBULA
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
  float sceneIsCurrent(int m){
   int cs=sceneStart(int(uScene));
   int cl=sceneNameLen(int(uScene));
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
   if(d==0)seg=0b0111111;      // a b c d e f  (no g)
   else if(d==1)seg=0b0000110; // b c
   else if(d==2)seg=0b1011011; // a b g e d
   else if(d==3)seg=0b1001111; // a b g c d
   else if(d==4)seg=0b1100110; // f g b c
   else if(d==5)seg=0b1101101; // a f g c d
   else if(d==6)seg=0b1101111; // a f g e c d
   else if(d==7)seg=0b0000111; // a b c
   else if(d==8)seg=0b1111111; // all
   else if(d==9)seg=0b1100111; // a b c f g d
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
  float digits7(vec2 p,float tens,float ones){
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
   // Returns a vec4: x = ticker coverage (all names, soft),
   //                  y = ticker highlight coverage (current chapter),
   //                  z = stable readout coverage (the two digits),
   //                  w = 0 (reserved).
   vec4 sceneScrollerFull(vec2 p,float t){
   // ---- Ticker (scrolling) ----
   float adv=1.4;                                 // per-char advance (screen units)
   float speed=0.45+0.25*uEnergy;                 // music-driven scroll speed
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
   float curHi=sceneIsCurrent(ci);
   float curHiN=sceneIsCurrent(ci+1);
   vec2 g=vec2((frac-0.5)*adv, p.y);
   vec2 gn=vec2((frac-1.5)*adv, p.y);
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
   int idx=int(uScene)+1;                         // 1..30
   float tens=float(idx/10), ones=float(idx%10);
   float rd=digits7(vec2(p.x-(-0.75),p.y),tens,ones);
   rd*=step(abs(p.y),0.5);                        // clamp to the band
   rd*=smoothstep(-0.9,-0.65,p.x);                // keep it inside the left area
   // A small "of 30" caption to the right of the digits is omitted (the 5x7
   // font has no digits); the digits + the highlighted name tell the story.
   return vec4(cov,hi,rd,0.0);
  }
 // Vertical credits block: two scrolling columns with real names.
// Demoscene title card: a centered "title" line + subtitle, each char placed
// at its correct advance (an object, not a smear), anti-aliased + glow, with a
// music-driven glow pulse.
// The wordmark hero. sc = glyph height in screen units (a glyph cell is 1 unit
// tall in fontChar's input, so we divide by sc to render it sc units tall).
// The word is centered at x=0. 9 chars * 1.4*sc width + gaps fit the 16:9 band
// at sc=.18 (each glyph ~.18 tall, ~.25 wide, clear gaps between letters).
vec3 titleCard(vec2 p,float t,float yTitle,float ySub){
  float sc=0.20;                      // glyph height in screen units
  float adv=1.5*sc;                   // per-letter advance (1.4*sc + a small gap)
  vec3 col=vec3(0);
  // Title: N O V A S C E N E
  {
   int title[9]=int[9](14,15,22,1,19,3,5,14,5);  // N O V A S C E N E
   float x0=-4.0*adv;               // center the 9-char word at x=0
   for(int i=0;i<9;i++){
    vec2 g=(p-vec2(x0+float(i)*adv,yTitle))/sc;
    col+=pal(t*.05+float(i)*.03)*fontChar(g,title[i])*1.6;   // bright
   }
  }
  // Subtitle: "G L O R I O U S" smaller, dimmer, below.
  {
   int sub[8]=int[8](7,12,15,18,9,15,21,19);     // G L O R I O U S
   float sSc=sc*.6, sAdv=1.5*sSc;
   float x1=-3.5*sAdv;                 // center the 8-char subtitle at x=0
   for(int i=0;i<8;i++){
    vec2 g=(p-vec2(x1+float(i)*sAdv,ySub))/sSc;
    col+=vec3(.6,.8,1.0)*fontChar(g,sub[i])*1.0;
   }
  }
  // Glow pulse behind the title.
  col+=pal(t*.04)*exp(-6.0*length(p-vec2(0.0,yTitle)))*(.25+.35*beatPulse());
  return col;
}
// UBER logo (demoscene intro object): big "UBER" letters that scale/slide in
// with the intro progress (uLocal), chromatic-split glow, a beat pulse, and a
// subtitle. Returns an HDR vec3 (unbounded light, tone-mapped by the post pass).
 vec3 uberLogo(vec2 p,float t,float prog){
  // U B E R -> glyph codes in the A-Z font: U=21 B=2 E=5 R=18
  int L[4]=int[4](21,2,5,18);
  vec3 col=vec3(0);
  // Intro animation: scale up + slide, driven by prog (0->1 over the opener).
  float sc=mix(2.4,1.25,prog);
  float xOff=mix(0.6,0.0,prog);
  float y=mix(0.25,0.12,prog);
  // Beat/kick: the wordmark breathes (scales up a hair on the hit).
  sc*=1.0-0.03*beatPulse()-0.04*uKick;
  // Slow camera drift so the wordmark never sits still.
  vec2 pp=p+vec2(0.015*sin(t*.22),0.012*sin(t*.17));
  float adv=1.5*sc;
  float x0=-1.5*adv;
  // Kick-driven chromatic split amount (neon aberration on the beat).
  float ca=0.02+0.05*uKick;
  for(int i=0;i<4;i++){
   vec2 g=(pp-vec2(x0+float(i)*adv+xOff,y))*vec2(1.0/sc,1.0/sc);
   // Chromatic split: three offset samples for a neon 3D glow.
   float rC=fontChar(g+vec2(ca,0.0),L[i]);
   float gC=fontChar(g,L[i]);
   float bC=fontChar(g-vec2(ca,0.0),L[i]);
   vec3 rgb=vec3(rC,gC,bC);
   col+=(rgb+vec3(gC)*0.6)*vec3(1.0,0.85,0.35);   // warm gold
  }
  // Beat pulse + a glow halo behind the wordmark.
  float halo=exp(-6.0*length(pp-vec2(xOff,y)));
  col+=vec3(1.0,0.8,0.4)*halo*(0.25+0.6*beatPulse()+0.3*uKick);
   // Subtitle "PRESENTS" smaller + dimmer below (P=16 R=18 E=5 S=19 E=5 N=14 T=20 S=19).
   int S[8]=int[8](16,18,5,19,5,14,20,19);
   float sSc=sc*.4, sAdv=1.5*sSc, sY=y-0.42, sX0=-3.5*sAdv;
   for(int i=0;i<8;i++){
    vec2 g=(pp-vec2(sX0+float(i)*sAdv,sY))/sSc;
    col+=vec3(0.7,0.9,1.0)*fontChar(g,S[i])*0.8;
   }
   // Fade the whole logo in with the intro progress (from black).
   return col*smoothstep(0.0,0.18,prog);
  }
 // Pre-rendered UBER logo card, sampled from uLogo. Scales/slides in over the
 // intro (prog 0->1), letterboxed to the card's aspect, with a beat-pulsed
 // glow + a subtle music-reactive brightness so it lives with the scene.
 // Returns the card's HDR color (0 when the card doesn't cover this pixel, or
 // when no image is loaded). The caller composites it over the opener.
   // Sample the UBER card (texture-array layer `layer`) at a card-local uv
   // (in [-1,1]) with a per-channel chromatic offset. The RGB channels are
   // sampled slightly apart so a kick-driven offset splits the colors (neon
   // aberration on the beat). The y-axis is flipped (GL is bottom-up, the
   // image is top-down).
   vec3 logoSample(vec2 q,float layer,float ca){
    vec2 uv=vec2((q.x+1.0)*0.5,(1.0-(q.y+1.0))*0.5);
    float r=texture(uLogo,vec3(uv+vec2(ca,0.0),layer)).r;
    float g=texture(uLogo,vec3(uv,layer)).g;
    float b=texture(uLogo,vec3(uv-vec2(ca,0.0),layer)).b;
    return vec3(r,g,b);
   }
    // Map the opener progress (prog 0->1) to a card index + the local phase
    // within that card's segment. Each card holds 1/uLogoCount of the opener.
    // AUDIO-REACTIVE PACING: the cut rate breathes with the music - the raw
    // progress is warped so the sequence runs a touch faster on high energy /
    // kicks (a living, music-driven cut rate) while staying a monotonic ramp
    // (it still spans the whole opener exactly once). Returns the active layer
    // in [0,count) and a 0->1 phase through the card.
    void cardPhase(float prog,out float layer,out float phase){
     float drive=uEnergy*0.35+uKick*0.25;          // 0..~0.6 music drive
     // Warped, still-monotonic progress: p' = p + drive*sin-like bulge. We use
     // p*(1+drive*0.15) so the end still hits 1 (no card is skipped/duplicated).
     float f=clamp(prog,0.0,0.9999)*uLogoCount*(1.0+drive*0.15);
     f=clamp(f,0.0,uLogoCount-0.0001);             // never run past the last card
     layer=floor(f);
     phase=f-layer;
    }
    // Distinct transition effect woven BETWEEN two adjacent cards, returning a
    // SOFT (feathered) blend mask in [0,1]: 0 = show card A, 1 = show card B.
    // Different card-pairs get different wipes so every handoff looks different
    // (the "correct cards" effects). A feather band (f) makes each wipe a
    // cross-DISSOLVE along its edge rather than a hard snap:
    //  0 = vertical wipe      1 = radial iris   2 = horizontal shutter
    //  3 = diagonal sweep     4 = noise dissolve  5 = shockwave ring
     float cardTransition(vec2 p,float phase,int aKind){
     float amt=smoothstep(0.45,0.98,phase);        // A->B over the card's 2nd half
     float f=0.12;                                 // feather width of the blend edge
     vec2 cc=vec2(0.0);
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
    vec3 logoImage(vec2 p,float t,float prog){
     if(uLogoValid<=0)return vec3(0.0);
     float layer,phase;
     cardPhase(prog,layer,phase);
     float L=clamp(layer,0.0,uLogoCount-1.0);
     // Fit the card (aspect uLogoAspect.x) INSIDE the screen, preserving aspect.
     // (All cards are 16:9; on a 16:9 screen this fills the frame exactly.)
     float resAspect=uResolution.x/uResolution.y;
     float screenHalfW=resAspect*0.5;
     float cardW=uLogoAspect.x, cardH=1.0;
     if(cardW>2.0*screenHalfW){cardH=cardW/(2.0*screenHalfW);cardW=2.0*screenHalfW;}
     // ---- Effects woven INTO the card ----
     // 1. The card eases from 1.10x -> 1.0x as it settles into place (per-card
     //    intro on the FIRST 40% of its segment, so each card "arrives").
     float intro=mix(1.10,1.0,clamp(phase/0.4,0.0,1.0));
     // 2. Ken-Burns camera drift: a slow, per-card pan + zoom so each card has
     //    its own living camera move (phase + card-index seeded, so they differ).
     float seed=L*1.7;
     float drift=0.02*sin(t*.22+seed)+0.018*(phase-0.5);
     float zoom=mix(1.03,1.0,phase)+0.015*beatPulse();
     // 3. Beat/kick: the card breathes (scales up a hair) and splits its RGB.
     float beatScale=1.0+0.025*beatPulse()+0.035*uKick;
     // 4. Arrival POP: a punchy scale + brightness flash the instant a new card
     //    cuts in (phase near 0), like a real demo intro. Decays fast.
     float arrive=exp(-phase*9.0);
     float pop=1.0+0.06*arrive+0.05*uKick;
     float ca=0.005+0.03*uKick+0.02*arrive;       // chromatic aberration amount
     cardW*=intro*zoom*beatScale*pop; cardH*=intro*zoom*beatScale*pop;
     // Slow drift of the whole card (screen units).
     vec2 pp=p+vec2(-drift,0.015*sin(t*.17+seed));
     // ---- The transition to the NEXT card (woven between the correct cards) ----
     // Over the 2nd half of this card's segment, a feathered crossfade to card
     // L+1 with a distinct effect chosen by the card index (aKind = L mod 6).
     // BOTH cards are sampled and blended by the soft mask (true crossfade).
      float trans=cardTransition(pp,phase,int(mod(L,6.0)));
      vec2 q=vec2(pp.x/(cardW*0.5), pp.y/(cardH*0.5));   // card-local in [-1,1]
      if(abs(q.x)>1.08||abs(q.y)>1.08)return vec3(0.0);
      vec3 colA=logoSample(q,L,ca);
      float nextL=mod(L+1.0,uLogoCount);                // next card, explicit wrap (L+1 mod count)
      vec3 colB=logoSample(q,nextL,ca);
      vec3 col=mix(colA,colB,trans);
     // A soft bloom on the logo's own lit areas so the effects live ON the logo.
     float lum=dot(col,vec3(0.299,0.587,0.114));
     col+=vec3(1.0,0.85,0.5)*pow(lum,2.0)*(0.12+0.35*beatPulse()+0.28*uKick);
     // Arrival flash: a brief brightness bump as the card pops in.
     col*=(1.0+0.5*arrive);
     // Fade in over the intro (from black) + a gentle beat pulse so it lives.
     float fadeIn=smoothstep(0.0,0.12,prog);           // from black at the very start
     float pulse=0.92+0.09*beatPulse()+0.11*uKick;
     return col*fadeIn*pulse;
    }
    // Dominant color of the ACTIVE card (a small center sample), so the plasma
    // background can be tinted to follow the logo's palette (true integration
    // between the logo and the effect layers). Cheap: one center tap.
    vec3 logoHue(float prog){
     if(uLogoValid<=0)return vec3(0.5,0.5,0.5);
     float layer,phase;
     cardPhase(prog,layer,phase);
     float L=clamp(layer,0.0,uLogoCount-1.0);
      float trans=cardTransition(vec2(0.0),phase,int(mod(L,6.0)));
      vec3 a=logoSample(vec2(0.0),L,0.0);
      vec3 b=logoSample(vec2(0.0),mod(L+1.0,uLogoCount),0.0);   // explicit wrap
      return mix(a,b,trans);
    }
 // Vertical scrolling greetings in two columns: the people the show greets.
// Column 1 (left):  AGA  RUNAR  STIAN
// Column 2 (right): HAVARD  THOMAS
// Each name is a stack of chars scrolling upward (demoscene credits style),
// using fontChar (the smooth centered wrapper) so the names are legible.
// fontChar wants a vector centered on the char (char centered at vec2(0,0),
// occupying x in [-0.7,0.7], y in [-0.5,0.5]). So for a char whose center is
// at screen (cx,cy) we pass fontChar(p - vec2(cx,cy), ch).
 float creditsBlock(vec2 p,float t){
   float c=0.;
   float adv=.26;                 // vertical advance between stacked chars
   float cs=.24;                  // char height (fits inside the .26 advance with a gap)
   float h=13*adv;                // total scroll height of column 1
   // ---- Column 1 (left, x=-0.32): AGA RUNAR STIAN (13 chars) ----
   float col=step(abs(p.x+.32),.30);
   float off1=mod(t*.10, h);      // scroll offset (upward)
   int n1[13]=int[13](1,7,1,18,21,14,1,18,19,20,9,1,14);
   for(int i=0;i<13;i++){
    float cx=-0.32;
    float cy=-h*.5 + float(i)*adv + off1;   // this char's row center (screen y)
    c+=col*fontChar((p-vec2(cx,cy))/cs,n1[i]);   // scale each char to cs tall
   }
   // ---- Column 2 (right, x=+0.32): HAVARD THOMAS (12 chars) ----
   float h2=12*adv;
   float col2=step(abs(p.x-.32),.30);
   float off2=mod(t*.10+3.0, h2);
   int n2[12]=int[12](8,1,22,1,18,4,20,8,15,13,1,19);
   for(int i=0;i<12;i++){
    float cx=0.32;
    float cy=-h2*.5 + float(i)*adv + off2;
    c+=col2*fontChar((p-vec2(cx,cy))/cs,n2[i]);   // scale each char to cs tall
   }
   return c;
 }

// ---- Global music-reactive impulse + helpers for depth / physics / brain ----
// Beat pulse: 1 on the beat, decaying through the beat (tighter than uBeat).
float beatPulse(){return exp(-5.5*uBeatPhase);}
// Destructive shockwave ring expanding from the center on each strong beat.
float shock(vec2 p,float t,float width){
 float speed=.7+.5*uEnergy;
 float r=mod(t*speed,1.6);
 float w=max(width,.012);
 return pulse(length(p)-r,w)*(0.3+0.9*beatPulse())*uKick;
}
// Destructive debris: deterministic particle shards flung outward on kick/snare.
vec3 debris(vec2 p,float t,int n,float spread){
 vec3 c=vec3(0);
 float imp=max(uKick,uSnare);
 for(int i=0;i<n;i++){
  if(float(i)>n*uQuality)break;
  float fi=float(i);
  float h=hash(vec2(fi,fi*3.1+1.7));
  float ang=h*6.28318+fi*.7;
  float sp=fract(t*(0.6+h*1.4)+h);
  vec2 pos=vec2(cos(ang),sin(ang))*sp*spread;
  vec2 rel=p-pos;
  float d=dot(rel,rel);
  c+=pal(h*.6+t*.02)*exp(-d*400.0)*(.4+.8*imp)*fract(sp*3.0+h);
 }
 return c;
}
  // Depth parallax: offset a layer by (1/depth) so near layers move more.
  vec2 parallax(vec2 p,float depth){return p*depth;}
  // 3D value noise + FBM (for organic, non-synthetic warps).
  // NOTE: the base helper is named 'noise3v', not 'noise3' - the literal
  // identifier 'noise3' collides with a built-in symbol in the Metal/Apple
  // GLSL driver (the reference glslangValidator does not define it, which is
  // why it only reproduced on the Mac). Renaming to 'noise3v' resolves it.
  float hash3(vec3 p){return fract(sin(dot(p,vec3(127.1,311.7,74.7)))*43758.5453);}
  float noise3v(vec3 p){
   vec3 ip=floor(p);
   vec3 fp=fract(p);
   vec3 u=fp*fp*(3.0-2.0*fp);
   float c000=hash3(ip);
   float c100=hash3(ip+vec3(1.0,0.0,0.0));
   float c010=hash3(ip+vec3(0.0,1.0,0.0));
   float c110=hash3(ip+vec3(1.0,1.0,0.0));
   float c001=hash3(ip+vec3(0.0,0.0,1.0));
   float c101=hash3(ip+vec3(1.0,0.0,1.0));
   float c011=hash3(ip+vec3(0.0,1.0,1.0));
   float c111=hash3(ip+vec3(1.0,1.0,1.0));
   float x0=mix(c000,c100,u.x);
   float x1=mix(c010,c110,u.x);
   float x2=mix(c001,c101,u.x);
   float x3=mix(c011,c111,u.x);
   float y0=mix(x0,x1,u.y);
   float y1=mix(x2,x3,u.y);
   return mix(y0,y1,u.z);
  }
  float fbm3(vec3 p){
   float v=0.0;
   float a=0.5;
   for(int i=0;i<4;i++){
    v+=a*noise3v(p);
    p=p*2.02;
    a=a*0.5;
   }
   return v;
  }
  // 3D domain warp: displaces a world point by a music-driven FBM field.
  vec3 warp3(vec3 p,float amp,float t){
   vec3 q=vec3(noise3v(p*1.3+vec3(0.,0.,t*.2)),
              noise3v(p*1.3+vec3(5.2,1.3,t*.17)),
              noise3v(p*1.3+vec3(1.7,9.2,t*.23)));
   return p+amp*(q-.5);
  }
  // ---- Shared 3D camera: music-driven fly-around + correct perspective/FOV ----
  // A single camera flies along a vertex path driven by the music: it orbits
  // (speed by energy), bobs on the bass, dips/rolls with the kick, and "surfs"
  // the scene's wave field so it rides the same motion the layers feel. Every
  // 3D layer is rendered through this one camera (same view basis + FOV).
   vec3 waveField(vec3 p,float t){
    return vec3(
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
   vec4 camChoreo(){
    // Average spectral energy (0..~1) + the bass (low third) + treble (high
    // third). A single 64-tap loop is cheap and runs once per camera eval.
    float e=0.0,bb=0.0,tt=0.0;
    for(int i=0;i<64;i++){
     float v=uSpectrum[i];
     e+=v;
     if(i<21)bb+=v;        // low third (bass)
     else if(i>=43)tt+=v;  // high third (treble)
    }
    e/=64.0; bb/=21.0; tt/=21.0;
    // The section drop (uDrop) is the director's "push in" command: it flares
    // the orbit speed + pulls the camera in for a beat, then eases off.
    float drop=uDrop;
    // speedBoost: energy + drop make the orbit spin faster.
    float speed=e*0.5+drop*0.6;
    // radiusPull: the drop + bass pull the camera CLOSER (doll-in); a calm,
    // low-energy frame lets it ease back out.
    float pull=drop*0.9+bb*0.35-e*0.2;
    // heightLift: the bass lifts the camera a touch (it rides the low end).
    float lift=bb*0.5;
    // shimmer: the treble adds a fine high-frequency roll wobble.
    float shim=tt*0.4;
    return vec4(speed,pull,lift,shim);
   }
   vec3 camPos(float t){
    // Audio-driven choreography: the shared camera is directed by the real FFT
    // (energy = orbit speed, bass = height, drop = doll-in, treble = shimmer),
    // layered on top of the base orbit. This is computed once per frame (the
    // camera path is invariant across a frame's rays), so the cost is fine.
    vec4 ch=camChoreo();
    float ang=t*(.12+.14*uEnergy+ch.x)+.18*sin(t*.07);   // orbit speed by energy + FFT
    // radiusPull<0 (drop/bass) pulls the camera in (doll-in); it eases back out.
    float R=3.0+.3*sin(t*.11)-ch.y*0.8;
    R=max(R,1.6);                                          // never clip through the scene
    vec3 ro=vec3(sin(ang)*R,
                1.0+.5*sin(t*.09)+.25*uBass*sin(t*2.2)+ch.z   // bass bob + FFT lift
                     -.18*uKick*beatPulse(),              // kick dip
                cos(ang)*R);
    // Surf: ride the scene's wave field at the camera position.
    vec3 w=waveField(ro*.4,t);
    ro+=w*.12*(.4+.6*uEnergy);
    // Organic FBM sway + a treble-driven shimmer (fine roll wobble on the high end).
    ro+=vec3(noise3v(vec3(t*.2,0.,0.)),noise3v(vec3(0.,t*.19,1.)),noise3v(vec3(2.,0.,t*.21)))*.18;
    ro.xy*=rot(ch.w*0.05*sin(t*7.0));   // shimmer: a subtle high-frequency roll
    // Stereo-pan drift: the camera leans toward the dominant channel, so a
    // stereo mix "widens" the view and a mono track stays centered.
    ro.x+=uPan*0.6;
    ro.z-=uPan*0.3;
    return ro;
   }
  vec3 camTgt(float t){
   // Look at the scene core, drifting slowly + pulled by the gravity attractor.
   float a=t*.05;
   vec3 ta=vec3(.15*sin(a),.12+.05*uBass,.15*cos(a));
   // Surf the waves at the target so the view follows the same motion.
   ta+=waveField(ta*.4,t)*.06;
   return ta;
  }
  // Camera roll (banking) driven by turn + kick, for a dynamic feel.
  float camRoll(float t){return .12*sin(t*.13)+.10*uKick*beatPulse()+.06*uBass*sin(t*1.1);}
  // Screen p -> normalized ray direction in world space (correct FOV + roll).
   // Takes an ALREADY-computed camera (ro/ta/roll) so camPos's FBM noise calls
   // run once per frame, not per ray. (camRoll is cheap - pure sines - so it is
   // only needed here, but ro/ta carry the expensive camera path.)
   vec3 camDir(vec2 p,vec3 ro,vec3 ta,float roll,float fl){
    vec3 rd=camRay(p,ro,ta,fl);
    rd.xy*=rot(roll);                // camera banking
    return normalize(rd);
   }
  // Correct 3D twist: rotate a world vector around an axis (proper 3D rotation,
  // not a 2D screen spin) - used to twist objects/layers in true 3D.
  vec3 twist3(vec3 v,vec3 axis,float ang){
   float c=cos(ang),s=sin(ang);
   return v*c+cross(axis,v)*s+axis*dot(axis,v)*(1.0-c);
  }
 // Normalized direction from ro toward a world point (for push/deform).
 vec3 dirTo(vec3 from,vec3 to){return normalize(to-from);}
 // Correct perspective projection of a world point: returns screen xy (aspect
 // corrected by the caller's fl) + whether it's in front of the camera.
   vec3 proj(vec3 world){
   vec3 ro=camPos(uTime),ta=camTgt(uTime);
   vec3 fw=normalize(ta-ro);
   // Same gimbal-lock guard as camRay: a fixed (0,1,0) reference makes
   // cross() zero (-> NaN) when looking straight up/down.
   vec3 ref=abs(fw.y)<0.99?vec3(0,1,0):vec3(1,0,0);
   vec3 rt=normalize(cross(fw,ref));
   vec3 up=cross(rt,fw);
    vec3 rel=world-ro;
    float roll=camRoll(uTime);
    float cr=cos(roll),sr=sin(roll);
    vec3 relr=vec3(rel.x*cr-rel.y*sr, rel.x*sr+rel.y*cr, rel.z);
    float z=dot(rel,fw);                 // depth along the view axis
    return vec3(dot(relr,rt),dot(relr,up),z);
   }
   // Cached-camera projection: takes an ALREADY-computed camera (ro/ta/roll) so
   // camPos's several FBM noise calls run ONCE per frame, not per ray/loop.
   vec3 projC(vec3 world,vec3 ro,vec3 ta,float roll){
    vec3 fw=normalize(ta-ro);
    vec3 ref=abs(fw.y)<0.99?vec3(0,1,0):vec3(1,0,0);
    vec3 rt=normalize(cross(fw,ref));
    vec3 up=cross(rt,fw);
    vec3 rel=world-ro;
    float cr=cos(roll),sr=sin(roll);
    vec3 relr=vec3(rel.x*cr-rel.y*sr, rel.x*sr+rel.y*cr, rel.z);
    float z=dot(rel,fw);
    return vec3(dot(relr,rt),dot(relr,up),z);
   }
  // Inline projection given an ALREADY-computed camera (avoids recomputing
  // camPos/camTgt/camRoll - each of which does several FBM noise calls - per
  // call). Used by scenes that project many points in a loop (vectorStorm).
  vec3 projCam(vec3 world,vec3 ro,vec3 ta,float roll){
    vec3 fw=normalize(ta-ro);
    vec3 ref=abs(fw.y)<0.99?vec3(0,1,0):vec3(1,0,0);
    vec3 rt=normalize(cross(fw,ref));
    vec3 up=cross(rt,fw);
    vec3 rel=world-ro;
    float cr=cos(roll),sr=sin(roll);
    vec3 relr=vec3(rel.x*cr-rel.y*sr,rel.x*sr+rel.y*cr,rel.z);
    // Music-reactive FOV squeeze: on a kick the camera "dolls in" (zoom up),
    // giving the 3D point-scene a punch. Gentle (<=1.08x) so it never clips.
    float fov=1.0+0.08*uKick;
    return vec3(dot(relr,rt)/fov,dot(relr,up)/fov,dot(rel,fw));
  }
  // Camera-motion parallax: offset a screen-space point by the camera's own
 // position scaled by (1/depth) so near layers sway more as the camera moves.
 vec2 camParallax(vec2 p,float depth){
  vec3 ro=camPos(uTime);
  float ca=uTime*.16;
  // derivative-ish of camera motion: use a small fixed sample of the orbit.
  vec2 sway=vec2(cos(ca),.5*sin(ca));
  return p*depth+sway*(0.12*(1.0-depth));
 }
 // Shared gravity warp toward a world attractor (screen-space): bends every
 // layer toward the sun/camera. strength is music-driven (bass).
 vec2 gravityWarp(vec2 p,float strength){
  vec3 sunW=vec3(2.4,1.4,-2.8);
  vec3 s=proj(sunW);
  vec2 sunS=vec2(s.x,s.y)/max(s.z,.4);
  vec2 to=sunS-p;
  float d=length(to);
  return to*strength*0.5/(0.6+d*d);
 }
 // Shared kick shock deformation: pushes layers outward on the beat.
 vec2 kickDeform(vec2 p,float t){
  float r=length(p);
  return (p/max(r,.02))*shock(p,t,.02)*0.35;
 }
 // Arty: a spiral vortex of glowing filaments spiraling into a center, twisting
 // with the bass and flaring on the kick. A global overlay.
  vec3 vortex(vec2 p,float t){
   float r=length(p),a=r<1e-4?0.0:atan(p.y,p.x);   // guard atan(0,0) at center
  float swirl=2.2-2.0*exp(-r*1.6)+uBass*.8;        // tighter at the core
  vec3 c=vec3(0);
  for(int i=0;i<5;i++){
   float fi=float(i);
   float ang=a+swirl-r*(1.5+uBass)+t*(.3+fi*.06);
   float band=exp(-abs(fract(r*3.5-t*(.4+fi*.05)+fi*.2)-.5)*7.0);
   float fil=exp(-abs(fract(ang*2.0/6.28318+fi*.13+t*.02)-.5)*9.0);
   c+=pal(r*.15+t*.02+fi*.08)*band*fil*(.15+.5*exp(-r*1.2))*(0.4+uKick*.8);
  }
  c+=pal(t*.05)*exp(-r*5.0)*(.3+.7*beatPulse());    // hot core
  return c;
 }
 // Arty: horizontal light lanes racing across, speed by energy, flash on kick.
 vec3 lightLanes(vec2 p,float t){
  vec3 c=vec3(0);
  for(int i=0;i<6;i++){
   float fi=float(i);
   float y=-.8+fi*.3+.1*sin(t*.3+fi);
   float d=abs(p.y-y);
   float head=fract(p.x*1.2+t*(.6+.4*uEnergy)+fi*.4);
   float lane=exp(-d*d*400.0);
   float dash=exp(-3.0*min(head,1.0-head));
   c+=pal(fi*.15+t*.03)*lane*dash*(.15+.5*uEnergy+.4*uKick);
  }
   return c;
  }
  // ---- 3D wireframe classics: cube / octahedron / torus ----
  // Each is a set of 3D edge line-segments, projected through the SHARED camera
  // (correct perspective + roll), twisted in true 3D by the music, and made to
  // interact: gravity-warped toward the sun + beat pulse. Edges are drawn as
  // anti-aliased lines between two projected points; brightness is HDR (bloom).
  float segAA(vec2 p,vec2 a,vec2 b){
   vec2 e=b-a;
   float t=clamp(dot(p-a,e)/max(dot(e,e),1e-5),0.,1.);
   vec2 prj=a+e*t;
   return exp(-dot(p-prj,p-prj)/max(dot(e,e)*.0004,.00004));
  }
  vec3 cubeCorner(int i,float scl,vec3 axis,float ang,vec3 c,float t){
   float ix=float((i/4)%2),iy=float((i/2)%2),iz=float(i%2);
   vec3 v=vec3(ix-.5,iy-.5,iz-.5)*scl;
   v=twist3(v,axis,ang);
   v+=warp3(v,.06+uBass*.1,t);
   return c+v;
  }
   vec3 wireCube(vec2 p,float t,float scl,vec3 center){
    vec3 c=center;
    float ang=t*.3+uBass*.4;
    vec3 axis=normalize(vec3(sin(t*.2),.6,cos(t*.17)));
    int E[24]=int[24](0,1,1,3,3,2,2,0,4,5,5,7,7,6,6,4,0,4,1,5,3,7,2,6);
    // Cache the camera ONCE for all 12 edges (camPos runs several FBM noise
    // calls; proj() would recompute it per edge).
    vec3 ro=camPos(t),ta=camTgt(t);
    float roll=camRoll(t);
    vec3 col=vec3(0);
    for(int e=0;e<24;e+=2){
     vec3 A=projC(cubeCorner(E[e],scl,axis,ang,c,t),ro,ta,roll);
     vec3 B=projC(cubeCorner(E[e+1],scl,axis,ang,c,t),ro,ta,roll);
    vec2 a=A.xy/max(A.z,.4), b=B.xy/max(B.z,.4);
    float d=segAA(p,a,b);
    float zfade=clamp(2.5/max(A.z,.4),0.3,1.5);
    col+=pal(t*.03+float(e)*.02)*d*(.4+.8*beatPulse()+.5*uKick)*zfade;
   }
   return col;
  }
  vec3 octaVertex(int i,float scl,vec3 axis,float ang,vec3 c,float t){
   vec3 v;
   if(i==0)v=vec3(1,0,0);else if(i==1)v=vec3(-1,0,0);
   else if(i==2)v=vec3(0,1,0);else if(i==3)v=vec3(0,-1,0);
   else if(i==4)v=vec3(0,0,1);else v=vec3(0,0,-1);
   v*=scl;
   v=twist3(v,axis,ang);
   v+=warp3(v*.5,.05+uBass*.1,t);
   return c+v;
  }
   vec3 wireOcta(vec2 p,float t,float scl,vec3 center){
    vec3 c=center;
    float ang=t*.35+uBass*.5;
    vec3 axis=normalize(vec3(.5,sin(t*.19),.5));
    int E[24]=int[24](0,2,0,3,0,4,0,5,1,2,1,3,1,4,1,5,2,4,2,5,3,4,3,5);
    // Cache the camera ONCE for all 12 edges.
    vec3 ro=camPos(t),ta=camTgt(t);
    float roll=camRoll(t);
    vec3 col=vec3(0);
    for(int e=0;e<24;e+=2){
     vec3 A=projC(octaVertex(E[e],scl,axis,ang,c,t),ro,ta,roll);
     vec3 B=projC(octaVertex(E[e+1],scl,axis,ang,c,t),ro,ta,roll);
    vec2 a=A.xy/max(A.z,.4), b=B.xy/max(B.z,.4);
    float d=segAA(p,a,b);
    float zfade=clamp(2.5/max(A.z,.4),0.3,1.5);
    col+=pal(.5+t*.03+float(e)*.02)*d*(.4+.9*beatPulse()+.5*uKick)*zfade;
   }
   return col;
  }
  // TRON-style wireframe parallel scroller: two glowing grids + light blades.
  // TRON: a true 3D HDR perspective grid (floor + ceiling + side walls) that
  // recedes to the SHARED camera target. The grid lines are HDR (unbounded,
  // bloom-picked-up) and light up on the beat: a bright pulse races down each
  // column toward the viewer on the kick, and the whole grid flares with the
  // beat + energy.
  vec3 tronScroller(vec2 p,float t){
   vec3 c=vec3(0);
   float beat=beatPulse();
   float flare=0.5+0.9*beat+0.4*uEnergy;          // HDR lightup factor
   // The floor + ceiling + walls are built from a shared perspective grid:
   // world->screen via the camera target (vanishing point ~ screen center).
   {
    float horizon=-0.06+0.02*sin(t*0.3);
    // Floor (below horizon).
    float below=step(p.y,horizon);
    float z=1.0/max(0.05,abs(p.y-horizon));        // perspective depth
    vec2 g=vec2(p.x*z*1.7, z*1.25+t*1.5);
    float line=min(abs(fract(g.x)-0.5),abs(fract(g.y)-0.5));
    float grid=1.0-smoothstep(0.012,0.06,line);
    // Beat pulse: a bright wave racing toward the viewer (along z).
    float pulse=exp(-3.0*abs(fract(z*0.45-t*1.1)-0.0))*(0.6+1.4*beat);
    float fade=smoothstep(-0.08,0.45,p.y)*smoothstep(1.2,0.3,p.y);
    vec3 gridCol=vec3(0.15,0.9,1.1)*(grid*flare+grid*pulse*1.3+grid*0.5*uKick)*fade;
    // Central light blade down the middle of the floor.
    float blade=exp(-abs(p.x)*16.0)*fade*(0.6+1.2*beat+0.6*uKick);
    gridCol+=vec3(0.3,0.95,1.2)*blade*1.6;
    c+=gridCol*below;
   }
   // Ceiling (above horizon), scrolling the other way, fainter.
   {
    float horizon=-0.06;
    float above=step(horizon,p.y);
    float z=1.0/max(0.05,abs(p.y-horizon));
    vec2 g=vec2(p.x*z*1.2, -z*0.85-t*0.95);
    float line=min(abs(fract(g.x)-0.5),abs(fract(g.y)-0.5));
    float grid=1.0-smoothstep(0.014,0.06,line);
    float fade=smoothstep(0.25,0.9,p.y);
    float pulse=exp(-3.0*abs(fract(z*0.4-t*0.8)-0.0))*(0.4+1.0*beat);
    c+=vec3(0.15,0.7,1.1)*(grid*(0.4*flare)+grid*pulse)*fade*above;
   }
   // Side walls (left + right) for a closed 3D corridor: perspective grid
   // columns receding to the vanishing point.
   for(int s=0;s<2;s++){
    float side=2.0*float(s)-1.0;                  // -1 left, +1 right
    float xw=1.15+0.02*sin(t*0.4);
    float inW=step(0.0,side*p.x)*step(side*p.x,xw);
    float z=1.0/max(0.05,abs(xw-side*p.x));
    vec2 g=vec2(p.y*z*1.4, z*1.1+t*1.3*side);
    float line=min(abs(fract(g.x)-0.5),abs(fract(g.y)-0.5));
    float grid=1.0-smoothstep(0.016,0.07,line);
    float fade=smoothstep(0.0,0.4,side*p.x)*smoothstep(1.4,0.4,side*p.x);
    float pulse=exp(-3.0*abs(fract(z*0.42-t*1.0)-0.0))*(0.5+1.2*beat);
    c+=vec3(0.12,0.8,1.1)*grid*(0.35*flare+0.5*pulse+0.4*uKick)*fade*inW;
   }
   // Horizontal light lanes (parallel scroller rails) sweeping across.
   for(int i=0;i<4;i++){
    float fi=float(i);
    float y=0.12+fi*0.21+0.02*sin(t*0.5+fi);
    float lane=exp(-abs(p.y-y)*90.0);
    float streak=exp(-abs(p.x-(-1.4+fract(t*(0.5+fi*0.13))*2.8))*16.0);
    c+=vec3(0.2,0.9,1.1)*(lane*0.25+lane*streak*(0.7+1.1*beat))*(0.5+0.5*fi/4.0);
   }
   return c;
  }

// ---- Show banner with an "asc" (ascent) reveal ----
// A demoscene banner: the "NOVASCENE" wordmark + "GLORIOUS" subtitle (the
// title-card object), a scrolling credit band, and a rising scanline that
// sweeps bottom->top with a hot edge + trailing glow (the "asc" effect).
// Built from the same fontChar/textBand/titleCard patterns that already
// compile (no large data arrays) so it is robust on strict GLSL compilers.
vec3 banner(vec2 p,float t){
   vec3 col=vec3(0);
   // ---- The "asc" (ascent) reveal: a rising scanline that sweeps bottom ->
   // top, revealing the banner as it climbs. Multi-layer hot edge (white core
   // + colored halo + wide soft bloom), a long trailing glow gradient above
   // the edge, per-row twinkle, and a beat-pulsed surge. This is the hero.
   float span=1.5;                      // full vertical sweep range
   float cyc=-0.85+mod(t*0.20,span);    // scanline y-position, bottom -> top
   float edge=p.y-cyc;                  // >0 = above the scanline (hidden yet)
   // Reveal: content below the scanline is visible, above is dark (ascending).
   float reveal=1.0-smoothstep(-0.03,0.12,edge);
   // Hot leading edge: a white-hot core with a colored halo + wide bloom,
   // pulsing harder on the beat so it surges with the music.
   float beatP=0.5+0.9*beatPulse();
   float core=exp(-160.0*edge*edge)*beatP;                 // white-hot core
   float halo=exp(-38.0*abs(edge))*(0.6+0.8*beatPulse());  // colored halo
   float bloom=exp(-9.0*abs(edge))*0.4;                    // wide soft bloom
   // Trailing glow: a long gradient fading up above the edge (the "wake").
   float trail=exp(-7.0*max(edge,0.0))*(0.5+0.3*beatPulse());
   // Per-row twinkle so the revealed band never looks static/synthetic.
   float row=fract(p.y*90.0);
   float twinkle=0.85+0.15*sin(p.y*240.0+t*7.0+hash(vec2(p.x*3.0,p.y*3.0))*6.28318);
    // Band visibility: full frame, masked by the reveal so content "ascends".
    float mask=(0.18+0.82*reveal)*twinkle;
    // Title wordmark (NOVASCENE / GLORIOUS) as the banner centerpiece. Kept
    // bright + always visible (not gated by the reveal) so the logo reads as a
    // persistent hero, pulsing gently with the beat.
    float titlePulse=0.85+0.15*beatPulse();
    col+=titleCard(p,t,0.16,-0.02)*2.4*titlePulse;
    // Scrolling credit band (the show scroller) in the lower third.
    float band=textBand(p-vec2(0.0,-0.5),t);
    col+=vec3(0.25,1.0,0.8)*band*2.8*mask;
   // The asc edge stack (white core + colored halo + wide bloom + wake).
   col+=vec3(1.0,0.97,0.85)*core*3.0;                       // white-hot core
   col+=pal(t*0.04+0.1)*halo*1.4;                           // iridescent halo
   col+=vec3(0.3,0.7,1.0)*bloom*0.8;                         // cyan bloom
   col+=pal(t*0.03+0.3)*trail*0.7*(1.0-length(p)*0.4);      // trailing wake
   // A faint cyan rim on the revealed region for extra eye-candy.
   col+=vec3(0.2,0.7,1.0)*reveal*0.10*(1.0-length(p)*0.5);
   return col;
}


  vec3 plasma(vec2 p,float t){
   // Opener: UBER logo is the hero, emerging from black with the effects woven
   // in. The busy plasma background stays DARK early (logo-first) and brightens
   // as the show hands off. The whole frame fades in from pure black.
     vec3 c=vec3(0);
     float fl=1.5;
     // Cache the camera ONCE (camPos runs several FBM noise calls) and the
     // per-pixel ray (invariant across the 4 depth layers).
     vec3 ro=camPos(t),ta=camTgt(t);
     float roll=camRoll(t);
     vec3 rd=camDir(p,ro,ta,roll,fl);
     for(int i=0;i<4;i++){
      float fi=float(i);
      float depth=1.0-fi*.20;                    // near..far (4 depth layers)
     // Correct perspective: sample the shared camera ray at the layer's depth.
     vec3 world=ro+rd*(2.0/depth);               // layer plane at depth z
     vec2 pp=vec2(projC(world,ro,ta,roll).xy);
     pp*=rot(.10*sin(t*.13)+fi*.04);
    // Interaction: gravity warp toward the sun + kick shock push.
    pp+=gravityWarp(pp,.25+uBass*.3);
    pp+=kickDeform(pp,t)*.5;
    float n=noise(pp*2.0+t*(.1+fi*.04));
    float warp=.18*sin(pp.y*5.-t*fi)+.11*sin(pp.x*8+t*.7)+.25*(n-.5);
    vec2 wp=pp+warp;
    float v=sin((wp.x+warp)*5.+t)+sin((wp.y-warp)*7.-t*1.2)+sin((wp.x+wp.y)*4.+t*.6)+sin(length(wp)*10.-t*2.);
    float fil=.5+.5*sin(v*2.8+t);
     vec3 col=pal(v*.095+t*.025+uKick*.09+fi*.045)*(.5+.5*fil)*(.5+.3*fi/4.);
     c+=col*(.50-.10*fi);                        // near layers brighter
    }
     // Plasma background: dark while the logo is the hero, brightens for handoff.
     // (logoPresence = how strongly the logo is showing right now.)
     float logoPresence=smoothstep(0.0,0.30,uLocal)*(1.0-smoothstep(0.85,1.0,uLocal));
     float plasmaLevel=mix(0.16,1.0,smoothstep(0.55,0.95,uLocal));
     // INTEGRATION: tint the plasma toward the active logo card's dominant color
     // so the background palette follows the logo (the effect layers and the
     // hero are color-coordinated, not random). Fades out as the logo hands off.
     vec3 logoTint=mix(vec3(0.5,0.5,0.5),logoHue(uLocal),uLogoValid>0?1.0:0.0);
     vec3 plasmaTint=mix(vec3(1.0),normalize(logoTint+0.001),0.35*logoPresence);
     c*=plasmaTint;
     c*=(.72+.42*uMelody+.15*uEnergy)*plasmaLevel;
     c+=pal(t*.03+.2)*pow(.5+.5*sin(length(p)*12.+t),9.)*.45*uSnare*plasmaLevel;
     c+=pal2(t*.05)*pow(noise(p*3.0-t*.3),4.)*.2*uBass*plasmaLevel;
     c+=debris(p,t,30,1.0)*(.55+.4*uKick)*plasmaLevel;   // destructive sparks on hits
     c+=vec3(1.)*shock(p,t,.02)*(.5+.3*uKick)*plasmaLevel;
      // ---- UBER logo, the hero ----
      // The pre-rendered card image when loaded, else the shader-drawn wordmark.
      // It emerges from black (its own fade-in), stays visible through the
      // opener, and fades out in the last 15% as the show hands off.
      vec3 logo=(uLogoValid>0)?logoImage(p,t,uLocal):uberLogo(p,t,uLocal);
      float logoHold=1.0-smoothstep(0.85,1.0,uLocal);
      // Weave the EFFECTS through the logo too, so the logo lives with the scene:
      //  1. a shock ring that passes over the logo (additive white ring)
      //  2. a soft glow halo that breathes on the beat (bloom behind the logo)
      //  3. debris sparks clustered around the logo's edges
       float ring=shock(p,t,.03)*(0.4+0.9*uKick);
       vec2 lc=vec2(0.0);                       // logo center (screen units)
       float halo=exp(-4.0*length(p-lc))*(0.25+0.55*beatPulse()+0.35*uKick);
       // The glow + debris follow the active card's palette (integration).
       vec3 glowCol=mix(vec3(1.0,0.85,0.5),logoHue(uLocal),uLogoValid>0?0.6:0.0);
       vec3 logoGlow=glowCol*halo*logoHold*0.8;
       vec3 logoDebris=debris(p*1.2-lc,t+7.0,14,0.7)*logoHold*0.7*glowCol;
      // Additive (screen-ish) composite so the logo lights up over the plasma
      // instead of a flat paste: result = bg + logo*(1-bg) + effects.
      vec3 bg=c;
      vec3 logoOut=bg+logo*1.7*logoHold*(1.0-bg)+logoGlow+logoDebris+vec3(ring)*logoHold*0.6;
      // Fade the WHOLE opener in from black over the first ~20% (pure black
      // at uLocal=0, fully visible by uLocal~0.2) and out over the handoff.
      float frameIn=smoothstep(0.0,0.20,uLocal);
      logoOut*=frameIn;
      return logoOut;}
  vec3 tunnel(vec2 p,float t){
   // Correct perspective tunnel: recede toward the SHARED camera target with a
   // true 1/z depth, plus a parallax dust field at real depths (camera-motion).
   vec3 ro=camPos(t),ta=camTgt(t);
   float roll=camRoll(t);
   vec3 rd=camDir(p,ro,ta,roll,1.5);
   vec3 dir3=rd-ro;
  float a=atan(dir3.y,dir3.x),r=max(length(p),.018);
  float z=1.0/r;                               // true perspective depth
  float depth=clamp(z*.5,0.,1.);
  vec2 q=vec2(a/PI,z*2.0+t*(1.4+.6*uBass));    // depth-scrolling
  float checker=mod(floor(q.x*10.)+floor(q.y*3.),2.);
  float ribs=pow(.5+.5*cos(q.y*PI*4.),24.);
  float spokes=pow(.5+.5*cos(a*16.+t*2.),28.);
  float fine=pow(.5+.5*sin(q.y*PI*10.+t*2.0),8.)*.3;
  float fog=exp(-1.2*r);
  vec3 c=pal(q.y*.03+t*.04)*(0.06+.7*checker+.8*ribs+.2*spokes+fine)*fog;
  c+=pal(t*.04)*exp(-5.0*r)*(0.5+1.0*uEnergy)*fog;
  c+=pal(t*.04)*pulse(r-(0.2+0.12*fract(t*.8)),.004)*1.6*uKick;
  c+=debris(p,t,18,1.3)*.6;
  // Parallax dust: real depths projected through the shared camera => the dust
  // sways with camera motion (near dust moves more) and is gravity-warped.
  for(int i=0;i<3;i++){
   float fi=float(i);
   float dpt=.5+fi*.5;
   vec2 dp=camParallax(p,dpt);
   dp+=gravityWarp(dp,.2+uBass*.2)*.5;
   float du=step(.982,hash(floor((dp+t*.08)*vec2(46.,46.))+fi*7.));
   c+=vec3(.6,.7,1.)*du*clamp(dpt,0.,1.2)*.45;
  }
  return c;}
  vec3 balls(vec2 p,float t){
   // Pixel-reactive tunnel: a 3D perspective tunnel (receding to the camera
   // target) whose interior is filled with a dense field of bright pixels at
   // real depths, projected through the SHARED camera. The pixels react to the
    // music: they light up with the bands, surge toward the vanishing point on
    // the kick, flash on snare, and are gravity-warped + kicked coherently.
    vec3 ro=camPos(t),ta=camTgt(t);
    float roll=camRoll(t);
    vec3 rd=camDir(p,ro,ta,roll,1.5);
    vec3 dir3=rd-ro;
   float a=atan(dir3.y,dir3.x),r=max(length(p),.018);
   float z=1.0/r;                                // true perspective depth
   float depth=clamp(z*.5,0.,1.);
   vec2 q=vec2(a/PI,z*2.0+t*(1.6+.8*uBass));     // depth-scrolling (fast on bass)
   float checker=mod(floor(q.x*10.)+floor(q.y*3.),2.);
   float ribs=pow(.5+.5*cos(q.y*PI*4.),24.);
   float spokes=pow(.5+.5*cos(a*16.+t*2.),28.);
   float fine=pow(.5+.5*sin(q.y*PI*10.+t*2.0),8.)*.3;
   float fog=exp(-1.2*r);
   // Tunnel walls (dimmer so the pixel field is the star).
   vec3 c=pal(q.y*.03+t*.04)*(0.04+.5*checker+.7*ribs+.18*spokes+fine)*fog;
   c+=pal(t*.04)*exp(-5.0*r)*(0.5+1.0*uEnergy)*fog;   // glowing core
   // Pixel field: bright reactive pixels INSIDE the tunnel at real depths.
   int npx=int(90.*uQuality)+20;
   for(int i=0;i<110;i++){
    if(i>=npx)break;
    float fi=float(i),h=hash1(fi*1.7);
    float ang=fi*2.399+1.0;
    float rr=.12+.55*h;                          // radial position in the tunnel
    // depth: near->far, scrolling toward the viewer, faster on kick
    float d=fract(h*.7+rr*.4+ t*(.35+.5*uKick)+h*.3);
    float zz=max(d,.03);
    float s=1.0/zz;                               // perspective scale
    vec2 pos=vec2(cos(ang),sin(ang))*rr*s;
    // reaction: pixels brighten with the band mix, surge in on kick, flash on snare
    float band=clamp(uLow+uMid+uHigh,0.,1.);
    float bright=(.25+.75*band)+.9*uKick+.6*uSnare;
    // gravity warp toward the vanishing point + kick surge
    pos*=1.0-uKick*.15;
    vec2 g=gravityWarp(pos,.2+uBass*.3)*.3;
    pos+=g;
    float sz=.0016*(2.0/zz);
    float dd=dot(p-pos,p-pos);
    c+=pal(h*.5+t*.03+fi*.002)*(sz/(dd+.0004))*bright*clamp(2.0/zz,.3,1.5)*fog;
   }
   // core shock ring (kick) + snare flash + debris.
   c+=pal(t*.04)*pulse(r-(0.2+0.12*fract(t*.8)),.004)*1.6*uKick;
   c+=vec3(1.)*shock(p,t,.03)*.5*uSnare;
   c+=debris(p,t,20,1.3)*.6;
   return c;}
vec3 voxel(vec2 p,float t){
 // 3D voxel terrain: perspective-projected heightfield, camera bobs on kick.
 vec3 col=vec3(0);
 float camY=0.38+0.06*uKick+0.03*sin(t*0.4);
 for(int i=0;i<110;i++){
  if(float(i)>110.*uQuality)break;
  float z=float(i)*.028+.3;
  float pers=1.0/z;                          // perspective scale
  vec2 w=vec2(p.x*pers,z*.6+t*.3);
  float h=.16*sin(w.x*8.)+.10*sin(w.y*10.-t)+.06*sin((w.x+w.y)*19.)
        +.04*noise(w*4.0+t*.2);              // detail octave
  float y=(p.y+camY)*pers-h;
  if(abs(y)<.012*pers){
   float shade=1.0-float(i)/110.0;
   float ao=smoothstep(0.,.2,h);             // valley shading (fake AO)
   col=pal(h*1.5+t*.03)*shade*(.8+.5*uKick)*(.5+.5*ao);
   // destructive: terrain craters flash on kick
   col+=vec3(1.,.6,.3)*exp(-h*6.0)*uKick*.5;
   break;
  }
 }
 // horizon glow + parallax stars for depth
 float sky=smoothstep(0.2,0.6,p.y);
 col+=vec3(.1,.15,.3)*sky;
 col+=vec3(.7,.8,1.)*step(.99,hash(floor(p*vec2(50.,80.))))*sky*.5;
 return col;}
 vec3 particles(vec2 p,float t){
  // 3D particle galaxy: particles at real depths, projected through the
  // SHARED camera (correct perspective + camera-motion parallax), and each is
  // gravity-warped toward the sun so the whole galaxy bends coherently.
   // Cache the camera ONCE (camPos runs several FBM noise calls) instead of
   // recomputing it for all 72 particle projections.
   vec3 ro=camPos(t),ta=camTgt(t);
   float roll=camRoll(t);
   vec3 c=vec3(0);
   for(int i=0;i<72;i++){
    if(float(i)>72.*uQuality)break;
    float fi=float(i),h=hash(vec2(fi,fi*7.));
    float z=1.0+3.0*hash1(fi*1.3);           // world depth in front of camera
    float a=fi*2.399+t*(.07+h*.12)+t*.06+.2*uBass;
    float rr=fract(h+t*(.025+.018*h));
    vec3 w=ro+vec3(cos(a)*rr*2.0,sin(a)*rr*2.0*.5,-z);
    // interaction: gravity warp + kick burst push
   vec2 g=gravityWarp(vec2(w.x-ro.x,w.y-ro.y),.2+uBass*.3);
   w+=vec3(g.x*0.3, g.y*0.3, 0.0);
   w-=dirTo(ro,w)*shock(p,t,.02)*.4;         // kick pushes galaxy outward
   vec3 s=projC(w,ro,ta,roll);
   float szDen=max(s.z,.05);                  // guard: never div by ~0 / behind cam
   vec2 sp=s.xy/szDen;                        // correct perspective
   float sz=.002*(2.0/szDen);
   c+=pal(h+t*.018+fi*.002)*(sz/(dot(p-sp,p-sp)+.0004))*(.5+uKick)*clamp(2.0/szDen,.4,1.4);
  }
  c+=vec3(1.)*shock(p,t,.025)*.4;
  c+=debris(p,t,20,1.1)*.5;
  return c;}
// Pure 3D: a raymarched Mandelbulb (power 8) with orbit-trap coloring,
// soft shadows, ambient occlusion, a moving key light, fresnel rim and an
// orbiting + dollying camera.
vec3 fractal(vec2 p,float t){
 float fl=1.5;
 float ca=t*.14+.12*sin(t*.05);
 vec3 ro=vec3(sin(ca)*3.3,1.15+.45*sin(t*.09),cos(ca)*3.3);
 vec3 ta=vec3(0,.05,0);
 vec3 rd=camRay(p,ro,ta,fl);
 vec3 keyDir=normalize(vec3(cos(t*.25),.7,sin(t*.25)));
 vec3 keyCol=vec3(1.0,.9,.75);
 vec3 col=vec3(0);
 float d=0.,trap=10.;
 int steps=int(90.*uQuality)+20;
 for(int i=0;i<110;i++){
  if(i>=steps)break;
  vec3 x=ro+rd*d;
  vec2 m=mapMandelbulb(x);
  trap=min(trap,abs(m.y-0.8));
  if(m.x<0.0012*d+0.0006){
   vec3 e=vec3(0.0012,0.0012,0.0012);
   vec3 n=normalize(vec3(mapMandelbulb(x+e.xxx).x,
                         mapMandelbulb(x+e.yyy).x,
                         mapMandelbulb(x+e.zzz).x)-m.x);
   float ao=calcAO(x,n);
   vec3 lit=light3(x,n,rd,keyDir,keyCol,1.0,ao);
   float fres=pow(1.0-max(dot(n,-rd),0.0),3.0);
   vec3 base=pal(trap*.16+t*.012+n.y*.12);
   col=base*lit*(1.2+uMelody*.4)+pal2(t*.03)*fres*1.1;
   break;
  }
  d+=m.x*0.9;
  if(d>7.0)break;
 }
 // Deep-space nebula backdrop, faint, so the fractal reads against it.
  float bg=noise(p*2.2+t*.03)+0.5*noise(p*5.0-t*.02);
  col+=pal(t*.02+.3)*bg*.06;
  // destructive: the fractal sheds debris on kick and flashes a shock
  col+=debris(p,t,24,1.0)*.5;
  col+=vec3(1.,.8,.6)*shock(p,t,.02)*.4*uKick;
  return col;
}
 vec3 grid(vec2 p,float t){
  // Correct perspective grid: a floor plane receding to the SHARED camera's
  // horizon (the sun), projected with true 1/z; the whole grid is gravity-
  // warped toward the sun and shock-deformed on the kick so the layers bend.
  vec2 q=rot(.18*sin(t*.2))*p;
  q+=gravityWarp(q,.15+uBass*.25);
  q+=kickDeform(q,t);
  float z=1./max(.045,abs(q.y+.42));
  vec2 g=vec2(q.x*z,z+t*(.9+.25*uEnergy));
  float line=min(abs(fract(g.x*5.)-.5),abs(fract(g.y*2.)-.5));
  float l=1.-smoothstep(.025,.075,line);
  float minor=1.-smoothstep(.08,.14,abs(fract(g.x*5.)-.5)+abs(fract(g.y*2.)-.5)-1.0);
  // The sun is the shared attractor, projected through the camera.
  vec3 s=proj(vec3(2.4,1.4,-2.8));
  vec2 sunS=vec2(s.x,s.y)/max(s.z,.4);
  float sun=exp(-18.*length(p-sunS));
  float sky=smoothstep(-.42,.3,q.y);
  float stars=step(.994,hash(floor(p*vec2(60.,90.))))*sky;
  vec3 c=pal(t*.025+g.y*.008)*l*clamp(z*.11,0.,1.)
        +pal(t*.025+g.y*.008+.05)*minor*clamp(z*.05,0.,1.)*.4
        +pal(t*.02)*sun*(0.7+0.6*uKick)
        +vec3(.05,.07,.14)*sky
        +vec3(.7,.8,1.)*stars*.5;
   c+=vec3(1.,.7,.4)*shock(p-sunS,t,.03)*.5;
   c+=debris(p,t,16,1.0)*.4;
   // 3D wireframe classics floating in the perspective world: a cube + an
   // octahedron at real depths, twisted in true 3D, interacting with the sun
   // (gravity) and the beat (pulse). They orbit slowly and bob on the bass.
   vec3 cc=camTgt(t)+vec3(cos(t*.12)*1.1,.35+.15*sin(t*.4)+.1*uBass,sin(t*.12)*1.1-1.2);
   vec3 oc=camTgt(t)+vec3(cos(t*.09+2.0)*1.5,.55+.15*cos(t*.33),sin(t*.09+2.0)*1.5-1.6);
   c+=wireCube(p,t,.45,cc)*1.2;
   c+=wireOcta(p,t,.55,oc)*1.2;
   return c;}
 vec3 raymarch(vec2 p,float t){
 float fl=1.5;
 float ca=t*.18;
 vec3 ro=vec3(sin(ca)*3.0,.7+.3*sin(t*.11),cos(ca)*3.0);
 vec3 rd=camRay(p,ro,vec3(0,0,0),fl);
 vec3 keyDir=normalize(vec3(cos(t*.3),.75,sin(t*.3)));
 vec3 keyCol=vec3(1.0,.85,.7);
 vec3 col=vec3(0);
 float d=0.;
 int steps=int(80.*uQuality)+20;
 for(int i=0;i<100;i++){
  if(i>=steps)break;
  vec3 x=ro+rd*d;
  float m=mapPrim(x);
  if(m<0.0015*d+0.0005){
   vec3 e=vec3(0.002,0.002,0.002);
   vec3 n=normalize(vec3(mapPrim(x+e.xxx),mapPrim(x+e.yyy),mapPrim(x+e.zzz)));
   float ao=calcAO(x,n);
   vec3 lit=light3(x,n,rd,keyDir,keyCol,1.0,ao);
   float fres=pow(1.0-max(dot(n,-rd),0.0),3.0);
   col=pal(t*.03+n.y*.15)*lit*(1.0+uKick*.6)+pal2(t*.05)*fres*1.0;
   break;
  }
  d+=max(m,0.0015);
  if(d>7.0)break;
 }
 col+=vec3(.05,.08,.12)*(1.0-length(p)*.4);
 return col;
}
  vec3 kaleido(vec2 p,float t){
   // 3D mirror chamber: nested depth rings sampled through the SHARED camera;
   // every ring shares the gravity warp + kick so the chamber coherently bends.
   vec3 c=vec3(0);
   float fl=1.5;
   vec3 ro=camPos(t),ta=camTgt(t);
   float roll=camRoll(t);
   vec3 rd=camDir(p,ro,ta,roll,fl);
   for(int i=0;i<4;i++){
    float fi=float(i);
    float depth=1.0-fi*.2;
    vec2 pp=vec2(projC(ro+rd*(2.0/depth),ro,ta,roll).xy);
   pp+=gravityWarp(pp,.2+uBass*.3);
   pp+=kickDeform(pp,t)*.4;
   float a=atan(pp.y,pp.x),r=length(pp);
   a=abs(mod(a+PI/8.+fi*.1,PI/4.)-PI/8.);
   vec2 q=rot(t*(.12+fi*.04))*(vec2(cos(a),sin(a))*r);
   float v=sin(q.x*15.-t*2.)+sin(q.y*19.+t)+sin(r*28.-t*1.4);
   c+=pal(v*.08+t*.025+fi*.06)*(.2+pow(.5+.5*sin(v*2.2),5.))*(.55-.1*fi)*(1.+.3*uHat);
  }
  c+=vec3(1.)*shock(p,t,.02)*.4;
  c+=debris(p,t,16,.9)*.4;
  return c;}
  vec3 roto(vec2 p,float t){
   // 3D rotozoomer: stacked checker planes at depth, projected through the
   // SHARED camera; layers share the gravity warp + kick shock.
   vec3 c=vec3(0);
   float fl=1.5;
   vec3 ro=camPos(t),ta=camTgt(t);
   float roll=camRoll(t);
   vec3 rd=camDir(p,ro,ta,roll,fl);
   for(int i=0;i<4;i++){
    float fi=float(i);
    float depth=1.0-fi*.2;
    vec2 pp=vec2(projC(ro+rd*(2.0/depth),ro,ta,roll).xy);
   pp+=gravityWarp(pp,.15+uBass*.2)*.7;
   pp+=kickDeform(pp,t)*.4;
   vec2 q=rot(t*(.45+fi*.08)+uBass*.2)*pp*(2.2+.5*sin(t*.17+fi));
   q+=vec2(sin(t*.31+fi),cos(t*.27+fi))*.3;
   vec2 cell=fract(q*6.)-.5;
   float ck=mod(floor(q.x*6.)+floor(q.y*6.),2.);
   float edge=aaLine(min(abs(cell.x),abs(cell.y)),.035);
   float rings=.5+.5*sin(length(q)*18.-t*4.);
   c+=pal(t*.04+ck*.2+fi*.05)*(.12+.5*ck+.3*rings)*(.55-.1*fi)
     +pal(t*.06+.5+fi*.05)*edge*.3*(.4+uHat)*(.55-.1*fi);
  }
  c+=vec3(1.)*shock(p,t,.025)*.4*uKick;
  return c;}
  vec3 fire(vec2 p,float t){
   // 3D flame: layered depth flames sampled through the SHARED camera (correct
   // perspective) + rising embers; layers share the gravity warp + kick.
   vec3 c=vec3(0);
   float fl=1.5;
   vec3 ro=camPos(t),ta=camTgt(t);
   float roll=camRoll(t);
   vec3 rd=camDir(p,ro,ta,roll,fl);
   for(int i=0;i<4;i++){
    float fi=float(i);
    float depth=1.0-fi*.22;
    vec2 pp=vec2(projC(ro+rd*(2.0/depth),ro,ta,roll).xy);
   pp+=gravityWarp(pp,.15+uBass*.25)*.6;
   pp+=kickDeform(pp,t)*(.4+.2*uKick);
   float y=pp.y+.76/depth;
   float n=0.;
   for(int j=1;j<6;j++){
    float f=float(j);
    n+=sin(pp.x*(6.5*f)+t*(2.4/f)+sin(y*8.*f+t*.3))*(.38/f);
   }
   float flame=smoothstep(.78,.03,y+.20*n+uKick*.12);
   float core=pow(flame,6.);
   c+=mix(vec3(.12,.005,.002),vec3(1.45,.20,.015),flame)*(0.55-0.11*fi)
     +vec3(1.4,1.05,.32)*core*(0.55-0.11*fi);
  }
  c+=debris(p,t,24,1.2)*.6;
  c+=vec3(1.,.5,.2)*shock(p,t,.03)*.4*uSnare;
  return c;}
  vec3 interference(vec2 p,float t){
   // 3D ripple: layered depth waves from two moving sources, sampled through the
   // SHARED camera; layers share the gravity warp so the ripple field coherently
   // bends toward the sun and pulses on the beat.
   vec3 c=vec3(0);
   float fl=1.5;
   vec3 ro=camPos(t),ta=camTgt(t);
   float roll=camRoll(t);
   vec3 rd=camDir(p,ro,ta,roll,fl);
   for(int i=0;i<3;i++){
    float fi=float(i);
    float depth=1.0-fi*.22;
    vec2 pp=vec2(projC(ro+rd*(2.0/depth),ro,ta,roll).xy);
   pp+=gravityWarp(pp,.2+uBass*.3);
   pp+=kickDeform(pp,t)*.5;
   float a=sin(length(pp-vec2(.45*sin(t*.3),.2))*35.-t*4.);
   float b=sin(length(pp+vec2(.35*cos(t*.23),.15))*42.+t*3.);
   float v=.5+.5*sin((a+b)*5.);
   c+=pal(v*.25+t*.02+fi*.05)*pow(v,3.)*(0.6-0.12*fi);
  }
  c+=vec3(1.)*shock(p,t,.025)*.35;
  return c;}
  vec3 vectorStorm(vec2 p,float t){
   // 3D vector storm: layered-depth vector lines sampled through the SHARED
   // camera; every layer shares the gravity warp + kick so the storm coherently
   // bends toward the sun and bursts on the beat. The camera (ro/ta/roll) and
   // the per-pixel ray (rd) are invariant across the 18 line layers, so they are
   // computed ONCE here instead of 18x per pixel (each camPos does several FBM
   // noise calls).
    vec3 c=vec3(0);
    float fl=1.5;
    vec3 ro=camPos(t),ta=camTgt(t);
    float roll=camRoll(t);
    vec3 rd=camDir(p,ro,ta,roll,fl);
    vec2 sunS=vec2();
    {
     vec3 s=projC(vec3(2.4,1.4,-2.8),ro,ta,roll);   // sun screen pos, once
     sunS=vec2(s.x,s.y)/max(s.z,.4);
    }
   for(int i=0;i<18;i++){
    if(float(i)>18.*uQuality+.5)break;
    float fi=float(i),h=hash1(fi*2.1);
    float depth=.6+.6*h;
    vec2 pp=vec2(projCam(ro+rd*(2.0/depth),ro,ta,roll).xy);
    // gravityWarp (inlined: sunS already computed) + kick shock.
    vec2 toSun=sunS-pp;
    float gd=length(toSun);
    pp+=toSun*(.2+uBass*.3)*.5/(0.6+gd*gd);
    float klen=length(pp);
    pp+=(pp/max(klen,.02))*shock(pp,t,.02)*.35*.5;
    float a=fi*.349+t*(.24+.015*fi);
   vec2 n=vec2(cos(a),sin(a));
   float d=abs(dot(pp,n)-(.18*sin(t*.31+fi)+.35*sin(fi*2.1)));
   float dash=.5+.5*sin(dot(pp,vec2(-n.y,n.x))*34.+t*3.+fi);
   c+=pal(fi*.07+t*.025+fi*.004)*exp(-d*70.)*pow(dash,8.)*(.1+.3*uEnergy)*(.5+.5*depth);
  }
  float osc=abs(p.y-(.18*sin(p.x*11.+t*2.)+.06*sin(p.x*27.-t*3.)));
  c+=vec3(.35,1.,.75)*exp(-osc*80.)*(.35+.9*uKick);
  c+=pal(t*.04)*textBand(p-vec2(0.,-.38),t)*1.7;
  c+=debris(p,t,16,1.0)*.4;
  return c;}
  vec3 credits(vec2 p,float t){
   // Backdrop (dimmed so the banner is the hero): deep 3D + TRON + vortex.
   vec3 c=particles(p,t)*.16+grid(p,t)*.16+vectorStorm(p,t)*.20;
   c+=tronScroller(p,t)*.20;                       // subtle TRON floor
   c+=vortex(p,t)*.16;                             // slow spiraling backdrop
   c+=lightLanes(p,t)*.12;                         // gentle light lanes
   // Wireframe classics orbiting behind the banner (interaction + depth).
   vec3 cc=camTgt(t)+vec3(cos(t*.13)*1.4,.5,sin(t*.13)*1.4-1.3);
   vec3 oc=camTgt(t)+vec3(cos(t*.09+2.2)*1.7,.7,sin(t*.09+2.2)*1.7-1.7);
   c+=wireCube(p,t,.4,cc)*0.7;
   c+=wireOcta(p,t,.5,oc)*0.7;
    // The hero: the ASCII-art banner with the rising "asc" reveal.
    c+=banner(p,t)*1.35;
    // Fixed scroller band (lower third) - clean + readable.
    float band=textBand(p-vec2(0.,-.58),t);
    c+=vec3(.2,1.,.75)*band*2.6;
    // Demoscene title card (object) - centered, pulsing with the beat.
    c+=titleCard(p,t,.18,-.02)*1.8*(0.85+0.15*beatPulse());
    float bars=smoothstep(.012,0.,abs(abs(p.y)-.22))*(.5+.5*sin(p.x*30.+t*3.));
    float block=creditsBlock(p,t);
    c+=pal(t*.03+block*.1)*block*1.6;
    return c+pal(t*.03)*bars*.4;}
 vec3 finale(vec2 p,float t){
  // Composite finale: deep 3D layers + TRON grid + vortex + light lanes +
  // heavy debris + shock + demoscene title card.
  vec3 c=.30*tunnel(p,t)+.25*particles(p,t)+.22*kaleido(p,t)+.18*roto(p,t);
  c+=tronScroller(p,t)*.5;
  c+=vortex(p,t)*.35;                              // spiraling core overlay
  c+=lightLanes(p,t)*.3;                           // racing light lanes
  float ring=exp(-65.*abs(length(p)-(.42+.07*uKick)));
  c+=pal(t*.04)*ring*2.;
  c+=vec3(1,.8,.5)*exp(-8.*length(p))*uSection;
   c+=debris(p,t,30,1.4)*.7;                        // full destructive storm
   c+=vec3(1.)*shock(p,t,.03)*.6;
   // Wireframe classics showcased in the finale: a cube + octahedron orbiting
   // the core, interacting with the beat + the TRON grid.
   vec3 fc=camTgt(t)+vec3(cos(t*.15)*.9,.3,sin(t*.15)*.9-1.0);
   vec3 fo=camTgt(t)+vec3(cos(t*.11+2.5)*1.3,.55,sin(t*.11+2.5)*1.3-1.4);
   c+=wireCube(p,t,.5,fc)*1.3;
   c+=wireOcta(p,t,.6,fo)*1.3;
   c+=titleCard(p,t,.16,-.02)*1.2;                  // demoscene title object
   return c;}
 // --- Advanced scenes ---
 vec3 starfield(vec2 p,float t){
   // True 3D starfield: stars at real depths flying past the SHARED camera
   // (correct perspective + camera motion), so the warp reads as real depth.
   // Cache the camera ONCE (camPos runs several FBM noise calls) instead of
   // recomputing it for all 90 star projections.
   vec3 ro=camPos(t),ta=camTgt(t);
   float roll=camRoll(t);
   vec3 c=vec3(0);
   for(int i=0;i<90;i++){
    if(float(i)>90.*uQuality)break;
    float fi=float(i),h=hash(vec2(fi,fi*3.7));
    float a=fi*2.399+2.0,rr=.35+h*.65;
    float d=mod(h+fract(t*(.32+.12*uEnergy)+h*.5),1.0);
    float z=max(.05,d)*4.0;                    // world depth ahead of camera
    vec3 w=ro+vec3(cos(a)*rr*2.0,sin(a)*rr*2.0,-z);
    vec3 s=projC(w,ro,ta,roll);
   vec2 sp=s.xy/max(s.z,.4);                  // correct perspective
   vec2 dir=normalize(sp+vec2(1e-4));
   float len=length(p-sp);
   // Motion streaks: elongate along velocity (radial, screen space).
   float streak=exp(-9.0*len/max(d,.05))*exp(-30.0*abs(dot(p-sp,dir))/max(d,.05));
   vec2 g=gravityWarp(sp,.1+uBass*.2);
   float glow=exp(-9.0*length(p-sp-g)*max(d,.05));
   vec3 tint=mix(vec3(.7,.85,1.0),pal(h*7.0),h*.5);
   c+=tint*(streak+glow*.6)*(.25+.75*uEnergy)*fract(d*7.0+h);
  }
  c+=vec3(.3,.4,.7)*exp(-5.0*length(p))*(.2+.5*uEnergy);
  return c;}
vec3 fluid(vec2 p,float t){
 float a=0.;
 for(int i=0;i<7;i++){
  float fi=float(i);
  vec2 c=1.1*vec2(sin(t*(.31+fi*.07)+fi*1.7),cos(t*(.23+fi*.05)+fi*2.9));
  float d=length(p-c);
  a+=exp(-d*d*3.2)*(.6+.4*sin(t*2.+fi));
 }
 // FBM + caustic shimmer for surface detail.
 float n=noise(p*2.5+t*.4)+.5*noise(p*5.0-t*.3);
 float caustic=pow(noise(p*7.0+t*.7)*noise(p*9.0-t*.5),2.0)*8.0;
 vec3 c=pal(a*.28+t*.02+n*.05)*(.3+.9*a);
 c+=pal2(t*.03)*pow(n,3.)*.35;
 c+=vec3(.4,.8,1.)*caustic*.12*uEnergy;
 c+=vec3(1.)*uSnare*.08;
 return c;}
float mapIco(vec3 p){
 p.xy*=rot(uTime*.3);
 p.xz*=rot(uTime*.21+uBass*.2);
 float ico=sdIcosa(p*1.0);
 vec3 s=p-vec3(cos(uTime*.7)*.75,sin(uTime*.5)*.55,sin(uTime*.7)*.75);
 return min(ico,sphere(s,.22));
}
// ---- Quantum scene: sun + rotating torus-knot "sacred structure" ----
 float torusKnotSDF(vec3 p,float R,float r){
 float a=atan(p.z,p.x);
 float rad=length(p.xz);
 float theta=a*3.0;               // 3-lobe (p=3,q=5 style) knot
 vec3 cc=vec3(cos(theta)*R,sin(2.0*theta)*R*.5,0.0);
 return length(p-cc)-r;
}
float mapKnot(vec3 p){
 p.xy*=rot(uTime*.18);
 p.xz*=rot(uTime*.11+uBass*.15);
 p.y+=sin(uTime*.6)*.3;           // bobbing
 return torusKnotSDF(p*1.0,.9,.16);
}
// Full quantum map: knot + a distant pulsing sun sphere.
float mapQuantum(vec3 p){
 vec3 sp=p-vec3(2.4,1.4,-2.8);
 float sun=sphere(sp,.55+.12*uKick);
 return min(mapKnot(p),sun);
}
vec3 quantumCamRay(vec2 p,float fl,vec3 ro,vec3 ta){return camRay(p,ro,ta,fl);}
vec3 icosahedron(vec2 p,float t){
 float fl=1.5;
 float ca=t*.2+.3*sin(t*.07);
 vec3 ro=vec3(sin(ca)*2.7,1.0+.4*sin(t*.09),cos(ca)*2.7);
 vec3 rd=camRay(p,ro,vec3(0,.1,0),fl);
 vec3 keyDir=normalize(vec3(cos(t*.35),.7,sin(t*.35)));
 vec3 keyCol=vec3(.85,.95,1.0);
 vec3 col=vec3(0);
 float d=0.;
 int steps=int(90.*uQuality)+20;
 for(int i=0;i<110;i++){
  if(i>=steps)break;
  vec3 x=ro+rd*d;
  float m=mapIco(x);
  if(m<0.0015*d+0.0005){
   vec3 e=vec3(0.0015,0.0015,0.0015);
   vec3 n=normalize(vec3(mapIco(x+e.xxx),mapIco(x+e.yyy),mapIco(x+e.zzz)));
   float ao=calcAO(x,n);
   vec3 lit=light3(x,n,rd,keyDir,keyCol,1.0,ao);
   float fres=pow(1.0-max(dot(n,-rd),0.0),3.0);
   col=pal(t*.04+n.y*.2)*lit*(1.0+uKick*.5)+pal2(t*.06)*fres*1.3;
   break;
  }
  d+=max(m,0.0015);
  if(d>6.5)break;
 }
 col+=vec3(.04,.05,.1)*(1.0-length(p)*.4);
 return col;
}
vec3 warp(vec2 p,float t){
 vec2 q=p;
 for(int i=0;i<5;i++){
  q+=.12*vec2(noise(q*2.0+t*.5),noise(q*2.0+5.2-t*.4));
 }
 float v=noise(q*3.0+t*.6);
 float v2=noise(q*6.0-t*.4);
 vec3 c=pal(v*.4+t*.03)*(.25+.9*v);
 c+=pal2(t*.04)*pow(v,4.)*.5*uBass;
 c+=pal(v2*.3+t*.05)*pow(v2,3.)*.3*uMelody;
 c+=vec3(1.)*uMelody*.06;
 return c;}
vec3 prism(vec2 p,float t){
  // Guard atan(0,0) at the exact screen-center pixel (undefined in GLSL).
  float a=length(p)<1e-4?0.0:atan(p.y,p.x);
  float seg=3.0;
 float aa=mod(a+t*.25,PI/seg)-PI/(2.*seg);
 vec2 d=vec2(cos(aa),sin(aa));
 float dist=dot(p,d);
 float band=fract(dist*4.-t*.8);
 float lit=step(dist,0.);
 vec3 c=vec3(0);
 c+=vec3(1.,.3,.3)*step(band,.33)*lit;
 c+=vec3(.3,1.,.3)*step(.33,band)*step(band,.66)*lit;
 c+=vec3(.3,.3,1.)*step(.66,band)*lit;
 c*=.4+.6*uEnergy;
 c+=pal(t*.05)*exp(-8.*length(p))*uKick*.8;
 return c;}
vec3 lissajous(vec2 p,float t){
 vec3 c=vec3(0);
 for(int i=0;i<40;i++){
  if(float(i)>40.*uQuality)break;
  float fi=float(i),tt=fi*.07+t*.8;
  vec2 x=vec2(sin(3.0*tt+.6)*.62,sin(2.0*tt)*.62);
  float d=length(p-x);
  c+=pal(fi*.05+t*.03)*exp(-d*d*220.)*(.4+.6*uMelody);
 }
 float osc=abs(p.y-.62*sin(2.0*(t*.8+1.5))-.3*sin(4.0*(t*.8)));
 c+=vec3(.4,1.,.8)*exp(-osc*90.)*(.3+.7*uKick);
 return c;}
vec3 orbits(vec2 p,float t){
 vec3 c=vec3(0);
 float r=length(p);
 for(int i=0;i<6;i++){
  float fi=float(i);
  float R=.18+fi*.11;
  float spd=.7-fi*.08;
  float th=t*spd+fi*1.1;
  // 3D-like ellipse (tilted) for depth: y compressed + parallax by ring.
  float tilt=.55+fi*.06;
  vec2 s=vec2(cos(th)*R,sin(th)*R*tilt);
  float d=length(p-s);
  c+=pal(fi*.11+t*.02)*exp(-d*d*140.)*(.5+.5*uBass);
  // Orbit path as an ellipse (brighter where "near" = larger y).
  float ea=atan(p.y/tilt,p.x);
  float pr=1.0/(abs(cos(ea))*R+abs(sin(ea))*R*tilt);
  float path=exp(-abs(pr-1.0)*40.)*smoothstep(.0,1.0,sin(ea)) ;
  c+=pal(fi*.11+t*.02+.1)*path*.22;
 }
 // Central star with corona + kick flare.
 c+=vec3(1.,.85,.5)*exp(-8.*r)*(.4+.6*uKick);
 c+=vec3(1.,.6,.3)*exp(-22.*r)*(.3+.9*uKick);
 return c;}
vec3 datastream(vec2 p,float t){
  vec3 c=vec3(0);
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
   c+=vec3(.2,1.,.5)*col*step(y,p.y)*exp(-10.*(p.y-y));
   c+=vec3(.2,1.,.5)*col*pulse(p.y-y,.0008)*.8;
    // Falling glyph characters (matrix-style) in each column: map the column
    // width across the full 5-unit glyph width (u in [0,5]) and each 1/9
    // screen-row across the 7-unit glyph height (v in [0,7]).
    float row=floor(p.y*9.0);
    int ch=int(mod(fi*13.0+row*7.0+t*6.0,14.0))+1;
    vec2 gp=vec2((p.x-x)/colw*2.5+2.5, fract(p.y*9.0)*7.0);
    float g=glyphCell(gp.x,gp.y,ch)*col*step(y,p.y+0.12);
    c+=vec3(.4,1.,.6)*g*.7*exp(-12.0*(p.y-y));
  }
 float head=pulse(p.y-.35,.001)*step(abs(p.x+.2),.03);
 c+=vec3(.2,1.,.5)*head*.6;
 c+=vec3(1.)*uHigh*.04;
 return c;}

 // ---- Quantum Solar Simulator: sun + torus-knot "sacred structure" ----
 // A pulsing HDR sun (with god rays) sits off-axis; a rotating 3-lobe
 // torus-knot structure orbits/bobs in front, raymarched with the full 3D
 // light/shadow/AO rig. A gravitational well bends the parallax dust toward
 // the sun, an entanglement grid pulses, and the energy nebula washes the
 // backdrop. All driven by the music (bass = gravity/warp, kick = sun flare,
 // snare = structure shock, melody = color phase).
 vec3 quantum(vec2 p,float t){
  float fl=1.5;
  float ca=t*.16+.12*sin(t*.05)+uBass*.1;
  vec3 ro=vec3(sin(ca)*3.1,1.0+.5*sin(t*.09),cos(ca)*3.1);
  vec3 ta=vec3(.3,.15,-.4);
  vec3 rd=camRay(p,ro,ta,fl);
  vec3 keyDir=normalize(vec3(cos(t*.35),.8,sin(t*.35)));
  vec3 keyCol=vec3(1.0,.85,.6);
  vec3 col=vec3(0);
  // Energy nebula backdrop (faint, so the knot + sun read against it).
  float bg=noise(p*1.8+t*.03)+.5*noise(p*4.2-t*.02)+.25*noise(p*9.0+t*.04);
  col+=pal(t*.02+.15)*bg*(.05+.06*uBass);
  // Raymarch the knot + sun.
  float d=0.;
  int steps=int(90.*uQuality)+20;
  for(int i=0;i<110;i++){
   if(i>=steps)break;
   vec3 x=ro+rd*d;
   float m=mapQuantum(x);
   if(m<0.0014*d+0.0005){
    vec3 e=vec3(0.0014,0.0014,0.0014);
    vec3 n=normalize(vec3(mapQuantum(x+e.xxx),mapQuantum(x+e.yyy),mapQuantum(x+e.zzz)));
    float ao=calcAO(x,n);
    vec3 lit=light3(x,n,rd,keyDir,keyCol,1.0,ao);
    float fres=pow(1.0-max(dot(n,-rd),0.0),3.0);
    // Is the sun the hit surface? (sun is off to +x/-z)
    float isSun=step(length(x-vec3(2.4,1.4,-2.8))-.8,0.0);
    // Knot: violet/magenta spectral, sun: gold.
    vec3 knotCol=pal(.55+.2*fract(t*.03)*0.0+t*.012+n.y*.12+uMelody*.05);
    vec3 sunCol=vec3(1.0,.78,.4);
    vec3 base=mix(knotCol,sunCol,isSun);
    vec3 litm=mix(lit,vec3(1.2),isSun*.85);   // sun is self-lit
    float flare=isSun*(1.0+2.0*uKick);
    col=base*litm*(1.0+uMelody*.3)+pal2(t*.04)*fres*1.3+sunCol*flare;
    break;
   }
   d+=max(m,0.0014);
   if(d>8.0)break;
  }
  // Sun glow + god rays (screen-space radial streaks from the sun's screen pos).
  // The sun sits off-axis (sunW=vec3(2.4,1.4,-2.8)); its projected screen
  // position is roughly fixed given ro/ta, so we use a constant screen anchor.
  vec2 sunScreen=vec2(.62,.34);   // off-axis, matches sunW/ro/ta roughly
  vec2 toSun=sunScreen-p;
  float sunGlow=exp(-8.0*length(toSun))*(1.0+1.5*uKick);
  col+=vec3(1.0,.8,.45)*sunGlow*(.5+.6*uEnergy);
  // God rays: radial anamorphic streaks toward the sun.
  vec2 toC=toSun/length(toSun+vec2(1e-4));
  float rays=0.0;
  for(int i=0;i<5;i++){
   float a=6.28318*float(i)/5.0+t*.12;
   vec2 dir=vec2(cos(a),sin(a));
   rays+=exp(-abs(dot(toC,dir))*3.2)*exp(-length(toSun)*1.4);
  }
  col+=vec3(1.0,.7,.4)*rays*(.06+.10*uEnergy+.08*beatPulse());
  // Gravitational dust: parallax field bent toward the sun.
  for(int i=0;i<3;i++){
   float fi=float(i);
   vec2 dp=parallax(p,0.5+fi*.4);
   vec2 bend=toSun*(0.4/(1.0+fi*.5))*(1.0+uBass*.8);
   vec2 gd=dp-bend;
   float s=hash(floor(gd*24.0)+fi*11.0);
   col+=pal(fi*.25+t*.03)*step(.97,s)*(0.10+0.10*uBass)*(1.0/(1.0+fi*.4));
  }
  // Entanglement grid: faint pulsing lattice, warp-bent by bass.
  vec2 gq=p*(1.0+uBass*.15);
  gq+=vec2(noise(gq*1.5+t*.2),noise(gq*1.5-t*.2))*.18*uBass;
  float gx=aaLine(sin(gq.x*6.28318+t*.3),.02);
  float gy=aaLine(sin(gq.y*6.28318-t*.24),.02);
  float lat=max(gx,gy);
  col+=pal(.5+uBass*.2)*lat*(.04+.05*uMid);
  // Destructive: the structure sheds debris on kick + a shock ring on snare.
  col+=debris(p,t,26,1.1)*.5;
  col+=vec3(1.,.85,.6)*shock(p,t,.02)*.4*uKick;
  col+=vec3(.6,.4,1.)*shock(p-vec2(.1,.08),t+.04,.015)*.35*uSnare;
  return col;
 }
  // ---- MIRROR: an 8-way mirror kaleido chamber with 3D wireframe objects ----
  // The screen is divided into 8 pie slices; each slice is a mirror of its
  // neighbour, so the wireframe cube + octahedron (rendered in one slice) are
  // repeated into a symmetric mandala. The whole mandala rotates with the bass
  // and flares on the kick. A true "mirror ball" room: a demoscene classic.
  vec3 mirrorScene(vec2 p,float t){
   vec3 c=vec3(0);
   // 8-way mirror: fold the angle into [0, PI/4) and mirror alternate slices.
   float a=atan(p.y,p.x),r=length(p);
   float cell=a/ (PI/4.0);
   float ci=floor(cell);
   float fa=fract(cell);
   // Mirror: even slices go one way, odd slices are flipped.
   fa=(int(ci)%2==0)?fa:1.0-fa;
   float ma=fa*(PI/4.0);
   vec2 q=vec2(cos(ma),sin(ma))*r;
   // The mirror boundary lines glow (the "mirror seams").
   float seam=exp(-abs(fract(cell)-0.5)*30.0)*0.6;
   // Slow rotation of the whole mandala (music-driven).
   q*=rot(t*.06+uBass*.3);
   // 3D wireframe objects INSIDE the mirror cell (one cube + one octahedron).
   float scl=0.5+0.15*sin(t*.4);
   vec3 cc=vec3(0.0,.2,0.0);
   c+=wireCube(q,t,scl,cc)*1.1;
   c+=wireOcta(q,t,scl*1.1,vec3(0.15,.25,.1))*1.1;
   // Central hot core where all mirrors meet.
   c+=pal(t*.05)*exp(-r*7.0)*(0.4+0.9*beatPulse()+0.5*uKick);
   // Mirror seams (the glowing fold lines).
   c+=pal(t*.04+0.2)*seam*clamp(1.0/r,0.0,1.5)*0.8;
   // A faint radial vignette so the mandala reads against the black.
   c+=vec3(0.02,0.03,0.06)*(1.0-r*0.5);
   c+=debris(p,t,16,0.9)*0.4;
   return c;}
  // ---- GALAXY: a rotating spiral galaxy with 2D texture-array stars ----
  // Two logarithmic spiral arms of glowing stars at real depths, projected
  // through the shared camera. A bright galactic core glows at the center;
  // the arms wind with the bass and brighten with the melody. The stars are
  // hashed (deterministic per-run via uSeed) and twinkle on the beat.
  vec3 galaxy(vec2 p,float t){
   vec3 c=vec3(0);
   // Galactic core: a bright warm bloom at the center (the "bulge").
   float r=length(p);
   c+=vec3(1.0,0.85,0.6)*exp(-r*4.0)*(0.5+0.7*beatPulse()+0.5*uBass)*1.3;
   // Spiral arms: two arms, each a band of hashed stars at a spiral angle.
   for(int arm=0;arm<2;arm++){
    float af=float(arm)*PI;               // the two arms are 180 deg apart
    float a0=atan(p.y,p.x)+af;
    // Logarithmic spiral: angle offset grows with radius (the wind).
    float wind=1.9-1.6*exp(-r*1.4)+uBass*.5;
    float sa=a0-r*wind+t*.05;
    // The arm is a band in (radius, spiral-angle) space.
    float band=exp(-abs(fract(sa/PI+ r*.3 - t*.02)-0.5)*4.0);
    // Stars: hashed points inside the band, at real depths.
    for(int i=0;i<60;i++){
     if(float(i)>60.*uQuality)break;
     float fi=float(i),h=hash(vec2(fi,fi*3.1+arm*7.0)+uSeed*13.0);
     float ang=fi*2.399+h*6.28318;
     float rr=.2+.8*h;                    // radial position along the arm
     float aa=ang+rr*wind+t*.05+af;
     vec2 pos=vec2(cos(aa),sin(aa))*rr;
     // Star twinkle + size (closer = bigger + brighter).
     float tw=0.5+0.5*sin(t*(2.0+4.0*h)+h*40.0);
     float sz=.0018*(1.5+rr);
     float dd=dot(p-pos,p-pos);
     c+=pal(h*.4+t*.02+arm*.1)*exp(-dd*500.0)*sz*(.3+.7*tw)*(0.4+uMelody)*band;
    }
    // The arm's own glow (a soft band, not just points).
    c+=pal(t*.03+arm*.15)*band*exp(-r*.8)*(.2+.5*uEnergy)*.6;
   }
   // A few background field stars (parallax dust).
   for(int i=0;i<3;i++){
    float fi=float(i);
    float du=step(.985,hash(floor((p+t*.05)*vec2(40.,40.))+fi*11.0));
    c+=vec3(.6,.7,1.)*du*(0.15+0.1*fi)*.4;
   }
   c+=vec3(1.)*shock(p,t,.03)*.4*uKick;
   return c;}
  // ---- BLOOM: a fireworks / starburst finale ----
  // On each strong beat a starburst "firework" detonates: a ring of glowing
  // particles flung outward, trailing embers, and a bright core flash. Up to
  // 4 bursts coexist (staggered), so the finale is a continuous shower. The
  // bursts are deterministic (seeded) and music-driven (kick = detonation).
  vec3 bloomScene(vec2 p,float t){
   vec3 c=vec3(0);
   float r=length(p);
   // 4 staggered bursts, each with its own detonation phase.
   for(int b=0;b<4;b++){
    float fi=float(b);
    // Each burst detonates on its own beat sub-phase; the detonation time is
    // deterministic per burst index.
    float phase=fract(t*.25+fi*.25);         // 0..1 through the burst life
    float det=exp(-phase*6.0);               // 1 at detonation, decays
    float amp=max(det,uKick*det);            // music gates the detonation
    if(amp<0.01)continue;
    // Burst center (seeded, drifts slowly).
    float hb=hash(vec2(fi,fi*5.1)+uSeed*7.0);
    vec2 bc=vec2(hb-.5,hash(vec2(fi*3.0,1.0)+uSeed*3.0)-.5)*0.6;
    // A ring of particles flung outward from the burst center.
    for(int i=0;i<48;i++){
     if(float(i)>48.*uQuality)break;
     float ii=float(i),h=hash(vec2(ii,fi*3.0));
     float ang=h*6.28318+ii*.4;
     float spd=.5+0.8*h;
     // Particles fly outward and fall (gravity), leaving a trail.
     float pos=phase*spd*1.2;
     vec2 dir=vec2(cos(ang),sin(ang));
     vec2 pp=bc+dir*pos-vec2(0.0,phase*phase*.4);   // gravity droop
     float sz=.004*(1.0-phase*.5);
     float dd=dot(p-pp,p-pp);
     // Trail: a streak behind each particle (from the center to the particle).
     vec2 to=pp-bc;
     float tl=0.;
     float tt=clamp(dot(p-bc,to)/max(dot(to,to),1e-4),0.,1.);
     vec2 prj=bc+to*tt;
     tl=exp(-dot(p-prj,p-prj)/max(dot(to,to)*.0008,.00008));
     float colr=pal(h*.6+t*.02+fi*.1);
     c+=colr*(exp(-dd*900.0)*sz+tl*sz*.5)*amp*(.4+.9*(1.0-phase));
    }
    // The core flash at detonation.
    c+=vec3(1.0,0.9,0.7)*exp(-dot(p-bc,p-bc)*200.0)*amp*2.0;
    // A shock ring expanding from the burst center.
    c+=vec3(1.0,0.8,0.5)*exp(-abs(r-length(p-bc)-phase*1.4)*40.0)*amp*.5;
   }
   // A subtle starfield backdrop so the black isn't empty between bursts.
   float du=step(.99,hash(floor(p*vec2(60.,60.))));
   c+=vec3(.5,.6,.9)*du*.3;
    // Global kick flash + debris.
    c+=vec3(1.)*uKick*.12;
    c+=debris(p,t,24,1.3)*.5;
    return c;}
  // ---- WAVEFORM: an integrated, audio-reactive 3D waveform + spectrum wall ----
  // The dedicated "the music IS the picture" scene: a 3D row of vertical
  // spectrum bars (one per frequency bin) whose heights are driven by the REAL
  // audio band analysis (uLow/uMid/uHigh + per-bin noise shaped by the bands),
  // plus a live oscilloscope-style waveform line across the top and a mirrored
  // "water" reflection. This is the integration point where the analyzer's
  // band data becomes the hero, not just a per-scene modulator.
  vec3 waveform(vec2 p,float t){
   vec3 c=vec3(0);
   // The band levels (0..1), smoothed by the C++ already. These drive the
   // bar heights so the shape tracks the actual music, not just time.
   float low=uLow, mid=uMid, high=uHigh;
   float energy=uEnergy, kick=uKick;
   // A 3D perspective floor for the bars: project a row of bar positions
   // through the shared camera (cached once) so the wall has real depth + a
   // horizon. The bars recede toward the vanishing point.
   vec3 ro=camPos(t),ta=camTgt(t);
   float roll=camRoll(t);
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
   c+=vec3(1.0,0.95,0.8)*exp(-oscD*300.0)*(0.3+0.9*kick);   // bright core
   // The spectrum bars: a 3D row receding to the vanishing point.
   for(int i=0;i<NB;i++){
    if(float(i)>float(NB)*uQuality)break;
    float fi=float(i);
    // Frequency bin -> band weight: low bins follow uLow, mid follow uMid,
    // high follow uHigh, so the bar shape mirrors the analyzer's spectrum.
    float fx=fi/nb;                       // 0 (left/low) .. 1 (right/high)
    float bandLow =exp(-fx*3.0);          // leftmost bins are "low"
    float bandMid =exp(-abs(fx-0.5)*4.0); // center bins are "mid"
    float bandHigh=exp(-(1.0-fx)*3.0);    // rightmost bins are "high"
    // Per-bin value: PREFER the real FFT spectrum (uSpectrum[bin]) when audio
    // is playing - each bar then shows the ACTUAL amplitude at that frequency.
    // When uSpectrum is all zero (no audio), fall back to the 3 one-pole bands
    // (uLow/uMid/uHigh) mapped across the bins so the scene still looks right.
    // A small per-bin moving noise adds texture + independent motion.
    float h0=hash(vec2(fi,fi*1.7));
    float bin=0.55+0.45*sin(t*(3.0+5.0*h0)+fi*0.6);
    float fftBin=0.0;
    // Map this bar's position to a spectrum band index (0..63, bass -> treble).
    int sb=int(clamp(fx,0.0,0.999)*63.0);
    fftBin=uSpectrum[sb];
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
    vec3 world=vec3(bx,0.0,bz);
    vec3 s=projC(world,ro,ta,roll);
    float zden=max(s.z,0.3);
    vec2 sp=s.xy/zden;                     // perspective screen pos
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
    vec3 col=mix(vec3(1.0,0.5,0.15),vec3(0.2,0.9,0.5),bandMid)
            *mix(vec3(1.0),vec3(0.3,0.5,1.0),bandHigh*0.7);
    col=pal(fx*0.4+t*0.02+0.1);            // a coherent scene palette
    col=mix(col,vec3(1.0,0.6,0.2),bandLow*0.4);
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
   vec3 sunS=projC(vec3(0.0,0.6,-4.0),ro,ta,roll);
   vec2 sunP=sunS.xy/max(sunS.z,0.4);
   c+=vec3(0.2,0.4,0.8)*exp(-abs(p.y-0.0)*14.0)*(0.3+0.5*energy);
   c+=pal(t*0.03)*exp(-length(p-sunP)*4.0)*(0.4+0.6*kick);   // horizon sun
    c+=debris(p,t,16,1.0)*0.4;
    c+=vec3(1.)*kick*0.08;
    return c;}
  // ---- SPECTRUM: a full-screen, audio-reactive 3D spectrum waterfall/heatmap ----
  // The real FFT spectrum (64 bands, bass -> treble) rendered as a perspective
  // 3D "waterfall" of columns: each column is one frequency band, its height is
  // the band's live amplitude, and a rolling time axis makes the spectrum scroll
  // away like an oscilloscope-on-steroids / audio waterfall. The columns are
  // projected through the shared camera (real depth), color-coded by frequency
  // (bass = warm/red, treble = cool/blue) and by intensity (hot = bright), and
  // the tops bloom. When uSpectrum is zero (no audio) it falls back to a
  // music-only rolling pseudo-spectrum so the scene still sings.
  vec3 spectrum3d(vec2 p,float t){
   vec3 c=vec3(0);
   vec3 ro=camPos(t),ta=camTgt(t);
   float roll=camRoll(t);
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
     if(float(b)>float(NB)*uQuality)break;
     float fb=float(b);
     float fx=fb/float(NB);                  // 0 (left/bass) .. 1 (right/treble)
     // Real FFT band (with a per-column micro-jitter for life), else a
     // music-only fallback: the bands modulated by a rolling noise field.
     int sb=int(clamp(fx,0.0,0.999)*63.0);
     float h0=hash(vec2(fb,fb*1.3));
     float real=uSpectrum[sb];
     float fbk=0.55+0.45*sin(timeShift*(4.0+4.0*h0)+fb*0.5);
     float level;
     if(real>0.003)level=real*1.5*fbk;
     else level=(uLow*exp(-fx*3.0)+uMid*exp(-abs(fx-0.5)*4.0)+uHigh*exp(-(1.0-fx)*3.0))*fbk;
     level=clamp(level,0.0,1.4);
     levelSum+=level;
     // 3D column position: a grid on the floor (x = frequency, z = depth).
     float bx=(fx-0.5)*3.4;
     float bz=-1.2-3.2*age;                  // recede with age (the waterfall)
     vec3 world=vec3(bx,0.0,bz);
     vec3 s=projC(world,ro,ta,roll);
     float zden=max(s.z,0.3);
     vec2 sp=s.xy/zden;
     float colW=0.035/zden;                  // screen width of one column
     float hgt=level*1.5/zden;               // screen height
     float dx=abs(p.x-sp.x);
     float col=step(dx,colW);
     // The column body + a glowing, blooming top cap (brighter when hot).
     float inCol=step(p.y,sp.y+hgt)*step(sp.y,p.y);
     float cap=exp(-abs(p.y-(sp.y+hgt))*80.0);
     // Color: frequency -> hue (bass warm, treble cool) + intensity -> brightness.
     vec3 colr=mix(vec3(1.0,0.4,0.15),vec3(0.2,0.5,1.0),fx);   // red -> blue
     colr=mix(colr,vec3(0.2,1.0,0.8),exp(-abs(fx-0.5)*4.0)*0.4); // teal at mid
     // Age fade: the back of the waterfall is dimmer (older = faded).
     float ageFade=1.0-age*0.8;
     float hot=clamp(level,0.0,1.0);
     c+=col*inCol*colr*(0.18+0.35*hot)*ageFade;
     c+=col*cap*colr*(1.0+1.4*hot)*ageFade*(0.6+0.8*uKick);   // blooming tops
     // A faint reflected column below the floor (the "water" under the waterfall).
     float refl=step(p.y,sp.y)*exp((p.y-sp.y)*7.0);
     c+=col*refl*colr*0.18*ageFade;
    }
   }
   // A perspective floor grid + a soft horizon so the waterfall has a base.
   vec3 sunS=projC(vec3(0.0,0.5,-5.0),ro,ta,roll);
   vec2 sunP=sunS.xy/max(sunS.z,0.4);
   c+=vec3(0.2,0.35,0.7)*exp(-abs(p.y)*12.0)*(0.3+0.4*uEnergy);
    c+=pal(t*0.03+0.2)*exp(-length(p-sunP)*4.0)*(0.4+0.5*uKick);
    // The overall spectral energy (avg band level) drives a global glow.
    float e=levelSum/(float(NB)*float(ND));
    c+=vec3(1.0)*e*0.15;
    c+=debris(p,t,14,1.0)*0.4;
    return c;}
  // ---- NEBULA: a 3D FBM nebula/cloud driven by the REAL FFT ----
  // A raymarched domain-warped FBM volume that breathes with the music: the BASS
  // swells the nebula's scale (low end = body, the cloud puffs out), the TREBLE
  // sharpens its detail (high end = fine filaments), and the overall ENERGY sets
  // its brightness + the kick flares the core. The camera (now audio-choreographed)
  // flies through it, so the whole scene is music-directed from inside. This is
  // the "make awesome" hero: a true volumetric look (density marching) with the
  // real spectrum driving its structure.
  vec3 nebulaD(vec3 p,float t){
   // The real FFT -> structure params. Summarize the 64 bands once.
   float bb=0.0,tt=0.0,e=0.0;
   for(int i=0;i<64;i++){
    float v=uSpectrum[i];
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
   float detail=0.5+0.8*tt+0.3*uHigh;      // treble + high band -> filaments
   // Domain-warped 3D FBM density, in the object's own (rotated) frame.
   vec3 q=p*scale;
   q=twist3(q,normalize(vec3(sin(t*.1),.4,cos(t*.08))),t*.12);
   float n=fbm3(q*freq+t*.15);
   // A second, finer octave driven by treble for the filament detail.
   float n2=fbm3(q*freq*2.3-t*.12+5.2);
   n+=n2*detail*.6;
   // Density: high where the noise is high, shaped into wisps.
   float d=smoothstep(0.55,0.05,n);
   // Core glow at the origin (the nebula's heart), flared by the kick.
   d+=exp(-length(p)*2.2)*(0.5+0.9*uKick+0.5*bb);
   return d*amp;
  }
  vec3 nebula(vec2 p,float t){
   vec3 c=vec3(0);
   // The audio-choreographed camera (it reacts to the FFT via camPos).
   vec3 ro=camPos(t),ta=camTgt(t);
   vec3 rd=camRay(p,ro,ta,1.3);
   // A raymarch of the nebula density. The treble drives how many steps we take
   // (more detail = more steps, quality-scaled), and the energy drives the
   // brightness. We accumulate a color that shifts with depth + frequency.
    int maxSteps=int(80.*uQuality)+24;
    float d=0.02, trans=0.0;
   // The nebula's palette shifts with the music (bass warm -> treble cool) and
   // drifts over time; the kick flares it.
   float bb2=0.0,tt2=0.0,ee=0.0;
   for(int i=0;i<64;i++){float v=uSpectrum[i];ee+=v;if(i<21)bb2+=v;else if(i>=43)tt2+=v;}
   bb2/=21.0;tt2/=21.0;ee/=64.0;
   vec3 nebPal=mix(vec3(1.0,0.45,0.2),vec3(0.3,0.5,1.0),tt2);   // warm -> cool
   nebPal=mix(nebPal,vec3(0.9,0.4,0.8),bb2*.4);                  // a touch magenta on bass
   for(int i=0;i<120;i++){
    if(i>=maxSteps)break;
    vec3 pos=ro+rd*d;
    float den=nebulaD(pos,t);
    if(den>0.02){
     // Accumulate with a depth-based alpha (front-to-back compositing).
     float a=clamp(den*0.06,0.0,1.0)*(1.0-trans);
     // Color shifts with depth (deeper = cooler) + a per-position hue drift.
     vec3 col=nebPal*(0.6+0.8*ee)+vec3(0.1,0.2,0.5)*(d*.15);
     col+=pal(t*0.02+length(pos)*0.3)*0.2*ee;   // pal() is a vec3 hue palette
     c+=col*a;
     trans+=a;
     if(trans>0.98)break;   // fully opaque, stop marching
    }
    d+=0.03+0.02*tt2;        // step size (treble -> finer steps)
    if(d>7.0)break;
   }
    // The nebula's heart glows (a bright core that blooms).
    c+=nebPal*exp(-length(p)*3.0)*(0.4+0.9*uKick+0.6*bb2)*1.2;
   // Star field backdrop (the nebula floats in space).
   for(int i=0;i<2;i++){
    float fi=float(i);
    float du=step(.988,hash(floor((p+t*.03)*vec2(50.,50.))+fi*13.0));
    c+=vec3(.7,.8,1.)*du*(.2+.2*fi)*.5;
   }
   c+=debris(p,t,14,1.0)*0.4;
   return c;}
    vec3 scene(int s,vec2 p,float t){
   if(s==0)return plasma(p,t);
 if(s==1)return tunnel(p,t);
 if(s==2)return balls(p,t);
 if(s==3)return voxel(p,t);
 if(s==4)return particles(p,t);
 if(s==5)return fractal(p,t);
 if(s==6)return grid(p,t);
 if(s==7)return raymarch(p,t);
 if(s==8)return kaleido(p,t);
 if(s==9)return roto(p,t);
 if(s==10)return fire(p,t);
 if(s==11)return interference(p,t);
 if(s==12)return vectorStorm(p,t);
 if(s==13)return credits(p,t);
 if(s==14)return finale(p,t);
 if(s==15)return starfield(p,t);
 if(s==16)return fluid(p,t);
 if(s==17)return icosahedron(p,t);
 if(s==18)return warp(p,t);
 if(s==19)return prism(p,t);
  if(s==20)return lissajous(p,t);
  if(s==21)return orbits(p,t);
   if(s==22)return datastream(p,t);
   if(s==23)return quantum(p,t);
   if(s==24)return mirrorScene(p,t);
   if(s==25)return galaxy(p,t);
    if(s==26)return bloomScene(p,t);
    if(s==27)return waveform(p,t);
    if(s==28)return spectrum3d(p,t);
    if(s==29)return nebula(p,t);
    return quantum(p,t);   // fallback
   }
void main(){
 vec2 p=(gl_FragCoord.xy*2.-uResolution)/uResolution.y;
 vec3 c;
  if(uMix>=.999||uScene==uPrevScene){
   c=scene(uScene,p,uTime);
  }else{
   vec3 a=scene(uPrevScene,p,uTime),b=scene(uScene,p,uTime);
   float ang=.35*sin(float(uScene)*1.7);
   vec2 wp=rot(ang)*p;
   float wipe=clamp(uMix*1.62*uTransition-wp.x*.24-wp.y*.08,0.,1.);
   float noise=(.5-hash(floor(gl_FragCoord.xy/vec2(4.))))*.12;
   float d=smoothstep(.25,.75,wipe+noise);
   c=mix(a,b,d);
   c+=scenePal(uScene,uTime)*exp(-90.*abs(wipe-.5))*.18;
  }
    // ---- Per-scene COLOR IDENTITY (colout) ----
    // Each scene is given its own palette via scenePal() (a distinct hue per
    // scene, seeded per run). We multiply the scene's light by a gentle grade
    // toward its identity color so scenes stop all looking like the same
    // blue-purple blob - but only ~half-strength so the scene's own shading /
    // sun / wireframe detail (already HDR) is preserved, not overpainted.
    // OPT: compute the identity tint ONCE (a single cosine-pair, no normalize)
    // and apply it as a cheap per-channel multiply blend.
    {
     vec3 id=scenePal(uScene,uTime*0.7);
     vec3 tint=0.5+0.5*id;                 // 1..~1.65 per channel (boosts brights)
     float lum=max(max(c.r,c.g),c.b);
     float g=(0.35+0.12*uEnergy)*(0.4+0.6*clamp(lum*1.5,0.0,1.0)); // grade strength
     c=mix(c, c*tint, g);                  // gentle, brightness-matched grade
    }
   // ---- Global band reactivity (stronger): every band pushes the whole frame ----
   c+=vec3(1.,.72,.52)*uSnare*.09;                          // snare flash
   c+=pal(uTime*.03)*uDrop*.05;                              // section drop
   c+=vec3(.2,.5,1.)*uSection*.10*(1.-length(p));            // section edge glow
   c+=vec3(.15,.3,.9)*uBass*.10*(1.-.4*length(p));           // bass wash (bottom)
   c+=vec3(.9,.6,.2)*uKick*.06*smoothstep(.2,1.,length(p));  // kick rim
   c+=pal(uTime*.05)*uMelody*.05*(1.-length(p));             // melody shimmer
   // ---- TRON 3D HDR grid (global, brain-synced) ----
   // Now a true 3D perspective grid; it light up hard on the beat, fades in on
   // each section drop, and is strongest in the finale.
   float tronAmt=(0.14+0.14*uEnergy)*(0.5+0.7*beatPulse())
               + uSection*0.5 + (uScene==14?0.45:0.0) + uKick*.15;
   c+=tronScroller(p,uTime)*tronAmt;
    // ---- Brain-sync eyecandy: beat flash + kick bloom kick on the core ----
    c+=vec3(1.)*beatPulse()*uKick*.18;
    // ---- GLIMMER: twinkling sparkle glints on the BRIGHT areas of the frame ----
    // Driven by the frame's own brightness, so sparkles appear on lit parts
    // (cores, lines, particles) and not in the black. Stronger on energetic
    // scenes + on the beat. Seeded by uSeed so the glint pattern varies per run.
    // OPT: the common case is a dark pixel (bright < 0.25) where NO glint can
    // fire - skip the whole glimmer body early so the per-pixel cost is just a
    // max() + comparison for the majority of the frame.
    float bright=max(max(c.r,c.g),c.b);
    float glimAmt=(0.10+0.25*uEnergy+0.3*beatPulse())*uQuality;
    // Flashy scenes get a bit more sparkle; calm ones (credits/plasma) less.
    if(uScene==4||uScene==15||uScene==16||uScene==21||uScene==22)glimAmt*=1.4;
    if(uScene==13)glimAmt*=0.5;
     if(bright>0.25 && glimAmt>0.001) c+=glimmer(p,uTime,bright,glimAmt);
      // ---- SCROLLER: a fully-integrated bottom control strip ----
      //  (a) a scrolling ticker of ALL 30 chapter names, the CURRENT one
      //      highlighted (warm + underline) and edge-faded so nothing is
      //      hard-clipped;
      //  (b) a stable 7-segment readout of the current chapter index (1..30) on
      //      the left, so you can read exactly where you are at a glance;
      //  (c) a thin progress bar along the very bottom showing position through
      //      the whole show (current scene + local progress / 30).
      // All additive (glows over any scene), dim enough not to fight the show.
      // Works in --text isolation mode too (the scroller shows on its own there).
      {
       vec2 sp=p-vec2(0.0,-0.9);                // band-relative coords (baseline y=0)
       vec4 sc=sceneScrollerFull(sp,uTime);
       vec3 baseC=mix(vec3(0.55,0.75,1.0),vec3(0.9,0.5,1.0),0.3+0.2*sin(uTime*.3));
       vec3 hiC=vec3(1.0,0.9,0.4);              // warm highlight for the current chapter
       vec3 rdC=vec3(0.6,1.0,0.9);              // cyan readout digits
       c+=baseC*sc.x*0.9;                        // all names (soft, edge-faded)
       c+=hiC*sc.y*(1.6+0.8*beatPulse());        // the current chapter glows on the beat
       c+=rdC*sc.z*(1.3+0.5*beatPulse());        // the chapter-index readout
       // A thin underline beneath the current chapter.
       float ul=step(abs(p.y-(-0.9-0.52)),0.02)*sc.y;
       c+=hiC*ul*1.2;
       // The progress bar (band-relative y = -0.78 -> screen y = -0.9-0.78 = -1.68,
       // which is just below the bottom edge at 16:9; clamp into view at -1.05).
       float barYscreen=-1.02;
       float bar=step(abs(p.y-barYscreen),0.02);
       float prog=clamp((float(uScene)+clamp(uLocal,0.0,1.0))/30.0,0.0,1.0);
       float barFill=step(p.x,-1.4)*step(1.4*prog,p.x);
       c+=vec3(0.3,0.7,1.0)*bar*(0.55*barFill+0.10*(1.0-barFill));
       // A bright playhead at the progress point.
       float head=step(abs(p.x-(-1.4+2.8*prog)),0.02)*bar*(1.5+0.8*beatPulse());
       c+=hiC*head*1.4;
      }
      // Output HDR light (no clamp / no tone-map here - the post pass does ACES + bloom).
      fragColor=vec4(max(c,vec3(0)),1);
   }
