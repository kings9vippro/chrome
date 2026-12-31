# CHROME integration and de-duplication matrix

## Inputs verified

- Spotify IPA supplied in this conversation: 9.2.8 (build 920802985), bundle ID `com.john.george1`, ARM64 executable.
- Vitrine source: `kings9vippro/vitrine`, reviewed at commit `984c25ef5273fecb7db65333c3788e5af6a29cf4`.
- Vitrine source is GPL-3.0. Keep its license and notices with derivative source.

## Integration model

Spotify remains the host application. Vitrine is the tweak layer. CHROME is the build/integration repository; it is not a second Spotify app and does not combine two application bundles. The IPA is an input to a local or CI build and must not be committed to this public repository.

## De-duplication rules

| Area | Source of truth | CHROME decision |
|---|---|---|
| Spotify playback, queue, library, playlists, account | Spotify host app | Preserve stock implementation; do not reimplement. |
| Appearance, Liquid Glass, accents, tab bar, player UI | Vitrine | Keep Vitrine implementation; avoid parallel overlay implementations. |
| Mod settings, About, updates, diagnostics | Vitrine | Extend existing About page for developer attribution; do not add a second settings system. |
| Fake Dynamic Island / fake notch | No matching implementation found in the reviewed Vitrine tree | Exclude it; do not add a window-level fake island. |
| Status bar, safe area, Mini Player, bottom navigation | Spotify + Vitrine view hierarchy | Fix at the owning controller/view; avoid global high-window-level overlays. |

## Important source limitation

The IPA is a compiled host application, not a second mod's source repository. Its bundled binary cannot be meaningfully merged as source with Vitrine. No separate second tweak source/archive was present in the current inputs. Consequently this repository integrates the supplied IPA as a build input and Vitrine as source; it does not claim to merge an unavailable third-party tweak.

## Compatibility status

Vitrine's published matrix does not list Spotify 9.2.8 as supported. The bundle ID also differs from the usual Spotify bundle ID. Version-specific hooks, packaging filters, extensions, app groups and signing behavior must be checked before a release can be called compatible.
