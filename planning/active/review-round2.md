# Code-check round 2 for #19 (reviewed at 930ba63)

## Checklist read

- `code-check-python.md`: in full (no rule applies; the diff has no Python).
- `code-check.md`: the prose of all fourteen H3s under `## Mechanisms`, tables skipped. Under
  "Rules that stand alone", "Security" and "Spreadsheets and PDFs": index lines only, 23
  headings not read in full (none names a shape this diff uses beyond the index line).
- `code-check-r.md`: read in full: "Tests that silently do not run", "`expect_gt()` and friends
  take no `info` argument", "`paste()` with a zero-length argument returns length ONE, not
  zero", "Under `R CMD check`, tests run from a temp dir against the INSTALLED package",
  "`stats::aggregate()` has three separate silent behaviours", "`expect_false(identical(x, y))`
  cannot fail when the two are different types", "`tolerance` in testthat is RELATIVE",
  "`data.frame()` recycles a scalar against a zero-length column", "A `pkg::` call in a test
  passes `devtools::test()` and fails `R CMD check`", "`c(name = x)` keeps `x`'s own name",
  "`ifelse()` with an all-NA test returns a logical vector" (11). The other headings: index
  line only.
- `code-check-shell.md`, `code-check-spatial.md`: index lines only; the diff has no shell and
  no spatial code.

## What was run (in a detached worktree of HEAD, removed afterwards; nothing written in the repo but this file)

- `test-pk_diag_boundary.R`, `test-fit-object.R`, `test-pk_fit_occupancy.R`: 53 tests, 0
  failed, 0 errors, 0 skipped (`NOT_CRAN=true`).
- `test-recovery-occupancy.R`: 15 tests, 0 failed, 0 errors, 0 skipped.
- `data-raw/recovery_mutate.R` for the seven new rows that do not name `recovery-occupancy`
  (`predict-interval-kept`, `flagged-headline-only`, `fitted-any-near`, `fitted-level`,
  `fitted-distance`, `fitted-no-se`, `fitted-largest`): 7 of 7 NOTICED, each with a named red
  test. The four rows that name `recovery-occupancy` (`boundary-interval-kept`,
  `fitted-row-dropped`, `pass-fitted`, `design-split`) were not run; their source strings were
  each checked by reading to occur once.
- `vignettes/occupancy.Rmd` rendered after `pkgload::load_all()` against the committed bundle:
  it builds, so every `stopifnot()` holds on the bundle as committed. The new prose reads 28%,
  64%, 88% (low detection) and 66%, 100% (split), matching `research/recovery*.csv`.
- The arithmetic in `research/recovery.md`'s new table was re-added from its rows: 649 of 660
  run-away fits, 3 of 520 in the rows marked sound, 2 of them headline-flagged, 9 of 30 missed
  at 2,000 sites. All agree. The coverage changes in `research/recovery.csv` equal each
  design's share of boundary-flagged fits (low_p 0.9165 to 0.635 is 0.2815).
- Not run: `data-raw/bayesian_alignment_check.R`, `data-raw/recovery_run.R`, the full suite,
  `R CMD check`, `pkgdown::check_pkgdown()`.

## Findings

- **[severity: bug]** `R/fit-object.R:163` (and `:145` by the same shape) — `predict()` with a
  `newdata` of zero rows now raises on a fit whose parameter is flagged, where it returns an
  empty table on a sound fit. `out[interval_cols] <- NA_real_` assigns a length-1 value into
  the columns of a 0-row data frame, which R refuses. Reproduced:
  `predict(fit_ok, data.frame(elev = numeric()))` returns `<0 rows>`;
  the same call on the `?pk_diag_boundary` split example, and
  `predict(f, data.frame(a = numeric()))` on the 30-site boundary example, both give
  `Error in value[[jvseq[[jjj]]]] : subscript out of bounds`. It is reached by any
  `predict(fit, sites[cond, ])` whose filter keeps nothing, and the error names nothing the
  caller wrote. `out[, interval_cols] <- NA_real_` fails the same way on 0 rows, so the fix
  needs a guard on `nrow(out)` or a per-column `rep(NA_real_, nrow(out))`. No test calls
  `predict()` with zero rows on either kind of fit.
  - **Rule:** code-check.md "Zero-length, empty, and unset are three different things"

- **[severity: fragile]** `R/pk_diag_boundary.R:94` — the new row raises where the pattern says
  a check is a row. With a coefficient that is `NA`/`NaN`, `eta` is `NA`, `near` is `NA`, and
  `if (any(near))` stops with `missing value where TRUE/FALSE needed`; since
  `diagnostics_all()` calls it, the whole `pk_fit_*()` would stop. Reproduced by setting
  `fit$coefficients$estimate[2] <- NA` on a `psi ~ elev` fit. The headline rows handle the
  same state (`!is.na(value) & ...`, and a test, "an estimate that is missing fails the
  check"); the new rows do not, and only fits with a covariate reach them. I could not make
  `unmarked` return a non-finite coefficient, so this is not shown on a real fit; it matters
  for #11 to #14, which copy the function with their own optimisers. A neighbouring state
  reads the wrong way without an error: a coefficient of `Inf` gives a fitted value of exactly
  0 or 1 with a ratio of `Inf`, and the row passes (reproduced the same way).
  - **Rule:** code-check.md "A guard that fails toward pass" ; code-check.md "Zero-length, empty, and unset are three different things"

- **[severity: fragile]** `tests/testthat/test-pk_fit_occupancy.R:614` ("a sound quadratic in a
  covariate far from zero is not flagged") — no row of `data-raw/recovery_mutate.R` can turn it
  red, as far as I can find. Its fit has no fitted value within 0.01 of 0 or 1 (measured:
  fitted occupancy from 0.079 to 0.903, `boundary_fitted` value `NA`), so every mutation of
  the rule kept (`pass-fitted`, `fitted-any-near`, `fitted-level`, `fitted-distance`,
  `fitted-no-se`, `fitted-largest`, `fitted-row-dropped`) leaves it passing; it stayed green
  under the seven I ran. What it guards is the first rule tried (a slope's standard error),
  which is not in the code to restore. When the full table is run it will be on the list of
  tests no row reddened, which the repo's convention allows only with a reason in
  `research/recovery.md` or a row (one that reads coefficients, or reads every fitted value
  whatever its distance, would redden it). Reported now because the table has not been run on
  this commit; it is a prediction from seven rows and a reading of the other four, not a
  result of the full run.
  - **Rule:** code-check.md "Restore the bug and prove the guard fires" ; code-check.md "A fixture that cannot reach the failure mode"

## Checked and found sound

- `fit_checked()` (round 1's fix): the checks read the rows before they are blanked; the
  blanking keys on parameter name, and `predict()` reads the same `boundary_flagged()`, so
  `predict(fit)` equals the `estimates` row on flagged and sound fits (tested, and red under
  `predict-interval-kept`). `pk_diag_convergence()` reads `fit$coefficients`, which is not
  blanked, so calling it on a returned fit gives the row the fit carries. `gof_refit()` goes
  through `occupancy_core()`, not `fit_checked()`, and is unaffected.
- `pk_diag_boundary()`: rows of the detection design for visits not made are all zero, a
  fitted value of one half, never "near"; `vcov = NULL` and a non-finite variance both give a
  ratio of 0 and fail; an intercept-only parameter has no second row and `rbind(rows, NULL)`
  returns the headline rows; `~ 0 + factor` is read. The documented rule (fails below the
  quantile of the fit's level, passes with `NA` when nothing is near) matches the code.
- The eleven new mutation rows' source strings each occur once in their file as written.
- `tests/testthat/test-recovery-occupancy.R`: `split` meets the rule on the seed the test
  uses, and the file passes.
- Line citations changed in `research/bayesian_alignment.md` that I resolved by hand
  (`R/fit-object.R:70`, `R/utils.R:26`, `R/pk_fit_occupancy.R:101`, `:227`, `:298`) name the
  lines they claim; the rest are the check script's to hold and were not re-resolved here.
- The summary counts in `research/bayesian_alignment.md` ("Four rows, in three issues", "Four
  differences are decisions on the record") agree with the table's verdicts for the rows this
  diff changed.
