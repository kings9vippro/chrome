#include "ChromeAutoMixPlanner.hpp"

#include <algorithm>
#include <cmath>

namespace chrome::audio {
namespace {

bool positive(double value) noexcept {
    return std::isfinite(value) && value > 0.0;
}

double finiteOr(double value, double fallback) noexcept {
    return std::isfinite(value) ? value : fallback;
}

double clampFinite(double value, double lower, double upper, double fallback) noexcept {
    return std::clamp(finiteOr(value, fallback), lower, upper);
}

double nextBeat(double time, double bpm, double offset) noexcept {
    if (!positive(bpm)) return time;

    const double beatLength = 60.0 / bpm;
    const double safeOffset = finiteOr(offset, 0.0);
    const double phase = std::fmod(std::max(0.0, time - safeOffset), beatLength);
    if (!std::isfinite(phase)) return time;

    return time + (phase < 1e-6 ? 0.0 : beatLength - phase);
}

} // namespace

AutoMixPlan AutoMixPlanner::makePlan(
    const TrackTiming& outgoing,
    const TrackTiming& incoming,
    const AutoMixOptions& options
) noexcept {
    AutoMixPlan plan{};
    if (!positive(outgoing.durationSeconds) || !positive(incoming.durationSeconds)) {
        return plan;
    }

    const double minimumFade = clampFinite(options.minimumFadeSeconds, 0.5, 30.0, 4.0);
    const double maximumFade = clampFinite(options.maximumFadeSeconds, minimumFade, 30.0, 12.0);
    const double targetFade = clampFinite(options.targetFadeSeconds, minimumFade, maximumFade, 8.0);
    const double tempoLimit = clampFinite(options.maximumTempoRatio, 1.0, 2.0, 1.12);

    const double outroCue = positive(outgoing.outroStartSeconds)
        ? std::clamp(outgoing.outroStartSeconds, 0.0, outgoing.durationSeconds)
        : std::max(0.0, outgoing.durationSeconds - targetFade);
    const double introCue = std::clamp(
        finiteOr(incoming.introEndSeconds, 0.0),
        0.0,
        incoming.durationSeconds
    );

    const double outgoingAvailable = std::max(0.0, outgoing.durationSeconds - outroCue);
    const double incomingAvailable = std::max(0.0, incoming.durationSeconds - introCue);
    const double fadeDuration = std::min({targetFade, outgoingAvailable, incomingAvailable});

    // A transition shorter than half a second is not useful and can create
    // a misleading "valid" plan at the end of either track.
    if (!std::isfinite(fadeDuration) || fadeDuration < 0.5) return plan;

    double tempoRatio = 1.0;
    if (positive(outgoing.bpm) && positive(incoming.bpm)) {
        tempoRatio = incoming.bpm / outgoing.bpm;
        if (!std::isfinite(tempoRatio) ||
            tempoRatio > tempoLimit ||
            tempoRatio < 1.0 / tempoLimit) {
            return plan;
        }
    }

    double outgoingStart = outroCue;
    if (options.alignToBeat && positive(outgoing.bpm)) {
        outgoingStart = nextBeat(outgoingStart, outgoing.bpm, outgoing.beatOffsetSeconds);
        if (outgoingStart + fadeDuration > outgoing.durationSeconds) {
            outgoingStart = std::max(0.0, outgoing.durationSeconds - fadeDuration);
        }
    }

    const double outgoingEnergy = clampFinite(outgoing.energy, 0.0, 1.0, 0.5);
    const double incomingEnergy = clampFinite(incoming.energy, 0.0, 1.0, 0.5);

    plan.valid = true;
    plan.outgoingStartSeconds = outgoingStart;
    plan.incomingStartSeconds = introCue;
    plan.durationSeconds = fadeDuration;
    plan.incomingTempoRatio = tempoRatio;
    plan.energyDelta = incomingEnergy - outgoingEnergy;
    return plan;
}

} // namespace chrome::audio
