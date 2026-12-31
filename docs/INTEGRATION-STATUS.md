# CHROME integration status

Updated: 2026-12-31

## Verified

- Vitrine latest reviewed main revision: `18b0f82b35febab571b759fdc3b224884b145772`.
- Pixie offline download manager is integrated as an optional build component.
- Vitrine already includes AI playlist chat styling, Vitrine DJ, on-device Apple Intelligence integrations, provider-based lyrics translation and listening statistics.
- Vitrine's Diagnostics module is for FLEX inspection and does not match the GPU/FPS graph in the supplied screenshot.
- Spotify 9.2.8 is not listed in Vitrine's documented supported versions; do not claim compatibility until the exact executable profile and hooks are verified.

## Not yet done

- Inspect the full supplied IPA archive and enumerate injected dylibs.
- Identify and remove the exact GPU HUD owner.
- Build a unified AI & Listening landing page.
- Confirm all AI and offline download features against Spotify 9.2.8.
- Build/sign/install an IPA and perform device tests.

## Release gate

Do not call CHROME complete or production-ready until the target IPA passes archive inspection, compile, injection, signing, cold launch, login, playback, offline download, AI fallback, UI, accessibility and overlay tests on supported iOS versions.
