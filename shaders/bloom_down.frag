// 13-tap downsample (Jimenez 2014). First level: soft knee + Karis weights against fireflies.
TEX(2) uniform sampler2D uSrc;
vec3 S(vec2 q){return texture(uSrc,q).rgb;}
float K(vec3 c){return 1./(1.+max(c.r,max(c.g,c.b)));}
void main(){
  vec2 t=1./vec2(textureSize(uSrc,0)),q=rt(uv);
  vec3 a=S(q+t*vec2(-2,2)),b=S(q+t*vec2(0,2)),c=S(q+t*vec2(2,2)),d=S(q+t*vec2(-2,0)),e=S(q),f=S(q+t*vec2(2,0)),g=S(q+t*vec2(-2,-2)),h=S(q+t*vec2(0,-2)),i=S(q+t*vec2(2,-2));
  vec3 j=S(q+t*vec2(-1,1)),k=S(q+t*vec2(1,1)),l=S(q+t*vec2(-1,-1)),m=S(q+t*vec2(1,-1));vec3 o;
  vec3 g0=(j+k+l+m)*.25,g1=(a+b+d+e)*.25,g2=(b+c+e+f)*.25,g3=(d+e+g+h)*.25,g4=(e+f+h+i)*.25;
  if(kScene==1){vec4 w=vec4(K(g1),K(g2),K(g3),K(g4))*.125;float w0=K(g0)*.5;o=(g0*w0+g1*w.x+g2*w.y+g3*w.z+g4*w.w)/(w0+dot(w,vec4(1)));
    float br=max(o.r,max(o.g,o.b)),th=.80-.15*uEnergy,s=clamp(br-th+.35,0.,.7);o*=max(s*s/1.4,br-th)/max(br,1e-4);}
  else o=g0*.5+(g1+g2+g3+g4)*.125;
  fragColor=vec4(max(o,0.),1.);}
