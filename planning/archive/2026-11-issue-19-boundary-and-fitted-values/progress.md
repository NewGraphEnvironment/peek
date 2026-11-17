# Progress — What a fit reports at a boundary, and what the boundary check reads with covariates (#19)

## Session 2026-11-16

- Plan-mode exploration — phases approved by user. The four gate decisions were asked and
  answered (each the recommended option); the slope rule replaced the issue's wording after a
  read-only probe showed it could not separate a runaway slope from one near zero
  (`findings.md`).
- Created branch `19-what-a-fit-reports-at-a-boundary-and-wha` off origin/main (`603aeb5`)
- Scaffolded PWF baseline from issue #19 with approved phases
- Plan review spawned in the background at 20:39 UTC (a `Plan` agent; its findings go to
  `planning/active/review-plan.md` when they arrive)
- Phase 1: tests written first and run against `main`'s code (`R/` at `603aeb5`). Red, 10:
  - `test-pk_diag_boundary.R`: each slope has a row; a row does not depend on units; a slope
    fails above the limit; a slope with no standard error fails; a factor has a row per column;
    detection's standard deviation is over visits made
  - `test-pk_fit_occupancy.R`: a parameter on the boundary reports no interval; a factor level
    detected at every visit; a covariate that splits the sites
  - `test-fit-object.R`: `predict()` returns the estimates row at a boundary too
  Green on `main`, as they should be (they hold behaviour that stays): the headline row with a
  factor (decision 3), a sound slope flat or steep, `predict()`'s own level.
  The units test passed vacuously at first (`NA` equal to `NA` with no third row); it now
  asserts the row exists.
- Finding from the fixtures: a factor level detected at every visit (`p = c(1, 0.4, 0.2)`,
  seed 42) comes back from `main` with every check passed and detection 0.95 with an interval
  from 1.8e-11 to 1. The slope rule reads 20.0 against 4.6 there.
- Phase 2: the change (`963c803`). Whole suite at 20:45 UTC: 115 tests, 2 red, both in
  `test-recovery-bundle.R` (the digest and the short run), as expected until the logged run
  rebuilds the bundle. Every recovery test passed, the standard designs included.
- Phase 3: roxygen for `?pk_diag_boundary`, `?pk_fit`, `?pk_fit_occupancy` (`1861f6e`).
  `pkgdown::check_pkgdown()` clean. Lints compared per file, linter and line against
  `origin/main`: 7 new, all `object_usage_linter` on internal names, the class of all 53 on
  `main` (lintr reads the installed package).
- Phase 4: the `split` design, measured on 1,000 surveys (seed 20261115) before its test was
  written: `boundary_slope: psi:elev` flagged 1.000, `boundary: psi` 0.649, `optimiser` 0.959,
  every check passed in none; detection bias +0.0005, coverage 0.953. Same run: `low_p`
  occupancy coverage 0.631 (was 0.916 logged), `small` 0.964 (was 0.986); `covariates` and
  `falling_p_by_pass` have no failed slope row. Ten mutation rows added (90 in all).
- 20:49 UTC: the plan review returned (`review-plan.md`). Its blocker reproduced at 20:50: the
  slope rule missed a runaway factor level (433 of 660 runaway fits flagged). The logged run
  started at 20:49 was stopped. The owner chose the fitted-value rule at the fit's level
  (649 of 660; 3 of 520 sound fits, 2 of them headline boundary fits; the gate question said 460, a miscount of the same rows). Rebuilt on it:
  `pk_diag_boundary()` returns `boundary_fitted` rows, `x_sd` is gone from the designs, the
  tests and mutation rows are rewritten (91 rows). `split` on 1,000 surveys: `boundary_fitted:
  psi` 1.000, `boundary: psi` 0.649; `covariates` and `falling_p_by_pass` unchanged.
- Logged run at `b395688`, 21:09 to 21:25 UTC, 0 errors, every standard design inside the bar
  (`data-raw/logs/recovery_run/20261116_03_recovery_run_occupancy.txt`). Standard designs:
  largest bias 0.007, lowest coverage 0.942, flagged at most 0.0005. Occupancy coverage that
  moved: `low_p` 0.9165 to 0.6350, `small` 0.986 to 0.9685, `rare` 0.9775 to 0.9635,
  `closure` 0.0525 and 0.5515 to 0.0290 and 0.5280, `falling_p` 0.9945 to 0.9905,
  `falling_p_by_pass` 0.954 to 0.9535. `split`: `boundary_fitted: psi` 1.000, `boundary: psi`
  0.658, `optimiser` 0.949; detection bias -0.00002, coverage 0.948. The plan review's own
  2,000-survey probe gave the same coverages. Bundle tests pass (4 of 4).
- Mutation table started 21:26 UTC at `5537348` (91 rows).
- Phase 5 while it ran: `research/recovery.md` (the boundary section, both rules' table, what
  the kept rule misses), `research/bayesian_alignment.md` (rows `se_delta` and
  `boundary_reads_headline` aligned, `estimate_at_mean` differs by design, 30 cited lines
  remapped from `origin/main`'s sources by content, three stale coverages corrected), the
  check's `owners` and its fixture gain `boundary_fitted`, the article and NEWS. The check
  passes on the uncommitted tree (21:27 UTC); its logged run waits for a committed tree.
  The article renders against the installed branch with every `stopifnot()` passing.
- Next: read the mutation table; the alignment check and its planted defects, logged
- `/code-check branch` moved ahead of the mutation table (a fix under `R/` after it costs the
  run again); the mutation run started at 21:26 was stopped for that. Round 1 (21:30 to 21:37
  UTC, `review-round1.md`): nine findings, none in the logic of `R/`. Taken, all nine: 520
  sound fits, not 460; a short-form line cite; two "In brief" paragraphs my edit had deleted,
  restored from `origin/main`; #11's paragraph; the second probe's code into `findings.md`;
  "above the mean elevation" now reads the design's own value; "eight checks of nine"; two
  test margins; and the blanking moved into `fit_checked()`, the one last step a
  `pk_fit_*()` calls, so a copied model cannot miss it. The logged run is owed again.
- Round 2 (21:39 to 21:47 UTC, `review-round2.md`): three findings. Two in `R/`, both fixed
  with tests: `predict()` with no rows of `newdata` raised on a flagged fit; a coefficient
  that is not a finite number raised in the `boundary_fitted` row. The third, a quadratic
  test no mutation could redden, led to a measurement (`findings.md`): the kept rule fails a
  sound steep effect fitted with a quadratic in 29 of 60 fits at 150 sites, and the plan
  blanked the whole parameter for it. Owner's third answer: blank per row. Built:
  `fitted_ratio()` is the one rule, read by the check and by `predict()`;
  `boundary_flagged()` reads the headline rows only. 93 mutation rows.
- Round 3 (22:20 to 22:28 UTC, `review-round3.md`), asked for the mechanism: one fact (what
  loses its interval, and on which row's verdict) is stated by hand in many places and
  executed in one, and it changed three times today. No finding in `R/`. Five in prose and
  planning text, all taken; its table lists every sentence the fact reaches with a verdict,
  and a grep for the superseded wordings (`boundary_slope`, `x_sd`, "SE x SD", "slope row",
  "parameter the boundary check flags", "any failed boundary row") over `R/`, `man/`,
  `vignettes/`, `NEWS.md`, `research/`, `data-raw/*.R`, `tests/`, `README.md` now returns
  nothing. That enumeration ends the review: three rounds, 17 findings, 17 taken.
- 22:37 UTC: `origin/main` had moved (#22 merged, PR #30), changing `R/recovery.R` and
  `data-raw/recovery_run.R`, so the mutation run just started was stopped and main merged
  first (`61b569c`). Conflicts in NEWS, the article, `research/recovery.md`,
  `research/bayesian_alignment.md` and two generated files: both issues' rows and sentences
  kept; #22's guard that every design runs the same number of checks now counts the checks
  every fit runs and the `boundary_fitted` rows apart. "What should change" is down to two
  rows in two issues.
- Logged run on the merged code, 22:39 to 22:55 UTC, at `61b569c`: 0 errors, every standard
  design inside the bar, every number as before the merge
  (`data-raw/logs/recovery_run/20261116_03_recovery_run_occupancy.txt`). The alignment check
  passes and the article renders against the installed branch.
- Next: the mutation table (96 rows), then the alignment check's logs, archive, PR
- Mutation table at `401dad3`, 22:55 to 23:43 UTC: 96 of 96 defects noticed, 116 of 123 tests
  red under at least one, the other 7 the classes with stated reasons
  (`data-raw/logs/recovery_run/20261116_03_recovery_mutate_occupancy.txt`). The alignment
  check passes from a committed tree (`..._check_boundary.txt`; #18's log of the day, which I
  had overwritten, restored from `main`), and its planted defects are 105 of 105 as expected
  after one case's expectation gained the second guard that now sees it.
- `main` merged twice more as #23 landed (`0636603`, `0edc83c`): nothing under `R/`, `tests/`
  or the mutation table changed, so the logged run and the table stand. #23's penalised-fit
  table reproduces `research/recovery.csv`, so it was run again on this code (23:53 to 00:19
  UTC, 12 designs, `20261116_04_recovery_run-penalised_occupancy.txt`): the unpenalised
  coverages moved where fits sit at the edge, and nothing else.
- `R CMD check`: 0 errors, 0 warnings, 1 note. PR #34 opened 2026-11-17 00:23 UTC.
- Review copy: https://claude.ai/artifact/LwWyJYNmecj9WYBNxHdQsT (vignettes/occupancy.Rmd)
