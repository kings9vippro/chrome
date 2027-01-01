# CHROME

CHROME is the integration workspace for the Vitrine-based Spotify customization project.

## Current status

This repository is a documentation and patch workspace, not a buildable Xcode or Theos project. A selected Vitrine Glass source snapshot is now vendored under [`vendor/vitrine-glass/`](vendor/vitrine-glass/), pinned to upstream commit `18b0f82b35febab571b759fdc3b224884b145772`. See its [integration notes](vendor/vitrine-glass/INTEGRATION.md) and [GPL attribution](vendor/vitrine-glass/NOTICE). The full Vitrine source is maintained separately. The consolidated AI & Listening and About attribution change is in [Vitrine PR #13](https://github.com/kings9vippro/vitrine/pull/13), currently draft and unmerged.

No CHROME IPA has been built or device-tested. See [the repository structure audit](docs/REPO-STRUCTURE-AUDIT.md), [source audit](docs/SOURCE-AUDIT.md), [feature matrix](docs/FEATURE-MERGE-MATRIX.md), [compatibility gate](docs/COMPATIBILITY-9.2.8.md), [performance HUD removal](docs/PERFORMANCE-HUD.md), [AI mode plan](docs/AI-MODE.md), [integration status](docs/INTEGRATION-STATUS.md), and [build/test plan](docs/BUILD-AND-TEST.md).
