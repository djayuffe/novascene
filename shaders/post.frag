#version 150
in vec2 uv; out vec4 fragColor;
uniform vec2 uResolution; uniform float uTime,uKick,uSnare,uEnergy,uBeat,uQuality;
uniform sampler2D uScene;
#define PI 3.14159265359
// ACES filmic tone map (unbounded input -> [0,1]).
vec3 aces(vec3 x){return clamp((x*(2.51*x+.03))/(x*(2.43*x+.59)+.14),0.,1.);}
void main(){
 vec2 p=(gl_FragCoord.xy*2.-uResolution)/uResolution.y;
 vec2 uv0=gl_FragCoord.xy/uResolution;
 // Chromatic aberration (radial, stronger at edges)
 float ca=.0016*length(p);
 vec3 c;
 c.r=texture(uScene,uv0+vec2(ca,ca*.5)).r;
 c.g=texture(uScene,uv0).g;
 c.b=texture(uScene,uv0-vec2(ca,ca*.5)).b;
 // HDR bloom: soft-threshold the bright parts, 8-tap diagonal blur.
 vec3 b=vec3(0);
 float thr=.6;
 float r=max(uResolution.x,uResolution.y)*.0016;
 for(int i=0;i<8;i++){
  float a=6.28318*float(i)/8.;
  vec2 o=vec2(cos(a),sin(a))*r;
  vec3 s=texture(uScene,uv0+o).rgb;
  s=max(s-vec3(thr),vec3(0.))*1.6;
  b+=s;
 }
 b*=.125;
 c+=b*(.6+.5*uKick);
 // Scanlines + subtle CRT modulation
 float sl=1.-.05*smoothstep(.4,.6,fract(gl_FragCoord.y*1.5));
 c*=sl;
 float scan=.985+.015*sin(gl_FragCoord.y*PI);
 c*=scan;
 // Vignette
 float vig=1.-.18*dot(p,p);
 c*=max(.4,vig);
 // Tone map (ACES) + gentle saturation + gamma
 c=aces(c*1.25);
 c=mix(vec3(dot(c,vec3(.299,.587,.114))),c,1.06);
 c=pow(max(c,vec3(0.)),vec3(.92));
 fragColor=vec4(c,1);
}
