# AI & Listening hub implementation

Updated: 2026-12-31

## Source change

A first source-level implementation is available in the Vitrine upstream repository:

- Branch: `chrome/ai-listening-hub`
- Commit: `7b21f36d1ef9d98ae8f9ba8acd2eda1ec33ba907`
- Draft PR: https://github.com/kings9vippro/vitrine/pull/10
- Changed file: `tweak/Sources/App/ModSettings.x`

## What changed

- Adds a single **AI & Listening** entry under More.
- The hub routes to existing AI DJ, Lyrics & translation, AI provider keys, and Listening statistics settings pages.
- Removes the duplicate standalone DJ and Lyrics rows from Screens.
- Reuses existing page factories. It does not create a new AI backend, translator, DJ engine, or listening-statistics engine.

## Scope and safety

This change does not modify Spotify authentication, account responses, Premium state, advertising, offline-download implementation, or binary patching. It does not claim to remove the Metal Performance HUD.

## Validation status

- Source-level anchor and routing checks passed.
- The diff is 21 additions and 7 deletions in one source file.
- Not compiled with Theos/Xcode.
- Not installed or tested on device.
- Keep the upstream pull request in draft until the supported build and device test matrix is run.
