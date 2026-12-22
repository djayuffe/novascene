// Generated from shaders/fullscreen.vert by tools/gen_msl.sh. Do not edit.
#include <metal_stdlib>
#include <simd/simd.h>

using namespace metal;

constant int kScene_tmp [[function_constant(0)]];
constant int kScene = is_function_constant_defined(kScene_tmp) ? kScene_tmp : 0;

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

struct fullscreen_vs_out
{
    float2 uv [[user(locn0)]];
    float4 gl_Position [[position]];
};

vertex fullscreen_vs_out fullscreen_vs(uint gl_VertexIndex [[vertex_id]])
{
    fullscreen_vs_out out = {};
    float2 q = float2(float((int(gl_VertexIndex) << 1) & 2), float(int(gl_VertexIndex) & 2));
    out.uv = q;
    out.gl_Position = float4((q * 2.0) - float2(1.0), 0.0, 1.0);
    return out;
}

