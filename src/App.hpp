#pragma once
#include "Audio.hpp"
#include "Renderer.hpp"
#include "Analyzer.hpp"
namespace ss {class App{public:int run(int argc,char**argv);private:SDL_Window*win_{};SDL_GLContext gl_{};AudioPlayer audio_;Renderer renderer_;Timeline timeline_;SyncEngine sync_;bool debug_{true},paused_{};int skipScene_{0};double flashScene_{0.0};void shutdown();void title(const MusicalControls&,const SceneState&,double fps);};}
