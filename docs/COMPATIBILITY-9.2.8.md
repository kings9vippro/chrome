# Spotify 9.2.8 compatibility gate

## Input identified

The supplied Gofile page resolves to `Spotify_9.2.8_1798501107.ipa`, 182 MB. The IPA metadata recorded in this project is:

- Spotify version: 9.2.8
- Build: `920802985`
- Bundle ID: `com.john.george1`
- Architecture: ARM64
- Embedded provisioning profile: not present

This is a Spotify base IPA, not a RipChroma IPA. The separately requested RipChroma-modified IPA has not been supplied through this link.

## Vitrine source reviewed

Repository: https://github.com/kings9vippro/vitrine  
Reviewed source revision: `18b0f82b35febab571b759fdc3b224884b145772`

The current Vitrine README documents 9.2.10 and 9.1.90 as supported, and 9.2.0, 9.2.2, 9.2.4 and 9.2.6 as likely to work. It does not list 9.2.8 as supported. The custom bundle identifier also needs to be checked against packaging filters, extensions, app groups, URL schemes and signing.

## Pixie gate

Vitrine integrates Pixie as an optional build component. Pixie calls Spotify's offline services and patches Spotify's executable. Its pipeline selects a known target profile or attempts target discovery. If neither succeeds, the pipeline may continue without a validated target profile, but that must not be interpreted as a validated offline-download build.

For Spotify 9.2.8, require all of the following before enabling Pixie download patches in a release:

1. Target profile discovery succeeds unambiguously, or a reviewed 9.2.8 profile is added.
2. Executable UUID, build number, patch sites, branch destinations and data layouts are recorded.
3. Every binary patch validates expected bytes before writing.
4. Offline entitlement/configuration behavior is tested without bypassing paid account restrictions.
5. Download completion, cancellation, offline playback, account switching and device quota behavior are tested on-device.

If the gate fails, build the rest of CHROME with Pixie disabled rather than shipping speculative binary patches.

## Result

**Not yet verified for 9.2.8.** No build or device test is claimed by this document.
