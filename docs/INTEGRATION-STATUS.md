# CHROME integration status

Updated: 2027-01-01

## Verified

- CHROME `main` is a documentation/patch workspace with 16 tracked tree entries, not a buildable app project.
- Vitrine latest reviewed `main` revision: `18b0f82b35febab571b759fdc3b224884b145772`.
- AI & Listening source changes are in draft Vitrine PRs #10 and #11; they are not in Vitrine `main`.
- The follow-up PR restores the Lyrics summary, removes the duplicate API keys row and adds nine strings to all 13 language tables.
- Vitrine contains existing AI playlist chat styling, Vitrine DJ, on-device Apple Intelligence integrations, provider-based lyrics translation and listening statistics.
- Vitrine Diagnostics files inspected earlier are FLEX/view-tree and test-driver tooling, not the GPU/FPS graph shown in the screenshot.
- Spotify 9.2.8 is not listed in Vitrine's documented supported versions. Compatibility remains unverified.
- Vitrine's `.github/workflows/checks.yml` is currently disabled manually; PRs have no CI evidence until repository Actions are re-enabled.

## Not yet done

- Materialize the pinned Vitrine source and run its complete static checks and Theos build in a supported macOS environment.
- Inspect the complete target IPA archive and enumerate embedded frameworks and injected dylibs.
- Identify the exact source/runtime owner of the performance HUD in the user's actual launch environment.
- Verify the developer-credit patch against the exact pinned upstream source and run the build.
- Confirm the target Spotify 9.2.8 hooks and compatibility.
- Build, sign and install an IPA and perform device tests.

## Release gate

Do not call CHROME complete or production-ready until source checks, Theos/Xcode build, packaging, signing, cold launch, login, playback, navigation, AI fallback, UI, accessibility and overlay tests pass on the supported device/OS matrix. Do not enable unverified binary patches or claim device compatibility from a successful compile alone.
