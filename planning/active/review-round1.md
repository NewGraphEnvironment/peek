# Review round 1: removal model (#12), branch diff against origin/main

## Checklist read

- code-check-python.md: in full (nothing in this diff is Python).
- code-check.md: the prose of all fourteen H3s under `## Mechanisms`, table rows skipped. Rules that
  stand alone, Security and Spreadsheets: index lines only (none applies to this diff).
- code-check-r.md: read 9 headings: "Tests that silently do not run"; "testthat counts an uncaught
  error under `error`, not `failed`"; "`$` on a list partial-matches, so a longer sibling key answers
  for a missing one"; "`unlist()` prefixes a `split()` group's name, so reassembling by name silently
  yields all-NA"; "`tolerance` in testthat is RELATIVE, so it pins a published figure far more loosely
  than it looks"; "`data.frame()` recycles a scalar against a zero-length column"; "A `pkg::` call in
  a test passes `devtools::test()` and fails `R CMD check` if `pkg` is undeclared";
  "`chk::chk_whole_number()` passes `Inf` and near-whole doubles"; "`ifelse()` with an all-NA test
  returns a logical vector, whatever `yes` and `no` are". The rest (about 130) read from the index
  only.
- code-check-shell.md: index only; 0 headings read (the diff has no shell).
- code-check-spatial.md: index only; 0 headings read (the diff has no spatial code).

What I checked, beyond reading: every mutation row's source applies exactly once (381 rows, 0 bad,
no duplicate ids); the three lines `data-raw/bayesian_alignment_check.R` now cites exist once each;
every occupancy and multi-scale `fit$estimates` row has a parameter in `names(fit$designs)`, so
`pk_diag_boundary()` and `fit_checked()` read and blank the same rows for them as before; every
occupancy and multi-scale target has one row per parameter per survey, so `mcse` from per-survey
means is the old `sd(err) / sqrt(nrow(x))` value (same values, same order); the `has_starts` probe in
`data-raw/recovery_run.R` re-seeds before the starts loop, so occupancy's starts table draws the same
numbers. The probes below ran read-only with `pkgload::load_all()` in this checkout; nothing was
edited.

## Findings

- **[severity: bug]** R/pk_fit_removal.R:283-287 (`gof_skip.pk_removal`) with R/pk_fit_removal.R:269-273
  (`removal_chisq`). With two passes the goodness-of-fit check ranks floating-point noise, so it
  fails sound surveys about as often as its level allows. The roxygen says "With two passes the model
  fits that exactly, so the check can never fail there". The fit does match the pooled catch only to
  `optimize()`'s tolerance, so the observed statistic and every simulated one are around 1e-18 to
  1e-13 (measured: median 3.2e-15), and `pk_diag_gof()`'s p-value is the observed noise's rank among
  the simulated noise. Measured on 60 surveys from `pk_sim_removal(30, 2, n_fish = 40, p = 0.5)` with
  `nsim = 49`: p-values from 0.02 to 0.98, roughly uniform, and **4 of 60 failed the `gof` row**
  (p < 0.05). A user with two-pass data, the commonest electrofishing design, gets a failed check on
  roughly 1 survey in 20 that fits the model exactly. Nothing in the suite sees it: `two_pass_low_p`
  fits with `nsim = 0`, and the two-pass test reads only the statistic (`expect_equal(..., 0,
  tolerance = 1e-8)`), not the check's row. One fix is a `gof_skip` reason when `ncol(y) == 2` (the
  check has no degrees of freedom there), which the roxygen's sentence already describes.
  - **Rule:** code-check.md "A guard that fails toward pass" ; code-check.md "A fixture that cannot reach the failure mode"

- **[severity: bug]** R/pk_fit_removal.R:201-205 (`se_log <- se_n / missed`, then `upper <-
  ceiling(total + missed * exp(z * se_log))`). The interval for N on log(N - T) takes its standard
  error by the delta method, `se_n / missed`, which breaks down when the fish missed are few against
  `se_n`, the common case at a high capture probability. The upper end then grows as `exp(z * se_n /
  missed)` and runs to absurd values with no flag, since `p` is well inside the boundary distance.
  Measured: 30 sites of catches (40, 4, 0) give p 0.915 (interval 0.899 to 0.929), N 44.03 with se
  0.16, and an N interval of **[44, 4260]**. Simulated surveys of 30 sites, 3 passes, 40 fish each:
  the median upper end is 47 at p 0.70, 66 at p 0.85, 241 at p 0.90 and **3.0e10** at p 0.95, the
  boundary check passing every time. At a higher p or a larger catch, `exp()` overflows and the upper
  end is `Inf`. The recovery designs stop at p 0.7, so the bar does not see it (an interval this wide
  only over-covers). The owner chose a Wald interval on log(N - T) widened to whole fish. This is
  about how its standard error is carried to the log scale, which was not part of that decision. The
  log-normal form from Chao (1987), on the same scale, `C = exp(z * sqrt(log(1 + se_n^2 / missed^2)))`
  with lower `T + missed / C` and upper `T + missed * C`, stays bounded: about T + 1 in the (40, 4, 0)
  case. Putting the choice to the owner is worth it, since the article will print these intervals.
  - **Rule:** none

- **[severity: fragile]** R/pk_history_build.R:166-176 and 282-288 (`count = TRUE`,
  `history_fill_count`). A count that is not a whole number is rounded without a word:
  `as.integer(round(total))`. `pk_records_check()` does not require `count` to be whole (only that
  it is finite and not negative), and `pk_fit_removal()` refuses a non-whole catch ("`y` must hold
  whole numbers of fish"), so rounding in the history hides from the fit exactly the input it would
  refuse. Measured: passes with counts (23.4, 9.5, 0.4), each `detected = 1`, come back as
  (23, 10, 0). The third pass detected the taxon and reads as caught none. A count above
  `.Machine$integer.max` becomes `NA` with only a coercion warning. A refusal of a non-whole count on
  a detected row, beside the existing refusal of a missing one, would keep the two functions in step.
  - **Rule:** code-check.md "A guard that fails toward pass"

No other issues found. The shared changes (`pk_diag_boundary()` reading only rows with a design,
`fit_checked()` blanking rows with no design, the count bar, per-survey Monte Carlo error, the
optional starts and states in `data-raw/recovery_run.R`, `data-raw/recovery_tables.R` and the bundle
tests) compute the same values for occupancy and multi-scale as before, by the checks listed above.
