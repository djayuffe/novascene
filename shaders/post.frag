// Lens + film + display transform, then the HUD on top (after tone mapping, so text stays crisp).
TEX(2) uniform sampler2D uSrc;
TEX(3) uniform sampler2D uBloom;    // largest bloom level, holds the whole pyramid
vec3 agxish(vec3 x){return clamp((x*(2.51*x+.03))/(x*(2.43*x+.59)+.14),0.,1.);}
void main(){
  float asp=F.res.z/F.res.w;vec2 p=(uv*2.-1.)*vec2(asp,1.),d=uv-.5;float px=2./F.res.w;
  float r2=dot(d,d),ca=(.0012+.0075*uKick)*(.25+r2*3.);vec3 c;
  c.r=texture(uSrc,rt(uv+d*ca*2.)).r;c.g=texture(uSrc,rt(uv)).g;c.b=texture(uSrc,rt(uv-d*ca*2.)).b;
  vec3 b=texture(uBloom,rt(uv)).rgb,st=vec3(0);
  for(int i=-4;i<=4;i++){float f=float(i);st+=texture(uBloom,rt(uv+vec2(f*.028,0))).rgb*exp(-f*f*.10);}
  c+=b*(.42+.16*uBass+.22*uKick)+st*vec3(.35,.55,1.)*(.018+.045*uKick);
  vec3 gh=vec3(0);for(int i=1;i<4;i++){vec2 g=.5-d*(.35+.45*float(i));gh+=max(texture(uBloom,rt(g)).rgb-.35,0.)*mix(vec3(.4,.7,1.),vec3(1.,.5,.7),float(i)*.33);}
  c+=gh*.030*smoothstep(.75,.1,length(d));                                  // lens ghosts of real highlights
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
  float g=h21(uv*F.res.zw+floor(fract(uTime)*60.)*vec2(17.,31.))-.5;c+=g*(.022*(1.-l)+1./255.);
  c*=1.-.035*(.5+.5*cos(uv.y*F.res.w*PI));                                  // faint scanline
  fragColor=vec4(sat(c.r),sat(c.g),sat(c.b),1.);}
