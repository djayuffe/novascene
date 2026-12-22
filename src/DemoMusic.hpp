#pragma once
// Stand-in for the module when there is none: tracker timing at speed 6 / tempo
// 125 plus a plausible beat, spectrum and scope. Pure function of time.
#include "Spectrum.hpp"
namespace ss::demo {
inline constexpr double kRow=0.12, kOrder=64*kRow;
struct Frame{TrackerSnapshot snap;AudioImpulse imp;AudioFeatures feat;};
Frame at(double t,double dt);
}
