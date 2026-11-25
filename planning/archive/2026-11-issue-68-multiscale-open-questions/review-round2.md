# Code-check round 2: the whole branch, with the round 1 fix and the floor's commit read first

Reviewed `80ee7425a1a71f614509f6c51744724359bd6b46` against its merge-base `d13a138`, in two
clones of my own under `$TMPDIR` (each in a directory named `peek`). Nothing was edited, staged
or run in the checkout under review; this file is the only write there. Started
2026-11-25T18:17Z, written 18:40Z, on the Apple M4 Max (R 4.5.2, Accelerate BLAS), the machine
the bundles name.

## Checklist read

- `code-check-python.md`: in full.
- `code-check.md`: the prose of all 14 H3 under `## Mechanisms` (table rows skipped), and 3 of
  the 14 standalone rules ("Do not edit files a long test run is reading", "Documentation
  Staleness", "An assertion that matches an interpolated value cannot see the claim around
  it"). Not read: 11 standalone, 6 Security, 4 Spreadsheets and PDFs (21 of 38).
- `code-check-r.md`: 21 of 132 headings. Seven in full, evidence included: "A `data-raw/`
  script must load the source tree, not the installed package"; "Tests that silently do not
  run"; "testthat counts an uncaught error under `error`, not `failed`"; "A `skip_if_not()`
  skips only its own `test_that()` block"; "Under `R CMD check`, tests run from a temp dir
  against the INSTALLED package"; "`tolerance` in testthat is RELATIVE…"; "A design matrix does
  not hold everything a formula says". Fourteen read as their rule, without their evidence
  blocks: "`system2(stdout = TRUE)` warns on a non-zero exit…"; "`clusterApply()` returns
  `NULL` for no tasks…"; "`c(name = x)` keeps `x`'s own name…"; "Rscript reads a script as it
  runs…"; "`ifelse()` with an all-NA test…"; "Numeric routines that err at their edge, and
  `round()`"; "`vapply(..., USE.NAMES = FALSE)` strips ALL dimnames…"; "`[[` on a named ATOMIC
  vector with an absent key…"; "`identical(-0, 0)` is TRUE in R…"; "Regenerated binaries churn
  git even when nothing changed"; "`expect_gt()` and friends take no `info` argument"; "A
  `pkg::` call in a test passes `devtools::test()`…"; "Forked `parallel::mclapply()` workers
  segfault…"; "`data.frame()` recycles a scalar against a zero-length column". Not read: 111.
- `code-check-shell.md`: 0 of 75 (index only; the diff has no shell script).
- `code-check-spatial.md`: 0 of 98 (index only; the diff has no spatial code).

## Findings

No bug found. Three fragile points: one test assertion that reads the machine's arithmetic,
and two places where a statement was left behind by the floor's commit.

- **[severity: fragile]** `tests/testthat/test-pk_fit_multiscale.R:604` —
  `expect_gt(top - min(short), 0.2)` asserts how far short of the maximum a search on the
  uncentred quadratic, as written, stops. That number is where an ill-conditioned BFGS search
  happens to end, and it moves with the last bits of a matrix product. It is not a property of
  the survey or of the package. The assertion was added in `8ddc681`; it has only ever run on
  this machine's Accelerate BLAS, and this branch has no CI run yet (`gh run list --branch`
  is empty; the check runs on `ubuntu-24.04`).
  - Measured in the clone, same machine, same R, same two surveys (seeds 30 and 71), `top` less
    each start's end, with only the matrix product changed:

    | matrix product | seed 30: from zero / from data | seed 71: from zero / from data | asserted, seed 30 / 71 |
    |---|---|---|---|
    | Accelerate (as the test was written) | 0.4731 / 0.2332 | 0.2015 / 0.5554 | 0.473 / 0.555 |
    | R's own (`options(matprod = "internal")`) | 0.4731 / 0.2675 | 0.0764 / 0.0336 | 0.473 / **0.076** |
    | R's reference BLAS (`libRblas.0.dylib`, one process, by `DYLD_LIBRARY_PATH`) | 0.4731 / 0.3328 | 0.0194 / 0.0972 | 0.473 / **0.097** |

  - The test file run whole under each: Accelerate, 56 tests, 0 failed. `matprod =
    "internal"`: 1 failed, this line (`0.08 <= 0.20`). Reference BLAS: 2 failed, this line
    (`0.10 <= 0.20`) and line 380.
  - The control, so this is not over-read: line 380 (`scale()` against a covariate scaled by
    hand, `tolerance = 1e-8`) is not in the diff, and fails the same way at the merge-base
    under the reference BLAS (50 tests, 1 failed), while `main`'s R-CMD-check passed at
    `d13a138` (run 45635394188). So neither of my two arithmetics is the runner's, and I cannot
    say which way line 604 falls there. What is measured is that it falls both ways on one
    machine.
  - Everything else that test asserts has room. `abs(raw$loglik - top)` is 6.0e-08 on seed 30
    and at most 8.5e-13 on seed 71, against 1e-6, under all three. Under Accelerate and under
    the reference BLAS, `predict()`, the estimates and the site states differ from `poly()`'s
    by at most 2.2e-08 relative, against 1e-6, and the log-likelihood of the returned
    coefficients on the design as written by at most 1.9e-12, against 1e-8 (under `internal`
    those lines pass; their sizes were not printed). The seed-1607 test (start `data`, code 0,
    no failed check, theta 0.981) reads the same under both BLAS. By the numbers in the table,
    the row `ms-search-as-written` does not need line 604: on seed 71 the search the rule would
    keep, as written, is 0.034 short under `internal` and 0.019 under the reference BLAS, far
    over the 1e-6 of the line above it (derived, not planted).
  - **Rule:** none (candidate: an assertion on where an ill-conditioned optimiser stops is a
    reading of the machine's BLAS, so measure it under a second matrix product, such as
    `options(matprod = "internal")`, before fixing its threshold)

- **[severity: fragile]** `tests/testthat/test-recovery-multiscale.R:1-6` and `:20` — the
  file's header and its first test's name still say what was true before `80ee742`. "The
  designs, the rule that makes one standard and what each must show were fixed in peek#11's
  plan … before these results existed; the numbers the hard cases assert are from the first
  run of them (2026-11-18), each several Monte Carlo standard errors inside what is asserted."
  At this commit the rule's floor on site detection was chosen on results, by
  `recovery_floor_choose()` (the header of `R/recovery-multiscale.R` was given "but for one"
  for exactly this; the test file's was not); `long_weak` is marked hard by that floor, not by
  the plan, though the test at line 20 is named "the designs are the ones the plan fixed, each
  marked standard or hard"; and what `long_weak` must show, with its numbers, is from a run of
  2026-11-25. No failure follows. It is listed because the brief asks that every statement
  about the floor and about which designs are standard be true of the code.
  - **Rule:** code-check.md "Documentation Staleness"

- **[severity: fragile]** `data-raw/logs/multiscale_samples/README.md:32` and `:52` — the
  README now says two things about which run the bundle is from, and neither is true at this
  commit. Line 32, untouched by the rewrite: "`20261121_` is the run the bundle is from". Line
  52, added in `80ee742`: "The bundle is from a later run, made after the floor was applied".
  Read from the file: `inst/vignette-data/samples_multiscale.rds` has `built$date`
  `2026-11-23T16:34:32Z` and commit `050c61d`, which is the run logged as
  `20261123_i14_multiscale_samples_occupancy.txt`. The new sentence comes true when the bundle
  is rebuilt, and line 32 then contradicts it in the same file. No failure follows.
  - **Rule:** code-check.md "Documentation Staleness"

## What was checked and held

Run in the clones, so these are measurements.

- **The new hard case asserts what it measures, with room.**
  `peek:::recovery_run("multiscale", "long_weak", reps = 1000, seed = 20261115)`, 26 s:

  | number | measured (Monte Carlo error) | asserted | room |
  |---|---|---|---|
  | psi's bias | +0.0074 (0.0026) | under 0.015 in size; and the bar | 2.9 errors |
  | theta's, p's bias | +0.0008, -0.0014 | the bar (0.02) | 23 and 13 errors |
  | coverage of the three | 0.966, 0.954, 0.960 | the bar (0.90) | |
  | fits with a failed check | 0 of 1,000 | at most 0.01 | |
  | site state's bias | +0.0155 (0.0023) | over 0.005, under 0.03 | 4.6 and 6.4 errors |
  | site state's calibration | +0.0164 (0.0030) | over 0.005, under 0.03 | 3.9 and 4.6 errors |
  | site state's coverage | 0.968 | at least 0.93 | |
  | sample state | +0.0004, coverage 0.959, calibration +0.0004 | meets its rule | |
  | units with no interval | 0 and 0 | exactly 0 and 0 | |

  Every number in the test's comments is the number measured. The thinnest is psi at 2.9
  errors; the seed is fixed, so it moves only when the surveys or the fit do.
- **Which designs are standard.** A design's site detection, drawn 200 times each:
  `goby_like` 0.974, `balanced` 0.984, `theta_covariate` 0.982 to 0.990, `stop_after_positive`
  0.986, all at or over 0.96 in every draw; `long_weak` 0.837 ("84%", "0.84 here"). The two
  non-live tests of `test-recovery-multiscale.R` pass at this commit (run by `desc`).
- **The floor, the grid and the fallback, against the log.** The log
  `20261125_i68_multiscale_samples_occupancy.txt` was parsed: 42 kinds; `meets` is `margin >=
  0` in every row and is `estimates_meet & states_meet`; each margin and each `nearest`
  recomputed from the printed columns agrees (42 of 42 on `nearest`); and
  `recovery_floor_choose()` read on the parsed `grid` rows gives 0.96 with `qualified` FALSE,
  on the `context` rows 0.93 with `qualified` TRUE, as the log prints. At 0.96 with 35 sites
  the nearest number is the sample state's coverage, 0.891, with theta 0.855; with 40 sites
  the kind meets by 0.79 errors: what the comment in `R/recovery-multiscale.R`, the README and
  the commit say. The rule's code (`recovery_floor_multiscale`, `recovery_floor_choose()`) is
  the same at this commit as at `8429ed8`, where the grid was run; since then the fit's files
  changed only in help text.
- **The grid cells at the new floor are inside the rule, in both places that work it out.**
  The floor is now a value of the grid, so three `grid` and three `context` kinds sit exactly
  on `site_detection >= 0.96`, and the script and the bundle test each compute that detection
  for themselves. On this machine all six give exactly 0.96 both ways, with the script's mean
  over sites. For the runner's glibc, worked exactly: with two samples the power is `x * x`,
  the same everywhere, and with three the exact cube is 0.30 of a unit in the last place from
  a rounding boundary (0.17 for `0.4^3`), so a correctly rounded `pow()` gives 0.96 too.
- **Both scripts run end to end at this commit**, `reps` cut to 211 and committed in a clone:
  `multiscale_shared.R` (its survey is still inside the rule: site detection 0.984) and
  `multiscale_samples.R`, each exit 0. The five bundle tests were then run against the bundles
  they wrote: every expectation passed but `reps >= 10000`, the floor's test and the
  `in_rule` comparison at the six cells above included.
- **The rows added in the two commits plant what they say, and are noticed.** A static pass
  over all 580 rows: each edit is two different strings, the first found exactly once in its
  file, the planted file parses, and a test file matches `tests`. Run by id:
  `ms-search-rows-theta` and `ms-search-rows-p` (each 1 failed, in "the search on a design's
  form gives the coefficients and covariance…"), `ms-one-start` (7 failed; the rule's test and
  the seed-1607 test), `ms-keep-ignored` (6; the seed-1607 test), `ms-start-margin` (12),
  `ms-search-rows-all` (6): 6 of 6 noticed. `ms-rule-detected` and `ms-design-hard-weak`
  were planted in a clone and the two non-live tests run by `desc` (the live file was not
  run): the first failed 2 of the 12 expectations of the rule's test, the second 1 of 12 in
  the rule's test and 1 of 12 in the facts' test; with no plant both pass 12 of 12. With theta 0.3 the
  design's site detection is 0.981, inside the rule as the row says, and its site state's
  bias is +0.0023, so the new live test goes red too (`expect_gt(site$bias, 0.005)`).
- **No row leaned on `long_weak` being standard.** In the last whole table
  (`20261124_i63_recovery_mutate_workers4.txt`) the standard-design test of `long_weak` was
  red under six rows, each of which turned at least five other tests red.
- **The round 1 fixes.** `> 0` against a margin is gone from every script and test (`grep`
  over `R/`, `data-raw/*.R`, `tests/`: four comparisons, all `>= 0`); the twelve distances are
  exactly the numbers `recovery_meets_bar()` and `recovery_states_meet()` read, with the same
  `<=` and `>=`. `devtools::document()` in a clone changes no file. `utils`,
  `pk_fit_multiscale`, `pk_fit_occupancy`, `pk_diag_convergence`, `fit-object`, `names` and
  `recovery-multiscale-designs` pass; `recovery-bundle` fails only where the brief says it
  must. `tools:::.check_packages_used_in_tests()` reports nothing.

## Not reported, by the brief's conventions or because it is outside the diff

- `data-raw/bayesian_alignment_check.R` still anchors `offset_refused` and `no_pooling` on the
  two lines #44 removed from `R/pk_fit_occupancy.R`. Round 1 recorded it and the plan holds
  the check for Phase 8.
- `tests/testthat/test-pk_fit_multiscale.R:380` (not in the diff) fails under R's reference
  BLAS on this machine at the merge-base and at this commit (coefficients apart by up to 2e-8,
  about 5e-8 of their size, against its `tolerance = 1e-8`), and passes on Accelerate and on
  `main`'s runner. Under `matprod = "internal"` it fails at the merge-base and passes here. It is the control of the first
  finding, and a second test whose verdict is the machine's.
- The article, `research/recovery.md`, `NEWS.md` and the bundles: not read for this round.
