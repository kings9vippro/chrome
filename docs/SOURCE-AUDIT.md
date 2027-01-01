# Source audit — 2026-12-31

## Vitrine

Reviewed `kings9vippro/vitrine` at commit `18b0f82b35febab571b759fdc3b224884b145772`.

Confirmed in source:
- `scripts/pipeline.sh` supports optional `--pixie`.
- `tweak/Sources/Shared/Pixie/PixieDownloads.m` bridges to Pixie's download, state and banner APIs using `dlsym`.
- `tweak/Sources/Native/Player/PlayerDownload.x` adds a native player menu download row when Pixie is loaded.
- `docs/pixie.md` documents Pixie Download Manager, Spotify offline storage, device management, diagnostics and export.
- `tweak/Sources/App/About/AboutSettings.m` is the existing About screen and is the correct location for a compact developer credit.
- The pipeline and Pixie documentation explicitly depend on Spotify-version-specific binary target profiles/discovery.

## Chroma-family source comparison

Reviewed the public open-source fork `ActuallySoli/TaurusSpotify` at commit `45eed3a40dc757ba79185371752356d65f415cd8` as a source reference for Chroma-family behavior.

Confirmed from its README and tree:
- It is an open-source fork of chroma.pw.
- It has an offline-download extension based on Pixie.
- Its README says download patching is verified for Spotify 9.1.90; it does not establish 9.2.8 support.
- Its source tree has no app-authentication implementation files identified by names such as AppleAuth, SignInWithApple or Login. This is not proof that no auth-related behavior exists in generic code, but there is no source evidence to port an Apple login feature.

Do not copy a compiled Chroma IPA's proprietary code. Only reuse source that is actually available under a compatible license, preserve its license notices, and review the exact license before importing files.

## Input IPA

The supplied Gofile page returns the name `Spotify_9.2.8_1798501107.ipa`, 182 MB. The earlier metadata inspection for this file records build `920802985`, bundle ID `com.john.george1`, ARM64 and no embedded provisioning profile.

The link is not a RipChroma-modified IPA. It is not possible to recover a tweak's complete source from a compiled IPA. A separate RipChroma source repository or exact artifact is required to audit its extra behavior.

## Apple login terminology

"Sign in with Apple" (authentication inside Spotify) and Apple-ID-based sideload signing are different systems. The supplied file/link does not prove which one the user means. Do not implement a replacement authentication flow or handle Apple credentials.

## Duplicate handling

- Spotify owns authentication and core playback.
- Vitrine owns UI redesign and settings.
- Pixie owns the offline download integration.
- CHROME should add only the missing overlay/layout fixes, branding and developer credit.
- Do not add a second player, duplicate download manager, duplicate settings page, or fake Dynamic Island.

## Unverified

- No 9.2.8 Pixie target profile validation.
- No full build.
- No code-signing.
- No install or runtime test on device.
- No RipChroma source inspection.

## CHROME repository follow-up audit — 2027-01-01

The full CHROME tree was rechecked. It contains documentation and a patch workspace only; no app source, Xcode project/workspace, Swift package, Theos Makefile or CI workflow exists in this repository. The combined AI & Listening, localization and developer-credit changes are in Vitrine draft PR #13. Earlier PRs #10, #11 and #12 were closed as superseded; none of these changes is merged into Vitrine `main`.

See [REPO-STRUCTURE-AUDIT.md](REPO-STRUCTURE-AUDIT.md) for the complete tracked-file inventory and buildability findings.
