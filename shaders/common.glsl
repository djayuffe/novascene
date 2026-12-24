// Shared by every pass. The loader prepends "#version", the LOC/BIND macros and
// (OpenGL) "#define SCENE_ID n"; tools/gen_msl.sh does the same for Metal, where
// the scene id is a specialization constant.
#ifdef VULKAN
#define VERTEX_ID gl_VertexIndex
layout(constant_id=0) const int kScene=0;
#else
#define VERTEX_ID gl_VertexID
const int kScene=SCENE_ID;
#endif

// Mirrors ss::FrameBlock (src/FrameBlock.hpp). vec4 only: std140 == C layout.
BLOCK(0) uniform Frame{
  vec4 res;    // scene target w,h ; output w,h
  vec4 clock;  // seconds, beat pulse, beatPhase, seed
  vec4 hit;    // kick, snare, hat, drop
  vec4 tone;   // bass, melody, energy, pan
  vec4 band;   // low, mid, high, level
  vec4 show;   // mix, section, local, quality
  vec4 ids;    // current, previous, count, transition kind
  vec4 logo;   // cards, aspect, valid, hud
  vec4 flow;   // integrated phases: energy, bass, kick, spin
  vec4 txt;    // scroll text length, beats counted
  vec4 camP;   // position, roll
  vec4 camR;   // right, dt
  vec4 camU;   // up, wipe
  vec4 camF;   // forward, focal length
  vec4 menu;   // list open 0..1, selected line, lines, now-playing 0..1
  vec4 deck;   // bpm out, bpm in, crossfade 0..1, state
  vec4 spec[16];
  vec4 wave[32];
}F;
#define uTime F.clock.x
#define uBeat F.clock.y
#define uPhase F.clock.z
#define uCount F.txt.y
#define uSeed F.clock.w
#define uKick F.hit.x
#define uSnare F.hit.y
#define uHat F.hit.z
#define uDrop F.hit.w
#define uBass F.tone.x
#define uMelody F.tone.y
#define uEnergy F.tone.z
#define uLow F.band.x
#define uMid F.band.y
#define uHigh F.band.z
#define uLocal F.show.z
#define uQ F.show.w
#define uFlow F.flow.x
#define uBassFlow F.flow.y
#define uKickFlow F.flow.z
#define uSpin F.flow.w
#define PI 3.14159265359
#define TAU 6.28318530718

#ifndef VERTEX_STAGE
LOC(0) in vec2 uv;
LOC(0) out vec4 fragColor;
// Render targets are stored y-down on Metal, y-up on GL.
vec2 rt(vec2 q){
#ifdef VULKAN
  return vec2(q.x,1.0-q.y);
#else
  return q;
#endif
}
#endif

float spec(int i){i=clamp(i,0,63);return F.spec[i>>2][i&3];}
float specAt(float x){x=clamp(x,0.,1.)*63.;int i=int(x);return mix(spec(i),spec(i+1),fract(x));}
float waveAt(float x){x=clamp(x,0.,1.)*126.99;int i=int(x);
  return mix(F.wave[i>>2][i&3],F.wave[(i+1)>>2][(i+1)&3],fract(x));}

// ---- math ----
float sat(float x){return clamp(x,0.,1.);}
mat2 rot(float a){float c=cos(a),s=sin(a);return mat2(c,-s,s,c);}
// Sin-free hashes: identical on every GPU, no banding at large coordinates.
float h11(float p){p=fract(p*.1031);p*=p+33.33;p*=p+p;return fract(p);}
float h21(vec2 p){vec3 q=fract(vec3(p.xyx)*.1031);q+=dot(q,q.yzx+33.33);return fract((q.x+q.y)*q.z);}
vec2 h22(vec2 p){vec3 q=fract(vec3(p.xyx)*vec3(.1031,.1030,.0973));q+=dot(q,q.yzx+33.33);return fract((q.xx+q.yz)*q.zy);}
float h31(vec3 p){p=fract(p*.1031);p+=dot(p,p.zyx+31.32);return fract((p.x+p.y)*p.z);}
float noise(vec2 p){vec2 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);
  return mix(mix(h21(i),h21(i+vec2(1,0)),f.x),mix(h21(i+vec2(0,1)),h21(i+vec2(1,1)),f.x),f.y);}
float vnoise(vec3 p){vec3 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);
  return mix(mix(mix(h31(i),h31(i+vec3(1,0,0)),f.x),mix(h31(i+vec3(0,1,0)),h31(i+vec3(1,1,0)),f.x),f.y),
             mix(mix(h31(i+vec3(0,0,1)),h31(i+vec3(1,0,1)),f.x),mix(h31(i+vec3(0,1,1)),h31(i+vec3(1,1,1)),f.x),f.y),f.z);}
const mat2 M2=mat2(1.6,1.2,-1.2,1.6);
float fbm(vec2 p,int n){float v=0.,a=.5;for(int i=0;i<n;i++){v+=a*noise(p);p=M2*p+7.3;a*=.5;}return v;}
float smin(float a,float b,float k){float h=max(k-abs(a-b),0.)/k;return min(a,b)-h*h*k*.25;}
float beatPulse(){return exp(-5.*uPhase);}
float seg(vec2 p,vec2 a,vec2 b){vec2 e=b-a;return length(p-a-e*sat(dot(p-a,e)/max(dot(e,e),1e-6)));}
float glow(float d,float w){return w*w/(d*d+w*w);}

// ---- colour: eight curated three-key ramps, one per chapter ----
const vec3 LA[8]=vec3[8](vec3(.10,.02,.35),vec3(.01,.05,.22),vec3(.18,.01,.02),vec3(.02,.10,.20),vec3(.12,.02,.28),vec3(.01,.10,.12),vec3(.10,.03,.14),vec3(.03,.04,.16));
const vec3 LB[8]=vec3[8](vec3(1.,.08,.50),vec3(.04,.40,1.),vec3(1.,.14,.02),vec3(.04,.90,.52),vec3(.52,.12,1.),vec3(.45,1.,.10),vec3(1.,.28,.40),vec3(.95,.20,.80));
const vec3 LC[8]=vec3[8](vec3(1.,.60,.16),vec3(.50,.94,1.),vec3(1.,.72,.22),vec3(.42,.34,1.),vec3(1.,.70,.28),vec3(.0,.72,.88),vec3(.50,.78,1.),vec3(.15,.80,1.));
vec3 palL(int l,float t){float x=fract(t)*3.;vec3 a=LA[l],b=LB[l],c=LC[l];float f=smoothstep(0.,1.,fract(x));
  return x<1.?mix(a,b,f):x<2.?mix(b,c,f):mix(c,a,f);}
int look(int s){return (s*5+int(uSeed*8.))%8;}
vec3 pal(float t){return palL(look(kScene),t);}
vec3 hot(float t){int l=look(kScene);return mix(LB[l],LC[l],.5+.5*sin(TAU*t));}  // never dark
vec3 rainbow(float t){return .5+.5*cos(TAU*(t+vec3(0,.33,.67)));}

// ---- geometry shared by the image and the bodies drawn over it ----
void basis(vec3 ro,vec3 ta,out vec3 r,out vec3 u,out vec3 f){f=normalize(ta-ro);r=normalize(cross(f,vec3(0,1,0)));u=cross(r,f);}
vec2 proj3(vec3 x,vec3 ro,vec3 ta,float fl,float roll,out float z){vec3 r,u,f;basis(ro,ta,r,u,f);x-=ro;z=dot(x,f);return vec2(dot(x,r),dot(x,u))*(fl+.12*uKick)/max(z,.05)*rot(F.camP.w)*rot(roll);}
void galaxyCam(out vec3 ro,out vec3 ta){ro=vec3(sin(uSpin*.25)*2.7,1.75+.5*sin(uFlow*.1),cos(uSpin*.25)*2.7);ta=vec3(0);}
void shell(int b,out vec2 o,out float u,out float id,out float hue){float f=float(b),T=uFlow*.33+f/10.;id=floor(T);u=fract(T);vec2 h=h22(vec2(id,f)*3.7+1.);o=vec2((h.x-.5)*2.7,.05+h.y*.62);hue=h.x;}
// Mirror ball room: camera at z=3.2 looking down -z.
const vec3 BALL=vec3(0.,.12,0.),ROOM=vec3(3.4,2.,3.2);const float BALLR=.62;
vec2 ballProj(vec3 x){return x.xy*3.2/max(3.2-x.z,.1);}
vec3 lamp(int k){return k==0?vec3(-2.6,1.7,2.4):k==1?vec3(2.7,1.5,2.0):k==2?vec3(-2.2,-1.2,2.6):vec3(1.6,1.8,-1.4);}
vec3 lampCol(int k){return k==0?LB[0]*1.5:k==1?LC[1]*1.3:k==2?LC[0]*1.2:vec3(1.2,1.1,1.);}
float lampLevel(int k){return .45+1.3*spec(k*11+2)+.5*uKick;}
// Facet (ix,iy) of a row with n tiles: outward position "at" and its slightly misaligned mirror normal.
vec3 facet(float ix,float iy,float n,out vec3 at){float la=(iy+.5)/22.*PI,lo=(ix+.5)/n*TAU;at=vec3(cos(la)*cos(lo),sin(la),cos(la)*sin(lo));
  vec2 h=h22(vec2(ix,iy)+60.)-.5;vec3 m=normalize(at+vec3(h.x,h.y,h.x*h.y)*.10);at.xz*=rot(uSpin*1.2);at.yz*=rot(-.32);m.xz*=rot(uSpin*1.2);m.yz*=rot(-.32);return m;}

// Chapter 52: a 160 x 80 x 80 quantum box, z slices tiled in one texture. Row 800 holds the last measurement.
const ivec3 QG=ivec3(160,80,80);const float QS=.021;                                                            // world units per cell
ivec2 qat(ivec3 g){return ivec2(g.x+160*(g.z&7),g.y+80*(g.z>>3));}
float qEpoch(){return mod(floor(uCount/4.),1000.)+1.;}                                                           // a measurement every bar
bool qWell(){return mod(qEpoch(),4.)<1.5;}                                                                      // two bars of walls, two bars of wells
float qGain(float age){float t=age*5.714;return min(pow(1.+t*t,1.5),800.);}                                  // free spreading of the packet, until it fills the box
void qCam(out vec3 ro,out vec3 ta){float a=.55*sin(uSpin*.28)+.25*sin(uFlow*.07);ro=vec3(sin(a)*3.0,.75*sin(uFlow*.12)+.35,cos(a)*3.0);ta=vec3(0);}

// Wave colours by strength s and phase a: fire against ice letters, then ice against golden ones.
vec3 qCol(float s,float a){bool w=qWell();vec3 A=w?vec3(.02,.05,.75):vec3(.30,.01,.80),B=w?vec3(.0,.55,.95):vec3(1.,.03,.38),C=w?vec3(.35,1.,.62):vec3(1.,.48,.06);
  s=sat(s+.10*sin(a));vec3 c=s<.5?mix(A,B,smoothstep(0.,1.,s*2.)):mix(B,C,smoothstep(0.,1.,s*2.-1.));return c;}

// Chapter 53: ten hydrogen states (n, l, m). Each step obeys the dipole rules: l changes by one, m by at most one.
vec3 oState(int k){const vec3 S[10]=vec3[10](vec3(5,3,2),vec3(8,4,2),vec3(7,5,3),vec3(10,6,3),vec3(9,7,4),vec3(12,8,4),vec3(10,7,3),vec3(9,6,3),vec3(11,5,2),vec3(7,4,2));return S[(k+10)%10];}
float oRmax(vec3 s){return s.x*s.x*(1.+sqrt(1.-s.y*(s.y+1.)/(s.x*s.x)))*1.32+8.;}                               // a little outside the classical turning point, in Bohr radii

#ifndef VERTEX_STAGE
// ---- text: uText row 0 scroll text, 2-8 font rows, 9 = 16-char strings ----
TEX(1) uniform usampler2D uText;
int chr(int x,int y){return int(texelFetch(uText,ivec2(x,y),0).r);}
float gbit(ivec2 c,int ch){if(c.x<0||c.x>4||c.y<0||c.y>6)return 0.;return float((chr(ch,2+c.y)>>(4-c.x))&1);}
// q in glyph cells (5 wide, 7 tall, y down); w = pixel size in cells. Analytic AA.
float glyph(vec2 q,int ch,float w){
  if(ch==0||q.x<-1.||q.x>6.||q.y<-1.||q.y>8.)return 0.;
  vec2 g=q-.5;ivec2 i=ivec2(floor(g));vec2 f=smoothstep(.5-w,.5+w,fract(g));
  return mix(mix(gbit(i,ch),gbit(i+ivec2(1,0),ch),f.x),mix(gbit(i+ivec2(0,1),ch),gbit(i+ivec2(1,1),ch),f.x),f.y);}
// One line of n characters starting at texel (x0,y0); p.x=0 is its left edge, h = glyph height.
float textRow(vec2 p,int x0,int y0,int n,float h,float px){
  float s=7./h;vec2 q=vec2(p.x,-p.y)*s+vec2(0.,3.5);
  int c=int(floor(q.x/6.));if(c<0||c>=n||q.y<-1.||q.y>8.)return 0.;
  return glyph(vec2(q.x-float(c)*6.,q.y),chr(x0+c,y0),clamp(px*s,.02,.5));}
// The big scroller that chapters 37, 39 and 48 use as matter. Same place in the solver and on screen.
float scrollInk(vec2 p,float px){const float H=.86,adv=6.*H/7.;int L=int(F.txt.x);return textRow(vec2(mod(p.x+1.4+uTime*.24,float(L)*adv),p.y-.02),0,0,L,H,px);}
// The scroll text standing still and centred, as large as fits: seeds for chapters 46 and 50.
float staticInk(vec2 p,float px){int n=int(F.txt.x)-3;float h=min(.62,3.0*7./(6.*float(n)));return textRow(p+vec2(float(n)*3.*h/7.-.5*h/7.,0.),0,0,n,h,px);}
// The scroll text as solid letters in the quantum box: font pixels are whole cells, so solver and picture agree exactly.
int qLen(){return max(int(F.txt.x)-3,1);}
float qPix(){return max(floor(min(5.,150./(6.*float(qLen())-1.))),1.);}
vec3 qFont(vec3 g){float s=qPix();return vec3((g.x-80.)/s+.5*(6.*float(qLen())-1.),(floor(40.+3.5*s)-g.y)/s,(g.z-40.)/s);}
float qBit(ivec2 c){int n=qLen();if(c.x<0||c.y<0||c.y>6||c.x>=6*n)return 0.;return gbit(ivec2(c.x%6,c.y),chr(c.x/6,0));}
float qInk(vec3 g){vec3 f=qFont(g);return abs(f.z)<1.2?qBit(ivec2(floor(f.xy))):0.;}
int slen(int s){return chr(s*16+15,9);}
float label(vec2 p,int s,float h,float px){int n=slen(s);
  return textRow(p+vec2(float(n)*3.*h/7.-.5*h/7.,0.),s*16,9,n,h,px);}
#endif
