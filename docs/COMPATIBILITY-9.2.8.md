# Spotify 9.2.8 compatibility audit

## IPA metadata observed

| Field | Value |
|---|---|
| App version | 9.2.8 |
| Build | 920802985 |
| Bundle identifier | `com.john.george1` |
| MinimumOSVersion | 10.0 |
| UIDeviceFamily | iPhone and iPad |
| Embedded provisioning profile | Not present |

The IPA is a 181,671,977-byte ZIP archive. Metadata inspection succeeded; this is not a successful app build or runtime test.

## Vitrine's published support matrix

The Vitrine repository README states:

- Supported: Spotify 9.2.10 and 9.1.90.
- Likely to work: 9.2.0, 9.2.2, 9.2.4 and 9.2.6.
- 9.2.8 is not listed.

Therefore 9.2.8 must be treated as **unverified / unsupported** until every relevant hook is checked against this binary and exercised on-device. The custom bundle ID also needs to be checked in the packaging and injection pipeline.

## Required engineering work

- Compare class, selector, ivar and method signatures used by Vitrine with the 9.2.8 binary.
- Identify and update version-specific hooks only where the binary confirms the replacement.
- Confirm injection targets include `com.john.george1` without breaking extensions or app-group identifiers.
- Fix the screenshot's overlay/layout defects at the owning view/controller level; avoid global window-level overlays.
- Keep interactive hit-testing, safe-area insets, clipping and z-order correct for the Mini Player and tab bar.
- Add the developer attribution to the in-app About/Settings UI.
- Build and sign only with the user's own signing assets; never commit them.

## Release gate

A release is not ready until source checks pass, an unsigned IPA is produced, installation succeeds with the user's signer, and the relevant screens are verified on a real device. No release artifact is currently present.
