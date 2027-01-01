# CHROME AI mode — feature integration plan

## Existing AI capabilities confirmed in Vitrine source

Do not create a parallel AI stack. Vitrine already contains several AI-related systems:

1. **AI playlist creation/chat** — Spotify's AI playlist conversation UI is already adapted in the redesigned interface (`Redesigned/Pages/AIPlaylistChat.x`, `AIPlaylistGlass.x`, `AIPlaylistMore.x`).
2. **Vitrine DJ** — an AI-assisted radio DJ with request parsing, playlist searches, song selection, session memory, optional spoken introductions and shortcuts (`Shared/VitrineDJ`).
3. **On-device Apple Intelligence** — `SGDJReading.swift` and `SGDJWriting.swift` use Apple's Foundation Models on supported iOS 26 devices. The implementation explicitly keeps requests on-device.
4. **Lyrics translation** — provider-based AI translation with prompt styles, batch translation, saved translations and API keys kept in Keychain (`Shared/LyricsTranslation`).
5. **Lyrics sources and enhancements** — multiple lyrics providers, caching, word timing, romanisation and translation.
6. **AI playlist / music request provider settings** — Vitrine DJ can use a configured AI provider for requests and introductions, with Spotify search as fallback.

## CHROME AI mode direction

Expose these existing capabilities through one clearly organized **AI & Listening** area, rather than adding a second AI backend.

Suggested sections:
- **AI DJ:** describe a mood, activity, language, era or artist; turn the request into playlist searches and a listening set.
- **Playlist assistant:** use Spotify's existing AI playlist flow and keep its native account/session handling.
- **Lyrics intelligence:** translate, explain, romanise and cache lyrics where the selected source provides the content.
- **Listening recap:** use existing listening statistics to summarize recent listening without sending history to a third party by default.
- **Voice introductions:** optional, with a clear switch and local Apple Intelligence where available.
- **Provider settings:** show which features are on-device and which send a prompt to the selected external provider; store keys only in Keychain.

## Privacy and compatibility

- Never collect or transmit Spotify passwords, Apple ID credentials, access tokens or session cookies to an AI provider.
- Do not implement a fake Apple sign-in flow. Spotify authentication remains Spotify-owned.
- Apple Foundation Models are iOS 26+ and device-dependent. Keep the existing fallback on iOS 18 and other unsupported devices.
- External AI providers require a user-supplied key and clear provider disclosure. Never embed a shared API key in the IPA or repository.
- Use cancellation, request timeouts, bounded response sizes, rate limiting and cached results.
- Do not block playback or the main thread while AI requests run.
- Validate model output before using it to search, enqueue or modify a playlist.
- Listening history is private by default; any export or remote analysis must be opt-in.

## Staged implementation

1. Audit existing AI settings and entry points; remove duplicate navigation only after confirming all call sites.
2. Add one AI & Listening landing page that routes to existing features, with no duplicate engines.
3. Add clear local/remote badges and provider status.
4. Add privacy controls, request cancellation and cache management.
5. Add integration tests for unsupported OS, unavailable model, missing API key, provider timeout, malformed response and cancellation.
6. Run on-device tests on iOS 18 and iOS 26 before release.

## Current status

The unified AI & Listening landing page, Lyrics summary/navigation fixes, 13-language strings and About developer attribution are consolidated in Vitrine draft PR #13. It routes to the existing AI DJ, Lyrics & translation, API provider keys and Listening statistics pages; it does not add a separate playlist-assistant entry or a second AI backend. The additional privacy controls, request cancellation, cache management and integration tests described above are not implemented by PR #13. PR #13 remains unmerged, and no Theos/Xcode build, CI or device validation has been completed.
