#pragma once
#include "Analyzer.hpp"
#include "Audio.hpp"
#include "FrameBuilder.hpp"
#include "IRenderer.hpp"
namespace ss {
struct Options{
  std::filesystem::path music,logo,capture;
  bool noLogo{},noHidpi{},noSync{},forceGL{},fullscreen{},noHud{};
  int width{1280},height{720},chapter{-1};
};
class App{
public:
  int run(int argc,char**argv);
private:
  void open(const Options&o,const std::filesystem::path&resources);
  void loop(const Options&o);
  void capture(const Options&o);
  void shutdown();
  const FrameInput& frame(const MusicalControls&c,const SceneState&s,double dt,float scale);
  SDL_Window*win_{};SDL_GLContext gl_{};
  std::unique_ptr<IRenderer>renderer_;std::unique_ptr<FrameBuilder>builder_;
  AudioPlayer audio_;Timeline timeline_;SyncEngine sync_;SmoothClock clock_;
};
}
