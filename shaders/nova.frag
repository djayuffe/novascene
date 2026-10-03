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
float textBand(vec2 p,float t){vec2 q=p;float cell=floor((q.x+2.1+t*.74)*7.2);vec2 g=fract(vec2((q.x+2.1+t*.74)*7.2,(q.y+.055)*10.5));float mask=step(abs(q.y),.085);float glow=glyph(g,msg(int(cell)))*mask;glow+=glyph(g+vec2(.02,0.),msg(int(cell)))*mask*.22;return glow;}
// Vertical credits block: two scrolling columns with real names.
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
// TRON-style wireframe parallel scroller: two glowing grids + light blades.
vec3 tronScroller(vec2 p,float t){
 vec3 c=vec3(0);
 float beat=beatPulse();
 // Near floor grid (bottom half), scrolling toward the viewer.
 {
  vec2 q=p;
  float horizon=-0.05+0.02*sin(t*0.3);
  float z=1.0/max(0.05,abs(q.y-horizon));
  vec2 g=vec2(q.x*z*1.6,z*1.2+t*1.4);
  float line=min(abs(fract(g.x)-0.5),abs(fract(g.y)-0.5));
  float grid=1.0-smoothstep(0.01,0.05,line);
  float fade=smoothstep(-0.05,0.5,q.y)*smoothstep(1.0,0.3,q.y);
  vec3 glow=vec3(0.1,0.85,1.0)*(grid*(0.4+0.9*beat)*fade);
  // Central light blade running down the middle of the floor.
  float blade=exp(-abs(q.x)*18.0)*fade*(0.5+0.8*beat);
  glow+=vec3(0.2,0.9,1.2)*blade*1.4;
  c+=glow;
 }
 // Distant ceiling grid (top half), scrolling the other way, fainter.
 {
  vec2 q=p;
  float horizon=-0.05;
  float z=1.0/max(0.05,abs(q.y-horizon));
  vec2 g=vec2(q.x*z*1.1,-z*0.8-t*0.9);
  float line=min(abs(fract(g.x)-0.5),abs(fract(g.y)-0.5));
  float grid=1.0-smoothstep(0.012,0.05,line);
  float fade=smoothstep(0.25,0.9,q.y);
  c+=vec3(0.1,0.6,1.0)*grid*(0.16+0.4*beat)*fade;
 }
 // Horizontal light lanes (parallel scroller rails) sweeping across.
 for(int i=0;i<4;i++){
  float fi=float(i);
  float y=0.12+fi*0.21+0.02*sin(t*0.5+fi);
  float lane=exp(-abs(p.y-y)*90.0);
  float streak=exp(-abs(p.x-(-1.4+fract(t*(0.5+fi*0.13))*2.8))*16.0);
  c+=vec3(0.2,0.9,1.1)*(lane*0.25+lane*streak*(0.7+0.9*beat))*(0.5+0.5*fi/4.0);
 }
 return c;
}

vec3 plasma(vec2 p,float t){
 // 3 layers at different depths (parallax) => real depth; domain-warped.
 vec3 c=vec3(0);
 for(int i=0;i<3;i++){
  float fi=float(i);
  float depth=1.0-fi*.22;                 // near..far
  vec2 pp=parallax(p,depth)+.12*fi*vec2(sin(t*.31+fi),cos(t*.27+fi));
  pp*=rot(.10*sin(t*.13)+fi*.04);
  float n=noise(pp*2.0+t*(.1+fi*.04));
  float warp=.18*sin(pp.y*5.-t*fi)+.11*sin(pp.x*8+t*.7)+.25*(n-.5);
  vec2 wp=pp+warp;
  float v=sin((wp.x+warp)*5.+t)+sin((wp.y-warp)*7.-t*1.2)+sin((wp.x+wp.y)*4.+t*.6)+sin(length(wp)*10.-t*2.);
  float fil=.5+.5*sin(v*2.8+t);
  vec3 col=pal(v*.095+t*.025+uKick*.07+fi*.05)*(.5+.5*fil)*(.5+.4*fi/3.);
  c+=col*(.55-.12*fi);                      // near layers brighter
 }
 c*=(.75+.35*uMelody);
 c+=pal(t*.03+.2)*pow(.5+.5*sin(length(p)*12.+t),9.)*.45*uSnare;
 c+=pal2(t*.05)*pow(noise(p*3.0-t*.3),4.)*.2*uBass;
 c+=debris(p,t,26,.9)*.5;                    // destructive sparks on hits
 c+=vec3(1.)*shock(p,t,.02)*.4;
 return c;}
vec3 tunnel(vec2 p,float t){
 p+=.08*vec2(sin(t*.47),cos(t*.39));
 // 3D perspective: radial grid lines that recede to a vanishing point.
 float a=atan(p.y,p.x),r=max(length(p),.018);
 float z=1.0/r;                              // true perspective depth
 float depth=clamp(z*.5,0.,1.);
 vec2 q=vec2(a/PI,z*2.0+t*(1.4+.6*uBass));   // depth-scrolling
 float checker=mod(floor(q.x*10.)+floor(q.y*3.),2.);
 float ribs=pow(.5+.5*cos(q.y*PI*4.),24.);
 float spokes=pow(.5+.5*cos(a*16.+t*2.),28.);
 float fine=pow(.5+.5*sin(q.y*PI*10.+t*2.0),8.)*.3;
 // perspective fade: bright near center, dark at edges (fog into depth)
 float fog=exp(-1.2*r);
 vec3 c=pal(q.y*.03+t*.04)*(0.06+.7*checker+.8*ribs+.2*spokes+fine)*fog;
 // glowing core light at the vanishing point (deep in the tunnel)
 c+=pal(t*.04)*exp(-5.0*r)*(0.5+1.0*uEnergy)*fog;
 // a forward-rushing shock ring (destructive) + debris streaks
 c+=pal(t*.04)*pulse(r-(0.2+0.12*fract(t*.8)),.004)*1.6*uKick;
 c+=debris(p,t,18,1.3)*.6;
 // parallax dust for extra depth
 float dust=step(.985,hash(floor((p+t*.1)*vec2(40.,40.))));
 c+=vec3(.6,.7,1.)*dust*depth*.5;
 return c;}
vec3 balls(vec2 p,float t){
 // 3D metaballs: depth-scaled spheres => near balls bigger/brighter.
 float f=0.;
 for(int i=0;i<14;i++){
  float fi=float(i);
  float depth=0.6+0.6*hash1(fi);              // z depth
  vec2 c=.6*vec2(sin(t*(.34+fi*.013)+fi*1.4),cos(t*(.27+fi*.017)+fi*2.1));
  c*=depth;                                    // near balls offset less
  float size=(.04+.03*uBass)*depth;
  f+=(size*size)/(dot(p-c,p-c)+.01*depth);
 }
 vec3 c=pal(f*.06+t*.02)*smoothstep(.8,1.12,f);
 c+=vec3(pow(clamp(f-1.,0.,3.)/3.,2.))*(1.+uSnare);
 // destructive: on snare the field fractures with a shock ring + debris
 c+=vec3(1.)*shock(p,t,.03)*.5*uSnare;
 c+=debris(p,t,22,.8)*.5;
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
 // 3D particle galaxy: particles at real depths, projected with perspective.
 vec3 c=vec3(0);
 for(int i=0;i<72;i++){
  if(float(i)>72.*uQuality)break;
  float fi=float(i),h=hash(vec2(fi,fi*7.));
  float depth=.3+.9*hash1(fi*1.3);          // z in front of camera
  float a=fi*2.399+t*(.07+h*.12)+t*.06+.2*uBass;
  float r=fract(h+t*(.025+.018*h));
  vec2 xy=rot(0.)*(vec2(cos(a),sin(a))*r);
  vec2 x=xy/depth;                          // perspective: near = bigger
  float sz=.0015*depth;
  c+=pal(h+t*.018+fi*.002)*(sz/(dot(p-x,p-x)+.0004*depth))*(.5+uKick)*clamp(depth,0.4,1.4);
 }
 // destructive: on kick the galaxy bursts (shock + debris)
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
 vec2 q=rot(.18*sin(t*.2))*p;
 float z=1./max(.045,abs(q.y+.42));
 vec2 g=vec2(q.x*z,z+t*(.9+.25*uEnergy));
 float line=min(abs(fract(g.x*5.)-.5),abs(fract(g.y*2.)-.5));
 float l=1.-smoothstep(.025,.075,line);
 float minor=1.-smoothstep(.08,.14,abs(fract(g.x*5.)-.5)+abs(fract(g.y*2.)-.5)-1.0);
 float sun=exp(-18.*length(p-vec2(0,.28)));
 // Sky gradient + a few stars above the horizon for depth.
 float sky=smoothstep(-.42,.3,q.y);
 float stars=step(.994,hash(floor(p*vec2(60.,90.))))*sky;
  vec3 c=pal(t*.025+g.y*.008)*l*clamp(z*.11,0.,1.)
        +pal(t*.025+g.y*.008+.05)*minor*clamp(z*.05,0.,1.)*.4
        +pal(t*.02)*sun*(0.7+0.6*uKick)
        +vec3(.05,.07,.14)*sky
        +vec3(.7,.8,1.)*stars*.5;
  // destructive: a shock ring ripples across the grid on kick
  c+=vec3(1.,.7,.4)*shock(p-vec2(0,-.42),t,.03)*.5;
  c+=debris(p,t,16,1.0)*.4;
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
 // 3D mirror chamber: nested depth rings of mirrored panels.
 vec3 c=vec3(0);
 for(int i=0;i<4;i++){
  float fi=float(i);
  float depth=1.0-fi*.2;
  vec2 pp=parallax(p,depth);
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
 // 3D rotozoomer: stacked checker planes at depth (parallax).
 vec3 c=vec3(0);
 for(int i=0;i<4;i++){
  float fi=float(i);
  float depth=1.0-fi*.2;
  vec2 q=rot(t*(.45+fi*.08)+uBass*.2)*parallax(p,depth)*(2.2+.5*sin(t*.17+fi));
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
 // 3D flame: layered depth flames + embers (destructive particles).
 vec3 c=vec3(0);
 for(int i=0;i<3;i++){
  float fi=float(i);
  float depth=1.0-fi*.25;
  vec2 pp=parallax(p,depth);
  float y=pp.y+.76/depth;
  float n=0.;
  for(int j=1;j<6;j++){
   float f=float(j);
   n+=sin(pp.x*(6.5*f)+t*(2.4/f)+sin(y*8.*f+t*.3))*(.38/f);
  }
  float flame=smoothstep(.78,.03,y+.20*n+uKick*.10);
  float core=pow(flame,6.);
  c+=mix(vec3(.12,.005,.002),vec3(1.45,.20,.015),flame)*(0.6-0.12*fi)
    +vec3(1.4,1.05,.32)*core*(0.6-0.12*fi);
 }
 // rising embers (destructive debris) + shock on snare
 c+=debris(p,t,24,1.2)*.6;
 c+=vec3(1.,.5,.2)*shock(p,t,.03)*.4*uSnare;
 return c;}
vec3 interference(vec2 p,float t){
 // 3D ripple: layered depth waves from two moving sources.
 vec3 c=vec3(0);
 for(int i=0;i<3;i++){
  float fi=float(i);
  float depth=1.0-fi*.22;
  vec2 pp=parallax(p,depth);
  float a=sin(length(pp-vec2(.45*sin(t*.3),.2))*35.-t*4.);
  float b=sin(length(pp+vec2(.35*cos(t*.23),.15))*42.+t*3.);
  float v=.5+.5*sin((a+b)*5.);
  c+=pal(v*.25+t*.02+fi*.05)*pow(v,3.)*(0.6-0.12*fi);
 }
 c+=vec3(1.)*shock(p,t,.025)*.35;
 return c;}
vec3 vectorStorm(vec2 p,float t){
 // 3D vector storm: layered-depth vector lines + oscilloscope.
 vec3 c=vec3(0);
 for(int i=0;i<18;i++){
  float fi=float(i),h=hash1(fi*2.1);
  float depth=.6+.6*h;
  vec2 pp=parallax(p,depth);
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
 vec3 c=particles(p,t)*.25+grid(p,t)*.25+vectorStorm(p,t)*.30;
 float band=textBand(p,t);
 c+=vec3(.2,1.,.75)*band*2.;
 float bars=smoothstep(.012,0.,abs(abs(p.y)-.22))*(.5+.5*sin(p.x*30.+t*3.));
 float block=creditsBlock(p,t);
 c+=pal(t*.03+block*.1)*block*1.4;
 c+=tronScroller(p,t)*.25;                       // subtle TRON floor in credits
 return c+pal(t*.03)*bars*.5;}
vec3 finale(vec2 p,float t){
 // Composite finale: deep 3D layers + TRON grid + heavy debris + shock.
 vec3 c=.30*tunnel(p,t)+.25*particles(p,t)+.22*kaleido(p,t)+.18*roto(p,t);
 c+=tronScroller(p,t)*.5;
 float ring=exp(-65.*abs(length(p)-(.42+.07*uKick)));
 c+=pal(t*.04)*ring*2.;
 c+=vec3(1,.8,.5)*exp(-8.*length(p))*uSection;
 c+=debris(p,t,30,1.4)*.7;                        // full destructive storm
 c+=vec3(1.)*shock(p,t,.03)*.6;
 return c;}
// --- Advanced scenes ---
vec3 starfield(vec2 p,float t){
 float z=fract(t*(.32+.12*uEnergy));
 vec3 c=vec3(0);
 for(int i=0;i<90;i++){
  if(float(i)>90.*uQuality)break;
  float fi=float(i),h=hash(vec2(fi,fi*3.7));
  float a=fi*2.399+2.0,rr=.35+h*.65;
  float d=mod(rr+z,1.0);
  float s=1.0/max(d,.02);
  vec2 x=vec2(cos(a),sin(a))*rr*s*1.4;
  vec2 dir=normalize(x);
  // Motion streaks: elongate each star along its velocity (radial).
  float len=length(p-x);
  float streak=exp(-9.0*len*d)*exp(-30.0*abs(dot(p-x,dir))*d);
  vec3 tint=mix(vec3(.7,.85,1.0),pal(h*7.0),h*.5);
  c+=tint*(streak+exp(-14.0*len*d)*.6)*(.25+.75*uEnergy)*fract(d*7.0+h);
 }
 // Faint warp tunnel core.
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
vec3 torusKnotSDF(vec3 p,float R,float r){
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
  c+=vec3(1.,.72,.52)*uSnare*.055;
  c+=pal(uTime*.03)*uDrop*.025;
  c+=pal(uTime*.02+.4)*uSection*.045*(1.-length(p));
  // ---- TRON-style wireframe parallel scroller (global, brain-synced) ----
  // Fades in on each section drop and pulses with the beat; stronger in the
  // finale. Kept modest elsewhere so the scene reads through it.
  float tronAmt=(0.10+0.10*uEnergy)*(0.5+0.5*beatPulse())
              + uSection*0.4 + (uScene==14?0.35:0.0);
  c+=tronScroller(p,uTime)*tronAmt;
  // ---- Brain-sync eyecandy: beat flash + kick bloom kick on the core ----
  c+=vec3(1.)*beatPulse()*uKick*.12;
  c+=vec3(.2,.5,1.)*uSection*.08*(1.-length(p));
  // Output HDR light (no clamp / no tone-map here - the post pass does ACES + bloom).
  fragColor=vec4(max(c,vec3(0)),1);
}
