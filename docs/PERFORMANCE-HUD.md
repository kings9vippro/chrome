# Performance HUD removal — verified source audit

## User-visible defect

The supplied screenshot shows a top-right overlay containing:
- Apple A12 GPU and display resolution
- Composited scale and refresh rate
- FPS, Pre-render, GPU and memory counters
- A live graph

The user explicitly requests that this overlay never appear when CHROME launches.

## Source audit result

The latest reviewed Vitrine source revision is `18b0f82b35febab571b759fdc3b224884b145772`.

The Vitrine source tree has a `tweak/Sources/Diagnostics` module, but the inspected files describe FLEX-only view-tree inspection and an on-device loopback test driver. They do not implement the GPU/FPS/Pre-render graph shown in the screenshot. The tree search did not identify a matching GPU HUD or FPS overlay implementation in Vitrine.

Therefore it would be unsafe to delete Vitrine's Diagnostics module: that would remove useful test tooling without proving it removes the screenshot overlay.

## Required removal procedure

1. Inspect the exact IPA's `Payload/*.app/Info.plist`, `Frameworks/`, `PlugIns/`, embedded dylibs and launch configuration.
2. Enumerate injected dynamic libraries and identify which one creates the GPU HUD.
3. Search its symbols, strings and initialization paths for the HUD renderer and display-link/timer setup.
4. Remove or disable only that HUD module at its owning source/configuration point.
5. Verify the release build has no FLEX/debug HUD, no performance graph, and no diagnostic overlay window.
6. Confirm status bar, home indicator, Mini Player and normal touch routing remain unaffected.

Do not blindly remove every diagnostic library. Keep crash reporting and opt-in diagnostics that do not draw on screen.

## Acceptance tests

- Cold launch: no GPU, CPU, FPS, Pre-render, memory or graph overlay.
- Background/foreground: overlay remains absent.
- Player, playlist, search, profile and settings: no overlay.
- iOS 18 and iOS 26: no overlay.
- Release build: no debug HUD or FLEX tree server.
- Performance: no always-running display link or high-frequency sampling loop for a hidden HUD.

## Current status

**Identified visually; source owner not yet identified.** The supplied Gofile page was previously identified as a Spotify 9.2.8 base IPA, not a RipChroma build. The exact archive contents and embedded tweak list have not yet been inspected in this environment. No claim is made that the HUD has already been removed.
