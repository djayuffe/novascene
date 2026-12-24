// Real bodies: one quad per particle, stretched from its position now (a) to where it was
// when the shutter opened (b). VERTEX_ID / 6 is the body.
TEX(4) uniform sampler2D uPPos;
TEX(5) uniform sampler2D uPVel;
LOC(0) out vec2 uv;
LOC(1) flat out vec4 vSeg;
LOC(2) flat out vec4 vCol;
vec2 a,b;float w;vec3 col;
void hide(){a=b=vec2(9.);w=0.;col=vec3(0);}
bool cam(vec3 x,out vec2 s,out float z){vec3 r=x-F.camP.xyz;z=dot(r,F.camF.xyz);s=vec2(dot(r,F.camR.xyz),dot(r,F.camU.xyz))*F.camF.w/max(z,.05);return z>.1;}
vec3 starTint(float h){return h<.2?vec3(1.,.62,.38):h<.55?vec3(1.,.92,.80):h<.85?vec3(.80,.88,1.):vec3(.55,.70,1.);}

void bodies(int i){                                               // simulated in sim.frag
  ivec2 id=ivec2(i%256,i/256);vec4 x=texelFetch(uPPos,id,0),v=texelFetch(uPVel,id,0);float z,z2;
  if(x.w<.5||!cam(x.xyz,a,z)||!cam(x.xyz-v.xyz*.018,b,z2)){hide();return;}
  float h=h11(float(i)+.5),s=length(v.xyz);w=.0085*(.5+h)/z;col=mix(hot(h*.35+length(x.xyz)*.25+uTime*.03),vec3(1.3,1.2,1.1),smoothstep(1.8,6.,s)*.7)*(.26+.16*s)*(.5+1.2*spec(int(h*60.)));}

void starflight(int i,float gain){                                // box of stars, camera flies through it
  vec3 h=vec3(h22(vec2(i,3)),h11(float(i)*1.37+5.));float D=26.,sp=9.;float z=fract(h.z-uFlow*sp/D)*D+.15;vec2 q=(h.xy-.5)*vec2(30.,20.);
  float len=(.10+.35*uEnergy+2.4*uKick*.5+3.*uDrop)*gain;mat2 R=rot(uSpin*.15);a=R*q*1.4/z;b=R*q*1.4/(z+len);
  float m=h11(float(i)+77.);w=.022*(.45+m*m*1.3)/z;col=mix(starTint(m),hot(h.x),.30)*(.7+2.4*m*m)*smoothstep(D,D*.6,z)*gain/(1.+3.*length(a-b));}

void galaxyStar(int i){                                           // density waves: nested tilted orbits, flat rotation curve
  vec2 h=h22(vec2(i,1.)),g=h22(vec2(i,2.));bool gas=i<2000;float r=.10-(gas?.70:.80)*log(1.-h.x*.982);                  // exponential disc
  float th=h.y*TAU+uFlow*.16/(r+.12),ph=2.35*log(r+.14)-uFlow*.045;vec2 q=vec2(cos(th),.66*sin(th))*r;q=rot(ph)*q;
  float up=(g.x+g.y-1.)*(.04+.20*exp(-r*5.))*(gas?.4:1.);vec3 ro,ta;galaxyCam(ro,ta);vec3 x=vec3(q.x,up,q.y);float z;a=proj3(x,ro,ta,1.6,.25,z);b=a;if(z<.1){hide();return;}
  if(gas){bool hii=g.x>.86;w=(hii?.045:.10)*(.6+g.y)*2.6/z;col=(hii?vec3(1.6,.20,.50)*.10:mix(vec3(1.2,.70,.35),mix(vec3(.20,.38,1.5),vec3(.55,.25,1.3),g.y),smoothstep(.12,.75,r))*.013)*(.7+.6*uBass)*(.25+.75*smoothstep(.1,.7,r));}
  else{w=.0052*(.5+g.x)/z*2.;col=mix(vec3(1.4,.95,.55),starTint(.45+.55*g.y),smoothstep(.1,.7,r))*(.07+.85*pow(g.x,14.))*(.16+.84*smoothstep(.12,.85,r))*(1.+1.5*uBeat*step(.9,g.y));}}

void spark(int i){                                                // shells with drag and gravity, drawn again in the water
  bool m=i>=12000;i=i%12000;int s=i/1200;i=i%1200;vec2 o;float u,id,hue;shell(s,o,u,id,hue);
  if(u<.18){if(i>60){hide();return;}float t=u/.18-float(i)*.006;if(t<0.){hide();return;}float e=1.-(1.-t)*(1.-t);a=b=vec2(o.x+.012*sin(t*30.+float(i)),mix(-.72,o.y,e))+(h22(vec2(i,s))-.5)*.02*float(i)/60.;w=.0045;col=vec3(1.5,.8,.35)*(1.-float(i)/60.);}
  else{float t=(u-.18)*3.0;vec2 h=h22(vec2(i,id+float(s)*17.)),g=h22(vec2(i+4000,id));float z=h.x*2.-1.,an=h.y*TAU;vec3 d=vec3(sqrt(1.-z*z)*vec2(cos(an),sin(an)),z);
    float kind=h11(id*3.1+float(s));if(kind<.25)d=normalize(vec3(d.x,d.y*.18,d.z));                          // some shells are rings
    float v=(kind>.7?(g.x<.4?.55:1.):.86+.28*g.x)*1.55,k=1.9;float t1=max(t-.05-.05*t,0.);
    #define AT(T) (d.xy*v*(1.-exp(-k*T))/k+vec2(0.,-.42*(T-(1.-exp(-k*T))/k)))
    a=o+AT(t);b=o+AT(t1);w=.0042*(1.3-.25*t);float life=1.9+.9*g.y;float f=smoothstep(life,life*.35,t);f*=t>life*.55?.25+.75*step(.5,h11(float(i)+floor(uTime*22.))):1.;
    col=mix(vec3(1.7,1.5,1.2),palL(int(hue*7.99),g.x<.75?.36:.68)*1.5,smoothstep(.0,.35,t))*f*(.75*exp(-t*.9)+.22);}
  if(a.y<-.72){hide();return;}
  if(m){a.y=-1.44-a.y;b.y=-1.44-b.y;float r=.022*sin(a.y*95.+uTime*3.);a.x+=r;b.x+=r;w*=1.7;col*=.22;}}

float glass(vec2 q){float h=0.,A=.085;for(int k=0;k<4;k++){float f=float(k);q=rot(1.13)*q*1.36+vec2(uFlow*.17,-uFlow*.13);h+=A*sin(q.x*1.9+1.3*sin(q.y*1.4+f+uFlow*.22));A*=.60;}return h;}
vec2 land(vec2 q,float ior){float e=.012,c=glass(q);vec3 n=normalize(vec3(c-glass(q+vec2(e,0)),c-glass(q+vec2(0,e)),e));vec3 d=refract(vec3(0,0,-1),n,ior);return q+d.xy/max(-d.z,.05)*1.55;}
// Beam tracing: a grid of glass patches, each refracted by Snell's law at 18 wavelengths.
// Light through a patch is conserved, so brightness = patch area / area it lands on.
void caustic(int i,vec2 k){const int GX=112,GY=64;int l=i/(GX*GY);i%=GX*GY;vec2 S=vec2(F.res.x/F.res.y*2.5,2.5)/vec2(GX,GY),g=vec2(i%GX,i/GX)-.5*vec2(GX,GY);
  float t=(float(l)+.5)/18.,um=mix(.68,.40,t),ior=1.17+.105/(um*um)*(1.+.6*uKick);
  vec2 m=(g+.5)*S,X=land(m+vec2(S.x*.5,0),ior)-land(m-vec2(S.x*.5,0),ior),Y=land(m+vec2(0,S.y*.5),ior)-land(m-vec2(0,S.y*.5),ior);
  float gain=S.x*S.y/max(abs(X.x*Y.y-X.y*Y.x),S.x*S.y*.035);uv=land((g+k)*S,ior);
  vec3 s=clamp(1.5-abs(4.*t-vec3(1.,2.,3.)),0.,1.);s.r+=.45*smoothstep(.88,1.,t);vCol=vec4(s*max(gain-.30,0.)*.034*(1.+.8*uKick),1e4);vSeg=vec4(uv,uv);}

void facetLight(int i){                                           // lamp -> facet -> wall
  bool beam=i>=3872;i=i%3872;int k=i%4,j=i/4,iy=j%22-11,ix=j/22;float lc=(float(iy)+.5)/22.*PI,nn=max(4.,floor(cos(lc)*44.));if(float(ix)>=nn){hide();return;}
  vec3 at,n=facet(float(ix)-floor(nn*.5),float(iy),nn,at),lp=lamp(k),x=BALL+at*BALLR,I=normalize(x-lp);if(dot(I,at)>-.05||dot(I,n)>-.05){hide();return;}
  vec3 r=reflect(I,n),t3=(sign(r)*ROOM-x)/r;float t=min(t3.x,min(t3.y,t3.z));vec3 q=x+r*t;if(q.z>2.7){hide();return;}
  a=ballProj(q);bool behind=length(a-BALL.xy)<BALLR*1.02&&q.z<0.;vec3 wn=t==t3.x?vec3(1,0,0):t==t3.y?vec3(0,1,0):vec3(0,0,1);float lit=(.3+.7*abs(dot(r,wn)))*lampLevel(k);
  if(beam){if(h11(float(j)+.5)>.13||behind){hide();return;}b=ballProj(x);w=.007;col=lampCol(k)*lit*.07;}
  else{if(behind){hide();return;}b=a;w=.042*3.2/(3.2-q.z)*(.8+.25*t*.3);col=lampCol(k)*lit*.75;}}

void ember(int i){float f=float(i);vec2 h=h22(vec2(i,5));float life=1.6+1.8*h.y,T=uTime/life+h.x,t=fract(T)*life;vec2 g=h22(vec2(i,floor(T)));
  #define EM(t) vec2((g.x-.5)*F.res.x/F.res.y*1.25+.10*sin(t*3.1+f)+.16*(g.y-.5)*t*t,-.60+t*(.55+.45*g.y)-.05*t*t)
  a=EM(t);b=EM(max(t-.035,0.));w=.0032*(.6+h.y);float c=1.-t/life;col=vec3(3.,.95*c+.15,.25*c*c)*c*(.35+1.1*uKick+.5*uEnergy);}

void bohm(int i){ivec2 id=ivec2(i%256,i/256);vec4 x=texelFetch(uPPos,id,0),v=texelFetch(uPVel,id,0);if(x.w<.5){hide();return;}
  float age=max(uTime-v.w,0.),k=exp(-age*age*22.),k2=exp(-(age-.035)*(age-.035)*22.);if(age<.035)k2=1.;vec3 c=vec3(QG)*.5,ro,ta;qCam(ro,ta);float z,z2,h=h11(float(i)+.5);          // on a measurement the whole cloud collapses to one place
  a=proj3((x.xyz+v.xyz*k-c)*QS,ro,ta,2.0,0.,z);b=proj3((x.xyz+v.xyz*k2-c)*QS,ro,ta,2.0,0.,z2);if(z<.2){hide();return;}float ph=fract(x.w);
  w=.0050*(.45+.9*h*h)*3.7/z;col=qCol(.35+.6*h,TAU*ph)*(.06+.42*pow(.5+.5*cos(TAU*ph),6.))*(.55+1.0*uKick)+mix(LC[1],vec3(1.3,1.1,.9),h)*k*.075;col*=step(h,.55+.45*uQ)/(1.+5.*length(a-b));}

void main(){
  int i=VERTEX_ID/6,c=VERTEX_ID%6;a=b=vec2(0);w=0.;col=vec3(0);
  if(kScene==4)bodies(i);else if(kScene==51)bohm(i);else if(kScene==15)starflight(i,1.);else if(kScene==13||kScene==14)starflight(i,.55);else if(kScene==25)galaxyStar(i);
  else if(kScene==26)spark(i);else if(kScene==24)facetLight(i);else if(kScene==10)ember(i);else hide();
  vec2 k=vec2(c==1||c==2||c==4?1.:-1.,c==2||c==4||c==5?1.:-1.);
  if(kScene==19){caustic(i,k*.5+.5);gl_Position=vec4(uv/vec2(F.res.x/F.res.y,1.),0.,1.);return;}
  float px=1.4/F.res.y;if(w<px&&w>0.){col*=(w*w)/(px*px);w=px;}                                                // below a pixel: keep the energy, not the size
  vec2 d=a-b;float L=length(d);d=L>1e-5?d/L:vec2(1,0);vec2 n=vec2(-d.y,d.x);float X=w*2.5;
  uv=(k.x>0.?a:b)+d*k.x*X+n*k.y*X;vSeg=vec4(a,b);vCol=vec4(col,w);
  vec2 q=uv/vec2(F.res.x/F.res.y,1.);gl_Position=w>0.?vec4(q,0.,1.):vec4(3.,3.,0.,1.);}
