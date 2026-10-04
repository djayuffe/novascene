// NovAShaders.hpp - the SHARED uniform contract between the C++ Metal backend
// (metal/MetalRenderer.cpp) and the MSL shaders (metal/nova.metal, post.metal,
// bloom.metal). Both sides compile these exact structs, so the CPU buffer
// layout and the GPU [[buffer(0)]] layout match by construction.
//
// This is the Metal counterpart of the individual-GLUniform path in
// src/Renderer.cpp. The field ORDER and types here are the source of truth; if
// you add a field, add it in the SAME place in every struct below.
//
// MSL note: the .metal files declare these same structs (they cannot #include
// this C++ header). Keep them in lock-step by hand - the mapping table in
// docs/METAL_PORTING.md records every field.
#pragma once
#include <cstdint>

namespace nova::metal {

// The scene (nova) per-frame uniform block. Mirrors the individual GL uniforms
// the GL Renderer sets in Renderer::draw() (u_.*). Float fields are the same
// 32-bit floats the GL path uploads; ints are the scene ids.
struct SceneUniforms {
  float resolution[2];     // uResolution (w, h) in pixels
  float time;              // uTime
  float beat;              // uBeat
  float beatPhase;         // uBeatPhase
  float kick;              // uKick
  float snare;             // uSnare
  float hat;               // uHat
  float bass;              // uBass
  float melody;            // uMelody
  float energy;            // uEnergy
  float drop;              // uDrop
  float mix;               // uMix (scene transition mix 0..1)
  float section;           // uSection (section pulse)
  float local;             // uLocal (in-scene progress 0..1)
  float quality;           // uQuality (resolution-scaled quality)
  float transition;        // uTransition (per-scene wipe speed)
  float stereo;            // uStereo
  float low;               // uLow
  float mid;               // uMid
  float high;              // uHigh
  float seed;              // uSeed (per-run variation)
  float pan;               // uPan (stereo-pan -1..1)
  int32_t scene;           // uScene (current chapter id)
  int32_t prevScene;       // uPrevScene
  int32_t logoValid;       // uLogoValid (0 = shader-drawn wordmark)
  float logoCount;         // uLogoCount (number of loaded cards)
  float logoAspect;        // uLogoAspect.x (w/h of the cards)
  float _pad0;             // align the 64-float spectrum to a 16-byte boundary
  float spectrum[64];      // uSpectrum (64 FFT bands, bass -> treble)
};
static_assert(sizeof(SceneUniforms) % 16 == 0, "SceneUniforms must be 16-byte aligned for Metal");

// The post pass (post.metal) per-frame uniforms. Mirrors Renderer::draw() p_.*.
struct PostUniforms {
  float resolution[2];     // uResolution
  float time;              // uTime
  float kick;              // uKick
  float snare;             // uSnare
  float energy;            // uEnergy
  float beat;              // uBeat
  float quality;           // uQuality
  float bass;              // uBass
  float _pad[3];           // pad to 16-byte boundary
};
static_assert(sizeof(PostUniforms) % 16 == 0, "PostUniforms must be 16-byte aligned");

// The bloom threshold+downsample pass (bloom.metal: novaBloomDown) uniforms.
struct DownUniforms {
  float threshold;         // uThreshold (adaptive, set per frame)
  float _pad[3];
};

// The bloom separable-blur pass (bloom.metal: novaBloomBlur) uniforms.
struct BlurUniforms {
  float texel[2];          // uTexel (1/bw, 1/bh)
  float dir;               // uDir (0 = horizontal, 1 = vertical)
  float intensity;         // uIntensity (blur width in texels)
};
static_assert(sizeof(BlurUniforms) % 16 == 0, "BlurUniforms must be 16-byte aligned");

// The isolated text pass (text.metal) uniforms.
struct TextUniforms {
  float resolution[2];     // uResolution
  float time;              // uTime
  float _pad[2];
};

// The metal::sampler settings the backend uses for the scene logo array + the
// bloom/post 2D textures. MSL takes the sampler as a [[buffer(1)]] argument
// (GLSL 4.10 bakes it into the sampler), so the backend must supply it.
// (Declared here so the C++ side documents the intent; the .metal side
// declares `constexpr metal::sampler` where it samples.)

}   // namespace nova::metal
