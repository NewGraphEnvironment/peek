# Code-check round 3 (#12): removal, the fish-missed mechanism

## Checklist read

- code-check-python.md, read in full (nothing in this diff is Python).
- code-check.md: the prose of every H3 under `## Mechanisms`, rows skipped; "A guard that fails
  toward pass", "A fixture that cannot reach the failure mode" and "A proxy is not the property"
  read closely.
- code-check-r.md, full sections: "`chk::chk_whole_number()` passes `Inf` and near-whole doubles",
  "`tolerance` in testthat is RELATIVE...", "`as.integer(\"NaN\")` is `0`...",
  "`tryCatch(warning = )` DISCARDS the value...", "Do not abort inside a handler for a warning
  raised from C++...".
- code-check-shell.md and code-check-spatial.md: no heading's tool, shape or pattern is used by
  the R/ and tests/ changes (no shell, no spatial code), so none opened beyond the index.

How checked: read every changed file under R/ in full and the shared diffs; ran
`test-pk_fit_removal.R`, `test-pk_sim_removal.R`, `test-pk_history_build.R` and `test-recovery.R`
with `NOT_CRAN=true` (0 failed, 0 skipped); confirmed all 385 mutation rows' sources occur exactly
once in the current tree (the script's own pre-check, re-run by parsing `mutations`); and checked
the arithmetic numerically against a 300-bit Rmpfr reference (scripts in the session scratchpad,
`r3/grid.R`, `r3/score.R`, `r3/edge.R`). Nothing in the checkout was edited.

## Findings

- **[severity: fragile]** R/pk_fit_removal.R:128-132, R/pk_sim_removal.R:54,66,
  R/pk_history_build.R:289 — a whole number of fish above `.Machine$integer.max` passes each
  guard and then becomes `NA` through `as.integer()`, with only a coercion warning.
  - `pk_fit_removal(matrix(c(3e9, 1e9, 1), 1))`: `removal_data()` admits it (finite, whole, >= 0),
    `as.integer(round(y))` gives `NA`, and the fit stops with
    "argument is not interpretable as logical", an error that names nothing about `y`.
  - `pk_sim_removal(1, 3, n_fish = 3e9, p = 0.5)`: `chk::chk_lt(n_fish, Inf)` admits it,
    `as.integer(round(n_fish))` gives `NA`, and the survey comes back all `NA` with four warnings.
    This is reached from `gof_simulate.pk_removal()` whenever a fitted abundance passes 2^31, which
    a nearly flat catch reaches with no huge cell: `y = matrix(c(100001, 100000, 99999), 1)`,
    `nsim = 3` gives 12 warnings and a gof row "not run: the statistic could not be computed"
    (so about 800 warnings at the default `nsim = 199`). There `p` is flagged at the boundary, so
    no estimate is wrong; the cost is the warnings and a misleading reason.
  - `pk_history_build(count = TRUE)` refuses a single `count` above the limit (line 174), but a
    cell that sums several rows past it (two rows of 2e9 at one pass, different `time`s) is written
    `NA` at line 289 with a warning: a fished pass reads as "cannot say".
  - Reach is small (catches of fish in the billions, or ~1e5 at a site with a flat catch), which
    is why this is fragile rather than a bug. The integer range is the property; `Inf` and "each
    row" are the proxies the guards test.
  - **Rule:** code-check.md "A proxy is not the property"

No other finding. The mechanism enumeration below found every place sound over the range the
model hands to a user.

## Mechanism and enumeration

**Mechanism.** The model's whole point is the fish missed, `N - T = T q^K / (1 - q^K)` (its share
is `q^K`, `q = 1 - p`), and the code assumed it is of ordinary size: comparable to `N`, large
next to its own standard error, and far above the rounding error of `N` and `T`. It is not: it
runs from about `T / (K p)` at a low `p` to far below one fish, and below `T`'s last bit, at a
high `p` or many passes. Round 1 used it as a linear divisor (`se / (N - T)` on a first-order log
step, unbounded as it goes to 0); round 2 derived it as the difference of two nearly equal
numbers (`n_hat - total`, `1 - caught`). The other forms the same assumption takes are a
remainder `1 - x` with `x` near 1 (and its mirror, two O(1) terms whose O(p) difference is
wanted as `caught` goes to 0), squaring the small quantity (underflow), and adding it back onto
`T` (absorption).

**What bounds the range that matters.** `fit_checked()` blanks every `N` row's `se`, `lower` and
`upper` when any `boundary` row fails, and `diagnostics_all()` runs the check at its default
distance 0.01. So an `N` interval reaches a user only for `p` in [0.01, 0.99], that is
`b` in [-4.6, 4.6]. Outside it the numbers below matter only where they are kept (the estimate,
and the coefficient table's `se`, which keeps what the search returned).

Range checked for each line: `b` from -20 to 20 by 0.5 plus `qlogis(0.01)` and `qlogis(0.99)`;
`K` 2 to 20; `T` 0 (by reading), 1, 7, 1e3, 1e6, 2e9; `se_b` 0.01, 0.3, 3; against Rmpfr at 300
bits. Inside [0.01, 0.99] the interval block matched the reference everywhere: `n_hat` to 1e-10
relative, `se` to 1e-8, `floor`/`ceiling` identical, `T <= lower <= n_hat <= upper`.

- R/pk_fit_removal.R:153 `log_caught <- log(-expm1(k * log_q))` — **sound**. `1 - q^K` taken by
  `expm1` from `log q`, accurate at `p = plogis(-20)` (about `K p`) and at `plogis(20)` (exactly
  1 is correct to 1e-174). The nll's `log_p - log_caught` subtracts two values near -20 to get
  about `-log K`: absolute error ~1e-15, harmless.
- R/pk_fit_removal.R:164-165 score, `share <- exp(k log_q) / -expm1(k log_q)` and
  `q - k * p * share` — **sound inside the range; cancels at the low edge**. As `p` goes to 0,
  `q` and `k p share` are both about 1 and their difference is about `(K - 1) p / 2`: measured
  relative error 1.7e-12 at most for `|b| <= 4.6`, 6e-6 at `b = -20`. Through `optimHess()` the
  Hessian is off by up to 1.1e-3 relative at `b = -20` (8e-7 inside). Only a flagged fit's
  coefficient `se` reads it there. A catch whose mean pass is exactly the middle pass
  (`c(5, 5, 5)`) makes the true curvature O(p^2), below that noise: the fit returns coefficient
  `se` 230555 and a failed `hessian` row, `p` flagged, `catch_declines` failed. That is the
  documented "where the search stopped", not a defect.
- R/pk_fit_removal.R:196 `caught <- -expm1(k * log_q)` — **sound**, same reasoning as line 153;
  this is the round 2 fix's form.
- R/pk_fit_removal.R:197 `pi <- exp(log p + (j - 1) log_q)` — **sound**; no subtraction, no
  underflow for `K <= 20` (smallest `exp(-400)`).
- R/pk_fit_removal.R:199 `n_hat <- total / caught` — **sound**; a quotient, matched the reference
  everywhere.
- R/pk_fit_removal.R:202 `d_caught <- k * p * exp(k * log_q)` — **sound**; product of positives.
- R/pk_fit_removal.R:205 `missed_share <- exp(k * log_q)` — **sound** (round 2's fix): `q^K`
  taken from its log, never as `1 - caught`. Does not underflow for `K <= 20` in [-20, 20].
- R/pk_fit_removal.R:206 `var_n <- total * missed_share / caught^2 + (total / caught^2)^2 * ...`
  — **sound**; sum of positives, no remainder. `caught^2 >= 1.6e-17` and the largest term about
  1e52 at `T = 2e9`, so no overflow.
- R/pk_fit_removal.R:211 `missed <- total * missed_share / caught` — **sound** (round 2's fix):
  the small quantity built as a product, not a difference.
- R/pk_fit_removal.R:212 `spread <- exp(z * sqrt(log(1 + se_n^2 / missed^2)))` — **sound inside
  the range** (round 1's fix, bounded where few fish were missed). The squares are taken
  separately, so `missed^2` underflows to 0 once `missed < ~1.5e-154`; that needs `q^K` below
  about 1e-154, reached only at `b >= 19` with `K >= 19`, where `p` is flagged. There
  `se_n^2 / 0 = Inf`, `spread = Inf`, and `no_interval()` blanks the row, which the flag blanks
  anyway. A site with no catch gives `0 / 0 = NaN` and is blanked as intended.
- R/pk_fit_removal.R:213 `lower <- floor(total + missed / spread)` — **sound**. Agreed with the
  reference everywhere inside the range; it differs only at `b <= -11.5`, where `T + missed`
  passes 2^53 at `T = 2e9`, and those rows are flagged.
- R/pk_fit_removal.R:214 `upper <- ceiling(total + missed * spread)` — **sound in effect, with a
  known absorption**. Where `missed * spread` is below half a unit in the last place of `T`, the
  sum rounds to `T` and `upper` is `T`, where the widened interval is `T + 1`. Inside the range
  that needs `q^K` below about 7e-23 (for example `p = 0.99` with `K >= 12`). The chance that any
  fish was missed there is about `N q^K < 1e-20`, so coverage cannot move. The grid compared
  after converting the reference to double, so it could not see this; the analysis is by hand.
- R/pk_fit_removal.R:220 `no_interval(abundance, !is.finite(spread))` — **sound**: the one test
  that a site has nothing to take a log of, reached by `T = 0` (`NaN`) and by the flagged
  underflow above (`Inf`), both of which should have no interval.
- R/pk_fit_removal.R:227 `loglik <- sum(lgamma(total + 1)) - sum(lgamma(y + 1)) - nll` —
  **sound**; large terms cancel to absolute error ~1e-9 at catches of 1e6.
- R/pk_fit_removal.R:244, 255, 262, 289 `removal_mean_pass(y) < (k + 1) / 2` — **sound**; a ratio
  of whole numbers against a half-integer, exact unless the catch passes ~1e15.
- R/pk_fit_removal.R:272-273 `expected <- sum(y) * pi / sum(pi)` — **sound**; no remainder.
- R/pk_fit_removal.R:297 `round(fit$fitted$N)` into the simulator — not this mechanism, but where
  `N` is large (low `p`) it reaches the integer limit: the finding above.
- R/pk_sim_removal.R:72-73 `rbinom(n_site, left, p[j])`, `left <- left - y[, j]` — **sound**;
  whole-number arithmetic, exact.
- R/recovery-removal.R:100 `caught <- 1 - prod(1 - rep_len(facts$p, facts$passes))` — the round 2
  form, **sound here**: it is used as `caught` (`facts$N * caught >= 30`), never as the missed
  share, so its cancellation costs at most 1e-16 of `caught` at a high `p`, and about 5e-8
  relative at `p = plogis(-20)`. Neither can move the comparison with 30.
- R/recovery-removal.R:132-135 targets — **sound**; no arithmetic on the missed fish.
- R/utils.R `wald_logit()` `se_eta * est * (1 - est)` (shared, unchanged) — `1 - est` cancels as
  `est` nears 1: relative error 1e-14 at `p = 0.99`, about 1e-7 at `plogis(20)`, flagged and
  blanked there. **Sound.**
- R/pk_diag_boundary.R:89 `value <- pmin(est, 1 - est)` (shared, changed to read only rows with a
  design) — **sound**; the remainder is compared with 0.01, far above its error.
- R/utils.R `fitted_ratio()` `pmin(plogis(eta), plogis(-eta))` — **sound**; symmetric form, no
  remainder.
- R/recovery.R:41 `off[counted] <- abs(summary$bias[counted]) / summary$truth[counted]` — **sound**;
  a quotient over the mean truth, which is at least 10 fish in every removal design.
- R/recovery.R:143-148 `by_survey <- tapply(err, x$survey, mean)`, `mcse` from it — **sound**; no
  remainder of near-equal numbers; one survey gives `sd = NA`, which `recovery_meets_bar()` does
  not read.
- R/fit-object.R:77-79 `fit_checked()` blanking derived rows when any parameter is flagged —
  **sound**, and it is what bounds every interval above to `p` in [0.01, 0.99].
- R/pk_history_build.R:174-178, 289 the count path — no subtraction; the integer limit is the
  finding above.

/Users/airvine/Projects/repo/peek-23/planning/active/review-round3.md
