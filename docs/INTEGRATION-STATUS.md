# Chrome integration status

Updated: 2027-01-02

## Verified in source and CI

- The repository contains a rootless Theos tweak target under `theos/`, filtered to Spotify bundle ID `com.spotify.client`.
- Content-area left/right tab swipes are attached to the host controller's view; touches inside the tab bar and horizontally scrollable scroll views are excluded by the gesture delegate.
- The winter selected-tab capsule has one spring-position animator; the redundant UIKit image-view animation was removed.
- Core CI passed on current main commit `840ad2f0f28cc9b087ca9a09b80a7680c6a5a711c114b17bfe02f60836d27638` in [run 53229147494](https://github.com/kings9vippro/chrome/actions/runs/53229147494): static repository validation, CMake configure/build/CTest, Swift ChromeCore package build and C++ package tests.
- Theos rootless arm64/arm64e package build passed on the same commit in [run 53229147468](https://github.com/kings9vippro/chrome/actions/runs/53229147468). The `ChromeSpotifyGlass-rootless-deb` artifact was uploaded (62,258 bytes; seven-day retention).
- Package metadata and tweak startup identity credit `Anh Khôi` as developer.
- Theos configuration targets `arm64` and `arm64e`, iOS 16.1+, with `-O2` for Objective-C/Logos and C++.
- Chrome-owned UIKit components are under `Sources/ChromeGlass/`.
- Four hand-drawn vector tab glyphs are implemented in `theos/ChromeTabGlyphView.m`.
- A visual adapter for Spotify's native Add songs row and search bar is in `theos/ChromePlaylistAddSongs.x`.
- Exact Vitrine `PlaylistAddSongs.x` and `PlaylistAddSearch.x` snapshots are preserved under `vendor/vitrine-playlist/` with GPL-3.0 notices; they are not compiled because their full dependency closure is not vendored.
- A local build script (`scripts/build-ipa.sh`) and manual GitHub Actions workflow (`.github/workflows/build-ipa.yml`) build the tweak and inject it into a supplied decrypted Spotify IPA.
- RipChroma's seven compiled dylibs are inventoried in `docs/RIPCHROMA-1.4.0-V2-AUDIT.md`; source-identical conversion is not possible from the IPA alone.

## Not yet verified / release blockers

- The GitHub Actions IPA workflow has not been run with a validated direct IPA URL; there is no verified customer-ready IPA artifact.
- Spotify 9.2.8 runtime classes, selectors and tab hierarchy have not been validated on-device. The target bundle identifier in the supplied IPA records must be reconciled with the tweak filter before injection.
- The exact Vitrine playlist source dependency closure has not been integrated into the current Theos target.
- Pixie NativeDownloads is not integrated: its 363-file source tree includes protected offline-cache/key extraction, AES media decoding and entitlement/offline-flag hooks. See `docs/RIPCHROMA-FULL-AUDIT.md` for the boundary and complete available RipChroma inventory.
- No replacement Download Center or custom downloader is claimed; Spotify's native download flow remains the supported offline path.
- AutoMix planning, transition envelope, crossfeed and diagnostics compile and have unit tests, but are not verified as connected to Spotify's actual playback/audio callbacks. Signalsmith Stretch is vendored without a runtime adapter.
- Signing, installation, login, playback, playlist mutation, offline behavior, accessibility, performance and crash behavior require device testing.
- arm64e is included in the universal Theos package build; runtime testing on an arm64e device has not been confirmed.

## Release gate

Do not call Chrome complete or production-ready until the IPA workflow succeeds, the artifact is inspected and signed with the user's own credentials, and cold launch, login, navigation, playlist add, playback, UI, accessibility and crash tests pass on the supported device/OS matrix.
