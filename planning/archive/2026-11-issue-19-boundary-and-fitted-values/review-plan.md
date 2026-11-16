# Plan review, #19 (a `Plan` agent, spawned 2026-11-16 20:39 UTC, reported about 20:49 UTC)

The reviewer cannot write files; this is its report as returned, shortened only where it
restated the plan. Its probes ran with `pkgload::load_all()` on the working tree at `963c803`'s
logic. What was done with each finding is at the end.

## Blocker

**B1. The slope rule passes most separated factor levels.** `R/pk_diag_boundary.R` holds
`se * x_sd` to 4.595. For a dummy column the runaway standard error is about
`exp(|eta|/2)/sqrt(n_level)` and the standard deviation about `sqrt(n_level/N)`, so the product
falls as the survey grows. The gate probe only tried a continuous covariate. 60 seeded surveys a
row, counting fits whose `boundary_slope` rows all pass; the headline `boundary` failed in none:

| survey | slope row passes | every check passes | value, median |
|---|---|---|---|
| `p ~ pass`, p = c(1, 0.4, 0.2), 150 sites | 3 / 60 | 3 | 11.3 |
| same, 600 sites | 46 / 60 | 46 | 3.49 |
| same, 2,000 sites | 29 / 60 | 29 | 4.61 |
| `psi ~ hab`, level b detected at all 5 of 200 sites | 30 / 60 | 30 | 4.64 |
| same, 20 of 200 | 13 / 60 | 13 | 6.14 |
| same, 5 of 1,000 | 59 / 60 | 59 | 0.51 |
| same, 50 of 1,000 | 49 / 60 | 49 | 3.53 |
| `psi ~ 0 + hab`, 5 of 200 | 31 / 60 | 31 | 4.56 |
| `psi ~ 0 + hab`, 30 of 3,000 | 33 / 60 | 33 | 1.73 |

Logit estimates in the passing fits were 8 to 11 with standard errors of 7 to 30. Under
`~ 0 + f` a level's coefficient is its own logit, and neither kind of row sees it.

## Gap

- **G1. The rule fails sound fits with an uncentred raw polynomial.** 150 sites, 5 visits,
  x ~ N(10, 1), true logit 0.8 (x - 10), 100 seeds: `~ x + I(x^2)` had a failed slope row in 4
  (`psi:x`) and 5 (`psi:I(x^2)`) fits with every other check passed (value median 3.36, largest
  9.2); `poly(x, 2, raw = TRUE)` the same; `poly(x, 2)`, `scale(x)`, `x` in metres and a centred
  quadratic none. Each failed fit loses every occupancy interval.
- **G2.** A constant column, a runaway intercept and the zero rows of `p`'s design gave no wrong
  answer. A fit object with no `designs$<par>$x_sd` makes `pk_diag_boundary()` stop with
  "non-numeric argument to binary operator"; nothing says #11 must supply it.
- **G3. Two tests stop testing goodness of fit**: `test-pk_fit_occupancy.R:231` and `:278`
  assert on `fit$diagnostics$value[9]` for covariate fits, where row 9 is now a sample count.
- **G4.** Blanking after the diagnostics breaks nothing else: `pk_diag_boundary(fit)` on a
  finished fit returns the fit-time rows; the bootstrap and `pk_diag_convergence()` read other
  parts; README output is a plain fit.
- **G5. Recovery coverage that moves** (2,000 surveys, seed 20261115): `low_p` psi 0.9165 to
  0.6350; `small` 0.986 to 0.9685; `rare` 0.9775 to 0.9635; `closure` 0.0525 and 0.5515 to
  0.0290 and 0.5280; `falling_p` 0.9945 to 0.9905; `falling_p_by_pass` psi 0.954 to 0.9535.
  `covariates` unchanged with no fit flagged. No standard design misses the bar and no asserted
  number in `test-recovery-occupancy.R` moves. The article's guards at lines 81, 395 and 429
  hold. Prose that goes false with no guard: `research/recovery.md:111` ("Coverage is above
  0.97"), `:114`, `:38`.
- **G6. `split` and the hard-design machinery**: it meets the rule, so it must join
  `breaks_assumption` and the definition of hard needs to say so; the article's `labels`
  (lines 40, 61) must gain it in order; the headline figure would give it an empty row; the
  hard table reads occupancy rows and would stop on it. `recovery_run()`, the bundle and
  `recovery_tables.R` cope.
- **G7. `data-raw/bayesian_alignment_check.R`**: an `owners` entry for `check: boundary_slope`
  (`:185-198`, `:696-703`, `:712`); a `choices` entry for any new row; an id that leaves
  `should change` may not stay in backticks under "What should change" (`:742-745`), and an
  aligned or differs verdict must cite a page; `n_pages` and `n_quotes`; every `file:line`
  below an edit; the tripwire at `:170` holds the count of code lines matching `occupied` at
  0, which a design description using that word would fail; `:182` needs `nsim = 0` on the
  line of `split`'s fit; stale three-decimal numbers (`bar_coverage` holds 0.9165); rows
  `bar_coverage`, `se_finite`, `interval_missing`, `diag_pass_fail` and lines 23, 42, 47, 100,
  232, 310, 320; the planted-defects log keys on the script's md5.
- **G8.** The four planned mutation rows leave out `x_sd` for `p` over all cells,
  `boundary_flagged()` ignoring slope rows, and the limit's direction.

## Ordering

- **O1.** "The whole suite passes" in Phase 2 cannot be true before Phase 4 rebuilds the bundle.
- **O2.** The rebuilt bundle and CSVs must be committed before the mutation run.
- **O3.** Today's logs from #18 would be overwritten by a run of the same name.
- **O4.** A `/code-check` fix under `R/` after the runs needs both runs again.
- **O5.** The alignment check must follow the logged run (it reads the flags CSV).

## Assumption

- **A1.** The split unit test's margin is thin: the smallest of 200 values is 4.6496 against
  4.5951, and the value is where BFGS stopped, which differs by platform.
- **A2.** "Share with every check passed" asserts nothing for `split` once the slope row fails.

## Scope, acceptance

- **S1.** `research/README.md` says "53 choices". **S2.** Nothing tells a reader a covariate
  fit has more than nine rows.
- **AC1.** The logged run refuses on bias and coverage only; the flagged share at 2,000 is held
  by the article. **AC2.** No live recovery test tells blanking from not blanking. **AC3.** No
  acceptance line covers a factor or a polynomial under the slope rule.

## What was done with it

- **B1 and G1 reproduced** (20:50 UTC, `findings.md`, "The rule after the plan review"): the
  approved rule flagged 20 of 60, 15 of 30, 31 of 60, 1 of 60 and 9 of 60 fits on the factor
  constructions, and 7 of 100 sound quadratic fits. The rule was the owner's decision 2, so
  the correction went back to the owner with the numbers. The logged run started at 20:49 was
  stopped (it measured the rule in question) and its partial log removed.
- **G3** fixed: both assertions read the `gof` row by name.
- **G8**: the three rows it names were already among the ten added in `e38daa0`.
- **O3**: logs of this branch carry a sequence number (`20261116_03_...`; #22's session, in
  its own worktree, is using `_02`).
- The rest is taken up in the phase it belongs to.
