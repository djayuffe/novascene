// Generated from shaders/composite.frag by tools/gen_msl.sh. Do not edit.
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

constant int kScene_tmp [[function_constant(0)]];
constant int kScene = is_function_constant_defined(kScene_tmp) ? kScene_tmp : 0;

constant spvUnsafeArray<float3, 8> _252 = spvUnsafeArray<float3, 8>({ float3(0.100000001490116119384765625, 0.0199999995529651641845703125, 0.3499999940395355224609375), float3(0.00999999977648258209228515625, 0.0500000007450580596923828125, 0.2199999988079071044921875), float3(0.180000007152557373046875, 0.00999999977648258209228515625, 0.0199999995529651641845703125), float3(0.0199999995529651641845703125, 0.100000001490116119384765625, 0.20000000298023223876953125), float3(0.119999997317790985107421875, 0.0199999995529651641845703125, 0.2800000011920928955078125), float3(0.00999999977648258209228515625, 0.100000001490116119384765625, 0.119999997317790985107421875), float3(0.100000001490116119384765625, 0.02999999932944774627685546875, 0.14000000059604644775390625), float3(0.02999999932944774627685546875, 0.039999999105930328369140625, 0.1599999964237213134765625) });
constant spvUnsafeArray<float3, 8> _275 = spvUnsafeArray<float3, 8>({ float3(1.0, 0.07999999821186065673828125, 0.5), float3(0.039999999105930328369140625, 0.4000000059604644775390625, 1.0), float3(1.0, 0.14000000059604644775390625, 0.0199999995529651641845703125), float3(0.039999999105930328369140625, 0.89999997615814208984375, 0.519999980926513671875), float3(0.519999980926513671875, 0.119999997317790985107421875, 1.0), float3(0.449999988079071044921875, 1.0, 0.100000001490116119384765625), float3(1.0, 0.2800000011920928955078125, 0.4000000059604644775390625), float3(0.949999988079071044921875, 0.20000000298023223876953125, 0.800000011920928955078125) });
constant spvUnsafeArray<float3, 8> _298 = spvUnsafeArray<float3, 8>({ float3(1.0, 0.60000002384185791015625, 0.1599999964237213134765625), float3(0.5, 0.939999997615814208984375, 1.0), float3(1.0, 0.7200000286102294921875, 0.2199999988079071044921875), float3(0.4199999868869781494140625, 0.3400000035762786865234375, 1.0), float3(1.0, 0.699999988079071044921875, 0.2800000011920928955078125), float3(0.0, 0.7200000286102294921875, 0.87999999523162841796875), float3(0.5, 0.7799999713897705078125, 1.0), float3(0.1500000059604644775390625, 0.800000011920928955078125, 1.0) });

struct composite_fs_out
{
    float4 fragColor [[color(0)]];
};

struct composite_fs_in
{
    float2 uv [[user(locn0)]];
};

static inline __attribute__((always_inline))
float sat(thread const float& x)
{
    return fast::clamp(x, 0.0, 1.0);
}

static inline __attribute__((always_inline))
float2 rt(thread const float2& q)
{
    return float2(q.x, 1.0 - q.y);
}

static inline __attribute__((always_inline))
float3 A(thread const float2& q, texture2d<float> uA, sampler uASmplr)
{
    float2 param = fast::clamp(q, float2(0.001000000047497451305389404296875), float2(0.999000012874603271484375));
    return uA.sample(uASmplr, rt(param)).xyz;
}

static inline __attribute__((always_inline))
float3 C(thread const float2& q, texture2d<float> uA, sampler uASmplr)
{
    float2 param = q;
    float3 c = A(param, uA, uASmplr);
    return c / float3(1.0 + fast::max(c.x, fast::max(c.y, c.z)));
}

static inline __attribute__((always_inline))
float3 AA(thread const float2& q, constant Frame& F, texture2d<float> uA, sampler uASmplr)
{
    float2 t = float2(1.0) / F.res.xy;
    float2 param = q;
    float3 m = C(param, uA, uASmplr);
    float2 u = t * 0.5;
    float2 param_1 = q + (u * float2(-1.0, 1.0));
    float a = dot(C(param_1, uA, uASmplr), float3(0.2989999949932098388671875, 0.58700001239776611328125, 0.114000000059604644775390625));
    float2 param_2 = q + u;
    float b = dot(C(param_2, uA, uASmplr), float3(0.2989999949932098388671875, 0.58700001239776611328125, 0.114000000059604644775390625));
    float2 param_3 = q - u;
    float c = dot(C(param_3, uA, uASmplr), float3(0.2989999949932098388671875, 0.58700001239776611328125, 0.114000000059604644775390625));
    float2 param_4 = q + (u * float2(1.0, -1.0));
    float d = dot(C(param_4, uA, uASmplr), float3(0.2989999949932098388671875, 0.58700001239776611328125, 0.114000000059604644775390625));
    float e = dot(m, float3(0.2989999949932098388671875, 0.58700001239776611328125, 0.114000000059604644775390625));
    float lo = fast::min(e, fast::min(fast::min(a, b), fast::min(c, d)));
    float hi = fast::max(e, fast::max(fast::max(a, b), fast::max(c, d)));
    if ((hi - lo) < fast::max(0.02999999932944774627685546875, hi * 0.119999997317790985107421875))
    {
        float2 param_5 = q;
        return A(param_5, uA, uASmplr);
    }
    float2 g = float2(-((a + b) - (c + d)), (a + c) - (b + d));
    g = fast::clamp(g / float2(fast::min(abs(g.x), abs(g.y)) + fast::max((((a + b) + c) + d) * 0.02999999932944774627685546875, 0.008000000379979610443115234375)), float2(-8.0), float2(8.0)) * t;
    float2 param_6 = q - (g * 0.16670000553131103515625);
    float2 param_7 = q + (g * 0.16670000553131103515625);
    float3 x = (C(param_6, uA, uASmplr) + C(param_7, uA, uASmplr)) * 0.5;
    float2 param_8 = q - (g * 0.5);
    float2 param_9 = q + (g * 0.5);
    float3 y = (x * 0.5) + ((C(param_8, uA, uASmplr) + C(param_9, uA, uASmplr)) * 0.25);
    float l = dot(y, float3(0.2989999949932098388671875, 0.58700001239776611328125, 0.114000000059604644775390625));
    float3 o = select(y, x, bool3((l < lo) || (l > hi)));
    return o / float3(fast::max(1.0 - fast::max(o.x, fast::max(o.y, o.z)), 0.0199999995529651641845703125));
}

static inline __attribute__((always_inline))
int look(thread const int& s, constant Frame& F)
{
    return ((s * 5) + int(F.clock.w * 8.0)) % 8;
}

static inline __attribute__((always_inline))
float3 palL(thread const int& l, thread const float& t)
{
    float x = fract(t) * 3.0;
    float3 a = _252[l];
    float3 b = _275[l];
    float3 c = _298[l];
    float f = smoothstep(0.0, 1.0, fract(x));
    float3 _310;
    if (x < 1.0)
    {
        _310 = mix(a, b, float3(f));
    }
    else
    {
        float3 _321;
        if (x < 2.0)
        {
            _321 = mix(b, c, float3(f));
        }
        else
        {
            _321 = mix(c, a, float3(f));
        }
        _310 = _321;
    }
    return _310;
}

static inline __attribute__((always_inline))
float h21(thread const float2& p)
{
    float3 q = fract(p.xyx * 0.103100001811981201171875);
    q += float3(dot(q, q.yzx + float3(33.3300018310546875)));
    return fract((q.x + q.y) * q.z);
}

static inline __attribute__((always_inline))
float _noise(thread const float2& p)
{
    float2 i = floor(p);
    float2 f = fract(p);
    f = (f * f) * (float2(3.0) - (f * 2.0));
    float2 param = i;
    float2 param_1 = i + float2(1.0, 0.0);
    float2 param_2 = i + float2(0.0, 1.0);
    float2 param_3 = i + float2(1.0);
    return mix(mix(h21(param), h21(param_1), f.x), mix(h21(param_2), h21(param_3), f.x), f.y);
}

static inline __attribute__((always_inline))
float3 B(thread const float2& q, texture2d<float> uB, sampler uBSmplr)
{
    float2 param = fast::clamp(q, float2(0.001000000047497451305389404296875), float2(0.999000012874603271484375));
    return uB.sample(uBSmplr, rt(param)).xyz;
}

static inline __attribute__((always_inline))
float glow(thread const float& d, thread const float& w)
{
    return (w * w) / ((d * d) + (w * w));
}

static inline __attribute__((always_inline))
float h11(thread float& p)
{
    p = fract(p * 0.103100001811981201171875);
    p *= (p + 33.3300018310546875);
    p *= (p + p);
    return fract(p);
}

static inline __attribute__((always_inline))
float2x2 rot(thread const float& a)
{
    float c = cos(a);
    float s = sin(a);
    return float2x2(float2(c, -s), float2(s, c));
}

static inline __attribute__((always_inline))
float trail(thread const int& s)
{
    if ((s == 12) || (s == 20))
    {
        return 0.89999997615814208984375;
    }
    if (s == 8)
    {
        return 0.7200000286102294921875;
    }
    return 0.0;
}

static inline __attribute__((always_inline))
float beatPulse(constant Frame& F)
{
    return exp((-5.0) * F.clock.z);
}

fragment composite_fs_out composite_fs(composite_fs_in in [[stage_in]], constant Frame& F [[buffer(0)]], texture2d<float> uA [[texture(2)]], texture2d<float> uB [[texture(3)]], texture2d<float> uPrev [[texture(4)]], sampler uASmplr [[sampler(2)]], sampler uBSmplr [[sampler(3)]], sampler uPrevSmplr [[sampler(4)]])
{
    composite_fs_out out = {};
    float asp = F.res.z / F.res.w;
    float2 p = ((in.uv * 2.0) - float2(1.0)) * float2(asp, 1.0);
    float param = F.show.x;
    float m = sat(param);
    int s = int(F.ids.x);
    float R0 = length(p);
    float k0 = R0 - (F.clock.z * 2.599999904632568359375);
    float k1 = R0 - ((1.0 - F.show.y) * 2.400000095367431640625);
    float2 bend = (p / float2(fast::max(R0, 0.0500000007450580596923828125))) * (((0.0199999995529651641845703125 * F.hit.x) * exp(((-k0) * k0) * 60.0)) + (((0.04500000178813934326171875 * F.show.y) * step(0.001000000047497451305389404296875, F.show.y)) * exp(((-k1) * k1) * 45.0)));
    float3 c;
    if (m >= 0.999000012874603271484375)
    {
        float2 param_1 = in.uv - ((bend / float2(asp, 1.0)) * 0.5);
        c = AA(param_1, F, uA, uASmplr);
    }
    else
    {
        int k = int(F.ids.w);
        float e = smoothstep(0.0, 1.0, m);
        float bump = (4.0 * m) * (1.0 - m);
        int param_2 = s;
        int param_3 = look(param_2, F);
        float param_4 = 0.449999988079071044921875;
        float3 edge = palL(param_3, param_4) * 2.2000000476837158203125;
        if (k == 0)
        {
            float2 n = float2(0.9438583850860595703125, 0.3303504288196563720703125);
            float2 param_5 = p * 6.0;
            float d = ((dot(p, n) / (asp + 0.3499999940395355224609375)) + (0.100000001490116119384765625 * _noise(param_5))) - ((e * 2.5) - 1.25);
            float2 param_6 = in.uv;
            float2 param_7 = in.uv;
            float param_8 = d;
            float param_9 = 0.0199999995529651641845703125;
            c = mix(A(param_6, uA, uASmplr), B(param_7, uB, uBSmplr), float3(smoothstep(-0.02999999932944774627685546875, 0.02999999932944774627685546875, d))) + (edge * glow(param_8, param_9));
        }
        else
        {
            if (k == 1)
            {
                float r = length(p) - (e * 2.2999999523162841796875);
                float2 param_10 = in.uv;
                float2 param_11 = in.uv - ((fast::normalize(p + float2(9.9999997473787516355514526367188e-05)) * 0.0500000007450580596923828125) * exp((-abs(r)) * 7.0));
                float param_12 = r;
                float param_13 = 0.02999999932944774627685546875;
                c = mix(A(param_10, uA, uASmplr), B(param_11, uB, uBSmplr), float3(smoothstep(-0.0199999995529651641845703125, 0.0199999995529651641845703125, r))) + (edge * glow(param_12, param_13));
            }
            else
            {
                if (k == 2)
                {
                    float2 q = in.uv - float2(0.5);
                    c = float3(0.0);
                    for (int i = 0; i < 8; i++)
                    {
                        float z = 1.0 - ((bump * 0.04500000178813934326171875) * float(i));
                        float2 param_14 = float2(0.5) + ((q * z) * (1.0 - (0.449999988079071044921875 * e)));
                        float2 param_15 = float2(0.5) + ((q * z) * (1.35000002384185791015625 - (0.3499999940395355224609375 * e)));
                        c += mix(B(param_14, uB, uBSmplr), A(param_15, uA, uASmplr), float3(e));
                    }
                    c /= float3(8.0);
                    c *= (1.0 + (bump * 0.25));
                }
                else
                {
                    if (k == 3)
                    {
                        float b = floor(in.uv.y * 28.0);
                        float param_16 = b + floor(F.clock.x * 18.0);
                        float _908 = h11(param_16);
                        float j = ((_908 - 0.5) * bump) * 0.3499999940395355224609375;
                        float2 q_1 = float2(fract(in.uv.x + j), in.uv.y);
                        float param_17 = (b * 1.7000000476837158203125) + 3.0;
                        float _928 = h11(param_17);
                        float w = step(_928, e);
                        float2 param_18 = q_1;
                        float2 param_19 = q_1;
                        float3 x = mix(B(param_18, uB, uBSmplr), A(param_19, uA, uASmplr), float3(w));
                        float2 param_20 = q_1 + float2(0.0199999995529651641845703125 * bump, 0.0);
                        float2 param_21 = q_1 + float2(0.0199999995529651641845703125 * bump, 0.0);
                        float3 y = mix(B(param_20, uB, uBSmplr), A(param_21, uA, uASmplr), float3(w));
                        c = float3(y.x, x.y, x.z);
                    }
                    else
                    {
                        if (k == 4)
                        {
                            float2 g = float2(16.0 * asp, 16.0);
                            float2 id = floor(in.uv * g);
                            float2 param_22 = id;
                            float param_23 = ((e * 1.60000002384185791015625) - (h21(param_22) * 0.60000002384185791015625)) * 1.0;
                            float d_1 = sat(param_23);
                            float2 f = fract(in.uv * g) - float2(0.5);
                            float o = step(fast::max(abs(f.x), abs(f.y)), d_1 * 0.5);
                            float2 param_24 = in.uv;
                            float2 param_25 = in.uv;
                            c = mix(B(param_24, uB, uBSmplr), A(param_25, uA, uASmplr), float3(o)) + (((edge * o) * (1.0 - d_1)) * 0.800000011920928955078125);
                        }
                        else
                        {
                            float a = (bump * 2.599999904632568359375) * exp((-length(p)) * 1.2000000476837158203125);
                            float param_26 = a;
                            float2 q_2 = (((rot(param_26) * p) / float2(asp, 1.0)) * 0.5) + float2(0.5);
                            float2 param_27 = q_2;
                            float2 param_28 = q_2;
                            c = mix(B(param_27, uB, uBSmplr), A(param_28, uA, uASmplr), float3(e)) * (1.0 + (0.20000000298023223876953125 * bump));
                        }
                    }
                }
            }
        }
    }
    int param_29 = s;
    float tr = trail(param_29);
    if ((tr > 0.0) && (m >= 0.999000012874603271484375))
    {
        float k_1 = F.camR.w * 60.0;
        float param_30 = (0.0035000001080334186553955078125 * k_1) * sin(F.flow.x * 0.300000011920928955078125);
        float2 q_3 = float2(0.5) + ((rot(param_30) * (in.uv - float2(0.5))) * (1.0 - ((0.006000000052154064178466796875 + (0.01200000010430812835693359375 * F.hit.x)) * k_1)));
        float2 param_31 = q_3;
        float3 h = uPrev.sample(uPrevSmplr, rt(param_31)).xyz * pow(tr, k_1);
        c = fast::max(c, h * float3(0.98500001430511474609375, 0.9700000286102294921875, 1.0));
    }
    float r_1 = length(p);
    c *= (1.0 + ((0.2199999988079071044921875 * F.hit.x) * beatPulse(F)));
    int param_32 = s;
    int param_33 = look(param_32, F);
    float param_34 = 0.4000000059604644775390625;
    c += (((palL(param_33, param_34) * F.show.y) * 0.100000001490116119384765625) * exp((-3.0) * abs(r_1 - (1.2000000476837158203125 * (1.0 - F.show.y)))));
    out.fragColor = float4(fast::min(c, float3(48.0)), 1.0);
    return out;
}

