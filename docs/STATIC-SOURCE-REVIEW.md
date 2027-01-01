# Static source review — findings and release blockers

Updated: 2027-01-01

This is a source/configuration review of the current Git tree. It is not a compiler run, device test, or full semantic verification.

## Verified

- All eight source paths listed by `theos/Makefile` currently exist in the repository.
- The target declares `arm64 arm64e`, rootless packaging and iOS 16.1 deployment.
- The package is filtered to Spotify by the tweak plist.
- The tab UI draws four custom vector glyphs; it does not use SF Symbols for those glyphs.
- The snow effect uses Core Animation emitter cells and pauses when the app is inactive, Low Power Mode is enabled, or Reduce Motion is enabled.
- The package metadata and startup log now identify the developer as Anh Khôi only; the public handle was removed from the package identity.
- The native Apple login is not replaced or intercepted.

## Issues / release blockers found

1. **Swipe scope is too narrow.** `ChromeInstallTabSwipe` attaches left/right swipe recognizers to `UITabBar`, not the page content. Swiping the content area therefore does not reliably switch tabs. Moving it to the content view without gesture arbitration would risk stealing horizontal collection/player gestures; implement only after observing Spotify's actual hierarchy and testing nested scroll views.
2. **Four-tab assumptions are strict.** The customization silently does nothing unless Spotify exposes exactly four `UITabBarItem` objects through a `UITabBarController`. Spotify 9.2.8 runtime hierarchy has not been captured, so the tab replacement may not activate at all on that build.
3. **Playlist styling is identifier-dependent.** `ChromePlaylistAddSongs.x` relies on exact accessibility identifiers and a 48×48 nested view. A Spotify UI change can make it a no-op; runtime fixture/device verification is missing.
4. **Build has not been verified.** Recent CI runs are cancelled. There is no successful Theos compile/package, no arm64/arm64e Mach-O inspection, and no injected IPA artifact.
5. **IPA workflow is unverified.** The manual build workflow needs a real, user-authorized decrypted Spotify IPA URL. Its injection flags and output must be checked against a successful run before release.
6. **No independent Pixie downloader is integrated.** The Vitrine NativeDownloads project is a companion dylib target for Spotify 9.1.90 with guarded private native offsets and a larger protected-cache export path. It cannot be dropped into the current tweak target or assumed compatible with Spotify 9.2.8. No cache decryption, key extraction, entitlement patching or media export code is included.
7. **Apple login is not a RipChroma-derived feature.** Spotify itself supports Sign in with Apple. Chrome should preserve the native flow; the audit found no separate RipChroma Apple sign-in implementation.
8. **Performance is unmeasured.** Snow particles, multiple custom layers and repeated `viewDidLayoutSubviews` styling need Instruments/device measurements. Reduce Motion and Low Power Mode guards exist, but they are not a substitute for frame-time and memory tests.

## Required next verification

- Capture the real Spotify 9.2.8 tab and playlist view hierarchy on device.
- Build with the pinned Theos/Xcode toolchain.
- Inspect the produced tweak with `lipo -info`, `file` and `otool -L`; verify both requested slices where supported.
- Run IPA injection and validate bundle ID, embedded tweak files, filter plist, rootless paths and signatures.
- Device-test cold launch, four tab taps, horizontal and vertical scrolling, player gestures, playlist add, native Apple login, Reduce Motion, Low Power Mode and memory/frame-time.
- Keep Spotify's native offline downloads and login intact unless a supported, documented integration point is established.

A static validation script now checks Theos source paths, rootless/architecture declarations, identity inclusion, content swipe installation, and the single capsule animator. A dedicated Theos build workflow was added. Recent GitHub Actions runs were immediately cancelled, so no compiler or package success is claimed.

No item in this document is marked passed unless its evidence is present in CI logs or a reproducible device test.
