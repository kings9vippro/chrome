# Vitrine Glass source snapshot

This directory contains source files copied from the Vitrine repository at commit
`18b0f82b35febab571b759fdc3b224884b145772` (GPL-3.0).

Upstream: https://github.com/kings9vippro/vitrine

The files are preserved under their upstream relative paths where practical. They are
not yet wired into a Chrome build target. Chrome currently has no Xcode project or
Theos Makefile, so this import is a source-integration step, not a verified iOS build.

Do not compile or ship this snapshot as a standalone tweak: Vitrine's glass implementation
depends on additional Core, Redesigned, and Logos sources from the same upstream revision.
Before integration, port the dependency closure and adapt Spotify-specific call sites to
Chrome. Keep the GPL-3.0 license and upstream attribution with redistributed derivatives.

No RipChroma binaries, certificates, provisioning profiles, private keys, or entitlement
patches are included here.
