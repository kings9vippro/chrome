# Chrome integration status

Updated: 2027-01-01

## Verified in source

- The repository contains a rootless Theos tweak target under `theos/`, filtered to Spotify bundle ID `com.spotify.client`.
- Content-area left/right tab swipes now avoid touches inside the tab bar and horizontally scrollable scroll views.
- The winter selected-tab capsule has one spring-position animator; the redundant UIKit image-view animation was removed.
- Static source validation, CMake core build/tests, iOS package-target tests, and a dedicated arm64/arm64e Theos build workflow are active. Latest verified CMake/core and Swift package checks passed in run 53139912015; the Theos rootless arm64/arm64e build passed in run 53139912127 for commit b62b948e5e9dcb5a1b0a04f3df144c3a8a4f396bb015ab63a23ac7519526c080. The later documentation-only commit f3f695edc17a42b55a9c6e1952e17045bb536847e1dacb9baf3a67dc35efe42c passed build-checks in run 53139920321.
- A successful rootless arm64/arm64e Theos .deb artifact was produced; the final IPA remains unbuilt.
- Package metadata and tweak startup identity credit `Anh Khôi` as developer.
- Theos configuration targets `arm64` and `arm64e`, iOS 16.1+, with `-O2` for Objective-C/Logos and C++.
- Chrome-owned UIKit components are under `Sources/ChromeGlass/`.
- Four hand-drawn vector tab glyphs are implemented in `theos/ChromeTabGlyphView.m`.
- A visual adapter for Spotify's native Add songs row and search bar is in `theos/ChromePlaylistAddSongs.x`.
- Exact Vitrine `PlaylistAddSongs.x` and `PlaylistAddSearch.x` snapshots are preserved under `vendor/vitrine-playlist/` with GPL-3.0 notices; they are not compiled because their full dependency closure is not vendored.
- A local build script (`scripts/build-ipa.sh`) and manual GitHub Actions workflow (`.github/workflows/build-ipa.yml`) now build the tweak and inject it into a supplied decrypted Spotify IPA.
- RipChroma's seven compiled dylibs are inventoried in `docs/RIPCHROMA-1.4.0-V2-AUDIT.md`; source-identical conversion is not possible from the IPA alone.

## Not yet verified

- The GitHub Actions IPA workflow has not been run with an input IPA URL.
- Spotify 9.2.8 runtime classes, selectors and tab hierarchy have not been validated on-device.
- The exact Vitrine playlist source dependency closure has not been integrated into the current Theos target.
- Pixie NativeDownloads is not integrated: its 363-file source tree includes protected offline-cache/key extraction, AES media decoding and entitlement/offline-flag hooks. See `docs/RIPCHROMA-FULL-AUDIT.md` for the boundary and complete available RipChroma inventory.
- No replacement Download Center or custom downloader is claimed; Spotify's native download flow remains the supported offline path.
- Signing, installation, login, playback, playlist mutation, offline behavior, accessibility, performance and crash behavior require device testing.
- arm64e is included in the universal Theos package build; runtime testing on an arm64e device has not been confirmed.

## Release gate

Do not call Chrome complete or production-ready until the IPA workflow succeeds, the artifact is inspected and signed with the user's own credentials, and cold launch, login, navigation, playlist add, playback, UI, accessibility and crash tests pass on the supported device/OS matrix.
