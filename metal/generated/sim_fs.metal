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
constant bool _1771 = (kScene >= 32);
constant int _1773 = (kScene & 15);
constant int _1774 = _1771 ? kScene : _1773;
constant bool _1777 = (kScene == 16);
constant bool _1779 = (kScene == 20);
constant bool _1780 = (_1777 || _1779);

constant spvUnsafeArray<float3, 8> _417 = spvUnsafeArray<float3, 8>({ float3(0.100000001490116119384765625, 0.0199999995529651641845703125, 0.3499999940395355224609375), float3(0.00999999977648258209228515625, 0.0500000007450580596923828125, 0.2199999988079071044921875), float3(0.180000007152557373046875, 0.00999999977648258209228515625, 0.0199999995529651641845703125), float3(0.0199999995529651641845703125, 0.100000001490116119384765625, 0.20000000298023223876953125), float3(0.119999997317790985107421875, 0.0199999995529651641845703125, 0.2800000011920928955078125), float3(0.00999999977648258209228515625, 0.100000001490116119384765625, 0.119999997317790985107421875), float3(0.100000001490116119384765625, 0.02999999932944774627685546875, 0.14000000059604644775390625), float3(0.02999999932944774627685546875, 0.039999999105930328369140625, 0.1599999964237213134765625) });
constant spvUnsafeArray<float3, 8> _440 = spvUnsafeArray<float3, 8>({ float3(1.0, 0.07999999821186065673828125, 0.5), float3(0.039999999105930328369140625, 0.4000000059604644775390625, 1.0), float3(1.0, 0.14000000059604644775390625, 0.0199999995529651641845703125), float3(0.039999999105930328369140625, 0.89999997615814208984375, 0.519999980926513671875), float3(0.519999980926513671875, 0.119999997317790985107421875, 1.0), float3(0.449999988079071044921875, 1.0, 0.100000001490116119384765625), float3(1.0, 0.2800000011920928955078125, 0.4000000059604644775390625), float3(0.949999988079071044921875, 0.20000000298023223876953125, 0.800000011920928955078125) });
constant spvUnsafeArray<float3, 8> _463 = spvUnsafeArray<float3, 8>({ float3(1.0, 0.60000002384185791015625, 0.1599999964237213134765625), float3(0.5, 0.939999997615814208984375, 1.0), float3(1.0, 0.7200000286102294921875, 0.2199999988079071044921875), float3(0.4199999868869781494140625, 0.3400000035762786865234375, 1.0), float3(1.0, 0.699999988079071044921875, 0.2800000011920928955078125), float3(0.0, 0.7200000286102294921875, 0.87999999523162841796875), float3(0.5, 0.7799999713897705078125, 1.0), float3(0.1500000059604644775390625, 0.800000011920928955078125, 1.0) });
constant spvUnsafeArray<float3, 10> _586 = spvUnsafeArray<float3, 10>({ float3(5.0, 3.0, 2.0), float3(8.0, 4.0, 2.0), float3(7.0, 5.0, 3.0), float3(10.0, 6.0, 3.0), float3(9.0, 7.0, 4.0), float3(12.0, 8.0, 4.0), float3(10.0, 7.0, 3.0), float3(9.0, 6.0, 3.0), float3(11.0, 5.0, 2.0), float3(7.0, 4.0, 2.0) });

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
    float _244 = spec(param, F);
    int param_1 = i + 1;
    float _249 = spec(param_1, F);
    return mix(_244, _249, fract(x));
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
    float3 a = _417[l];
    float3 b = _440[l];
    float3 c = _463[l];
    float f = smoothstep(0.0, 1.0, fract(x));
    float3 _474;
    if (x < 1.0)
    {
        _474 = mix(a, b, float3(f));
    }
    else
    {
        float3 _485;
        if (x < 2.0)
        {
            _485 = mix(b, c, float3(f));
        }
        else
        {
            _485 = mix(c, a, float3(f));
        }
        _474 = _485;
    }
    return _474;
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
    bool _640 = c.x < 0;
    bool _648;
    if (!_640)
    {
        _648 = c.x > 4;
    }
    else
    {
        _648 = _640;
    }
    bool _655;
    if (!_648)
    {
        _655 = c.y < 0;
    }
    else
    {
        _655 = _648;
    }
    bool _663;
    if (!_655)
    {
        _663 = c.y > 6;
    }
    else
    {
        _663 = _655;
    }
    if (_663)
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
    bool _683 = ch == 0;
    bool _691;
    if (!_683)
    {
        _691 = q.x < (-1.0);
    }
    else
    {
        _691 = _683;
    }
    bool _698;
    if (!_691)
    {
        _698 = q.x > 6.0;
    }
    else
    {
        _698 = _691;
    }
    bool _705;
    if (!_698)
    {
        _705 = q.y < (-1.0);
    }
    else
    {
        _705 = _698;
    }
    bool _712;
    if (!_705)
    {
        _712 = q.y > 8.0;
    }
    else
    {
        _712 = _705;
    }
    if (_712)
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
    bool _797 = (c < 0) || (c >= n);
    bool _804;
    if (!_797)
    {
        _804 = q.y < (-1.0);
    }
    else
    {
        _804 = _797;
    }
    bool _811;
    if (!_804)
    {
        _811 = q.y > 8.0;
    }
    else
    {
        _811 = _804;
    }
    if (_811)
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
    float _1631;
    if (dot(g, g) > 9.9999999392252902907785028219223e-09)
    {
        _1631 = precise::atan2(g.y, g.x);
    }
    else
    {
        _1631 = 0.0;
    }
    float th = _1631;
    float ep = 0.00999999977648258209228515625 * (1.0 + (0.039999999105930328369140625 * cos(6.0 * (th - 1.57079994678497314453125))));
    float de = (-0.0024000001139938831329345703125) * sin(6.0 * (th - 1.57079994678497314453125));
    return float3(ep * ep, (ep * de) * g.y, (ep * de) * g.x);
}

static inline __attribute__((always_inline))
float qEpoch(constant Frame& F)
{
    return mod(floor(F.txt.y / 4.0), 1000.0) + 1.0;
}

static inline __attribute__((always_inline))
float3 qMeasure(texture2d<float> bodies, sampler bodiesSmplr, thread const float& ep)
{
    float2 param = float2(ep, 7.30000019073486328125);
    float4 x = bodies.read(uint2(int2(h22(param) * 256.0)), 0);
    float3 _1374;
    if (x.w < 0.5)
    {
        _1374 = float3(24.0, 40.0, 40.0);
    }
    else
    {
        _1374 = fast::clamp(x.xyz, float3(15.0), float3(145.0, 65.0, 65.0));
    }
    return _1374;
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
bool qWell(constant Frame& F)
{
    return mod(qEpoch(F), 4.0) < 1.5;
}

static inline __attribute__((always_inline))
float3 qKick(thread const float3& X, thread const float& ep, constant Frame& F)
{
    float2 param = float2(ep, 1.7000000476837158203125);
    float param_1 = ep + 0.310000002384185791015625;
    float _1401 = h11(param_1);
    float3 h = float3(h22(param), _1401) - float3(0.5);
    float3 d = (float3(80.0, 40.0, 40.0) + (h * float3(50.0, 30.0, 30.0))) - X;
    return fast::normalize((d * float3(1.0, 1.0, 0.800000011920928955078125)) + (h * 4.0)) * (qWell(F) ? 0.449999988079071044921875 : 0.7200000286102294921875);
}

static inline __attribute__((always_inline))
int qLen(constant Frame& F)
{
    return max((int(F.txt.x) - 3), 1);
}

static inline __attribute__((always_inline))
float qPix(constant Frame& F)
{
    return fast::max(floor(fast::min(5.0, 150.0 / ((6.0 * float(qLen(F))) - 1.0))), 1.0);
}

static inline __attribute__((always_inline))
float3 qFont(thread const float3& g, constant Frame& F)
{
    float s = qPix(F);
    return float3(((g.x - 80.0) / s) + (0.5 * ((6.0 * float(qLen(F))) - 1.0)), (floor(40.0 + (3.5 * s)) - g.y) / s, (g.z - 40.0) / s);
}

static inline __attribute__((always_inline))
float qBit(thread const int2& c, constant Frame& F, texture2d<uint> uText, sampler uTextSmplr)
{
    int n = qLen(F);
    bool _967 = c.x < 0;
    bool _974;
    if (!_967)
    {
        _974 = c.y < 0;
    }
    else
    {
        _974 = _967;
    }
    bool _981;
    if (!_974)
    {
        _981 = c.y > 6;
    }
    else
    {
        _981 = _974;
    }
    bool _990;
    if (!_981)
    {
        _990 = c.x >= (6 * n);
    }
    else
    {
        _990 = _981;
    }
    if (_990)
    {
        return 0.0;
    }
    int param = c.x / 6;
    int param_1 = 0;
    int2 param_2 = int2(c.x % 6, c.y);
    int param_3 = chr(param, param_1, uText, uTextSmplr);
    return gbit(param_2, param_3, uText, uTextSmplr);
}

static inline __attribute__((always_inline))
float qInk(thread const float3& g, constant Frame& F, texture2d<uint> uText, sampler uTextSmplr)
{
    float3 param = g;
    float3 f = qFont(param, F);
    float _1020;
    if (abs(f.z) < 1.2000000476837158203125)
    {
        int2 param_1 = int2(floor(f.xy));
        _1020 = qBit(param_1, F, uText, uTextSmplr);
    }
    else
    {
        _1020 = 0.0;
    }
    return _1020;
}

static inline __attribute__((always_inline))
int2 qat(thread const int3& g)
{
    return int2(g.x + (160 * (g.z & 7)), g.y + (80 * (g.z >> 3)));
}

static inline __attribute__((always_inline))
float2 qpsi(thread const int3& g, texture2d<float> uS0, sampler uS0Smplr)
{
    bool _1529 = any(g < int3(0));
    bool _1536;
    if (!_1529)
    {
        _1536 = any(g >= int3(160, 80, 80));
    }
    else
    {
        _1536 = _1529;
    }
    float2 _1537;
    if (_1536)
    {
        _1537 = float2(0.0);
    }
    else
    {
        int3 param = g;
        _1537 = uS0.read(uint2(qat(param)), 0).xy;
    }
    return _1537;
}

static inline __attribute__((always_inline))
float qGain(thread const float& age)
{
    float t = age * 5.714000225067138671875;
    return fast::min(pow(1.0 + (t * t), 1.5), 800.0);
}

static inline __attribute__((always_inline))
float3 qBody(thread const float3& X, thread const int2& id, thread const float& ep)
{
    float2 param = float2(id) + float2(ep * 3.099999904632568359375);
    float2 a = h22(param);
    float2 param_1 = ((float2(id) * 1.2999999523162841796875) + float2(ep * 5.69999980926513671875)) + float2(31.0);
    float2 b = h22(param_1);
    float r = sqrt((-2.0) * log(fast::max(a.x, 9.9999999747524270787835121154785e-07)));
    float s = sqrt((-2.0) * log(fast::max(b.x, 9.9999999747524270787835121154785e-07)));
    return fast::clamp(X + (float3(r * cos(6.283185482025146484375 * a.y), r * sin(6.283185482025146484375 * a.y), s * cos(6.283185482025146484375 * b.y)) * 2.96979999542236328125), float3(1.0), float3(159.0, 79.0, 79.0));
}

static inline __attribute__((always_inline))
float2 qbody(thread const int3& g, texture2d<float> uS1, sampler uS1Smplr)
{
    bool _1503 = any(g < int3(0));
    bool _1511;
    if (!_1503)
    {
        _1511 = any(g >= int3(160, 80, 80));
    }
    else
    {
        _1511 = _1503;
    }
    float2 _1512;
    if (_1511)
    {
        _1512 = float2(0.0);
    }
    else
    {
        int3 param = g;
        _1512 = uS1.read(uint2(qat(param)), 0).xy;
    }
    return _1512;
}

static inline __attribute__((always_inline))
float3 oState(thread const int& k)
{
    return _586[(k + 10) % 10];
}

static inline __attribute__((always_inline))
float oRmax(thread const float3& s)
{
    return (((s.x * s.x) * (1.0 + sqrt(1.0 - ((s.y * (s.y + 1.0)) / (s.x * s.x))))) * 1.32000005245208740234375) + 8.0;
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
    float3 _1318;
    if (h.z < 0.180000007152557373046875)
    {
        _1318 = float3(mix(-cos(t_1 * 2.2000000476837158203125), cos(t_1 * 2.2000000476837158203125), h.y) * 0.550000011920928955078125, t_1 * 0.4199999868869781494140625, mix(-sin(t_1 * 2.2000000476837158203125), sin(t_1 * 2.2000000476837158203125), h.y) * 0.550000011920928955078125);
    }
    else
    {
        _1318 = float3(cos(b_2) * 0.550000011920928955078125, t_1 * 0.4199999868869781494140625, sin(b_2) * 0.550000011920928955078125);
    }
    return _1318;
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
    int pass = _1774;
    bool fire = _1780;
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
                float _2000 = spec(param_27, F);
                v += (((dir * 0.01666666753590106964111328125) * blob(param_25, param_26)) * (9.0 + (16.0 * _2000)));
            }
            float2 param_28 = p;
            float param_29 = 0.449999988079071044921875;
            v += (((((p * 0.01666666753590106964111328125) / float2(length(p) + 0.119999997317790985107421875)) * blob(param_28, param_29)) * 8.0) * F.hit.x);
            v *= 0.99849998950958251953125;
        }
        float2 b = smoothstep(float2(0.0), e * 3.0, in.uv) * smoothstep(float2(0.0), e * 3.0, float2(1.0) - in.uv);
        v *= float2(b.x, b.y);
        float2 _2052 = fast::clamp(v, float2(-6.0), float2(6.0));
        o.x = _2052.x;
        o.y = _2052.y;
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
                    float2 _2213 = S0(param_40, uS0, uS0Smplr).xy - (float2(S1(param_41, uS1, uS1Smplr).x - S1(param_42, uS1, uS1Smplr).x, S1(param_43, uS1, uS1Smplr).x - S1(param_44, uS1, uS1Smplr).x) / float2(2.0 * h));
                    o.x = _2213.x;
                    o.y = _2213.y;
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
                            float _2326 = specAt(param_52, F);
                            float fuel = smoothstep(0.36000001430511474609375, 0.75, (((_noise(param_50) * 0.64999997615814208984375) + (_noise(param_51) * 0.3499999940395355224609375)) + (0.300000011920928955078125 * _2326)) + (0.2199999988079071044921875 * F.hit.x));
                            T = fast::max(T, (base * fuel) * (1.0499999523162841796875 + (0.449999988079071044921875 * F.hit.x)));
                            o = float4(T, S, 0.0, 1.0);
                        }
                        else
                        {
                            float4 _2350 = d_1;
                            float3 _2352 = _2350.xyz * 0.99500000476837158203125;
                            d_1.x = _2352.x;
                            d_1.y = _2352.y;
                            d_1.z = _2352.z;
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
                                float _2409 = spec(param_61, F);
                                float4 _2413 = d_1;
                                float3 _2415 = _2413.xyz + (((k * 0.01666666753590106964111328125) * blob(param_59, param_60)) * (6.0 + (9.0 * _2409)));
                                d_1.x = _2415.x;
                                d_1.y = _2415.y;
                                d_1.z = _2415.z;
                            }
                            int param_62 = 16;
                            int param_63 = look(param_62, F);
                            float param_64 = 0.62000000476837158203125;
                            float2 param_65 = p;
                            float param_66 = 0.1599999964237213134765625;
                            float4 _2442 = d_1;
                            float3 _2444 = _2442.xyz + (((((palL(param_63, param_64) * 0.01666666753590106964111328125) * blob(param_65, param_66)) * 3.5) * F.hit.x) * F.hit.x);
                            d_1.x = _2444.x;
                            d_1.y = _2444.y;
                            d_1.z = _2444.z;
                            float3 _2454 = fast::min(d_1.xyz, float3(6.0));
                            o.x = _2454.x;
                            o.y = _2454.y;
                            o.z = _2454.z;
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
                            float2 _2703 = float2(fast::clamp(n, -2.0, 2.0), c_3.x) * k2;
                            o.x = _2703.x;
                            o.y = _2703.y;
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
                                float2 _2840;
                                if (n1.w < 0.5)
                                {
                                    _2840 = float2(0.0);
                                }
                                else
                                {
                                    _2840 = (((((n1.xy + n2.xy) + n3.xy) + n4.xy) * 0.20000000298023223876953125) + ((((n5.xy + n6.xy) + n7.xy) + n8.xy) * 0.0500000007450580596923828125)) - s_1.xy;
                                }
                                float2 l_1 = _2840;
                                float2 param_83 = p;
                                float param_84 = 0.0199999995529651641845703125;
                                float ink = scrollInk(param_83, param_84, F, uText, uTextSmplr);
                                float2 param_85 = (p * 1.2999999523162841796875) + float2(F.clock.x * 0.100000001490116119384765625, (-F.clock.x) * 0.070000000298023223876953125);
                                float z = _noise(param_85);
                                float f = mix(0.02999999932944774627685546875 + (0.026000000536441802978515625 * z), 0.05449999868869781494140625, ink);
                                float k_2 = mix(0.0610000006854534149169921875 + (0.00449999980628490447998046875 * smoothstep(0.4000000059604644775390625, 0.85000002384185791015625, z)), 0.061999998986721038818359375, ink);
                                float r = (s_1.x * s_1.y) * s_1.y;
                                float _2925 = s_1.x;
                                float _2938 = s_1.y;
                                float4 _2942 = s_1;
                                float2 _2944 = _2942.xy + float2((l_1.x - r) + (f * (1.0 - _2925)), ((0.5 * l_1.y) + r) - ((f + k_2) * _2938));
                                s_1.x = _2944.x;
                                s_1.y = _2944.y;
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
                                    float4 _3263 = s_2;
                                    float2 _3269 = fast::clamp(_3263.xy * ab, float2(-6.0), float2(6.0));
                                    s_2.x = _3269.x;
                                    s_2.y = _3269.y;
                                    o = s_2;
                                }
                                else
                                {
                                    if (pass == 11)
                                    {
                                        float4 s_3 = uS0.read(uint2(int2(gl_FragCoord.xy)), 0);
                                        float cyc = fract(F.clock.x / 13.0);
                                        bool _3296 = dot(s_3, s_3) == 0.0;
                                        bool _3303;
                                        if (!_3296)
                                        {
                                            _3303 = (cyc * 13.0) < 0.100000001490116119384765625;
                                        }
                                        else
                                        {
                                            _3303 = _3296;
                                        }
                                        if (_3303)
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
                                        float4 _3367 = s_3;
                                        float2 _3374 = mod(_3367.xy + float2(3.1415927410125732421875), float2(6.283185482025146484375)) - float2(3.1415927410125732421875);
                                        s_3.x = _3374.x;
                                        s_3.y = _3374.y;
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
                                                float _3584;
                                                if (melt)
                                                {
                                                    _3584 = -0.4900000095367431640625;
                                                }
                                                else
                                                {
                                                    _3584 = 0.2864789068698883056640625 * atan(10.0 * (1.0 - s_4.y));
                                                }
                                                float mm = _3584;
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
                                                float _3706;
                                                if ((s_4.x < 0.5) && (f_1 >= 0.5))
                                                {
                                                    _3706 = cyc_1 * 14.0;
                                                }
                                                else
                                                {
                                                    _3706 = s_4.z;
                                                }
                                                s_4.z = _3706;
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
                                                    float2 param_108 = float2(floor(F.txt.y / 4.0), 9.0);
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
                                                    float4 _3896 = s_5;
                                                    float2 _3900 = fast::clamp(_3896.xy, float2(-3.0), float2(3.0));
                                                    s_5.x = _3900.x;
                                                    s_5.y = _3900.y;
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
                                                    bool _3956 = s_6.w < 0.5;
                                                    bool _3963;
                                                    if (!_3956)
                                                    {
                                                        _3963 = (cyc_2 * 9.0) < 0.119999997317790985107421875;
                                                    }
                                                    else
                                                    {
                                                        _3963 = _3956;
                                                    }
                                                    if (_3963)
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
                                                    float _4074;
                                                    if (n1_2.w < 0.5)
                                                    {
                                                        _4074 = s_6.x;
                                                    }
                                                    else
                                                    {
                                                        _4074 = (0.20000000298023223876953125 * (((n1_2.x + n2_2.x) + n3_2.x) + n4_2.x)) + (0.0500000007450580596923828125 * (((n5_1.x + n6_1.x) + n7_1.x) + n8_1.x));
                                                    }
                                                    float f_2 = _4074;
                                                    float near = ((((((n1_2.y + n2_2.y) + n3_2.y) + n4_2.y) + n5_1.y) + n6_1.y) + n7_1.y) + n8_1.y;
                                                    float _4133;
                                                    if (near > 0.5)
                                                    {
                                                        _4133 = 0.0;
                                                    }
                                                    else
                                                    {
                                                        float2 param_113 = p;
                                                        float param_114 = 0.02999999932944774627685546875;
                                                        _4133 = staticInk(param_113, param_114, F, uText, uTextSmplr);
                                                    }
                                                    float el2 = _4133;
                                                    bool _4143 = el > 0.5;
                                                    bool _4150;
                                                    if (!_4143)
                                                    {
                                                        _4150 = s_6.y > 0.5;
                                                    }
                                                    else
                                                    {
                                                        _4150 = _4143;
                                                    }
                                                    if (_4150)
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
                                                    bool _4164 = mod(s_6.w, 6.0) < 0.5;
                                                    bool _4170;
                                                    if (_4164)
                                                    {
                                                        _4170 = s_6.y < 0.5;
                                                    }
                                                    else
                                                    {
                                                        _4170 = _4164;
                                                    }
                                                    bool _4173 = _4170 && (el < 0.5);
                                                    bool _4187;
                                                    if (_4173)
                                                    {
                                                        bool _4177 = el2 > 0.119999997317790985107421875;
                                                        bool _4186;
                                                        if (!_4177)
                                                        {
                                                            _4186 = (near > 0.5) && (near < 1.5);
                                                        }
                                                        else
                                                        {
                                                            _4186 = _4177;
                                                        }
                                                        _4187 = _4186;
                                                    }
                                                    else
                                                    {
                                                        _4187 = _4173;
                                                    }
                                                    if (_4187)
                                                    {
                                                        float _4194;
                                                        if ((cyc_2 * 9.0) < 0.5)
                                                        {
                                                            _4194 = 0.0;
                                                        }
                                                        else
                                                        {
                                                            _4194 = (fast::min(((40.0 * f_2) * f_2) * f_2, 0.12999999523162841796875) * ((0.449999988079071044921875 + (0.89999997615814208984375 * F.hit.x)) + (0.4000000059604644775390625 * F.tone.z))) * ((near < 0.5) ? 0.01200000010430812835693359375 : 1.0);
                                                        }
                                                        float w_2 = _4194;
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
                                                    if ((pass == 32) || (pass == 33))
                                                    {
                                                        float4 s_7 = uS0.read(uint2(i_), 0);
                                                        float ep = qEpoch(F);
                                                        bool _4309 = pass == 32;
                                                        bool _4318;
                                                        if (_4309)
                                                        {
                                                            _4318 = abs(s_7.w - ep) > 0.5;
                                                        }
                                                        else
                                                        {
                                                            _4318 = _4309;
                                                        }
                                                        bool fresh = _4318;
                                                        float3 X = float3(0.0);
                                                        if (fresh)
                                                        {
                                                            float param_116 = ep;
                                                            X = qMeasure(uS1, uS1Smplr, param_116);
                                                        }
                                                        if (i_.y >= 800)
                                                        {
                                                            if (fresh)
                                                            {
                                                                float4 _4340;
                                                                if (i_.x == 1)
                                                                {
                                                                    _4340 = float4(F.clock.x, 0.0, 0.0, ep);
                                                                }
                                                                else
                                                                {
                                                                    _4340 = float4(X, ep);
                                                                }
                                                                s_7 = _4340;
                                                            }
                                                            o = s_7;
                                                        }
                                                        else
                                                        {
                                                            int3 g_2 = int3(i_.x % 160, i_.y % 80, (i_.x / 160) + (8 * (i_.y / 80)));
                                                            float3 c_6 = float3(g_2) + float3(0.5);
                                                            if (fresh)
                                                            {
                                                                float3 d_4 = c_6 - X;
                                                                float3 param_117 = X;
                                                                float param_118 = ep;
                                                                float3 k_4 = qKick(param_117, param_118, F);
                                                                float A = exp((-dot(d_4, d_4)) / 35.279998779296875);
                                                                float ph = dot(k_4, d_4);
                                                                float3 param_119 = c_6;
                                                                o = float4(A * cos(ph), A * sin(ph), qInk(param_119, F, uText, uTextSmplr) * (qWell(F) ? (-0.4199999868869781494140625) : 0.550000011920928955078125), ep);
                                                            }
                                                            else
                                                            {
                                                                int3 param_120 = g_2 + int3(1, 0, 0);
                                                                int3 param_121 = g_2 + int3(-1, 0, 0);
                                                                int3 param_122 = g_2 + int3(0, 1, 0);
                                                                int3 param_123 = g_2 + int3(0, -1, 0);
                                                                int3 param_124 = g_2 + int3(0, 0, 1);
                                                                int3 param_125 = g_2 + int3(0, 0, -1);
                                                                float2 l_3 = ((((qpsi(param_120, uS0, uS0Smplr) + qpsi(param_121, uS0, uS0Smplr)) + qpsi(param_122, uS0, uS0Smplr)) + qpsi(param_123, uS0, uS0Smplr)) + qpsi(param_124, uS0, uS0Smplr)) + qpsi(param_125, uS0, uS0Smplr);
                                                                float2 Hs_2 = (s_7.xy * (3.0 + s_7.z)) - (l_3 * 0.5);
                                                                if (pass == 32)
                                                                {
                                                                    s_7.x += (0.2800000011920928955078125 * Hs_2.y);
                                                                }
                                                                else
                                                                {
                                                                    s_7.y -= (0.2800000011920928955078125 * Hs_2.x);
                                                                }
                                                                o = s_7;
                                                            }
                                                        }
                                                    }
                                                    else
                                                    {
                                                        if (pass == 34)
                                                        {
                                                            float4 s_8 = uS0.read(uint2(i_), 0);
                                                            if (i_.y >= 800)
                                                            {
                                                                float3 _4505;
                                                                if (i_.x == 1)
                                                                {
                                                                    _4505 = float3(fast::max(F.clock.x - s_8.x, 0.0));
                                                                }
                                                                else
                                                                {
                                                                    _4505 = s_8.xyz / float3(160.0);
                                                                }
                                                                o = float4(_4505, 1.0);
                                                            }
                                                            else
                                                            {
                                                                int y = i_.y % 80;
                                                                float P = dot(s_8.xy, s_8.xy);
                                                                float param_126 = fast::max(F.clock.x - uS0.read(uint2(int2(1, 800)), 0).x, 0.0);
                                                                float G = qGain(param_126);
                                                                float S_3 = 0.0;
                                                                for (int k_5 = 1; k_5 < 5; k_5++)
                                                                {
                                                                    if ((y + k_5) < 80)
                                                                    {
                                                                        float2 q = uS0.read(uint2((i_ + int2(0, k_5))), 0).xy;
                                                                        S_3 += dot(q, q);
                                                                    }
                                                                }
                                                                float _4584;
                                                                if ((y + 4) < 80)
                                                                {
                                                                    _4584 = uS1.read(uint2((i_ + int2(0, 4))), 0).z;
                                                                }
                                                                else
                                                                {
                                                                    _4584 = 1.0;
                                                                }
                                                                float up = _4584;
                                                                float4 v_2 = uS1.read(uint2(i_), 0);
                                                                o = float4(s_8.xy * sqrt(G), up * exp((-0.04500000178813934326171875) * fast::min(S_3 * G, 20.0)), fast::max(P * G, v_2.w * 0.930000007152557373046875));
                                                            }
                                                        }
                                                        else
                                                        {
                                                            if (pass == 35)
                                                            {
                                                                int2 id = i_;
                                                                float4 x_1 = uS0.read(uint2(id), 0);
                                                                float4 v_3 = uS1.read(uint2(id), 0);
                                                                float ep_1 = qEpoch(F);
                                                                if (abs(floor(x_1.w) - ep_1) > 0.5)
                                                                {
                                                                    float param_127 = ep_1;
                                                                    float3 param_128 = qMeasure(uS0, uS0Smplr, param_127);
                                                                    int2 param_129 = id;
                                                                    float param_130 = ep_1;
                                                                    float3 n_2 = qBody(param_128, param_129, param_130);
                                                                    float3 _4669;
                                                                    if (x_1.w < 0.5)
                                                                    {
                                                                        _4669 = float3(0.0);
                                                                    }
                                                                    else
                                                                    {
                                                                        _4669 = x_1.xyz - n_2;
                                                                    }
                                                                    v_3 = float4(_4669, F.clock.x);
                                                                }
                                                                o = v_3;
                                                            }
                                                            else
                                                            {
                                                                if (pass == 36)
                                                                {
                                                                    int2 id_1 = i_;
                                                                    float4 x_2 = uS0.read(uint2(id_1), 0);
                                                                    float ep_2 = qEpoch(F);
                                                                    float ph_1 = 0.5;
                                                                    if (abs(floor(x_2.w) - ep_2) > 0.5)
                                                                    {
                                                                        float param_131 = ep_2;
                                                                        float3 param_132 = qMeasure(uS0, uS0Smplr, param_131);
                                                                        int2 param_133 = id_1;
                                                                        float param_134 = ep_2;
                                                                        float3 _4718 = qBody(param_132, param_133, param_134);
                                                                        x_2.x = _4718.x;
                                                                        x_2.y = _4718.y;
                                                                        x_2.z = _4718.z;
                                                                    }
                                                                    else
                                                                    {
                                                                        float3 e_1;
                                                                        for (int n_3 = 0; n_3 < 2; n_3++)
                                                                        {
                                                                            float3 y_1 = fast::clamp(x_2.xyz - float3(0.5), float3(-0.499000012874603271484375), float3(159.498992919921875, 79.49900054931640625, 79.49900054931640625));
                                                                            int3 b_5 = int3(floor(y_1));
                                                                            float3 f_3 = y_1 - float3(b_5);
                                                                            float P_1 = 0.0;
                                                                            float2 q_1 = float2(0.0);
                                                                            for (int k_6 = 0; k_6 < 8; k_6++)
                                                                            {
                                                                                int3 h_1 = int3(k_6 & 1, (k_6 >> 1) & 1, k_6 >> 2);
                                                                                float3 w_3 = mix(float3(1.0) - f_3, f_3, float3(h_1));
                                                                                int3 param_135 = b_5 + h_1;
                                                                                float2 z_1 = qbody(param_135, uS1, uS1Smplr);
                                                                                float m = (w_3.x * w_3.y) * w_3.z;
                                                                                P_1 += (m * dot(z_1, z_1));
                                                                                q_1 += (z_1 * m);
                                                                            }
                                                                            for (int d_5 = 0; d_5 < 3; d_5++)
                                                                            {
                                                                                int3 u = int3(int(d_5 == 0), int(d_5 == 1), int(d_5 == 2));
                                                                                float3 g_3 = y_1 - (float3(u) * 0.5);
                                                                                int3 c_7 = int3(floor(g_3));
                                                                                float3 r_2 = g_3 - float3(c_7);
                                                                                float J = 0.0;
                                                                                for (int k_7 = 0; k_7 < 8; k_7++)
                                                                                {
                                                                                    int3 h_2 = int3(k_7 & 1, (k_7 >> 1) & 1, k_7 >> 2);
                                                                                    float3 w_4 = mix(float3(1.0) - r_2, r_2, float3(h_2));
                                                                                    int3 param_136 = c_7 + h_2;
                                                                                    float2 z0 = qbody(param_136, uS1, uS1Smplr);
                                                                                    int3 param_137 = (c_7 + h_2) + u;
                                                                                    float2 z1 = qbody(param_137, uS1, uS1Smplr);
                                                                                    J += (((w_4.x * w_4.y) * w_4.z) * ((z0.x * z1.y) - (z0.y * z1.x)));
                                                                                }
                                                                                e_1[d_5] = J / fast::max(P_1, 9.9999999600419720025001879548654e-13);
                                                                            }
                                                                            float4 _4918 = x_2;
                                                                            float3 _4930 = fast::clamp(_4918.xyz + (fast::clamp(e_1, float3(-3.0), float3(3.0)) * 0.4199999868869781494140625), float3(0.0199999995529651641845703125), float3(159.9799957275390625, 79.98000335693359375, 79.98000335693359375));
                                                                            x_2.x = _4930.x;
                                                                            x_2.y = _4930.y;
                                                                            x_2.z = _4930.z;
                                                                            ph_1 = (precise::atan2(q_1.y, q_1.x) / 6.283185482025146484375) + 0.5;
                                                                        }
                                                                    }
                                                                    o = float4(x_2.xyz, (ep_2 + 0.0500000007450580596923828125) + (0.89999997615814208984375 * ph_1));
                                                                }
                                                                else
                                                                {
                                                                    if (pass == 37)
                                                                    {
                                                                        int param_138 = int(floor(F.txt.y / 8.0)) + (i_.y / 2);
                                                                        float3 s_9 = oState(param_138);
                                                                        float u_1 = float(i_.x) / 2047.0;
                                                                        float v_4;
                                                                        if ((i_.y % 2) == 0)
                                                                        {
                                                                            float3 param_139 = s_9;
                                                                            float r_3 = u_1 * oRmax(param_139);
                                                                            float q_2 = (2.0 * r_3) / s_9.x;
                                                                            float N_1 = (s_9.x - s_9.y) - 1.0;
                                                                            float al = (2.0 * s_9.y) + 1.0;
                                                                            float L0 = 1.0;
                                                                            float L1 = (1.0 + al) - q_2;
                                                                            float lg = 0.0;
                                                                            if (N_1 < 0.5)
                                                                            {
                                                                                L1 = 1.0;
                                                                            }
                                                                            for (float k_8 = 1.0; k_8 < (N_1 - 0.5); k_8 += 1.0)
                                                                            {
                                                                                float L2 = ((((((2.0 * k_8) + 1.0) + al) - q_2) * L1) - ((k_8 + al) * L0)) / (k_8 + 1.0);
                                                                                L0 = L1;
                                                                                L1 = L2;
                                                                            }
                                                                            float _5057 = N_1 + 1.0;
                                                                            for (float k_9 = _5057; k_9 < ((s_9.x + s_9.y) + 0.5); k_9 += 1.0)
                                                                            {
                                                                                lg -= log(k_9);
                                                                            }
                                                                            lg = 0.5 * ((lg + (3.0 * log(2.0 / s_9.x))) - log(2.0 * s_9.x));
                                                                            v_4 = (r_3 * L1) * exp(((s_9.y * log(fast::max(q_2, 9.999999717180685365747194737196e-10))) - (0.5 * q_2)) + lg);
                                                                        }
                                                                        else
                                                                        {
                                                                            float x_3 = (u_1 * 2.0) - 1.0;
                                                                            float m_1 = s_9.z;
                                                                            float a_4 = 1.0;
                                                                            for (float k_10 = 1.0; k_10 < (m_1 + 0.5); k_10 += 1.0)
                                                                            {
                                                                                a_4 *= (((2.0 * k_10) + 1.0) / (2.0 * k_10));
                                                                            }
                                                                            float P0 = sqrt(a_4) * pow(fast::max(1.0 - (x_3 * x_3), 0.0), 0.5 * m_1);
                                                                            float P1 = (x_3 * sqrt((2.0 * m_1) + 3.0)) * P0;
                                                                            float _5160 = m_1 + 2.0;
                                                                            for (float l_4 = _5160; l_4 < (s_9.y + 0.5); l_4 += 1.0)
                                                                            {
                                                                                float c_8 = sqrt((((4.0 * l_4) * l_4) - 1.0) / ((l_4 * l_4) - (m_1 * m_1)));
                                                                                float d_6 = sqrt((((l_4 - 1.0) * (l_4 - 1.0)) - (m_1 * m_1)) / (((4.0 * (l_4 - 1.0)) * (l_4 - 1.0)) - 1.0));
                                                                                float P2 = c_8 * ((x_3 * P1) - (d_6 * P0));
                                                                                P0 = P1;
                                                                                P1 = P2;
                                                                            }
                                                                            v_4 = P1;
                                                                        }
                                                                        o = float4(v_4, 0.0, 0.0, 1.0);
                                                                    }
                                                                    else
                                                                    {
                                                                        int2 id_2 = int2(gl_FragCoord.xy);
                                                                        float4 x_4 = uS0.read(uint2(id_2), 0);
                                                                        float4 v_5 = uS1.read(uint2(id_2), 0);
                                                                        float2 q_3 = float2(id_2);
                                                                        float2 param_140 = q_3 + float2(0.5);
                                                                        float2 param_141 = (q_3 * 1.7000000476837158203125) + float2(91.0);
                                                                        float4 r_4 = float4(h22(param_140), h22(param_141));
                                                                        if (pass == 6)
                                                                        {
                                                                            if (x_4.w < 0.5)
                                                                            {
                                                                                o = float4(0.0, 0.0, 0.0, 1.0);
                                                                            }
                                                                            else
                                                                            {
                                                                                float k_11 = F.clock.x / 7.0;
                                                                                int s_10 = int(floor(k_11)) % 5;
                                                                                float hold = smoothstep(0.0, 0.25, fract(k_11));
                                                                                int param_142 = s_10;
                                                                                float4 param_143 = r_4;
                                                                                float3 t = shape(param_142, param_143);
                                                                                float param_144 = F.flow.w * 0.3499999940395355224609375;
                                                                                float3 _5292 = t;
                                                                                float2 _5294 = rot(param_144) * _5292.xz;
                                                                                t.x = _5294.x;
                                                                                t.z = _5294.y;
                                                                                float3 f_4 = (t - x_4.xyz) * (2.0 + ((9.0 * hold) * (0.60000002384185791015625 + (0.800000011920928955078125 * r_4.w))));
                                                                                float3 w_5 = (x_4.xyz * 2.099999904632568359375) + float3(F.clock.x * 0.3499999940395355224609375);
                                                                                f_4 += (float3(sin(w_5.z) + cos(w_5.y), sin(w_5.x) + cos(w_5.z), sin(w_5.y) + cos(w_5.x)) * (1.89999997615814208984375 - (1.2000000476837158203125 * hold)));
                                                                                float R = length(x_4.xyz) + 0.0500000007450580596923828125;
                                                                                f_4 += (((x_4.xyz / float3(R)) * F.hit.x) * (6.0 + ((26.0 * r_4.z) * r_4.z)));
                                                                                float4 _5376 = v_5;
                                                                                float3 _5382 = (_5376.xyz + (f_4 * 0.01666666753590106964111328125)) * 0.965605437755584716796875;
                                                                                v_5.x = _5382.x;
                                                                                v_5.y = _5382.y;
                                                                                v_5.z = _5382.z;
                                                                                o = float4(fast::clamp(v_5.xyz, float3(-9.0), float3(9.0)), 1.0);
                                                                            }
                                                                        }
                                                                        else
                                                                        {
                                                                            if (x_4.w < 0.5)
                                                                            {
                                                                                int param_145 = 0;
                                                                                float4 param_146 = r_4;
                                                                                float3 d_7 = shape(param_145, param_146);
                                                                                o = float4(d_7 * (1.5 + (1.5 * r_4.w)), 1.0);
                                                                            }
                                                                            else
                                                                            {
                                                                                o = float4(fast::clamp(x_4.xyz + (v_5.xyz * 0.01666666753590106964111328125), float3(-6.0), float3(6.0)), 1.0);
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
                    }
                }
            }
        }
    }
    out.fragColor = o;
    return out;
}

