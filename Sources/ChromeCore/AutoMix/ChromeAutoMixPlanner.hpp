#pragma once
#include <cstdint>
namespace chrome::audio {
struct TrackTiming { double durationSeconds=0, bpm=0, beatOffsetSeconds=0, outroStartSeconds=0, introEndSeconds=0, energy=0.5; };
struct AutoMixOptions { double minimumFadeSeconds=4, maximumFadeSeconds=12, targetFadeSeconds=8, maximumTempoRatio=1.12; bool alignToBeat=true; };
struct AutoMixPlan { bool valid=false; double outgoingStartSeconds=0, incomingStartSeconds=0, durationSeconds=0, incomingTempoRatio=1, energyDelta=0; };
class AutoMixPlanner final { public: static AutoMixPlan makePlan(const TrackTiming&, const TrackTiming&, const AutoMixOptions& = {}) noexcept; };
}
