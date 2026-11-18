# Code-check round 1, peek#21 (branch at 7a4e84e against 9d854e8)

Reviewed 2026-11-18 (UTC), in a detached worktree of 7a4e84e under the session scratchpad,
removed afterwards (`git worktree remove --force`). Nothing in the checkout was edited, staged
or run; this file is the only write.

## Checklist read

- `code-check-python.md`: in full (no Python in the diff; nothing applies).
- `code-check.md`: the prose of all 14 H3s under `## Mechanisms` (table rows skipped), plus
  "Documentation Staleness" and "An assertion that matches an interpolated value cannot see
  the claim around it". The other 12 standalone rules, the 6 Security and the 4 Spreadsheets
  and PDFs headings were not read (index line only): none names a shape this diff uses.
- `code-check-r.md`: 20 of its 122 headings read in full, the other 102 not (index line only). Read:
  "Read-back shape must match write-back shape"; "A `data-raw/` script must load the source
  tree, not the installed package"; "Tests that silently do not run"; "testthat counts an
  uncaught error under `error`, not `failed`"; "A `skip_if_not()` skips only its own
  `test_that()` block"; "`expect_gt()` and friends take no `info` argument"; "`$` on a list
  partial-matches, so a longer sibling key answers for a missing one"; "Inserting a helper
  between a roxygen block and its function rebinds `@export`"; "`paste()` with a zero-length
  argument returns length ONE, not zero"; "`identical()` on two reader results tests the
  reader, not the file"; "Under `R CMD check`, tests run from a temp dir against the INSTALLED
  package"; "A scalar helper called from `glue()` or `mutate()` recycles instead of erroring";
  "`vapply(..., USE.NAMES = FALSE)` strips ALL dimnames, row names included";
  "`expect_false(identical(x, y))` cannot fail when the two are different types"; "`tolerance`
  in testthat is RELATIVE, so it pins a published figure far more loosely than it looks";
  "`data.frame()` recycles a scalar against a zero-length column"; "Rscript reads a script as
  it runs, so never edit a script while a run of it is in flight"; "`system2(stdout = TRUE)`
  warns on a non-zero exit instead of raising, so a `tryCatch(error =)` around it never
  fires"; "`c(name = x)` keeps `x`'s own name, so a value from a named vector becomes
  `name.X`"; "`ifelse()` with an all-NA test returns a logical vector, whatever `yes` and `no`
  are".
- `code-check-shell.md`: no heading read (index only, all of them): the diff adds no shell.
- `code-check-spatial.md`: no heading read (index only, all of them): the diff uses no
  spatial library.

## Findings

- **[severity: fragile]** `R/pk_fit_occupancy.R:27-29` (and `man/pk_fit_occupancy.Rd`,
  `NEWS.md` line 10) — the rule is restated with one of its two conditions. `?pk_fit_occupancy`
  says "Where no site was visited after its first detection, as when a protocol stops at a
  detection, its row says it was not run", and NEWS says the same. The code
  (`occupancy_stopped()`, `R/pk_fit_occupancy.R:517-520`) also needs a site with an occasion
  left after its first detection (`any(after)`), and `?pk_diag_gof` states both halves. The
  short form is true of a survey with every visit made and no detection before the last
  occasion (or no detection at all), and there the check runs. Measured: 40 sites x 3 visits,
  every visit made, 12 detections all on occasion 3: `occupancy_stopped()` is FALSE and
  `pk_fit_occupancy(y, nsim = 9)` returns a `gof` row with a p-value (0.1, "chi-square 31.3,
  ..."), not "not run". Small, and only at a degenerate edge: the fix is the second clause
  ("and some site had an occasion left") in those two sentences, as `?pk_diag_gof` has it. It
  is the one place the public text says something the code does not do; every other roxygen
  sentence the diff adds was read against the code and holds.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

Nothing else. No bug found in the rule's implementation, the scenario, the logged-run script,
the tables script, the mutation rows or the tests.

## What was probed, and what it showed

Each of these was run, in the worktree copy or on copies of it, not read off the code.

- **`occupancy_after_detection()` / `occupancy_stopped()` on odd histories.** One column
  (FALSE), one row (`c(0, 1, NA)` is TRUE, as the rule says), 1 x 1, all `NA` integer and
  logical, zero rows, zero columns (all FALSE, no error or warning), double and logical
  storage (same answers as integer), a matrix with dimnames (the result keeps `dim` and
  `dimnames`, nothing else), a matrix carrying `truth` (the attribute does not reach the
  result). `gof_skip()` and `pk_diag_gof()` on a fit of a history with row and column names
  return the not-run row.
- **`y[occupancy_after_detection(y)] <- NA_integer_`** keeps the matrix integer, with its
  `dim` and its `truth` attribute whole.
- **The six new mutation rows.** Each source text occurs once in its file (as does every one
  of the 232 rows' sources at 7a4e84e, each row's edits apply in sequence, and every mutated
  file still parses, so no existing row was broken by this diff). On an unpatched copy
  `test-pk_diag_gof.R` is 15 tests, 0 failed, 0 errors, 0 skipped. Patched copies, by the
  script's own count (`failed > 0 | error`):

  | row | `pk_diag_gof` | the two gof blocks of `recovery-occupancy` |
  |---|---|---|
  | `gof-skip-never` | red: "where visits stopped at a detection the check is not run..." | red: "the goodness-of-fit check rejects rarely..." |
  | `gof-skip-any-missing` | red: "a simulated survey has the data's own visits missing...", "a stopping rule is read from the history..." | red: "the stopping rule is applied to a scenario that names it..." (the `drops` and `covariates` designs) |
  | `gof-skip-only-pure` | red: "a stopping rule is read from the history..." | green (not named by the row) |
  | `gof-skip-none-left` | red: "a stopping rule is read from the history..." | green (not named by the row) |
  | `gof-skip-default` | red: "a fit of any other class has a check that applies" | not run |
  | `gof-scenario-no-stop` | red: "where visits stopped at a detection the check is not run..." | red: both blocks |

  The `recovery-occupancy` column is from a copy whose test file was cut to its last two
  `test_that()` blocks (71 s unpatched, 2 tests, 0 failed), not the whole 20-minute file. So
  every row is noticed by a test file it names, and each of the six new or changed test blocks
  in those two files turns red under at least one row. The red blocks were read by name, not
  by failure message. The changed block of `test-recovery-bundle.R` could not be shown red or
  green this way: it needs the rebuilt bundle.
- **`data-raw/recovery_run.R`'s gof block**, evaluated from the script's own parsed
  expressions with 3 surveys and 5 simulated surveys a scenario: `stop` is logical, `datasets`,
  `nsim` and `ran` integer, `rejected` and `median_p` double with `NA` on `stops` only, and the
  log line for `stops` reads "the check was not run on any of 3 surveys". On that frame every
  new assertion of `test-recovery-bundle.R` holds (the `stop` field loop, `ran` against
  `ifelse(stop, 0L, datasets)`, the two `is.na()` comparisons), with `expect_identical`'s
  types. The bundle takes this in-memory frame, not the CSV, so the CSV's types do not reach
  those assertions.
- **The CSV round trip.** `keep_others()` over the committed 12-column
  `research/recovery_gof.csv` writes the 14-column file (the old rows are all occupancy's, so
  nothing is bound to them); `stops` is written `...,TRUE,3,5,0,,`; read back, `stop` is
  logical, `ran` integer, `rejected` and `median_p` `NA`; a second write gives the same frame.
  `data-raw/recovery_tables.R`'s `gof` table on the read-back file gives `| ... | 3 | 0 | 5 |
  not run |  |` for `stops` and the old rows as before.
- **The first four scenarios' numbers do not move.** `stops` is last under one `set.seed()`,
  `gof_skip()` draws nothing (the test holds `.Random.seed` unchanged), and no non-stopping
  scenario or recovery design shows the pattern, so the rates in the rebuilt CSV for `holds`,
  `differs`, `differs_strongly` and `closure` are the ones committed.
- **Readers of the scenarios and of the gof row.** The committed article
  (`vignettes/occupancy.Rmd` at 7a4e84e) reads `b$gof` by scenario name for four names, and
  its guards (`all(g$turnover[g$scenario != "closure"] == 0)`, `all(g$datasets ==
  g$datasets[1])`) hold on a five-row frame with `NA` rates on `stops`, so a rebuilt bundle
  does not stop that render. `recovery_fingerprint()` runs the check on `camera_weeks`, which
  has no visit missing, so its `gof` row still has a p-value. `recovery_run()`,
  `boundary_flagged()`, `state_checked()` and `print.pk_fit()` already read `pass = NA` as not
  run. `data-raw/bayesian_alignment_check.R`: every anchor line in the three changed `R/`
  files is still one whole line there once, and its word counts over the model's code lines
  are unchanged (`aic` 4, `c.?hat` 1, `penal|prior|occuPEN` 0); its `file:line` numbers are
  the known item.
- **Docs and namespace.** `roxygen2::roxygenise()` in the copy changes nothing (`NAMESPACE`
  and `man/` match the source; both new `S3method(gof_skip, ...)` lines are there and no
  export moved), and `pkgdown::check_pkgdown()` reports no problems.

## Not a finding, said because it was asked

`keep_others()` binds another model's old rows with `others[names(new)]`, which stops on a
column the old file does not have. It cannot fire here (the file holds occupancy's rows only),
and it is as it was before this branch: the first run after a second model's rows exist and a
column is added would stop at that write, after the three CSVs before it were written.
