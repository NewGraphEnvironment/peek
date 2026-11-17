# Findings — Carry the probability that a site holds the species on the fit (#20)

## Issue context

**If we do it:** a fit says how likely each site with no detection is to hold the species. **If we never do:** the question a survey is most often asked (was it here?) is answered only for the sites where it was seen, and #11 and #12 inherit a fit object with no place for an unseen state.

## Problem

The occupancy likelihood sums the unseen state out, and `pk_fit` never gives it back: `fit$fitted$psi` is occupancy before the visits, the same for a site with five empty visits as for a site with one. The probability that a site with no detection is occupied follows from the fitted values by one line,

`psi * prod(1 - p) / (psi * prod(1 - p) + 1 - psi)`

over the visits made, and it is 1 for a site with a detection. *Statistical Rethinking* (ch. 15, p. 517) is explicit that a state summed out can be computed afterwards, so that nothing is given up. #18's review marked its absence `should change` (`research/bayesian_alignment.md`, row `no_site_state`); its audit checked the value against `unmarked::ranef()` to the last digit.

Three things the review found that this issue has to carry:

- **Its interval is not one line.** The value is; its uncertainty needs the coefficients' covariance.
- **At a boundary fit it is 1 at every site**, so it inherits whatever is decided for a row whose boundary check fails.
- **With one occupancy for all sites, its mean over sites is the estimate of psi again.** The share of the surveyed sites occupied is a new number only with covariates, or with an interval of its own.

## To settle at this issue's gate

- **Where it lives on the fit.** Recommended: a tidy table, one row per site (`site`, `detected`, the probability), as a part of the fit, in line with "tables made from a fit live on the fit". Alternative: a column of `fit$fitted`.
- **Whether it carries an interval**, and how. Recommended: decide after measuring one by simulation from the coefficients' covariance against the simulator's true state. Alternative: the value only, said plainly.
- **Its name**, in the pattern's words, since #11 has two unseen states (a site, a sample).

## Plan

- [ ] Tests first, against a hand calculation and against `unmarked::ranef()` as an oracle.
- [ ] The table.
- [ ] Recovery: the simulator already carries the state (`attr(y, "truth")$z`), so hold the probabilities to it (calibration: of sites given 0.3, about 0.3 are occupied) on every design.
- [ ] The article gains one paragraph and one figure of it.
- [ ] `research/bayesian_alignment.md`: the row's verdict, and the check re-run.

Relates to #18, #11


## The gate probe (2026-11-17 00:08 UTC, read-only, at `17adc30`, before #19 was merged in)

400 seeded surveys a design (`set.seed(20261116)`), each fitted as the design fits it. For every
site with no detection: the probability, a Wald interval on the logit scale from the exact
gradient, and for the first 100 surveys an interval from 400 draws of the coefficients from
their covariance. `truth` is the formula at the simulator's `psi` and `p`; `calib` is the mean
probability minus the share of those sites truly occupied. Pooled over sites, so a survey with
more undetected sites weighs more; the plan's rule averages per survey instead.

| design | sites | bias | calib | cover, Wald | cover, Wald (first 100) | cover, simulated (first 100) | boundary flagged |
|---|---|---|---|---|---|---|---|
| camera_weeks | 21216 | 0.000953 | 0.002716 | 0.965 | 0.948 | 0.936 | 0.0000 |
| pcr_visits | 42496 | 0.001771 | 0.000487 | 0.942 | 0.914 | 0.913 | 0.0000 |
| drops | 24994 | -0.002512 | -0.007167 | 0.931 | 0.901 | 0.890 | 0.0000 |
| long_weak | 13708 | 0.013699 | 0.014723 | 0.955 | 0.959 | 0.943 | 0.0000 |
| covariates | 33507 | 0.001637 | 0.002386 | 0.955 | 0.948 | 0.942 | 0.0000 |
| falling_p_by_pass | 26076 | 0.010838 | 0.008219 | 0.989 | 0.978 | 0.935 | 0.0000 |
| low_p | 34582 | 0.150719 | 0.150310 | 0.941 | 0.948 | 0.928 | 0.2975 |
| small | 4751 | 0.061484 | 0.060349 | 0.982 | 0.975 | 0.924 | 0.0200 |
| rare | 65322 | 0.033150 | 0.032309 | 0.967 | 0.969 | 0.949 | 0.0125 |

The interval's arithmetic, as probed (`p0` is the fitted detection with 0 where no visit was
made; `xs`, `xp` the two designs; `J` visits):

```r
eta <- drop(xs %*% b_psi) + rowSums(log1p(-p0))          # the logit of the probability, exactly
gp  <- -rowsum(xp * as.vector(t(p0)), rep(seq_len(n), each = J))   # d eta / d b_p
g   <- cbind(xs, gp)                                      # d eta / d b_psi is xs
se  <- sqrt(pmax(rowSums((g %*% fit$vcov) * g), 0))
wald_logit(eta, se, level)
```

The probe predates #19 on this tree, so no row was blanked at a boundary: `low_p`'s coverage
will fall once flagged fits have no interval.

## What #19 put on main that this builds on

`fit_checked()` and `boundary_flagged()` (`R/fit-object.R`), `interval_cols`, `no_interval()`
and `fitted_ratio()` (`R/utils.R`), the `boundary_fitted` row (`R/pk_diag_boundary.R`), and the
hard design `split` (`R/recovery-occupancy.R`).

## The alignment check's hold on this row

`data-raw/bayesian_alignment_check.R`: the anchor `no_site_state` names the `fitted = list(...)`
line of `R/pk_fit_occupancy.R`, and `mentions$no_site_state` holds the count of lines matching
`ranef|bup\(|conditional|posterior|occupied|z_hat` at 0. Both change with the row.

## Errors Encountered

| Error | Resolution |
|-------|------------|
| The gate synced to `17adc30`; #19 merged during exploration | Re-fetched, read #19's diff from `origin/main`, branch cut at `f3ccce6` |

## The plan review (2026-11-17, `review-plan.md`), each finding probed before it was taken

| finding | verdict |
|---|---|
| B1 `@export` rebound to `occupancy_states()` | Confirmed: `NAMESPACE` had `export(occupancy_states)` and no `S3method(diag_sample,pk_occupancy)`. Tag moved back; `NAMESPACE` is as on `main`. |
| G1 a state from a stuck `psi` keeps an interval | Confirmed on #19's quadratic survey, seed 45. Taken: a row is blank where a fitted value it is computed from is stuck. |
| G2, A1 calibration has no standard error | Taken: `calibration_mcse`. The rule is unchanged. |
| G3, G4 the alignment files | Taken as Phase 4's checklist. |
| G5 a survey with no undetected site | Taken: standard designs assert `n`. |
| G6 detected sites with no covariance | The test's title says undetected; a detected site is known whatever the covariance. |
| G7 truth helper | Taken in Phase 3: `sim$y`, index by `site`, and psi 1 with p 1. |
| G8 nothing in the diagnostics names a row blanked by its own rule | Said in the documentation. |
| O1, O2, O4 | Taken: order of Phase 4, bundle tests red until the run, assertions inside existing blocks. |
| O3 red not verifiable from the tree | The red run is in `progress.md`; tests and code landed in one commit, `0697518`. |
| A2, A3 calibration bins | Taken: bins dropped; calibration is said to be a check of the truth against `z`. |
| A4 `drops` coverage margin | Noted; a miss goes to the owner. |
| A5 `ranef()` oracle at another optimum | Not seen: the three comparisons agree to 1e-8. |
| A6 the id `no_site_state` | Kept: renaming touches five files for no reader. |
| S1 | Not split. |
| S2 the attribute contract | Taken: `CLAUDE.md`. |
| AC1 to AC4 | Taken, in the plan. |

## Errors Encountered (continued)

| Error | Resolution |
|-------|------------|
| A helper inserted between `#' @export` and `diag_sample.pk_occupancy` took the tag | Moved it back; `code-check-r.md`, "Inserting a helper between a roxygen block and its function rebinds `@export`" |
| #19's quadratic survey (5 visits, p 0.5) has no site whose state is itself stuck | Three visits at p 0.4, seeds 81 and 72, found by a probe of seeds 70 to 84 |
| A scripted edit of `task_plan.md` matched text across a line wrap that was not there and stopped; `0697518` went in with part of the plan's corrections | The rest landed in the next commit |
| The designs' `states` were made in a `for` loop, so every design's `occupied()` was the loop's last choice and `closure` was read at the first visit; the first run's "+0.149 against ever used" was against the first visit | `force(occupied)`; found by the unit test of a design's states, before any number was written into a test's comment as fact. Against ever used it is -0.167 |
