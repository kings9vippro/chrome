# Feature migration: hand-drawn navigation, playlists, offline and binary audit

Date: 2027-01-01

## Hand-drawn tab icons

Chrome now draws its four navigation glyphs from its own 28×28 vector paths in:
- `theos/ChromeTabGlyphView.h`
- `theos/ChromeTabGlyphView.m`

The four original designs are Home (roof/door), Search (lens/handle), Library (three books/spines), and Create (sheet/pen/spark). They are not SF Symbols, emoji, or bitmap icons. Selection changes stroke weight and tint, staggers a short vector stroke reveal, and uses a spring scale response. Reduce Motion disables the spring and stroke animation. The source image is not regenerated on every frame; Core Animation animates retained shape layers.

`theos/Tweak.xm` keeps Spotify's four original tab items/controllers and labels them in the requested order. It replaces the tab images with transparent placeholders and overlays the four custom vector views. This is a presentation adapter only; the existing underlying Spotify destinations are preserved.

## Add songs to playlist — Vitrine findings

The pinned Vitrine source revision is:
- Repository: https://github.com/kings9vippro/vitrine
- Revision: `18b0f82b35febab571b759fdc3b224884b145772`
- License: GPL-3.0.

Vitrine's `tweak/Sources/Redesigned/Playlist/PlaylistAddSongs.x` is a **visual glass treatment** for Spotify's existing `PlaylistCuration.AddButton` row and the Blend `Components.UI.AddMediaRow`. It does not implement a separate playlist mutation engine. `PlaylistAddSearch.x` styles the existing Assisted Curation search sheet. Spotify itself owns the add-song selection and playlist mutation.

Chrome's `theos/ChromePlaylistAddSongs.x` is a small, separately authored visual adapter for the same observed accessibility identifiers. It adds a blur/glass surface to the native Add songs tile and search bar, while leaving the original touch targets and Spotify's native add-to-playlist flow intact. It does not synthesize requests or guess private mutation selectors.

**Runtime boundary:** those identifiers/class trees were documented by Vitrine against its supported Spotify builds. Their presence and layout on Spotify 9.2.8 must be confirmed on-device. If the identifiers are absent, the adapter safely does nothing. No successful 9.2.8 test is claimed.

## Offline listening

Vitrine's Pixie NativeDownloads is not merely a custom download button. Its own documentation says it:
- changes Spotify server answers related to whether an account may download;
- drives Spotify's native offline download/cache machinery;
- reads Spotify's offline cache and exports downloaded tracks to ordinary audio files.

The relevant source is under Vitrine `vendor/vitrine-pixie/NativeDownloads`, including `README.md`, `docs/CONTRACTS.md`, `src/Spotify`, `src/Downloads`, and `src/Export`.

Chrome does **not** import or reimplement entitlement rewriting, Spotify cache decryption/readback, or export of protected offline media. Those behaviours can bypass account restrictions and DRM. The supported offline path remains Spotify's own download controls and official offline mode for an eligible account. Chrome's playlist styling deliberately preserves the native Spotify Download button and native state.

## RipChroma dylib migration

Input audit: `docs/RIPCHROMA-1.4.0-V2-AUDIT.md`.

The supplied RipChroma IPA contains seven compiled ARM64 dylibs and no original source project. It does not provide the preferred source form needed for a faithful C++ conversion. The current safe source-level work is:
- `Sources/ChromeCore/AutoMix/ChromeAutoMixPlanner.cpp/.hpp`: independent C++17 transition planning logic, not a decompilation of either AutoMix dylib.
- `Sources/ChromeCore/Audio/ChromeAudioDiagnostics.cpp/.hpp`: generic, aggregate playback diagnostics, not a copy of the audio probe's cache/offline functionality.

The following binary behaviour is excluded from the migration:
- premium/ad/entitlement bypass;
- authentication or request-header rewriting;
- Spotify offline cache extraction/decryption or protected-media export;
- undocumented App Group identifiers or private credential access.

Other safe features require a documented public interface and source-level implementation; symbol/string output is not sufficient to recreate proprietary code.

## arm64 and arm64e build configuration

`theos/Makefile` targets both `arm64` and `arm64e`, rootless packaging, iOS 16.1+, and uses `-O2` for Objective-C/Logos and C++ compilation. This is a requested build configuration, not evidence of a successful arm64e link or device test. A real Theos build with the selected SDK and a device install/launch test are still required.

## Verification status

- Source files and Makefile references have been committed.
- Theos rootless arm64/arm64e package build passed in GitHub Actions run 53139912127 for commit b62b948e5e9dcb5a1b0a04f3df144c3a8a4f396bb015ab63a23ac7519526c080. Spotify 9.2.8 runtime validation and offline-download integration are not claimed.
- The native add-song and official download actions are not replaced, so their correctness remains owned by Spotify's app and account permissions.
