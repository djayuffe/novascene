// Generated from shaders/scene.frag by tools/gen_msl.sh. Do not edit.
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

// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()
template<typename Tx, typename Ty>
inline Tx mod(Tx x, Ty y)
{
    return x - y * floor(x / y);
}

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
    float4 spec[16];
    float4 wave[32];
};

constant int kScene_tmp [[function_constant(0)]];
constant int kScene = is_function_constant_defined(kScene_tmp) ? kScene_tmp : 0;
constant bool _1618 = (kScene == 2);
constant bool _1715 = (kScene == 5);
constant bool _1728 = (kScene == 7);
constant bool _1847 = (kScene == 17);
constant bool _2058 = (kScene == 23);
constant bool _2138 = (kScene == 33);
constant bool _2408 = (kScene == 2);
constant bool _2415 = (kScene == 7);
constant bool _2464 = (kScene == 2);
constant bool _2465 = (kScene == 7);
constant bool _2466 = (_2464 || _2465);
constant bool _2529 = (kScene == 7);
constant bool _2531 = (kScene == 2);
constant bool _2671 = (kScene == 7);
constant bool _2672 = (kScene == 17);
constant bool _2673 = (_2671 || _2672);
constant bool _2699 = (kScene == 17);

constant spvUnsafeArray<float3, 8> _820 = spvUnsafeArray<float3, 8>({ float3(0.100000001490116119384765625, 0.0199999995529651641845703125, 0.3499999940395355224609375), float3(0.00999999977648258209228515625, 0.0500000007450580596923828125, 0.2199999988079071044921875), float3(0.180000007152557373046875, 0.00999999977648258209228515625, 0.0199999995529651641845703125), float3(0.0199999995529651641845703125, 0.100000001490116119384765625, 0.20000000298023223876953125), float3(0.119999997317790985107421875, 0.0199999995529651641845703125, 0.2800000011920928955078125), float3(0.00999999977648258209228515625, 0.100000001490116119384765625, 0.119999997317790985107421875), float3(0.100000001490116119384765625, 0.02999999932944774627685546875, 0.14000000059604644775390625), float3(0.02999999932944774627685546875, 0.039999999105930328369140625, 0.1599999964237213134765625) });
constant spvUnsafeArray<float3, 8> _842 = spvUnsafeArray<float3, 8>({ float3(1.0, 0.07999999821186065673828125, 0.5), float3(0.039999999105930328369140625, 0.4000000059604644775390625, 1.0), float3(1.0, 0.14000000059604644775390625, 0.0199999995529651641845703125), float3(0.039999999105930328369140625, 0.89999997615814208984375, 0.519999980926513671875), float3(0.519999980926513671875, 0.119999997317790985107421875, 1.0), float3(0.449999988079071044921875, 1.0, 0.100000001490116119384765625), float3(1.0, 0.2800000011920928955078125, 0.4000000059604644775390625), float3(0.949999988079071044921875, 0.20000000298023223876953125, 0.800000011920928955078125) });
constant spvUnsafeArray<float3, 8> _865 = spvUnsafeArray<float3, 8>({ float3(1.0, 0.60000002384185791015625, 0.1599999964237213134765625), float3(0.5, 0.939999997615814208984375, 1.0), float3(1.0, 0.7200000286102294921875, 0.2199999988079071044921875), float3(0.4199999868869781494140625, 0.3400000035762786865234375, 1.0), float3(1.0, 0.699999988079071044921875, 0.2800000011920928955078125), float3(0.0, 0.7200000286102294921875, 0.87999999523162841796875), float3(0.5, 0.7799999713897705078125, 1.0), float3(0.1500000059604644775390625, 0.800000011920928955078125, 1.0) });
constant spvUnsafeArray<float3, 12> _5967 = spvUnsafeArray<float3, 12>({ float3(0.0, 0.52569997310638427734375, 0.85070002079010009765625), float3(0.0, -0.52569997310638427734375, 0.85070002079010009765625), float3(0.0, 0.52569997310638427734375, -0.85070002079010009765625), float3(0.0, -0.52569997310638427734375, -0.85070002079010009765625), float3(0.52569997310638427734375, 0.85070002079010009765625, 0.0), float3(-0.52569997310638427734375, 0.85070002079010009765625, 0.0), float3(0.52569997310638427734375, -0.85070002079010009765625, 0.0), float3(-0.52569997310638427734375, -0.85070002079010009765625, 0.0), float3(0.85070002079010009765625, 0.0, 0.52569997310638427734375), float3(0.85070002079010009765625, 0.0, -0.52569997310638427734375), float3(-0.85070002079010009765625, 0.0, 0.52569997310638427734375), float3(-0.85070002079010009765625, 0.0, -0.52569997310638427734375) });
constant spvUnsafeArray<float3, 10> _12163 = spvUnsafeArray<float3, 10>({ float3(0.57735002040863037109375), float3(-0.57735002040863037109375, 0.57735002040863037109375, 0.57735002040863037109375), float3(0.57735002040863037109375, -0.57735002040863037109375, 0.57735002040863037109375), float3(0.57735002040863037109375, 0.57735002040863037109375, -0.57735002040863037109375), float3(0.0, 0.35681998729705810546875, 0.9341700077056884765625), float3(0.0, -0.35681998729705810546875, 0.9341700077056884765625), float3(0.9341700077056884765625, 0.0, 0.35681998729705810546875), float3(0.9341700077056884765625, 0.0, -0.35681998729705810546875), float3(0.35681998729705810546875, 0.9341700077056884765625, 0.0), float3(-0.35681998729705810546875, 0.9341700077056884765625, 0.0) });

struct scene_fs_out
{
    float4 fragColor [[color(0)]];
};

struct scene_fs_in
{
    float2 uv [[user(locn0)]];
};

static inline __attribute__((always_inline))
int look(thread const int& s, constant Frame& F)
{
    return ((s * 5) + int(F.clock.w * 8.0)) % 8;
}

static inline __attribute__((always_inline))
float3 palL(thread const int& l, thread const float& t)
{
    float x = fract(t) * 3.0;
    float3 a = _820[l];
    float3 b = _842[l];
    float3 c = _865[l];
    float f = smoothstep(0.0, 1.0, fract(x));
    float3 _876;
    if (x < 1.0)
    {
        _876 = mix(a, b, float3(f));
    }
    else
    {
        float3 _887;
        if (x < 2.0)
        {
            _887 = mix(b, c, float3(f));
        }
        else
        {
            _887 = mix(c, a, float3(f));
        }
        _876 = _887;
    }
    return _876;
}

static inline __attribute__((always_inline))
float3 pal(thread const float& t, constant Frame& F)
{
    int param = kScene;
    int param_1 = look(param, F);
    float param_2 = t;
    return palL(param_1, param_2);
}

static inline __attribute__((always_inline))
float3 hot(thread const float& t, constant Frame& F)
{
    int param = kScene;
    int l = look(param, F);
    return mix(_842[l], _865[l], float3(0.5 + (0.5 * sin(6.283185482025146484375 * t))));
}

static inline __attribute__((always_inline))
float sat(thread const float& x)
{
    return fast::clamp(x, 0.0, 1.0);
}

static inline __attribute__((always_inline))
float3 plasmaField(thread const float2& p, constant Frame& F, thread float& PX)
{
    float2 q = p;
    for (int i = 1; i < 5; i++)
    {
        float f = float(i);
        q += (float2(sin((((f * 1.7000000476837158203125) * q.y) + (F.flow.x * 0.550000011920928955078125)) + f), cos((((f * 1.60000002384185791015625) * q.x) - (F.flow.x * 0.4699999988079071044921875)) + (f * 2.0))) * (0.4199999868869781494140625 / f));
    }
    float v = (0.5 + (0.25 * sin((q.x * 2.599999904632568359375) + (F.flow.x * 0.4000000059604644775390625)))) + (0.25 * sin((q.y * 3.099999904632568359375) + q.x));
    float e = length(float2(dfdx(v), dfdy(v))) / PX;
    float param = v + (F.clock.x * 0.0199999995529651641845703125);
    float param_1 = v;
    float param_2 = 1.0 - (abs(fract(v * 6.0) - 0.5) * 3.0);
    float param_3 = 1.0 - (e * 0.449999988079071044921875);
    return ((pal(param, F) * (0.3499999940395355224609375 + (0.64999997615814208984375 * v))) + ((hot(param_1, F) * pow(sat(param_2), 4.0)) * 0.3499999940395355224609375)) + (((float3(1.0, 0.949999988079071044921875, 0.89999997615814208984375) * pow(sat(param_3), 8.0)) * 0.25) * F.band.z);
}

static inline __attribute__((always_inline))
float h21(thread const float2& p)
{
    float3 q = fract(p.xyx * 0.103100001811981201171875);
    q += float3(dot(q, q.yzx + float3(33.3300018310546875)));
    return fract((q.x + q.y) * q.z);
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
float3 cardAt(thread const float2& q, thread const float& layer, thread const float& ca, texture2d_array<float> uLogo, sampler uLogoSmplr)
{
    float2 u = float2((q.x * 0.5) + 0.5, 0.5 - (q.y * 0.5));
    float3 _2756 = float3(u + float2(ca, 0.0), layer);
    float3 _2764 = float3(u, layer);
    float3 _2775 = float3(u - float2(ca, 0.0), layer);
    return float3(uLogo.sample(uLogoSmplr, _2756.xy, uint(round(_2756.z))).x, uLogo.sample(uLogoSmplr, _2764.xy, uint(round(_2764.z))).y, uLogo.sample(uLogoSmplr, _2775.xy, uint(round(_2775.z))).z);
}

static inline __attribute__((always_inline))
int chr(thread const int& x, thread const int& y, texture2d<uint> uText, sampler uTextSmplr)
{
    return int(uText.read(uint2(int2(x, y)), 0).x);
}

static inline __attribute__((always_inline))
int slen(thread const int& s, texture2d<uint> uText, sampler uTextSmplr)
{
    int param = (s * 16) + 15;
    int param_1 = 9;
    return chr(param, param_1, uText, uTextSmplr);
}

static inline __attribute__((always_inline))
float gbit(thread const int2& c, thread const int& ch, texture2d<uint> uText, sampler uTextSmplr)
{
    bool _979 = c.x < 0;
    bool _987;
    if (!_979)
    {
        _987 = c.x > 4;
    }
    else
    {
        _987 = _979;
    }
    bool _994;
    if (!_987)
    {
        _994 = c.y < 0;
    }
    else
    {
        _994 = _987;
    }
    bool _1002;
    if (!_994)
    {
        _1002 = c.y > 6;
    }
    else
    {
        _1002 = _994;
    }
    if (_1002)
    {
        return 0.0;
    }
    int param = ch;
    int param_1 = 2 + c.y;
    return float((chr(param, param_1, uText, uTextSmplr) >> (4 - c.x)) & 1);
}

static inline __attribute__((always_inline))
float glyph(thread const float2& q, thread const int& ch, thread const float& w, texture2d<uint> uText, sampler uTextSmplr)
{
    bool _1022 = ch == 0;
    bool _1030;
    if (!_1022)
    {
        _1030 = q.x < (-1.0);
    }
    else
    {
        _1030 = _1022;
    }
    bool _1038;
    if (!_1030)
    {
        _1038 = q.x > 6.0;
    }
    else
    {
        _1038 = _1030;
    }
    bool _1045;
    if (!_1038)
    {
        _1045 = q.y < (-1.0);
    }
    else
    {
        _1045 = _1038;
    }
    bool _1052;
    if (!_1045)
    {
        _1052 = q.y > 8.0;
    }
    else
    {
        _1052 = _1045;
    }
    if (_1052)
    {
        return 0.0;
    }
    float2 g = q - float2(0.5);
    int2 i = int2(floor(g));
    float2 f = smoothstep(float2(0.5 - w), float2(0.5 + w), fract(g));
    int2 param = i;
    int param_1 = ch;
    int2 param_2 = i + int2(1, 0);
    int param_3 = ch;
    int2 param_4 = i + int2(0, 1);
    int param_5 = ch;
    int2 param_6 = i + int2(1);
    int param_7 = ch;
    return mix(mix(gbit(param, param_1, uText, uTextSmplr), gbit(param_2, param_3, uText, uTextSmplr), f.x), mix(gbit(param_4, param_5, uText, uTextSmplr), gbit(param_6, param_7, uText, uTextSmplr), f.x), f.y);
}

static inline __attribute__((always_inline))
float textRow(thread const float2& p, thread const int& x0, thread const int& y0, thread const int& n, thread const float& h, thread const float& px, texture2d<uint> uText, sampler uTextSmplr)
{
    float s = 7.0 / h;
    float2 q = (float2(p.x, -p.y) * s) + float2(0.0, 3.5);
    int c = int(floor(q.x / 6.0));
    bool _1138 = (c < 0) || (c >= n);
    bool _1145;
    if (!_1138)
    {
        _1145 = q.y < (-1.0);
    }
    else
    {
        _1145 = _1138;
    }
    bool _1152;
    if (!_1145)
    {
        _1152 = q.y > 8.0;
    }
    else
    {
        _1152 = _1145;
    }
    if (_1152)
    {
        return 0.0;
    }
    int param = x0 + c;
    int param_1 = y0;
    float2 param_2 = float2(q.x - (float(c) * 6.0), q.y);
    int param_3 = chr(param, param_1, uText, uTextSmplr);
    float param_4 = fast::clamp(px * s, 0.0199999995529651641845703125, 0.5);
    return glyph(param_2, param_3, param_4, uText, uTextSmplr);
}

static inline __attribute__((always_inline))
float label(thread const float2& p, thread const int& s, thread const float& h, thread const float& px, texture2d<uint> uText, sampler uTextSmplr)
{
    int param = s;
    int n = slen(param, uText, uTextSmplr);
    float2 param_1 = p + float2((((float(n) * 3.0) * h) / 7.0) - ((0.5 * h) / 7.0), 0.0);
    int param_2 = s * 16;
    int param_3 = 9;
    int param_4 = n;
    float param_5 = h;
    float param_6 = px;
    return textRow(param_1, param_2, param_3, param_4, param_5, param_6, uText, uTextSmplr);
}

static inline __attribute__((always_inline))
float3 plasma(thread const float2& p, constant Frame& F, texture2d<uint> uText, sampler uTextSmplr, texture2d_array<float> uLogo, sampler uLogoSmplr, thread float& PX)
{
    float2 param = p;
    float3 bg = plasmaField(param, F, PX);
    float hold = 1.0 - smoothstep(0.87999999523162841796875, 1.0, F.show.z);
    float3 c = bg * mix(1.0, 0.2199999988079071044921875, hold);
    if (F.logo.z > 0.5)
    {
        float n = fast::max(F.logo.x, 1.0);
        float f = fast::min(F.show.z / 0.89999997615814208984375, 0.999989986419677734375) * n;
        float L = floor(f);
        float ph = fract(f);
        float asp = F.res.x / F.res.y;
        float h = fast::min(1.0, asp / F.logo.y);
        float z = (1.0499999523162841796875 - (0.0500000007450580596923828125 * ph)) * ((1.0 + (0.0500000007450580596923828125 * F.hit.x)) + (0.100000001490116119384765625 * exp((-ph) * 9.0)));
        float2 q = p / ((float2(F.logo.y, 1.0) * h) * z);
        float edge = smoothstep(1.0, 0.98500001430511474609375, fast::max(abs(q.x), abs(q.y)));
        float ca = (0.00150000001303851604461669921875 + (0.00999999977648258209228515625 * F.hit.x)) + (0.0199999995529651641845703125 * exp((-ph) * 10.0));
        float k = mod(L, 5.0);
        float a = smoothstep(0.7200000286102294921875, 1.0, ph);
        float m;
        if (k < 1.0)
        {
            m = step(fract(q.y * 9.0), a);
        }
        else
        {
            if (k < 2.0)
            {
                m = smoothstep(-0.100000001490116119384765625, 0.100000001490116119384765625, (a * 1.7000000476837158203125) - length(p));
            }
            else
            {
                if (k < 3.0)
                {
                    float2 param_1 = floor(q * float2(24.0, 14.0));
                    m = step(h21(param_1), a);
                }
                else
                {
                    if (k < 4.0)
                    {
                        m = smoothstep(-0.0500000007450580596923828125, 0.0500000007450580596923828125, ((a * 4.400000095367431640625) - 2.2000000476837158203125) - (q.x + q.y));
                    }
                    else
                    {
                        float param_2 = floor(q.y * 26.0) + L;
                        float _3066 = h11(param_2);
                        q.x += ((((_3066 - 0.5) * a) * 0.699999988079071044921875) * (1.0 - a));
                        m = step(0.5, a);
                    }
                }
            }
        }
        float2 param_3 = q;
        float param_4 = L;
        float param_5 = ca;
        float3 A = cardAt(param_3, param_4, param_5, uLogo, uLogoSmplr);
        float2 param_6 = q;
        float param_7 = fast::min(L + 1.0, n - 1.0);
        float param_8 = ca;
        float3 B = cardAt(param_6, param_7, param_8, uLogo, uLogoSmplr);
        float3 k3 = mix(A, B, float3(m));
        k3 *= k3;
        float sweep = exp((-60.0) * pow((q.x + (q.y * 0.3499999940395355224609375)) - ((ph * 4.0) - 2.0), 2.0));
        c = mix(c, (k3 * (1.35000002384185791015625 + (0.5 * exp((-ph) * 8.0)))) + ((k3 * sweep) * 2.2000000476837158203125), float3(edge * hold));
    }
    else
    {
        float2 q_1 = p * (1.0 - (0.0599999986588954925537109375 * F.hit.x));
        float s = 0.86000001430511474609375;
        float2 param_9 = q_1;
        int param_10 = 2;
        float param_11 = s;
        float param_12 = PX;
        float a_1 = label(param_9, param_10, param_11, param_12, uText, uTextSmplr);
        float ex = 0.0;
        for (int i = 1; i < 9; i++)
        {
            float2 param_13 = q_1 + (float2(0.01200000010430812835693359375, 0.01400000043213367462158203125) * float(i));
            int param_14 = 2;
            float param_15 = s;
            float param_16 = PX;
            ex = fast::max(ex, label(param_13, param_14, param_15, param_16, uText, uTextSmplr) * (1.0 - (float(i) * 0.0900000035762786865234375)));
        }
        c *= (1.0 - (0.449999988079071044921875 * hold));
        int param_17 = 0;
        c = mix(c, (_820[look(param_17, F)] * 0.60000002384185791015625) * ex, float3(step(0.0500000007450580596923828125, ex) * hold));
        float param_18 = 0.100000001490116119384765625;
        float3 chrome = mix(hot(param_18, F), float3(1.2000000476837158203125), float3(smoothstep(-0.4000000059604644775390625, 0.4000000059604644775390625, sin((q_1.y * 9.0) + F.clock.x)))) * (1.0 + (2.0 * exp((-40.0) * pow((q_1.x - mod(F.clock.x * 1.39999997615814208984375, 5.0)) + 2.5, 2.0))));
        c = mix(c, chrome, float3(a_1 * hold));
    }
    return c * smoothstep(0.0, 0.0599999986588954925537109375, F.show.z);
}

static inline __attribute__((always_inline))
float2x2 rot(thread const float& a)
{
    float c = cos(a);
    float s = sin(a);
    return float2x2(float2(c, -s), float2(s, c));
}

static inline __attribute__((always_inline))
float spec(thread int& i, constant Frame& F)
{
    i = clamp(i, 0, 63);
    return F.spec[i >> 2][i & 3];
}

static inline __attribute__((always_inline))
float glow(thread const float& d, thread const float& w)
{
    return (w * w) / ((d * d) + (w * w));
}

static inline __attribute__((always_inline))
float3 tunnel(thread const float2& p, constant Frame& F, thread float& PX)
{
    float2 c = float2(sin(F.flow.x * 0.5), cos(F.flow.x * 0.37000000476837158203125)) * 0.2800000011920928955078125;
    float param = F.flow.w * 0.4000000059604644775390625;
    float2 q = rot(param) * (p - c);
    float r = pow(pow(abs(q.x), 5.0) + pow(abs(q.y), 5.0), 0.20000000298023223876953125);
    r = mix(length(q), r, 0.5 + (0.5 * sin(F.clock.x * 0.20999999344348907470703125)));
    float z = 0.550000011920928955078125 / fast::max(r, 0.01200000010430812835693359375);
    float param_1 = z * 0.119999997317790985107421875;
    q += ((float2(sin((z * 0.5) + F.flow.x), cos((z * 0.4000000059604644775390625) + (F.flow.x * 0.800000011920928955078125))) * 0.1599999964237213134765625) * sat(param_1));
    float a = (precise::atan2(q.y, q.x) / 6.283185482025146484375) + ((0.02999999932944774627685546875 * z) * sin(F.clock.x * 0.20000000298023223876953125));
    float2 g = float2(a * 16.0, ((z * 2.2000000476837158203125) + (F.flow.x * 4.0)) + (F.flow.z * 2.0));
    float2 id = float2(mod(floor(g.x), 16.0), floor(g.y));
    float2 f = abs(fract(g) - float2(0.5));
    float param_2 = fast::max((z * PX) * 4.0, 0.0199999995529651641845703125);
    float w = sat(param_2);
    float panel = 1.0 - smoothstep(0.4000000059604644775390625 - w, 0.4000000059604644775390625, fast::max(f.x, f.y));
    float _3397;
    if (id.x < 8.0)
    {
        _3397 = id.x;
    }
    else
    {
        _3397 = 15.0 - id.x;
    }
    float2 param_3 = id;
    int param_4 = (int(_3397) * 6) + int(h21(param_3) * 6.0);
    float _3417 = spec(param_4, F);
    float lv = _3417;
    float2 param_5 = id + float2(3.0);
    float lit = smoothstep(0.550000011920928955078125, 1.0, h21(param_5) + (lv * 0.89999997615814208984375));
    float2 sg = abs(fract(g * float2(3.0, 4.0)) - float2(0.5));
    float param_6 = 1.0 - (w * 4.0);
    float tread = 1.0 - ((0.550000011920928955078125 * smoothstep(0.36000001430511474609375, 0.439999997615814208984375, fast::max(sg.x, sg.y))) * sat(param_6));
    float2 param_7 = id;
    float param_8 = (id.y * 0.04500000178813934326171875) + (h21(param_7) * 0.20000000298023223876953125);
    float2 param_9 = id * 1.7000000476837158203125;
    float3 col = ((pal(param_8, F) * panel) * tread) * ((0.0500000007450580596923828125 + (0.119999997317790985107421875 * h21(param_9))) + ((1.14999997615814208984375 * lit) * lit));
    float ring = exp((-pow(fract(g.y * 0.125) - 0.5, 2.0)) * 240.0);
    float param_10 = 0.100000001490116119384765625;
    col += ((hot(param_10, F) * ring) * (1.2000000476837158203125 + (2.5 * F.hit.x)));
    float param_11 = 0.36000001430511474609375;
    col += (((pal(param_11, F) * (1.0 - panel)) * 0.100000001490116119384765625) * exp((-z) * 0.20000000298023223876953125));
    col *= ((exp((-z) * 0.12999999523162841796875) * smoothstep(0.0, 0.3499999940395355224609375, r + 0.0500000007450580596923828125)) * (1.0 - (0.62000000476837158203125 * smoothstep(0.449999988079071044921875, 1.5, r))));
    float param_12 = 0.4000000059604644775390625;
    float param_13 = length(p - c);
    float param_14 = 0.100000001490116119384765625 + (0.0599999986588954925537109375 * F.hit.x);
    return col + ((hot(param_12, F) * glow(param_13, param_14)) * (1.0 + F.tone.z));
}

static inline __attribute__((always_inline))
void look3(thread const float3& ro, thread const float3& ta, thread float2& p, thread const float& fl, thread float3& rd, constant Frame& F)
{
    float3 f = fast::normalize(ta - ro);
    float3 r = fast::normalize(cross(f, float3(0.0, 1.0, 0.0)));
    float3 u = cross(r, f);
    float param = F.camP.w;
    p = rot(param) * p;
    rd = fast::normalize(((r * p.x) + (u * p.y)) + (f * (fl + (0.119999997317790985107421875 * F.hit.x))));
}

static inline __attribute__((always_inline))
float3 backdrop(thread const float3& d, constant Frame& F)
{
    float param = 0.0500000007450580596923828125;
    float param_1 = 0.0;
    float param_2 = 0.100000001490116119384765625;
    return (mix(pal(param, F) * 0.300000011920928955078125, pal(param_1, F) * 0.550000011920928955078125, float3(smoothstep(-0.60000002384185791015625, 0.800000011920928955078125, d.y))) * 0.550000011920928955078125) + ((hot(param_2, F) * 0.449999988079071044921875) * exp((-abs(d.y + 0.0500000007450580596923828125)) * 9.0));
}

static inline __attribute__((always_inline))
float smin(thread const float& a, thread const float& b, thread const float& k)
{
    float h = fast::max(k - abs(a - b), 0.0) / k;
    return fast::min(a, b) - (((h * h) * k) * 0.25);
}

static inline __attribute__((always_inline))
float mapBulb(thread const float3& p, thread float& trap, constant Frame& F)
{
    float3 z = p;
    float dr = 1.0;
    float r = 0.0;
    trap = 1000.0;
    float pw = (7.0 + (1.2000000476837158203125 * sin(F.clock.x * 0.12999999523162841796875))) + (0.5 * F.tone.x);
    for (int i = 0; i < 7; i++)
    {
        r = length(z);
        if (r > 1.7999999523162841796875)
        {
            break;
        }
        float th = (acos(fast::clamp(z.y / fast::max(r, 9.9999997473787516355514526367188e-06), -1.0, 1.0)) * pw) + (F.flow.x * 0.119999997317790985107421875);
        float ph = precise::atan2(z.z, z.x) * pw;
        dr = ((pow(r, pw - 1.0) * pw) * dr) + 1.0;
        z = (float3(sin(th) * cos(ph), cos(th), sin(th) * sin(ph)) * pow(r, pw)) + p;
        trap = fast::min(trap, dot(z, z));
    }
    return ((0.5 * log(fast::max(r, 9.9999997473787516355514526367188e-05))) * r) / dr;
}

static inline __attribute__((always_inline))
float ico(thread const float3& p, thread const float& r)
{
    float3 q = abs(p);
    float d = dot(q, float3(0.57735002040863037109375));
    float3 n = float3(0.0, 0.3568221032619476318359375, 0.934172332286834716796875);
    d = fast::max(d, fast::max(dot(q, n), fast::max(dot(q, n.yzx), dot(q, n.zxy))));
    return d - r;
}

static inline __attribute__((always_inline))
float gyroid(thread float3& p, thread const float& s, thread const float& th)
{
    p *= s;
    return (abs(dot(sin(p), cos(p.zxy))) - th) / (s * 1.4500000476837158203125);
}

static inline __attribute__((always_inline))
float h31(thread float3& p)
{
    p = fract(p * 0.103100001811981201171875);
    p += float3(dot(p, p.zyx + float3(31.31999969482421875)));
    return fract((p.x + p.y) * p.z);
}

static inline __attribute__((always_inline))
float vnoise(thread const float3& p)
{
    float3 i = floor(p);
    float3 f = fract(p);
    f = (f * f) * (float3(3.0) - (f * 2.0));
    float3 param = i;
    float _625 = h31(param);
    float3 param_1 = i + float3(1.0, 0.0, 0.0);
    float _630 = h31(param_1);
    float3 param_2 = i + float3(0.0, 1.0, 0.0);
    float _638 = h31(param_2);
    float3 param_3 = i + float3(1.0, 1.0, 0.0);
    float _643 = h31(param_3);
    float3 param_4 = i + float3(0.0, 0.0, 1.0);
    float _654 = h31(param_4);
    float3 param_5 = i + float3(1.0, 0.0, 1.0);
    float _659 = h31(param_5);
    float3 param_6 = i + float3(0.0, 1.0, 1.0);
    float _667 = h31(param_6);
    float3 param_7 = i + float3(1.0);
    float _672 = h31(param_7);
    return mix(mix(mix(_625, _630, f.x), mix(_638, _643, f.x), f.y), mix(mix(_654, _659, f.x), mix(_667, _672, f.x), f.y), f.z);
}

static inline __attribute__((always_inline))
float map(thread float3& p, constant Frame& F, thread float& matId)
{
    matId = 0.0;
    if (_1618)
    {
        float d = 1000.0;
        for (int i = 0; i < 6; i++)
        {
            float f = float(i);
            float3 c = float3(sin((F.flow.x * (0.5 + (f * 0.070000000298023223876953125))) + (f * 2.099999904632568359375)), 0.550000011920928955078125 * sin((F.flow.x * (0.430000007152557373046875 + (f * 0.0900000035762786865234375))) + (f * 1.2999999523162841796875)), cos((F.flow.x * (0.38999998569488525390625 + (f * 0.0500000007450580596923828125))) + (f * 2.7000000476837158203125))) * (1.0499999523162841796875 + (0.3499999940395355224609375 * F.hit.x));
            int param = i * 4;
            float _1692 = spec(param, F);
            float param_1 = d;
            float param_2 = length(p - c) - ((0.4600000083446502685546875 + (0.100000001490116119384765625 * sin(f * 1.89999997615814208984375))) + (0.1599999964237213134765625 * _1692));
            float param_3 = 1.0;
            d = smin(param_1, param_2, param_3);
        }
        float g = p.y + 1.4500000476837158203125;
        if (g < d)
        {
            matId = 1.0;
            d = g;
        }
        return d;
    }
    if (_1715)
    {
        float3 param_4 = p;
        float param_5;
        float _1723 = mapBulb(param_4, param_5, F);
        float tr = param_5;
        float d_1 = _1723;
        matId = tr;
        return d_1;
    }
    if (_1728)
    {
        float3 q = p;
        float param_6 = F.flow.w * 0.5;
        float3 _1738 = q;
        float2 _1740 = _1738.xz * rot(param_6);
        q.x = _1740.x;
        q.z = _1740.y;
        float d_2 = 1000.0;
        for (int i_1 = 0; i_1 < 4; i_1++)
        {
            float param_7 = (F.flow.x * 0.20999999344348907470703125) + 0.60000002384185791015625;
            float3 _1761 = q;
            float2 _1763 = _1761.xy * rot(param_7);
            q.x = _1763.x;
            q.y = _1763.y;
            float param_8 = 0.89999997615814208984375;
            float3 _1770 = q;
            float2 _1772 = _1770.yz * rot(param_8);
            q.y = _1772.x;
            q.z = _1772.y;
            float R = 1.4500000476837158203125 - (0.2800000011920928955078125 * float(i_1));
            float2 k = float2(length(q.xz) - R, q.y);
            float a = precise::atan2(q.z, q.x);
            d_2 = fast::min(d_2, fast::max(length(k) - 0.100000001490116119384765625, -(((abs(fract(((a * 12.0) / 6.283185482025146484375) + 0.5) - 0.5) * R) * 0.519999980926513671875) - 0.014999999664723873138427734375)));
        }
        float s = (length(p) - 0.300000011920928955078125) - (0.100000001490116119384765625 * F.hit.x);
        if (s < d_2)
        {
            d_2 = s;
            matId = 2.0;
        }
        float g_1 = p.y + 1.75;
        if (g_1 < d_2)
        {
            matId = 1.0;
            d_2 = g_1;
        }
        return d_2;
    }
    if (_1847)
    {
        float3 q_1 = p;
        float param_9 = F.flow.x * 0.310000002384185791015625;
        float3 _1858 = q_1;
        float2 _1860 = _1858.xy * rot(param_9);
        q_1.x = _1860.x;
        q_1.y = _1860.y;
        float param_10 = F.flow.w;
        float3 _1869 = q_1;
        float2 _1871 = _1869.xz * rot(param_10);
        q_1.x = _1871.x;
        q_1.z = _1871.y;
        float3 param_11 = q_1;
        float param_12 = 0.87999999523162841796875 + (0.0500000007450580596923828125 * F.hit.x);
        float d_3 = ico(param_11, param_12);
        float3 param_13 = q_1;
        float param_14 = 0.800000011920928955078125;
        float cut = ico(param_13, param_14);
        d_3 = fast::max(d_3, (-cut) + 0.0);
        float e = 1000.0;
        float3 a_1 = abs(q_1);
        float3 n = float3(0.0, 0.3568221032619476318359375, 0.934172332286834716796875);
        float4 v = float4(dot(a_1, float3(0.57735002040863037109375)), dot(a_1, n), dot(a_1, n.yzx), dot(a_1, n.zxy));
        float m1 = fast::max(fast::max(v.x, v.y), fast::max(v.z, v.w));
        float _1933;
        if (v.x >= m1)
        {
            _1933 = -9.0;
        }
        else
        {
            _1933 = v.x;
        }
        float _1945;
        if (v.y >= m1)
        {
            _1945 = -9.0;
        }
        else
        {
            _1945 = v.y;
        }
        float _1956;
        if (v.z >= m1)
        {
            _1956 = -9.0;
        }
        else
        {
            _1956 = v.z;
        }
        float _1967;
        if (v.w >= m1)
        {
            _1967 = -9.0;
        }
        else
        {
            _1967 = v.w;
        }
        float4 w = float4(_1933, _1945, _1956, _1967);
        e = m1 - fast::max(fast::max(w.x, w.y), fast::max(w.z, w.w));
        float frame = fast::max(d_3, e - 0.085000000894069671630859375);
        float3 param_15 = q_1;
        float param_16 = (0.4199999868869781494140625 + (0.100000001490116119384765625 * F.hit.x)) + (0.119999997317790985107421875 * F.band.x);
        float core = ico(param_15, param_16);
        d_3 = frame;
        if (core < d_3)
        {
            d_3 = core;
            matId = 2.0;
        }
        for (int i_2 = 0; i_2 < 3; i_2++)
        {
            float a_2 = (F.flow.x * 0.800000011920928955078125) + ((float(i_2) * 6.283185482025146484375) / 3.0);
            float s_1 = length(p - float3(cos(a_2) * 1.60000002384185791015625, 0.3499999940395355224609375 * sin(a_2 * 2.0), sin(a_2) * 1.60000002384185791015625)) - 0.12999999523162841796875;
            if (s_1 < d_3)
            {
                d_3 = s_1;
                matId = 3.0;
            }
        }
        return d_3;
    }
    if (_2058)
    {
        float param_17 = F.flow.x * 0.17000000178813934326171875;
        float3 _2067 = p;
        float2 _2069 = _2067.xy * rot(param_17);
        p.x = _2069.x;
        p.y = _2069.y;
        float param_18 = F.flow.w * 0.699999988079071044921875;
        float3 _2079 = p;
        float2 _2081 = _2079.xz * rot(param_18);
        p.x = _2081.x;
        p.z = _2081.y;
        float a_3 = precise::atan2(p.z, p.x);
        float2 k_1 = float2(length(p.xz) - 1.0499999523162841796875, p.y);
        float param_19 = a_3 * 1.5;
        k_1 *= rot(param_19);
        k_1.x = abs(k_1.x) - 0.36000001430511474609375;
        return (((length(k_1) - 0.1550000011920928955078125) - ((0.04500000178813934326171875 * sin((a_3 * 24.0) + (F.flow.z * 5.0))) * 0.4000000059604644775390625)) - (0.0500000007450580596923828125 * F.tone.x)) * 0.62000000476837158203125;
    }
    if (_2138)
    {
        float3 param_20 = p;
        float param_21 = 1.5499999523162841796875;
        float param_22 = 0.2800000011920928955078125;
        float _2147 = gyroid(param_20, param_21, param_22);
        float d_4 = _2147;
        float3 param_23 = p * 5.0;
        d_4 += (0.070000000298023223876953125 * (vnoise(param_23) - 0.5));
        float2 path = p.xy - float2(0.60000002384185791015625 * sin(p.z * 0.3499999940395355224609375), 0.449999988079071044921875 * cos(p.z * 0.2700000107288360595703125));
        d_4 = fast::max(d_4, 0.62000000476837158203125 - length(path));
        return d_4 * 0.800000011920928955078125;
    }
    return 1000.0;
}

static inline __attribute__((always_inline))
float march(thread const float3& ro, thread const float3& rd, thread const float& mx, thread const int& n, constant Frame& F, thread float& matId)
{
    float t = 0.0199999995529651641845703125;
    for (int i = 0; i < n; i++)
    {
        float3 param = ro + (rd * t);
        float _2251 = map(param, F, matId);
        float d = _2251;
        if (d < ((0.0007999999797903001308441162109375 * t) + 0.0003000000142492353916168212890625))
        {
            return t;
        }
        t += d;
        if (t > mx)
        {
            break;
        }
    }
    return -1.0;
}

static inline __attribute__((always_inline))
float3 normal(thread const float3& p, thread const float& e, constant Frame& F, thread float& matId)
{
    float2 k = float2(1.0, -1.0);
    float3 param = p + (k.xyy * e);
    float _2193 = map(param, F, matId);
    float3 param_1 = p + (k.yyx * e);
    float _2204 = map(param_1, F, matId);
    float3 param_2 = p + (k.yxy * e);
    float _2216 = map(param_2, F, matId);
    float3 param_3 = p + (k.xxx * e);
    float _2228 = map(param_3, F, matId);
    return fast::normalize((((k.xyy * _2193) + (k.yyx * _2204)) + (k.yxy * _2216)) + (k.xxx * _2228));
}

static inline __attribute__((always_inline))
float ao(thread const float3& p, thread const float3& n, constant Frame& F, thread float& matId)
{
    float o = 0.0;
    float s = 1.0;
    for (int i = 1; i < 5; i++)
    {
        float h = 0.070000000298023223876953125 * float(i);
        float3 param = p + (n * h);
        float _2342 = map(param, F, matId);
        o += ((h - _2342) * s);
        s *= 0.699999988079071044921875;
    }
    float param_1 = 1.0 - (1.7000000476837158203125 * o);
    return sat(param_1);
}

static inline __attribute__((always_inline))
float shadow(thread const float3& ro, thread const float3& rd, thread const float& mx, constant Frame& F, thread float& matId)
{
    float r = 1.0;
    float t = 0.039999999105930328369140625;
    for (int i = 0; i < 18; i++)
    {
        float3 param = ro + (rd * t);
        float _2294 = map(param, F, matId);
        float d = _2294;
        r = fast::min(r, (9.0 * d) / t);
        if ((r < 0.00999999977648258209228515625) || (t > mx))
        {
            break;
        }
        t += fast::clamp(d, 0.02999999932944774627685546875, 0.4000000059604644775390625);
    }
    float param_1 = r;
    return sat(param_1);
}

static inline __attribute__((always_inline))
float beatPulse(constant Frame& F)
{
    return exp((-5.0) * F.clock.z);
}

static inline __attribute__((always_inline))
float3 env(thread const float3& d, constant Frame& F)
{
    float param = 0.0500000007450580596923828125;
    float param_1 = 0.0;
    float3 c = mix(pal(param, F) * 0.3499999940395355224609375, pal(param_1, F) * 0.699999988079071044921875, float3(smoothstep(-0.60000002384185791015625, 0.800000011920928955078125, d.y)));
    float param_2 = 0.100000001490116119384765625;
    c += ((hot(param_2, F) * 1.2999999523162841796875) * exp((-abs(d.y + 0.0500000007450580596923828125)) * 14.0));
    float a = precise::atan2(d.z, d.x) + (F.flow.w * 0.60000002384185791015625);
    float strip = (smoothstep(0.930000007152557373046875, 0.9900000095367431640625, cos(a * 3.0)) * smoothstep(-0.20000000298023223876953125, 0.100000001490116119384765625, d.y)) * smoothstep(0.89999997615814208984375, 0.5, d.y);
    c += (((float3(1.0, 0.9700000286102294921875, 0.920000016689300537109375) * strip) * 2.599999904632568359375) * (1.0 + (0.800000011920928955078125 * F.hit.x)));
    c += (float3(1.39999997615814208984375, 1.2999999523162841796875, 1.2000000476837158203125) * smoothstep(0.89999997615814208984375, 0.959999978542327880859375, d.y));
    return c;
}

static inline __attribute__((always_inline))
float3 solid(thread const float3& ro, thread const float3& rd, thread const float& mx, thread const float3& bg, thread float& metal, constant Frame& F, thread float& matId)
{
    float3 param = ro;
    float3 param_1 = rd;
    float param_2 = mx;
    int param_3 = int(56.0 + (50.0 * F.show.w));
    float _2375 = march(param, param_1, param_2, param_3, F, matId);
    float t = _2375;
    if (t < 0.0)
    {
        return bg;
    }
    float3 x = ro + (rd * t);
    float3 param_4 = x;
    float _2390 = map(param_4, F, matId);
    float m = matId;
    float3 param_5 = x;
    float param_6 = 0.00150000001303851604461669921875 + (0.00039999998989515006542205810546875 * t);
    float3 _2402 = normal(param_5, param_6, F, matId);
    float3 n = _2402;
    float3 L = float3(0.566314995288848876953125, 0.7550866603851318359375, -0.3303504288196563720703125);
    bool _2411 = _2408 && (m > 0.5);
    bool _2419;
    if (!_2411)
    {
        _2419 = _2415 && (m == 1.0);
    }
    else
    {
        _2419 = _2411;
    }
    if (_2419)
    {
        n = float3(0.0, 1.0, 0.0);
    }
    float3 r = reflect(rd, n);
    float param_7 = dot(n, -rd);
    float fr = pow(1.0 - sat(param_7), 5.0);
    float3 param_8 = x;
    float3 param_9 = n;
    float _2440 = ao(param_8, param_9, F, matId);
    float a = _2440;
    float param_10 = dot(n, L);
    float df = sat(param_10);
    if (df > 0.0)
    {
        float3 param_11 = x + (n * 0.00999999977648258209228515625);
        float3 param_12 = L;
        float param_13 = 5.0;
        float _2459 = shadow(param_11, param_12, param_13, F, matId);
        df *= _2459;
    }
    bool floorHit = _2466 && (m == 1.0);
    float param_14 = ((0.3499999940395355224609375 + (n.y * 0.119999997317790985107421875)) + (x.y * 0.1500000059604644775390625)) + (F.clock.x * 0.0199999995529651641845703125);
    float3 alb = pal(param_14, F);
    if (floorHit)
    {
        float2 c = abs(fract(x.xz * 0.800000011920928955078125) - float2(0.5));
        float g = smoothstep(0.48500001430511474609375, 0.5, fast::max(c.x, c.y));
        float param_15 = 0.0199999995529651641845703125;
        float param_16 = 0.20000000298023223876953125;
        alb = (pal(param_15, F) * 0.4000000059604644775390625) + ((((hot(param_16, F) * g) * 0.699999988079071044921875) * exp((-length(x.xz)) * 0.25)) * (1.0 + (2.0 * beatPulse(F))));
        metal = 0.550000011920928955078125;
    }
    float3 param_17 = r;
    float3 e = env(param_17, F);
    if ((floorHit || _2529) || _2531)
    {
        float3 param_18 = x + (n * 0.0199999995529651641845703125);
        float3 param_19 = r;
        float param_20 = 8.0;
        int param_21 = int(24.0 + (20.0 * F.show.w));
        float _2551 = march(param_18, param_19, param_20, param_21, F, matId);
        float t2 = _2551;
        if (t2 > 0.0)
        {
            float3 y = (x + (n * 0.0199999995529651641845703125)) + (r * t2);
            float3 param_22 = y;
            float _2567 = map(param_22, F, matId);
            float mm = matId;
            float3 _2573;
            if (mm == 1.0)
            {
                _2573 = float3(0.0, 1.0, 0.0);
            }
            else
            {
                float3 param_23 = y;
                float param_24 = 0.0040000001899898052215576171875;
                float3 _2581 = normal(param_23, param_24, F, matId);
                _2573 = _2581;
            }
            float3 n2 = _2573;
            float param_25 = ((0.3499999940395355224609375 + (n2.y * 0.119999997317790985107421875)) + (y.y * 0.1500000059604644775390625)) + (F.clock.x * 0.0199999995529651641845703125);
            float param_26 = dot(n2, L);
            float3 param_27 = reflect(r, n2);
            e = ((pal(param_25, F) * (0.25 + (0.89999997615814208984375 * sat(param_26)))) * 0.5) + (env(param_27, F) * 0.550000011920928955078125);
            if (mm == 2.0)
            {
                float param_28 = 0.699999988079071044921875;
                e = hot(param_28, F) * (2.0 + (3.0 * F.hit.x));
            }
        }
    }
    float3 c_1 = (((alb * (0.100000001490116119384765625 + (1.2000000476837158203125 * df))) * a) * (1.0 - metal)) + (((e * mix(alb * 1.14999997615814208984375, float3(1.0), float3(0.3499999940395355224609375 + (0.64999997615814208984375 * fr)))) * mix(0.0599999986588954925537109375 + (0.89999997615814208984375 * fr), 1.0, metal)) * mix(0.449999988079071044921875, 1.0, a));
    float param_29 = dot(r, L);
    c_1 += (((float3(1.0, 0.959999978542327880859375, 0.89999997615814208984375) * pow(sat(param_29), 90.0)) * 3.0) * df);
    if (_2673 && (m == 2.0))
    {
        float param_30 = 0.60000002384185791015625 + (n.y * 0.100000001490116119384765625);
        float param_31 = dot(n, -rd);
        c_1 = hot(param_30, F) * ((1.2000000476837158203125 + (3.0 * F.hit.x)) + (0.60000002384185791015625 * pow(sat(param_31), 2.0)));
    }
    if (_2699 && (m == 3.0))
    {
        float param_32 = 0.100000001490116119384765625;
        c_1 += (hot(param_32, F) * 0.5);
    }
    float _2713;
    if (floorHit)
    {
        _2713 = exp(((-0.0500000007450580596923828125) * t) * t);
    }
    else
    {
        _2713 = exp(((-0.0040000001899898052215576171875) * t) * t);
    }
    return mix(bg, c_1, float3(_2713));
}

static inline __attribute__((always_inline))
float3 balls(thread const float2& p, constant Frame& F, thread float& matId)
{
    float3 ro = float3(sin(F.flow.w * 0.5) * 3.900000095367431640625, 0.75, cos(F.flow.w * 0.5) * 3.900000095367431640625);
    float3 param = ro;
    float3 param_1 = float3(0.0, -0.1500000059604644775390625, 0.0);
    float2 param_2 = p;
    float param_3 = 1.60000002384185791015625;
    float3 param_4;
    look3(param, param_1, param_2, param_3, param_4, F);
    float3 rd = param_4;
    float3 param_5 = rd;
    float3 param_6 = ro;
    float3 param_7 = rd;
    float param_8 = 16.0;
    float3 param_9 = backdrop(param_5, F);
    float param_10 = 0.85000002384185791015625;
    float3 _4997 = solid(param_6, param_7, param_8, param_9, param_10, F, matId);
    return _4997;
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
float fbm(thread float2& p, thread const int& n)
{
    float v = 0.0;
    float a = 0.5;
    for (int i = 0; i < n; i++)
    {
        float2 param = p;
        v += (a * _noise(param));
        p = (float2x2(float2(1.60000002384185791015625, 1.2000000476837158203125), float2(-1.2000000476837158203125, 1.60000002384185791015625)) * p) + float2(7.30000019073486328125);
        a *= 0.5;
    }
    return v;
}

static inline __attribute__((always_inline))
float2 h22(thread const float2& p)
{
    float3 q = fract(p.xyx * float3(0.103100001811981201171875, 0.10300000011920928955078125, 0.097300000488758087158203125));
    q += float3(dot(q, q.yzx + float3(33.3300018310546875)));
    return fract((q.xx + q.yz) * q.zy);
}

static inline __attribute__((always_inline))
float stars(thread const float2& p, thread const float& n, thread const float& dens, constant Frame& F)
{
    float2 g = p * n;
    float2 i = floor(g);
    float2 param = i + float2(17.0);
    float2 h = h22(param);
    float2 d = (fract(g) - float2(0.20000000298023223876953125)) - (h * 0.60000002384185791015625);
    float tw = 0.60000002384185791015625 + (0.4000000059604644775390625 * sin((F.clock.x * (1.0 + (3.0 * h.x))) + (h.y * 40.0)));
    float2 param_1 = i;
    float param_2 = length(d);
    float param_3 = 0.0350000001490116119384765625;
    return ((step(1.0 - dens, h21(param_1)) * tw) * glow(param_2, param_3)) * smoothstep(0.5, 0.100000001490116119384765625, length(d));
}

static inline __attribute__((always_inline))
float3 voxel(thread const float2& p, constant Frame& F, thread float& PX)
{
    float3 ro = float3(2.0 * sin(F.flow.x * 0.119999997317790985107421875), 5.400000095367431640625 + (0.5 * sin(F.flow.x * 0.20000000298023223876953125)), F.flow.x * 3.0);
    float3 rd = fast::normalize(float3(p.x, p.y - 0.519999980926513671875, 1.5));
    float param = 0.3499999940395355224609375 * sin(F.flow.x * 0.100000001490116119384765625);
    float3 _3584 = rd;
    float2 _3586 = _3584.xz * rot(param);
    rd.x = _3586.x;
    rd.z = _3586.y;
    float2 i = floor(ro.xz);
    float2 s = sign(rd.xz);
    float2 dd = float2(1.0) / fast::max(abs(rd.xz), float2(9.9999997473787516355514526367188e-05));
    float2 sd = (((s * (i - ro.xz)) + (s * 0.5)) + float2(0.5)) * dd;
    float t = 0.0;
    float2 n = float2(0.0);
    float3 col = float3(0.0);
    float hitT = -1.0;
    float H = 0.0;
    bool top = false;
    int N = int(50.0 + (40.0 * F.show.w));
    for (int k = 0; k < N; k++)
    {
        float2 param_1 = i * 1.2999999523162841796875;
        int param_2 = int(h21(param_1) * 40.0);
        float _3653 = spec(param_2, F);
        float b = _3653;
        float2 param_3 = (i * 0.10999999940395355224609375) + float2(3.0);
        int param_4 = 3;
        float _3661 = fbm(param_3, param_4);
        float2 param_5 = i + float2(9.0);
        H = ((4.0 * pow(_3661, 1.60000002384185791015625)) * 2.0) + ((1.5 * b) * step(0.4000000059604644775390625, h21(param_5)));
        H = floor(H * 4.0) * 0.25;
        float tn = fast::min(sd.x, sd.y);
        float y = ro.y + (rd.y * t);
        if ((y < H) && (k > 0))
        {
            hitT = t;
            break;
        }
        bool _3711 = (ro.y + (rd.y * tn)) < H;
        bool _3717;
        if (_3711)
        {
            _3717 = rd.y < 0.0;
        }
        else
        {
            _3717 = _3711;
        }
        if (_3717)
        {
            hitT = (H - ro.y) / rd.y;
            top = true;
            break;
        }
        t = tn;
        if (sd.x < sd.y)
        {
            sd.x += dd.x;
            i.x += s.x;
            n = float2(-s.x, 0.0);
        }
        else
        {
            sd.y += dd.y;
            i.y += s.y;
            n = float2(0.0, -s.y);
        }
    }
    float param_6 = 0.3300000131130218505859375;
    float param_7 = 0.0199999995529651641845703125;
    float param_8 = 0.20000000298023223876953125;
    float3 sky = mix(pal(param_6, F) * 0.89999997615814208984375, pal(param_7, F), float3(smoothstep(-0.0500000007450580596923828125, 0.64999997615814208984375, p.y))) + ((hot(param_8, F) * exp((-abs(p.y - 0.0199999995529651641845703125)) * 7.0)) * 0.60000002384185791015625);
    float2 param_9 = p;
    float param_10 = 22.0;
    float param_11 = 0.100000001490116119384765625;
    sky += float3((stars(param_9, param_10, param_11, F) * smoothstep(0.100000001490116119384765625, 0.60000002384185791015625, p.y)) * 1.5);
    if (hitT < 0.0)
    {
        return sky;
    }
    float3 x = ro + (rd * hitT);
    float2 _3823;
    if (top)
    {
        _3823 = abs(fract(x.xz) - float2(0.5));
    }
    else
    {
        _3823 = abs(float2(fract(dot(x.xz, float2(abs(n.y), abs(n.x)))), fract(x.y * 2.0)) - float2(0.5));
    }
    float2 e = _3823;
    float rim = smoothstep(0.4600000083446502685546875 - ((hitT * PX) * 1.5), 0.5, fast::max(e.x, e.y));
    float param_12 = 0.119999997317790985107421875 + (H * 0.0500000007450580596923828125);
    float _3871;
    if (top)
    {
        _3871 = 0.75;
    }
    else
    {
        _3871 = 0.2199999988079071044921875 + (0.20000000298023223876953125 * abs(n.x));
    }
    col = (pal(param_12, F) * _3871) * (0.119999997317790985107421875 + (0.1599999964237213134765625 * H));
    float param_13 = H * 0.07999999821186065673828125;
    col += (((hot(param_13, F) * rim) * (top ? 0.89999997615814208984375 : 0.4000000059604644775390625)) * ((0.3499999940395355224609375 + (0.180000007152557373046875 * H)) + (1.39999997615814208984375 * F.hit.x)));
    if (!top)
    {
        float2 param_14 = floor(float2(dot(x.xz, float2(abs(n.y), abs(n.x))) * 4.0, x.y * 4.0)) + i;
        float win = step(0.62000000476837158203125, h21(param_14)) * (1.0 - smoothstep(0.300000011920928955078125, 0.4199999868869781494140625, fast::max(e.x, e.y)));
        float2 param_15 = i;
        float param_16 = 0.800000011920928955078125 + (h21(param_15) * 0.4000000059604644775390625);
        col += (((hot(param_16, F) * win) * 0.5) * (1.0 + F.band.z));
    }
    return mix(sky, col, float3(exp(((-hitT) * hitT) * 0.0010999999940395355224609375)));
}

static inline __attribute__((always_inline))
float3 particles(thread const float2& p, constant Frame& F)
{
    float3 ro = float3(sin(F.flow.w) * 3.2000000476837158203125, 1.10000002384185791015625 * sin(F.flow.x * 0.20999999344348907470703125), cos(F.flow.w) * 3.2000000476837158203125);
    float3 param = ro;
    float3 param_1 = float3(0.0);
    float2 param_2 = p;
    float param_3 = 1.60000002384185791015625;
    float3 param_4;
    look3(param, param_1, param_2, param_3, param_4, F);
    float3 rd = param_4;
    float param_5 = 0.0;
    float param_6 = 0.20000000298023223876953125;
    float3 c = (pal(param_5, F) * 0.119999997317790985107421875) + ((hot(param_6, F) * 0.100000001490116119384765625) * exp((-2.0) * length(p)));
    float _4079;
    for (int i = 0; i < 9; i++)
    {
        float f = float(i);
        float param_7 = f + 2.0;
        float _4040 = h11(param_7);
        float R = ((0.3499999940395355224609375 + (0.17000000178813934326171875 * f)) + (0.100000001490116119384765625 * sin((F.flow.x * 0.699999988079071044921875) + (f * 0.800000011920928955078125)))) + ((0.3499999940395355224609375 * F.hit.x) * _4040);
        float3 o = ro;
        float b = dot(o, rd);
        float h = ((b * b) - dot(o, o)) + (R * R);
        if (h < 0.0)
        {
            continue;
        }
        h = sqrt(h);
        for (int k = 0; k < 2; k++)
        {
            if (k == 0)
            {
                _4079 = (-b) - h;
            }
            else
            {
                _4079 = (-b) + h;
            }
            float t = _4079;
            float3 x = (ro + (rd * t)) / float3(R);
            float param_8 = (f * 0.89999997615814208984375) + (F.flow.x * 0.10999999940395355224609375);
            float3 _4109 = x;
            float2 _4111 = _4109.xy * rot(param_8);
            x.x = _4111.x;
            x.y = _4111.y;
            float param_9 = (F.flow.x * (0.1599999964237213134765625 + (0.0500000007450580596923828125 * f))) * ((mod(f, 2.0) < 1.0) ? 1.0 : (-1.0));
            float3 _4129 = x;
            float2 _4131 = _4129.xz * rot(param_9);
            x.x = _4131.x;
            x.z = _4131.y;
            float la = asin(fast::clamp(x.y, -1.0, 1.0));
            float rows = 9.0 + (2.0 * f);
            float ly = (la / 3.1415927410125732421875) * rows;
            float iy = floor(ly);
            float nn = fast::max(3.0, floor((cos(((iy + 0.5) / rows) * 3.1415927410125732421875) * rows) * 2.0));
            float lx = ((precise::atan2(x.z, x.x) / 6.283185482025146484375) + 0.5) * nn;
            float ix = floor(lx);
            float2 d = ((fract(float2(lx, ly)) - float2(0.5)) * float2((6.283185482025146484375 / nn) * cos(la), 3.1415927410125732421875 / rows)) * R;
            float2 param_10 = float2(ix, iy) + float2(f * 31.0);
            float hh = h21(param_10);
            int param_11 = int(hh * 50.0);
            float _4219 = spec(param_11, F);
            float s = (0.006000000052154064178466796875 + ((0.01400000043213367462158203125 * hh) * hh)) * (1.0 + (1.5 * _4219));
            float fade = (k == 0) ? 1.0 : 0.3499999940395355224609375;
            float param_12 = (hh * 0.5) + (f * 0.070000000298023223876953125);
            float param_13 = length(d);
            float param_14 = s;
            c += ((((hot(param_12, F) * glow(param_13, param_14)) * smoothstep(0.119999997317790985107421875, 0.02999999932944774627685546875, length(d))) * fade) * (0.699999988079071044921875 + ((1.2000000476837158203125 * F.clock.y) * hh)));
        }
    }
    float2 param_15 = p + float2(F.flow.x * 0.00999999977648258209228515625);
    float param_16 = 16.0;
    float param_17 = 0.07999999821186065673828125;
    return c + float3(stars(param_15, param_16, param_17, F));
}

static inline __attribute__((always_inline))
float3 fractal(thread const float2& p, constant Frame& F, thread float& matId)
{
    float R = (2.5499999523162841796875 - (0.25 * F.hit.w)) + (0.1500000059604644775390625 * sin(F.flow.x * 0.20000000298023223876953125));
    float3 ro = float3(sin(F.flow.w * 0.699999988079071044921875) * R, 0.550000011920928955078125 * sin(F.flow.x * 0.12999999523162841796875), cos(F.flow.w * 0.699999988079071044921875) * R);
    float3 param = ro;
    float3 param_1 = float3(0.0);
    float2 param_2 = p;
    float param_3 = 1.75;
    float3 param_4;
    look3(param, param_1, param_2, param_3, param_4, F);
    float3 rd = param_4;
    float param_5 = 0.0199999995529651641845703125;
    float2 param_6 = p;
    float param_7 = 18.0;
    float param_8 = 0.119999997317790985107421875;
    float3 bg = ((pal(param_5, F) * 0.3499999940395355224609375) * (1.0 - (0.4000000059604644775390625 * length(p)))) + float3(stars(param_6, param_7, param_8, F));
    float t = 1.0;
    float g = 0.0;
    bool hit = false;
    float b = dot(ro, rd);
    float h = ((b * b) - dot(ro, ro)) + 1.7000000476837158203125;
    if (h < 0.0)
    {
        return bg;
    }
    t = fast::max((-b) - sqrt(h), 0.0199999995529651641845703125);
    float te = (-b) + sqrt(h);
    int N = int(40.0 + (45.0 * F.show.w));
    float d = 0.0;
    for (int i = 0; i < N; i++)
    {
        float3 param_9 = ro + (rd * t);
        float _4390 = map(param_9, F, matId);
        d = _4390;
        g += exp((-d) * 28.0);
        if (d < (0.0010999999940395355224609375 * t))
        {
            hit = true;
            break;
        }
        t += d;
        if (t > te)
        {
            break;
        }
    }
    float3 c = bg;
    if (hit)
    {
        float3 x = ro + (rd * t);
        float tr = matId;
        float3 param_10 = x;
        float param_11 = 0.00120000005699694156646728515625 * t;
        float3 _4436 = normal(param_10, param_11, F, matId);
        float3 n = _4436;
        float3 L = fast::normalize(float3(sin(F.clock.x * 0.300000011920928955078125), 0.800000011920928955078125, cos(F.clock.x * 0.300000011920928955078125)));
        float param_12 = dot(n, L);
        float df = sat(param_12);
        if (df > 0.0)
        {
            float3 param_13 = x + (n * 0.0040000001899898052215576171875);
            float3 param_14 = L;
            float param_15 = 2.0;
            float _4466 = shadow(param_13, param_14, param_15, F, matId);
            df *= _4466;
        }
        float3 param_16 = x;
        float3 param_17 = n;
        float _4474 = ao(param_16, param_17, F, matId);
        float a = _4474;
        float param_18 = (0.2800000011920928955078125 + (sqrt(tr) * 0.550000011920928955078125)) + (F.clock.x * 0.014999999664723873138427734375);
        float3 al = pal(param_18, F);
        float param_19 = dot(n, -rd);
        float fr = pow(1.0 - sat(param_19), 4.0);
        float3 param_20 = reflect(rd, n);
        c = (al * ((0.1599999964237213134765625 * a) + (1.7000000476837158203125 * df))) + ((env(param_20, F) * (0.100000001490116119384765625 + (0.699999988079071044921875 * fr))) * a);
        float param_21 = 0.89999997615814208984375;
        float param_22 = 1.0 - (tr * 1.5);
        c += ((hot(param_21, F) * pow(sat(param_22), 5.0)) * (1.5 + (4.0 * F.hit.x)));
    }
    float param_23 = 0.25;
    return c + (((hot(param_23, F) * g) * 0.017999999225139617919921875) * (1.0 + (2.0 * F.hit.x)));
}

static inline __attribute__((always_inline))
float mount(thread const float& x, thread const float& s)
{
    float2 param = float2((x * 1.60000002384185791015625) + s, s);
    int param_1 = 4;
    float _4553 = fbm(param, param_1);
    return (0.1599999964237213134765625 * _4553) + ((0.100000001490116119384765625 * abs(sin((x * 2.099999904632568359375) + s))) * smoothstep(0.1500000059604644775390625, 1.10000002384185791015625, abs(x)));
}

static inline __attribute__((always_inline))
float specAt(thread float& x, constant Frame& F)
{
    x = fast::clamp(x, 0.0, 1.0) * 63.0;
    int i = int(x);
    int param = i;
    float _408 = spec(param, F);
    int param_1 = i + 1;
    float _413 = spec(param_1, F);
    return mix(_408, _413, fract(x));
}

static inline __attribute__((always_inline))
float3 gridScene(thread float2& p, constant Frame& F, thread float& PX)
{
    float param = 0.0500000007450580596923828125 * sin(F.flow.x * 0.20000000298023223876953125);
    p = rot(param) * p;
    float hz = -0.07999999821186065673828125;
    float2 s = p - float2(0.0, 0.300000011920928955078125);
    float r = length(s);
    float R = 0.5 + (0.02999999932944774627685546875 * F.hit.x);
    float param_1 = 0.3300000131130218505859375;
    float param_2 = 0.0;
    float2 param_3 = p;
    float param_4 = 20.0;
    float param_5 = 0.14000000059604644775390625;
    float3 c = mix(pal(param_1, F) * 0.550000011920928955078125, pal(param_2, F) * 0.550000011920928955078125, float3(smoothstep(-0.100000001490116119384765625, 0.89999997615814208984375, p.y))) + float3(stars(param_3, param_4, param_5, F) * smoothstep(0.0, 0.60000002384185791015625, p.y));
    float cut = smoothstep(-0.0199999995529651641845703125, 0.0199999995529651641845703125, (sin((s.y - (F.clock.x * 0.0500000007450580596923828125)) * 46.0) + 0.949999988079071044921875) - (1.89999997615814208984375 * smoothstep(0.25, -0.5, s.y)));
    float disc = smoothstep(PX, -PX, r - R) * cut;
    c = mix(c, mix(float3(1.0, 0.07999999821186065673828125, 0.5), float3(1.0, 0.60000002384185791015625, 0.1599999964237213134765625), float3(smoothstep(-0.4000000059604644775390625, 0.449999988079071044921875, s.y))) * 1.89999997615814208984375, float3(disc));
    c += ((float3(0.550000011920928955078125, 0.0439999997615814208984375, 0.2750000059604644775390625) * exp((-fast::max(r - R, 0.0)) * 4.5)) * (1.0 + F.tone.x));
    for (int i = 0; i < 2; i++)
    {
        float f = float(i);
        float x = p.x + ((F.flow.x * 0.014999999664723873138427734375) * (1.0 + f));
        float param_6 = x;
        float param_7 = 3.0 + (f * 7.0);
        float m = hz + (mount(param_6, param_7) * (1.25 - (0.449999988079071044921875 * f)));
        float param_8 = 0.0199999995529651641845703125;
        c = mix(c, pal(param_8, F) * (0.119999997317790985107421875 + (0.100000001490116119384765625 * f)), float3(smoothstep(PX, -PX, p.y - m)));
        float param_9 = 0.100000001490116119384765625 + (f * 0.300000011920928955078125);
        float param_10 = p.y - m;
        float param_11 = 0.00449999980628490447998046875;
        c += ((hot(param_9, F) * glow(param_10, param_11)) * (0.89999997615814208984375 - (0.4000000059604644775390625 * f)));
    }
    if (p.y < hz)
    {
        float z = 0.4199999868869781494140625 / ((hz - p.y) + 0.0040000001899898052215576171875);
        float2 g = float2((p.x * z) * 1.60000002384185791015625, (z * 1.60000002384185791015625) + (F.flow.x * 2.400000095367431640625));
        float2 w = float2((z * PX) * 2.400000095367431640625, ((z * z) * PX) * 5.5);
        float2 f_1 = abs(fract(g) - float2(0.5));
        float param_12 = 1.2000000476837158203125 - w.y;
        float2 l = smoothstep(float2(0.4749999940395355224609375) - w, float2(0.5) - (w * 0.20000000298023223876953125), f_1) * float2(1.0, sat(param_12));
        float param_13 = abs(p.x * z) * 0.1599999964237213134765625;
        float param_14 = sat(param_13);
        float _4821 = specAt(param_14, F);
        float eq = _4821;
        float param_15 = 0.0;
        float3 fl = pal(param_15, F) * 0.100000001490116119384765625;
        float param_16 = 0.0500000007450580596923828125 + (z * 0.0199999995529651641845703125);
        fl += ((hot(param_16, F) * fast::max(l.x, l.y)) * ((1.0 + ((2.0 * beatPulse(F)) * exp((-abs(fract((z * 0.180000007152557373046875) - F.clock.z) - 0.5)) * 8.0))) + (2.0 * eq)));
        float ref = exp(-pow(p.x / (0.3400000035762786865234375 + (0.5 * (hz - p.y))), 2.0));
        float rip = 0.60000002384185791015625 + (0.4000000059604644775390625 * sin((z * 9.0) + (F.flow.x * 3.0)));
        fl += (((float3(1.0, 0.07999999821186065673828125, 0.5) * ref) * rip) * 0.550000011920928955078125);
        c = mix(fl, c, float3(exp((-(hz - p.y)) * 26.0) * 0.800000011920928955078125));
    }
    float param_17 = 0.100000001490116119384765625;
    return c + ((hot(param_17, F) * exp((-abs(p.y - hz)) * 28.0)) * 0.800000011920928955078125);
}

static inline __attribute__((always_inline))
float3 rings(thread const float2& p, constant Frame& F, thread float& matId)
{
    float3 ro = float3(sin(F.flow.w * 0.60000002384185791015625) * 4.30000019073486328125, 0.75 + (0.5 * sin(F.flow.x * 0.17000000178813934326171875)), cos(F.flow.w * 0.60000002384185791015625) * 4.30000019073486328125) * 0.86000001430511474609375;
    float3 param = ro;
    float3 param_1 = float3(0.0, -0.100000001490116119384765625, 0.0);
    float2 param_2 = p;
    float param_3 = 1.64999997615814208984375;
    float3 param_4;
    look3(param, param_1, param_2, param_3, param_4, F);
    float3 rd = param_4;
    float3 param_5 = rd;
    float3 param_6 = ro;
    float3 param_7 = rd;
    float param_8 = 16.0;
    float3 param_9 = backdrop(param_5, F);
    float param_10 = 1.0;
    float3 _4958 = solid(param_6, param_7, param_8, param_9, param_10, F, matId);
    return _4958;
}

static inline __attribute__((always_inline))
float3 kaleido(thread float2& p, constant Frame& F)
{
    float3 c = float3(0.0);
    p *= (1.0499999523162841796875 - (0.119999997317790985107421875 * F.hit.x));
    float param = F.flow.w * 0.5;
    p = rot(param) * p;
    float r0 = length(p);
    float a = precise::atan2(p.y, p.x);
    float n = 8.0;
    a = abs(mod(a, 6.283185482025146484375 / n) - (3.1415927410125732421875 / n));
    float2 q = float2(cos(a), sin(a)) * r0;
    float w = 0.0;
    q *= 1.39999997615814208984375;
    q -= float2(0.550000011920928955078125 + (0.180000007152557373046875 * sin(F.flow.x * 0.300000011920928955078125)), 0.119999997317790985107421875);
    for (int i = 0; i < 6; i++)
    {
        float f = float(i);
        q = abs(q) - float2(0.4199999868869781494140625 + (0.0599999986588954925537109375 * sin((F.flow.x * 0.23000000417232513427734375) + f)), 0.2199999988079071044921875);
        float param_1 = 0.62000000476837158203125 + (0.180000007152557373046875 * sin((F.flow.x * 0.17000000178813934326171875) + (f * 0.699999988079071044921875)));
        q = (rot(param_1) * q) * 1.32000005245208740234375;
        float d = (abs(sin(((length(q) * 3.2000000476837158203125) - (F.flow.x * 0.89999997615814208984375)) + f)) / pow(1.32000005245208740234375, f + 1.0)) * 0.319999992847442626953125;
        float param_2 = f / 6.0;
        float _5201 = specAt(param_2, F);
        w = 0.0035000001080334186553955078125 + (0.0035000001080334186553955078125 * _5201);
        float param_3 = ((f * 0.12999999523162841796875) + (r0 * 0.3499999940395355224609375)) - (F.clock.x * 0.039999999105930328369140625);
        float param_4 = d;
        float param_5 = w;
        c += ((hot(param_3, F) * glow(param_4, param_5)) * (0.550000011920928955078125 + (0.5 * F.clock.y)));
    }
    float param_6 = (r0 * 0.60000002384185791015625) - (F.clock.x * 0.0500000007450580596923828125);
    c += (pal(param_6, F) * 0.25);
    float param_7 = 0.20000000298023223876953125;
    float param_8 = r0;
    float param_9 = 0.0500000007450580596923828125;
    return (c * smoothstep(2.099999904632568359375, 0.300000011920928955078125, r0)) + ((hot(param_7, F) * glow(param_8, param_9)) * (1.0 + (3.0 * F.hit.x)));
}

static inline __attribute__((always_inline))
float3 rotozoom(thread const float2& p, constant Frame& F, thread float& PX)
{
    float3 c = float3(0.0);
    float _5457;
    float _5470;
    for (int i = 2; i >= 0; i--)
    {
        float f = float(i);
        float z = ((1.60000002384185791015625 + (0.89999997615814208984375 * sin((F.flow.x * 0.37000000476837158203125) + (f * 0.5)))) * (1.0 + (f * 0.550000011920928955078125))) * (1.0 - (0.100000001490116119384765625 * F.hit.x));
        float param = ((F.flow.w * 1.39999997615814208984375) + (f * 0.3499999940395355224609375)) + (0.5 * sin(F.flow.x * 0.20000000298023223876953125));
        float2 q = ((rot(param) * (p + (float2(sin(F.flow.x * 0.300000011920928955078125), cos(F.flow.x * 0.4000000059604644775390625)) * (0.1500000059604644775390625 * f)))) * z) + float2(F.flow.x * 0.3499999940395355224609375, f * 3.0);
        float2 id = floor(q);
        float2 g = fract(q) - float2(0.5);
        float x = float(int(mod(id.x, 16.0)) ^ int(mod(id.y, 16.0))) / 16.0;
        float px = PX * z;
        float box = smoothstep(px, -px, fast::max(abs(g.x), abs(g.y)) - 0.4600000083446502685546875);
        float2 param_1 = id;
        float an = (floor(h21(param_1) * 4.0) * 3.1415927410125732421875) * 0.5;
        float param_2 = an;
        float2 gg = rot(param_2) * g;
        float tr = smoothstep(px, -px, abs(length(gg + float2(0.5)) - 0.5) - 0.100000001490116119384765625) + smoothstep(px, -px, abs(length(gg - float2(0.5)) - 0.5) - 0.100000001490116119384765625);
        float param_3 = ((x * 0.699999988079071044921875) + (f * 0.12999999523162841796875)) + (F.clock.x * 0.02999999932944774627685546875);
        float3 k = (pal(param_3, F) * (0.300000011920928955078125 + (0.699999988079071044921875 * x))) * box;
        float2 param_4 = id + float2(5.0);
        int param_5 = int(h21(param_4) * 48.0);
        float _5433 = spec(param_5, F);
        float lv = _5433;
        float param_6 = x + 0.20000000298023223876953125;
        float param_7 = tr;
        k += (((hot(param_6, F) * sat(param_7)) * box) * ((0.5 + (2.2000000476837158203125 * lv)) + (0.60000002384185791015625 * F.hit.x)));
        if (i == 0)
        {
            float2 param_8 = id + float2(f);
            _5457 = step(0.449999988079071044921875, h21(param_8));
        }
        else
        {
            if (i == 1)
            {
                float2 param_9 = id + float2(f);
                _5470 = step(0.300000011920928955078125, h21(param_9));
            }
            else
            {
                _5470 = 1.0;
            }
            _5457 = _5470;
        }
        float cov = _5457;
        cov *= smoothstep(px, -px, fast::max(abs(g.x), abs(g.y)) - 0.4799999892711639404296875);
        float sh = (i < 2) ? 0.449999988079071044921875 : 1.0;
        c = mix(c * mix(1.0, sh, cov), k * (1.14999997615814208984375 - (0.3499999940395355224609375 * f)), float3(cov));
    }
    return c;
}

static inline __attribute__((always_inline))
float3 fire(thread const float2& p, constant Frame& F)
{
    float hz = -0.62000000476837158203125;
    bool m = p.y < hz;
    float2 q = p;
    if (m)
    {
        q.y = (2.0 * hz) - p.y;
        q.x += (0.02999999932944774627685546875 * sin((p.y * 60.0) + (F.clock.x * 4.0)));
    }
    q.y -= hz;
    float2 s = float2(q.x * 1.7000000476837158203125, (q.y * 1.14999997615814208984375) - (F.flow.x * 1.14999997615814208984375));
    float2 param = s * 1.10000002384185791015625;
    int param_1 = 3;
    float _5576 = fbm(param, param_1);
    float2 param_2 = (s * 1.60000002384185791015625) + float2(_5576 * 1.5, 0.0);
    int param_3 = 5;
    float _5582 = fbm(param_2, param_3);
    float n = _5582;
    float param_4 = abs(q.x) * 0.4199999868869781494140625;
    float _5589 = specAt(param_4, F);
    float env0 = (_5589 * 0.550000011920928955078125) + ((0.5 * F.hit.x) * exp(((-q.x) * q.x) * 2.0));
    float hgt = (0.7200000286102294921875 + env0) - ((0.2199999988079071044921875 * q.x) * q.x);
    float d = ((n * 1.5499999523162841796875) - ((q.y / fast::max(hgt, 0.20000000298023223876953125)) * 1.12000000476837158203125)) + 0.2800000011920928955078125;
    d *= smoothstep(2.099999904632568359375, 0.89999997615814208984375, abs(q.x));
    float param_5 = d;
    float f = sat(param_5);
    float3 c = ((((float3(1.89999997615814208984375, 0.4199999868869781494140625, 0.0599999986588954925537109375) * f) * f) * 1.2999999523162841796875) + ((float3(1.5, 1.14999997615814208984375, 0.3499999940395355224609375) * pow(f, 5.0)) * 1.89999997615814208984375)) + (((float3(0.25, 0.449999988079071044921875, 1.39999997615814208984375) * exp((-q.y) * 9.0)) * f) * 0.550000011920928955078125);
    c += (float3(0.100000001490116119384765625, 0.01200000010430812835693359375, 0.0040000001899898052215576171875) * (1.0 - (q.y * 0.4000000059604644775390625)));
    for (int i = 0; i < 4; i++)
    {
        float k = float(i);
        float2 e = q * (3.0 + (k * 1.60000002384185791015625));
        e.y -= (F.flow.x * (1.7999999523162841796875 + (k * 0.5)));
        e.x += (0.3499999940395355224609375 * sin((e.y * 1.2000000476837158203125) + (k * 2.0)));
        float2 id = floor(e);
        float2 param_6 = id + float2(k * 19.0);
        float2 h = h22(param_6);
        float l = length((fract(e) - float2(0.20000000298023223876953125)) - (h * 0.60000002384185791015625));
        float2 param_7 = id + float2(k);
        float param_8 = l;
        float param_9 = 0.0280000008642673492431640625;
        c += ((((float3(2.2000000476837158203125, 0.699999988079071044921875, 0.119999997317790985107421875) * step(0.800000011920928955078125, h21(param_7))) * glow(param_8, param_9)) * smoothstep(0.449999988079071044921875, 0.0, l)) * smoothstep(1.7000000476837158203125, 0.20000000298023223876953125, q.y));
    }
    float3 _5755;
    if (m)
    {
        _5755 = (c * 0.4199999868869781494140625) * exp((p.y - hz) * 2.400000095367431640625);
    }
    else
    {
        _5755 = c;
    }
    return _5755;
}

static inline __attribute__((always_inline))
float3 interference(thread const float2& p, constant Frame& F, thread float& PX)
{
    float2 a = float2(sin(F.flow.x * 0.4099999964237213134765625), cos(F.flow.x * 0.5299999713897705078125)) * 0.75;
    float2 b = float2(cos(F.flow.x * 0.37000000476837158203125), sin(F.flow.x * 0.61000001430511474609375)) * 0.75;
    float k = 26.0 + (8.0 * sin(F.clock.x * 0.100000001490116119384765625));
    float ra = length(p - a);
    float rb = length(p - b);
    float w = (k * PX) * 1.60000002384185791015625;
    float A = smoothstep(-w, w, sin((ra * k) - (F.flow.x * 2.0)));
    float B = smoothstep(-w, w, sin((rb * k) + (F.flow.x * 1.39999997615814208984375)));
    float x = abs(A - B);
    float h = cos((ra * k) - (F.flow.x * 2.0)) + cos((rb * k) + (F.flow.x * 1.39999997615814208984375));
    float param = 0.0199999995529651641845703125;
    float param_1 = 0.36000001430511474609375 + (0.180000007152557373046875 * (ra - rb));
    float3 base = mix(pal(param, F) * 0.3499999940395355224609375, pal(param_1, F), float3(x));
    float param_2 = 0.699999988079071044921875;
    float param_3 = h * 0.5;
    float3 c = (base * (0.550000011920928955078125 + (0.25 * h))) + ((hot(param_2, F) * pow(sat(param_3), 6.0)) * 0.89999997615814208984375);
    float param_4 = 0.100000001490116119384765625;
    float param_5 = ra;
    float param_6 = 0.0500000007450580596923828125;
    float param_7 = rb;
    float param_8 = 0.0500000007450580596923828125;
    c += ((hot(param_4, F) * (glow(param_5, param_6) + glow(param_7, param_8))) * (1.0 + (3.0 * F.hit.x)));
    float s = abs(fract((length(p) * 0.699999988079071044921875) - (F.flow.z * 0.60000002384185791015625)) - 0.5);
    return c * (1.0 + ((0.800000011920928955078125 * F.hit.x) * smoothstep(0.07999999821186065673828125, 0.0, s)));
}

static inline __attribute__((always_inline))
float seg(thread const float2& p, thread const float2& a, thread const float2& b)
{
    float2 e = b - a;
    float param = dot(p - a, e) / fast::max(dot(e, e), 9.9999999747524270787835121154785e-07);
    return length((p - a) - (e * sat(param)));
}

static inline __attribute__((always_inline))
float3 wireIco(thread const float2& p, thread const float& R, thread const float2x2& a, thread const float2x2& b, thread const float3& tint, constant Frame& F)
{
    spvUnsafeArray<float3, 12> v;
    spvUnsafeArray<float2, 12> s;
    for (int i = 0; i < 12; i++)
    {
        int param = i * 4;
        float _5978 = spec(param, F);
        float3 q = (_5967[i] * R) * (1.0 + (0.25 * _5978));
        float3 _5983 = q;
        float2 _5985 = _5983.xz * a;
        q.x = _5985.x;
        q.z = _5985.y;
        float3 _5991 = q;
        float2 _5993 = _5991.yz * b;
        q.y = _5993.x;
        q.z = _5993.y;
        v[i] = q;
        s[i] = (q.xy * 1.7000000476837158203125) / float2(3.099999904632568359375 - q.z);
    }
    float3 c = float3(0.0);
    for (int i_1 = 0; i_1 < 12; i_1++)
    {
        float param_1 = length(p - s[i_1]);
        float param_2 = 0.010999999940395355224609375;
        c += ((tint * glow(param_1, param_2)) * 1.2999999523162841796875);
        int _6043 = i_1 + 1;
        for (int j = _6043; j < 12; j++)
        {
            if (dot(_5967[i_1], _5967[j]) < 0.4000000059604644775390625)
            {
                continue;
            }
            float z = ((v[i_1].z + v[j].z) * 0.5) / R;
            float2 param_3 = p;
            float2 param_4 = s[i_1];
            float2 param_5 = s[j];
            float param_6 = seg(param_3, param_4, param_5);
            float param_7 = 0.00449999980628490447998046875;
            c += ((tint * glow(param_6, param_7)) * (0.449999988079071044921875 + (0.4000000059604644775390625 * z)));
        }
    }
    return c;
}

static inline __attribute__((always_inline))
float waveAt(thread float& x, constant Frame& F)
{
    x = fast::clamp(x, 0.0, 1.0) * 126.98999786376953125;
    int i = int(x);
    return mix(F.wave[i >> 2][i & 3], F.wave[(i + 1) >> 2][(i + 1) & 3], fract(x));
}

static inline __attribute__((always_inline))
float3 vectorStorm(thread const float2& p, constant Frame& F)
{
    float param = 0.0;
    float3 c = pal(param, F) * 0.100000001490116119384765625;
    float param_1 = F.flow.x * 0.5;
    float param_2 = F.flow.x * 0.3300000131130218505859375;
    float param_3 = 0.100000001490116119384765625;
    float2 param_4 = p;
    float param_5 = 1.25 + (0.1500000059604644775390625 * F.hit.x);
    float2x2 param_6 = rot(param_1);
    float2x2 param_7 = rot(param_2);
    float3 param_8 = hot(param_3, F) * 1.5;
    c += wireIco(param_4, param_5, param_6, param_7, param_8, F);
    float param_9 = (-F.flow.x) * 0.89999997615814208984375;
    float param_10 = F.flow.x * 0.699999988079071044921875;
    float param_11 = 0.550000011920928955078125;
    float2 param_12 = p;
    float param_13 = 0.62000000476837158203125 + (0.25 * F.band.x);
    float2x2 param_14 = rot(param_9);
    float2x2 param_15 = rot(param_10);
    float3 param_16 = hot(param_11, F) * 1.60000002384185791015625;
    c += wireIco(param_12, param_13, param_14, param_15, param_16, F);
    for (int i = 0; i < 7; i++)
    {
        float f = float(i);
        float a = (f * 0.449999988079071044921875) + (F.flow.x * (0.100000001490116119384765625 + (0.0199999995529651641845703125 * f)));
        float2 n = float2(cos(a), sin(a));
        float d = abs((dot(p, n) - 0.949999988079071044921875) - (0.300000011920928955078125 * sin((F.flow.x * 0.300000011920928955078125) + (f * 2.0))));
        float x = dot(p, float2(-n.y, n.x));
        float param_17 = 0.4000000059604644775390625 + (f * 0.0900000035762786865234375);
        float param_18 = d;
        float param_19 = 0.0030000000260770320892333984375;
        c += ((pal(param_17, F) * glow(param_18, param_19)) * (0.300000011920928955078125 + (2.0 * exp((-pow(fract(((x * 0.4000000059604644775390625) - (F.flow.x * 0.5)) + (f * 0.37000000476837158203125)) - 0.5, 2.0)) * 90.0))));
    }
    float asp = F.res.x / F.res.y;
    float param_20 = ((p.x / asp) * 0.5) + 0.5;
    float _6261 = waveAt(param_20, F);
    float w = (p.y - (0.1599999964237213134765625 * _6261)) - 0.0;
    float param_21 = 0.800000011920928955078125;
    float param_22 = w;
    float param_23 = 0.004999999888241291046142578125;
    c += ((hot(param_21, F) * glow(param_22, param_23)) * (0.699999988079071044921875 + F.hit.x));
    return c;
}

static inline __attribute__((always_inline))
float3 hyper(thread float2& p, thread const float& n, thread const float& spd, constant Frame& F)
{
    float3 c = float3(0.0);
    float param = F.flow.w * 0.1500000059604644775390625;
    p = rot(param) * p;
    int N = int(n * (0.550000011920928955078125 + (0.449999988079071044921875 * F.show.w)));
    for (int i = 0; i < N; i++)
    {
        float f = float(i) / float(N);
        float z = fract(f - (F.flow.x * spd));
        float param_1 = float(i);
        float _6329 = h11(param_1);
        float2 q = (p * mix(0.25, 9.0, z)) + float2(_6329 * 50.0);
        float2 id = floor(q);
        float2 param_2 = id + float2(float(i) * 7.0);
        float2 h = h22(param_2);
        float2 d = (fract(q) - float2(0.20000000298023223876953125)) - (h * 0.60000002384185791015625);
        float2 dir = fast::normalize(p + float2(9.9999997473787516355514526367188e-05));
        float al = dot(d, dir);
        float ac = dot(d, float2(-dir.y, dir.x));
        float st = 1.0 + (((((5.0 + (16.0 * F.hit.x)) + (8.0 * F.hit.w)) * (1.0 - z)) * spd) * 4.0);
        float l = length(float2(al / st, ac));
        float s = 0.02999999932944774627685546875 + (0.02999999932944774627685546875 * h.x);
        float param_3 = h.y;
        float param_4 = l;
        float param_5 = s;
        float2 param_6 = id + float2(3.0);
        float param_7 = sin(3.1415927410125732421875 * (1.0 - z));
        c += (((((mix(float3(0.89999997615814208984375, 0.949999988079071044921875, 1.10000002384185791015625), hot(param_3, F), float3(0.60000002384185791015625)) * glow(param_4, param_5)) * smoothstep(0.2800000011920928955078125, 0.039999999105930328369140625, l)) * step(0.449999988079071044921875, h21(param_6))) * sat(param_7)) * 1.2999999523162841796875);
    }
    return c;
}

static inline __attribute__((always_inline))
float3 credits(thread const float2& p, constant Frame& F, texture2d<uint> uText, sampler uTextSmplr, thread float& PX)
{
    float2 param = p;
    float param_1 = 10.0;
    float param_2 = 0.0500000007450580596923828125;
    float3 _6506 = hyper(param, param_1, param_2, F);
    float param_3 = 0.0;
    float param_4 = 0.20000000298023223876953125;
    float3 c = ((_6506 * 0.699999988079071044921875) + ((pal(param_3, F) * 0.180000007152557373046875) * (1.2000000476837158203125 - p.y))) + ((hot(param_4, F) * exp((-abs(p.y + 0.550000011920928955078125)) * 9.0)) * 0.25);
    float wob = 1.0 + (0.02999999932944774627685546875 * F.hit.x);
    float2 q = (p - float2(0.0, 0.519999980926513671875)) / float2(wob);
    float2 param_5 = q;
    int param_6 = 0;
    float param_7 = 0.3400000035762786865234375;
    float param_8 = PX;
    float t = label(param_5, param_6, param_7, param_8, uText, uTextSmplr);
    float2 param_9 = q + float2(0.01200000010430812835693359375, 0.01400000043213367462158203125);
    int param_10 = 0;
    float param_11 = 0.3400000035762786865234375;
    float param_12 = PX;
    float sh = label(param_9, param_10, param_11, param_12, uText, uTextSmplr);
    c *= (1.0 - (0.60000002384185791015625 * sh));
    float param_13 = 0.0;
    float3 cop = mix(hot(param_13, F), float3(1.25), float3(pow(0.5 + (0.5 * sin((q.y * 24.0) - 1.2000000476837158203125)), 2.0)));
    cop += float3(2.5 * exp((-90.0) * pow((q.x - mod(F.clock.x * 0.89999997615814208984375, 4.0)) + 2.0, 2.0)));
    c = mix(c, cop * 1.2000000476837158203125, float3(t));
    float param_14 = 0.25;
    float2 param_15 = p - float2(0.0, 0.2700000107288360595703125);
    int param_16 = 1;
    float param_17 = 0.07500000298023223876953125;
    float param_18 = PX;
    c += ((hot(param_14, F) * label(param_15, param_16, param_17, param_18, uText, uTextSmplr)) * 1.39999997615814208984375);
    float f = fract(F.show.z * 3.0) * 5.0;
    int k = int(f);
    float u = fract(f);
    float inn = smoothstep(0.0, 0.180000007152557373046875, u) * smoothstep(1.0, 0.819999992847442626953125, u);
    float2 n = p - float2(((1.0 - smoothstep(0.0, 0.2199999988079071044921875, u)) * 1.60000002384185791015625) - (smoothstep(0.800000011920928955078125, 1.0, u) * 1.60000002384185791015625), -0.07999999821186065673828125);
    n.y += 0.0;
    float2 param_19 = n;
    int param_20 = 3 + k;
    float param_21 = 0.23999999463558197021484375;
    float param_22 = PX;
    float a = label(param_19, param_20, param_21, param_22, uText, uTextSmplr);
    c = mix(c, float3(1.35000002384185791015625, 1.2999999523162841796875, 1.2000000476837158203125), float3(a * inn));
    float param_23 = 0.60000002384185791015625;
    float2 param_24 = n;
    int param_25 = 3 + k;
    float param_26 = 0.23999999463558197021484375;
    float param_27 = 0.02999999932944774627685546875;
    c += (((hot(param_23, F) * label(param_24, param_25, param_26, param_27, uText, uTextSmplr)) * inn) * 0.60000002384185791015625);
    float w = 0.0500000007450580596923828125 * sin((p.x * 3.2000000476837158203125) + (F.clock.x * 2.0));
    float s = F.clock.x * 0.550000011920928955078125;
    float2 g = p - float2(-1.7999999523162841796875, (-0.62000000476837158203125) + w);
    int L = int(F.txt.x);
    float adv = 0.11142857372760772705078125;
    float X = g.x + s;
    X = mod(X, float(L) * adv);
    float2 param_28 = float2(X, g.y);
    int param_29 = 0;
    int param_30 = 0;
    int param_31 = L;
    float param_32 = 0.12999999523162841796875;
    float param_33 = PX;
    float sc = textRow(param_28, param_29, param_30, param_31, param_32, param_33, uText, uTextSmplr);
    float param_34 = 0.5;
    c = mix(c, mix(hot(param_34, F), float3(1.2999999523162841796875), float3(smoothstep(-0.0500000007450580596923828125, 0.0500000007450580596923828125, g.y))), float3(sc));
    float2 r = float2(X, ((-(p.y + 0.839999973773956298828125)) * 1.39999997615814208984375) - w);
    float param_35 = 0.5;
    float2 param_36 = r;
    int param_37 = 0;
    int param_38 = 0;
    int param_39 = L;
    float param_40 = 0.12999999523162841796875;
    float param_41 = 0.0199999995529651641845703125;
    c += ((hot(param_35, F) * textRow(param_36, param_37, param_38, param_39, param_40, param_41, uText, uTextSmplr)) * 0.2800000011920928955078125);
    return c;
}

static inline __attribute__((always_inline))
float3 finale(thread const float2& p, constant Frame& F, texture2d<uint> uText, sampler uTextSmplr, thread float& PX)
{
    float2 param = p;
    float2 param_1 = p;
    float3 _10443 = kaleido(param_1, F);
    float3 c = (tunnel(param, F, PX) * 0.449999988079071044921875) + (_10443 * 0.3499999940395355224609375);
    float a = precise::atan2(p.y - 0.0500000007450580596923828125, p.x);
    float r = length(p - float2(0.0, 0.0500000007450580596923828125));
    float param_2 = 0.20000000298023223876953125;
    c += (((hot(param_2, F) * pow(0.5 + (0.5 * sin((a * 9.0) + (F.flow.x * 0.800000011920928955078125))), 5.0)) * exp((-r) * 1.10000002384185791015625)) * (0.300000011920928955078125 + (0.89999997615814208984375 * F.hit.x)));
    float2 param_3 = p;
    float param_4 = 7.0;
    float param_5 = 0.119999997317790985107421875;
    float3 _10487 = hyper(param_3, param_4, param_5, F);
    c += (_10487 * 0.4000000059604644775390625);
    float2 q = (p - float2(0.0, 0.0599999986588954925537109375)) * (1.0 - (0.0500000007450580596923828125 * F.hit.x));
    float s = 0.4000000059604644775390625;
    float2 param_6 = q;
    int param_7 = 0;
    float param_8 = s;
    float param_9 = PX;
    float t = label(param_6, param_7, param_8, param_9, uText, uTextSmplr);
    float ex = 0.0;
    for (int i = 1; i < 7; i++)
    {
        float2 param_10 = (q + (float2(0.0, 0.008000000379979610443115234375) * float(i))) + ((q * 0.006000000052154064178466796875) * float(i));
        int param_11 = 0;
        float param_12 = s;
        float param_13 = PX;
        ex = fast::max(ex, label(param_10, param_11, param_12, param_13, uText, uTextSmplr) * (1.0 - (0.119999997317790985107421875 * float(i))));
    }
    c *= (1.0 - (0.550000011920928955078125 * exp(-pow(q.y * 3.2000000476837158203125, 2.0))));
    float param_14 = 0.0;
    c = mix(c, (hot(param_14, F) * 0.449999988079071044921875) * ex, float3(ex));
    float param_15 = 0.36000001430511474609375;
    float3 ch = mix(pal(param_15, F), float3(1.5), float3(smoothstep(-0.0199999995529651641845703125, 0.0199999995529651641845703125, q.y + (0.0199999995529651641845703125 * sin((q.x * 5.0) + F.flow.x))))) * (0.699999988079071044921875 + (0.60000002384185791015625 * smoothstep(0.1599999964237213134765625, 0.0, abs(q.y))));
    ch += float3(2.7999999523162841796875 * exp((-70.0) * pow(((q.x + (q.y * 0.4000000059604644775390625)) - mod(F.clock.x * 1.2999999523162841796875, 5.0)) + 2.5, 2.0)));
    c = mix(c, ch, float3(t));
    float param_16 = 0.300000011920928955078125;
    float2 param_17 = p - float2(0.0, -0.2800000011920928955078125);
    int param_18 = 1;
    float param_19 = 0.085000000894069671630859375;
    float param_20 = PX;
    return c + ((hot(param_16, F) * label(param_17, param_18, param_19, param_20, uText, uTextSmplr)) * 1.5);
}

static inline __attribute__((always_inline))
float3 starfield(thread const float2& p, constant Frame& F)
{
    float2 param = p;
    float param_1 = 20.0;
    float param_2 = 0.1599999964237213134765625;
    float3 _6442 = hyper(param, param_1, param_2, F);
    float3 c = _6442 * 0.62000000476837158203125;
    float param_3 = 0.36000001430511474609375;
    float param_4 = 0.60000002384185791015625;
    float param_5 = length(p);
    float param_6 = 0.0350000001490116119384765625;
    c += (((pal(param_3, F) * 0.3499999940395355224609375) * exp((-3.0) * length(p))) + ((hot(param_4, F) * glow(param_5, param_6)) * (0.60000002384185791015625 + (2.0 * F.hit.x))));
    float a = precise::atan2(p.y, p.x) / 6.283185482025146484375;
    float param_7 = 0.300000011920928955078125;
    float2 param_8 = float2(a * 60.0, F.flow.x * 2.0);
    return c + (((hot(param_7, F) * pow(_noise(param_8), 6.0)) * smoothstep(0.100000001490116119384765625, 1.2000000476837158203125, length(p))) * (0.4000000059604644775390625 + (1.5 * F.hit.w)));
}

static inline __attribute__((always_inline))
float hgt(thread const float2& p, constant Frame& F)
{
    float v = 0.0;
    float a = 1.0;
    float2 q = p;
    for (int i = 0; i < 5; i++)
    {
        float f = float(i);
        float param = 1.10000002384185791015625;
        q = ((rot(param) * q) * 1.32000005245208740234375) + float2(F.flow.x * 0.20999999344348907470703125, (-F.flow.x) * 0.17000000178813934326171875);
        v += (a * sin(q.x + (1.7000000476837158203125 * sin(((q.y * 0.800000011920928955078125) + f) + (F.flow.x * 0.3499999940395355224609375)))));
        a *= 0.62000000476837158203125;
    }
    return v;
}

static inline __attribute__((always_inline))
float3 fluid(thread const float2& p, constant Frame& F)
{
    float2 q = p * 1.7000000476837158203125;
    float e = 0.0199999995529651641845703125;
    float2 param = q;
    float h = hgt(param, F);
    float2 param_1 = q + float2(e, 0.0);
    float2 param_2 = q + float2(0.0, e);
    float3 n = fast::normalize(float3(hgt(param_1, F) - h, hgt(param_2, F) - h, 0.054999999701976776123046875));
    float3 L = float3(0.3980148732662200927734375, 0.5970222949981689453125, 0.696526050567626953125);
    float3 r = reflect(float3(0.0, 0.0, -1.0), n);
    float param_3 = (0.319999992847442626953125 + (h * 0.0900000035762786865234375)) + (F.clock.x * 0.0199999995529651641845703125);
    float param_4 = dot(n, L);
    float3 c = pal(param_3, F) * (0.119999997317790985107421875 + (0.5 * sat(param_4)));
    float3 param_5 = float3(r.x, r.y, r.z);
    c += ((env(param_5, F) * 0.4000000059604644775390625) * (0.4000000059604644775390625 + (0.60000002384185791015625 * pow(1.0 - n.z, 2.0))));
    float param_6 = dot(r, L);
    c += ((float3(1.2999999523162841796875, 1.2000000476837158203125, 1.10000002384185791015625) * pow(sat(param_6), 42.0)) * 1.60000002384185791015625);
    return c * (0.85000002384185791015625 + (0.60000002384185791015625 * F.hit.x));
}

static inline __attribute__((always_inline))
float3 icosa(thread const float2& p, constant Frame& F, thread float& matId)
{
    float3 ro = float3(sin(F.flow.w * 0.4000000059604644775390625) * 3.5, 0.800000011920928955078125 * sin(F.flow.x * 0.20000000298023223876953125), cos(F.flow.w * 0.4000000059604644775390625) * 3.5);
    float3 param = ro;
    float3 param_1 = float3(0.0);
    float2 param_2 = p;
    float param_3 = 1.7000000476837158203125;
    float3 param_4;
    look3(param, param_1, param_2, param_3, param_4, F);
    float3 rd = param_4;
    float param_5 = 0.0199999995529651641845703125;
    float param_6 = 0.60000002384185791015625;
    float3 bg = (pal(param_5, F) * 0.4000000059604644775390625) + (((hot(param_6, F) * 0.5) * exp((-1.7999999523162841796875) * length(p))) * (0.5 + F.tone.x));
    float a = precise::atan2(p.y, p.x);
    float param_7 = 0.60000002384185791015625;
    bg += ((((hot(param_7, F) * pow(0.5 + (0.5 * sin((a * 12.0) + F.flow.x)), 6.0)) * exp((-1.5) * length(p))) * 0.25) * (1.0 + (2.0 * F.hit.x)));
    float3 param_8 = ro;
    float3 param_9 = rd;
    float param_10 = 7.0;
    float3 param_11 = bg;
    float param_12 = 0.89999997615814208984375;
    float3 _5085 = solid(param_8, param_9, param_10, param_11, param_12, F, matId);
    return _5085;
}

static inline __attribute__((always_inline))
float3 warpScene(thread const float2& p, constant Frame& F)
{
    float2 q = p * 1.25;
    float2 param = q + float2(F.flow.x * 0.100000001490116119384765625);
    int param_1 = 5;
    float _6936 = fbm(param, param_1);
    float2 param_2 = (q + float2(5.19999980926513671875, 1.2999999523162841796875)) - float2(F.flow.x * 0.07999999821186065673828125);
    int param_3 = 5;
    float _6948 = fbm(param_2, param_3);
    float2 a = float2(_6936, _6948);
    float2 param_4 = ((q + (a * 3.2000000476837158203125)) + float2(1.7000000476837158203125, 9.19999980926513671875)) + float2(F.flow.x * 0.12999999523162841796875);
    int param_5 = 4;
    float _6965 = fbm(param_4, param_5);
    float2 param_6 = ((q + (a * 3.2000000476837158203125)) + float2(8.30000019073486328125, 2.7999999523162841796875)) - float2(F.flow.x * 0.10999999940395355224609375);
    int param_7 = 4;
    float _6981 = fbm(param_6, param_7);
    float2 b = float2(_6965, _6981);
    float2 param_8 = q + (b * 3.0);
    int param_9 = 5;
    float _6990 = fbm(param_8, param_9);
    float v = _6990;
    float param_10 = 0.0500000007450580596923828125 + (v * 0.85000002384185791015625);
    float3 c = pal(param_10, F);
    float param_11 = 0.699999988079071044921875;
    float param_12 = (dot(b, b) * 0.75) - 0.1500000059604644775390625;
    c = mix(c, hot(param_11, F), float3(sat(param_12)));
    c *= (0.0599999986588954925537109375 + (((1.89999997615814208984375 * v) * v) * v));
    float2 param_13 = (q * 1.60000002384185791015625) + (b * 2.5);
    int param_14 = 4;
    float _7026 = fbm(param_13, param_14);
    float ridge = 1.0 - abs((2.0 * _7026) - 1.0);
    float param_15 = 0.100000001490116119384765625;
    float param_16 = ridge;
    float param_17 = 0.5;
    return (c + ((hot(param_15, F) * pow(sat(param_16), 12.0)) * (0.5 + (1.60000002384185791015625 * F.hit.x)))) + (((hot(param_17, F) * pow(v, 6.0)) * 1.5) * F.tone.y);
}

static inline __attribute__((always_inline))
float3 prism(thread const float2& p, constant Frame& F)
{
    float3 c = float3(0.0);
    int N = int(8.0 + (6.0 * F.show.w));
    for (int i = 0; i < N; i++)
    {
        float w = float(i) / float(N - 1);
        float param = F.flow.w * 0.300000011920928955078125;
        float2 q = (rot(param) * p) * (1.89999997615814208984375 - ((0.1599999964237213134765625 * w) * (1.0 + F.hit.x)));
        for (int k = 1; k < 5; k++)
        {
            float f = float(k);
            q += (float2(sin((((f * 1.89999997615814208984375) * q.y) + (F.flow.x * 0.60000002384185791015625)) + (w * 0.550000011920928955078125)), cos((((f * 1.7000000476837158203125) * q.x) - (F.flow.x * 0.5)) + (w * 0.550000011920928955078125))) * ((0.550000011920928955078125 + (0.0500000007450580596923828125 * w)) / f));
        }
        float d = abs(sin(q.x * 1.2000000476837158203125) * cos(q.y * 1.10000002384185791015625));
        float3 s = fast::clamp(float3(1.5) - abs(float3(4.0 * w) - float3(3.0, 2.0, 1.0)), float3(0.0), float3(1.0));
        s.x += (0.3499999940395355224609375 * smoothstep(0.119999997317790985107421875, 0.0, w));
        float param_1 = d;
        float param_2 = 0.0280000008642673492431640625;
        c += (s * ((glow(param_1, param_2) * 0.89999997615814208984375) + 0.039999999105930328369140625));
    }
    return (c * (3.099999904632568359375 / float(N))) * (0.89999997615814208984375 + (0.699999988079071044921875 * F.hit.x));
}

static inline __attribute__((always_inline))
float3 lissajous(thread const float2& p, constant Frame& F)
{
    float param = 0.0;
    float3 c = pal(param, F) * 0.07999999821186065673828125;
    float2 q = float2(0.0);
    float zq = 0.0;
    int N = int(56.0 + (40.0 * F.show.w));
    float param_1 = F.flow.x * 0.310000002384185791015625;
    float2x2 A = rot(param_1);
    float param_2 = 0.60000002384185791015625 + (0.300000011920928955078125 * sin(F.flow.x * 0.20000000298023223876953125));
    float2x2 B = rot(param_2);
    for (int i = 0; i <= N; i++)
    {
        float u = (float(i) / float(N)) * 6.283185482025146484375;
        float param_3 = abs(((float(i) / float(N)) * 2.0) - 1.0);
        float _7251 = specAt(param_3, F);
        float r = 1.0 + (0.3499999940395355224609375 * _7251);
        float3 v = float3(sin((3.0 * u) + (F.flow.x * 0.23000000417232513427734375)), sin(2.0 * u), cos((5.0 * u) + (F.flow.x * 0.17000000178813934326171875)) * 0.800000011920928955078125) * r;
        float3 _7277 = v;
        float2 _7279 = _7277.xz * A;
        v.x = _7279.x;
        v.z = _7279.y;
        float3 _7285 = v;
        float2 _7287 = _7285.yz * B;
        v.y = _7287.x;
        v.z = _7287.y;
        float2 s = (v.xy * 1.5499999523162841796875) / float2(3.2000000476837158203125 - v.z);
        if (i > 0)
        {
            float2 param_4 = p;
            float2 param_5 = q;
            float2 param_6 = s;
            float d = seg(param_4, param_5, param_6);
            float z = 0.5 + ((0.3499999940395355224609375 * (v.z + zq)) * 0.5);
            float pulse = exp((-60.0) * pow(fract(((u / 6.283185482025146484375) * 2.0) - (F.flow.x * 0.4000000059604644775390625)) - 0.5, 2.0));
            float param_7 = (u / 6.283185482025146484375) + (F.clock.x * 0.02999999932944774627685546875);
            float param_8 = d;
            float param_9 = 0.00449999980628490447998046875 + (0.0040000001899898052215576171875 * z);
            float param_10 = d;
            float param_11 = 0.01400000043213367462158203125;
            c += (hot(param_7, F) * ((glow(param_8, param_9) * (0.3499999940395355224609375 + (0.89999997615814208984375 * z))) + ((pulse * glow(param_10, param_11)) * (0.3499999940395355224609375 + F.hit.x))));
        }
        q = s;
        zq = v.z;
    }
    float param_12 = 0.36000001430511474609375;
    return c + ((pal(param_12, F) * 0.119999997317790985107421875) * exp((-2.0) * length(p)));
}

static inline __attribute__((always_inline))
float sphereHit(thread const float3& ro, thread const float3& rd, thread const float3& c, thread const float& r)
{
    float3 o = ro - c;
    float b = dot(o, rd);
    float h = ((b * b) - dot(o, o)) + (r * r);
    float _1283;
    if (h < 0.0)
    {
        _1283 = -1.0;
    }
    else
    {
        _1283 = (-b) - sqrt(h);
    }
    return _1283;
}

static inline __attribute__((always_inline))
float3 orbits(thread const float2& p, constant Frame& F, thread float& PX)
{
    float3 ro = float3(sin(F.flow.w * 0.3499999940395355224609375) * 6.19999980926513671875, 2.099999904632568359375 + (0.699999988079071044921875 * sin(F.flow.x * 0.12999999523162841796875)), cos(F.flow.w * 0.3499999940395355224609375) * 6.19999980926513671875);
    float3 param = ro;
    float3 param_1 = float3(0.0, -0.100000001490116119384765625, 0.0);
    float2 param_2 = p;
    float param_3 = 1.75;
    float3 param_4;
    look3(param, param_1, param_2, param_3, param_4, F);
    float3 rd = param_4;
    float param_5 = 0.0;
    float2 param_6 = (rd.xy / float2(abs(rd.z) + 0.4000000059604644775390625)) * 1.2000000476837158203125;
    float param_7 = 22.0;
    float param_8 = 0.1599999964237213134765625;
    float param_9 = 0.37999999523162841796875;
    float2 param_10 = (rd.xy * 3.0) + float2(4.0);
    int param_11 = 4;
    float _7443 = fbm(param_10, param_11);
    float3 c = ((pal(param_5, F) * 0.100000001490116119384765625) + float3(stars(param_6, param_7, param_8, F))) + ((pal(param_9, F) * 0.2199999988079071044921875) * pow(_7443, 3.0));
    float best = 1000.0;
    float tp = (-ro.y) / rd.y;
    if (tp > 0.0)
    {
        float2 x = (ro + (rd * tp)).xz;
        float r = length(x);
        float w = (tp * PX) * 0.89999997615814208984375;
        for (int i = 0; i < 6; i++)
        {
            float R = 1.14999997615814208984375 + (0.62000000476837158203125 * float(i));
            float a = (precise::atan2(x.y, x.x) - (F.flow.x * (0.89999997615814208984375 - (0.10999999940395355224609375 * float(i))))) - (float(i) * 1.7000000476837158203125);
            float param_12 = float(i) * 0.12999999523162841796875;
            c += ((hot(param_12, F) * smoothstep((w * 2.2000000476837158203125) + 0.008000000379979610443115234375, 0.0040000001899898052215576171875, abs(r - R))) * (0.1500000059604644775390625 + (0.85000002384185791015625 * pow(0.5 + (0.5 * cos(a + 0.3499999940395355224609375)), 5.0))));
        }
    }
    float3 param_13 = ro;
    float3 param_14 = rd;
    float3 param_15 = float3(0.0);
    float param_16 = 0.62000000476837158203125 + (0.0500000007450580596923828125 * F.hit.x);
    float ts = sphereHit(param_13, param_14, param_15, param_16);
    float gs = length(cross(rd, -ro));
    float param_17 = fast::max(gs - 0.60000002384185791015625, 0.0);
    float param_18 = 0.100000001490116119384765625;
    c += ((float3(2.099999904632568359375, 0.949999988079071044921875, 0.2800000011920928955078125) * ((exp((-fast::max(gs - 0.60000002384185791015625, 0.0)) * 3.0) * 0.699999988079071044921875) + (glow(param_17, param_18) * 0.800000011920928955078125))) * (1.0 + (0.699999988079071044921875 * F.hit.x)));
    if (ts > 0.0)
    {
        best = ts;
        float3 n = fast::normalize(ro + (rd * ts));
        float3 param_19 = (n * 5.0) + float3(F.flow.x * 0.4000000059604644775390625);
        float3 param_20 = (n * 13.0) - float3(F.flow.x * 0.5);
        float v = (vnoise(param_19) * 0.60000002384185791015625) + (vnoise(param_20) * 0.4000000059604644775390625);
        float param_21 = dot(n, -rd);
        c = (float3(2.7999999523162841796875, 1.10000002384185791015625, 0.2199999988079071044921875) * (0.550000011920928955078125 + (1.60000002384185791015625 * v))) * (0.5 + (0.60000002384185791015625 * sat(param_21)));
    }
    for (int i_1 = 0; i_1 < 6; i_1++)
    {
        float f = float(i_1);
        float R_1 = 1.14999997615814208984375 + (0.62000000476837158203125 * f);
        float a_1 = (F.flow.x * (0.89999997615814208984375 - (0.10999999940395355224609375 * f))) + (f * 1.7000000476837158203125);
        float param_22 = f + 3.0;
        float _7653 = h11(param_22);
        float s = (0.100000001490116119384765625 + ((0.054999999701976776123046875 * _7653) * 3.0)) + ((i_1 == 3) ? 0.100000001490116119384765625 : 0.0);
        float3 o = float3(cos(a_1) * R_1, 0.0, sin(a_1) * R_1);
        float3 param_23 = ro;
        float3 param_24 = rd;
        float3 param_25 = o;
        float param_26 = s;
        float t = sphereHit(param_23, param_24, param_25, param_26);
        if ((t > 0.0) && (t < best))
        {
            best = t;
            float3 n_1 = ((ro + (rd * t)) - o) / float3(s);
            float3 L = fast::normalize(-o);
            float param_27 = dot(n_1, L);
            float df = sat(param_27);
            float2 param_28 = float2((n_1.y * 7.0) + (f * 3.0), f);
            float3 param_29 = (n_1 * 6.0) + float3(f);
            float param_30 = ((0.300000011920928955078125 + (f * 0.17000000178813934326171875)) + (0.25 * _noise(param_28))) + (0.07999999821186065673828125 * vnoise(param_29));
            float3 al = pal(param_30, F);
            float param_31 = f * 0.20000000298023223876953125;
            float param_32 = dot(n_1, -rd);
            c = (al * (0.039999999105930328369140625 + (1.7000000476837158203125 * df))) + ((hot(param_31, F) * pow(1.0 - sat(param_32), 3.0)) * (0.1500000059604644775390625 + (0.800000011920928955078125 * df)));
        }
        if (i_1 == 3)
        {
            float3 N = float3(0.3246172368526458740234375, 0.927477777004241943359375, 0.185495555400848388671875);
            float tr = dot(o - ro, N) / dot(rd, N);
            float3 x_1 = (ro + (rd * tr)) - o;
            float rr = length(x_1) / s;
            if ((((tr > 0.0) && (tr < best)) && (rr > 1.35000002384185791015625)) && (rr < 2.400000095367431640625))
            {
                float param_33 = 0.60000002384185791015625;
                float2 param_34 = float2(rr * 18.0, 2.0);
                c = mix(c, (hot(param_33, F) * (0.5 + (0.60000002384185791015625 * _noise(param_34)))) * 0.89999997615814208984375, float3((0.75 * smoothstep(1.35000002384185791015625, 1.4500000476837158203125, rr)) * smoothstep(2.400000095367431640625, 2.2999999523162841796875, rr)));
            }
        }
    }
    return c;
}

static inline __attribute__((always_inline))
float3 datastream(thread const float2& p, constant Frame& F, texture2d<uint> uText, sampler uTextSmplr, thread float& PX)
{
    float3 c = float3(0.0);
    float _7932;
    for (int l = 0; l < 4; l++)
    {
        float f = float(l);
        float s = 7.0 + (5.0 * f);
        float2 q = p * s;
        q.x += ((f * 13.69999980926513671875) + ((F.flow.x * 0.119999997317790985107421875) * (3.0 - f)));
        float X = floor(q.x);
        float param = X + (f * 57.0);
        float _7878 = h11(param);
        float h = _7878;
        float sp = (2.0 + (5.0 * h)) * (1.0 + (0.20000000298023223876953125 * f));
        float y = (q.y * 0.7200000286102294921875) + ((F.clock.x * sp) * 0.0);
        float2 cell = float2(X, floor(y));
        float head = ((fract((h * 7.0) + (F.flow.x * (0.100000001490116119384765625 + (0.1599999964237213134765625 * h)))) * (s * 2.400000095367431640625)) * 1.0) - (s * 0.89999997615814208984375);
        float d = cell.y + head;
        float len = 6.0 + (14.0 * h);
        if (d >= 0.0)
        {
            _7932 = exp(((-d) / len) * 3.2000000476837158203125);
        }
        else
        {
            _7932 = 0.0;
        }
        float tr = _7932;
        if (tr < 0.00999999977648258209228515625)
        {
            continue;
        }
        float2 param_1 = cell;
        float2 param_2 = cell + float2(floor(F.clock.x * (1.5 + (8.0 * h21(param_1)))));
        int ch = 1 + int(h21(param_2) * 58.0);
        float2 g = float2((fract(q.x) * 7.0) - 1.0, ((1.0 - fract(y)) * 9.0) - 1.0);
        float2 param_3 = g;
        int param_4 = ch;
        float param_5 = fast::clamp((PX * s) * 7.0, 0.02999999932944774627685546875, 0.5);
        float a = glyph(param_3, param_4, param_5, uText, uTextSmplr);
        float hd = float(d < 1.0);
        float2 param_6 = cell + float2(9.0);
        float3 k = mix(float3(0.039999999105930328369140625, 0.89999997615814208984375, 0.519999980926513671875) * mix(0.800000011920928955078125, 1.2999999523162841796875, h21(param_6)), float3(1.2999999523162841796875, 1.7000000476837158203125, 1.4500000476837158203125), float3(hd));
        float param_7 = fract((X * 0.037000000476837158203125) + 0.100000001490116119384765625);
        float _8014 = specAt(param_7, F);
        float lv = _8014;
        c += ((((k * a) * tr) * (1.14999997615814208984375 - (0.25 * f))) * ((0.449999988079071044921875 + (1.2999999523162841796875 * lv)) + (hd * (0.699999988079071044921875 + (2.0 * F.hit.x)))));
    }
    float param_8 = 0.0500000007450580596923828125;
    return c + ((pal(param_8, F) * 0.119999997317790985107421875) * (1.0 - (0.4000000059604644775390625 * length(p))));
}

static inline __attribute__((always_inline))
float3 rainbow(thread const float& t)
{
    return float3(0.5) + (cos((float3(t) + float3(0.0, 0.3300000131130218505859375, 0.670000016689300537109375)) * 6.283185482025146484375) * 0.5);
}

static inline __attribute__((always_inline))
float3 quantum(thread const float2& p, constant Frame& F, thread float& matId)
{
    float3 ro = float3(sin(F.flow.w * 0.4000000059604644775390625) * 4.099999904632568359375, 1.10000002384185791015625 * sin(F.flow.x * 0.1500000059604644775390625), cos(F.flow.w * 0.4000000059604644775390625) * 4.099999904632568359375);
    float3 param = ro;
    float3 param_1 = float3(0.0);
    float2 param_2 = p;
    float param_3 = 1.7000000476837158203125;
    float3 param_4;
    look3(param, param_1, param_2, param_3, param_4, F);
    float3 rd = param_4;
    float3 S = float3(0.4732069075107574462890625, 0.18928277492523193359375, -0.86037623882293701171875);
    float param_5 = dot(rd, S);
    float sd = sat(param_5);
    float2 param_6 = (rd.xy * 3.0) + float2(F.flow.x * 0.0500000007450580596923828125);
    int param_7 = 4;
    float _8101 = fbm(param_6, param_7);
    float n = _8101;
    float param_8 = 0.0199999995529651641845703125;
    float param_9 = 0.37999999523162841796875;
    float2 param_10 = rd.xy * 2.0;
    float param_11 = 14.0;
    float param_12 = 0.119999997317790985107421875;
    float3 bg = ((pal(param_8, F) * 0.4000000059604644775390625) + (((pal(param_9, F) * n) * n) * 0.800000011920928955078125)) + float3(stars(param_10, param_11, param_12, F));
    bg += ((float3(2.2000000476837158203125, 1.2000000476837158203125, 0.449999988079071044921875) * (((pow(sd, 900.0) * 4.0) + (pow(sd, 60.0) * 0.5)) + (pow(sd, 10.0) * 0.1599999964237213134765625))) * (1.0 + F.hit.x));
    float3 param_13 = ro;
    float3 param_14 = rd;
    float param_15 = 8.0;
    int param_16 = int(50.0 + (50.0 * F.show.w));
    float _8155 = march(param_13, param_14, param_15, param_16, F, matId);
    float t = _8155;
    if (t < 0.0)
    {
        float g = 1000.0;
        float tt = 2.0;
        for (int i = 0; i < 10; i++)
        {
            float3 param_17 = ro + (rd * tt);
            float _8177 = map(param_17, F, matId);
            g = fast::min(g, _8177);
            tt += 0.4199999868869781494140625;
        }
        float param_18 = 0.20000000298023223876953125;
        return bg + (((hot(param_18, F) * exp((-fast::max(g, 0.0)) * 9.0)) * 0.2800000011920928955078125) * (1.0 + (2.0 * F.hit.x)));
    }
    float3 x = ro + (rd * t);
    float3 param_19 = x;
    float param_20 = 0.00200000009499490261077880859375;
    float3 _8211 = normal(param_19, param_20, F, matId);
    float3 nn = _8211;
    float3 r = reflect(rd, nn);
    float param_21 = dot(nn, S);
    float df = sat(param_21);
    float param_22 = dot(nn, -rd);
    float fr = pow(1.0 - sat(param_22), 3.0);
    float3 param_23 = x;
    float3 param_24 = nn;
    float _8236 = ao(param_23, param_24, F, matId);
    float a = _8236;
    if (df > 0.0)
    {
        float3 param_25 = x + (nn * 0.0199999995529651641845703125);
        float3 param_26 = S;
        float param_27 = 4.0;
        float _8249 = shadow(param_25, param_26, param_27, F, matId);
        df *= _8249;
    }
    float irid = (dot(nn, -rd) * 1.10000002384185791015625) + (F.clock.x * 0.0500000007450580596923828125);
    float3 param_28 = r;
    float param_29 = irid;
    float param_30 = 0.4000000059604644775390625 + (irid * 0.300000011920928955078125);
    float param_31 = dot(r, S);
    float3 c = (((env(param_28, F) * mix((rainbow(param_29) * 0.800000011920928955078125) + float3(0.20000000298023223876953125), float3(1.0), float3(fr * 0.5))) * a) + ((pal(param_30, F) * df) * 0.699999988079071044921875)) + ((float3(2.2000000476837158203125, 1.2999999523162841796875, 0.5) * pow(sat(param_31), 50.0)) * 2.0);
    float band = exp((-pow(fract((((precise::atan2(x.z, x.x) / 6.283185482025146484375) * 3.0) + (x.y * 0.4000000059604644775390625)) - (F.flow.x * 0.5)) - 0.5, 2.0)) * 160.0);
    float param_32 = 0.800000011920928955078125;
    return c + ((hot(param_32, F) * band) * (1.0 + (3.0 * F.hit.x)));
}

static inline __attribute__((always_inline))
float3 mirrorBall(thread const float2& p, constant Frame& F, thread float& PX)
{
    float param = 0.0;
    float3 c = (pal(param, F) * 0.1599999964237213134765625) * (1.2000000476837158203125 - (length(p) * 0.4000000059604644775390625));
    float2 o = float2(0.0, 0.119999997317790985107421875);
    float2 q = p - o;
    float R = 0.62000000476837158203125 + (0.01200000010430812835693359375 * F.hit.x);
    float r = length(q);
    for (int i = 0; i < 10; i++)
    {
        float f = float(i);
        float a = (((f * 6.283185482025146484375) / 10.0) + (F.flow.w * 0.800000011920928955078125)) + (0.1500000059604644775390625 * sin((F.flow.x * 0.4000000059604644775390625) + (f * 2.0)));
        float2 d = float2(cos(a), sin(a));
        float al = dot(q, d);
        float ac = abs(dot(q, float2(-d.y, d.x)));
        if (al > 0.0)
        {
            float param_1 = f * 0.20999999344348907470703125;
            int param_2 = int(f) * 5;
            float _8435 = spec(param_2, F);
            c += ((((hot(param_1, F) * exp(((-ac) * ac) / (0.001599999959580600261688232421875 + ((0.01200000010430812835693359375 * al) * al)))) * exp((-al) * 0.89999997615814208984375)) * (0.1599999964237213134765625 + (0.550000011920928955078125 * _8435))) * smoothstep(R * 0.89999997615814208984375, R * 1.2000000476837158203125, r));
        }
    }
    for (int i_1 = 0; i_1 < 3; i_1++)
    {
        float f_1 = float(i_1);
        float param_3 = F.flow.w * (0.4000000059604644775390625 + (0.100000001490116119384765625 * f_1));
        float2 g = ((rot(param_3) * q) * (5.0 + (2.0 * f_1))) / float2(1.0 + (0.25 * r));
        float2 id = floor(g);
        float2 param_4 = id + float2(f_1 * 9.0);
        float2 h = h22(param_4);
        float2 e = abs((fract(g) - float2(0.5)) - ((h - float2(0.5)) * 0.25));
        float param_5 = h.x;
        c += ((((hot(param_5, F) * smoothstep(0.12999999523162841796875, 0.0500000007450580596923828125, fast::max(e.x, e.y * 1.39999997615814208984375))) * step(0.7200000286102294921875, h.y)) * (0.25 + (0.60000002384185791015625 * F.clock.y))) * smoothstep(R, R * 1.5, r));
    }
    if (r < R)
    {
        float3 n = float3(q / float2(R), sqrt(fast::max(1.0 - ((r * r) / (R * R)), 0.0)));
        float3 m = n;
        float param_6 = 0.319999992847442626953125;
        float3 _8561 = m;
        float2 _8563 = _8561.yz * rot(param_6);
        m.y = _8563.x;
        m.z = _8563.y;
        float param_7 = (-F.flow.w) * 1.2000000476837158203125;
        float3 _8574 = m;
        float2 _8576 = _8574.xz * rot(param_7);
        m.x = _8576.x;
        m.z = _8576.y;
        float la = asin(fast::clamp(m.y, -1.0, 1.0));
        float rows = 22.0;
        float iy = floor((la / 3.1415927410125732421875) * rows);
        float lc = ((iy + 0.5) / rows) * 3.1415927410125732421875;
        float nn = fast::max(4.0, floor((cos(lc) * rows) * 2.0));
        float lx = (precise::atan2(m.z, m.x) / 6.283185482025146484375) * nn;
        float ix = floor(lx);
        float lo = ((ix + 0.5) / nn) * 6.283185482025146484375;
        float3 fn = float3(cos(lc) * cos(lo), sin(lc), cos(lc) * sin(lo));
        float2 param_8 = float2(ix, iy) + float2(60.0);
        float2 h_1 = h22(param_8) - float2(0.5);
        fn = fast::normalize(fn + (float3(h_1.x, h_1.y, h_1.x * h_1.y) * 0.100000001490116119384765625));
        float param_9 = F.flow.w * 1.2000000476837158203125;
        float3 _8668 = fn;
        float2 _8670 = _8668.xz * rot(param_9);
        fn.x = _8670.x;
        fn.z = _8670.y;
        float param_10 = -0.319999992847442626953125;
        float3 _8678 = fn;
        float2 _8680 = _8678.yz * rot(param_10);
        fn.y = _8680.x;
        fn.z = _8680.y;
        float3 rr = reflect(float3(0.0, 0.0, -1.0), fn);
        float2 e_1 = abs(float2(fract(lx), fract((la / 3.1415927410125732421875) * rows)) - float2(0.5));
        float gap = 1.0 - smoothstep(0.4000000059604644775390625, 0.4699999988079071044921875, fast::max(e_1.x, e_1.y));
        float3 param_11 = rr;
        float2 param_12 = float2(ix, iy);
        float3 k = env(param_11, F) * (0.550000011920928955078125 + (0.5 * h21(param_12)));
        float param_13 = dot(rr, fast::normalize(float3(0.5 * sin(F.clock.x * 0.699999988079071044921875), 0.699999988079071044921875, 0.60000002384185791015625)));
        float sp = pow(sat(param_13), 30.0);
        float param_14 = h_1.x + 0.5;
        float2 param_15 = float2(ix, iy) + float2(floor(F.flow.x * 3.0));
        k += (((float3(1.60000002384185791015625, 1.5, 1.35000002384185791015625) * sp) * 3.0) + ((hot(param_14, F) * pow(h21(param_15), 14.0)) * 4.0));
        c = mix(float3(0.00999999977648258209228515625), k, float3(gap)) * (0.25 + (0.75 * pow(n.z, 0.5)));
    }
    float rod = smoothstep(PX * 2.0, 0.0, abs(q.x) - 0.006000000052154064178466796875) * step(R, q.y);
    c = mix(c, float3(0.3499999940395355224609375), float3(rod));
    return c;
}

static inline __attribute__((always_inline))
float3 galaxy(thread const float2& p, constant Frame& F)
{
    float3 ro = float3(sin(F.flow.w * 0.25) * 2.599999904632568359375, 1.35000002384185791015625 + (0.449999988079071044921875 * sin(F.flow.x * 0.100000001490116119384765625)), cos(F.flow.w * 0.25) * 2.599999904632568359375);
    float3 param = ro;
    float3 param_1 = float3(0.0);
    float2 param_2 = p;
    float param_3 = 1.7000000476837158203125;
    float3 param_4;
    look3(param, param_1, param_2, param_3, param_4, F);
    float3 rd = param_4;
    float2 param_5 = p;
    float param_6 = 24.0;
    float param_7 = 0.2199999988079071044921875;
    float param_8 = 0.0;
    float3 c = float3(stars(param_5, param_6, param_7, F) * 0.89999997615814208984375) + (pal(param_8, F) * 0.0500000007450580596923828125);
    for (int i = 0; i < 7; i++)
    {
        float y = (float(i) - 3.0) * 0.0280000008642673492431640625;
        float t = (y - ro.y) / rd.y;
        if (t < 0.0)
        {
            continue;
        }
        float3 x = ro + (rd * t);
        float r = length(x.xz);
        if (r > 2.2999999523162841796875)
        {
            continue;
        }
        float a = (precise::atan2(x.z, x.x) + (3.099999904632568359375 * log(r + 0.119999997317790985107421875))) - (F.flow.x * 0.2199999988079071044921875);
        float arm = pow(0.5 + (0.5 * cos(a * 2.0)), 2.2000000476837158203125);
        float param_9 = ((-F.flow.x) * 0.2199999988079071044921875) + (1.5 * log(r + 0.119999997317790985107421875));
        float2 q = rot(param_9) * x.xz;
        float2 param_10 = (q * 4.5) + float2(float(i) * 0.60000002384185791015625);
        int param_11 = 4;
        float _8920 = fbm(param_10, param_11);
        float n = _8920;
        float th = exp(((-abs(y)) * 28.0) / (0.3499999940395355224609375 + (0.60000002384185791015625 * r)));
        float den = ((((arm * 1.25) + 0.119999997317790985107421875) * exp((-r) * 1.5)) * smoothstep(0.25, 0.75, n + 0.1599999964237213134765625)) * th;
        float2 param_12 = (q * 6.0) + float2(9.0);
        int param_13 = 3;
        float _8953 = fbm(param_12, param_13);
        float dust = smoothstep(0.519999980926513671875, 0.7200000286102294921875, _8953) * arm;
        float param_14 = 0.37999999523162841796875 + (r * 0.100000001490116119384765625);
        float3 k = mix(float3(1.5, 1.0499999523162841796875, 0.60000002384185791015625), pal(param_14, F) * 1.5, float3(smoothstep(0.0500000007450580596923828125, 0.800000011920928955078125, r)));
        c = (c * (1.0 - (((0.3499999940395355224609375 * dust) * th) * exp(-r)))) + ((k * den) * 1.0);
        float2 g = q * 22.0;
        float2 id = floor(g);
        float2 param_15 = id + float2(float(i) * 5.0);
        float2 h = h22(param_15);
        float l = length((fract(g) - float2(0.20000000298023223876953125)) - (h * 0.60000002384185791015625));
        float param_16 = h.x;
        float2 param_17 = id + float2(float(i));
        float param_18 = l;
        float param_19 = 0.0500000007450580596923828125;
        c += (((((((mix(float3(1.2000000476837158203125), hot(param_16, F), float3(0.60000002384185791015625)) * step(0.7200000286102294921875, h21(param_17))) * glow(param_18, param_19)) * smoothstep(0.4000000059604644775390625, 0.0500000007450580596923828125, l)) * (arm + 0.1500000059604644775390625)) * exp((-r) * 0.800000011920928955078125)) * th) * (0.89999997615814208984375 + ((2.0 * F.clock.y) * h.y)));
    }
    float b = length(cross(rd, -ro));
    return c + ((float3(1.60000002384185791015625, 1.0499999523162841796875, 0.550000011920928955078125) * ((exp(((-b) * b) * 30.0) * 1.10000002384185791015625) + (exp((-b) * 6.0) * 0.3499999940395355224609375))) * ((0.800000011920928955078125 + (0.5 * F.tone.x)) + (0.5 * F.hit.x)));
}

static inline __attribute__((always_inline))
float3 fireworks(thread const float2& p, constant Frame& F, thread float& PX)
{
    float param = 0.0199999995529651641845703125;
    float2 param_1 = p;
    float param_2 = 20.0;
    float param_3 = 0.100000001490116119384765625;
    float3 c = mix(pal(param, F) * 0.300000011920928955078125, float3(0.0040000001899898052215576171875, 0.006000000052154064178466796875, 0.0199999995529651641845703125), float3(smoothstep(-1.0, 0.4000000059604644775390625, p.y))) + float3(stars(param_1, param_2, param_3, F) * 0.60000002384185791015625);
    bool m = p.y < (-0.7200000286102294921875);
    float2 _9113;
    if (m)
    {
        _9113 = float2(p.x + (0.0199999995529651641845703125 * sin((p.y * 90.0) + (F.clock.x * 3.0))), (-1.440000057220458984375) - p.y);
    }
    else
    {
        _9113 = p;
    }
    float2 q = _9113;
    float3 k = float3(0.0);
    float _9360;
    float _9403;
    float _9438;
    for (int b = 0; b < 7; b++)
    {
        float f = float(b);
        float T = (F.flow.x * 0.3300000131130218505859375) + (f / 7.0);
        float id = floor(T);
        float u = fract(T);
        float2 param_4 = (float2(id, f) * 3.7000000476837158203125) + float2(1.0);
        float2 h = h22(param_4);
        float2 o = float2((h.x - 0.5) * 2.599999904632568359375, 0.0199999995529651641845703125 + (h.y * 0.64999997615814208984375));
        if (u < 0.180000007152557373046875)
        {
            float v = u / 0.180000007152557373046875;
            float2 s = float2(o.x, mix(-0.7200000286102294921875, o.y, 1.0 - ((1.0 - v) * (1.0 - v))));
            float2 d = q - s;
            float param_5 = length(d * float2(1.0, (d.y < 0.0) ? 0.25 : 1.0));
            float param_6 = 0.006000000052154064178466796875;
            k += ((float3(1.39999997615814208984375, 0.89999997615814208984375, 0.5) * glow(param_5, param_6)) * (1.0 - (v * 0.4000000059604644775390625)));
            continue;
        }
        float v_1 = (u - 0.180000007152557373046875) / 0.819999992847442626953125;
        float E = 1.0 - exp((-v_1) * 4.19999980926513671875);
        float2 d_1 = q - o;
        d_1.y += ((v_1 * v_1) * 0.37999999523162841796875);
        float r = length(d_1);
        float a = precise::atan2(d_1.y, d_1.x);
        float param_7 = h.x;
        float param_8 = r;
        float param_9 = 0.100000001490116119384765625;
        k += (((hot(param_7, F) * glow(param_8, param_9)) * exp((-v_1) * 26.0)) * 7.0);
        for (int s_1 = 0; s_1 < 4; s_1++)
        {
            float g = float(s_1);
            float N = 22.0 + (7.0 * g);
            float param_10 = (id + (f * 3.0)) + g;
            float _9301 = h11(param_10);
            float x = ((a / 6.283185482025146484375) * N) + (_9301 * N);
            float ix = mod(floor(x), N);
            float2 param_11 = (float2(ix, g) + float2(id * 7.0)) + float2(f * 13.0);
            float2 hh = h22(param_11);
            float R = (((0.300000011920928955078125 + (0.12999999523162841796875 * g)) + (0.100000001490116119384765625 * hh.x)) * E) * (0.800000011920928955078125 + (0.5 * h.y));
            float ta = ((((fract(x) - 0.5) + ((hh.y - 0.5) * 0.5)) * 6.283185482025146484375) / N) * r;
            float dr = r - R;
            if (dr < 0.0)
            {
                _9360 = exp(dr * (9.0 + (16.0 * v_1)));
            }
            else
            {
                _9360 = 0.0;
            }
            float tail = _9360;
            float w = 0.00449999980628490447998046875 * (1.2000000476837158203125 - v_1);
            float wt = (w * ((dr < 0.0) ? 0.449999988079071044921875 : 1.0)) + (PX * 0.4000000059604644775390625);
            float param_12 = ta;
            float param_13 = w;
            if (dr > 0.0)
            {
                _9403 = exp(((-dr) * dr) / (w * w));
            }
            else
            {
                _9403 = tail * 0.550000011920928955078125;
            }
            float param_14 = length(float2(ta, dr));
            float param_15 = w;
            float l = ((exp(((-ta) * ta) / (wt * wt)) + (0.100000001490116119384765625 * glow(param_12, param_13))) * _9403) + (glow(param_14, param_15) * smoothstep(0.0599999986588954925537109375, 0.0, length(float2(ta, dr))));
            if (v_1 > 0.449999988079071044921875)
            {
                float param_16 = (ix + floor(F.clock.x * 24.0)) + g;
                float _9450 = h11(param_16);
                _9438 = 0.449999988079071044921875 + (0.550000011920928955078125 * step(0.5, _9450));
            }
            else
            {
                _9438 = 1.0;
            }
            float tw = _9438;
            int param_17 = int(h.x * 7.9899997711181640625);
            float param_18 = 0.3300000131130218505859375 + (0.3400000035762786865234375 * hh.x);
            float param_19 = v_1 * 4.0;
            k += (((((mix(float3(1.39999997615814208984375), palL(param_17, param_18), float3(sat(param_19))) * l) * 1.7000000476837158203125) * exp((-v_1) * 2.599999904632568359375)) * (1.60000002384185791015625 - v_1)) * tw);
        }
    }
    float3 _9495;
    if (m)
    {
        _9495 = k * 0.4000000059604644775390625;
    }
    else
    {
        _9495 = k;
    }
    c += _9495;
    if (m)
    {
        c *= 0.75;
    }
    float param_20 = floor(p.x * 11.0);
    float _9517 = h11(param_20);
    float param_21 = floor(p.x * 11.0) + 4.0;
    float _9525 = h11(param_21);
    float city = (-0.7200000286102294921875) + ((0.100000001490116119384765625 * _9517) * step(0.300000011920928955078125, _9525));
    bool _9530 = !m;
    bool _9537;
    if (_9530)
    {
        _9537 = p.y < city;
    }
    else
    {
        _9537 = _9530;
    }
    if (_9537)
    {
        float2 param_22 = floor(p * float2(55.0, 60.0));
        c = float3(0.0040000001899898052215576171875, 0.0040000001899898052215576171875, 0.01200000010430812835693359375) + ((float3(0.60000002384185791015625, 0.4000000059604644775390625, 0.17499999701976776123046875) * step(0.7200000286102294921875, h21(param_22))) * step(p.y, city - 0.00999999977648258209228515625));
    }
    return c;
}

static inline __attribute__((always_inline))
float3 waveform(thread const float2& p, constant Frame& F, thread float& PX)
{
    float asp = F.res.x / F.res.y;
    float fl = -0.4199999868869781494140625;
    float param = 0.0199999995529651641845703125;
    float param_1 = 0.20000000298023223876953125;
    float3 c = ((pal(param, F) * 0.3499999940395355224609375) * (1.0 - (0.5 * abs(p.y)))) + ((hot(param_1, F) * exp((-abs(p.y - fl)) * 6.0)) * 0.180000007152557373046875);
    bool m = p.y < fl;
    float2 _9600;
    if (m)
    {
        _9600 = float2(p.x + (0.01200000010430812835693359375 * sin((p.y * 70.0) + (F.clock.x * 3.0))), fl + ((fl - p.y) * 1.35000002384185791015625));
    }
    else
    {
        _9600 = p;
    }
    float2 q = _9600;
    float x = ((q.x / asp) * 0.5) + 0.5;
    float n = 48.0;
    float i = floor(x * n);
    float f = fract(x * n);
    float side = abs((((i + 0.5) / n) * 2.0) - 1.0);
    float param_2 = side * 0.920000016689300537109375;
    float _9657 = specAt(param_2, F);
    float v = _9657;
    float H = 0.02999999932944774627685546875 + (0.800000011920928955078125 * v);
    float y = q.y - fl;
    float cell = floor(y / 0.034000001847743988037109375);
    float cy = fract(y / 0.034000001847743988037109375);
    float on = step(cell * 0.034000001847743988037109375, H);
    float led = (((smoothstep(0.100000001490116119384765625, 0.180000007152557373046875, f) * smoothstep(0.89999997615814208984375, 0.819999992847442626953125, f)) * smoothstep(0.119999997317790985107421875, 0.23999999463558197021484375, cy)) * smoothstep(0.959999978542327880859375, 0.839999973773956298828125, cy)) * step(0.0, y);
    float param_3 = 0.0500000007450580596923828125;
    float param_4 = 0.550000011920928955078125;
    float param_5 = y / 0.75;
    float3 k = (mix(hot(param_3, F), hot(param_4, F), float3(sat(param_5))) * led) * ((on * (1.10000002384185791015625 + (0.800000011920928955078125 * F.hit.x))) + 0.0350000001490116119384765625);
    k += (((float3(1.39999997615814208984375) * led) * step(abs((cell * 0.034000001847743988037109375) - H), 0.0199999995529651641845703125)) * 1.0);
    float param_6 = x;
    float _9732 = waveAt(param_6, F);
    float w = _9732;
    float d = abs((q.y - 0.519999980926513671875) - (0.2599999904632568359375 * w)) / sqrt(1.0 + pow((dfdx(w) / PX) * 0.2599999904632568359375, 2.0));
    float param_7 = 0.3499999940395355224609375;
    float param_8 = d;
    float param_9 = 0.006000000052154064178466796875;
    float param_10 = d;
    float param_11 = 0.0350000001490116119384765625;
    k += (((hot(param_7, F) * ((glow(param_8, param_9) * 1.2999999523162841796875) + (glow(param_10, param_11) * 0.3499999940395355224609375))) * (1.0 + F.hit.x)) * float((!m) || true));
    float3 _9778;
    if (m)
    {
        _9778 = (k * 0.319999992847442626953125) * exp((p.y - fl) * 2.5);
    }
    else
    {
        _9778 = k;
    }
    return c + _9778;
}

static inline __attribute__((always_inline))
float ridge(thread const float2& g, texture2d<float> uHist, sampler uHistSmplr)
{
    return uHist.sample(uHistSmplr, float2(g.x, g.y)).x;
}

static inline __attribute__((always_inline))
float3 spectrum3d(thread const float2& p, constant Frame& F, thread float& PX, texture2d<float> uHist, sampler uHistSmplr)
{
    float3 ro = float3(0.550000011920928955078125 * sin(F.flow.x * 0.1500000059604644775390625), 1.14999997615814208984375 + (0.119999997317790985107421875 * sin(F.flow.x * 0.20999999344348907470703125)), -1.5499999523162841796875);
    float3 param = ro;
    float3 param_1 = float3(0.0, 0.100000001490116119384765625, 0.75);
    float2 param_2 = p;
    float param_3 = 2.150000095367431640625;
    float3 param_4;
    look3(param, param_1, param_2, param_3, param_4, F);
    float3 rd = param_4;
    float param_5 = 0.100000001490116119384765625;
    float param_6 = 0.0;
    float2 param_7 = p;
    float param_8 = 20.0;
    float param_9 = 0.100000001490116119384765625;
    float3 bg = mix(hot(param_5, F) * 0.300000011920928955078125, pal(param_6, F) * 0.3499999940395355224609375, float3(smoothstep(-0.100000001490116119384765625, 0.699999988079071044921875, p.y))) + float3(stars(param_7, param_8, param_9, F) * smoothstep(0.20000000298023223876953125, 0.699999988079071044921875, p.y));
    float t = 0.20000000298023223876953125;
    float h = 0.0;
    float y = 0.0;
    bool hit = false;
    int N = int(60.0 + (50.0 * F.show.w));
    float3 x = ro;
    float _9931;
    for (int i = 0; i < N; i++)
    {
        x = ro + (rd * t);
        float2 g = float2((x.x * 0.36000001430511474609375) + 0.5, x.z * 0.36000001430511474609375);
        bool _9897 = g.y > 1.019999980926513671875;
        bool _9910;
        if (!_9897)
        {
            bool _9903 = x.y > 1.2999999523162841796875;
            bool _9909;
            if (_9903)
            {
                _9909 = rd.y > 0.0;
            }
            else
            {
                _9909 = _9903;
            }
            _9910 = _9909;
        }
        else
        {
            _9910 = _9897;
        }
        if (_9910)
        {
            break;
        }
        bool _9916 = g.x < 0.0;
        bool _9923;
        if (!_9916)
        {
            _9923 = g.x > 1.0;
        }
        else
        {
            _9923 = _9916;
        }
        bool _9930;
        if (!_9923)
        {
            _9930 = g.y < 0.0;
        }
        else
        {
            _9930 = _9923;
        }
        if (_9930)
        {
            _9931 = -0.0500000007450580596923828125;
        }
        else
        {
            float2 param_10 = g;
            _9931 = (ridge(param_10, uHist, uHistSmplr) * 0.85000002384185791015625) * (1.0 - (0.449999988079071044921875 * g.y));
        }
        h = _9931;
        if (x.y < h)
        {
            hit = true;
            break;
        }
        t += fast::max((x.y - h) * ((h < 0.0) ? 0.75 : 0.319999992847442626953125), 0.006000000052154064178466796875 + (0.0040000001899898052215576171875 * t));
        if (t > 7.0)
        {
            break;
        }
    }
    if (!hit)
    {
        return bg;
    }
    float2 g_1 = float2((x.x * 0.36000001430511474609375) + 0.5, x.z * 0.36000001430511474609375);
    float e = 0.015625;
    float2 param_11 = g_1 - float2(e, 0.0);
    float2 param_12 = g_1 + float2(e, 0.0);
    float2 param_13 = g_1 - float2(0.0, e);
    float2 param_14 = g_1 + float2(0.0, e);
    float3 n = fast::normalize(float3(ridge(param_11, uHist, uHistSmplr) - ridge(param_12, uHist, uHistSmplr), 2.2000000476837158203125 * e, ridge(param_13, uHist, uHistSmplr) - ridge(param_14, uHist, uHistSmplr)));
    float2 l = abs(fract(g_1 * float2(64.0, 32.0)) - float2(0.5));
    float gl = fast::max(smoothstep(0.4000000059604644775390625 - ((t * PX) * 24.0), 0.5, l.x) * 0.699999988079071044921875, smoothstep(0.37999999523162841796875 - ((t * PX) * 18.0), 0.5, l.y));
    bool _10053 = g_1.x > 0.0;
    bool _10059;
    if (_10053)
    {
        _10059 = g_1.x < 1.0;
    }
    else
    {
        _10059 = _10053;
    }
    bool _10065;
    if (_10059)
    {
        _10065 = g_1.y > 0.0;
    }
    else
    {
        _10065 = _10059;
    }
    bool on = _10065;
    if (h < 0.0)
    {
        float2 d2 = float2(fast::max(fast::max(-g_1.x, g_1.x - 1.0), 0.0), fast::max(-g_1.y, 0.0));
        float e2 = length(d2);
        float param_15 = 0.0;
        float param_16 = 0.100000001490116119384765625;
        float param_17 = e2;
        float param_18 = 0.006000000052154064178466796875;
        return mix(bg, (pal(param_15, F) * 0.0500000007450580596923828125) + (hot(param_16, F) * (((0.1599999964237213134765625 * exp((-e2) * 7.0)) * (1.0 + (2.0 * F.band.x))) + (0.5 * glow(param_17, param_18)))), float3(exp(((-t) * t) * 0.119999997317790985107421875)));
    }
    float param_19 = 0.100000001490116119384765625 + (h * 0.550000011920928955078125);
    float param_20 = dot(n, float3(0.40824830532073974609375, 0.8164966106414794921875, -0.40824830532073974609375));
    float3 c = pal(param_19, F) * (0.100000001490116119384765625 + (0.550000011920928955078125 * sat(param_20)));
    if (on)
    {
        float param_21 = 0.0 + (h * 0.699999988079071044921875);
        c += ((hot(param_21, F) * gl) * (0.3499999940395355224609375 + (2.599999904632568359375 * h)));
    }
    if (g_1.y < 0.006000000052154064178466796875)
    {
        float param_22 = 0.36000001430511474609375;
        c = (pal(param_22, F) * 0.100000001490116119384765625) * (0.4000000059604644775390625 + h);
    }
    else
    {
        c += (((float3(1.2999999523162841796875) * exp((-g_1.y) * 60.0)) * float(on)) * (0.300000011920928955078125 + h));
    }
    return mix(bg, c, float3(exp(((-t) * t) * 0.100000001490116119384765625)));
}

static inline __attribute__((always_inline))
float3 nebula(thread const float2& p, constant Frame& F, thread float4& gl_FragCoord)
{
    float3 ro = float3(0.300000011920928955078125 * sin(F.flow.x * 0.20000000298023223876953125), 0.20000000298023223876953125 * cos(F.flow.x * 0.17000000178813934326171875), F.flow.x * 0.449999988079071044921875);
    float param = F.flow.w * 0.20000000298023223876953125;
    float3 rd = fast::normalize(float3(rot(param) * p, 1.35000002384185791015625));
    float3 c = float3(0.0);
    float T = 1.0;
    int N = int(20.0 + (18.0 * F.show.w));
    float dt = 3.599999904632568359375 / float(N);
    float2 param_1 = gl_FragCoord.xy + float2(fract(F.clock.x) * 61.0);
    float t = 0.25 + (dt * h21(param_1));
    for (int i = 0; i < N; i++)
    {
        float3 x = ro + (rd * t);
        float3 param_2 = x * 1.5;
        float3 param_3 = ((x * 3.2999999523162841796875) + float3(4.0)) + float3(F.flow.x * 0.100000001490116119384765625);
        float3 param_4 = (x * 7.099999904632568359375) - float3(F.flow.x * 0.119999997317790985107421875);
        float n = ((vnoise(param_2) * 0.550000011920928955078125) + (vnoise(param_3) * 0.2800000011920928955078125)) + ((vnoise(param_4) * 0.17000000178813934326171875) * (1.0 + F.band.z));
        float d = smoothstep(0.5 - (0.0500000007450580596923828125 * F.tone.x), 0.800000011920928955078125, n);
        if (d > 0.00200000009499490261077880859375)
        {
            float param_5 = 0.36000001430511474609375;
            float param_6 = 0.60000002384185791015625;
            float3 param_7 = (x * 0.89999997615814208984375) + float3(7.0);
            float param_8 = (vnoise(param_7) * 1.60000002384185791015625) - 0.300000011920928955078125;
            float3 k = mix(pal(param_5, F), hot(param_6, F), float3(sat(param_8)));
            float3 param_9 = (x + float3(0.119999997317790985107421875, 0.1599999964237213134765625, 0.100000001490116119384765625)) * 1.5;
            float lit = exp((-3.0) * smoothstep(0.4699999988079071044921875, 0.7799999713897705078125, vnoise(param_9)));
            float a = 1.0 - exp(((-d) * dt) * 7.0);
            c += (((k * (T * a)) * (0.0500000007450580596923828125 + ((0.85000002384185791015625 * lit) * lit))) * (1.0 + (0.300000011920928955078125 * F.tone.z)));
            T *= (1.0 - a);
            if (T < 0.02999999932944774627685546875)
            {
                break;
            }
        }
        t += dt;
    }
    float2 param_10 = p + float2(F.flow.x * 0.00999999977648258209228515625);
    float param_11 = 18.0;
    float param_12 = 0.20000000298023223876953125;
    float param_13 = 0.0199999995529651641845703125;
    c += ((float3(stars(param_10, param_11, param_12, F) * 1.39999997615814208984375) + (pal(param_13, F) * 0.119999997317790985107421875)) * T);
    float r = length(p - float2(0.25 * sin(F.flow.x * 0.20000000298023223876953125), 0.119999997317790985107421875));
    float param_14 = r;
    float param_15 = 0.017999999225139617919921875;
    float param_16 = 0.5;
    return (c + ((float3(1.2999999523162841796875, 1.10000002384185791015625, 0.89999997615814208984375) * glow(param_14, param_15)) * (0.800000011920928955078125 + (2.5 * F.hit.x)))) + (((hot(param_16, F) * exp((-r) * 3.7999999523162841796875)) * 0.1599999964237213134765625) * (1.0 + F.hit.x));
}

static inline __attribute__((always_inline))
float3 copper(thread const float2& p, constant Frame& F, texture2d<uint> uText, sampler uTextSmplr, thread float& PX)
{
    float y = ((floor(((p.y * 0.5) + 0.5) * 200.0) / 200.0) * 2.0) - 1.0;
    float param = 0.0500000007450580596923828125;
    float3 c = mix(float3(0.0199999995529651641845703125, 0.00999999977648258209228515625, 0.07999999821186065673828125), pal(param, F) * 0.5, float3(0.5 + (0.5 * sin((y * 3.0) + F.clock.x))));
    float zb = -2.0;
    for (int i = 0; i < 12; i++)
    {
        float f = float(i);
        float a = (F.flow.x * 0.89999997615814208984375) + (f * 0.4199999868869781494140625);
        float b = (0.62000000476837158203125 * sin(a)) * (0.800000011920928955078125 + (0.300000011920928955078125 * sin(F.flow.x * 0.23000000417232513427734375)));
        float z = cos(a);
        float h = 0.085000000894069671630859375 + (0.0199999995529651641845703125 * z);
        float d = ((y - b) - 0.119999997317790985107421875) / h;
        if ((abs(d) < 1.0) && (z > zb))
        {
            zb = z;
            float s = sqrt(1.0 - (d * d));
            int param_1 = i % 7;
            float param_2 = 0.36000001430511474609375 + (0.100000001490116119384765625 * sin(f));
            c = ((palL(param_1, param_2) * (0.0500000007450580596923828125 + (((0.7200000286102294921875 * s) * s) * s))) * (0.7200000286102294921875 + (0.3499999940395355224609375 * z))) + (((float3(1.2999999523162841796875) * pow(s, 24.0)) * 0.550000011920928955078125) * (1.0 + F.hit.x));
        }
    }
    float w = (0.100000001490116119384765625 * sin((p.x * 2.599999904632568359375) - (F.clock.x * 2.2999999523162841796875))) + (0.0500000007450580596923828125 * sin((p.x * 5.099999904632568359375) + (F.clock.x * 3.099999904632568359375)));
    float H = 0.300000011920928955078125;
    float adv = (6.0 * H) / 7.0;
    int L = int(F.txt.x);
    float2 g = float2(mod((p.x + 1.7999999523162841796875) + (F.clock.x * 0.949999988079071044921875), float(L) * adv), (p.y - 0.0199999995529651641845703125) - w);
    float2 param_3 = g + float2(-0.017999999225139617919921875, 0.02199999988079071044921875);
    int param_4 = 0;
    int param_5 = 0;
    int param_6 = L;
    float param_7 = H;
    float param_8 = PX;
    float sh = textRow(param_3, param_4, param_5, param_6, param_7, param_8, uText, uTextSmplr);
    c *= (1.0 - (0.800000011920928955078125 * sh));
    float2 param_9 = g;
    int param_10 = 0;
    int param_11 = 0;
    int param_12 = L;
    float param_13 = H;
    float param_14 = PX;
    float t = textRow(param_9, param_10, param_11, param_12, param_13, param_14, uText, uTextSmplr);
    float l = (floor(g.y * 60.0) / 60.0) / H;
    c = mix(c, mix(float3(0.1500000059604644775390625, 0.3499999940395355224609375, 1.0), float3(1.39999997615814208984375, 1.35000002384185791015625, 1.0), float3(smoothstep(-0.5, 0.449999988079071044921875, l))) + ((float3(1.0) * exp(-pow(l * 9.0, 2.0))) * 0.60000002384185791015625), float3(t));
    float bd = step(0.8849999904632568359375, abs(p.y));
    float param_15 = (y * 1.7999999523162841796875) + (F.clock.x * 0.60000002384185791015625);
    float3 rb = (rainbow(param_15) * 0.449999988079071044921875) * (0.5 + (0.5 * F.clock.y));
    return mix(c, rb, float3(bd));
}

static inline __attribute__((always_inline))
float3 twister(thread const float2& p, constant Frame& F)
{
    float param = 0.0;
    float param_1 = 0.100000001490116119384765625;
    float3 c = ((pal(param, F) * 0.3499999940395355224609375) * (1.2999999523162841796875 - (abs(p.x) * 0.5))) + (hot(param_1, F) * 0.100000001490116119384765625);
    float param_2 = 0.4000000059604644775390625;
    float2 bq = (rot(param_2) * p) * 4.0;
    bq.x += (F.flow.x * 0.5);
    float param_3 = 0.0500000007450580596923828125;
    c += ((pal(param_3, F) * 0.1599999964237213134765625) * smoothstep(-0.100000001490116119384765625, 0.100000001490116119384765625, sin(bq.x * 3.1415927410125732421875)));
    for (int j = 0; j < 3; j++)
    {
        float o = (float(j) - 1.0) * 1.12000000476837158203125;
        float sc = (j == 1) ? 1.0 : 0.62000000476837158203125;
        float x = ((p.x - o) - (0.100000001490116119384765625 * sin(((p.y * 1.5) + F.flow.x) + float(j)))) / sc;
        float a = ((1.89999997615814208984375 * sin(((p.y * 1.10000002384185791015625) + (F.flow.x * 0.60000002384185791015625)) + (float(j) * 1.2999999523162841796875))) + ((F.flow.x * 0.89999997615814208984375) * ((j == 1) ? 1.0 : (-1.0)))) + (F.flow.z * 0.60000002384185791015625);
        float R = 0.4000000059604644775390625 * (1.0 + (0.119999997317790985107421875 * F.hit.x));
        if (abs(x) < (R * 1.5))
        {
            c *= mix(0.3499999940395355224609375, 1.0, smoothstep(R * 0.75, R * 1.5, abs(x)));
        }
        for (int i = 0; i < 4; i++)
        {
            float u = a + ((float(i) * 3.1415927410125732421875) * 0.5);
            float x0 = sin(u) * R;
            float x1 = sin(u + 1.57079637050628662109375) * R;
            if (x1 <= x0)
            {
                continue;
            }
            if ((x >= x0) && (x < x1))
            {
                float f = (x - x0) / (x1 - x0);
                float w = (x1 - x0) / R;
                float2 g = float2(f * 3.0, ((p.y * 4.5) / sc) + (F.flow.x * 0.800000011920928955078125));
                float ch = mod(floor(g.x) + floor(g.y), 2.0);
                float param_4 = 0.300000011920928955078125 + (0.119999997317790985107421875 * float(i));
                float3 k = pal(param_4, F) * (0.3499999940395355224609375 + (0.75 * ch));
                k *= (0.180000007152557373046875 + ((0.85000002384185791015625 * w) * 0.75));
                float e = fast::min(f, 1.0 - f) * w;
                float param_5 = 0.5;
                k += ((hot(param_5, F) * smoothstep(0.0500000007450580596923828125, 0.0, e)) * (0.89999997615814208984375 + (1.60000002384185791015625 * F.hit.x)));
                float param_6 = w * 0.7200000286102294921875;
                k += ((float3(1.2999999523162841796875) * pow(sat(param_6), 18.0)) * 0.3499999940395355224609375);
                c = k * ((j == 1) ? 1.0 : 0.550000011920928955078125);
            }
        }
    }
    return c;
}

static inline __attribute__((always_inline))
float3 blackhole(thread const float2& p, constant Frame& F)
{
    float el = 0.1599999964237213134765625 + (0.100000001490116119384765625 * sin(F.flow.x * 0.100000001490116119384765625));
    float3 ro = float3(sin(F.flow.w * 0.20000000298023223876953125) * cos(el), sin(el), cos(F.flow.w * 0.20000000298023223876953125) * cos(el)) * 6.599999904632568359375;
    float param = 0.2199999988079071044921875;
    float3 param_1 = ro;
    float3 param_2 = float3(0.0);
    float2 param_3 = rot(param) * p;
    float param_4 = 1.75;
    float3 param_5;
    look3(param_1, param_2, param_3, param_4, param_5, F);
    float3 rd = param_5;
    float3 x = ro;
    float3 v = rd;
    float3 c = float3(0.0);
    float T = 1.0;
    float3 hh = cross(x, v);
    float h2 = dot(hh, hh);
    bool in0 = false;
    int N = int(70.0 + (60.0 * F.show.w));
    for (int i = 0; i < N; i++)
    {
        float r2 = dot(x, x);
        float r = sqrt(r2);
        if (r < 1.0)
        {
            in0 = true;
            break;
        }
        bool _11229 = r > 9.0;
        bool _11236;
        if (_11229)
        {
            _11236 = dot(x, v) > 0.0;
        }
        else
        {
            _11236 = _11229;
        }
        if (_11236)
        {
            break;
        }
        float dt = fast::clamp(0.1599999964237213134765625 * (r - 0.75), 0.0350000001490116119384765625, 0.550000011920928955078125);
        float3 a = (x * ((-1.5) * h2)) / float3((r2 * r2) * r);
        float3 y = (x + (v * dt)) + (((a * 0.5) * dt) * dt);
        v += (a * dt);
        if ((x.y * y.y) < 0.0)
        {
            float k = x.y / (x.y - y.y);
            float3 q = mix(x, y, float3(k));
            float R = length(q.xz);
            if ((R > 2.2000000476837158203125) && (R < 5.599999904632568359375))
            {
                float w = pow(R, -1.5);
                float an = precise::atan2(q.z, q.x) + ((F.flow.x * 3.2000000476837158203125) * w);
                float2 param_6 = float2(R * 3.400000095367431640625, 0.0) + ((float2(cos(an), sin(an)) * R) * 1.2999999523162841796875);
                int param_7 = 4;
                float _11341 = fbm(param_6, param_7);
                float n = _11341;
                int param_8 = int((R - 2.2000000476837158203125) * 12.0);
                float _11361 = spec(param_8, F);
                float dn = (smoothstep(2.2000000476837158203125, 2.75, R) * smoothstep(5.599999904632568359375, 3.2999999523162841796875, R)) * ((0.0500000007450580596923828125 + (((2.0 * n) * n) * n)) + (0.300000011920928955078125 * _11361));
                float3 tg = fast::normalize(float3(-q.z, 0.0, q.x));
                float be = ((0.62000000476837158203125 * sqrt(1.0 / R)) * dot(tg, -fast::normalize(v))) * (-1.0);
                float dp = pow(1.0 / (1.0 - be), 3.2000000476837158203125);
                float param_9 = ((3.599999904632568359375 - R) * 0.75) + 0.1500000059604644775390625;
                float3 k3 = mix(float3(1.89999997615814208984375, 0.519999980926513671875, 0.119999997317790985107421875), float3(1.60000002384185791015625, 1.4500000476837158203125, 1.2999999523162841796875), float3(sat(param_9)));
                c += (((((k3 * T) * dn) * dp) * 0.949999988079071044921875) * (1.0 + (0.800000011920928955078125 * F.hit.x)));
                float param_10 = dn * 0.85000002384185791015625;
                T *= (1.0 - sat(param_10));
            }
        }
        x = y;
    }
    if (!in0)
    {
        float3 d = fast::normalize(v);
        float2 s = float2(precise::atan2(d.z, d.x) * 2.2000000476837158203125, asin(fast::clamp(d.y, -1.0, 1.0)) * 2.599999904632568359375);
        float2 param_11 = s;
        float param_12 = 9.0;
        float param_13 = 0.300000011920928955078125;
        float2 param_14 = s + float2(3.0);
        float param_15 = 19.0;
        float param_16 = 0.20000000298023223876953125;
        float param_17 = 0.37999999523162841796875;
        float2 param_18 = (s * 1.2999999523162841796875) + float2(2.0);
        int param_19 = 4;
        float _11470 = fbm(param_18, param_19);
        c += ((float3((stars(param_11, param_12, param_13, F) * 1.60000002384185791015625) + stars(param_14, param_15, param_16, F)) + ((pal(param_17, F) * 0.449999988079071044921875) * pow(_11470, 2.599999904632568359375))) * T);
    }
    return c;
}

static inline __attribute__((always_inline))
float3 cavern(thread const float2& p, constant Frame& F, thread float& matId)
{
    float z = F.flow.x * 1.25;
    float3 ro = float3(0.60000002384185791015625 * sin(z * 0.3499999940395355224609375), 0.449999988079071044921875 * cos(z * 0.2700000107288360595703125), z);
    float3 ta = float3(0.60000002384185791015625 * sin((z + 1.39999997615814208984375) * 0.3499999940395355224609375), 0.449999988079071044921875 * cos((z + 1.39999997615814208984375) * 0.2700000107288360595703125), z + 1.39999997615814208984375);
    float3 param = ro;
    float3 param_1 = ta;
    float2 param_2 = p;
    float param_3 = 1.14999997615814208984375;
    float3 param_4;
    look3(param, param_1, param_2, param_3, param_4, F);
    float3 rd = param_4;
    float t = 0.0199999995529651641845703125;
    float g = 0.0;
    bool hit = false;
    int N = int(50.0 + (40.0 * F.show.w));
    for (int i = 0; i < N; i++)
    {
        float3 param_5 = ro + (rd * t);
        float _11546 = map(param_5, F, matId);
        float d = _11546;
        g += (0.00999999977648258209228515625 / (0.02999999932944774627685546875 + abs(d)));
        if (d < ((0.00150000001303851604461669921875 * t) + 0.000600000028498470783233642578125))
        {
            hit = true;
            break;
        }
        t += d;
        if (t > 14.0)
        {
            break;
        }
    }
    float param_6 = 0.1500000059604644775390625;
    float3 fog = hot(param_6, F) * 0.14000000059604644775390625;
    float3 c = fog;
    if (hit)
    {
        float3 x = ro + (rd * t);
        float3 param_7 = x;
        float param_8 = 0.0030000000260770320892333984375;
        float3 _11591 = normal(param_7, param_8, F, matId);
        float3 n = _11591;
        float3 L = (ro + float3(0.0, 0.0, 2.599999904632568359375)) - x;
        float ll = length(L);
        L /= float3(ll);
        float param_9 = dot(n, L);
        float df = sat(param_9);
        float3 param_10 = x;
        float3 param_11 = n;
        float _11616 = ao(param_10, param_11, F, matId);
        float a = _11616;
        float3 param_12 = x * 2.0;
        float param_13 = (0.2199999988079071044921875 + (0.100000001490116119384765625 * sin(x.z * 0.5))) + (0.20000000298023223876953125 * vnoise(param_12));
        float3 al = pal(param_13, F);
        float param_14 = dot(reflect(rd, n), L);
        c = (((al * al) * (0.07999999821186065673828125 + ((1.7000000476837158203125 * df) / (1.0 + ((0.3499999940395355224609375 * ll) * ll))))) * a) + (((float3(1.2999999523162841796875, 1.2000000476837158203125, 1.10000002384185791015625) * pow(sat(param_14), 28.0)) * 0.89999997615814208984375) * a);
        float v = abs(fract((x.z * 0.25) - (F.flow.z * 1.2000000476837158203125)) - 0.5);
        float param_15 = 0.699999988079071044921875;
        c += ((hot(param_15, F) * exp(((-v) * v) * 900.0)) * (1.0 + (4.0 * F.hit.x)));
        float3 param_16 = x * 3.2000000476837158203125;
        float vein = pow(1.0 - abs((2.0 * vnoise(param_16)) - 1.0), 14.0);
        float param_17 = 0.3499999940395355224609375;
        c += ((hot(param_17, F) * vein) * (0.5 + (2.5 * F.band.x)));
    }
    float param_18 = 0.20000000298023223876953125;
    return mix(fog, c, float3(exp((-t) * 0.23999999463558197021484375))) + (((hot(param_18, F) * g) * 0.04500000178813934326171875) * (1.0 + F.hit.x));
}

static inline __attribute__((always_inline))
float3 dusk(thread const float3& d, thread const float3& S, constant Frame& F)
{
    float param = dot(d, S);
    float s = sat(param);
    float y = fast::max(d.y, 0.0);
    float3 c = mix(float3(0.9700000286102294921875, 0.296000003814697265625, 0.3422000110149383544921875), float3(0.0500000007450580596923828125, 0.0500000007450580596923828125, 0.2199999988079071044921875), float3(smoothstep(0.0, 0.4199999868869781494140625, y)));
    c = mix(c, float3(0.01200000010430812835693359375, 0.01400000043213367462158203125, 0.070000000298023223876953125), float3(smoothstep(0.300000011920928955078125, 0.89999997615814208984375, y)));
    c += (float3(2.400000095367431640625, 1.10000002384185791015625, 0.3499999940395355224609375) * (((pow(s, 1400.0) * 7.0) + (pow(s, 48.0) * 0.449999988079071044921875)) + (pow(s, 7.0) * 0.20000000298023223876953125)));
    float2 param_1 = ((d.xz / float2(y + 0.0900000035762786865234375)) * 0.550000011920928955078125) + float2(F.flow.x * 0.02999999932944774627685546875);
    int param_2 = 5;
    float _11852 = fbm(param_1, param_2);
    float cl = _11852;
    c = mix(c, mix(float3(0.89999997615814208984375, 0.0719999969005584716796875, 0.449999988079071044921875), float3(1.89999997615814208984375, 0.89999997615814208984375, 0.4000000059604644775390625), float3(pow(s, 6.0))), float3((smoothstep(0.4799999892711639404296875, 0.800000011920928955078125, cl) * smoothstep(0.00999999977648258209228515625, 0.119999997317790985107421875, y)) * 0.550000011920928955078125));
    return c;
}

static inline __attribute__((always_inline))
float sea(thread float2& p, thread const int& n, constant Frame& F)
{
    float h = 0.0;
    float a = 0.3400000035762786865234375;
    float f = 0.550000011920928955078125;
    float2 d = float2(1.0, 0.25);
    for (int i = 0; i < n; i++)
    {
        float x = (dot(p, d) * f) + (F.flow.x * (0.75 + (0.1599999964237213134765625 * float(i))));
        float w = exp(sin(x) - 1.0);
        h += (a * w);
        p -= ((((d * w) * cos(x)) * a) * 0.550000011920928955078125);
        float param = 1.89999997615814208984375;
        d = rot(param) * d;
        f *= 1.41999995708465576171875;
        a *= 0.699999988079071044921875;
    }
    return h * (1.0 + (0.3499999940395355224609375 * F.tone.x));
}

static inline __attribute__((always_inline))
float3 ocean(thread const float2& p, constant Frame& F)
{
    float3 ro = float3(F.flow.x * 0.5, 1.5499999523162841796875 + (0.1599999964237213134765625 * sin(F.flow.x * 0.60000002384185791015625)), F.flow.x * 0.89999997615814208984375);
    float3 rd = fast::normalize(float3(p.x, p.y - 0.100000001490116119384765625, 1.5499999523162841796875));
    float param = 0.0500000007450580596923828125 * sin(F.flow.x * 0.5);
    float3 _11901 = rd;
    float2 _11903 = _11901.xy * rot(param);
    rd.x = _11903.x;
    rd.y = _11903.y;
    float3 S = float3(0.09914971888065338134765625, 0.084277264773845672607421875, 0.991497218608856201171875);
    if (rd.y > (-0.0040000001899898052215576171875))
    {
        float3 param_1 = rd;
        float3 param_2 = S;
        float2 param_3 = p;
        float param_4 = 20.0;
        float param_5 = 0.119999997317790985107421875;
        return dusk(param_1, param_2, F) + float3(stars(param_3, param_4, param_5, F) * smoothstep(0.3499999940395355224609375, 0.89999997615814208984375, p.y));
    }
    float t = (1.25 - ro.y) / rd.y;
    for (int i = 0; i < 26; i++)
    {
        float3 x = ro + (rd * t);
        float2 param_6 = x.xz;
        int param_7 = 5;
        float _11964 = sea(param_6, param_7, F);
        float d = x.y - _11964;
        if ((d < (0.00200000009499490261077880859375 * t)) || (t > 70.0))
        {
            break;
        }
        t += ((d * 0.62000000476837158203125) / fast::max((-rd.y) + 0.3499999940395355224609375, 0.300000011920928955078125));
    }
    float3 x_1 = ro + (rd * t);
    float e = 0.006000000052154064178466796875 + (t * 0.0040000001899898052215576171875);
    int o = int(6.0 + (4.0 * F.show.w));
    float2 param_8 = x_1.xz;
    int param_9 = o;
    float _12010 = sea(param_8, param_9, F);
    float h = _12010;
    float2 param_10 = x_1.xz + float2(e, 0.0);
    int param_11 = o;
    float _12021 = sea(param_10, param_11, F);
    float2 param_12 = x_1.xz + float2(0.0, e);
    int param_13 = o;
    float _12033 = sea(param_12, param_13, F);
    float3 n = fast::normalize(float3(h - _12021, e, h - _12033));
    float param_14 = t * 0.01400000043213367462158203125;
    n = fast::normalize(mix(n, float3(0.0, 1.0, 0.0), float3(sat(param_14))));
    float3 r = reflect(rd, n);
    r.y = abs(r.y);
    float param_15 = dot(n, -rd);
    float fr = 0.02999999932944774627685546875 + (0.9700000286102294921875 * pow(1.0 - sat(param_15), 5.0));
    float param_16 = h * 1.39999997615814208984375;
    float3 param_17 = r;
    float3 param_18 = S;
    float3 c = mix(float3(0.0040000001899898052215576171875, 0.02999999932944774627685546875, 0.0599999986588954925537109375) + (float3(0.0040000001899898052215576171875, 0.039999999105930328369140625, 0.100000001490116119384765625) * sat(param_16)), dusk(param_17, param_18, F), float3(fr));
    float param_19 = (h * 1.5) - 0.3499999940395355224609375;
    c += ((float3(0.0, 0.7200000286102294921875, 0.87999999523162841796875) * pow(sat(param_19), 2.0)) * 0.20000000298023223876953125);
    float param_20 = dot(r, S);
    c += (((float3(2.599999904632568359375, 1.39999997615814208984375, 0.60000002384185791015625) * pow(sat(param_20), 220.0)) * 2.2000000476837158203125) * (1.0 + F.hit.x));
    float3 param_21 = fast::normalize(float3(rd.x, 0.0040000001899898052215576171875, rd.z));
    float3 param_22 = S;
    return mix(c, dusk(param_21, param_22, F), float3(1.0 - exp(((-t) * t) * 0.000899999984540045261383056640625)));
}

static inline __attribute__((always_inline))
float3 glenzBody(thread const float3& ro, thread const float3& rd, thread const float3& bg, thread const float& R, thread const float3& k1, thread const float3& k2, constant Frame& F)
{
    float t0 = -1000.0;
    float t1 = 1000.0;
    float s0 = -1000.0;
    float s1 = 1000.0;
    int f0 = 0;
    int f1 = 0;
    float g0 = 1.0;
    float g1 = 1.0;
    for (int i = 0; i < 10; i++)
    {
        float a = dot(_12163[i], rd);
        float b = dot(_12163[i], ro);
        float u = (((-R) * sign(a)) - b) / a;
        float v = ((R * sign(a)) - b) / a;
        if (u > t0)
        {
            s0 = t0;
            t0 = u;
            f0 = i;
            g0 = -sign(a);
        }
        else
        {
            if (u > s0)
            {
                s0 = u;
            }
        }
        if (v < t1)
        {
            s1 = t1;
            t1 = v;
            f1 = i;
            g1 = sign(a);
        }
        else
        {
            if (v < s1)
            {
                s1 = v;
            }
        }
    }
    if (t0 > t1)
    {
        return bg;
    }
    float3 L = float3(0.3980148732662200927734375, 0.696526050567626953125, 0.5970222949981689453125);
    float p0 = step(0.5, fract((float(f0) * 0.5) + ((g0 > 0.0) ? 0.5 : 0.0)));
    float p1 = step(0.5, fract((float(f1) * 0.5) + ((g1 > 0.0) ? 0.5 : 0.0)));
    float3 n0 = _12163[f0] * g0;
    float3 n1 = _12163[f1] * g1;
    float3 c = bg * 0.449999988079071044921875;
    c += (mix(k1, k2, float3(p1)) * (0.100000001490116119384765625 + (0.2199999988079071044921875 * abs(dot(n1, L)))));
    c = mix(c, mix(k1, k2, float3(p0)) * (0.119999997317790985107421875 + (0.60000002384185791015625 * abs(dot(n0, L)))), float3((p0 > 0.5) ? 0.550000011920928955078125 : 0.4199999868869781494140625));
    float param = dot(reflect(rd, n0), L);
    c += (float3(1.5) * pow(sat(param), 26.0));
    float e = t0 - s0;
    float e1 = s1 - t1;
    float param_1 = 0.5;
    c += ((hot(param_1, F) * ((smoothstep(0.0350000001490116119384765625, 0.0, e) * 1.2999999523162841796875) + (smoothstep(0.0350000001490116119384765625, 0.0, e1) * 0.4000000059604644775390625))) * (1.0 + (1.5 * F.hit.x)));
    return c;
}

static inline __attribute__((always_inline))
float3 glenz(thread const float2& p, constant Frame& F)
{
    float param = 0.0199999995529651641845703125;
    float3 c = (pal(param, F) * 0.449999988079071044921875) * (1.2000000476837158203125 - (length(p) * 0.5));
    float hz = -0.62000000476837158203125;
    if (p.y < hz)
    {
        float z = 0.5 / ((hz - p.y) + 0.0199999995529651641845703125);
        float2 g = float2(p.x * z, z + (F.flow.x * 0.60000002384185791015625));
        float k = mod(floor(g.x * 1.5) + floor(g.y * 1.5), 2.0);
        float param_1 = 0.0500000007450580596923828125;
        float param_2 = 0.3400000035762786865234375;
        c = mix(pal(param_1, F) * 0.20000000298023223876953125, pal(param_2, F) * 0.550000011920928955078125, float3(k)) * exp((-z) * 0.0900000035762786865234375);
    }
    float bob = abs(sin(F.flow.x * 1.14999997615814208984375));
    float y = (-0.1500000059604644775390625) + (0.519999980926513671875 * bob);
    float sq = 1.0 + (0.1599999964237213134765625 * smoothstep(0.25, 0.0, bob));
    float2 q = p - float2(0.75 * sin(F.flow.x * 0.310000002384185791015625), y);
    if (p.y < hz)
    {
        c *= (1.0 - ((0.64999997615814208984375 * exp((-pow((p.x - (0.75 * sin(F.flow.x * 0.310000002384185791015625))) * 2.400000095367431640625, 2.0)) - pow((p.y + 0.7599999904632568359375) * 9.0, 2.0))) * (1.2000000476837158203125 - bob)));
    }
    q *= float2(1.0 / sq, sq);
    float param_3 = F.flow.x * 0.699999988079071044921875;
    float2x2 A = rot(param_3);
    float param_4 = F.flow.x * 0.5299999713897705078125;
    float2x2 B = rot(param_4);
    float2 _12496;
    float3 _12596;
    for (int i = 0; i < 2; i++)
    {
        if (i == 0)
        {
            _12496 = p - float2(1.14999997615814208984375 * cos(F.flow.x * 0.4000000059604644775390625), 0.449999988079071044921875 + (0.20000000298023223876953125 * sin(F.flow.x * 0.699999988079071044921875)));
        }
        else
        {
            _12496 = q;
        }
        float2 qq = _12496;
        float3 ro = float3(0.0, 0.0, 3.599999904632568359375);
        float3 rd = fast::normalize(float3(qq, -1.89999997615814208984375));
        if (i == 0)
        {
            float3 _12530 = ro;
            float2 _12532 = _12530.xz * B;
            ro.x = _12532.x;
            ro.z = _12532.y;
            float3 _12538 = ro;
            float2 _12540 = _12538.yz * A;
            ro.y = _12540.x;
            ro.z = _12540.y;
            float3 _12546 = rd;
            float2 _12548 = _12546.xz * B;
            rd.x = _12548.x;
            rd.z = _12548.y;
            float3 _12554 = rd;
            float2 _12556 = _12554.yz * A;
            rd.y = _12556.x;
            rd.z = _12556.y;
        }
        else
        {
            float3 _12563 = ro;
            float2 _12565 = _12563.xz * A;
            ro.x = _12565.x;
            ro.z = _12565.y;
            float3 _12571 = ro;
            float2 _12573 = _12571.yz * B;
            ro.y = _12573.x;
            ro.z = _12573.y;
            float3 _12579 = rd;
            float2 _12581 = _12579.xz * A;
            rd.x = _12581.x;
            rd.z = _12581.y;
            float3 _12587 = rd;
            float2 _12589 = _12587.yz * B;
            rd.y = _12589.x;
            rd.z = _12589.y;
        }
        if (i == 0)
        {
            float param_5 = 0.75;
            float3 param_6 = ro;
            float3 param_7 = rd;
            float3 param_8 = c;
            float param_9 = 0.3400000035762786865234375;
            float3 param_10 = hot(param_5, F);
            float3 param_11 = float3(0.75, 0.800000011920928955078125, 0.949999988079071044921875);
            _12596 = glenzBody(param_6, param_7, param_8, param_9, param_10, param_11, F);
        }
        else
        {
            float3 param_12 = ro;
            float3 param_13 = rd;
            float3 param_14 = c;
            float param_15 = 0.920000016689300537109375 + (0.0599999986588954925537109375 * F.hit.x);
            float3 param_16 = float3(1.10000002384185791015625, 0.087999999523162841796875, 0.550000011920928955078125);
            float3 param_17 = float3(0.85000002384185791015625, 0.85000002384185791015625, 0.949999988079071044921875);
            _12596 = glenzBody(param_12, param_13, param_14, param_15, param_16, param_17, F);
        }
        c = _12596;
    }
    return c;
}

fragment scene_fs_out scene_fs(scene_fs_in in [[stage_in]], constant Frame& F [[buffer(0)]], texture2d<uint> uText [[texture(1)]], texture2d_array<float> uLogo [[texture(2)]], texture2d<float> uHist [[texture(3)]], sampler uTextSmplr [[sampler(1)]], sampler uLogoSmplr [[sampler(2)]], sampler uHistSmplr [[sampler(3)]], float4 gl_FragCoord [[position]])
{
    scene_fs_out out = {};
    float2 p = ((in.uv * 2.0) - float2(1.0)) * float2(F.res.x / F.res.y, 1.0);
    float PX = 2.0 / F.res.y;
    float3 c = float3(0.0);
    float matId;
    switch (kScene)
    {
        case 0:
        {
            float2 param = p;
            c = plasma(param, F, uText, uTextSmplr, uLogo, uLogoSmplr, PX);
            break;
        }
        case 1:
        {
            float2 param_1 = p;
            c = tunnel(param_1, F, PX);
            break;
        }
        case 2:
        {
            float2 param_2 = p;
            float3 _12701 = balls(param_2, F, matId);
            c = _12701;
            break;
        }
        case 3:
        {
            float2 param_3 = p;
            c = voxel(param_3, F, PX);
            break;
        }
        case 4:
        {
            float2 param_4 = p;
            c = particles(param_4, F);
            break;
        }
        case 5:
        {
            float2 param_5 = p;
            float3 _12713 = fractal(param_5, F, matId);
            c = _12713;
            break;
        }
        case 6:
        {
            float2 param_6 = p;
            float3 _12717 = gridScene(param_6, F, PX);
            c = _12717;
            break;
        }
        case 7:
        {
            float2 param_7 = p;
            float3 _12721 = rings(param_7, F, matId);
            c = _12721;
            break;
        }
        case 8:
        {
            float2 param_8 = p;
            float3 _12725 = kaleido(param_8, F);
            c = _12725;
            break;
        }
        case 9:
        {
            float2 param_9 = p;
            c = rotozoom(param_9, F, PX);
            break;
        }
        case 10:
        {
            float2 param_10 = p;
            c = fire(param_10, F);
            break;
        }
        case 11:
        {
            float2 param_11 = p;
            c = interference(param_11, F, PX);
            break;
        }
        case 12:
        {
            float2 param_12 = p;
            c = vectorStorm(param_12, F);
            break;
        }
        case 13:
        {
            float2 param_13 = p;
            c = credits(param_13, F, uText, uTextSmplr, PX);
            break;
        }
        case 14:
        {
            float2 param_14 = p;
            c = finale(param_14, F, uText, uTextSmplr, PX);
            break;
        }
        case 15:
        {
            float2 param_15 = p;
            c = starfield(param_15, F);
            break;
        }
        case 16:
        {
            float2 param_16 = p;
            c = fluid(param_16, F);
            break;
        }
        case 17:
        {
            float2 param_17 = p;
            float3 _12761 = icosa(param_17, F, matId);
            c = _12761;
            break;
        }
        case 18:
        {
            float2 param_18 = p;
            c = warpScene(param_18, F);
            break;
        }
        case 19:
        {
            float2 param_19 = p;
            c = prism(param_19, F);
            break;
        }
        case 20:
        {
            float2 param_20 = p;
            c = lissajous(param_20, F);
            break;
        }
        case 21:
        {
            float2 param_21 = p;
            c = orbits(param_21, F, PX);
            break;
        }
        case 22:
        {
            float2 param_22 = p;
            c = datastream(param_22, F, uText, uTextSmplr, PX);
            break;
        }
        case 23:
        {
            float2 param_23 = p;
            float3 _12785 = quantum(param_23, F, matId);
            c = _12785;
            break;
        }
        case 24:
        {
            float2 param_24 = p;
            c = mirrorBall(param_24, F, PX);
            break;
        }
        case 25:
        {
            float2 param_25 = p;
            c = galaxy(param_25, F);
            break;
        }
        case 26:
        {
            float2 param_26 = p;
            c = fireworks(param_26, F, PX);
            break;
        }
        case 27:
        {
            float2 param_27 = p;
            c = waveform(param_27, F, PX);
            break;
        }
        case 28:
        {
            float2 param_28 = p;
            c = spectrum3d(param_28, F, PX, uHist, uHistSmplr);
            break;
        }
        case 29:
        {
            float2 param_29 = p;
            c = nebula(param_29, F, gl_FragCoord);
            break;
        }
        case 30:
        {
            float2 param_30 = p;
            c = copper(param_30, F, uText, uTextSmplr, PX);
            break;
        }
        case 31:
        {
            float2 param_31 = p;
            c = twister(param_31, F);
            break;
        }
        case 32:
        {
            float2 param_32 = p;
            c = blackhole(param_32, F);
            break;
        }
        case 33:
        {
            float2 param_33 = p;
            float3 _12825 = cavern(param_33, F, matId);
            c = _12825;
            break;
        }
        case 34:
        {
            float2 param_34 = p;
            c = ocean(param_34, F);
            break;
        }
        case 35:
        {
            float2 param_35 = p;
            c = glenz(param_35, F);
            break;
        }
    }
    out.fragColor = float4(fast::clamp(c, float3(0.0), float3(48.0)), 1.0);
    return out;
}

