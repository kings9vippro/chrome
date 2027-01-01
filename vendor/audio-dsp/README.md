# Third-party audio DSP dependencies

Vendored components:
- libbs2b (MIT), Bauer stereo-to-binaural headphone crossfeed. Upstream revision: 5ca2d59888df047f1e4b028e3a2fd5be8b5a7277.
- Signalsmith Stretch (MIT), C++ pitch/time stretching. Upstream revision: 88061fd4eda56a2353c5d65c74aa3f4ccf76f9da.
- Signalsmith Linear (MIT), header-only FFT/STFT dependency required by Signalsmith Stretch. Upstream revision: 7bb1c8f36794d6980080ce817c91f8da8fe56a66.

Chroma (skopevoj/spoti.pw) currently uses PolyForm Strict 1.0.0. Its README states current source may not be modified, reused in other projects, or redistributed. No Chroma source is copied here. It may be consulted for high-level research only; Chrome's implementation must be independently written.

Monocypher is stated by its official website to be CC0-1.0 (alternatively BSD-2-Clause), but is not included or linked because Chrome currently has no justified cryptographic use case.

These are source snapshots, not yet a complete user-facing Spotify audio feature. Stretch still needs an adapter and a supported runtime audio-pipeline connection. No protected Spotify cache, DRM, account tokens, or entitlement paths are accessed.
