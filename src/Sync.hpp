#pragma once
#include "Common.hpp"
namespace ss {
enum class SyncEventType:uint8_t{Order,Pattern,Row,Beat,StrongBeat,Note,Kick,Snare,Hat,Bass,Melody,Section};
struct SyncEvent{SyncEventType type{}; int a{}; int b{}; double time{};};
struct TrackerSnapshot{double seconds{}; int order{},pattern{},row{},speed{6},tempo{125}; uint64_t serial{};};
struct MusicalControls{float beat{},beatPhase{},kick{},snare{},hat{},bass{},melody{},energy{},transition{},drop{}; int order{},pattern{},row{}; double seconds{};};
class SyncEngine{
public: MusicalControls update(const TrackerSnapshot&s,double dt); void trigger(SyncEventType t,float amount=1.f);
private: TrackerSnapshot prev_{}; bool first_{true}; float kick_{},snare_{},hat_{},bass_{},melody_{},drop_{}; static float decay(float v,double dt,float hz);
};
}
