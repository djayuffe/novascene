// Simulation passes. kScene & 15 = pass, kScene >= 16 = fire instead of dye.
// Lengths are p units (screen height 2), time in seconds, fixed step.
TEX(2) uniform sampler2D uS0;
TEX(3) uniform sampler2D uS1;
const float DT=1./60.;
vec4 S0(vec2 q){return texture(uS0,rt(q));}
vec4 S1(vec2 q){return texture(uS1,rt(q));}
vec2 A2;                                       // p extent of the domain
vec2 back(vec2 q,vec2 v){return q-v*DT/A2;}
float curl(vec2 q,vec2 e,float h){return (S0(q+vec2(e.x,0)).y-S0(q-vec2(e.x,0)).y-S0(q+vec2(0,e.y)).x+S0(q-vec2(0,e.y)).x)/(2.*h);}
float blob(vec2 d,float r){return exp(-dot(d,d)/(r*r));}
void jet(int i,out vec2 o,out vec2 dir){float f=float(i),a=uFlow*(.55+.13*f)*(i%2==0?1.:-1.)+f*1.57;o=vec2(cos(a)*A2.x*.32,sin(a*1.3+f)*.55);dir=normalize(vec2(-o.y,o.x)*(i%2==0?1.:-1.)-.55*o);}

vec3 shape(int k,vec4 h){                      // targets the particle cloud morphs between
  float a=h.x*TAU,z=h.y*2.-1.,s=sqrt(1.-z*z);
  if(k==0)return vec3(s*cos(a),z,s*sin(a))*1.15;
  if(k==1){float b=h.y*TAU,r=.95+.34*cos(b);return vec3(r*cos(a),.34*sin(b),r*sin(a));}
  if(k==2){float t=a*2.,b=h.y*TAU;vec3 c=vec3((2.+cos(1.5*t))*cos(t),sin(1.5*t),(2.+cos(1.5*t))*sin(t))*.42;return c+.10*vec3(cos(b),sin(b),cos(b+a));}
  if(k==3){vec3 c=vec3(h.x,h.y,h.z)*2.-1.;float m=max(abs(c.x),max(abs(c.y),abs(c.z)));return c/m*.85;}
  float t=h.x*8.-4.;float b=t*2.2+(h.y<.5?0.:PI);return h.z<.18?vec3(mix(-cos(t*2.2),cos(t*2.2),h.y)*.55,t*.42,mix(-sin(t*2.2),sin(t*2.2),h.y)*.55):vec3(cos(b)*.55,t*.42,sin(b)*.55);}

// The Born rule for free: the particles are distributed as |psi|^2, so picking one of them is a measurement of position.
vec3 qMeasure(sampler2D bodies,float ep){vec4 x=texelFetch(bodies,ivec2(h22(vec2(ep,7.3))*256.),0);return x.w<.5?vec3(24.,40.,40.):clamp(x.xyz,vec3(15.),vec3(QG)-15.);}
vec3 qKick(vec3 X,float ep){vec3 h=vec3(h22(vec2(ep,1.7)),h11(ep+.31))-.5,d=vec3(QG)*.5+h*vec3(50.,30.,30.)-X;return normalize(d*vec3(1.,1.,.8)+h*4.)*(qWell()?.45:.72);}
vec3 qBody(vec3 X,ivec2 id,float ep){vec2 a=h22(vec2(id)+ep*3.1),b=h22(vec2(id)*1.3+ep*5.7+31.);float r=sqrt(-2.*log(max(a.x,1e-6))),s=sqrt(-2.*log(max(b.x,1e-6)));return clamp(X+2.9698*vec3(r*cos(TAU*a.y),r*sin(TAU*a.y),s*cos(TAU*b.y)),vec3(1.),vec3(QG)-1.);}
vec2 qbody(ivec3 g){return any(lessThan(g,ivec3(0)))||any(greaterThanEqual(g,QG))?vec2(0):texelFetch(uS1,qat(g),0).xy;}
#define QT(a,b,c) qpsi(g+ivec3(a,b,c))
vec2 qpsi(ivec3 g){return any(lessThan(g,ivec3(0)))||any(greaterThanEqual(g,QG))?vec2(0):texelFetch(uS0,qat(g),0).xy;}
ivec2 i_;                                      // this texel
#define TX(a,b) texelFetch(uS0,clamp(i_+ivec2(a,b),ivec2(0),textureSize(uS0,0)-1),0)
vec3 ice(int x,int y){                         // anisotropic gradient energy with six-fold symmetry: eps^2, eps eps' f_y, eps eps' f_x
  vec2 g=vec2(TX(x+1,y).x-TX(x-1,y).x,TX(x,y+1).x-TX(x,y-1).x)/.06;float th=dot(g,g)>1e-8?atan(g.y,g.x):0.,ep=.01*(1.+.040*cos(6.*(th-1.5708))),de=-.01*.240*sin(6.*(th-1.5708));return vec3(ep*ep,ep*de*g.y,ep*de*g.x);}
vec4 swing(vec4 s){float d=s.x-s.y,k=3.-cos(2.*d),g=9.81,sd=sin(d),cd=cos(d);
  return vec4(s.zw,(-3.*g*sin(s.x)-g*sin(s.x-2.*s.y)-2.*sd*(s.w*s.w+s.z*s.z*cd))/k,2.*sd*(2.*s.z*s.z+2.*g*cos(s.x)+s.w*s.w*cd)/k);}

void main(){
  i_=ivec2(gl_FragCoord.xy);int pass=kScene>=32?kScene:kScene&15;bool fire=kScene==16||kScene==20;A2=vec2(F.res.z/F.res.w,1.)*2.;
  vec2 p=(uv-.5)*A2,e=1./vec2(textureSize(uS0,0));float h=2.*e.y;vec4 o=vec4(0,0,0,1);
  if(pass==0){                                 // velocity: RK2 advection, vorticity confinement, forces
    vec2 v=S0(uv).xy;v=S0(uv-v*DT*.5/A2).xy;v=S0(back(uv,v)).xy;
    float w=curl(uv,e,h);vec2 g=vec2(abs(curl(uv+vec2(e.x,0),e,h))-abs(curl(uv-vec2(e.x,0),e,h)),abs(curl(uv+vec2(0,e.y),e,h))-abs(curl(uv-vec2(0,e.y),e,h)));
    g/=length(g)+1e-3;v+=DT*(fire?14.:2.5)*h*vec2(g.y,-g.x)*w;
    if(fire){vec4 d=S1(uv);v.y+=DT*(5.2*d.x-.5*d.y);v.x+=DT*1.4*d.x*(noise(vec2(p.x*3.,p.y*3.-uTime*2.))-.5)*4.;v*=.996;}
    else{for(int i=0;i<4;i++){vec2 c,dir;jet(i,c,dir);v+=DT*dir*blob(p-c,.13)*(9.+16.*spec(i*9+2));}
      v+=DT*p/(length(p)+.12)*blob(p,.45)*8.*uKick;v*=.9985;}
    vec2 b=smoothstep(vec2(0),e*3.,uv)*smoothstep(vec2(0),e*3.,1.-uv);v*=vec2(b.x,b.y);
    o.xy=clamp(v,-6.,6.);
  }else if(pass==1){                           // divergence; last pressure is the first guess
    o.x=S1(uv).x*.85;o.y=(S0(uv+vec2(e.x,0)).x-S0(uv-vec2(e.x,0)).x+S0(uv+vec2(0,e.y)).y-S0(uv-vec2(0,e.y)).y)/(2.*h);
  }else if(pass==2){                           // one Jacobi sweep of the Poisson equation
    vec2 c=S0(uv).xy;o.y=c.y;o.x=.25*(S0(uv+vec2(e.x,0)).x+S0(uv-vec2(e.x,0)).x+S0(uv+vec2(0,e.y)).x+S0(uv-vec2(0,e.y)).x-h*h*c.y);
  }else if(pass==3){                           // subtract the gradient: divergence-free again
    o.xy=S0(uv).xy-vec2(S1(uv+vec2(e.x,0)).x-S1(uv-vec2(e.x,0)).x,S1(uv+vec2(0,e.y)).x-S1(uv-vec2(0,e.y)).x)/(2.*h);
  }else if(pass==4){                           // carry dye, or heat (x), soot (y)
    vec2 v=S1(uv).xy;v=S1(uv-v*DT*.5/A2).xy;vec4 d=S0(back(uv,v));
    if(fire){float T=max(d.x-DT*(.22+.95*d.x*d.x),0.);float S=d.y*.992+DT*1.1*smoothstep(.10,.35,T)*smoothstep(.75,.35,T);
      float base=smoothstep(.05,.0,abs(p.y+.60))*smoothstep(A2.x*.40,A2.x*.28,abs(p.x));
      float fuel=smoothstep(.36,.75,noise(vec2(p.x*6.,uTime*2.6))*.65+noise(vec2(p.x*17.+9.,uTime*4.))*.35+.30*specAt(abs(p.x)*.45)+.22*uKick);
      T=max(T,base*fuel*(1.05+.45*uKick));o=vec4(T,S,0,1);}
    else{d.rgb*=.9950;for(int i=0;i<4;i++){vec2 c,dir;jet(i,c,dir);vec3 k=palL((i*2+look(16))%8,.40+.12*sin(uTime*.5+float(i)));d.rgb+=DT*k*blob(p-c,.075)*(6.+9.*spec(i*9+2));}
      d.rgb+=DT*palL(look(16),.62)*blob(p,.16)*3.5*uKick*uKick;o.rgb=min(d.rgb,6.);}
  }else if(pass==5){                           // u_tt = c^2 lap u - k u_t, absorbing border
    vec2 c=S0(uv).xy;float l=(S0(uv+vec2(e.x,0)).x+S0(uv-vec2(e.x,0)).x+S0(uv+vec2(0,e.y)).x+S0(uv-vec2(0,e.y)).x)*(2./3.)
      +(S0(uv+e).x+S0(uv-e).x+S0(uv+vec2(e.x,-e.y)).x+S0(uv+vec2(-e.x,e.y)).x)*(1./6.)-c.x*(10./3.);
    float dt=DT/4.,C=.78*dt/h;float n=c.x+(c.x-c.y)*.9975+C*C*l;
    vec2 a=vec2(sin(uFlow*.31)*.8,cos(uFlow*.43)*.55),b=vec2(cos(uFlow*.27)*.9,sin(uFlow*.37)*.55);
    n+=dt*dt*120.*(blob(p-a,.07)*sin(TAU*2.6*uTime)*(.7+1.4*uBass)+blob(p-b,.07)*sin(TAU*3.3*uTime)*(.7+1.4*uMelody));
    vec2 k=(h22(vec2(floor(uTime/1.92),3.))-.5)*A2*.8;n-=dt*dt*300.*blob(p-k,.10)*uKick;
    vec2 s=smoothstep(vec2(0),vec2(.05),uv)*smoothstep(vec2(0),vec2(.05),1.-uv);float k2=mix(.985,1.,s.x*s.y);   // sponge: walls absorb most of the wave
    o.xy=vec2(clamp(n,-2.,2.),c.x)*k2;
  }else if(pass==8){                           // Gray-Scott reaction: two chemicals, one eats the other; the scroller feeds it
    ivec2 i=ivec2(gl_FragCoord.xy),S=textureSize(uS0,0)-1;vec4 s=texelFetch(uS0,i,0);if(s.w<.5)s=vec4(1,0,0,1);
    vec4 n1=TX(1,0),n2=TX(-1,0),n3=TX(0,1),n4=TX(0,-1),n5=TX(1,1),n6=TX(-1,1),n7=TX(1,-1),n8=TX(-1,-1);
    vec2 l=(n1.w<.5?vec2(0):.2*(n1.xy+n2.xy+n3.xy+n4.xy)+.05*(n5.xy+n6.xy+n7.xy+n8.xy)-s.xy);float ink=scrollInk(p,.02),z=noise(p*1.3+vec2(uTime*.10,-uTime*.07));
    float f=mix(.030+.026*z,.0545,ink),k=mix(.0610+.0045*smoothstep(.40,.85,z),.0620,ink),r=s.x*s.y*s.y;      // spots, worms or slow death around the letters, coral inside
    s.xy+=vec2(l.x-r+f*(1.-s.x),.5*l.y+r-(f+k)*s.y);float seed=ink*step(.985,h21(vec2(i)+floor(uTime*7.)*13.));s.y=mix(s.y,.6,seed);
    s.y*=1.-.05*uKick*smoothstep(.07,.0,abs(length(p)-uPhase*2.4));o=vec4(clamp(s.xy,0.,1.),0,1);
  }else if(pass==9||pass==10){                 // i psi_t = -1/2 lap psi + V psi, Visscher's leapfrog: real part, then imaginary
    ivec2 i=ivec2(gl_FragCoord.xy),S=textureSize(uS0,0)-1;vec4 s=texelFetch(uS0,i,0);const float dt=.44,K=.55,E=.14748;
    vec2 sum=TX(1,0).xy+TX(-1,0).xy+TX(0,1).xy+TX(0,-1).xy;vec2 x=(uv-.5)*vec2(S+1);float V=.115*scrollInk(p,.02);vec2 Hs=(2.+V)*s.xy-.5*sum;
    float hh=float(S.y+1),T=s.z*dt*E;vec2 a=x-vec2(0.,-.40*hh),b=x-vec2(-.42*float(S.x+1),0.);                                          // two guns: up on the kick, right on the snare
    float ga=exp(-a.y*a.y/180.-a.x*a.x/(hh*hh*.30))*(.10+1.*uKick)*.045,gb=exp(-b.x*b.x/180.-b.y*b.y/(hh*hh*.05))*(.10+1.2*uSnare)*.045;
    if(pass==9){s.x+=dt*(Hs.y+ga*cos(K*a.y-T)+gb*cos(K*b.x-T));}else{s.y+=dt*(-Hs.x+ga*sin(K*a.y-T)+gb*sin(K*b.x-T));s.z=mod(s.z+1.,TAU*8./(dt*E));}
    vec2 w=min(uv,1.-uv)*vec2(S+1);float ab=1.-.030*(1.-smoothstep(0.,44.,min(w.x,w.y)));s.xy=clamp(s.xy*ab,-6.,6.);o=s;                   // absorbing frame
  }else if(pass==11){                          // double pendulum (equal rods and masses), two RK4 steps
    vec4 s=texelFetch(uS0,ivec2(gl_FragCoord.xy),0);float cyc=fract(uTime/13.);if(dot(s,s)==0.||cyc*13.<.10)s=vec4((uv-.5)*vec2(TAU*1.25,TAU),0,0);
    for(int n=0;n<2;n++){vec4 a=swing(s),b=swing(s+a*DT*.25),c=swing(s+b*DT*.25),d=swing(s+c*DT*.5);s+=(a+2.*b+2.*c+d)*DT/12.;}s.xy=mod(s.xy+PI,TAU)-PI;o=s;
  }else if(pass==12){                          // Kobayashi's phase field: x ice, y temperature (0 = undercooled, 1 = melting point), z when it froze
    vec4 s=TX(0,0);float seed=staticInk(p,.012),cyc=fract(uTime/14.);bool melt=cyc>.94;if(s.w<.5)s=vec4(seed,0,0,1);
    const float H=.03,TAUF=3e-4,D2=1.6e-4;vec3 a=ice(1,0),b=ice(-1,0),c=ice(0,1),d=ice(0,-1),m0=ice(0,0);vec4 E=TX(1,0),W=TX(-1,0),N=TX(0,1),S1_=TX(0,-1);
    if(E.w<.5){o=s;}else{vec2 l=((E.xy+W.xy+N.xy+S1_.xy)*(2./3.)+(TX(1,1).xy+TX(-1,1).xy+TX(1,-1).xy+TX(-1,-1).xy)/6.-s.xy*(10./3.))/(H*H);vec2 g=vec2(E.x-W.x,N.x-S1_.x)/(2.*H);
      float mm=melt?-.49:.9/PI*atan(10.*(1.-s.y)),r=h21(vec2(i_)+fract(uTime*7.3)*311.)-.5,f=s.x;
      float df=D2/TAUF*(-(a.y-b.y)/(2.*H)+(c.z-d.z)/(2.*H)+m0.x*l.x+dot(vec2(a.x-b.x,c.x-d.x)/(2.*H),g)+f*(1.-f)*(f-.5+mm+.02*r));
      f=clamp(f+df,0.,1.);if(!melt)f=max(f,seed);float T=s.y+D2*l.y+1.75*(f-s.x);if(melt)T=mix(T,cyc>.985?0.:1.2,.02);s.z=s.x<.5&&f>=.5?cyc*14.:s.z;o=vec4(f,clamp(T,-.5,2.),s.z,1);}
  }else if(pass==13||pass==14){                // Gross-Pitaevskii: Schrodinger plus repulsion between the atoms, slightly damped
    vec4 s=TX(0,0);const float dt=.42,mu=.09,ga=.035;float ink=scrollInk(p,.045);if(s.w<.5)s=vec4(1.-ink,0,0,1);
    vec4 n1=TX(1,0),n2=TX(-1,0),n3=TX(0,1),n4=TX(0,-1);if(n1.w<.5){o=s;}else{vec2 k=p-(h22(vec2(floor(uCount/4.),9.))-.5)*A2*.8;
    float V=.30*ink+.10*uKick*blob(k,.07);vec2 Hs=(2.+V-mu+mu*dot(s.xy,s.xy))*s.xy-.5*(n1.xy+n2.xy+n3.xy+n4.xy);
    if(pass==13)s.x+=dt*(Hs.y-ga*Hs.x);else s.y-=dt*(Hs.x+ga*Hs.y);s.xy=clamp(s.xy,-3.,3.);o=s;}
  }else if(pass==15){                          // dielectric breakdown: relax the potential, let sparks jump where it is steep
    vec4 s=TX(0,0);float el=staticInk(p,.012),cyc=fract(uTime/9.),edge=min(min(uv.x,1.-uv.x)*A2.x,min(uv.y,1.-uv.y)*A2.y);if(s.w<.5||cyc*9.<.12)s=vec4((1.-el)*(1.-.9*min(edge,1.)),0,0,1);
    vec4 n1=TX(1,0),n2=TX(-1,0),n3=TX(0,1),n4=TX(0,-1),n5=TX(1,1),n6=TX(-1,1),n7=TX(1,-1),n8=TX(-1,-1);
    float f=n1.w<.5?s.x:.2*(n1.x+n2.x+n3.x+n4.x)+.05*(n5.x+n6.x+n7.x+n8.x);float near=n1.y+n2.y+n3.y+n4.y+n5.y+n6.y+n7.y+n8.y,el2=near>.5?0.:staticInk(p,.03);          // sparks around this texel; the electrode counts too
    if(el>.5||s.y>.5)f=0.;else if(edge<e.y*3.)f=1.;
    if(mod(s.w,6.)<.5&&s.y<.5&&el<.5&&(el2>.12||near>.5&&near<1.5)){float w=cyc*9.<.5?0.:min(40.*f*f*f,.13)*(.45+.9*uKick+.4*uEnergy)*(near<.5?.012:1.);if(h21(vec2(i_)+vec2(s.w*1.37,floor(uTime*60.)*.731))<w){s.y=1.;s.z=1.6;f=0.;}}
    float hn=max(max(max(n1.z,n2.z),max(n3.z,n4.z)),max(max(n5.z,n6.z),max(n7.z,n8.z)));if(s.y>.5)s.z=max(s.z*.996,hn*.978);                     // a new branch heats the channel behind it
    o=vec4(f,s.y,s.z,1.+mod(s.w,4000.));
  }else if(pass==32||pass==33){                // Schrodinger in 3D: seven-point Laplacian, letters as walls or wells, hard box
    vec4 s=texelFetch(uS0,i_,0);float ep=qEpoch();bool fresh=pass==32&&abs(s.w-ep)>.5;vec3 X=vec3(0);if(fresh)X=qMeasure(uS1,ep);
    if(i_.y>=800){if(fresh)s=i_.x==1?vec4(uTime,0,0,ep):vec4(X,ep);o=s;}
    else{ivec3 g=ivec3(i_.x%160,i_.y%80,i_.x/160+8*(i_.y/80));vec3 c=vec3(g)+.5;
      if(fresh){vec3 d=c-X;vec3 k=qKick(X,ep);float A=exp(-dot(d,d)/35.28),ph=dot(k,d);o=vec4(A*cos(ph),A*sin(ph),qInk(c)*(qWell()?-.42:.55),ep);}                // sigma 4.2 cells, now moving with momentum k
      else{const float dt=.28;vec2 l=QT(1,0,0)+QT(-1,0,0)+QT(0,1,0)+QT(0,-1,0)+QT(0,0,1)+QT(0,0,-1);vec2 Hs=(3.+s.z)*s.xy-.5*l;if(pass==32)s.x+=dt*Hs.y;else s.y-=dt*Hs.x;o=s;}}
  }else if(pass==34){                          // what the picture needs: psi, light reaching each cell from above, afterglow
    vec4 s=texelFetch(uS0,i_,0);if(i_.y>=800)o=vec4(i_.x==1?vec3(max(uTime-s.x,0.)):s.xyz/160.,1);
    else{int y=i_.y%80;float P=dot(s.xy,s.xy),G=qGain(max(uTime-texelFetch(uS0,ivec2(1,800),0).x,0.)),S=0.;for(int k=1;k<5;k++)if(y+k<80){vec2 q=texelFetch(uS0,i_+ivec2(0,k),0).xy;S+=dot(q,q);}
      float up=y+4<80?texelFetch(uS1,i_+ivec2(0,4),0).z:1.;vec4 v=texelFetch(uS1,i_,0);o=vec4(s.xy*sqrt(G),up*exp(-.045*min(S*G,20.)),max(P*G,v.w*.93));}
  }else if(pass==35){                          // where each particle was torn from, and when
    ivec2 id=i_;vec4 x=texelFetch(uS0,id,0),v=texelFetch(uS1,id,0);float ep=qEpoch();if(abs(floor(x.w)-ep)>.5){vec3 n=qBody(qMeasure(uS0,ep),id,ep);v=vec4(x.w<.5?vec3(0):x.xyz-n,uTime);}o=v;
  }else if(pass==36){                          // Bohmian mechanics: every particle follows the probability current, so the cloud stays |psi|^2
    ivec2 id=i_;vec4 x=texelFetch(uS0,id,0);float ep=qEpoch(),ph=.5;if(abs(floor(x.w)-ep)>.5)x.xyz=qBody(qMeasure(uS0,ep),id,ep);
    else for(int n=0;n<2;n++){vec3 y=clamp(x.xyz-.5,vec3(-.499),vec3(QG)-.501),e;ivec3 b=ivec3(floor(y));vec3 f=y-vec3(b);float P=0.;vec2 q=vec2(0);
      for(int k=0;k<8;k++){ivec3 h=ivec3(k&1,(k>>1)&1,k>>2);vec3 w=mix(1.-f,f,vec3(h));vec2 z=qbody(b+h);float m=w.x*w.y*w.z;P+=m*dot(z,z);q+=m*z;}
      for(int d=0;d<3;d++){ivec3 u=ivec3(d==0,d==1,d==2);vec3 g=y-.5*vec3(u);ivec3 c=ivec3(floor(g));vec3 r=g-vec3(c);float J=0.;                                        // current through the faces between cells, as the solver moves it
        for(int k=0;k<8;k++){ivec3 h=ivec3(k&1,(k>>1)&1,k>>2);vec3 w=mix(1.-r,r,vec3(h));vec2 z0=qbody(c+h),z1=qbody(c+h+u);J+=w.x*w.y*w.z*(z0.x*z1.y-z0.y*z1.x);}e[d]=J/max(P,1e-12);}
      x.xyz=clamp(x.xyz+clamp(e,vec3(-3.),vec3(3.))*.42,vec3(.02),vec3(QG)-.02);ph=atan(q.y,q.x)/TAU+.5;}
    o=vec4(x.xyz,ep+.05+.9*ph);
  }else if(pass==37){                          // tables of r R_nl(r) and of the normalised associated Legendre function, for this state and the next
    vec3 s=oState(int(floor(uCount/8.))+i_.y/2);float u=float(i_.x)/2047.,v;
    if(i_.y%2==0){float r=u*oRmax(s),q=2.*r/s.x,N=s.x-s.y-1.,al=2.*s.y+1.,L0=1.,L1=1.+al-q,lg=0.;if(N<.5)L1=1.;for(float k=1.;k<N-.5;k+=1.){float L2=((2.*k+1.+al-q)*L1-(k+al)*L0)/(k+1.);L0=L1;L1=L2;}
      for(float k=N+1.;k<s.x+s.y+.5;k+=1.)lg-=log(k);lg=.5*(lg+3.*log(2./s.x)-log(2.*s.x));v=r*L1*exp(s.y*log(max(q,1e-9))-.5*q+lg);}
    else{float x=u*2.-1.,m=s.z,a=1.;for(float k=1.;k<m+.5;k+=1.)a*=(2.*k+1.)/(2.*k);float P0=sqrt(a)*pow(max(1.-x*x,0.),.5*m),P1=x*sqrt(2.*m+3.)*P0;                 // normalised so that the mean of |Y|^2 over the sphere is 1
      for(float l=m+2.;l<s.y+.5;l+=1.){float c=sqrt((4.*l*l-1.)/(l*l-m*m)),d=sqrt(((l-1.)*(l-1.)-m*m)/(4.*(l-1.)*(l-1.)-1.));float P2=c*(x*P1-d*P0);P0=P1;P1=P2;}v=P1;}
    o=vec4(v,0,0,1);
  }else{                                       // particles: texel = body, no filtering
    ivec2 id=ivec2(gl_FragCoord.xy);vec4 x=texelFetch(uS0,id,0),v=texelFetch(uS1,id,0);vec2 q=vec2(id);vec4 r=vec4(h22(q+.5),h22(q*1.7+91.));
    if(pass==6){if(x.w<.5){o=vec4(0,0,0,1);}
      else{float k=uTime/7.;int s=int(floor(k))%5;float hold=smoothstep(.0,.25,fract(k));vec3 t=shape(s,r);t.xz=rot(uSpin*.35)*t.xz;
        vec3 f=(t-x.xyz)*(2.+9.*hold*(.6+.8*r.w));vec3 w=x.xyz*2.1+uTime*.35;
        f+=(vec3(sin(w.z)+cos(w.y),sin(w.x)+cos(w.z),sin(w.y)+cos(w.x)))*(1.9-1.2*hold);                    // ABC flow, divergence-free
        float R=length(x.xyz)+.05;f+=x.xyz/R*uKick*(6.+26.*r.z*r.z);v.xyz=(v.xyz+DT*f)*exp(-DT*2.1);o=vec4(clamp(v.xyz,-9.,9.),1.);}}
    else{if(x.w<.5){vec3 d=shape(0,r);o=vec4(d*(1.5+1.5*r.w),1.);}else o=vec4(clamp(x.xyz+DT*v.xyz,-6.,6.),1.);}
  }
  fragColor=o;}
