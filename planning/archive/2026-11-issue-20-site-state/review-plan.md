# Plan review of #20 (Plan agent, spawned 2026-11-17 02:30 UTC, returned about 02:36 UTC)

Verdicts on each finding are in findings.md, "The plan review". The review as returned:

## Review of the plan for peek#20 (`fit$states$site`)

Read-only throughout. I ran nothing except one in-memory R one-liner (a data-frame assignment check); no test, fit or simulation was run, so every number below is arithmetic from the designs' facts, not a measurement.

**The tree is not at the plan's starting point.** `git status` shows uncommitted Phase 1 to 3 work in `R/fit-object.R`, `R/pk_fit_occupancy.R`, `R/recovery.R` and three test files, and `R/pk_fit_occupancy.R` changed again while I was reading. I reviewed the plan and that code as it stood at my last read. The designs' `states` functions, `data-raw/recovery_run.R`, the bundle test, the article and the alignment files were still untouched.

### Blocker

**B1. `#' @export` now sits on `occupancy_states()`, not on `diag_sample.pk_occupancy`** (`R/pk_fit_occupancy.R:367`, in-progress code).
- The new block was inserted between the roxygen tag and the method it belonged to, which is now at about line 404 with no tag.
- `NAMESPACE` still reads `S3method(diag_sample,pk_occupancy)`, so nothing fails until Phase 2's `devtools::document()`.
- I expect that step to write `export(occupancy_states)` and drop the S3 registration; I did not run it.
- That would contradict the plan's "no new exported function", and would send the sample check to `diag_sample.default` in an installed package.
- Fix: move the tag back above `diag_sample.pk_occupancy` before documenting.

### Gap

**G1. The per-row rule reads the state's own logit, so a site built from a stuck `psi` can keep an interval.** (`state_checked()`, `R/fit-object.R:87-97`; `predict.pk_fit()`, `R/fit-object.R:170-173` at HEAD.)
- Example on a `split`-like fit: logit psi = +10 with se 8 (ratio 1.25, so `predict()` gives no interval), undetected after 4 visits at p = 0.9.
- The state's eta is 10 - 9.2 = 0.8, a probability of 0.69, which is not within 0.01 of 0 or 1, so `fitted_ratio()` returns `NA` and the row keeps an interval of about (0, 1).
- That is an interval computed from where the search stopped, which is what #19 says is not reported.
- Decide and write down one of: also blank a row whose site's `psi` (or any of its `p`) is stuck by `predict()`'s rule, or state that a 0-to-1 interval is acceptable.
- The planned test "a fit flagged only by `boundary_fitted` blanks the stuck rows and keeps the rest" passes either way, so it does not settle this.

**G2. Calibration has no Monte Carlo standard error, and the rule is held where one matters.** `states_summary()` (`R/recovery.R`, in progress) reports `mcse` for bias only. See A1 for the size of the margin.

**G3. The alignment check's number tripwire does not read the new CSV.** (`data-raw/bayesian_alignment_check.R:511`.)
- `csvs` lists `recovery.csv`, `recovery_flags.csv`, `recovery_gof.csv` and `recovery_starts.csv` only.
- Any number to three or more decimals quoted from `research/recovery_states.csv` in `research/bayesian_alignment.md` fails as "is in no recovery CSV".
- The plan must add the file to `csvs` and to the header comment at lines 40-42, or keep such numbers to two decimals or in `numbers_other`.

**G4. The plan undercounts what flips in the alignment files.** See the section on question 5 below.

**G5. A survey with no undetected site is dropped silently.** `states_survey()` returns `NULL` and `n` falls below the fits returned. The plan does not say so. Standard-design tests should assert `states$n == 1000`. If every survey returned `NULL`, `out$states` is `NULL`, which reads the same as a design with no `states`.

**G6. Detected sites when there is no covariance.** The plan's test line says "a fit with no covariance has `NA` intervals". The code gives a detected site 1, 0, 1, 1 regardless, and the test at `tests/testthat/test-pk_fit_occupancy.R:762` is titled for undetected sites only. Say which in the plan and the roxygen.

**G7. The truth helper needs two guards.**
- `sim` is a list (`sim$y`) for `covariates` and `split`, and a matrix elsewhere, as `meets_rule()` handles at `tests/testthat/test-recovery-occupancy.R:35`.
- Truths must be indexed by `fit$states$site$site`, not by position. No recovery design drops a site, so only the unit test and the planned mutation row hold this.
- psi = 1 with p = 1 gives 0/0. No current design reaches it.

**G8. Nothing in `fit$diagnostics` says a state row was blanked by the per-row rule** on a fit with no covariate, which has no `boundary_fitted` row. By my arithmetic this is close to unreachable (it needs a state within 0.01 of 0 with a logit se above about 2.3 while psi and p are unflagged), but the documentation should say an `NA` interval there can come from the row's own rule.

### Ordering

**O1. Phase 4 writes words that need Phase 5's run.**
- The article's calibration sentence reads the bundle, and the committed `inst/vignette-data/recovery_occupancy.rds` has no states until the logged run.
- `research/recovery.md`'s "what each design is measured to do" and any states number in `bayesian_alignment.md` have the same dependency.
- So "each guard shown red by hand once" (Phase 4) cannot be done for the bundle-derived guards at that point.
- Move those three items after the logged run, or build a short-run bundle in a copy to write against.
- CLAUDE.md's order (review and merge `main`, then the long runs) is respected; this is only the words-before-evidence part.

**O2. The bundle tests are red from the first edit under `R/` until the logged run.** The digest test and `expect_named(then, c("summary","flags","diagnostics","statistic","gof"))` (`tests/testthat/test-recovery-bundle.R:83`) both fail. "Phase 1's fit tests green" is fine, but Phase 5's `/code-check` and any full `devtools::test()` before the run will show these. Say so in the plan so they are not chased.

**O3. "Tests first, shown red" cannot be verified from the tree.** Tests and code are both uncommitted together. Check that `progress.md` records the red run before the commit.

**O4. Put the states assertions inside the existing `test_that` blocks.** A new block per design calls `run_design()` again and doubles roughly three minutes of live tests, and every mutation row that names those tests.

### Assumption

**A1. "Calibration within 0.02" on `long_weak` is not a sound rule as it stands.**
- The probe's pooled value is 0.0147 at 400 surveys.
- My estimate of the per-survey spread: about 34 undetected sites at a true probability of 0.125 gives a sd of about 0.057 for the share occupied, plus about 0.05 of estimation error.
- That is an MCSE of about 0.004 at 400 surveys and 0.0025 at 1,000.
- The margin to 0.02 is 0.005, a little over one standard error of the probe's own value.
- The live test is seeded, so it will not flake, but a pass at 0.018 or a miss at 0.021 would be the seed, not the method.
- The logged 2,000 use the same seed (20261115), so their first 1,000 surveys are the live test's and the two are not independent evidence.
- The probe pooled over sites and the rule averages per survey. I do not know which way that moves `long_weak`.
- Recommend: report an MCSE for calibration, and decide before the run what a value within two MCSE of 0.02 means.

**A2. Calibration as planned is bias plus zero-mean noise.**
- E[z | no detection] is the true conditional probability, so `mean(estimate - occupied)` and `mean(estimate - truth)` have the same expectation.
- Its real value is as an independent check of the truth helper against the simulator's `z`.
- It is not the issue's "of sites given 0.3, about 0.3 are occupied".

**A3. The bins of 0.1 will show a flat line on plain designs, and the plan does not say what they should show.**
- On `camera_weeks`, `pcr_visits`, `long_weak` and `falling_p_by_pass` the truth is one constant (0.054, 0.018, 0.125, 0.31).
- All spread in the estimates across surveys is estimation error, so sites given 0.3 are occupied at about the constant, not 0.3.
- Only `covariates` (a continuum) and `drops` (three values) have real spread across sites.
- No rule is planned on the bins; if the article shows them, this must be said.

**A4. `drops` coverage has a thin margin.** The probe has 0.931 pooled and 0.901 on the first 100 surveys. Per-survey coverage is close to all-or-nothing (three distinct values a survey), so the MCSE is about 0.013 at 400. The plan's "goes to the owner with its numbers" covers a miss; expect it as a real possibility.

**A5. The `unmarked::ranef()` oracle to 1e-8** holds only if the test's own `occu()` fit lands on the same optimum as peek's kept start. That is likely with identical designs and the default start, but I did not verify it. If it proves fragile, compute the oracle from peek's coefficients.

**A6. The id `no_site_state` will name an aligned row that says the fit does carry the state.** Keeping it is cheaper; renaming touches `choices`, `mentions`, the md, the fixture and the mutation script. Decide it deliberately.

### Scope

**S1. The PR is large but coherent.** It holds a fit-object change, a harness change, 12 designs, the logged run and bundle, the article, three research files and two check scripts. The one separable piece is the alignment flip (md, check, mutation script), which could follow as its own commit series after the run. I would not split further.

**S2. The generic `state_checked()` with its three attributes is a contract for #11** that the plan describes only as "applied in `fit_checked()`". It is reasonable, and it resolves how `fit_checked()` gets the logit and its se. Record it in CLAUDE.md's pattern section, which the plan's Phase 4 line does not mention.

### Acceptance

**AC1. `split`: coverage cannot be anything but about 0.** The truth is exactly 0 or 1, a logit-scale interval never contains 0 or 1 short of underflow, and the stuck rows are blanked. Any "coverage is low" assertion there cannot fail. Assert bias and calibration (both about 0 by my reading) and the share of rows blanked instead.

**AC2. `closure`: the plan does not say which truth bias and coverage use.** The formula at the simulator's psi and p is the truth of a model that does not hold there. State it, as the existing `targets` does with its two truths.

**AC3. The planned `boundary_fitted`-only test does not discriminate G1** (see above).

**AC4. Phase 5's "read the list of tests no row turned red" has no stated criterion** for the new tests. Say that no new test may stay on that list.

### Question 2: what I expect the boundary rule to do on each design

The per-row rule does not blank sound rows. A row is stuck only if it is within 0.01 of 0 or 1 and its logit is under 1.96 se from 0, and a precise near-0 value has a large ratio.

| Design | True probability at an undetected site | Expectation |
|---|---|---|
| `pcr_visits` | 0.018 | Many fits put it under 0.01; logit about -4.6, se about 0.35, ratio about 13; kept |
| `covariates` | under 0.01 at low `elev` | Ratio about 6; kept |
| `camera_weeks` | 0.054 | Not near 0 or 1; rule never reads it |
| `drops` | 0.16, 0.10, 0.065 | Rule never reads it |
| `long_weak` | 0.125 | Rule never reads it |
| `falling_p_by_pass` | 0.31 | Rule never reads it |
| `low_p` | 0.42 | About 0.30 of fits flagged on `psi`, all undetected rows blank; coverage falls from the probe's 0.941 to about 0.65 |
| `small` | 0.14 | About 2% of fits blanked |
| `rare` | 0.037 | About 1% of fits blanked |
| `split` | 0 or 1 | Blanked in the 0.65 of fits with `psi` flagged; elsewhere most rows are stuck and blanked |

So the share blanked on standard designs should be about 0, consistent with the probe's 0.0000 flagged.

### Question 5: what must change in the alignment files

- **`choices$no_site_state`** (`data-raw/bayesian_alignment_check.R:152`): a new anchor, one whole line of `occupancy_states()` that occurs once. The `fitted = list(...)` line still exists, so the old anchor would pass silently while pointing at the wrong line.
- **`mentions$no_site_state`** (line 170), and the comment at lines 163-165 ("or a state given back"):
  - Either delete the entry, since a tripwire for what the code does not do no longer applies, or set the count.
  - The count is of non-comment lines under the model's `R/` files matching `ranef|bup\(|conditional|posterior|occupied|z_hat`, case-insensitive.
  - `states_survey()` and `states_summary()` in `R/recovery.R` already have `occupied` on code lines, and the designs' `states` functions will add more.
  - Set the count last, after the code is final.
- **`data-raw/bayesian_alignment_mutate.py:343-344`**: the case "a function that gives the state back" expects `/ranef`. It survives if the entry is kept (N+1 is not N) and must be deleted if the entry is removed. The `aic` case still covers that `bad()` call.
- **`data-raw/bayesian_alignment_fixture.R`**: it has no `no_site_state` text. I did not trace how it builds its rows.
- **`research/bayesian_alignment.md`**, beyond the row at line 485:
  - line 11 ("filed as #20 and #21");
  - lines 47-50 ("Two rows, in two issues");
  - line 168 ("Not giving the state back **should change**"), which the plan does not list;
  - lines 502 and 564.
- **The "What should change" list**: the check fails if `no_site_state` appears there in backticks with another verdict (check lines 743-746), so line 502 must go, not be reworded in place.
- **The page citation**: `aligned` must cite a page outside a code span (lines 564-568). Keep "Rethinking ch. 15, p. 517", or `n_pages` (124) and the "pages read" list change. `n_quotes` (27) moves only if a quote is added.
- **Counting by verdict**: nothing else asserts counts. `table(vd)` at line 570 is printed only.
- **Other anchors** must each still be one whole line occurring once. I compared the in-progress `R/recovery.R` lines with `bar_coverage`, `bar_mc_error` and `bar_mean_error`: they differ (`u$` against `x$`), so no duplicate. Take the same care with `bar_refuses` in `data-raw/recovery_run.R:93` and `recovery_live` in the tests.
- **Settings**: no new one arises (no new export default, no new `recovery_bar` element, no new check name), so `owners` is unchanged.

### Checked and found sound

- **The math.**
  - The logit of the probability is logit(psi) plus the sum of log(1-p) over visits made; its gradient is the psi design row, and minus the sum of p times the p design row.
  - `occupancy_states()` matches: `d$p$x` is site-major with zero rows at visits not made, so those add nothing to the gradient, and `* made` masks the log(0.5) a zero row gives.
  - `cbind(d$psi$x, grad_p)` is in the order `vcov` is keyed (psi terms, then p), per `R/pk_fit_occupancy.R:329`.
  - Using `se_linear()` gives `NA` for a `NULL` or negative variance, where the probe's `pmax(., 0)` would have given a zero-width interval.
- **The fit-level rule** (psi or p flagged, every undetected site blank) is coherent with what #19 does to `fit$estimates` and `predict()`.
- **`site` as the row of `y` passed**: `rows <- which(visited)` is taken before the drop. `gof_refit` builds its own `d` and calls only `occupancy_core()`, which does not touch states, so nothing breaks there.
- **A history with no detection**: the zero-row assignment `out[detected, ] <- ...` does not error (the one thing I checked in R).
- **`recovery_run()`'s result**: `recovery_fingerprint()` and `data-raw/recovery_run.R` pick `r$summary`, `r$flags` and `r$errors` by name, so the added `states` breaks neither. `recovery_refused()` is untouched, and the separate `recovery_states_meet()` treats `NA` as a miss.
- **A fit that errors** hits `next` before the states are read. No random draw is added, so the existing summaries' seeds are undisturbed.
- **Per-survey averaging** is the right unit for coverage, since sites in one survey share a fit and on plain designs share one interval.
- **Nothing the issue asks is dropped**, apart from the binned reading of calibration (A2, A3). The share of surveyed sites occupied is left out by a recorded owner decision.

### Critical Files for Implementation
- /Users/airvine/Projects/repo/peek-22/R/pk_fit_occupancy.R
- /Users/airvine/Projects/repo/peek-22/R/fit-object.R
- /Users/airvine/Projects/repo/peek-22/R/recovery.R
- /Users/airvine/Projects/repo/peek-22/R/recovery-occupancy.R
- /Users/airvine/Projects/repo/peek-22/data-raw/bayesian_alignment_check.R
