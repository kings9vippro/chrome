# RipChroma Binary Inventory and Safe Migration Plan

**Audit date:** 2027-01-01  
**Input archive:** `ripchroma.zip`  
**Archive SHA-256:** `6b1f45c3e6d253ad39fce6da07828b887d4be6984b9c7de5dc0db13a9c20d0bf`  
**App metadata:** Spotify `com.spotify.client`, version `9.2.8`, build `920802985`, minimum app OS `iOS 16.1`.

## Executive result

The archive is a packaged iOS application bundle, not a source repository. It contains seven ARM64 Mach-O dylibs, but no Objective-C, Objective-C++, Swift, C/C++, Rust source tree, Xcode project, or package/build manifest for these modules. Exported symbols and strings are useful for inventory and planning; they are not sufficient to recreate original source faithfully.

**No original dylib, app binary, certificate, provisioning profile, private key, or credential-bearing bundle is copied into this repository.** This document records static metadata only.

## Module inventory

| Module | Size | Minimum OS in Mach-O | Initial assessment |
|---|---:|---:|---|
| `spotifyglass.dylib` | 21,744,272 B | iOS 16.0 | Glass UI implementation candidate. Swift symbols expose a `SGRStageGlass` type and operations such as show/hide, frame, dress and placement. Rebuild the visual system as independent source using Vitrine's existing UI architecture; do not transplant the binary. |
| `SpotifyGlassAutoMix.dylib` | 116,576 B | iOS 26.0 | AutoMix planner candidate. Exposes `SGAutoMixPlan` and `SGAutoMixPlannerMissing`. Needs a clean-room implementation and behavioral tests before integration. |
| `SpotifyGlassAutoMix26.dylib` | 84,560 B | iOS 26.0 | Second AutoMix build with the same exported planner entry points. Treat as a likely platform/version variant, not a separate feature. Do not load both. |
| `SpotifyAudioProbe.dylib` | 2,169,504 B | iOS 16.0 | Mixed audio/diagnostic instrumentation. Exports Audio Unit functions and SAP observation/diagnostic functions. Strings also indicate offline-download and lyrics-related observation. Only independent diagnostics or authorized audio observation may be considered; no offline-download entitlement bypass, protected media extraction, or account-response rewriting. |
| `SpotifyGlassAppGroups.dylib` | 68,976 B | iOS 16.0 | App Group-related module. No useful public export surface was identified in the initial symbol pass. Requires source/API documentation or further authorized behavior specification before a rewrite can be designed. |
| `chromabridge.dylib` | 85,416 B | iOS 16.0 | Runtime bridge with executable-memory/GOT patching and text-rewrite indicators. Do not port generic app-integrity or entitlement bypass hooks. Reimplement only independently specified, non-invasive integration interfaces if needed. |
| `semipremium.dylib` | 173,032 B | iOS 16.0 | Contains Premium-state forcing and ad-block related indicators. Excluded from migration: no Premium spoofing, ad circumvention, upsell suppression, or paid-feature unlocking. |

All seven binaries were identified as **Mach-O 64-bit ARM64**. No ARM64e slice was identified in this archive. The two AutoMix modules declare iOS 26.0 as their minimum OS, so they cannot be assumed compatible with the app's iOS 16.1 deployment target or older supported devices.

## Duplicate and integration decisions

1. **AutoMix:** the two variants export the same planner entry points. Consolidate the feature behind one source-level interface and choose an implementation at build/runtime only after the target OS/API requirements are established. Do not bundle both dylibs.
2. **Glass UI:** treat `spotifyglass.dylib` as the visual reference only. Compare its Glass surface responsibilities with Vitrine before adding new UI; reuse Vitrine components where equivalent behavior already exists.
3. **Audio observation:** keep diagnostic observation separate from playback, downloads, account state, and protected media. Define a narrow documented interface and test it independently.
4. **App Groups:** defer implementation until the shared-container schema, ownership, lifecycle, and synchronization contract are known.
5. **Bridge and Premium modules:** exclude unsafe patching and paid-access circumvention from the migration.

## Build and validation gates

- Keep the iOS deployment target explicit per feature. Do not lower a module's minimum OS merely to make it appear compatible.
- Use Objective-C++ for UIKit/Objective-C integration and C++ for portable algorithms. Use Rust only where a stable FFI boundary and an actual Rust toolchain are available.
- Add unit tests for planner inputs, invalid values, deterministic output, and boundary cases before connecting AutoMix to UI.
- Add visual tests for light/dark appearance, Dynamic Type, safe areas, rotation, and low-memory devices before shipping Glass UI.
- Validate all supported architectures and dependencies in an Xcode/iOS toolchain. This environment does not provide `xcodebuild`; therefore no iOS build, simulator, or device test is claimed.
- Do not merge a release branch or label the port stable until the required build and device tests pass.

## Archive hygiene

The input bundle contains certificate-like `.p12` and `.p7b` files, plus app configuration. These are intentionally omitted. Do not commit them, extracted app resources, original dylibs, signing material, tokens, or user/account data.

## Reproducibility

The archive hash above identifies the exact input inspected. The module sizes, Mach-O platform load commands, exported symbol names, and selected strings were inspected locally with ZIP/plist and Mach-O tooling. This is a static inventory, not source recovery, runtime tracing, or proof of compatibility.


## Vitrine overlap check

The current Vitrine `main` already contains a maintained Glass implementation and a dedicated harness:

- `tweak/Sources/Redesigned/Kit/SGRGlass.m` and `SGRGlass.h`: control-level glass surfaces, including circles, capsules, rounded shapes, grouped pills, floating cards, and title capsules.
- `tweak/Sources/Redesigned/Kit/SGRTokens.m`: shared dimensions, spacing, glass film, typography, and appearance tokens.
- `tweak/Sources/Core/SGLegacyGlass.m`: legacy glass implementation and availability handling for pre-iOS-26 systems.
- `harness/glass/README.md` and `harness/glass/main.m`: simulator harness for glass layering and Reduce Transparency behavior.

**Decision:** do not port or duplicate the Glass UI binary as a separate C++/Rust renderer. The first integration path should reuse Vitrine's existing Objective-C implementation and tokens, then adapt the required screens to Chrome. This is the strongest way to avoid duplicate Glass stacks and preserve UIKit behavior. The harness itself notes that simulator rendering cannot validate the real iOS 26 refraction artifact; physical-device validation is still required.

The Vitrine Glass implementation is Objective-C/UIKit code. A wholesale C++/Rust rewrite would add FFI and lifecycle complexity without a demonstrated benefit. Keep UI and UIKit lifecycle in Objective-C/Objective-C++; reserve C++/Rust for portable algorithms with a clearly testable boundary.
