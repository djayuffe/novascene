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
    float4 spec[16];
    float4 wave[32];
};

constant int kScene_tmp [[function_constant(0)]];
constant int kScene = is_function_constant_defined(kScene_tmp) ? kScene_tmp : 0;

constant spvUnsafeArray<float3, 8> _144 = spvUnsafeArray<float3, 8>({ float3(0.100000001490116119384765625, 0.0199999995529651641845703125, 0.3499999940395355224609375), float3(0.00999999977648258209228515625, 0.0500000007450580596923828125, 0.2199999988079071044921875), float3(0.180000007152557373046875, 0.00999999977648258209228515625, 0.0199999995529651641845703125), float3(0.0199999995529651641845703125, 0.100000001490116119384765625, 0.20000000298023223876953125), float3(0.119999997317790985107421875, 0.0199999995529651641845703125, 0.2800000011920928955078125), float3(0.00999999977648258209228515625, 0.100000001490116119384765625, 0.119999997317790985107421875), float3(0.100000001490116119384765625, 0.02999999932944774627685546875, 0.14000000059604644775390625), float3(0.02999999932944774627685546875, 0.039999999105930328369140625, 0.1599999964237213134765625) });
constant spvUnsafeArray<float3, 8> _167 = spvUnsafeArray<float3, 8>({ float3(1.0, 0.07999999821186065673828125, 0.5), float3(0.039999999105930328369140625, 0.4000000059604644775390625, 1.0), float3(1.0, 0.14000000059604644775390625, 0.0199999995529651641845703125), float3(0.039999999105930328369140625, 0.89999997615814208984375, 0.519999980926513671875), float3(0.519999980926513671875, 0.119999997317790985107421875, 1.0), float3(0.449999988079071044921875, 1.0, 0.100000001490116119384765625), float3(1.0, 0.2800000011920928955078125, 0.4000000059604644775390625), float3(0.949999988079071044921875, 0.20000000298023223876953125, 0.800000011920928955078125) });
constant spvUnsafeArray<float3, 8> _190 = spvUnsafeArray<float3, 8>({ float3(1.0, 0.60000002384185791015625, 0.1599999964237213134765625), float3(0.5, 0.939999997615814208984375, 1.0), float3(1.0, 0.7200000286102294921875, 0.2199999988079071044921875), float3(0.4199999868869781494140625, 0.3400000035762786865234375, 1.0), float3(1.0, 0.699999988079071044921875, 0.2800000011920928955078125), float3(0.0, 0.7200000286102294921875, 0.87999999523162841796875), float3(0.5, 0.7799999713897705078125, 1.0), float3(0.1500000059604644775390625, 0.800000011920928955078125, 1.0) });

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
    bool _274 = c.x < 0;
    bool _282;
    if (!_274)
    {
        _282 = c.x > 4;
    }
    else
    {
        _282 = _274;
    }
    bool _289;
    if (!_282)
    {
        _289 = c.y < 0;
    }
    else
    {
        _289 = _282;
    }
    bool _297;
    if (!_289)
    {
        _297 = c.y > 6;
    }
    else
    {
        _297 = _289;
    }
    if (_297)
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
    bool _318 = ch == 0;
    bool _326;
    if (!_318)
    {
        _326 = q.x < (-1.0);
    }
    else
    {
        _326 = _318;
    }
    bool _334;
    if (!_326)
    {
        _334 = q.x > 6.0;
    }
    else
    {
        _334 = _326;
    }
    bool _341;
    if (!_334)
    {
        _341 = q.y < (-1.0);
    }
    else
    {
        _341 = _334;
    }
    bool _348;
    if (!_341)
    {
        _348 = q.y > 8.0;
    }
    else
    {
        _348 = _341;
    }
    if (_348)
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
    bool _434 = (c < 0) || (c >= n);
    bool _441;
    if (!_434)
    {
        _441 = q.y < (-1.0);
    }
    else
    {
        _441 = _434;
    }
    bool _448;
    if (!_441)
    {
        _448 = q.y > 8.0;
    }
    else
    {
        _448 = _441;
    }
    if (_448)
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
    float3 a = _144[l];
    float3 b = _167[l];
    float3 c = _190[l];
    float f = smoothstep(0.0, 1.0, fract(x));
    float3 _202;
    if (x < 1.0)
    {
        _202 = mix(a, b, float3(f));
    }
    else
    {
        float3 _214;
        if (x < 2.0)
        {
            _214 = mix(b, c, float3(f));
        }
        else
        {
            _214 = mix(c, a, float3(f));
        }
        _202 = _214;
    }
    return _202;
}

static inline __attribute__((always_inline))
int slen(thread const int& s, texture2d<uint> uText, sampler uTextSmplr)
{
    int param = (s * 16) + 15;
    int param_1 = 9;
    return chr(param, param_1, uText, uTextSmplr);
}

static inline __attribute__((always_inline))
float h21(thread const float2& p)
{
    float3 q = fract(p.xyx * 0.103100001811981201171875);
    q += float3(dot(q, q.yzx + float3(33.3300018310546875)));
    return fract((q.x + q.y) * q.z);
}

static inline __attribute__((always_inline))
float sat(thread const float& x)
{
    return fast::clamp(x, 0.0, 1.0);
}

fragment post_fs_out post_fs(post_fs_in in [[stage_in]], constant Frame& F [[buffer(0)]], texture2d<uint> uText [[texture(1)]], texture2d<float> uSrc [[texture(2)]], texture2d<float> uBloom [[texture(3)]], sampler uTextSmplr [[sampler(1)]], sampler uSrcSmplr [[sampler(2)]], sampler uBloomSmplr [[sampler(3)]])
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
        gh += (fast::max(uBloom.sample(uBloomSmplr, rt(param_5)).xyz - float3(0.3499999940395355224609375), float3(0.0)) * mix(float3(0.4000000059604644775390625, 0.699999988079071044921875, 1.0), float3(1.0, 0.5, 0.699999988079071044921875), float3(float(i_1) * 0.3300000131130218505859375)));
    }
    c += ((gh * 0.02999999932944774627685546875) * smoothstep(0.75, 0.100000001490116119384765625, length(d)));
    c *= (1.0 - (0.62000000476837158203125 * r2));
    c *= (1.019999980926513671875 + (0.119999997317790985107421875 * F.tone.z));
    float3 param_6 = c;
    c = agxish(param_6);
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
        float2 param_7 = float2(x, p.y - y);
        int param_8 = 0;
        int param_9 = 1;
        int param_10 = int(L);
        float param_11 = H;
        float param_12 = px;
        float t = textRow(param_7, param_8, param_9, param_10, param_11, param_12, uText, uTextSmplr);
        float cell = floor(x / adv);
        float on = step(F.txt.z, cell) * step(cell, (F.txt.z + F.txt.w) - 1.0);
        int param_13 = int(F.ids.x);
        int param_14 = look(param_13, F);
        float param_15 = 0.5;
        float3 hc = palL(param_14, param_15);
        c = mix(c, mix(float3(0.550000011920928955078125, 0.60000002384185791015625, 0.7200000286102294921875), (hc * 0.60000002384185791015625) + float3(0.550000011920928955078125), float3(on)), float3((t * (0.550000011920928955078125 + (0.449999988079071044921875 * on))) * smoothstep(asp, asp - 0.25, abs(p.x))));
        float pr = (((F.ids.x + F.show.z) / F.ids.z) * 2.0) - 1.0;
        float bar = step(p.y, (-1.0) + (px * 3.0));
        c = mix(c, mix(float3(0.119999997317790985107421875), hc, float3(step((in.uv.x * 2.0) - 1.0, pr))), float3(bar));
        float u = F.show.z;
        float s = smoothstep(0.014999999664723873138427734375, 0.0500000007450580596923828125, u) * (1.0 - smoothstep(0.17000000178813934326171875, 0.20999999344348907470703125, u));
        bool _897 = s > 0.0;
        bool _904;
        if (_897)
        {
            _904 = int(F.ids.x) != 0;
        }
        else
        {
            _904 = _897;
        }
        bool _912;
        if (_904)
        {
            _912 = int(F.ids.x) != 13;
        }
        else
        {
            _912 = _904;
        }
        bool _920;
        if (_912)
        {
            _920 = int(F.ids.x) != 14;
        }
        else
        {
            _920 = _912;
        }
        if (_920)
        {
            float2 q = p - float2(((-asp) + 0.10999999940395355224609375) - ((1.0 - s) * 0.119999997317790985107421875), -0.7599999904632568359375);
            int param_16 = 8;
            int n = slen(param_16, uText, uTextSmplr);
            float2 param_17 = q;
            int param_18 = 128;
            int param_19 = 9;
            int param_20 = n;
            float param_21 = 0.115000002086162567138671875;
            float param_22 = px;
            float g_1 = textRow(param_17, param_18, param_19, param_20, param_21, param_22, uText, uTextSmplr);
            float2 param_23 = q + float2(-0.008000000379979610443115234375, 0.00999999977648258209228515625);
            int param_24 = 128;
            int param_25 = 9;
            int param_26 = n;
            float param_27 = 0.115000002086162567138671875;
            float param_28 = px;
            float sh = textRow(param_23, param_24, param_25, param_26, param_27, param_28, uText, uTextSmplr);
            c *= (1.0 - ((0.699999988079071044921875 * sh) * s));
            c = mix(c, float3(1.0), float3(g_1 * s));
            float w = ((float(n) * 6.0) * 0.115000002086162567138671875) / 7.0;
            c = mix(c, hc, float3(((s * step(abs(q.y + 0.087999999523162841796875), 0.004999999888241291046142578125)) * step(0.0, q.x)) * step(q.x, w * s)));
        }
    }
    float2 param_29 = (in.uv * F.res.zw) + (float2(17.0, 31.0) * floor(fract(F.clock.x) * 60.0));
    float g_2 = h21(param_29) - 0.5;
    c += float3(g_2 * ((0.02199999988079071044921875 * (1.0 - l)) + 0.0039215688593685626983642578125));
    c *= (1.0 - (0.0350000001490116119384765625 * (0.5 + (0.5 * cos((in.uv.y * F.res.w) * 3.1415927410125732421875)))));
    float param_30 = c.x;
    float param_31 = c.y;
    float param_32 = c.z;
    out.fragColor = float4(sat(param_30), sat(param_31), sat(param_32), 1.0);
    return out;
}

