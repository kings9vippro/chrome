# Spotify Sign in with Apple — integration status

Updated: 2027-01-01

## Is a RipChroma-specific Apple login implementation present?

No Apple-specific login implementation has been identified in the supplied RipChroma IPA audit. Its seven dylibs do not establish a separate Sign in with Apple module, Apple credential exchange, or an Apple-to-Spotify token bridge. No such code has been added to Chrome.

## What Chrome should do

Chrome is injected into the Spotify app. It must preserve Spotify's original authentication screens, URL handling, keychain/session state, and account flows without intercepting credentials or rewriting authentication requests.

Spotify's own app supports **Continue with Apple** on supported iOS versions and Apple Accounts. The correct integration is to leave that native flow intact rather than implement a second Apple authentication system inside the tweak.

The native Apple flow is not equivalent to exchanging an Apple identity token for a Spotify access token. Spotify authenticates its own account and session. A tweak must not capture Apple identity tokens, Spotify access/refresh tokens, passwords, cookies, or authorization headers.

## Validation checklist

- Cold launch shows the original Spotify sign-in screen.
- Continue with Apple opens the native Apple authorization sheet.
- Face ID / device passcode confirmation completes normally.
- Spotify returns to its own app and establishes its own session.
- Existing Spotify accounts linked to Apple still resolve to the same account.
- Hide My Email relay addresses are handled by Spotify.
- Cancel and failure return to the original sign-in screen without a stuck overlay.
- Email/password, Google and other native login methods remain unchanged.
- No authentication credentials or tokens are written to Chrome logs or shared containers.

## Sources

- Spotify Support: https://support.spotify.com/sg-en/article/apple-login-help/
- Apple: https://developer.apple.com/documentation/signinwithapple/authenticating-users-with-sign-in-with-apple
- Spotify OAuth guidance: https://developer.spotify.com/personal/documentation/web-api/concepts/authorization

No device-side login test has been performed in this repository session. Native Spotify Apple login is expected to remain available because Chrome does not replace or intercept it; this is not a claim that a test was passed.
