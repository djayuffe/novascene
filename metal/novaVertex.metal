// novaVertex.metal - fullscreen triangle vertex shader (shared by every pass).
// MSL translation of shaders/fullscreen.vert.
//
// GLSL original:
//   #version 410
//   out vec2 uv;
//   void main(){vec2 p=vec2((gl_VertexID<<1)&2,gl_VertexID&2);uv=p;gl_Position=vec4(p*2.0-1.0,0,1);}
//
// MSL changes:
//   * gl_VertexID -> uint vid [[vertex_id]] (a system value, not an attribute).
//   * gl_Position -> float4 position [[position]] (NDC).
//   * `out vec2 uv` -> a member of the vertex-output struct, interpolated to
//     the fragment. The SAME VSOut struct is used by every fragment entry
//     point (scene, post, bloom, text) - keep them in lock-step.
//
// IMPORTANT (Metal y-down): the GL shader maps p in [0,2] -> NDC [0,1]->[-1,1]
// i.e. NDC y = p.y*2-1 with p.y up = screen up. Metal's default render-target
// origin is top-left (y-down), so the fragment `uv` (interpolated from this
// vertex output) is y-DOWN by one axis relative to the GL `in vec2 uv`. The
// scene shader's main() already derives p from gl_FragCoord (not uv) for the
// 3D work, so this flip is handled in nova.metal's main (see the METAL_PORTING
// doc, "Coordinate system"). The uv here is still used by the post/bloom
// texture sampling where the backend samples with a matching (y-down) uv.

#include <metal_stdlib>
using namespace metal;

struct VSOut {
  float4 position [[position]];
  float2 uv;
};

// Shared file-scope sampler + constants (single-TU bundle: defined ONCE here,
// first file #included, so the other passes' fragment functions can use them
// without redefining them).
constexpr metal::sampler smp { metal::sampler::coord::normalized,
                               metal::sampler::filter::linear,
                               metal::sampler::address::clamp_to_edge };
constexpr float PI = 3.14159265359f;

// Fullscreen triangle from the vertex_id, identical bit-math to the GL shader:
// vid 0 -> (0,0), vid 1 -> (2,0), vid 2 -> (0,2).
VSOut novaVertex(uint vid [[vertex_id]]) {
  VSOut o;
  float2 p = float2(((vid << 1) & 2), (vid & 2));
  o.uv = p;                       // p is in {0,2}; but the 3rd corner is at NDC
                                  // +3 (off-screen), so OVER THE VISIBLE SCREEN
                                  // uv interpolates to [0,1] (uv=(NDC+1)/2).
                                  // Fragments use vs.uv DIRECTLY as the [0,1]
                                  // texture coordinate - do NOT multiply by 0.5.
  o.position = float4(p * 2.0 - 1.0, 0.0, 1.0);
  return o;
}
