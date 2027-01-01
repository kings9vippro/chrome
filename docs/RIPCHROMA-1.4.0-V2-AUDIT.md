# RipChroma 1.4.0 V2 — IPA inventory and migration audit

**Status:** inventory completed; source migration is not yet possible from this IPA alone.

## Input artifact

- File: `RipChroma-1.4.0-V2.ipa`
- SHA-256: `f0977c09d9c0b30df5e5369c51721c379c7dd31edfd4ea8dca996b27fdfa09ff`
- Size: 172,572,090 bytes
- ZIP entries: 1,043
- App bundle: `com.spotify.client`
- Spotify version: `9.2.8`
- Build: `920802985`
- Minimum OS: iOS 16.1
- Mach-O architecture observed in the seven embedded dylibs: ARM64 (64-bit Mach-O); this inventory does not establish ARM64e support.

The IPA is a packaged application binary. It contains **no project source files** with extensions `.h`, `.m`, `.mm`, `.c`, `.cc`, `.cpp`, `.rs`, `.swift`, `.x` or `.xm`. Therefore it cannot be treated as the original source project or directly converted losslessly into C++/Rust.

## Embedded dynamic libraries

| Library | Size (bytes) | Initial disposition |
|---|---:|---|
| `spotifyglass.dylib` | 21,744,272 | Do not copy the binary. Reuse the independently licensed Vitrine Glass source already vendored in this repository, and implement clean-room adapters for verified UI behavior. |
| `chromabridge.dylib` | 85,416 | Hold for deeper review. Binary strings include account-related identifiers and HTTP-header API references; do not port request/authentication rewriting. |
| `semipremium.dylib` | 173,032 | Excluded. Binary strings identify ad services, premium upsells and download upsells; no premium, advertising or entitlement bypass will be migrated. |
| `SpotifyGlassAutoMix.dylib` | 116,576 | Candidate for a separately implemented, neutral transition-planning feature only after behavior and licensing are established. |
| `SpotifyGlassAutoMix26.dylib` | 84,560 | Alternate build of the transition-planner integration. Do not load both AutoMix variants simultaneously. Compatibility must be verified against the exact target runtime. |
| `SpotifyGlassAppGroups.dylib` | 68,976 | Hold for API and entitlement review. App Group access must use an explicitly authorized group and must not expose credentials or private user data. |
| `SpotifyAudioProbe.dylib` | 2,169,504 | Hold for review. The binary references audio APIs and also contains strings relating to offline-playable cache/readback and download state; only standalone diagnostics or authorized audio functionality may be considered. |

## Migration rules

1. Do not commit the IPA, Spotify executable, embedded third-party frameworks, signing certificates, provisioning assets, private keys, account data, or other secrets.
2. Do not reproduce proprietary Spotify implementation code by decompiling or copying binary internals.
3. Do not implement Premium spoofing, ad blocking/circumvention, entitlement or account-response rewriting, or offline-download bypass.
4. Prefer source-level, independently implemented UIKit/C++/Rust components with documented interfaces and tests.
5. Keep the Vitrine Glass implementation and its upstream attribution/license notices separate from any new Chrome-owned adapters.
6. Treat all runtime hooks and private APIs as unverified until the target app classes, selectors, OS behavior and device tests are available.

## What can be concluded

- The package targets Spotify 9.2.8 build 920802985 with minimum iOS 16.1.
- It embeds seven ARM64 dynamic libraries listed above.
- The IPA contains no recoverable original source project files.
- The binary inventory can guide a safe feature-by-feature rewrite, but does not establish source-level behavior, dependency completeness, or buildability.

## Remaining work before a combined IPA can be built

- Obtain the actual RipChroma source repository/archive (not only the compiled IPA), including any build scripts and license/permission information.
- Inspect the existing Vitrine source and resolve each dependency and runtime hook against the exact Spotify 9.2.8 target.
- Add a reproducible Theos/Xcode build target only after the required source files, Logos toolchain, SDK and deployment settings are known.
- Compile, sign with the user's own credentials locally, then test install/launch/UI/audio behavior on supported devices.
- Record build logs, artifact hashes and device/OS test results.

**Build status:** no IPA was built or tested as part of this inventory. The presence of a dylib in the input package is not evidence that its source has been migrated or that it is safe to redistribute.
