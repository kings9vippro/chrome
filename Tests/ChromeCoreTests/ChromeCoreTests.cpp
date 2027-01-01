#include "AutoMix/ChromeAutoMixPlanner.hpp"
#include "Audio/ChromeAudioDiagnostics.hpp"
#include "Runtime/ChromeFeatureRegistry.hpp"
#include <cassert>
#include <cmath>

int main() {
    using namespace chrome::audio;
    TrackTiming outgoing{240.0, 120.0, 0.0, 220.0, 0.0, 0.6};
    TrackTiming incoming{210.0, 120.0, 0.0, 0.0, 5.0, 0.7};
    const auto plan = AutoMixPlanner::makePlan(outgoing, incoming);
    assert(plan.valid);
    assert(plan.durationSeconds >= 4.0 && plan.durationSeconds <= 12.0);
    assert(plan.outgoingStartSeconds >= 0.0);
    assert(plan.outgoingStartSeconds + plan.durationSeconds <= outgoing.durationSeconds + 1e-6);
    assert(std::abs(plan.incomingStartSeconds - 5.0) < 1e-6);

    TrackTiming invalid = incoming;
    invalid.durationSeconds = 0.0;
    assert(!AutoMixPlanner::makePlan(outgoing, invalid).valid);

    AudioDiagnostics diagnostics;
    diagnostics.record(DiagnosticEvent::PlaybackStarted);
    diagnostics.record(DiagnosticEvent::BufferUnderrun);
    diagnostics.record(DiagnosticEvent::OutputLatencySample, 40.0);
    diagnostics.record(DiagnosticEvent::OutputLatencySample, 60.0);
    auto snapshot = diagnostics.snapshot();
    assert(snapshot.playbackStarts == 1);
    assert(snapshot.bufferUnderruns == 1);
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
