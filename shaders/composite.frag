// Scene A/B -> one HDR frame: chapter transition, feedback trails, global accents.
TEX(2) uniform sampler2D uA;        // current chapter
TEX(3) uniform sampler2D uB;        // previous chapter (valid while mixing)
TEX(4) uniform sampler2D uPrev;     // last composite, for trails
vec3 A(vec2 q){return texture(uA,rt(clamp(q,0.001,.999))).rgb;}
vec3 B(vec2 q){return texture(uB,rt(clamp(q,0.001,.999))).rgb;}
// Edge antialiasing (FXAA) on the chapter image, in a tone-compressed space so HDR edges resolve too.
vec3 C(vec2 q){vec3 c=A(q);return c/(1.+max(c.r,max(c.g,c.b)));}
vec3 AA(vec2 q){vec2 t=1./F.res.xy;const vec3 L=vec3(.299,.587,.114);vec3 m=C(q);
  vec2 u=t*.5;float a=dot(C(q+u*vec2(-1,1)),L),b=dot(C(q+u),L),c=dot(C(q-u),L),d=dot(C(q+u*vec2(1,-1)),L),e=dot(m,L),lo=min(e,min(min(a,b),min(c,d))),hi=max(e,max(max(a,b),max(c,d)));
  if(hi-lo<max(.03,hi*.12))return A(q);
  vec2 g=vec2(-((a+b)-(c+d)),(a+c)-(b+d));g=clamp(g/(min(abs(g.x),abs(g.y))+max((a+b+c+d)*.03,.008)),-8.,8.)*t;
  vec3 x=.5*(C(q-g*.1667)+C(q+g*.1667)),y=x*.5+.25*(C(q-g*.5)+C(q+g*.5));float l=dot(y,L);vec3 o=(l<lo||l>hi)?x:y;return o/max(1.-max(o.r,max(o.g,o.b)),.02);}
float trail(int s){                 // how much light each chapter leaves behind, per 1/60 s
  if(s==12||s==20)return .90;if(s==8)return .72;return 0.;}
void main(){
  float asp=F.res.z/F.res.w;vec2 p=(uv*2.-1.)*vec2(asp,1.);vec3 c;float m=sat(F.show.x);int s=int(F.ids.x);
  // Shock waves: every kick bends the picture outward, every new section harder.
  float R0=length(p),k0=R0-uPhase*2.6,k1=R0-(1.-F.show.y)*2.4;vec2 bend=p/max(R0,.05)*(.020*uKick*exp(-k0*k0*60.)+.045*F.show.y*step(.001,F.show.y)*exp(-k1*k1*45.));
  if(m>=.999)c=AA(uv-bend/vec2(asp,1.)*.5);
  else{
    int k=int(F.ids.w);float e=smoothstep(0.,1.,m),bump=4.*m*(1.-m);vec3 edge=palL(look(s),.45)*2.2;
    if(k==0){vec2 n=normalize(vec2(1.,.35));float d=dot(p,n)/(asp+.35)+.10*noise(p*6.)-(e*2.5-1.25);c=mix(A(uv),B(uv),smoothstep(-.03,.03,d))+edge*glow(d,.02);}
    else if(k==1){float r=length(p)-e*2.3;c=mix(A(uv),B(uv-normalize(p+1e-4)*.05*exp(-abs(r)*7.)),smoothstep(-.02,.02,r))+edge*glow(r,.03);}
    else if(k==2){vec2 q=uv-.5;c=vec3(0);for(int i=0;i<8;i++){float z=1.-bump*.045*float(i);c+=mix(B(.5+q*z*(1.-.45*e)),A(.5+q*z*(1.35-.35*e)),e);}c/=8.;c*=1.+bump*.25;}
    else if(k==3){float b=floor(uv.y*28.);float j=(h11(b+floor(uTime*18.))-.5)*bump*.35;vec2 q=vec2(fract(uv.x+j),uv.y);float w=step(h11(b*1.7+3.),e);vec3 x=mix(B(q),A(q),w),y=mix(B(q+vec2(.02*bump,0)),A(q+vec2(.02*bump,0)),w);c=vec3(y.r,x.g,x.b);}
    else if(k==4){vec2 g=vec2(16.*asp,16.);vec2 id=floor(uv*g);float d=sat((e*1.6-h21(id)*.6)*1.);vec2 f=(fract(uv*g)-.5);float o=step(max(abs(f.x),abs(f.y)),d*.5);c=mix(B(uv),A(uv),o)+edge*o*(1.-d)*.8;}
    else{float a=bump*2.6*exp(-length(p)*1.2);vec2 q=rot(a)*p/vec2(asp,1.)*.5+.5;c=mix(B(q),A(q),e)*(1.+.2*bump);}
  }
  float tr=trail(s);
  if(tr>0.&&m>=.999){float k=F.camR.w*60.;vec2 q=.5+rot(.0035*k*sin(uFlow*.3))*(uv-.5)*(1.-(.006+.012*uKick)*k);
    vec3 h=texture(uPrev,rt(q)).rgb*pow(tr,k);c=max(c,h*vec3(.985,.97,1.));}
  float r=length(p);c*=1.+.22*uKick*beatPulse();c+=palL(look(s),.4)*F.show.y*.10*exp(-3.*abs(r-1.2*(1.-F.show.y)));   // drop ring
  fragColor=vec4(min(c,48.),1.);}
