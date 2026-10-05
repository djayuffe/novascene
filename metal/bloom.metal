// bloom.metal - the true multi-pass bloom: threshold+downsample, then a
// separable 9-tap Gaussian (ping-ponged H/V by the C++ backend).
// MSL translation of shaders/bloom_down.frag + shaders/bloom_blur.frag.
//
// MSL changes vs the GLSL:
//   * texture(sampler2D, uv) -> tex.sample(smp, uv). A metal::sampler is a
//     separate [[buffer(1)]] argument in MSL (GLSL 4.10 bakes it into the
//     sampler). We declare a constexpr sampler here (the backend does NOT
//     need to supply one when the sampler is a function-parameter constexpr).
 //   * The fragment entry takes the shared VSOut from novaVertex.metal and
 //     uses `vs.uv` DIRECTLY as the normalized [0,1] texture coordinate.
 //     (The vertex's 3rd corner is at NDC +3, off-screen, so uv interpolates
 //     to [0,1] over the visible screen - NOT [0,2]. Do NOT multiply by 0.5;
 //     the GLSL uses `uv` directly too.)
//   * `uniform` -> the structs (kept in lock-step with NovAShaders.hpp).

#include <metal_stdlib>
using namespace metal;


struct DownUniforms { float threshold; float _pad[3]; };
struct BlurUniforms { float texel[2]; float dir; float intensity; };
// The `smp` sampler + `PI` are shared file-scope constants in novaVertex.metal
// (single-TU bundle) - the fragment functions below use them directly.

// novaBloomDown: threshold + 2x downsample (4 taps). Mirrors bloom_down.frag.
// buffer(0) = DownUniforms, texture(0) = uScene (the full-res scene texture).
fragment float4 novaBloomDown(constant DownUniforms &du [[buffer(0)]],
                              texture2d<float, access::sample> scene [[texture(0)]],
                              VSOut vs) {
  float2 uv = vs.uv;                // [0,1] normalized (over the screen; the
                                    // vertex's 3rd corner is off-screen, so uv
                                    // interpolates to [0,1], not [0,2])
  float2 off = 0.25;                 // 2x downsample: 4 taps in a 2x2 block
  float3 s = float3(0.0);
  s += scene.sample(smp, uv + float2(-off, -off)).rgb;
  s += scene.sample(smp, uv + float2( off, -off)).rgb;
  s += scene.sample(smp, uv + float2(-off,  off)).rgb;
  s += scene.sample(smp, uv + float2( off,  off)).rgb;
  s *= 0.25;
  float3 k = max(s - float3(du.threshold), float3(0.0));   // soft-threshold knee
  return float4(k * 1.7, 1.0);
}

// novaBloomBlur: one separable 9-tap Gaussian pass (H when dir<0.5, else V).
// buffer(0) = BlurUniforms, texture(0) = uBloom (half-res float bloom texture).
fragment float4 novaBloomBlur(constant BlurUniforms &bl [[buffer(0)]],
                              texture2d<float, access::sample> bloom [[texture(0)]],
                               VSOut vs) {
   float2 uv = vs.uv;                // [0,1] over the screen (see novaVertex)
   float w0 = 0.2270270270;   // Gaussian weights (sigma ~ 2 texels), sum = 1
  float w1 = 0.1945945946;
  float w2 = 0.1216216216;
  float w3 = 0.0540540541;
  float w4 = 0.0162162162;
  float2 d = float2(bl.texel[0], bl.texel[1])
           * (bl.dir < 0.5 ? float2(1.0, 0.0) : float2(0.0, 1.0))
           * bl.intensity;
  float3 c = bloom.sample(smp, uv).rgb * w0;
  c += bloom.sample(smp, uv + d).rgb * w1;
  c += bloom.sample(smp, uv - d).rgb * w1;
  c += bloom.sample(smp, uv + 2.0 * d).rgb * w2;
  c += bloom.sample(smp, uv - 2.0 * d).rgb * w2;
  c += bloom.sample(smp, uv + 3.0 * d).rgb * w3;
  c += bloom.sample(smp, uv - 3.0 * d).rgb * w3;
  c += bloom.sample(smp, uv + 4.0 * d).rgb * w4;
  c += bloom.sample(smp, uv - 4.0 * d).rgb * w4;
  return float4(c, 1.0);
}
