// Generated from shaders/sim.frag by tools/gen_msl.sh. Do not edit.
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
constant int _1277 = (kScene & 15);
constant bool _1280 = (kScene >= 16);

constant spvUnsafeArray<float3, 8> _332 = spvUnsafeArray<float3, 8>({ float3(0.100000001490116119384765625, 0.0199999995529651641845703125, 0.3499999940395355224609375), float3(0.00999999977648258209228515625, 0.0500000007450580596923828125, 0.2199999988079071044921875), float3(0.180000007152557373046875, 0.00999999977648258209228515625, 0.0199999995529651641845703125), float3(0.0199999995529651641845703125, 0.100000001490116119384765625, 0.20000000298023223876953125), float3(0.119999997317790985107421875, 0.0199999995529651641845703125, 0.2800000011920928955078125), float3(0.00999999977648258209228515625, 0.100000001490116119384765625, 0.119999997317790985107421875), float3(0.100000001490116119384765625, 0.02999999932944774627685546875, 0.14000000059604644775390625), float3(0.02999999932944774627685546875, 0.039999999105930328369140625, 0.1599999964237213134765625) });
constant spvUnsafeArray<float3, 8> _355 = spvUnsafeArray<float3, 8>({ float3(1.0, 0.07999999821186065673828125, 0.5), float3(0.039999999105930328369140625, 0.4000000059604644775390625, 1.0), float3(1.0, 0.14000000059604644775390625, 0.0199999995529651641845703125), float3(0.039999999105930328369140625, 0.89999997615814208984375, 0.519999980926513671875), float3(0.519999980926513671875, 0.119999997317790985107421875, 1.0), float3(0.449999988079071044921875, 1.0, 0.100000001490116119384765625), float3(1.0, 0.2800000011920928955078125, 0.4000000059604644775390625), float3(0.949999988079071044921875, 0.20000000298023223876953125, 0.800000011920928955078125) });
constant spvUnsafeArray<float3, 8> _378 = spvUnsafeArray<float3, 8>({ float3(1.0, 0.60000002384185791015625, 0.1599999964237213134765625), float3(0.5, 0.939999997615814208984375, 1.0), float3(1.0, 0.7200000286102294921875, 0.2199999988079071044921875), float3(0.4199999868869781494140625, 0.3400000035762786865234375, 1.0), float3(1.0, 0.699999988079071044921875, 0.2800000011920928955078125), float3(0.0, 0.7200000286102294921875, 0.87999999523162841796875), float3(0.5, 0.7799999713897705078125, 1.0), float3(0.1500000059604644775390625, 0.800000011920928955078125, 1.0) });

struct sim_fs_out
{
    float4 fragColor [[color(0)]];
};

struct sim_fs_in
{
    float2 uv [[user(locn0)]];
};

static inline __attribute__((always_inline))
float2 rt(thread const float2& q)
{
    return float2(q.x, 1.0 - q.y);
}

static inline __attribute__((always_inline))
float4 S0(thread const float2& q, texture2d<float> uS0, sampler uS0Smplr)
{
    float2 param = q;
    return uS0.sample(uS0Smplr, rt(param));
}

static inline __attribute__((always_inline))
float2 back(thread const float2& q, thread const float2& v, thread float2& A2)
{
    return q - ((v * 0.01666666753590106964111328125) / A2);
}

static inline __attribute__((always_inline))
float curl(thread const float2& q, thread const float2& e, thread const float& h, texture2d<float> uS0, sampler uS0Smplr)
{
    float2 param = q + float2(e.x, 0.0);
    float2 param_1 = q - float2(e.x, 0.0);
    float2 param_2 = q + float2(0.0, e.y);
    float2 param_3 = q - float2(0.0, e.y);
    return (((S0(param, uS0, uS0Smplr).y - S0(param_1, uS0, uS0Smplr).y) - S0(param_2, uS0, uS0Smplr).x) + S0(param_3, uS0, uS0Smplr).x) / (2.0 * h);
}

static inline __attribute__((always_inline))
float4 S1(thread const float2& q, texture2d<float> uS1, sampler uS1Smplr)
{
    float2 param = q;
    return uS1.sample(uS1Smplr, rt(param));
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
void jet(thread const int& i, thread float2& o, thread float2& dir, constant Frame& F, thread float2& A2)
{
    float f = float(i);
    float a = ((F.flow.x * (0.550000011920928955078125 + (0.12999999523162841796875 * f))) * (((i % 2) == 0) ? 1.0 : (-1.0))) + (f * 1.57000005245208740234375);
    o = float2((cos(a) * A2.x) * 0.319999992847442626953125, sin((a * 1.2999999523162841796875) + f) * 0.550000011920928955078125);
    dir = fast::normalize((float2(-o.y, o.x) * (((i % 2) == 0) ? 1.0 : (-1.0))) - (o * 0.550000011920928955078125));
}

static inline __attribute__((always_inline))
float blob(thread const float2& d, thread const float& r)
{
    return exp((-dot(d, d)) / (r * r));
}

static inline __attribute__((always_inline))
float spec(thread int& i, constant Frame& F)
{
    i = clamp(i, 0, 63);
    return F.spec[i >> 2][i & 3];
}

static inline __attribute__((always_inline))
float specAt(thread float& x, constant Frame& F)
{
    x = fast::clamp(x, 0.0, 1.0) * 63.0;
    int i = int(x);
    int param = i;
    float _174 = spec(param, F);
    int param_1 = i + 1;
    float _179 = spec(param_1, F);
    return mix(_174, _179, fract(x));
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
    float3 a = _332[l];
    float3 b = _355[l];
    float3 c = _378[l];
    float f = smoothstep(0.0, 1.0, fract(x));
    float3 _390;
    if (x < 1.0)
    {
        _390 = mix(a, b, float3(f));
    }
    else
    {
        float3 _401;
        if (x < 2.0)
        {
            _401 = mix(b, c, float3(f));
        }
        else
        {
            _401 = mix(c, a, float3(f));
        }
        _390 = _401;
    }
    return _390;
}

static inline __attribute__((always_inline))
float2 h22(thread const float2& p)
{
    float3 q = fract(p.xyx * float3(0.103100001811981201171875, 0.10300000011920928955078125, 0.097300000488758087158203125));
    q += float3(dot(q, q.yzx + float3(33.3300018310546875)));
    return fract((q.xx + q.yz) * q.zy);
}

static inline __attribute__((always_inline))
int chr(thread const int& x, thread const int& y, texture2d<uint> uText, sampler uTextSmplr)
{
    return int(uText.read(uint2(int2(x, y)), 0).x);
}

static inline __attribute__((always_inline))
float gbit(thread const int2& c, thread const int& ch, texture2d<uint> uText, sampler uTextSmplr)
{
    bool _450 = c.x < 0;
    bool _458;
    if (!_450)
    {
        _458 = c.x > 4;
    }
    else
    {
        _458 = _450;
    }
    bool _465;
    if (!_458)
    {
        _465 = c.y < 0;
    }
    else
    {
        _465 = _458;
    }
    bool _473;
    if (!_465)
    {
        _473 = c.y > 6;
    }
    else
    {
        _473 = _465;
    }
    if (_473)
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
    bool _493 = ch == 0;
    bool _501;
    if (!_493)
    {
        _501 = q.x < (-1.0);
    }
    else
    {
        _501 = _493;
    }
    bool _509;
    if (!_501)
    {
        _509 = q.x > 6.0;
    }
    else
    {
        _509 = _501;
    }
    bool _516;
    if (!_509)
    {
        _516 = q.y < (-1.0);
    }
    else
    {
        _516 = _509;
    }
    bool _523;
    if (!_516)
    {
        _523 = q.y > 8.0;
    }
    else
    {
        _523 = _516;
    }
    if (_523)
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
    bool _609 = (c < 0) || (c >= n);
    bool _616;
    if (!_609)
    {
        _616 = q.y < (-1.0);
    }
    else
    {
        _616 = _609;
    }
    bool _623;
    if (!_616)
    {
        _623 = q.y > 8.0;
    }
    else
    {
        _623 = _616;
    }
    if (_623)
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
float4 swing(thread const float4& s)
{
    float d = s.x - s.y;
    float k = 3.0 - cos(2.0 * d);
    float g = 9.81000041961669921875;
    float sd = sin(d);
    float cd = cos(d);
    return float4(s.zw, (((((-3.0) * g) * sin(s.x)) - (g * sin(s.x - (2.0 * s.y)))) - ((2.0 * sd) * ((s.w * s.w) + ((s.z * s.z) * cd)))) / k, ((2.0 * sd) * ((((2.0 * s.z) * s.z) + ((2.0 * g) * cos(s.x))) + ((s.w * s.w) * cd))) / k);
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
float3 ice(thread const int& x, thread const int& y, texture2d<float> uS0, sampler uS0Smplr, thread int2& i_)
{
    float2 g = float2(uS0.read(uint2(clamp(i_ + int2(x + 1, y), int2(0), int2(uS0.get_width(), uS0.get_height()) - int2(1))), 0).x - uS0.read(uint2(clamp(i_ + int2(x - 1, y), int2(0), int2(uS0.get_width(), uS0.get_height()) - int2(1))), 0).x, uS0.read(uint2(clamp(i_ + int2(x, y + 1), int2(0), int2(uS0.get_width(), uS0.get_height()) - int2(1))), 0).x - uS0.read(uint2(clamp(i_ + int2(x, y - 1), int2(0), int2(uS0.get_width(), uS0.get_height()) - int2(1))), 0).x) / float2(0.0599999986588954925537109375);
    float _1137;
    if (dot(g, g) > 9.9999999392252902907785028219223e-09)
    {
        _1137 = precise::atan2(g.y, g.x);
    }
    else
    {
        _1137 = 0.0;
    }
    float th = _1137;
    float ep = 0.00999999977648258209228515625 * (1.0 + (0.039999999105930328369140625 * cos(6.0 * (th - 1.57079994678497314453125))));
    float de = (-0.0024000001139938831329345703125) * sin(6.0 * (th - 1.57079994678497314453125));
    return float3(ep * ep, (ep * de) * g.y, (ep * de) * g.x);
}

static inline __attribute__((always_inline))
float3 shape(thread const int& k, thread const float4& h)
{
    float a = h.x * 6.283185482025146484375;
    float z = (h.y * 2.0) - 1.0;
    float s = sqrt(1.0 - (z * z));
    if (k == 0)
    {
        return float3(s * cos(a), z, s * sin(a)) * 1.14999997615814208984375;
    }
    if (k == 1)
    {
        float b = h.y * 6.283185482025146484375;
        float r = 0.949999988079071044921875 + (0.3400000035762786865234375 * cos(b));
        return float3(r * cos(a), 0.3400000035762786865234375 * sin(b), r * sin(a));
    }
    if (k == 2)
    {
        float t = a * 2.0;
        float b_1 = h.y * 6.283185482025146484375;
        float3 c = float3((2.0 + cos(1.5 * t)) * cos(t), sin(1.5 * t), (2.0 + cos(1.5 * t)) * sin(t)) * 0.4199999868869781494140625;
        return c + (float3(cos(b_1), sin(b_1), cos(b_1 + a)) * 0.100000001490116119384765625);
    }
    if (k == 3)
    {
        float3 c_1 = (float3(h.x, h.y, h.z) * 2.0) - float3(1.0);
        float m = fast::max(abs(c_1.x), fast::max(abs(c_1.y), abs(c_1.z)));
        return (c_1 / float3(m)) * 0.85000002384185791015625;
    }
    float t_1 = (h.x * 8.0) - 4.0;
    float b_2 = (t_1 * 2.2000000476837158203125) + ((h.y < 0.5) ? 0.0 : 3.1415927410125732421875);
    float3 _1016;
    if (h.z < 0.180000007152557373046875)
    {
        _1016 = float3(mix(-cos(t_1 * 2.2000000476837158203125), cos(t_1 * 2.2000000476837158203125), h.y) * 0.550000011920928955078125, t_1 * 0.4199999868869781494140625, mix(-sin(t_1 * 2.2000000476837158203125), sin(t_1 * 2.2000000476837158203125), h.y) * 0.550000011920928955078125);
    }
    else
    {
        _1016 = float3(cos(b_2) * 0.550000011920928955078125, t_1 * 0.4199999868869781494140625, sin(b_2) * 0.550000011920928955078125);
    }
    return _1016;
}

static inline __attribute__((always_inline))
float2x2 rot(thread const float& a)
{
    float c = cos(a);
    float s = sin(a);
    return float2x2(float2(c, -s), float2(s, c));
}

fragment sim_fs_out sim_fs(sim_fs_in in [[stage_in]], constant Frame& F [[buffer(0)]], texture2d<uint> uText [[texture(1)]], texture2d<float> uS0 [[texture(2)]], texture2d<float> uS1 [[texture(3)]], sampler uTextSmplr [[sampler(1)]], sampler uS0Smplr [[sampler(2)]], sampler uS1Smplr [[sampler(3)]], float4 gl_FragCoord [[position]])
{
    sim_fs_out out = {};
    int2 i_ = int2(gl_FragCoord.xy);
    int pass = _1277;
    bool fire = _1280;
    float2 A2 = float2(F.res.z / F.res.w, 1.0) * 2.0;
    float2 p = (in.uv - float2(0.5)) * A2;
    float2 e = float2(1.0) / float2(int2(uS0.get_width(), uS0.get_height()));
    float h = 2.0 * e.y;
    float4 o = float4(0.0, 0.0, 0.0, 1.0);
    if (pass == 0)
    {
        float2 param = in.uv;
        float2 v = S0(param, uS0, uS0Smplr).xy;
        float2 param_1 = in.uv - (((v * 0.01666666753590106964111328125) * 0.5) / A2);
        v = S0(param_1, uS0, uS0Smplr).xy;
        float2 param_2 = in.uv;
        float2 param_3 = v;
        float2 param_4 = back(param_2, param_3, A2);
        v = S0(param_4, uS0, uS0Smplr).xy;
        float2 param_5 = in.uv;
        float2 param_6 = e;
        float param_7 = h;
        float w = curl(param_5, param_6, param_7, uS0, uS0Smplr);
        float2 param_8 = in.uv + float2(e.x, 0.0);
        float2 param_9 = e;
        float param_10 = h;
        float2 param_11 = in.uv - float2(e.x, 0.0);
        float2 param_12 = e;
        float param_13 = h;
        float2 param_14 = in.uv + float2(0.0, e.y);
        float2 param_15 = e;
        float param_16 = h;
        float2 param_17 = in.uv - float2(0.0, e.y);
        float2 param_18 = e;
        float param_19 = h;
        float2 g = float2(abs(curl(param_8, param_9, param_10, uS0, uS0Smplr)) - abs(curl(param_11, param_12, param_13, uS0, uS0Smplr)), abs(curl(param_14, param_15, param_16, uS0, uS0Smplr)) - abs(curl(param_17, param_18, param_19, uS0, uS0Smplr)));
        g /= float2(length(g) + 0.001000000047497451305389404296875);
        v += ((float2(g.y, -g.x) * ((0.01666666753590106964111328125 * (fire ? 14.0 : 2.5)) * h)) * w);
        if (fire)
        {
            float2 param_20 = in.uv;
            float4 d = S1(param_20, uS1, uS1Smplr);
            v.y += (0.01666666753590106964111328125 * ((5.19999980926513671875 * d.x) - (0.5 * d.y)));
            float2 param_21 = float2(p.x * 3.0, (p.y * 3.0) - (F.clock.x * 2.0));
            v.x += (((0.023333333432674407958984375 * d.x) * (_noise(param_21) - 0.5)) * 4.0);
            v *= 0.995999991893768310546875;
        }
        else
        {
            float2 param_23;
            float2 param_24;
            for (int i = 0; i < 4; i++)
            {
                int param_22 = i;
                jet(param_22, param_23, param_24, F, A2);
                float2 c = param_23;
                float2 dir = param_24;
                float2 param_25 = p - c;
                float param_26 = 0.12999999523162841796875;
                int param_27 = (i * 9) + 2;
                float _1501 = spec(param_27, F);
                v += (((dir * 0.01666666753590106964111328125) * blob(param_25, param_26)) * (9.0 + (16.0 * _1501)));
            }
            float2 param_28 = p;
            float param_29 = 0.449999988079071044921875;
            v += (((((p * 0.01666666753590106964111328125) / float2(length(p) + 0.119999997317790985107421875)) * blob(param_28, param_29)) * 8.0) * F.hit.x);
            v *= 0.99849998950958251953125;
        }
        float2 b = smoothstep(float2(0.0), e * 3.0, in.uv) * smoothstep(float2(0.0), e * 3.0, float2(1.0) - in.uv);
        v *= float2(b.x, b.y);
        float2 _1554 = fast::clamp(v, float2(-6.0), float2(6.0));
        o.x = _1554.x;
        o.y = _1554.y;
    }
    else
    {
        if (pass == 1)
        {
            float2 param_30 = in.uv;
            o.x = S1(param_30, uS1, uS1Smplr).x * 0.85000002384185791015625;
            float2 param_31 = in.uv + float2(e.x, 0.0);
            float2 param_32 = in.uv - float2(e.x, 0.0);
            float2 param_33 = in.uv + float2(0.0, e.y);
            float2 param_34 = in.uv - float2(0.0, e.y);
            o.y = (((S0(param_31, uS0, uS0Smplr).x - S0(param_32, uS0, uS0Smplr).x) + S0(param_33, uS0, uS0Smplr).y) - S0(param_34, uS0, uS0Smplr).y) / (2.0 * h);
        }
        else
        {
            if (pass == 2)
            {
                float2 param_35 = in.uv;
                float2 c_1 = S0(param_35, uS0, uS0Smplr).xy;
                o.y = c_1.y;
                float2 param_36 = in.uv + float2(e.x, 0.0);
                float2 param_37 = in.uv - float2(e.x, 0.0);
                float2 param_38 = in.uv + float2(0.0, e.y);
                float2 param_39 = in.uv - float2(0.0, e.y);
                o.x = 0.25 * ((((S0(param_36, uS0, uS0Smplr).x + S0(param_37, uS0, uS0Smplr).x) + S0(param_38, uS0, uS0Smplr).x) + S0(param_39, uS0, uS0Smplr).x) - ((h * h) * c_1.y));
            }
            else
            {
                if (pass == 3)
                {
                    float2 param_40 = in.uv;
                    float2 param_41 = in.uv + float2(e.x, 0.0);
                    float2 param_42 = in.uv - float2(e.x, 0.0);
                    float2 param_43 = in.uv + float2(0.0, e.y);
                    float2 param_44 = in.uv - float2(0.0, e.y);
                    float2 _1715 = S0(param_40, uS0, uS0Smplr).xy - (float2(S1(param_41, uS1, uS1Smplr).x - S1(param_42, uS1, uS1Smplr).x, S1(param_43, uS1, uS1Smplr).x - S1(param_44, uS1, uS1Smplr).x) / float2(2.0 * h));
                    o.x = _1715.x;
                    o.y = _1715.y;
                }
                else
                {
                    if (pass == 4)
                    {
                        float2 param_45 = in.uv;
                        float2 v_1 = S1(param_45, uS1, uS1Smplr).xy;
                        float2 param_46 = in.uv - (((v_1 * 0.01666666753590106964111328125) * 0.5) / A2);
                        v_1 = S1(param_46, uS1, uS1Smplr).xy;
                        float2 param_47 = in.uv;
                        float2 param_48 = v_1;
                        float2 param_49 = back(param_47, param_48, A2);
                        float4 d_1 = S0(param_49, uS0, uS0Smplr);
                        if (fire)
                        {
                            float T = fast::max(d_1.x - (0.01666666753590106964111328125 * (0.2199999988079071044921875 + ((0.949999988079071044921875 * d_1.x) * d_1.x))), 0.0);
                            float S = (d_1.y * 0.99199998378753662109375) + ((0.01833333261311054229736328125 * smoothstep(0.100000001490116119384765625, 0.3499999940395355224609375, T)) * smoothstep(0.75, 0.3499999940395355224609375, T));
                            float base = smoothstep(0.0500000007450580596923828125, 0.0, abs(p.y + 0.60000002384185791015625)) * smoothstep(A2.x * 0.4000000059604644775390625, A2.x * 0.2800000011920928955078125, abs(p.x));
                            float2 param_50 = float2(p.x * 6.0, F.clock.x * 2.599999904632568359375);
                            float2 param_51 = float2((p.x * 17.0) + 9.0, F.clock.x * 4.0);
                            float param_52 = abs(p.x) * 0.449999988079071044921875;
                            float _1828 = specAt(param_52, F);
                            float fuel = smoothstep(0.36000001430511474609375, 0.75, (((_noise(param_50) * 0.64999997615814208984375) + (_noise(param_51) * 0.3499999940395355224609375)) + (0.300000011920928955078125 * _1828)) + (0.2199999988079071044921875 * F.hit.x));
                            T = fast::max(T, (base * fuel) * (1.0499999523162841796875 + (0.449999988079071044921875 * F.hit.x)));
                            o = float4(T, S, 0.0, 1.0);
                        }
                        else
                        {
                            float4 _1852 = d_1;
                            float3 _1854 = _1852.xyz * 0.99500000476837158203125;
                            d_1.x = _1854.x;
                            d_1.y = _1854.y;
                            d_1.z = _1854.z;
                            float2 param_54;
                            float2 param_55;
                            for (int i_1 = 0; i_1 < 4; i_1++)
                            {
                                int param_53 = i_1;
                                jet(param_53, param_54, param_55, F, A2);
                                float2 c_2 = param_54;
                                float2 dir_1 = param_55;
                                int param_56 = 16;
                                int param_57 = ((i_1 * 2) + look(param_56, F)) % 8;
                                float param_58 = 0.4000000059604644775390625 + (0.119999997317790985107421875 * sin((F.clock.x * 0.5) + float(i_1)));
                                float3 k = palL(param_57, param_58);
                                float2 param_59 = p - c_2;
                                float param_60 = 0.07500000298023223876953125;
                                int param_61 = (i_1 * 9) + 2;
                                float _1911 = spec(param_61, F);
                                float4 _1915 = d_1;
                                float3 _1917 = _1915.xyz + (((k * 0.01666666753590106964111328125) * blob(param_59, param_60)) * (6.0 + (9.0 * _1911)));
                                d_1.x = _1917.x;
                                d_1.y = _1917.y;
                                d_1.z = _1917.z;
                            }
                            int param_62 = 16;
                            int param_63 = look(param_62, F);
                            float param_64 = 0.62000000476837158203125;
                            float2 param_65 = p;
                            float param_66 = 0.1599999964237213134765625;
                            float4 _1944 = d_1;
                            float3 _1946 = _1944.xyz + (((((palL(param_63, param_64) * 0.01666666753590106964111328125) * blob(param_65, param_66)) * 3.5) * F.hit.x) * F.hit.x);
                            d_1.x = _1946.x;
                            d_1.y = _1946.y;
                            d_1.z = _1946.z;
                            float3 _1956 = fast::min(d_1.xyz, float3(6.0));
                            o.x = _1956.x;
                            o.y = _1956.y;
                            o.z = _1956.z;
                        }
                    }
                    else
                    {
                        if (pass == 5)
                        {
                            float2 param_67 = in.uv;
                            float2 c_3 = S0(param_67, uS0, uS0Smplr).xy;
                            float2 param_68 = in.uv + float2(e.x, 0.0);
                            float2 param_69 = in.uv - float2(e.x, 0.0);
                            float2 param_70 = in.uv + float2(0.0, e.y);
                            float2 param_71 = in.uv - float2(0.0, e.y);
                            float2 param_72 = in.uv + e;
                            float2 param_73 = in.uv - e;
                            float2 param_74 = in.uv + float2(e.x, -e.y);
                            float2 param_75 = in.uv + float2(-e.x, e.y);
                            float l = (((((S0(param_68, uS0, uS0Smplr).x + S0(param_69, uS0, uS0Smplr).x) + S0(param_70, uS0, uS0Smplr).x) + S0(param_71, uS0, uS0Smplr).x) * 0.666666686534881591796875) + ((((S0(param_72, uS0, uS0Smplr).x + S0(param_73, uS0, uS0Smplr).x) + S0(param_74, uS0, uS0Smplr).x) + S0(param_75, uS0, uS0Smplr).x) * 0.16666667163372039794921875)) - (c_3.x * 3.3333332538604736328125);
                            float dt = 0.0041666668839752674102783203125;
                            float C = (0.7799999713897705078125 * dt) / h;
                            float n = (c_3.x + ((c_3.x - c_3.y) * 0.997500002384185791015625)) + ((C * C) * l);
                            float2 a = float2(sin(F.flow.x * 0.310000002384185791015625) * 0.800000011920928955078125, cos(F.flow.x * 0.430000007152557373046875) * 0.550000011920928955078125);
                            float2 b_1 = float2(cos(F.flow.x * 0.2700000107288360595703125) * 0.89999997615814208984375, sin(F.flow.x * 0.37000000476837158203125) * 0.550000011920928955078125);
                            float2 param_76 = p - a;
                            float param_77 = 0.070000000298023223876953125;
                            float2 param_78 = p - b_1;
                            float param_79 = 0.070000000298023223876953125;
                            n += (((dt * dt) * 120.0) * (((blob(param_76, param_77) * sin(16.3362827301025390625 * F.clock.x)) * (0.699999988079071044921875 + (1.39999997615814208984375 * F.tone.x))) + ((blob(param_78, param_79) * sin(20.7345123291015625 * F.clock.x)) * (0.699999988079071044921875 + (1.39999997615814208984375 * F.tone.y)))));
                            float2 param_80 = float2(floor(F.clock.x / 1.91999995708465576171875), 3.0);
                            float2 k_1 = ((h22(param_80) - float2(0.5)) * A2) * 0.800000011920928955078125;
                            float2 param_81 = p - k_1;
                            float param_82 = 0.100000001490116119384765625;
                            n -= ((((dt * dt) * 300.0) * blob(param_81, param_82)) * F.hit.x);
                            float2 s = smoothstep(float2(0.0), float2(0.0500000007450580596923828125), in.uv) * smoothstep(float2(0.0), float2(0.0500000007450580596923828125), float2(1.0) - in.uv);
                            float k2 = mix(0.98500001430511474609375, 1.0, s.x * s.y);
                            float2 _2207 = float2(fast::clamp(n, -2.0, 2.0), c_3.x) * k2;
                            o.x = _2207.x;
                            o.y = _2207.y;
                        }
                        else
                        {
                            if (pass == 8)
                            {
                                int2 i_2 = int2(gl_FragCoord.xy);
                                int2 S_1 = int2(uS0.get_width(), uS0.get_height()) - int2(1);
                                float4 s_1 = uS0.read(uint2(i_2), 0);
                                if (s_1.w < 0.5)
                                {
                                    s_1 = float4(1.0, 0.0, 0.0, 1.0);
                                }
                                float4 n1 = uS0.read(uint2(clamp(i_ + int2(1, 0), int2(0), int2(uS0.get_width(), uS0.get_height()) - int2(1))), 0);
                                float4 n2 = uS0.read(uint2(clamp(i_ + int2(-1, 0), int2(0), int2(uS0.get_width(), uS0.get_height()) - int2(1))), 0);
                                float4 n3 = uS0.read(uint2(clamp(i_ + int2(0, 1), int2(0), int2(uS0.get_width(), uS0.get_height()) - int2(1))), 0);
                                float4 n4 = uS0.read(uint2(clamp(i_ + int2(0, -1), int2(0), int2(uS0.get_width(), uS0.get_height()) - int2(1))), 0);
                                float4 n5 = uS0.read(uint2(clamp(i_ + int2(1), int2(0), int2(uS0.get_width(), uS0.get_height()) - int2(1))), 0);
                                float4 n6 = uS0.read(uint2(clamp(i_ + int2(-1, 1), int2(0), int2(uS0.get_width(), uS0.get_height()) - int2(1))), 0);
                                float4 n7 = uS0.read(uint2(clamp(i_ + int2(1, -1), int2(0), int2(uS0.get_width(), uS0.get_height()) - int2(1))), 0);
                                float4 n8 = uS0.read(uint2(clamp(i_ + int2(-1), int2(0), int2(uS0.get_width(), uS0.get_height()) - int2(1))), 0);
                                float2 _2344;
                                if (n1.w < 0.5)
                                {
                                    _2344 = float2(0.0);
                                }
                                else
                                {
                                    _2344 = (((((n1.xy + n2.xy) + n3.xy) + n4.xy) * 0.20000000298023223876953125) + ((((n5.xy + n6.xy) + n7.xy) + n8.xy) * 0.0500000007450580596923828125)) - s_1.xy;
                                }
                                float2 l_1 = _2344;
                                float2 param_83 = p;
                                float param_84 = 0.0199999995529651641845703125;
                                float ink = scrollInk(param_83, param_84, F, uText, uTextSmplr);
                                float2 param_85 = (p * 1.2999999523162841796875) + float2(F.clock.x * 0.100000001490116119384765625, (-F.clock.x) * 0.070000000298023223876953125);
                                float z = _noise(param_85);
                                float f = mix(0.02999999932944774627685546875 + (0.026000000536441802978515625 * z), 0.05449999868869781494140625, ink);
                                float k_2 = mix(0.0610000006854534149169921875 + (0.00449999980628490447998046875 * smoothstep(0.4000000059604644775390625, 0.85000002384185791015625, z)), 0.061999998986721038818359375, ink);
                                float r = (s_1.x * s_1.y) * s_1.y;
                                float _2429 = s_1.x;
                                float _2442 = s_1.y;
                                float4 _2446 = s_1;
                                float2 _2448 = _2446.xy + float2((l_1.x - r) + (f * (1.0 - _2429)), ((0.5 * l_1.y) + r) - ((f + k_2) * _2442));
                                s_1.x = _2448.x;
                                s_1.y = _2448.y;
                                float2 param_86 = float2(i_2) + float2(floor(F.clock.x * 7.0) * 13.0);
                                float seed = ink * step(0.98500001430511474609375, h21(param_86));
                                s_1.y = mix(s_1.y, 0.60000002384185791015625, seed);
                                s_1.y *= (1.0 - ((0.0500000007450580596923828125 * F.hit.x) * smoothstep(0.070000000298023223876953125, 0.0, abs(length(p) - (F.clock.z * 2.400000095367431640625)))));
                                o = float4(fast::clamp(s_1.xy, float2(0.0), float2(1.0)), 0.0, 1.0);
                            }
                            else
                            {
                                if ((pass == 9) || (pass == 10))
                                {
                                    int2 i_3 = int2(gl_FragCoord.xy);
                                    int2 S_2 = int2(uS0.get_width(), uS0.get_height()) - int2(1);
                                    float4 s_2 = uS0.read(uint2(i_3), 0);
                                    float2 sum = ((uS0.read(uint2(clamp(i_ + int2(1, 0), int2(0), int2(uS0.get_width(), uS0.get_height()) - int2(1))), 0).xy + uS0.read(uint2(clamp(i_ + int2(-1, 0), int2(0), int2(uS0.get_width(), uS0.get_height()) - int2(1))), 0).xy) + uS0.read(uint2(clamp(i_ + int2(0, 1), int2(0), int2(uS0.get_width(), uS0.get_height()) - int2(1))), 0).xy) + uS0.read(uint2(clamp(i_ + int2(0, -1), int2(0), int2(uS0.get_width(), uS0.get_height()) - int2(1))), 0).xy;
                                    float2 x = (in.uv - float2(0.5)) * float2(S_2 + int2(1));
                                    float2 param_87 = p;
                                    float param_88 = 0.0199999995529651641845703125;
                                    float V = 0.115000002086162567138671875 * scrollInk(param_87, param_88, F, uText, uTextSmplr);
                                    float2 Hs = (s_2.xy * (2.0 + V)) - (sum * 0.5);
                                    float hh = float(S_2.y + 1);
                                    float T_1 = (s_2.z * 0.439999997615814208984375) * 0.14747999608516693115234375;
                                    float2 a_1 = x - float2(0.0, (-0.4000000059604644775390625) * hh);
                                    float2 b_2 = x - float2((-0.4199999868869781494140625) * float(S_2.x + 1), 0.0);
                                    float ga = (exp((((-a_1.y) * a_1.y) / 180.0) - ((a_1.x * a_1.x) / ((hh * hh) * 0.300000011920928955078125))) * (0.100000001490116119384765625 + (1.0 * F.hit.x))) * 0.04500000178813934326171875;
                                    float gb = (exp((((-b_2.x) * b_2.x) / 180.0) - ((b_2.y * b_2.y) / ((hh * hh) * 0.0500000007450580596923828125))) * (0.100000001490116119384765625 + (1.2000000476837158203125 * F.hit.y))) * 0.04500000178813934326171875;
                                    if (pass == 9)
                                    {
                                        s_2.x += (0.439999997615814208984375 * ((Hs.y + (ga * cos((0.550000011920928955078125 * a_1.y) - T_1))) + (gb * cos((0.550000011920928955078125 * b_2.x) - T_1))));
                                    }
                                    else
                                    {
                                        s_2.y += (0.439999997615814208984375 * (((-Hs.x) + (ga * sin((0.550000011920928955078125 * a_1.y) - T_1))) + (gb * sin((0.550000011920928955078125 * b_2.x) - T_1))));
                                        s_2.z = mod(s_2.z + 1.0, 774.6116943359375);
                                    }
                                    float2 w_1 = fast::min(in.uv, float2(1.0) - in.uv) * float2(S_2 + int2(1));
                                    float ab = 1.0 - (0.02999999932944774627685546875 * (1.0 - smoothstep(0.0, 44.0, fast::min(w_1.x, w_1.y))));
                                    float4 _2769 = s_2;
                                    float2 _2775 = fast::clamp(_2769.xy * ab, float2(-6.0), float2(6.0));
                                    s_2.x = _2775.x;
                                    s_2.y = _2775.y;
                                    o = s_2;
                                }
                                else
                                {
                                    if (pass == 11)
                                    {
                                        float4 s_3 = uS0.read(uint2(int2(gl_FragCoord.xy)), 0);
                                        float cyc = fract(F.clock.x / 13.0);
                                        bool _2802 = dot(s_3, s_3) == 0.0;
                                        bool _2809;
                                        if (!_2802)
                                        {
                                            _2809 = (cyc * 13.0) < 0.100000001490116119384765625;
                                        }
                                        else
                                        {
                                            _2809 = _2802;
                                        }
                                        if (_2809)
                                        {
                                            s_3 = float4((in.uv - float2(0.5)) * float2(7.853981494903564453125, 6.283185482025146484375), 0.0, 0.0);
                                        }
                                        for (int n_1 = 0; n_1 < 2; n_1++)
                                        {
                                            float4 param_89 = s_3;
                                            float4 a_2 = swing(param_89);
                                            float4 param_90 = s_3 + ((a_2 * 0.01666666753590106964111328125) * 0.25);
                                            float4 b_3 = swing(param_90);
                                            float4 param_91 = s_3 + ((b_3 * 0.01666666753590106964111328125) * 0.25);
                                            float4 c_4 = swing(param_91);
                                            float4 param_92 = s_3 + ((c_4 * 0.01666666753590106964111328125) * 0.5);
                                            float4 d_2 = swing(param_92);
                                            s_3 += (((((a_2 + (b_3 * 2.0)) + (c_4 * 2.0)) + d_2) * 0.01666666753590106964111328125) / float4(12.0));
                                        }
                                        float4 _2874 = s_3;
                                        float2 _2881 = mod(_2874.xy + float2(3.1415927410125732421875), float2(6.283185482025146484375)) - float2(3.1415927410125732421875);
                                        s_3.x = _2881.x;
                                        s_3.y = _2881.y;
                                        o = s_3;
                                    }
                                    else
                                    {
                                        if (pass == 12)
                                        {
                                            float4 s_4 = uS0.read(uint2(clamp(i_ + int2(0), int2(0), int2(uS0.get_width(), uS0.get_height()) - int2(1))), 0);
                                            float2 param_93 = p;
                                            float param_94 = 0.01200000010430812835693359375;
                                            float seed_1 = staticInk(param_93, param_94, F, uText, uTextSmplr);
                                            float cyc_1 = fract(F.clock.x / 14.0);
                                            bool melt = cyc_1 > 0.939999997615814208984375;
                                            if (s_4.w < 0.5)
                                            {
                                                s_4 = float4(seed_1, 0.0, 0.0, 1.0);
                                            }
                                            int param_95 = 1;
                                            int param_96 = 0;
                                            float3 a_3 = ice(param_95, param_96, uS0, uS0Smplr, i_);
                                            int param_97 = -1;
                                            int param_98 = 0;
                                            float3 b_4 = ice(param_97, param_98, uS0, uS0Smplr, i_);
                                            int param_99 = 0;
                                            int param_100 = 1;
                                            float3 c_5 = ice(param_99, param_100, uS0, uS0Smplr, i_);
                                            int param_101 = 0;
                                            int param_102 = -1;
                                            float3 d_3 = ice(param_101, param_102, uS0, uS0Smplr, i_);
                                            int param_103 = 0;
                                            int param_104 = 0;
                                            float3 m0 = ice(param_103, param_104, uS0, uS0Smplr, i_);
                                            float4 E = uS0.read(uint2(clamp(i_ + int2(1, 0), int2(0), int2(uS0.get_width(), uS0.get_height()) - int2(1))), 0);
                                            float4 W = uS0.read(uint2(clamp(i_ + int2(-1, 0), int2(0), int2(uS0.get_width(), uS0.get_height()) - int2(1))), 0);
                                            float4 N = uS0.read(uint2(clamp(i_ + int2(0, 1), int2(0), int2(uS0.get_width(), uS0.get_height()) - int2(1))), 0);
                                            float4 S1_ = uS0.read(uint2(clamp(i_ + int2(0, -1), int2(0), int2(uS0.get_width(), uS0.get_height()) - int2(1))), 0);
                                            if (E.w < 0.5)
                                            {
                                                o = s_4;
                                            }
                                            else
                                            {
                                                float2 l_2 = ((((((E.xy + W.xy) + N.xy) + S1_.xy) * 0.666666686534881591796875) + ((((uS0.read(uint2(clamp(i_ + int2(1), int2(0), int2(uS0.get_width(), uS0.get_height()) - int2(1))), 0).xy + uS0.read(uint2(clamp(i_ + int2(-1, 1), int2(0), int2(uS0.get_width(), uS0.get_height()) - int2(1))), 0).xy) + uS0.read(uint2(clamp(i_ + int2(1, -1), int2(0), int2(uS0.get_width(), uS0.get_height()) - int2(1))), 0).xy) + uS0.read(uint2(clamp(i_ + int2(-1), int2(0), int2(uS0.get_width(), uS0.get_height()) - int2(1))), 0).xy) / float2(6.0))) - (s_4.xy * 3.3333332538604736328125)) / float2(0.000899999984540045261383056640625);
                                                float2 g_1 = float2(E.x - W.x, N.x - S1_.x) / float2(0.0599999986588954925537109375);
                                                float _3091;
                                                if (melt)
                                                {
                                                    _3091 = -0.4900000095367431640625;
                                                }
                                                else
                                                {
                                                    _3091 = 0.2864789068698883056640625 * atan(10.0 * (1.0 - s_4.y));
                                                }
                                                float mm = _3091;
                                                float2 param_105 = float2(i_) + float2(fract(F.clock.x * 7.30000019073486328125) * 311.0);
                                                float r_1 = h21(param_105) - 0.5;
                                                float f_1 = s_4.x;
                                                float df = 0.533333361148834228515625 * ((((((-(a_3.y - b_4.y)) / 0.0599999986588954925537109375) + ((c_5.z - d_3.z) / 0.0599999986588954925537109375)) + (m0.x * l_2.x)) + dot(float2(a_3.x - b_4.x, c_5.x - d_3.x) / float2(0.0599999986588954925537109375), g_1)) + ((f_1 * (1.0 - f_1)) * (((f_1 - 0.5) + mm) + (0.0199999995529651641845703125 * r_1))));
                                                f_1 = fast::clamp(f_1 + df, 0.0, 1.0);
                                                if (!melt)
                                                {
                                                    f_1 = fast::max(f_1, seed_1);
                                                }
                                                float T_2 = (s_4.y + (0.0001599999959580600261688232421875 * l_2.y)) + (1.75 * (f_1 - s_4.x));
                                                if (melt)
                                                {
                                                    T_2 = mix(T_2, (cyc_1 > 0.98500001430511474609375) ? 0.0 : 1.2000000476837158203125, 0.0199999995529651641845703125);
                                                }
                                                float _3215;
                                                if ((s_4.x < 0.5) && (f_1 >= 0.5))
                                                {
                                                    _3215 = cyc_1 * 14.0;
                                                }
                                                else
                                                {
                                                    _3215 = s_4.z;
                                                }
                                                s_4.z = _3215;
                                                o = float4(f_1, fast::clamp(T_2, -0.5, 2.0), s_4.z, 1.0);
                                            }
                                        }
                                        else
                                        {
                                            if ((pass == 13) || (pass == 14))
                                            {
                                                float4 s_5 = uS0.read(uint2(clamp(i_ + int2(0), int2(0), int2(uS0.get_width(), uS0.get_height()) - int2(1))), 0);
                                                float2 param_106 = p;
                                                float param_107 = 0.04500000178813934326171875;
                                                float ink_1 = scrollInk(param_106, param_107, F, uText, uTextSmplr);
                                                if (s_5.w < 0.5)
                                                {
                                                    s_5 = float4(1.0 - ink_1, 0.0, 0.0, 1.0);
                                                }
                                                float4 n1_1 = uS0.read(uint2(clamp(i_ + int2(1, 0), int2(0), int2(uS0.get_width(), uS0.get_height()) - int2(1))), 0);
                                                float4 n2_1 = uS0.read(uint2(clamp(i_ + int2(-1, 0), int2(0), int2(uS0.get_width(), uS0.get_height()) - int2(1))), 0);
                                                float4 n3_1 = uS0.read(uint2(clamp(i_ + int2(0, 1), int2(0), int2(uS0.get_width(), uS0.get_height()) - int2(1))), 0);
                                                float4 n4_1 = uS0.read(uint2(clamp(i_ + int2(0, -1), int2(0), int2(uS0.get_width(), uS0.get_height()) - int2(1))), 0);
                                                if (n1_1.w < 0.5)
                                                {
                                                    o = s_5;
                                                }
                                                else
                                                {
                                                    float2 param_108 = float2(floor(F.clock.y / 4.0), 9.0);
                                                    float2 k_3 = p - (((h22(param_108) - float2(0.5)) * A2) * 0.800000011920928955078125);
                                                    float2 param_109 = k_3;
                                                    float param_110 = 0.070000000298023223876953125;
                                                    float V_1 = (0.300000011920928955078125 * ink_1) + ((0.100000001490116119384765625 * F.hit.x) * blob(param_109, param_110));
                                                    float2 Hs_1 = (s_5.xy * (((2.0 + V_1) - 0.0900000035762786865234375) + (0.0900000035762786865234375 * dot(s_5.xy, s_5.xy)))) - ((((n1_1.xy + n2_1.xy) + n3_1.xy) + n4_1.xy) * 0.5);
                                                    if (pass == 13)
                                                    {
                                                        s_5.x += (0.4199999868869781494140625 * (Hs_1.y - (0.0350000001490116119384765625 * Hs_1.x)));
                                                    }
                                                    else
                                                    {
                                                        s_5.y -= (0.4199999868869781494140625 * (Hs_1.x + (0.0350000001490116119384765625 * Hs_1.y)));
                                                    }
                                                    float4 _3405 = s_5;
                                                    float2 _3409 = fast::clamp(_3405.xy, float2(-3.0), float2(3.0));
                                                    s_5.x = _3409.x;
                                                    s_5.y = _3409.y;
                                                    o = s_5;
                                                }
                                            }
                                            else
                                            {
                                                if (pass == 15)
                                                {
                                                    float4 s_6 = uS0.read(uint2(clamp(i_ + int2(0), int2(0), int2(uS0.get_width(), uS0.get_height()) - int2(1))), 0);
                                                    float2 param_111 = p;
                                                    float param_112 = 0.01200000010430812835693359375;
                                                    float el = staticInk(param_111, param_112, F, uText, uTextSmplr);
                                                    float cyc_2 = fract(F.clock.x / 9.0);
                                                    float edge = fast::min(fast::min(in.uv.x, 1.0 - in.uv.x) * A2.x, fast::min(in.uv.y, 1.0 - in.uv.y) * A2.y);
                                                    bool _3465 = s_6.w < 0.5;
                                                    bool _3472;
                                                    if (!_3465)
                                                    {
                                                        _3472 = (cyc_2 * 9.0) < 0.119999997317790985107421875;
                                                    }
                                                    else
                                                    {
                                                        _3472 = _3465;
                                                    }
                                                    if (_3472)
                                                    {
                                                        s_6 = float4((1.0 - el) * (1.0 - (0.89999997615814208984375 * fast::min(edge, 1.0))), 0.0, 0.0, 1.0);
                                                    }
                                                    float4 n1_2 = uS0.read(uint2(clamp(i_ + int2(1, 0), int2(0), int2(uS0.get_width(), uS0.get_height()) - int2(1))), 0);
                                                    float4 n2_2 = uS0.read(uint2(clamp(i_ + int2(-1, 0), int2(0), int2(uS0.get_width(), uS0.get_height()) - int2(1))), 0);
                                                    float4 n3_2 = uS0.read(uint2(clamp(i_ + int2(0, 1), int2(0), int2(uS0.get_width(), uS0.get_height()) - int2(1))), 0);
                                                    float4 n4_2 = uS0.read(uint2(clamp(i_ + int2(0, -1), int2(0), int2(uS0.get_width(), uS0.get_height()) - int2(1))), 0);
                                                    float4 n5_1 = uS0.read(uint2(clamp(i_ + int2(1), int2(0), int2(uS0.get_width(), uS0.get_height()) - int2(1))), 0);
                                                    float4 n6_1 = uS0.read(uint2(clamp(i_ + int2(-1, 1), int2(0), int2(uS0.get_width(), uS0.get_height()) - int2(1))), 0);
                                                    float4 n7_1 = uS0.read(uint2(clamp(i_ + int2(1, -1), int2(0), int2(uS0.get_width(), uS0.get_height()) - int2(1))), 0);
                                                    float4 n8_1 = uS0.read(uint2(clamp(i_ + int2(-1), int2(0), int2(uS0.get_width(), uS0.get_height()) - int2(1))), 0);
                                                    float _3583;
                                                    if (n1_2.w < 0.5)
                                                    {
                                                        _3583 = s_6.x;
                                                    }
                                                    else
                                                    {
                                                        _3583 = (0.20000000298023223876953125 * (((n1_2.x + n2_2.x) + n3_2.x) + n4_2.x)) + (0.0500000007450580596923828125 * (((n5_1.x + n6_1.x) + n7_1.x) + n8_1.x));
                                                    }
                                                    float f_2 = _3583;
                                                    float near = ((((((n1_2.y + n2_2.y) + n3_2.y) + n4_2.y) + n5_1.y) + n6_1.y) + n7_1.y) + n8_1.y;
                                                    float _3642;
                                                    if (near > 0.5)
                                                    {
                                                        _3642 = 0.0;
                                                    }
                                                    else
                                                    {
                                                        float2 param_113 = p;
                                                        float param_114 = 0.02999999932944774627685546875;
                                                        _3642 = staticInk(param_113, param_114, F, uText, uTextSmplr);
                                                    }
                                                    float el2 = _3642;
                                                    bool _3652 = el > 0.5;
                                                    bool _3659;
                                                    if (!_3652)
                                                    {
                                                        _3659 = s_6.y > 0.5;
                                                    }
                                                    else
                                                    {
                                                        _3659 = _3652;
                                                    }
                                                    if (_3659)
                                                    {
                                                        f_2 = 0.0;
                                                    }
                                                    else
                                                    {
                                                        if (edge < (e.y * 3.0))
                                                        {
                                                            f_2 = 1.0;
                                                        }
                                                    }
                                                    bool _3673 = mod(s_6.w, 6.0) < 0.5;
                                                    bool _3679;
                                                    if (_3673)
                                                    {
                                                        _3679 = s_6.y < 0.5;
                                                    }
                                                    else
                                                    {
                                                        _3679 = _3673;
                                                    }
                                                    bool _3682 = _3679 && (el < 0.5);
                                                    bool _3696;
                                                    if (_3682)
                                                    {
                                                        bool _3686 = el2 > 0.119999997317790985107421875;
                                                        bool _3695;
                                                        if (!_3686)
                                                        {
                                                            _3695 = (near > 0.5) && (near < 1.5);
                                                        }
                                                        else
                                                        {
                                                            _3695 = _3686;
                                                        }
                                                        _3696 = _3695;
                                                    }
                                                    else
                                                    {
                                                        _3696 = _3682;
                                                    }
                                                    if (_3696)
                                                    {
                                                        float _3703;
                                                        if ((cyc_2 * 9.0) < 0.5)
                                                        {
                                                            _3703 = 0.0;
                                                        }
                                                        else
                                                        {
                                                            _3703 = (fast::min(((40.0 * f_2) * f_2) * f_2, 0.12999999523162841796875) * ((0.449999988079071044921875 + (0.89999997615814208984375 * F.hit.x)) + (0.4000000059604644775390625 * F.tone.z))) * ((near < 0.5) ? 0.01200000010430812835693359375 : 1.0);
                                                        }
                                                        float w_2 = _3703;
                                                        float2 param_115 = float2(i_) + float2(s_6.w * 1.37000000476837158203125, floor(F.clock.x * 60.0) * 0.731000006198883056640625);
                                                        if (h21(param_115) < w_2)
                                                        {
                                                            s_6.y = 1.0;
                                                            s_6.z = 1.60000002384185791015625;
                                                            f_2 = 0.0;
                                                        }
                                                    }
                                                    float hn = fast::max(fast::max(fast::max(n1_2.z, n2_2.z), fast::max(n3_2.z, n4_2.z)), fast::max(fast::max(n5_1.z, n6_1.z), fast::max(n7_1.z, n8_1.z)));
                                                    if (s_6.y > 0.5)
                                                    {
                                                        s_6.z = fast::max(s_6.z * 0.995999991893768310546875, hn * 0.977999985218048095703125);
                                                    }
                                                    o = float4(f_2, s_6.y, s_6.z, 1.0 + mod(s_6.w, 4000.0));
                                                }
                                                else
                                                {
                                                    int2 id = int2(gl_FragCoord.xy);
                                                    float4 x_1 = uS0.read(uint2(id), 0);
                                                    float4 v_2 = uS1.read(uint2(id), 0);
                                                    float2 q = float2(id);
                                                    float2 param_116 = q + float2(0.5);
                                                    float2 param_117 = (q * 1.7000000476837158203125) + float2(91.0);
                                                    float4 r_2 = float4(h22(param_116), h22(param_117));
                                                    if (pass == 6)
                                                    {
                                                        if (x_1.w < 0.5)
                                                        {
                                                            o = float4(0.0, 0.0, 0.0, 1.0);
                                                        }
                                                        else
                                                        {
                                                            float k_4 = F.clock.x / 7.0;
                                                            int s_7 = int(floor(k_4)) % 5;
                                                            float hold = smoothstep(0.0, 0.25, fract(k_4));
                                                            int param_118 = s_7;
                                                            float4 param_119 = r_2;
                                                            float3 t = shape(param_118, param_119);
                                                            float param_120 = F.flow.w * 0.3499999940395355224609375;
                                                            float3 _3872 = t;
                                                            float2 _3874 = rot(param_120) * _3872.xz;
                                                            t.x = _3874.x;
                                                            t.z = _3874.y;
                                                            float3 f_3 = (t - x_1.xyz) * (2.0 + ((9.0 * hold) * (0.60000002384185791015625 + (0.800000011920928955078125 * r_2.w))));
                                                            float3 w_3 = (x_1.xyz * 2.099999904632568359375) + float3(F.clock.x * 0.3499999940395355224609375);
                                                            f_3 += (float3(sin(w_3.z) + cos(w_3.y), sin(w_3.x) + cos(w_3.z), sin(w_3.y) + cos(w_3.x)) * (1.89999997615814208984375 - (1.2000000476837158203125 * hold)));
                                                            float R = length(x_1.xyz) + 0.0500000007450580596923828125;
                                                            f_3 += (((x_1.xyz / float3(R)) * F.hit.x) * (6.0 + ((26.0 * r_2.z) * r_2.z)));
                                                            float4 _3956 = v_2;
                                                            float3 _3962 = (_3956.xyz + (f_3 * 0.01666666753590106964111328125)) * 0.965605437755584716796875;
                                                            v_2.x = _3962.x;
                                                            v_2.y = _3962.y;
                                                            v_2.z = _3962.z;
                                                            o = float4(fast::clamp(v_2.xyz, float3(-9.0), float3(9.0)), 1.0);
                                                        }
                                                    }
                                                    else
                                                    {
                                                        if (x_1.w < 0.5)
                                                        {
                                                            int param_121 = 0;
                                                            float4 param_122 = r_2;
                                                            float3 d_4 = shape(param_121, param_122);
                                                            o = float4(d_4 * (1.5 + (1.5 * r_2.w)), 1.0);
                                                        }
                                                        else
                                                        {
                                                            o = float4(fast::clamp(x_1.xyz + (v_2.xyz * 0.01666666753590106964111328125), float3(-6.0), float3(6.0)), 1.0);
                                                        }
                                                    }
                                                }
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
    out.fragColor = o;
    return out;
}

