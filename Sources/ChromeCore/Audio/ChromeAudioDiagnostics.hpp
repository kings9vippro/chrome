#pragma once
#include <cstdint>
#include <mutex>
namespace chrome::audio {
enum class DiagnosticEvent : std::uint8_t { PlaybackStarted, PlaybackPaused, BufferUnderrun, RouteChanged, OutputLatencySample, DecodeFailure };
struct DiagnosticSnapshot { std::uint64_t playbackStarts=0, playbackPauses=0, bufferUnderruns=0, routeChanges=0, decodeFailures=0, latencySamples=0; double averageOutputLatencyMs=0; };
class AudioDiagnostics final {
public: void record(DiagnosticEvent,double value=0) noexcept; DiagnosticSnapshot snapshot() const noexcept; void reset() noexcept;
private: mutable std::mutex mutex_; DiagnosticSnapshot state_{}; double latencyTotalMs_=0;
};
}
