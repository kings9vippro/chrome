#import <TargetConditionals.h>
#import <Foundation/Foundation.h>

#include <cmath>
#include "ChromeAudioSessionMonitor.hpp"

#if TARGET_OS_IOS
#import <AVFAudio/AVAudioSession.h>
#endif

namespace chrome::audio {
namespace {
AudioDiagnostics gAudioSessionDiagnostics;
}

void startAudioSessionMonitoring() {
#if TARGET_OS_IOS
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        NSNotificationCenter *center = NSNotificationCenter.defaultCenter;
        [center addObserverForName:AVAudioSessionRouteChangeNotification
                            object:nil
                             queue:NSOperationQueue.mainQueue
                        usingBlock:^(NSNotification *notification) {
            gAudioSessionDiagnostics.record(DiagnosticEvent::RouteChanged);
            const double latencyMs = AVAudioSession.sharedInstance.outputLatency * 1000.0;
            if (std::isfinite(latencyMs) && latencyMs >= 0.0) {
                gAudioSessionDiagnostics.record(DiagnosticEvent::OutputLatencySample, latencyMs);
            }
        }];

        [center addObserverForName:AVAudioSessionMediaServicesWereResetNotification
                            object:nil
                             queue:NSOperationQueue.mainQueue
                        usingBlock:^(NSNotification *notification) {
            // A media-services reset invalidates the current route assumptions.
            // Record it as a route/runtime reset, but do not claim playback resumed.
            gAudioSessionDiagnostics.record(DiagnosticEvent::RouteChanged);
        }];
    });
#endif
}

DiagnosticSnapshot audioSessionDiagnosticSnapshot() noexcept {
    return gAudioSessionDiagnostics.snapshot();
}

} // namespace chrome::audio
