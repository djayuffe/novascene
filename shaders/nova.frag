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
vec3 grade(vec3 c,vec2 p){
 c=1.-exp(-max(c,0.)*1.18);
 c=mix(c,vec3(dot(c,vec3(.299,.587,.114))),-.08);
 float vig=1.-.22*dot(p,p);
 c*=max(.35,vig);
 c*=.965+.035*sin(gl_FragCoord.y*PI);
 return pow(max(c,0.),vec3(.90));
}
float aaLine(float d,float w){return 1.-smoothstep(w,w+max(fwidth(d),.0015),d);}
float pulse(float x,float w){return exp(-x*x/max(.0001,w));}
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

vec3 boot(vec2 p,float t){
 float scan=.76+.24*sin(gl_FragCoord.y*PI);
 float rings=exp(-80.*abs(length(p)-(.22+.04*sin(t*2.))));
 float stars=step(.992,hash(floor((p+1.)*vec2(95.,55.)+floor(t*.4))));
 float cross=exp(-60.*abs(p.x))+exp(-60.*abs(p.y));
 float logo=smoothstep(.035,.0,abs(abs(p.x)-.42))+smoothstep(.035,.0,abs(abs(p.y)-.18));
 vec3 c=vec3(.02,.9,.58)*(rings+.2*cross+.5*stars+.25*logo)*scan;
 float bar=smoothstep(.01,.0,abs(p.y+.34))*step(p.x,.3+.2*sin(t*2.))*step(-.4,p.x);
 c+=vec3(.02,.9,.58)*bar*.8;
 return c;}
vec3 plasma(vec2 p,float t){
 p*=rot(.10*sin(t*.13));
 float warp=.18*sin(p.y*5.-t)+.11*sin(p.x*8+t*.7);
 float v=sin((p.x+warp)*5.+t)+sin((p.y-warp)*7.-t*1.2)+sin((p.x+p.y)*4.+t*.6)+sin(length(p)*10.-t*2.);
 float fil=.5+.5*sin(v*2.8+t);
 vec3 c=pal(v*.095+t*.025+uKick*.07)*(.62+.55*fil)*(.75+.35*uMelody);
 c+=pal(t*.03+.2)*pow(fil,9.)*.45*uSnare;
 c+=pal2(t*.05)*pow(fil,4.)*.2*uBass;
 return c;}
vec3 tunnel(vec2 p,float t){
 p+=.08*vec2(sin(t*.47),cos(t*.39));
 float a=atan(p.y,p.x),r=max(length(p),.018);
 vec2 q=vec2(a/PI,1./r+t*(.72+.25*uBass));
 float checker=mod(floor(q.x*14.)+floor(q.y*2.),2.);
 float ribs=pow(.5+.5*cos(q.y*PI*2.),18.);
 float spokes=pow(.5+.5*cos(a*12.+t),20.);
 float fog=1.-smoothstep(.25,1.55,r);
 vec3 c=pal(q.y*.024+t*.035)*(0.08+.72*checker+.72*ribs+.18*spokes)*fog;
 c+=pal(t*.04)*pulse(r-.25-.04*uKick,.0015)*1.5;
 return c;}
vec3 balls(vec2 p,float t){
 float f=0.;
 for(int i=0;i<12;i++){
  float fi=float(i);
  vec2 c=.58*vec2(sin(t*(.34+fi*.013)+fi*1.4),cos(t*(.27+fi*.017)+fi*2.1));
  f+=(.045+.025*uBass)/(dot(p-c,p-c)+.011);
 }
 return pal(f*.065+t*.02)*smoothstep(.8,1.12,f)+vec3(pow(clamp(f-1.,0.,3.)/3.,2.))*(1.+uSnare);}
vec3 voxel(vec2 p,float t){
 vec3 col=vec3(0);
 for(int i=0;i<110;i++){
  if(float(i)>110.*uQuality)break;
  float z=float(i)*.028;
  vec2 w=vec2(p.x*(.45+z)+t*.07,z*.4+t*.025);
  float h=.16*sin(w.x*8.)+.10*sin(w.y*10.-t)+.06*sin((w.x+w.y)*19.);
  float y=p.y+.38+z*.2-h;
  if(abs(y)<.012){float shade=1.-float(i)/110.;col=pal(h*1.5+t*.025)*shade*(.8+.4*uKick);break;}
 }
 return col;}
vec3 particles(vec2 p,float t){
 vec3 c=vec3(0);
 for(int i=0;i<64;i++){
  if(float(i)>64.*uQuality)break;
  float fi=float(i),h=hash(vec2(fi,fi*7.));
  float a=fi*2.399+t*(.07+h*.12);
  float r=fract(h+t*(.025+.018*h));
  vec2 x=rot(t*.06+.2*uBass)*(vec2(cos(a),sin(a))*r);
  c+=pal(h+t*.018)*(.0012/(dot(p-x,p-x)+.00038))*(.5+uKick);
 }
 return c;}
vec3 fractal(vec2 p,float t){
 float zoom=1.12+.18*sin(t*.055)+.08*uBass;
 p=rot(.08*sin(t*.031))*p*zoom;
 vec2 z=p,cc=vec2(-.745+.035*sin(t*.09),.113+.03*cos(t*.11));
 float it=0.,trap=10.;
 for(int i=0;i<120;i++){
  if(float(i)>120.*uQuality)break;
  z=vec2(z.x*z.x-z.y*z.y,2.*z.x*z.y)+cc;
  trap=min(trap,abs(length(z)-.72));
  if(dot(z,z)>12.)break;
  it++;
 }
 float e=it/max(1.,120.*uQuality);
 vec3 c=pal(e*.72+t*.009)*pow(clamp(e,0.,1.),.30)*(1.+.3*uMelody);
 c+=pal(t*.02+.35)*exp(-35.*trap)*.75;
 return c;}
vec3 grid(vec2 p,float t){
 vec2 q=rot(.18*sin(t*.2))*p;
 float z=1./max(.045,abs(q.y+.42));
 vec2 g=vec2(q.x*z,z+t*(.9+.25*uEnergy));
 float line=min(abs(fract(g.x*5.)-.5),abs(fract(g.y*2.)-.5));
 float l=1.-smoothstep(.025,.075,line);
 float sun=exp(-18.*length(p-vec2(0,.28)));
 return pal(t*.025+g.y*.008)*l*clamp(z*.11,0.,1.)+pal(t*.02)*sun*.7;}
vec3 raymarch(vec2 p,float t){
 vec3 ro=vec3(0,0,-3.2),rd=normalize(vec3(p,1.6)),col=vec3(0);
 float d=0.;
 for(int i=0;i<80;i++){
  if(float(i)>80.*uQuality)break;
  vec3 x=ro+rd*d;
  x.xz*=rot(t*.24);
  x.xy*=rot(t*.13);
  float m=min(torus(x,vec2(.8,.19)),sphere(x+vec3(sin(t)*.35,0,0),.36));
  if(m<.002){
   vec3 e=vec3(.003,0,0);
   float dx=min(torus(x+e.xyy,vec2(.8,.19)),sphere(x+e.xyy+vec3(sin(t)*.35,0,0),.36))-m;
   float dy=min(torus(x+e.yxy,vec2(.8,.19)),sphere(x+e.yxy+vec3(sin(t)*.35,0,0),.36))-m;
   vec3 n=normalize(vec3(dx,dy,.004));
   col=pal(t*.03+n.y*.15)*(.25+.75*max(0.,dot(n,normalize(vec3(-.4,.7,-.5)))))*(1.+uKick);
   break;
  }
  d+=max(m,.001);
  if(d>8.)break;
 }
 return col;}
vec3 kaleido(vec2 p,float t){
 float a=atan(p.y,p.x),r=length(p);
 a=abs(mod(a+PI/8.,PI/4.)-PI/8.);
 vec2 q=rot(t*.12)*(vec2(cos(a),sin(a))*r);
 float v=sin(q.x*15.-t*2.)+sin(q.y*19.+t)+sin(r*28.-t*1.4);
 return pal(v*.08+t*.025)*(.25+pow(.5+.5*sin(v*2.2),5.))*(1.+.3*uHat);}
vec3 roto(vec2 p,float t){
 vec2 q=rot(t*.45+uBass*.2)*p*(2.2+.5*sin(t*.17));
 q+=vec2(sin(t*.31),cos(t*.27))*.3;
 vec2 cell=fract(q*6.)-.5;
 float ck=mod(floor(q.x*6.)+floor(q.y*6.),2.);
 float edge=aaLine(min(abs(cell.x),abs(cell.y)),.035);
 float rings=.5+.5*sin(length(q)*18.-t*4.);
 return pal(t*.04+ck*.2)*(.12+.62*ck+.32*rings)+pal(t*.06+.5)*edge*.35*(.4+uHat);}
vec3 fire(vec2 p,float t){
 float y=p.y+.76;
 float n=0.;
 for(int i=1;i<7;i++){
  float f=float(i);
  n+=sin(p.x*(6.5*f)+t*(2.4/f)+sin(y*8.*f+t*.3))*(.38/f);
 }
 float flame=smoothstep(.78,.03,y+.20*n+uKick*.10);
 float core=pow(flame,6.);
 vec3 c=mix(vec3(.12,.005,.002),vec3(1.45,.20,.015),flame)+vec3(1.4,1.05,.32)*core;
 c+=pal(t*.04)*pow(max(0.,n),5.)*.05*uSnare;
 return c;}
vec3 interference(vec2 p,float t){
 float a=sin(length(p-vec2(.45*sin(t*.3),.2))*35.-t*4.);
 float b=sin(length(p+vec2(.35*cos(t*.23),.15))*42.+t*3.);
 float v=.5+.5*sin((a+b)*5.);
 return pal(v*.25+t*.02)*pow(v,3.);}
vec3 vectorStorm(vec2 p,float t){
 vec3 c=vec3(0);
 for(int i=0;i<18;i++){
  float fi=float(i),a=fi*.349+t*(.24+.015*fi);
  vec2 n=vec2(cos(a),sin(a));
  float d=abs(dot(p,n)-(.18*sin(t*.31+fi)+.35*sin(fi*2.1)));
  float dash=.5+.5*sin(dot(p,vec2(-n.y,n.x))*34.+t*3.+fi);
  c+=pal(fi*.07+t*.025)*exp(-d*70.)*pow(dash,8.)*(.11+.28*uEnergy);
 }
 float osc=abs(p.y-(.18*sin(p.x*11.+t*2.)+.06*sin(p.x*27.-t*3.)));
 c+=vec3(.35,1.,.75)*exp(-osc*80.)*(.35+.9*uKick);
 c+=pal(t*.04)*textBand(p-vec2(0.,-.38),t)*1.7;
 return c;}
vec3 credits(vec2 p,float t){
 vec3 c=particles(p,t)*.25+grid(p,t)*.25+vectorStorm(p,t)*.30;
 float band=textBand(p,t);
 c+=vec3(.2,1.,.75)*band*2.;
 float bars=smoothstep(.012,0.,abs(abs(p.y)-.22))*(.5+.5*sin(p.x*30.+t*3.));
 float block=creditsBlock(p,t);
 c+=pal(t*.03+block*.1)*block*1.4;
 return c+pal(t*.03)*bars*.5;}
vec3 finale(vec2 p,float t){
 vec3 c=.30*tunnel(p,t)+.25*particles(p,t)+.22*kaleido(p,t)+.18*roto(p,t);
 float ring=exp(-65.*abs(length(p)-(.42+.07*uKick)));
 c+=pal(t*.04)*ring*2.;
 c+=vec3(1,.8,.5)*exp(-8.*length(p))*uSection;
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
  c+=vec3(.7,.85,1.0)*exp(-9.0*length(p-x)*d)*(.25+.75*uEnergy)*fract(d*7.0+h);
 }
 return c;}
vec3 fluid(vec2 p,float t){
 float a=0.;
 for(int i=0;i<5;i++){
  float fi=float(i);
  vec2 c=1.1*vec2(sin(t*(.31+fi*.07)+fi*1.7),cos(t*(.23+fi*.05)+fi*2.9));
  float d=length(p-c);
  a+=exp(-d*d*3.2)*(.6+.4*sin(t*2.+fi));
 }
 float n=noise(p*2.5+t*.4)+.5*noise(p*5.0-t*.3);
 vec3 c=pal(a*.28+t*.02+n*.05)*(.3+.9*a);
 c+=pal2(t*.03)*pow(n,3.)*.35;
 c+=vec3(1.)*uSnare*.08;
 return c;}
vec3 icosahedron(vec2 p,float t){
 vec3 ro=vec3(0,0,-2.6),rd=normalize(vec3(p,1.5)),col=vec3(0);
 float d=0.;
 for(int i=0;i<90;i++){
  if(float(i)>90.*uQuality)break;
  vec3 x=ro+rd*d;
  x.xy*=rot(t*.3);
  x.xz*=rot(t*.21+uBass*.2);
  float m=sdIcosa(x*1.0);
  if(m<.003){
   vec3 e=vec3(.003,0,0);
   float dx=sdIcosa((x+e.xyy)*1.0)-m;
   float dy=sdIcosa((x+e.yxy)*1.0)-m;
   vec3 n=normalize(vec3(dx,dy,.003));
   float fres=pow(1.0-max(0.,dot(n,rd)),3.0);
   col=pal(t*.04+n.y*.2)*(.3+.7*max(0.,dot(n,normalize(vec3(-.5,.6,-.5)))))
       +pal2(t*.06)*fres*1.2;
   col+=vec3(1.)*uKick*.3;
   break;
  }
  d+=max(m,.0012);
  if(d>6.)break;
 }
 return col;}
vec3 warp(vec2 p,float t){
 vec2 q=p;
 for(int i=0;i<5;i++){
  q+=.12*vec2(noise(q*2.0+t*.5),noise(q*2.0+5.2-t*.4));
 }
 float v=noise(q*3.0+t*.6);
 vec3 c=pal(v*.4+t*.03)*(.25+.9*v);
 c+=pal2(t*.04)*pow(v,4.)*.5*uBass;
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
 float a=atan(p.y,p.x),r=length(p);
 for(int i=0;i<6;i++){
  float fi=float(i);
  float R=.18+fi*.11;
  float spd=.7-fi*.08;
  float th=t*spd+fi*1.1;
  vec2 s=vec2(cos(th),sin(th))*R;
  float d=length(p-s);
  c+=pal(fi*.11+t*.02)*exp(-d*d*140.)*(.5+.5*uBass);
  float ring=exp(-abs(r-R)*90.);
  c+=pal(fi*.11+t*.02+.1)*ring*.18;
 }
 c+=vec3(1.,.85,.5)*exp(-8.*r)*(.4+.6*uKick);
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
 }
 float head=pulse(p.y-.35,.001)*step(abs(p.x+.2),.03);
 c+=vec3(.2,1.,.5)*head*.6;
 c+=vec3(1.)*uHigh*.04;
 return c;}

vec3 scene(int s,vec2 p,float t){
 if(s==0)return boot(p,t);
 if(s==1)return plasma(p,t);
 if(s==2)return tunnel(p,t);
 if(s==3)return balls(p,t);
 if(s==4)return voxel(p,t);
 if(s==5)return particles(p,t);
 if(s==6)return fractal(p,t);
 if(s==7)return grid(p,t);
 if(s==8)return raymarch(p,t);
 if(s==9)return kaleido(p,t);
 if(s==10)return roto(p,t);
 if(s==11)return fire(p,t);
 if(s==12)return interference(p,t);
 if(s==13)return vectorStorm(p,t);
 if(s==14)return credits(p,t);
 if(s==15)return finale(p,t);
 if(s==16)return starfield(p,t);
 if(s==17)return fluid(p,t);
 if(s==18)return icosahedron(p,t);
 if(s==19)return warp(p,t);
 if(s==20)return prism(p,t);
 if(s==21)return lissajous(p,t);
 if(s==22)return orbits(p,t);
 return datastream(p,t);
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
 fragColor=vec4(grade(c,p),1);
}
