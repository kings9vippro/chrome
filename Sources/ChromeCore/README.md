# ChromeCore
Reusable, app-independent source modules reconstructed from observed binary interfaces and behavior. These are not binary copies of the RipChroma dylibs.

## Modules
- AutoMix: deterministic transition-plan calculation from caller-supplied duration, tempo, beat offset, intro/outro and energy metadata. Does not access private Spotify classes or initiate playback/downloads.
- Audio diagnostics: in-memory playback lifecycle, underrun, route-change, decode-failure and output-latency counters. No track identifiers or account/network data are collected.
- Feature registry: explicit runtime feature availability switches.
- Shared container: resolves a caller-supplied App Group only when the final signed app has its matching entitlement.

## Build
C++ modules require C++17 or newer. ChromeSharedContainer.m requires Foundation and the matching App Groups entitlement. No Spotify private framework is required.
