# CHROME

CHROME is a rootless Theos tweak and source workspace for Spotify iOS customization.

## Build status

- The active CMake core build and regression tests passed in GitHub Actions run [53139912015](https://github.com/kings9vippro/chrome/actions/runs/53139912015).
- The Swift package build and C++ test executable passed in the same run.
- The active Theos rootless arm64/arm64e package build passed in [run 53139912127](https://github.com/kings9vippro/chrome/actions/runs/53139912127).
- The latest docs-only changes are being revalidated by the current Actions run; see the Actions tab for the latest commit.
- The manual IPA injection workflow has not been run with a supplied IPA URL. No signed IPA or device-level Spotify 9.2.8 validation is claimed.

## Project layout

- `theos/`: active Logos tweak, tab-bar styling, vector glyphs, playlist visual adapter and package metadata.
- `Sources/ChromeCore/`: C++ AutoMix planning, transition envelope, crossfeed and aggregate diagnostics, plus shared-container helper.
- `Sources/ChromeGlass/`: reusable UIKit glass components, built as a Swift package target; not all are linked into the active Theos tweak.
- `Tests/ChromeCoreTests/`: C++ regression tests.
- `vendor/`: third-party DSP and Vitrine source snapshots. Vendored source is not automatically part of the active build; see each integration note and license.

## Known integration boundaries

AutoMix planning, transition envelope, crossfeed and diagnostics have core implementations/tests, but are not verified as connected to Spotify's actual playback/audio callbacks. Signalsmith Stretch is vendored without a runtime adapter. The Vitrine playlist/glass snapshots are not fully integrated because their dependency closure and target-version compatibility are not established. Spotify's native authentication, playlist mutation and offline download flows remain host-owned.

See [the repository structure audit](docs/REPO-STRUCTURE-AUDIT.md), [static source review](docs/STATIC-SOURCE-REVIEW.md), [integration status](docs/INTEGRATION-STATUS.md), [build and test guide](docs/BUILD-AND-TEST.md), [Spotify 9.2.8 compatibility gate](docs/COMPATIBILITY-9.2.8.md), and [RipChroma audit](docs/RIPCHROMA-FULL-AUDIT.md).
