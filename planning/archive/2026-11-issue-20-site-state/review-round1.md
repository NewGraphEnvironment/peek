# Code-check round 1: peek#20, `fit$states$site`

Reviewed `git diff f3ccce626ae6142405dd84c96634b56dbb6d4d44...HEAD` at 25cd19c, in a detached
worktree of HEAD (not the checkout). Nothing in the checkout was touched except this file.

## Checklist read

- `INDEX.md`: in full.
- `code-check-python.md`: in full.
- `code-check.md`: the prose of all 14 H3s under `## Mechanisms` (table rows skipped). Of the
  other 24 H3s (Rules that stand alone, Security, Spreadsheets and PDFs), index line only: 24
  not read in full.
- `code-check-r.md`, read in full: "`tolerance` in testthat is RELATIVE…", "`$` on a list
  partial-matches…", "`expect_gt()` and friends take no `info` argument", "A `for` loop that
  builds `aes()` captures the loop variable lazily", "`data.frame()` recycles a scalar against
  a zero-length column", "Under `R CMD check`, tests run from a temp dir against the INSTALLED
  package", "`ifelse()` with an all-NA test returns a logical vector…", "A duplicate knitr
  chunk label fails the build…", "`vapply(..., USE.NAMES = FALSE)` strips ALL dimnames…", "A
  `data-raw/` script must load the source tree…", "`unlist()` prefixes a `split()` group's
  name…", "testthat counts an uncaught error under `error`, not `failed`", "`c(name = x)` keeps
  `x`'s own name…", "Moving prose into a code chunk hides it…". 14 read, 108 not (index line
  only).
- `code-check-shell.md`: no heading names a shape this diff uses (the diff adds no shell). 0
  read, 72 not.
- `code-check-spatial.md`: no heading applies (no spatial code). 0 read, 94 not.

## What was checked, and how

Run in the copy, not read off the diff:

- **The value.** `fit$states$site$estimate` equals `unmarked::bup(unmarked::ranef())` to 1e-16
  on a fit with covariates on both parts, 20% of visits missing and two sites with no visit; the
  `site` column skips exactly those two rows of `y`.
- **The interval.** The delta-method standard error from a central-difference Jacobian of the
  state's logit in all four coefficients matches `se` to 3e-11 on the same fit, so the exact
  gradient (`-rowsum(d$p$x * plogis(eta_p), …)`, zero rows for visits not made) is right.
- **Empty and full cases.** A history with no detection at all returns a fit (a row, not an
  error): `out[detected, ] <- data.frame(…)` with no detected site is a no-op, every state is
  4.6e-07 with no interval, and `sites_with_detection` fails as a row. A history with a
  detection at every site gives 1, 0, 1, 1 throughout.
- **The attributes** (`link`, `known`, `parameters`, `inputs`) are gone from the returned table.
- **The harness.** Every design run at 30 surveys returns a `states` row with the truth the
  formula gives by hand (camera_weeks 0.0545, drops 0.1126 over its 4, 5 and 6 visits, so the
  `truth` attribute survives the `NA` assignment). `units[[r]] <- NULL` for a survey with no
  undetected unit shortens the list but only ever ahead of the entries still to be written, so
  no survey's row is lost or moved (the stub test with `none_every = 5` gives n = 320).
- **Tests.** `pk_fit_occupancy`, `fit-object` and `recovery` files: 72 tests, 0 failed, 0 errors,
  0 skipped, with `NOT_CRAN=true`.
- **Mutation rows.** All 118 rows' sources are found exactly once and no id repeats. Run by id
  with `data-raw/recovery_mutate.R`, 16 of the 22 new rows, each NOTICED: `state-all-visits`,
  `state-gradient-sign`, `state-gradient-psi-only`, `state-stuck-kept`, `state-inputs-ignored`,
  `state-known-blanked`, `state-attributes-left`, `state-unchecked`, `state-site-shifted`,
  `states-calibration-truth`, `states-na-covers`, `design-state-first-visit`,
  `design-state-lazy`, `design-truth-all-visits`, `design-truth-by-position`,
  `design-detected-truth`. The unmutated baseline of those runs was clean, the full
  `recovery-occupancy` file included (76 tests, 0 failed, 0 errors, 0 skipped). Not run:
  `state-detected-estimated`, `state-boundary-kept`, `states-detected-counted`, and the three
  that name `recovery-bundle` (`states-rule-no-calibration`, `states-rule-no-coverage`,
  `states-not-returned`), whose baseline is red until the logged run is redone.
- **The article** renders against the branch installed in a temporary library; the new guards
  hold (92 sites with no detection, 24 above 0.1), the figure draws, and no chunk label repeats.
- `devtools::document()` changes nothing, and `pkgdown::check_pkgdown()` reports no problems.
- The alignment check's tripwire counts still hold against the code (`aic` 4 lines, c-hat 1,
  penalty and prior 0), and its new `no_site_state` text is on one line of
  `R/pk_fit_occupancy.R`.

## Findings

No defect in the code under `R/`, the harness, the logged-run script, the tests or the mutation
rows. Three statements in prose are wrong or unheld:

- **[severity: fragile]** research/bayesian_alignment.md:174 — "At a boundary fit the value is 1
  at every site and it reports no interval" is true of one boundary only, occupancy fitted at 1.
  The branch's own test of a fit flagged by detection alone (`pk_sim_occupancy(100, 3, psi = 0.5,
  p = 1)`, seed 66) gives every site with no detection 6.4e-70, not 1, and a history with no
  detection (occupancy at 0) gives 4.6e-07. A site with a detection also keeps its interval (1 to
  1) in every such fit. The roxygen of `pk_fit_occupancy()` says it correctly ("Where occupancy
  is fitted at 1, every site's probability is 1"; "a site with no detection … has no standard
  error or interval"); the review's sentence is the wider one, and peek#11 to peek#14 are told to
  read it before copying the pattern. The phrase was carried over from the row as it stood before
  this branch, when it described what an issue would have to handle; it now describes what the
  code does.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** vignettes/occupancy.Rmd:383 and :394 — "eight empty visits" (twice) and
  "its 95% interval" are typed into the prose and the caption, and no `stopifnot()` holds them.
  The `state-guards` chunk holds the counts (`n_empty`, `n_likely`) and that every probability is
  below its occupancy, but not `ncol(y2) == 8`, nor that every site with no detection had all
  eight visits, nor `fit2$level == 0.95`; `covariate-guards` holds only that `days` is shaped
  like `y2`. The article is right today (rendered and read). Change the survey in
  `covariate-sim` to another number of visits and it builds with the wrong word, which is the
  case the repo's rule for an article's numbers exists for (the article already has
  `number_words` for this).
  - **Rule:** code-check.md "One fact derived twice"

- **[severity: fragile]** R/fit-object.R:80 — the comment says a model builds the table "with
  three attributes" and then lists four (`link`, `known`, `parameters`, `inputs`); `CLAUDE.md`
  says four, and the code reads and removes four. A model copying the pattern from this comment
  counts wrong. Comment only: nothing runs differently.
  - **Rule:** code-check.md "Documentation Staleness"
