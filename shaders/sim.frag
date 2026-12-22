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

void main(){
  int pass=kScene&15;bool fire=kScene>=16;A2=vec2(F.res.z/F.res.w,1.)*2.;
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
