#pragma once

#include "ChromeAudioDiagnostics.hpp"

namespace chrome::audio {

// Starts passive AVAudioSession observation on the app's main queue.
// This monitor never touches decoded PCM or the real-time render thread.
void startAudioSessionMonitoring();

// Snapshot is intended for diagnostics/UI callers, never an audio callback.
DiagnosticSnapshot audioSessionDiagnosticSnapshot() noexcept;

} // namespace chrome::audio
