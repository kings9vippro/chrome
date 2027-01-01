# RipChroma 1.4.0 V2 — complete available IPA audit

## Evidence and scope

- Input: `RipChroma-1.4.0-V2.ipa`
- SHA-256: `f0977c09d9c0b30df5e5369c51721c379c7dd31edfd4ea8dca996b27fdfa09ff`
- Size: 172,572,090 bytes
- ZIP entries: 1,043
- Host bundle: `com.spotify.client`
- Spotify version/build: `9.2.8 (920802985)`
- Minimum iOS: 16.1
- Seven embedded dylibs were identified as 64-bit ARM Mach-O binaries. The available inventory does not prove that any of them contains an arm64e slice.
- No original source project files (`.h/.m/.mm/.c/.cc/.cpp/.rs/.swift/.x/.xm`) were present in the IPA.

This is a static package inventory based on the supplied IPA and its metadata/strings/symbol surface. It is not a full source audit, a runtime trace, or proof of every behavior.

## Dylib-by-dylib inventory

| Dylib | Size | Observed purpose / evidence | Migration decision |
|---|---:|---|---|
| `spotifyglass.dylib` | 21,744,272 B | Large custom UI/glass implementation and graphics/shader-related surface. | Do not redistribute the compiled binary. Use the separately licensed Vitrine Glass source already present in Chrome and write clean-room adapters against verified UIKit views. |
| `chromabridge.dylib` | 85,416 B | Strings reference account-related identifiers and HTTP-header/request API surface. | Do not port request rewriting, authentication-header substitution, or token/session manipulation. A neutral public API bridge would require its own documented contract. |
| `semipremium.dylib` | 173,032 B | Strings reference advertising services, Premium upsell and download upsell. | Excluded. No Premium spoofing, ad/entitlement bypass or subscription-state manipulation. |
| `SpotifyGlassAutoMix.dylib` | 116,576 B | AutoMix planning symbols including `_SGAutoMixPlan`. | Candidate for a clean-room transition planner only. Do not assume the binary itself is source or load it alongside the alternate variant. |
| `SpotifyGlassAutoMix26.dylib` | 84,560 B | Alternate AutoMix integration; overlaps the planner symbol surface. | Treat as an alternative build, not an additive module. Do not load both. Reimplement and test one compatible planner for the target. |
| `SpotifyGlassAppGroups.dylib` | 68,976 B | App Group API usage. | Only consider a new, explicitly authorized App Group identifier and minimal non-secret shared preferences. No private group IDs, token storage or credential access. |
| `SpotifyAudioProbe.dylib` | 2,169,504 B | Audio diagnostics and audio API surface; strings also reference offline-playable cache/readback and download state. | Only standalone diagnostics that do not extract protected media, keys, tokens, or cache contents may be considered. |

Total size of the seven dylibs: **24,442,336 bytes** (individual sizes above are the authoritative inventory; do not use this rounded total for packaging).

## Feature migration matrix

| Feature area | IPA evidence | Chrome status | Safe next step |
|---|---|---|---|
| Glass UI | `spotifyglass.dylib` | Vitrine Glass sources and Chrome adapters are separate source-level implementations. | Validate hierarchy and appearance on Spotify 9.2.8. |
| AutoMix | Two alternate dylibs, shared planner symbol | C++ planner exists in Chrome; not a source-identical conversion. | Unit-test planning logic and keep one adapter. |
| Account/network bridge | `chromabridge.dylib` | Not migrated. | No auth/header rewriting. Preserve Spotify's native login. |
| Premium/ads | `semipremium.dylib` | Excluded. | No bypass. |
| App Groups | `SpotifyGlassAppGroups.dylib` | Not migrated as a Spotify-private group integration. | Use only a group identifier the developer owns and is entitled to use. |
| Audio probe | `SpotifyAudioProbe.dylib` | Chrome has generic audio diagnostics; not the same binary/source. | Keep diagnostics aggregate and avoid private media/cache data. |
| Protected offline cache/export | Strings in probe and separate Vitrine Pixie source | Not migrated. | Use Spotify's native offline-download feature only. |

## ARM64 and ARM64e

The Chrome Theos target declares:

```make
ARCHS = arm64 arm64e
TARGET = iphone:clang:latest:16.1
```

This is a build configuration, not proof of a successful fat binary. The supplied RipChroma IPA inventory only established ARM64 for the seven dylibs; it did not establish arm64e support. Verify each output Mach-O with `lipo -info` and test on a real arm64e device before making compatibility claims.

## Why the full Pixie NativeDownloads module is not copied into Chrome

The Vitrine NativeDownloads tree at revision `18b0f82b35febab571b759fdc3b224884b145772` contains 363 files: 149 Objective-C implementation files, 113 headers, 14 C files, 2 Swift files, 54 Python tools, 14 JSON files, tests, fixtures and documentation.

The upstream README explicitly describes:
- native Spotify download transport and manual/artist/playlist download jobs;
- offline-device and quota/license checks;
- a downloaded-track library;
- export of tracks from Spotify's offline cache to ordinary audio files.

The source also includes key observation, key-vault/cache mapping, AES media decoding, native offline flag/configuration hooks, and research dump paths. Those components can extract/decrypt protected Spotify media and circumvent the app's offline access controls. They are not safe to transplant or compile into Chrome. The full upstream tree is not a neutral UI-only download manager.

The safe boundary is the existing Spotify-native download functionality, plus independent UI/status/queue code only if it can observe supported public/native state without obtaining protected keys, changing entitlement decisions, exporting protected cache data, or spoofing download state. The current Chrome repo does **not** claim a replacement downloader or a complete Vitrine Pixie port.

## Build and provenance

- RipChroma binary inventory: original audit retained at `docs/RIPCHROMA-1.4.0-V2-AUDIT.md`.
- Vitrine source revision reviewed: `18b0f82b35febab571b759fdc3b224884b145772`.
- Vitrine source license: GPL-3.0; preserve the upstream license and notices when redistributing permitted source.
- No RipChroma binary is copied into Chrome.
- No source-identical C++/Rust reconstruction is claimed.
- The active Theos rootless arm64/arm64e package build passed in GitHub Actions run 53139912127 for commit b62b948e5e9dcb5a1b0a04f3df144c3a8a4f396bb015ab63a23ac7519526c080. The manual IPA workflow, installation and Spotify 9.2.8 runtime test remain unverified.
