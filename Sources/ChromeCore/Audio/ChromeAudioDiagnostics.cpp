#include "ChromeAudioDiagnostics.hpp"
#include <cmath>
namespace chrome::audio {
void AudioDiagnostics::record(DiagnosticEvent e,double v) noexcept {
 std::lock_guard<std::mutex> lock(mutex_);
 switch(e){
 case DiagnosticEvent::PlaybackStarted: ++state_.playbackStarts; break;
 case DiagnosticEvent::PlaybackPaused: ++state_.playbackPauses; break;
 case DiagnosticEvent::BufferUnderrun: ++state_.bufferUnderruns; break;
 case DiagnosticEvent::RouteChanged: ++state_.routeChanges; break;
 case DiagnosticEvent::DecodeFailure: ++state_.decodeFailures; break;
 case DiagnosticEvent::OutputLatencySample:
  if(std::isfinite(v)&&v>=0&&v<=10000){ latencyTotalMs_+=v; ++state_.latencySamples; state_.averageOutputLatencyMs=latencyTotalMs_/static_cast<double>(state_.latencySamples); } break;
 }
}
DiagnosticSnapshot AudioDiagnostics::snapshot() const noexcept { std::lock_guard<std::mutex> lock(mutex_); return state_; }
void AudioDiagnostics::reset() noexcept { std::lock_guard<std::mutex> lock(mutex_); state_={}; latencyTotalMs_=0; }
}
