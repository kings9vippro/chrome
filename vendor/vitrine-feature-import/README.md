# Vitrine Playlist + Pixie source import

- Upstream repository: https://github.com/kings9vippro/vitrine
- Pinned upstream revision: `18b0f82b35febab571b759fdc3b224884b145772`
- Source license: GPL-3.0 (see `LICENSE` in this directory).

## What was copied

The files under `tweak/Sources/Native/Playlist/`, `tweak/Sources/Redesigned/Playlist/`, `tweak/Sources/Redesigned/Kit/SGRDownload.*`, and `tweak/Sources/Shared/Pixie/` were copied verbatim from the pinned upstream revision. The adjacent `Shared/ModelDownload/` files were also copied as part of the same source snapshot; they are Vitrine model-download support, not the Spotify music Download Center.

## Important integration status

This is a verbatim source import only. These files have **not** been added to `theos/Makefile` and are not compiled into Chrome. Vitrine source depends on additional Core, Settings, Redesigned/Kit, Spotify runtime classes and exported symbols. Copying the files does not resolve those dependencies or make the features operational.

The Pixie Download Center source calls Vitrine/Pixie symbols such as `SAPCreateOfflineLibrary` and `SAPCreateDownloadsSettings`. Those implementations are not provided by this small import. The import intentionally excludes cache extraction, media unsealing/decryption, key capture, protected-media export and entitlement/offline-flag patching. It therefore does not provide an independent Spotify DRM circumvention or file-export implementation.

## Build status

No compile or device test is claimed for this source-only import. It must not be added to the active tweak target until the missing dependency closure is reviewed and a compatible, supported adapter is prepared. Keep the GPL-3.0 license and upstream attribution with redistributed derivatives.
