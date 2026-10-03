#pragma once
#include "Sync.hpp"
#include <SDL.h>
#include <libopenmpt/libopenmpt.h>
namespace ss {
class AudioPlayer{
public: ~AudioPlayer(); bool open(const std::filesystem::path&p); void close(); void play(bool yes); void seek(double sec); TrackerSnapshot snapshot()const; double duration()const{return duration_;} bool valid()const{return mod_!=nullptr;}
private: static void callback(void*,Uint8*,int); void render(float*out,int frames); openmpt_module*mod_{};SDL_AudioDeviceID dev_{};int rate_{48000};double duration_{};std::atomic<double>seconds_{};std::atomic<int>order_{},pattern_{},row_{},speed_{6},tempo_{125};std::atomic<uint64_t>serial_{};
};
}
