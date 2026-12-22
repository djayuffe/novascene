// Generated from shaders/post.frag by tools/gen_msl.sh. Do not edit.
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

constant spvUnsafeArray<float3, 8> _199 = spvUnsafeArray<float3, 8>({ float3(0.100000001490116119384765625, 0.0199999995529651641845703125, 0.3499999940395355224609375), float3(0.00999999977648258209228515625, 0.0500000007450580596923828125, 0.2199999988079071044921875), float3(0.180000007152557373046875, 0.00999999977648258209228515625, 0.0199999995529651641845703125), float3(0.0199999995529651641845703125, 0.100000001490116119384765625, 0.20000000298023223876953125), float3(0.119999997317790985107421875, 0.0199999995529651641845703125, 0.2800000011920928955078125), float3(0.00999999977648258209228515625, 0.100000001490116119384765625, 0.119999997317790985107421875), float3(0.100000001490116119384765625, 0.02999999932944774627685546875, 0.14000000059604644775390625), float3(0.02999999932944774627685546875, 0.039999999105930328369140625, 0.1599999964237213134765625) });
constant spvUnsafeArray<float3, 8> _222 = spvUnsafeArray<float3, 8>({ float3(1.0, 0.07999999821186065673828125, 0.5), float3(0.039999999105930328369140625, 0.4000000059604644775390625, 1.0), float3(1.0, 0.14000000059604644775390625, 0.0199999995529651641845703125), float3(0.039999999105930328369140625, 0.89999997615814208984375, 0.519999980926513671875), float3(0.519999980926513671875, 0.119999997317790985107421875, 1.0), float3(0.449999988079071044921875, 1.0, 0.100000001490116119384765625), float3(1.0, 0.2800000011920928955078125, 0.4000000059604644775390625), float3(0.949999988079071044921875, 0.20000000298023223876953125, 0.800000011920928955078125) });
constant spvUnsafeArray<float3, 8> _245 = spvUnsafeArray<float3, 8>({ float3(1.0, 0.60000002384185791015625, 0.1599999964237213134765625), float3(0.5, 0.939999997615814208984375, 1.0), float3(1.0, 0.7200000286102294921875, 0.2199999988079071044921875), float3(0.4199999868869781494140625, 0.3400000035762786865234375, 1.0), float3(1.0, 0.699999988079071044921875, 0.2800000011920928955078125), float3(0.0, 0.7200000286102294921875, 0.87999999523162841796875), float3(0.5, 0.7799999713897705078125, 1.0), float3(0.1500000059604644775390625, 0.800000011920928955078125, 1.0) });

struct post_fs_out
{
    float4 fragColor [[color(0)]];
};

struct post_fs_in
{
    float2 uv [[user(locn0)]];
};

static inline __attribute__((always_inline))
float2 rt(thread const float2& q)
{
    return float2(q.x, 1.0 - q.y);
}

static inline __attribute__((always_inline))
float3 key(thread const int& s, constant Frame& F)
{
    if (s == 6)
    {
        return float3(0.0, 0.300000011920928955078125, 0.2800000011920928955078125);
    }
    if (s == 14)
    {
        return float3(0.0, 0.0500000007450580596923828125, 0.699999988079071044921875);
    }
    if (((s == 1) || (s == 8)) || (s == 15))
    {
        return float3(0.0, 0.0, 0.449999988079071044921875);
    }
    if ((s == 17) || (s == 21))
    {
        return float3(0.0, 0.0, 0.89999997615814208984375);
    }
    if (s == 24)
    {
        return float3(0.0, 0.119999997317790985107421875, 0.699999988079071044921875);
    }
    if (s == 29)
    {
        return float3(0.25 * sin(F.flow.x * 0.20000000298023223876953125), 0.119999997317790985107421875, 0.89999997615814208984375);
    }
    if (s == 34)
    {
        return float3(0.1550000011920928955078125, 0.23000000417232513427734375, 0.2199999988079071044921875);
    }
    if (s == 3)
    {
        return float3(0.0, 0.4199999868869781494140625, 0.5);
    }
    if (s == 13)
    {
        return float3(0.0, 0.5, 0.5);
    }
    if ((s == 5) || (s == 33))
    {
        return float3(0.0, 0.0, 0.4000000059604644775390625);
    }
    return float3(0.0);
}

static inline __attribute__((always_inline))
float h21(thread const float2& p)
{
    float3 q = fract(p.xyx * 0.103100001811981201171875);
    q += float3(dot(q, q.yzx + float3(33.3300018310546875)));
    return fract((q.x + q.y) * q.z);
}

static inline __attribute__((always_inline))
float2 h22(thread const float2& p)
{
    float3 q = fract(p.xyx * float3(0.103100001811981201171875, 0.10300000011920928955078125, 0.097300000488758087158203125));
    q += float3(dot(q, q.yzx + float3(33.3300018310546875)));
    return fract((q.xx + q.yz) * q.zy);
}

static inline __attribute__((always_inline))
float3 agxish(thread const float3& x)
{
    return fast::clamp((x * ((x * 2.5099999904632568359375) + float3(0.02999999932944774627685546875))) / ((x * ((x * 2.4300000667572021484375) + float3(0.589999973773956298828125))) + float3(0.14000000059604644775390625)), float3(0.0), float3(1.0));
}

static inline __attribute__((always_inline))
int chr(thread const int& x, thread const int& y, texture2d<uint> uText, sampler uTextSmplr)
{
    return int(uText.read(uint2(int2(x, y)), 0).x);
}

static inline __attribute__((always_inline))
float gbit(thread const int2& c, thread const int& ch, texture2d<uint> uText, sampler uTextSmplr)
{
    bool _319 = c.x < 0;
    bool _327;
    if (!_319)
    {
        _327 = c.x > 4;
    }
    else
    {
        _327 = _319;
    }
    bool _334;
    if (!_327)
    {
        _334 = c.y < 0;
    }
    else
    {
        _334 = _327;
    }
    bool _342;
    if (!_334)
    {
        _342 = c.y > 6;
    }
    else
    {
        _342 = _334;
    }
    if (_342)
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
    bool _363 = ch == 0;
    bool _371;
    if (!_363)
    {
        _371 = q.x < (-1.0);
    }
    else
    {
        _371 = _363;
    }
    bool _379;
    if (!_371)
    {
        _379 = q.x > 6.0;
    }
    else
    {
        _379 = _371;
    }
    bool _386;
    if (!_379)
    {
        _386 = q.y < (-1.0);
    }
    else
    {
        _386 = _379;
    }
    bool _393;
    if (!_386)
    {
        _393 = q.y > 8.0;
    }
    else
    {
        _393 = _386;
    }
    if (_393)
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
    bool _479 = (c < 0) || (c >= n);
    bool _486;
    if (!_479)
    {
        _486 = q.y < (-1.0);
    }
    else
    {
        _486 = _479;
    }
    bool _493;
    if (!_486)
    {
        _493 = q.y > 8.0;
    }
    else
    {
        _493 = _486;
    }
    if (_493)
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
int look(thread const int& s, constant Frame& F)
{
    return ((s * 5) + int(F.clock.w * 8.0)) % 8;
}

static inline __attribute__((always_inline))
float3 palL(thread const int& l, thread const float& t)
{
    float x = fract(t) * 3.0;
    float3 a = _199[l];
    float3 b = _222[l];
    float3 c = _245[l];
    float f = smoothstep(0.0, 1.0, fract(x));
    float3 _257;
    if (x < 1.0)
    {
        _257 = mix(a, b, float3(f));
    }
    else
    {
        float3 _269;
        if (x < 2.0)
        {
            _269 = mix(b, c, float3(f));
        }
        else
        {
            _269 = mix(c, a, float3(f));
        }
        _257 = _269;
    }
    return _257;
}

static inline __attribute__((always_inline))
int slen(thread const int& s, texture2d<uint> uText, sampler uTextSmplr)
{
    int param = (s * 16) + 15;
    int param_1 = 9;
    return chr(param, param_1, uText, uTextSmplr);
}

static inline __attribute__((always_inline))
float beatPulse(constant Frame& F)
{
    return exp((-5.0) * F.clock.z);
}

static inline __attribute__((always_inline))
float sat(thread const float& x)
{
    return fast::clamp(x, 0.0, 1.0);
}

fragment post_fs_out post_fs(post_fs_in in [[stage_in]], constant Frame& F [[buffer(0)]], texture2d<uint> uText [[texture(1)]], texture2d<float> uSrc [[texture(2)]], texture2d<float> uBloom [[texture(3)]], sampler uTextSmplr [[sampler(1)]], sampler uSrcSmplr [[sampler(2)]], sampler uBloomSmplr [[sampler(3)]], float4 gl_FragCoord [[position]])
{
    post_fs_out out = {};
    float asp = F.res.z / F.res.w;
    float2 p = ((in.uv * 2.0) - float2(1.0)) * float2(asp, 1.0);
    float2 d = in.uv - float2(0.5);
    float px = 2.0 / F.res.w;
    float r2 = dot(d, d);
    float ca = (0.00120000005699694156646728515625 + (0.0074999998323619365692138671875 * F.hit.x)) * (0.25 + (r2 * 3.0));
    float2 param = in.uv + ((d * ca) * 2.0);
    float3 c;
    c.x = uSrc.sample(uSrcSmplr, rt(param)).x;
    float2 param_1 = in.uv;
    c.y = uSrc.sample(uSrcSmplr, rt(param_1)).y;
    float2 param_2 = in.uv - ((d * ca) * 2.0);
    c.z = uSrc.sample(uSrcSmplr, rt(param_2)).z;
    float2 param_3 = in.uv;
    float3 b = uBloom.sample(uBloomSmplr, rt(param_3)).xyz;
    float3 st = float3(0.0);
    for (int i = -4; i <= 4; i++)
    {
        float f = float(i);
        float2 param_4 = in.uv + float2(f * 0.0280000008642673492431640625, 0.0);
        st += (uBloom.sample(uBloomSmplr, rt(param_4)).xyz * exp(((-f) * f) * 0.100000001490116119384765625));
    }
    c += ((b * ((0.4199999868869781494140625 + (0.1599999964237213134765625 * F.tone.x)) + (0.2199999988079071044921875 * F.hit.x))) + ((st * float3(0.3499999940395355224609375, 0.550000011920928955078125, 1.0)) * (0.017999999225139617919921875 + (0.04500000178813934326171875 * F.hit.x))));
    float3 gh = float3(0.0);
    for (int i_1 = 1; i_1 < 4; i_1++)
    {
        float2 g = float2(0.5) - (d * (0.3499999940395355224609375 + (0.449999988079071044921875 * float(i_1))));
        float2 param_5 = g;
        gh += (fast::max(uBloom.sample(uBloomSmplr, rt(param_5)).xyz - float3(1.2000000476837158203125), float3(0.0)) * mix(float3(0.4000000059604644775390625, 0.699999988079071044921875, 1.0), float3(1.0, 0.5, 0.699999988079071044921875), float3(float(i_1) * 0.3300000131130218505859375)));
    }
    c += (((gh * 0.01600000075995922088623046875) * step(0.5, abs(F.ids.x - 10.0))) * smoothstep(0.75, 0.100000001490116119384765625, length(d)));
    int param_6 = int(F.ids.x);
    float3 kl = key(param_6, F) * float3(1.0, 1.0, step(0.999000012874603271484375, F.show.x));
    if (kl.z > 0.0)
    {
        float2 o = ((kl.xy / float2(asp, 1.0)) * 0.5) + float2(0.5);
        float2 dv = (o - in.uv) / float2(18.0);
        float2 param_7 = gl_FragCoord.xy + float2(fract(F.clock.x) * 37.0);
        float2 q = in.uv + (dv * h21(param_7));
        float3 sh = float3(0.0);
        float w = 1.0;
        for (int i_2 = 0; i_2 < 16; i_2++)
        {
            float2 param_8 = q;
            sh += (fast::max(uBloom.sample(uBloomSmplr, rt(param_8)).xyz - float3(0.2199999988079071044921875), float3(0.0)) * w);
            w *= 0.930000007152557373046875;
            q += dv;
        }
        c += (((sh * 0.026000000536441802978515625) * kl.z) * (1.0 + (1.2000000476837158203125 * F.hit.x)));
    }
    for (int i_3 = 0; i_3 < 2; i_3++)
    {
        float f_1 = float(i_3);
        float2 g_1 = ((p * (1.89999997615814208984375 + (1.2999999523162841796875 * f_1))) + float2((F.clock.x * 0.0500000007450580596923828125) * (1.0 + f_1), (-F.clock.x) * 0.0350000001490116119384765625)) + float2(f_1 * 9.0);
        float2 id = floor(g_1);
        float2 param_9 = id + float2(f_1 * 31.0);
        float2 h = h22(param_9);
        if (h.x < 0.449999988079071044921875)
        {
            continue;
        }
        float2 ce = float2(0.300000011920928955078125) + (h * 0.4000000059604644775390625);
        float2 o_1 = ((((((id + ce) - float2(f_1 * 9.0)) - float2((F.clock.x * 0.0500000007450580596923828125) * (1.0 + f_1), (-F.clock.x) * 0.0350000001490116119384765625)) / float2(1.89999997615814208984375 + (1.2999999523162841796875 * f_1))) / float2(asp, 1.0)) * 0.5) + float2(0.5);
        float R = 0.0900000035762786865234375 + (0.14000000059604644775390625 * h.y);
        float dd = length(fract(g_1) - ce);
        float disc = smoothstep(R, R * 0.89999997615814208984375, dd) * (0.550000011920928955078125 + (0.449999988079071044921875 * smoothstep(R * 0.60000002384185791015625, R * 0.949999988079071044921875, dd)));
        float2 param_10 = o_1;
        c += (((uBloom.sample(uBloomSmplr, rt(param_10)).xyz * disc) * (0.100000001490116119384765625 + (0.100000001490116119384765625 * F.band.z))) * (0.60000002384185791015625 + (0.4000000059604644775390625 * sin((F.clock.x * 0.699999988079071044921875) + (h.x * 30.0)))));
    }
    c *= (1.0 - (0.62000000476837158203125 * r2));
    c *= (1.019999980926513671875 + (0.119999997317790985107421875 * F.tone.z));
    float3 param_11 = c;
    c = agxish(param_11);
    float l = dot(c, float3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875));
    c = mix(float3(l), c, float3(1.12000000476837158203125));
    c = pow(fast::max(c, float3(0.0)), float3(0.87999999523162841796875));
    if (F.logo.w > 0.5)
    {
        float H = 0.05200000107288360595703125;
        float y = -0.954999983310699462890625;
        float adv = (6.0 * H) / 7.0;
        float a = smoothstep(-0.8849999904632568359375, -0.930000007152557373046875, p.y);
        c *= (1.0 - (0.550000011920928955078125 * a));
        float L = F.txt.y;
        float x = mod(p.x + (F.clock.x * 0.1599999964237213134765625), L * adv);
        float2 param_12 = float2(x, p.y - y);
        int param_13 = 0;
        int param_14 = 1;
        int param_15 = int(L);
        float param_16 = H;
        float param_17 = px;
        float t = textRow(param_12, param_13, param_14, param_15, param_16, param_17, uText, uTextSmplr);
        float cell = floor(x / adv);
        float on = step(F.txt.z, cell) * step(cell, (F.txt.z + F.txt.w) - 1.0);
        int param_18 = int(F.ids.x);
        int param_19 = look(param_18, F);
        float param_20 = 0.5;
        float3 hc = palL(param_19, param_20);
        c = mix(c, mix(float3(0.550000011920928955078125, 0.60000002384185791015625, 0.7200000286102294921875), (hc * 0.60000002384185791015625) + float3(0.550000011920928955078125), float3(on)), float3((t * (0.550000011920928955078125 + (0.449999988079071044921875 * on))) * smoothstep(asp, asp - 0.25, abs(p.x))));
        float pr = (((F.ids.x + F.show.z) / F.ids.z) * 2.0) - 1.0;
        float bar = step(p.y, (-1.0) + (px * 3.0));
        c = mix(c, mix(float3(0.119999997317790985107421875), hc, float3(step((in.uv.x * 2.0) - 1.0, pr))), float3(bar));
        float u = F.show.z;
        float s = smoothstep(0.014999999664723873138427734375, 0.0500000007450580596923828125, u) * (1.0 - smoothstep(0.17000000178813934326171875, 0.20999999344348907470703125, u));
        bool _1284 = s > 0.0;
        bool _1291;
        if (_1284)
        {
            _1291 = int(F.ids.x) != 0;
        }
        else
        {
            _1291 = _1284;
        }
        bool _1298;
        if (_1291)
        {
            _1298 = int(F.ids.x) != 13;
        }
        else
        {
            _1298 = _1291;
        }
        bool _1305;
        if (_1298)
        {
            _1305 = int(F.ids.x) != 14;
        }
        else
        {
            _1305 = _1298;
        }
        if (_1305)
        {
            float2 q_1 = p - float2(((-asp) + 0.10999999940395355224609375) - ((1.0 - s) * 0.119999997317790985107421875), -0.7599999904632568359375);
            int param_21 = 8;
            int n = slen(param_21, uText, uTextSmplr);
            float2 param_22 = q_1;
            int param_23 = 128;
            int param_24 = 9;
            int param_25 = n;
            float param_26 = 0.115000002086162567138671875;
            float param_27 = px;
            float g_2 = textRow(param_22, param_23, param_24, param_25, param_26, param_27, uText, uTextSmplr);
            float2 param_28 = q_1 + float2(-0.008000000379979610443115234375, 0.00999999977648258209228515625);
            int param_29 = 128;
            int param_30 = 9;
            int param_31 = n;
            float param_32 = 0.115000002086162567138671875;
            float param_33 = px;
            float sh_1 = textRow(param_28, param_29, param_30, param_31, param_32, param_33, uText, uTextSmplr);
            c *= (1.0 - ((0.699999988079071044921875 * sh_1) * s));
            c = mix(c, float3(1.0), float3(g_2 * s));
            float w_1 = ((float(n) * 6.0) * 0.115000002086162567138671875) / 7.0;
            c = mix(c, hc, float3(((s * step(abs(q_1.y + 0.087999999523162841796875), 0.004999999888241291046142578125)) * step(0.0, q_1.x)) * step(q_1.x, w_1 * s)));
        }
    }
    int param_34 = int(F.ids.x);
    int param_35 = look(param_34, F);
    float param_36 = 0.5;
    float3 ac = (palL(param_35, param_36) * 0.60000002384185791015625) + float3(0.449999988079071044921875);
    bool _1409 = F.menu.w > 0.0;
    bool _1415;
    if (_1409)
    {
        _1415 = F.menu.x < 0.5;
    }
    else
    {
        _1415 = _1409;
    }
    if (_1415)
    {
        float2 q_2 = p - float2((-asp) + 0.10999999940395355224609375, 0.89999997615814208984375);
        int param_37 = 63;
        int param_38 = 13;
        int n_1 = chr(param_37, param_38, uText, uTextSmplr);
        float2 param_39 = q_2;
        int param_40 = 0;
        int param_41 = 13;
        int param_42 = n_1;
        float param_43 = 0.0500000007450580596923828125;
        float param_44 = px;
        float g_3 = textRow(param_39, param_40, param_41, param_42, param_43, param_44, uText, uTextSmplr);
        float2 param_45 = q_2 + float2(-0.004999999888241291046142578125, 0.006000000052154064178466796875);
        int param_46 = 0;
        int param_47 = 13;
        int param_48 = n_1;
        float param_49 = 0.0500000007450580596923828125;
        float param_50 = px;
        float s_1 = textRow(param_45, param_46, param_47, param_48, param_49, param_50, uText, uTextSmplr);
        c *= (1.0 - ((0.699999988079071044921875 * s_1) * F.menu.w));
        c = mix(c, ac, float3(g_3 * F.menu.w));
    }
    if (F.menu.x > 0.001000000047497451305389404296875)
    {
        float o_2 = F.menu.x;
        float P = 0.087999999523162841796875;
        float2 m = p - float2(((-asp) + 0.17000000178813934326171875) - ((1.0 - o_2) * 0.3499999940395355224609375), 0.579999983310699462890625);
        float L_1 = F.menu.z;
        float2 b_1 = float2(m.x + 0.0900000035762786865234375, -m.y);
        float box = (((step(0.0, b_1.x) * step(b_1.x, 1.980000019073486328125)) * step(-0.17000000178813934326171875, b_1.y)) * step(b_1.y, (L_1 * P) + 0.0599999986588954925537109375)) * o_2;
        float2 param_51 = in.uv;
        c = mix(c, ((c * 0.1599999964237213134765625) + (uBloom.sample(uBloomSmplr, rt(param_51)).xyz * 0.0500000007450580596923828125)) + float3(0.006000000052154064178466796875, 0.008000000379979610443115234375, 0.01600000075995922088623046875), float3(box));
        int i_4 = int(floor(((-m.y) / P) + 0.5));
        bool _1557 = i_4 >= 0;
        bool _1564;
        if (_1557)
        {
            _1564 = i_4 < int(L_1);
        }
        else
        {
            _1564 = _1557;
        }
        if (_1564)
        {
            float2 q_3 = float2(m.x, m.y + (float(i_4) * P));
            bool on_1 = i_4 == int(F.menu.y);
            if (on_1)
            {
                c = mix(c, ac * (0.449999988079071044921875 + (0.3499999940395355224609375 * beatPulse(F))), float3(((box * step(abs(q_3.y), P * 0.4600000083446502685546875)) * step(b_1.x, 1.980000019073486328125)) * 0.75));
            }
            int param_52 = (i_4 * 42) + 41;
            int param_53 = 12;
            float2 param_54 = q_3;
            int param_55 = i_4 * 42;
            int param_56 = 12;
            int param_57 = chr(param_52, param_53, uText, uTextSmplr);
            float param_58 = 0.0460000000894069671630859375;
            float param_59 = px;
            c = mix(c, select(float3(0.62000000476837158203125, 0.670000016689300537109375, 0.7799999713897705078125), float3(1.0), bool3(on_1)), float3(textRow(param_54, param_55, param_56, param_57, param_58, param_59, uText, uTextSmplr) * o_2));
        }
        float2 h_1 = float2(m.x, (m.y + (L_1 * P)) - 0.00200000009499490261077880859375);
        int param_60 = 127;
        int param_61 = 13;
        float2 param_62 = h_1;
        int param_63 = 64;
        int param_64 = 13;
        int param_65 = chr(param_60, param_61, uText, uTextSmplr);
        float param_66 = 0.0280000008642673492431640625;
        float param_67 = px;
        float t_1 = textRow(param_62, param_63, param_64, param_65, param_66, param_67, uText, uTextSmplr);
        c = mix(c, ac, float3(t_1 * o_2));
        c = mix(c, ac, float3((((step(abs(m.y - 0.100000001490116119384765625), 0.0030000000260770320892333984375) * step(0.0, m.x)) * step(m.x, 1.84000003337860107421875)) * step(m.x, 1.84000003337860107421875 * (1.0 - F.clock.z))) * o_2));
    }
    if (F.deck.w > 0.5)
    {
        int param_68 = 191;
        int param_69 = 13;
        int n_2 = chr(param_68, param_69, uText, uTextSmplr);
        float h_2 = 0.039999999105930328369140625;
        float w_2 = ((float(n_2) * 6.0) * h_2) / 7.0;
        float x0 = p.x - (F.menu.x * ((asp - (w_2 * 0.5)) - 0.119999997317790985107421875));
        float2 q_4 = float2(x0 + (w_2 * 0.5), p.y - 0.800000011920928955078125);
        float box_1 = step(abs(x0), (w_2 * 0.5) + 0.0500000007450580596923828125) * step(abs(p.y - 0.785000026226043701171875), 0.0599999986588954925537109375);
        c *= (1.0 - (0.62000000476837158203125 * box_1));
        float2 param_70 = q_4;
        int param_71 = 128;
        int param_72 = 13;
        int param_73 = n_2;
        float param_74 = h_2;
        float param_75 = px;
        c = mix(c, float3(1.0), float3(textRow(param_70, param_71, param_72, param_73, param_74, param_75, uText, uTextSmplr)));
        float X = ((x0 / (w_2 * 0.5)) * 0.5) + 0.5;
        float ln = step(abs(p.y - 0.74500000476837158203125), 0.006000000052154064178466796875) * step(abs(x0), w_2 * 0.5);
        c = mix(c, mix(float3(0.180000007152557373046875), ac, float3(step(X, F.deck.z))), float3(ln));
    }
    float2 param_76 = (in.uv * F.res.zw) + (float2(17.0, 31.0) * floor(fract(F.clock.x) * 60.0));
    float g_4 = h21(param_76) - 0.5;
    c += float3(g_4 * ((0.02199999988079071044921875 * (1.0 - l)) + 0.0039215688593685626983642578125));
    c *= (1.0 - (0.0350000001490116119384765625 * (0.5 + (0.5 * cos((in.uv.y * F.res.w) * 3.1415927410125732421875)))));
    float param_77 = c.x;
    float param_78 = c.y;
    float param_79 = c.z;
    out.fragColor = float4(sat(param_77), sat(param_78), sat(param_79), 1.0);
    return out;
}

