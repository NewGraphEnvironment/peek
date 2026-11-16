# Code check, round 6: the design built once, and three small fixes

Diff: `git diff 23723dc b9d0ddf` (planning files left out). Reviewed 2026-11-16 UTC in a
detached worktree of b9d0ddf, with a second worktree of 23723dc for before/after, and a plain
copy for hand mutations. Nothing in the checkout was touched but this file. R 4.5.2,
unmarked 1.5.2.

## Checklist read

- `checklist_index.md`: all five indexes, in full.
- `code-check.md`: the prose of all fourteen H3s under `## Mechanisms`.
- `code-check-r.md`, read in full text: "`$` on a list partial-matches…"; "`paste()` with a
  zero-length argument returns length ONE…"; "A library call that dispatches on a global
  option…"; "`vapply(..., USE.NAMES = FALSE)` strips ALL dimnames…"; "`deparse()` re-encodes
  non-ASCII…"; "`expect_false(identical(x, y))` cannot fail…"; "`tolerance` in testthat is
  RELATIVE…"; "`[[` on a named ATOMIC vector…"; "`data.frame()` recycles a scalar…";
  "Rscript reads a script as it runs…"; "`c(name = x)` keeps `x`'s own name…"; "`ifelse()`
  with an all-NA test…"; "testthat counts an uncaught error under `error`, not `failed`".
  The index has no heading on model frames or factor levels in a design; none was skipped.
- One trap met while reviewing: `diff` in this shell is a function over `git diff --no-index`
  (code-check-shell.md, "A verification command can be shadowed by a shell function or
  alias"); file comparisons below used `/usr/bin/diff`.

## 1. Is the model unmarked fits the model the caller asked for?

Ran `pk_fit_occupancy()` and `unmarked::occu()` on the same data (200 sites, 5 visits, 20% of
visits not made, covariates held everywhere) over 14 formula pairs: constant; plain
covariates; a factor and a text column in psi and in p; `~ elev * hab` with `~ temp * elev`
(site by visit in p); `~ elev - 1` with `~ temp - 1`; `~ 0 + hab` with `~ 0 + obsv`;
`~ hab + elev - 1` with `~ obsv:temp`; `I()`; `log()`; `~ elev + hab:elev`; a site covariate
in p alone; two factors crossed; `~ temp + I(temp^2) + elev:temp`.

- All 14: same number of coefficients, same order (unmarked's names against peek's terms),
  largest difference in any coefficient 0, difference in log-likelihood 0.
- A factor with 30 and with 120 levels in p (formulas of 179 and 779 characters handed to
  unmarked): 31 and 121 coefficients, largest difference 0. No truncation of a long formula.
- A constant covariate and a collinear pair (`~ elev + twice`): fitted, log-likelihood
  -204.968414, the same as `occu()` on the same collinear pair.
- A single-level factor after the sites with no visit are dropped: base R's "contrasts can be
  applied only to factors with 2 or more levels". An error, so not a finding.
- **`offset()`: silently dropped.** Finding 1.
- **`(1 | g)`, unmarked's random-effect term: read as a logical OR.** Finding 2.

## 2. The column hand-off

- Intercept: `model.matrix()` puts it first whenever the formula has one, wherever it is
  written, and `rhs()` writes `1` or `0` to match; the 14 cases above include both.
- No covariates: `frame$site` and `frame$obs` are `NULL`, the formula is `~1 ~ 1`; the constant
  fits in the suite pass. `names(fit$data)` is `y site visit frame`, and `frame` holds
  `site obs formula`, each present by exact name, so no `$` here can partial-match.
- Covariates the caller names `s1`, `v1`, or `` `(Intercept)` ``: same log-likelihood as the
  same data under other names (-203.856820 twice; -204.968414 twice).
- `env = baseenv()`: the fits run, the formula prints as `~0 + v1 + v2 + v3 ~ 1 + s1` with
  environment `base`, and the goodness-of-fit refits reuse it.
- Mutation rows `frame-intercept` (19 errors of 22) and `frame-order` (9 failed of 22): noticed.

## 3. Rows

- Row `visit-flatten` (site-major order): 22 failed, 3 errors of 22. Row `basis-all-visits`
  (`rows_p <- rep(TRUE, …)`): 14 failed, 3 errors. Row `dropped-site-covariates`: 3 errors.
- On a fit with two sites dropped and 30% of visits not made: `fit$designs$p$x` is zero on
  every row not made; `x_mean` equals the column means of the made rows; `fitted$p` is `NA`
  exactly where no visit was made; `fitted$psi` has one value per site kept (248 of 250).
- A value at a visit not made of `Inf`, `NaN`, `NA` or `-1e300`, and `Inf` at a site with no
  visit: log-likelihood -203.218475 each time, the same as with the values left as they were.

## 4. `predict.pk_fit()` against the new designs

One fit with `psi = ~ scale(elev) + hab` (text) and
`p = ~ poly(temp, 2) + obsv + scale(elev):temp` (text visit covariate, site by visit
interaction), two sites with no visit carrying an elevation of 1e5 and a habitat found
nowhere else, and 1e4 and the text "never" at every visit not made:

- psi, by hand from the mean and sd of the 248 sites kept: 0.2788409, 0.8370646; `predict()`
  gives the same.
- p, by hand from `poly()` and the mean and sd over the visits made: 0.2299846, 0.57411;
  `predict()` gives the same.
- `predict()` at three data rows equals `fit$fitted$p` there, and `fit$fitted$psi` likewise.
- `cut(temp, 3)`: `predict()` refuses new values ("factor cut(temp, 3) has new levels"). Loud.
- **`I(temp > median(temp))`: `predict()` recomputes the median from `newdata`.** Finding 3.

## 5. The two starts and the goodness-of-fit refit

- Traced `unmarked::occu()`: for `psi = ~ hab + elev - 1`, `p = ~ temp` the starts given are
  `0 0 0 -1.508 0`, and -1.508 is the logit of the detection rate at sites with a detection:
  the p intercept is indexed after the three psi columns, and psi with no intercept is left
  at 0.
- `gof_refit.pk_occupancy()` on the fit's own data returns the fit's own fitted values, for a
  model with a dropped site, `p = ~ 0 + hab + scale(temp)` and 10% of visits not made;
  `nsim = 30` on it gives a p-value (0.42).

## 6. The refusals

- Fire where they should: `Inf` at a visit that was made; `log(0)` at one; `~0`, `~ -1`,
  `~ 0 + 0`.
- Do not fire where they should not: `Inf`, `NaN`, `NA` at a visit not made; `Inf` at a site
  with no visit; 0 under `log()` only at visits not made.
- Rows `not-finite` and `no-term`: each 1 error of 22, in the test written for them (the error
  is the optimiser's or unmarked's own message failing the fixed pattern, which is the
  assertion doing its work).
- A legitimate model refused: a site covariate that is `NA` only at a site with no visit.
  Finding 4. And `~ offset(x) - 1` is refused as having "no term to estimate" (part of
  finding 1).

## 7. The `# Covariates` section, sentence by sentence

1. "Each formula is read against the data the fit keeps…": true.
2. "A function of a covariate, such as `scale()`, `poly()` or a split at its median, is worked
   out from those data alone": true of all three (checked by hand in the tests, and above).
   "and `predict()` carries it to new values": true of `scale()` and `poly()`, **false of the
   split at the median**. Finding 3.
3. "A value where there is no data … changes nothing, whatever it is": true of every value
   tried, text and levels included; not true of a missing value at a site with no visit, which
   stops the fit. Finding 4.
4. "`unmarked::occu()` called directly works such functions out over every cell it is given,
   so its coefficients for them can differ…": true. "the fitted model is the same": true of
   `scale()`, `poly()` and `cut(temp, 3)` (log-likelihoods equal to 4 decimals), **false of
   the split at the median** (-259.2202 against -259.6744) and of `splines::ns(temp, df = 3)`
   (-255.5976 against -255.5843). Finding 3.

`devtools::document()` in a copy rewrites nothing: `man/` and `NAMESPACE` are identical to
the committed ones, and `pkgdown::check_pkgdown()` finds no problems.

## 8. The new tests, each against its defect

- All four new tests pass at HEAD (43 tests in the fit, fit-object, gof and utils files: 0
  failed, 0 errors, 0 skipped; the whole suite: only the known bundle digest test fails).
- The HEAD test file run against the code at 23723dc (the fill of round 5): "scale(), poly()
  and a split at the median… checked by hand" 5 failed; "…not finite… is refused" 1 error.
  The other two pass there, as they should: the fill made a value at a visit not made change
  nothing, and sites were already dropped before psi's design.
- "a value at a visit not made changes nothing…": red under `basis-all-visits`.
- "a function of a site covariate is worked out from the sites with a visit": red under
  `dropped-site-covariates`, but by an error. Its own assertion was checked with a hand
  mutation in a copy (psi's design built over every site, then its rows subset): 1 failed in
  that test, 4 in the dead-level test.
- Eight rows run with `Rscript data-raw/recovery_mutate.R basis-all-visits levels-kept
  frame-intercept frame-order not-finite no-term visit-flatten dropped-site-covariates`:
  8 of 8 noticed; 20 of 22 tests in the file red under at least one; the 2 under none are the
  two refusal tests of malformed input, which none of these rows touches.
- Not covered by any test or row: a formula with `offset()` (finding 1), and `predict()` for
  a function that has no `makepredictcall()` method (finding 3). The `predict()` assertion in
  the by-hand test is for `scale()` only.

## 9. The three small fixes

- `recovery_code_digest()`: the listed sources hold no non-ASCII line (0 in each of the 11
  files, with a positive control for the grep), so the locale cannot move the digest today.
- The new block "the code digest moves with the code and with nothing else": passes at HEAD.
  In a copy, row `digest-options` by hand turns it red (1 failed), and so does `digest-script`
  (1 failed). The bundle rows themselves were not run, as asked.
- At HEAD the first bundle test fails (the digest, as expected); "the occupancy bundle was
  built from the designs, the fit and the checks as they are now" passes, so the redesign did
  not move the fingerprint. Not a finding; it means the stated expectation that the
  fingerprint test fails at HEAD was pessimistic.
- `data-raw/recovery_run.R` taking the digest at the start: reads right. One fragility in how
  it finds its own path, finding 5.
- `data-raw/recovery_mutate.R` with every row: `deparse(NULL)` is `"NULL"` and
  `devtools::test(filter = NULL)` ran all 14 test files here (about 4 minutes), with 0
  skipped, so the base run and the closing count do cover the whole suite. No test file has
  two tests of one name, so `unique()` on the names loses none. The comment above the closing
  count still says "of the tests in the files the rows name", which is now true only of a
  run with chosen rows; a comment, not a finding.

## Findings

- **[severity: bug]** `R/pk_fit_occupancy.R:198` and `:210` (`design_build()`,
  `R/utils.R:36-45`) — a formula with `offset()` is accepted and the offset is dropped, with
  no error and no warning. INSIDE the redesign.
  - `model.frame()` keeps an offset as a column and `model.matrix()` leaves it out, so the
    columns handed to unmarked, the fitted values, `predict()` and the goodness-of-fit refit
    all lack it. `unmarked::occu()` honours an offset in either formula.
  - Measured, 300 sites x 4 visits, detection simulated with `log(eff)` as an offset,
    `p = ~ temp + offset(log(eff))`: `occu()` gives a p intercept of -2.203 and log-likelihood
    -465.59; peek at HEAD gives -1.100 and -489.21, which is `occu()` for `~ temp` with no
    offset, to every digit shown. In psi, `~ elev + offset(log(area))`: `occu()` intercept
    -0.475, peek 0.506 (again the no-offset fit).
  - At 23723dc the coefficient table and log-likelihood were `occu()`'s with the offset
    (-2.203, -465.59), because unmarked was given the caller's formula; peek's own design
    already lacked it there, so fitted values and `predict()` were wrong then too. The
    redesign made the two agree by making the coefficients wrong as well.
  - `p = ~ offset(log(eff)) - 1` (a detection rate fixed by effort) is refused with "The
    formula for `p` has no term to estimate."
  - No test formula has an offset and no mutation row can reach this, since nothing was
    deleted. Either refuse a formula whose terms carry an offset
    (`!is.null(attr(stats::terms(f), "offset"))`), naming the argument, or carry the offset to
    unmarked as its own column and into the fitted values and `predict()`.
  - **Rule:** code-check.md "A guard that fails toward pass" ; code-check.md "A fixture that
    cannot reach the failure mode"

- **[severity: bug]** `R/pk_fit_occupancy.R:26-31` (and `man/pk_fit_occupancy.Rd:66-71`, the
  comment at `R/pk_fit_occupancy.R:180-181`) against `R/fit-object.R:120-129` — two sentences
  of the new `# Covariates` section are false for the split at the median that the section
  itself names. INSIDE the redesign (the sentences are new; `predict.pk_fit()` is unchanged).
  - "`predict()` carries it to new values": `predict()` rebuilds the design from the terms'
    `predvars`, which hold the fitted centre, scale and basis only for functions with a
    `makepredictcall()` method (`scale()`, `poly()`, `ns()`). `I(temp > median(temp))` has
    none, so the median is taken again from `newdata`. Measured on a fit whose median over the
    visits made is 10.13: `predict(fit, data.frame(temp = 12), "p")` returns 0.3021, the
    below-median rate; by the fit's own split it is 0.4771. With `temp = c(11, 12, 13)` it
    returns 0.3021, 0.3021, 0.4771, where all three are above the fitted median. No error, no
    warning. The by-hand test asserts `predict()` for `scale()` only.
  - "the fitted model is the same" as `unmarked::occu()` called directly: for the median split
    the two split at different values (10.03 over the visits made, 9.92 over every cell; 11
    made visits fall between) and the log-likelihoods are -259.2202 and -259.6744. For
    `splines::ns(temp, df = 3)`, -255.5976 and -255.5843. It holds for `scale()`, `poly()` and
    `cut(temp, 3)`.
  - Narrow both sentences to what holds (`scale()` and `poly()` are carried by `predict()` and
    refit the same model; a function with no `makepredictcall()` method, such as a split at
    the median, is worked out again from `newdata` and is a different model from unmarked's),
    or have `predict()` refuse a formula whose columns it cannot rebuild.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" ; code-check.md "A
    fixture that cannot reach the failure mode"

- **[severity: fragile]** `R/pk_fit_occupancy.R:198`, `:210`, `:217-222` — unmarked's
  random-effect term `(1 | g)`, which `occu()` accepts, is evaluated as a logical OR. INSIDE
  the redesign (the outcome changed from a refusal to a returned fit).
  - With a numeric grouping column, `psi = ~ elev + (1 | grp)` returns a fit: a third psi
    column `1 | grpTRUE` that is all ones, the intercept split in two (0.0762 and 0.0762),
    every standard error `NA`, log-likelihood -395.0883, which is the fixed-effects-only fit.
    The `hessian` and `standard_errors` checks fail, so it is flagged, but nothing says the
    random effect was not fitted. At 23723dc the same call stopped with "The design matrices do
    not match the coefficients unmarked returned."
  - With a factor grouping column it stops, with a message about the wrong thing: "The formula
    for `psi` gives a value that is not finite where there is data."
  - Refuse a formula containing `|` by name, beside the offset refusal.
  - **Rule:** code-check.md "A guard that fails toward pass"

- **[severity: fragile]** `R/pk_fit_occupancy.R:156-158` — a site covariate that is `NA` only
  at a site with no visit stops the fit ("`site` has a missing value in a covariate the model
  uses."), because the check runs before the sites with no visit are dropped at `:166-174`.
  Elsewhere (the check predates this diff), but it now contradicts the new sentence "A value
  where there is no data, at a site with no visit … changes nothing, whatever it is", and it
  differs from visit covariates, which may be missing where the visit was not made.
  - Measured: `elev[n] <- NA` at a site whose row of `y` is all `NA` is refused, for psi and
    for a site covariate used by p alone; `elev[n] <- Inf` at the same site fits, with the
    log-likelihood unchanged.
  - A site planned and never surveyed, with a covariate measured in the field, is the case.
    Move the check below the drop, or say in `@param site` that a covariate must be present
    at every row.
  - **Rule:** code-check.md "A guard that fails toward pass"

- **[severity: fragile]** `data-raw/recovery_run.R:46` — `Rscript` writes a space in the
  script's path as `~+~` in `--file=`, so a logged run started from a path with a space stops
  at once with "No source file at …~+~…". INSIDE the small fixes.
  - Measured: `Rscript "a b/s.R"` reports `--file=a~+~b/s.R`, and `file.exists()` of it is
    `FALSE`. It only bites when the path as typed holds a space (an absolute path, or the copy
    the header recommends, in such a directory); the usual `Rscript data-raw/recovery_run.R`
    is unaffected, and it fails before any work is done.
  - `running <- gsub("~+~", " ", running, fixed = TRUE)` after the `sub()`.
  - **Rule:** none
