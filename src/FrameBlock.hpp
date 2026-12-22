#pragma once
// The one uniform block shared by C++, GLSL (std140) and the generated MSL.
// Must match "uniform Frame" in shaders/common.glsl member for member.
#include <cstddef>
#include <cstdint>
namespace ss {
struct Vec4 { float x{}, y{}, z{}, w{}; };
struct alignas(16) FrameBlock {
  Vec4 res, clock, hit, tone, band, show, ids, logo, flow, txt, camP, camR, camU, camF, menu, deck;
  float spec[64]{};
  float wave[128]{};
};
static_assert(sizeof(FrameBlock) == 16 * (16 + 16 + 32) && offsetof(FrameBlock, spec) == 256);
inline constexpr int kTextW = 512, kTextH = 16;   // R8UI: greetings, ticker, font, strings
inline constexpr int kHistW = 64, kHistH = 64;    // R16: spectrum history, row 0 = newest
struct FrameInput {
  FrameBlock block;
  const uint8_t* text{};      // kTextW*kTextH
  bool textDirty{};
  double dt{};                // seconds since the last frame, 0 while paused
  bool simOnly{};             // advance simulations without drawing (capture warm-up)
  const uint16_t* history{};  // kHistW*kHistH
};
}
