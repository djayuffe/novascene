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
    float4 menu;
    float4 deck;
    float4 spec[16];
    float4 wave[32];
};

constant int kScene_tmp [[function_constant(0)]];
constant int kScene = is_function_constant_defined(kScene_tmp) ? kScene_tmp : 0;
constant bool _1988 = (kScene == 2);
constant bool _2095 = (kScene == 5);
constant bool _2108 = (kScene == 7);
constant bool _2225 = (kScene == 17);
constant bool _2436 = (kScene == 23);
constant bool _2513 = (kScene == 33);
constant bool _2787 = (kScene == 2);
constant bool _2794 = (kScene == 7);
constant bool _2843 = (kScene == 2);
constant bool _2844 = (kScene == 7);
constant bool _2845 = (_2843 || _2844);
constant bool _2918 = (kScene == 7);
constant bool _2920 = (kScene == 2);
constant bool _3081 = (kScene == 17);
constant float _3082 = _3081 ? 0.3499999940395355224609375 : 0.550000011920928955078125;
constant bool _3101 = (kScene == 7);
constant bool _3102 = (kScene == 17);
constant bool _3103 = (_3101 || _3102);
constant bool _3129 = (kScene == 17);
constant bool _5214 = (kScene == 5);
constant bool3 _5215 = bool3(_5214, _5214, _5214);
constant float3 _5216 = float3(_5215.x ? float3(1.0, 0.7200000286102294921875, 0.2199999988079071044921875).x : float3(1.0, 0.60000002384185791015625, 0.1599999964237213134765625).x, _5215.y ? float3(1.0, 0.7200000286102294921875, 0.2199999988079071044921875).y : float3(1.0, 0.60000002384185791015625, 0.1599999964237213134765625).y, _5215.z ? float3(1.0, 0.7200000286102294921875, 0.2199999988079071044921875).z : float3(1.0, 0.60000002384185791015625, 0.1599999964237213134765625).z);

constant spvUnsafeArray<float3, 8> _898 = spvUnsafeArray<float3, 8>({ float3(0.100000001490116119384765625, 0.0199999995529651641845703125, 0.3499999940395355224609375), float3(0.00999999977648258209228515625, 0.0500000007450580596923828125, 0.2199999988079071044921875), float3(0.180000007152557373046875, 0.00999999977648258209228515625, 0.0199999995529651641845703125), float3(0.0199999995529651641845703125, 0.100000001490116119384765625, 0.20000000298023223876953125), float3(0.119999997317790985107421875, 0.0199999995529651641845703125, 0.2800000011920928955078125), float3(0.00999999977648258209228515625, 0.100000001490116119384765625, 0.119999997317790985107421875), float3(0.100000001490116119384765625, 0.02999999932944774627685546875, 0.14000000059604644775390625), float3(0.02999999932944774627685546875, 0.039999999105930328369140625, 0.1599999964237213134765625) });
constant spvUnsafeArray<float3, 8> _920 = spvUnsafeArray<float3, 8>({ float3(1.0, 0.07999999821186065673828125, 0.5), float3(0.039999999105930328369140625, 0.4000000059604644775390625, 1.0), float3(1.0, 0.14000000059604644775390625, 0.0199999995529651641845703125), float3(0.039999999105930328369140625, 0.89999997615814208984375, 0.519999980926513671875), float3(0.519999980926513671875, 0.119999997317790985107421875, 1.0), float3(0.449999988079071044921875, 1.0, 0.100000001490116119384765625), float3(1.0, 0.2800000011920928955078125, 0.4000000059604644775390625), float3(0.949999988079071044921875, 0.20000000298023223876953125, 0.800000011920928955078125) });
constant spvUnsafeArray<float3, 8> _943 = spvUnsafeArray<float3, 8>({ float3(1.0, 0.60000002384185791015625, 0.1599999964237213134765625), float3(0.5, 0.939999997615814208984375, 1.0), float3(1.0, 0.7200000286102294921875, 0.2199999988079071044921875), float3(0.4199999868869781494140625, 0.3400000035762786865234375, 1.0), float3(1.0, 0.699999988079071044921875, 0.2800000011920928955078125), float3(0.0, 0.7200000286102294921875, 0.87999999523162841796875), float3(0.5, 0.7799999713897705078125, 1.0), float3(0.1500000059604644775390625, 0.800000011920928955078125, 1.0) });
constant spvUnsafeArray<float3, 12> _6676 = spvUnsafeArray<float3, 12>({ float3(0.0, 0.52569997310638427734375, 0.85070002079010009765625), float3(0.0, -0.52569997310638427734375, 0.85070002079010009765625), float3(0.0, 0.52569997310638427734375, -0.85070002079010009765625), float3(0.0, -0.52569997310638427734375, -0.85070002079010009765625), float3(0.52569997310638427734375, 0.85070002079010009765625, 0.0), float3(-0.52569997310638427734375, 0.85070002079010009765625, 0.0), float3(0.52569997310638427734375, -0.85070002079010009765625, 0.0), float3(-0.52569997310638427734375, -0.85070002079010009765625, 0.0), float3(0.85070002079010009765625, 0.0, 0.52569997310638427734375), float3(0.85070002079010009765625, 0.0, -0.52569997310638427734375), float3(-0.85070002079010009765625, 0.0, 0.52569997310638427734375), float3(-0.85070002079010009765625, 0.0, -0.52569997310638427734375) });
constant spvUnsafeArray<float3, 10> _12613 = spvUnsafeArray<float3, 10>({ float3(0.57735002040863037109375), float3(-0.57735002040863037109375, 0.57735002040863037109375, 0.57735002040863037109375), float3(0.57735002040863037109375, -0.57735002040863037109375, 0.57735002040863037109375), float3(0.57735002040863037109375, 0.57735002040863037109375, -0.57735002040863037109375), float3(0.0, 0.35681998729705810546875, 0.9341700077056884765625), float3(0.0, -0.35681998729705810546875, 0.9341700077056884765625), float3(0.9341700077056884765625, 0.0, 0.35681998729705810546875), float3(0.9341700077056884765625, 0.0, -0.35681998729705810546875), float3(0.35681998729705810546875, 0.9341700077056884765625, 0.0), float3(-0.35681998729705810546875, 0.9341700077056884765625, 0.0) });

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
    float3 a = _898[l];
    float3 b = _920[l];
    float3 c = _943[l];
    float f = smoothstep(0.0, 1.0, fract(x));
    float3 _954;
    if (x < 1.0)
    {
        _954 = mix(a, b, float3(f));
    }
    else
    {
        float3 _965;
        if (x < 2.0)
        {
            _965 = mix(b, c, float3(f));
        }
        else
        {
            _965 = mix(c, a, float3(f));
        }
        _954 = _965;
    }
    return _954;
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
    return mix(_920[l], _943[l], float3(0.5 + (0.5 * sin(6.283185482025146484375 * t))));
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
    float3 _3186 = float3(u + float2(ca, 0.0), layer);
    float3 _3194 = float3(u, layer);
    float3 _3205 = float3(u - float2(ca, 0.0), layer);
    return float3(uLogo.sample(uLogoSmplr, _3186.xy, uint(round(_3186.z))).x, uLogo.sample(uLogoSmplr, _3194.xy, uint(round(_3194.z))).y, uLogo.sample(uLogoSmplr, _3205.xy, uint(round(_3205.z))).z);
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
    bool _1299 = c.x < 0;
    bool _1307;
    if (!_1299)
    {
        _1307 = c.x > 4;
    }
    else
    {
        _1307 = _1299;
    }
    bool _1314;
    if (!_1307)
    {
        _1314 = c.y < 0;
    }
    else
    {
        _1314 = _1307;
    }
    bool _1322;
    if (!_1314)
    {
        _1322 = c.y > 6;
    }
    else
    {
        _1322 = _1314;
    }
    if (_1322)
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
    bool _1342 = ch == 0;
    bool _1350;
    if (!_1342)
    {
        _1350 = q.x < (-1.0);
    }
    else
    {
        _1350 = _1342;
    }
    bool _1358;
    if (!_1350)
    {
        _1358 = q.x > 6.0;
    }
    else
    {
        _1358 = _1350;
    }
    bool _1365;
    if (!_1358)
    {
        _1365 = q.y < (-1.0);
    }
    else
    {
        _1365 = _1358;
    }
    bool _1372;
    if (!_1365)
    {
        _1372 = q.y > 8.0;
    }
    else
    {
        _1372 = _1365;
    }
    if (_1372)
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
    bool _1458 = (c < 0) || (c >= n);
    bool _1465;
    if (!_1458)
    {
        _1465 = q.y < (-1.0);
    }
    else
    {
        _1465 = _1458;
    }
    bool _1472;
    if (!_1465)
    {
        _1472 = q.y > 8.0;
    }
    else
    {
        _1472 = _1465;
    }
    if (_1472)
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
                        float _3495 = h11(param_2);
                        q.x += ((((_3495 - 0.5) * a) * 0.699999988079071044921875) * (1.0 - a));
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
        c = mix(c, (_898[look(param_17, F)] * 0.60000002384185791015625) * ex, float3(step(0.0500000007450580596923828125, ex) * hold));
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
float2 h22(thread const float2& p)
{
    float3 q = fract(p.xyx * float3(0.103100001811981201171875, 0.10300000011920928955078125, 0.097300000488758087158203125));
    q += float3(dot(q, q.yzx + float3(33.3300018310546875)));
    return fract((q.xx + q.yz) * q.zy);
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
    float _3825;
    if (id.x < 8.0)
    {
        _3825 = id.x;
    }
    else
    {
        _3825 = 15.0 - id.x;
    }
    float2 param_3 = id;
    int param_4 = (int(_3825) * 6) + int(h21(param_3) * 6.0);
    float _3845 = spec(param_4, F);
    float lv = _3845;
    float2 param_5 = id + float2(3.0);
    float lit = smoothstep(0.550000011920928955078125, 1.0, h21(param_5) + (lv * 0.89999997615814208984375));
    float2 sg = abs(fract(g * float2(3.0, 4.0)) - float2(0.5));
    float param_6 = 1.0 - (w * 4.0);
    float tread = 1.0 - ((0.550000011920928955078125 * smoothstep(0.36000001430511474609375, 0.439999997615814208984375, fast::max(sg.x, sg.y))) * sat(param_6));
    float2 param_7 = id;
    float param_8 = (id.y * 0.04500000178813934326171875) + (h21(param_7) * 0.20000000298023223876953125);
    float2 param_9 = id * 1.7000000476837158203125;
    float3 col = ((pal(param_8, F) * panel) * tread) * ((0.0500000007450580596923828125 + (0.119999997317790985107421875 * h21(param_9))) + ((1.89999997615814208984375 * lit) * lit));
    float ring = exp((-pow(fract(g.y * 0.125) - 0.5, 2.0)) * 240.0);
    float param_10 = 0.100000001490116119384765625;
    col += ((hot(param_10, F) * ring) * (1.2000000476837158203125 + (2.5 * F.hit.x)));
    float param_11 = 0.36000001430511474609375;
    col += (((pal(param_11, F) * (1.0 - panel)) * 0.100000001490116119384765625) * exp((-z) * 0.20000000298023223876953125));
    col *= ((exp((-z) * 0.12999999523162841796875) * smoothstep(0.0, 0.3499999940395355224609375, r + 0.0500000007450580596923828125)) * (1.0 - (0.62000000476837158203125 * smoothstep(0.449999988079071044921875, 1.5, r))));
    for (int i = 0; i < 3; i++)
    {
        float f_1 = float(i);
        float2 g2 = float2(a * (24.0 + (8.0 * f_1)), ((z * (0.800000011920928955078125 + (0.300000011920928955078125 * f_1))) + (F.flow.x * (5.0 + (2.0 * f_1)))) + (f_1 * 7.0));
        float2 i2 = floor(g2);
        float2 param_12 = float2(mod(i2.x, 24.0 + (8.0 * f_1)), i2.y) + float2(f_1 * 9.0);
        float2 h = h22(param_12);
        float2 d = ((fract(g2) - float2(0.20000000298023223876953125)) - (h * 0.60000002384185791015625)) * float2(1.0, 0.3499999940395355224609375);
        float param_13 = h.x;
        float param_14 = length(d);
        float param_15 = 0.0500000007450580596923828125;
        col += ((((((hot(param_13, F) * step(0.800000011920928955078125, h.y)) * glow(param_14, param_15)) * smoothstep(0.300000011920928955078125, 0.0500000007450580596923828125, length(d))) * exp((-z) * 0.100000001490116119384765625)) * smoothstep(0.0500000007450580596923828125, 0.300000011920928955078125, r)) * 1.2999999523162841796875);
    }
    float param_16 = 0.4000000059604644775390625;
    float param_17 = length(p - c);
    float param_18 = 0.100000001490116119384765625 + (0.0599999986588954925537109375 * F.hit.x);
    return col + ((hot(param_16, F) * glow(param_17, param_18)) * (1.0 + F.tone.z));
}

static inline __attribute__((always_inline))
void basis(thread const float3& ro, thread const float3& ta, thread float3& r, thread float3& u, thread float3& f)
{
    f = fast::normalize(ta - ro);
    r = fast::normalize(cross(f, float3(0.0, 1.0, 0.0)));
    u = cross(r, f);
}

static inline __attribute__((always_inline))
void look3(thread const float3& ro, thread const float3& ta, thread float2& p, thread const float& fl, thread float3& rd, constant Frame& F)
{
    float3 param = ro;
    float3 param_1 = ta;
    float3 param_2;
    float3 param_3;
    float3 param_4;
    basis(param, param_1, param_2, param_3, param_4);
    float3 r = param_2;
    float3 u = param_3;
    float3 f = param_4;
    float param_5 = F.camP.w;
    p = rot(param_5) * p;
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
    float _703 = h31(param);
    float3 param_1 = i + float3(1.0, 0.0, 0.0);
    float _708 = h31(param_1);
    float3 param_2 = i + float3(0.0, 1.0, 0.0);
    float _716 = h31(param_2);
    float3 param_3 = i + float3(1.0, 1.0, 0.0);
    float _721 = h31(param_3);
    float3 param_4 = i + float3(0.0, 0.0, 1.0);
    float _732 = h31(param_4);
    float3 param_5 = i + float3(1.0, 0.0, 1.0);
    float _737 = h31(param_5);
    float3 param_6 = i + float3(0.0, 1.0, 1.0);
    float _745 = h31(param_6);
    float3 param_7 = i + float3(1.0);
    float _750 = h31(param_7);
    return mix(mix(mix(_703, _708, f.x), mix(_716, _721, f.x), f.y), mix(mix(_732, _737, f.x), mix(_745, _750, f.x), f.y), f.z);
}

static inline __attribute__((always_inline))
float smin(thread const float& a, thread const float& b, thread const float& k)
{
    float h = fast::max(k - abs(a - b), 0.0) / k;
    return fast::min(a, b) - (((h * h) * k) * 0.25);
}

static inline __attribute__((always_inline))
float map(thread float3& p, constant Frame& F, thread float& matId)
{
    matId = 0.0;
    if (_1988)
    {
        float S = 9.9999997473787516355514526367188e-06;
        for (int i = 0; i < 8; i++)
        {
            float f = float(i);
            float3 c = p - ((float3(sin((F.flow.x * (0.5 + (f * 0.070000000298023223876953125))) + (f * 2.099999904632568359375)), 0.550000011920928955078125 * sin((F.flow.x * (0.430000007152557373046875 + (f * 0.0900000035762786865234375))) + (f * 1.2999999523162841796875)), cos((F.flow.x * (0.38999998569488525390625 + (f * 0.0500000007450580596923828125))) + (f * 2.7000000476837158203125))) * float3(1.35000002384185791015625, 1.0499999523162841796875, 1.14999997615814208984375)) * (1.0 + (0.25 * F.hit.x)));
            int param = i * 4;
            float _2062 = spec(param, F);
            float r = (0.3300000131130218505859375 + (0.07999999821186065673828125 * sin(f * 1.89999997615814208984375))) + (0.119999997317790985107421875 * _2062);
            S += ((r * r) / fast::max(dot(c, c), 9.9999997473787516355514526367188e-05));
        }
        float d = ((1.0 / sqrt(S)) - 1.0) * 0.3400000035762786865234375;
        float g = p.y + 1.4500000476837158203125;
        if (g < d)
        {
            matId = 1.0;
            d = g;
        }
        return d;
    }
    if (_2095)
    {
        float3 param_1 = p;
        float param_2;
        float _2103 = mapBulb(param_1, param_2, F);
        float tr = param_2;
        float d_1 = _2103;
        matId = tr;
        return d_1;
    }
    if (_2108)
    {
        float3 q = p;
        float param_3 = F.flow.w * 0.5;
        float3 _2118 = q;
        float2 _2120 = _2118.xz * rot(param_3);
        q.x = _2120.x;
        q.z = _2120.y;
        float d_2 = 1000.0;
        for (int i_1 = 0; i_1 < 4; i_1++)
        {
            float param_4 = (F.flow.x * 0.20999999344348907470703125) + 0.60000002384185791015625;
            float3 _2141 = q;
            float2 _2143 = _2141.xy * rot(param_4);
            q.x = _2143.x;
            q.y = _2143.y;
            float param_5 = 0.89999997615814208984375;
            float3 _2150 = q;
            float2 _2152 = _2150.yz * rot(param_5);
            q.y = _2152.x;
            q.z = _2152.y;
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
    if (_2225)
    {
        float3 q_1 = p;
        float param_6 = F.flow.x * 0.310000002384185791015625;
        float3 _2236 = q_1;
        float2 _2238 = _2236.xy * rot(param_6);
        q_1.x = _2238.x;
        q_1.y = _2238.y;
        float param_7 = F.flow.w;
        float3 _2247 = q_1;
        float2 _2249 = _2247.xz * rot(param_7);
        q_1.x = _2249.x;
        q_1.z = _2249.y;
        float3 param_8 = q_1;
        float param_9 = 0.87999999523162841796875 + (0.0500000007450580596923828125 * F.hit.x);
        float d_3 = ico(param_8, param_9);
        float3 param_10 = q_1;
        float param_11 = 0.800000011920928955078125;
        float cut = ico(param_10, param_11);
        d_3 = fast::max(d_3, (-cut) + 0.0);
        float e = 1000.0;
        float3 a_1 = abs(q_1);
        float3 n = float3(0.0, 0.3568221032619476318359375, 0.934172332286834716796875);
        float4 v = float4(dot(a_1, float3(0.57735002040863037109375)), dot(a_1, n), dot(a_1, n.yzx), dot(a_1, n.zxy));
        float m1 = fast::max(fast::max(v.x, v.y), fast::max(v.z, v.w));
        float _2311;
        if (v.x >= m1)
        {
            _2311 = -9.0;
        }
        else
        {
            _2311 = v.x;
        }
        float _2323;
        if (v.y >= m1)
        {
            _2323 = -9.0;
        }
        else
        {
            _2323 = v.y;
        }
        float _2334;
        if (v.z >= m1)
        {
            _2334 = -9.0;
        }
        else
        {
            _2334 = v.z;
        }
        float _2345;
        if (v.w >= m1)
        {
            _2345 = -9.0;
        }
        else
        {
            _2345 = v.w;
        }
        float4 w = float4(_2311, _2323, _2334, _2345);
        e = m1 - fast::max(fast::max(w.x, w.y), fast::max(w.z, w.w));
        float frame = fast::max(d_3, e - 0.085000000894069671630859375);
        float3 param_12 = q_1;
        float param_13 = (0.4199999868869781494140625 + (0.100000001490116119384765625 * F.hit.x)) + (0.119999997317790985107421875 * F.band.x);
        float core = ico(param_12, param_13);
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
    if (_2436)
    {
        float param_14 = F.flow.x * 0.17000000178813934326171875;
        float3 _2445 = p;
        float2 _2447 = _2445.xy * rot(param_14);
        p.x = _2447.x;
        p.y = _2447.y;
        float param_15 = F.flow.w * 0.699999988079071044921875;
        float3 _2457 = p;
        float2 _2459 = _2457.xz * rot(param_15);
        p.x = _2459.x;
        p.z = _2459.y;
        float a_3 = precise::atan2(p.z, p.x);
        float2 k_1 = float2(length(p.xz) - 1.0499999523162841796875, p.y);
        float param_16 = a_3 * 1.5;
        k_1 *= rot(param_16);
        k_1.x = abs(k_1.x) - 0.36000001430511474609375;
        return (((length(k_1) - 0.17499999701976776123046875) - (0.0040000001899898052215576171875 * sin((a_3 * 36.0) + (F.flow.z * 5.0)))) - (0.039999999105930328369140625 * F.tone.x)) * 0.62000000476837158203125;
    }
    if (_2513)
    {
        float3 param_17 = p;
        float param_18 = 1.5499999523162841796875;
        float param_19 = 0.2800000011920928955078125;
        float _2522 = gyroid(param_17, param_18, param_19);
        float d_4 = _2522;
        float3 param_20 = p * 5.0;
        d_4 += (0.070000000298023223876953125 * (vnoise(param_20) - 0.5));
        float2 path = p.xy - float2(0.60000002384185791015625 * sin(p.z * 0.3499999940395355224609375), 0.449999988079071044921875 * cos(p.z * 0.2700000107288360595703125));
        float param_21 = -d_4;
        float param_22 = length(path) - 0.800000011920928955078125;
        float param_23 = 0.449999988079071044921875;
        d_4 = -smin(param_21, param_22, param_23);
        return d_4 * 0.75;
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
        float _2631 = map(param, F, matId);
        float d = _2631;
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
    float _2573 = map(param, F, matId);
    float3 param_1 = p + (k.yyx * e);
    float _2584 = map(param_1, F, matId);
    float3 param_2 = p + (k.yxy * e);
    float _2596 = map(param_2, F, matId);
    float3 param_3 = p + (k.xxx * e);
    float _2608 = map(param_3, F, matId);
    return fast::normalize((((k.xyy * _2573) + (k.yyx * _2584)) + (k.yxy * _2596)) + (k.xxx * _2608));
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
        float _2722 = map(param, F, matId);
        o += ((h - _2722) * s);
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
        float _2674 = map(param, F, matId);
        float d = _2674;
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
float3 film(thread const float& c, thread const float& th)
{
    float q = sqrt(fast::max(1.0 - ((1.0 - (c * c)) / 1.89999997615814208984375), 0.0));
    return float3(0.5) + (cos((float3(1.0, 1.2200000286102294921875, 1.480000019073486328125) * ((6.283185482025146484375 * th) * q)) + float3(0.0, 0.4000000059604644775390625, 0.89999997615814208984375)) * 0.5);
}

static inline __attribute__((always_inline))
float3 solid(thread const float3& ro, thread const float3& rd, thread const float& mx, thread const float3& bg, thread float& metal, constant Frame& F, thread float& matId)
{
    float3 param = ro;
    float3 param_1 = rd;
    float param_2 = mx;
    int param_3 = int(56.0 + (50.0 * F.show.w));
    float _2754 = march(param, param_1, param_2, param_3, F, matId);
    float t = _2754;
    if (t < 0.0)
    {
        return bg;
    }
    float3 x = ro + (rd * t);
    float3 param_4 = x;
    float _2769 = map(param_4, F, matId);
    float m = matId;
    float3 param_5 = x;
    float param_6 = 0.00150000001303851604461669921875 + (0.00039999998989515006542205810546875 * t);
    float3 _2781 = normal(param_5, param_6, F, matId);
    float3 n = _2781;
    float3 L = float3(0.566314995288848876953125, 0.7550866603851318359375, -0.3303504288196563720703125);
    bool _2790 = _2787 && (m > 0.5);
    bool _2798;
    if (!_2790)
    {
        _2798 = _2794 && (m == 1.0);
    }
    else
    {
        _2798 = _2790;
    }
    if (_2798)
    {
        n = float3(0.0, 1.0, 0.0);
    }
    float3 r = reflect(rd, n);
    float param_7 = dot(n, -rd);
    float fr = pow(1.0 - sat(param_7), 5.0);
    float3 param_8 = x;
    float3 param_9 = n;
    float _2819 = ao(param_8, param_9, F, matId);
    float a = _2819;
    float param_10 = dot(n, L);
    float df = sat(param_10);
    if (df > 0.0)
    {
        float3 param_11 = x + (n * 0.00999999977648258209228515625);
        float3 param_12 = L;
        float param_13 = 5.0;
        float _2838 = shadow(param_11, param_12, param_13, F, matId);
        df *= _2838;
    }
    bool floorHit = _2845 && (m == 1.0);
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
    float3 _2905;
    if (floorHit)
    {
        float3 param_17 = r;
        _2905 = backdrop(param_17, F) * 1.39999997615814208984375;
    }
    else
    {
        float3 param_18 = r;
        _2905 = env(param_18, F);
    }
    float3 e = _2905;
    if ((floorHit || _2918) || _2920)
    {
        float3 param_19 = x + (n * 0.0199999995529651641845703125);
        float3 param_20 = r;
        float param_21 = 8.0;
        int param_22 = int(24.0 + (20.0 * F.show.w));
        float _2941 = march(param_19, param_20, param_21, param_22, F, matId);
        float t2 = _2941;
        if (t2 > 0.0)
        {
            float3 y = (x + (n * 0.0199999995529651641845703125)) + (r * t2);
            float3 param_23 = y;
            float _2957 = map(param_23, F, matId);
            float mm = matId;
            float3 _2963;
            if (mm == 1.0)
            {
                _2963 = float3(0.0, 1.0, 0.0);
            }
            else
            {
                float3 param_24 = y;
                float param_25 = 0.0040000001899898052215576171875;
                float3 _2970 = normal(param_24, param_25, F, matId);
                _2963 = _2970;
            }
            float3 n2 = _2963;
            float param_26 = ((0.3499999940395355224609375 + (n2.y * 0.119999997317790985107421875)) + (y.y * 0.1500000059604644775390625)) + (F.clock.x * 0.0199999995529651641845703125);
            float param_27 = dot(n2, L);
            float3 param_28 = reflect(r, n2);
            float param_29 = -dot(r, n2);
            float param_30 = sat(param_29);
            float param_31 = 1.60000002384185791015625;
            e = ((pal(param_26, F) * (0.25 + (0.89999997615814208984375 * sat(param_27)))) * 0.5) + ((env(param_28, F) * 0.550000011920928955078125) * mix(float3(1.0), film(param_30, param_31) * 1.5, float3(0.5)));
            if (mm == 2.0)
            {
                float param_32 = 0.699999988079071044921875;
                e = hot(param_32, F) * (2.0 + (3.0 * F.hit.x));
            }
        }
    }
    float3 c_1 = (((alb * (0.100000001490116119384765625 + (1.2000000476837158203125 * df))) * a) * (1.0 - metal)) + (((e * mix(alb * 1.14999997615814208984375, float3(1.0), float3(0.3499999940395355224609375 + (0.64999997615814208984375 * fr)))) * mix(0.0599999986588954925537109375 + (0.89999997615814208984375 * fr), 1.0, metal)) * mix(0.449999988079071044921875, 1.0, a));
    if (!floorHit)
    {
        float param_33 = dot(n, -rd);
        float param_34 = sat(param_33);
        float param_35 = 1.5 + (0.4000000059604644775390625 * sin((x.y * 2.0) + (F.flow.x * 0.5)));
        c_1 *= mix(float3(1.0), film(param_34, param_35) * 1.7000000476837158203125, float3(_3082));
    }
    float param_36 = dot(r, L);
    c_1 += (((float3(1.0, 0.959999978542327880859375, 0.89999997615814208984375) * pow(sat(param_36), 90.0)) * 3.0) * df);
    if (_3103 && (m == 2.0))
    {
        float param_37 = 0.60000002384185791015625 + (n.y * 0.100000001490116119384765625);
        float param_38 = dot(n, -rd);
        c_1 = hot(param_37, F) * ((1.2000000476837158203125 + (3.0 * F.hit.x)) + (0.60000002384185791015625 * pow(sat(param_38), 2.0)));
    }
    if (_3129 && (m == 3.0))
    {
        float param_39 = 0.100000001490116119384765625;
        c_1 += (hot(param_39, F) * 0.5);
    }
    float _3143;
    if (floorHit)
    {
        _3143 = exp(((-0.0500000007450580596923828125) * t) * t);
    }
    else
    {
        _3143 = exp(((-0.0040000001899898052215576171875) * t) * t);
    }
    return mix(bg, c_1, float3(_3143));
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
    float3 _5740 = solid(param_6, param_7, param_8, param_9, param_10, F, matId);
    return _5740;
}

static inline __attribute__((always_inline))
float towerH(thread const float2& i)
{
    float2 m = mod(i, float2(6.0, 7.0));
    bool _4080 = m.x < 2.0;
    bool _4087;
    if (!_4080)
    {
        _4087 = m.y < 1.0;
    }
    else
    {
        _4087 = _4080;
    }
    if (_4087)
    {
        return 0.0;
    }
    float2 param = (i * 1.7000000476837158203125) + float2(3.0);
    float h = h21(param);
    float2 param_1 = floor(i / float2(6.0, 7.0)) + float2(9.0);
    return (1.0 + (((6.5 * h) * h) * h)) + (2.2000000476837158203125 * step(0.7200000286102294921875, h21(param_1)));
}

static inline __attribute__((always_inline))
float city(thread const float3& ro, thread const float3& rd, thread const int& N, thread float3& n, thread float2& id, thread float& H)
{
    float2 i = floor(ro.xz);
    float2 s = sign(rd.xz);
    float2 dd = float2(1.0) / fast::max(abs(rd.xz), float2(9.9999997473787516355514526367188e-05));
    float2 sd = (((s * (i - ro.xz)) + (s * 0.5)) + float2(0.5)) * dd;
    float2 m = float2(0.0);
    float t = 0.0;
    n = float3(0.0, 1.0, 0.0);
    H = 0.0;
    id = i;
    for (int k = 0; k < N; k++)
    {
        float2 param = i;
        H = towerH(param);
        id = i;
        bool _4166 = k > 0;
        bool _4178;
        if (_4166)
        {
            _4178 = (ro.y + (rd.y * t)) < H;
        }
        else
        {
            _4178 = _4166;
        }
        if (_4178)
        {
            n = float3(m.x, 0.0, m.y);
            return t;
        }
        float tn = fast::min(sd.x, sd.y);
        bool _4196 = rd.y < 0.0;
        bool _4208;
        if (_4196)
        {
            _4208 = (ro.y + (rd.y * tn)) < H;
        }
        else
        {
            _4208 = _4196;
        }
        if (_4208)
        {
            n = float3(0.0, 1.0, 0.0);
            return (H - ro.y) / rd.y;
        }
        t = tn;
        if (sd.x < sd.y)
        {
            sd.x += dd.x;
            i.x += s.x;
            m = float2(-s.x, 0.0);
        }
        else
        {
            sd.y += dd.y;
            i.y += s.y;
            m = float2(0.0, -s.y);
        }
    }
    return -1.0;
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
float3 citySky(thread const float3& d)
{
    float y = d.y;
    float3 c = mix(float3(0.550000011920928955078125, 0.0439999997615814208984375, 0.2750000059604644775390625), float3(0.01200000010430812835693359375, 0.01200000010430812835693359375, 0.0599999986588954925537109375), float3(smoothstep(-0.0199999995529651641845703125, 0.449999988079071044921875, y))) + (float3(0.008000000379979610443115234375, 0.07999999821186065673828125, 0.20000000298023223876953125) * exp((-abs(y)) * 7.0));
    float m = length((d.xy / float2(fast::max(d.z, 0.0500000007450580596923828125))) - float2(0.0, 0.4199999868869781494140625));
    float2 param = (d.xy / float2(fast::max(d.z, 0.0500000007450580596923828125))) * 16.0;
    c += ((float3(1.08000004291534423828125, 0.839999973773956298828125, 0.5759999752044677734375) * ((smoothstep(0.20499999821186065673828125, 0.20000000298023223876953125, m) * (0.75 + (0.3499999940395355224609375 * _noise(param)))) + (0.25 * exp((-fast::max(m - 0.20000000298023223876953125, 0.0)) * 7.0)))) * step(0.0, d.z));
    return c;
}

static inline __attribute__((always_inline))
float specAt(thread float& x, constant Frame& F)
{
    x = fast::clamp(x, 0.0, 1.0) * 63.0;
    int i = int(x);
    int param = i;
    float _488 = spec(param, F);
    int param_1 = i + 1;
    float _493 = spec(param_1, F);
    return mix(_488, _493, fract(x));
}

static inline __attribute__((always_inline))
float3 cityLit(thread const float3& x, thread const float3& n, thread const float2& id, thread const float& H, thread const float& t, constant Frame& F, thread float& PX)
{
    float2 param = id + float2(41.0);
    float h = h21(param);
    float3 _4345;
    if (h < 0.3400000035762786865234375)
    {
        _4345 = float3(1.0, 0.07999999821186065673828125, 0.5);
    }
    else
    {
        _4345 = select(float3(0.1500000059604644775390625, 0.800000011920928955078125, 1.0), float3(0.039999999105930328369140625, 0.4000000059604644775390625, 1.0), bool3(h < 0.670000016689300537109375));
    }
    float3 neon = _4345;
    if (H <= 0.0)
    {
        float2 r = float2(mod(x.x, 6.0), x.z);
        float w = (t * PX) * 2.0;
        float3 c = float3(0.00999999977648258209228515625, 0.01200000010430812835693359375, 0.02199999988079071044921875);
        for (int k = 0; k < 4; k++)
        {
            float f = float(k);
            float dir = (k < 2) ? 1.0 : (-1.0);
            float z = ((r.y * 0.3499999940395355224609375) - ((dir * F.flow.x) * (1.5 + (0.3499999940395355224609375 * f)))) + (f * 0.37000000476837158203125);
            float d = length(float2((r.x - (0.3499999940395355224609375 + (0.430000007152557373046875 * f))) * 1.0, ((fract(z) - 0.5) / 0.3499999940395355224609375) * 0.3499999940395355224609375));
            float2 param_1 = float2(floor(z), f);
            float param_2 = d;
            float param_3 = 0.02999999932944774627685546875 + w;
            c += (((select(float3(1.89999997615814208984375, 1.7999999523162841796875, 1.5), float3(2.400000095367431640625, 0.180000007152557373046875, 0.100000001490116119384765625), bool3(k < 2)) * step(0.3499999940395355224609375, h21(param_1))) * glow(param_2, param_3)) * smoothstep(0.449999988079071044921875, 0.100000001490116119384765625, d));
        }
        return c + (((float3(0.5, 0.449999988079071044921875, 0.300000011920928955078125) * step(r.x, 2.0)) * smoothstep(0.0199999995529651641845703125 + w, 0.00999999977648258209228515625, abs(r.x - 1.0))) * step(0.5, fract(r.y)));
    }
    if (n.y > 0.5)
    {
        float2 e = abs(fract(x.xz) - float2(0.5));
        return ((neon * smoothstep(0.4600000083446502685546875 - (t * PX), 0.4900000095367431640625, fast::max(e.x, e.y))) * (1.2000000476837158203125 + (2.0 * F.hit.x))) + float3(0.00999999977648258209228515625);
    }
    float u = dot(x.xz, abs(n.zx));
    float2 g = float2(u * 5.0, x.y * 6.0);
    float2 f_1 = abs(fract(g) - float2(0.5));
    float param_4 = (t * PX) * 9.0;
    float far = sat(param_4);
    float2 param_5 = floor(g) + (id * 13.0);
    float q = h21(param_5);
    float on = step(0.519999980926513671875, q);
    float win = smoothstep(0.36000001430511474609375, 0.2800000011920928955078125, f_1.x) * smoothstep(0.37999999523162841796875, 0.300000011920928955078125, f_1.y);
    float3 wc = mix(float3(1.5, 0.949999988079071044921875, 0.449999988079071044921875), select(float3(1.10000002384185791015625, 1.2000000476837158203125, 1.39999997615814208984375), float3(0.064000003039836883544921875, 0.63999998569488525390625, 1.60000002384185791015625), bool3(q > 0.86000001430511474609375)), float3(step(0.7200000286102294921875, q)));
    float3 c_1 = (float3(0.01400000043213367462158203125, 0.01400000043213367462158203125, 0.02999999932944774627685546875) + (float3(0.0350000001490116119384765625, 0.002799999900162220001220703125, 0.01750000007450580596923828125) * exp((-x.y) * 0.5))) + ((wc * mix(on * win, 0.17000000178813934326171875, far)) * (0.449999988079071044921875 + (0.3499999940395355224609375 * h)));
    float ed = abs(fract(u) - 0.5);
    int param_6 = int(h * 50.0);
    float _4608 = spec(param_6, F);
    c_1 += (((neon * smoothstep(0.4699999988079071044921875 - (t * PX), 0.4900000095367431640625, ed)) * step(0.5, h)) * (0.800000011920928955078125 + (1.5 * _4608)));
    c_1 += (((neon * exp((-abs(x.y - H)) * 22.0)) * 1.60000002384185791015625) * (1.0 + F.hit.x));
    float param_7 = h * 0.800000011920928955078125;
    float _4639 = specAt(param_7, F);
    float eq = step(x.y / H, _4639);
    float2 param_8 = id + float2(77.0);
    c_1 += ((((neon * eq) * step(0.800000011920928955078125, h21(param_8))) * smoothstep(0.36000001430511474609375, 0.2800000011920928955078125, f_1.y)) * 0.89999997615814208984375);
    return c_1;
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
float3 voxel(thread const float2& p, constant Frame& F, thread float& PX)
{
    float3 ro = float3(1.0 + (0.3499999940395355224609375 * sin(F.flow.x * 0.310000002384185791015625)), 1.5499999523162841796875 + (0.75 * sin(F.flow.x * 0.17000000178813934326171875)), F.flow.x * 2.599999904632568359375);
    float3 rd = fast::normalize(float3(p.x, p.y + 0.100000001490116119384765625, 1.25));
    float param = 0.100000001490116119384765625 * sin(F.flow.x * 0.310000002384185791015625);
    float3 _4695 = rd;
    float2 _4697 = _4695.xy * rot(param);
    rd.x = _4697.x;
    rd.y = _4697.y;
    float param_1 = 0.070000000298023223876953125 * cos(F.flow.x * 0.23000000417232513427734375);
    float3 _4710 = rd;
    float2 _4712 = _4710.xz * rot(param_1);
    rd.x = _4712.x;
    rd.z = _4712.y;
    float3 param_2 = ro;
    float3 param_3 = rd;
    int param_4 = int(46.0 + (30.0 * F.show.w));
    float3 param_5;
    float2 param_6;
    float param_7;
    float _4736 = city(param_2, param_3, param_4, param_5, param_6, param_7);
    float3 n = param_5;
    float2 id = param_6;
    float H = param_7;
    float t = _4736;
    float3 param_8 = rd;
    float3 sky = citySky(param_8);
    if (t < 0.0)
    {
        return sky;
    }
    float3 x = ro + (rd * t);
    float3 param_9 = x;
    float3 param_10 = n;
    float2 param_11 = id;
    float param_12 = H;
    float param_13 = t;
    float3 c = cityLit(param_9, param_10, param_11, param_12, param_13, F, PX);
    if (H <= 0.0)
    {
        float2 param_14 = x.xz * 2.2999999523162841796875;
        int param_15 = 3;
        float _4779 = fbm(param_14, param_15);
        float rough = _4779;
        float2 param_16 = (x.xz * 7.0) + float2(F.flow.x);
        float2 param_17 = (x.xz * 7.0) + float2(31.0);
        float3 r = reflect(rd, fast::normalize(float3((_noise(param_16) - 0.5) * 0.0500000007450580596923828125, 1.0, (_noise(param_17) - 0.5) * 0.0500000007450580596923828125)));
        float3 param_18 = x + float3(0.0, 0.0030000000260770320892333984375, 0.0);
        float3 param_19 = r;
        int param_20 = int(18.0 + (18.0 * F.show.w));
        float3 param_21;
        float2 param_22;
        float param_23;
        float _4827 = city(param_18, param_19, param_20, param_21, param_22, param_23);
        float3 n2 = param_21;
        float2 i2 = param_22;
        float H2 = param_23;
        float t2 = _4827;
        float3 _4834;
        if (t2 < 0.0)
        {
            float3 param_24 = r;
            _4834 = citySky(param_24);
        }
        else
        {
            float3 param_25 = float3(r.x, 0.0199999995529651641845703125, r.z);
            float3 param_26 = x + (r * t2);
            float3 param_27 = n2;
            float2 param_28 = i2;
            float param_29 = H2;
            float param_30 = t + t2;
            _4834 = mix(citySky(param_25), cityLit(param_26, param_27, param_28, param_29, param_30, F, PX), float3(exp((-t2) * 0.0500000007450580596923828125)));
        }
        float3 e = _4834;
        float param_31 = -rd.y;
        c += ((e * (0.2199999988079071044921875 + (0.75 * pow(1.0 - sat(param_31), 4.0)))) * smoothstep(0.25, 0.60000002384185791015625, rough + 0.180000007152557373046875));
    }
    float3 param_32 = fast::normalize(float3(rd.x, fast::max(rd.y, 0.0199999995529651641845703125), rd.z));
    return mix(citySky(param_32), c, float3(exp(((-t) * t) * 0.001599999959580600261688232421875)));
}

static inline __attribute__((always_inline))
float3 bodyRay(thread const float2& p, constant Frame& F)
{
    return fast::normalize(((F.camR.xyz * p.x) + (F.camU.xyz * p.y)) + (F.camF.xyz * F.camF.w));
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
float3 particles(thread const float2& p, constant Frame& F)
{
    float2 param = p;
    float3 d = bodyRay(param, F);
    float param_1 = 0.0;
    float param_2 = 0.20000000298023223876953125;
    float param_3 = 0.36000001430511474609375;
    float2 param_4 = ((d.xy * 2.0) + float2(d.z)) + float2(3.0);
    int param_5 = 4;
    float _4943 = fbm(param_4, param_5);
    float2 param_6 = p;
    float param_7 = 18.0;
    float param_8 = 0.07999999821186065673828125;
    return (((pal(param_1, F) * 0.100000001490116119384765625) + ((hot(param_2, F) * 0.0500000007450580596923828125) * exp((-1.60000002384185791015625) * length(p)))) + ((pal(param_3, F) * 0.100000001490116119384765625) * pow(_4943, 2.0))) + float3(stars(param_6, param_7, param_8, F) * 0.60000002384185791015625);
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
        float _5072 = map(param_9, F, matId);
        d = _5072;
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
        float3 _5120 = normal(param_10, param_11, F, matId);
        float3 n = _5120;
        float3 L = fast::normalize(float3(sin(F.clock.x * 0.300000011920928955078125), 0.800000011920928955078125, cos(F.clock.x * 0.300000011920928955078125)));
        float param_12 = dot(n, L);
        float df = sat(param_12);
        if (df > 0.0)
        {
            float3 param_13 = x + (n * 0.0040000001899898052215576171875);
            float3 param_14 = L;
            float param_15 = 2.0;
            float _5150 = shadow(param_13, param_14, param_15, F, matId);
            df *= _5150;
        }
        float3 param_16 = x;
        float3 param_17 = n;
        float _5158 = ao(param_16, param_17, F, matId);
        float a = _5158;
        float param_18 = (0.2800000011920928955078125 + (sqrt(tr) * 0.550000011920928955078125)) + (F.clock.x * 0.014999999664723873138427734375);
        float3 al = pal(param_18, F);
        float param_19 = dot(n, -rd);
        float fr = pow(1.0 - sat(param_19), 4.0);
        float param_20 = (sqrt(tr) * 1.2999999523162841796875) + (n.y * 0.20000000298023223876953125);
        al = mix(al, hot(param_20, F), float3(0.449999988079071044921875));
        float param_21 = 0.699999988079071044921875;
        float param_22 = ((-n.y) * 0.5) + 0.5;
        float param_23 = dot(n, fast::normalize(float3((-L.x) - 0.4000000059604644775390625, -0.550000011920928955078125, -L.z)));
        float3 param_24 = reflect(rd, n);
        c = ((((al * al) * ((0.20000000298023223876953125 * a) + (2.099999904632568359375 * df))) + (((pal(param_21, F) * 0.300000011920928955078125) * sat(param_22)) * a)) + (((_5216 * 1.5) * a) * pow(sat(param_23), 1.5))) + ((env(param_24, F) * (0.07999999821186065673828125 + (0.699999988079071044921875 * fr))) * a);
        float param_25 = dot(n, -rd);
        float param_26 = sat(param_25);
        float param_27 = 1.39999997615814208984375;
        c *= mix(float3(1.0), film(param_26, param_27) * 1.60000002384185791015625, float3(0.3499999940395355224609375));
        float param_28 = 0.89999997615814208984375;
        float param_29 = 1.0 - (tr * 1.5);
        c += ((hot(param_28, F) * pow(sat(param_29), 5.0)) * (1.5 + (4.0 * F.hit.x)));
    }
    float param_30 = 0.25;
    return c + (((hot(param_30, F) * g) * 0.0130000002682209014892578125) * (1.0 + (2.0 * F.hit.x)));
}

static inline __attribute__((always_inline))
float mount(thread const float& x, thread const float& s)
{
    float2 param = float2((x * 1.60000002384185791015625) + s, s);
    int param_1 = 4;
    float _5302 = fbm(param, param_1);
    return (0.1599999964237213134765625 * _5302) + ((0.100000001490116119384765625 * abs(sin((x * 2.099999904632568359375) + s))) * smoothstep(0.1500000059604644775390625, 1.10000002384185791015625, abs(x)));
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
        float _5563 = specAt(param_14, F);
        float eq = _5563;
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
    float3 ro = float3(sin(F.flow.w * 0.60000002384185791015625) * 4.30000019073486328125, 0.75 + (0.5 * sin(F.flow.x * 0.17000000178813934326171875)), cos(F.flow.w * 0.60000002384185791015625) * 4.30000019073486328125) * 0.7599999904632568359375;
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
    float3 _5701 = solid(param_6, param_7, param_8, param_9, param_10, F, matId);
    return _5701;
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
        float _5945 = specAt(param_2, F);
        w = 0.0035000001080334186553955078125 + (0.0035000001080334186553955078125 * _5945);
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
    float _6286;
    float _6299;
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
        float2 bv = smoothstep(float2(0.300000011920928955078125), float2(0.4600000083446502685546875), abs(g)) * sign(g);
        float param_3 = -(((F.flow.w * 1.39999997615814208984375) + (f * 0.3499999940395355224609375)) + (0.5 * sin(F.flow.x * 0.20000000298023223876953125)));
        float lam = dot(fast::normalize(float3((rot(param_3) * bv) * 0.89999997615814208984375, 1.0)), float3(-0.47673130035400390625, 0.667423784732818603515625, 0.572077572345733642578125));
        float param_4 = ((x * 0.699999988079071044921875) + (f * 0.12999999523162841796875)) + (F.clock.x * 0.02999999932944774627685546875);
        float3 k = ((pal(param_4, F) * (0.119999997317790985107421875 + (0.60000002384185791015625 * x))) * box) * (0.3499999940395355224609375 + (1.10000002384185791015625 * lam));
        float param_5 = lam;
        k += (((float3(1.10000002384185791015625) * pow(sat(param_5), 24.0)) * box) * 0.550000011920928955078125);
        float param_6 = x;
        float param_7 = 1.0 - (abs(fract(((((id.x + id.y) + g.x) + g.y) * 0.04500000178813934326171875) - (F.clock.x * 0.1599999964237213134765625)) - 0.5) * 9.0);
        k += (((hot(param_6, F) * box) * pow(sat(param_7), 3.0)) * 0.89999997615814208984375);
        float2 param_8 = id + float2(5.0);
        int param_9 = int(h21(param_8) * 48.0);
        float _6262 = spec(param_9, F);
        float lv = _6262;
        float param_10 = x + 0.20000000298023223876953125;
        float param_11 = tr;
        k += (((hot(param_10, F) * sat(param_11)) * box) * ((0.5 + (2.2000000476837158203125 * lv)) + (0.60000002384185791015625 * F.hit.x)));
        if (i == 0)
        {
            float2 param_12 = id + float2(f);
            _6286 = step(0.449999988079071044921875, h21(param_12));
        }
        else
        {
            if (i == 1)
            {
                float2 param_13 = id + float2(f);
                _6299 = step(0.300000011920928955078125, h21(param_13));
            }
            else
            {
                _6299 = 1.0;
            }
            _6286 = _6299;
        }
        float cov = _6286;
        cov *= smoothstep(px, -px, fast::max(abs(g.x), abs(g.y)) - 0.4799999892711639404296875);
        float sh = (i < 2) ? 0.449999988079071044921875 : 1.0;
        c = mix(c * mix(1.0, sh, cov), k * (1.14999997615814208984375 - (0.3499999940395355224609375 * f)), float3(cov));
    }
    return c;
}

static inline __attribute__((always_inline))
float2 rt(thread const float2& q)
{
    return float2(q.x, 1.0 - q.y);
}

static inline __attribute__((always_inline))
float3 fire(thread const float2& p, constant Frame& F, thread float2& uv, texture2d<float> uSim, sampler uSimSmplr)
{
    float hz = -0.62000000476837158203125;
    bool m = p.y < hz;
    float2 q = uv;
    if (m)
    {
        q.y = (((2.0 * hz) - p.y) * 0.5) + 0.5;
        q.x += (0.00999999977648258209228515625 * sin((p.y * 70.0) + (F.clock.x * 4.0)));
    }
    float2 e = float2(1.0) / float2(int2(uSim.get_width(), uSim.get_height()));
    float2 param = q;
    float2 d = uSim.sample(uSimSmplr, rt(param)).xy;
    float T = d.x;
    float S = d.y;
    float3 c = ((float3(3.400000095367431640625, 0.0, 0.0) * pow(T, 1.2999999523162841796875)) + (float3(0.0, 1.75, 0.0) * pow(T, 2.2999999523162841796875))) + (float3(0.0, 0.0, 0.949999988079071044921875) * pow(T, 4.5));
    float lit = 0.0;
    for (int i = 1; i < 6; i++)
    {
        float2 param_1 = q - float2(0.0, float(i) * 0.0500000007450580596923828125);
        lit += uSim.sample(uSimSmplr, rt(param_1)).x;
    }
    c = (c * exp((-S) * 0.699999988079071044921875)) + (((float3(0.550000011920928955078125, 0.20000000298023223876953125, 0.070000000298023223876953125) * S) * (0.0500000007450580596923828125 + (0.300000011920928955078125 * lit))) * (1.0 - exp((-S) * 2.0)));
    c += ((float3(0.0500000007450580596923828125, 0.00999999977648258209228515625, 0.0030000000260770320892333984375) * (1.0 - (p.y * 0.4000000059604644775390625))) * (1.0 + F.hit.x));
    float3 _6482;
    if (m)
    {
        _6482 = ((c * 0.449999988079071044921875) * exp((p.y - hz) * 2.400000095367431640625)) + (float3(0.100000001490116119384765625, 0.02999999932944774627685546875, 0.006000000052154064178466796875) * exp((p.y - hz) * 14.0));
    }
    else
    {
        _6482 = c;
    }
    return _6482;
}

static inline __attribute__((always_inline))
float3 interference(thread const float2& p, constant Frame& F, thread float2& uv, texture2d<float> uSim, sampler uSimSmplr)
{
    float2 e = float2(1.0) / float2(int2(uSim.get_width(), uSim.get_height()));
    float2 param = uv;
    float h = uSim.sample(uSimSmplr, rt(param)).x;
    float2 param_1 = uv + float2(e.x, 0.0);
    float2 param_2 = uv - float2(e.x, 0.0);
    float2 param_3 = uv + float2(0.0, e.y);
    float2 param_4 = uv - float2(0.0, e.y);
    float2 g = float2(uSim.sample(uSimSmplr, rt(param_1)).x - uSim.sample(uSimSmplr, rt(param_2)).x, uSim.sample(uSimSmplr, rt(param_3)).x - uSim.sample(uSimSmplr, rt(param_4)).x) / float2(4.0 * e.y);
    float3 n = fast::normalize(float3((-g) * 0.4199999868869781494140625, 1.0));
    float3 v = fast::normalize(float3(p * 0.449999988079071044921875, -1.60000002384185791015625));
    float3 r = reflect(v, n);
    float3 L = fast::normalize(float3(0.4000000059604644775390625 * sin(F.flow.x * 0.4000000059604644775390625), 0.60000002384185791015625, 0.699999988079071044921875));
    float3 param_5 = r;
    float param_6 = 0.36000001430511474609375 + (h * 0.699999988079071044921875);
    float param_7 = dot(n, -v);
    float param_8 = sat(param_7);
    float param_9 = 2.099999904632568359375 + (1.2000000476837158203125 * h);
    float param_10 = 0.36000001430511474609375 + h;
    float param_11 = 0.5 + (h * 2.0);
    float3 c = ((env(param_5, F) * mix(pal(param_6, F), film(param_8, param_9) * 1.5, float3(0.550000011920928955078125))) * 1.10000002384185791015625) + ((pal(param_10, F) * 0.1599999964237213134765625) * sat(param_11));
    float param_12 = dot(r, L);
    return c + ((float3(1.39999997615814208984375, 1.2999999523162841796875, 1.2000000476837158203125) * pow(sat(param_12), 60.0)) * 2.2000000476837158203125);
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
        float _6687 = spec(param, F);
        float3 q = (_6676[i] * R) * (1.0 + (0.25 * _6687));
        float3 _6692 = q;
        float2 _6694 = _6692.xz * a;
        q.x = _6694.x;
        q.z = _6694.y;
        float3 _6700 = q;
        float2 _6702 = _6700.yz * b;
        q.y = _6702.x;
        q.z = _6702.y;
        v[i] = q;
        s[i] = (q.xy * 1.7000000476837158203125) / float2(3.099999904632568359375 - q.z);
    }
    float3 c = float3(0.0);
    for (int i_1 = 0; i_1 < 12; i_1++)
    {
        float param_1 = length(p - s[i_1]);
        float param_2 = 0.010999999940395355224609375;
        c += ((tint * glow(param_1, param_2)) * 1.2999999523162841796875);
        int _6752 = i_1 + 1;
        for (int j = _6752; j < 12; j++)
        {
            if (dot(_6676[i_1], _6676[j]) < 0.4000000059604644775390625)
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
    float _6969 = waveAt(param_20, F);
    float w = (p.y - (0.1599999964237213134765625 * _6969)) - 0.0;
    float param_21 = 0.800000011920928955078125;
    float param_22 = w;
    float param_23 = 0.004999999888241291046142578125;
    c += ((hot(param_21, F) * glow(param_22, param_23)) * (0.699999988079071044921875 + F.hit.x));
    return c;
}

static inline __attribute__((always_inline))
float3 credits(thread const float2& p, constant Frame& F, texture2d<uint> uText, sampler uTextSmplr, thread float& PX)
{
    float param = 0.0;
    float param_1 = 0.20000000298023223876953125;
    float3 c = ((pal(param, F) * 0.180000007152557373046875) * (1.2000000476837158203125 - p.y)) + ((hot(param_1, F) * exp((-abs(p.y + 0.550000011920928955078125)) * 9.0)) * 0.25);
    float wob = 1.0 + (0.02999999932944774627685546875 * F.hit.x);
    float2 q = (p - float2(0.0, 0.519999980926513671875)) / float2(wob);
    float2 param_2 = q;
    int param_3 = 0;
    float param_4 = 0.3400000035762786865234375;
    float param_5 = PX;
    float t = label(param_2, param_3, param_4, param_5, uText, uTextSmplr);
    float2 param_6 = q + float2(0.01200000010430812835693359375, 0.01400000043213367462158203125);
    int param_7 = 0;
    float param_8 = 0.3400000035762786865234375;
    float param_9 = PX;
    float sh = label(param_6, param_7, param_8, param_9, uText, uTextSmplr);
    c *= (1.0 - (0.60000002384185791015625 * sh));
    float param_10 = 0.0;
    float3 cop = mix(hot(param_10, F), float3(1.25), float3(pow(0.5 + (0.5 * sin((q.y * 24.0) - 1.2000000476837158203125)), 2.0)));
    cop += float3(2.5 * exp((-90.0) * pow((q.x - mod(F.clock.x * 0.89999997615814208984375, 4.0)) + 2.0, 2.0)));
    c = mix(c, cop * 1.2000000476837158203125, float3(t));
    float param_11 = 0.25;
    float2 param_12 = p - float2(0.0, 0.2700000107288360595703125);
    int param_13 = 1;
    float param_14 = 0.07500000298023223876953125;
    float param_15 = PX;
    c += ((hot(param_11, F) * label(param_12, param_13, param_14, param_15, uText, uTextSmplr)) * 1.39999997615814208984375);
    float f = fract(F.show.z * 3.0) * 5.0;
    int k = int(f);
    float u = fract(f);
    float inn = smoothstep(0.0, 0.180000007152557373046875, u) * smoothstep(1.0, 0.819999992847442626953125, u);
    float2 n = p - float2(((1.0 - smoothstep(0.0, 0.2199999988079071044921875, u)) * 1.60000002384185791015625) - (smoothstep(0.800000011920928955078125, 1.0, u) * 1.60000002384185791015625), -0.07999999821186065673828125);
    n.y += 0.0;
    float2 param_16 = n;
    int param_17 = 3 + k;
    float param_18 = 0.23999999463558197021484375;
    float param_19 = PX;
    float a = label(param_16, param_17, param_18, param_19, uText, uTextSmplr);
    c = mix(c, float3(1.35000002384185791015625, 1.2999999523162841796875, 1.2000000476837158203125), float3(a * inn));
    float param_20 = 0.60000002384185791015625;
    float2 param_21 = n;
    int param_22 = 3 + k;
    float param_23 = 0.23999999463558197021484375;
    float param_24 = 0.02999999932944774627685546875;
    c += (((hot(param_20, F) * label(param_21, param_22, param_23, param_24, uText, uTextSmplr)) * inn) * 0.60000002384185791015625);
    float w = 0.0500000007450580596923828125 * sin((p.x * 3.2000000476837158203125) + (F.clock.x * 2.0));
    float s = F.clock.x * 0.550000011920928955078125;
    float2 g = p - float2(-1.7999999523162841796875, (-0.62000000476837158203125) + w);
    int L = int(F.txt.x);
    float adv = 0.11142857372760772705078125;
    float X = g.x + s;
    X = mod(X, float(L) * adv);
    float2 param_25 = float2(X, g.y);
    int param_26 = 0;
    int param_27 = 0;
    int param_28 = L;
    float param_29 = 0.12999999523162841796875;
    float param_30 = PX;
    float sc = textRow(param_25, param_26, param_27, param_28, param_29, param_30, uText, uTextSmplr);
    float param_31 = 0.5;
    c = mix(c, mix(hot(param_31, F), float3(1.2999999523162841796875), float3(smoothstep(-0.0500000007450580596923828125, 0.0500000007450580596923828125, g.y))), float3(sc));
    float2 r = float2(X, ((-(p.y + 0.839999973773956298828125)) * 1.39999997615814208984375) - w);
    float param_32 = 0.5;
    float2 param_33 = r;
    int param_34 = 0;
    int param_35 = 0;
    int param_36 = L;
    float param_37 = 0.12999999523162841796875;
    float param_38 = 0.0199999995529651641845703125;
    c += ((hot(param_32, F) * textRow(param_33, param_34, param_35, param_36, param_37, param_38, uText, uTextSmplr)) * 0.2800000011920928955078125);
    return c;
}

static inline __attribute__((always_inline))
float3 finale(thread const float2& p, constant Frame& F, texture2d<uint> uText, sampler uTextSmplr, thread float& PX)
{
    float2 param = p;
    float2 param_1 = p;
    float3 _10784 = kaleido(param_1, F);
    float3 c = (tunnel(param, F, PX) * 0.449999988079071044921875) + (_10784 * 0.3499999940395355224609375);
    float a = precise::atan2(p.y - 0.0500000007450580596923828125, p.x);
    float r = length(p - float2(0.0, 0.0500000007450580596923828125));
    float param_2 = 0.20000000298023223876953125;
    c += (((hot(param_2, F) * pow(0.5 + (0.5 * sin((a * 9.0) + (F.flow.x * 0.800000011920928955078125))), 5.0)) * exp((-r) * 1.10000002384185791015625)) * (0.300000011920928955078125 + (0.89999997615814208984375 * F.hit.x)));
    float2 q = (p - float2(0.0, 0.0599999986588954925537109375)) * (1.0 - (0.0500000007450580596923828125 * F.hit.x));
    float s = 0.4000000059604644775390625;
    float2 param_3 = q;
    int param_4 = 0;
    float param_5 = s;
    float param_6 = PX;
    float t = label(param_3, param_4, param_5, param_6, uText, uTextSmplr);
    float ex = 0.0;
    for (int i = 1; i < 7; i++)
    {
        float2 param_7 = (q + (float2(0.0, 0.008000000379979610443115234375) * float(i))) + ((q * 0.006000000052154064178466796875) * float(i));
        int param_8 = 0;
        float param_9 = s;
        float param_10 = PX;
        ex = fast::max(ex, label(param_7, param_8, param_9, param_10, uText, uTextSmplr) * (1.0 - (0.119999997317790985107421875 * float(i))));
    }
    c *= (1.0 - (0.550000011920928955078125 * exp(-pow(q.y * 3.2000000476837158203125, 2.0))));
    float param_11 = 0.0;
    c = mix(c, (hot(param_11, F) * 0.449999988079071044921875) * ex, float3(ex));
    float param_12 = 0.36000001430511474609375;
    float3 ch = mix(pal(param_12, F), float3(1.5), float3(smoothstep(-0.0199999995529651641845703125, 0.0199999995529651641845703125, q.y + (0.0199999995529651641845703125 * sin((q.x * 5.0) + F.flow.x))))) * (0.699999988079071044921875 + (0.60000002384185791015625 * smoothstep(0.1599999964237213134765625, 0.0, abs(q.y))));
    ch += float3(2.7999999523162841796875 * exp((-70.0) * pow(((q.x + (q.y * 0.4000000059604644775390625)) - mod(F.clock.x * 1.2999999523162841796875, 5.0)) + 2.5, 2.0)));
    c = mix(c, ch, float3(t));
    float param_13 = 0.300000011920928955078125;
    float2 param_14 = p - float2(0.0, -0.2800000011920928955078125);
    int param_15 = 1;
    float param_16 = 0.085000000894069671630859375;
    float param_17 = PX;
    return c + ((hot(param_13, F) * label(param_14, param_15, param_16, param_17, uText, uTextSmplr)) * 1.5);
}

static inline __attribute__((always_inline))
float3 starfield(thread const float2& p, constant Frame& F)
{
    float r = length(p) + 9.9999997473787516355514526367188e-05;
    float an = precise::atan2(p.y, p.x);
    float2 param = (float2(cos(an), sin(an)) * 2.2000000476837158203125) + float2((log(r) * 1.60000002384185791015625) + (F.flow.x * 0.3499999940395355224609375), 0.0);
    int param_1 = 5;
    float _7018 = fbm(param, param_1);
    float neb = _7018;
    float param_2 = 0.36000001430511474609375;
    float param_3 = 0.4000000059604644775390625 + (neb * 0.300000011920928955078125);
    float param_4 = 0.60000002384185791015625;
    float param_5 = r;
    float param_6 = 0.0199999995529651641845703125;
    return (((pal(param_2, F) * 0.2199999988079071044921875) * exp((-2.400000095367431640625) * r)) + (((pal(param_3, F) * pow(neb, 3.0)) * smoothstep(0.0199999995529651641845703125, 0.89999997615814208984375, r)) * 0.89999997615814208984375)) + ((hot(param_4, F) * glow(param_5, param_6)) * (0.5 + (3.0 * F.hit.x)));
}

static inline __attribute__((always_inline))
float3 fluid(thread const float2& p, constant Frame& F, thread float2& uv, texture2d<float> uSim, sampler uSimSmplr)
{
    float2 e = float2(1.0) / float2(int2(uSim.get_width(), uSim.get_height()));
    float2 param = uv;
    float3 d = uSim.sample(uSimSmplr, rt(param)).xyz;
    float2 param_1 = uv + float2(0.0);
    float h = log(1.0 + (dot(uSim.sample(uSimSmplr, rt(param_1)).xyz, float3(0.3300000131130218505859375)) * 3.0));
    float2 param_2 = uv + float2((-e.x) * 2.0, 0.0);
    float2 param_3 = uv + float2(e.x * 2.0, 0.0);
    float2 param_4 = uv + float2(0.0, (-e.y) * 2.0);
    float2 param_5 = uv + float2(0.0, e.y * 2.0);
    float3 n = fast::normalize(float3(log(1.0 + (dot(uSim.sample(uSimSmplr, rt(param_2)).xyz, float3(0.3300000131130218505859375)) * 3.0)) - log(1.0 + (dot(uSim.sample(uSimSmplr, rt(param_3)).xyz, float3(0.3300000131130218505859375)) * 3.0)), log(1.0 + (dot(uSim.sample(uSimSmplr, rt(param_4)).xyz, float3(0.3300000131130218505859375)) * 3.0)) - log(1.0 + (dot(uSim.sample(uSimSmplr, rt(param_5)).xyz, float3(0.3300000131130218505859375)) * 3.0)), 0.1599999964237213134765625));
    float3 v = fast::normalize(float3(p * 0.4000000059604644775390625, -1.5));
    float3 l = float3(0.3980148732662200927734375, 0.5970222949981689453125, 0.696526050567626953125);
    float3 r = reflect(v, n);
    float cov = 1.0 - exp((-h) * 3.0);
    float param_6 = dot(n, -v);
    float cs = sat(param_6);
    float param_7 = dot(n, l);
    float3 param_8 = r;
    float param_9 = cs;
    float param_10 = 1.60000002384185791015625 + (h * 0.89999997615814208984375);
    float param_11 = dot(r, l);
    float3 c = ((d * (0.300000011920928955078125 + (0.85000002384185791015625 * sat(param_7)))) + (((env(param_8, F) * film(param_9, param_10)) * 0.37999999523162841796875) * cov)) + (((float3(1.2999999523162841796875, 1.2000000476837158203125, 1.10000002384185791015625) * pow(sat(param_11), 60.0)) * 1.60000002384185791015625) * cov);
    float param_12 = 0.0199999995529651641845703125;
    return c + (pal(param_12, F) * 0.100000001490116119384765625);
}

static inline __attribute__((always_inline))
float3 icosa(thread const float2& p, constant Frame& F, thread float& matId)
{
    float3 ro = float3(sin(F.flow.w * 0.4000000059604644775390625) * 3.5, 0.800000011920928955078125 * sin(F.flow.x * 0.20000000298023223876953125), cos(F.flow.w * 0.4000000059604644775390625) * 3.5) * 0.839999973773956298828125;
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
    float3 _5829 = solid(param_8, param_9, param_10, param_11, param_12, F, matId);
    return _5829;
}

static inline __attribute__((always_inline))
float3 warpScene(thread const float2& p, constant Frame& F, thread float& PX)
{
    float2 q = p * 1.25;
    float2 param = q + float2(F.flow.x * 0.100000001490116119384765625);
    int param_1 = 5;
    float _7500 = fbm(param, param_1);
    float2 param_2 = (q + float2(5.19999980926513671875, 1.2999999523162841796875)) - float2(F.flow.x * 0.07999999821186065673828125);
    int param_3 = 5;
    float _7512 = fbm(param_2, param_3);
    float2 a = float2(_7500, _7512);
    float2 param_4 = ((q + (a * 3.2000000476837158203125)) + float2(1.7000000476837158203125, 9.19999980926513671875)) + float2(F.flow.x * 0.12999999523162841796875);
    int param_5 = 4;
    float _7529 = fbm(param_4, param_5);
    float2 param_6 = ((q + (a * 3.2000000476837158203125)) + float2(8.30000019073486328125, 2.7999999523162841796875)) - float2(F.flow.x * 0.10999999940395355224609375);
    int param_7 = 4;
    float _7546 = fbm(param_6, param_7);
    float2 b = float2(_7529, _7546);
    float2 param_8 = q + (b * 3.0);
    int param_9 = 5;
    float _7555 = fbm(param_8, param_9);
    float v = _7555;
    float param_10 = 0.0500000007450580596923828125 + (v * 0.85000002384185791015625);
    float3 c = pal(param_10, F);
    float param_11 = 0.699999988079071044921875;
    float param_12 = (dot(b, b) * 0.75) - 0.1500000059604644775390625;
    c = mix(c, hot(param_11, F), float3(sat(param_12)));
    c *= (0.0599999986588954925537109375 + (((1.89999997615814208984375 * v) * v) * v));
    float2 param_13 = (q * 1.60000002384185791015625) + (b * 2.5);
    int param_14 = 4;
    float _7591 = fbm(param_13, param_14);
    float ridge = 1.0 - abs((2.0 * _7591) - 1.0);
    float e = length(float2(dfdx(v), dfdy(v))) / PX;
    float3 n = fast::normalize(float3((-dfdx(v)) / PX, (-dfdy(v)) / PX, 2.599999904632568359375));
    float param_15 = dot(n, float3(-0.47673130035400390625, 0.667423784732818603515625, 0.572077572345733642578125));
    c *= (0.550000011920928955078125 + (0.89999997615814208984375 * sat(param_15)));
    float param_16 = dot(n, float3(-0.298752725124359130859375, 0.4267896115779876708984375, 0.853579223155975341796875));
    float param_17 = e;
    c += (((float3(1.2999999523162841796875, 1.2000000476837158203125, 1.0499999523162841796875) * pow(sat(param_16), 40.0)) * 0.1599999964237213134765625) * sat(param_17));
    float param_18 = 0.100000001490116119384765625;
    float param_19 = ridge;
    float param_20 = 0.5;
    return (c + ((hot(param_18, F) * pow(sat(param_19), 12.0)) * (0.5 + (1.60000002384185791015625 * F.hit.x)))) + (((hot(param_20, F) * pow(v, 6.0)) * 1.5) * F.tone.y);
}

static inline __attribute__((always_inline))
float3 prism(thread const float2& p, constant Frame& F)
{
    float param = 0.0199999995529651641845703125;
    return (pal(param, F) * 0.0500000007450580596923828125) + (float3(0.01200000010430812835693359375) * (1.0 - (0.300000011920928955078125 * length(p))));
}

static inline __attribute__((always_inline))
float3 lissajous(thread const float2& p, constant Frame& F)
{
    float param = 0.0;
    float2 param_1 = p;
    float param_2 = 16.0;
    float param_3 = 0.07999999821186065673828125;
    float3 c = ((pal(param, F) * 0.100000001490116119384765625) * (1.2000000476837158203125 - (0.4000000059604644775390625 * length(p)))) + float3(stars(param_1, param_2, param_3, F) * 0.5);
    int N = int(76.0 + (40.0 * F.show.w));
    float param_4 = F.flow.x * 0.310000002384185791015625;
    float2x2 A = rot(param_4);
    float param_5 = 0.5 + (0.3499999940395355224609375 * sin(F.flow.x * 0.20000000298023223876953125));
    float2x2 B = rot(param_5);
    for (int l = 0; l < 3; l++)
    {
        float L = float(l);
        float2 q = float2(0.0);
        float zq = 0.0;
        float3 b = float3(0.0);
        for (int i = 0; i <= N; i++)
        {
            float x = float(i) / float(N);
            float u = x * 6.283185482025146484375;
            float param_6 = abs((x * 2.0) - 1.0);
            float _7763 = specAt(param_6, F);
            float r = (1.41999995708465576171875 + (0.100000001490116119384765625 * L)) + (0.4000000059604644775390625 * _7763);
            float3 v = float3(sin(((3.0 * u) + (F.flow.x * 0.23000000417232513427734375)) + (L * 0.100000001490116119384765625)), sin((2.0 * u) + (L * 0.0599999986588954925537109375)), cos(((5.0 * u) + (F.flow.x * 0.17000000178813934326171875)) + (L * 0.14000000059604644775390625)) * 0.800000011920928955078125) * r;
            float3 _7798 = v;
            float2 _7800 = _7798.xz * A;
            v.x = _7800.x;
            v.z = _7800.y;
            float3 _7806 = v;
            float2 _7808 = _7806.yz * B;
            v.y = _7808.x;
            v.z = _7808.y;
            float2 s = (v.xy * 1.75) / float2(3.7000000476837158203125 - v.z);
            if (i > 0)
            {
                float2 param_7 = p;
                float2 param_8 = q;
                float2 param_9 = s;
                float d = seg(param_7, param_8, param_9);
                float z = 0.5 + (((0.3499999940395355224609375 * (v.z + zq)) * 0.5) / r);
                float pu = exp((-90.0) * pow(fract(((x * 3.0) - (F.flow.x * 0.449999988079071044921875)) + (L * 0.3300000131130218505859375)) - 0.5, 2.0));
                float param_10 = ((x * 1.0) + (F.clock.x * 0.02999999932944774627685546875)) + (L * 0.2199999988079071044921875);
                float param_11 = d;
                float param_12 = 0.0030000000260770320892333984375 + (0.00449999980628490447998046875 * z);
                float param_13 = d;
                float param_14 = 0.014999999664723873138427734375;
                b = fast::max(b, hot(param_10, F) * ((glow(param_11, param_12) * (0.300000011920928955078125 + (1.2000000476837158203125 * z))) + ((pu * glow(param_13, param_14)) * (0.699999988079071044921875 + F.hit.x))));
            }
            q = s;
            zq = v.z;
        }
        c += (b * ((l == 0) ? 1.0 : 0.550000011920928955078125));
    }
    float param_15 = 0.36000001430511474609375;
    return c + ((pal(param_15, F) * 0.14000000059604644775390625) * exp((-1.60000002384185791015625) * length(p)));
}

static inline __attribute__((always_inline))
float sphereHit(thread const float3& ro, thread const float3& rd, thread const float3& c, thread const float& r)
{
    float3 o = ro - c;
    float b = dot(o, rd);
    float h = ((b * b) - dot(o, o)) + (r * r);
    float _1604;
    if (h < 0.0)
    {
        _1604 = -1.0;
    }
    else
    {
        _1604 = (-b) - sqrt(h);
    }
    return _1604;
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
    float _7979 = fbm(param_10, param_11);
    float3 c = ((pal(param_5, F) * 0.100000001490116119384765625) + float3(stars(param_6, param_7, param_8, F))) + ((pal(param_9, F) * 0.2199999988079071044921875) * pow(_7979, 3.0));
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
            float a = (precise::atan2(x.y, x.x) - (F.flow.x * (1.35000002384185791015625 * pow(1.14999997615814208984375 + (0.62000000476837158203125 * float(i)), -1.5)))) - (float(i) * 1.7000000476837158203125);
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
    if (tp > 0.0)
    {
        float2 x_1 = (ro + (rd * tp)).xz;
        float r_1 = length(x_1);
        float2 g = float2((((precise::atan2(x_1.y, x_1.x) / 6.283185482025146484375) + 0.5) * 150.0) - (((F.flow.x * 0.15408144891262054443359375) * 150.0) / 6.283185482025146484375), (r_1 - 3.9500000476837158203125) * 9.0);
        float2 id = floor(g);
        float2 param_19 = id + float2(5.0);
        float2 hh = h22(param_19);
        float dd = length(((fract(g) - float2(0.20000000298023223876953125)) - (hh * 0.60000002384185791015625)) * float2((r_1 * 6.283185482025146484375) / 150.0, 0.111000001430511474609375));
        float param_20 = hh.x;
        float param_21 = dd;
        float param_22 = 0.00999999977648258209228515625 + ((tp * PX) * 0.60000002384185791015625);
        c += ((((((mix(float3(1.0, 0.800000011920928955078125, 0.60000002384185791015625), hot(param_20, F), float3(0.4000000059604644775390625)) * step(3.9500000476837158203125, r_1)) * step(r_1, 4.55000019073486328125)) * step(0.3499999940395355224609375, hh.y)) * glow(param_21, param_22)) * smoothstep(0.0599999986588954925537109375, 0.0, dd)) * 0.89999997615814208984375);
    }
    float an = precise::atan2(dot(cross(-ro, rd), fast::normalize(cross(ro, float3(0.0, 1.0, 0.0)))), dot(rd, float3(0.0, 1.0, 0.0)) * length(ro));
    float2 param_23 = float2(an * 5.0, (gs * 1.5) - (F.flow.x * 0.5));
    int param_24 = 4;
    float _8233 = fbm(param_23, param_24);
    c += (((float3(2.0, 0.800000011920928955078125, 0.20000000298023223876953125) * pow(_8233, 2.5)) * exp((-fast::max(gs - 0.60000002384185791015625, 0.0)) * 2.2000000476837158203125)) * 1.10000002384185791015625);
    if (ts > 0.0)
    {
        best = ts;
        float3 n = fast::normalize(ro + (rd * ts));
        float3 param_25 = (n * 5.0) + float3(F.flow.x * 0.4000000059604644775390625);
        float3 param_26 = (n * 13.0) - float3(F.flow.x * 0.5);
        float v = (vnoise(param_25) * 0.60000002384185791015625) + (vnoise(param_26) * 0.4000000059604644775390625);
        float param_27 = dot(n, -rd);
        float param_28 = dot(n, -rd);
        c = ((float3(1.89999997615814208984375, 0.62000000476837158203125, 0.100000001490116119384765625) * (0.1500000059604644775390625 + ((2.2000000476837158203125 * v) * v))) * (0.449999988079071044921875 + (0.60000002384185791015625 * sat(param_27)))) + (float3(1.60000002384185791015625, 0.4000000059604644775390625, 0.0500000007450580596923828125) * pow(1.0 - sat(param_28), 2.0));
    }
    for (int i_1 = 0; i_1 < 6; i_1++)
    {
        float f = float(i_1);
        float R_1 = 1.14999997615814208984375 + (0.62000000476837158203125 * f);
        float a_1 = (F.flow.x * (1.35000002384185791015625 * pow(R_1, -1.5))) + (f * 1.7000000476837158203125);
        float param_29 = f + 3.0;
        float _8336 = h11(param_29);
        float s = (0.12999999523162841796875 + (0.20000000298023223876953125 * _8336)) + ((i_1 == 3) ? 0.119999997317790985107421875 : 0.0);
        float3 o = float3(cos(a_1) * R_1, 0.0, sin(a_1) * R_1);
        float3 param_30 = ro;
        float3 param_31 = rd;
        float3 param_32 = o;
        float param_33 = s;
        float t = sphereHit(param_30, param_31, param_32, param_33);
        if ((t > 0.0) && (t < best))
        {
            best = t;
            float3 n_1 = ((ro + (rd * t)) - o) / float3(s);
            float3 L = fast::normalize(-o);
            float param_34 = dot(n_1, L);
            float df = sat(param_34);
            float2 param_35 = float2((n_1.y * 7.0) + (f * 3.0), f);
            float3 param_36 = (n_1 * 6.0) + float3(f);
            float param_37 = ((0.300000011920928955078125 + (f * 0.17000000178813934326171875)) + (0.25 * _noise(param_35))) + (0.07999999821186065673828125 * vnoise(param_36));
            float3 al = pal(param_37, F);
            float param_38 = f * 0.20000000298023223876953125;
            float param_39 = dot(n_1, -rd);
            c = (al * (0.039999999105930328369140625 + (1.7000000476837158203125 * df))) + ((hot(param_38, F) * pow(1.0 - sat(param_39), 3.0)) * (0.1500000059604644775390625 + (0.800000011920928955078125 * df)));
        }
        if (i_1 == 3)
        {
            float3 N = float3(0.3246172368526458740234375, 0.927477777004241943359375, 0.185495555400848388671875);
            float tr = dot(o - ro, N) / dot(rd, N);
            float3 x_2 = (ro + (rd * tr)) - o;
            float rr = length(x_2) / s;
            if ((((tr > 0.0) && (tr < best)) && (rr > 1.35000002384185791015625)) && (rr < 2.400000095367431640625))
            {
                float param_40 = 0.60000002384185791015625;
                float2 param_41 = float2(rr * 18.0, 2.0);
                c = mix(c, (hot(param_40, F) * (0.5 + (0.60000002384185791015625 * _noise(param_41)))) * 0.89999997615814208984375, float3((0.75 * smoothstep(1.35000002384185791015625, 1.4500000476837158203125, rr)) * smoothstep(2.400000095367431640625, 2.2999999523162841796875, rr)));
            }
        }
    }
    return c;
}

static inline __attribute__((always_inline))
float3 datastream(thread const float2& p, constant Frame& F, texture2d<uint> uText, sampler uTextSmplr, thread float& PX)
{
    float3 c = float3(0.0);
    float _8613;
    for (int l = 0; l < 4; l++)
    {
        float f = float(l);
        float s = 7.0 + (5.0 * f);
        float2 q = p * s;
        q.x += ((f * 13.69999980926513671875) + ((F.flow.x * 0.119999997317790985107421875) * (3.0 - f)));
        float X = floor(q.x);
        float param = X + (f * 57.0);
        float _8559 = h11(param);
        float h = _8559;
        float sp = (2.0 + (5.0 * h)) * (1.0 + (0.20000000298023223876953125 * f));
        float y = (q.y * 0.7200000286102294921875) + ((F.clock.x * sp) * 0.0);
        float2 cell = float2(X, floor(y));
        float head = ((fract((h * 7.0) + (F.flow.x * (0.100000001490116119384765625 + (0.1599999964237213134765625 * h)))) * (s * 2.400000095367431640625)) * 1.0) - (s * 0.89999997615814208984375);
        float d = cell.y + head;
        float len = 6.0 + (14.0 * h);
        if (d >= 0.0)
        {
            _8613 = exp(((-d) / len) * 3.2000000476837158203125);
        }
        else
        {
            _8613 = 0.0;
        }
        float tr = _8613;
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
        float hd = float(d < 1.0) * step(f, 1.5);
        float2 param_6 = cell + float2(9.0);
        float3 k = mix(float3(0.039999999105930328369140625, 0.89999997615814208984375, 0.519999980926513671875) * mix(0.800000011920928955078125, 1.2999999523162841796875, h21(param_6)), float3(0.75, 1.60000002384185791015625, 1.0499999523162841796875), float3(hd));
        float param_7 = fract((X * 0.037000000476837158203125) + 0.100000001490116119384765625);
        float _8698 = specAt(param_7, F);
        float lv = _8698;
        c += ((((k * a) * tr) * (1.14999997615814208984375 - (0.25 * f))) * ((0.449999988079071044921875 + (1.2999999523162841796875 * lv)) + (hd * (0.699999988079071044921875 + (2.0 * F.hit.x)))));
    }
    float param_8 = 0.0500000007450580596923828125;
    return c + ((pal(param_8, F) * 0.119999997317790985107421875) * (1.0 - (0.4000000059604644775390625 * length(p))));
}

static inline __attribute__((always_inline))
float3 quantum(thread const float2& p, constant Frame& F, thread float& matId)
{
    float3 ro = float3(sin(F.flow.w * 0.4000000059604644775390625) * 4.099999904632568359375, (1.60000002384185791015625 * sin(F.flow.x * 0.1500000059604644775390625)) + 0.60000002384185791015625, cos(F.flow.w * 0.4000000059604644775390625) * 4.099999904632568359375) * 0.800000011920928955078125;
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
    float _8787 = fbm(param_6, param_7);
    float n = _8787;
    float param_8 = 0.0199999995529651641845703125;
    float param_9 = 0.36000001430511474609375;
    float param_10 = 0.699999988079071044921875;
    float2 param_11 = (rd.xy * 2.0) + float2(9.0);
    int param_12 = 3;
    float _8803 = fbm(param_11, param_12);
    float2 param_13 = rd.xy * 2.0;
    float param_14 = 14.0;
    float param_15 = 0.180000007152557373046875;
    float3 bg = ((pal(param_8, F) * 0.4000000059604644775390625) + (((mix(pal(param_9, F), pal(param_10, F), float3(smoothstep(0.300000011920928955078125, 0.699999988079071044921875, _8803))) * n) * n) * 0.550000011920928955078125)) + float3(stars(param_13, param_14, param_15, F));
    bg += ((float3(2.2000000476837158203125, 1.2000000476837158203125, 0.449999988079071044921875) * (((pow(sd, 900.0) * 4.0) + (pow(sd, 60.0) * 0.5)) + (pow(sd, 10.0) * 0.1599999964237213134765625))) * (1.0 + F.hit.x));
    float3 param_16 = ro;
    float3 param_17 = rd;
    float param_18 = 8.0;
    int param_19 = int(50.0 + (50.0 * F.show.w));
    float _8854 = march(param_16, param_17, param_18, param_19, F, matId);
    float t = _8854;
    if (t < 0.0)
    {
        float g = 1000.0;
        float tt = 2.0;
        for (int i = 0; i < 10; i++)
        {
            float3 param_20 = ro + (rd * tt);
            float _8876 = map(param_20, F, matId);
            g = fast::min(g, _8876);
            tt += 0.4199999868869781494140625;
        }
        float param_21 = 0.20000000298023223876953125;
        return bg + (((hot(param_21, F) * exp((-fast::max(g, 0.0)) * 9.0)) * 0.2800000011920928955078125) * (1.0 + (2.0 * F.hit.x)));
    }
    float3 x = ro + (rd * t);
    float3 param_22 = x;
    float param_23 = 0.00200000009499490261077880859375;
    float3 _8910 = normal(param_22, param_23, F, matId);
    float3 nn = _8910;
    float3 r = reflect(rd, nn);
    float param_24 = dot(nn, S);
    float df = sat(param_24);
    float param_25 = dot(nn, -rd);
    float fr = pow(1.0 - sat(param_25), 3.0);
    float3 param_26 = x;
    float3 param_27 = nn;
    float _8935 = ao(param_26, param_27, F, matId);
    float a = _8935;
    if (df > 0.0)
    {
        float3 param_28 = x + (nn * 0.0199999995529651641845703125);
        float3 param_29 = S;
        float param_30 = 4.0;
        float _8948 = shadow(param_28, param_29, param_30, F, matId);
        df *= _8948;
    }
    float irid = (dot(nn, -rd) * 1.10000002384185791015625) + (F.clock.x * 0.0500000007450580596923828125);
    float3 param_31 = r;
    float param_32 = dot(nn, -rd);
    float param_33 = sat(param_32);
    float param_34 = 1.89999997615814208984375 + (0.3499999940395355224609375 * sin((x.y * 3.0) + F.flow.x));
    float param_35 = 0.4000000059604644775390625 + (irid * 0.300000011920928955078125);
    float param_36 = dot(r, S);
    float3 c = (((env(param_31, F) * mix(film(param_33, param_34) * 1.89999997615814208984375, float3(1.0), float3(fr * 0.4000000059604644775390625))) * a) + ((pal(param_35, F) * df) * 0.699999988079071044921875)) + ((float3(2.2000000476837158203125, 1.2999999523162841796875, 0.5) * pow(sat(param_36), 50.0)) * 2.0);
    float band = exp((-pow(fract((((precise::atan2(x.z, x.x) / 6.283185482025146484375) * 3.0) + (x.y * 0.4000000059604644775390625)) - (F.flow.x * 0.5)) - 0.5, 2.0)) * 160.0);
    float param_37 = 0.800000011920928955078125;
    return c + ((hot(param_37, F) * band) * (1.0 + (3.0 * F.hit.x)));
}

static inline __attribute__((always_inline))
float3 lamp(thread const int& k)
{
    float3 _1109;
    if (k == 0)
    {
        _1109 = float3(-2.599999904632568359375, 1.7000000476837158203125, 2.400000095367431640625);
    }
    else
    {
        float3 _1119;
        if (k == 1)
        {
            _1119 = float3(2.7000000476837158203125, 1.5, 2.0);
        }
        else
        {
            _1119 = select(float3(1.60000002384185791015625, 1.7999999523162841796875, -1.39999997615814208984375), float3(-2.2000000476837158203125, -1.2000000476837158203125, 2.599999904632568359375), bool3(k == 2));
        }
        _1109 = _1119;
    }
    return _1109;
}

static inline __attribute__((always_inline))
float3 lampCol(thread const int& k)
{
    float3 _1142;
    if (k == 0)
    {
        _1142 = float3(1.5, 0.119999997317790985107421875, 0.75);
    }
    else
    {
        float3 _1150;
        if (k == 1)
        {
            _1150 = float3(0.64999997615814208984375, 1.22200000286102294921875, 1.2999999523162841796875);
        }
        else
        {
            _1150 = select(float3(1.2000000476837158203125, 1.10000002384185791015625, 1.0), float3(1.2000000476837158203125, 0.7200000286102294921875, 0.1920000016689300537109375), bool3(k == 2));
        }
        _1142 = _1150;
    }
    return _1142;
}

static inline __attribute__((always_inline))
float lampLevel(thread const int& k, constant Frame& F)
{
    int param = (k * 11) + 2;
    float _1175 = spec(param, F);
    return (0.449999988079071044921875 + (1.2999999523162841796875 * _1175)) + (0.5 * F.hit.x);
}

static inline __attribute__((always_inline))
float3 facet(thread const float& ix, thread const float& iy, thread const float& n, thread float3& at, constant Frame& F)
{
    float la = ((iy + 0.5) / 22.0) * 3.1415927410125732421875;
    float lo = ((ix + 0.5) / n) * 6.283185482025146484375;
    at = float3(cos(la) * cos(lo), sin(la), cos(la) * sin(lo));
    float2 param = float2(ix, iy) + float2(60.0);
    float2 h = h22(param) - float2(0.5);
    float3 m = fast::normalize(at + (float3(h.x, h.y, h.x * h.y) * 0.100000001490116119384765625));
    float param_1 = F.flow.w * 1.2000000476837158203125;
    float3 _1241 = at;
    float2 _1243 = _1241.xz * rot(param_1);
    at.x = _1243.x;
    at.z = _1243.y;
    float param_2 = -0.319999992847442626953125;
    float3 _1251 = at;
    float2 _1253 = _1251.yz * rot(param_2);
    at.y = _1253.x;
    at.z = _1253.y;
    float param_3 = F.flow.w * 1.2000000476837158203125;
    float3 _1263 = m;
    float2 _1265 = _1263.xz * rot(param_3);
    m.x = _1265.x;
    m.z = _1265.y;
    float param_4 = -0.319999992847442626953125;
    float3 _1272 = m;
    float2 _1274 = _1272.yz * rot(param_4);
    m.y = _1274.x;
    m.z = _1274.y;
    return m;
}

static inline __attribute__((always_inline))
float3 mirrorBall(thread const float2& p, constant Frame& F, thread float& PX)
{
    float3 rd = fast::normalize(float3(p, -3.2000000476837158203125));
    float3 ro = float3(0.0, 0.0, 3.2000000476837158203125);
    float3 t3 = ((sign(rd) * float3(3.400000095367431640625, 2.0, 3.2000000476837158203125)) - ro) / rd;
    float t = fast::min(t3.x, fast::min(t3.y, t3.z));
    float3 x = ro + (rd * t);
    float2 _9084;
    if (t == t3.x)
    {
        _9084 = x.zy;
    }
    else
    {
        float2 _9094;
        if (t == t3.y)
        {
            _9094 = x.xz;
        }
        else
        {
            _9094 = x.xy;
        }
        _9084 = _9094;
    }
    float2 g = _9084;
    float2 e = abs(fract(g * 1.25) - float2(0.5));
    float param = 0.0;
    float3 c = (pal(param, F) * 0.119999997317790985107421875) * (1.0 - (0.25 * smoothstep(0.4699999988079071044921875, 0.5, fast::max(e.x, e.y))));
    for (int k = 0; k < 4; k++)
    {
        int param_1 = k;
        float3 l = lamp(param_1) - x;
        int param_2 = k;
        int param_3 = k;
        c += (((lampCol(param_2) * lampLevel(param_3, F)) * 0.0350000001490116119384765625) / float3(0.4000000059604644775390625 + dot(l, l)));
    }
    c *= (0.3499999940395355224609375 + (0.64999997615814208984375 * smoothstep(0.0, 0.60000002384185791015625, (fast::min(3.400000095367431640625 - abs(x.x), fast::min(2.0 - abs(x.y), 3.2000000476837158203125 + x.z)) + (0.119999997317790985107421875 * float(t != t3.z))) + 0.0500000007450580596923828125)));
    float2 q = p - float2(0.0, 0.119999997317790985107421875);
    float r = length(q);
    if (r < 0.62000000476837158203125)
    {
        float3 n = float3(q / float2(0.62000000476837158203125), sqrt(fast::max(1.0 - ((r * r) / 0.38440001010894775390625), 0.0)));
        float3 m = n;
        float param_4 = 0.319999992847442626953125;
        float3 _9212 = m;
        float2 _9214 = _9212.yz * rot(param_4);
        m.y = _9214.x;
        m.z = _9214.y;
        float param_5 = (-F.flow.w) * 1.2000000476837158203125;
        float3 _9225 = m;
        float2 _9227 = _9225.xz * rot(param_5);
        m.x = _9227.x;
        m.z = _9227.y;
        float la = (asin(fast::clamp(m.y, -1.0, 1.0)) / 3.1415927410125732421875) * 22.0;
        float iy = floor(la);
        float nn = fast::max(4.0, floor(cos(((iy + 0.5) / 22.0) * 3.1415927410125732421875) * 44.0));
        float lx = (precise::atan2(m.z, m.x) / 6.283185482025146484375) * nn;
        float ix = floor(lx);
        float param_6 = ix;
        float param_7 = iy;
        float param_8 = nn;
        float3 param_9;
        float3 _9273 = facet(param_6, param_7, param_8, param_9, F);
        float3 at = param_9;
        float3 fn = _9273;
        float3 rr = reflect(rd, fn);
        float3 X = float3(0.0, 0.119999997317790985107421875, 0.0) + (at * 0.62000000476837158203125);
        float2 E = abs(float2(fract(lx), fract(la)) - float2(0.5));
        float gap = 1.0 - smoothstep(0.4000000059604644775390625, 0.4699999988079071044921875, fast::max(E.x, E.y));
        float3 param_10 = rr;
        float2 param_11 = float2(ix, iy);
        float3 k_1 = env(param_10, F) * (0.75 + (0.5 * h21(param_11)));
        for (int i = 0; i < 4; i++)
        {
            int param_12 = i;
            float param_13 = dot(rr, fast::normalize(lamp(param_12) - X));
            float s = sat(param_13);
            int param_14 = i;
            int param_15 = i;
            k_1 += ((lampCol(param_14) * lampLevel(param_15, F)) * ((pow(s, 220.0) * 14.0) + (pow(s, 24.0) * 0.800000011920928955078125)));
        }
        c = mix(c, mix(float3(0.00999999977648258209228515625), k_1, float3(gap)) * (0.25 + (0.75 * pow(n.z, 0.5))), float3(smoothstep(0.62000000476837158203125, 0.62000000476837158203125 - (PX * 2.0), r)));
    }
    float rod = smoothstep(PX * 2.0, 0.0, abs(q.x) - 0.006000000052154064178466796875) * step(0.62000000476837158203125, q.y);
    return mix(c, float3(0.3499999940395355224609375), float3(rod));
}

static inline __attribute__((always_inline))
void galaxyCam(thread float3& ro, thread float3& ta, constant Frame& F)
{
    ro = float3(sin(F.flow.w * 0.25) * 2.7000000476837158203125, 1.75 + (0.5 * sin(F.flow.x * 0.100000001490116119384765625)), cos(F.flow.w * 0.25) * 2.7000000476837158203125);
    ta = float3(0.0);
}

static inline __attribute__((always_inline))
float3 galaxy(thread const float2& p, constant Frame& F)
{
    float3 param;
    float3 param_1;
    galaxyCam(param, param_1, F);
    float3 ro = param;
    float3 ta = param_1;
    float param_2 = 0.25;
    float3 param_3 = ro;
    float3 param_4 = ta;
    float2 param_5 = rot(param_2) * p;
    float param_6 = 1.60000002384185791015625;
    float3 param_7;
    look3(param_3, param_4, param_5, param_6, param_7, F);
    float3 rd = param_7;
    float b = length(cross(rd, -ro));
    float2 param_8 = p;
    float param_9 = 24.0;
    float param_10 = 0.2199999988079071044921875;
    float2 param_11 = p + float2(4.0);
    float param_12 = 9.0;
    float param_13 = 0.100000001490116119384765625;
    float param_14 = 0.0;
    return (float3((stars(param_8, param_9, param_10, F) * 0.800000011920928955078125) + (stars(param_11, param_12, param_13, F) * 1.2999999523162841796875)) + (pal(param_14, F) * 0.039999999105930328369140625)) + ((float3(1.60000002384185791015625, 1.0499999523162841796875, 0.550000011920928955078125) * ((exp(((-b) * b) * 60.0) * 0.550000011920928955078125) + (exp((-b) * 7.0) * 0.1599999964237213134765625))) * ((0.800000011920928955078125 + (0.5 * F.tone.x)) + (0.5 * F.hit.x)));
}

static inline __attribute__((always_inline))
void shell(thread const int& b, thread float2& o, thread float& u, thread float& id, thread float& hue, constant Frame& F)
{
    float f = float(b);
    float T = (F.flow.x * 0.3300000131130218505859375) + (f / 10.0);
    id = floor(T);
    u = fract(T);
    float2 param = (float2(id, f) * 3.7000000476837158203125) + float2(1.0);
    float2 h = h22(param);
    o = float2((h.x - 0.5) * 2.7000000476837158203125, 0.0500000007450580596923828125 + (h.y * 0.62000000476837158203125));
    hue = h.x;
}

static inline __attribute__((always_inline))
float3 fireworks(thread const float2& p, constant Frame& F)
{
    float3 L = float3(0.0);
    bool m = p.y < (-0.7200000286102294921875);
    float2 _9471;
    if (m)
    {
        _9471 = float2(p.x + (0.02199999988079071044921875 * sin((p.y * 95.0) + (F.clock.x * 3.0))), (-1.440000057220458984375) - p.y);
    }
    else
    {
        _9471 = p;
    }
    float2 q = _9471;
    float2 param = (q * 2.2000000476837158203125) + float2(F.clock.x * 0.02999999932944774627685546875);
    int param_1 = 4;
    float _9505 = fbm(param, param_1);
    float cloud = 0.3499999940395355224609375 + _9505;
    float2 param_3;
    float param_4;
    float param_5;
    float param_6;
    for (int b = 0; b < 10; b++)
    {
        int param_2 = b;
        shell(param_2, param_3, param_4, param_5, param_6, F);
        float2 o = param_3;
        float u = param_4;
        float id = param_5;
        float hue = param_6;
        if (u < 0.180000007152557373046875)
        {
            continue;
        }
        float t = (u - 0.180000007152557373046875) * 3.0;
        float r = length(q - o);
        int param_7 = int(hue * 7.9899997711181640625);
        float param_8 = 0.36000001430511474609375;
        float3 k = palL(param_7, param_8);
        float param_9 = r;
        float param_10 = 0.0599999986588954925537109375;
        L += (((k * exp((-t) * 2.599999904632568359375)) * ((0.17000000178813934326171875 * exp((-r) * 2.2000000476837158203125)) * cloud)) + (((float3(1.60000002384185791015625, 1.39999997615814208984375, 1.10000002384185791015625) * glow(param_9, param_10)) * exp((-t) * 18.0)) * 3.0));
    }
    float2 param_11 = q;
    float param_12 = 20.0;
    float param_13 = 0.100000001490116119384765625;
    float3 c = (mix(float3(0.06599999964237213134765625, 0.010999999940395355224609375, 0.15399999916553497314453125), float3(0.0040000001899898052215576171875, 0.006000000052154064178466796875, 0.0199999995529651641845703125), float3(smoothstep(-0.800000011920928955078125, 0.60000002384185791015625, q.y))) + float3(stars(param_11, param_12, param_13, F) * 0.60000002384185791015625)) + L;
    float X = floor(q.x * 11.0);
    float param_14 = X + 40.0;
    float _9615 = h11(param_14);
    float H = (-0.670000016689300537109375) + (0.1599999964237213134765625 * _9615);
    if (q.y < H)
    {
        float2 w = float2(q.x * 66.0, q.y * 70.0);
        float2 f = abs(fract(w) - float2(0.5));
        float2 param_15 = floor(w);
        c = (float3(0.0040000001899898052215576171875, 0.0040000001899898052215576171875, 0.01200000010430812835693359375) + (L * 0.100000001490116119384765625)) + ((((float3(0.660000026226043701171875, 0.439999997615814208984375, 0.19249999523162841796875) * step(0.62000000476837158203125, h21(param_15))) * step(f.x, 0.300000011920928955078125)) * step(f.y, 0.300000011920928955078125)) * step(q.y, H - 0.014999999664723873138427734375));
    }
    float3 _9668;
    if (m)
    {
        float2 param_16 = float2(p.x * 9.0, (p.y * 120.0) - (F.clock.x * 2.0));
        _9668 = c * (0.3499999940395355224609375 + (0.1500000059604644775390625 * _noise(param_16)));
    }
    else
    {
        _9668 = c;
    }
    return _9668;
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
    float2 _9732;
    if (m)
    {
        _9732 = float2(p.x + (0.01200000010430812835693359375 * sin((p.y * 70.0) + (F.clock.x * 3.0))), fl + ((fl - p.y) * 1.35000002384185791015625));
    }
    else
    {
        _9732 = p;
    }
    float2 q = _9732;
    float x = ((q.x / asp) * 0.5) + 0.5;
    float n = 64.0;
    float i = floor(x * n);
    float f = fract(x * n);
    float side = abs((((i + 0.5) / n) * 2.0) - 1.0);
    float param_2 = side * 0.920000016689300537109375;
    float _9789 = specAt(param_2, F);
    float v = _9789;
    float H = 0.02999999932944774627685546875 + (0.800000011920928955078125 * v);
    float y = q.y - fl;
    float cell = floor(y / 0.034000001847743988037109375);
    float cy = fract(y / 0.034000001847743988037109375);
    float on = step(cell * 0.034000001847743988037109375, H);
    float led = (((smoothstep(0.100000001490116119384765625, 0.180000007152557373046875, f) * smoothstep(0.89999997615814208984375, 0.819999992847442626953125, f)) * smoothstep(0.119999997317790985107421875, 0.23999999463558197021484375, cy)) * smoothstep(0.959999978542327880859375, 0.839999973773956298828125, cy)) * step(0.0, y);
    int param_3 = 7;
    float param_4 = 0.36000001430511474609375 + (side * 0.5);
    float param_5 = y / 0.64999997615814208984375;
    float3 k = (mix(palL(param_3, param_4), mix(float3(1.2000000476837158203125, 0.25, 0.5), float3(1.2999999523162841796875, 1.0, 0.4000000059604644775390625), float3(side)), float3(sat(param_5))) * led) * ((on * (1.10000002384185791015625 + (0.800000011920928955078125 * F.hit.x))) + 0.0350000001490116119384765625);
    k += (((float3(1.39999997615814208984375) * led) * step(abs((cell * 0.034000001847743988037109375) - H), 0.0199999995529651641845703125)) * 1.0);
    float param_6 = x;
    float _9872 = waveAt(param_6, F);
    float w = _9872;
    float d = abs((q.y - 0.519999980926513671875) - (0.2599999904632568359375 * w)) / sqrt(1.0 + pow((dfdx(w) / PX) * 0.2599999904632568359375, 2.0));
    float param_7 = 0.3499999940395355224609375;
    float param_8 = d;
    float param_9 = 0.006000000052154064178466796875;
    float param_10 = d;
    float param_11 = 0.0350000001490116119384765625;
    k += (((hot(param_7, F) * ((glow(param_8, param_9) * 1.2999999523162841796875) + (glow(param_10, param_11) * 0.3499999940395355224609375))) * (1.0 + F.hit.x)) * float((!m) || true));
    float3 _9918;
    if (m)
    {
        _9918 = (k * 0.319999992847442626953125) * exp((p.y - fl) * 2.5);
    }
    else
    {
        _9918 = k;
    }
    return c + _9918;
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
    float2 param_5 = p;
    float param_6 = 20.0;
    float param_7 = 0.100000001490116119384765625;
    float3 bg = mix(float3(0.1143999993801116943359375, 0.0263999998569488525390625, 0.2199999988079071044921875), float3(0.0419999994337558746337890625, 0.007000000216066837310791015625, 0.097999997437000274658203125), float3(smoothstep(-0.100000001490116119384765625, 0.60000002384185791015625, p.y))) + float3(stars(param_5, param_6, param_7, F) * smoothstep(0.20000000298023223876953125, 0.699999988079071044921875, p.y));
    float t = 0.20000000298023223876953125;
    float h = 0.0;
    float y = 0.0;
    bool hit = false;
    int N = int(90.0 + (70.0 * F.show.w));
    float3 x = ro;
    float tp = t;
    float _10071;
    float _10135;
    for (int i = 0; i < N; i++)
    {
        x = ro + (rd * t);
        float2 g = float2((x.x * 0.36000001430511474609375) + 0.5, x.z * 0.36000001430511474609375);
        bool _10037 = g.y > 1.019999980926513671875;
        bool _10050;
        if (!_10037)
        {
            bool _10043 = x.y > 1.2999999523162841796875;
            bool _10049;
            if (_10043)
            {
                _10049 = rd.y > 0.0;
            }
            else
            {
                _10049 = _10043;
            }
            _10050 = _10049;
        }
        else
        {
            _10050 = _10037;
        }
        if (_10050)
        {
            break;
        }
        bool _10056 = g.x < 0.0;
        bool _10063;
        if (!_10056)
        {
            _10063 = g.x > 1.0;
        }
        else
        {
            _10063 = _10056;
        }
        bool _10070;
        if (!_10063)
        {
            _10070 = g.y < 0.0;
        }
        else
        {
            _10070 = _10063;
        }
        if (_10070)
        {
            _10071 = -0.0500000007450580596923828125;
        }
        else
        {
            float2 param_8 = g;
            _10071 = (ridge(param_8, uHist, uHistSmplr) * 0.85000002384185791015625) * (1.0 - (0.449999988079071044921875 * g.y));
        }
        h = _10071;
        if (x.y < h)
        {
            hit = true;
            for (int k = 0; k < 6; k++)
            {
                float tm = 0.5 * (t + tp);
                x = ro + (rd * tm);
                g = float2((x.x * 0.36000001430511474609375) + 0.5, x.z * 0.36000001430511474609375);
                bool _10120 = g.x < 0.0;
                bool _10127;
                if (!_10120)
                {
                    _10127 = g.x > 1.0;
                }
                else
                {
                    _10127 = _10120;
                }
                bool _10134;
                if (!_10127)
                {
                    _10134 = g.y < 0.0;
                }
                else
                {
                    _10134 = _10127;
                }
                if (_10134)
                {
                    _10135 = -0.0500000007450580596923828125;
                }
                else
                {
                    float2 param_9 = g;
                    _10135 = (ridge(param_9, uHist, uHistSmplr) * 0.85000002384185791015625) * (1.0 - (0.449999988079071044921875 * g.y));
                }
                float hm = _10135;
                if (x.y < hm)
                {
                    t = tm;
                }
                else
                {
                    tp = tm;
                }
            }
            x = ro + (rd * t);
            break;
        }
        tp = t;
        t += fast::max((x.y - h) * ((h < 0.0) ? 0.75 : 0.2800000011920928955078125), 0.0030000000260770320892333984375 + (0.0030000000260770320892333984375 * t));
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
    float2 param_10 = g_1 - float2(e, 0.0);
    float2 param_11 = g_1 + float2(e, 0.0);
    float2 param_12 = g_1 - float2(0.0, e);
    float2 param_13 = g_1 + float2(0.0, e);
    float3 n = fast::normalize(float3(ridge(param_10, uHist, uHistSmplr) - ridge(param_11, uHist, uHistSmplr), 2.2000000476837158203125 * e, ridge(param_12, uHist, uHistSmplr) - ridge(param_13, uHist, uHistSmplr)));
    float2 l = abs(fract(g_1 * float2(64.0, 32.0)) - float2(0.5));
    float gl = fast::max(smoothstep(0.4000000059604644775390625 - ((t * PX) * 24.0), 0.5, l.x) * 0.699999988079071044921875, smoothstep(0.37999999523162841796875 - ((t * PX) * 18.0), 0.5, l.y));
    bool _10267 = g_1.x > 0.0;
    bool _10273;
    if (_10267)
    {
        _10273 = g_1.x < 1.0;
    }
    else
    {
        _10273 = _10267;
    }
    bool _10279;
    if (_10273)
    {
        _10279 = g_1.y > 0.0;
    }
    else
    {
        _10279 = _10273;
    }
    bool on = _10279;
    if (h < 0.0)
    {
        float2 d2 = float2(fast::max(fast::max(-g_1.x, g_1.x - 1.0), 0.0), fast::max(-g_1.y, 0.0));
        float e2 = length(d2);
        float param_14 = 0.0;
        float param_15 = 0.100000001490116119384765625;
        float param_16 = e2;
        float param_17 = 0.006000000052154064178466796875;
        return mix(bg, (pal(param_14, F) * 0.0500000007450580596923828125) + (hot(param_15, F) * (((0.1599999964237213134765625 * exp((-e2) * 7.0)) * (1.0 + (2.0 * F.band.x))) + (0.5 * glow(param_16, param_17)))), float3(exp(((-t) * t) * 0.119999997317790985107421875)));
    }
    float3 heat = mix(mix(float3(0.16799999773502349853515625, 0.0280000008642673492431640625, 0.3919999897480010986328125), float3(0.519999980926513671875, 0.119999997317790985107421875, 1.0), float3(smoothstep(0.0, 0.2199999988079071044921875, h))), mix(float3(1.0, 0.07999999821186065673828125, 0.5), float3(1.0, 0.60000002384185791015625, 0.1599999964237213134765625), float3(smoothstep(0.3499999940395355224609375, 0.699999988079071044921875, h))), float3(smoothstep(0.180000007152557373046875, 0.4199999868869781494140625, h)));
    float param_18 = dot(n, float3(0.40824830532073974609375, 0.8164966106414794921875, -0.40824830532073974609375));
    float3 c = heat * (0.119999997317790985107421875 + (0.75 * sat(param_18)));
    if (on)
    {
        c += (((heat + float3(0.119999997317790985107421875)) * gl) * (0.300000011920928955078125 + (2.7999999523162841796875 * h)));
    }
    if (g_1.y < 0.006000000052154064178466796875)
    {
        float param_19 = 0.36000001430511474609375;
        c = (pal(param_19, F) * 0.100000001490116119384765625) * (0.4000000059604644775390625 + h);
    }
    else
    {
        c += (((float3(1.2999999523162841796875) * exp((-g_1.y) * 60.0)) * float(on)) * (0.300000011920928955078125 + h));
    }
    return mix(bg, c, float3(exp(((-t) * t) * 0.100000001490116119384765625)));
}

static inline __attribute__((always_inline))
float gasAt(thread const float3& x, constant Frame& F)
{
    float3 param = x * 1.5;
    float3 param_1 = ((x * 3.2999999523162841796875) + float3(4.0)) + float3(F.flow.x * 0.100000001490116119384765625);
    float3 param_2 = (x * 7.099999904632568359375) - float3(F.flow.x * 0.119999997317790985107421875);
    float n = ((vnoise(param) * 0.550000011920928955078125) + (vnoise(param_1) * 0.2800000011920928955078125)) + ((vnoise(param_2) * 0.17000000178813934326171875) * (1.0 + F.band.z));
    return smoothstep(0.5 - (0.0500000007450580596923828125 * F.tone.x), 0.800000011920928955078125, n);
}

static inline __attribute__((always_inline))
float gasLow(thread const float3& x, constant Frame& F)
{
    float3 param = x * 1.5;
    float3 param_1 = ((x * 3.2999999523162841796875) + float3(4.0)) + float3(F.flow.x * 0.100000001490116119384765625);
    return smoothstep(0.36000001430511474609375, 0.62000000476837158203125, (vnoise(param) * 0.550000011920928955078125) + (vnoise(param_1) * 0.2800000011920928955078125));
}

static inline __attribute__((always_inline))
float3 nebula(thread const float2& p, constant Frame& F, thread float4& gl_FragCoord)
{
    float param = F.flow.w * 0.20000000298023223876953125;
    float2x2 R = rot(param);
    float3 ro = float3(0.300000011920928955078125 * sin(F.flow.x * 0.20000000298023223876953125), 0.20000000298023223876953125 * cos(F.flow.x * 0.17000000178813934326171875), F.flow.x * 0.449999988079071044921875);
    float3 rd = fast::normalize(float3(R * p, 1.35000002384185791015625));
    float2 sp = float2(0.25 * sin(F.flow.x * 0.20000000298023223876953125), 0.119999997317790985107421875);
    float3 star = ro + (fast::normalize(float3(R * sp, 1.35000002384185791015625)) * 2.099999904632568359375);
    float3 c = float3(0.0);
    float T = 1.0;
    float Ts = 1.0;
    int N = int(22.0 + (18.0 * F.show.w));
    float dt = 3.7999999523162841796875 / float(N);
    float2 param_1 = gl_FragCoord.xy + float2(fract(F.clock.x) * 61.0);
    float t = 0.20000000298023223876953125 + (dt * h21(param_1));
    for (int i = 0; i < N; i++)
    {
        float3 x = ro + (rd * t);
        float3 param_2 = x;
        float d = gasAt(param_2, F);
        if (t < 2.099999904632568359375)
        {
            Ts *= exp(((-d) * dt) * 4.0);
        }
        if (d > 0.00200000009499490261077880859375)
        {
            float3 l = star - x;
            float D = length(l);
            float tau = 0.0;
            float ds = fast::min(D, 1.5) / 5.0;
            l /= float3(D);
            for (int k = 0; k < 5; k++)
            {
                float3 param_3 = x + ((l * (float(k) + 0.5)) * ds);
                tau += (gasLow(param_3, F) * ds);
            }
            float mu = dot(rd, l);
            float param_4 = 0.5 + (0.5 * mu);
            float ph = 0.449999988079071044921875 + (0.75 * pow(sat(param_4), 6.0));
            float param_5 = 0.36000001430511474609375;
            float3 param_6 = (x * 0.800000011920928955078125) + float3(17.0);
            float3 param_7 = (x * 1.10000002384185791015625) + float3(7.0);
            float param_8 = (vnoise(param_7) * 2.599999904632568359375) - 1.25;
            float3 k_1 = mix(mix(pal(param_5, F), float3(1.0, 0.07999999821186065673828125, 0.5), float3(smoothstep(0.36000001430511474609375, 0.579999983310699462890625, vnoise(param_6)))), float3(0.5, 0.7799999713897705078125, 1.0), float3(sat(param_8)));
            float3 S = k_1 * (((((float3(1.0, 0.930000007152557373046875, 0.85000002384185791015625) * exp((-tau) * 4.5)) * ph) * (3.2000000476837158203125 + (2.0 * F.hit.x))) / float3(0.3499999940395355224609375 + (D * D))) + float3(0.17000000178813934326171875));
            float a = 1.0 - exp(((-d) * dt) * 7.0);
            c += (S * (T * a));
            T *= (1.0 - a);
            if (T < 0.0199999995529651641845703125)
            {
                break;
            }
        }
        t += dt;
    }
    float2 param_9 = p + float2(F.flow.x * 0.00999999977648258209228515625);
    float param_10 = 18.0;
    float param_11 = 0.20000000298023223876953125;
    float param_12 = 0.0199999995529651641845703125;
    c += ((float3(stars(param_9, param_10, param_11, F) * 1.39999997615814208984375) + (pal(param_12, F) * 0.119999997317790985107421875)) * T);
    float r = length(p - sp);
    float param_13 = r;
    float param_14 = 0.0199999995529651641845703125;
    float param_15 = 0.5;
    return c + ((((float3(1.39999997615814208984375, 1.2000000476837158203125, 1.0) * glow(param_13, param_14)) * (1.0 + (2.5 * F.hit.x))) + ((hot(param_15, F) * exp((-r) * 5.0)) * 0.300000011920928955078125)) * Ts);
}

static inline __attribute__((always_inline))
float3 rainbow(thread const float& t)
{
    return float3(0.5) + (cos((float3(t) + float3(0.0, 0.3300000131130218505859375, 0.670000016689300537109375)) * 6.283185482025146484375) * 0.5);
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
        float h = 0.104999996721744537353515625 + (0.02999999932944774627685546875 * z);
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
    for (int i_1 = 0; i_1 < 18; i_1++)
    {
        float f_1 = float(i_1);
        float a_1 = (F.clock.x * 1.10000002384185791015625) + (f_1 * 0.3499999940395355224609375);
        float3 o = float3(1.4500000476837158203125 * sin(a_1 * 0.699999988079071044921875), (0.60000002384185791015625 * sin((a_1 * 1.2999999523162841796875) + 0.5)) + 0.0500000007450580596923828125, cos(a_1));
        float R = (0.0599999986588954925537109375 + (0.02199999988079071044921875 * o.z)) + (0.0199999995529651641845703125 * F.hit.x);
        float2 d_1 = (p - o.xy) / float2(R);
        float q = dot(d_1, d_1);
        if (q < 1.0)
        {
            float3 n = float3(d_1, sqrt(1.0 - q));
            float param_15 = dot(n, float3(-0.4920678436756134033203125, 0.59048140048980712890625, 0.639688193798065185546875));
            float l_1 = sat(param_15);
            float param_16 = (f_1 / 18.0) + (F.clock.x * 0.100000001490116119384765625);
            c = mix(c, (rainbow(param_16) * (0.119999997317790985107421875 + (0.949999988079071044921875 * l_1))) + (float3(1.39999997615814208984375) * pow(l_1, 30.0)), float3(smoothstep(1.0, 0.87999999523162841796875, q)));
        }
    }
    float bd = step(0.8849999904632568359375, abs(p.y));
    float param_17 = (y * 1.7999999523162841796875) + (F.clock.x * 0.60000002384185791015625);
    float3 rb = (rainbow(param_17) * 0.449999988079071044921875) * (0.5 + (0.5 * F.clock.y));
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
                float param_7 = w * 0.699999988079071044921875;
                float param_8 = sat(param_7);
                float param_9 = 1.7000000476837158203125 + (p.y * 0.300000011920928955078125);
                k *= mix(float3(1.0), film(param_8, param_9) * 1.60000002384185791015625, float3(0.4000000059604644775390625));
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
        bool _11677 = r > 9.0;
        bool _11684;
        if (_11677)
        {
            _11684 = dot(x, v) > 0.0;
        }
        else
        {
            _11684 = _11677;
        }
        if (_11684)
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
                float _11788 = fbm(param_6, param_7);
                float n = _11788;
                int param_8 = int((R - 2.2000000476837158203125) * 12.0);
                float _11808 = spec(param_8, F);
                float dn = (smoothstep(2.2000000476837158203125, 2.75, R) * smoothstep(5.599999904632568359375, 3.2999999523162841796875, R)) * ((0.0500000007450580596923828125 + (((2.0 * n) * n) * n)) + (0.300000011920928955078125 * _11808));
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
        float _11919 = fbm(param_18, param_19);
        c += ((float3((stars(param_11, param_12, param_13, F) * 1.60000002384185791015625) + stars(param_14, param_15, param_16, F)) + ((pal(param_17, F) * 0.449999988079071044921875) * pow(_11919, 2.599999904632568359375))) * T);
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
        float _11995 = map(param_5, F, matId);
        float d = _11995;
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
        float3 _12040 = normal(param_7, param_8, F, matId);
        float3 n = _12040;
        float3 L = (ro + float3(0.0, 0.0, 2.599999904632568359375)) - x;
        float ll = length(L);
        L /= float3(ll);
        float param_9 = dot(n, L);
        float df = sat(param_9);
        float3 param_10 = x;
        float3 param_11 = n;
        float _12065 = ao(param_10, param_11, F, matId);
        float a = _12065;
        float3 param_12 = x * 2.0;
        float param_13 = (0.2199999988079071044921875 + (0.100000001490116119384765625 * sin(x.z * 0.5))) + (0.20000000298023223876953125 * vnoise(param_12));
        float3 al = pal(param_13, F);
        float param_14 = dot(reflect(rd, n), L);
        c = ((((al * al) * (0.100000001490116119384765625 + ((2.599999904632568359375 * df) / (1.0 + ((0.3499999940395355224609375 * ll) * ll))))) * a) * smoothstep(0.0, 1.60000002384185791015625, t)) + (((float3(1.2999999523162841796875, 1.2000000476837158203125, 1.10000002384185791015625) * pow(sat(param_14), 28.0)) * 0.3499999940395355224609375) * a);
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
    float _12303 = fbm(param_1, param_2);
    float cl = _12303;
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
    float3 _12352 = rd;
    float2 _12354 = _12352.xy * rot(param);
    rd.x = _12354.x;
    rd.y = _12354.y;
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
        float _12415 = sea(param_6, param_7, F);
        float d = x.y - _12415;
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
    float _12461 = sea(param_8, param_9, F);
    float h = _12461;
    float2 param_10 = x_1.xz + float2(e, 0.0);
    int param_11 = o;
    float _12472 = sea(param_10, param_11, F);
    float2 param_12 = x_1.xz + float2(0.0, e);
    int param_13 = o;
    float _12484 = sea(param_12, param_13, F);
    float3 n = fast::normalize(float3(h - _12472, e, h - _12484));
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
        float a = dot(_12613[i], rd);
        float b = dot(_12613[i], ro);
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
    float3 n0 = _12613[f0] * g0;
    float3 n1 = _12613[f1] * g1;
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
    float fall = fract(F.flow.x * 0.4199999868869781494140625);
    float bob = (4.0 * fall) * (1.0 - fall);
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
    float2 _12951;
    float3 _13051;
    for (int i = 0; i < 2; i++)
    {
        if (i == 0)
        {
            _12951 = p - float2(1.14999997615814208984375 * cos(F.flow.x * 0.4000000059604644775390625), 0.449999988079071044921875 + (0.20000000298023223876953125 * sin(F.flow.x * 0.699999988079071044921875)));
        }
        else
        {
            _12951 = q;
        }
        float2 qq = _12951;
        float3 ro = float3(0.0, 0.0, 3.599999904632568359375);
        float3 rd = fast::normalize(float3(qq, -1.89999997615814208984375));
        if (i == 0)
        {
            float3 _12985 = ro;
            float2 _12987 = _12985.xz * B;
            ro.x = _12987.x;
            ro.z = _12987.y;
            float3 _12993 = ro;
            float2 _12995 = _12993.yz * A;
            ro.y = _12995.x;
            ro.z = _12995.y;
            float3 _13001 = rd;
            float2 _13003 = _13001.xz * B;
            rd.x = _13003.x;
            rd.z = _13003.y;
            float3 _13009 = rd;
            float2 _13011 = _13009.yz * A;
            rd.y = _13011.x;
            rd.z = _13011.y;
        }
        else
        {
            float3 _13018 = ro;
            float2 _13020 = _13018.xz * A;
            ro.x = _13020.x;
            ro.z = _13020.y;
            float3 _13026 = ro;
            float2 _13028 = _13026.yz * B;
            ro.y = _13028.x;
            ro.z = _13028.y;
            float3 _13034 = rd;
            float2 _13036 = _13034.xz * A;
            rd.x = _13036.x;
            rd.z = _13036.y;
            float3 _13042 = rd;
            float2 _13044 = _13042.yz * B;
            rd.y = _13044.x;
            rd.z = _13044.y;
        }
        if (i == 0)
        {
            float param_5 = 0.75;
            float3 param_6 = ro;
            float3 param_7 = rd;
            float3 param_8 = c;
            float param_9 = 0.3400000035762786865234375;
            float3 param_10 = hot(param_5, F);
            float3 param_11 = float3(1.0, 0.60000002384185791015625, 0.1599999964237213134765625);
            _13051 = glenzBody(param_6, param_7, param_8, param_9, param_10, param_11, F);
        }
        else
        {
            float3 param_12 = ro;
            float3 param_13 = rd;
            float3 param_14 = c;
            float param_15 = 0.920000016689300537109375 + (0.0599999986588954925537109375 * F.hit.x);
            float3 param_16 = float3(1.2000000476837158203125, 0.09600000083446502685546875, 0.60000002384185791015625);
            float3 param_17 = float3(0.375999987125396728515625, 0.61000001430511474609375, 1.0);
            _13051 = glenzBody(param_12, param_13, param_14, param_15, param_16, param_17, F);
        }
        c = _13051;
    }
    return c;
}

fragment scene_fs_out scene_fs(scene_fs_in in [[stage_in]], constant Frame& F [[buffer(0)]], texture2d<uint> uText [[texture(1)]], texture2d_array<float> uLogo [[texture(2)]], texture2d<float> uHist [[texture(3)]], texture2d<float> uSim [[texture(4)]], sampler uTextSmplr [[sampler(1)]], sampler uLogoSmplr [[sampler(2)]], sampler uHistSmplr [[sampler(3)]], sampler uSimSmplr [[sampler(4)]], float4 gl_FragCoord [[position]])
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
            float3 _13155 = balls(param_2, F, matId);
            c = _13155;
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
            float3 _13167 = fractal(param_5, F, matId);
            c = _13167;
            break;
        }
        case 6:
        {
            float2 param_6 = p;
            float3 _13171 = gridScene(param_6, F, PX);
            c = _13171;
            break;
        }
        case 7:
        {
            float2 param_7 = p;
            float3 _13175 = rings(param_7, F, matId);
            c = _13175;
            break;
        }
        case 8:
        {
            float2 param_8 = p;
            float3 _13179 = kaleido(param_8, F);
            c = _13179;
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
            c = fire(param_10, F, in.uv, uSim, uSimSmplr);
            break;
        }
        case 11:
        {
            float2 param_11 = p;
            c = interference(param_11, F, in.uv, uSim, uSimSmplr);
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
            c = fluid(param_16, F, in.uv, uSim, uSimSmplr);
            break;
        }
        case 17:
        {
            float2 param_17 = p;
            float3 _13215 = icosa(param_17, F, matId);
            c = _13215;
            break;
        }
        case 18:
        {
            float2 param_18 = p;
            c = warpScene(param_18, F, PX);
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
            float3 _13239 = quantum(param_23, F, matId);
            c = _13239;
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
            c = fireworks(param_26, F);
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
            float3 _13279 = cavern(param_33, F, matId);
            c = _13279;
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

