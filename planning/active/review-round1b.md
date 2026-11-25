# Code-check round 1b: items 3 and 4 (#49 the floor's rule, #50 sites that share water)

Reviewed at `a535dde15b98493541805b89269d6a275c00267e` against merge-base `d13a138`, in a clone
under `$TMPDIR/peekreview.*/peek`. Nothing was edited, staged or run in the checkout under
review; this file is the only write there.

## Checklist read

- `code-check-python.md`: in full.
- `code-check.md`: the prose of all 14 H3 under `## Mechanisms` (table rows skipped), and
  "Documentation Staleness" and "An assertion that matches an interpolated value cannot see the
  claim around it". 22 headings not read.
- `code-check-r.md`: 25 headings read in full: "A `data-raw/` script must load the source
  tree, not the installed package"; "Tests that silently do not run"; "A `skip_if_not()` skips
  only its own `test_that()` block"; "Under `R CMD check`, tests run from a temp dir against the
  INSTALLED package"; "`system2(stdout = TRUE)` warns on a non-zero exit…"; "Rscript reads a
  script as it runs…"; "`$` on a list partial-matches…"; "`tolerance` in testthat is
  RELATIVE…"; "`[[` on a named ATOMIC vector with an absent key is an error, not `NULL`";
  "`data.frame()` recycles a scalar against a zero-length column"; "`clusterApply()` returns
  `NULL` for no tasks…"; "`c(name = x)` keeps `x`'s own name…"; "`ifelse()` with an all-NA
  test…"; "Regenerated binaries churn git even when nothing changed"; "A library call that
  dispatches on a global option is not a pure function"; "Numeric routines that err at their
  edge, and `round()`"; "A `function(...)` mock hides arguments…"; "A `pkg::` call in a test
  passes `devtools::test()` and fails `R CMD check`…"; "`paste()` with a zero-length
  argument…"; "A design matrix does not hold everything a formula says"; "`identical()` on two
  reader results tests the reader, not the file"; "`expect_gt()` and friends take no `info`
  argument"; "A scalar helper called from `glue()` or `mutate()` recycles…"; "`sort()` and
  `order()` collate by `LC_COLLATE`…"; "`expect_false(identical(x, y))` cannot fail when the two
  are different types". 107 headings not read.
- `code-check-shell.md`: 1 heading read in full ("Git plumbing calls whose default answers a
  different question", for the scripts' `git status` and `git rev-parse`). 74 not read.
- `code-check-spatial.md`: index only; the diff has no spatial code. 98 not read.

## Findings

- **[severity: fragile]** `data-raw/multiscale_samples.R:250`, `data-raw/multiscale_shared.R:261`,
  `tests/testthat/test-recovery-bundle.R:259` and `:369` — the scripts and the bundle tests hold
  "a kind meets exactly where its margin is positive" with a strict `> 0`, while the verdict
  itself reads `>=` and `<=` (`R/recovery.R:60` and `:79`: `coverage >= bar[["coverage"]]`). Until
  this branch the margin read biases and calibrations only, which are continuous, so the two
  could not differ. The branch adds coverage to the margin, and a coverage of an estimate is a
  count of fits over `reps`: a count of exactly 9,000 of 10,000 is `0.9`, which meets
  (`recovery_meets_bar()` returns TRUE, run) with a margin of exactly 0. The script then stops
  at its `stopifnot()` after the whole run, having printed the table and written no bundle, and
  a bundle that did hold such a row fails the test.
  - Reproduced, not reasoned: `data-raw/multiscale_samples.R` with `reps` cut to 300 (committed
    in the clone) stopped with `Error: all(out$margin[out$meets] > 0) is not TRUE`; the row was
    the grid cell at site detection 0.96 with 35 sites, theta's coverage 270 of 300, `margin
    0.0000`, `nearest theta_coverage`, `meets TRUE`. The same script at 307 surveys (no count
    of 307 is 0.9) ran to its end.
  - The test side, planted: in the 307-survey bundle, a kind that meets given
    `theta_coverage = 0.9`, `margin = 0`, `nearest = "theta_coverage"` (what the script computes
    for it) fails `expect_identical(k$meets, k$margin > 0)`.
  - How likely at 10,000 surveys: `dbinom(9000, 10000, c)` is 1.3% at a true coverage of 0.90,
    0.8% at 0.897, 0.3% at 0.905 and 0.004% at 0.91. The numbers that sit there are the ones
    the grid exists to measure. In the short runs (a standard error near 0.017, so only a
    rough guide) these read near the line: theta's coverage at detection 0.96 with 35 and 40
    sites (0.902, 0.909) and the site state's with 35 (0.909), and in the shared-water script
    psi's coverage at correlations 0.5 and 0.75 (0.893 both) and theta's at carry 0.5 (0.903).
    The site state's coverage read as a count of surveys in these runs too (every value a
    multiple of 1/300). My estimate from those, not a measurement: of the order of 1 to 3% a
    run for each script. It is fixed for a given seed and code, so a run that hits it hits it
    again until the fits change.
  - The rule itself is not affected: at a margin of 0 a cell is not `inside` either way.
  - **Rule:** code-check.md "One fact derived twice"

- **[severity: fragile]** `R/pk_fit_multiscale.R:480` (item 2, the other reviewer's; reported
  because it was seen) — `design_search()` decides "linearly dependent" by `qr()`'s rank at its
  default tolerance of 1e-7, which also takes a design of full rank whose columns are nearly
  dependent. Such a design is searched as written, as before the branch, and its fit fails the
  `hessian` and `standard_errors` checks, so it is loud and no regression. What it contradicts
  is the help text added at `R/pk_fit_multiscale.R:82` ("The units of a covariate do not
  change the fit … So `~ x + I(x^2)` with `x` far from zero is the fit `~ poly(x, 2)` gives").
  Measured in the clone, 150 sites, psi on `~ x + I(x^2)`:
  - x with mean 20780 and sd 4 (a date as a number over about two weeks): `qr()` rank 2 of 3,
    searched as written, log-likelihood -459.661154 against -459.635714 from `~ poly(x, 2)`,
    `hessian` and `standard_errors` failed.
  - mean 1500, sd 0.4: the same (rank 2, -459.661224, both checks failed).
  - mean 2021, sd 0.8 and mean 30, sd 1: rank 3, the form is used, the log-likelihood equals
    poly's to six decimals, no check failed.
  - A linear term alone is only reached at a spread under about 1e-7 of the mean (mean 1e6,
    sd 0.05: searched as written, -477.73 against -459.66, both checks failed).
  The line for a square is a spread under about 3e-4 of the mean. Either the help text says
  where it stops holding, or the rank is read at a tolerance the form can stand.
  - **Rule:** code-check.md "A proxy is not the property"

- **[severity: fragile]** `data-raw/logs/multiscale_samples/README.md` (not in the diff) — the
  README of the samples logs still describes the script as it was: "It prints a line a kind …
  and whether the survey meets what a standard design is held to", two questions, and "writes
  the same table". The script now prints three lines of kinds (`table`, `grid`, `context`), the
  rule's two readings and the floor, answers a third question (where the floor belongs,
  peek#49), and writes `floor` into the bundle. The new README for the shared-water logs was
  written with its script; this one was left. No failure follows from it; it is listed because
  the brief asks whether what the READMEs say agrees with the code. It may be meant for the
  commit that adds the run's log.
  - **Rule:** code-check.md "Documentation Staleness"

## What was checked and held

Run in the clone, so the "Clean" parts are measurements:

- **The floor's rule is the rule its comment states.** `tests/testthat/test-recovery-multiscale-designs.R`:
  31 expectations pass. Each of the ten `ms-floor-*` rows was planted in
  `R/recovery-multiscale.R` in the clone and that file's tests run: every one turned a named
  test red (`ms-floor-missing` by an error counted against the test, 0 failed expectations and
  1 error; the other nine by failed expectations).
- **Every row of `data-raw/recovery_mutate.R`** (576) has edits of exactly two strings, each
  source found exactly once in its file, none replaced by itself (a static pass over the
  table; the rows outside `ms-floor-*` were not run).
- **The draws of `data-raw/multiscale_shared.R`**, copied out and simulated 3,000 times a kind:
  the two states of a pair correlate at 0.004, 0.250, 0.495 and 1 for `correlation` 0, 0.25,
  0.5 and 1, with both sites occupied 0.50 of the time; under `carry` 0.25, 0.5 and 1 the
  share of a lower site's samples holding DNA was 0.1505 / 0.599 / 0.660, 0.2985 / 0.6016 /
  0.7202 and 0.5992 / 0.6015 / 0.8415 for (upper only, lower only, both), against the header's
  formula 0.15 / 0.6 / 0.66, 0.3 / 0.6 / 0.72 and 0.6 / 0.6 / 0.84, and 0 with neither.
- **Both scripts ran end to end** with `reps` cut (shared 300, samples 307), and the five
  bundle tests were then run against the bundles they wrote: all expectations passed but the
  two that must not at this commit (`reps >= 10000`, and the package's floor 0.8 against the
  rule's answer).
- **The bundle tests fail on a wrong bundle.** Twenty plants, each a changed copy of a real
  bundle. Eighteen were noticed: a cell's `meets` flipped; a margin moved; the answer's floor
  moved; a cell's `inside` flipped; the context answer replaced; grid and context labels
  swapped; two grid rows swapped; `nearest` renamed; the nearest number changed with the margin
  left; a grid theta moved; the bundle's rule changed; the shared-water control swapped with
  another row; a verdict flipped; `false_presence` zeroed under carry; a mean moved against its
  bias; a fact changed; the control made to miss consistently; a coverage error halved. Two
  were not: psi's coverage moved by 0.01 where another number is the nearest, and `psi_sd` and
  `psi_se` changed. Both are what the test file's comment says it does not hold ("None holds
  the numbers themselves"), so neither is a finding.
- **Headers against code**: the columns, the truths each number is held against, the twelve
  distances (the same names in the same order in both scripts and both tests), the Monte Carlo
  error of a coverage (a share's for an estimate, the spread of each survey's share for a
  state, asserted equal in mean to the harness's coverage), the control's stop before the
  bundle is written, and the README of the shared-water logs all agree with the code.
- **Grid cells at their own site detection**: theta solved for a detection gives back exactly
  that detection (difference 0) for all five values with two and with three samples on this
  machine, so a cell at the floor is `in_rule` once the floor is applied.

Two notes, neither a finding:

- `data-raw/logs/multiscale_shared/README.md` ends "from 2026-11-25, the first file here". A
  log is dated by UTC at the run's start, so a run started after 00:00 UTC on the 26th (5 PM
  Vancouver time on the 25th) makes that date wrong by a day.
- Applying the floor edits `R/recovery-multiscale.R`, which is in the digest both bundles are
  held to, so both scripts are run again after that commit. The grid's numbers do not depend on
  `detected`, so the second run gives the same floor; the script prints "the rule's floor in
  the package as it ran" for exactly this.
