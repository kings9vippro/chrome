# Vitrine playlist source snapshot

Upstream: https://github.com/kings9vippro/vitrine
Pinned revision: 18b0f82b35febab571b759fdc3b224884b145772
License: GNU GPL-3.0-or-later (see LICENSE).

The two source files below are copied verbatim from Vitrine:
- `PlaylistAddSongs.x`
- `PlaylistAddSearch.x`

They are retained as an upstream source snapshot, not compiled by Chrome's current Theos target. They depend on Vitrine's internal `Core/SGCore.h`, `Redesigned/Kit/SGRKit.h`, `Redesigned/Kit/SGRRepaint.h`, and the full Vitrine playlist integration. The current Chrome target does not yet contain that complete dependency closure. Do not add these files to `ChromeSpotifyGlass_FILES` until the dependencies and target Spotify version have been integrated and verified.

The currently compiled `theos/ChromePlaylistAddSongs.x` is Chrome's separate visual adapter. It does not claim feature parity with Vitrine's complete playlist redesign.
