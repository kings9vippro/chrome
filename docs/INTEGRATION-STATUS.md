# CHROME integration status

Updated: 2027-01-01

## Verified

- CHROME `main` is a documentation/patch workspace with 16 tracked tree entries, not a buildable app project.
- Vitrine latest reviewed `main` revision: `18b0f82b35febab571b759fdc3b224884b145772`.
- Consolidated AI & Listening and About attribution source changes are in Vitrine draft PR #13; they are not in Vitrine `main`.
- PR #13 restores the Lyrics summary, removes duplicate API keys navigation, adds nine AI & Listening strings to all 13 languages, and adds developer attribution to About with 13 localized labels.
- Vitrine contains existing AI playlist chat styling, Vitrine DJ, on-device Apple Intelligence integrations, provider-based lyrics translation and listening statistics.
- Vitrine Diagnostics files inspected earlier are FLEX/view-tree and test-driver tooling, not the GPU/FPS graph shown in the screenshot.
- Spotify 9.2.8 is not listed in Vitrine's documented supported versions. Compatibility remains unverified.
- Vitrine's Checks workflow is currently disabled manually; PR #13 has no CI evidence.

## Not yet done

- Materialize the pinned Vitrine source and run its complete static checks and Theos build in a supported macOS environment.
- Inspect the complete target IPA archive and enumerate embedded frameworks and injected dylibs.
- Identify the exact source/runtime owner of the performance HUD in the user's actual launch environment.
- Confirm the target Spotify 9.2.8 hooks and compatibility.
- Build, sign and install an IPA and perform device tests.
- Verify ARM64e across the tweak, all static libraries and package dependencies; do not enable a partial architecture slice.

## Release gate

Do not call CHROME complete or production-ready until source checks, Theos/Xcode build, packaging, signing, cold launch, navigation, playback, AI fallback, UI, accessibility and overlay tests pass on the supported device/OS matrix. Do not enable unverified binary patches or claim device compatibility from a successful compile alone.
