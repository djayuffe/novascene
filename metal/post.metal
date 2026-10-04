// post.metal - the post pass: composites the finished bloom, adds god rays,
// lens flare, scanlines, vignette, film grain, and the ACES tone-map.
// MSL translation of shaders/post.frag.
//
// MSL changes vs the GLSL:
//   * `in vec2 uv` (the interpolated vertex output) -> VSOut uv (from
//     novaVertex.metal), used as vs.uv*0.5 for normalized texture coords.
//   * gl_FragCoord.xy -> the fragment's pixel position. We reconstruct it from
//     vs.uv*0.5 * uResolution (the backend renders full-res, so uv*res == pixel
//     coords). The y axis is DOWN in Metal (top-left origin) - the scanline /
//     grain / vignette math is symmetric in y except the grain time flicker and
//     the scanline phase; both are cosmetic so the flip is invisible. (See
//     METAL_PORTING.md "Coordinate system".)
//   * texture(sampler2D, uv) -> tex.sample(smp, uv).
//   * `uniform` -> PostUniforms [[buffer(0)]] (lock-step with NovAShaders.hpp).
//   * texture(0) = uScene (full-res scene), texture(1) = uBloom (half-res).

#include <metal_stdlib>
using namespace metal;

struct VSOut {
  float4 position [[position]];
  float2 uv;
};

struct PostUniforms {
  float resolution[2];
  float time, kick, snare, energy, beat, quality, bass;
  float _pad[3];
};

namespace {
  constexpr float PI = 3.14159265359f;
  constexpr metal::sampler smp { metal::sampler::coord::normalized,
                                 metal::sampler::filter::linear,
                                 metal::sampler::address::clamp_to_edge };
  float hash21(float2 p){ return fract(sin(dot(p, float2(127.1, 311.7))) * 43758.5453123); }
  float3 pal2(float t){ return 0.5 + 0.5 * cos(6.28318 * (float3(0.33, 0.50, 0.10) + t * float3(1.0, 0.9, 0.7))); }
  // Beat pulse: 1 on the beat, decaying (matches nova's shape).
  float beatPulse(constant PostUniforms &u){ return exp(-5.5 * u.beat); }
  // ACES filmic tone map (unbounded input -> [0,1]).
  float3 aces(float3 x){ return clamp((x * (2.51 * x + 0.03)) / (x * (2.43 * x + 0.59) + 0.14), 0.0, 1.0); }
}

fragment float4 novaPost(constant PostUniforms &u [[buffer(0)]],
                         texture2d<float, access::sample> scene [[texture(0)]],
                         texture2d<float, access::sample> bloom [[texture(1)]],
                         VSOut vs) {
  float2 uv0 = vs.uv * 0.5;                          // [0,1] normalized (y-down)
  float2 fragPx = uv0 * float2(u.resolution[0], u.resolution[1]);  // ~gl_FragCoord
  float2 p = (fragPx * 2.0 - float2(u.resolution)) / u.resolution[1];
  // Chromatic aberration (radial, pulses harder on kick).
  float ca = 0.0016 * length(p) * (1.0 + 1.5 * u.kick);
  float3 c;
  c.r = scene.sample(smp, uv0 + float2(ca, ca * 0.5)).r;
  c.g = scene.sample(smp, uv0).g;
  c.b = scene.sample(smp, uv0 - float2(ca, ca * 0.5)).b;
  // True multi-pass bloom composite (the C++ pre-bloomed uBloom).
  float3 bl = bloom.sample(smp, uv0).rgb;
  float3 blTight = bloom.sample(smp, uv0 + (uv0 - float2(0.5)) * 0.06).rgb;
  float3 bloom3 = bl * (0.5 + 0.6 * u.kick) + blTight * (0.3 + 0.4 * u.kick);
  bloom3 *= (0.8 + 0.4 * u.energy + 0.5 * u.bass);
  // Anamorphic streak (warm, kick-scaled).
  float3 an = bloom.sample(smp, uv0 + float2((uv0.x - 0.5) * 0.14, (uv0.y - 0.5) * 0.02)).rgb;
  c += bloom3;
  c += an * (0.35 + 0.5 * u.kick) * float3(1.0, 0.85, 0.7);
  // God rays: radial anamorphic streaks from center, beat-driven.
  float2 toC = uv0 - float2(0.5);
  float rays = 0.0;
  for (int i = 0; i < 5; i++) {
    float a = 6.28318 * float(i) / 5.0 + u.time * 0.15;
    float2 dir = float2(cos(a), sin(a));
    rays += exp(-abs(dot(normalize(toC + 1e-4), dir)) * 3.5) * exp(-length(toC) * 2.0);
  }
  c += float3(0.3, 0.5, 0.9) * rays * (0.05 + 0.12 * u.energy + 0.1 * u.beat);
  // Lens flare: anamorphic horizontal streak + ghost dots.
  float2 fl = toC;
  c += float3(0.4, 0.6, 1.0) * exp(-abs(fl.y) * 220.0) * exp(-abs(fl.x) * 3.0) * (0.1 + 0.3 * u.kick);
  for (int i = 1; i < 4; i++) {
    float fi = float(i);
    float2 g = float2(0.5) - fl * fi * 0.5;
    c += pal2(u.time * 0.05 + fi * 0.2) * exp(-120.0 * dot(g, g)) * (0.15 + 0.35 * u.kick) / fi;
  }
  // Scanlines + subtle CRT modulation.
  float sl = 1.0 - 0.05 * smoothstep(0.4, 0.6, fract(fragPx.y * 1.5));
  c *= sl;
  c *= 0.985 + 0.015 * sin(fragPx.y * PI);
  // Vignette.
  c *= max(0.4, 1.0 - 0.18 * dot(p, p));
  // Animated film grain (very subtle).
  float grain = (hash21(fragPx + floor(u.time * 60.0)) - 0.5) * 0.03;
  c += float3(grain);
  // HDR handling: exposure + soft highlight roll-off + ACES + saturation + gamma.
  float exposure = 1.20 * (1.0 + 0.18 * u.energy + 0.10 * beatPulse(u));
  float3 h = c * exposure;
  h = h * (1.0 + 0.25 * h) / (1.0 + 0.35 * h);   // soft HDR knee
  c = aces(h);
  c = mix(float3(dot(c, float3(0.299, 0.587, 0.114))), c, 1.08);
  c = pow(max(c, float3(0.0)), float3(0.92));
  c += float3(1.0) * u.kick * u.beat * 0.06;      // beat flash
  return float4(c, 1.0);
}
