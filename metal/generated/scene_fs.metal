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
constant bool _2177 = (kScene == 2);
constant bool _2284 = (kScene == 5);
constant bool _2297 = (kScene == 7);
constant bool _2414 = (kScene == 17);
constant bool _2624 = (kScene == 23);
constant bool _2701 = (kScene == 33);
constant bool _2975 = (kScene == 2);
constant bool _2982 = (kScene == 7);
constant bool _3031 = (kScene == 2);
constant bool _3032 = (kScene == 7);
constant bool _3033 = (_3031 || _3032);
constant bool _3106 = (kScene == 7);
constant bool _3108 = (kScene == 2);
constant bool _3269 = (kScene == 17);
constant float _3270 = _3269 ? 0.3499999940395355224609375 : 0.550000011920928955078125;
constant bool _3289 = (kScene == 7);
constant bool _3290 = (kScene == 17);
constant bool _3291 = (_3289 || _3290);
constant bool _3317 = (kScene == 17);
constant bool _5401 = (kScene == 5);
constant bool3 _5402 = bool3(_5401, _5401, _5401);
constant float3 _5403 = float3(_5402.x ? float3(1.0, 0.7200000286102294921875, 0.2199999988079071044921875).x : float3(1.0, 0.60000002384185791015625, 0.1599999964237213134765625).x, _5402.y ? float3(1.0, 0.7200000286102294921875, 0.2199999988079071044921875).y : float3(1.0, 0.60000002384185791015625, 0.1599999964237213134765625).y, _5402.z ? float3(1.0, 0.7200000286102294921875, 0.2199999988079071044921875).z : float3(1.0, 0.60000002384185791015625, 0.1599999964237213134765625).z);
constant bool _14563 = (kScene == 39);
constant bool _14578 = (kScene == 39);

constant spvUnsafeArray<float3, 8> _1017 = spvUnsafeArray<float3, 8>({ float3(0.100000001490116119384765625, 0.0199999995529651641845703125, 0.3499999940395355224609375), float3(0.00999999977648258209228515625, 0.0500000007450580596923828125, 0.2199999988079071044921875), float3(0.180000007152557373046875, 0.00999999977648258209228515625, 0.0199999995529651641845703125), float3(0.0199999995529651641845703125, 0.100000001490116119384765625, 0.20000000298023223876953125), float3(0.119999997317790985107421875, 0.0199999995529651641845703125, 0.2800000011920928955078125), float3(0.00999999977648258209228515625, 0.100000001490116119384765625, 0.119999997317790985107421875), float3(0.100000001490116119384765625, 0.02999999932944774627685546875, 0.14000000059604644775390625), float3(0.02999999932944774627685546875, 0.039999999105930328369140625, 0.1599999964237213134765625) });
constant spvUnsafeArray<float3, 8> _1039 = spvUnsafeArray<float3, 8>({ float3(1.0, 0.07999999821186065673828125, 0.5), float3(0.039999999105930328369140625, 0.4000000059604644775390625, 1.0), float3(1.0, 0.14000000059604644775390625, 0.0199999995529651641845703125), float3(0.039999999105930328369140625, 0.89999997615814208984375, 0.519999980926513671875), float3(0.519999980926513671875, 0.119999997317790985107421875, 1.0), float3(0.449999988079071044921875, 1.0, 0.100000001490116119384765625), float3(1.0, 0.2800000011920928955078125, 0.4000000059604644775390625), float3(0.949999988079071044921875, 0.20000000298023223876953125, 0.800000011920928955078125) });
constant spvUnsafeArray<float3, 8> _1062 = spvUnsafeArray<float3, 8>({ float3(1.0, 0.60000002384185791015625, 0.1599999964237213134765625), float3(0.5, 0.939999997615814208984375, 1.0), float3(1.0, 0.7200000286102294921875, 0.2199999988079071044921875), float3(0.4199999868869781494140625, 0.3400000035762786865234375, 1.0), float3(1.0, 0.699999988079071044921875, 0.2800000011920928955078125), float3(0.0, 0.7200000286102294921875, 0.87999999523162841796875), float3(0.5, 0.7799999713897705078125, 1.0), float3(0.1500000059604644775390625, 0.800000011920928955078125, 1.0) });
constant spvUnsafeArray<float3, 12> _6863 = spvUnsafeArray<float3, 12>({ float3(0.0, 0.52569997310638427734375, 0.85070002079010009765625), float3(0.0, -0.52569997310638427734375, 0.85070002079010009765625), float3(0.0, 0.52569997310638427734375, -0.85070002079010009765625), float3(0.0, -0.52569997310638427734375, -0.85070002079010009765625), float3(0.52569997310638427734375, 0.85070002079010009765625, 0.0), float3(-0.52569997310638427734375, 0.85070002079010009765625, 0.0), float3(0.52569997310638427734375, -0.85070002079010009765625, 0.0), float3(-0.52569997310638427734375, -0.85070002079010009765625, 0.0), float3(0.85070002079010009765625, 0.0, 0.52569997310638427734375), float3(0.85070002079010009765625, 0.0, -0.52569997310638427734375), float3(-0.85070002079010009765625, 0.0, 0.52569997310638427734375), float3(-0.85070002079010009765625, 0.0, -0.52569997310638427734375) });
constant spvUnsafeArray<float3, 10> _12799 = spvUnsafeArray<float3, 10>({ float3(0.57735002040863037109375), float3(-0.57735002040863037109375, 0.57735002040863037109375, 0.57735002040863037109375), float3(0.57735002040863037109375, -0.57735002040863037109375, 0.57735002040863037109375), float3(0.57735002040863037109375, 0.57735002040863037109375, -0.57735002040863037109375), float3(0.0, 0.35681998729705810546875, 0.9341700077056884765625), float3(0.0, -0.35681998729705810546875, 0.9341700077056884765625), float3(0.9341700077056884765625, 0.0, 0.35681998729705810546875), float3(0.9341700077056884765625, 0.0, -0.35681998729705810546875), float3(0.35681998729705810546875, 0.9341700077056884765625, 0.0), float3(-0.35681998729705810546875, 0.9341700077056884765625, 0.0) });
constant spvUnsafeArray<float, 6> _19088 = spvUnsafeArray<float, 6>({ 30.8999996185302734375, 27.3999996185302734375, 33.299999237060546875, 30.8999996185302734375, 39.799999237060546875, 35.0 });
constant spvUnsafeArray<int, 6> _19207 = spvUnsafeArray<int, 6>({ 0, 2, 6, 7, 4, 5 });
constant spvUnsafeArray<int, 6> _19218 = spvUnsafeArray<int, 6>({ 6, 3, 7, 3, 2, 0 });
constant spvUnsafeArray<float, 6> _19312 = spvUnsafeArray<float, 6>({ 7488.0, 10151.0, 35147.0, 13910.0, 53357.0, 11423.0 });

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
    float3 a = _1017[l];
    float3 b = _1039[l];
    float3 c = _1062[l];
    float f = smoothstep(0.0, 1.0, fract(x));
    float3 _1073;
    if (x < 1.0)
    {
        _1073 = mix(a, b, float3(f));
    }
    else
    {
        float3 _1084;
        if (x < 2.0)
        {
            _1084 = mix(b, c, float3(f));
        }
        else
        {
            _1084 = mix(c, a, float3(f));
        }
        _1073 = _1084;
    }
    return _1073;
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
    return mix(_1039[l], _1062[l], float3(0.5 + (0.5 * sin(6.283185482025146484375 * t))));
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
    float3 _3374 = float3(u + float2(ca, 0.0), layer);
    float3 _3382 = float3(u, layer);
    float3 _3393 = float3(u - float2(ca, 0.0), layer);
    return float3(uLogo.sample(uLogoSmplr, _3374.xy, uint(round(_3374.z))).x, uLogo.sample(uLogoSmplr, _3382.xy, uint(round(_3382.z))).y, uLogo.sample(uLogoSmplr, _3393.xy, uint(round(_3393.z))).z);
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
    bool _1418 = c.x < 0;
    bool _1426;
    if (!_1418)
    {
        _1426 = c.x > 4;
    }
    else
    {
        _1426 = _1418;
    }
    bool _1433;
    if (!_1426)
    {
        _1433 = c.y < 0;
    }
    else
    {
        _1433 = _1426;
    }
    bool _1441;
    if (!_1433)
    {
        _1441 = c.y > 6;
    }
    else
    {
        _1441 = _1433;
    }
    if (_1441)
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
    bool _1461 = ch == 0;
    bool _1469;
    if (!_1461)
    {
        _1469 = q.x < (-1.0);
    }
    else
    {
        _1469 = _1461;
    }
    bool _1477;
    if (!_1469)
    {
        _1477 = q.x > 6.0;
    }
    else
    {
        _1477 = _1469;
    }
    bool _1484;
    if (!_1477)
    {
        _1484 = q.y < (-1.0);
    }
    else
    {
        _1484 = _1477;
    }
    bool _1491;
    if (!_1484)
    {
        _1491 = q.y > 8.0;
    }
    else
    {
        _1491 = _1484;
    }
    if (_1491)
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
    bool _1577 = (c < 0) || (c >= n);
    bool _1584;
    if (!_1577)
    {
        _1584 = q.y < (-1.0);
    }
    else
    {
        _1584 = _1577;
    }
    bool _1591;
    if (!_1584)
    {
        _1591 = q.y > 8.0;
    }
    else
    {
        _1591 = _1584;
    }
    if (_1591)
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
                        float _3683 = h11(param_2);
                        q.x += ((((_3683 - 0.5) * a) * 0.699999988079071044921875) * (1.0 - a));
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
        c = mix(c, (_1017[look(param_17, F)] * 0.60000002384185791015625) * ex, float3(step(0.0500000007450580596923828125, ex) * hold));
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
    float _4012;
    if (id.x < 8.0)
    {
        _4012 = id.x;
    }
    else
    {
        _4012 = 15.0 - id.x;
    }
    float2 param_3 = id;
    int param_4 = (int(_4012) * 6) + int(h21(param_3) * 6.0);
    float _4032 = spec(param_4, F);
    float lv = _4032;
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
    float _822 = h31(param);
    float3 param_1 = i + float3(1.0, 0.0, 0.0);
    float _827 = h31(param_1);
    float3 param_2 = i + float3(0.0, 1.0, 0.0);
    float _835 = h31(param_2);
    float3 param_3 = i + float3(1.0, 1.0, 0.0);
    float _840 = h31(param_3);
    float3 param_4 = i + float3(0.0, 0.0, 1.0);
    float _851 = h31(param_4);
    float3 param_5 = i + float3(1.0, 0.0, 1.0);
    float _856 = h31(param_5);
    float3 param_6 = i + float3(0.0, 1.0, 1.0);
    float _864 = h31(param_6);
    float3 param_7 = i + float3(1.0);
    float _869 = h31(param_7);
    return mix(mix(mix(_822, _827, f.x), mix(_835, _840, f.x), f.y), mix(mix(_851, _856, f.x), mix(_864, _869, f.x), f.y), f.z);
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
    if (_2177)
    {
        float S = 9.9999997473787516355514526367188e-06;
        for (int i = 0; i < 8; i++)
        {
            float f = float(i);
            float3 c = p - ((float3(sin((F.flow.x * (0.5 + (f * 0.070000000298023223876953125))) + (f * 2.099999904632568359375)), 0.550000011920928955078125 * sin((F.flow.x * (0.430000007152557373046875 + (f * 0.0900000035762786865234375))) + (f * 1.2999999523162841796875)), cos((F.flow.x * (0.38999998569488525390625 + (f * 0.0500000007450580596923828125))) + (f * 2.7000000476837158203125))) * float3(1.35000002384185791015625, 1.0499999523162841796875, 1.14999997615814208984375)) * (1.0 + (0.25 * F.hit.x)));
            int param = i * 4;
            float _2251 = spec(param, F);
            float r = (0.3300000131130218505859375 + (0.07999999821186065673828125 * sin(f * 1.89999997615814208984375))) + (0.119999997317790985107421875 * _2251);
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
    if (_2284)
    {
        float3 param_1 = p;
        float param_2;
        float _2292 = mapBulb(param_1, param_2, F);
        float tr = param_2;
        float d_1 = _2292;
        matId = tr;
        return d_1;
    }
    if (_2297)
    {
        float3 q = p;
        float param_3 = F.flow.w * 0.5;
        float3 _2307 = q;
        float2 _2309 = _2307.xz * rot(param_3);
        q.x = _2309.x;
        q.z = _2309.y;
        float d_2 = 1000.0;
        for (int i_1 = 0; i_1 < 4; i_1++)
        {
            float param_4 = (F.flow.x * 0.20999999344348907470703125) + 0.60000002384185791015625;
            float3 _2330 = q;
            float2 _2332 = _2330.xy * rot(param_4);
            q.x = _2332.x;
            q.y = _2332.y;
            float param_5 = 0.89999997615814208984375;
            float3 _2339 = q;
            float2 _2341 = _2339.yz * rot(param_5);
            q.y = _2341.x;
            q.z = _2341.y;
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
    if (_2414)
    {
        float3 q_1 = p;
        float param_6 = F.flow.x * 0.310000002384185791015625;
        float3 _2425 = q_1;
        float2 _2427 = _2425.xy * rot(param_6);
        q_1.x = _2427.x;
        q_1.y = _2427.y;
        float param_7 = F.flow.w;
        float3 _2436 = q_1;
        float2 _2438 = _2436.xz * rot(param_7);
        q_1.x = _2438.x;
        q_1.z = _2438.y;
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
        float _2499;
        if (v.x >= m1)
        {
            _2499 = -9.0;
        }
        else
        {
            _2499 = v.x;
        }
        float _2511;
        if (v.y >= m1)
        {
            _2511 = -9.0;
        }
        else
        {
            _2511 = v.y;
        }
        float _2522;
        if (v.z >= m1)
        {
            _2522 = -9.0;
        }
        else
        {
            _2522 = v.z;
        }
        float _2533;
        if (v.w >= m1)
        {
            _2533 = -9.0;
        }
        else
        {
            _2533 = v.w;
        }
        float4 w = float4(_2499, _2511, _2522, _2533);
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
    if (_2624)
    {
        float param_14 = F.flow.x * 0.17000000178813934326171875;
        float3 _2633 = p;
        float2 _2635 = _2633.xy * rot(param_14);
        p.x = _2635.x;
        p.y = _2635.y;
        float param_15 = F.flow.w * 0.699999988079071044921875;
        float3 _2645 = p;
        float2 _2647 = _2645.xz * rot(param_15);
        p.x = _2647.x;
        p.z = _2647.y;
        float a_3 = precise::atan2(p.z, p.x);
        float2 k_1 = float2(length(p.xz) - 1.0499999523162841796875, p.y);
        float param_16 = a_3 * 1.5;
        k_1 *= rot(param_16);
        k_1.x = abs(k_1.x) - 0.36000001430511474609375;
        return (((length(k_1) - 0.17499999701976776123046875) - (0.0040000001899898052215576171875 * sin((a_3 * 36.0) + (F.flow.z * 5.0)))) - (0.039999999105930328369140625 * F.tone.x)) * 0.62000000476837158203125;
    }
    if (_2701)
    {
        float3 param_17 = p;
        float param_18 = 1.5499999523162841796875;
        float param_19 = 0.2800000011920928955078125;
        float _2710 = gyroid(param_17, param_18, param_19);
        float d_4 = _2710;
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
        float _2819 = map(param, F, matId);
        float d = _2819;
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
    float _2761 = map(param, F, matId);
    float3 param_1 = p + (k.yyx * e);
    float _2772 = map(param_1, F, matId);
    float3 param_2 = p + (k.yxy * e);
    float _2784 = map(param_2, F, matId);
    float3 param_3 = p + (k.xxx * e);
    float _2796 = map(param_3, F, matId);
    return fast::normalize((((k.xyy * _2761) + (k.yyx * _2772)) + (k.yxy * _2784)) + (k.xxx * _2796));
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
        float _2910 = map(param, F, matId);
        o += ((h - _2910) * s);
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
        float _2862 = map(param, F, matId);
        float d = _2862;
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
    float _2942 = march(param, param_1, param_2, param_3, F, matId);
    float t = _2942;
    if (t < 0.0)
    {
        return bg;
    }
    float3 x = ro + (rd * t);
    float3 param_4 = x;
    float _2957 = map(param_4, F, matId);
    float m = matId;
    float3 param_5 = x;
    float param_6 = 0.00150000001303851604461669921875 + (0.00039999998989515006542205810546875 * t);
    float3 _2969 = normal(param_5, param_6, F, matId);
    float3 n = _2969;
    float3 L = float3(0.566314995288848876953125, 0.7550866603851318359375, -0.3303504288196563720703125);
    bool _2978 = _2975 && (m > 0.5);
    bool _2986;
    if (!_2978)
    {
        _2986 = _2982 && (m == 1.0);
    }
    else
    {
        _2986 = _2978;
    }
    if (_2986)
    {
        n = float3(0.0, 1.0, 0.0);
    }
    float3 r = reflect(rd, n);
    float param_7 = dot(n, -rd);
    float fr = pow(1.0 - sat(param_7), 5.0);
    float3 param_8 = x;
    float3 param_9 = n;
    float _3007 = ao(param_8, param_9, F, matId);
    float a = _3007;
    float param_10 = dot(n, L);
    float df = sat(param_10);
    if (df > 0.0)
    {
        float3 param_11 = x + (n * 0.00999999977648258209228515625);
        float3 param_12 = L;
        float param_13 = 5.0;
        float _3026 = shadow(param_11, param_12, param_13, F, matId);
        df *= _3026;
    }
    bool floorHit = _3033 && (m == 1.0);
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
    float3 _3093;
    if (floorHit)
    {
        float3 param_17 = r;
        _3093 = backdrop(param_17, F) * 1.39999997615814208984375;
    }
    else
    {
        float3 param_18 = r;
        _3093 = env(param_18, F);
    }
    float3 e = _3093;
    if ((floorHit || _3106) || _3108)
    {
        float3 param_19 = x + (n * 0.0199999995529651641845703125);
        float3 param_20 = r;
        float param_21 = 8.0;
        int param_22 = int(24.0 + (20.0 * F.show.w));
        float _3129 = march(param_19, param_20, param_21, param_22, F, matId);
        float t2 = _3129;
        if (t2 > 0.0)
        {
            float3 y = (x + (n * 0.0199999995529651641845703125)) + (r * t2);
            float3 param_23 = y;
            float _3145 = map(param_23, F, matId);
            float mm = matId;
            float3 _3151;
            if (mm == 1.0)
            {
                _3151 = float3(0.0, 1.0, 0.0);
            }
            else
            {
                float3 param_24 = y;
                float param_25 = 0.0040000001899898052215576171875;
                float3 _3158 = normal(param_24, param_25, F, matId);
                _3151 = _3158;
            }
            float3 n2 = _3151;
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
        c_1 *= mix(float3(1.0), film(param_34, param_35) * 1.7000000476837158203125, float3(_3270));
    }
    float param_36 = dot(r, L);
    c_1 += (((float3(1.0, 0.959999978542327880859375, 0.89999997615814208984375) * pow(sat(param_36), 90.0)) * 3.0) * df);
    if (_3291 && (m == 2.0))
    {
        float param_37 = 0.60000002384185791015625 + (n.y * 0.100000001490116119384765625);
        float param_38 = dot(n, -rd);
        c_1 = hot(param_37, F) * ((1.2000000476837158203125 + (3.0 * F.hit.x)) + (0.60000002384185791015625 * pow(sat(param_38), 2.0)));
    }
    if (_3317 && (m == 3.0))
    {
        float param_39 = 0.100000001490116119384765625;
        c_1 += (hot(param_39, F) * 0.5);
    }
    float _3331;
    if (floorHit)
    {
        _3331 = exp(((-0.0500000007450580596923828125) * t) * t);
    }
    else
    {
        _3331 = exp(((-0.0040000001899898052215576171875) * t) * t);
    }
    return mix(bg, c_1, float3(_3331));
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
    float3 _5927 = solid(param_6, param_7, param_8, param_9, param_10, F, matId);
    return _5927;
}

static inline __attribute__((always_inline))
float towerH(thread const float2& i)
{
    float2 m = mod(i, float2(6.0, 7.0));
    bool _4267 = m.x < 2.0;
    bool _4274;
    if (!_4267)
    {
        _4274 = m.y < 1.0;
    }
    else
    {
        _4274 = _4267;
    }
    if (_4274)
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
        bool _4353 = k > 0;
        bool _4365;
        if (_4353)
        {
            _4365 = (ro.y + (rd.y * t)) < H;
        }
        else
        {
            _4365 = _4353;
        }
        if (_4365)
        {
            n = float3(m.x, 0.0, m.y);
            return t;
        }
        float tn = fast::min(sd.x, sd.y);
        bool _4383 = rd.y < 0.0;
        bool _4395;
        if (_4383)
        {
            _4395 = (ro.y + (rd.y * tn)) < H;
        }
        else
        {
            _4395 = _4383;
        }
        if (_4395)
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
    float _607 = spec(param, F);
    int param_1 = i + 1;
    float _612 = spec(param_1, F);
    return mix(_607, _612, fract(x));
}

static inline __attribute__((always_inline))
float3 cityLit(thread const float3& x, thread const float3& n, thread const float2& id, thread const float& H, thread const float& t, constant Frame& F, thread float& PX)
{
    float2 param = id + float2(41.0);
    float h = h21(param);
    float3 _4532;
    if (h < 0.3400000035762786865234375)
    {
        _4532 = float3(1.0, 0.07999999821186065673828125, 0.5);
    }
    else
    {
        _4532 = select(float3(0.1500000059604644775390625, 0.800000011920928955078125, 1.0), float3(0.039999999105930328369140625, 0.4000000059604644775390625, 1.0), bool3(h < 0.670000016689300537109375));
    }
    float3 neon = _4532;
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
    float _4795 = spec(param_6, F);
    c_1 += (((neon * smoothstep(0.4699999988079071044921875 - (t * PX), 0.4900000095367431640625, ed)) * step(0.5, h)) * (0.800000011920928955078125 + (1.5 * _4795)));
    c_1 += (((neon * exp((-abs(x.y - H)) * 22.0)) * 1.60000002384185791015625) * (1.0 + F.hit.x));
    float param_7 = h * 0.800000011920928955078125;
    float _4826 = specAt(param_7, F);
    float eq = step(x.y / H, _4826);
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
    float3 _4882 = rd;
    float2 _4884 = _4882.xy * rot(param);
    rd.x = _4884.x;
    rd.y = _4884.y;
    float param_1 = 0.070000000298023223876953125 * cos(F.flow.x * 0.23000000417232513427734375);
    float3 _4897 = rd;
    float2 _4899 = _4897.xz * rot(param_1);
    rd.x = _4899.x;
    rd.z = _4899.y;
    float3 param_2 = ro;
    float3 param_3 = rd;
    int param_4 = int(46.0 + (30.0 * F.show.w));
    float3 param_5;
    float2 param_6;
    float param_7;
    float _4923 = city(param_2, param_3, param_4, param_5, param_6, param_7);
    float3 n = param_5;
    float2 id = param_6;
    float H = param_7;
    float t = _4923;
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
        float _4966 = fbm(param_14, param_15);
        float rough = _4966;
        float2 param_16 = (x.xz * 7.0) + float2(F.flow.x);
        float2 param_17 = (x.xz * 7.0) + float2(31.0);
        float3 r = reflect(rd, fast::normalize(float3((_noise(param_16) - 0.5) * 0.0500000007450580596923828125, 1.0, (_noise(param_17) - 0.5) * 0.0500000007450580596923828125)));
        float3 param_18 = x + float3(0.0, 0.0030000000260770320892333984375, 0.0);
        float3 param_19 = r;
        int param_20 = int(18.0 + (18.0 * F.show.w));
        float3 param_21;
        float2 param_22;
        float param_23;
        float _5014 = city(param_18, param_19, param_20, param_21, param_22, param_23);
        float3 n2 = param_21;
        float2 i2 = param_22;
        float H2 = param_23;
        float t2 = _5014;
        float3 _5021;
        if (t2 < 0.0)
        {
            float3 param_24 = r;
            _5021 = citySky(param_24);
        }
        else
        {
            float3 param_25 = float3(r.x, 0.0199999995529651641845703125, r.z);
            float3 param_26 = x + (r * t2);
            float3 param_27 = n2;
            float2 param_28 = i2;
            float param_29 = H2;
            float param_30 = t + t2;
            _5021 = mix(citySky(param_25), cityLit(param_26, param_27, param_28, param_29, param_30, F, PX), float3(exp((-t2) * 0.0500000007450580596923828125)));
        }
        float3 e = _5021;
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
    float _5130 = fbm(param_4, param_5);
    float2 param_6 = p;
    float param_7 = 18.0;
    float param_8 = 0.07999999821186065673828125;
    return (((pal(param_1, F) * 0.100000001490116119384765625) + ((hot(param_2, F) * 0.0500000007450580596923828125) * exp((-1.60000002384185791015625) * length(p)))) + ((pal(param_3, F) * 0.100000001490116119384765625) * pow(_5130, 2.0))) + float3(stars(param_6, param_7, param_8, F) * 0.60000002384185791015625);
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
        float _5259 = map(param_9, F, matId);
        d = _5259;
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
        float3 _5307 = normal(param_10, param_11, F, matId);
        float3 n = _5307;
        float3 L = fast::normalize(float3(sin(F.clock.x * 0.300000011920928955078125), 0.800000011920928955078125, cos(F.clock.x * 0.300000011920928955078125)));
        float param_12 = dot(n, L);
        float df = sat(param_12);
        if (df > 0.0)
        {
            float3 param_13 = x + (n * 0.0040000001899898052215576171875);
            float3 param_14 = L;
            float param_15 = 2.0;
            float _5337 = shadow(param_13, param_14, param_15, F, matId);
            df *= _5337;
        }
        float3 param_16 = x;
        float3 param_17 = n;
        float _5345 = ao(param_16, param_17, F, matId);
        float a = _5345;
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
        c = ((((al * al) * ((0.20000000298023223876953125 * a) + (2.099999904632568359375 * df))) + (((pal(param_21, F) * 0.300000011920928955078125) * sat(param_22)) * a)) + (((_5403 * 1.5) * a) * pow(sat(param_23), 1.5))) + ((env(param_24, F) * (0.07999999821186065673828125 + (0.699999988079071044921875 * fr))) * a);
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
    float _5489 = fbm(param, param_1);
    return (0.1599999964237213134765625 * _5489) + ((0.100000001490116119384765625 * abs(sin((x * 2.099999904632568359375) + s))) * smoothstep(0.1500000059604644775390625, 1.10000002384185791015625, abs(x)));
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
        float _5750 = specAt(param_14, F);
        float eq = _5750;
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
    float3 _5888 = solid(param_6, param_7, param_8, param_9, param_10, F, matId);
    return _5888;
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
        float _6132 = specAt(param_2, F);
        w = 0.0035000001080334186553955078125 + (0.0035000001080334186553955078125 * _6132);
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
    float _6473;
    float _6486;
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
        float _6449 = spec(param_9, F);
        float lv = _6449;
        float param_10 = x + 0.20000000298023223876953125;
        float param_11 = tr;
        k += (((hot(param_10, F) * sat(param_11)) * box) * ((0.5 + (2.2000000476837158203125 * lv)) + (0.60000002384185791015625 * F.hit.x)));
        if (i == 0)
        {
            float2 param_12 = id + float2(f);
            _6473 = step(0.449999988079071044921875, h21(param_12));
        }
        else
        {
            if (i == 1)
            {
                float2 param_13 = id + float2(f);
                _6486 = step(0.300000011920928955078125, h21(param_13));
            }
            else
            {
                _6486 = 1.0;
            }
            _6473 = _6486;
        }
        float cov = _6473;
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
    float3 _6669;
    if (m)
    {
        _6669 = ((c * 0.449999988079071044921875) * exp((p.y - hz) * 2.400000095367431640625)) + (float3(0.100000001490116119384765625, 0.02999999932944774627685546875, 0.006000000052154064178466796875) * exp((p.y - hz) * 14.0));
    }
    else
    {
        _6669 = c;
    }
    return _6669;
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
        float _6874 = spec(param, F);
        float3 q = (_6863[i] * R) * (1.0 + (0.25 * _6874));
        float3 _6879 = q;
        float2 _6881 = _6879.xz * a;
        q.x = _6881.x;
        q.z = _6881.y;
        float3 _6887 = q;
        float2 _6889 = _6887.yz * b;
        q.y = _6889.x;
        q.z = _6889.y;
        v[i] = q;
        s[i] = (q.xy * 1.7000000476837158203125) / float2(3.099999904632568359375 - q.z);
    }
    float3 c = float3(0.0);
    for (int i_1 = 0; i_1 < 12; i_1++)
    {
        float param_1 = length(p - s[i_1]);
        float param_2 = 0.010999999940395355224609375;
        c += ((tint * glow(param_1, param_2)) * 1.2999999523162841796875);
        int _6939 = i_1 + 1;
        for (int j = _6939; j < 12; j++)
        {
            if (dot(_6863[i_1], _6863[j]) < 0.4000000059604644775390625)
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
    float _7156 = waveAt(param_20, F);
    float w = (p.y - (0.1599999964237213134765625 * _7156)) - 0.0;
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
    float3 _10970 = kaleido(param_1, F);
    float3 c = (tunnel(param, F, PX) * 0.449999988079071044921875) + (_10970 * 0.3499999940395355224609375);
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
    float _7205 = fbm(param, param_1);
    float neb = _7205;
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
    float3 _6016 = solid(param_8, param_9, param_10, param_11, param_12, F, matId);
    return _6016;
}

static inline __attribute__((always_inline))
float3 warpScene(thread const float2& p, constant Frame& F, thread float& PX)
{
    float2 q = p * 1.25;
    float2 param = q + float2(F.flow.x * 0.100000001490116119384765625);
    int param_1 = 5;
    float _7686 = fbm(param, param_1);
    float2 param_2 = (q + float2(5.19999980926513671875, 1.2999999523162841796875)) - float2(F.flow.x * 0.07999999821186065673828125);
    int param_3 = 5;
    float _7698 = fbm(param_2, param_3);
    float2 a = float2(_7686, _7698);
    float2 param_4 = ((q + (a * 3.2000000476837158203125)) + float2(1.7000000476837158203125, 9.19999980926513671875)) + float2(F.flow.x * 0.12999999523162841796875);
    int param_5 = 4;
    float _7715 = fbm(param_4, param_5);
    float2 param_6 = ((q + (a * 3.2000000476837158203125)) + float2(8.30000019073486328125, 2.7999999523162841796875)) - float2(F.flow.x * 0.10999999940395355224609375);
    int param_7 = 4;
    float _7732 = fbm(param_6, param_7);
    float2 b = float2(_7715, _7732);
    float2 param_8 = q + (b * 3.0);
    int param_9 = 5;
    float _7741 = fbm(param_8, param_9);
    float v = _7741;
    float param_10 = 0.0500000007450580596923828125 + (v * 0.85000002384185791015625);
    float3 c = pal(param_10, F);
    float param_11 = 0.699999988079071044921875;
    float param_12 = (dot(b, b) * 0.75) - 0.1500000059604644775390625;
    c = mix(c, hot(param_11, F), float3(sat(param_12)));
    c *= (0.0599999986588954925537109375 + (((1.89999997615814208984375 * v) * v) * v));
    float2 param_13 = (q * 1.60000002384185791015625) + (b * 2.5);
    int param_14 = 4;
    float _7777 = fbm(param_13, param_14);
    float ridge = 1.0 - abs((2.0 * _7777) - 1.0);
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
            float _7949 = specAt(param_6, F);
            float r = (1.41999995708465576171875 + (0.100000001490116119384765625 * L)) + (0.4000000059604644775390625 * _7949);
            float3 v = float3(sin(((3.0 * u) + (F.flow.x * 0.23000000417232513427734375)) + (L * 0.100000001490116119384765625)), sin((2.0 * u) + (L * 0.0599999986588954925537109375)), cos(((5.0 * u) + (F.flow.x * 0.17000000178813934326171875)) + (L * 0.14000000059604644775390625)) * 0.800000011920928955078125) * r;
            float3 _7984 = v;
            float2 _7986 = _7984.xz * A;
            v.x = _7986.x;
            v.z = _7986.y;
            float3 _7992 = v;
            float2 _7994 = _7992.yz * B;
            v.y = _7994.x;
            v.z = _7994.y;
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
    float _1794;
    if (h < 0.0)
    {
        _1794 = -1.0;
    }
    else
    {
        _1794 = (-b) - sqrt(h);
    }
    return _1794;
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
    float _8165 = fbm(param_10, param_11);
    float3 c = ((pal(param_5, F) * 0.100000001490116119384765625) + float3(stars(param_6, param_7, param_8, F))) + ((pal(param_9, F) * 0.2199999988079071044921875) * pow(_8165, 3.0));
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
    float _8419 = fbm(param_23, param_24);
    c += (((float3(2.0, 0.800000011920928955078125, 0.20000000298023223876953125) * pow(_8419, 2.5)) * exp((-fast::max(gs - 0.60000002384185791015625, 0.0)) * 2.2000000476837158203125)) * 1.10000002384185791015625);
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
        float _8522 = h11(param_29);
        float s = (0.12999999523162841796875 + (0.20000000298023223876953125 * _8522)) + ((i_1 == 3) ? 0.119999997317790985107421875 : 0.0);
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
    float _8799;
    for (int l = 0; l < 4; l++)
    {
        float f = float(l);
        float s = 7.0 + (5.0 * f);
        float2 q = p * s;
        q.x += ((f * 13.69999980926513671875) + ((F.flow.x * 0.119999997317790985107421875) * (3.0 - f)));
        float X = floor(q.x);
        float param = X + (f * 57.0);
        float _8745 = h11(param);
        float h = _8745;
        float sp = (2.0 + (5.0 * h)) * (1.0 + (0.20000000298023223876953125 * f));
        float y = (q.y * 0.7200000286102294921875) + ((F.clock.x * sp) * 0.0);
        float2 cell = float2(X, floor(y));
        float head = ((fract((h * 7.0) + (F.flow.x * (0.100000001490116119384765625 + (0.1599999964237213134765625 * h)))) * (s * 2.400000095367431640625)) * 1.0) - (s * 0.89999997615814208984375);
        float d = cell.y + head;
        float len = 6.0 + (14.0 * h);
        if (d >= 0.0)
        {
            _8799 = exp(((-d) / len) * 3.2000000476837158203125);
        }
        else
        {
            _8799 = 0.0;
        }
        float tr = _8799;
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
        float _8884 = specAt(param_7, F);
        float lv = _8884;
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
    float _8973 = fbm(param_6, param_7);
    float n = _8973;
    float param_8 = 0.0199999995529651641845703125;
    float param_9 = 0.36000001430511474609375;
    float param_10 = 0.699999988079071044921875;
    float2 param_11 = (rd.xy * 2.0) + float2(9.0);
    int param_12 = 3;
    float _8989 = fbm(param_11, param_12);
    float2 param_13 = rd.xy * 2.0;
    float param_14 = 14.0;
    float param_15 = 0.180000007152557373046875;
    float3 bg = ((pal(param_8, F) * 0.4000000059604644775390625) + (((mix(pal(param_9, F), pal(param_10, F), float3(smoothstep(0.300000011920928955078125, 0.699999988079071044921875, _8989))) * n) * n) * 0.550000011920928955078125)) + float3(stars(param_13, param_14, param_15, F));
    bg += ((float3(2.2000000476837158203125, 1.2000000476837158203125, 0.449999988079071044921875) * (((pow(sd, 900.0) * 4.0) + (pow(sd, 60.0) * 0.5)) + (pow(sd, 10.0) * 0.1599999964237213134765625))) * (1.0 + F.hit.x));
    float3 param_16 = ro;
    float3 param_17 = rd;
    float param_18 = 8.0;
    int param_19 = int(50.0 + (50.0 * F.show.w));
    float _9040 = march(param_16, param_17, param_18, param_19, F, matId);
    float t = _9040;
    if (t < 0.0)
    {
        float g = 1000.0;
        float tt = 2.0;
        for (int i = 0; i < 10; i++)
        {
            float3 param_20 = ro + (rd * tt);
            float _9062 = map(param_20, F, matId);
            g = fast::min(g, _9062);
            tt += 0.4199999868869781494140625;
        }
        float param_21 = 0.20000000298023223876953125;
        return bg + (((hot(param_21, F) * exp((-fast::max(g, 0.0)) * 9.0)) * 0.2800000011920928955078125) * (1.0 + (2.0 * F.hit.x)));
    }
    float3 x = ro + (rd * t);
    float3 param_22 = x;
    float param_23 = 0.00200000009499490261077880859375;
    float3 _9096 = normal(param_22, param_23, F, matId);
    float3 nn = _9096;
    float3 r = reflect(rd, nn);
    float param_24 = dot(nn, S);
    float df = sat(param_24);
    float param_25 = dot(nn, -rd);
    float fr = pow(1.0 - sat(param_25), 3.0);
    float3 param_26 = x;
    float3 param_27 = nn;
    float _9121 = ao(param_26, param_27, F, matId);
    float a = _9121;
    if (df > 0.0)
    {
        float3 param_28 = x + (nn * 0.0199999995529651641845703125);
        float3 param_29 = S;
        float param_30 = 4.0;
        float _9134 = shadow(param_28, param_29, param_30, F, matId);
        df *= _9134;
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
    float3 _1228;
    if (k == 0)
    {
        _1228 = float3(-2.599999904632568359375, 1.7000000476837158203125, 2.400000095367431640625);
    }
    else
    {
        float3 _1238;
        if (k == 1)
        {
            _1238 = float3(2.7000000476837158203125, 1.5, 2.0);
        }
        else
        {
            _1238 = select(float3(1.60000002384185791015625, 1.7999999523162841796875, -1.39999997615814208984375), float3(-2.2000000476837158203125, -1.2000000476837158203125, 2.599999904632568359375), bool3(k == 2));
        }
        _1228 = _1238;
    }
    return _1228;
}

static inline __attribute__((always_inline))
float3 lampCol(thread const int& k)
{
    float3 _1261;
    if (k == 0)
    {
        _1261 = float3(1.5, 0.119999997317790985107421875, 0.75);
    }
    else
    {
        float3 _1269;
        if (k == 1)
        {
            _1269 = float3(0.64999997615814208984375, 1.22200000286102294921875, 1.2999999523162841796875);
        }
        else
        {
            _1269 = select(float3(1.2000000476837158203125, 1.10000002384185791015625, 1.0), float3(1.2000000476837158203125, 0.7200000286102294921875, 0.1920000016689300537109375), bool3(k == 2));
        }
        _1261 = _1269;
    }
    return _1261;
}

static inline __attribute__((always_inline))
float lampLevel(thread const int& k, constant Frame& F)
{
    int param = (k * 11) + 2;
    float _1294 = spec(param, F);
    return (0.449999988079071044921875 + (1.2999999523162841796875 * _1294)) + (0.5 * F.hit.x);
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
    float3 _1360 = at;
    float2 _1362 = _1360.xz * rot(param_1);
    at.x = _1362.x;
    at.z = _1362.y;
    float param_2 = -0.319999992847442626953125;
    float3 _1370 = at;
    float2 _1372 = _1370.yz * rot(param_2);
    at.y = _1372.x;
    at.z = _1372.y;
    float param_3 = F.flow.w * 1.2000000476837158203125;
    float3 _1382 = m;
    float2 _1384 = _1382.xz * rot(param_3);
    m.x = _1384.x;
    m.z = _1384.y;
    float param_4 = -0.319999992847442626953125;
    float3 _1391 = m;
    float2 _1393 = _1391.yz * rot(param_4);
    m.y = _1393.x;
    m.z = _1393.y;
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
    float2 _9270;
    if (t == t3.x)
    {
        _9270 = x.zy;
    }
    else
    {
        float2 _9280;
        if (t == t3.y)
        {
            _9280 = x.xz;
        }
        else
        {
            _9280 = x.xy;
        }
        _9270 = _9280;
    }
    float2 g = _9270;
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
        float3 _9398 = m;
        float2 _9400 = _9398.yz * rot(param_4);
        m.y = _9400.x;
        m.z = _9400.y;
        float param_5 = (-F.flow.w) * 1.2000000476837158203125;
        float3 _9411 = m;
        float2 _9413 = _9411.xz * rot(param_5);
        m.x = _9413.x;
        m.z = _9413.y;
        float la = (asin(fast::clamp(m.y, -1.0, 1.0)) / 3.1415927410125732421875) * 22.0;
        float iy = floor(la);
        float nn = fast::max(4.0, floor(cos(((iy + 0.5) / 22.0) * 3.1415927410125732421875) * 44.0));
        float lx = (precise::atan2(m.z, m.x) / 6.283185482025146484375) * nn;
        float ix = floor(lx);
        float param_6 = ix;
        float param_7 = iy;
        float param_8 = nn;
        float3 param_9;
        float3 _9459 = facet(param_6, param_7, param_8, param_9, F);
        float3 at = param_9;
        float3 fn = _9459;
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
    float2 _9657;
    if (m)
    {
        _9657 = float2(p.x + (0.02199999988079071044921875 * sin((p.y * 95.0) + (F.clock.x * 3.0))), (-1.440000057220458984375) - p.y);
    }
    else
    {
        _9657 = p;
    }
    float2 q = _9657;
    float2 param = (q * 2.2000000476837158203125) + float2(F.clock.x * 0.02999999932944774627685546875);
    int param_1 = 4;
    float _9691 = fbm(param, param_1);
    float cloud = 0.3499999940395355224609375 + _9691;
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
    float _9801 = h11(param_14);
    float H = (-0.670000016689300537109375) + (0.1599999964237213134765625 * _9801);
    if (q.y < H)
    {
        float2 w = float2(q.x * 66.0, q.y * 70.0);
        float2 f = abs(fract(w) - float2(0.5));
        float2 param_15 = floor(w);
        c = (float3(0.0040000001899898052215576171875, 0.0040000001899898052215576171875, 0.01200000010430812835693359375) + (L * 0.100000001490116119384765625)) + ((((float3(0.660000026226043701171875, 0.439999997615814208984375, 0.19249999523162841796875) * step(0.62000000476837158203125, h21(param_15))) * step(f.x, 0.300000011920928955078125)) * step(f.y, 0.300000011920928955078125)) * step(q.y, H - 0.014999999664723873138427734375));
    }
    float3 _9854;
    if (m)
    {
        float2 param_16 = float2(p.x * 9.0, (p.y * 120.0) - (F.clock.x * 2.0));
        _9854 = c * (0.3499999940395355224609375 + (0.1500000059604644775390625 * _noise(param_16)));
    }
    else
    {
        _9854 = c;
    }
    return _9854;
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
    float2 _9918;
    if (m)
    {
        _9918 = float2(p.x + (0.01200000010430812835693359375 * sin((p.y * 70.0) + (F.clock.x * 3.0))), fl + ((fl - p.y) * 1.35000002384185791015625));
    }
    else
    {
        _9918 = p;
    }
    float2 q = _9918;
    float x = ((q.x / asp) * 0.5) + 0.5;
    float n = 64.0;
    float i = floor(x * n);
    float f = fract(x * n);
    float side = abs((((i + 0.5) / n) * 2.0) - 1.0);
    float param_2 = side * 0.920000016689300537109375;
    float _9975 = specAt(param_2, F);
    float v = _9975;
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
    float _10058 = waveAt(param_6, F);
    float w = _10058;
    float d = abs((q.y - 0.519999980926513671875) - (0.2599999904632568359375 * w)) / sqrt(1.0 + pow((dfdx(w) / PX) * 0.2599999904632568359375, 2.0));
    float param_7 = 0.3499999940395355224609375;
    float param_8 = d;
    float param_9 = 0.006000000052154064178466796875;
    float param_10 = d;
    float param_11 = 0.0350000001490116119384765625;
    k += (((hot(param_7, F) * ((glow(param_8, param_9) * 1.2999999523162841796875) + (glow(param_10, param_11) * 0.3499999940395355224609375))) * (1.0 + F.hit.x)) * float((!m) || true));
    float3 _10104;
    if (m)
    {
        _10104 = (k * 0.319999992847442626953125) * exp((p.y - fl) * 2.5);
    }
    else
    {
        _10104 = k;
    }
    return c + _10104;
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
    float _10257;
    float _10321;
    for (int i = 0; i < N; i++)
    {
        x = ro + (rd * t);
        float2 g = float2((x.x * 0.36000001430511474609375) + 0.5, x.z * 0.36000001430511474609375);
        bool _10223 = g.y > 1.019999980926513671875;
        bool _10236;
        if (!_10223)
        {
            bool _10229 = x.y > 1.2999999523162841796875;
            bool _10235;
            if (_10229)
            {
                _10235 = rd.y > 0.0;
            }
            else
            {
                _10235 = _10229;
            }
            _10236 = _10235;
        }
        else
        {
            _10236 = _10223;
        }
        if (_10236)
        {
            break;
        }
        bool _10242 = g.x < 0.0;
        bool _10249;
        if (!_10242)
        {
            _10249 = g.x > 1.0;
        }
        else
        {
            _10249 = _10242;
        }
        bool _10256;
        if (!_10249)
        {
            _10256 = g.y < 0.0;
        }
        else
        {
            _10256 = _10249;
        }
        if (_10256)
        {
            _10257 = -0.0500000007450580596923828125;
        }
        else
        {
            float2 param_8 = g;
            _10257 = (ridge(param_8, uHist, uHistSmplr) * 0.85000002384185791015625) * (1.0 - (0.449999988079071044921875 * g.y));
        }
        h = _10257;
        if (x.y < h)
        {
            hit = true;
            for (int k = 0; k < 6; k++)
            {
                float tm = 0.5 * (t + tp);
                x = ro + (rd * tm);
                g = float2((x.x * 0.36000001430511474609375) + 0.5, x.z * 0.36000001430511474609375);
                bool _10306 = g.x < 0.0;
                bool _10313;
                if (!_10306)
                {
                    _10313 = g.x > 1.0;
                }
                else
                {
                    _10313 = _10306;
                }
                bool _10320;
                if (!_10313)
                {
                    _10320 = g.y < 0.0;
                }
                else
                {
                    _10320 = _10313;
                }
                if (_10320)
                {
                    _10321 = -0.0500000007450580596923828125;
                }
                else
                {
                    float2 param_9 = g;
                    _10321 = (ridge(param_9, uHist, uHistSmplr) * 0.85000002384185791015625) * (1.0 - (0.449999988079071044921875 * g.y));
                }
                float hm = _10321;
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
    bool _10453 = g_1.x > 0.0;
    bool _10459;
    if (_10453)
    {
        _10459 = g_1.x < 1.0;
    }
    else
    {
        _10459 = _10453;
    }
    bool _10465;
    if (_10459)
    {
        _10465 = g_1.y > 0.0;
    }
    else
    {
        _10465 = _10459;
    }
    bool on = _10465;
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
        bool _11863 = r > 9.0;
        bool _11870;
        if (_11863)
        {
            _11870 = dot(x, v) > 0.0;
        }
        else
        {
            _11870 = _11863;
        }
        if (_11870)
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
                float _11974 = fbm(param_6, param_7);
                float n = _11974;
                int param_8 = int((R - 2.2000000476837158203125) * 12.0);
                float _11994 = spec(param_8, F);
                float dn = (smoothstep(2.2000000476837158203125, 2.75, R) * smoothstep(5.599999904632568359375, 3.2999999523162841796875, R)) * ((0.0500000007450580596923828125 + (((2.0 * n) * n) * n)) + (0.300000011920928955078125 * _11994));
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
        float _12105 = fbm(param_18, param_19);
        c += ((float3((stars(param_11, param_12, param_13, F) * 1.60000002384185791015625) + stars(param_14, param_15, param_16, F)) + ((pal(param_17, F) * 0.449999988079071044921875) * pow(_12105, 2.599999904632568359375))) * T);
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
        float _12181 = map(param_5, F, matId);
        float d = _12181;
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
        float3 _12226 = normal(param_7, param_8, F, matId);
        float3 n = _12226;
        float3 L = (ro + float3(0.0, 0.0, 2.599999904632568359375)) - x;
        float ll = length(L);
        L /= float3(ll);
        float param_9 = dot(n, L);
        float df = sat(param_9);
        float3 param_10 = x;
        float3 param_11 = n;
        float _12251 = ao(param_10, param_11, F, matId);
        float a = _12251;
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
    float _12489 = fbm(param_1, param_2);
    float cl = _12489;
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
    float3 _12538 = rd;
    float2 _12540 = _12538.xy * rot(param);
    rd.x = _12540.x;
    rd.y = _12540.y;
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
        float _12601 = sea(param_6, param_7, F);
        float d = x.y - _12601;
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
    float _12647 = sea(param_8, param_9, F);
    float h = _12647;
    float2 param_10 = x_1.xz + float2(e, 0.0);
    int param_11 = o;
    float _12658 = sea(param_10, param_11, F);
    float2 param_12 = x_1.xz + float2(0.0, e);
    int param_13 = o;
    float _12670 = sea(param_12, param_13, F);
    float3 n = fast::normalize(float3(h - _12658, e, h - _12670));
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
        float a = dot(_12799[i], rd);
        float b = dot(_12799[i], ro);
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
    float3 n0 = _12799[f0] * g0;
    float3 n1 = _12799[f1] * g1;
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
    float2 _13137;
    float3 _13237;
    for (int i = 0; i < 2; i++)
    {
        if (i == 0)
        {
            _13137 = p - float2(1.14999997615814208984375 * cos(F.flow.x * 0.4000000059604644775390625), 0.449999988079071044921875 + (0.20000000298023223876953125 * sin(F.flow.x * 0.699999988079071044921875)));
        }
        else
        {
            _13137 = q;
        }
        float2 qq = _13137;
        float3 ro = float3(0.0, 0.0, 3.599999904632568359375);
        float3 rd = fast::normalize(float3(qq, -1.89999997615814208984375));
        if (i == 0)
        {
            float3 _13171 = ro;
            float2 _13173 = _13171.xz * B;
            ro.x = _13173.x;
            ro.z = _13173.y;
            float3 _13179 = ro;
            float2 _13181 = _13179.yz * A;
            ro.y = _13181.x;
            ro.z = _13181.y;
            float3 _13187 = rd;
            float2 _13189 = _13187.xz * B;
            rd.x = _13189.x;
            rd.z = _13189.y;
            float3 _13195 = rd;
            float2 _13197 = _13195.yz * A;
            rd.y = _13197.x;
            rd.z = _13197.y;
        }
        else
        {
            float3 _13204 = ro;
            float2 _13206 = _13204.xz * A;
            ro.x = _13206.x;
            ro.z = _13206.y;
            float3 _13212 = ro;
            float2 _13214 = _13212.yz * B;
            ro.y = _13214.x;
            ro.z = _13214.y;
            float3 _13220 = rd;
            float2 _13222 = _13220.xz * A;
            rd.x = _13222.x;
            rd.z = _13222.y;
            float3 _13228 = rd;
            float2 _13230 = _13228.yz * B;
            rd.y = _13230.x;
            rd.z = _13230.y;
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
            _13237 = glenzBody(param_6, param_7, param_8, param_9, param_10, param_11, F);
        }
        else
        {
            float3 param_12 = ro;
            float3 param_13 = rd;
            float3 param_14 = c;
            float param_15 = 0.920000016689300537109375 + (0.0599999986588954925537109375 * F.hit.x);
            float3 param_16 = float3(1.2000000476837158203125, 0.09600000083446502685546875, 0.60000002384185791015625);
            float3 param_17 = float3(0.375999987125396728515625, 0.61000001430511474609375, 1.0);
            _13237 = glenzBody(param_12, param_13, param_14, param_15, param_16, param_17, F);
        }
        c = _13237;
    }
    return c;
}

static inline __attribute__((always_inline))
float4 state(thread const float2& q, thread float4& gx, thread float4& gy, texture2d<float> uSim, sampler uSimSmplr)
{
    int2 S = int2(uSim.get_width(), uSim.get_height());
    float2 param = q;
    float2 f = (rt(param) * float2(S)) - float2(0.5);
    float2 i = floor(f);
    f -= i;
    float4 v = float4(0.0);
    gy = float4(0.0);
    gx = float4(0.0);
    float2 g = float2(1.0) - f;
    float2 f2 = f * f;
    spvUnsafeArray<float2, 4> _13349 = spvUnsafeArray<float2, 4>({ ((g * g) * g) / float2(6.0), ((float2(4.0) - (f2 * 6.0)) + ((f2 * 3.0) * f)) / float2(6.0), ((float2(4.0) - ((g * 6.0) * g)) + (((g * 3.0) * g) * g)) / float2(6.0), (f2 * f) / float2(6.0) });
    spvUnsafeArray<float2, 4> w;
    w = _13349;
    spvUnsafeArray<float2, 4> _13373 = spvUnsafeArray<float2, 4>({ ((-g) * g) * 0.5, ((f * (-4.0)) + (f2 * 3.0)) * 0.5, ((g * 4.0) - ((g * 3.0) * g)) * 0.5, f2 * 0.5 });
    spvUnsafeArray<float2, 4> d;
    d = _13373;
    for (int y = 0; y < 4; y++)
    {
        for (int x = 0; x < 4; x++)
        {
            float4 s = uSim.read(uint2(clamp(int2(i) + int2(x - 1, y - 1), int2(0), S - int2(1))), 0);
            v += ((s * w[x].x) * w[y].y);
            gx += ((s * d[x].x) * w[y].y);
            gy += ((s * w[x].x) * d[y].y);
        }
    }
    float2 param_1 = float2(0.0, 1.0);
    float2 param_2 = float2(0.0);
    gy *= (rt(param_1).y - rt(param_2).y);
    return v;
}

static inline __attribute__((always_inline))
float scrollInk(thread const float2& p, thread const float& px, constant Frame& F, texture2d<uint> uText, sampler uTextSmplr)
{
    int L = int(F.txt.x);
    float2 param = float2(mod((p.x + 1.39999997615814208984375) + (F.clock.x * 0.23999999463558197021484375), float(L) * 0.737142860889434814453125), p.y - 0.0199999995529651641845703125);
    int param_1 = 0;
    int param_2 = 0;
    int param_3 = L;
    float param_4 = 0.86000001430511474609375;
    float param_5 = px;
    return textRow(param, param_1, param_2, param_3, param_4, param_5, uText, uTextSmplr);
}

static inline __attribute__((always_inline))
float3 turing(thread const float2& p, constant Frame& F, texture2d<uint> uText, sampler uTextSmplr, thread float2& uv, texture2d<float> uSim, sampler uSimSmplr)
{
    float2 param = uv;
    float4 param_1;
    float4 param_2;
    float4 _13463 = state(param, param_1, param_2, uSim, uSimSmplr);
    float4 gx = param_1;
    float4 gy = param_2;
    float4 s = _13463;
    float2 param_3 = p;
    float param_4 = 0.0199999995529651641845703125;
    float ink = scrollInk(param_3, param_4, F, uText, uTextSmplr);
    float v = s.y;
    float3 n = fast::normalize(float3(-gx.y, -gy.y, 0.054999999701976776123046875));
    float3 r = reflect(float3(0.0, 0.0, -1.0), n);
    float h = smoothstep(0.0500000007450580596923828125, 0.319999992847442626953125, v);
    float param_5 = dot(n, float3(-0.50636970996856689453125, 0.6582806110382080078125, 0.557006657123565673828125));
    float df = sat(param_5);
    float param_6 = 0.0199999995529651641845703125;
    float param_7 = 0.36000001430511474609375;
    float param_8 = 0.36000001430511474609375 + (0.100000001490116119384765625 * p.x);
    float param_9 = 0.660000026226043701171875 + (0.100000001490116119384765625 * p.y);
    float3 base = mix((pal(param_6, F) * 0.550000011920928955078125) + (((pal(param_7, F) * 0.100000001490116119384765625) * s.x) * (1.0 - (0.5 * length(p)))), mix(pal(param_8, F), pal(param_9, F), float3(h)), float3(h));
    float param_10 = 0.1500000059604644775390625 + v;
    base = mix(base, hot(param_10, F) * 1.25, float3(ink * h));
    float3 c = (base * (0.119999997317790985107421875 + (1.0499999523162841796875 * df))) * mix(0.449999988079071044921875, 1.0, h);
    float3 param_11 = r;
    float param_12 = n.z;
    float param_13 = 1.60000002384185791015625 + (2.0 * v);
    c += (((env(param_11, F) * (0.0500000007450580596923828125 + (0.300000011920928955078125 * pow(1.0 - n.z, 2.0)))) * mix(float3(1.0), film(param_12, param_13) * 1.7000000476837158203125, float3(0.699999988079071044921875))) * (0.300000011920928955078125 + h));
    float param_14 = dot(r, float3(-0.46244537830352783203125, 0.616593837738037109375, 0.637147009372711181640625));
    c += (((float3(1.39999997615814208984375, 1.2999999523162841796875, 1.2000000476837158203125) * pow(sat(param_14), 36.0)) * (0.4000000059604644775390625 + (0.89999997615814208984375 * F.hit.x))) * h);
    float front = ((s.x * v) * v) * 28.0;
    float param_15 = 0.60000002384185791015625;
    return c + (((hot(param_15, F) * front) * (0.119999997317790985107421875 + (0.5 * F.hit.x))) * (1.0 + ink));
}

static inline __attribute__((always_inline))
float3 hyperbolic(thread const float2& p, constant Frame& F, texture2d<uint> uText, sampler uTextSmplr, thread float& PX)
{
    float s = F.clock.x * 0.449999988079071044921875;
    float2 w = (float2(p.x, p.y) * 3.1415927410125732421875) * 0.5;
    float cs = fast::max(cos(w.y), 0.0040000001899898052215576171875);
    float x = mod((w.x + s) + 1.4490749835968017578125, 2.898149967193603515625) - 1.4490749835968017578125;
    float den = fast::cosh(x) + cos(w.y);
    float2 z = float2(fast::sinh(x), sin(w.y)) / float2(den);
    float k = 0.0;
    for (int i = 0; i < 40; i++)
    {
        bool m = false;
        if (z.y < 0.0)
        {
            z.y = -z.y;
            k += 1.0;
            m = true;
        }
        float a = dot(z, float2(-0.433883726596832275390625, 0.900968849658966064453125));
        if (a > 0.0)
        {
            z -= (float2(-0.433883726596832275390625, 0.900968849658966064453125) * (2.0 * a));
            k += 1.0;
            m = true;
        }
        float2 o = z - float2(2.012192249298095703125, 0.0);
        float q = dot(o, o);
        if (q < 3.048917293548583984375)
        {
            z = float2(2.012192249298095703125, 0.0) + ((o * 3.048917293548583984375) / float2(q));
            k += 1.0;
            m = true;
        }
        if (!m)
        {
            break;
        }
    }
    float cf = 2.0 / fast::max(1.0 - dot(z, z), 0.001000000047497451305389404296875);
    float px = ((PX * 3.1415927410125732421875) * 0.5) / cs;
    float de = abs(length(z - float2(2.012192249298095703125, 0.0)) - 1.74611485004425048828125) * cf;
    float da = abs(z.y) * cf;
    float db = abs(dot(z, float2(-0.433883726596832275390625, 0.900968849658966064453125))) * cf;
    float ch = mod(k, 2.0);
    float far = smoothstep(0.100000001490116119384765625, 0.449999988079071044921875, px);
    float r = 2.0 * atanh(fast::min(length(z), 0.999000012874603271484375));
    float param = abs(p.x) / 1.7999999523162841796875;
    float _13790 = specAt(param, F);
    float lv = _13790;
    ch = mix(ch, 0.5, smoothstep(0.0199999995529651641845703125, 0.20000000298023223876953125, px));
    float param_1 = 0.02999999932944774627685546875;
    float param_2 = 0.36000001430511474609375 + (0.0500000007450580596923828125 * sin(s));
    float3 c = mix(pal(param_1, F) * 0.3499999940395355224609375, pal(param_2, F) * 0.60000002384185791015625, float3(smoothstep(0.60000002384185791015625, 0.0500000007450580596923828125, r) * (0.25 + (0.89999997615814208984375 * lv))));
    c *= (0.550000011920928955078125 + (0.75 * ch));
    float param_3 = 0.680000007152557373046875;
    c += (((pal(param_3, F) * 0.1599999964237213134765625) * smoothstep(0.100000001490116119384765625 + px, 0.100000001490116119384765625, abs((r - 0.300000011920928955078125) - (0.100000001490116119384765625 * F.hit.x)))) * (1.0 - far));
    float param_4 = 0.20000000298023223876953125 + (p.x * 0.100000001490116119384765625);
    float param_5 = fast::max(de - 0.01200000010430812835693359375, 0.0);
    float param_6 = 0.017999999225139617919921875 + (px * 0.4000000059604644775390625);
    float param_7 = fast::min(da, db);
    float param_8 = 0.008000000379979610443115234375 + (px * 0.4000000059604644775390625);
    c += (hot(param_4, F) * ((glow(param_5, param_6) * 0.75) + ((0.100000001490116119384765625 * glow(param_7, param_8)) * (1.0 - far))));
    float param_9 = 0.699999988079071044921875;
    float param_10 = fast::min(r, 1.0);
    float param_11 = 0.0500000007450580596923828125;
    c += ((hot(param_9, F) * glow(param_10, param_11)) * (0.4000000059604644775390625 + ((3.0 * F.clock.y) * F.hit.x)));
    float param_12 = 0.36000001430511474609375;
    c = mix(c, pal(param_12, F) * 0.2800000011920928955078125, float3(far));
    float H = 1.14999997615814208984375;
    float adv = (6.0 * H) / 7.0;
    int L = int(F.txt.x);
    float2 g = float2(mod(w.x + s, float(L) * adv), w.y);
    float2 param_13 = g;
    int param_14 = 0;
    int param_15 = 0;
    int param_16 = L;
    float param_17 = H;
    float param_18 = (PX * 3.1415927410125732421875) * 0.5;
    float t = textRow(param_13, param_14, param_15, param_16, param_17, param_18, uText, uTextSmplr);
    float2 param_19 = g + float2(-0.0500000007450580596923828125, 0.0599999986588954925537109375);
    int param_20 = 0;
    int param_21 = 0;
    int param_22 = L;
    float param_23 = H;
    float param_24 = 0.0500000007450580596923828125;
    float sh = textRow(param_19, param_20, param_21, param_22, param_23, param_24, uText, uTextSmplr);
    float2 param_25 = g;
    int param_26 = 0;
    int param_27 = 0;
    int param_28 = L;
    float param_29 = H;
    float param_30 = 0.0900000035762786865234375;
    float ha = textRow(param_25, param_26, param_27, param_28, param_29, param_30, uText, uTextSmplr);
    c *= (1.0 - (0.800000011920928955078125 * fast::max(sh, ha)));
    float param_31 = 0.0;
    float3 cr = mix(hot(param_31, F) * 0.800000011920928955078125, float3(1.5, 1.4500000476837158203125, 1.35000002384185791015625), float3(smoothstep(-0.5, 0.449999988079071044921875, w.y / H)));
    float param_32 = 0.60000002384185791015625;
    float param_33 = (1.5 + w.y) + (F.clock.x * 0.100000001490116119384765625);
    cr = mix(cr, cr * (film(param_32, param_33) * 1.60000002384185791015625), float3(0.449999988079071044921875));
    float param_34 = 0.300000011920928955078125;
    return mix(c, cr, float3(t)) + ((hot(param_34, F) * fast::max(ha - t, 0.0)) * (0.5 + (1.5 * F.hit.x)));
}

static inline __attribute__((always_inline))
float3 waveFunction(thread const float2& p, constant Frame& F, texture2d<uint> uText, sampler uTextSmplr, thread float& PX, thread float2& uv, texture2d<float> uSim, sampler uSimSmplr)
{
    float2 param = uv;
    float4 param_1;
    float4 param_2;
    float4 _14020 = state(param, param_1, param_2, uSim, uSimSmplr);
    float4 gx = param_1;
    float4 gy = param_2;
    float4 s = _14020;
    float2 q = s.xy;
    float P = dot(q, q);
    float a = precise::atan2(q.y, q.x) / 6.283185482025146484375;
    float m = sqrt(P);
    float param_3 = a;
    float3 ph = mix(rainbow(param_3), mix(float3(1.0, 0.07999999821186065673828125, 0.5), float3(0.1500000059604644775390625, 0.800000011920928955078125, 1.0), float3(0.5 + (0.5 * cos(6.283185482025146484375 * a)))), float3(0.300000011920928955078125));
    float param_4 = 0.0199999995529651641845703125;
    float3 c = ((pal(param_4, F) * 0.119999997317790985107421875) + ((ph * ph) * ((m * 0.75) + (P * 0.89999997615814208984375)))) + ((float3(1.2000000476837158203125, 1.14999997615814208984375, 1.10000002384185791015625) * smoothstep(1.0, 3.0, m)) * 0.60000002384185791015625);
    float2 param_5 = p;
    float param_6 = PX;
    float t = scrollInk(param_5, param_6, F, uText, uTextSmplr);
    float2 param_7 = p;
    float param_8 = 0.0350000001490116119384765625;
    float e = scrollInk(param_7, param_8, F, uText, uTextSmplr);
    float2 param_9 = p + float2(0.01200000010430812835693359375, -0.01400000043213367462158203125);
    float param_10 = PX;
    float in2 = scrollInk(param_9, param_10, F, uText, uTextSmplr);
    float param_11 = 0.699999988079071044921875;
    c = mix(c, (c * 1.14999997615814208984375) + (pal(param_11, F) * 0.070000000298023223876953125), float3(t));
    float param_12 = 0.300000011920928955078125;
    float param_13 = P * 2.0;
    float param_14 = t - in2;
    c += (((hot(param_12, F) * fast::max(e - t, 0.0)) * ((0.449999988079071044921875 + (1.39999997615814208984375 * F.hit.x)) + (1.2000000476837158203125 * sat(param_13)))) + ((float3(1.10000002384185791015625) * sat(param_14)) * 0.3499999940395355224609375));
    return c;
}

static inline __attribute__((always_inline))
float4 toS3(thread const float3& x)
{
    float r = dot(x, x);
    return float4(x * 2.0, r - 1.0) / float4(1.0 + r);
}

static inline __attribute__((always_inline))
float taper(thread const float3& x, thread float3& eye)
{
    return smoothstep(0.1500000059604644775390625, 1.5, length(x - eye));
}

static inline __attribute__((always_inline))
float hopfDE(thread const float3& x, constant Frame& F, thread float3& eye, thread float& hopfHue, thread float2& hopfAt)
{
    float3 param = x;
    float4 q = toS3(param);
    float3 h = float3(2.0 * ((q.x * q.z) + (q.y * q.w)), 2.0 * ((q.y * q.z) - (q.x * q.w)), (((q.x * q.x) + (q.y * q.y)) - (q.z * q.z)) - (q.w * q.w));
    float ti = 0.37999999523162841796875 * sin(F.flow.x * 0.23000000417232513427734375);
    float param_1 = ti;
    float3 _14223 = h;
    float2 _14225 = _14223.yz * rot(param_1);
    h.y = _14225.x;
    h.z = _14225.y;
    float param_2 = 0.300000011920928955078125 * sin(F.flow.x * 0.17000000178813934326171875);
    float3 _14237 = h;
    float2 _14239 = _14237.xz * rot(param_2);
    h.x = _14239.x;
    h.z = _14239.y;
    float best = 9.0;
    float lo = precise::atan2(h.y, h.x);
    float3 param_3 = x;
    float tp = taper(param_3, eye);
    float _14269;
    for (int k = 0; k < 3; k++)
    {
        float f = float(k);
        if (k == 0)
        {
            _14269 = 0.699999988079071044921875;
        }
        else
        {
            _14269 = (k == 1) ? 0.0500000007450580596923828125 : (-0.519999980926513671875);
        }
        float la = _14269;
        float n = (k == 1) ? 14.0 : 9.0;
        float sp = ((F.flow.x * 0.119999997317790985107421875) * ((k == 1) ? (-1.0) : 1.0)) + f;
        float id = floor((((lo - sp) / 6.283185482025146484375) * n) + 0.5);
        float b = ((id / n) * 6.283185482025146484375) + sp;
        float3 c = float3(float2(cos(b), sin(b)) * cos(la), sin(la));
        float a = ((2.0 * asin(fast::min(length(h - c) * 0.5, 1.0))) * 0.5) - ((((k == 1) ? 0.0500000007450580596923828125 : 0.061999998986721038818359375) * (1.0 + (0.25 * F.hit.x))) * tp);
        if (a < best)
        {
            best = a;
            hopfHue = (mod(id, n) / n) + (f * 0.310000002384185791015625);
        }
    }
    hopfAt = float2(precise::atan2(q.y, q.x), precise::atan2(q.w, q.z));
    return (best * (1.0 + dot(x, x))) * 0.5;
}

static inline __attribute__((always_inline))
float cell120(thread const float3& x, constant Frame& F, thread float3& eye, thread float& cellNode)
{
    float3 param = x;
    float4 q = toS3(param);
    float a = F.flow.x * 0.20999999344348907470703125;
    float b = F.flow.x * 0.12999999523162841796875;
    float param_1 = a;
    float4 _14398 = q;
    float2 _14400 = _14398.xw * rot(param_1);
    q.x = _14400.x;
    q.w = _14400.y;
    float param_2 = a;
    float4 _14408 = q;
    float2 _14410 = _14408.yz * rot(param_2);
    q.y = _14410.x;
    q.z = _14410.y;
    float param_3 = b;
    float4 _14418 = q;
    float2 _14420 = _14418.xy * rot(param_3);
    q.x = _14420.x;
    q.y = _14420.y;
    float param_4 = (-b) * 0.699999988079071044921875;
    float4 _14430 = q;
    float2 _14432 = _14430.zw * rot(param_4);
    q.z = _14432.x;
    q.w = _14432.y;
    for (int i = 0; i < 12; i++)
    {
        float4 o = q;
        q.x = abs(q.x);
        q -= (float4(-0.809017002582550048828125, 0.587785243988037109375, 0.0, 0.0) * (2.0 * fast::min(0.0, dot(q, float4(-0.809017002582550048828125, 0.587785243988037109375, 0.0, 0.0)))));
        q -= (float4(0.0, -0.850650787353515625, 0.52573108673095703125, 0.0) * (2.0 * fast::min(0.0, dot(q, float4(0.0, -0.850650787353515625, 0.52573108673095703125, 0.0)))));
        q -= (float4(0.0, 0.0, -0.951056540012359619140625, 0.309017002582550048828125) * (2.0 * fast::min(0.0, dot(q, float4(0.0, 0.0, -0.951056540012359619140625, 0.309017002582550048828125)))));
        if (dot(q, o) > 0.999998986721038818359375)
        {
            break;
        }
    }
    float A = dot(q, float4(0.1350453794002532958984375, 0.1858740150928497314453125, 0.3007504940032958984375, 0.925614774227142333984375));
    float B = dot(q, float4(0.990839421749114990234375, -0.02533349953591823577880859375, -0.0409904606640338897705078125, -0.12615565955638885498046875));
    float e = length((q - (float4(0.1350453794002532958984375, 0.1858740150928497314453125, 0.3007504940032958984375, 0.925614774227142333984375) * A)) - (float4(0.990839421749114990234375, -0.02533349953591823577880859375, -0.0409904606640338897705078125, -0.12615565955638885498046875) * B));
    float s = length(q - float4(0.1350453794002532958984375, 0.1858740150928497314453125, 0.3007504940032958984375, 0.925614774227142333984375));
    cellNode = s;
    float m = (1.0 + dot(x, x)) * 0.5;
    float3 param_5 = x;
    float w = fast::min(m, 2.400000095367431640625) * taper(param_5, eye);
    return fast::min((asin(fast::min(e, 1.0)) * m) - (0.012500000186264514923095703125 * w), ((2.0 * asin(fast::min(s * 0.5, 1.0))) * m) - ((0.034000001847743988037109375 * w) * (1.0 + (0.3499999940395355224609375 * F.hit.x))));
}

static inline __attribute__((always_inline))
float mapS3(thread const float3& x, constant Frame& F, thread float3& eye, thread float& hopfHue, thread float2& hopfAt, thread float& cellNode)
{
    float _14564;
    if (_14563)
    {
        float3 param = x;
        float _14569 = hopfDE(param, F, eye, hopfHue, hopfAt);
        _14564 = _14569;
    }
    else
    {
        float3 param_1 = x;
        float _14573 = cell120(param_1, F, eye, cellNode);
        _14564 = _14573;
    }
    return _14564;
}

static inline __attribute__((always_inline))
float3 s3Scene(thread const float2& p, constant Frame& F, thread float3& eye, thread float& hopfHue, thread float2& hopfAt, thread float& cellNode)
{
    bool H = _14578;
    float an = F.flow.w * (H ? 0.3499999940395355224609375 : 0.2199999988079071044921875);
    float3 _14587;
    if (H)
    {
        _14587 = float3(sin(an) * 4.599999904632568359375, (1.89999997615814208984375 * sin(F.flow.x * 0.12999999523162841796875)) + 0.800000011920928955078125, cos(an) * 4.599999904632568359375);
    }
    else
    {
        _14587 = float3(sin(an) * 3.2999999523162841796875, 0.89999997615814208984375 * sin(F.flow.x * 0.10999999940395355224609375), cos(an) * 3.2999999523162841796875);
    }
    float3 ro = _14587;
    eye = ro;
    float3 param = ro;
    float3 param_1 = float3(0.0);
    float2 param_2 = p;
    float param_3 = H ? 1.5499999523162841796875 : 1.35000002384185791015625;
    float3 param_4;
    look3(param, param_1, param_2, param_3, param_4, F);
    float3 rd = param_4;
    float3 param_5 = rd;
    float2 param_6 = (rd.xy * 2.0) + float2(rd.z);
    float param_7 = 16.0;
    float param_8 = 0.100000001490116119384765625;
    float3 bg = (backdrop(param_5, F) * 0.550000011920928955078125) + float3(stars(param_6, param_7, param_8, F) * 0.5);
    float3 L = float3(0.4969039857387542724609375, 0.795046389102935791015625, 0.34783279895782470703125);
    float t = 0.3499999940395355224609375;
    float g = 0.0;
    bool hit = false;
    int N = int(70.0 + (50.0 * F.show.w));
    for (int i = 0; i < N; i++)
    {
        float3 param_9 = ro + (rd * t);
        float _14680 = mapS3(param_9, F, eye, hopfHue, hopfAt, cellNode);
        float d = _14680;
        g += exp((-fast::max(d, 0.0)) * (H ? 9.0 : 14.0));
        if (d < ((0.000600000028498470783233642578125 * t) + 0.00019999999494757503271102905273438))
        {
            hit = true;
            break;
        }
        t += (d * (H ? 0.62000000476837158203125 : 0.800000011920928955078125));
        if (t > 11.0)
        {
            break;
        }
    }
    float param_10 = 0.25;
    float3 gl = ((hot(param_10, F) * g) * (H ? 0.007000000216066837310791015625 : 0.01200000010430812835693359375)) * (1.0 + (2.0 * F.hit.x));
    if (!hit)
    {
        return bg + gl;
    }
    float3 x = ro + (rd * t);
    float3 param_11 = x;
    float _14742 = mapS3(param_11, F, eye, hopfHue, hopfAt, cellNode);
    float d0 = _14742;
    float _14745;
    if (H)
    {
        _14745 = hopfHue;
    }
    else
    {
        _14745 = 0.5 * length(x);
    }
    float hu = _14745;
    float nd = cellNode;
    float2 at = hopfAt;
    float e = 0.00120000005699694156646728515625 * t;
    float3 param_12 = x + float3(e, 0.0, 0.0);
    float _14767 = mapS3(param_12, F, eye, hopfHue, hopfAt, cellNode);
    float3 param_13 = x + float3(0.0, e, 0.0);
    float _14775 = mapS3(param_13, F, eye, hopfHue, hopfAt, cellNode);
    float3 param_14 = x + float3(0.0, 0.0, e);
    float _14783 = mapS3(param_14, F, eye, hopfHue, hopfAt, cellNode);
    float3 n = fast::normalize(float3(_14767 - d0, _14775 - d0, _14783 - d0));
    float occ = 1.0;
    float k = 1.0;
    for (int i_1 = 1; i_1 < 4; i_1++)
    {
        float s = 0.070000000298023223876953125 * float(i_1);
        float3 param_15 = x + (n * s);
        float _14810 = mapS3(param_15, F, eye, hopfHue, hopfAt, cellNode);
        occ -= ((k * fast::max(s - _14810, 0.0)) * 2.2000000476837158203125);
        k *= 0.60000002384185791015625;
    }
    float param_16 = occ;
    occ = sat(param_16);
    float param_17 = dot(n, L);
    float df = sat(param_17);
    float param_18 = dot(n, -rd);
    float fr = pow(1.0 - sat(param_18), 4.0);
    float3 r = reflect(rd, n);
    float3 _14845;
    if (H)
    {
        int param_19 = int(mod(hu * 7.9899997711181640625, 8.0));
        float param_20 = 0.4000000059604644775390625;
        float param_21 = hu;
        _14845 = mix(palL(param_19, param_20), pal(param_21, F), float3(0.3499999940395355224609375));
    }
    else
    {
        float param_22 = 0.36000001430511474609375;
        float param_23 = 0.7200000286102294921875;
        float param_24 = hu * 0.699999988079071044921875;
        _14845 = mix(pal(param_22, F), pal(param_23, F), float3(sat(param_24)));
    }
    float3 al = _14845;
    float3 param_25 = r;
    float param_26 = dot(n, -rd);
    float param_27 = sat(param_26);
    float param_28 = 1.7999999523162841796875;
    float3 c = (((al * al) * (0.100000001490116119384765625 + (1.2999999523162841796875 * df))) * occ) + ((((env(param_25, F) * (H ? 0.3499999940395355224609375 : 0.5)) * mix(al * 1.2999999523162841796875, film(param_27, param_28) * 1.39999997615814208984375, float3(0.4000000059604644775390625))) * ((0.25 + (0.75 * fr)) + 0.25)) * occ);
    if (H)
    {
        float pu = pow(0.5 + (0.5 * cos(((at.x + at.y) - (F.flow.x * 2.2000000476837158203125)) + (hu * 6.283185482025146484375))), 24.0);
        float param_29 = hu;
        c += ((hot(param_29, F) * pu) * (1.10000002384185791015625 + (3.0 * F.hit.x)));
    }
    else
    {
        float param_30 = 0.64999997615814208984375;
        c += ((hot(param_30, F) * smoothstep(0.0500000007450580596923828125, 0.02999999932944774627685546875, nd)) * (0.89999997615814208984375 + (2.599999904632568359375 * F.hit.x)));
    }
    return mix(bg, c, float3(exp((-fast::max(t - (H ? 2.400000095367431640625 : 1.60000002384185791015625), 0.0)) * (H ? 0.1599999964237213134765625 : 0.300000011920928955078125)))) + gl;
}

static inline __attribute__((always_inline))
float3 angleHue(thread const float2& a, constant Frame& F)
{
    float param = 0.36000001430511474609375 + (0.1599999964237213134765625 * sin(a.y));
    return (mix(pal(param, F), mix(float3(1.0, 0.60000002384185791015625, 0.1599999964237213134765625), float3(0.039999999105930328369140625, 0.4000000059604644775390625, 1.0), float3(0.5 + (0.5 * cos(a.y)))), float3(0.5)) * (0.100000001490116119384765625 + (0.949999988079071044921875 * pow(0.5 + (0.5 * cos(a.x - a.y)), 1.60000002384185791015625)))) + ((float3(1.10000002384185791015625, 1.0499999523162841796875, 1.0) * pow(0.5 + (0.5 * cos(a.y)), 14.0)) * 0.4000000059604644775390625);
}

static inline __attribute__((always_inline))
float3 pendula(thread const float2& p, constant Frame& F, thread float& PX, thread float2& uv, texture2d<float> uSim, sampler uSimSmplr)
{
    int2 S = int2(uSim.get_width(), uSim.get_height());
    float2 param = uv;
    float2 f = (rt(param) * float2(S)) - float2(0.5);
    int2 i = int2(floor(f));
    f = fract(f);
    spvUnsafeArray<float3, 4> k;
    for (int j = 0; j < 4; j++)
    {
        float4 s = uSim.read(uint2(clamp(i + int2(j & 1, j >> 1), int2(0), S - int2(1))), 0);
        float2 param_1 = s.xy;
        k[j] = angleHue(param_1, F);
    }
    float3 c = mix(mix(k[0], k[1], float3(f.x)), mix(k[2], k[3], float3(f.x)), float3(f.y));
    c *= ((0.550000011920928955078125 + (0.449999988079071044921875 * F.tone.z)) + (0.5 * F.hit.x));
    float asp = F.res.x / F.res.y;
    float2 G = float2(5.0, 3.0);
    float2 cell = float2((2.0 * asp) / G.x, 2.0 / G.y);
    float2 id = fast::clamp(floor((p + float2(asp, 1.0)) / cell), float2(0.0), G - float2(1.0));
    float2 o = ((id + float2(0.5)) * cell) - float2(asp, 1.0);
    float2 param_2 = (id + float2(0.5)) / G;
    float4 s_1 = uSim.read(uint2(int2(rt(param_2) * float2(S))), 0);
    float2 q = (p - o) - float2(0.0, 0.0199999995529651641845703125);
    float2 a = float2(sin(s_1.x), -cos(s_1.x)) * 0.1180000007152557373046875;
    float2 b = a + (float2(sin(s_1.y), -cos(s_1.y)) * 0.1180000007152557373046875);
    float dk = smoothstep(0.2899999916553497314453125, 0.23499999940395355224609375, length(q));
    c = mix(c, c * 0.1599999964237213134765625, float3(dk));
    float param_3 = length(q) - 0.2619999945163726806640625;
    float param_4 = 0.0040000001899898052215576171875;
    float rim = glow(param_3, param_4);
    float param_5 = (id.x * 0.20000000298023223876953125) + (id.y * 0.3300000131130218505859375);
    c += ((hot(param_5, F) * rim) * (0.699999988079071044921875 + F.hit.x));
    float2 param_6 = q;
    float2 param_7 = float2(0.0);
    float2 param_8 = a;
    float2 param_9 = q;
    float2 param_10 = a;
    float2 param_11 = b;
    float rod = fast::min(seg(param_6, param_7, param_8), seg(param_9, param_10, param_11));
    c = mix(c, float3(1.10000002384185791015625, 1.12000000476837158203125, 1.2000000476837158203125), float3(smoothstep(PX, -PX, rod - 0.0054999999701976776123046875)));
    float2 _15254;
    if (length(q - a) < length(q - b))
    {
        _15254 = q - a;
    }
    else
    {
        _15254 = q - b;
    }
    float2 dd = _15254;
    float R = 0.02999999932944774627685546875;
    float l = length(dd) / R;
    if (l < 1.0)
    {
        float3 n = float3(dd / float2(R), sqrt(1.0 - (l * l)));
        float param_12 = (id.x * 0.20000000298023223876953125) + (id.y * 0.3300000131130218505859375);
        float3 m = hot(param_12, F);
        float param_13 = dot(n, float3(-0.507673084735870361328125, 0.609207689762115478515625, 0.609207689762115478515625));
        float param_14 = dot(n, float3(-0.3562906086444854736328125, 0.4580879509449005126953125, 0.814378559589385986328125));
        c = mix(c, (m * (0.1500000059604644775390625 + (1.10000002384185791015625 * sat(param_13)))) + (float3(1.60000002384185791015625) * pow(sat(param_14), 40.0)), float3(smoothstep(1.0, 0.920000016689300537109375, l)));
    }
    float param_15 = length(q);
    float param_16 = 0.006000000052154064178466796875;
    return c + (float3(1.2000000476837158203125) * glow(param_15, param_16));
}

static inline __attribute__((always_inline))
float3 phason(thread const float2& p, constant Frame& F, thread float& PX)
{
    float Z = 5.19999980926513671875 - (0.5 * F.hit.x);
    float param = F.flow.w * 0.119999997317790985107421875;
    float2 z = ((rot(param) * p) * Z) + float2(3.0 * sin(F.flow.x * 0.10999999940395355224609375), 2.0 * cos(F.flow.x * 0.0900000035762786865234375));
    float2 G = float2(0.0);
    spvUnsafeArray<float2, 5> e;
    spvUnsafeArray<float, 5> g;
    for (int i = 0; i < 5; i++)
    {
        float a = (float(i) * 6.283185482025146484375) / 5.0;
        e[i] = float2(cos(a), sin(a));
        g[i] = 0.20000000298023223876953125 + (0.4199999868869781494140625 * sin(((F.flow.x * 0.100000001490116119384765625) * (1.0 + (0.23000000417232513427734375 * float(i)))) + (float(i) * 2.400000095367431640625)));
    }
    float m = ((((g[0] + g[1]) + g[2]) + g[3]) + g[4]) / 5.0;
    for (int i_1 = 0; i_1 < 5; i_1++)
    {
        g[i_1] -= (m - 0.20000000298023223876953125);
        G += (e[i_1] * g[i_1]);
    }
    float2 X = (z + G) / float2(2.5);
    float3 c = float3(0.0);
    float2 _15739;
    float3 _15836;
    for (int i_2 = 0; i_2 < 4; i_2++)
    {
        int _15469 = i_2 + 1;
        for (int j = _15469; j < 5; j++)
        {
            float dt = (e[i_2].x * e[j].y) - (e[i_2].y * e[j].x);
            float2 k0 = floor(float2(dot(X, e[i_2]) - g[i_2], dot(X, e[j]) - g[j]) + float2(0.5));
            for (int n = 0; n < 9; n++)
            {
                float2 k = k0 + float2(float((n % 3) - 1), float((n / 3) - 1));
                float2 h = k + float2(g[i_2], g[j]);
                float2 x = float2((h.x * e[j].y) - (h.y * e[i_2].y), (h.y * e[i_2].x) - (h.x * e[j].x)) / float2(dt);
                float2 V = (e[i_2] * k.x) + (e[j] * k.y);
                float near = 1.0;
                for (int l = 0; l < 5; l++)
                {
                    if ((l != i_2) && (l != j))
                    {
                        float y = dot(x, e[l]) - g[l];
                        V += (e[l] * ceil(y));
                        near = fast::min(near, abs(y - floor(y + 0.5)));
                    }
                }
                float2 d = z - V;
                float2 ab = float2((d.x * e[j].y) - (d.y * e[j].x), (d.y * e[i_2].x) - (d.x * e[i_2].y)) / float2(dt);
                bool _15674 = ab.x < 0.0;
                bool _15681;
                if (!_15674)
                {
                    _15681 = ab.y < 0.0;
                }
                else
                {
                    _15681 = _15674;
                }
                bool _15688;
                if (!_15681)
                {
                    _15688 = ab.x > 1.0;
                }
                else
                {
                    _15688 = _15681;
                }
                bool _15695;
                if (!_15688)
                {
                    _15695 = ab.y > 1.0;
                }
                else
                {
                    _15695 = _15688;
                }
                if (_15695)
                {
                    continue;
                }
                bool _15703 = (j - i_2) == 1;
                bool _15711;
                if (!_15703)
                {
                    _15711 = (j - i_2) == 4;
                }
                else
                {
                    _15711 = _15703;
                }
                bool thick = _15711;
                float sn = abs(dt);
                float w = PX * Z;
                float2 E = fast::min(ab, float2(1.0) - ab) * sn;
                float ed = fast::min(E.x, E.y);
                if (E.x < E.y)
                {
                    _15739 = (float2(e[j].y, -e[j].x) * ((ab.x < 0.5) ? (-1.0) : 1.0)) * sign(dt);
                }
                else
                {
                    _15739 = (float2(-e[i_2].y, e[i_2].x) * ((ab.y < 0.5) ? (-1.0) : 1.0)) * sign(dt);
                }
                float2 nu = _15739;
                float bv = smoothstep(0.20999999344348907470703125, 0.119999997317790985107421875, ed);
                float3 N = fast::normalize(float3((nu * bv) * 0.800000011920928955078125, 1.0));
                float param_1 = (-F.flow.w) * 0.119999997317790985107421875;
                float3 _15794 = N;
                float2 _15796 = rot(param_1) * _15794.xy;
                N.x = _15796.x;
                N.y = _15796.y;
                float2 param_2 = k + (float2(float(i_2), float(j)) * 17.0);
                float id = h21(param_2);
                float param_3 = fract((float((i_2 * 2) + j) * 0.12999999523162841796875) + (id * 0.4000000059604644775390625));
                float _15824 = specAt(param_3, F);
                float lv = _15824;
                float param_4 = dot(N, float3(-0.4534134566783905029296875, 0.654930531978607177734375, 0.604551255702972412109375));
                float df = sat(param_4);
                if (thick)
                {
                    float param_5 = 0.3400000035762786865234375 + (0.07999999821186065673828125 * id);
                    _15836 = pal(param_5, F);
                }
                else
                {
                    float param_6 = 0.660000026226043701171875 + (0.07999999821186065673828125 * id);
                    _15836 = pal(param_6, F);
                }
                float3 al = _15836;
                float3 param_7 = reflect(float3(0.0, 0.0, -1.0), N);
                c = ((al * (0.119999997317790985107421875 + (0.85000002384185791015625 * df))) * (0.449999988079071044921875 + (1.10000002384185791015625 * lv))) + ((env(param_7, F) * 0.1599999964237213134765625) * (1.0 + bv));
                float2 dg = ab - float2(0.5);
                float s = length((e[i_2] * dg.x) + (e[j] * dg.y));
                float param_8 = 0.20000000298023223876953125 + (id * 0.300000011920928955078125);
                float param_9 = s - (thick ? 0.2199999988079071044921875 : 0.100000001490116119384765625);
                float param_10 = 0.01200000010430812835693359375 + (w * 0.4000000059604644775390625);
                c += ((hot(param_8, F) * glow(param_9, param_10)) * ((0.3499999940395355224609375 + (1.2000000476837158203125 * lv)) + F.hit.x));
                float fl = exp((-near) * 38.0);
                float param_11 = 0.75;
                c += ((hot(param_11, F) * fl) * (1.2000000476837158203125 + (2.0 * F.hit.x)));
                c *= smoothstep(0.01200000010430812835693359375 - w, 0.02199999988079071044921875 + w, ed);
                return c;
            }
        }
    }
    return c;
}

static inline __attribute__((always_inline))
float lor(thread const float4& a, thread const float4& b)
{
    return dot(a.xyz, b.xyz) - (a.w * b.w);
}

static inline __attribute__((always_inline))
float honey(thread float4& q, constant Frame& F, thread float& honeyCell, thread float& honeyNode)
{
    honeyCell = 0.0;
    for (int i = 0; i < 24; i++)
    {
        q.x = abs(q.x);
        q -= (float4(-0.809017002582550048828125, 0.587785243988037109375, 0.0, 0.0) * (2.0 * fast::min(0.0, dot(q, float4(-0.809017002582550048828125, 0.587785243988037109375, 0.0, 0.0)))));
        q -= (float4(0.0, -0.850650787353515625, 0.52573108673095703125, 0.0) * (2.0 * fast::min(0.0, dot(q, float4(0.0, -0.850650787353515625, 0.52573108673095703125, 0.0)))));
        q.x = abs(q.x);
        q -= (float4(-0.809017002582550048828125, 0.587785243988037109375, 0.0, 0.0) * (2.0 * fast::min(0.0, dot(q, float4(-0.809017002582550048828125, 0.587785243988037109375, 0.0, 0.0)))));
        q -= (float4(0.0, -0.850650787353515625, 0.52573108673095703125, 0.0) * (2.0 * fast::min(0.0, dot(q, float4(0.0, -0.850650787353515625, 0.52573108673095703125, 0.0)))));
        float4 param = q;
        float4 param_1 = float4(0.0, 0.0, -1.34499704837799072265625, -0.899453699588775634765625);
        float a = lor(param, param_1);
        bool _16018 = a >= (-9.9999997473787516355514526367188e-06);
        bool _16024;
        if (_16018)
        {
            _16024 = q.x >= 0.0;
        }
        else
        {
            _16024 = _16018;
        }
        bool _16030;
        if (_16024)
        {
            _16030 = dot(q, float4(-0.809017002582550048828125, 0.587785243988037109375, 0.0, 0.0)) >= (-9.9999997473787516355514526367188e-06);
        }
        else
        {
            _16030 = _16024;
        }
        if (_16030)
        {
            break;
        }
        if (a < 0.0)
        {
            q -= (float4(0.0, 0.0, -1.34499704837799072265625, -0.899453699588775634765625) * (2.0 * a));
            honeyCell += 1.0;
        }
    }
    float4 param_2 = q;
    float4 param_3 = float4(0.5558929443359375, 0.765121042728424072265625, 1.237991809844970703125, 1.85122954845428466796875);
    float A = lor(param_2, param_3);
    float4 param_4 = q;
    float4 param_5 = float4(1.1441228389739990234375, 0.371748030185699462890625, 0.601500988006591796875, 0.899453699588775634765625);
    float B = lor(param_4, param_5);
    honeyNode = acosh(fast::max(-A, 1.0));
    return fast::min(acosh(fast::max(sqrt(fast::max((A * A) - (B * B), 1.0)), 1.0)) - 0.039999999105930328369140625, honeyNode - (0.104999996721744537353515625 * (1.0 + (0.4000000059604644775390625 * F.hit.x))));
}

static inline __attribute__((always_inline))
float3 honeycomb(thread float2& p, constant Frame& F, thread float& honeyCell, thread float& honeyNode)
{
    float s = mod(F.flow.x * 0.4199999868869781494140625, 3.23379993438720703125);
    float4 P = float4(0.0, 0.0, fast::sinh(s), fast::cosh(s));
    float4 T = float4(0.0, 0.0, fast::cosh(s), fast::sinh(s));
    float param = F.flow.w * 0.1599999964237213134765625;
    p = rot(param) * p;
    float2 yw = float2(0.4199999868869781494140625 * sin(F.flow.x * 0.189999997615814208984375), 0.300000011920928955078125 * sin(F.flow.x * 0.2700000107288360595703125));
    float3 r = fast::normalize(float3(p, 1.0499999523162841796875));
    float param_1 = yw.y;
    float3 _16142 = r;
    float2 _16144 = _16142.yz * rot(param_1);
    r.y = _16144.x;
    r.z = _16144.y;
    float param_2 = yw.x;
    float3 _16153 = r;
    float2 _16155 = _16153.xz * rot(param_2);
    r.x = _16155.x;
    r.z = _16155.y;
    float4 d = float4(r.xy, 0.0, 0.0) + (T * r.z);
    float3 a = fast::normalize(cross(r, select(float3(1.0, 0.0, 0.0), float3(0.0, 1.0, 0.0), bool3(abs(r.y) < 0.89999997615814208984375))));
    float3 b = cross(a, r);
    float4 U = float4(a.xy, 0.0, 0.0) + (T * a.z);
    float4 W = float4(b.xy, 0.0, 0.0) + (T * b.z);
    float t = 0.100000001490116119384765625;
    float g = 0.0;
    bool hit = false;
    int N = int(64.0 + (40.0 * F.show.w));
    for (int i = 0; i < N; i++)
    {
        float4 param_3 = (P * fast::cosh(t)) + (d * fast::sinh(t));
        float _16236 = honey(param_3, F, honeyCell, honeyNode);
        float h = _16236;
        g += (exp((-fast::max(h, 0.0)) * 16.0) * exp((-t) * 0.5));
        if (h < (0.001000000047497451305389404296875 + (0.0007999999797903001308441162109375 * t)))
        {
            hit = true;
            break;
        }
        t += (h * 0.89999997615814208984375);
        if (t > 4.599999904632568359375)
        {
            break;
        }
    }
    float param_4 = 0.36000001430511474609375;
    float param_5 = 0.20000000298023223876953125;
    float3 fog = mix(pal(param_4, F) * 0.100000001490116119384765625, hot(param_5, F) * 0.4199999868869781494140625, float3(exp((-2.599999904632568359375) * length(p))));
    float param_6 = 0.300000011920928955078125;
    float3 gl = ((hot(param_6, F) * g) * 0.0199999995529651641845703125) * (1.0 + (2.0 * F.hit.x));
    if (!hit)
    {
        return fog + gl;
    }
    float4 X = (P * fast::cosh(t)) + (d * fast::sinh(t));
    float4 R = (P * fast::sinh(t)) + (d * fast::cosh(t));
    float4 param_7 = X;
    float _16323 = honey(param_7, F, honeyCell, honeyNode);
    float h0 = _16323;
    float nd = honeyNode;
    float cl = honeyCell;
    float e = 0.0030000000260770320892333984375 + (0.0030000000260770320892333984375 * t);
    float4 param_8 = (X * fast::cosh(e)) + (U * fast::sinh(e));
    float _16343 = honey(param_8, F, honeyCell, honeyNode);
    float4 param_9 = (X * fast::cosh(e)) + (W * fast::sinh(e));
    float _16356 = honey(param_9, F, honeyCell, honeyNode);
    float4 param_10 = (X * fast::cosh(e)) + (R * fast::sinh(e));
    float _16369 = honey(param_10, F, honeyCell, honeyNode);
    float3 n = fast::normalize(float3(_16343 - h0, _16356 - h0, _16369 - h0) + float3(0.0, 0.0, -9.9999997473787516355514526367188e-06));
    float param_11 = dot(n, float3(0.3980148732662200927734375, 0.5970222949981689453125, -0.696526050567626953125));
    float df = sat(param_11);
    float param_12 = -n.z;
    float fr = pow(1.0 - sat(param_12), 3.0);
    float param_13 = 0.36000001430511474609375;
    float param_14 = 0.699999988079071044921875;
    float3 al = mix(pal(param_13, F), pal(param_14, F), float3(0.5 + (0.5 * sin((t * 2.2000000476837158203125) - (F.flow.x * 1.39999997615814208984375)))));
    bool node = nd < 0.1599999964237213134765625;
    float3 param_15 = reflect(float3(0.0, 0.0, 1.0), n);
    float param_16 = -n.z;
    float param_17 = sat(param_16);
    float param_18 = 1.7999999523162841796875;
    float3 c = (al * (0.07999999821186065673828125 + (1.0499999523162841796875 * df))) + ((env(param_15, F) * (0.2199999988079071044921875 + (0.800000011920928955078125 * fr))) * mix(float3(1.0), film(param_17, param_18) * 1.60000002384185791015625, float3(0.60000002384185791015625)));
    if (node)
    {
        float param_19 = 0.699999988079071044921875;
        c = (c * 0.60000002384185791015625) + ((hot(param_19, F) * (0.3499999940395355224609375 + (0.89999997615814208984375 * df))) * (1.0 + (2.2000000476837158203125 * F.hit.x)));
    }
    float param_20 = 0.5;
    c += ((hot(param_20, F) * exp((-pow(fract((t * 0.3499999940395355224609375) - (F.flow.z * 0.800000011920928955078125)) - 0.5, 2.0)) * 260.0)) * (0.25 + (2.0 * F.hit.x)));
    return mix(fog, c, float3(exp((-fast::max(t - 0.4000000059604644775390625, 0.0)) * 0.519999980926513671875))) + gl;
}

static inline __attribute__((always_inline))
float3 skyText(thread const float3& d, thread const float& m, thread const float3& c, thread const float3& k, constant Frame& F, texture2d<uint> uText, sampler uTextSmplr)
{
    float a = ((m * precise::atan2(d.z, d.x)) / 6.283185482025146484375) + (F.clock.x * 0.01200000010430812835693359375);
    int L = int(F.txt.x);
    float n = ceil(18.0 / float(L));
    float H = 1.0 / (((n * float(L)) * 6.0) / 7.0);
    float W = 6.283185482025146484375 * H;
    float2 g = float2((((fract(a * n) * float(L)) * 6.0) / 7.0) * W, asin(fast::clamp(d.y, -1.0, 1.0)) - 0.0199999995529651641845703125);
    float2 param = g;
    int param_1 = 0;
    int param_2 = 0;
    int param_3 = L;
    float param_4 = W;
    float param_5 = 0.0040000001899898052215576171875;
    float t = textRow(param, param_1, param_2, param_3, param_4, param_5, uText, uTextSmplr);
    float2 param_6 = g;
    int param_7 = 0;
    int param_8 = 0;
    int param_9 = L;
    float param_10 = W;
    float param_11 = W * 0.0900000035762786865234375;
    float h = textRow(param_6, param_7, param_8, param_9, param_10, param_11, uText, uTextSmplr);
    return mix(c, k, float3(t)) + (((k * fast::max(h - t, 0.0)) * 0.4000000059604644775390625) * (1.0 + F.hit.x));
}

static inline __attribute__((always_inline))
float3 skyA(thread const float3& d, constant Frame& F, texture2d<uint> uText, sampler uTextSmplr)
{
    float2 s = float2(precise::atan2(d.z, d.x) * 2.0, d.y * 2.400000095367431640625);
    float2 param = ((d.xy * 2.2999999523162841796875) + float2(d.z * 1.7000000476837158203125)) + float2(4.0);
    int param_1 = 5;
    float _16609 = fbm(param, param_1);
    float n = _16609;
    float2 param_2 = (d.zy * 3.099999904632568359375) - float2(d.x * 1.2999999523162841796875);
    int param_3 = 4;
    float _16621 = fbm(param_2, param_3);
    float m = _16621;
    float param_4 = ((n * m) * 3.0) - 0.75;
    float2 param_5 = s;
    float param_6 = 14.0;
    float param_7 = 0.300000011920928955078125;
    float2 param_8 = s + float2(7.0);
    float param_9 = 31.0;
    float param_10 = 0.25;
    float3 c = (((float3(0.021600000560283660888671875, 0.0035999999381601810455322265625, 0.0504000000655651092529296875) + ((mix(float3(1.0, 0.07999999821186065673828125, 0.5), float3(0.039999999105930328369140625, 0.4000000059604644775390625, 1.0), float3(smoothstep(0.300000011920928955078125, 0.699999988079071044921875, m))) * pow(n, 3.2000000476837158203125)) * 2.2000000476837158203125)) + ((float3(1.0, 0.60000002384185791015625, 0.1599999964237213134765625) * pow(sat(param_4), 2.0)) * 1.39999997615814208984375)) + float3(stars(param_5, param_6, param_7, F) * 1.7999999523162841796875)) + float3(stars(param_8, param_9, param_10, F));
    float3 P = float3(0.717128813266754150390625, 0.28685152530670166015625, 0.635171234607696533203125);
    float r = length(d - P);
    float R = 0.300000011920928955078125;
    if ((dot(d, P) > 0.0) && (r < R))
    {
        float3 e = fast::normalize(cross(P, float3(0.0, 1.0, 0.0)));
        float3 f = cross(e, P);
        float3 N = float3(dot(d, e) / R, dot(d, f) / R, 0.0);
        N.z = sqrt(fast::max(1.0 - dot(N.xy, N.xy), 0.0));
        float param_11 = dot(N, float3(-0.737864792346954345703125, 0.527046263217926025390625, 0.4216370284557342529296875));
        float l = sat(param_11);
        float2 param_12 = N.xy * 4.0;
        int param_13 = 3;
        float _16739 = fbm(param_12, param_13);
        float2 param_14 = float2((N.x * 1.39999997615814208984375) + (F.clock.x * 0.0199999995529651641845703125), (N.y * 7.0) + (_16739 * 1.60000002384185791015625));
        int param_15 = 4;
        float _16745 = fbm(param_14, param_15);
        float b = _16745;
        c = (mix(float3(1.0, 0.60000002384185791015625, 0.1599999964237213134765625), float3(1.0, 0.14000000059604644775390625, 0.0199999995529651641845703125), float3(b)) * (0.0199999995529651641845703125 + (1.2000000476837158203125 * l))) + (((float3(0.5, 0.939999997615814208984375, 1.0) * pow(1.0 - N.z, 3.0)) * l) * 1.2999999523162841796875);
    }
    float3 param_16 = d;
    float param_17 = -1.0;
    float3 param_18 = c;
    float3 param_19 = float3(0.625, 1.1749999523162841796875, 1.25);
    return skyText(param_16, param_17, param_18, param_19, F, uText, uTextSmplr);
}

static inline __attribute__((always_inline))
float3 skyB(thread const float3& d, constant Frame& F, texture2d<uint> uText, sampler uTextSmplr)
{
    float3 S = float3(-0.907627046108245849609375, 0.13614405691623687744140625, 0.3970868289470672607421875);
    float w = 0.0;
    float3 q = d;
    if (d.y < 0.0)
    {
        q.y = -d.y;
        float z = 1.0 / (q.y + 0.0199999995529651641845703125);
        float2 param = ((d.xz * z) * 3.0) + float2(F.clock.x);
        float2 param_1 = ((d.zx * z) * 4.0) - float2(F.clock.x);
        float2 param_2 = (d.xz * z) * 3.7000000476837158203125;
        q = fast::normalize(q + ((float3(0.0500000007450580596923828125, 0.100000001490116119384765625, 0.0500000007450580596923828125) * float3(_noise(param), _noise(param_1) - 0.300000011920928955078125, _noise(param_2))) * smoothstep(0.0, 0.100000001490116119384765625, q.y)));
        w = 1.0;
    }
    float3 param_3 = q;
    float3 param_4 = S;
    float3 c = (dusk(param_3, param_4, F) * mix(1.0, 0.550000011920928955078125, w)) + (float3(0.0, 0.0199999995529651641845703125, 0.0350000001490116119384765625) * w);
    float3 _16851;
    if (w > 0.0)
    {
        _16851 = c;
    }
    else
    {
        float3 param_5 = d;
        float param_6 = 1.0;
        float3 param_7 = c;
        float3 param_8 = float3(1.7999999523162841796875, 1.5, 1.10000002384185791015625);
        _16851 = skyText(param_5, param_6, param_7, param_8, F, uText, uTextSmplr);
    }
    return _16851;
}

static inline __attribute__((always_inline))
float3 wormhole(thread float2& p, constant Frame& F, texture2d<uint> uText, sampler uTextSmplr)
{
    float T = (F.flow.x * 0.085000000894069671630859375) + 0.119999997317790985107421875;
    float k = floor(T + 0.5);
    float l = 3.599999904632568359375 * cos(T * 3.1415927410125732421875);
    float yaw = 3.1415927410125732421875 * ((k - 1.0) + smoothstep(-0.319999992847442626953125, 0.319999992847442626953125, T - k));
    float ph = F.flow.x * 0.02999999932944774627685546875;
    float param = 0.119999997317790985107421875 * sin(F.flow.x * 0.20000000298023223876953125);
    p = rot(param) * p;
    float3 r0 = fast::normalize(float3(p, 1.0499999523162841796875));
    float param_1 = yaw;
    float3 _16912 = r0;
    float2 _16914 = _16912.xz * rot(param_1);
    r0.x = _16914.x;
    r0.z = _16914.y;
    float3 er = float3(cos(ph), 0.0, sin(ph));
    float3 et = float3(-sin(ph), 0.0, cos(ph));
    float3 v = (et * r0.x) + (float3(0.0, 1.0, 0.0) * r0.y);
    float pl = -r0.z;
    float s = length(v);
    float3 e2 = v / float3(fast::max(s, 9.9999997473787516355514526367188e-06));
    float r2 = 1.0 + (l * l);
    float b = s * sqrt(r2);
    float f = 0.0;
    float mn = 1000.0;
    int N = int(70.0 + (40.0 * F.show.w));
    for (int i = 0; i < N; i++)
    {
        r2 = 1.0 + (l * l);
        float dt = (0.100000001490116119384765625 * sqrt(r2)) * (1.0 + (0.119999997317790985107421875 * abs(l)));
        float a = ((b * b) * l) / (r2 * r2);
        float lm = l + ((pl * dt) * 0.5);
        float pm = pl + ((a * dt) * 0.5);
        float q = 1.0 + (lm * lm);
        l += (pm * dt);
        pl += ((((b * b) * lm) / (q * q)) * dt);
        f += ((b / q) * dt);
        mn = fast::min(mn, abs(l));
        if (abs(l) > 40.0)
        {
            break;
        }
    }
    float3 n = (er * cos(f)) + (e2 * sin(f));
    float3 t = (e2 * cos(f)) - (er * sin(f));
    float br = b / sqrt(1.0 + (l * l));
    float _17092;
    if (l > 0.0)
    {
        _17092 = pl;
    }
    else
    {
        _17092 = -pl;
    }
    float3 d = fast::normalize((n * _17092) + (t * br));
    float3 _17109;
    if (l > 0.0)
    {
        float3 param_2 = d;
        _17109 = skyA(param_2, F, uText, uTextSmplr);
    }
    else
    {
        float3 param_3 = d;
        _17109 = skyB(param_3, F, uText, uTextSmplr);
    }
    float3 c = _17109;
    float ring = exp((-abs(b - 1.0)) * 34.0);
    c += ((mix(float3(0.5, 0.939999997615814208984375, 1.0), float3(1.0, 0.60000002384185791015625, 0.1599999964237213134765625), float3(0.5 + (0.5 * sin(F.flow.x)))) * ring) * (0.3499999940395355224609375 + (1.60000002384185791015625 * F.hit.x)));
    return c;
}

static inline __attribute__((always_inline))
float staticInk(thread const float2& p, thread const float& px, constant Frame& F, texture2d<uint> uText, sampler uTextSmplr)
{
    int n = int(F.txt.x) - 3;
    float h = fast::min(0.62000000476837158203125, 21.0 / (6.0 * float(n)));
    float2 param = p + float2((((float(n) * 3.0) * h) / 7.0) - ((0.5 * h) / 7.0), 0.0);
    int param_1 = 0;
    int param_2 = 0;
    int param_3 = n;
    float param_4 = h;
    float param_5 = px;
    return textRow(param, param_1, param_2, param_3, param_4, param_5, uText, uTextSmplr);
}

static inline __attribute__((always_inline))
float3 dendrite(thread const float2& p, constant Frame& F, texture2d<uint> uText, sampler uTextSmplr, thread float& PX, thread float2& uv, texture2d<float> uSim, sampler uSimSmplr)
{
    float2 param = uv;
    float4 param_1;
    float4 param_2;
    float4 _17154 = state(param, param_1, param_2, uSim, uSimSmplr);
    float4 gx = param_1;
    float4 gy = param_2;
    float4 s = _17154;
    float ice = smoothstep(0.25, 0.75, s.x);
    float3 n = fast::normalize(float3((-gx.x) - (gx.y * 0.800000011920928955078125), (-gy.x) - (gy.y * 0.800000011920928955078125), 0.1599999964237213134765625));
    float3 r = refract(float3(0.0, 0.0, -1.0), n, 0.7599999904632568359375);
    float2 q = p + (r.xy * 0.3499999940395355224609375);
    float2 param_3 = (q * 1.5) + float2(F.clock.x * 0.02999999932944774627685546875);
    int param_4 = 4;
    float _17198 = fbm(param_3, param_4);
    float2 param_5 = q;
    float param_6 = 14.0;
    float param_7 = 0.119999997317790985107421875;
    float3 bg = (mix(float3(0.00999999977648258209228515625, 0.02199999988079071044921875, 0.070000000298023223876953125), float3(0.0199999995529651641845703125, 0.100000001490116119384765625, 0.20000000298023223876953125), float3(_17198)) + ((float3(0.0500000007450580596923828125, 0.09399999678134918212890625, 0.100000001490116119384765625) * smoothstep(0.0, 0.800000011920928955078125, s.y)) * (1.0 - ice))) + float3(stars(param_5, param_6, param_7, F) * 0.699999988079071044921875);
    float param_8 = dot(n, float3(-0.50636970996856689453125, 0.6582806110382080078125, 0.557006657123565673828125));
    float df = sat(param_8);
    float age = s.z;
    float param_9 = n.z;
    float param_10 = 1.2999999523162841796875 + (1.7999999523162841796875 * fract(age * 0.3499999940395355224609375));
    float3 fi = film(param_9, param_10);
    float3 param_11 = reflect(float3(0.0, 0.0, -1.0), n);
    float param_12 = dot(reflect(float3(0.0, 0.0, -1.0), n), float3(-0.4120209515094757080078125, 0.618031442165374755859375, 0.66953408718109130859375));
    float3 c = ((((bg * 1.60000002384185791015625) * float3(0.550000011920928955078125, 0.85000002384185791015625, 1.0499999523162841796875)) + (float3(0.0500000007450580596923828125, 0.1500000059604644775390625, 0.23999999463558197021484375) * (0.4000000059604644775390625 + df))) + (((env(param_11, F) * 0.20000000298023223876953125) * fi) * 1.5)) + ((float3(1.5, 1.60000002384185791015625, 1.7999999523162841796875) * pow(sat(param_12), 44.0)) * (0.800000011920928955078125 + F.hit.x));
    c += (((mix(float3(0.5, 0.939999997615814208984375, 1.0), float3(0.519999980926513671875, 0.119999997317790985107421875, 1.0), float3(0.5 + (0.5 * sin(age * 2.2000000476837158203125)))) * exp((-pow(fract((age * 0.5) - (F.flow.x * 0.3499999940395355224609375)) - 0.5, 2.0)) * 90.0)) * 0.550000011920928955078125) * (0.4000000059604644775390625 + (1.60000002384185791015625 * F.hit.x)));
    float2 param_13 = p;
    float param_14 = PX * 2.0;
    float t = staticInk(param_13, param_14, F, uText, uTextSmplr);
    c += ((float3(0.550000011920928955078125, 0.89999997615814208984375, 1.2000000476837158203125) * t) * 0.3499999940395355224609375);
    float e = length(float2(gx.x, gy.x));
    c = mix(bg, c, float3(ice));
    float param_15 = e * 6.0;
    return c + (((float3(0.5, 0.939999997615814208984375, 1.0) * sat(param_15)) * (1.0 - (ice * 0.60000002384185791015625))) * (0.550000011920928955078125 + (1.2000000476837158203125 * F.hit.x)));
}

static inline __attribute__((always_inline))
float3 heat(thread const float& T)
{
    float t = fast::clamp(T, 0.119999997317790985107421875, 6.0) * 65.0;
    float3 _17353;
    if (t <= 66.0)
    {
        float param = (0.3900800049304962158203125 * log(t)) - 0.6318399906158447265625;
        float _17366;
        if (t < 19.0)
        {
            _17366 = 0.0;
        }
        else
        {
            float param_1 = (0.54321002960205078125 * log(t - 10.0)) - 1.19624996185302734375;
            _17366 = sat(param_1);
        }
        _17353 = float3(1.0, sat(param), _17366);
    }
    else
    {
        float param_2 = 1.29289996623992919921875 * pow(t - 60.0, -0.13320000469684600830078125);
        float param_3 = 1.129889965057373046875 * pow(t - 60.0, -0.075510002672672271728515625);
        _17353 = float3(sat(param_2), sat(param_3), 1.0);
    }
    float3 c = _17353;
    return c * c;
}

static inline __attribute__((always_inline))
float3 lightspeed(thread const float2& p, constant Frame& F, texture2d<uint> uText, sampler uTextSmplr, thread float& PX)
{
    float be = fast::clamp((0.62000000476837158203125 + (0.3400000035762786865234375 * sin(F.flow.x * 0.310000002384185791015625))) + (0.100000001490116119384765625 * F.hit.x), 0.0500000007450580596923828125, 0.97500002384185791015625);
    float g = 1.0 / sqrt(1.0 - (be * be));
    float z = F.flow.x * 3.099999904632568359375;
    float param = 0.20000000298023223876953125 * sin(F.flow.x * 0.17000000178813934326171875);
    float3 n = fast::normalize(float3(rot(param) * p, 0.62000000476837158203125));
    float D = 1.0 / (g * (1.0 - (be * n.z)));
    float3 d = fast::normalize(float3(n.xy / float2(g * (1.0 - (be * n.z))), (n.z - be) / (1.0 - (be * n.z))));
    float3 ro = float3(1.5 + (0.3499999940395355224609375 * sin(F.flow.x * 0.23000000417232513427734375)), 1.5 + (0.300000011920928955078125 * cos(F.flow.x * 0.2899999916553497314453125)), z);
    float t = 0.0500000007450580596923828125;
    bool hit = false;
    float3 c = float3(0.0);
    int N = int(64.0 + (40.0 * F.show.w));
    float gl = 0.0;
    for (int i = 0; i < N; i++)
    {
        float3 x = ro + (d * t);
        x -= (floor((x / float3(3.0)) + float3(0.5)) * 3.0);
        float h = fast::min(fast::min(length(x.xy), fast::min(length(x.yz), length(x.xz))) - 0.07500000298023223876953125, length(x) - (0.20000000298023223876953125 * (1.0 + (0.4000000059604644775390625 * F.hit.x))));
        gl += (exp((-h) * 7.0) * exp((-t) * 0.0599999986588954925537109375));
        if (h < ((0.00120000005699694156646728515625 * t) + 0.0005000000237487256526947021484375))
        {
            hit = true;
            break;
        }
        t += (h * 0.949999988079071044921875);
        if (t > 46.0)
        {
            break;
        }
    }
    float I = (D * D) * D;
    I /= (1.0 + (0.3400000035762786865234375 * I));
    float param_1 = 0.62000000476837158203125 * D;
    float3 warm = heat(param_1);
    if (hit)
    {
        float3 x_1 = ro + (d * t);
        float3 o = floor((x_1 / float3(3.0)) + float3(0.5));
        float3 y = x_1 - (o * 3.0);
        float h0 = fast::min(fast::min(length(y.xy), fast::min(length(y.yz), length(y.xz))) - 0.07500000298023223876953125, length(y) - (0.20000000298023223876953125 * (1.0 + (0.4000000059604644775390625 * F.hit.x))));
        float e = (0.00150000001303851604461669921875 * t) + 0.0005000000237487256526947021484375;
        float3 q = y + float3(e, 0.0, 0.0);
        float3 r = y + float3(0.0, e, 0.0);
        float3 w = y + float3(0.0, 0.0, e);
        float3 _17728 = (float3(fast::min(fast::min(length(q.xy), fast::min(length(q.yz), length(q.xz))) - 0.07500000298023223876953125, length(q) - (0.20000000298023223876953125 * (1.0 + (0.4000000059604644775390625 * F.hit.x)))), fast::min(fast::min(length(r.xy), fast::min(length(r.yz), length(r.xz))) - 0.07500000298023223876953125, length(r) - (0.20000000298023223876953125 * (1.0 + (0.4000000059604644775390625 * F.hit.x)))), fast::min(fast::min(length(w.xy), fast::min(length(w.yz), length(w.xz))) - 0.07500000298023223876953125, length(w) - (0.20000000298023223876953125 * (1.0 + (0.4000000059604644775390625 * F.hit.x))))) - float3(h0)) + float3(1.0000000116860974230803549289703e-07);
        float3 nn = fast::normalize(_17728);
        bool node = length(y) < 0.23999999463558197021484375;
        float param_2 = dot(nn, float3(0.3980148732662200927734375, 0.696526050567626953125, -0.5970222949981689453125));
        float param_3 = dot(nn, -d);
        float k = (0.100000001490116119384765625 + (0.75 * sat(param_2))) + (0.3499999940395355224609375 * pow(1.0 - sat(param_3), 3.0));
        float _17755;
        if (node)
        {
            _17755 = 0.949999988079071044921875;
        }
        else
        {
            float3 param_4 = o;
            float _17761 = h31(param_4);
            _17755 = 0.4199999868869781494140625 + (0.100000001490116119384765625 * _17761);
        }
        float T = _17755;
        float pu = exp((-pow(fract((x_1.z * 0.054999999701976776123046875) - (F.clock.y * 0.25)) - 0.5, 2.0)) * 200.0);
        float param_5 = T * D;
        c = ((heat(param_5) * ((k * (node ? 1.7999999523162841796875 : 0.699999988079071044921875)) + (pu * 1.60000002384185791015625))) * I) * exp((-t) * 0.054999999701976776123046875);
    }
    c += (((warm * gl) * 0.006000000052154064178466796875) * I);
    float _17822;
    for (int i_1 = 0; i_1 < 9; i_1++)
    {
        if (d.z > 0.0)
        {
            _17822 = float(i_1) + 1.0;
        }
        else
        {
            _17822 = -float(i_1);
        }
        float zk = (floor(z / 9.0) + _17822) * 9.0;
        float tt = (zk - z) / d.z;
        bool _17843 = tt < 0.300000011920928955078125;
        bool _17852;
        if (!_17843)
        {
            _17852 = hit && (tt > t);
        }
        else
        {
            _17852 = _17843;
        }
        if (_17852)
        {
            continue;
        }
        float3 x_2 = ro + (d * tt);
        int L = int(F.txt.x);
        int j = int(mod(zk / 9.0, float(L)));
        float w_1 = (PX * tt) * 1.5;
        float2 q_1 = x_2.xy - float2(1.5);
        int param_6 = j;
        int param_7 = 0;
        float2 param_8 = (float2(q_1.x, -q_1.y) * 3.2999999523162841796875) + float2(2.5, 3.5);
        int param_9 = chr(param_6, param_7, uText, uTextSmplr);
        float param_10 = fast::clamp(w_1 * 3.2999999523162841796875, 0.02999999932944774627685546875, 0.5);
        float a = glyph(param_8, param_9, param_10, uText, uTextSmplr);
        int param_11 = j;
        int param_12 = 0;
        float2 param_13 = (float2(q_1.x, -q_1.y) * 3.2999999523162841796875) + float2(2.5, 3.5);
        int param_14 = chr(param_11, param_12, uText, uTextSmplr);
        float param_15 = 0.5;
        float h_1 = glyph(param_13, param_14, param_15, uText, uTextSmplr);
        float param_16 = 0.800000011920928955078125 * D;
        c += ((((heat(param_16) * ((a * 1.5) + (h_1 * 0.3499999940395355224609375))) * I) * exp((-tt) * 0.04500000178813934326171875)) * smoothstep(0.300000011920928955078125, 3.0, tt));
    }
    float2 param_17 = (d.xy / float2(fast::max(abs(d.z), 0.20000000298023223876953125))) * 1.5;
    float param_18 = 16.0;
    float param_19 = 0.14000000059604644775390625;
    float param_20 = 0.89999997615814208984375 * D;
    return fast::min(c, float3(9.0)) + ((((heat(param_20) * stars(param_17, param_18, param_19, F)) * I) * 0.3499999940395355224609375) * float(!hit));
}

static inline __attribute__((always_inline))
float3 superfluid(thread const float2& p, constant Frame& F, texture2d<uint> uText, sampler uTextSmplr, thread float& PX, thread float2& uv, texture2d<float> uSim, sampler uSimSmplr)
{
    float2 param = uv;
    float4 param_1;
    float4 param_2;
    float4 _17983 = state(param, param_1, param_2, uSim, uSimSmplr);
    float4 gx = param_1;
    float4 gy = param_2;
    float4 s = _17983;
    float n = dot(s.xy, s.xy);
    float a = precise::atan2(s.y, s.x) / 6.283185482025146484375;
    float2 param_3 = p;
    float param_4 = PX;
    float t = scrollInk(param_3, param_4, F, uText, uTextSmplr);
    float2 param_5 = p;
    float param_6 = 0.0500000007450580596923828125;
    float e = scrollInk(param_5, param_6, F, uText, uTextSmplr);
    float2 dn = float2(dot(s.xy, gx.xy), dot(s.xy, gy.xy)) * 2.0;
    float2 j = float2((s.x * gx.y) - (s.y * gx.x), (s.x * gy.y) - (s.y * gy.x)) / float2(fast::max(n, 0.0500000007450580596923828125));
    float3 N = fast::normalize(float3((-dn) * 1.5, 0.4199999868869781494140625));
    float sp = length(j);
    float param_7 = dot(N, float3(-0.507673084735870361328125, 0.609207689762115478515625, 0.609207689762115478515625));
    float df = sat(param_7);
    float param_8 = 0.36000001430511474609375 + (0.300000011920928955078125 * cos(6.283185482025146484375 * a));
    float param_9 = a;
    float3 h = mix(pal(param_8, F), rainbow(param_9), float3(0.300000011920928955078125));
    float3 param_10 = reflect(float3(0.0, 0.0, -1.0), N);
    float param_11 = n;
    float param_12 = 0.300000011920928955078125;
    float param_13 = (sp * 2.400000095367431640625) - 0.3499999940395355224609375;
    float3 c = ((((h * h) * (0.07999999821186065673828125 + (0.62000000476837158203125 * df))) * smoothstep(0.0, 1.0, n)) + ((env(param_10, F) * 0.100000001490116119384765625) * sat(param_11))) + (((hot(param_12, F) * sat(param_13)) * 0.800000011920928955078125) * (1.0 + F.hit.x));
    float ln = pow(0.5 + (0.5 * cos((6.283185482025146484375 * a) * 4.0)), 24.0);
    c += (((float3(1.0) * ln) * 0.100000001490116119384765625) * n);
    float co = smoothstep(0.550000011920928955078125, 0.0199999995529651641845703125, n) * (1.0 - smoothstep(0.0, 0.300000011920928955078125, e));
    c += ((float3(1.0499999523162841796875, 1.269999980926513671875, 1.2999999523162841796875) * co) * (1.0 + (2.599999904632568359375 * F.hit.x)));
    float2 param_14 = p + float2(0.01200000010430812835693359375, -0.01400000043213367462158203125);
    float param_15 = PX;
    float in2 = scrollInk(param_14, param_15, F, uText, uTextSmplr);
    float param_16 = 0.0500000007450580596923828125;
    c = mix(c, float3(0.01200000010430812835693359375, 0.01200000010430812835693359375, 0.02999999932944774627685546875) + (pal(param_16, F) * 0.119999997317790985107421875), float3(t * 0.920000016689300537109375));
    float param_17 = 0.60000002384185791015625;
    float2 param_18 = p;
    float param_19 = 0.02999999932944774627685546875;
    float param_20 = t - in2;
    return (c + ((hot(param_17, F) * fast::max(scrollInk(param_18, param_19, F, uText, uTextSmplr) - t, 0.0)) * 1.10000002384185791015625)) + ((float3(1.10000002384185791015625) * sat(param_20)) * 0.5);
}

static inline __attribute__((always_inline))
float solDE(thread float3& x, constant Frame& F, thread float3& solId, thread float& solNode)
{
    float k = floor((x.z / 0.962423622608184814453125) + 0.5);
    x.z -= (k * 0.962423622608184814453125);
    float3 _18209 = x;
    float2 _18211 = _18209.xy * float2(exp(k * 0.962423622608184814453125), exp((-k) * 0.962423622608184814453125));
    x.x = _18211.x;
    x.y = _18211.y;
    float2 m = x.xy * float2x2(float2(0.850650787353515625, -0.52573108673095703125), float2(0.52573108673095703125, 0.850650787353515625));
    float2 c = floor(m + float2(0.5));
    solId = float3(c, k);
    float2 q = float2x2(float2(0.850650787353515625, -0.52573108673095703125), float2(0.52573108673095703125, 0.850650787353515625)) * (m - c);
    q *= float2(exp(x.z), exp(-x.z));
    float rod = length(q) - 0.0500000007450580596923828125;
    float b = length(float3(q, x.z));
    solNode = b - (0.17000000178813934326171875 * (1.0 + (0.300000011920928955078125 * F.hit.x)));
    float ring = length(float2(length(q) - 0.300000011920928955078125, x.z)) - 0.02199999988079071044921875;
    return fast::min(fast::min(rod, solNode), ring);
}

static inline __attribute__((always_inline))
float3 solScene(thread const float2& p, constant Frame& F, thread float3& solId, thread float& solNode)
{
    float z = mod(F.flow.x * 0.23999999463558197021484375, 2.88727092742919921875);
    float3 x = float3(0.688190937042236328125, 0.162459850311279296875, z);
    float3 r = fast::normalize(float3(p, 0.949999988079071044921875));
    float param = (-0.550000011920928955078125) + (0.75 * sin(F.flow.x * 0.12999999523162841796875));
    float3 _18315 = r;
    float2 _18317 = _18315.yz * rot(param);
    r.y = _18317.x;
    r.z = _18317.y;
    float param_1 = F.flow.w * 0.119999997317790985107421875;
    float3 _18327 = r;
    float2 _18329 = _18327.xy * rot(param_1);
    r.x = _18329.x;
    r.y = _18329.y;
    float param_2 = 0.5 * sin(F.flow.x * 0.0900000035762786865234375);
    float3 _18341 = r;
    float2 _18343 = _18341.xz * rot(param_2);
    r.x = _18343.x;
    r.z = _18343.y;
    float3 v = float3(r.x, r.z, r.y);
    float t = 0.0;
    float g = 0.0;
    bool hit = false;
    int N = int(110.0 + (60.0 * F.show.w));
    for (int i = 0; i < N; i++)
    {
        float3 param_3 = x;
        float _18378 = solDE(param_3, F, solId, solNode);
        float d = _18378;
        g += (exp((-fast::max(d, 0.0)) * 13.0) * exp((-t) * 0.3499999940395355224609375));
        if (d < (0.001000000047497451305389404296875 + (0.00120000005699694156646728515625 * t)))
        {
            hit = true;
            break;
        }
        float h = fast::clamp(d * 0.550000011920928955078125, 0.0040000001899898052215576171875, 0.14000000059604644775390625);
        float3 a = float3((-v.x) * v.z, v.y * v.z, (v.x * v.x) - (v.y * v.y));
        float3 w = v + ((a * h) * 0.5);
        float zm = x.z + ((v.z * h) * 0.5);
        v = fast::normalize(v + (float3((-w.x) * w.z, w.y * w.z, (w.x * w.x) - (w.y * w.y)) * h));
        x += (float3(exp(-zm) * w.x, exp(zm) * w.y, w.z) * h);
        t += h;
        if (t > 7.0)
        {
            break;
        }
    }
    float param_4 = 0.02999999932944774627685546875;
    float param_5 = 0.300000011920928955078125;
    float3 fog = mix(pal(param_4, F) * 0.300000011920928955078125, hot(param_5, F) * 0.4000000059604644775390625, float3(0.5 + (0.5 * v.z)));
    float param_6 = 0.550000011920928955078125;
    float3 gl = ((hot(param_6, F) * g) * 0.01600000075995922088623046875) * (1.0 + (2.0 * F.hit.x));
    if (!hit)
    {
        return (fog * 0.60000002384185791015625) + gl;
    }
    float3 param_7 = x;
    float _18536 = solDE(param_7, F, solId, solNode);
    float d0 = _18536;
    float nd = solNode;
    float e = 0.00150000001303851604461669921875 + (0.00150000001303851604461669921875 * t);
    float3 id = solId;
    float3 E = float3(exp(-x.z), exp(x.z), 1.0);
    float3 param_8 = x + float3(e * E.x, 0.0, 0.0);
    float _18563 = solDE(param_8, F, solId, solNode);
    float3 param_9 = x + float3(0.0, e * E.y, 0.0);
    float _18572 = solDE(param_9, F, solId, solNode);
    float3 param_10 = x + float3(0.0, 0.0, e);
    float _18578 = solDE(param_10, F, solId, solNode);
    float3 n = fast::normalize((float3(_18563, _18572, _18578) - float3(d0)) + float3(1.0000000116860974230803549289703e-07));
    if (dot(n, v) > 0.0)
    {
        n = -n;
    }
    float param_11 = dot(n, float3(0.4239991605281829833984375, 0.317999362945556640625, 0.847998321056365966796875));
    float df = sat(param_11);
    float param_12 = dot(n, -v);
    float fr = pow(1.0 - sat(param_12), 3.0);
    bool node = nd < 0.01200000010430812835693359375;
    float3 _18617;
    if (node)
    {
        float2 param_13 = id.xy;
        float param_14 = h21(param_13) * 0.699999988079071044921875;
        _18617 = hot(param_14, F);
    }
    else
    {
        float param_15 = 0.36000001430511474609375;
        float param_16 = 0.699999988079071044921875;
        _18617 = mix(pal(param_15, F), pal(param_16, F), float3(0.5 + (0.5 * sin(((x.z * 6.283185482025146484375) / 0.962423622608184814453125) - F.flow.x))));
    }
    float3 al = _18617;
    float3 param_17 = reflect(v, n);
    float param_18 = dot(n, -v);
    float param_19 = sat(param_18);
    float param_20 = 1.89999997615814208984375;
    float3 c = ((al * al) * (0.119999997317790985107421875 + (1.0499999523162841796875 * df))) + ((env(param_17, F) * (0.25 + (0.75 * fr))) * mix(float3(1.0), film(param_19, param_20) * 1.60000002384185791015625, float3(0.60000002384185791015625)));
    if (node)
    {
        float param_21 = 0.699999988079071044921875;
        c += ((hot(param_21, F) * 0.300000011920928955078125) * (1.0 + (3.0 * F.hit.x)));
    }
    return mix(fog * 0.60000002384185791015625, c, float3(exp(((-t) * t) * 0.10999999940395355224609375))) + gl;
}

static inline __attribute__((always_inline))
float3 lichtenberg(thread const float2& p, constant Frame& F, texture2d<uint> uText, sampler uTextSmplr, thread float& PX, thread float2& uv, texture2d<float> uSim, sampler uSimSmplr)
{
    float2 param = uv;
    float4 param_1;
    float4 param_2;
    float4 _18711 = state(param, param_1, param_2, uSim, uSimSmplr);
    float4 gx = param_1;
    float4 gy = param_2;
    float4 s = _18711;
    float E = length(float2(gx.x, gy.x));
    float cd = s.y;
    float ht = s.z;
    float2 param_3 = p;
    float param_4 = PX * 1.5;
    float t = staticInk(param_3, param_4, F, uText, uTextSmplr);
    float param_5 = s.x * 1.10000002384185791015625;
    float3 c = mix(float3(0.006000000052154064178466796875, 0.008000000379979610443115234375, 0.02999999932944774627685546875), float3(0.1143999993801116943359375, 0.0263999998569488525390625, 0.2199999988079071044921875), float3(sat(param_5)));
    float iso = abs(fract((s.x * 14.0) - (F.clock.x * 0.25)) - 0.5);
    c += ((float3(0.004800000227987766265869140625, 0.048000000417232513427734375, 0.119999997317790985107421875) * smoothstep(0.4699999988079071044921875 - (E * 7.0), 0.5, iso)) * (1.0 - cd));
    float param_6 = E * 14.0;
    float param_7 = E * 9.0;
    c += (((mix(float3(0.519999980926513671875, 0.119999997317790985107421875, 1.0), float3(0.5, 0.939999997615814208984375, 1.0), float3(sat(param_6))) * sat(param_7)) * 0.550000011920928955078125) * (1.0 + F.hit.y));
    float param_8 = ht * 1.2999999523162841796875;
    float3 hotc = mix(float3(0.41600000858306884765625, 0.09600000083446502685546875, 0.800000011920928955078125), float3(1.7000000476837158203125, 1.7999999523162841796875, 2.2000000476837158203125), float3(sat(param_8)));
    float param_9 = cd * 1.89999997615814208984375;
    c += ((hotc * sat(param_9)) * ((0.4000000059604644775390625 + ((1.89999997615814208984375 * ht) * ht)) + (1.0 * F.hit.x)));
    float param_10 = cd;
    c += (((float3(0.300000011920928955078125, 0.56400001049041748046875, 0.60000002384185791015625) * sat(param_10)) * exp((-ht) * 3.0)) * 0.3499999940395355224609375);
    c = mix(c, (float3(1.5, 1.60000002384185791015625, 1.89999997615814208984375) * (0.550000011920928955078125 + (0.800000011920928955078125 * F.hit.x))) + float3(0.125, 0.23499999940395355224609375, 0.25), float3(t));
    return c;
}

static inline __attribute__((always_inline))
float lev(thread const int& k)
{
    float _19031;
    if (k == 1)
    {
        _19031 = 2.0;
    }
    else
    {
        float _19040;
        if ((k == 0) || (k == 3))
        {
            _19040 = 3.0;
        }
        else
        {
            _19040 = (k == 4) ? 5.0 : 4.0;
        }
        _19031 = _19040;
    }
    float n = _19031;
    return (-0.5) / (n * n);
}

static inline __attribute__((always_inline))
float2 cm(thread const float2& a, thread const float2& b)
{
    return float2((a.x * b.x) - (a.y * b.y), (a.x * b.y) + (a.y * b.x));
}

static inline __attribute__((always_inline))
float2 orb(thread const int& k, thread const float3& x, thread const float& r)
{
    float2 z1 = x.xy;
    float2 param = z1;
    float2 param_1 = z1;
    float2 z2 = cm(param, param_1);
    if (k == 0)
    {
        return (float2(((3.0 * x.z) * x.z) - (r * r), 0.0) * exp((-r) / 3.0)) * 0.00284400000236928462982177734375;
    }
    if (k == 1)
    {
        return (float2(x.z, 0.0) * exp((-r) * 0.5)) * 0.0997399985790252685546875;
    }
    if (k == 2)
    {
        return ((z2 * x.z) * exp((-r) * 0.25)) * 0.00022489999537356197834014892578125;
    }
    if (k == 3)
    {
        return ((z1 * x.z) * exp((-r) / 3.0)) * 0.0069650001823902130126953125;
    }
    if (k == 4)
    {
        float2 param_2 = z2;
        float2 param_3 = z2;
        return (cm(param_2, param_3) * exp((-r) * 0.20000000298023223876953125)) * 1.5120000398383126594126224517822e-06;
    }
    if (k == 5)
    {
        return (float2(x.z * ((80.0 - (20.0 * r)) + (r * r)), 0.0) * exp((-r) * 0.25)) * 0.000492900027893483638763427734375;
    }
    if (k == 6)
    {
        return (float2(x.z * (((5.0 * x.z) * x.z) - ((3.0 * r) * r)), 0.0) * exp((-r) * 0.25)) * 8.214000263251364231109619140625e-05;
    }
    return ((z2 * (12.0 - r)) * exp((-r) * 0.25)) * 0.00022499999613501131534576416015625;
}

static inline __attribute__((always_inline))
float3 hydrogen(thread const float2& p, constant Frame& F, thread float4& gl_FragCoord)
{
    float u = F.clock.x / 6.5;
    float f = fract(u);
    int i0 = int(floor(u)) % 6;
    float w = 1.57079637050628662109375 * (0.5 - (0.37999999523162841796875 * cos(6.283185482025146484375 * f)));
    float env1 = smoothstep(0.0, 0.100000001490116119384765625, f) * smoothstep(1.0, 0.89999997615814208984375, f);
    float S = _19088[i0];
    float an = F.flow.w * 0.5;
    float3 ro = float3(sin(an) * 3.0, 1.10000002384185791015625 * sin(F.flow.x * 0.20999999344348907470703125), cos(an) * 3.0);
    float3 param = ro;
    float3 param_1 = float3(0.0);
    float2 param_2 = p;
    float param_3 = 2.5;
    float3 param_4;
    look3(param, param_1, param_2, param_3, param_4, F);
    float3 rd = param_4;
    ro = ro.xzy;
    rd = rd.xzy;
    float b = dot(ro, rd);
    float h = ((b * b) - dot(ro, ro)) + 1.4500000476837158203125;
    float2 param_5 = p;
    float param_6 = 18.0;
    float param_7 = 0.100000001490116119384765625;
    float3 bg = ((mix(float3(0.100000001490116119384765625, 0.0199999995529651641845703125, 0.3499999940395355224609375), float3(0.0199999995529651641845703125, 0.100000001490116119384765625, 0.20000000298023223876953125), float3(0.5 + (0.5 * p.x))) * 0.1599999964237213134765625) * (1.2000000476837158203125 - (0.5 * length(p)))) + float3(stars(param_5, param_6, param_7, F) * 0.60000002384185791015625);
    if (h < 0.0)
    {
        return bg;
    }
    h = sqrt(h);
    int N = int(56.0 + (40.0 * F.show.w));
    float dt = (2.0 * h) / float(N);
    float2 param_8 = gl_FragCoord.xy + float2(fract(F.clock.x) * 61.0);
    float t = ((-b) - h) + (dt * h21(param_8));
    float3 c = float3(0.0);
    float T = 1.0;
    float w0 = F.clock.x * 62.0;
    int param_9 = _19207[i0];
    float pa = w0 * lev(param_9);
    int param_10 = _19218[i0];
    float pb = w0 * lev(param_10);
    float2 ea = float2(cos(pa), -sin(pa)) * cos(w);
    float2 eb = float2(cos(pb), -sin(pb)) * sin(w);
    for (int i = 0; i < N; i++)
    {
        float3 x = (ro + (rd * t)) * S;
        x *= (1.0 - (0.0599999986588954925537109375 * F.hit.x));
        float r = length(x);
        int param_11 = _19207[i0];
        float3 param_12 = x;
        float param_13 = r;
        float2 param_14 = orb(param_11, param_12, param_13);
        float2 param_15 = ea;
        int param_16 = _19218[i0];
        float3 param_17 = x;
        float param_18 = r;
        float2 param_19 = orb(param_16, param_17, param_18);
        float2 param_20 = eb;
        float2 q = cm(param_14, param_15) + cm(param_19, param_20);
        float P = (dot(q, q) * _19312[i0]) * env1;
        if (P > 0.0040000001899898052215576171875)
        {
            float a = precise::atan2(q.y, q.x);
            float param_21 = (a / 6.283185482025146484375) + 0.0500000007450580596923828125;
            float3 k = mix(rainbow(param_21), mix(float3(1.0, 0.07999999821186065673828125, 0.5), float3(0.1500000059604644775390625, 0.800000011920928955078125, 1.0), float3(0.5 + (0.5 * cos(a)))), float3(0.449999988079071044921875));
            float sh = pow(0.5 + (0.5 * cos(((log2(P) * 6.283185482025146484375) * 0.800000011920928955078125) - (F.flow.x * 1.5))), 10.0);
            float d = fast::min(P, 1.60000002384185791015625);
            float o = 1.0 - exp(((-d) * dt) * 9.0);
            c += (((k * (((d * dt) * 4.5) + ((((sh * smoothstep(0.00999999977648258209228515625, 0.119999997317790985107421875, P)) * dt) * 2.400000095367431640625) * (1.0 + (1.5 * F.hit.x))))) + (((float3(1.10000002384185791015625) * pow(d, 3.0)) * dt) * 0.5)) * T);
            T *= (1.0 - (o * 0.75));
            if (T < 0.02999999932944774627685546875)
            {
                break;
            }
        }
        t += dt;
    }
    return (bg * T) + c;
}

fragment scene_fs_out scene_fs(scene_fs_in in [[stage_in]], constant Frame& F [[buffer(0)]], texture2d<uint> uText [[texture(1)]], texture2d_array<float> uLogo [[texture(2)]], texture2d<float> uHist [[texture(3)]], texture2d<float> uSim [[texture(4)]], sampler uTextSmplr [[sampler(1)]], sampler uLogoSmplr [[sampler(2)]], sampler uHistSmplr [[sampler(3)]], sampler uSimSmplr [[sampler(4)]], float4 gl_FragCoord [[position]])
{
    scene_fs_out out = {};
    float2 p = ((in.uv * 2.0) - float2(1.0)) * float2(F.res.x / F.res.y, 1.0);
    float PX = 2.0 / F.res.y;
    float3 c = float3(0.0);
    float matId;
    float3 eye;
    float hopfHue;
    float2 hopfAt;
    float cellNode;
    float honeyCell;
    float honeyNode;
    float3 solId;
    float solNode;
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
            float3 _19497 = balls(param_2, F, matId);
            c = _19497;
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
            float3 _19509 = fractal(param_5, F, matId);
            c = _19509;
            break;
        }
        case 6:
        {
            float2 param_6 = p;
            float3 _19513 = gridScene(param_6, F, PX);
            c = _19513;
            break;
        }
        case 7:
        {
            float2 param_7 = p;
            float3 _19517 = rings(param_7, F, matId);
            c = _19517;
            break;
        }
        case 8:
        {
            float2 param_8 = p;
            float3 _19521 = kaleido(param_8, F);
            c = _19521;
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
            float3 _19557 = icosa(param_17, F, matId);
            c = _19557;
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
            float3 _19581 = quantum(param_23, F, matId);
            c = _19581;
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
            float3 _19621 = cavern(param_33, F, matId);
            c = _19621;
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
        case 36:
        {
            float2 param_36 = p;
            c = turing(param_36, F, uText, uTextSmplr, in.uv, uSim, uSimSmplr);
            break;
        }
        case 37:
        {
            float2 param_37 = p;
            c = hyperbolic(param_37, F, uText, uTextSmplr, PX);
            break;
        }
        case 38:
        {
            float2 param_38 = p;
            c = waveFunction(param_38, F, uText, uTextSmplr, PX, in.uv, uSim, uSimSmplr);
            break;
        }
        case 39:
        case 42:
        {
            float2 param_39 = p;
            float3 _19645 = s3Scene(param_39, F, eye, hopfHue, hopfAt, cellNode);
            c = _19645;
            break;
        }
        case 40:
        {
            float2 param_40 = p;
            c = pendula(param_40, F, PX, in.uv, uSim, uSimSmplr);
            break;
        }
        case 41:
        {
            float2 param_41 = p;
            c = phason(param_41, F, PX);
            break;
        }
        case 43:
        {
            float2 param_42 = p;
            float3 _19657 = honeycomb(param_42, F, honeyCell, honeyNode);
            c = _19657;
            break;
        }
        case 44:
        {
            float2 param_43 = p;
            float3 _19661 = wormhole(param_43, F, uText, uTextSmplr);
            c = _19661;
            break;
        }
        case 45:
        {
            float2 param_44 = p;
            c = dendrite(param_44, F, uText, uTextSmplr, PX, in.uv, uSim, uSimSmplr);
            break;
        }
        case 46:
        {
            float2 param_45 = p;
            c = lightspeed(param_45, F, uText, uTextSmplr, PX);
            break;
        }
        case 47:
        {
            float2 param_46 = p;
            c = superfluid(param_46, F, uText, uTextSmplr, PX, in.uv, uSim, uSimSmplr);
            break;
        }
        case 48:
        {
            float2 param_47 = p;
            float3 _19677 = solScene(param_47, F, solId, solNode);
            c = _19677;
            break;
        }
        case 49:
        {
            float2 param_48 = p;
            c = lichtenberg(param_48, F, uText, uTextSmplr, PX, in.uv, uSim, uSimSmplr);
            break;
        }
        case 50:
        {
            float2 param_49 = p;
            c = hydrogen(param_49, F, gl_FragCoord);
            break;
        }
    }
    out.fragColor = float4(fast::clamp(c, float3(0.0), float3(48.0)), 1.0);
    return out;
}

