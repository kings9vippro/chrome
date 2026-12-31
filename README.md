# CHROME

**Spotify iOS customization workspace**  
Developer: **Phạm Anh Khôi** (@hawkpull)

CHROME is the integration workspace for the Vitrine iOS tweak and a user-supplied Spotify IPA.

## Current inputs

- Vitrine source: [kings9vippro/vitrine](https://github.com/kings9vippro/vitrine) (GPL-3.0).
- User-supplied IPA: Spotify 9.2.8, build 920802985, bundle identifier `com.john.george1`.

## Compatibility gate

The current Vitrine README documents 9.2.10 and 9.1.90 as supported, with 9.2.0, 9.2.2, 9.2.4 and 9.2.6 marked as likely to work. **Spotify 9.2.8 is not listed as supported.** Do not assume the tweak is compatible until its hooks and runtime behavior have been audited and tested against this exact IPA.

## Build policy

- Build from the user's own decrypted IPA; do not commit or redistribute Spotify app binaries, decrypted app resources, signing certificates, provisioning profiles, or credentials.
- Keep the Vitrine GPL-3.0 license and applicable notices with any derived source.
- Produce an unsigned IPA for the user to sign with their own certificate.
- Do not claim a successful build or device test until the corresponding CI/device result exists.

## Planned integration

1. Audit Vitrine's version gates and Objective-C/Logos hooks against Spotify 9.2.8.
2. Resolve the custom bundle identifier `com.john.george1` in the injection and packaging pipeline.
3. Integrate the requested UI fixes without covering the status bar, profile content, Mini Player, or bottom navigation.
4. Preserve Vitrine's appearance controls, alternate app icons, and existing playback behavior.
5. Add the developer credit **Phạm Anh Khôi** in the About/Settings page.
6. Run source checks, build an unsigned IPA, then validate installation and runtime behavior on a test device.

## Status

Repository initialized. Compatibility audit and integration are pending; no merged IPA is claimed yet.
