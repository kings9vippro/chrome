# CHROME feature merge and de-duplication

## Source-of-truth matrix

| Area | Source of truth | Integration rule |
|---|---|---|
| Playback, queue, library, playlists, account and Spotify authentication | Spotify host app | Preserve Spotify behavior; do not replace authentication or duplicate account state. |
| Liquid Glass, native/legacy UI, player, tab bar, settings | Vitrine | Reuse one implementation. Keep iOS availability checks and fallback behavior. |
| Offline downloads and Download Center | Vitrine + Pixie | Reuse Pixie's native Spotify offline-service integration. Do not add a competing download manager. |
| Offline backup / lyrics / export | Vitrine + Pixie where target build supports them | Gate each feature on the exact target profile and feature-specific tests. |
| Player menu download action | Vitrine | Keep one action per player surface; ensure no duplicate row when native Spotify already exposes it. |
| Fake Dynamic Island / fake notch | None | Excluded by user request. |
| Overlay repair | CHROME changes around Vitrine-owned views | No process-wide UIWindow overlay; respect safe area and hit testing. |
| Developer label | CHROME | Compact "Phạm Anh Khôi" credit in About/Settings. |

## Chroma-family source comparison

The public open-source fork [ActuallySoli/TaurusSpotify](https://github.com/ActuallySoli/TaurusSpotify) is a useful reference for Chroma-family features. Its README documents an offline-download extension based on Pixie, but says the executable download patch is verified for Spotify 9.1.90. It does not establish support for Spotify 9.2.8. Do not assume two Pixie implementations can be combined safely; select one source of truth and remove duplicate bridges, menus, settings and download managers.

The reviewed Taurus source tree did not reveal a dedicated Apple Sign In / authentication module. No Apple login feature is currently approved for porting based on the available evidence.

## Chroma / RipChroma input status

The supplied Gofile page identifies a 182 MB file named `Spotify_9.2.8_1798501107.ipa`. It does not identify a RipChroma build. A compiled IPA is not the source code for the tweak inside it, and it cannot safely be treated as a source module to merge into Vitrine.

The user's description of "login through Apple" is ambiguous:
- **Sign in with Apple inside Spotify** is an authentication flow owned by Spotify. Preserve the official flow and do not replace its tokens, credentials or private APIs.
- **Signing/sideloading with an Apple ID** is a developer signing/install workflow, not an in-app login feature.

Do not implement either interpretation until the intended behavior and the actual RipChroma artifact/source are identified.

## Branding

The app's user-facing name and visual brand may be changed to CHROME, with "Developer: Phạm Anh Khôi" in About. Source license files and legally required upstream notices must remain. Removing a source project's required license/attribution is not part of the branding cleanup.
