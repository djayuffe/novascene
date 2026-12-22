#pragma once
// Four-lane float vector: NEON on Apple Silicon, SSE2 on Intel, plain floats elsewhere.
#include <cmath>
#if (defined(__ARM_NEON) || defined(__aarch64__)) && !defined(SS_FORCE_SCALAR)
#include <arm_neon.h>
#define SS_SIMD_NAME "NEON"
namespace ss::simd {
struct f4 { float32x4_t v; };
inline f4 load(const float* p) { return {vld1q_f32(p)}; }
inline f4 set1(float x) { return {vdupq_n_f32(x)}; }
inline void store(float* p, f4 a) { vst1q_f32(p, a.v); }
inline f4 operator+(f4 a, f4 b) { return {vaddq_f32(a.v, b.v)}; }
inline f4 operator-(f4 a, f4 b) { return {vsubq_f32(a.v, b.v)}; }
inline f4 operator*(f4 a, f4 b) { return {vmulq_f32(a.v, b.v)}; }
inline f4 vmax(f4 a, f4 b) { return {vmaxq_f32(a.v, b.v)}; }
inline f4 vmin(f4 a, f4 b) { return {vminq_f32(a.v, b.v)}; }
inline f4 vabs(f4 a) { return {vabsq_f32(a.v)}; }
inline f4 vsqrt(f4 a) { return {vsqrtq_f32(a.v)}; }
inline f4 rev(f4 a) { a.v = vrev64q_f32(a.v); return {vextq_f32(a.v, a.v, 2)}; }
inline f4 ziplo(f4 a, f4 b) { return {vzip1q_f32(a.v, b.v)}; }
inline f4 ziphi(f4 a, f4 b) { return {vzip2q_f32(a.v, b.v)}; }
inline f4 even(f4 a, f4 b) { return {vuzp1q_f32(a.v, b.v)}; }
inline f4 odd(f4 a, f4 b) { return {vuzp2q_f32(a.v, b.v)}; }
}
#elif (defined(__SSE2__) || defined(_M_X64)) && !defined(SS_FORCE_SCALAR)
#include <emmintrin.h>
#define SS_SIMD_NAME "SSE2"
namespace ss::simd {
struct f4 { __m128 v; };
inline f4 load(const float* p) { return {_mm_loadu_ps(p)}; }
inline f4 set1(float x) { return {_mm_set1_ps(x)}; }
inline void store(float* p, f4 a) { _mm_storeu_ps(p, a.v); }
inline f4 operator+(f4 a, f4 b) { return {_mm_add_ps(a.v, b.v)}; }
inline f4 operator-(f4 a, f4 b) { return {_mm_sub_ps(a.v, b.v)}; }
inline f4 operator*(f4 a, f4 b) { return {_mm_mul_ps(a.v, b.v)}; }
inline f4 vmax(f4 a, f4 b) { return {_mm_max_ps(a.v, b.v)}; }
inline f4 vmin(f4 a, f4 b) { return {_mm_min_ps(a.v, b.v)}; }
inline f4 vabs(f4 a) { return {_mm_andnot_ps(_mm_set1_ps(-0.0f), a.v)}; }
inline f4 vsqrt(f4 a) { return {_mm_sqrt_ps(a.v)}; }
inline f4 rev(f4 a) { return {_mm_shuffle_ps(a.v, a.v, _MM_SHUFFLE(0, 1, 2, 3))}; }
inline f4 ziplo(f4 a, f4 b) { return {_mm_unpacklo_ps(a.v, b.v)}; }
inline f4 ziphi(f4 a, f4 b) { return {_mm_unpackhi_ps(a.v, b.v)}; }
inline f4 even(f4 a, f4 b) { return {_mm_shuffle_ps(a.v, b.v, _MM_SHUFFLE(2, 0, 2, 0))}; }
inline f4 odd(f4 a, f4 b) { return {_mm_shuffle_ps(a.v, b.v, _MM_SHUFFLE(3, 1, 3, 1))}; }
}
#else
#define SS_SIMD_NAME "scalar"
namespace ss::simd {
struct f4 { float v[4]; };
template <class F> inline f4 map2(f4 a, f4 b, F f) { f4 r; for (int i = 0; i < 4; ++i) r.v[i] = f(a.v[i], b.v[i]); return r; }
inline f4 load(const float* p) { return {{p[0], p[1], p[2], p[3]}}; }
inline f4 set1(float x) { return {{x, x, x, x}}; }
inline void store(float* p, f4 a) { for (int i = 0; i < 4; ++i) p[i] = a.v[i]; }
inline f4 operator+(f4 a, f4 b) { return map2(a, b, [](float x, float y) { return x + y; }); }
inline f4 operator-(f4 a, f4 b) { return map2(a, b, [](float x, float y) { return x - y; }); }
inline f4 operator*(f4 a, f4 b) { return map2(a, b, [](float x, float y) { return x * y; }); }
inline f4 vmax(f4 a, f4 b) { return map2(a, b, [](float x, float y) { return x > y ? x : y; }); }
inline f4 vmin(f4 a, f4 b) { return map2(a, b, [](float x, float y) { return x < y ? x : y; }); }
inline f4 vabs(f4 a) { return map2(a, a, [](float x, float) { return std::fabs(x); }); }
inline f4 vsqrt(f4 a) { return map2(a, a, [](float x, float) { return std::sqrt(x); }); }
inline f4 rev(f4 a) { return {{a.v[3], a.v[2], a.v[1], a.v[0]}}; }
inline f4 ziplo(f4 a, f4 b) { return {{a.v[0], b.v[0], a.v[1], b.v[1]}}; }
inline f4 ziphi(f4 a, f4 b) { return {{a.v[2], b.v[2], a.v[3], b.v[3]}}; }
inline f4 even(f4 a, f4 b) { return {{a.v[0], a.v[2], b.v[0], b.v[2]}}; }
inline f4 odd(f4 a, f4 b) { return {{a.v[1], a.v[3], b.v[1], b.v[3]}}; }
}
#endif
namespace ss::simd {
inline float hsum(f4 a) { float t[4]; store(t, a); return t[0] + t[1] + t[2] + t[3]; }
inline float hmax(f4 a) { float t[4]; store(t, a); return std::fmax(std::fmax(t[0], t[1]), std::fmax(t[2], t[3])); }
}
