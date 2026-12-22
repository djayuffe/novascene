// Lens + film + display transform, then the HUD on top (after tone mapping, so text stays crisp).
TEX(2) uniform sampler2D uSrc;
TEX(3) uniform sampler2D uBloom;    // largest bloom level, holds the whole pyramid
vec3 agxish(vec3 x){return clamp((x*(2.51*x+.03))/(x*(2.43*x+.59)+.14),0.,1.);}
// Where a chapter's key light sits (p units), z = shaft strength.
vec3 key(int s){if(s==6)return vec3(0.,.30,.28);if(s==14)return vec3(0.,.05,.7);if(s==1||s==8||s==15)return vec3(0.,0.,.45);if(s==17||s==21)return vec3(0.,0.,.9);
  if(s==24)return vec3(0.,.12,.7);if(s==29)return vec3(.25*sin(uFlow*.2),.12,.9);if(s==34)return vec3(.155,.23,.22);if(s==3)return vec3(0.,.42,.5);if(s==13)return vec3(0.,.5,.5);if(s==5||s==33)return vec3(0.,0.,.4);return vec3(0.);}
void main(){
  float asp=F.res.z/F.res.w;vec2 p=(uv*2.-1.)*vec2(asp,1.),d=uv-.5;float px=2./F.res.w;
  float r2=dot(d,d),ca=(.0012+.0075*uKick)*(.25+r2*3.);vec3 c;
  c.r=texture(uSrc,rt(uv+d*ca*2.)).r;c.g=texture(uSrc,rt(uv)).g;c.b=texture(uSrc,rt(uv-d*ca*2.)).b;
  vec3 b=texture(uBloom,rt(uv)).rgb,st=vec3(0);
  for(int i=-4;i<=4;i++){float f=float(i);st+=texture(uBloom,rt(uv+vec2(f*.028,0))).rgb*exp(-f*f*.10);}
  c+=b*(.42+.16*uBass+.22*uKick)+st*vec3(.35,.55,1.)*(.018+.045*uKick);
  vec3 gh=vec3(0);for(int i=1;i<4;i++){vec2 g=.5-d*(.35+.45*float(i));gh+=max(texture(uBloom,rt(g)).rgb-1.2,0.)*mix(vec3(.4,.7,1.),vec3(1.,.5,.7),float(i)*.33);}
  c+=gh*.016*step(.5,abs(F.ids.x-10.))*smoothstep(.75,.1,length(d));                                  // lens ghosts of real highlights
  vec3 kl=key(int(F.ids.x))*vec3(1,1,step(.999,F.show.x));if(kl.z>0.){vec2 o=(kl.xy/vec2(asp,1.))*.5+.5,dv=(o-uv)/18.;vec2 q=uv+dv*h21(gl_FragCoord.xy+fract(uTime)*37.);vec3 sh=vec3(0);float w=1.;   // light shafts
    for(int i=0;i<16;i++){sh+=max(texture(uBloom,rt(q)).rgb-.22,0.)*w;w*=.93;q+=dv;}c+=sh*.026*kl.z*(1.+1.2*uKick);}
  for(int i=0;i<2;i++){float f=float(i);vec2 g=p*(1.9+1.3*f)+vec2(uTime*.05*(1.+f),-uTime*.035)+f*9.;vec2 id=floor(g),h=h22(id+f*31.);if(h.x<.45)continue;                                       // bokeh, lit by the picture itself
    vec2 ce=.3+.4*h,o=((id+ce-f*9.-vec2(uTime*.05*(1.+f),-uTime*.035))/(1.9+1.3*f)/vec2(asp,1.))*.5+.5;float R=.09+.14*h.y,dd=length(fract(g)-ce);
    float disc=smoothstep(R,R*.90,dd)*(.55+.45*smoothstep(R*.6,R*.95,dd));c+=texture(uBloom,rt(o)).rgb*disc*(.10+.10*uHigh)*(.6+.4*sin(uTime*.7+h.x*30.));}
  c*=1.-.62*r2;c*=1.02+.12*uEnergy;c=agxish(c);
  float l=dot(c,vec3(.2126,.7152,.0722));c=mix(vec3(l),c,1.12);c=pow(max(c,0.),vec3(.88));
  if(F.logo.w>.5){                                                          // HUD: name card, ticker, progress
    float H=.052,y=-.955,adv=6.*H/7.;float a=smoothstep(-.885,-.93,p.y);c*=1.-.55*a;
    float L=F.txt.y,x=mod(p.x+uTime*.16,L*adv);float t=textRow(vec2(x,p.y-y),0,1,int(L),H,px);float cell=floor(x/adv);
    float on=step(F.txt.z,cell)*step(cell,F.txt.z+F.txt.w-1.);vec3 hc=palL(look(int(F.ids.x)),.5);
    c=mix(c,mix(vec3(.55,.60,.72),hc*.6+.55,on),t*(.55+.45*on)*smoothstep(asp,asp-.25,abs(p.x)));
    float pr=(F.ids.x+uLocal)/F.ids.z*2.-1.;float bar=step(p.y,-1.+px*3.);c=mix(c,mix(vec3(.12),hc,step(uv.x*2.-1.,pr)),bar);
    float u=uLocal,s=smoothstep(.015,.05,u)*(1.-smoothstep(.17,.21,u));
    if(s>0.&&int(F.ids.x)!=0&&int(F.ids.x)!=13&&int(F.ids.x)!=14){vec2 q=p-vec2(-asp+.11-(1.-s)*.12,-.76);int n=slen(8);float g=textRow(q,8*16,9,n,.115,px);float sh=textRow(q+vec2(-.008,.010),8*16,9,n,.115,px);
      c*=1.-.7*sh*s;c=mix(c,vec3(1.),g*s);float w=float(n)*6.*.115/7.;c=mix(c,hc,s*step(abs(q.y+.088),.005)*step(0.,q.x)*step(q.x,w*s));}}
  vec3 ac=palL(look(int(F.ids.x)),.5)*.6+.45;                               // music: now playing, mix meter, track list
  if(F.menu.w>0.&&F.menu.x<.5){vec2 q=p-vec2(-asp+.11,.90);int n=chr(63,13);float g=textRow(q,0,13,n,.050,px),s=textRow(q+vec2(-.005,.006),0,13,n,.050,px);c*=1.-.7*s*F.menu.w;c=mix(c,ac,g*F.menu.w);}
  if(F.menu.x>.001){float o=F.menu.x,P=.088;vec2 m=p-vec2(-asp+.17-(1.-o)*.35,.58);float L=F.menu.z;vec2 b=vec2(m.x+.09,-m.y);
    float box=step(0.,b.x)*step(b.x,1.98)*step(-.17,b.y)*step(b.y,L*P+.06)*o;c=mix(c,c*.16+texture(uBloom,rt(uv)).rgb*.05+vec3(.006,.008,.016),box);
    int i=int(floor(-m.y/P+.5));if(i>=0&&i<int(L)){vec2 q=vec2(m.x,m.y+float(i)*P);bool on=i==int(F.menu.y);if(on)c=mix(c,ac*(.45+.35*beatPulse()),box*step(abs(q.y),P*.46)*step(b.x,1.98)*.75);
      c=mix(c,on?vec3(1.):vec3(.62,.67,.78),textRow(q,i*42,12,chr(i*42+41,12),.046,px)*o);}
    vec2 h=vec2(m.x,m.y+L*P-.002);float t=textRow(h,64,13,chr(127,13),.028,px);c=mix(c,ac,t*o);
    c=mix(c,ac,step(abs(m.y-.10),.003)*step(0.,m.x)*step(m.x,1.84)*step(m.x,1.84*(1.-uPhase))*o);}                 // the rule under the edge counts down the beat
  if(F.deck.w>.5){int n=chr(191,13);float h=.040,w=float(n)*6.*h/7.;float x0=p.x-F.menu.x*(asp-w*.5-.12);vec2 q=vec2(x0+w*.5,p.y-.80);float box=step(abs(x0),w*.5+.05)*step(abs(p.y-.785),.060);c*=1.-.62*box;c=mix(c,vec3(1.),textRow(q,128,13,n,h,px));
    float X=x0/(w*.5)*.5+.5,ln=step(abs(p.y-.745),.006)*step(abs(x0),w*.5);c=mix(c,mix(vec3(.18),ac,step(X,F.deck.z)),ln);}
  float g=h21(uv*F.res.zw+floor(fract(uTime)*60.)*vec2(17.,31.))-.5;c+=g*(.022*(1.-l)+1./255.);
  c*=1.-.035*(.5+.5*cos(uv.y*F.res.w*PI));                                  // faint scanline
  fragColor=vec4(sat(c.r),sat(c.g),sat(c.b),1.);}
