# CHROME

CHROME is a rootless Theos tweak and source workspace for Spotify iOS customization.

## Build status

- Latest core CI passed on commit `13ea5e1cd966575a99cafd96f7ac37d853ef422bfe77cd18a1b895cd1964c342`: [Chrome build checks run 53162518632](https://github.com/kings9vippro/chrome/actions/runs/53162518632). Both `core-cmake` and `ios-package` completed successfully, including static validation, CMake configure/build/CTest and Swift package build/C++ tests.
- A rootless Theos arm64/arm64e package build passed on the immediately preceding source commit `ee074f2b4928c29e3d460ce56db4b00934d0869378ae93a07324c67d1a3dcfee`: [Theos run 53156368423](https://github.com/kings9vippro/chrome/actions/runs/53156368423). The latest commit changed the C++ regression test; a fresh Theos build for the latest commit is being triggered by the workflow-path update.
- The manual IPA injection workflow has not been run with a supplied decrypted Spotify IPA URL. No signed IPA or device-level Spotify 9.2.8 validation is claimed.

## Project layout

- `theos/`: active Logos tweak, tab-bar styling, vector glyphs, playlist visual adapter and package metadata.
- `Sources/ChromeCore/`: C++ AutoMix planning, transition envelope, crossfeed and aggregate diagnostics, plus shared-container helper.
- `Sources/ChromeGlass/`: reusable UIKit glass components, built as a Swift package target; not all are linked into the active Theos tweak.
- `Tests/ChromeCoreTests/`: C++ regression tests.
- `vendor/`: third-party DSP and Vitrine source snapshots. Vendored source is not automatically part of the active build; see each integration note and license.

## Known integration boundaries

AutoMix planning, transition envelope, crossfeed and diagnostics have core implementations/tests, but are not verified as connected to Spotify's actual playback/audio callbacks. Signalsmith Stretch is vendored without a runtime adapter. The Vitrine playlist/glass snapshots are not fully integrated because their dependency closure and target-version compatibility are not established. Spotify's native authentication, playlist mutation and offline download flows remain host-owned.

## Release blockers

- Supply a direct HTTPS URL to an authorized decrypted Spotify IPA and run the manual IPA workflow.
- Inspect the resulting IPA, sign it with the distributor's own credentials, install it and test on the supported iOS/Spotify matrix.
- Verify Spotify 9.2.8 classes, selectors, tab hierarchy and playlist hooks on-device.
- Validate cold launch, native Apple login preservation, navigation, playlist add, playback, accessibility, memory/performance and crash behavior on real devices.
- Do not describe AutoMix or crossfeed as active playback DSP until connected to and tested in Spotify's real audio path.

See [the repository structure audit](docs/REPO-STRUCTURE-AUDIT.md), [static source review](docs/STATIC-SOURCE-REVIEW.md), [integration status](docs/INTEGRATION-STATUS.md), [build and test guide](docs/BUILD-AND-TEST.md), [Spotify 9.2.8 compatibility gate](docs/COMPATIBILITY-9.2.8.md), and [RipChroma audit](docs/RIPCHROMA-FULL-AUDIT.md).
