# CHROME

CHROME is a rootless Theos tweak and source workspace for Spotify iOS customization.

## Build status

- Core CI passed on commit `840ad2f0f28cc9b087ca9a09b80a7680c6a5a711c114b17bfe02f60836d27638`: [Chrome build checks run 53229147494](https://github.com/kings9vippro/chrome/actions/runs/53229147494). Both `core-cmake` and `ios-package` completed successfully, including static validation, CMake configure/build/CTest and Swift package build/C++ tests.
- Rootless Theos arm64/arm64e package build passed on the same commit: [Theos run 53229147468](https://github.com/kings9vippro/chrome/actions/runs/53229147468). The uploaded debug Debian package was downloaded and inspected; see [artifact audit](docs/ARTIFACT-AUDIT-2027-01-02.md).
- A follow-up commit adds a static check that the tweak's bundle filter and Debian package metadata remain consistent. CI is running for that change; its result is not yet claimed here.
- The manual IPA injection workflow has not been run with a validated direct HTTPS Spotify IPA URL. No signed IPA or device-level Spotify 9.2.8 validation is claimed.

## Project layout

- `theos/`: active Logos tweak, tab-bar styling, vector glyphs, playlist visual adapter and package metadata.
- `Sources/ChromeCore/`: C++ AutoMix planning, transition envelope, crossfeed and aggregate diagnostics, plus shared-container helper.
- `Sources/ChromeGlass/`: reusable UIKit glass components, built as a Swift package target; not all are linked into the active Theos tweak.
- `Tests/ChromeCoreTests/`: C++ regression tests.
- `vendor/`: third-party DSP and Vitrine source snapshots. Vendored source is not automatically part of the active build; see each integration note and license.

## Known integration boundaries

AutoMix planning, transition envelope, crossfeed and diagnostics have core implementations/tests, but are not verified as connected to Spotify's actual playback/audio callbacks. Signalsmith Stretch is vendored without a runtime adapter. The Vitrine playlist/glass snapshots are not fully integrated because their dependency closure and target-version compatibility are not established. Spotify's native authentication, playlist mutation and offline download flows remain host-owned.

## Release blockers

- Reconcile the target IPA's actual bundle identifier with the tweak filter (`com.spotify.client`) before injection.
- Supply a direct HTTPS URL to an authorized decrypted Spotify IPA and run the manual IPA workflow.
- Inspect the resulting IPA, sign it with the distributor's own credentials, install it and test on the supported iOS/Spotify matrix.
- Verify Spotify 9.2.8 classes, selectors, tab hierarchy and playlist hooks on-device.
- Validate cold launch, native Apple login preservation, navigation, playlist add, playback, accessibility, memory/performance and crash behavior on real devices.
- Do not describe AutoMix or crossfeed as active playback DSP until connected to and tested in Spotify's real audio path.

See [the repository structure audit](docs/REPO-STRUCTURE-AUDIT.md), [static source review](docs/STATIC-SOURCE-REVIEW.md), [integration status](docs/INTEGRATION-STATUS.md), [artifact audit](docs/ARTIFACT-AUDIT-2027-01-02.md), [build and test guide](docs/BUILD-AND-TEST.md), [Spotify 9.2.8 compatibility gate](docs/COMPATIBILITY-9.2.8.md), and [RipChroma audit](docs/RIPCHROMA-FULL-AUDIT.md).
