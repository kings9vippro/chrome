# AI & Listening hub implementation

Updated: 2027-01-01

## Consolidated source change

The combined implementation is in the Vitrine upstream repository:

- Branch: `chrome/ai-listening-final`
- Commit: `1dbcc5a253b5b7a8ae0699452ee6833bb504ec81`
- Draft PR: https://github.com/kings9vippro/vitrine/pull/13

The earlier draft PRs #10, #11 and #12 were closed as superseded by #13. None of them was merged.

## What changed

- Adds one **AI & Listening** entry under More.
- Routes to existing AI DJ, Lyrics & translation, AI provider keys and Listening statistics pages.
- Removes duplicate standalone DJ and Lyrics rows from Screens.
- Restores the Lyrics look summary and removes the duplicate Advanced API keys row.
- Adds the nine new AI & Listening strings to all 13 supported language tables.
- Adds a compact Developer row to About, showing “Phạm Anh Khôi”, and localizes its label in all 13 languages.
- Reuses existing page factories; no second AI backend, translator, DJ engine or listening-statistics engine is introduced.

## Scope and safety

The changes are limited to settings navigation, About presentation and localization. They do not modify Spotify authentication, account responses, Premium state, advertising, offline-download implementation or binary patching. They do not claim to remove the Metal Performance HUD.

## Validation status

- Verified the Lyrics summary uses the existing stored Redesigned UI accessor.
- Verified the duplicate API keys row is removed while the AI providers & keys route remains.
- Parsed all 13 language tables: 2,943 entries each, no malformed rows and no duplicate English keys.
- PR #13 is draft and unmerged.
- No full `make check`, Theos/Xcode build, CI run, Simulator screenshot or device test has been completed.
- Vitrine’s Checks workflow is currently disabled manually. Keep PR #13 unmerged until CI/build/device validation is available.
