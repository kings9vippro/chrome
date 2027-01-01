#include "AutoMix/ChromeAutoMixPlanner.hpp"
#include "Audio/ChromeAudioDiagnostics.hpp"
#include "Audio/ChromeCrossfeedProcessor.hpp"
#include "Audio/ChromeTransitionEnvelope.hpp"
#include "Runtime/ChromeFeatureRegistry.hpp"

#include <cassert>
#include <cmath>
#include <limits>

int main() {
    using namespace chrome::audio;

    TrackTiming outgoing{240.0, 120.0, 0.0, 220.0, 0.0, 0.6};
    TrackTiming incoming{210.0, 120.0, 0.0, 0.0, 5.1, 0.7};
    const auto plan = AutoMixPlanner::makePlan(outgoing, incoming);
    assert(plan.valid);
    assert(plan.durationSeconds >= 4.0 && plan.durationSeconds <= 12.0);
    assert(plan.outgoingStartSeconds >= 0.0);
    assert(plan.outgoingStartSeconds + plan.durationSeconds <= outgoing.durationSeconds + 1e-6);
    assert(plan.incomingStartSeconds >= 0.0);
    assert(plan.incomingStartSeconds + plan.durationSeconds <= incoming.durationSeconds + 1e-6);
    // 5.1s is between beats at 120 BPM and must advance to the 5.5s beat.
    assert(std::abs(plan.incomingStartSeconds - 5.5) < 1e-6);

    // A cue already on the beat remains unchanged; alignment must not add a
    // needless full beat of latency to an exactly aligned cue.
    TrackTiming onBeatIncoming = incoming;
    onBeatIncoming.introEndSeconds = 5.0;
    const auto onBeatPlan = AutoMixPlanner::makePlan(outgoing, onBeatIncoming);
    assert(onBeatPlan.valid);
    assert(std::abs(onBeatPlan.incomingStartSeconds - 5.0) < 1e-6);

    // Disabling beat alignment preserves the original cue for sources without
    // reliable beat metadata.
    AutoMixOptions unalignedOptions;
    unalignedOptions.alignToBeat = false;
    const auto unalignedPlan = AutoMixPlanner::makePlan(outgoing, incoming, unalignedOptions);
    assert(unalignedPlan.valid);
    assert(std::abs(unalignedPlan.incomingStartSeconds - 5.1) < 1e-6);
    assert(std::abs(unalignedPlan.outgoingStartSeconds - 220.0) < 1e-6);

    TrackTiming mismatchedTempo = incoming;
    mismatchedTempo.bpm = 150.0;
    assert(!AutoMixPlanner::makePlan(outgoing, mismatchedTempo).valid);

    TrackTiming invalid = incoming;
    invalid.durationSeconds = 0.0;
    assert(!AutoMixPlanner::makePlan(outgoing, invalid).valid);

    // A cue near the end must never produce a fade extending past the track.
    TrackTiming shortOutro = outgoing;
    shortOutro.outroStartSeconds = 239.0;
    const auto shortPlan = AutoMixPlanner::makePlan(shortOutro, incoming);
    assert(shortPlan.valid);
    assert(shortPlan.durationSeconds <= 1.0 + 1e-6);
    assert(shortPlan.outgoingStartSeconds + shortPlan.durationSeconds <= shortOutro.durationSeconds + 1e-6);

    // The incoming intro cue also limits the available transition window.
    TrackTiming shortIncoming = incoming;
    shortIncoming.durationSeconds = 8.0;
    shortIncoming.introEndSeconds = 7.0;
    const auto incomingLimited = AutoMixPlanner::makePlan(outgoing, shortIncoming);
    assert(incomingLimited.valid);
    assert(incomingLimited.durationSeconds <= 1.0 + 1e-6);
    assert(incomingLimited.incomingStartSeconds + incomingLimited.durationSeconds <= shortIncoming.durationSeconds + 1e-6);

    TrackTiming badOffset = outgoing;
    badOffset.beatOffsetSeconds = std::numeric_limits<double>::quiet_NaN();
    const auto finitePlan = AutoMixPlanner::makePlan(badOffset, incoming);
    assert(finitePlan.valid);
    assert(std::isfinite(finitePlan.outgoingStartSeconds));
    assert(std::isfinite(finitePlan.energyDelta));

    const auto linearStart = TransitionEnvelope::gains(0.0, TransitionCurve::Linear);
    const auto linearEnd = TransitionEnvelope::gains(1.0, TransitionCurve::Linear);
    assert(std::abs(linearStart.outgoing - 1.0) < 1e-9 && linearStart.incoming == 0.0);
    assert(linearEnd.outgoing == 0.0 && std::abs(linearEnd.incoming - 1.0) < 1e-9);
    const auto equalPower = TransitionEnvelope::gains(0.5, TransitionCurve::EqualPower);
    assert(std::abs(equalPower.outgoing - equalPower.incoming) < 1e-9);
    assert(std::abs(equalPower.outgoing * equalPower.outgoing + equalPower.incoming * equalPower.incoming - 1.0) < 1e-9);
    const auto smoothMid = TransitionEnvelope::gains(0.5, TransitionCurve::SmoothStep);
    assert(std::abs(smoothMid.outgoing - 0.5) < 1e-9 && std::abs(smoothMid.incoming - 0.5) < 1e-9);
    const auto clamped = TransitionEnvelope::gains(2.0, TransitionCurve::Linear);
    assert(clamped.outgoing == 0.0 && clamped.incoming == 1.0);
    const auto invalidProgress = TransitionEnvelope::gains(std::numeric_limits<double>::quiet_NaN(), TransitionCurve::Linear);
    assert(invalidProgress.outgoing == 1.0 && invalidProgress.incoming == 0.0);

    CrossfeedProcessor crossfeed;
    float unconfiguredStereo[2] = {0.25f, -0.25f};
    assert(!crossfeed.process(unconfiguredStereo, 1));
    assert(crossfeed.process(unconfiguredStereo, 0));
    assert(!crossfeed.configure(1000));
    assert(!crossfeed.configure(48000, 100, 45));
    assert(crossfeed.configure(48000));
    float stereo[512] = {};
    stereo[0] = 0.8f;
    assert(crossfeed.process(stereo, 256));
    for (float sample : stereo) assert(std::isfinite(sample));
    assert(!crossfeed.process(nullptr, 1));
    crossfeed.setEnabled(false);
    assert(crossfeed.process(stereo, 256));

    AudioDiagnostics diagnostics;
    diagnostics.record(DiagnosticEvent::PlaybackStarted);
    diagnostics.record(DiagnosticEvent::BufferUnderrun);
    diagnostics.record(DiagnosticEvent::RouteChanged);
    diagnostics.record(DiagnosticEvent::OutputLatencySample, 40.0);
    diagnostics.record(DiagnosticEvent::OutputLatencySample, 60.0);
    diagnostics.record(DiagnosticEvent::OutputLatencySample, std::numeric_limits<double>::quiet_NaN());
    diagnostics.record(DiagnosticEvent::OutputLatencySample, 10001.0);
    auto snapshot = diagnostics.snapshot();
    assert(snapshot.playbackStarts == 1);
    assert(snapshot.bufferUnderruns == 1);
    assert(snapshot.routeChanges == 1);
    assert(snapshot.latencySamples == 2);
    assert(std::abs(snapshot.averageOutputLatencyMs - 50.0) < 1e-6);
    diagnostics.reset();
    assert(diagnostics.snapshot().playbackStarts == 0);

    chrome::runtime::FeatureRegistry registry;
    assert(registry.isEnabled(chrome::runtime::Feature::GlassInterface));
    registry.setEnabled(chrome::runtime::Feature::GlassInterface, false);
    assert(!registry.isEnabled(chrome::runtime::Feature::GlassInterface));
    return 0;
}
