#version 410
in vec2 uv; out vec4 fragColor;
uniform sampler2D uScene;
uniform float uThreshold;   // soft knee (adaptive, set by the C++ per frame)
// Threshold + 2x downsample: sample the scene at half the pixel rate and keep
// only the bright parts (a soft knee above the threshold). The result lands in
// the half-res bloom FBO (a float texture, so the >1.0 HDR peaks survive), ready
// for the separable blur passes. This is the first half of a true multi-pass
// bloom - far cheaper and higher quality than sampling many taps at full res.
void main(){
  vec2 off=0.25;             // 2x downsample: 4 taps in a 2x2 block
  vec3 s=vec3(0.0);
  s+=texture(uScene,uv+vec2(-off,-off)).rgb;
  s+=texture(uScene,uv+vec2( off,-off)).rgb;
  s+=texture(uScene,uv+vec2(-off, off)).rgb;
  s+=texture(uScene,uv+vec2( off, off)).rgb;
  s*=0.25;
  // Soft-threshold (knee) so the bloom is a glow on the brights, not a flat
  // lift of everything: below the knee ~0, above it ramps up.
  vec3 k=max(s-vec3(uThreshold),vec3(0.0));
  fragColor=vec4(k*1.7,1.0);
}
