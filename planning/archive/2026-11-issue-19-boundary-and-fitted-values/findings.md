# Findings — What a fit reports at a boundary, and what the boundary check reads with covariates (#19)

## Issue context

**If we do it:** a fit at a boundary stops printing a standard error near zero beside an interval of nearly the whole scale, and the boundary check sees a slope that has run away when a formula has covariates. **If we never do:** #11 copies both onto three parameters, and where a covariate splits the sites the boundary check passes fits it exists to flag (81 of 200 in one construction).

## Problem

Two things a `pk_fit` reports that #18's read of the pattern against *Statistical Rethinking* and *Bayesian Data Analysis* marked `should change` (`research/bayesian_alignment.md`, rows `se_delta` and `boundary_reads_headline`).

**At a boundary, neither `se` nor the interval is a measurement.** `se` is the logit standard error times `estimate * (1 - estimate)`, which goes to zero at 0 and 1. The example in `?pk_diag_boundary` gives occupancy 0.99998 with `se` 0.0009 and an interval from 2e-28 to 1; the logit estimate behind both is 10.7 with a standard error of 38, which is where the optimiser stopped. BDA3 (ch. 16, p. 412) says of exactly such an estimate that it "and its standard error are essentially meaningless". The boundary check flags the fit; the row still reads as an estimate with a precision. Whether such a fit has an interval at all turns on the sign of an eigenvalue near zero, so it differs by platform, and in recovery an interval of nearly 0 to 1 counts as covering.

**With covariates, `pk_diag_boundary()` reads one value for each parameter.** It reads `fit$estimates`, which is the model's value at the mean of the design's columns, so it does not see a slope that has run away. With `psi ~ elev` and occupancy that switches at zero (separation, the case of BDA3 ch. 16, p. 412), on 200 surveys of 80 sites `boundary` passed in 81. In 77 of those 81 the `optimiser` check failed (code 1, the iteration limit, in 190 of the 200), no other check failed in any fit, and 4 came back with every check passed. That is one construction; #18's audit ran three others and found every check passed in 0.007 to 0.097 of fits (the code is in #18's findings and its `review-round3-meaning.md`). In the fit the review first looked at, 0.96 of the sites were fitted within 0.01 of 0 or 1 and the slope was 69.8 with a standard error of 57.0; a steep real effect also puts sites near 0 and 1 with a sound fit, so the share of sites there is not the test: the slope's standard error is.

## To settle at this issue's gate

What a `pk_fit` reports is the owner's to decide. Options, recommendation first in each:

- **A row whose own boundary check fails.**
  1. `se`, `lower` and `upper` are `NA`, and the diagnostics say why. The estimate stays, flagged.
  2. Keep the interval, drop `se`.
  3. Keep both, and document that neither is a measure of precision at 0 or 1.
- **What the boundary check reads when a formula has covariates.**
  1. The coefficients as well as the headline row: a slope whose standard error is missing or larger than a stated multiple of its estimate fails, since that is what a runaway slope looks like.
  2. Every fitted value, failing above a stated share within the limit (which also flags a steep real effect).
  3. The headline row, as now.

Two questions #18 marked as differences, not defects, that belong at the same gate because they are about the same table:

- **The headline row with covariates** is the mean of the fitted logits carried back to a probability (for a factor, a value no visit has: 0.306 where three passes were 0.529, 0.253 and 0.184 and the mean of the fitted values was 0.322). It is documented and is what the wrapped package reports. Keep it and say what it is, report the mean of the fitted values instead, or report no headline row when a formula has covariates. No recovery target holds this row today.
- **The word `pass`.** Five of the nine checks are exact conditions (a code and four counts), three are cuts on a continuous value (the eigenvalue; each estimate's distance from 0 or 1), and one is a test. A pass on any of them does not say an estimate is sound (the small design is biased +0.039 with almost no fit flagged), and on goodness of fit a pass is weak evidence. Keep `pass`, or name the column for what it is (not flagged).

## Run beside other issues

Started 2026-11-16 on the M4 Max, in the worktree `../peek-19`, beside #22 (the M4 Max), #23 (the M1 Max), #2 (the M1 Max): one session and one worktree each, all cut from `main` after #18 merged. The pull requests share `data-raw/recovery_mutate.R`, `research/recovery.md`, `research/bayesian_alignment.md`, `_pkgdown.yml`, `DESCRIPTION` and `NEWS.md`, so before this issue's pull request is opened:

- `git fetch origin && git merge origin/main` (a merge, not a rebase), keeping both sides' rows in the shared files.
- If `main` changed a file listed in `recovery_sources` (`R/recovery.R`), re-run `data-raw/recovery_run.R` and the mutation table `data-raw/recovery_mutate.R` after the merge (the table took 48 minutes on 2026-11-16).
- If this branch or the merge changed any file under `R/`, re-run `Rscript data-raw/bayesian_alignment_check.R` and correct the `file:line` of each row of `research/bayesian_alignment.md` whose line moved. The check reads the two books' PDFs from Zotero's storage and needs `pdftotext`; both machines have them.
- `/gh-pr-merge` is run for one pull request at a time, each after the one before has settled on `main`.

## Plan

- [ ] Tests first: a boundary fit, a factor covariate, a covariate that splits the sites.
- [ ] The change in `occupancy_core()`, `predict.pk_fit()` and `pk_diag_boundary()` as decided.
- [ ] Recovery: how a boundary row with no interval is counted (it is a miss today), with the logged run showing which numbers move.
- [ ] `research/bayesian_alignment.md`: the rows' verdicts, and the check re-run.

Relates to #18, #11


## The gate probe: which rule tells a runaway slope from a sound one (2026-11-16)

Run in plan mode, read-only, on `main` at `603aeb5` (the M4 Max, 19:32 UTC, 18 seconds). 200 seeded
surveys a row, `psi ~ elev` with `elev` standard normal. "split" is occupied where `elev > 0`
and empty elsewhere; the others draw occupancy from `plogis(slope * elev)`.

The issue's wording for a slope that has run away was "standard error larger than a stated
multiple of its estimate". It does not separate: a runaway slope's standard error is about the
size of its estimate (median ratio 0.87, 0.97 and 1.12 on the three split constructions), and a
sound slope near zero has a ratio far above 1. The standard error times the standard deviation
of the design column (logits per standard deviation of the covariate) does.

Counts of 200 fits:

| surveys (sites, visits, detection) | `boundary` passed | `optimiser` failed | every check passed | SE / abs(estimate) > 1 | > 2 | SE x SD > 2 | > 5 | > 10 | > 20 |
|---|---|---|---|---|---|---|---|---|---|
| split 80, 4, 0.9 (seed 21) | 81 | 190 | 4 | 55 | 0 | 200 | 199 | 199 | 199 |
| split 80, 3, 0.5 (seed 22) | 84 | 136 | 32 | 92 | 7 | 200 | 197 | 187 | 177 |
| split 30, 4, 0.9 (seed 23) | 71 | 190 | 3 | 143 | 18 | 200 | 200 | 200 | 200 |
| slope 0: 80, 4, 0.5 (seed 24) | 200 | 0 | 200 | 142 | 85 | 0 | 0 | 0 | 0 |
| slope 0: 30, 4, 0.5 (seed 25) | 200 | 0 | 200 | 143 | 82 | 0 | 0 | 0 | 0 |
| slope 1: 150, 8, 0.3 (seed 26) | 200 | 0 | 200 | 0 | 0 | 0 | 0 | 0 | 0 |
| slope 3: 150, 4, 0.5 (seed 27) | 200 | 0 | 200 | 0 | 0 | 3 | 0 | 0 | 0 |
| slope 3: 60, 4, 0.5 (seed 28) | 196 | 2 | 196 | 3 | 0 | 23 | 7 | 3 | 3 |

Among the fits with every check passed, SE x SD > 5 held in 3 of 4, 29 of 32 and 3 of 3 on the
split constructions, and in 3 of 196 on the last row (where estimates reach 177 with a standard
error of 293: a small survey a steep slope has nearly split).

SE x SD, quantiles (0, 0.05, 0.25, 0.5, 0.75, 0.95, 1):

| surveys | quantiles |
|---|---|
| split 80, 4, 0.9 | 4.65, 37, 56.1, 78.1, 113, 204, 531 |
| split 80, 3, 0.5 | 3.1, 9.56, 66.9, 98.5, 146, 284, 590 (2 missing) |
| split 30, 4, 0.9 | 29.9, 37.5, 49.7, 65.4, 89.1, 133, 207 |
| slope 0: 80 sites | 0.23, 0.235, 0.239, 0.245, 0.254, 0.279, 0.338 |
| slope 0: 30 sites | 0.379, 0.389, 0.406, 0.422, 0.457, 0.571, 1.65 |
| slope 1: 150 sites | 0.187, 0.196, 0.218, 0.235, 0.261, 0.312, 0.365 |
| slope 3: 150 sites | 0.374, 0.438, 0.532, 0.608, 0.761, 1.12, 3.22 |
| slope 3: 60 sites | 0.423, 0.573, 0.723, 0.991, 1.4, 2.81, 246 |

The share of sites fitted within 0.01 of 0 or 1 (the issue's option 2) is not the test: with a
true slope of 3 at 150 sites its median was 0.14 and its largest 0.58, in fits with every check
passed.

The rule's limit was fixed at the gate before any run at it: `qlogis(1 - distance)`, 4.6 logits
at the default 0.01. The probe counted at 2, 5, 10 and 20, not at 4.6.

```r
suppressMessages(pkgload::load_all(quiet = TRUE))
one <- function(y, elev) {
  f <- tryCatch(suppressWarnings(pk_fit_occupancy(y, psi = ~elev, site = data.frame(elev = elev), nsim = 0)), error = function(e) NULL)
  if (is.null(f)) return(NULL)
  co <- f$coefficients; s <- co[co$parameter == "psi" & co$term == "elev", ]
  d <- f$diagnostics; fl <- !is.na(d$pass) & !d$pass
  part <- peek:::fit_part(f, "psi")
  se_eta <- peek:::se_linear(f$designs$psi$x, part$vcov)
  near <- pmin(f$fitted$psi, 1 - f$fitted$psi) < 0.01
  c(est = s$estimate, se = s$se, ratio = s$se / abs(s$estimate), se_sd = s$se * sd(elev),
    max_se_eta = suppressWarnings(max(se_eta, na.rm = TRUE)), share_near = mean(near),
    bnd_pass = !any(fl[d$check == "boundary"]), opt_fail = fl[d$check == "optimiser"], all_pass = !any(fl))
}
run <- function(label, n, sim) {
  r <- do.call(rbind, lapply(seq_len(n), function(i) sim()))
  cat("\n==", label, ": fits", nrow(r), "\n")
  q <- function(v) paste(formatC(quantile(v, c(0, .05, .25, .5, .75, .95, 1), na.rm = TRUE), digits = 3, format = "g"), collapse = " ")
  for (k in c("est", "se", "ratio", "se_sd", "max_se_eta", "share_near")) cat(sprintf("%-11s %s  (NA %d)\n", k, q(r[, k]), sum(is.na(r[, k]))))
  cat("bnd_pass", sum(r[, "bnd_pass"]), " opt_fail", sum(r[, "opt_fail"]), " all_pass", sum(r[, "all_pass"]), "\n")
  for (k in c(1, 2, 5)) cat("  ratio >", k, ":", sum(r[, "ratio"] > k | is.na(r[, "ratio"])), "\n")
  for (L in c(2, 5, 10, 20)) cat("  se_sd >", L, ":", sum(r[, "se_sd"] > L | is.na(r[, "se_sd"])), "  among all_pass:", sum((r[, "se_sd"] > L | is.na(r[, "se_sd"])) & r[, "all_pass"] == 1), "\n")
  invisible(r)
}
split <- function(n, v, p) function() { elev <- rnorm(n); one(pk_sim_occupancy(n, v, psi = as.numeric(elev > 0), p = p), elev) }
slope <- function(n, v, p, b) function() { elev <- rnorm(n); one(pk_sim_occupancy(n, v, psi = plogis(b * elev), p = p), elev) }
set.seed(21); run("split 80,4,0.9", 200, split(80, 4, 0.9))
set.seed(22); run("split 80,3,0.5", 200, split(80, 3, 0.5))
set.seed(23); run("split 30,4,0.9", 200, split(30, 4, 0.9))
set.seed(24); run("null slope 80,4,0.5", 200, slope(80, 4, 0.5, 0))
set.seed(25); run("null slope 30,4,0.5", 200, slope(30, 4, 0.5, 0))
set.seed(26); run("slope 1, 150,8,0.3", 200, slope(150, 8, 0.3, 1))
set.seed(27); run("steep slope 3, 150,4,0.5", 200, slope(150, 4, 0.5, 3))
set.seed(28); run("steep slope 3, 60,4,0.5", 200, slope(60, 4, 0.5, 3))
```

## What the code does today (read at the gate)

- `wald_logit()` (`R/utils.R:5`) makes every probability row; `occupancy_core()` builds the
  headline rows with it (`R/pk_fit_occupancy.R:340`), and `predict.pk_fit()` both of its
  branches (`R/fit-object.R:116`, `:133`).
- `pk_diag_boundary()` reads `fit$estimates$estimate` only (`R/pk_diag_boundary.R:35`).
- `fit$designs$p$x` has a row for every site and visit, zero where no visit was made
  (`R/pk_fit_occupancy.R:238`), so a column's standard deviation for `p` is taken over the
  rows of visits made (`!is.na(fit$data$y)`, by site then visit).
- The diagnostics are made after the fit object (`R/pk_fit_occupancy.R:115`), and
  `gof_refit.pk_occupancy()` calls `occupancy_core()` for `fitted` only (`:423`).
- `recovery_run()` counts a missing interval as not covering (`R/recovery.R:78`) and keys a
  flag as `check: parameter` (`:71`).
- `data-raw/bayesian_alignment_check.R` fails on a check in the recovery flags that no row of
  `research/bayesian_alignment.md` owns (`:696`), so `boundary_slope` needs an owner there.
- The article asserts nine checks on its plain fit (`vignettes/occupancy.Rmd:262`); a fit with
  no covariates keeps nine.

## Errors Encountered

| Error | Resolution |
|-------|------------|

## The rule after the plan review (2026-11-16, 20:50 UTC)

The plan review (`review-plan.md`, B1) found the rule approved at the gate, a slope's standard
error times its column's standard deviation held to 4.6, misses a runaway coefficient on a
factor level: the standard deviation of a dummy column falls with the level's share of the
survey, and the standard error the search stops at falls with its size. Reproduced, with a
second rule beside it, 60 seeded surveys a row (30 at 2,000 sites, 100 for the quadratic), on
the code at `b57f6bf`:

- **A**, the approved rule: any `boundary_slope` row failed.
- **B**, a rule on fitted values: some row of the design has a fitted probability within 0.01
  of 0 or 1 whose logit is less than `z` standard errors from zero (or has no standard error).
- `head`: a headline `boundary` row failed. `other`: any other check failed.

| surveys | fits | A | head | other | B, z 1 | B, z 1.96 | B, z 3 |
|---|---|---|---|---|---|---|---|
| split 80 sites, 4 visits, p 0.9 | 60 | 60 | 31 | 58 | 22 | 60 | 60 |
| split 80, 3, 0.5 | 60 | 59 | 33 | 40 | 45 | 59 | 60 |
| split 400, 4, 0.9 | 60 | 60 | 43 | 46 | 4 | 60 | 60 |
| split 2,000, 4, 0.9 | 30 | 30 | 24 | 0 | 0 | 29 | 30 |
| `p ~ pass`, p (1, 0.4, 0.2), 150 sites | 60 | 60 | 0 | 0 | 60 | 60 | 60 |
| same, 600 sites | 60 | 20 | 0 | 0 | 20 | 60 | 60 |
| same, 2,000 sites | 30 | 15 | 0 | 0 | 11 | 21 | 30 |
| `psi ~ hab`, a level detected at all 5 of 200 sites | 60 | 31 | 0 | 0 | 60 | 60 | 60 |
| same, 20 of 200 | 60 | 55 | 0 | 0 | 60 | 60 | 60 |
| same, 5 of 1,000 | 60 | 1 | 0 | 1 | 60 | 60 | 60 |
| same, 50 of 1,000 | 60 | 9 | 0 | 0 | 59 | 60 | 60 |
| `psi ~ 0 + hab`, 5 of 200 | 60 | 33 | 0 | 0 | 60 | 60 | 60 |
| sound: slope 0, 80 sites | 60 | 0 | 0 | 0 | 0 | 0 | 0 |
| sound: slope 0, 30 sites | 60 | 2 | 2 | 1 | 2 | 2 | 2 |
| sound: slope 1, 150 sites, 8 visits | 60 | 0 | 0 | 0 | 0 | 0 | 0 |
| sound: slope 3, 150 sites | 60 | 0 | 0 | 0 | 0 | 0 | 1 |
| slope 3, 60 sites | 60 | 1 | 0 | 0 | 0 | 5 | 39 |
| sound: slope 5, 300 sites | 60 | 0 | 0 | 0 | 0 | 0 | 0 |
| sound: `~ x + I(x^2)`, x ~ N(10, 1), 150 sites | 100 | 7 | 0 | 0 | 0 | 1 | 8 |
| sound: `p ~ pass`, p (0.6, 0.4, 0.2), 150 sites | 60 | 0 | 0 | 0 | 0 | 0 | 0 |
| sound: `p ~ pass`, p (0.97, 0.4, 0.2), 600 sites | 60 | 0 | 0 | 0 | 0 | 0 | 0 |

Seeds 101 to 112 and 121 to 129, in row order. The two fits flagged at slope 0 and 30 sites are
headline boundary fits. In the factor rows another check failed in 1 fit of 450
(`psi ~ hab`, 5 of 1,000), so all but at most one of the fits A missed came back with every
check passed.

The code of that second probe, as run (stdin to `Rscript --vanilla`, from the package root, on
the code at `b57f6bf`; `A` reads the `boundary_slope` rows that commit had):

```r
suppressMessages(pkgload::load_all(quiet = TRUE))
one <- function(y, psi = ~1, p = ~1, site = NULL, visit = NULL) {
  f <- tryCatch(suppressWarnings(pk_fit_occupancy(y, psi = psi, p = p, site = site, visit = visit, nsim = 0)), error = function(e) NULL)
  if (is.null(f)) return(NULL)
  d <- f$diagnostics; fl <- !is.na(d$pass) & !d$pass
  zmin <- Inf
  for (par in c("psi", "p")) {
    part <- peek:::fit_part(f, par); x <- f$designs[[par]]$x
    if (par == "p") x <- x[as.vector(t(!is.na(f$data$y))), , drop = FALSE]
    x <- unique(x); eta <- drop(x %*% part$beta); se <- peek:::se_linear(x, part$vcov)
    pr <- plogis(eta); near <- pmin(pr, 1 - pr) < 0.01
    if (any(near)) { z <- abs(eta[near]) / se[near]; z[is.na(z)] <- 0; zmin <- min(zmin, z) }
  }
  c(A = any(fl[d$check == "boundary_slope"]), head = any(fl[d$check == "boundary"]),
    other = any(fl[!d$check %in% c("boundary", "boundary_slope")]), B1 = zmin < 1, B2 = zmin < 1.96, B3 = zmin < 3)
}
run <- function(label, sim, n = 60) {
  r <- do.call(rbind, lapply(seq_len(n), function(i) sim()))
  cat(sprintf("%-44s fits %3d | A %3d | head %3d | other %3d | B z<1 %3d  z<1.96 %3d  z<3 %3d\n", label, nrow(r),
      sum(r[, "A"]), sum(r[, "head"]), sum(r[, "other"]), sum(r[, "B1"]), sum(r[, "B2"]), sum(r[, "B3"])))
}
split <- function(n, v, p) function() { e <- rnorm(n); one(pk_sim_occupancy(n, v, psi = as.numeric(e > 0), p = p), psi = ~elev, site = data.frame(elev = e)) }
slope <- function(n, v, p, b) function() { e <- rnorm(n); one(pk_sim_occupancy(n, v, psi = plogis(b * e), p = p), psi = ~elev, site = data.frame(elev = e)) }
passf <- function(n, pp) function() { pass <- matrix(as.character(rep(1:3, each = n)), n, 3); one(pk_sim_occupancy(n, 3, psi = 0.7, p = pp), p = ~pass, visit = list(pass = pass)) }
hab <- function(n, k, f = ~hab) function() { h <- factor(rep(c("b", "a"), c(k, n - k))); y <- pk_sim_occupancy(n, 5, psi = ifelse(h == "b", 1, 0.5), p = 0.5); y[h == "b", 1] <- 1L; one(y, psi = f, site = data.frame(hab = h)) }
poly2 <- function() { x <- rnorm(150, 10, 1); one(pk_sim_occupancy(150, 5, psi = plogis(0.8 * (x - 10)), p = 0.5), psi = ~ x + I(x^2), site = data.frame(x = x)) }
set.seed(101); run("split 80,4,0.9", split(80, 4, 0.9))
set.seed(102); run("split 80,3,0.5", split(80, 3, 0.5))
set.seed(103); run("split 400,4,0.9", split(400, 4, 0.9))
set.seed(104); run("split 2000,4,0.9", split(2000, 4, 0.9), 30)
set.seed(105); run("p~pass p=(1,.4,.2) 150 sites", passf(150, c(1, .4, .2)))
set.seed(106); run("p~pass p=(1,.4,.2) 600 sites", passf(600, c(1, .4, .2)))
set.seed(107); run("p~pass p=(1,.4,.2) 2000 sites", passf(2000, c(1, .4, .2)), 30)
set.seed(108); run("psi~hab b all detected 5 of 200", hab(200, 5))
set.seed(109); run("psi~hab 20 of 200", hab(200, 20))
set.seed(110); run("psi~hab 5 of 1000", hab(1000, 5))
set.seed(111); run("psi~hab 50 of 1000", hab(1000, 50))
set.seed(112); run("psi~0+hab 5 of 200", hab(200, 5, ~ 0 + hab))
set.seed(121); run("slope 0, 80 sites", slope(80, 4, 0.5, 0))
set.seed(122); run("slope 0, 30 sites", slope(30, 4, 0.5, 0))
set.seed(123); run("slope 1, 150,8,0.3", slope(150, 8, 0.3, 1))
set.seed(124); run("slope 3, 150,4,0.5", slope(150, 4, 0.5, 3))
set.seed(125); run("slope 3, 60,4,0.5", slope(60, 4, 0.5, 3))
set.seed(126); run("slope 5, 300,4,0.5", slope(300, 4, 0.5, 5))
set.seed(127); run("x + I(x^2), x ~ N(10,1), 150 sites", poly2, 100)
set.seed(128); run("p~pass p=(.6,.4,.2) 150 sites", passf(150, c(.6, .4, .2)))
set.seed(129); run("p~pass p=(.97,.4,.2) 600 sites (real, high)", passf(600, c(.97, .4, .2)))
```

The rows marked sound are 520 fits (seven rows of 60 and the quadratic's 100), of which the kept
rule flagged 3. The question put to the owner said 460: a miscount of the same rows.

## A sound steep effect with a quadratic (2026-11-16, about 21:50 UTC, code-check round 2)

Round 2 said no mutation row could redden the quadratic test, whose fit had no fitted value near
0 or 1. Giving it one showed the kept rule flags a sound fit: a true slope of 2.5 fitted as
`x + I(x^2)`. Measured, 60 seeded surveys a row, 5 visits, detection 0.5, on the code at
`930ba63` plus round 2's fixes (`value` is the row's ratio):

| surveys | fits | `boundary_fitted` failed | headline | other | value, 5% | value, median | share of sites near 0 or 1, median |
|---|---|---|---|---|---|---|---|
| truth 2.5, fitted `x + I(x^2)`, 150 sites (seed 201) | 60 | 29 | 0 | 4 | 1.11 | 1.98 | 0.06 |
| same, 300 sites (202) | 60 | 12 | 0 | 0 | 1.64 | 2.31 | 0.07 |
| same, 1,000 sites (203) | 60 | 1 | 0 | 0 | 2.39 | 3.41 | 0.07 |
| truth 2.5, fitted `poly(x, 2)`, 300 sites (204) | 60 | 15 | 0 | 0 | 1.41 | 2.69 | 0.08 |
| truth 1.5, fitted `x + I(x^2)`, 300 sites (205) | 60 | 0 | 0 | 0 | 2.49 | 3.19 | 0.01 |
| truth 3, fitted `x + w`, w noise, 150 sites (206) | 60 | 0 | 0 | 0 | 3.65 | 4.41 | 0.15 |
| same, 300 sites (207) | 60 | 0 | 0 | 0 | 5.16 | 6.26 | 0.14 |
| truth 2.5, fitted `x`, 300 sites (208) | 60 | 0 | 0 | 0 | 6.70 | 7.46 | 0.07 |
| truth 4, fitted `x`, 150 sites (209) | 60 | 0 | 0 | 0 | 3.56 | 4.77 | 0.25 |
| truth 4, fitted `x`, 1,000 sites (210) | 60 | 0 | 0 | 0 | 11.60 | 12.56 | 0.25 |
| truth 6, fitted `x`, 300 sites (211) | 60 | 0 | 0 | 0 | 4.88 | 5.96 | 0.45 |

The flag is true of a site in the tail. Its consequence was the problem: the plan blanked every
interval of a flagged parameter. The owner chose per-row blanking (third answer).

```r
suppressMessages(pkgload::load_all(quiet = TRUE))
one <- function(y, psi, site) {
  f <- tryCatch(suppressWarnings(pk_fit_occupancy(y, psi = psi, site = site, nsim = 0)), error = function(e) NULL)
  if (is.null(f)) return(NULL)
  d <- f$diagnostics; fl <- !is.na(d$pass) & !d$pass
  near <- mean(pmin(f$fitted$psi, 1 - f$fitted$psi) < 0.01)
  c(fitted = any(fl[d$check == "boundary_fitted"]), head = any(fl[d$check == "boundary"]), other = any(fl[!grepl("^boundary", d$check)]),
    value = d$value[d$check == "boundary_fitted"][1], near = near)
}
run <- function(label, sim, n = 60) {
  r <- do.call(rbind, lapply(seq_len(n), function(i) sim()))
  cat(sprintf("%-52s fits %3d | fitted-row flags %3d | head %2d | other %2d | value q05 %.2f med %.2f | near share med %.2f\n", label, nrow(r),
      sum(r[, "fitted"]), sum(r[, "head"]), sum(r[, "other"]), quantile(r[, "value"], .05, na.rm = TRUE), median(r[, "value"], na.rm = TRUE), median(r[, "near"])))
}
quad <- function(n, b, f = ~ x + I(x^2), mu = 10) function() { x <- rnorm(n, mu, 1); one(pk_sim_occupancy(n, 5, psi = plogis(b * (x - mu)), p = 0.5), f, data.frame(x = x)) }
two <- function(n, b) function() { x <- rnorm(n); w <- rnorm(n); one(pk_sim_occupancy(n, 5, psi = plogis(b * x), p = 0.5), ~ x + w, data.frame(x = x, w = w)) }
lin <- function(n, b, v = 5) function() { x <- rnorm(n); one(pk_sim_occupancy(n, v, psi = plogis(b * x), p = 0.5), ~x, data.frame(x = x)) }
set.seed(201); run("linear truth 2.5, fitted x + x^2, 150 sites", quad(150, 2.5))
set.seed(202); run("linear truth 2.5, fitted x + x^2, 300 sites", quad(300, 2.5))
set.seed(203); run("linear truth 2.5, fitted x + x^2, 1000 sites", quad(1000, 2.5))
set.seed(204); run("linear truth 2.5, fitted poly(x, 2), 300 sites", quad(300, 2.5, ~ poly(x, 2)))
set.seed(205); run("linear truth 1.5, fitted x + x^2, 300 sites", quad(300, 1.5))
set.seed(206); run("truth 3 x, fitted x + w (w noise), 150 sites", two(150, 3))
set.seed(207); run("truth 3 x, fitted x + w (w noise), 300 sites", two(300, 3))
set.seed(208); run("truth 2.5 x, fitted x, 300 sites", lin(300, 2.5))
set.seed(209); run("truth 4 x, fitted x, 150 sites", lin(150, 4))
set.seed(210); run("truth 4 x, fitted x, 1000 sites", lin(1000, 4))
set.seed(211); run("truth 6 x, fitted x, 300 sites", lin(300, 6))
```
