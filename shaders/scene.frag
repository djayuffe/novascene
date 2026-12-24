// The 53 chapters. Compiled once per chapter with kScene constant, so every
// branch on kScene folds away and each program carries only its own effect.
TEX(2) uniform sampler2DArray uLogo;
TEX(3) uniform sampler2D uHist;     // 64 bands x 64 frames of spectrum, row = age

TEX(4) uniform sampler2D uSim;      // dye, heat or wave height of the running simulation
float PX;                           // one pixel in p units

// ================= shared 3D toolkit =================
void look3(vec3 ro,vec3 ta,vec2 p,float fl,out vec3 rd){
  vec3 r,u,f;basis(ro,ta,r,u,f);  p=rot(F.camP.w)*p;rd=normalize(r*p.x+u*p.y+f*(fl+.12*uKick));}
float sphereHit(vec3 ro,vec3 rd,vec3 c,float r){vec3 o=ro-c;float b=dot(o,rd),h=b*b-dot(o,o)+r*r;return h<0.?-1.:-b-sqrt(h);}

float stars(vec2 p,float n,float dens){vec2 g=p*n,i=floor(g),h=h22(i+17.);vec2 d=fract(g)-.2-.6*h;
  float tw=.6+.4*sin(uTime*(1.+3.*h.x)+h.y*40.);return step(1.-dens,h21(i))*tw*glow(length(d),.035)*smoothstep(.5,.1,length(d));}

// Studio lighting: soft boxes and a horizon band, so chrome has something to reflect.
vec3 backdrop(vec3 d){return mix(pal(.05)*.30,pal(.0)*.55,smoothstep(-.6,.8,d.y))*.55+hot(.1)*.45*exp(-abs(d.y+.05)*9.);}
vec3 env(vec3 d){
  vec3 c=mix(pal(.05)*.35,pal(.0)*.7,smoothstep(-.6,.8,d.y));
  c+=hot(.1)*1.3*exp(-abs(d.y+.05)*14.);
  float a=atan(d.z,d.x)+uSpin*.6;
  float strip=smoothstep(.93,.99,cos(a*3.))*smoothstep(-.2,.1,d.y)*smoothstep(.9,.5,d.y);
  c+=vec3(1.,.97,.92)*strip*2.6*(1.+.8*uKick);
  c+=vec3(1.4,1.3,1.2)*smoothstep(.90,.96,d.y);
  return c;}

// Thin-film interference: the colours of oil and soap, by view angle and thickness.
vec3 film(float c,float th){float q=sqrt(max(1.-(1.-c*c)/1.9,0.));return .5+.5*cos(TAU*th*q*vec3(1.,1.22,1.48)+vec3(0.,.4,.9));}

vec3 bodyRay(vec2 p){return normalize(F.camR.xyz*p.x+F.camU.xyz*p.y+F.camF.xyz*F.camF.w);}

// ---- signed distance field of the active chapter ----
float gyroid(vec3 p,float s,float th){p*=s;return (abs(dot(sin(p),cos(p.zxy)))-th)/(s*1.45);}
float mapBulb(vec3 p,out float trap){
  vec3 z=p;float dr=1.,r=0.;trap=1e3;float pw=7.+1.2*sin(uTime*.13)+.5*uBass;
  for(int i=0;i<7;i++){r=length(z);if(r>1.8)break;
    float th=acos(clamp(z.y/max(r,1e-5),-1.,1.))*pw+uFlow*.12,ph=atan(z.z,z.x)*pw;
    dr=pow(r,pw-1.)*pw*dr+1.;
    z=pow(r,pw)*vec3(sin(th)*cos(ph),cos(th),sin(th)*sin(ph))+p;trap=min(trap,dot(z,z));}
  return .5*log(max(r,1e-4))*r/dr;}
float ico(vec3 p,float r){
  const float G=1.6180339887;vec3 q=abs(p);
  float d=dot(q,vec3(.57735));
  vec3 n=normalize(vec3(0.,1./G,G));
  d=max(d,max(dot(q,n.xyz),max(dot(q,n.yzx),dot(q,n.zxy))));return d-r;}
float matId;   // material written by map()
float map(vec3 p){
  matId=0.;
  if(kScene==2){                                   // metaballs over a mirror floor
    float S=1e-5;for(int i=0;i<8;i++){float f=float(i);                       // isosurface of sum r^2/d^2 = 1
      vec3 c=p-vec3(sin(uFlow*(.5+f*.07)+f*2.1),.55*sin(uFlow*(.43+f*.09)+f*1.3),cos(uFlow*(.39+f*.05)+f*2.7))*vec3(1.35,1.05,1.15)*(1.+.25*uKick);
      float r=.33+.08*sin(f*1.9)+.12*spec(i*4);S+=r*r/max(dot(c,c),1e-4);}
    float d=(1./sqrt(S)-1.)*.34;
    float g=p.y+1.45;if(g<d){matId=1.;d=g;}return d;}
  if(kScene==5){float tr;float d=mapBulb(p,tr);matId=tr;return d;}
  if(kScene==7){                                   // interlocked chrome rings
    vec3 q=p;q.xz*=rot(uSpin*.5);float d=1e3;
    for(int i=0;i<4;i++){q.xy*=rot(uFlow*.21+.6);q.yz*=rot(.9);
      float R=1.45-.28*float(i);vec2 k=vec2(length(q.xz)-R,q.y);
      float a=atan(q.z,q.x);d=min(d,max(length(k)-.10,-(abs(fract(a*12./TAU+.5)-.5)*R*.52-.015)));}
    float s=length(p)-.30-.10*uKick;if(s<d){d=s;matId=2.;}
    float g=p.y+1.75;if(g<d){matId=1.;d=g;}return d;}
  if(kScene==17){                                  // icosahedron and satellites
    vec3 q=p;q.xy*=rot(uFlow*.31);q.xz*=rot(uSpin);
    float d=ico(q,.88+.05*uKick);float cut=ico(q,.80);d=max(d,-cut+.0);
    float e=1e3;{vec3 a=abs(q);const float G=1.6180339887;vec3 n=normalize(vec3(0.,1./G,G));
      vec4 v=vec4(dot(a,vec3(.57735)),dot(a,n.xyz),dot(a,n.yzx),dot(a,n.zxy));
      float m1=max(max(v.x,v.y),max(v.z,v.w));vec4 w=vec4(v.x>=m1?-9.:v.x,v.y>=m1?-9.:v.y,v.z>=m1?-9.:v.z,v.w>=m1?-9.:v.w);
      e=m1-max(max(w.x,w.y),max(w.z,w.w));}
    float frame=max(d,e-.085);float core=ico(q,.42+.10*uKick+.12*uLow);
    d=frame;if(core<d){d=core;matId=2.;}
    for(int i=0;i<3;i++){float a=uFlow*.8+float(i)*TAU/3.;float s=length(p-vec3(cos(a)*1.6,.35*sin(a*2.),sin(a)*1.6))-.13;if(s<d){d=s;matId=3.;}}
    return d;}
  if(kScene==23){                                  // trefoil torus knot
    p.xy*=rot(uFlow*.17);p.xz*=rot(uSpin*.7);
    float a=atan(p.z,p.x);vec2 k=vec2(length(p.xz)-1.05,p.y);
    k*=rot(a*1.5);k.x=abs(k.x)-.36;
    return (length(k)-.175-.004*sin(a*36.+uKickFlow*5.)-.04*uBass)*.62;}
  if(kScene==33){                                  // gyroid cavern
    float d=gyroid(p,1.55,.28);d+=.07*(vnoise(p*5.)-.5);
    vec2 path=p.xy-vec2(.6*sin(p.z*.35),.45*cos(p.z*.27));
    d=-smin(-d,length(path)-.80,.45);return d*.75;}
  return 1e3;}
vec3 normal(vec3 p,float e){vec2 k=vec2(1,-1);
  return normalize(k.xyy*map(p+k.xyy*e)+k.yyx*map(p+k.yyx*e)+k.yxy*map(p+k.yxy*e)+k.xxx*map(p+k.xxx*e));}
float march(vec3 ro,vec3 rd,float mx,int n){float t=.02;
  for(int i=0;i<n;i++){float d=map(ro+rd*t);if(d<.0008*t+.0003)return t;t+=d;if(t>mx)break;}return -1.;}
float shadow(vec3 ro,vec3 rd,float mx){float r=1.,t=.04;
  for(int i=0;i<18;i++){float d=map(ro+rd*t);r=min(r,9.*d/t);if(r<.01||t>mx)break;t+=clamp(d,.03,.4);}return sat(r);}
float ao(vec3 p,vec3 n){float o=0.,s=1.;for(int i=1;i<5;i++){float h=.07*float(i);o+=(h-map(p+n*h))*s;s*=.7;}return sat(1.-1.7*o);}

// March, shade as chrome or lacquer, with one real reflection bounce.
vec3 solid(vec3 ro,vec3 rd,float mx,vec3 bg,float metal){
  float t=march(ro,rd,mx,int(56.+50.*uQ));if(t<0.)return bg;
  vec3 x=ro+rd*t;map(x);float m=matId;vec3 n=normal(x,.0015+.0004*t),L=normalize(vec3(.6,.8,-.35));
  if(kScene==2&&m>.5||kScene==7&&m==1.)n=vec3(0,1,0);
  vec3 r=reflect(rd,n);float fr=pow(1.-sat(dot(n,-rd)),5.),a=ao(x,n);
  float df=sat(dot(n,L));if(df>0.)df*=shadow(x+n*.01,L,5.);
  bool floorHit=(kScene==2||kScene==7)&&m==1.;
  vec3 alb=pal(.35+n.y*.12+x.y*.15+uTime*.02);
  if(floorHit){vec2 c=abs(fract(x.xz*.8)-.5);float g=smoothstep(.485,.5,max(c.x,c.y));
    alb=pal(.02)*.4+hot(.2)*g*.7*exp(-length(x.xz)*.25)*(1.+2.*beatPulse());metal=.55;}
  vec3 e=floorHit?backdrop(r)*1.4:env(r);
  if(floorHit||kScene==7||kScene==2){float t2=march(x+n*.02,r,8.,int(24.+20.*uQ));
    if(t2>0.){vec3 y=x+n*.02+r*t2;map(y);float mm=matId;vec3 n2=mm==1.?vec3(0,1,0):normal(y,.004);
      e=pal(.35+n2.y*.12+y.y*.15+uTime*.02)*(.25+.9*sat(dot(n2,L)))*.5+env(reflect(r,n2))*.55*mix(vec3(1),film(sat(-dot(r,n2)),1.6)*1.5,.5);if(mm==2.)e=hot(.7)*(2.+3.*uKick);}}
  vec3 c=alb*(.10+1.2*df)*a*(1.-metal)+e*mix(alb*1.15,vec3(1),.35+.65*fr)*mix(.06+.9*fr,1.,metal)*mix(.45,1.,a);
  if(!floorHit)c*=mix(vec3(1),film(sat(dot(n,-rd)),1.5+.4*sin(x.y*2.+uFlow*.5))*1.7,kScene==17?.35:.55);
  c+=vec3(1.,.96,.9)*pow(sat(dot(r,L)),90.)*3.*df;
  if((kScene==7||kScene==17)&&m==2.)c=hot(.6+n.y*.1)*(1.2+3.*uKick+.6*pow(sat(dot(n,-rd)),2.));
  if(kScene==17&&m==3.)c+=hot(.1)*.5;
  return mix(bg,c,floorHit?exp(-.05*t*t):exp(-.004*t*t));}

// ================= chapters =================
vec3 cardAt(vec2 q,float layer,float ca){
  vec2 u=vec2(q.x*.5+.5,.5-q.y*.5);
  return vec3(texture(uLogo,vec3(u+vec2(ca,0),layer)).r,texture(uLogo,vec3(u,layer)).g,texture(uLogo,vec3(u-vec2(ca,0),layer)).b);}
vec3 plasmaField(vec2 p){
  vec2 q=p;for(int i=1;i<5;i++){float f=float(i);q+=.42/f*vec2(sin(f*1.7*q.y+uFlow*.55+f),cos(f*1.6*q.x-uFlow*.47+f*2.));}
  float v=.5+.25*sin(q.x*2.6+uFlow*.4)+.25*sin(q.y*3.1+q.x);float e=length(vec2(dFdx(v),dFdy(v)))/PX;
  return pal(v+uTime*.02)*(.35+.65*v)+hot(v)*pow(sat(1.-abs(fract(v*6.)-.5)*3.),4.)*.35+vec3(1.,.95,.9)*pow(sat(1.-e*.45),8.)*.25*uHigh;}
vec3 plasma(vec2 p){
  vec3 bg=plasmaField(p);float hold=1.-smoothstep(.88,1.,uLocal);vec3 c=bg*mix(1.,.22,hold);
  if(F.logo.z>.5){
    float n=max(F.logo.x,1.),f=min(uLocal/.9,.99999)*n,L=floor(f),ph=fract(f);
    float asp=F.res.x/F.res.y,h=min(1.,asp/F.logo.y);           // letterbox, never crop
    float z=(1.05-.05*ph)*(1.+.05*uKick+.10*exp(-ph*9.));
    vec2 q=p/(vec2(F.logo.y,1.)*h*z);
    float edge=smoothstep(1.,.985,max(abs(q.x),abs(q.y)));
    float ca=.0015+.010*uKick+.02*exp(-ph*10.);
    float k=mod(L,5.),a=smoothstep(.72,1.,ph),m;                 // hand-over to the next card
    if(k<1.)m=step(fract(q.y*9.),a);
    else if(k<2.)m=smoothstep(-.1,.1,a*1.7-length(p));
    else if(k<3.)m=step(h21(floor(q*vec2(24,14))),a);
    else if(k<4.)m=smoothstep(-.05,.05,a*4.4-2.2-(q.x+q.y));
    else {q.x+=(h11(floor(q.y*26.)+L)-.5)*a*.7*(1.-a);m=step(.5,a);}
    vec3 A=cardAt(q,L,ca),B=cardAt(q,min(L+1.,n-1.),ca);
    vec3 k3=mix(A,B,m);k3*=k3;                                   // cards are sRGB-ish: lift into linear light
    float sweep=exp(-60.*pow(q.x+q.y*.35-(ph*4.-2.),2.));
    c=mix(c,k3*(1.35+.5*exp(-ph*8.))+k3*sweep*2.2,edge*hold);
  }else{
    vec2 q=p*(1.-.06*uKick);float s=.86,a=label(q,2,s,PX);
    float ex=0.;for(int i=1;i<9;i++)ex=max(ex,label(q+vec2(.012,.014)*float(i),2,s,PX)*(1.-float(i)*.09));
    c*=1.-.45*hold;c=mix(c,LA[look(0)]*.6*ex,step(.05,ex)*hold);
    vec3 chrome=mix(hot(.1),vec3(1.2),smoothstep(-.4,.4,sin(q.y*9.+uTime)))*(1.+2.*exp(-40.*pow(q.x-mod(uTime*1.4,5.)+2.5,2.)));
    c=mix(c,chrome,a*hold);}
  return c*smoothstep(0.,.06,uLocal);}

vec3 tunnel(vec2 p){
  vec2 c=vec2(sin(uFlow*.5),cos(uFlow*.37))*.28;vec2 q=rot(uSpin*.4)*(p-c);
  float r=pow(pow(abs(q.x),5.)+pow(abs(q.y),5.),.2);r=mix(length(q),r,.5+.5*sin(uTime*.21));
  float z=.55/max(r,.012);q+=.16*vec2(sin(z*.5+uFlow),cos(z*.4+uFlow*.8))*sat(z*.12);
  float a=atan(q.y,q.x)/TAU+.03*z*sin(uTime*.2);
  vec2 g=vec2(a*16.,z*2.2+uFlow*4.+uKickFlow*2.);vec2 id=vec2(mod(floor(g.x),16.),floor(g.y)),f=abs(fract(g)-.5);
  float w=sat(max(z*PX*4.,.02));float panel=1.-smoothstep(.40-w,.40,max(f.x,f.y));
  float lv=spec(int(id.x<8.?id.x:15.-id.x)*6+int(h21(id)*6.));
  float lit=smoothstep(.55,1.,h21(id+3.)+lv*.9);
  vec2 sg=abs(fract(g*vec2(3.,4.))-.5);float tread=1.-.55*smoothstep(.36,.44,max(sg.x,sg.y))*sat(1.-w*4.);
  vec3 col=pal(id.y*.045+h21(id)*.2)*panel*tread*(.05+.12*h21(id*1.7)+1.9*lit*lit);
    float ring=exp(-pow(fract(g.y*.125)-.5,2.)*240.);col+=hot(.1)*ring*(1.2+2.5*uKick);
  col+=pal(.36)*(1.-panel)*.10*exp(-z*.2);col*=exp(-z*.13)*smoothstep(0.,.35,r+.05)*(1.-.62*smoothstep(.45,1.5,r));
  for(int i=0;i<3;i++){float f=float(i);vec2 g2=vec2(a*(24.+8.*f),z*(.8+.3*f)+uFlow*(5.+2.*f)+f*7.);vec2 i2=floor(g2),h=h22(vec2(mod(i2.x,24.+8.*f),i2.y)+f*9.);vec2 d=(fract(g2)-.2-.6*h)*vec2(1.,.35);col+=hot(h.x)*step(.80,h.y)*glow(length(d),.05)*smoothstep(.3,.05,length(d))*exp(-z*.10)*smoothstep(.05,.3,r)*1.3;}
  return col+hot(.4)*glow(length(p-c),.10+.06*uKick)*(1.+uEnergy);}

float towerH(vec2 i){vec2 m=mod(i,vec2(6.,7.));if(m.x<2.||m.y<1.)return 0.;float h=h21(i*1.7+3.);return 1.+6.5*h*h*h+2.2*step(.72,h21(floor(i/vec2(6.,7.))+9.));}
float city(vec3 ro,vec3 rd,int N,out vec3 n,out vec2 id,out float H){
  vec2 i=floor(ro.xz),s=sign(rd.xz),dd=1./max(abs(rd.xz),1e-4),sd=(s*(i-ro.xz)+s*.5+.5)*dd,m=vec2(0);float t=0.;n=vec3(0,1,0);H=0.;id=i;
  for(int k=0;k<N;k++){H=towerH(i);id=i;if(k>0&&ro.y+rd.y*t<H){n=vec3(m.x,0.,m.y);return t;}
    float tn=min(sd.x,sd.y);if(rd.y<0.&&ro.y+rd.y*tn<H){n=vec3(0,1,0);return (H-ro.y)/rd.y;}
    t=tn;if(sd.x<sd.y){sd.x+=dd.x;i.x+=s.x;m=vec2(-s.x,0);}else{sd.y+=dd.y;i.y+=s.y;m=vec2(0,-s.y);}}
  return -1.;}
vec3 citySky(vec3 d){float y=d.y;vec3 c=mix(LB[0]*.55,vec3(.012,.012,.06),smoothstep(-.02,.45,y))+LB[1]*.20*exp(-abs(y)*7.);
  float m=length(d.xy/max(d.z,.05)-vec2(.0,.42));c+=step(0.,d.z)*(mix(LC[0],vec3(1.2),.4)*(smoothstep(.205,.2,m)*(.75+.35*noise(d.xy/max(d.z,.05)*16.))+.25*exp(-max(m-.2,0.)*7.)));return c;}
vec3 cityLit(vec3 x,vec3 n,vec2 id,float H,float t){
  float h=h21(id+41.);vec3 neon=h<.34?LB[0]:h<.67?LB[1]:LC[7];
  if(H<=0.){vec2 r=vec2(mod(x.x,6.),x.z);float w=t*PX*2.;vec3 c=vec3(.010,.012,.022);
    for(int k=0;k<4;k++){float f=float(k),dir=k<2?1.:-1.;float z=r.y*.35-dir*uFlow*(1.5+.35*f)+f*.37;float d=length(vec2((r.x-(.35+.43*f))*1.,(fract(z)-.5)/.35*.35));
      c+=step(.35,h21(vec2(floor(z),f)))*(k<2?vec3(2.4,.18,.10):vec3(1.9,1.8,1.5))*glow(d,.030+w)*smoothstep(.45,.1,d);}
    return c+vec3(.5,.45,.3)*step(r.x,2.)*smoothstep(.02+w,.01,abs(r.x-1.))*step(.5,fract(r.y));}
  if(n.y>.5){vec2 e=abs(fract(x.xz)-.5);return neon*smoothstep(.46-t*PX,.49,max(e.x,e.y))*(1.2+2.*uKick)+vec3(.01);}
  float u=dot(x.xz,abs(n.zx));vec2 g=vec2(u*5.,x.y*6.),f=abs(fract(g)-.5);float far=sat(t*PX*9.);
  float q=h21(floor(g)+id*13.),on=step(.52,q);float win=smoothstep(.36,.28,f.x)*smoothstep(.38,.30,f.y);
  vec3 wc=mix(vec3(1.5,.95,.45),q>.86?LB[1]*1.6:vec3(1.1,1.2,1.4),step(.72,q));vec3 c=(vec3(.014,.014,.030)+LB[0]*.035*exp(-x.y*.5))+wc*mix(on*win,.17,far)*(.45+.35*h);
  float ed=abs(fract(u)-.5);c+=neon*smoothstep(.470-t*PX,.49,ed)*step(.5,h)*(.8+1.5*spec(int(h*50.)));                       // corner tubes ride the bands
  c+=neon*exp(-abs(x.y-H)*22.)*1.6*(1.+uKick);float eq=step(x.y/H,specAt(h*.8));c+=neon*eq*step(.80,h21(id+77.))*smoothstep(.36,.28,f.y)*.9;return c;}
vec3 voxel(vec2 p){                                               // neon canyon over a wet street
  vec3 ro=vec3(1.+.35*sin(uFlow*.31),1.55+.75*sin(uFlow*.17),uFlow*2.6),rd=normalize(vec3(p.x,p.y+.10,1.25));rd.xy*=rot(.10*sin(uFlow*.31));rd.xz*=rot(.07*cos(uFlow*.23));
  vec3 n;vec2 id;float H;float t=city(ro,rd,int(46.+30.*uQ),n,id,H);vec3 sky=citySky(rd);if(t<0.)return sky;vec3 x=ro+rd*t,c=cityLit(x,n,id,H,t);
  if(H<=0.){float rough=fbm(x.xz*2.3,3);vec3 r=reflect(rd,normalize(vec3((noise(x.xz*7.+uFlow)-.5)*.05,1.,(noise(x.xz*7.+31.)-.5)*.05)));vec3 n2;vec2 i2;float H2;float t2=city(x+vec3(0,.003,0),r,int(18.+18.*uQ),n2,i2,H2);
    vec3 e=t2<0.?citySky(r):mix(citySky(vec3(r.x,.02,r.z)),cityLit(x+r*t2,n2,i2,H2,t+t2),exp(-t2*.05));c+=e*(.22+.75*pow(1.-sat(-rd.y),4.))*smoothstep(.25,.6,rough+.18);}
  return mix(citySky(normalize(vec3(rd.x,max(rd.y,.02),rd.z))),c,exp(-t*t*.0016));}

vec3 particles(vec2 p){                                          // backdrop; the 65536 bodies are drawn by points.vert
  vec3 d=bodyRay(p);return pal(.0)*.10+hot(.2)*.05*exp(-1.6*length(p))+pal(.36)*.10*pow(fbm(d.xy*2.+d.z+3.,4),2.)+stars(p,18.,.08)*.6;}

vec3 fractal(vec2 p){
  float R=2.55-.25*uDrop+.15*sin(uFlow*.2);vec3 ro=vec3(sin(uSpin*.7)*R,.55*sin(uFlow*.13),cos(uSpin*.7)*R),rd;look3(ro,vec3(0),p,1.75,rd);
  vec3 bg=pal(.02)*.35*(1.-.4*length(p))+stars(p,18.,.12);float t=1.,g=0.;bool hit=false;
  float b=dot(ro,rd),h=b*b-dot(ro,ro)+1.7;if(h<0.)return bg;t=max(-b-sqrt(h),.02);float te=-b+sqrt(h);
  int N=int(40.+45.*uQ);float d=0.;for(int i=0;i<N;i++){d=map(ro+rd*t);g+=exp(-d*28.);if(d<.0011*t){hit=true;break;}t+=d;if(t>te)break;}
  vec3 c=bg;
  if(hit){vec3 x=ro+rd*t;float tr=matId;vec3 n=normal(x,.0012*t),L=normalize(vec3(sin(uTime*.3),.8,cos(uTime*.3)));
    float df=sat(dot(n,L));if(df>0.)df*=shadow(x+n*.004,L,2.);float a=ao(x,n);
    vec3 al=pal(.28+sqrt(tr)*.55+uTime*.015);float fr=pow(1.-sat(dot(n,-rd)),4.);
    al=mix(al,hot(sqrt(tr)*1.3+n.y*.2),.45);c=al*al*(.20*a+2.1*df)+pal(.7)*.30*sat(-n.y*.5+.5)*a+(kScene==5?LC[2]:LC[0])*1.5*a*pow(sat(dot(n,normalize(vec3(-L.x-.4,-.55,-L.z)))),1.5)+env(reflect(rd,n))*(.08+.7*fr)*a;c*=mix(vec3(1),film(sat(dot(n,-rd)),1.4)*1.6,.35);c+=hot(.9)*pow(sat(1.-tr*1.5),5.)*(1.5+4.*uKick);}
  return c+hot(.25)*g*.013*(1.+2.*uKick);}

float mount(float x,float s){return .16*fbm(vec2(x*1.6+s,s),4)+.10*abs(sin(x*2.1+s))*smoothstep(.15,1.1,abs(x));}
vec3 gridScene(vec2 p){
  p=rot(.05*sin(uFlow*.2))*p;float hz=-.08;vec3 c;
  vec2 s=p-vec2(0.,.30);float r=length(s),R=.50+.03*uKick;
  c=mix(pal(.33)*.55,pal(.0)*.55,smoothstep(-.1,.9,p.y))+stars(p,20.,.14)*smoothstep(.0,.6,p.y);
  float cut=smoothstep(-.02,.02,sin((s.y-uTime*.05)*46.)+.95-1.9*smoothstep(.25,-.5,s.y));
  float disc=smoothstep(PX,-PX,r-R)*cut;c=mix(c,mix(LB[0],LC[0],smoothstep(-.4,.45,s.y))*1.9,disc);
  c+=LB[0]*.55*exp(-max(r-R,0.)*4.5)*(1.+uBass);
  for(int i=0;i<2;i++){float f=float(i),x=p.x+uFlow*.015*(1.+f),m=hz+mount(x,3.+f*7.)*(1.25-.45*f);
    c=mix(c,pal(.02)*(.12+.10*f),smoothstep(PX,-PX,p.y-m));c+=hot(.1+f*.3)*glow(p.y-m,.0045)*(.9-.4*f);}
  if(p.y<hz){float z=.42/(hz-p.y+.004);vec2 g=vec2(p.x*z*1.6,z*1.6+uFlow*2.4);
    vec2 w=vec2(z*PX*2.4,z*z*PX*5.5);vec2 f=abs(fract(g)-.5);vec2 l=smoothstep(.5-.025-w,.5-w*.2,f)*vec2(1.,sat(1.2-w.y));
    float eq=specAt(sat(abs(p.x*z)*.16));vec3 fl=pal(.0)*.10;
    fl+=hot(.05+z*.02)*max(l.x,l.y)*(1.+2.*beatPulse()*exp(-abs(fract(z*.18-uPhase)-.5)*8.)+2.*eq);
    float ref=exp(-pow(p.x/(.34+.5*(hz-p.y)),2.));float rip=.6+.4*sin(z*9.+uFlow*3.);fl+=LB[0]*ref*rip*.55;
    c=mix(fl,c,exp(-(hz-p.y)*26.)*.8);}
  return c+hot(.1)*exp(-abs(p.y-hz)*28.)*.8;}

vec3 rings(vec2 p){vec3 ro=vec3(sin(uSpin*.6)*4.3,.75+.5*sin(uFlow*.17),cos(uSpin*.6)*4.3)*.76,rd;look3(ro,vec3(0,-.1,0),p,1.65,rd);return solid(ro,rd,16.,backdrop(rd),1.);}
vec3 balls(vec2 p){vec3 ro=vec3(sin(uSpin*.5)*3.9,.75,cos(uSpin*.5)*3.9),rd;look3(ro,vec3(0,-.15,0),p,1.6,rd);return solid(ro,rd,16.,backdrop(rd),.85);}
vec3 icosa(vec2 p){vec3 ro=vec3(sin(uSpin*.4)*3.5,.8*sin(uFlow*.2),cos(uSpin*.4)*3.5)*.84,rd;look3(ro,vec3(0),p,1.7,rd);
  vec3 bg=pal(.02)*.4+hot(.6)*.5*exp(-1.8*length(p))*(.5+uBass);float a=atan(p.y,p.x);bg+=hot(.6)*pow(.5+.5*sin(a*12.+uFlow),6.)*exp(-1.5*length(p))*.25*(1.+2.*uKick);
  return solid(ro,rd,7.,bg,.9);}

vec3 kaleido(vec2 p){
  vec3 c=vec3(0);p*=1.05-.12*uKick;p=rot(uSpin*.5)*p;float r0=length(p),a=atan(p.y,p.x);float n=8.;
  a=abs(mod(a,TAU/n)-PI/n);vec2 q=vec2(cos(a),sin(a))*r0;float w=0.;
  q*=1.4;q-=vec2(.55+.18*sin(uFlow*.3),.12);
  for(int i=0;i<6;i++){float f=float(i);q=abs(q)-vec2(.42+.06*sin(uFlow*.23+f),.22);q=rot(.62+.18*sin(uFlow*.17+f*.7))*q*1.32;
    float d=abs(sin(length(q)*3.2-uFlow*.9+f))/pow(1.32,f+1.)*.32;w=.0035+.0035*specAt(f/6.);
    c+=hot(f*.13+r0*.35-uTime*.04)*glow(d,w)*(.55+.5*uBeat);}
  c+=pal(r0*.6-uTime*.05)*.25;return c*smoothstep(2.1,.3,r0)+hot(.2)*glow(r0,.05)*(1.+3.*uKick);}

vec3 rotozoom(vec2 p){
  vec3 c=vec3(0);for(int i=2;i>=0;i--){float f=float(i);
    float z=(1.6+.9*sin(uFlow*.37+f*.5))*(1.+f*.55)*(1.-.10*uKick);vec2 q=rot(uSpin*1.4+f*.35+.5*sin(uFlow*.2))*(p+.15*f*vec2(sin(uFlow*.3),cos(uFlow*.4)))*z+vec2(uFlow*.35,f*3.);
    vec2 id=floor(q),g=fract(q)-.5;float x=float((int(mod(id.x,16.))^int(mod(id.y,16.))))/16.;
    float px=PX*z;float box=smoothstep(px,-px,max(abs(g.x),abs(g.y))-.46);
    float an=floor(h21(id)*4.)*PI*.5;vec2 gg=rot(an)*g;float tr=smoothstep(px,-px,abs(length(gg+.5)-.5)-.10)+smoothstep(px,-px,abs(length(gg-.5)-.5)-.10);
    vec2 bv=smoothstep(.30,.46,abs(g))*sign(g);float lam=dot(normalize(vec3(rot(-(uSpin*1.4+f*.35+.5*sin(uFlow*.2)))*bv*.9,1.)),normalize(vec3(-.5,.7,.6)));
    vec3 k=pal(x*.7+f*.13+uTime*.03)*(.12+.60*x)*box*(.35+1.1*lam);k+=vec3(1.1)*pow(sat(lam),24.)*box*.55;k+=hot(x)*box*pow(sat(1.-abs(fract((id.x+id.y+g.x+g.y)*.045-uTime*.16)-.5)*9.),3.)*.9;float lv=spec(int(h21(id+5.)*48.));
    k+=hot(x+.2)*sat(tr)*box*(.5+2.2*lv+.6*uKick);
    float cov=i==0?step(.45,h21(id+f)):i==1?step(.3,h21(id+f)):1.;cov*=smoothstep(px,-px,max(abs(g.x),abs(g.y))-.48);
    float sh=i<2?.45:1.;c=mix(c*mix(1.,sh,cov),k*(1.15-.35*f),cov);}
  return c;}

vec3 fire(vec2 p){                                               // black-body glow of the simulated heat, dimmed by its soot
  float hz=-.62;bool m=p.y<hz;vec2 q=uv;if(m){q.y=(2.*hz-p.y)*.5+.5;q.x+=.010*sin(p.y*70.+uTime*4.);}
  vec2 e=1./vec2(textureSize(uSim,0));vec2 d=texture(uSim,rt(q)).rg;float T=d.x,S=d.y;
  vec3 c=vec3(3.4,0,0)*pow(T,1.3)+vec3(0,1.75,0)*pow(T,2.3)+vec3(0,0,.95)*pow(T,4.5);
  float lit=0.;for(int i=1;i<6;i++)lit+=texture(uSim,rt(q-vec2(0,float(i)*.05))).r;                          // smoke lit by the flames under it
  c=c*exp(-S*.7)+vec3(.55,.20,.07)*S*(.05+.30*lit)*(1.-exp(-S*2.));c+=vec3(.05,.010,.003)*(1.-p.y*.4)*(1.+uKick);
  return m?c*.45*exp((p.y-hz)*2.4)+vec3(1.,.3,.06)*.10*exp((p.y-hz)*14.):c;}

vec3 interference(vec2 p){                                       // the simulated surface, as liquid chrome
  vec2 e=1./vec2(textureSize(uSim,0));float h=texture(uSim,rt(uv)).r;
  vec2 g=vec2(texture(uSim,rt(uv+vec2(e.x,0))).r-texture(uSim,rt(uv-vec2(e.x,0))).r,texture(uSim,rt(uv+vec2(0,e.y))).r-texture(uSim,rt(uv-vec2(0,e.y))).r)/(4.*e.y);
  vec3 n=normalize(vec3(-g*.42,1.)),v=normalize(vec3(p*.45,-1.6)),r=reflect(v,n),L=normalize(vec3(.4*sin(uFlow*.4),.6,.7));
  vec3 c=env(r)*mix(pal(.36+h*.7),film(sat(dot(n,-v)),2.1+1.2*h)*1.5,.55)*1.1+pal(.36+h)*.16*sat(.5+h*2.);
  return c+vec3(1.4,1.3,1.2)*pow(sat(dot(r,L)),60.)*2.2;}

const vec3 IV[12]=vec3[12](vec3(0,.5257,.8507),vec3(0,-.5257,.8507),vec3(0,.5257,-.8507),vec3(0,-.5257,-.8507),vec3(.5257,.8507,0),vec3(-.5257,.8507,0),vec3(.5257,-.8507,0),vec3(-.5257,-.8507,0),vec3(.8507,0,.5257),vec3(.8507,0,-.5257),vec3(-.8507,0,.5257),vec3(-.8507,0,-.5257));
vec3 wireIco(vec2 p,float R,mat2 a,mat2 b,vec3 tint){
  vec3 v[12];vec2 s[12];for(int i=0;i<12;i++){vec3 q=IV[i]*R*(1.+.25*spec(i*4));q.xz*=a;q.yz*=b;v[i]=q;s[i]=q.xy*1.7/(3.1-q.z);}
  vec3 c=vec3(0);for(int i=0;i<12;i++){c+=tint*glow(length(p-s[i]),.011)*1.3;
    for(int j=i+1;j<12;j++){if(dot(IV[i],IV[j])<.4)continue;float z=(v[i].z+v[j].z)*.5/R;c+=tint*glow(seg(p,s[i],s[j]),.0045)*(.45+.4*z);}}
  return c;}
vec3 vectorStorm(vec2 p){
  vec3 c=pal(.0)*.10;c+=wireIco(p,1.25+.15*uKick,rot(uFlow*.5),rot(uFlow*.33),hot(.1)*1.5);
  c+=wireIco(p,.62+.25*uLow,rot(-uFlow*.9),rot(uFlow*.7),hot(.55)*1.6);
  for(int i=0;i<7;i++){float f=float(i),a=f*.45+uFlow*(.10+.02*f);vec2 n=vec2(cos(a),sin(a));float d=abs(dot(p,n)-.95-.3*sin(uFlow*.3+f*2.));
    float x=dot(p,vec2(-n.y,n.x));c+=pal(.4+f*.09)*glow(d,.003)*(.3+2.*exp(-pow(fract(x*.4-uFlow*.5+f*.37)-.5,2.)*90.));}
  float asp=F.res.x/F.res.y;float w=p.y-.16*waveAt(p.x/asp*.5+.5)-.0;c+=hot(.8)*glow(w,.005)*(.7+uKick);return c;}

float stringGlow(vec2 p,int s,float h){float a=label(p,s,h,PX);return a+.35*label(p,s,h,.35*h/7.*3.);}
vec3 starfield(vec2 p){                                           // nebula; the stars are real bodies in points.vert
  float r=length(p)+1e-4,an=atan(p.y,p.x);float neb=fbm(vec2(cos(an),sin(an))*2.2+vec2(log(r)*1.6+uFlow*.35,0.),5);
  return pal(.36)*.22*exp(-2.4*r)+pal(.40+neb*.3)*pow(neb,3.)*smoothstep(.02,.9,r)*.9+hot(.6)*glow(r,.02)*(.5+3.*uKick);}

vec3 credits(vec2 p){
  vec3 c=pal(.0)*.18*(1.2-p.y)+hot(.2)*exp(-abs(p.y+.55)*9.)*.25;
  float wob=1.+.03*uKick;vec2 q=(p-vec2(0,.52))/wob;float t=label(q,0,.34,PX),sh=label(q+vec2(.012,.014),0,.34,PX);
  c*=1.-.6*sh;vec3 cop=mix(hot(.0),vec3(1.25),pow(.5+.5*sin(q.y*24.-1.2),2.));cop+=2.5*exp(-90.*pow(q.x-mod(uTime*.9,4.)+2.,2.));c=mix(c,cop*1.2,t);
  c+=hot(.25)*label(p-vec2(0,.27),1,.075,PX)*1.4;
  float f=fract(uLocal*3.)*5.;int k=int(f);float u=fract(f);float inn=smoothstep(0.,.18,u)*smoothstep(1.,.82,u);
  vec2 n=p-vec2((1.-smoothstep(0.,.22,u))*1.6-(smoothstep(.8,1.,u))*1.6,-.08);n.y+=.0;
  float a=label(n,3+k,.24,PX);c=mix(c,vec3(1.35,1.3,1.2),a*inn);c+=hot(.6)*label(n,3+k,.24,.03)*inn*.6;
  float w=.05*sin(p.x*3.2+uTime*2.);float s=uTime*.55;vec2 g=p-vec2(-1.8,-.62+w);int L=int(F.txt.x);float adv=6.*.13/7.;float X=g.x+s;X=mod(X,float(L)*adv);
  float sc=textRow(vec2(X,g.y),0,0,L,.13,PX);c=mix(c,mix(hot(.5),vec3(1.3),smoothstep(-.05,.05,g.y)),sc);
  vec2 r=vec2(X,-(p.y+.84)*1.4-w);c+=hot(.5)*textRow(r,0,0,L,.13,.02)*.28;return c;}

float hgt(vec2 p){float v=0.,a=1.;vec2 q=p;for(int i=0;i<5;i++){float f=float(i);q=rot(1.1)*q*1.32+vec2(uFlow*.21,-uFlow*.17);v+=a*sin(q.x+1.7*sin(q.y*.8+f+uFlow*.35));a*=.62;}return v;}
vec3 fluid(vec2 p){                                               // the advected dye, lit as a glossy layer
  vec2 e=1./vec2(textureSize(uSim,0));vec3 d=texture(uSim,rt(uv)).rgb;const vec3 L=vec3(.33);
  #define D(o) log(1.+dot(texture(uSim,rt(uv+o)).rgb,L)*3.)
  float h=D(vec2(0));vec3 n=normalize(vec3(D(vec2(-e.x*2.,0))-D(vec2(e.x*2.,0)),D(vec2(0,-e.y*2.))-D(vec2(0,e.y*2.)),.16));vec3 v=normalize(vec3(p*.4,-1.5)),l=normalize(vec3(.4,.6,.7)),r=reflect(v,n);
  float cov=1.-exp(-h*3.),cs=sat(dot(n,-v));vec3 c=d*(.30+.85*sat(dot(n,l)))+env(r)*film(cs,1.6+h*.9)*.38*cov+vec3(1.3,1.2,1.1)*pow(sat(dot(r,l)),60.)*1.6*cov;
  return c+pal(.02)*.10;}

vec3 warpScene(vec2 p){
  vec2 q=p*1.25;vec2 a=vec2(fbm(q+uFlow*.10,5),fbm(q+vec2(5.2,1.3)-uFlow*.08,5));
  vec2 b=vec2(fbm(q+3.2*a+vec2(1.7,9.2)+uFlow*.13,4),fbm(q+3.2*a+vec2(8.3,2.8)-uFlow*.11,4));float v=fbm(q+3.*b,5);
  vec3 c=pal(.05+v*.85);c=mix(c,hot(.7),sat(dot(b,b)*.75-.15));c*=.06+1.9*v*v*v;float ridge=1.-abs(2.*fbm(q*1.6+2.5*b,4)-1.);
  float e=length(vec2(dFdx(v),dFdy(v)))/PX;vec3 n=normalize(vec3(-dFdx(v)/PX,-dFdy(v)/PX,2.6));c*=.55+.9*sat(dot(n,normalize(vec3(-.5,.7,.6))));c+=vec3(1.3,1.2,1.05)*pow(sat(dot(n,normalize(vec3(-.35,.5,1.)))),40.)*.16*sat(e);
  return c+hot(.1)*pow(sat(ridge),12.)*(.5+1.6*uKick)+hot(.5)*pow(v,6.)*1.5*uMelody;}

vec3 prism(vec2 p){return pal(.02)*.05+vec3(.012)*(1.-.3*length(p));}   // a dark screen; all light arrives refracted (points.vert)

vec3 lissajous(vec2 p){
  vec3 c=pal(.0)*.10*(1.2-.4*length(p))+stars(p,16.,.08)*.5;int N=int(76.+40.*uQ);mat2 A=rot(uFlow*.31),B=rot(.5+.35*sin(uFlow*.2));
  for(int l=0;l<3;l++){float L=float(l);vec2 q=vec2(0);float zq=0.;vec3 b=vec3(0);
    for(int i=0;i<=N;i++){float x=float(i)/float(N),u=x*TAU;float r=1.42+.10*L+.40*specAt(abs(x*2.-1.));
      vec3 v=vec3(sin(3.*u+uFlow*.23+L*.10),sin(2.*u+L*.06),cos(5.*u+uFlow*.17+L*.14)*.8)*r;v.xz*=A;v.yz*=B;vec2 s=v.xy*1.75/(3.7-v.z);
      if(i>0){float d=seg(p,q,s),z=.5+.35*(v.z+zq)*.5/r;float pu=exp(-90.*pow(fract(x*3.-uFlow*.45+L*.33)-.5,2.));
        b=max(b,hot(x*1.+uTime*.03+L*.22)*(glow(d,.0030+.0045*z)*(.30+1.2*z)+pu*glow(d,.015)*(.7+uKick)));}   // max: joints do not add up
      q=s;zq=v.z;}
    c+=b*(l==0?1.:.55);}
  return c+pal(.36)*.14*exp(-1.6*length(p));}

#define KEPLER(R) (1.35*pow(R,-1.5))
vec3 orbits(vec2 p){
  vec3 ro=vec3(sin(uSpin*.35)*6.2,2.1+.7*sin(uFlow*.13),cos(uSpin*.35)*6.2),rd;look3(ro,vec3(0,-.1,0),p,1.75,rd);
  vec3 c=pal(.0)*.10+stars(rd.xy/(abs(rd.z)+.4)*1.2,22.,.16)+pal(.38)*.22*pow(fbm(rd.xy*3.+4.,4),3.);
  float best=1e3;float tp=-ro.y/rd.y;
  if(tp>0.){vec2 x=(ro+rd*tp).xz;float r=length(x),w=tp*PX*.9;for(int i=0;i<6;i++){float R=1.15+.62*float(i);float a=atan(x.y,x.x)-uFlow*KEPLER(1.15+.62*float(i))-float(i)*1.7;
      c+=hot(float(i)*.13)*smoothstep(w*2.2+.008,.004,abs(r-R))*(.15+.85*pow(.5+.5*cos(a+.35),5.));}}
  float ts=sphereHit(ro,rd,vec3(0),.62+.05*uKick);float gs=length(cross(rd,-ro));c+=vec3(2.1,.95,.28)*(exp(-max(gs-.6,0.)*3.)*.7+glow(max(gs-.6,0.),.10)*.8)*(1.+.7*uKick);
  if(tp>0.){vec2 x=(ro+rd*tp).xz;float r=length(x);vec2 g=vec2((atan(x.y,x.x)/TAU+.5)*150.-uFlow*KEPLER(4.25)*150./TAU,(r-3.95)*9.);vec2 id=floor(g),hh=h22(id+5.);float dd=length((fract(g)-.2-.6*hh)*vec2(r*TAU/150.,.111));   // asteroid belt
    c+=mix(vec3(1.,.8,.6),hot(hh.x),.4)*step(3.95,r)*step(r,4.55)*step(.35,hh.y)*glow(dd,.010+tp*PX*.6)*smoothstep(.06,.0,dd)*.9;}
  {float an=atan(dot(cross(-ro,rd),normalize(cross(ro,vec3(0,1,0)))),dot(rd,vec3(0,1,0))*length(ro));c+=vec3(2.,.8,.2)*pow(fbm(vec2(an*5.,gs*1.5-uFlow*.5),4),2.5)*exp(-max(gs-.6,0.)*2.2)*1.1;}
  if(ts>0.){best=ts;vec3 n=normalize(ro+rd*ts);float v=vnoise(n*5.+uFlow*.4)*.6+vnoise(n*13.-uFlow*.5)*.4;c=vec3(1.9,.62,.10)*(.15+2.2*v*v)*(.45+.6*sat(dot(n,-rd)))+vec3(1.6,.4,.05)*pow(1.-sat(dot(n,-rd)),2.);}
  for(int i=0;i<6;i++){float f=float(i),R=1.15+.62*f,a=uFlow*KEPLER(R)+f*1.7,s=.13+.20*h11(f+3.)+(i==3?.12:0.);vec3 o=vec3(cos(a)*R,0,sin(a)*R);
    float t=sphereHit(ro,rd,o,s);if(t>0.&&t<best){best=t;vec3 n=(ro+rd*t-o)/s;vec3 L=normalize(-o);float df=sat(dot(n,L));
      vec3 al=pal(.3+f*.17+.25*noise(vec2(n.y*7.+f*3.,f))+.08*vnoise(n*6.+f));c=al*(.04+1.7*df)+hot(f*.2)*pow(1.-sat(dot(n,-rd)),3.)*(.15+.8*df);}
    if(i==3){vec3 N=normalize(vec3(.35,1.,.2));float tr=dot(o-ro,N)/dot(rd,N);vec3 x=ro+rd*tr-o;float rr=length(x)/s;if(tr>0.&&tr<best&&rr>1.35&&rr<2.4)c=mix(c,hot(.6)*(.5+.6*noise(vec2(rr*18.,2.)))*.9,.75*smoothstep(1.35,1.45,rr)*smoothstep(2.4,2.3,rr));}}
  return c;}

vec3 datastream(vec2 p){
  vec3 c=vec3(0);for(int l=0;l<4;l++){float f=float(l),s=7.+5.*f;vec2 q=p*s;q.x+=f*13.7+uFlow*.12*(3.-f);float X=floor(q.x),h=h11(X+f*57.);
    float sp=(2.+5.*h)*(1.+.2*f),y=q.y*.72+uTime*sp*.0;vec2 cell=vec2(X,floor(y));
    float head=fract(h*7.+uFlow*(.10+.16*h))*(s*2.4)*1.0-s*.9;float d=(cell.y+head);
    float len=6.+14.*h;float tr=d>=0.?exp(-d/len*3.2):0.;if(tr<.01)continue;
    int ch=1+int(h21(cell+floor(uTime*(1.5+8.*h21(cell))))*58.);vec2 g=vec2(fract(q.x)*7.-1.,(1.-fract(y))*9.-1.);float a=glyph(g,ch,clamp(PX*s*7.,.03,.5));
    float hd=(d<1.?1.:0.)*step(f,1.5);vec3 k=mix(LB[3]*mix(.8,1.3,h21(cell+9.)),vec3(.75,1.6,1.05),hd);float lv=specAt(fract(X*.037+.1));c+=k*a*tr*(1.15-.25*f)*(.45+1.3*lv+hd*(.7+2.*uKick));}
  return c+pal(.05)*.12*(1.-.4*length(p));}

vec3 quantum(vec2 p){
  vec3 ro=vec3(sin(uSpin*.4)*4.1,1.6*sin(uFlow*.15)+.6,cos(uSpin*.4)*4.1)*.80,rd;look3(ro,vec3(0),p,1.7,rd);vec3 S=normalize(vec3(.55,.22,-1.));
  float sd=sat(dot(rd,S));float n=fbm(rd.xy*3.+uFlow*.05,4);vec3 bg=pal(.02)*.4+mix(pal(.36),pal(.70),smoothstep(.3,.7,fbm(rd.xy*2.+9.,3)))*n*n*.55+stars(rd.xy*2.,14.,.18);
  bg+=vec3(2.2,1.2,.45)*(pow(sd,900.)*4.+pow(sd,60.)*.5+pow(sd,10.)*.16)*(1.+uKick);
  float t=march(ro,rd,8.,int(50.+50.*uQ));if(t<0.){float g=1e3,tt=2.;for(int i=0;i<10;i++){g=min(g,map(ro+rd*tt));tt+=.42;}return bg+hot(.2)*exp(-max(g,0.)*9.)*.28*(1.+2.*uKick);}
  vec3 x=ro+rd*t,nn=normal(x,.002),r=reflect(rd,nn);float df=sat(dot(nn,S)),fr=pow(1.-sat(dot(nn,-rd)),3.),a=ao(x,nn);if(df>0.)df*=shadow(x+nn*.02,S,4.);
  float irid=dot(nn,-rd)*1.1+uTime*.05;vec3 c=env(r)*mix(film(sat(dot(nn,-rd)),1.9+.35*sin(x.y*3.+uFlow))*1.9,vec3(1),fr*.4)*a+pal(.4+irid*.3)*df*.7+vec3(2.2,1.3,.5)*pow(sat(dot(r,S)),50.)*2.;
  float band=exp(-pow(fract(atan(x.z,x.x)/TAU*3.+x.y*.4-uFlow*.5)-.5,2.)*160.);return c+hot(.8)*band*(1.+3.*uKick);}

vec3 mirrorBall(vec2 p){                                          // room and ball; every light spot is traced off a facet in points.vert
  vec3 rd=normalize(vec3(p,-3.2)),ro=vec3(0,0,3.2);vec3 t3=(sign(rd)*ROOM-ro)/rd;float t=min(t3.x,min(t3.y,t3.z));vec3 x=ro+rd*t;
  vec2 g=t==t3.x?x.zy:t==t3.y?x.xz:x.xy;vec2 e=abs(fract(g*1.25)-.5);vec3 c=pal(.0)*.12*(1.-.25*smoothstep(.47,.5,max(e.x,e.y)));for(int k=0;k<4;k++){vec3 l=lamp(k)-x;c+=lampCol(k)*lampLevel(k)*.035/(.4+dot(l,l));}
  c*=.35+.65*smoothstep(0.,.6,min(ROOM.x-abs(x.x),min(ROOM.y-abs(x.y),3.2+x.z))+.12*float(t!=t3.z)+.05);
  vec2 q=p-BALL.xy;float r=length(q);if(r<BALLR){vec3 n=vec3(q/BALLR,sqrt(max(1.-r*r/(BALLR*BALLR),0.))),m=n;m.yz*=rot(.32);m.xz*=rot(-uSpin*1.2);
    float la=asin(clamp(m.y,-1.,1.))/PI*22.,iy=floor(la),nn=max(4.,floor(cos((iy+.5)/22.*PI)*44.)),lx=atan(m.z,m.x)/TAU*nn,ix=floor(lx);vec3 at,fn=facet(ix,iy,nn,at),rr=reflect(rd,fn),X=BALL+at*BALLR;
    vec2 E=abs(vec2(fract(lx),fract(la))-.5);float gap=1.-smoothstep(.40,.47,max(E.x,E.y));vec3 k=env(rr)*(.75+.5*h21(vec2(ix,iy)));
    for(int i=0;i<4;i++){float s=sat(dot(rr,normalize(lamp(i)-X)));k+=lampCol(i)*lampLevel(i)*(pow(s,220.)*14.+pow(s,24.)*.8);}
    c=mix(c,mix(vec3(.01),k,gap)*(.25+.75*pow(n.z,.5)),smoothstep(BALLR,BALLR-PX*2.,r));}
  float rod=smoothstep(PX*2.,0.,abs(q.x)-.006)*step(BALLR,q.y);return mix(c,vec3(.35),rod);}

vec3 galaxy(vec2 p){                                               // deep field and bulge; 62000 stars and gas clouds come from points.vert
  vec3 ro,ta,rd;galaxyCam(ro,ta);look3(ro,ta,rot(.25)*p,1.6,rd);float b=length(cross(rd,-ro));
  return stars(p,24.,.22)*.8+stars(p+4.,9.,.10)*1.3+pal(.0)*.04+vec3(1.6,1.05,.55)*(exp(-b*b*60.)*.55+exp(-b*7.)*.16)*(.8+.5*uBass+.5*uKick);}

vec3 fireworks(vec2 p){                                           // sky, skyline and water, lit by the shells that points.vert draws
  vec3 L=vec3(0);bool m=p.y<-.72;vec2 q=m?vec2(p.x+.022*sin(p.y*95.+uTime*3.),-1.44-p.y):p;float cloud=.35+fbm(q*2.2+uTime*.03,4);
  for(int b=0;b<10;b++){vec2 o;float u,id,hue;shell(b,o,u,id,hue);if(u<.18)continue;float t=(u-.18)*3.;float r=length(q-o);vec3 k=palL(int(hue*7.99),.36);
    L+=k*exp(-t*2.6)*(.17*exp(-r*2.2)*cloud)+vec3(1.6,1.4,1.1)*glow(r,.06)*exp(-t*18.)*3.;}
  vec3 c=mix(LA[4]*.55,vec3(.004,.006,.02),smoothstep(-.8,.6,q.y))+stars(q,20.,.10)*.6+L;
  float X=floor(q.x*11.),H=-.72+.05+.16*h11(X+40.);if(q.y<H){vec2 w=vec2(q.x*66.,q.y*70.),f=abs(fract(w)-.5);c=vec3(.004,.004,.012)+L*.10+vec3(1.2,.8,.35)*.55*step(.62,h21(floor(w)))*step(f.x,.3)*step(f.y,.3)*step(q.y,H-.015);}
  return m?c*(.35+.15*noise(vec2(p.x*9.,p.y*120.-uTime*2.))):c;}

vec3 waveform(vec2 p){
  float asp=F.res.x/F.res.y,fl=-.42;vec3 c=pal(.02)*.35*(1.-.5*abs(p.y))+hot(.2)*exp(-abs(p.y-fl)*6.)*.18;
  bool m=p.y<fl;vec2 q=m?vec2(p.x+.012*sin(p.y*70.+uTime*3.),fl+(fl-p.y)*1.35):p;float x=q.x/asp*.5+.5;float n=64.;float i=floor(x*n),f=fract(x*n);
  float side=abs((i+.5)/n*2.-1.);float v=specAt(side*.92);float H=.03+.80*v;float y=(q.y-fl);float cell=floor(y/.034),cy=fract(y/.034);
  float on=step(cell*.034,H);float led=smoothstep(.10,.18,f)*smoothstep(.90,.82,f)*smoothstep(.12,.24,cy)*smoothstep(.96,.84,cy)*step(0.,y);
  vec3 k=mix(palL(7,.36+side*.5),mix(vec3(1.2,.25,.5),vec3(1.3,1.,.4),side),sat(y/.65))*led*(on*(1.1+.8*uKick)+.035);k+=vec3(1.4)*led*step(abs(cell*.034-H),.02)*1.0;
  float w=waveAt(x);float d=abs(q.y-.52-.26*w)/sqrt(1.+pow(dFdx(w)/PX*.26,2.));k+=hot(.35)*(glow(d,.006)*1.3+glow(d,.035)*.35)*(1.+uKick)*float(!m||true);
  return c+(m?k*.32*exp((p.y-fl)*2.5):k);}

float ridge(vec2 g){return texture(uHist,vec2(g.x,g.y)).r;}
vec3 spectrum3d(vec2 p){
  vec3 ro=vec3(.55*sin(uFlow*.15),1.15+.12*sin(uFlow*.21),-1.55),rd;look3(ro,vec3(0.,.10,.75),p,2.15,rd);
  vec3 bg=mix(LB[4]*.22,LA[4]*.35,smoothstep(-.1,.6,p.y))+stars(p,20.,.1)*smoothstep(.2,.7,p.y);
  float t=.2,h=0.,y=0.;bool hit=false;int N=int(90.+70.*uQ);vec3 x=ro;float tp=t;
  for(int i=0;i<N;i++){x=ro+rd*t;vec2 g=vec2(x.x*.36+.5,x.z*.36);if(g.y>1.02||x.y>1.3&&rd.y>0.)break;h=(g.x<0.||g.x>1.||g.y<0.)?-.05:ridge(g)*.85*(1.-.45*g.y);if(x.y<h){hit=true;for(int k=0;k<6;k++){float tm=.5*(t+tp);x=ro+rd*tm;g=vec2(x.x*.36+.5,x.z*.36);float hm=(g.x<0.||g.x>1.||g.y<0.)?-.05:ridge(g)*.85*(1.-.45*g.y);if(x.y<hm)t=tm;else tp=tm;}x=ro+rd*t;break;}tp=t;t+=max((x.y-h)*(h<0.?.75:.28),.003+.003*t);if(t>7.)break;}
  if(!hit)return bg;vec2 g=vec2(x.x*.36+.5,x.z*.36);float e=1./64.;vec3 n=normalize(vec3(ridge(g-vec2(e,0))-ridge(g+vec2(e,0)),2.2*e,ridge(g-vec2(0,e))-ridge(g+vec2(0,e))));
  vec2 l=abs(fract(g*vec2(64.,32.))-.5);float gl=max(smoothstep(.40-t*PX*24.,.5,l.x)*.7,smoothstep(.38-t*PX*18.,.5,l.y));bool on=g.x>0.&&g.x<1.&&g.y>0.;
  if(h<0.){vec2 d2=vec2(max(max(-g.x,g.x-1.),0.),max(-g.y,0.));float e2=length(d2);return mix(bg,pal(.0)*.05+hot(.1)*(.16*exp(-e2*7.)*(1.+2.*uLow)+.5*glow(e2,.006)),exp(-t*t*.12));}
  vec3 heat=mix(mix(LA[4]*1.4,LB[4],smoothstep(0.,.22,h)),mix(LB[0],LC[0],smoothstep(.35,.7,h)),smoothstep(.18,.42,h));vec3 c=heat*(.12+.75*sat(dot(n,normalize(vec3(.4,.8,-.4)))));if(on)c+=(heat+.12)*gl*(.30+2.8*h);if(g.y<.006)c=pal(.36)*.10*(.4+h);else c+=vec3(1.3)*exp(-g.y*60.)*float(on)*(.3+h);
  return mix(bg,c,exp(-t*t*.10));}

float gasAt(vec3 x){float n=vnoise(x*1.5)*.55+vnoise(x*3.3+4.+uFlow*.1)*.28+vnoise(x*7.1-uFlow*.12)*.17*(1.+uHigh);return smoothstep(.50-.05*uBass,.80,n);}
float gasLow(vec3 x){return smoothstep(.36,.62,vnoise(x*1.5)*.55+vnoise(x*3.3+4.+uFlow*.1)*.28);}
vec3 nebula(vec2 p){                                               // single scattering: absorption marched to the star and to the eye
  mat2 R=rot(uSpin*.2);vec3 ro=vec3(.3*sin(uFlow*.2),.2*cos(uFlow*.17),uFlow*.45),rd=normalize(vec3(R*p,1.35));vec2 sp=vec2(.25*sin(uFlow*.2),.12);vec3 star=ro+normalize(vec3(R*sp,1.35))*2.1;
  vec3 c=vec3(0);float T=1.,Ts=1.;int N=int(22.+18.*uQ);float dt=3.8/float(N),t=.2+dt*h21(gl_FragCoord.xy+fract(uTime)*61.);
  for(int i=0;i<N;i++){vec3 x=ro+rd*t;float d=gasAt(x);if(t<2.1)Ts*=exp(-d*dt*4.);
    if(d>.002){vec3 l=star-x;float D=length(l),tau=0.,ds=min(D,1.5)/5.;l/=D;for(int k=0;k<5;k++)tau+=gasLow(x+l*(float(k)+.5)*ds)*ds;
      float mu=dot(rd,l),ph=.45+.75*pow(sat(.5+.5*mu),6.);vec3 k=mix(mix(pal(.36),LB[0],smoothstep(.36,.58,vnoise(x*.8+17.))),LC[6],sat(vnoise(x*1.1+7.)*2.6-1.25));
      vec3 S=k*(vec3(1.,.93,.85)*exp(-tau*4.5)*ph*(3.2+2.*uKick)/(.35+D*D)+.17);float a=1.-exp(-d*dt*7.);c+=T*a*S;T*=1.-a;if(T<.02)break;}
    t+=dt;}
  c+=T*(stars(p+uFlow*.01,18.,.2)*1.4+pal(.02)*.12);float r=length(p-sp);return c+Ts*(vec3(1.4,1.2,1.)*glow(r,.020)*(1.+2.5*uKick)+hot(.5)*exp(-r*5.)*.30);}

vec3 finale(vec2 p){
  vec3 c=tunnel(p)*.45+kaleido(p)*.35;float a=atan(p.y-.05,p.x),r=length(p-vec2(0.,.05));
  c+=hot(.2)*pow(.5+.5*sin(a*9.+uFlow*.8),5.)*exp(-r*1.1)*(.3+.9*uKick);
  vec2 q=(p-vec2(0,.06))*(1.-.05*uKick);float s=.40,t=label(q,0,s,PX);float ex=0.;for(int i=1;i<7;i++)ex=max(ex,label(q+vec2(0.,.008)*float(i)+(q)*.006*float(i),0,s,PX)*(1.-.12*float(i)));
  c*=1.-.55*exp(-pow(q.y*3.2,2.));c=mix(c,hot(.0)*.45*ex,ex);vec3 ch=mix(pal(.36),vec3(1.5),smoothstep(-.02,.02,q.y+.02*sin(q.x*5.+uFlow)))*(.7+.6*smoothstep(.16,.0,abs(q.y)));
  ch+=2.8*exp(-70.*pow(q.x+q.y*.4-mod(uTime*1.3,5.)+2.5,2.));c=mix(c,ch,t);return c+hot(.3)*label(p-vec2(0,-.28),1,.085,PX)*1.5;}

// ---- the new chapters ----
vec3 copper(vec2 p){
  float y=floor((p.y*.5+.5)*200.)/200.*2.-1.;vec3 c=mix(vec3(.02,.01,.08),pal(.05)*.5,.5+.5*sin(y*3.+uTime));   // 200 raster lines
  float zb=-2.;for(int i=0;i<12;i++){float f=float(i),a=uFlow*.9+f*.42;float b=.62*sin(a)*(.8+.3*sin(uFlow*.23)),z=cos(a),h=.105+.03*z;float d=(y-b-.12)/h;
    if(abs(d)<1.&&z>zb){zb=z;float s=sqrt(1.-d*d);c=palL(i%7,.36+.1*sin(f))*(.05+.72*s*s*s)*(.72+.35*z)+vec3(1.3)*pow(s,24.)*.55*(1.+uKick);}}
  float w=.10*sin(p.x*2.6-uTime*2.3)+.05*sin(p.x*5.1+uTime*3.1);float H=.30,adv=6.*H/7.;int L=int(F.txt.x);vec2 g=vec2(mod(p.x+1.8+uTime*.95,float(L)*adv),p.y-.02-w);
  float sh=textRow(g+vec2(-.018,.022),0,0,L,H,PX);c*=1.-.8*sh;float t=textRow(g,0,0,L,H,PX);float l=floor(g.y*60.)/60./H;c=mix(c,mix(vec3(.15,.35,1.),vec3(1.4,1.35,1.),smoothstep(-.5,.45,l))+vec3(1.)*exp(-pow(l*9.,2.))*.6,t);
  for(int i=0;i<18;i++){float f=float(i),a=uTime*1.1+f*.35;vec3 o=vec3(1.45*sin(a*.7),.60*sin(a*1.3+.5)+.05,cos(a));float R=.060+.022*o.z+.02*uKick;vec2 d=(p-o.xy)/R;float q=dot(d,d);   // vector balls
    if(q<1.){vec3 n=vec3(d,sqrt(1.-q));float l=sat(dot(n,normalize(vec3(-.5,.6,.65))));c=mix(c,rainbow(f/18.+uTime*.1)*(.12+.95*l)+vec3(1.4)*pow(l,30.),smoothstep(1.,.88,q));}}
  float bd=step(.885,abs(p.y));vec3 rb=rainbow(y*1.8+uTime*.6)*.45*(.5+.5*uBeat);return mix(c,rb,bd);}

vec3 twister(vec2 p){
  vec3 c=pal(.0)*.35*(1.3-abs(p.x)*.5)+hot(.1)*.10;vec2 bq=rot(.4)*p*4.;bq.x+=uFlow*.5;c+=pal(.05)*.16*smoothstep(-.1,.1,sin(bq.x*PI));
  for(int j=0;j<3;j++){float o=(float(j)-1.)*1.12;float sc=j==1?1.:.62;float x=(p.x-o-.10*sin(p.y*1.5+uFlow+float(j)))/sc;float a=1.9*sin(p.y*1.1+uFlow*.6+float(j)*1.3)+uFlow*.9*(j==1?1.:-1.)+uKickFlow*.6;float R=.40*(1.+.12*uKick);
    if(abs(x)<R*1.5)c*=mix(.35,1.,smoothstep(R*.75,R*1.5,abs(x)));
    for(int i=0;i<4;i++){float u=a+float(i)*PI*.5;float x0=sin(u)*R,x1=sin(u+PI*.5)*R;if(x1<=x0)continue;if(x>=x0&&x<x1){float f=(x-x0)/(x1-x0);float w=(x1-x0)/R;vec2 g=vec2(f*3.,p.y*4.5/sc+uFlow*.8);
        float ch=mod(floor(g.x)+floor(g.y),2.);vec3 k=pal(.30+.12*float(i))*(.35+.75*ch);k*=.18+.85*w*.75;float e=min(f,1.-f)*w;k+=hot(.5)*smoothstep(.05,.0,e)*(.9+1.6*uKick);k+=vec3(1.3)*pow(sat(w*.72),18.)*.35;k*=mix(vec3(1),film(sat(w*.7),1.7+p.y*.3)*1.6,.40);c=k*(j==1?1.:.55);}}}
  return c;}

vec3 blackhole(vec2 p){
  float el=.16+.10*sin(uFlow*.1);vec3 ro=6.6*vec3(sin(uSpin*.2)*cos(el),sin(el),cos(uSpin*.2)*cos(el)),rd;look3(ro,vec3(0),rot(.22)*p,1.75,rd);
  vec3 x=ro,v=rd;vec3 c=vec3(0);float T=1.;vec3 hh=cross(x,v);float h2=dot(hh,hh);bool in0=false;int N=int(70.+60.*uQ);          // Schwarzschild null geodesics, rs = 1
  for(int i=0;i<N;i++){float r2=dot(x,x),r=sqrt(r2);if(r<1.0){in0=true;break;}if(r>9.&&dot(x,v)>0.)break;float dt=clamp(.16*(r-.75),.035,.55);
    vec3 a=-1.5*h2*x/(r2*r2*r);vec3 y=x+v*dt+.5*a*dt*dt;v+=a*dt;
    if(x.y*y.y<0.){float k=x.y/(x.y-y.y);vec3 q=mix(x,y,k);float R=length(q.xz);if(R>2.2&&R<5.6){float w=pow(R,-1.5);float an=atan(q.z,q.x)+uFlow*3.2*w;
        float n=fbm(vec2(R*3.4,0.)+vec2(cos(an),sin(an))*R*1.3,4);float dn=smoothstep(2.2,2.75,R)*smoothstep(5.6,3.3,R)*(.05+2.0*n*n*n+.30*spec(int((R-2.2)*12.)));
        vec3 tg=normalize(vec3(-q.z,0.,q.x));float be=.62*sqrt(1./R)*dot(tg,-normalize(v))*-1.;float dp=pow(1./(1.-be),3.2);vec3 k3=mix(vec3(1.9,.52,.12),vec3(1.6,1.45,1.3),sat((3.6-R)*.75+.15));
        c+=T*k3*dn*dp*.95*(1.+.8*uKick);T*=1.-sat(dn*.85);}}
    x=y;}
  if(!in0){vec3 d=normalize(v);vec2 s=vec2(atan(d.z,d.x)*2.2,asin(clamp(d.y,-1.,1.))*2.6);c+=T*(stars(s,9.,.30)*1.6+stars(s+3.,19.,.2)+pal(.38)*.45*pow(fbm(s*1.3+2.,4),2.6));}
  return c;}

vec3 cavern(vec2 p){
  float z=uFlow*1.25;vec3 ro=vec3(.6*sin(z*.35),.45*cos(z*.27),z),ta=vec3(.6*sin((z+1.4)*.35),.45*cos((z+1.4)*.27),z+1.4),rd;look3(ro,ta,p,1.15,rd);
  float t=.02,g=0.;bool hit=false;int N=int(50.+40.*uQ);for(int i=0;i<N;i++){float d=map(ro+rd*t);g+=.010/(.03+abs(d));if(d<.0015*t+.0006){hit=true;break;}t+=d;if(t>14.)break;}
  vec3 fog=hot(.15)*.14,c=fog;if(hit){vec3 x=ro+rd*t,n=normal(x,.003),L=ro+vec3(0,0,2.6)-x;float ll=length(L);L/=ll;float df=sat(dot(n,L)),a=ao(x,n);vec3 al=pal(.22+.10*sin(x.z*.5)+.2*vnoise(x*2.));
    c=al*al*(.10+2.6*df/(1.+.35*ll*ll))*a*smoothstep(.0,1.6,t)+vec3(1.3,1.2,1.1)*pow(sat(dot(reflect(rd,n),L)),28.)*.35*a;float v=abs(fract(x.z*.25-uKickFlow*1.2)-.5);c+=hot(.7)*exp(-v*v*900.)*(1.+4.*uKick);
    float vein=pow(1.-abs(2.*vnoise(x*3.2)-1.),14.);c+=hot(.35)*vein*(.5+2.5*uLow);}
  return mix(fog,c,exp(-t*.24))+hot(.2)*g*.045*(1.+uKick);}

float sea(vec2 p,int n){float h=0.,a=.34,f=.55;vec2 d=vec2(1.,.25);for(int i=0;i<n;i++){float x=dot(p,d)*f+uFlow*(.75+.16*float(i));float w=exp(sin(x)-1.);h+=a*w;p-=d*w*cos(x)*a*.55;d=rot(1.9)*d;f*=1.42;a*=.70;}return h*(1.+.35*uBass);}
vec3 dusk(vec3 d,vec3 S){float s=sat(dot(d,S)),y=max(d.y,0.);vec3 c=mix(LB[0]*.55+LC[0]*.42,vec3(.05,.05,.22),smoothstep(.0,.42,y));c=mix(c,vec3(.012,.014,.07),smoothstep(.3,.9,y));
  c+=vec3(2.4,1.1,.35)*(pow(s,1400.)*7.+pow(s,48.)*.45+pow(s,7.)*.20);float cl=fbm(d.xz/(y+.09)*.55+uFlow*.03,5);c=mix(c,mix(LB[0]*.9,vec3(1.9,.9,.4),pow(s,6.)),smoothstep(.48,.80,cl)*smoothstep(.01,.12,y)*.55);return c;}
vec3 ocean(vec2 p){
  vec3 ro=vec3(uFlow*.5,1.55+.16*sin(uFlow*.6),uFlow*.9),rd=normalize(vec3(p.x,p.y-.10,1.55));rd.xy*=rot(.05*sin(uFlow*.5));vec3 S=normalize(vec3(.10,.085,1.));
  if(rd.y>-.004)return dusk(rd,S)+stars(p,20.,.12)*smoothstep(.35,.9,p.y);
  float t=(1.25-ro.y)/rd.y;for(int i=0;i<26;i++){vec3 x=ro+rd*t;float d=x.y-sea(x.xz,5);if(d<.002*t||t>70.)break;t+=d*.62/max(-rd.y+.35,.3);}
  vec3 x=ro+rd*t;float e=.006+t*.004;int o=int(6.+4.*uQ);float h=sea(x.xz,o);vec3 n=normalize(vec3(h-sea(x.xz+vec2(e,0),o),e,h-sea(x.xz+vec2(0,e),o)));n=normalize(mix(n,vec3(0,1,0),sat(t*.014)));
  vec3 r=reflect(rd,n);r.y=abs(r.y);float fr=.03+.97*pow(1.-sat(dot(n,-rd)),5.);vec3 c=mix(vec3(.004,.03,.06)+LB[1]*.10*sat(h*1.4),dusk(r,S),fr);c+=LC[5]*pow(sat(h*1.5-.35),2.)*.20;
  c+=vec3(2.6,1.4,.6)*pow(sat(dot(r,S)),220.)*2.2*(1.+uKick);return mix(c,dusk(normalize(vec3(rd.x,.004,rd.z)),S),1.-exp(-t*t*.0009));}

vec3 glenzBody(vec3 ro,vec3 rd,vec3 bg,float R,vec3 k1,vec3 k2){                                   // translucent convex solid: entry + exit faces
  const vec3 N[10]=vec3[10](vec3(.57735),vec3(-.57735,.57735,.57735),vec3(.57735,-.57735,.57735),vec3(.57735,.57735,-.57735),vec3(0,.35682,.93417),vec3(0,-.35682,.93417),vec3(.93417,0,.35682),vec3(.93417,0,-.35682),vec3(.35682,.93417,0),vec3(-.35682,.93417,0));
  float t0=-1e3,t1=1e3,s0=-1e3,s1=1e3;int f0=0,f1=0;float g0=1.,g1=1.;
  for(int i=0;i<10;i++){float a=dot(N[i],rd),b=dot(N[i],ro);float u=(-R*sign(a)-b)/a,v=(R*sign(a)-b)/a;if(u>t0){s0=t0;t0=u;f0=i;g0=-sign(a);}else if(u>s0)s0=u;if(v<t1){s1=t1;t1=v;f1=i;g1=sign(a);}else if(v<s1)s1=v;}
  if(t0>t1)return bg;vec3 L=normalize(vec3(.4,.7,.6));float p0=step(.5,fract(float(f0)*.5+(g0>0.?.5:0.))),p1=step(.5,fract(float(f1)*.5+(g1>0.?.5:0.)));vec3 n0=N[f0]*g0,n1=N[f1]*g1;
  vec3 c=bg*.45;c+=mix(k1,k2,p1)*(.10+.22*abs(dot(n1,L)));c=mix(c,mix(k1,k2,p0)*(.12+.60*abs(dot(n0,L))),p0>.5?.55:.42);c+=vec3(1.5)*pow(sat(dot(reflect(rd,n0),L)),26.);
  float e=t0-s0,e1=s1-t1;c+=hot(.5)*(smoothstep(.035,0.,e)*1.3+smoothstep(.035,0.,e1)*.4)*(1.+1.5*uKick);return c;}
vec3 glenz(vec2 p){
  vec3 c=pal(.02)*.45*(1.2-length(p)*.5);float hz=-.62;if(p.y<hz){float z=.5/(hz-p.y+.02);vec2 g=vec2(p.x*z,z+uFlow*.6);float k=mod(floor(g.x*1.5)+floor(g.y*1.5),2.);c=mix(pal(.05)*.2,pal(.34)*.55,k)*exp(-z*.09);}
  float fall=fract(uFlow*.42),bob=4.*fall*(1.-fall),y=-.15+.52*bob;float sq=1.+.16*smoothstep(.25,0.,bob);vec2 q=p-vec2(.75*sin(uFlow*.31),y);
  if(p.y<hz)c*=1.-.65*exp(-pow((p.x-.75*sin(uFlow*.31))*2.4,2.)-pow((p.y+.76)*9.,2.))*(1.2-bob);
  q*=vec2(1./sq,sq);mat2 A=rot(uFlow*.7),B=rot(uFlow*.53);
  for(int i=0;i<2;i++){vec2 qq=i==0?p-vec2(1.15*cos(uFlow*.4),.45+.2*sin(uFlow*.7)):q;vec3 ro=vec3(0,0,3.6),rd=normalize(vec3(qq,-1.9));if(i==0){ro.xz*=B;ro.yz*=A;rd.xz*=B;rd.yz*=A;}else{ro.xz*=A;ro.yz*=B;rd.xz*=A;rd.yz*=B;}
    c=i==0?glenzBody(ro,rd,c,.34,hot(.75),LC[0]):glenzBody(ro,rd,c,.92+.06*uKick,LB[0]*1.2,mix(LB[1],vec3(1),.35));}
  return c;}

// ---- chapters 37-44: other geometries, other physics ----
// Cubic B-spline of a float state texture: value and exact gradient (per texel) from the same 16 fetches.
vec4 state(vec2 q,out vec4 gx,out vec4 gy){
  ivec2 S=textureSize(uSim,0);vec2 f=rt(q)*vec2(S)-.5,i=floor(f);f-=i;vec4 v=vec4(0);gx=gy=vec4(0);
  vec2 g=1.-f,f2=f*f;vec2 w[4]=vec2[4](g*g*g/6.,(4.-6.*f2+3.*f2*f)/6.,(4.-6.*g*g+3.*g*g*g)/6.,f2*f/6.);vec2 d[4]=vec2[4](-g*g*.5,(-4.*f+3.*f2)*.5,(4.*g-3.*g*g)*.5,f2*.5);
  for(int y=0;y<4;y++)for(int x=0;x<4;x++){vec4 s=texelFetch(uSim,clamp(ivec2(i)+ivec2(x-1,y-1),ivec2(0),S-1),0);v+=s*w[x].x*w[y].y;gx+=s*d[x].x*w[y].y;gy+=s*w[x].x*d[y].y;}
  gy*=rt(vec2(0.,1.)).y-rt(vec2(0.)).y;return v;}

vec3 turing(vec2 p){                                               // Gray-Scott chemistry fed by the scroller, lit as wet relief
  vec4 gx,gy,s=state(uv,gx,gy);float ink=scrollInk(p,.02),v=s.y;vec3 n=normalize(vec3(-gx.y,-gy.y,.055)),r=reflect(vec3(0,0,-1),n);
  float h=smoothstep(.05,.32,v),df=sat(dot(n,normalize(vec3(-.5,.65,.55))));vec3 base=mix(pal(.02)*.55+pal(.36)*.10*s.x*(1.-.5*length(p)),mix(pal(.36+.10*p.x),pal(.66+.1*p.y),h),h);
  base=mix(base,hot(.15+v)*1.25,ink*h);vec3 c=base*(.12+1.05*df)*mix(.45,1.,h);
  c+=env(r)*(.05+.30*pow(1.-n.z,2.))*mix(vec3(1),film(n.z,1.6+2.*v)*1.7,.7)*(.3+h);c+=vec3(1.4,1.3,1.2)*pow(sat(dot(r,normalize(vec3(-.45,.6,.62)))),36.)*(.4+.9*uKick)*h;
  float front=s.x*v*v*28.;return c+hot(.6)*front*(.12+.5*uKick)*(1.+ink);}      // where the reaction runs right now

// Hyperbolic plane in the band model: moving along the screen is an exact isometry, so tiles and text keep their size.
vec3 hyperbolic(vec2 p){
  const float D=2.89815,C=2.0121922,R2=1.7461149*1.7461149;float s=uTime*.45;vec2 w=vec2(p.x,p.y)*PI*.5;float cs=max(cos(w.y),.004),x=mod(w.x+s+D*.5,D)-D*.5;
  // z = tanh(w/2)
  float den=cosh(x)+cos(w.y);vec2 z=vec2(sinh(x),sin(w.y))/den;float k=0.;const vec2 M=vec2(-.43388374,.90096887);
  for(int i=0;i<40;i++){bool m=false;if(z.y<0.){z.y=-z.y;k+=1.;m=true;}float a=dot(z,M);if(a>0.){z-=2.*a*M;k+=1.;m=true;}
    vec2 o=z-vec2(C,0);float q=dot(o,o);if(q<R2){z=vec2(C,0)+o*R2/q;k+=1.;m=true;}if(!m)break;}
  float cf=2./max(1.-dot(z,z),1e-3),px=PX*PI*.5/cs;                                                          // metric, and a pixel measured in it
  float de=abs(length(z-vec2(C,0))-1.7461149)*cf,da=abs(z.y)*cf,db=abs(dot(z,M))*cf,ch=mod(k,2.),far=smoothstep(.10,.45,px);
  float r=2.*atanh(min(length(z),.999)),lv=specAt(abs(p.x)/1.8);ch=mix(ch,.5,smoothstep(.02,.2,px));
  vec3 c=mix(pal(.03)*.35,pal(.36+.05*sin(s))*.60,smoothstep(.60,.05,r)*(.25+.9*lv));c*=.55+.75*ch;c+=pal(.68)*.16*smoothstep(.10+px,.10,abs(r-.30-.10*uKick))*(1.-far);
  c+=hot(.2+p.x*.1)*(glow(max(de-.012,0.),.018+px*.4)*.75+.10*glow(min(da,db),.008+px*.4)*(1.-far));c+=hot(.7)*glow(min(r,1.),.05)*(.4+3.*uBeat*uKick);
  c=mix(c,pal(.36)*.28,far);
  float H=1.15,adv=6.*H/7.;int L=int(F.txt.x);vec2 g=vec2(mod(w.x+s,float(L)*adv),w.y);float t=textRow(g,0,0,L,H,PX*PI*.5),sh=textRow(g+vec2(-.05,.06),0,0,L,H,.05),ha=textRow(g,0,0,L,H,.09);
  c*=1.-.80*max(sh,ha);vec3 cr=mix(hot(.0)*.8,vec3(1.5,1.45,1.35),smoothstep(-.5,.45,w.y/H));cr=mix(cr,cr*(film(.6,1.5+w.y+uTime*.1)*1.6),.45);
  return mix(c,cr,t)+hot(.3)*max(ha-t,0.)*(.5+1.5*uKick);}

vec3 waveFunction(vec2 p){                                         // Schrodinger equation; hue = phase, light = probability
  vec4 gx,gy,s=state(uv,gx,gy);vec2 q=s.xy;float P=dot(q,q),a=atan(q.y,q.x)/TAU,m=sqrt(P);
  vec3 ph=mix(rainbow(a),mix(LB[0],LC[7],.5+.5*cos(TAU*a)),.30);vec3 c=pal(.02)*.12+ph*ph*(m*.75+P*.9)+vec3(1.2,1.15,1.1)*smoothstep(1.0,3.0,m)*.6;
  float t=scrollInk(p,PX),e=scrollInk(p,.035),in2=scrollInk(p+vec2(.012,-.014),PX);
  c=mix(c,c*1.15+pal(.70)*.07,t);c+=hot(.3)*max(e-t,0.)*(.45+1.4*uKick+1.2*sat(P*2.))+vec3(1.1)*sat(t-in2)*.35;return c;}

// Stereographic projection of the 3-sphere: x -> unit quaternion; lengths there are 2/(1+|x|^2) of ours.
vec3 eye;float taper(vec3 x){return smoothstep(.15,1.5,length(x-eye));}                                    // tubes thin out before they reach the lens
vec4 toS3(vec3 x){float r=dot(x,x);return vec4(2.*x,r-1.)/(1.+r);}
float hopfHue;vec2 hopfAt;
float hopfDE(vec3 x){                                              // great circles over three rings of base points
  vec4 q=toS3(x);vec3 h=vec3(2.*(q.x*q.z+q.y*q.w),2.*(q.y*q.z-q.x*q.w),q.x*q.x+q.y*q.y-q.z*q.z-q.w*q.w);float ti=.38*sin(uFlow*.23);h.yz*=rot(ti);h.xz*=rot(.30*sin(uFlow*.17));
  float best=9.,lo=atan(h.y,h.x),tp=taper(x);for(int k=0;k<3;k++){float f=float(k),la=k==0?.70:k==1?.05:-.52,n=k==1?14.:9.,sp=uFlow*.12*(k==1?-1.:1.)+f;
    float id=floor((lo-sp)/TAU*n+.5),b=id/n*TAU+sp;vec3 c=vec3(cos(la)*vec2(cos(b),sin(b)),sin(la));float a=2.*asin(min(length(h-c)*.5,1.))*.5-(k==1?.050:.062)*(1.+.25*uKick)*tp;if(a<best){best=a;hopfHue=mod(id,n)/n+f*.31;}}
  hopfAt=vec2(atan(q.y,q.x),atan(q.w,q.z));return best*(1.+dot(x,x))*.5;}
// 120-cell: fold into one of the 14400 chambers of H4, measure to the edge there.
float cellNode;
float cell120(vec3 x){
  vec4 q=toS3(x);float a=uFlow*.21,b=uFlow*.13;q.xw*=rot(a);q.yz*=rot(a);q.xy*=rot(b);q.zw*=rot(-b*.7);
  const vec4 n2=vec4(-.80901699,.58778525,0,0),n3=vec4(0,-.85065081,.52573111,0),n4=vec4(0,0,-.95105652,.30901699),v=vec4(.13504538,.18587402,.30075048,.92561479),u=vec4(.99083941,-.02533350,-.04099046,-.12615566);
  for(int i=0;i<12;i++){vec4 o=q;q.x=abs(q.x);q-=2.*min(0.,dot(q,n2))*n2;q-=2.*min(0.,dot(q,n3))*n3;q-=2.*min(0.,dot(q,n4))*n4;if(dot(q,o)>.999999)break;}
  float A=dot(q,v),B=dot(q,u),e=length(q-v*A-u*B),s=length(q-v);cellNode=s;float m=(1.+dot(x,x))*.5,w=min(m,2.4)*taper(x);return min(asin(min(e,1.))*m-.0125*w,2.*asin(min(s*.5,1.))*m-.034*w*(1.+.35*uKick));}   // tubes stop growing far out, or they would swallow the camera
float mapS3(vec3 x){return kScene==39?hopfDE(x):cell120(x);}
vec3 s3Scene(vec2 p){
  bool H=kScene==39;float an=uSpin*(H?.35:.22);vec3 ro=(H?vec3(sin(an)*4.6,1.9*sin(uFlow*.13)+.8,cos(an)*4.6):vec3(sin(an)*3.3,.9*sin(uFlow*.11),cos(an)*3.3)),rd;eye=ro;look3(ro,vec3(0),p,H?1.55:1.35,rd);
  vec3 bg=backdrop(rd)*.55+stars(rd.xy*2.+rd.z,16.,.10)*.5,L=normalize(vec3(.5,.8,.35));float t=.35,g=0.;bool hit=false;int N=int(70.+50.*uQ);
  for(int i=0;i<N;i++){float d=mapS3(ro+rd*t);g+=exp(-max(d,0.)*(H?9.:14.));if(d<.0006*t+.0002){hit=true;break;}t+=d*(H?.62:.80);if(t>11.)break;}
  vec3 gl=hot(.25)*g*(H?.007:.012)*(1.+2.*uKick);if(!hit)return bg+gl;
  vec3 x=ro+rd*t;float d0=mapS3(x),hu=H?hopfHue:.5*length(x),nd=cellNode;vec2 at=hopfAt;float e=.0012*t;vec3 n=normalize(vec3(mapS3(x+vec3(e,0,0))-d0,mapS3(x+vec3(0,e,0))-d0,mapS3(x+vec3(0,0,e))-d0));
  float occ=1.,k=1.;for(int i=1;i<4;i++){float s=.07*float(i);occ-=k*max(s-mapS3(x+n*s),0.)*2.2;k*=.6;}occ=sat(occ);
  float df=sat(dot(n,L)),fr=pow(1.-sat(dot(n,-rd)),4.);vec3 r=reflect(rd,n),al=H?mix(palL(int(mod(hu*7.99,8.)),.40),pal(hu),.35):mix(pal(.36),pal(.72),sat(hu*.7));
  vec3 c=al*al*(.10+1.3*df)*occ+env(r)*(H?.35:.5)*mix(al*1.3,film(sat(dot(n,-rd)),1.8)*1.4,.4)*(.25+.75*fr+.25)*occ;
  if(H){float pu=pow(.5+.5*cos(at.x+at.y-uFlow*2.2+hu*TAU),24.);c+=hot(hu)*pu*(1.1+3.*uKick);}                                    // light running round each circle
  else{c+=hot(.65)*smoothstep(.05,.03,nd)*(.9+2.6*uKick);}
  return mix(bg,c,exp(-max(t-(H?2.4:1.6),0.)*(H?.16:.30)))+gl;}

vec3 angleHue(vec2 a){return mix(pal(.36+.16*sin(a.y)),mix(LC[0],LB[1],.5+.5*cos(a.y)),.5)*(.10+.95*pow(.5+.5*cos(a.x-a.y),1.6))+vec3(1.1,1.05,1.)*pow(.5+.5*cos(a.y),14.)*.40;}
vec3 pendula(vec2 p){                                              // every texel is a double pendulum; its start angles are its place
  ivec2 S=textureSize(uSim,0);vec2 f=rt(uv)*vec2(S)-.5;ivec2 i=ivec2(floor(f));f=fract(f);vec3 k[4];
  for(int j=0;j<4;j++){vec4 s=texelFetch(uSim,clamp(i+ivec2(j&1,j>>1),ivec2(0),S-1),0);k[j]=angleHue(s.xy);}vec3 c=mix(mix(k[0],k[1],f.x),mix(k[2],k[3],f.x),f.y);c*=.55+.45*uEnergy+.5*uKick;
  float asp=F.res.x/F.res.y;vec2 G=vec2(5,3),cell=vec2(2.*asp/G.x,2./G.y),id=clamp(floor((p+vec2(asp,1.))/cell),vec2(0),G-1.),o=(id+.5)*cell-vec2(asp,1.);     // fifteen of them, drawn at their place in the map
  vec4 s=texelFetch(uSim,ivec2(rt((id+.5)/G)*vec2(S)),0);vec2 q=p-o-vec2(0,.02),a=.118*vec2(sin(s.x),-cos(s.x)),b=a+.118*vec2(sin(s.y),-cos(s.y));
  float dk=smoothstep(.29,.235,length(q));c=mix(c,c*.16,dk);float rim=glow(length(q)-.262,.004);c+=hot(id.x*.2+id.y*.33)*rim*(.7+uKick);
  float rod=min(seg(q,vec2(0),a),seg(q,a,b));c=mix(c,vec3(1.1,1.12,1.2),smoothstep(PX,-PX,rod-.0055));vec2 dd=length(q-a)<length(q-b)?q-a:q-b;float R=.030,l=length(dd)/R;
  if(l<1.){vec3 n=vec3(dd/R,sqrt(1.-l*l));vec3 m=hot(id.x*.2+id.y*.33);c=mix(c,m*(.15+1.1*sat(dot(n,normalize(vec3(-.5,.6,.6)))))+vec3(1.6)*pow(sat(dot(n,normalize(vec3(-.35,.45,.8)))),40.),smoothstep(1.,.92,l));}
  return c+vec3(1.2)*glow(length(q),.006);}

vec3 phason(vec2 p){                                               // Penrose rhombs from de Bruijn's five grids; sliding the grids flips real tiles
  float Z=5.2-.5*uKick;vec2 z=rot(uSpin*.12)*p*Z+vec2(3.*sin(uFlow*.11),2.*cos(uFlow*.09)),e[5];float g[5];vec2 G=vec2(0);
  for(int i=0;i<5;i++){float a=float(i)*TAU/5.;e[i]=vec2(cos(a),sin(a));g[i]=.2+.42*sin(uFlow*.10*(1.+.23*float(i))+float(i)*2.4);}
  float m=(g[0]+g[1]+g[2]+g[3]+g[4])/5.;for(int i=0;i<5;i++){g[i]-=m-.2;G+=g[i]*e[i];}vec2 X=(z+G)/2.5;vec3 c=vec3(0);                                    // the offsets keep a constant sum: always Penrose
  for(int i=0;i<4;i++)for(int j=i+1;j<5;j++){float dt=e[i].x*e[j].y-e[i].y*e[j].x;vec2 k0=floor(vec2(dot(X,e[i])-g[i],dot(X,e[j])-g[j])+.5);
    for(int n=0;n<9;n++){vec2 k=k0+vec2(n%3-1,n/3-1),h=k+vec2(g[i],g[j]);vec2 x=vec2(h.x*e[j].y-h.y*e[i].y,h.y*e[i].x-h.x*e[j].x)/dt;vec2 V=k.x*e[i]+k.y*e[j];float near=1.;
      for(int l=0;l<5;l++)if(l!=i&&l!=j){float y=dot(x,e[l])-g[l];V+=ceil(y)*e[l];near=min(near,abs(y-floor(y+.5)));}
      vec2 d=z-V,ab=vec2(d.x*e[j].y-d.y*e[j].x,d.y*e[i].x-d.x*e[i].y)/dt;if(ab.x<0.||ab.y<0.||ab.x>1.||ab.y>1.)continue;
      bool thick=j-i==1||j-i==4;float sn=abs(dt),w=PX*Z;vec2 E=min(ab,1.-ab)*sn;float ed=min(E.x,E.y);
      vec2 nu=E.x<E.y?(ab.x<.5?-1.:1.)*vec2(e[j].y,-e[j].x)*sign(dt):(ab.y<.5?-1.:1.)*vec2(-e[i].y,e[i].x)*sign(dt);float bv=smoothstep(.21,.12,ed);vec3 N=normalize(vec3(nu*bv*.8,1.));N.xy=rot(-uSpin*.12)*N.xy;
      float id=h21(k+vec2(i,j)*17.),lv=specAt(fract(float(i*2+j)*.13+id*.4)),df=sat(dot(N,normalize(vec3(-.45,.65,.6))));vec3 al=thick?pal(.34+.08*id):pal(.66+.08*id);
      c=al*(.12+.85*df)*(.45+1.1*lv)+env(reflect(vec3(0,0,-1),N))*.16*(1.+bv);vec2 dg=ab-.5;float s=length(dg.x*e[i]+dg.y*e[j]);
      c+=hot(.2+id*.3)*glow(s-(thick?.22:.10),.012+w*.4)*(.35+1.2*lv+uKick);                                                                 // inlay ring
      float fl=exp(-near*38.);c+=hot(.75)*fl*(1.2+2.*uKick);c*=smoothstep(.012-w,.022+w,ed);return c;}}                                   // about to flip
  return c;}

// Order-4 dodecahedral honeycomb {5,3,4}: rays are geodesics of hyperbolic space on the hyperboloid,
// folded by the reflections of its symmetry group. Eight dodecahedra meet at every corner.
float lor(vec4 a,vec4 b){return dot(a.xyz,b.xyz)-a.w*b.w;}
float honeyNode,honeyCell;
float honey(vec4 q){
  const vec4 n2=vec4(-.80901699,.58778525,0,0),n3=vec4(0,-.85065081,.52573111,0),n4=vec4(0,0,-1.34499702,-.89945372),v=vec4(.55589297,.76512103,1.23799184,1.85122959),u=vec4(1.14412281,.37174803,.60150096,.89945372);honeyCell=0.;
  for(int i=0;i<24;i++){q.x=abs(q.x);q-=2.*min(0.,dot(q,n2))*n2;q-=2.*min(0.,dot(q,n3))*n3;q.x=abs(q.x);q-=2.*min(0.,dot(q,n2))*n2;q-=2.*min(0.,dot(q,n3))*n3;float a=lor(q,n4);if(a>=-1e-5&&q.x>=0.&&dot(q,n2)>=-1e-5)break;if(a<0.){q-=2.*a*n4;honeyCell+=1.;}}
  float A=lor(q,v),B=lor(q,u);honeyNode=acosh(max(-A,1.));return min(acosh(max(sqrt(max(A*A-B*B,1.)),1.))-.040,honeyNode-.105*(1.+.4*uKick));}
vec3 honeycomb(vec2 p){
  const float A4=3.2338;float s=mod(uFlow*.42,A4);vec4 P=vec4(0,0,sinh(s),cosh(s)),T=vec4(0,0,cosh(s),sinh(s));p=rot(uSpin*.16)*p;                       // two mirrors across the flight path: an exact loop
  vec2 yw=vec2(.42*sin(uFlow*.19),.30*sin(uFlow*.27));vec3 r=normalize(vec3(p,1.05));r.yz*=rot(yw.y);r.xz*=rot(yw.x);vec4 d=vec4(r.xy,0,0)+r.z*T;
  vec3 a=normalize(cross(r,abs(r.y)<.9?vec3(0,1,0):vec3(1,0,0))),b=cross(a,r);vec4 U=vec4(a.xy,0,0)+a.z*T,W=vec4(b.xy,0,0)+b.z*T;                         // carried along the ray unchanged
  float t=.10,g=0.;bool hit=false;int N=int(64.+40.*uQ);for(int i=0;i<N;i++){float h=honey(P*cosh(t)+d*sinh(t));g+=exp(-max(h,0.)*16.)*exp(-t*.5);if(h<.0010+.0008*t){hit=true;break;}t+=h*.9;if(t>4.6)break;}
  vec3 fog=mix(pal(.36)*.10,hot(.2)*.42,exp(-2.6*length(p)));vec3 gl=hot(.3)*g*.020*(1.+2.*uKick);if(!hit)return fog+gl;
  vec4 X=P*cosh(t)+d*sinh(t),R=P*sinh(t)+d*cosh(t);float h0=honey(X),nd=honeyNode,cl=honeyCell,e=.003+.003*t;
  #define HS(D) honey(X*cosh(e)+(D)*sinh(e))-h0
  vec3 n=normalize(vec3(HS(U),HS(W),HS(R))+vec3(0,0,-1e-5));float df=sat(dot(n,normalize(vec3(.4,.6,-.7)))),fr=pow(1.-sat(-n.z),3.);vec3 al=mix(pal(.36),pal(.70),.5+.5*sin(t*2.2-uFlow*1.4));bool node=nd<.16;
  vec3 c=al*(.08+1.05*df)+env(reflect(vec3(0,0,1),n).xyz)*(.22+.8*fr)*mix(vec3(1),film(sat(-n.z),1.8)*1.6,.6);if(node)c=c*.6+hot(.7)*(.35+.9*df)*(1.+2.2*uKick);
  c+=hot(.5)*exp(-pow(fract(t*.35-uKickFlow*.8)-.5,2.)*260.)*(.25+2.*uKick);return mix(fog,c,exp(-max(t-.4,0.)*.52))+gl;}

// ---- chapters 45-51: curved spacetime, growth, quantum matter ----
vec3 skyText(vec3 d,float m,vec3 c,vec3 k){float a=m*atan(d.z,d.x)/TAU+uTime*.012;int L=int(F.txt.x);float n=ceil(18./float(L)),H=1./(n*float(L)*6./7.),W=TAU*H;             // the scroll text, once round the horizon
  vec2 g=vec2(fract(a*n)*float(L)*6./7.*W,asin(clamp(d.y,-1.,1.))-.02);float t=textRow(g,0,0,L,W,.004),h=textRow(g,0,0,L,W,W*.09);return mix(c,k,t)+k*max(h-t,0.)*.4*(1.+uKick);}
vec3 skyA(vec3 d){vec2 s=vec2(atan(d.z,d.x)*2.,d.y*2.4);float n=fbm(d.xy*2.3+d.z*1.7+4.,5),m=fbm(d.zy*3.1-d.x*1.3,4);vec3 c=LA[4]*.18+mix(LB[0],LB[1],smoothstep(.3,.7,m))*pow(n,3.2)*2.2+LC[0]*pow(sat(n*m*3.-.75),2.)*1.4+stars(s,14.,.30)*1.8+stars(s+7.,31.,.25);
  vec3 P=normalize(vec3(.7,.28,.62));float r=length(d-P),R=.30;if(dot(d,P)>0.&&r<R){vec3 e=normalize(cross(P,vec3(0,1,0))),f=cross(e,P);vec3 N=vec3(dot(d,e)/R,dot(d,f)/R,0.);N.z=sqrt(max(1.-dot(N.xy,N.xy),0.));float l=sat(dot(N,normalize(vec3(-.7,.5,.4))));float b=fbm(vec2(N.x*1.4+uTime*.02,N.y*7.+fbm(N.xy*4.,3)*1.6),4);c=mix(LC[0],LB[2],b)*(.02+1.2*l)+LC[1]*pow(1.-N.z,3.)*l*1.3;}
  return skyText(d,-1.,c,LC[1]*1.25);}
vec3 skyB(vec3 d){vec3 S=normalize(vec3(-.8,.12,.35));float w=0.;vec3 q=d;if(d.y<0.){q.y=-d.y;float z=1./(q.y+.02);q=normalize(q+vec3(.05,.10,.05)*vec3(noise(d.xz*z*3.+uTime),noise(d.zx*z*4.-uTime)-.3,noise(d.xz*z*3.7))*smoothstep(0.,.1,q.y));w=1.;}
  vec3 c=dusk(q,S)*mix(1.,.55,w)+vec3(0.,.02,.035)*w;return w>0.?c:skyText(d,1.,c,vec3(1.8,1.5,1.1));}
vec3 wormhole(vec2 p){                                             // Ellis wormhole: null geodesics of dl^2 + (1+l^2) dOmega^2, one sky at each end
  float T=uFlow*.085+.12,k=floor(T+.5),l=3.6*cos(T*PI),yaw=PI*(k-1.+smoothstep(-.32,.32,T-k)),ph=uFlow*.03;p=rot(.12*sin(uFlow*.2))*p;
  vec3 r0=normalize(vec3(p,1.05));r0.xz*=rot(yaw);vec3 er=vec3(cos(ph),0,sin(ph)),et=vec3(-sin(ph),0,cos(ph)),v=et*r0.x+vec3(0,1,0)*r0.y;float pl=-r0.z,s=length(v);vec3 e2=v/max(s,1e-5);
  float r2=1.+l*l,b=s*sqrt(r2),f=0.,mn=1e3;int N=int(70.+40.*uQ);
  for(int i=0;i<N;i++){r2=1.+l*l;float dt=.10*sqrt(r2)*(1.+.12*abs(l));float a=b*b*l/(r2*r2);float lm=l+pl*dt*.5,pm=pl+a*dt*.5,q=1.+lm*lm;l+=pm*dt;pl+=b*b*lm/(q*q)*dt;f+=b/q*dt;mn=min(mn,abs(l));if(abs(l)>40.)break;}
  vec3 n=er*cos(f)+e2*sin(f),t=e2*cos(f)-er*sin(f);float br=b/sqrt(1.+l*l);vec3 d=normalize(n*(l>0.?pl:-pl)+t*br);vec3 c=l>0.?skyA(d):skyB(d);
  float ring=exp(-abs(b-1.)*34.);c+=mix(LC[1],LC[0],.5+.5*sin(uFlow))*ring*(.35+1.6*uKick);return c;}       // light that circles the throat

vec3 dendrite(vec2 p){                                             // Kobayashi phase field: ice grown from the scroll text
  vec4 gx,gy,s=state(uv,gx,gy);float ice=smoothstep(.25,.75,s.x);vec3 n=normalize(vec3(-gx.x-gx.y*.8,-gy.x-gy.y*.8,.16)),r=refract(vec3(0,0,-1),n,.76);
  vec2 q=p+r.xy*.35;vec3 bg=mix(vec3(.010,.022,.07),vec3(.02,.10,.20),fbm(q*1.5+uTime*.03,4))+LC[1]*.10*smoothstep(.0,.8,s.y)*(1.-ice)+stars(q,14.,.12)*.7;
  float df=sat(dot(n,normalize(vec3(-.5,.65,.55)))),age=s.z;vec3 fi=film(n.z,1.3+1.8*fract(age*.35));vec3 c=bg*1.6*vec3(.55,.85,1.05)+vec3(.05,.15,.24)*(.4+df)+env(reflect(vec3(0,0,-1),n))*.20*fi*1.5+pow(sat(dot(reflect(vec3(0,0,-1),n),normalize(vec3(-.4,.6,.65)))),44.)*vec3(1.5,1.6,1.8)*(.8+uKick);
  c+=mix(LC[1],LB[4],.5+.5*sin(age*2.2))*exp(-pow(fract(age*.5-uFlow*.35)-.5,2.)*90.)*.55*(.4+1.6*uKick);float t=staticInk(p,PX*2.);c+=vec3(.55,.9,1.2)*t*.35;                // growth rings
  float e=length(vec2(gx.x,gy.x));c=mix(bg,c,ice);return c+LC[1]*sat(e*6.)*(1.-ice*.6)*(.55+1.2*uKick);}

vec3 heat(float T){                                                // Planck colour, T in units of 6500 K, fit good from 1000 K up
  float t=clamp(T,.12,6.)*65.;vec3 c=t<=66.?vec3(1.,sat(.39008*log(t)-.63184),t<19.?0.:sat(.54321*log(t-10.)-1.19625)):vec3(sat(1.2929*pow(t-60.,-.13320)),sat(1.12989*pow(t-60.,-.07551)),1.);return c*c;}
vec3 lightspeed(vec2 p){                                           // exact special relativity: aberration, Doppler, beaming
  float be=clamp(.62+.34*sin(uFlow*.31)+.10*uKick,.05,.975),g=1./sqrt(1.-be*be),z=uFlow*3.1;vec3 n=normalize(vec3(rot(.2*sin(uFlow*.17))*p,.62));                  // direction seen on board
  float D=1./(g*(1.-be*n.z));vec3 d=normalize(vec3(n.xy/(g*(1.-be*n.z)),(n.z-be)/(1.-be*n.z)));                                               // and in the frame of the lattice
  vec3 ro=vec3(1.5+.35*sin(uFlow*.23),1.5+.3*cos(uFlow*.29),z);float t=.05;bool hit=false;vec3 c=vec3(0);int N=int(64.+40.*uQ);float gl=0.;
  #define LAT(x) min(min(length(x.xy),min(length(x.yz),length(x.xz)))-.075,length(x)-.20*(1.+.4*uKick))
  for(int i=0;i<N;i++){vec3 x=ro+d*t;x=x-3.*floor(x/3.+.5);float h=LAT(x);gl+=exp(-h*7.)*exp(-t*.06);if(h<.0012*t+.0005){hit=true;break;}t+=h*.95;if(t>46.)break;}
  float I=D*D*D;I=I/(1.+.34*I);vec3 warm=heat(.62*D);
  if(hit){vec3 x=ro+d*t,o=floor(x/3.+.5);vec3 y=x-3.*o;float h0=LAT(y),e=.0015*t+.0005;vec3 q=y+vec3(e,0,0),r=y+vec3(0,e,0),w=y+vec3(0,0,e);vec3 nn=normalize(vec3(LAT(q),LAT(r),LAT(w))-h0+1e-7);
    bool node=length(y)<.24;float k=.10+.75*sat(dot(nn,normalize(vec3(.4,.7,-.6))))+.35*pow(1.-sat(dot(nn,-d)),3.);float T=node?.95:.42+.10*h31(o);float pu=exp(-pow(fract(x.z*.055-uCount*.25)-.5,2.)*200.);
    c=heat(T*D)*(k*(node?1.8:.7)+pu*1.6)*I*exp(-t*.055);}
  c+=warm*gl*.006*I;
  for(int i=0;i<9;i++){float zk=(floor(z/9.)+(d.z>0.?float(i)+1.:-float(i)))*9.,tt=(zk-z)/d.z;if(tt<.3||(hit&&tt>t))continue;vec3 x=ro+d*tt;int L=int(F.txt.x);int j=int(mod(zk/9.,float(L)));float w=PX*tt*1.5;
    vec2 q=(x.xy-1.5);float a=glyph(vec2(q.x,-q.y)*3.3+vec2(2.5,3.5),chr(j,0),clamp(w*3.3,.03,.5)),h=glyph(vec2(q.x,-q.y)*3.3+vec2(2.5,3.5),chr(j,0),.5);c+=heat(.80*D)*(a*1.5+h*.35)*I*exp(-tt*.045)*smoothstep(.3,3.,tt);}                    // gates: one letter each
  return min(c,9.)+stars(d.xy/max(abs(d.z),.2)*1.5,16.,.14)*heat(.9*D)*I*.35*float(!hit);}

vec3 superfluid(vec2 p){                                           // Gross-Pitaevskii: the letters are dragged through a condensate and shed quantised vortices
  vec4 gx,gy,s=state(uv,gx,gy);float n=dot(s.xy,s.xy),a=atan(s.y,s.x)/TAU,t=scrollInk(p,PX),e=scrollInk(p,.05);
  vec2 dn=2.*vec2(dot(s.xy,gx.xy),dot(s.xy,gy.xy)),j=vec2(s.x*gx.y-s.y*gx.x,s.x*gy.y-s.y*gy.x)/max(n,.05);vec3 N=normalize(vec3(-dn*1.5,.42));                              // density slope, superfluid velocity
  float sp=length(j),df=sat(dot(N,normalize(vec3(-.5,.6,.6))));vec3 h=mix(pal(.36+.30*cos(TAU*a)),rainbow(a),.30);vec3 c=h*h*(.08+.62*df)*smoothstep(0.,1.,n)+env(reflect(vec3(0,0,-1),N))*.10*sat(n)+hot(.3)*sat(sp*2.4-.35)*.8*(1.+uKick);
  float ln=pow(.5+.5*cos(TAU*a*4.),24.);c+=vec3(1.)*ln*.10*n;float co=smoothstep(.55,.02,n)*(1.-smoothstep(.0,.3,e));c+=mix(LC[1],vec3(1.6),.5)*co*(1.0+2.6*uKick);
  float in2=scrollInk(p+vec2(.012,-.014),PX);c=mix(c,vec3(.012,.012,.03)+pal(.05)*.12,t*.92);return c+hot(.6)*max(scrollInk(p,.03)-t,0.)*1.1+vec3(1.1)*sat(t-in2)*.5;}

// Sol, the strangest of Thurston's eight geometries: ds^2 = e^2z dx^2 + e^-2z dy^2 + dz^2.
// The solid lattice comes from the matrix (2 1;1 1): climbing one storey stretches the floor plan onto itself.
const float SOLH=.96242365;const mat2 SOLR=mat2(.85065081,-.52573111,.52573111,.85065081);
vec3 solId;float solNode;
float solDE(vec3 x){float k=floor(x.z/SOLH+.5);x.z-=k*SOLH;x.xy*=vec2(exp(k*SOLH),exp(-k*SOLH));vec2 m=x.xy*SOLR,c=floor(m+.5);solId=vec3(c,k);vec2 q=SOLR*(m-c);q*=vec2(exp(x.z),exp(-x.z));
  float rod=length(q)-.050,b=length(vec3(q,x.z));solNode=b-.17*(1.+.30*uKick);float ring=length(vec2(length(q)-.30,x.z))-.022;return min(min(rod,solNode),ring);}
vec3 solScene(vec2 p){
  float z=mod(uFlow*.24,SOLH*3.);vec3 x=vec3(SOLR*vec2(.5,.5),z),v;vec3 r=normalize(vec3(p,.95));r.yz*=rot(-.55+.75*sin(uFlow*.13));r.xy*=rot(uSpin*.12);r.xz*=rot(.5*sin(uFlow*.09));v=vec3(r.x,r.z,r.y);
  float t=0.,g=0.;bool hit=false;int N=int(110.+60.*uQ);
  for(int i=0;i<N;i++){float d=solDE(x);g+=exp(-max(d,0.)*13.)*exp(-t*.35);if(d<.0010+.0012*t){hit=true;break;}float h=clamp(d*.55,.004,.14);                              // geodesic flow, midpoint rule
    vec3 a=vec3(-v.x*v.z,v.y*v.z,v.x*v.x-v.y*v.y),w=v+a*h*.5;float zm=x.z+v.z*h*.5;v=normalize(v+vec3(-w.x*w.z,w.y*w.z,w.x*w.x-w.y*w.y)*h);x+=vec3(exp(-zm)*w.x,exp(zm)*w.y,w.z)*h;t+=h;if(t>7.)break;}
  vec3 fog=mix(pal(.03)*.30,hot(.3)*.40,.5+.5*v.z);vec3 gl=hot(.55)*g*.016*(1.+2.*uKick);if(!hit)return fog*.6+gl;
  float d0=solDE(x),nd=solNode,e=.0015+.0015*t;vec3 id=solId,E=vec3(exp(-x.z),exp(x.z),1.);vec3 n=normalize(vec3(solDE(x+vec3(e*E.x,0,0)),solDE(x+vec3(0,e*E.y,0)),solDE(x+vec3(0,0,e)))-d0+1e-7);if(dot(n,v)>0.)n=-n;
  float df=sat(dot(n,normalize(vec3(.4,.3,.8)))),fr=pow(1.-sat(dot(n,-v)),3.);bool node=nd<.012;vec3 al=node?hot(h21(id.xy)*.7):mix(pal(.36),pal(.70),.5+.5*sin(x.z*TAU/SOLH-uFlow));
  vec3 c=al*al*(.12+1.05*df)+env(reflect(v,n))*(.25+.75*fr)*mix(vec3(1),film(sat(dot(n,-v)),1.9)*1.6,.6);if(node)c+=hot(.7)*.30*(1.+3.*uKick);return mix(fog*.6,c,exp(-t*t*.11))+gl;}

vec3 lichtenberg(vec2 p){                                          // dielectric breakdown: sparks grow where the solved field is strongest
  vec4 gx,gy,s=state(uv,gx,gy);float E=length(vec2(gx.x,gy.x)),cd=s.y,ht=s.z,t=staticInk(p,PX*1.5);vec3 c=mix(vec3(.006,.008,.03),LB[4]*.22,sat(s.x*1.1));
  float iso=abs(fract(s.x*14.-uTime*.25)-.5);c+=LB[1]*.12*smoothstep(.5-.03-E*7.,.5,iso)*(1.-cd);c+=mix(LB[4],LC[1],sat(E*14.))*sat(E*9.)*.55*(1.+uSnare);                 // equipotentials and field strength
  vec3 hotc=mix(LB[4]*.8,vec3(1.7,1.8,2.2),sat(ht*1.3));c+=hotc*sat(cd*1.9)*(.40+1.9*ht*ht+1.0*uKick);c+=LC[1]*.6*sat(cd)*exp(-ht*3.)*.35;c=mix(c,vec3(1.5,1.6,1.9)*(.55+.8*uKick)+LC[1]*.25,t);return c;}

// Hydrogen eigenstates (a0 = 1), normalised; phases turn at their true relative frequencies.
vec2 cm(vec2 a,vec2 b){return vec2(a.x*b.x-a.y*b.y,a.x*b.y+a.y*b.x);}
vec2 orb(int k,vec3 x,float r){vec2 z1=x.xy,z2=cm(z1,z1);
  if(k==0)return vec2(3.*x.z*x.z-r*r,0)*exp(-r/3.)*.002844;if(k==1)return vec2(x.z,0)*exp(-r*.5)*.09974;if(k==2)return z2*x.z*exp(-r*.25)*.0002249;if(k==3)return z1*x.z*exp(-r/3.)*.006965;
  if(k==4)return cm(z2,z2)*exp(-r*.2)*1.512e-6;if(k==5)return vec2(x.z*(80.-20.*r+r*r),0)*exp(-r*.25)*.0004929;if(k==6)return vec2(x.z*(5.*x.z*x.z-3.*r*r),0)*exp(-r*.25)*8.214e-5;return z2*(12.-r)*exp(-r*.25)*.000225;}
float lev(int k){float n=k==1?2.:(k==0||k==3)?3.:k==4?5.:4.;return -.5/(n*n);}
vec3 hydrogen(vec2 p){                                             // two states at a time, so the cloud really sloshes
  const int A[6]=int[6](0,2,6,7,4,5),B[6]=int[6](6,3,7,3,2,0);const float Rm[6]=float[6](30.9,27.4,33.3,30.9,39.8,35.0);const float G[6]=float[6](7488.,10151.,35147.,13910.,53357.,11423.);
  float u=uTime/6.5,f=fract(u);int i0=int(floor(u))%6;float w=PI*.5*(.5-.38*cos(TAU*f)),env1=smoothstep(0.,.10,f)*smoothstep(1.,.90,f),S=Rm[i0];
  float an=uSpin*.5;vec3 ro=vec3(sin(an)*3.,1.1*sin(uFlow*.21),cos(an)*3.),rd;look3(ro,vec3(0),p,2.5,rd);ro=ro.xzy;rd=rd.xzy;float b=dot(ro,rd),h=b*b-dot(ro,ro)+1.45;vec3 bg=mix(LA[0],LA[3],.5+.5*p.x)*.16*(1.2-.5*length(p))+stars(p,18.,.10)*.6;if(h<0.)return bg;
  h=sqrt(h);int N=int(56.+40.*uQ);float dt=2.*h/float(N),t=-b-h+dt*h21(gl_FragCoord.xy+fract(uTime)*61.);vec3 c=vec3(0);float T=1.;float w0=uTime*62.,pa=w0*lev(A[i0]),pb=w0*lev(B[i0]);vec2 ea=vec2(cos(pa),-sin(pa))*cos(w),eb=vec2(cos(pb),-sin(pb))*sin(w);
  for(int i=0;i<N;i++){vec3 x=(ro+rd*t)*S;x*=1.-.06*uKick;float r=length(x);vec2 q=cm(orb(A[i0],x,r),ea)+cm(orb(B[i0],x,r),eb);float P=dot(q,q)*G[i0]*env1;
    if(P>.004){float a=atan(q.y,q.x);vec3 k=mix(rainbow(a/TAU+.05),mix(LB[0],LC[7],.5+.5*cos(a)),.45);float sh=pow(.5+.5*cos(log2(P)*TAU*.8-uFlow*1.5),10.);float d=min(P,1.6);                  // shells of equal probability
      float o=1.-exp(-d*dt*9.);c+=T*(k*(d*dt*4.5+sh*smoothstep(.01,.12,P)*dt*2.4*(1.+1.5*uKick))+vec3(1.1)*pow(d,3.)*dt*.5);T*=1.-o*.75;if(T<.03)break;}t+=dt;}
  return bg*T+c;}

// ---- chapter 52: a wave function in three dimensions ----
vec4 qvol(vec3 g){g=clamp(g,vec3(.5),vec3(QG)-.5);float z=g.z-.5,k=min(floor(z),float(QG.z-2));vec2 S=vec2(textureSize(uSim,0));ivec3 a=ivec3(0,0,int(k));return mix(texture(uSim,(vec2(qat(a))+g.xy)/S),texture(uSim,(vec2(qat(a+ivec3(0,0,1)))+g.xy)/S),z-k);}
bool qBox(vec3 o,vec3 d,out float t0,out float t1){vec3 a=-o/d,b=(vec3(QG)-o)/d,m=min(a,b),M=max(a,b);t0=max(max(m.x,m.y),max(m.z,0.));t1=min(M.x,min(M.y,M.z));return t1>t0;}
// Walk the font pixels the ray crosses. n = face, f = hit point in font pixels.
float qLetters(vec3 o,vec3 d,out vec3 n,out vec3 f){vec3 O=qFont(o),D=vec3(d.x,-d.y,d.z)/qPix();n=vec3(0);f=vec3(0);float W=6.*float(qLen());vec3 a=(vec3(0,0,-1.2)-O)/D,b=(vec3(W,7,1.2)-O)/D,m=min(a,b),M=max(a,b);
  float t=max(m.x,max(m.y,m.z)),e=min(M.x,min(M.y,M.z));if(e<=max(t,0.))return -1.;vec3 N=t==m.z?vec3(0,0,-sign(D.z)):t==m.x?vec3(-sign(D.x),0,0):vec3(0,-sign(D.y),0);if(t<0.)t=0.;
  vec2 q=O.xy+D.xy*(t+1e-3),c=floor(q),st=sign(D.xy),dt=abs(1./D.xy),tn=t+(st*(c-O.xy-D.xy*t)+max(st,0.))*dt;
  for(int i=0;i<64;i++){if(qBit(ivec2(c))>.5){f=O+D*t;n=vec3(N.x,-N.y,N.z);return t;}if(tn.x<tn.y){t=tn.x;tn.x+=dt.x;c.x+=st.x;N=vec3(-st.x,0,0);}else{t=tn.y;tn.y+=dt.y;c.y+=st.y;N=vec3(0,-st.y,0);}if(t>e)break;}return -1.;}
// Emission and absorption along a ray through the wave.
vec3 qMarch(vec3 o,vec3 d,float t0,float t1,int N,float jit,inout float T){
  vec3 c=vec3(0);float dt=(t1-t0)/float(N),t=t0+dt*jit;const vec3 L=vec3(1.6,2.2,1.4);
  for(int i=0;i<N;i++){vec3 g=o+d*t;vec4 v=qvol(g);float P=dot(v.xy,v.xy),tr=max(v.w-P,0.);
    if(P+tr>.02){float D=P*P/(P+.35),a=atan(v.y,v.x);vec4 u=qvol(g+L);float rim=sat(.45+1.3*(P-dot(u.xy,u.xy))/(P+.15)),cr=pow(.5+.5*cos(a),5.);
      float s=1.-exp(-P*.75);vec3 e=qCol(s+.24*sin(g.x*.045+g.y*.07-g.z*.05+uFlow),a)*(.10+1.75*cr)*(.18+1.15*rim*rim)*(.25+.75*v.z)*D;e+=vec3(1.2,1.1,1.)*cr*pow(s,6.)*.35*D+qCol(.1,0.)*tr*.03;
      c+=T*e*dt*.075*(1.+.8*uKick);T*=exp(-D*(.30+1.0*cr)*dt*.060);if(T<.02)break;}
    t+=dt;}
  return c;}
vec3 quantumBox(vec2 p){
  vec3 ro,ta,rd;qCam(ro,ta);look3(ro,ta,p,2.0,rd);vec3 C=vec3(QG)*.5,o=ro/QS+C,X=texelFetch(uSim,ivec2(0,800),0).xyz*160.;float age=texelFetch(uSim,ivec2(1,800),0).x,t0,t1,J=h21(gl_FragCoord.xy+fract(uTime*7.)*91.);bool well=qWell();
  vec3 bg=mix(LA[0],LA[3],.5+.5*rd.x)*.10+stars(rd.xy*2.5+rd.z,17.,.12)*.6,c=vec3(0);float T=1.;
  if(qBox(o,rd,t0,t1)){int N=int(60.+44.*uQ);vec3 n,f;float th=qLetters(o,rd,n,f);
    vec3 q=o+rd*t1,e=min(q,vec3(QG)-q),w=e.x<=e.y&&e.x<=e.z?vec3(1,0,0):e.y<=e.z?vec3(0,1,0):vec3(0,0,1);                                      // back wall: a detector, lit by what arrives there
    vec3 in3=q-w*sign(q-C)*2.5;vec4 s=qvol(in3);float P=dot(s.xy,s.xy),er=min(max(min(e.x,e.y),min(max(e.x,e.y),e.z)),9.);bg+=qCol(1.-exp(-P),atan(s.y,s.x))*(.3+.7*pow(.5+.5*cos(atan(s.y,s.x)),4.))*min(P*P/(P+.2),1.5)*.40;
    vec2 gr=w.x>.5?q.yz:w.y>.5?q.xz:q.xy;vec2 gl=abs(fract(gr/10.-.5)-.5)*10.;bg+=LB[4]*.05*glow(min(gl.x,gl.y),.16)+LC[7]*glow(er,.45)*(.16+.5*uKick);
    if(th>0.&&th<t1){c=qMarch(o,rd,t0,th,N/2+8,J,T);vec3 g=o+rd*th,N3=n,r=reflect(rd,N3);
      vec2 cell=floor(f.xy-vec2(n.x,-n.y)*.01),fr=f.xy-cell;float s1=qPix(),ed;                                                            // distance to the nearest real edge of the letter
      if(abs(n.z)>.5){ed=9.;if(qBit(ivec2(cell)+ivec2(-1,0))<.5)ed=min(ed,fr.x);if(qBit(ivec2(cell)+ivec2(1,0))<.5)ed=min(ed,1.-fr.x);if(qBit(ivec2(cell)+ivec2(0,-1))<.5)ed=min(ed,fr.y);if(qBit(ivec2(cell)+ivec2(0,1))<.5)ed=min(ed,1.-fr.y);}else ed=1.2-abs(f.z);
      ed*=s1;vec4 v=qvol(g+N3*2.);float Pc=dot(v.xy,v.xy),k=pow(1.-sat(dot(-rd,N3)),4.);
      vec3 m=vec3(.012,.012,.03)+env(r)*(.10+.7*k)*mix(vec3(1),film(sat(dot(-rd,N3)),1.6)*1.5,.7);m+=qCol(1.-exp(-Pc),atan(v.y,v.x))*min(Pc,2.5)*.45*pow(.5+.5*cos(atan(v.y,v.x)),3.);                          // the wave pressed against the glass
      float R=1.,a0,a1;if(qBox(g+N3*.6,r,a0,a1))m+=qMarch(g+N3*.6,r,0.,a1,18,J,R)*(.45+.55*k);
      m+=(well?LC[0]:LC[1])*(glow(ed,.40)*1.5+glow(ed,1.8)*.30)*(.9+1.8*uKick);c+=T*m;T*=well?.72:.10;t0=th;}
    else N=N+8;
    c+=qMarch(o,rd,t0,t1,th>0.?N/2+8:N,J,T);}
  vec3 oc=X-o;float b=length(oc-rd*dot(oc,rd)),R=age*190.;float fl=exp(-age*5.);c+=(vec3(1.5,1.3,1.1)*glow(b,3.+R*.05)*2.2+LC[1]*exp(-pow((b-R)/(1.2+R*.022),2.))*1.6)*fl;                               // measured here
  return bg*T+c;}

// ---- chapter 53: exact hydrogen eigenstates of high order, driven from one to the next ----
// No grid: radial and polar parts come from tables of the closed formulas, the azimuth is computed on the spot.
vec4 olut(float x,int row){float f=clamp(x,0.,1.)*2047.;int i=int(min(floor(f),2046.));return mix(texelFetch(uSim,ivec2(i,row),0),texelFetch(uSim,ivec2(i+1,row),0),f-float(i));}
vec3 oA,oB,oK;vec2 oPa,oPb;float oS;                               // quantum numbers, mixing, phases, a0 per unit
void oInit(){float u=uCount/8.;int k=int(floor(u));oA=oState(k);oB=oState(k+1);float w=PI*.5*smoothstep(.40,1.,fract(u)),t=uTime*500.;
  float ea=.5/(oA.x*oA.x)*t,eb=.5/(oB.x*oB.x)*t;oPa=cos(w)*vec2(cos(ea),sin(ea));oPb=sin(w)*vec2(cos(eb),sin(eb));oK=vec3(w,fract(u),0);float ra=log(oRmax(oA)),rb=log(oRmax(oB)),rp=log(oRmax(oState(k-1))),f=fract(u);oS=exp(mix(mix(max(rp,ra),ra,smoothstep(0.,.30,f)),max(ra,rb),smoothstep(.30,.46,f)));}
vec2 oMul(vec2 a,vec2 b){return vec2(a.x*b.x-a.y*b.y,a.x*b.y+a.y*b.x);}
vec2 oAz(float m,float ph,float t){float a=m*ph,b=m*t*.10;return vec2(.80*cos(a-b)+.60*cos(-a+b),.80*sin(a-b)+.60*sin(-a+b));}  // +m and -m, split by a weak magnetic field: the petals precess
vec2 psiH(vec3 x){float r=length(x),ct=x.y/max(r,1e-5),ph=atan(x.z,x.x),R=r*oS;                                   // x in units where the cloud has radius 1; returns r psi
  vec2 a=vec2(0),b=vec2(0);if(oK.x<1.5707)a=oMul(oAz(oA.z,ph,uTime),oPa)*olut(R/oRmax(oA),0).x*olut(ct*.5+.5,1).x*step(R,oRmax(oA));if(oK.x>1e-4)b=oMul(oAz(oB.z,ph,uTime),oPb)*olut(R/oRmax(oB),2).x*olut(ct*.5+.5,3).x*step(R,oRmax(oB));return (a+b)*sqrt(oS);}
float dH(vec3 x){vec2 q=psiH(x);return dot(q,q);}
vec3 oCol(vec2 q,float s){float a=atan(q.y,q.x);vec3 k=mix(mix(vec3(.10,.05,1.),vec3(1.,.02,.42),smoothstep(-.9,.5,cos(a))),vec3(1.,.52,.08),smoothstep(.45,1.,cos(a)));return mix(k,vec3(.0,.70,.95),.45*pow(.5-.5*cos(a+.9),3.))*(.6+.6*s);}
vec3 oGrad(vec3 x,float d){const float e=.0022;return vec3(dH(x+vec3(e,0,0))-d,dH(x+vec3(0,e,0))-d,dH(x+vec3(0,0,e))-d)/e;}
vec3 oGlyphs(vec2 p){vec3 q=oK.y<.7?oA:oB;int c[10]=int[10](46,29,int(q.x)/10+16,int(q.x)%10+16,44,29,int(q.y)+16,45,29,int(q.z)+16);if(c[2]==16)c[2]=0;float h=.050,x=p.x+F.res.x/F.res.y-.07,s=h/7.,t=0.,X=0.;   // N= L= M=
  for(int i=0;i<10;i++){if(i==4||i==7)X+=4.*s;vec2 g=vec2((x-X)/s,3.5-(p.y+.80)/s);if(g.x>-1.&&g.x<6.)t=max(t,glyph(g,c[i],clamp(PX/s,.05,.5)));X+=6.*s;}return LC[1]*t*.9;}
vec3 eigenstate(vec2 p){
  oInit();float an=uSpin*.34,ds=3.05-.12*uKick;vec3 ro=vec3(sin(an)*cos(.35),sin(.38+.42*sin(uFlow*.15)),cos(an)*cos(.35));ro=normalize(ro)*ds;vec3 rd;look3(ro,vec3(0),p,3.05,rd);
  float tw=oK.y,drive=smoothstep(.36,.5,tw)*smoothstep(1.,.93,tw);vec3 bg=mix(vec3(.004,.006,.022),vec3(.03,.008,.05),.5+.5*rd.y)+stars(rd.xy*2.4+rd.z,17.,.12)*.6;
  bg+=mix(LC[1],LB[4],.5)*drive*pow(.5+.5*cos(p.x*46.-uTime*22.),12.)*exp(-p.y*p.y*14.)*(.10+.35*uKick);                                        // the laser that drives the transition
  float b=dot(ro,rd),h=b*b-dot(ro,ro)+1.;vec3 c=vec3(0);float T=1.;float core=length(ro-rd*b);
  if(h>0.){h=sqrt(h);float t0=-b-h,t1=-b+h;const vec3 L=vec3(-.46,.70,.54);
    float wa=an+.62+.25*sin(uFlow*.11),op=.80+.10*sin(uFlow*.21);vec3 n1=vec3(-cos(wa+op),0,sin(wa+op)),n2=vec3(cos(wa-op),0,-sin(wa-op));                                  // open wedge: points with n1.x > 0 and n2.x > 0 are cut away
    float a1=dot(n1,ro),d1=dot(n1,rd),a2=dot(n2,ro),d2=dot(n2,rd),c0=-1e3,c1=1e3;float x1=-a1/d1,x2=-a2/d2;if(d1>0.)c0=max(c0,x1);else c1=min(c1,x1);if(d2>0.)c0=max(c0,x2);else c1=min(c1,x2);vec3 fn=d1>0.?(d2>0.?n1:n2):(d2>0.?n1:(x1<x2?n1:n2));if(d1<0.&&d2>=0.)fn=n1;if(d2<0.&&d1>=0.)fn=n2;
    bool cut=c0<c1&&c1>t0&&c0<t1;int N=int(110.+70.*uQ);float dt=(t1-t0)/float(N),t=t0,dp=0.,iso=.62;bool faced=!cut;if(cut&&c0<=t0){t=c1;}
    for(int i=0;i<N;i++){
      if(!faced&&t>=c0-1e-5){if(t<c1)t=c1;faced=true;dp=0.;vec3 x=ro+rd*t;if(t<t1&&dot(x,x)<1.){                                                       // the cut face: the wave function laid open
          vec2 q=psiH(x);float D=dot(q,q),g=length(oGrad(x,D)-fn*dot(oGrad(x,D),fn)),px=PX*t/3.05,l=log2(D+1e-7),lw=g/(D+1e-6)*1.4427*px,A=smoothstep(.004,.05,D);
          float cn=1.-smoothstep(.0,1.,(abs(fract(l*.5)-.5)*2.-(1.-lw*1.6-.05))*-1./max(lw*1.4,.03));vec3 f=oCol(q,sat(D))*(.08+1.15*D/(D+.75))+vec3(1.1,.85,.6)*pow(D/(D+4.),2.)*.7;
          float a=atan(q.y,q.x);f*=.72+.45*cos(a*2.-uTime*2.);f+=mix(LC[1],vec3(1.),.3)*sat(cn)*.09*exp(-lw*1.2);f+=LC[1]*smoothstep(iso*.10+g*px*1.5,0.,abs(D-iso))*.9;f+=hot(.6)*exp(-abs(length(x)-fract(uCount)*1.1)*26.)*.6*uKick*sat(D*3.);
          c+=T*f*A;T*=1.-.93*A;if(T<.02)break;}}
      if(t>=t1)break;vec3 x=ro+rd*t;vec2 q=psiH(x);float D=dot(q,q);
      if(D>iso&&dp<iso&&dp>=0.){float lo=t-dt,hi=t;if(i==0||dp==0.&&i>0&&t-dt<c1&&t>=c1&&cut)lo=t;for(int k=0;k<5;k++){float m=.5*(lo+hi);if(dH(ro+rd*m)>iso)hi=m;else lo=m;}                    // a sheet of equal probability
        vec3 y=ro+rd*hi;q=psiH(y);float Dy=dot(q,q);vec3 g=oGrad(y,Dy),n=-normalize(g+1e-6);if(dot(n,rd)>0.)n=-n;float ndv=sat(dot(n,-rd)),fr=pow(1.-ndv,4.),df=sat(dot(n,L)),sh=1.;
        for(int k=1;k<7;k++){vec3 s=y+L*(.030+.055*float(k));if(dot(n1,s)>0.&&dot(n2,s)>0.)continue;sh*=1.-.34*smoothstep(iso*.5,iso*1.8,dH(s));}
        float ao=1.;for(int k=1;k<4;k++){float e=.022*float(k);ao*=1.-.30*smoothstep(iso*.3,iso*1.2,dH(y+n*e));}
        float a=atan(q.y,q.x),st=pow(.5+.5*cos(a),10.);vec3 al=oCol(q,.7),r=reflect(rd,n),hv=normalize(L-rd);
        vec3 f=al*al*(.10*ao+1.35*df*sh)+al*.16*pow(sat(dot(rd,L)*.5+.5),2.)*ao;f+=env(r)*(.10+.95*fr)*mix(vec3(1),film(ndv,1.4+.6*length(y))*1.7,.75)*ao;f+=vec3(1.5,1.4,1.3)*(pow(sat(dot(n,hv)),90.)*1.3+pow(sat(dot(n,hv)),14.)*.12)*sh;
        f+=(al+.25)*st*(.22+1.1*uKick);f+=LB[4]*fr*.35;float o=mix(.74,.97,fr);c+=T*f*o;T*=1.-o;if(T<.03)break;}
      float cr=pow(.5+.5*cos(atan(q.y,q.x)),4.);c+=T*oCol(q,.5)*min(D,3.)*(.20+cr)*dt*.55*(1.+uKick);T*=exp(-min(D,3.)*dt*.35);dp=D;t+=dt;}
  }
  c+=bg*T;c+=vec3(1.4,1.2,1.)*glow(core,.006)*(.35+.9*uKick)*mix(.15,1.,T);                                                                       // the proton
  float fl=fract(uCount/8.)*8./2.;c+=mix(LC[1],vec3(1.),.4)*exp(-pow((length(p)-fl*2.2)/(.012+fl*.03),2.))*exp(-fl*3.2)*.8;                        // photon leaves when the jump is complete
  return c+oGlyphs(p);}

void main(){
  vec2 p=(uv*2.-1.)*vec2(F.res.x/F.res.y,1.);PX=2./F.res.y;vec3 c=vec3(0);
  switch(kScene){
    case 0:c=plasma(p);break;case 1:c=tunnel(p);break;case 2:c=balls(p);break;case 3:c=voxel(p);break;case 4:c=particles(p);break;case 5:c=fractal(p);break;
    case 6:c=gridScene(p);break;case 7:c=rings(p);break;case 8:c=kaleido(p);break;case 9:c=rotozoom(p);break;case 10:c=fire(p);break;case 11:c=interference(p);break;
    case 12:c=vectorStorm(p);break;case 13:c=credits(p);break;case 14:c=finale(p);break;case 15:c=starfield(p);break;case 16:c=fluid(p);break;case 17:c=icosa(p);break;
    case 18:c=warpScene(p);break;case 19:c=prism(p);break;case 20:c=lissajous(p);break;case 21:c=orbits(p);break;case 22:c=datastream(p);break;case 23:c=quantum(p);break;
    case 24:c=mirrorBall(p);break;case 25:c=galaxy(p);break;case 26:c=fireworks(p);break;case 27:c=waveform(p);break;case 28:c=spectrum3d(p);break;case 29:c=nebula(p);break;
    case 30:c=copper(p);break;case 31:c=twister(p);break;case 32:c=blackhole(p);break;case 33:c=cavern(p);break;case 34:c=ocean(p);break;case 35:c=glenz(p);break;
    case 36:c=turing(p);break;case 37:c=hyperbolic(p);break;case 38:c=waveFunction(p);break;case 39:case 42:c=s3Scene(p);break;case 40:c=pendula(p);break;case 41:c=phason(p);break;case 43:c=honeycomb(p);break;
    case 44:c=wormhole(p);break;case 45:c=dendrite(p);break;case 46:c=lightspeed(p);break;case 47:c=superfluid(p);break;case 48:c=solScene(p);break;case 49:c=lichtenberg(p);break;case 50:c=hydrogen(p);break;case 51:c=quantumBox(p);break;case 52:c=eigenstate(p);break;
  }
  fragColor=vec4(clamp(c,0.,48.),1.);   // clamp also turns a stray NaN into 0 before it can reach bloom/feedback
}
