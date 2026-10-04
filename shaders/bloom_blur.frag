#version 410
in vec2 uv; out vec4 fragColor;
uniform sampler2D uBloom;
uniform vec2 uTexel;        // 1/textureSize of the bloom FBO
uniform float uDir;         // 0.0 = horizontal, 1.0 = vertical
uniform float uIntensity;   // blur width in texels (set by the C++)
// One pass of a separable 9-tap Gaussian blur (horizontal when uDir=0,
// vertical when uDir=1). The C++ ping-pongs this between two half-res bloom
// FBOs a few times to widen the glow. A 9-tap Gaussian gives a smooth,
// isotropic (after H+V) falloff - the classic "progressive" bloom look - for
// a constant 9 texture fetches per pixel regardless of the final blur radius.
void main(){
  float w0=0.2270270270;   // Gaussian weights (sigma ~ 2 texels), sum=1
  float w1=0.1945945946;
  float w2=0.1216216216;
  float w3=0.0540540541;
  float w4=0.0162162162;
  vec2 d=uTexel*(uDir<0.5?vec2(1.0,0.0):vec2(0.0,1.0))*uIntensity;
  vec3 c=texture(uBloom,uv).rgb*w0;
  c+=texture(uBloom,uv+d).rgb*w1;
  c+=texture(uBloom,uv-d).rgb*w1;
  c+=texture(uBloom,uv+2.0*d).rgb*w2;
  c+=texture(uBloom,uv-2.0*d).rgb*w2;
  c+=texture(uBloom,uv+3.0*d).rgb*w3;
  c+=texture(uBloom,uv-3.0*d).rgb*w3;
  c+=texture(uBloom,uv+4.0*d).rgb*w4;
  c+=texture(uBloom,uv-4.0*d).rgb*w4;
  fragColor=vec4(c,1.0);
}
