// 3x3 tent upsample, blended additively onto the next larger level.
TEX(2) uniform sampler2D uSrc;
void main(){vec2 t=1./vec2(textureSize(uSrc,0)),q=rt(uv);vec3 c=texture(uSrc,q).rgb*4.;
  c+=(texture(uSrc,q+vec2(t.x,0)).rgb+texture(uSrc,q-vec2(t.x,0)).rgb+texture(uSrc,q+vec2(0,t.y)).rgb+texture(uSrc,q-vec2(0,t.y)).rgb)*2.;
  c+=texture(uSrc,q+t).rgb+texture(uSrc,q-t).rgb+texture(uSrc,q+vec2(t.x,-t.y)).rgb+texture(uSrc,q+vec2(-t.x,t.y)).rgb;
  fragColor=vec4(c*(.85/16.),1.);}
