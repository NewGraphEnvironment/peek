# Code check, round 2: peek#21 at adb5dbf against 9d854e8

Reviewed 2026-11-18, 16:33 to 16:45 UTC. Everything run was run in a detached worktree of
adb5dbf under the session scratchpad, removed afterwards. Nothing in the checkout was edited,
staged or run; this file is the only thing written there.

## Checklist read

- `code-check-python.md`: in full.
- `code-check-r.md`: 12 of 122 headings read in full: "A `data-raw/` script must load the
  source tree, not the installed package"; "Tests that silently do not run"; "testthat counts
  an uncaught error under `error`, not `failed`"; "A `skip_if_not()` skips only its own
  `test_that()` block"; "`expect_gt()` and friends take no `info` argument"; "Inserting a
  helper between a roxygen block and its function rebinds `@export`"; "Under `R CMD check`,
  tests run from a temp dir against the INSTALLED package"; "`ifelse()` with an all-NA test
  returns a logical vector, whatever `yes` and `no` are"; "`data.frame()` recycles a scalar
  against a zero-length column"; "`expect_false(identical(x, y))` cannot fail when the two are
  different types"; "Rscript reads a script as it runs, so never edit a script while a run of
  it is in flight"; "Read-back shape must match write-back shape". The other 110 were read as
  index lines only.
- `code-check-shell.md`: 0 of 72 read in full (the diff holds no shell); index lines only.
- `code-check-spatial.md`: 0 of 94 read in full (nothing spatial in the diff); index lines only.
- `code-check.md`: the prose of all 14 headings under `## Mechanisms` (table rows skipped),
  and 4 of the 24 headings after it in full: "Do not edit files a long test run is reading";
  "Documentation Staleness"; "An ordered dispatch makes severity ordering load-bearing, and
  nothing enforces it"; "An assertion that matches an interpolated value cannot see the claim
  around it". The other 20 were read as index lines only.

## Clean

No issues found.

Round 1's fix (adb5dbf) is right: `?pk_fit_occupancy` and NEWS now state both conditions, and
`roxygen2::roxygenise()` (7.3.3) on the commit leaves `man/` and `NAMESPACE` unchanged.

## What this round checked, and what it found

Each line is something round 1 did not cover. None is a finding.

**The rule and the code**

- **Branch order.** On a stopped survey `pk_fit_occupancy(y, nsim = 0)` gives
  `not run (nsim = 0)`, and `pk_diag_gof(fit)` on that fit then gives
  `not run: no site was visited after its first detection, and ...`. Both are not-run rows, so
  the order hides no verdict.
- **`fit$data$y` against the `y` passed.** A site with no visit has no detection, so its row of
  `occupancy_after_detection()` is all `FALSE` and it adds to neither `any()`. Dropping it
  cannot change the answer. Probed: three all-`NA` rows added to a stopped survey, 100 rows
  kept, the pattern read `TRUE` on both, the row not run.
- **No random draw.** `gof_skip()` draws nothing and returns `NULL` on any history with no
  missing visit, so the four earlier scenarios and every pre-existing seeded count are where
  they were. Measured at full size: the rebuilt `recovery_gof.csv` has 0.04, 0.545, 1 and 0.13
  (median p 0.5, 0.04, 0.01, 0.27) for the first four scenarios, the committed values exactly.
  So "`stops` is last, so the scenarios before it draw the surveys they always drew" holds.
- **Every sentence that restates the rule** was read against
  `any(after) && !any(after & !is.na(y))`: the two roxygen paragraphs, the three code comments
  in `R/pk_fit_occupancy.R`, the comment in `R/recovery-occupancy.R`, the comment block in
  `data-raw/recovery_run.R`, the test comments, the six rows' `what`, NEWS and the CLAUDE.md
  sentence. Each is true of the code. The `note` gives one condition and the reason; it is
  only ever written on a fit where both hold.

**The tests**

- **`the stopping rule is applied to a scenario that names it, and to no other survey`.** Its
  `after` is written out in the test, not called from the package, and is computed from the
  masked history. It can disagree with the function: masking the detection too, masking
  nothing, or masking from one visit later each leave `is.na(y)` different from it. Run in the
  copy on that one block: green as committed, 2 failures under `gof-skip-any-missing` (the
  `drops` and `covariates` designs), 1 under `gof-scenario-no-stop`.
- **No added test passes with the feature absent.** Each new block is turned red by a row:
  the three in `test-pk_diag_gof.R` (round 1), and both in `test-recovery-occupancy.R` (above,
  and the `stops` count of 40 under `gof-skip-never` by the path round 1 showed red).
- **Seeds.** Every block that draws sets its own seed first, and `p_values()` sets 61 on each
  call as `rejected()` did, so 0, 15 and 4 of 40 cannot have moved.
- **`test-pk_diag_gof.R`** at adb5dbf, `NOT_CRAN=true`: 15 tests, 72 expectations, 0 failed,
  0 errors, 0 skipped.
- **`test-recovery-bundle.R`'s new assertions** read the bundle through `system.file()` and the
  installed scenarios, so they run the same under `R CMD check` with `NOT_CRAN` set. On the
  bundle the in-flight run has since written (read only): `gof_scenarios` identical, the three
  new assertions `TRUE`, `ran` integer 200, 200, 200, 200, 0.

**The scripts**

- **`data-raw/recovery_run.R`.** Its goodness-of-fit block was run as written at 3 surveys a
  scenario: `ran` is integer, `stop` logical, `rejected` and `median_p` are `NA` for `stops`
  only, and the three log lines print. The full-size log reads
  `the check was not run on any of 200 surveys` for `stops`.
- **`data-raw/recovery_tables.R`** on the rebuilt CSVs, in the copy: 8 tables rewritten, the
  `gof` table gains `the check ran on` and a fifth row ending `| 200 |   0 | 99 | not run |  |`.
  The header is regenerated between the markers, so nothing in `research/recovery.md` is typed.
- **What else reads the scenarios or the row.** `vignettes/occupancy.Rmd` as committed reads
  `b$gof` by scenario name and its `stopifnot()`s hold with a fifth row.
  `data-raw/bayesian_alignment_check.R`: every anchor on a changed file is still one whole
  line there once, and its word counts are unmoved (0 for a prior or penalty, 1 for c-hat).
  `print.pk_fit()`, `recovery_run()`'s `ran` and `recovery_fingerprint()` read the row as before.

## Notes for the author (not findings)

- **The bundle names 7a4e84e, the tip's parent.** The run started at 16:15:49 UTC on 7a4e84e;
  adb5dbf changed roxygen and NEWS only. The code digest is the same at both
  (`b2e232d56a5b8087a4f939e50c1ccc5f`, computed at adb5dbf, equal to the log's and the
  bundle's), so the digest test passes and no re-run is needed. The article will print 7a4e84e.
- **`data-raw/recovery_mutate.R`'s header** says the peek#2 rows "follow the model's". The six
  new model rows now come after them.
- **The "no other survey" loop** can fail only through `drops` and `covariates`. The other ten
  designs and four scenarios have no missing visit, and no history without one can show the
  pattern. The claim it makes is true.
- **The `0` in the new table column is padded** (`|   0 |`): `md_table()` formats a numeric
  column to one width. It renders as `0`.

## Not checked

- "MacKenzie and Royle (2005) call this a removal design, and note that its data leave less to
  tell variation in detection from" (`?pk_fit_occupancy`, public) was not read against the
  paper: the Zotero connector had no credentials in this session.
- The whole of `test-recovery-occupancy.R` (20 minutes) and the mutation script were not run.
  The bundle and digest tests were not run as tests; their assertions were evaluated by hand
  on the rebuilt bundle, as above.
- The uncommitted drafts (`vignettes/occupancy.Rmd`, `research/`) were not reviewed.
  `research/recovery.md`'s draft was read only to confirm it holds what two comments in the
  diff cite it for ("12 of 12", and the survey with fewer planned visits): it does.
