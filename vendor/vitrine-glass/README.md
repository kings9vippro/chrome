# Vitrine Glass source snapshot

This directory contains selected source files copied from Vitrine at commit
`18b0f82b35febab571b759fdc3b224884b145772` (GPL-3.0).

Upstream: https://github.com/kings9vippro/vitrine

Chrome has a rootless Theos target under `theos/` and Chrome-owned UI components
under `Sources/ChromeGlass/`. The Vitrine snapshot in this directory is **not**
currently wired into the Theos target. The existing tab bar, snow effect, vector
glyphs and playlist-row adapter are Chrome-owned implementations; they are not
evidence that the Vitrine Glass runtime has been fully ported.

Vitrine's glass code depends on additional Core, Redesigned, Logos and
Spotify-specific runtime sources. Before integration, complete the dependency
closure and adapt all Spotify-specific call sites to Chrome. Do not compile the
snapshot as a standalone tweak or copy its hooks unchanged.

The source import is therefore a migration input, not a verified iOS build.
Recent GitHub Actions runs were cancelled before producing build results. Keep
the GPL-3.0 license and upstream attribution with redistributed derivatives.

No RipChroma binaries, certificates, provisioning profiles, private keys or
entitlement patches are included here.
