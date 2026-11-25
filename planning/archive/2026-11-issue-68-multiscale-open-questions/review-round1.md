# Code-check round 1: items 1 and 2 (#44, #40)

Reviewed `a535dde` against its merge-base `d13a138`, in two clones of my own under `$TMPDIR`
(each in a directory named `peek`). Nothing was edited, staged or run in the checkout. Started
2026-11-25T17:29Z, written 17:52Z.

## Checklist read

- `code-check-python.md`: in full.
- `code-check.md`: the prose of all 14 headings under `## Mechanisms` (table rows skipped), and
  4 of the 14 standalone rules ("Do not edit files a long test run is reading", "Documentation
  Staleness", "An ordered dispatch makes severity ordering load-bearing, and nothing enforces
  it", "An assertion that matches an interpolated value cannot see the claim around it"). Not
  read: 10 standalone, 6 Security, 4 Spreadsheets and PDFs (20 of 38).
- `code-check-r.md`: 23 of 132 headings read in full: "A `data-raw/` script must load the
  source tree", "Tests that silently do not run", "testthat counts an uncaught error under
  `error`", "A `skip_if_not()` skips only its own `test_that()` block", "Under `R CMD check`,
  tests run from a temp dir against the INSTALLED package", "A design matrix does not hold
  everything a formula says", "`tolerance` in testthat is RELATIVE", "`ifelse()` with an
  all-NA test", "`system2(stdout = TRUE)` warns on a non-zero exit", "`clusterApply()` returns
  `NULL` for no tasks", "Forked `parallel::mclapply()` workers segfault", "Rscript reads a
  script as it runs", "A `function(...)` mock hides arguments", "`c(name = x)` keeps `x`'s own
  name", "`[[` on a named ATOMIC vector with an absent key", "`$` on a list partial-matches",
  "Regenerated binaries churn git", "Inserting a helper between a roxygen block and its
  function", "A `pkg::` call in a test", "`identical(-0, 0)` is TRUE", "`expect_false(identical(x, y))`",
  "`data.frame()` recycles a scalar", "`vapply(..., USE.NAMES = FALSE)`". Not read: 109.
- `code-check-shell.md`: 1 of 75 ("Git plumbing calls whose default answers a different
  question", its rules; the tail of its evidence block not). Not read: 74. The diff has no
  shell script.
- `code-check-spatial.md`: 0 of 98. The diff has no spatial code.

## Findings

- **[severity: fragile]** `tests/testthat/test-pk_fit_multiscale.R:683` and
  `data-raw/recovery_mutate.R:1044` — "No survey is known on which the two searches end apart"
  is false, and the fit-level test of the second start was dropped on it. The scans behind the
  sentence (120 uncentred quadratics, 900 weak or unscaled surveys) were all away from a
  boundary. With DNA in nearly every sample the two searches end apart often, in both
  directions, and the data's start is the one that rescues the fit.
  - Measured at HEAD, no covariate, 80 sites x 4 samples x 3 replicates, 25 surveys in each of
    24 settings (theta 0.9, 0.99, 0.997, 1; psi 0.5, 0.95; p 0.2, 0.5, 0.9): of 600 surveys the
    data's start ended more than 0.001 ahead, and was kept, in 46; the start of zeros was more
    than 0.001 ahead in 86. In 11 of the 46 the kept fit fails no check. At theta 0.99, psi
    0.5, p 0.9 the data's start was kept in 14 of 25.
  - One survey, checked by a direct `optim()` from each start:
    `set.seed(1607); y <- pk_sim_multiscale(80, 4, 3, psi = 0.5, theta = 0.997, p = 0.9)`.
    From zero: negative log-likelihood 210.9222, convergence code 1, theta at 1.0000. From the
    data: 204.6913, code 0, theta 0.981. The fit keeps `data` and fails no check: 6.2 in
    log-likelihood.
  - With covariates on psi and theta (so two designs are searched on their forms), 60 sites,
    150 surveys: the data's start more than 0.001 ahead in 5, the start of zeros in 4.
  - The other direction is already in the test file: on the survey of the test at line 973
    (seed 47, theta 0.997) the start of zeros ends 0.194 ahead.
  - What it costs. `ms-one-start` (the rule returning the first search always) is noticed only
    by the rule's own unit test, and `ms-keep-ignored` only through the mock: no test fits a
    real survey on which the data's start wins, though such surveys are one line away. And
    `planning/active/findings.md` ("No survey is known on which the second start matters ...
    the owner is told") carries the same sentence toward the owner and toward
    `research/recovery.md`'s "The two starts", whose "almost never ends anywhere else" these
    numbers also bear on.
  - **Rule:** code-check.md "A fixture that cannot reach the failure mode"

- **[severity: fragile]** `R/pk_fit_multiscale.R:504`, tested at
  `tests/testthat/test-pk_fit_multiscale.R:621` — which rows each design counts, in
  `multiscale_core()`, is held by no test. The mutation row `ms-search-rows-all` plants the
  defect inside `design_search()` and is noticed by that function's unit test; the list the
  fit hands it (`theta = as.vector(layout$taken), p = as.vector(layout$run)`) is not covered.
  - Planted in a clone, each alone: `theta = rep(TRUE, length(layout$taken))`, then
    `p = rep(TRUE, length(layout$run))`. `test-pk_fit_multiscale.R`: 56 tests, 0 failed, both
    times.
  - The planted code is not a no-op. On a survey with 235 of 480 samples taken and 521 of
    1,440 replicates run, covariates on theta and p: coefficients equal to 1e-6 and covariance
    to 1e-4, and a kept Hessian whose theta block is 2.04 times HEAD's and whose p block is
    2.76 times (480/235, 1440/521). The `hessian` row reads 8.77 where HEAD reads 8.08. So the
    one thing the row sets decide is the number the `hessian` check holds to its limit.
  - Why the test at line 621 cannot see it: its survey (seed 41, `missing = 0.1`) has 0 of 400
    samples not taken, and its `p` has one column. Its comparison,
    `t(r_all) %*% kept %*% r_all` against the Hessian as written, would go red on a survey
    with samples not taken and a covariate on theta (unequal `n_sample`), or replicates not
    run and a covariate on p.
  - **Rule:** code-check.md "A fixture that cannot reach the failure mode" ; code-check.md "Restore the bug and prove the guard fires"

- **[severity: fragile]** `R/pk_fit_multiscale.R:82` (`man/pk_fit_multiscale.Rd:132`) and
  `R/pk_diag_convergence.R:11-13` (`man/pk_diag_convergence.Rd:28-30`) — two sentences on the
  public help pages say more than the code does. "The units of a covariate do not change the
  fit." and "... whose columns are on one scale and do not move together, so the check does
  not turn on the units of a covariate." hold for a design of two or more columns of full
  rank. A design of one column that is not an intercept is searched as written
  (`design_search()` returns it at `ncol(x) < 2L`), on the covariate's own scale.
  - Measured at HEAD, `psi = ~ 0 + x`, one survey, `x` multiplied by a unit:

    | unit | log-likelihood | failed checks | `hessian` value | psi at the mean, interval |
    |---|---|---|---|---|
    | 1 | -388.4438 | none | 7.94 | 0.744 (0.598 to 0.851) |
    | 0.01 | -388.4438 | none | 0.00084 | 0.744 (0.598 to 0.851) |
    | 0.001 | -388.9331 | optimiser | 1.3e-05 | 0.681 (0.556 to 0.784) |
    | 0.0001 | -396.0723 | optimiser, hessian | 2.1e-07 | 0.505 (0.401 to 0.609) |
    | 10000 | -388.4438 | none | 22.1 | 0.744 (0.438 to 0.916) |

    The last row is the quiet one: every check passes and the interval is twice as wide.
    `psi = ~ x` on the same data gives one log-likelihood (-388.3974) and one prediction with
    one standard error at units of 1, 1e4 and 1e-4.
  - None of this is new behaviour: a one-column design is the fit it was on `main`. What is new
    is the sentence that says it cannot happen.
  - The same sentence has a far edge for two columns and more, which fails loudly. `qr()`'s
    default tolerance (1e-7) decides what "linearly dependent" is: `~ x + I(x^2)` with x drawn
    around 10,000 (sd 1) has rank 2 there, so it is searched as written, ends 0.039 short of
    `poly(x, 2)` with `hessian` and `standard_errors` failed, and its predictions differ by up
    to 0.016. At 30, 300, 1,000 and 3,000 the two fits agree (log-likelihood to 1e-6;
    predictions to 7e-11; at 3,000 a prediction's standard error is 1% off `poly`'s, from
    carrying the covariance back to columns that near to dependent). A year and its square,
    2015 to 2025, has rank 3.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

## What was checked and held

- **#44.** `check_terms()` in `R/utils.R` is the function removed from
  `R/pk_fit_multiscale.R`, body unchanged; occupancy calls it after `check_formula()` for
  each formula, in the order the inline loop had. The two fits are the only ones that take a
  formula. No roxygen block was split; `devtools::document()` in a clone changes no file.
- **#40, the mathematics.** `form = Q D sqrt(n)` and `r = D R / sqrt(n)` (D the signs), so
  `form %*% r` is the design, `r`'s diagonal is positive, an intercept stays a column of ones
  and `r[, 1]` is `(1, 0, ...)`: the start from the data is the same point on the form.
  `back` is `r`'s inverse by block; coefficients `back %*% par`, covariance
  `back V t(back)`, Hessian as written `t(R) H R`. `qr()` is LINPACK's, which moves no column
  at full rank. With every design of one column `back` is the identity and the products are
  exact.
- **Every reader.** Only `pk_diag_convergence()` reads `convergence$hessian`. The estimates
  at the mean, the fitted values, `multiscale_states()`, `predict()`, `pk_diag_boundary()`
  and `gof_refit()` read the coefficients and covariance of the designs as written. Three
  partial reverts planted one at a time (the fitted values, the estimates at the mean, the
  coefficient table left on the searched coefficients) turned 5, 5 and 12 tests red.
- **The keep rule's call.** Handing the rule log-likelihoods for negative ones, or the two
  values in the other order, is noticed (1 and 5 tests).
- **The mutation rows.** All 576 rows' edits are found once in their files, parse, and name a
  test file. The 18 rows on items 1 and 2 run by id in a clone: 18 of 18 noticed, each by a
  test of the thing it plants.
- **The help page's other claims.** A covariate entered twice (`x + I(2 * x)`, and a copied
  column) fails `hessian` in 60 of 60 surveys. `?pk_fit_occupancy`'s new sentence is what
  `findings.md` measured.
- **Tests at this commit.** `utils`, `pk_fit_multiscale`, `pk_fit_occupancy`,
  `pk_diag_convergence`, `fit-object`, `names` and `recovery-multiscale-designs` pass; the
  only failures are the bundle tests the brief names.

## Not reported, by the brief's conventions

- `Rscript data-raw/bayesian_alignment_check.R` fails at this commit with 23 problems. The plan
  holds it for Phase 8. Two of the 23 are not renumbering: the anchors of `offset_refused` and
  `no_pooling` are the two lines #44 removed from `R/pk_fit_occupancy.R` (found 0 times), so
  those rows need a new anchor in `R/utils.R` and a reread.
- Items 3 and 4 were read in the diff and nothing was found; they were not probed.
