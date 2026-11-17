# Task: Carry the probability that a site holds the species on the fit (#20)

## Context

The occupancy likelihood sums the unseen state out and a `pk_fit` never gives it back:
`fit$fitted$psi` is occupancy before the visits, the same for a site with five empty visits as
for a site with one. The probability that a site with no detection holds the species is
`psi * prod(1 - p) / (psi * prod(1 - p) + 1 - psi)` over the visits made, and 1 at a site with
a detection. #18's review marked its absence `should change` (`no_site_state`). #11 and #12
inherit the fit object, so the place and name are set here once.

Branch `20-carry-the-probability-that-a-site-holds`, cut from `origin/main` at `f3ccce6`, which
holds #19 (merged 2026-11-17 00:37 UTC, PR #34). The issue has no comments.

## Decided at the gate

Owner, 2026-11-16:

1. **It lives at `fit$states$site`.** `fit$states` is a list with one tidy table per unseen
   state, as `fit$designs` and `fit$fitted` are lists with one entry per parameter. #11 adds
   `fit$states$sample` beside it.
2. **It carries an interval: Wald on the logit scale, held to the bar.** The logit of the
   probability is exactly `logit(psi) + sum(log(1 - p))` over the visits made, so its gradient
   in the coefficients is exact and `wald_logit()` gives `se`, `lower`, `upper` from
   `fit$vcov`, with no random draws. Gate probe (400 seeded surveys a design, read-only): it
   covered the true probability at 0.931 to 0.989 of sites with no detection on the six
   standard designs, bias at most 0.014; an interval simulated from the covariance covered
   0.890 to 0.943 (100 surveys each). Hard designs: `low_p` bias +0.151, `small` +0.061,
   `rare` +0.033.
3. **#19 is on `main`**, so the boundary rule is built on `fit_checked()`, `no_interval()` and
   `fitted_ratio()` as merged.
4. **The share of the surveyed sites occupied is not built, and no issue is filed for it.**
   The owner asked whether it is fluff. For a fit with one occupancy it is: the table's mean
   is the estimate of psi again, so an issue's "if we never do" line would read "nothing".
   It becomes a real number only with covariates and an interval of its own, and nothing
   asks for that yet. The documentation says in one sentence what the table's mean is.

Mine, approved with this plan:

- **The table's columns**: `site` (the row of `y` as it was passed, so a site with no visit,
  left out of the fit, leaves a gap and not a shift), `detected`, `estimate`, `se`, `lower`,
  `upper`, at the fit's `level`. One row per fitted site.
- **A site with a detection** has `estimate` 1, `se` 0, `lower` 1, `upper` 1: under the model
  nothing is detected where the species is absent, so its state is known, not estimated.
- **At a boundary, #19's rule, applied in `fit_checked()` and nowhere else.** If the boundary
  check flags `psi` or `p`, every site with no detection keeps its `estimate` and has `NA`
  for `se`, `lower`, `upper`. Otherwise each row is held to `fitted_ratio()` at the fit's
  `distance` and `level`: a value that is itself stuck has no interval. Sites with a
  detection keep theirs.
  **Widened after the plan review (G1, 2026-11-17):** a row is also blank where the fitted
  `psi` or a fitted `p` it is computed from is stuck by that rule, the one `predict()` holds
  that value to. Reproduced before it was taken: at seed 45 of #19's quadratic survey a site
  whose occupancy `predict()` reports with no interval kept a state interval. A model hands
  `fit_checked()` its table with four attributes (`link`, `known`, `parameters`, `inputs`),
  which `state_checked()` reads and removes; that is the contract #11 copies.
- **Recovery holds it in the same loop as the estimates**, so no fit is run twice. A design
  gains `states = function(fit, sim)`; `recovery_run()` returns a `states` summary beside
  `summary`, which is untouched. Per survey, over its sites with no detection: the mean
  error against the true probability (the formula at the simulator's `psi` and `p`), the
  share of intervals covering it, and the mean probability minus the share truly occupied
  (`attr(y, "truth")$z`). Then the mean over surveys, with a Monte Carlo standard error.
- **The rule, written before any result of this code**: on a standard design the bias is
  within 0.02, coverage is at least 0.90, and calibration (mean probability minus share
  occupied) is within 0.02. These are `recovery_bar`'s two numbers; no new number. A row
  with no interval counts as a miss, as now. A standard design that misses goes to the
  owner with its numbers. A hard design asserts what it is measured to do.
  **From the plan review (2026-11-17):** calibration has the bias's expectation and more
  noise (A2), so it is a check of the truth against the simulator's `z` and is reported with
  its own Monte Carlo standard error (G2); the rule is unchanged, and a value within two
  standard errors of 0.02 either side is reported as that. **The bins of 0.1 are dropped**
  (A3): on a design with one true probability the spread of the estimates is estimation
  error, so a bin of sites "given 0.3" is occupied at the constant, and the plot would
  mislead. `closure` is held against the formula at the simulator's `psi` and `p` with the
  state "ever used", and says so (AC2); `split` asserts bias, calibration and the share of
  rows with no interval, not coverage, which cannot be other than about 0 there (AC1). A
  standard design asserts every survey was counted (G5).
- **The article's one figure** is the covariate example: the probability at each site with
  no detection against the covariate, with the fitted occupancy before the visits as a
  line, so the reader sees what empty visits do in one survey. Calibration is one sentence
  in "How close does it come?", its numbers read from the bundle.
- **No new exported function, no new file under `R/`**, so `recovery_sources`, `_pkgdown.yml`
  and `test-names.R` do not change. `print()` is unchanged.

## Phase 1: Tests first, shown red

- [x] `tests/testthat/test-pk_fit_occupancy.R`: `fit$states$site` against a hand calculation
  on a small history with a missing visit and a site with no visit; against
  `unmarked::ranef()` (`bup(, stat = "mean")`) to 1e-8 on a plain fit, a fit with site and
  visit covariates, and a fit with missing visits.
- [x] The same file: columns and types; `site` is the row of `y` passed; a detected site is
  1, 0, 1, 1; the interval is `wald_logit()` of the exact gradient (checked against a
  numerical gradient); `level` is honoured; a fit with no covariance has `NA` intervals.
- [x] Boundary: a fit the boundary check flags has `NA` `se`, `lower`, `upper` at every site
  with no detection and keeps `estimate`; a fit flagged only by `boundary_fitted` blanks the
  stuck rows and keeps the rest.
- [x] `tests/testthat/test-fit-object.R`: `states` is a part of every `pk_fit`, a named list
  of data frames.
- [x] `tests/testthat/test-recovery.R`: the `states` summary of `recovery_run()` on a
  hand-built design (known error, coverage and calibration), and that a design with no
  `states` returns none.
- [x] Run the suite and record the red tests in `progress.md`.

## Phase 2: The table

- [x] `R/fit-object.R`: `new_pk_fit()` takes `states`; the header comment and the `pk_fit`
  documentation gain `fit$states`.
- [x] `R/pk_fit_occupancy.R`: `occupancy_data()` keeps the rows of `y` that were fitted;
  `occupancy_states()` builds the table from the fitted values, the designs and `vcov`;
  `pk_fit_occupancy()` passes it. `gof_refit` does not build it.
- [x] `R/fit-object.R`: `fit_checked()` applies the boundary rule to `fit$states` after the
  checks, with `boundary_flagged()`, `fitted_ratio()` and `no_interval()` (`R/utils.R`).
- [x] Roxygen for `pk_fit_occupancy()` (what the table is, the formula, what its mean is with
  one occupancy, what a boundary does to it) and a runnable example; `devtools::document()`.
- [x] Phase 1's fit tests green; `lintr::lint_package()` per file against `origin/main`.

## Phase 3: Recovery

- [x] `R/recovery.R`: `recovery_run()` calls a design's `states` and summarises it as decided
  above; the header comment says who is counted.
- [x] `R/recovery-occupancy.R`: every design gains `states`, built once from the simulator's
  truth by one helper (the true probability from `truth$psi`, `truth$p` and the visits
  made; the true state from `truth$z`, for `closure` whether the site was ever used).
- [x] `tests/testthat/test-recovery-occupancy.R`: each standard design held to the rule
  (bias, coverage, calibration) at 1,000 surveys; each hard design asserts what the first
  run measures, several Monte Carlo standard errors inside it, `split` and `closure`
  included. The assertions go inside each design's existing block, so no design is run twice
  (O4).
- [x] `data-raw/recovery_run.R`: write `research/recovery_states.csv` and add the states
  summary to the bundle; refuse to write if a standard
  design misses the rule.
- [x] `tests/testthat/test-recovery-bundle.R`: the bundle carries the states summary and the
  fingerprint reads it.

## Phase 4: Words

Order changed by the plan review (O1): the calibration sentence, `research/recovery.md`'s
measured numbers and any number the alignment review quotes are written after Phase 5's
logged run, since the bundle has no states until then. The bundle tests are red from the
first edit under `R/` until that run (O2), and are not chased before it.

- [ ] `vignettes/occupancy.Rmd`: one paragraph and the one figure in "What does one survey
  look like?" (covariate example), one sentence on calibration in "How close does it
  come?", each number computed from the fit or the bundle and held by a `stopifnot()`;
  the figure's caption names every mark. Each guard shown red by hand once.
- [ ] `data-raw/vignette_bib.R` re-run if the paragraph cites a new key.
- [ ] `NEWS.md` one line; `CLAUDE.md`: `states` in "A fit is a `pk_fit`" and the design's
  `states` in "Recovery is tested live".
- [ ] `research/recovery.md`: a section "The probability that a site holds the species",
  with the gate probe, the rule and what each design is measured to do; `research/README.md`
  row.
- [ ] `research/bayesian_alignment.md`: `no_site_state` rewritten as what the code now does,
  verdict `aligned`; the summary counts, "What should change" and #11's paragraph follow.
  `data-raw/bayesian_alignment_check.R`: the row's anchor line and its `mentions` entry
  (the count is no longer 0); `data-raw/bayesian_alignment_mutate.py`: its planted defect.
  The review's list (G3, G4, in `review-plan.md`, "Question 5") is the checklist: a new
  anchor line in `occupancy_states()`, the `mentions` entry and its comment, the planted
  case at the mutate script's `/ranef`, `research/recovery_states.csv` in the check's `csvs`,
  and the md's lines 11, 47 to 50, 168, 502 and 564 as well as the row.
- [ ] `CLAUDE.md`: the four attributes a model hands `fit_checked()` (S2).

## Phase 5: Review, merge, long runs, in that order

- [x] `data-raw/recovery_mutate.R`: rows for this issue's defects (the product over visits
  not made, a detected site not 1, the gradient's sign for `p`, `site` shifted after a
  dropped site, the boundary blanking skipped, the per-row stuck rule skipped, calibration
  read against the wrong state, the states rule not refusing, a state kept where its
  occupancy is stuck), each naming its tests. No new test stays on the list of tests no row
  turned red (AC4).
- [x] `/code-check branch`, three rounds at least, reviewers in a worktree copy; fixes as
  follow-up commits.
- [x] `git fetch origin && git merge origin/main` (a merge), keeping both sides' rows in the
  shared files.
- [ ] `Rscript data-raw/recovery_run.R` (2,000 surveys a design), logged under
  `data-raw/logs/recovery_run/`; then the mutation table, logged; read the list of tests no
  row turned red.
- [ ] `Rscript data-raw/bayesian_alignment_check.R` and its planted defects, logged; correct
  each row's `file:line` that moved.
- [ ] `devtools::test()`, `devtools::check()`, `pkgdown::check_pkgdown()`; install the branch
  and build the article.

## Owed at the end (reported, done after merge)

- [ ] #11's body: its paragraph from "What this means for each model", saying the unseen
  state is settled as `fit$states$<state>` with a logit-scale interval and #19's boundary
  rule.
- [ ] `/gh-pr-merge` is the owner's.

## Validation

- [ ] Tests pass
- [ ] `/code-check` clean (once over the branch with `/code-check branch`)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion
- [ ] A rendered copy of the article offered for review on a phone before the merge

How each change is proved:

- The value: equal to a hand calculation and to `unmarked::ranef()` on three kinds of fit.
- The interval: the exact gradient against a numerical one; coverage of the true probability
  held live on every standard design and in the logged run.
- Calibration: of the sites given a probability, that share is occupied, against the
  simulator's `z`, live and logged, with the bins in the bundle.
- The boundary rule: a flagged fit and a fit with stuck rows, each tested; mutation rows
  remove each half.
- Every new test is turned red by a row of `data-raw/recovery_mutate.R`; the article's
  guards by hand.
- The alignment check passes with the row `aligned` and its planted defects all noticed.
