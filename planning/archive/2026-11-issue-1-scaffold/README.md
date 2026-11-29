## Outcome

Scaffolded `peek` to NGE package conventions from an empty repo. The repo had no commits, so a
root commit holding only `planning/` went straight to `main` first, to give the branch a base.
The branch adds:

- the package skeleton: DESCRIPTION with the tagline, MIT, testthat 3e, README, NEWS, hex sticker,
  and `dev/dev.R`;
- R-CMD-check and a pkgdown build that never deploys (`deploy: false`; the repo stays private,
  and Pages from a private repo is public);
- CITATION.cff, `inst/CITATION`, and the auto-update caller;
- CLAUDE.md built from the conventions repo's conventions with visibility `internal`. The no-upstream rule for the
  course it learned from moved into it from session memory.

Outside the branch: the first-user repo's issue 44–#47 were transferred here as #2–#5 and their references repointed,
The conventions repo's `ecosystem.yml` row went to the conventions repo's issue 868, and the "Protect main" convention
went to the conventions repo's issue 867, so peek has no ruleset for now.

Learned:

- testthat aborts on an empty test directory, so even a scaffold needs one real test. Here it
  holds the Description to the tagline.
- `pkgdown::check_pkgdown()` needs `url:` set in both `_pkgdown.yml` and DESCRIPTION, even for a
  site that never publishes.
- Off CI, pkgdown 2.2.0's `init_site()` sends `man/figures/logo.png` to realfavicongenerator.net
  whenever `pkgdown/favicon/` is absent. One local build here did that before the favicons were
  committed.
- `gh issue transfer` rewrites most qualified references to the moved issue in other bodies. It
  missed one, and bare `#N` references are not touched.

## Measurement

- `devtools::check()`: 0 errors, 0 warnings, 0 notes.
- 1 test passes; it fails with the tagline altered.
- `lintr`: 0 lints. `check_pkgdown()` is clean.
- A fresh-clone `R CMD check --as-cran` returns Status OK (code-check round 1).
- The the conventions repo registry check reports 0 problems with the row.
- Code-check took 3 rounds, with findings 0, 2 and 1, all fixed. It ended on an enumeration of the
  6 generated files, of which only the Rd had drifted.

## Owed

- The conventions repo `ecosystem.yml` PR merged
- Post-merge CI on peek `main`: R-CMD-check, pkgdown build (no deploy), update-citation-cff all green

Closed by: PR for branch `1-scaffold-peek-to-nge-package-conventions` (Fixes #1)
