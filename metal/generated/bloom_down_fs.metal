// Generated from shaders/bloom_down.frag by tools/gen_msl.sh. Do not edit.
#pragma clang diagnostic ignored "-Wmissing-prototypes"
#pragma clang diagnostic ignored "-Wmissing-braces"

#include <metal_stdlib>
#include <simd/simd.h>

using namespace metal;

template<typename T, size_t Num>
struct spvUnsafeArray
{
    T elements[Num ? Num : 1];
    
    thread T& operator [] (size_t pos) thread
    {
        return elements[pos];
    }
    constexpr const thread T& operator [] (size_t pos) const thread
    {
        return elements[pos];
    }
    
    device T& operator [] (size_t pos) device
    {
        return elements[pos];
    }
    constexpr const device T& operator [] (size_t pos) const device
    {
        return elements[pos];
    }
    
    constexpr const constant T& operator [] (size_t pos) const constant
    {
        return elements[pos];
    }
    
    threadgroup T& operator [] (size_t pos) threadgroup
    {
        return elements[pos];
    }
    constexpr const threadgroup T& operator [] (size_t pos) const threadgroup
    {
        return elements[pos];
    }
};

constant int kScene_tmp [[function_constant(0)]];
constant int kScene = is_function_constant_defined(kScene_tmp) ? kScene_tmp : 0;
constant bool _229 = (kScene == 1);

struct Frame
{
    float4 res;
    float4 clock;
    float4 hit;
    float4 tone;
    float4 band;
    float4 show;
    float4 ids;
    float4 logo;
    float4 flow;
    float4 txt;
    float4 camP;
    float4 camR;
    float4 camU;
    float4 camF;
    float4 menu;
    float4 deck;
    float4 spec[16];
    float4 wave[32];
};

constant spvUnsafeArray<float3, 8> _386 = spvUnsafeArray<float3, 8>({ float3(0.100000001490116119384765625, 0.0199999995529651641845703125, 0.3499999940395355224609375), float3(0.00999999977648258209228515625, 0.0500000007450580596923828125, 0.2199999988079071044921875), float3(0.180000007152557373046875, 0.00999999977648258209228515625, 0.0199999995529651641845703125), float3(0.0199999995529651641845703125, 0.100000001490116119384765625, 0.20000000298023223876953125), float3(0.119999997317790985107421875, 0.0199999995529651641845703125, 0.2800000011920928955078125), float3(0.00999999977648258209228515625, 0.100000001490116119384765625, 0.119999997317790985107421875), float3(0.100000001490116119384765625, 0.02999999932944774627685546875, 0.14000000059604644775390625), float3(0.02999999932944774627685546875, 0.039999999105930328369140625, 0.1599999964237213134765625) });
constant spvUnsafeArray<float3, 8> _401 = spvUnsafeArray<float3, 8>({ float3(1.0, 0.07999999821186065673828125, 0.5), float3(0.039999999105930328369140625, 0.4000000059604644775390625, 1.0), float3(1.0, 0.14000000059604644775390625, 0.0199999995529651641845703125), float3(0.039999999105930328369140625, 0.89999997615814208984375, 0.519999980926513671875), float3(0.519999980926513671875, 0.119999997317790985107421875, 1.0), float3(0.449999988079071044921875, 1.0, 0.100000001490116119384765625), float3(1.0, 0.2800000011920928955078125, 0.4000000059604644775390625), float3(0.949999988079071044921875, 0.20000000298023223876953125, 0.800000011920928955078125) });
constant spvUnsafeArray<float3, 8> _417 = spvUnsafeArray<float3, 8>({ float3(1.0, 0.60000002384185791015625, 0.1599999964237213134765625), float3(0.5, 0.939999997615814208984375, 1.0), float3(1.0, 0.7200000286102294921875, 0.2199999988079071044921875), float3(0.4199999868869781494140625, 0.3400000035762786865234375, 1.0), float3(1.0, 0.699999988079071044921875, 0.2800000011920928955078125), float3(0.0, 0.7200000286102294921875, 0.87999999523162841796875), float3(0.5, 0.7799999713897705078125, 1.0), float3(0.1500000059604644775390625, 0.800000011920928955078125, 1.0) });

struct bloom_down_fs_out
{
    float4 fragColor [[color(0)]];
};

struct bloom_down_fs_in
{
    float2 uv [[user(locn0)]];
};

static inline __attribute__((always_inline))
float2 rt(thread const float2& q)
{
    return float2(q.x, 1.0 - q.y);
}

static inline __attribute__((always_inline))
float3 S(thread const float2& q, texture2d<float> uSrc, sampler uSrcSmplr)
{
    return uSrc.sample(uSrcSmplr, q).xyz;
}

static inline __attribute__((always_inline))
float K(thread const float3& c)
{
    return 1.0 / (1.0 + fast::max(c.x, fast::max(c.y, c.z)));
}

fragment bloom_down_fs_out bloom_down_fs(bloom_down_fs_in in [[stage_in]], constant Frame& F [[buffer(0)]], texture2d<float> uSrc [[texture(2)]], sampler uSrcSmplr [[sampler(2)]])
{
    bloom_down_fs_out out = {};
    float2 t = float2(1.0) / float2(int2(uSrc.get_width(), uSrc.get_height()));
    float2 param = in.uv;
    float2 q = rt(param);
    float2 param_1 = q + (t * float2(-2.0, 2.0));
    float3 a = S(param_1, uSrc, uSrcSmplr);
    float2 param_2 = q + (t * float2(0.0, 2.0));
    float3 b = S(param_2, uSrc, uSrcSmplr);
    float2 param_3 = q + (t * float2(2.0));
    float3 c = S(param_3, uSrc, uSrcSmplr);
    float2 param_4 = q + (t * float2(-2.0, 0.0));
    float3 d = S(param_4, uSrc, uSrcSmplr);
    float2 param_5 = q;
    float3 e = S(param_5, uSrc, uSrcSmplr);
    float2 param_6 = q + (t * float2(2.0, 0.0));
    float3 f = S(param_6, uSrc, uSrcSmplr);
    float2 param_7 = q + (t * float2(-2.0));
    float3 g = S(param_7, uSrc, uSrcSmplr);
    float2 param_8 = q + (t * float2(0.0, -2.0));
    float3 h = S(param_8, uSrc, uSrcSmplr);
    float2 param_9 = q + (t * float2(2.0, -2.0));
    float3 i = S(param_9, uSrc, uSrcSmplr);
    float2 param_10 = q + (t * float2(-1.0, 1.0));
    float3 j = S(param_10, uSrc, uSrcSmplr);
    float2 param_11 = q + (t * float2(1.0));
    float3 k = S(param_11, uSrc, uSrcSmplr);
    float2 param_12 = q + (t * float2(-1.0));
    float3 l = S(param_12, uSrc, uSrcSmplr);
    float2 param_13 = q + (t * float2(1.0, -1.0));
    float3 m = S(param_13, uSrc, uSrcSmplr);
    float3 g0 = (((j + k) + l) + m) * 0.25;
    float3 g1 = (((a + b) + d) + e) * 0.25;
    float3 g2 = (((b + c) + e) + f) * 0.25;
    float3 g3 = (((d + e) + g) + h) * 0.25;
    float3 g4 = (((e + f) + h) + i) * 0.25;
    float3 o;
    if (_229)
    {
        float3 param_14 = g1;
        float3 param_15 = g2;
        float3 param_16 = g3;
        float3 param_17 = g4;
        float4 w = float4(K(param_14), K(param_15), K(param_16), K(param_17)) * 0.125;
        float3 param_18 = g0;
        float w0 = K(param_18) * 0.5;
        o = (((((g0 * w0) + (g1 * w.x)) + (g2 * w.y)) + (g3 * w.z)) + (g4 * w.w)) / float3(w0 + dot(w, float4(1.0)));
        float br = fast::max(o.x, fast::max(o.y, o.z));
        float th = 0.800000011920928955078125 - (0.1500000059604644775390625 * F.tone.z);
        float s = fast::clamp((br - th) + 0.3499999940395355224609375, 0.0, 0.699999988079071044921875);
        o *= (fast::max((s * s) / 1.39999997615814208984375, br - th) / fast::max(br, 9.9999997473787516355514526367188e-05));
    }
    else
    {
        o = (g0 * 0.5) + ((((g1 + g2) + g3) + g4) * 0.125);
    }
    out.fragColor = float4(fast::max(o, float3(0.0)), 1.0);
    return out;
}

