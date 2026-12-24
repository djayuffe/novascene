#pragma once
#include "Audio.hpp"
#include "FrameBuilder.hpp"
#include "IRenderer.hpp"
namespace ss {
struct Options{
  std::vector<std::filesystem::path> music;std::filesystem::path logo,capture;std::string scroll;int frames=150;
  bool noLogo{},noHidpi{},noSync{},forceGL{},fullscreen{},noHud{},noMix{},list{};
  int width{1280},height{720},chapter{-1},track{-1};
};
class App{
public:
  int run(int argc,char**argv);
private:
  void open(const Options&o,const std::filesystem::path&resources);
  void loop(const Options&o);
  void capture(const Options&o);
  void shutdown();
  void key(const SDL_KeyboardEvent&e);
  void pick(int track,Mixer::Mode mode);
  void ui(double dt);
  const FrameInput& frame(const MusicalControls&c,const SceneState&s,double dt,float scale);
  SDL_Window*win_{};SDL_GLContext gl_{};
  std::unique_ptr<IRenderer>renderer_;std::unique_ptr<FrameBuilder>builder_;
  Library library_;AudioPlayer audio_;Director director_;SyncEngine sync_;SmoothClock clock_;
  bool quit_{},paused_{},info_{},menu_{},autoMix_{true};int cursor_{},shownTrack_{-1};float menuOpen_{},flash_{};double nowUntil_{},time_{},statusAt_{};Ui ui_;
};
}
