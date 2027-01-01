# AI & Listening hub implementation

Updated: 2027-01-01

## Source changes

The implementation is in the Vitrine upstream repository, not copied into this CHROME documentation repository:

- Initial branch: `chrome/ai-listening-hub`
- Initial commit: `7b21f36d1ef9d98ae8f9ba8acd2eda1ec33ba907`
- Initial draft PR: https://github.com/kings9vippro/vitrine/pull/10
- Follow-up branch: `chrome/ai-listening-polish`
- Latest verified follow-up commit: `04b8e3fa66a7f8118f0c6e496c2aa3097d5b1253`
- Follow-up draft PR: https://github.com/kings9vippro/vitrine/pull/11

## What changed

- Adds one **AI & Listening** entry under More.
- Routes to existing AI DJ, Lyrics & translation, AI provider keys and Listening statistics pages.
- Removes duplicate standalone DJ and Lyrics navigation rows from Screens.
- Restores the Lyrics look summary and removes the duplicate Advanced API keys row.
- Adds the nine new UI strings to all 13 supported language tables.
- Reuses existing page factories; no second AI backend, translator, DJ engine or listening-statistics engine is introduced.

## Scope and safety

The changes are limited to settings navigation, display and localization. They do not modify Spotify authentication, account responses, Premium state, advertising, offline-download implementation or binary patching. They do not claim to remove the Metal Performance HUD.

## Validation status

- Verified the relevant page factory references and the stored Redesigned UI accessor in the source branch.
- Verified all nine new strings exist in all 13 language tables.
- PR #10 and PR #11 remain draft and unmerged; neither is part of Vitrine `main`.
- No GitHub Actions run was returned; the Vitrine `Checks` workflow is currently `disabled_manually`.
- No Theos/Xcode build, full `make check`, or device test has been completed. Keep both PRs unmerged until these checks pass.
