# Build and integration guide

## Available build targets

The repository has three distinct build paths:

- **Theos tweak** (`theos/Makefile`): builds the rootless Spotify UI tweak for arm64/arm64e, iOS 16.1+, filtered to `com.spotify.client`. It is a tweak package, not a re-signed IPA.
- **CMake** (`CMakeLists.txt`): builds the portable C++17 `ChromeCore` library and unit-test executable. It does not compile UIKit or Vitrine sources.
- **Swift Package Manager** (`Package.swift`): declares `ChromeCore`, `ChromeGlass`, and `ChromeStorage` source-library targets. These are not an installable Spotify app.

## Theos: rootless tweak package

Install Theos and a compatible iOS SDK/toolchain on macOS or Linux, then:

```sh
cd theos
make clean package
```

The package metadata is in `theos/control`; bundle filtering is in `theos/ChromeSpotifyGlass.plist`. The current navigation implementation only activates when the target exposes UIKit `UITabBarController` with exactly four tab items. It applies the four requested labels/icons and a horizontal swipe gesture to the tab bar while preserving the host controllers. It does **not** replace the fourth tab's underlying Spotify view controller with a new Chrome Create/Design screen; that needs a verified and deliberately implemented screen integration, not a title/icon rename.

## CMake: portable core

```sh
cmake -S . -B build -DBUILD_TESTING=ON
cmake --build build --config Release
ctest --test-dir build --output-on-failure
```

Requires CMake 3.20+ and a C++17 compiler.

## Swift Package: Apple platform libraries

On macOS with Xcode and an iOS SDK installed:

```sh
swift package describe
swift build --target ChromeCore
swift build --target ChromeGlass
swift build --target ChromeStorage
swift run ChromeCoreTests
```

`ChromeStorage` resolves only an App Group identifier explicitly supplied by the host app. The final signed app must possess the corresponding entitlement. The package does not create or grant entitlements.

## What is still required before a complete mod IPA

The repository now includes `scripts/build-ipa.sh` and `.github/workflows/build-ipa.yml` for a repeatable IPA injection build. The workflow accepts a direct HTTPS URL to the user's own decrypted Spotify IPA, builds the Chrome rootless package, injects it, and uploads the resulting artifact. It does not hold signing credentials or prove device installability. Remaining work:

1. Inspect Spotify 9.2.8's actual live navigation hierarchy on the target device. If it does not use `UITabBarController`, the current tab hook will not attach.
2. Implement the actual fourth Create/Design screen and its actions, not just a tab title/icon. Define safe integration with Spotify's existing controllers and preserve playback/navigation state.
3. Verify tab swipe gesture arbitration against Spotify's horizontal carousels and mini-player interactions. The current gesture is restricted to the tab bar itself, but still requires on-device validation.
4. Test safe-area layout, mini-player overlap, rotation, Dynamic Type, VoiceOver, Reduce Transparency, light/dark appearance, memory, lifecycle and crash behavior.
5. Configure the user's own IPA URL when manually dispatching the build workflow; sign/install the artifact using the user's own signing identity and provisioning profile outside GitHub.
6. Run the GitHub Actions build and inspect the artifact. No successful package build or device test is claimed until logs confirm it.

## Vitrine provenance boundary

`vendor/vitrine-glass` is a GPL-3.0 migration snapshot. Its Logos `.x` files and app-coupled hooks are not automatically compiled by the current targets. A dependency-closure and adaptation pass is required before adding those sources to the tweak.

## RipChroma provenance boundary

The inspected IPA provides compiled dylibs, not their original C/C++/Rust/Swift source projects. ChromeCore modules are clean, app-independent implementations of selected safe behaviours; they are not decompilations or binary-identical replacements. Premium/ad-gate bypass code is not part of this build.

## CI

`.github/workflows/ci.yml` runs the portable CMake build/tests and Swift package core tests on macOS 15. GitHub Actions retired the macOS 14 runner image on November 2, 2026; the workflows now target macOS 15. `.github/workflows/build-ipa.yml` is a manually dispatched IPA injection workflow. A green run is required before describing a package or IPA build as passed. The workflow does not store or use personal signing credentials.
