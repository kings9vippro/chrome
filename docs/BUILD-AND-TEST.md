# CHROME build and test workflow

## Inputs

Place the user's own IPA at `ipa/Spotify_9.2.8_1798501107.ipa` (or pass its path as `IPA=/absolute/path/to/app.ipa`). Do not commit it.

The Vitrine source is available at https://github.com/kings9vippro/vitrine and reviewed at commit `984c25ef5273fecb7db65333c3788e5af6a29cf4`.

## Compatibility gate

The supplied IPA metadata is:

- Version: 9.2.8
- Build: 920802985
- Bundle ID: `com.john.george1`
- Executable architecture: ARM64
- Embedded provisioning profile: absent

Vitrine's current published support matrix does not list 9.2.8. Do not bypass this gate by changing only a version string. Verify Objective-C classes, selectors, ivars and packaging filters against the actual executable.

## Build

Vitrine's build requires macOS, Theos, an iOS SDK and the required toolchain. The current execution environment is Linux and cannot produce a valid iOS tweak/IPA. On a configured macOS runner, use Vitrine's documented pipeline after compatibility work is complete.

## Signing

Build an unsigned IPA or sign locally with the user's own certificate and provisioning profile. Never commit certificates, private keys, provisioning profiles, app binaries or credentials.

## Validation

Run source checks first, then build, install with the user's signer, and test on-device. A source-only check is not evidence of successful installation or runtime compatibility.
