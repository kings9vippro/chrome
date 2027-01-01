# Vitrine source

Canonical upstream: https://github.com/kings9vippro/vitrine

Pinned Vitrine `main` revision reviewed for this integration: `18b0f82b35febab571b759fdc3b224884b145772`.

To materialize the full upstream source locally:

```sh
git submodule add https://github.com/kings9vippro/vitrine.git upstream/vitrine
git -C upstream/vitrine checkout 984c25ef5273fecb7db65333c3788e5af6a29cf4
```

The GitHub Contents/Git Data integration used for this change does not accept the upstream repository's commit as a gitlink target. The repository therefore keeps an explicit pinned source reference and does not pretend that the full upstream source has already been copied into this repository. The actual source remains available at the canonical upstream URL.
