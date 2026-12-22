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
constant int _724 = (kScene & 15);
constant bool _727 = (kScene >= 16);

constant spvUnsafeArray<float3, 8> _288 = spvUnsafeArray<float3, 8>({ float3(0.100000001490116119384765625, 0.0199999995529651641845703125, 0.3499999940395355224609375), float3(0.00999999977648258209228515625, 0.0500000007450580596923828125, 0.2199999988079071044921875), float3(0.180000007152557373046875, 0.00999999977648258209228515625, 0.0199999995529651641845703125), float3(0.0199999995529651641845703125, 0.100000001490116119384765625, 0.20000000298023223876953125), float3(0.119999997317790985107421875, 0.0199999995529651641845703125, 0.2800000011920928955078125), float3(0.00999999977648258209228515625, 0.100000001490116119384765625, 0.119999997317790985107421875), float3(0.100000001490116119384765625, 0.02999999932944774627685546875, 0.14000000059604644775390625), float3(0.02999999932944774627685546875, 0.039999999105930328369140625, 0.1599999964237213134765625) });
constant spvUnsafeArray<float3, 8> _311 = spvUnsafeArray<float3, 8>({ float3(1.0, 0.07999999821186065673828125, 0.5), float3(0.039999999105930328369140625, 0.4000000059604644775390625, 1.0), float3(1.0, 0.14000000059604644775390625, 0.0199999995529651641845703125), float3(0.039999999105930328369140625, 0.89999997615814208984375, 0.519999980926513671875), float3(0.519999980926513671875, 0.119999997317790985107421875, 1.0), float3(0.449999988079071044921875, 1.0, 0.100000001490116119384765625), float3(1.0, 0.2800000011920928955078125, 0.4000000059604644775390625), float3(0.949999988079071044921875, 0.20000000298023223876953125, 0.800000011920928955078125) });
constant spvUnsafeArray<float3, 8> _334 = spvUnsafeArray<float3, 8>({ float3(1.0, 0.60000002384185791015625, 0.1599999964237213134765625), float3(0.5, 0.939999997615814208984375, 1.0), float3(1.0, 0.7200000286102294921875, 0.2199999988079071044921875), float3(0.4199999868869781494140625, 0.3400000035762786865234375, 1.0), float3(1.0, 0.699999988079071044921875, 0.2800000011920928955078125), float3(0.0, 0.7200000286102294921875, 0.87999999523162841796875), float3(0.5, 0.7799999713897705078125, 1.0), float3(0.1500000059604644775390625, 0.800000011920928955078125, 1.0) });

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
    float _130 = spec(param, F);
    int param_1 = i + 1;
    float _135 = spec(param_1, F);
    return mix(_130, _135, fract(x));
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
    float3 a = _288[l];
    float3 b = _311[l];
    float3 c = _334[l];
    float f = smoothstep(0.0, 1.0, fract(x));
    float3 _346;
    if (x < 1.0)
    {
        _346 = mix(a, b, float3(f));
    }
    else
    {
        float3 _357;
        if (x < 2.0)
        {
            _357 = mix(b, c, float3(f));
        }
        else
        {
            _357 = mix(c, a, float3(f));
        }
        _346 = _357;
    }
    return _346;
}

static inline __attribute__((always_inline))
float2 h22(thread const float2& p)
{
    float3 q = fract(p.xyx * float3(0.103100001811981201171875, 0.10300000011920928955078125, 0.097300000488758087158203125));
    q += float3(dot(q, q.yzx + float3(33.3300018310546875)));
    return fract((q.xx + q.yz) * q.zy);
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
    float3 _680;
    if (h.z < 0.180000007152557373046875)
    {
        _680 = float3(mix(-cos(t_1 * 2.2000000476837158203125), cos(t_1 * 2.2000000476837158203125), h.y) * 0.550000011920928955078125, t_1 * 0.4199999868869781494140625, mix(-sin(t_1 * 2.2000000476837158203125), sin(t_1 * 2.2000000476837158203125), h.y) * 0.550000011920928955078125);
    }
    else
    {
        _680 = float3(cos(b_2) * 0.550000011920928955078125, t_1 * 0.4199999868869781494140625, sin(b_2) * 0.550000011920928955078125);
    }
    return _680;
}

static inline __attribute__((always_inline))
float2x2 rot(thread const float& a)
{
    float c = cos(a);
    float s = sin(a);
    return float2x2(float2(c, -s), float2(s, c));
}

fragment sim_fs_out sim_fs(sim_fs_in in [[stage_in]], constant Frame& F [[buffer(0)]], texture2d<float> uS0 [[texture(2)]], texture2d<float> uS1 [[texture(3)]], sampler uS0Smplr [[sampler(2)]], sampler uS1Smplr [[sampler(3)]], float4 gl_FragCoord [[position]])
{
    sim_fs_out out = {};
    int pass = _724;
    bool fire = _727;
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
                float _951 = spec(param_27, F);
                v += (((dir * 0.01666666753590106964111328125) * blob(param_25, param_26)) * (9.0 + (16.0 * _951)));
            }
            float2 param_28 = p;
            float param_29 = 0.449999988079071044921875;
            v += (((((p * 0.01666666753590106964111328125) / float2(length(p) + 0.119999997317790985107421875)) * blob(param_28, param_29)) * 8.0) * F.hit.x);
            v *= 0.99849998950958251953125;
        }
        float2 b = smoothstep(float2(0.0), e * 3.0, in.uv) * smoothstep(float2(0.0), e * 3.0, float2(1.0) - in.uv);
        v *= float2(b.x, b.y);
        float2 _1005 = fast::clamp(v, float2(-6.0), float2(6.0));
        o.x = _1005.x;
        o.y = _1005.y;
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
                    float2 _1166 = S0(param_40, uS0, uS0Smplr).xy - (float2(S1(param_41, uS1, uS1Smplr).x - S1(param_42, uS1, uS1Smplr).x, S1(param_43, uS1, uS1Smplr).x - S1(param_44, uS1, uS1Smplr).x) / float2(2.0 * h));
                    o.x = _1166.x;
                    o.y = _1166.y;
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
                            float _1279 = specAt(param_52, F);
                            float fuel = smoothstep(0.36000001430511474609375, 0.75, (((_noise(param_50) * 0.64999997615814208984375) + (_noise(param_51) * 0.3499999940395355224609375)) + (0.300000011920928955078125 * _1279)) + (0.2199999988079071044921875 * F.hit.x));
                            T = fast::max(T, (base * fuel) * (1.0499999523162841796875 + (0.449999988079071044921875 * F.hit.x)));
                            o = float4(T, S, 0.0, 1.0);
                        }
                        else
                        {
                            float4 _1303 = d_1;
                            float3 _1305 = _1303.xyz * 0.99500000476837158203125;
                            d_1.x = _1305.x;
                            d_1.y = _1305.y;
                            d_1.z = _1305.z;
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
                                float _1362 = spec(param_61, F);
                                float4 _1366 = d_1;
                                float3 _1368 = _1366.xyz + (((k * 0.01666666753590106964111328125) * blob(param_59, param_60)) * (6.0 + (9.0 * _1362)));
                                d_1.x = _1368.x;
                                d_1.y = _1368.y;
                                d_1.z = _1368.z;
                            }
                            int param_62 = 16;
                            int param_63 = look(param_62, F);
                            float param_64 = 0.62000000476837158203125;
                            float2 param_65 = p;
                            float param_66 = 0.1599999964237213134765625;
                            float4 _1397 = d_1;
                            float3 _1399 = _1397.xyz + (((((palL(param_63, param_64) * 0.01666666753590106964111328125) * blob(param_65, param_66)) * 3.5) * F.hit.x) * F.hit.x);
                            d_1.x = _1399.x;
                            d_1.y = _1399.y;
                            d_1.z = _1399.z;
                            float3 _1409 = fast::min(d_1.xyz, float3(6.0));
                            o.x = _1409.x;
                            o.y = _1409.y;
                            o.z = _1409.z;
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
                            float2 _1661 = float2(fast::clamp(n, -2.0, 2.0), c_3.x) * k2;
                            o.x = _1661.x;
                            o.y = _1661.y;
                        }
                        else
                        {
                            int2 id = int2(gl_FragCoord.xy);
                            float4 x = uS0.read(uint2(id), 0);
                            float4 v_2 = uS1.read(uint2(id), 0);
                            float2 q = float2(id);
                            float2 param_83 = q + float2(0.5);
                            float2 param_84 = (q * 1.7000000476837158203125) + float2(91.0);
                            float4 r = float4(h22(param_83), h22(param_84));
                            if (pass == 6)
                            {
                                if (x.w < 0.5)
                                {
                                    o = float4(0.0, 0.0, 0.0, 1.0);
                                }
                                else
                                {
                                    float k_2 = F.clock.x / 7.0;
                                    int s_1 = int(floor(k_2)) % 5;
                                    float hold = smoothstep(0.0, 0.25, fract(k_2));
                                    int param_85 = s_1;
                                    float4 param_86 = r;
                                    float3 t = shape(param_85, param_86);
                                    float param_87 = F.flow.w * 0.3499999940395355224609375;
                                    float3 _1742 = t;
                                    float2 _1744 = rot(param_87) * _1742.xz;
                                    t.x = _1744.x;
                                    t.z = _1744.y;
                                    float3 f = (t - x.xyz) * (2.0 + ((9.0 * hold) * (0.60000002384185791015625 + (0.800000011920928955078125 * r.w))));
                                    float3 w_1 = (x.xyz * 2.099999904632568359375) + float3(F.clock.x * 0.3499999940395355224609375);
                                    f += (float3(sin(w_1.z) + cos(w_1.y), sin(w_1.x) + cos(w_1.z), sin(w_1.y) + cos(w_1.x)) * (1.89999997615814208984375 - (1.2000000476837158203125 * hold)));
                                    float R = length(x.xyz) + 0.0500000007450580596923828125;
                                    f += (((x.xyz / float3(R)) * F.hit.x) * (6.0 + ((26.0 * r.z) * r.z)));
                                    float4 _1827 = v_2;
                                    float3 _1833 = (_1827.xyz + (f * 0.01666666753590106964111328125)) * 0.965605437755584716796875;
                                    v_2.x = _1833.x;
                                    v_2.y = _1833.y;
                                    v_2.z = _1833.z;
                                    o = float4(fast::clamp(v_2.xyz, float3(-9.0), float3(9.0)), 1.0);
                                }
                            }
                            else
                            {
                                if (x.w < 0.5)
                                {
                                    int param_88 = 0;
                                    float4 param_89 = r;
                                    float3 d_2 = shape(param_88, param_89);
                                    o = float4(d_2 * (1.5 + (1.5 * r.w)), 1.0);
                                }
                                else
                                {
                                    o = float4(fast::clamp(x.xyz + (v_2.xyz * 0.01666666753590106964111328125), float3(-6.0), float3(6.0)), 1.0);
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

