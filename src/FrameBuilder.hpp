#pragma once
// Turns musical state into the per-frame uniform block. Everything that is the
// same for all pixels (camera basis, integrated phases, text) is computed here
// once instead of once per pixel in the shader.
#include "FrameBlock.hpp"
#include "Timeline.hpp"
namespace ss {
struct Ui {                                       // what the HUD shows about the music
  float open{}, nowShown{}; int selected{}, lines{};
  std::array<std::string, 12> line; std::string now, help, status;
  float bpmA{}, bpmB{}, fade{}; int state{};
};
class FrameBuilder {
public:
  explicit FrameBuilder(float seed);
  // sceneW/H = scene target, outW/H = drawable. dt = 0 while paused.
  const FrameInput& build(const MusicalControls& c, const SceneState& s, double dt, int sceneW, int sceneH, int outW, int outH, float quality);
  void setLogo(int cards, float aspect) { cards_ = cards; aspect_ = aspect; }
  void setScroll(std::string text);                           // every scroller shows this
  void setHud(bool on) { hud_ = on; }
  void setUi(const Ui& u);
  bool hud() const { return hud_; }
private:
  void writeText(int scene);
  void slot(int x, int y, int cells, const std::string& s);   // text plus its length in the last cell
  Ui ui_; bool uiDirty_{};
  FrameInput in_; float seed_; bool hud_{true}; int cards_{0}; float aspect_{16.f / 9.f};
  double energy_{}, bass_{}, kick_{}, spin_{}, histAcc_{}; float eSmooth_{}; int textScene_{-1};
  int scrollLen_{}, beats_{}; float lastPhase_{};
  uint8_t text_[kTextW * kTextH]{}; uint16_t hist_[kHistW * kHistH]{};
};
// Follows the audio clock without its 10 ms callback steps, so motion does not judder.
class SmoothClock {
public:
  double update(double audioSeconds, double dt);
private:
  double t_{-1.0};
};
// Lowers scene resolution when frames run long and raises it carefully again.
class ResolutionGovernor {
public:
  explicit ResolutionGovernor(double target = 1.0 / 60.0) : target_(target) {}
  float update(double frameSeconds);
  float scale() const { return scale_; }
private:
  double target_, avg_{0}; float scale_{1.f}; int frames_{0}, good_{0}, wait_{180};
};
}
