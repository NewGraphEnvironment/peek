# Task: What a fit reports at a boundary, and what the boundary check reads with covariates (#19)


Two things a `pk_fit` reports that #18's read of the pattern against *Statistical Rethinking* and *Bayesian Data Analysis* marked `should change` (`research/bayesian_alignment.md`, rows `se_delta` and `boundary_reads_headline`).

**At a boundary, neither `se` nor the interval is a measurement.** `se` is the logit standard error times `estimate * (1 - estimate)`, which goes to zero at 0 and 1. The example in `?pk_diag_boundary` gives occupancy 0.99998 with `se` 0.0009 and an interval from 2e-28 to 1; the logit estimate behind both is 10.7 with a standard error of 38, which is where the optimiser stopped. BDA3 (ch. 16, p. 412) says of exactly such an estimate that it "and its standard error are essentially meaningless". The boundary check flags the fit; the row still reads as an estimate with a precision. Whether such a fit has an interval at all turns on the sign of an eigenvalue near zero, so it differs by platform, and in recovery an interval of nearly 0 to 1 counts as covering.

**With covariates, `pk_diag_boundary()` reads one value for each parameter.** It reads `fit$estimates`, which is the model's value at the mean of the design's columns, so it does not see a slope that has run away. With `psi ~ elev` and occupancy that switches at zero (separation, the case of BDA3 ch. 16, p. 412), on 200 surveys of 80 sites `boundary` passed in 81. In 77 of those 81 the `optimiser` check failed (code 1, the iteration limit, in 190 of the 200), no other check failed in any fit, and 4 came back with every check passed. That is one construction; #18's audit ran three others and found every check passed in 0.007 to 0.097 of fits (the code is in #18's findings and its `review-round3-meaning.md`). In the fit the review first looked at, 0.96 of the sites were fitted within 0.01 of 0 or 1 and the slope was 69.8 with a standard error of 57.0; a steep real effect also puts sites near 0 and 1 with a sound fit, so the share of sites there is not the test: the slope's standard error is.

## Decided at the gate

Owner, 2026-11-16, each the recommended option:

1. **A parameter whose boundary check fails reports no `se`, `lower` or `upper`** (all `NA`).
   The estimate stays, and the diagnostics say why. `fit$coefficients` is untouched: its logit
   estimate and standard error are the evidence of where the optimiser stopped.
2. **The boundary check reads every fitted value as well as the headline row** (revised by
   the owner on 2026-11-16 after the plan review; the first answer, a slope's standard error
   times its column's standard deviation, missed a runaway factor level: `review-plan.md` B1,
   `findings.md`). A parameter with a covariate fails when a fitted value within `distance` of
   0 or 1 has an interval, at the fit's level, that reaches past one half: its logit is under
   the level's normal quantile (1.96 at 95%) standard errors from zero, or it has no standard
   error. No new number: it uses `distance` and `level`.
3. **The headline row with covariates stays** the value at the mean of the design's columns,
   and the docs say what it is.
4. **The column stays `pass`**, and the docs say a pass means not flagged against a stated
   limit, never that an estimate is sound.

Mine, approved with this plan:

- **A failed `boundary_fitted` row blanks the values that are stuck, not the parameter**
  (the owner's third answer, 2026-11-16, after code-check round 2: the plan first had a
  parameter with any failed boundary row lose every interval, and a sound steep effect fitted
  with a quadratic then lost all of them in 29 of 60 fits at 150 sites). A parameter whose
  headline `boundary` row fails has `NA` for `se`, `lower` and `upper` in its `estimates` row
  and every `predict()` row. Otherwise `predict()` holds each value it returns to the row's
  rule, at the level asked for, and blanks the ones that are themselves stuck.
- **The fitted values are a check of their own name, `boundary_fitted`**, returned by
  `pk_diag_boundary()` after the headline rows: one row per parameter whose formula has a
  covariate, `value` the smallest ratio of a fitted logit to its standard error among fitted
  values within `distance` of 0 or 1 (`NA`, and a pass, when there is none), `limit` the
  quantile of the fit's level. A fit with no covariates has the nine rows it has now. A row of
  the design with no data is all zero and is never read.
- **Recovery counts a row with no interval as a miss, as now** (`R/recovery.R:78`); the
  harness does not change. The logged run shows what moves: `low_p`'s occupancy coverage
  (0.916, with 0.281 of fits at the boundary) falls, and standard designs move by about 0.001
  at most. If a standard design misses the bar, it goes to the owner with its numbers.
- **The surveys a covariate splits become a hard design**, `split`, so the evidence for the
  fitted-value rule is tested live and logged like every other case, and it asserts what it is
  measured to do. The standard designs `covariates` and `falling_p_by_pass` are the control:
  they are already held to at most 0.05 of fits with a failed check.

### The probe behind decision 2's first answer (superseded; the second is in `findings.md`)

Run at the gate, 200 seeded surveys each, `psi ~ elev`, read-only (code goes into
`findings.md` at the baseline):

| surveys | SE over estimate > 1 | SE x SD > 5 |
|---|---|---|
| split, 80 sites, 4 visits, p 0.9 | 55 | 199 |
| split, 80 sites, 3 visits, p 0.5 | 92 | 197 |
| split, 30 sites, 4 visits, p 0.9 | 143 | 200 |
| true slope 0, 80 sites | 142 | 0 |
| true slope 0, 30 sites | 143 | 0 |
| true slope 1, 150 sites, 8 visits | 0 | 0 |
| true slope 3, 150 sites | 0 | 0 |
| true slope 3, 60 sites | 3 | 7 |

A runaway slope's standard error is about the size of its estimate (median ratio 0.87 to 1.12),
so the issue's rule cannot tell it from a slope near zero. The probe used a limit of 5; the
rule's limit is 4.6, fixed above before any run at it.

## Phase 1: Tests first, shown red

- [x] `tests/testthat/test-pk_diag_boundary.R`: a fit with no covariates returns the two rows it does now; with covariates, one `boundary_fitted` row per parameter with a covariate, with `value` the smallest ratio of a fitted logit to its standard error near 0 or 1 and `limit` the quantile of the fit's level; `distance` and `level` move it; a missing standard error fails; for `p` a covariate's value at a visit not made is never read (rewritten to the revised rule)
- [x] `tests/testthat/test-pk_fit_occupancy.R`, a boundary fit (the `?pk_diag_boundary` survey): occupancy above 0.99 with `se`, `lower` and `upper` `NA`; the detection row keeps its interval; `fit$coefficients` keeps its standard errors
- [x] The same file, a factor covariate: the headline row is `plogis()` of the mean fitted logit (decision 3 pinned); a sound `p = ~pass` fit has no failed row; a level detected at every visit fails its row, however the factor is coded, and its own prediction has no interval while the other levels keep theirs
- [x] The same file, a covariate that splits the sites (the probe's construction, seeded): `boundary_fitted` fails and the predictions on either side have no interval; controls with a true slope of 0 and of 3 at 150 sites have no failed row and keep their intervals at predictions within 0.01 of 0 or 1; a steep effect fitted with a quadratic is flagged in its tail and only the tail loses its interval
- [x] `tests/testthat/test-fit-object.R`: `predict(fit)` with no `newdata` equals the parameter's `estimates` row at a boundary too, and `level` still applies on a sound fit
- [x] Run the new tests against `main`'s code and record which fail, in `progress.md`

## Phase 2: The change

- [x] `R/pk_diag_boundary.R`: the headline rows as now, then the `boundary_fitted` rows, from the fit's coefficients, covariance and designs; the default `distance = 0.01` stays the one place that number is written
- [x] `R/pk_fit_occupancy.R` ends in `fit_checked()` (`R/fit-object.R`): after the diagnostics are made, a parameter whose headline `boundary` row fails has `se`, `lower` and `upper` set to `NA` in `fit$estimates`; `occupancy_core()` keeps returning what the goodness-of-fit refit needs
- [x] `R/fit-object.R`: `predict.pk_fit()` returns no `se` or interval for a parameter whose headline row is flagged, with and without `newdata`, and for any value that is itself stuck, by the rule the check reads (`fitted_ratio()` in `R/utils.R`)
- [x] Phase 1's tests pass; the whole suite passes (`devtools::test()`, recovery tests included)

## Phase 3: Documentation in the functions

- [x] `?pk_diag_boundary`: the fitted-value rows, the rule and why it reads fitted values and not coefficients; the example shows the row with no interval
- [x] `?pk_fit`: what a row reports when its parameter is flagged at a boundary; the headline row with covariates is the value at the mean of the design's columns, not a mean over sites or visits (decision 3); what `pass` means (decision 4)
- [x] `?pk_fit_occupancy`, Diagnostics section: the same two sentences on `pass` and the boundary
- [x] `devtools::document()`, `pkgdown::check_pkgdown()`, `lintr::lint_package()` compared per file against `origin/main`

## Phase 4: Recovery

- [x] `R/recovery-occupancy.R`: the hard design `split` (80 sites, 4 visits, detection 0.9, occupied where `elev > 0`), its facts written once, with detection as its target
- [x] `tests/testthat/test-recovery-occupancy.R`: `split` in the hard list, asserting the share of fits `boundary_fitted` flags against the share the headline row flags, as measured on 1,000 surveys; no threshold moved on any existing design
- [x] `data-raw/recovery_mutate.R`: rows for the interval kept at a boundary, the fitted-value row dropped, always passing, ignoring the interval, the level, the distance or a missing standard error, and `predict()` keeping an interval; each names the tests that must notice it
- [x] Commit, then run `data-raw/recovery_run.R` (2,000 surveys a design; it refuses if a standard design misses the bar) and `data-raw/recovery_tables.R`: `research/recovery*.csv`, the bundle and the log under `data-raw/logs/recovery_run/`
- [x] Run `data-raw/recovery_mutate.R` (48 minutes on 2026-11-16), and read its list of tests no row turned red; nothing under `R/`, `tests/` or `data-raw/` is edited while either run is in flight

## Phase 5: What is known, and the article

- [x] `research/recovery.md`: the numbers that moved (coverage where fits sit at a boundary), the `split` design's section, the fitted-value rule with both probes' tables and their producer, and that a boundary row has no interval on every platform
- [x] `research/bayesian_alignment.md`: rows `se_delta` and `boundary_reads_headline` say what the code does now with their verdicts; `estimate_at_mean` and the `pass` row carry the gate's decisions; a row owns `boundary_fitted`; "What should change" and #11's paragraph say what is settled; every `file:line` that moved is corrected
- [x] `Rscript data-raw/bayesian_alignment_check.R` passes, logged under `data-raw/logs/bayesian_alignment/`
- [x] `vignettes/occupancy.Rmd`: the boundary bullet and the diagnostics section say a flagged row has no interval and what a pass means; a bullet for surveys a covariate splits; every number from the bundle or the fit under a `stopifnot()`; built with the branch installed
- [x] `NEWS.md`: one line; `README.md` only if its printed output changed

## Phase 6: To the pull request

- [x] `git fetch origin && git merge origin/main`, keeping both sides' rows in the shared files (`data-raw/recovery_mutate.R`, `research/recovery.md`, `research/bayesian_alignment.md`, `_pkgdown.yml`, `DESCRIPTION`, `NEWS.md`)
- [x] If the merge changed a file in `recovery_sources`: re-run the logged run and the mutation table; if it changed any file under `R/`: re-run the alignment check and correct moved lines
- [x] `/code-check branch`, its fixes as follow-up commits
- [x] `/planning-archive`, with `Measurement` and `Evidence` in its README, then `/gh-pr-push`

## Owed at the end (reported, done after merge)

- [ ] #11's body: its paragraph from "What this means for each model", saying the headline row, the boundary check and the boundary row are settled and how
- [ ] `/gh-pr-merge` is the owner's, one pull request at a time beside #22, #23 and #2

## Validation

- [x] Tests pass
- [x] `/code-check` clean (once over the branch with `/code-check branch`)
- [x] PWF checkboxes match landed work
- [x] `/planning-archive` on completion

How each change is proved:

- **The boundary row and the fitted-value rows**: Phase 1's tests, shown red on `main`'s code first, and the mutation rows turning their named tests red.
- **No sound fit newly flagged**: the six standard designs still meet the bar and the 0.05 limit on flagged fits, live on 1,000 surveys and logged on 2,000; the unit controls at slopes of 0 and 3.
- **A runaway slope or level is flagged**: the `split` design's asserted shares, live and logged; factor levels and a steep quadratic in the unit tests.
- **The bundle matches the code**: `tests/testthat/test-recovery-bundle.R`, digest and short run.
- **The article's numbers**: its `stopifnot()`s, built against the installed branch.
- **The alignment file**: `data-raw/bayesian_alignment_check.R`.
- `R CMD check` through `devtools::check()` before the pull request.

