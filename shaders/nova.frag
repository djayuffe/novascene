#version 150
out vec4 fragColor; in vec2 uv;
uniform vec2 uResolution;
uniform float uTime,uBeat,uBeatPhase,uKick,uSnare,uHat,uBass,uMelody,uEnergy,uDrop,uMix,uSection,uLocal,uQuality,uTransition,uStereo,uLow,uMid,uHigh;
uniform int uScene,uPrevScene;
#define PI 3.14159265359

float hash(vec2 p){return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453123);}
float hash1(float p){return fract(sin(p*127.1)*43758.5453123);}
float noise(vec2 p){vec2 i=floor(p),f=fract(p);f=f*f*(3.0-2.0*f);
 return mix(mix(hash(i),hash(i+vec2(1.,0.)),f.x),mix(hash(i+vec2(0.,1.)),hash(i+vec2(1.,1.)),f.x),f.y);}
mat2 rot(float a){float c=cos(a),s=sin(a);return mat2(c,-s,s,c);}
vec3 pal(float t){return .48+.52*cos(6.28318*(vec3(.02,.30,.58)+t));}
vec3 pal2(float t){return .5+.5*cos(6.28318*(vec3(.33,.50,.10)+t*vec3(1.,.9,.7)));}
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
 vec3 z=p;float dr=1.0;float r=0.0;
 for(int i=0;i<12;i++){
  r=length(z);
  if(r>2.0)break;
  float th=acos(z.z/r)+8.0*acos(z.x/r);
  float ph=atan(z.y,z.x)+8.0*th;
  float zr=pow(r,8.0);
  dr=pow(r,7.0)*8.0*dr+1.0;
  z=zr*vec3(cos(th),sin(ph)*sin(th),cos(ph)*sin(th))+p;
 }
 return vec2(0.5*log(r)*r/dr,r);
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
 vec3 rt=normalize(cross(fw,vec3(0,1,0)));
 vec3 up=cross(rt,fw);
 return normalize(rt*p.x+up*p.y+fw*fl);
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

// 5x7 bitmap font: A-Z space . / - ( ) !
int msg(int i){i=i%74;if(i<0)i+=74;
 if(i==0||i==11||i==18||i==25||i==33||i==46||i==61)return 0;
 if(i==1)return 19;if(i==2)return 8;if(i==3)return 15;if(i==4)return 3;if(i==5)return 11;if(i==6)return 19;if(i==7)return 3;if(i==8)return 5;if(i==9)return 14;if(i==10)return 5;
 if(i==12)return 15;if(i==13)return 16;if(i==14)return 5;if(i==15)return 14;if(i==16)return 7;if(i==17)return 12;if(i==19)return 20;if(i==20)return 18;if(i==21)return 1;if(i==22)return 3;if(i==23)return 11;if(i==24)return 5;if(i==26)return 19;if(i==27)return 25;if(i==28)return 14;if(i==29)return 3;if(i==30)return 8;if(i==31)return 5;if(i==32)return 4;
 if(i==34)return 5;if(i==35)return 6;if(i==36)return 6;if(i==37)return 5;if(i==38)return 3;if(i==39)return 20;if(i==40)return 19;if(i==41)return 0;if(i==42)return 2;if(i==43)return 25;if(i==44)return 0;if(i==45)return 21;if(i==47)return 12;if(i==48)return 6;if(i==49)return 0;if(i==50)return 2;if(i==51)return 5;if(i==52)return 18;if(i==53)return 20;if(i==54)return 9;if(i==55)return 12;if(i==56)return 19;if(i==57)return 19;if(i==58)return 15;if(i==59)return 14;if(i==60)return 0;
 if(i==62)return 18;if(i==63)return 5;if(i==64)return 1;if(i==65)return 12;if(i==66)return 20;if(i==67)return 9;if(i==68)return 13;if(i==69)return 5;if(i==70)return 0;if(i==71)return 7;if(i==72)return 12;
 return 0;}
int rowBits(int ch,int y){if(ch==0)return 0;
 if(ch==1){int r[7]=int[7](14,17,17,31,17,17,17);return r[y];}
 if(ch==2){int r[7]=int[7](30,17,17,30,17,17,30);return r[y];}
 if(ch==3){int r[7]=int[7](14,17,16,16,16,17,14);return r[y];}
 if(ch==4){int r[7]=int[7](30,17,17,17,17,17,30);return r[y];}
 if(ch==5){int r[7]=int[7](31,16,16,30,16,16,31);return r[y];}
 if(ch==6){int r[7]=int[7](31,16,16,30,16,16,16);return r[y];}
 if(ch==7){int r[7]=int[7](14,17,16,23,17,17,15);return r[y];}
 if(ch==8){int r[7]=int[7](17,17,17,31,17,17,17);return r[y];}
 if(ch==9){int r[7]=int[7](14,4,4,4,4,4,14);return r[y];}
 if(ch==10){int r[7]=int[7](7,2,2,2,18,18,12);return r[y];}
 if(ch==11){int r[7]=int[7](17,18,20,24,20,18,17);return r[y];}
 if(ch==12){int r[7]=int[7](16,16,16,16,16,16,31);return r[y];}
 if(ch==13){int r[7]=int[7](17,27,21,21,17,17,17);return r[y];}
 if(ch==14){int r[7]=int[7](17,25,21,19,17,17,17);return r[y];}
 if(ch==15){int r[7]=int[7](14,17,17,17,17,17,14);return r[y];}
 if(ch==16){int r[7]=int[7](30,17,17,30,16,16,16);return r[y];}
 if(ch==17){int r[7]=int[7](14,17,17,17,21,18,13);return r[y];}
 if(ch==18){int r[7]=int[7](30,17,17,30,20,18,17);return r[y];}
 if(ch==19){int r[7]=int[7](15,16,16,14,1,1,30);return r[y];}
 if(ch==20){int r[7]=int[7](31,4,4,4,4,4,4);return r[y];}
 if(ch==21){int r[7]=int[7](17,17,17,17,17,17,14);return r[y];}
 if(ch==22){int r[7]=int[7](17,17,17,17,17,10,4);return r[y];}
 if(ch==23){int r[7]=int[7](17,17,17,21,21,21,10);return r[y];}
 if(ch==24){int r[7]=int[7](17,17,10,4,10,17,17);return r[y];}
 if(ch==25){int r[7]=int[7](17,17,10,4,4,4,4);return r[y];}
 if(ch==26){int r[7]=int[7](0,0,16,8,4,2,1);return r[y];}
 if(ch==27){int r[7]=int[7](1,2,4,8,16,0,0);return r[y];}
 if(ch==28){int r[7]=int[7](16,16,16,16,16,16,16);return r[y];}
 if(ch==29){int r[7]=int[7](0,0,0,16,0,0,0);return r[y];}
 if(ch==30){int r[7]=int[7](14,11,11,11,11,11,14);return r[y];}
 if(ch==31){int r[7]=int[7](1,1,1,1,1,1,1);return r[y];}
 int r[7]=int[7](31,1,2,4,8,16,31);return r[y];}
float glyph(vec2 p,int ch){ivec2 g=ivec2(floor(p*vec2(5.,7.)));if(g.x<0||g.x>4||g.y<0||g.y>6)return 0.;int bits=rowBits(ch,6-g.y);return float((bits&(1<<(4-g.x)))!=0);}
// Clean readable font char: maps a 5x7 glyph into a 1x1.4 cell (glyph width 5
// -> cell width 1.4, so 1:1.4 advance), supersampled AA so glyphs are crisp at
// any scale (fixes the smeared/scrolled look of the raw glyph()).
float fontChar(vec2 p,int ch){
 vec2 g=p*vec2(5.0/1.4,7.0);
 float acc=0.;
 for(int y=0;y<3;y++){for(int x=0;x<3;x++){
  vec2 s=vec2(x,y)/3.0+vec2(.5)/3.0;
  acc+=glyph(g+s,ch);
 }}
 return clamp(acc/9.0,0.0,1.0);
}
// Horizontal scroller: msg() chars at a fixed 1.4-unit advance, scrolling at a
// music-driven speed; anti-aliased + glow. The current cell draws its own char
// in [0,1.4) and the next cell's char in [1.4,2.8) so the tiling is seamless.
float textBand(vec2 p,float t){
 float adv=1.4;
 float x=(p.x*adv)+t*(.55+.25*uEnergy);
 int cell=int(floor(x/adv));
 vec2 g=vec2(p.x*adv-float(cell)*adv,p.y);
 int chA=msg(cell%74);            // int (GLSL 4.10: no implicit float->int for calls)
 int chB=msg((cell+1)%74);
 float a=fontChar(g,chA);         // covers g.x in [0,1.4)
 float b=fontChar(g-adv,chB);     // covers g.x in [1.4,2.8)
 float m=max(a,b);
 float mask=step(abs(p.y),.5);    // glyph is 7 units tall -> +/-0.5
 return m*mask+(a+b)*.15;         // + soft glow
}
// Vertical credits block: two scrolling columns with real names.
// Demoscene title card: a centered "title" line + subtitle, each char placed
// at its correct advance (an object, not a smear), anti-aliased + glow, with a
// music-driven glow pulse.
vec3 titleCard(vec2 p,float t,float yTitle,float ySub){
 float adv=1.6, sc=1.05;
 vec3 col=vec3(0);
 // Title: N O V A S C E N E  -> msg codes for N,O,V,A,S,C,E,N,E
 {
  int N=15;
  int title[9]=int[9](15,2,3,1,19,4,6,15,6);   // N O V A S C E N E
  float x0=-4.2;
  for(int i=0;i<9;i++){
   vec2 g=(p-vec2(x0+float(i)*adv,yTitle))*sc;
   col+=pal(t*.05+float(i)*.03)*fontChar(g,title[i]);
  }
 }
 // Subtitle: "G L O R I O U S" smaller, dimmer, below.
 {
  int sub[8]=int[8](14,15,16,15,12,19,18,5);   // G L O R I O U S
  float x1=-3.4;
  for(int i=0;i<8;i++){
   vec2 g=(p-vec2(x1+float(i)*adv*.72,ySub))*sc*.62;
   col+=vec3(.6,.8,1.0)*fontChar(g,sub[i])*.55;
  }
 }
 // Glow pulse behind the title.
 col+=pal(t*.04)*exp(-7.0*length(p-vec2(0.0,yTitle)))*(.15+.25*beatPulse());
 return col;
}
// UBER logo (demoscene intro object): big "UBER" letters that scale/slide in
// with the intro progress (uLocal), chromatic-split glow, a beat pulse, and a
// subtitle. Returns an HDR vec3 (unbounded light, tone-mapped by the post pass).
vec3 uberLogo(vec2 p,float t,float prog){
 // U B E R -> rowBits glyph codes (the font is a scrambled cipher): U=25 B=18 E=6 R=14
 int L[4]=int[4](25,18,6,14);
 vec3 col=vec3(0);
 // Intro animation: scale up + slide, driven by prog (0->1 over the opener).
 float sc=mix(2.4,1.25,prog);
 float xOff=mix(0.6,0.0,prog);
 float y=mix(0.25,0.12,prog);
 float adv=1.5*sc;
 float x0=-1.5*adv;
 for(int i=0;i<4;i++){
  vec2 g=(p-vec2(x0+float(i)*adv+xOff,y))*vec2(1.0/sc,1.0/sc);
  // Chromatic split: three offset samples for a neon 3D glow.
  float rC=fontChar(g+vec2(.02,0.0),L[i]);
  float gC=fontChar(g,L[i]);
  float bC=fontChar(g-vec2(.02,0.0),L[i]);
  vec3 rgb=vec3(rC,gC,bC);
  col+=(rgb+vec3(gC)*0.6)*vec3(1.0,0.85,0.35);   // warm gold
 }
 // Beat pulse + a glow halo behind the wordmark.
 float halo=exp(-6.0*length(p-vec2(xOff,y)));
 col+=vec3(1.0,0.8,0.4)*halo*(0.25+0.6*beatPulse()+0.3*uKick);
 // Subtitle "PRESENTS" smaller + dimmer below (P=13 R=14 E=6 S=19 E=6 N=15 T=22 S=19).
 int S[8]=int[8](13,14,6,19,6,15,22,19);
 float sAdv=0.9, sY=y-0.42, sX0=-3.5*sAdv;
 for(int i=0;i<8;i++){
  vec2 g=(p-vec2(sX0+float(i)*sAdv,sY));
  col+=vec3(0.7,0.9,1.0)*fontChar(g,S[i])*0.5;
 }
 // Fade the whole logo in with the intro progress.
 return col*smoothstep(0.0,0.15,prog);
}
float creditsBlock(vec2 p,float t){
 float c=0.;
 float y=fract((p.y+t*.06)*2.2);
 float col=step(abs(p.x+.32),.16);
 c+=col*glyph(vec2((p.x+.32)*8.0,(y)*7.0),19);
 c+=col*glyph(vec2((p.x+.32)*8.0,(y+.02)*7.0),11);
 c+=col*glyph(vec2((p.x+.32)*8.0,(y+.04)*7.0),20);
 c+=col*glyph(vec2((p.x+.32)*8.0,(y+.06)*7.0),1);
 c+=col*glyph(vec2((p.x+.32)*8.0,(y+.08)*7.0),15);
 c+=col*glyph(vec2((p.x+.32)*8.0,(y+.10)*7.0),19);
 c+=col*glyph(vec2((p.x+.32)*8.0,(y+.12)*7.0),5);
 c+=col*glyph(vec2((p.x+.32)*8.0,(y+.14)*7.0),11);
 c+=col*glyph(vec2((p.x+.32)*8.0,(y+.16)*7.0),19);
 c+=col*glyph(vec2((p.x+.32)*8.0,(y+.18)*7.0),3);
 float y2=fract((p.y+t*.06)*2.2+.5);
 float col2=step(abs(p.x-.32),.16);
 c+=col2*glyph(vec2((p.x-.32)*8.0,(y2)*7.0),19);
 c+=col2*glyph(vec2((p.x-.32)*8.0,(y2+.02)*7.0),3);
 c+=col2*glyph(vec2((p.x-.32)*8.0,(y2+.04)*7.0),15);
 c+=col2*glyph(vec2((p.x-.32)*8.0,(y2+.06)*7.0),11);
 c+=col2*glyph(vec2((p.x-.32)*8.0,(y2+.08)*7.0),20);
 c+=col2*glyph(vec2((p.x-.32)*8.0,(y2+.10)*7.0),5);
 c+=col2*glyph(vec2((p.x-.32)*8.0,(y2+.12)*7.0),19);
 c+=col2*glyph(vec2((p.x-.32)*8.0,(y2+.14)*7.0),1);
  c+=col2*glyph(vec2((p.x-.32)*8.0,(y2+.16)*7.0),3);
  c+=col2*glyph(vec2((p.x-.32)*8.0,(y2+.18)*7.0),23);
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
  float hash3(vec3 p){return fract(sin(dot(p,vec3(127.1,311.7,74.7)))*43758.5453);}
  float noise3(vec3 p){vec3 i=floor(p),f=fract(p);f=f*f*(3.0-2.0*f);
   return mix(mix(mix(hash3(i),hash3(i+vec3(1,0,0)),f.x),
                  mix(hash3(i+vec3(0,1,0)),hash3(i+vec3(1,1,0)),f.x),f.y),
              mix(mix(hash3(i+vec3(0,0,1)),hash3(i+vec3(1,0,1)),f.x),
                  mix(hash3(i+vec3(0,1,1)),hash3(i+vec3(1,1,1)),f.x),f.y),f.z);}
  float fbm3(vec3 p){float v=0.,a=.5;for(int i=0;i<4;i++){v+=a*noise3(p);p*=2.02;a*=.5;}return v;}
  // 3D domain warp: displaces a world point by a music-driven FBM field.
  vec3 warp3(vec3 p,float amp,float t){
   vec3 q=vec3(noise3(p*1.3+vec3(0.,0.,t*.2)),
              noise3(p*1.3+vec3(5.2,1.3,t*.17)),
              noise3(p*1.3+vec3(1.7,9.2,t*.23)));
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
  vec3 camPos(float t){
   float ang=t*(.12+.14*uEnergy)+.18*sin(t*.07);   // orbit speed by energy
   float R=3.0+.3*sin(t*.11);
   vec3 ro=vec3(sin(ang)*R,
               1.0+.5*sin(t*.09)+.25*uBass*sin(t*2.2)   // bass bob
                    -.18*uKick*beatPulse(),              // kick dip
               cos(ang)*R);
   // Surf: ride the scene's wave field at the camera position.
   vec3 w=waveField(ro*.4,t);
   ro+=w*.12*(.4+.6*uEnergy);
   // Organic FBM sway so the camera never feels mechanical.
   ro+=vec3(noise3(vec3(t*.2,0.,0.)),noise3(vec3(0.,t*.19,1.)),noise3(vec3(2.,0.,t*.21)))*.18;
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
  vec3 camDir(vec2 p,float fl){
   vec3 ro=camPos(uTime),ta=camTgt(uTime);
   vec3 rd=camRay(p,ro,ta,fl);
   rd.xy*=rot(camRoll(uTime));      // camera banking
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
   vec3 rt=normalize(cross(fw,vec3(0,1,0)));
   vec3 up=cross(rt,fw);
   vec3 rel=world-ro;
   float roll=camRoll(uTime);
   float cr=cos(roll),sr=sin(roll);
   vec3 relr=vec3(rel.x*cr-rel.y*sr, rel.x*sr+rel.y*cr, rel.z);
   float z=dot(rel,fw);                 // depth along the view axis
   return vec3(dot(relr,rt),dot(relr,up),z);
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
  float r=length(p),a=atan(p.y,p.x);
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
   vec3 col=vec3(0);
   for(int e=0;e<24;e+=2){
    vec3 A=proj(cubeCorner(E[e],scl,axis,ang,c,t));
    vec3 B=proj(cubeCorner(E[e+1],scl,axis,ang,c,t));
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
   vec3 col=vec3(0);
   for(int e=0;e<24;e+=2){
    vec3 A=proj(octaVertex(E[e],scl,axis,ang,c,t));
    vec3 B=proj(octaVertex(E[e+1],scl,axis,ang,c,t));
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

// Auto-generated ASCII banner bitmap: 137 rows x 84 cols, brightness bucket 0..7.
// bannerBitmap(cx, cy) -> the brightness bucket of that cell (0 = blank).
// Encoded as 7 "bucket>=k" bit-planes (32-bit words); bucket = #planes set.
float bannerBitmap(float cx,float cy){
 int col=int(cx), row=int(cy);
 if(row<0||row>=137)return 0.;
 if(col<0||col>=84)return 0.;
 int bit=col%32, word=col/32;
 int P[7][411]=int[7][411](
  7 0 0 511 0 0 383 0 0 255 0 0 7 0,
  0 7 0 0 7 0 0 12295 0 0 131067 0 0 120827,
  0 0 131071 0 0 3 0 0 3 0 0 127 0 0,
  2043 0 0 2043 0 0 2047 0 0 1023 0 0 416 0,
  0 131087 0 0 4177855 0 0 4030461 0 0 2097141 0 0 4194295,
  0 0 66137344 0 0 1023 0 0 1023 0 0 255 0 0,
  255 0 0 24583 0 0 262143 0 0 262143 0 0 131055 0,
  0 -1191182355 2095168951 59 -1109395217 4128737 0 -33555201 8388577 0 -769 8355811 0 -770,
  8388579 0 -1196805 8388515 0 -2491137 8388579 0 -1530267425 4158372 0 -1078347553 117144807 801998,
  -1545 8388547 0 -1073743361 8388579 0 -34305 5767011 0 -541066757 8384483 0 -2131457 6223843,
  0 -1073743361 7340007 0 -4212225 8384495 0 -36365 3932135 0 363 0 0 735,
  0 0 759 0 0 951 0 0 951 0 0 1015 0 0,
  1023 0 0 1015 0 0 895 0 0 297 0 0 297 0,
  0 3207 0 0 16383 0 0 16383 0 0 16383 0 0 16383,
  0 0 254 0 0 254 0 0 254 0 0 511 0 0,
  511 0 0 7 0 0 951 0 0 2047 0 0 1023 0,
  0 1023 0 0 31 0 0 511 0 0 511 0 0 511,
  0 0 511 0 0 31 0 0 4095 0 0 4095 0 0,
  4095 0 0 4095 0 0 15 0 0 15358 0 0 16382 0,
  0 16382 0 0 16383 0 0 911 0 0 131070 0 0 131070,
  0 0 262142 0 0 131070 0 0 524287 0 0 1048575 0 0,
  1048575 0 0 1048543 0 0 26252 0 0 886 0 0 1023 0,
  0 2047 0 0 1515 0 0 2047 0 0 1612 0 0 15,
  0 0 4095 0 0 8121 0 0 8189 0 0 4095 0 0,
  652 0 0 127 0 0 1791 0 0 2047 0 0 3577 0,
  0 4095 0 0 1292 0 0 6151 0 0 8187 0 0 8187,
  0 0 8171 0 0 8191 0 0 6276 0 0 31 0 0,
  57085 0 0 65021 0 0 65517 0 0 65535 0 0 46112 0,
  0 7711 0 0 2096893 0 0 4194301 0 0 4060141 0 0 4194303,
  0 0 874912 0 0 7 0 0 511 0 0 383 0 0,
  255 0 0 7 0 0 7 0 0 7 0 0 12295 0,
  0 131067 0 0 120827 0 0 131071 0 0 3 0 0 3,
  0 0 127 0 0 2043 0 0 2043 0 0 2047 0 0,
  1023 0 0 416 0 0 131087 0 0 4177855 0 0 4030461 0,
  0 2097141 0 0 4194295 0 0 66137344 0 0 1023 0 0 1023,
  0 0 255 0 0 255 0 0 24583 0 0 262143 0 0,
  262143 0 0 131055 0 0 -1191182355 2095168951 59 -1109395217 4128737 0 -33555201 8388577,
  0 -769 8355811 0 -770 8388579 0 -1196805 8388515 0 -2491137 8388579 0 -1530267425,
  4158372 0 -1078347553 117144807 801998 -1545 8388547 0 -1073743361 8388579 0 -34305 5767011 0,
  -541066757 8384483 0 -2131457 6223843 0 -1073743361 7340007 0 -4212225 8384495 0 -36365 3932135,
  0 363 0 0 735 0 0 759 0 0 951 0 0 951,
  0 0 1015 0 0 1023 0 0 1015 0 0 895 0 0,
  297 0 0 297 0 0 3207 0 0 16383 0 0 16383 0,
  0 16383 0 0 16383 0 0 254 0 0 254 0 0 254,
  0 0 511 0 0 511 0 0 7 0 0 951 0 0,
  2047 0 0 1023 0 0 1023 0 0 31 0 0 511 0,
  0 511 0 0 511 0 0 511 0 0 31 0 0 4095,
  0 0 4095 0 0 4095 0 0 4095 0 0 15 0 0,
  15358 0 0 16382 0 0 16382 0 0 16383 0 0 911 0,
  0 131070 0 0 131070 0 0 262142 0 0 131070 0 0 524287,
  0 0 1048575 0 0 1048575 0 0 1048543 0 0 26252 0 0,
  886 0 0 1023 0 0 2047 0 0 1515 0 0 2047 0,
  0 1612 0 0 15 0 0 4095 0 0 8121 0 0 8189,
  0 0 4095 0 0 652 0 0 127 0 0 1791 0 0,
  2047 0 0 3577 0 0 4095 0 0 1292 0 0 6151 0,
  0 8187 0 0 8187 0 0 8171 0 0 8191 0 0 6276,
  0 0 31 0 0 57085 0 0 65021 0 0 65517 0 0,
  65535 0 0 46112 0 0 7711 0 0 2096893 0 0 4194301 0,
  0 4060141 0 0 4194303 0 0 874912 0 0 7 0 0 511,
  0 0 383 0 0 255 0 0 7 0 0 7 0 0,
  7 0 0 12295 0 0 131067 0 0 120827 0 0 131071 0,
  0 3 0 0 3 0 0 127 0 0 2043 0 0 2043,
  0 0 2047 0 0 1023 0 0 416 0 0 131087 0 0,
  4177855 0 0 4030461 0 0 2097141 0 0 4194295 0 0 66137344 0,
  0 1023 0 0 1023 0 0 255 0 0 255 0 0 24583,
  0 0 262143 0 0 262143 0 0 131055 0 0 -1191182355 2095168951 59,
  -1109395217 4128737 0 -33555201 8388577 0 -769 8355811 0 -770 8388579 0 -1196805 8388515,
  0 -2491137 8388579 0 -1530267425 4158372 0 -1078347553 117144807 801998 -1545 8388547 0 -1073743361,
  8388579 0 -34305 5767011 0 -541066757 8384483 0 -2131457 6223843 0 -1073743361 7340007 0,
  -4212225 8384495 0 -36365 3932135 0 363 0 0 735 0 0 759 0,
  0 951 0 0 951 0 0 1015 0 0 1023 0 0 1015,
  0 0 895 0 0 297 0 0 297 0 0 3207 0 0,
  16383 0 0 16383 0 0 16383 0 0 16383 0 0 254 0,
  0 254 0 0 254 0 0 511 0 0 511 0 0 7,
  0 0 951 0 0 2047 0 0 1023 0 0 1023 0 0,
  31 0 0 511 0 0 511 0 0 511 0 0 511 0,
  0 31 0 0 4095 0 0 4095 0 0 4095 0 0 4095,
  0 0 15 0 0 15358 0 0 16382 0 0 16382 0 0,
  16383 0 0 911 0 0 131070 0 0 131070 0 0 262142 0,
  0 131070 0 0 524287 0 0 1048575 0 0 1048575 0 0 1048543,
  0 0 26252 0 0 886 0 0 1023 0 0 2047 0 0,
  1515 0 0 2047 0 0 1612 0 0 15 0 0 4095 0,
  0 8121 0 0 8189 0 0 4095 0 0 652 0 0 127,
  0 0 1791 0 0 2047 0 0 3577 0 0 4095 0 0,
  1292 0 0 6151 0 0 8187 0 0 8187 0 0 8171 0,
  0 8191 0 0 6276 0 0 31 0 0 57085 0 0 65021,
  0 0 65517 0 0 65535 0 0 46112 0 0 7711 0 0,
  2096893 0 0 4194301 0 0 4060141 0 0 4194303 0 0 874912 0,
  0 7 0 0 498 0 0 361 0 0 249 0 0 3,
  0 0 7 0 0 7 0 0 12295 0 0 122874 0 0,
  116723 0 0 131055 0 0 1 0 0 3 0 0 127 0,
  0 2040 0 0 2040 0 0 1524 0 0 1015 0 0 416,
  0 0 131087 0 0 4177855 0 0 4030460 0 0 1654752 0 0,
  4194259 0 0 66137344 0 0 1023 0 0 1023 0 0 255 0,
  0 255 0 0 24583 0 0 262143 0 0 262143 0 0 131055,
  0 0 -1191182355 2095168951 59 -1117784017 3989441 0 -33588161 8249249 0 -17305 6246371 0,
  -201361290 3988963 0 -1262477 8322979 0 -539460490 8183747 0 608827407 3937156 0 -1078347553 117144807,
  801998 -1545 8388547 0 -1073743361 8257507 0 -2135945 1570627 0 -608175877 8384451 0 -2131713,
  2029251 0 -1074530049 7208903 0 -4474689 8384463 0 -36365 3932135 0 363 0 0,
  735 0 0 208 0 0 132 0 0 134 0 0 128 0,
  0 1019 0 0 128 0 0 891 0 0 297 0 0 297,
  0 0 7 0 0 15356 0 0 15356 0 0 14306 0 0,
  16383 0 0 254 0 0 246 0 0 214 0 0 511 0,
  0 511 0 0 6 0 0 950 0 0 742 0 0 142,
  0 0 479 0 0 31 0 0 510 0 0 495 0 0,
  47 0 0 511 0 0 24 0 0 2042 0 0 3834 0,
  0 1256 0 0 3583 0 0 7 0 0 15344 0 0 16376,
  0 0 14432 0 0 16383 0 0 903 0 0 130928 0 0,
  131064 0 0 202688 0 0 131066 0 0 524287 0 0 1048575 0,
  0 948207 0 0 1048543 0 0 26252 0 0 886 0 0 1023,
  0 0 2047 0 0 1257 0 0 2047 0 0 1612 0 0,
  15 0 0 4095 0 0 8104 0 0 7080 0 0 2047 0,
  0 652 0 0 127 0 0 1775 0 0 2047 0 0 2505,
  0 0 3071 0 0 1292 0 0 6151 0 0 8185 0 0,
  4091 0 0 3819 0 0 3583 0 0 6276 0 0 31 0,
  0 57069 0 0 64992 0 0 65504 0 0 64470 0 0 46112,
  0 0 7711 0 0 2096877 0 0 4194272 0 0 3797984 0 0,
  3932118 0 0 874912 0 0 0 0 0 2 0 0 0 0,
  0 0 0 0 3 0 0 1 0 0 4 0 0 0,
  0 0 0 0 0 2 0 0 0 0 0 1 0 0,
  3 0 0 2 0 0 8 0 0 1384 0 0 1396 0,
  0 356 0 0 416 0 0 0 0 0 131081 0 0 2980680,
  0 0 1649504 0 0 2448192 0 0 1125632 0 0 22 0 0,
  614 0 0 255 0 0 247 0 0 0 0 0 16388 0,
  0 157286 0 0 114668 0 0 134840173 671094832 9 -1387272159 3462528 0 -34640833,
  5627777 0 -536888220 6246371 0 -1010995104 3722435 0 1582087281 8316706 0 -1780974474 8182721 0,
  608827407 3937028 0 674310367 2847904 263170 -472631178 2044992 0 -1374946833 6087395 0 -1677721529 98818,
  0 1119772747 3911168 0 -527667189 1613954 0 -1102915369 7148416 0 -608462785 5238413 0 -2113650624,
  2130436 0 362 0 0 735 0 0 208 0 0 128 0 0,
  128 0 0 128 0 0 640 0 0 128 0 0 512 0,
  0 297 0 0 297 0 0 1 0 0 0 0 0 12792,
  0 0 13728 0 0 15569 0 0 206 0 0 198 0 0,
  198 0 0 297 0 0 495 0 0 4 0 0 4 0,
  0 612 0 0 134 0 0 204 0 0 25 0 0 2,
  0 0 421 0 0 36 0 0 108 0 0 24 0 0,
  0 0 0 1656 0 0 1256 0 0 3320 0 0 0 0,
  0 0 0 0 5368 0 0 14432 0 0 11360 0 0 128,
  0 0 256 0 0 130808 0 0 136768 0 0 36384 0 0,
  33801 0 0 710123 0 0 939439 0 0 677193 0 0 26252 0,
  0 0 0 0 717 0 0 1951 0 0 1257 0 0 1225,
  0 0 1612 0 0 0 0 0 9 0 0 4776 0 0,
  7080 0 0 1192 0 0 652 0 0 0 0 0 9 0,
  0 1897 0 0 2377 0 0 2377 0 0 1292 0 0 0,
  0 0 4105 0 0 1209 0 0 3819 0 0 1337 0 0,
  6276 0 0 0 0 0 9 0 0 46560 0 0 45024 0,
  0 43328 0 0 46112 0 0 0 0 0 4617 0 0 3101536,
  0 0 2716512 0 0 2708288 0 0 874912 0 0 0 0 0,
  2 0 0 0 0 0 0 0 0 2 0 0 0 0,
  0 0 0 0 0 0 0 0 0 0 2 0 0 0,
  0 0 0 0 0 0 0 0 0 0 0 0 0 0,
  0 0 0 0 0 0 0 0 0 0 0 0 0 0,
  0 0 0 0 0 0 0 0 0 0 0 0 0 0,
  0 0 0 0 0 0 0 0 0 0 0 0 0 0,
  0 0 0 0 0 0 0 0 0 0 0 0 0 0,
  0 0 0 0 134348800 0 0 1048576 1024 0 0 0 0 32,
  16384 0 0 0 0 2 0 0 0 0 0 0 0 0,
  0 0 0 0 0 0 0 0 0 0 0 0 0 0,
  0 0 0 0 0 0 0 0 0 0 0 0 0 0,
  0 0 0 0 0 0 0 0 0 0 0 0 0 0,
  0 0 0 0 0 0 0 0 0 0 0 0 0 0,
  0 0 0 0 0 0 0 0 0 0 0 0 0 0,
  0 0 0 0 0 0 0 0 0 0 0 0 0 0,
  0 0 0 0 0 0 0 0 0 0 0 0 0 0,
  0 0 0 0 0 0 0 0 0 0 0 0 0 0,
  0 0 0 0 0 0 0 0 0 0 0 32 0 0,
  0 0 0 0 0 0 0 0 0 0 0 0 0 0,
  0 0 0 0 0 0 0 0 0 0 0 0 0 0,
  0 0 0 0 0 0 0 0 0 0 0 0 0 0,
  0 0 0 0 0 0 0 0 0 0 0 0 0 0,
  0 0 0 0 0 0 0 0 0 0 0 0 0 0,
  0 0 0 0 0 0 0 0 0 0 0 0 0 0,
  0 0 0 0 0 0 0 0 0 0 0 0 0 0,
  0 0 0 0 0 0 0 0 0 0 0 0 0 2,
  0 0 0 0 0 0 0 0 0 0 0 0 0 0,
  0 0 0 1568 0 0 0 0 0 0 0 0 0 0,
  0 0 0 0 0 0 0 32 0 0 0 0 0 0,
  0 0 0 0 0 0 0 0 0 0 0 0 0 0,
  0 0 0 0 0 0 0 0 0 0 0 0 0 0,
  0 0 0 0 0 0 0 0 0 0 0 0 0 0,
  0 0 0 0 0 0 0 0 0 0 0 0 0 0,
  0 0 0 0 0 0 0 0 0 0 0 0 0 0,
  0 0 0 0 0 0 0 0 0 0 0 0 0 0,
  0 0 0 0 0 0 0 0 0 0 0 0 0 0,
  0 0 0 0 0 0 0 0 0 0 0 0 0 0,
  0 0 0 0 0 0 0 0 0 0 0 0 0 0,
  0 0 0 0 0 0 0 0 0 0 0 0 0 0,
  0 0 0 0 0 0 0 0 0 0 0 0 0 0,
  0 0 0 0 0 0 0 0 0 0 0 0 0 0,
  0 0 0 0 0 0 0 0 0 0 0 0 0 0,
  0 0 0 0 0 0 0 0 0 0 0 0 0 0,
  0 0 0 0 0 0 0 0 0 0 0 0 0 0,
  0 0 0 0 0 0 0 0 0 0 0 0 0 0,
  0 0 0 0 0 0 0 0 0 0 0 0 0 0,
  0 0 0 0 0 0 0 0 0 0 0 0 0 0,
  0 0 0 0 0 0 0 0 0 0 0 0 0 0,
  0 0 0 0 0 0 0 0 0 0 0 0 0 0,
  0 0 0 0 0 0 0 0 0 0 0 0 0 0,
  0 0 0 0 0 0 0 0 0 0 0 0 0 0,
  0 0 0 0 0 0 0 0 0 0 0 0 0 0,
  0 0 0 0 0 0 0 0 0 0 0 0 0 0,
  0 0 0 0 0 0 0 0 0 0 0 0 0 0,
  0 0 0 0 0 0 0 0 0 0 0 0 0 0,
  0 0 0 0 0 0 0 0 0 0 0 0 0 0,
  0 0 0 0 0 0 0 0 0 0 0 0 0 0,
  0 0 0 0 0 0 0 0 0 0 0 0 0 0,
  0 0 0 0 0 0 0
);
 float b=0.;
 b+=int(floor(float(P[0][row*3+word]%int(pow(2.0,float(bit)+1.0)))/pow(2.0,float(bit))))%2;
 b+=int(floor(float(P[1][row*3+word]%int(pow(2.0,float(bit)+1.0)))/pow(2.0,float(bit))))%2;
 b+=int(floor(float(P[2][row*3+word]%int(pow(2.0,float(bit)+1.0)))/pow(2.0,float(bit))))%2;
 b+=int(floor(float(P[3][row*3+word]%int(pow(2.0,float(bit)+1.0)))/pow(2.0,float(bit))))%2;
 b+=int(floor(float(P[4][row*3+word]%int(pow(2.0,float(bit)+1.0)))/pow(2.0,float(bit))))%2;
 b+=int(floor(float(P[5][row*3+word]%int(pow(2.0,float(bit)+1.0)))/pow(2.0,float(bit))))%2;
 b+=int(floor(float(P[6][row*3+word]%int(pow(2.0,float(bit)+1.0)))/pow(2.0,float(bit))))%2;
 return b;
}
// ---- ASCII-art banner with an "asc" (ascent) reveal effect ----
// The banner is a 3D bitmap panel (the show's ASCII art) projected through the
// shared camera, floating in the scene, gently twisting in true 3D. It is
// revealed by a rising scanline: a hot bright edge sweeps bottom->top with a
// trailing glow, and the cells twinkle (per-cell random + music) so it never
// looks static or synthetic. HDR (bloom-picked-up) + beat pulse.
vec3 banner(vec2 p,float t){
 float H=137.0,W=84.0;
 vec3 col=vec3(0);
 // Panel size in world units (the art is 84 wide x 137 tall -> aspect W/H).
 float panelH=1.95, panelW=panelH*(W/H);
 // 3D placement: a billboarded plane just in front of the camera target,
 // floating at a fixed depth, twisting gently in true 3D (correct perspective).
 vec3 center=camTgt(t)+vec3(0.0,0.06,-0.35);
 float ang=t*0.10+0.06*uBass;
 vec3 axis=normalize(vec3(0.15,1.0,0.05));
 vec3 ro=camPos(t);
 vec3 fw=normalize(camTgt(t)-ro);
 vec3 rt=normalize(cross(fw,vec3(0.0,1.0,0.0)));
 vec3 up=cross(rt,fw);
 // Local panel coords: u in [-panelW/2,panelW/2], v in [panelH/2,-panelH/2].
 // Map screen p onto the plane: solve p = center + u*rt + v*up (in view space).
 // Build the view-space of the pixel ray and intersect with the plane.
 vec3 roV=vec3(0,0,0);
 vec3 rd=(camDir(p,1.5));
 vec3 rel=ro-roV;
 // plane point: center, normal fw
 float denom=dot(fw,rd);
 float tc=dot(center-ro,fw)/max(denom,1e-4);
 vec3 hit=ro+rd*tc;
 vec3 local=hit-center;
 float u=dot(local,rt)*0.5;      // [-0.5,0.5]*panelW
 float vv=dot(local,up)*0.5;     // [-0.5,0.5]*panelH
 // twist the panel in true 3D (rotates u/v around the panel normal via axis)
 float ca=cos(ang),sa=sin(ang);
 vec2 uv=vec2(u,vv);
 uv=vec2(uv.x*ca-uv.y*sa,uv.x*sa+uv.y*ca)*vec2(panelW,panelH);
 // bitmap grid coords
 float cx=uv.x+panelW*0.5;       // [0,panelW]
 float cy=panelH*0.5-uv.y;       // [0,panelH]  (row 0 at top)
 float gx=(cx/panelW)*W;
 float gy=(cy/panelH)*H;
 float b=bannerBitmap(gx,gy);
 // per-cell twinkle: deterministic random + music shimmer (less synthetic).
 float cellid=floor(gx)*7.13+floor(gy)*3.7;
 float twk=0.75+0.25*sin(t*3.0+cellid)*(0.4+0.6*uEnergy)
          +0.2*hash(vec2(cellid,floor(t*4.0)));
 // "asc" reveal: rising scanline from bottom to top, looping every ~9s.
 float span=H+30.0;
 float cyc=mod(t*0.9,span);         // 0 -> bottom, span -> top
 float edge=gy-cyc;                 // <0 above the scanline (revealed)
 float reveal=1.0-smoothstep(-2.0,3.0,edge);   // 1 revealed, 0 not yet
 float hot=exp(-22.0*abs(edge))* (1.0+1.5*beatPulse());   // hot leading edge
 float trail=exp(-10.0*max(edge,0.0));          // trailing glow above edge
 // fade in the whole banner with the scene + twinkle + music reactivity
 float band=clamp(uLow+uMid+uHigh,0.0,1.0);
 float pulse=0.55+0.55*beatPulse()+0.4*uKick+0.3*band;
 vec3 base=pal(t*0.02+gy*0.004);
 // brighten higher-brightness buckets; HDR so bloom catches the hot cells.
 float inten=b/7.0;
 float cellGlow=0.25+0.9*inten;
 float a=cellGlow*twk*pulse*(0.55+0.45*reveal);
 // hot edge: white-hot line + vertical smear
 float lineGlow=hot*(0.6+0.9*inten);
 // vertical bloom smear (sample 3 cells above/below for a soft column glow)
 float smear=bannerBitmap(gx,gy-1.0)*0.4+bannerBitmap(gx,gy+1.0)*0.4
            +bannerBitmap(gx,gy-2.0)*0.2+bannerBitmap(gx,gy+2.0)*0.2;
 col+=base*a;
 col+=vec3(1.0,0.9,0.6)*lineGlow;
 col+=base*smear*0.35*twk;
 // a soft cyan rim on revealed cells for extra eye-candy
 col+=vec3(0.2,0.7,1.0)*a*0.25*reveal;
 return col;
}

 vec3 plasma(vec2 p,float t){
  // 3 layers at different depths, projected through the SHARED camera (correct
  // FOV + parallax) and deformed by the shared gravity + kick shock.
   vec3 c=vec3(0);
   float fl=1.5;
   for(int i=0;i<4;i++){
    float fi=float(i);
    float depth=1.0-fi*.20;                    // near..far (4 depth layers)
   // Correct perspective: sample the shared camera ray at the layer's depth.
   vec3 rd=camDir(p,fl);
   vec3 world=camPos(t)+rd*(2.0/depth);        // layer plane at depth z
   vec2 pp=vec2(proj(world).xy);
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
   c*=(.72+.42*uMelody+.15*uEnergy);            // stronger melody/energy response
   c+=pal(t*.03+.2)*pow(.5+.5*sin(length(p)*12.+t),9.)*.45*uSnare;
   c+=pal2(t*.05)*pow(noise(p*3.0-t*.3),4.)*.2*uBass;
   c+=debris(p,t,30,1.0)*(.55+.4*uKick);          // destructive sparks on hits
   c+=vec3(1.)*shock(p,t,.02)*(.5+.3*uKick);
   // UBER demo logo: scales/slides in over the opener, then fades as the show starts.
   c+=uberLogo(p,t,uLocal)*1.7*smoothstep(0.85,0.55,uLocal);
   return c;}
 vec3 tunnel(vec2 p,float t){
  // Correct perspective tunnel: recede toward the SHARED camera target with a
  // true 1/z depth, plus a parallax dust field at real depths (camera-motion).
  vec3 rd=camDir(p,1.5);
  vec3 ro=camPos(t);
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
   vec3 rd=camDir(p,1.5);
   vec3 ro=camPos(t);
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
  vec3 ro=camPos(t);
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
   vec3 s=proj(w);
   vec2 sp=s.xy/max(s.z,.4);                 // correct perspective
   float sz=.002*(2.0/s.z);
   c+=pal(h+t*.018+fi*.002)*(sz/(dot(p-sp,p-sp)+.0004))*(.5+uKick)*clamp(2.0/s.z,.4,1.4);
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
  for(int i=0;i<4;i++){
   float fi=float(i);
   float depth=1.0-fi*.2;
   vec3 rd=camDir(p,fl);
   vec2 pp=vec2(proj(camPos(t)+rd*(2.0/depth)).xy);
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
  for(int i=0;i<4;i++){
   float fi=float(i);
   float depth=1.0-fi*.2;
   vec3 rd=camDir(p,fl);
   vec2 pp=vec2(proj(camPos(t)+rd*(2.0/depth)).xy);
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
  for(int i=0;i<4;i++){
   float fi=float(i);
   float depth=1.0-fi*.22;
   vec3 rd=camDir(p,fl);
   vec2 pp=vec2(proj(camPos(t)+rd*(2.0/depth)).xy);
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
  for(int i=0;i<3;i++){
   float fi=float(i);
   float depth=1.0-fi*.22;
   vec3 rd=camDir(p,fl);
   vec2 pp=vec2(proj(camPos(t)+rd*(2.0/depth)).xy);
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
  // bends toward the sun and bursts on the beat.
  vec3 c=vec3(0);
  float fl=1.5;
  for(int i=0;i<18;i++){
   if(float(i)>18.*uQuality+.5)break;
   float fi=float(i),h=hash1(fi*2.1);
   float depth=.6+.6*h;
   vec3 rd=camDir(p,fl);
   vec2 pp=vec2(proj(camPos(t)+rd*(2.0/depth)).xy);
   pp+=gravityWarp(pp,.2+uBass*.3);
   pp+=kickDeform(pp,t)*.5;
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
   c+=vec3(.2,1.,.75)*band*1.8;
   // Demoscene title card (object) - centered, pulsing with the beat.
   c+=titleCard(p,t,.18,-.02)*1.2;
   float bars=smoothstep(.012,0.,abs(abs(p.y)-.22))*(.5+.5*sin(p.x*30.+t*3.));
   float block=creditsBlock(p,t);
   c+=pal(t*.03+block*.1)*block*1.1;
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
  vec3 ro=camPos(t);
  vec3 c=vec3(0);
  for(int i=0;i<90;i++){
   if(float(i)>90.*uQuality)break;
   float fi=float(i),h=hash(vec2(fi,fi*3.7));
   float a=fi*2.399+2.0,rr=.35+h*.65;
   float d=mod(h+fract(t*(.32+.12*uEnergy)+h*.5),1.0);
   float z=max(.05,d)*4.0;                    // world depth ahead of camera
   vec3 w=ro+vec3(cos(a)*rr*2.0,sin(a)*rr*2.0,-z);
   vec3 s=proj(w);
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
 float a=atan(p.y,p.x);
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
  float col=step(abs(p.x-x),.02);
  c+=vec3(.2,1.,.5)*col*step(y,p.y)*exp(-10.*(p.y-y));
  c+=vec3(.2,1.,.5)*col*pulse(p.y-y,.0008)*.8;
  // Falling glyph characters (matrix-style) in each column.
  float row=floor(p.y*9.0);
  int ch=int(mod(fi*13.0+row*7.0+t*6.0,14.0))+1;
  vec2 gp=vec2((p.x-x)*8.0,fract(p.y*9.0)*7.0);
  float g=glyph(gp,ch)*col*step(y,p.y+0.12);
  c+=vec3(.4,1.,.6)*g*.5*exp(-12.0*(p.y-y));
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
  return quantum(p,t);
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
  c+=pal(uTime*.04)*exp(-90.*abs(wipe-.5))*.18;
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
   // Output HDR light (no clamp / no tone-map here - the post pass does ACES + bloom).
   fragColor=vec4(max(c,vec3(0)),1);
}
