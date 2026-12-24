// Generated from shaders/points.vert by tools/gen_msl.sh. Do not edit.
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
constant bool _2561 = (kScene == 4);
constant bool _2569 = (kScene == 51);
constant bool _2577 = (kScene == 15);
constant bool _2585 = (kScene == 13);
constant bool _2587 = (kScene == 14);
constant bool _2588 = (_2585 || _2587);
constant bool _2597 = (kScene == 25);
constant bool _2605 = (kScene == 26);
constant bool _2613 = (kScene == 24);
constant bool _2620 = (kScene == 10);
constant bool _2649 = (kScene == 19);

constant spvUnsafeArray<float3, 8> _286 = spvUnsafeArray<float3, 8>({ float3(0.100000001490116119384765625, 0.0199999995529651641845703125, 0.3499999940395355224609375), float3(0.00999999977648258209228515625, 0.0500000007450580596923828125, 0.2199999988079071044921875), float3(0.180000007152557373046875, 0.00999999977648258209228515625, 0.0199999995529651641845703125), float3(0.0199999995529651641845703125, 0.100000001490116119384765625, 0.20000000298023223876953125), float3(0.119999997317790985107421875, 0.0199999995529651641845703125, 0.2800000011920928955078125), float3(0.00999999977648258209228515625, 0.100000001490116119384765625, 0.119999997317790985107421875), float3(0.100000001490116119384765625, 0.02999999932944774627685546875, 0.14000000059604644775390625), float3(0.02999999932944774627685546875, 0.039999999105930328369140625, 0.1599999964237213134765625) });
constant spvUnsafeArray<float3, 8> _309 = spvUnsafeArray<float3, 8>({ float3(1.0, 0.07999999821186065673828125, 0.5), float3(0.039999999105930328369140625, 0.4000000059604644775390625, 1.0), float3(1.0, 0.14000000059604644775390625, 0.0199999995529651641845703125), float3(0.039999999105930328369140625, 0.89999997615814208984375, 0.519999980926513671875), float3(0.519999980926513671875, 0.119999997317790985107421875, 1.0), float3(0.449999988079071044921875, 1.0, 0.100000001490116119384765625), float3(1.0, 0.2800000011920928955078125, 0.4000000059604644775390625), float3(0.949999988079071044921875, 0.20000000298023223876953125, 0.800000011920928955078125) });
constant spvUnsafeArray<float3, 8> _332 = spvUnsafeArray<float3, 8>({ float3(1.0, 0.60000002384185791015625, 0.1599999964237213134765625), float3(0.5, 0.939999997615814208984375, 1.0), float3(1.0, 0.7200000286102294921875, 0.2199999988079071044921875), float3(0.4199999868869781494140625, 0.3400000035762786865234375, 1.0), float3(1.0, 0.699999988079071044921875, 0.2800000011920928955078125), float3(0.0, 0.7200000286102294921875, 0.87999999523162841796875), float3(0.5, 0.7799999713897705078125, 1.0), float3(0.1500000059604644775390625, 0.800000011920928955078125, 1.0) });

struct points_vs_out
{
    float2 uv [[user(locn0)]];
    float4 vSeg [[user(locn1)]];
    float4 vCol [[user(locn2)]];
    float4 gl_Position [[position]];
};

static inline __attribute__((always_inline))
bool cam(thread const float3& x, thread float2& s, thread float& z, constant Frame& F)
{
    float3 r = x - F.camP.xyz;
    z = dot(r, F.camF.xyz);
    s = (float2(dot(r, F.camR.xyz), dot(r, F.camU.xyz)) * F.camF.w) / float2(fast::max(z, 0.0500000007450580596923828125));
    return z > 0.100000001490116119384765625;
}

static inline __attribute__((always_inline))
void hide(thread float2& a, thread float2& b, thread float& w, thread float3& col)
{
    b = float2(9.0);
    a = float2(9.0);
    w = 0.0;
    col = float3(0.0);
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
int look(thread const int& s, constant Frame& F)
{
    return ((s * 5) + int(F.clock.w * 8.0)) % 8;
}

static inline __attribute__((always_inline))
float3 hot(thread const float& t, constant Frame& F)
{
    int param = kScene;
    int l = look(param, F);
    return mix(_309[l], _332[l], float3(0.5 + (0.5 * sin(6.283185482025146484375 * t))));
}

static inline __attribute__((always_inline))
float spec(thread int& i, constant Frame& F)
{
    i = clamp(i, 0, 63);
    return F.spec[i >> 2][i & 3];
}

static inline __attribute__((always_inline))
void bodies(thread const int& i, constant Frame& F, thread float2& a, thread float2& b, thread float& w, thread float3& col, texture2d<float> uPPos, sampler uPPosSmplr, texture2d<float> uPVel, sampler uPVelSmplr)
{
    int2 id = int2(i % 256, i / 256);
    float4 x = uPPos.read(uint2(id), 0);
    float4 v = uPVel.read(uint2(id), 0);
    bool _921 = x.w < 0.5;
    float z;
    bool _935;
    if (!_921)
    {
        float3 param = x.xyz;
        float2 param_1;
        float param_2;
        bool _931 = cam(param, param_1, param_2, F);
        a = param_1;
        z = param_2;
        _935 = !_931;
    }
    else
    {
        _935 = _921;
    }
    bool _954;
    if (!_935)
    {
        float3 param_3 = x.xyz - (v.xyz * 0.017999999225139617919921875);
        float2 param_4;
        float param_5;
        bool _950 = cam(param_3, param_4, param_5, F);
        b = param_4;
        float z2 = param_5;
        _954 = !_950;
    }
    else
    {
        _954 = _935;
    }
    if (_954)
    {
        hide(a, b, w, col);
        return;
    }
    float param_6 = float(i) + 0.5;
    float _964 = h11(param_6);
    float h = _964;
    float s = length(v.xyz);
    w = (0.00850000046193599700927734375 * (0.5 + h)) / z;
    float param_7 = ((h * 0.3499999940395355224609375) + (length(x.xyz) * 0.25)) + (F.clock.x * 0.02999999932944774627685546875);
    int param_8 = int(h * 60.0);
    float _1004 = spec(param_8, F);
    col = (mix(hot(param_7, F), float3(1.2999999523162841796875, 1.2000000476837158203125, 1.10000002384185791015625), float3(smoothstep(1.7999999523162841796875, 6.0, s) * 0.699999988079071044921875)) * (0.2599999904632568359375 + (0.1599999964237213134765625 * s))) * (0.5 + (1.2000000476837158203125 * _1004));
}

static inline __attribute__((always_inline))
void qCam(thread float3& ro, thread float3& ta, constant Frame& F)
{
    float a = (0.550000011920928955078125 * sin(F.flow.w * 0.2800000011920928955078125)) + (0.25 * sin(F.flow.x * 0.070000000298023223876953125));
    ro = float3(sin(a) * 3.0, (0.75 * sin(F.flow.x * 0.119999997317790985107421875)) + 0.3499999940395355224609375, cos(a) * 3.0);
    ta = float3(0.0);
}

static inline __attribute__((always_inline))
void basis(thread const float3& ro, thread const float3& ta, thread float3& r, thread float3& u, thread float3& f)
{
    f = fast::normalize(ta - ro);
    r = fast::normalize(cross(f, float3(0.0, 1.0, 0.0)));
    u = cross(r, f);
}

static inline __attribute__((always_inline))
float2x2 rot(thread const float& a)
{
    float c = cos(a);
    float s = sin(a);
    return float2x2(float2(c, -s), float2(s, c));
}

static inline __attribute__((always_inline))
float2 proj3(thread float3& x, thread const float3& ro, thread const float3& ta, thread const float& fl, thread const float& roll, thread float& z, constant Frame& F)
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
    x -= ro;
    z = dot(x, f);
    float param_5 = F.camP.w;
    float param_6 = roll;
    return (((float2(dot(x, r), dot(x, u)) * (fl + (0.119999997317790985107421875 * F.hit.x))) / float2(fast::max(z, 0.0500000007450580596923828125))) * rot(param_5)) * rot(param_6);
}

static inline __attribute__((always_inline))
float qEpoch(constant Frame& F)
{
    return mod(floor(F.txt.y / 4.0), 1000.0) + 1.0;
}

static inline __attribute__((always_inline))
bool qWell(constant Frame& F)
{
    return mod(qEpoch(F), 4.0) < 1.5;
}

static inline __attribute__((always_inline))
float sat(thread const float& x)
{
    return fast::clamp(x, 0.0, 1.0);
}

static inline __attribute__((always_inline))
float3 qCol(thread float& s, thread const float& a, constant Frame& F)
{
    bool w = qWell(F);
    float3 A = select(float3(0.300000011920928955078125, 0.00999999977648258209228515625, 0.800000011920928955078125), float3(0.0199999995529651641845703125, 0.0500000007450580596923828125, 0.75), bool3(w));
    float3 B = select(float3(1.0, 0.02999999932944774627685546875, 0.37999999523162841796875), float3(0.0, 0.550000011920928955078125, 0.949999988079071044921875), bool3(w));
    float3 C = select(float3(1.0, 0.4799999892711639404296875, 0.0599999986588954925537109375), float3(0.3499999940395355224609375, 1.0, 0.62000000476837158203125), bool3(w));
    float param = s + (0.100000001490116119384765625 * sin(a));
    s = sat(param);
    float3 _800;
    if (s < 0.5)
    {
        _800 = mix(A, B, float3(smoothstep(0.0, 1.0, s * 2.0)));
    }
    else
    {
        _800 = mix(B, C, float3(smoothstep(0.0, 1.0, (s * 2.0) - 1.0)));
    }
    float3 c = _800;
    return c;
}

static inline __attribute__((always_inline))
void bohm(thread const int& i, constant Frame& F, thread float2& a, thread float2& b, thread float& w, thread float3& col, texture2d<float> uPPos, sampler uPPosSmplr, texture2d<float> uPVel, sampler uPVelSmplr)
{
    int2 id = int2(i % 256, i / 256);
    float4 x = uPPos.read(uint2(id), 0);
    float4 v = uPVel.read(uint2(id), 0);
    if (x.w < 0.5)
    {
        hide(a, b, w, col);
        return;
    }
    float age = fast::max(F.clock.x - v.w, 0.0);
    float k = exp(((-age) * age) * 22.0);
    float k2 = exp(((-(age - 0.0350000001490116119384765625)) * (age - 0.0350000001490116119384765625)) * 22.0);
    if (age < 0.0350000001490116119384765625)
    {
        k2 = 1.0;
    }
    float3 c = float3(80.0, 40.0, 40.0);
    float3 param;
    float3 param_1;
    qCam(param, param_1, F);
    float3 ro = param;
    float3 ta = param_1;
    float param_2 = float(i) + 0.5;
    float _2441 = h11(param_2);
    float h = _2441;
    float3 param_3 = ((x.xyz + (v.xyz * k)) - c) * 0.02099999971687793731689453125;
    float3 param_4 = ro;
    float3 param_5 = ta;
    float param_6 = 2.0;
    float param_7 = 0.0;
    float param_8;
    float2 _2462 = proj3(param_3, param_4, param_5, param_6, param_7, param_8, F);
    float z = param_8;
    a = _2462;
    float3 param_9 = ((x.xyz + (v.xyz * k2)) - c) * 0.02099999971687793731689453125;
    float3 param_10 = ro;
    float3 param_11 = ta;
    float param_12 = 2.0;
    float param_13 = 0.0;
    float param_14;
    float2 _2483 = proj3(param_9, param_10, param_11, param_12, param_13, param_14, F);
    float z2 = param_14;
    b = _2483;
    if (z < 0.20000000298023223876953125)
    {
        hide(a, b, w, col);
        return;
    }
    float ph = fract(x.w);
    w = ((0.004999999888241291046142578125 * (0.449999988079071044921875 + ((0.89999997615814208984375 * h) * h))) * 3.7000000476837158203125) / z;
    float param_15 = 0.3499999940395355224609375 + (0.60000002384185791015625 * h);
    float param_16 = 6.283185482025146484375 * ph;
    float3 _2512 = qCol(param_15, param_16, F);
    col = ((_2512 * (0.0599999986588954925537109375 + (0.4199999868869781494140625 * pow(0.5 + (0.5 * cos(6.283185482025146484375 * ph)), 6.0)))) * (0.550000011920928955078125 + (1.0 * F.hit.x))) + ((mix(float3(0.5, 0.939999997615814208984375, 1.0), float3(1.2999999523162841796875, 1.10000002384185791015625, 0.89999997615814208984375), float3(h)) * k) * 0.07500000298023223876953125);
    col *= (step(h, 0.550000011920928955078125 + (0.449999988079071044921875 * F.show.w)) / (1.0 + (5.0 * length(a - b))));
}

static inline __attribute__((always_inline))
float2 h22(thread const float2& p)
{
    float3 q = fract(p.xyx * float3(0.103100001811981201171875, 0.10300000011920928955078125, 0.097300000488758087158203125));
    q += float3(dot(q, q.yzx + float3(33.3300018310546875)));
    return fract((q.xx + q.yz) * q.zy);
}

static inline __attribute__((always_inline))
float3 starTint(thread const float& h)
{
    float3 _870;
    if (h < 0.20000000298023223876953125)
    {
        _870 = float3(1.0, 0.62000000476837158203125, 0.37999999523162841796875);
    }
    else
    {
        float3 _877;
        if (h < 0.550000011920928955078125)
        {
            _877 = float3(1.0, 0.920000016689300537109375, 0.800000011920928955078125);
        }
        else
        {
            _877 = select(float3(0.550000011920928955078125, 0.699999988079071044921875, 1.0), float3(0.800000011920928955078125, 0.87999999523162841796875, 1.0), bool3(h < 0.85000002384185791015625));
        }
        _870 = _877;
    }
    return _870;
}

static inline __attribute__((always_inline))
void starflight(thread const int& i, thread const float& gain, constant Frame& F, thread float2& a, thread float2& b, thread float& w, thread float3& col)
{
    float2 param = float2(float(i), 3.0);
    float param_1 = (float(i) * 1.37000000476837158203125) + 5.0;
    float _1021 = h11(param_1);
    float3 h = float3(h22(param), _1021);
    float D = 26.0;
    float sp = 9.0;
    float z = (fract(h.z - ((F.flow.x * sp) / D)) * D) + 0.1500000059604644775390625;
    float2 q = (h.xy - float2(0.5)) * float2(30.0, 20.0);
    float len = (((0.100000001490116119384765625 + (0.3499999940395355224609375 * F.tone.z)) + ((2.400000095367431640625 * F.hit.x) * 0.5)) + (3.0 * F.hit.w)) * gain;
    float param_2 = F.flow.w * 0.1500000059604644775390625;
    float2x2 R = rot(param_2);
    a = ((R * q) * 1.39999997615814208984375) / float2(z);
    b = ((R * q) * 1.39999997615814208984375) / float2(z + len);
    float param_3 = float(i) + 77.0;
    float _1097 = h11(param_3);
    float m = _1097;
    w = (0.02199999988079071044921875 * (0.449999988079071044921875 + ((m * m) * 1.2999999523162841796875))) / z;
    float param_4 = m;
    float param_5 = h.x;
    col = (((mix(starTint(param_4), hot(param_5, F), float3(0.300000011920928955078125)) * (0.699999988079071044921875 + ((2.400000095367431640625 * m) * m))) * smoothstep(D, D * 0.60000002384185791015625, z)) * gain) / float3(1.0 + (3.0 * length(a - b)));
}

static inline __attribute__((always_inline))
void galaxyCam(thread float3& ro, thread float3& ta, constant Frame& F)
{
    ro = float3(sin(F.flow.w * 0.25) * 2.7000000476837158203125, 1.75 + (0.5 * sin(F.flow.x * 0.100000001490116119384765625)), cos(F.flow.w * 0.25) * 2.7000000476837158203125);
    ta = float3(0.0);
}

static inline __attribute__((always_inline))
void galaxyStar(thread const int& i, constant Frame& F, thread float2& a, thread float2& b, thread float& w, thread float3& col)
{
    float2 param = float2(float(i), 1.0);
    float2 h = h22(param);
    float2 param_1 = float2(float(i), 2.0);
    float2 g = h22(param_1);
    bool gas = i < 2000;
    float r = 0.100000001490116119384765625 - ((gas ? 0.699999988079071044921875 : 0.800000011920928955078125) * log(1.0 - (h.x * 0.98199999332427978515625)));
    float th = (h.y * 6.283185482025146484375) + ((F.flow.x * 0.1599999964237213134765625) / (r + 0.119999997317790985107421875));
    float ph = (2.349999904632568359375 * log(r + 0.14000000059604644775390625)) - (F.flow.x * 0.04500000178813934326171875);
    float2 q = float2(cos(th), 0.660000026226043701171875 * sin(th)) * r;
    float param_2 = ph;
    q = rot(param_2) * q;
    float up = (((g.x + g.y) - 1.0) * (0.039999999105930328369140625 + (0.20000000298023223876953125 * exp((-r) * 5.0)))) * (gas ? 0.4000000059604644775390625 : 1.0);
    float3 param_3;
    float3 param_4;
    galaxyCam(param_3, param_4, F);
    float3 ro = param_3;
    float3 ta = param_4;
    float3 x = float3(q.x, up, q.y);
    float3 param_5 = x;
    float3 param_6 = ro;
    float3 param_7 = ta;
    float param_8 = 1.60000002384185791015625;
    float param_9 = 0.25;
    float param_10;
    float2 _1243 = proj3(param_5, param_6, param_7, param_8, param_9, param_10, F);
    float z = param_10;
    a = _1243;
    b = a;
    if (z < 0.100000001490116119384765625)
    {
        hide(a, b, w, col);
        return;
    }
    if (gas)
    {
        bool hii = g.x > 0.86000001430511474609375;
        w = (((hii ? 0.04500000178813934326171875 : 0.100000001490116119384765625) * (0.60000002384185791015625 + g.y)) * 2.599999904632568359375) / z;
        float3 _1270;
        if (hii)
        {
            _1270 = float3(0.1599999964237213134765625, 0.0199999995529651641845703125, 0.0500000007450580596923828125);
        }
        else
        {
            _1270 = mix(float3(1.2000000476837158203125, 0.699999988079071044921875, 0.3499999940395355224609375), mix(float3(0.20000000298023223876953125, 0.37999999523162841796875, 1.5), float3(0.550000011920928955078125, 0.25, 1.2999999523162841796875), float3(g.y)), float3(smoothstep(0.119999997317790985107421875, 0.75, r))) * 0.0130000002682209014892578125;
        }
        col = (_1270 * (0.699999988079071044921875 + (0.60000002384185791015625 * F.tone.x))) * (0.25 + (0.75 * smoothstep(0.100000001490116119384765625, 0.699999988079071044921875, r)));
    }
    else
    {
        w = ((0.0052000000141561031341552734375 * (0.5 + g.x)) / z) * 2.0;
        float param_11 = 0.449999988079071044921875 + (0.550000011920928955078125 * g.y);
        col = ((mix(float3(1.39999997615814208984375, 0.949999988079071044921875, 0.550000011920928955078125), starTint(param_11), float3(smoothstep(0.100000001490116119384765625, 0.699999988079071044921875, r))) * (0.070000000298023223876953125 + (0.85000002384185791015625 * pow(g.x, 14.0)))) * (0.1599999964237213134765625 + (0.839999973773956298828125 * smoothstep(0.119999997317790985107421875, 0.85000002384185791015625, r)))) * (1.0 + ((1.5 * F.clock.y) * step(0.89999997615814208984375, g.y)));
    }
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
float3 palL(thread const int& l, thread const float& t)
{
    float x = fract(t) * 3.0;
    float3 a = _286[l];
    float3 b = _309[l];
    float3 c = _332[l];
    float f = smoothstep(0.0, 1.0, fract(x));
    float3 _343;
    if (x < 1.0)
    {
        _343 = mix(a, b, float3(f));
    }
    else
    {
        float3 _355;
        if (x < 2.0)
        {
            _355 = mix(b, c, float3(f));
        }
        else
        {
            _355 = mix(c, a, float3(f));
        }
        _343 = _355;
    }
    return _343;
}

static inline __attribute__((always_inline))
void spark(thread int& i, constant Frame& F, thread float2& a, thread float2& b, thread float& w, thread float3& col)
{
    bool m = i >= 12000;
    i %= 12000;
    int s = i / 1200;
    i %= 1200;
    int param = s;
    float2 param_1;
    float param_2;
    float param_3;
    float param_4;
    shell(param, param_1, param_2, param_3, param_4, F);
    float2 o = param_1;
    float u = param_2;
    float id = param_3;
    float hue = param_4;
    if (u < 0.180000007152557373046875)
    {
        if (i > 60)
        {
            hide(a, b, w, col);
            return;
        }
        float t = (u / 0.180000007152557373046875) - (float(i) * 0.006000000052154064178466796875);
        if (t < 0.0)
        {
            hide(a, b, w, col);
            return;
        }
        float e = 1.0 - ((1.0 - t) * (1.0 - t));
        float2 param_5 = float2(float(i), float(s));
        float2 _1432 = float2(o.x + (0.01200000010430812835693359375 * sin((t * 30.0) + float(i))), mix(-0.7200000286102294921875, o.y, e)) + ((((h22(param_5) - float2(0.5)) * 0.0199999995529651641845703125) * float(i)) / float2(60.0));
        b = _1432;
        a = _1432;
        w = 0.00449999980628490447998046875;
        col = float3(1.5, 0.800000011920928955078125, 0.3499999940395355224609375) * (1.0 - (float(i) / 60.0));
    }
    else
    {
        float t_1 = (u - 0.180000007152557373046875) * 3.0;
        float2 param_6 = float2(float(i), id + (float(s) * 17.0));
        float2 h = h22(param_6);
        float2 param_7 = float2(float(i + 4000), id);
        float2 g = h22(param_7);
        float z = (h.x * 2.0) - 1.0;
        float an = h.y * 6.283185482025146484375;
        float3 d = float3(float2(cos(an), sin(an)) * sqrt(1.0 - (z * z)), z);
        float param_8 = (id * 3.099999904632568359375) + float(s);
        float _1499 = h11(param_8);
        float kind = _1499;
        if (kind < 0.25)
        {
            d = fast::normalize(float3(d.x, d.y * 0.180000007152557373046875, d.z));
        }
        float _1516;
        if (kind > 0.699999988079071044921875)
        {
            _1516 = (g.x < 0.4000000059604644775390625) ? 0.550000011920928955078125 : 1.0;
        }
        else
        {
            _1516 = 0.86000001430511474609375 + (0.2800000011920928955078125 * g.x);
        }
        float v = _1516 * 1.5499999523162841796875;
        float k = 1.89999997615814208984375;
        float t1 = fast::max((t_1 - 0.0500000007450580596923828125) - (0.0500000007450580596923828125 * t_1), 0.0);
        a = o + ((((d.xy * v) * (1.0 - exp((-k) * t_1))) / float2(k)) + float2(0.0, (-0.4199999868869781494140625) * (t_1 - ((1.0 - exp((-k) * t_1)) / k))));
        b = o + ((((d.xy * v) * (1.0 - exp((-k) * t1))) / float2(k)) + float2(0.0, (-0.4199999868869781494140625) * (t1 - ((1.0 - exp((-k) * t1)) / k))));
        w = 0.0041999998502433300018310546875 * (1.2999999523162841796875 - (0.25 * t_1));
        float life = 1.89999997615814208984375 + (0.89999997615814208984375 * g.y);
        float f = smoothstep(life, life * 0.3499999940395355224609375, t_1);
        float _1619;
        if (t_1 > (life * 0.550000011920928955078125))
        {
            float param_9 = float(i) + floor(F.clock.x * 22.0);
            float _1630 = h11(param_9);
            _1619 = 0.25 + (0.75 * step(0.5, _1630));
        }
        else
        {
            _1619 = 1.0;
        }
        f *= _1619;
        int param_10 = int(hue * 7.9899997711181640625);
        float param_11 = (g.x < 0.75) ? 0.36000001430511474609375 : 0.680000007152557373046875;
        col = (mix(float3(1.7000000476837158203125, 1.5, 1.2000000476837158203125), palL(param_10, param_11) * 1.5, float3(smoothstep(0.0, 0.3499999940395355224609375, t_1))) * f) * ((0.75 * exp((-t_1) * 0.89999997615814208984375)) + 0.2199999988079071044921875);
    }
    if (a.y < (-0.7200000286102294921875))
    {
        hide(a, b, w, col);
        return;
    }
    if (m)
    {
        a.y = (-1.440000057220458984375) - a.y;
        b.y = (-1.440000057220458984375) - b.y;
        float r = 0.02199999988079071044921875 * sin((a.y * 95.0) + (F.clock.x * 3.0));
        a.x += r;
        b.x += r;
        w *= 1.7000000476837158203125;
        col *= 0.2199999988079071044921875;
    }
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
    float3 _681 = at;
    float2 _683 = _681.xz * rot(param_1);
    at.x = _683.x;
    at.z = _683.y;
    float param_2 = -0.319999992847442626953125;
    float3 _691 = at;
    float2 _693 = _691.yz * rot(param_2);
    at.y = _693.x;
    at.z = _693.y;
    float param_3 = F.flow.w * 1.2000000476837158203125;
    float3 _703 = m;
    float2 _705 = _703.xz * rot(param_3);
    m.x = _705.x;
    m.z = _705.y;
    float param_4 = -0.319999992847442626953125;
    float3 _712 = m;
    float2 _714 = _712.yz * rot(param_4);
    m.y = _714.x;
    m.z = _714.y;
    return m;
}

static inline __attribute__((always_inline))
float3 lamp(thread const int& k)
{
    float3 _546;
    if (k == 0)
    {
        _546 = float3(-2.599999904632568359375, 1.7000000476837158203125, 2.400000095367431640625);
    }
    else
    {
        float3 _556;
        if (k == 1)
        {
            _556 = float3(2.7000000476837158203125, 1.5, 2.0);
        }
        else
        {
            _556 = select(float3(1.60000002384185791015625, 1.7999999523162841796875, -1.39999997615814208984375), float3(-2.2000000476837158203125, -1.2000000476837158203125, 2.599999904632568359375), bool3(k == 2));
        }
        _546 = _556;
    }
    return _546;
}

static inline __attribute__((always_inline))
float2 ballProj(thread const float3& x)
{
    return (x.xy * 3.2000000476837158203125) / float2(fast::max(3.2000000476837158203125 - x.z, 0.100000001490116119384765625));
}

static inline __attribute__((always_inline))
float lampLevel(thread const int& k, constant Frame& F)
{
    int param = (k * 11) + 2;
    float _615 = spec(param, F);
    return (0.449999988079071044921875 + (1.2999999523162841796875 * _615)) + (0.5 * F.hit.x);
}

static inline __attribute__((always_inline))
float3 lampCol(thread const int& k)
{
    float3 _581;
    if (k == 0)
    {
        _581 = float3(1.5, 0.119999997317790985107421875, 0.75);
    }
    else
    {
        float3 _589;
        if (k == 1)
        {
            _589 = float3(0.64999997615814208984375, 1.22200000286102294921875, 1.2999999523162841796875);
        }
        else
        {
            _589 = select(float3(1.2000000476837158203125, 1.10000002384185791015625, 1.0), float3(1.2000000476837158203125, 0.7200000286102294921875, 0.1920000016689300537109375), bool3(k == 2));
        }
        _581 = _589;
    }
    return _581;
}

static inline __attribute__((always_inline))
void facetLight(thread int& i, constant Frame& F, thread float2& a, thread float2& b, thread float& w, thread float3& col)
{
    bool beam = i >= 3872;
    i %= 3872;
    int k = i % 4;
    int j = i / 4;
    int iy = (j % 22) - 11;
    int ix = j / 22;
    float lc = ((float(iy) + 0.5) / 22.0) * 3.1415927410125732421875;
    float nn = fast::max(4.0, floor(cos(lc) * 44.0));
    if (float(ix) >= nn)
    {
        hide(a, b, w, col);
        return;
    }
    float param = float(ix) - floor(nn * 0.5);
    float param_1 = float(iy);
    float param_2 = nn;
    float3 param_3;
    float3 _2057 = facet(param, param_1, param_2, param_3, F);
    float3 at = param_3;
    float3 n = _2057;
    int param_4 = k;
    float3 lp = lamp(param_4);
    float3 x = float3(0.0, 0.119999997317790985107421875, 0.0) + (at * 0.62000000476837158203125);
    float3 I = fast::normalize(x - lp);
    bool _2077 = dot(I, at) > (-0.0500000007450580596923828125);
    bool _2085;
    if (!_2077)
    {
        _2085 = dot(I, n) > (-0.0500000007450580596923828125);
    }
    else
    {
        _2085 = _2077;
    }
    if (_2085)
    {
        hide(a, b, w, col);
        return;
    }
    float3 r = reflect(I, n);
    float3 t3 = ((sign(r) * float3(3.400000095367431640625, 2.0, 3.2000000476837158203125)) - x) / r;
    float t = fast::min(t3.x, fast::min(t3.y, t3.z));
    float3 q = x + (r * t);
    if (q.z > 2.7000000476837158203125)
    {
        hide(a, b, w, col);
        return;
    }
    float3 param_5 = q;
    a = ballProj(param_5);
    bool _2135 = length(a - float2(0.0, 0.119999997317790985107421875)) < 0.632399976253509521484375;
    bool _2141;
    if (_2135)
    {
        _2141 = q.z < 0.0;
    }
    else
    {
        _2141 = _2135;
    }
    bool behind = _2141;
    float3 _2147;
    if (t == t3.x)
    {
        _2147 = float3(1.0, 0.0, 0.0);
    }
    else
    {
        _2147 = select(float3(0.0, 0.0, 1.0), float3(0.0, 1.0, 0.0), bool3(t == t3.y));
    }
    float3 wn = _2147;
    int param_6 = k;
    float lit = (0.300000011920928955078125 + (0.699999988079071044921875 * abs(dot(r, wn)))) * lampLevel(param_6, F);
    if (beam)
    {
        float param_7 = float(j) + 0.5;
        float _2178 = h11(param_7);
        if ((_2178 > 0.12999999523162841796875) || behind)
        {
            hide(a, b, w, col);
            return;
        }
        float3 param_8 = x;
        b = ballProj(param_8);
        w = 0.007000000216066837310791015625;
        int param_9 = k;
        col = (lampCol(param_9) * lit) * 0.070000000298023223876953125;
    }
    else
    {
        if (behind)
        {
            hide(a, b, w, col);
            return;
        }
        b = a;
        w = (0.13439999520778656005859375 / (3.2000000476837158203125 - q.z)) * (0.800000011920928955078125 + ((0.25 * t) * 0.300000011920928955078125));
        int param_10 = k;
        col = (lampCol(param_10) * lit) * 0.75;
    }
}

static inline __attribute__((always_inline))
void ember(thread const int& i, constant Frame& F, thread float2& a, thread float2& b, thread float& w, thread float3& col)
{
    float f = float(i);
    float2 param = float2(float(i), 5.0);
    float2 h = h22(param);
    float life = 1.60000002384185791015625 + (1.7999999523162841796875 * h.y);
    float T = (F.clock.x / life) + h.x;
    float t = fract(T) * life;
    float2 param_1 = float2(float(i), floor(T));
    float2 g = h22(param_1);
    a = float2((((((g.x - 0.5) * F.res.x) / F.res.y) * 1.25) + (0.100000001490116119384765625 * sin((t * 3.099999904632568359375) + f))) + (((0.1599999964237213134765625 * (g.y - 0.5)) * t) * t), ((-0.60000002384185791015625) + (t * (0.550000011920928955078125 + (0.449999988079071044921875 * g.y)))) - ((0.0500000007450580596923828125 * t) * t));
    b = float2((((((g.x - 0.5) * F.res.x) / F.res.y) * 1.25) + (0.100000001490116119384765625 * sin((fast::max(t - 0.0350000001490116119384765625, 0.0) * 3.099999904632568359375) + f))) + (((0.1599999964237213134765625 * (g.y - 0.5)) * fast::max(t - 0.0350000001490116119384765625, 0.0)) * fast::max(t - 0.0350000001490116119384765625, 0.0)), ((-0.60000002384185791015625) + (fast::max(t - 0.0350000001490116119384765625, 0.0) * (0.550000011920928955078125 + (0.449999988079071044921875 * g.y)))) - ((0.0500000007450580596923828125 * fast::max(t - 0.0350000001490116119384765625, 0.0)) * fast::max(t - 0.0350000001490116119384765625, 0.0)));
    w = 0.00319999991916120052337646484375 * (0.60000002384185791015625 + h.y);
    float c = 1.0 - (t / life);
    col = (float3(3.0, (0.949999988079071044921875 * c) + 0.1500000059604644775390625, (0.25 * c) * c) * c) * ((0.3499999940395355224609375 + (1.10000002384185791015625 * F.hit.x)) + (0.5 * F.tone.z));
}

static inline __attribute__((always_inline))
float glass(thread float2& q, constant Frame& F)
{
    float h = 0.0;
    float A = 0.085000000894069671630859375;
    for (int k = 0; k < 4; k++)
    {
        float f = float(k);
        float param = 1.12999999523162841796875;
        q = ((rot(param) * q) * 1.36000001430511474609375) + float2(F.flow.x * 0.17000000178813934326171875, (-F.flow.x) * 0.12999999523162841796875);
        h += (A * sin((q.x * 1.89999997615814208984375) + (1.2999999523162841796875 * sin(((q.y * 1.39999997615814208984375) + f) + (F.flow.x * 0.2199999988079071044921875)))));
        A *= 0.60000002384185791015625;
    }
    return h;
}

static inline __attribute__((always_inline))
float2 land(thread const float2& q, thread const float& ior, constant Frame& F)
{
    float e = 0.01200000010430812835693359375;
    float2 param = q;
    float _1774 = glass(param, F);
    float c = _1774;
    float2 param_1 = q + float2(e, 0.0);
    float _1782 = glass(param_1, F);
    float2 param_2 = q + float2(0.0, e);
    float _1790 = glass(param_2, F);
    float3 n = fast::normalize(float3(c - _1782, c - _1790, e));
    float3 d = refract(float3(0.0, 0.0, -1.0), n, ior);
    return q + ((d.xy / float2(fast::max(-d.z, 0.0500000007450580596923828125))) * 1.5499999523162841796875);
}

static inline __attribute__((always_inline))
void caustic(thread int& i, thread const float2& k, constant Frame& F, thread float2& uv, thread float4& vCol, thread float4& vSeg)
{
    int l = i / 7168;
    i %= 7168;
    float2 S = float2((F.res.x / F.res.y) * 2.5, 2.5) / float2(112.0, 64.0);
    float2 g = float2(float(i % 112), float(i / 112)) - float2(56.0, 32.0);
    float t = (float(l) + 0.5) / 18.0;
    float um = mix(0.680000007152557373046875, 0.4000000059604644775390625, t);
    float ior = 1.16999995708465576171875 + ((0.104999996721744537353515625 / (um * um)) * (1.0 + (0.60000002384185791015625 * F.hit.x)));
    float2 m = (g + float2(0.5)) * S;
    float2 param = m + float2(S.x * 0.5, 0.0);
    float param_1 = ior;
    float2 param_2 = m - float2(S.x * 0.5, 0.0);
    float param_3 = ior;
    float2 X = land(param, param_1, F) - land(param_2, param_3, F);
    float2 param_4 = m + float2(0.0, S.y * 0.5);
    float param_5 = ior;
    float2 param_6 = m - float2(0.0, S.y * 0.5);
    float param_7 = ior;
    float2 Y = land(param_4, param_5, F) - land(param_6, param_7, F);
    float gain = (S.x * S.y) / fast::max(abs((X.x * Y.y) - (X.y * Y.x)), (S.x * S.y) * 0.0350000001490116119384765625);
    float2 param_8 = (g + k) * S;
    float param_9 = ior;
    uv = land(param_8, param_9, F);
    float3 s = fast::clamp(float3(1.5) - abs(float3(4.0 * t) - float3(1.0, 2.0, 3.0)), float3(0.0), float3(1.0));
    s.x += (0.449999988079071044921875 * smoothstep(0.87999999523162841796875, 1.0, t));
    vCol = float4(((s * fast::max(gain - 0.300000011920928955078125, 0.0)) * 0.034000001847743988037109375) * (1.0 + (0.800000011920928955078125 * F.hit.x)), 10000.0);
    vSeg = float4(uv.xyxy);
}

vertex points_vs_out points_vs(constant Frame& F [[buffer(0)]], texture2d<float> uPPos [[texture(4)]], texture2d<float> uPVel [[texture(5)]], sampler uPPosSmplr [[sampler(4)]], sampler uPVelSmplr [[sampler(5)]], uint gl_VertexIndex [[vertex_id]])
{
    points_vs_out out = {};
    int i = int(gl_VertexIndex) / 6;
    int c = int(gl_VertexIndex) % 6;
    float2 b = float2(0.0);
    float2 a = float2(0.0);
    float w = 0.0;
    float3 col = float3(0.0);
    if (_2561)
    {
        int param = i;
        bodies(param, F, a, b, w, col, uPPos, uPPosSmplr, uPVel, uPVelSmplr);
    }
    else
    {
        if (_2569)
        {
            int param_1 = i;
            bohm(param_1, F, a, b, w, col, uPPos, uPPosSmplr, uPVel, uPVelSmplr);
        }
        else
        {
            if (_2577)
            {
                int param_2 = i;
                float param_3 = 1.0;
                starflight(param_2, param_3, F, a, b, w, col);
            }
            else
            {
                if (_2588)
                {
                    int param_4 = i;
                    float param_5 = 0.550000011920928955078125;
                    starflight(param_4, param_5, F, a, b, w, col);
                }
                else
                {
                    if (_2597)
                    {
                        int param_6 = i;
                        galaxyStar(param_6, F, a, b, w, col);
                    }
                    else
                    {
                        if (_2605)
                        {
                            int param_7 = i;
                            spark(param_7, F, a, b, w, col);
                        }
                        else
                        {
                            if (_2613)
                            {
                                int param_8 = i;
                                facetLight(param_8, F, a, b, w, col);
                            }
                            else
                            {
                                if (_2620)
                                {
                                    int param_9 = i;
                                    ember(param_9, F, a, b, w, col);
                                }
                                else
                                {
                                    hide(a, b, w, col);
                                }
                            }
                        }
                    }
                }
            }
        }
    }
    float2 k = float2((((c == 1) || (c == 2)) || (c == 4)) ? 1.0 : (-1.0), (((c == 2) || (c == 4)) || (c == 5)) ? 1.0 : (-1.0));
    if (_2649)
    {
        int param_10 = i;
        float2 param_11 = (k * 0.5) + float2(0.5);
        caustic(param_10, param_11, F, out.uv, out.vCol, out.vSeg);
        out.gl_Position = float4(out.uv / float2(F.res.x / F.res.y, 1.0), 0.0, 1.0);
        return out;
    }
    float px = 1.39999997615814208984375 / F.res.y;
    if ((w < px) && (w > 0.0))
    {
        col *= ((w * w) / (px * px));
        w = px;
    }
    float2 d = a - b;
    float L = length(d);
    float2 _2709;
    if (L > 9.9999997473787516355514526367188e-06)
    {
        _2709 = d / float2(L);
    }
    else
    {
        _2709 = float2(1.0, 0.0);
    }
    d = _2709;
    float2 n = float2(-d.y, d.x);
    float X = w * 2.5;
    out.uv = (select(b, a, bool2(k.x > 0.0)) + ((d * k.x) * X)) + ((n * k.y) * X);
    out.vSeg = float4(a, b);
    out.vCol = float4(col, w);
    float2 q = out.uv / float2(F.res.x / F.res.y, 1.0);
    float4 _2775;
    if (w > 0.0)
    {
        _2775 = float4(q, 0.0, 1.0);
    }
    else
    {
        _2775 = float4(3.0, 3.0, 0.0, 1.0);
    }
    out.gl_Position = _2775;
    return out;
}

