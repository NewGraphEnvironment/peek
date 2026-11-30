# Task: Multi-scale occupancy for eDNA that shows it recovers the truth (#11)

`unmarked::goccu()` cannot fit our design. It enumerates every on-off pattern across samples, and at 23 samples a site (the first-user repo's `goby_occupancy.R`) it held 6.2 GB after five minutes with no result. The first-user repo's `gocc_fit()` is a product form of the same likelihood, equal to `goccu()` to 1e-10 at 8 samples (`goccu_check.R`), with no test of whether it recovers the truth.

**Changed upstream since this was filed (read 2026-11-16).** unmarked's maintainer applied the product form on 2026-11-13, after our report: on its `main` (1.5.2.9001) `goccu()` no longer enumerates the patterns. CRAN still has 1.5.2, which does. So "cannot fit our design" is true of the released package and no longer of the development one.

## What the plan gate found

`unmarked::goccu()` (1.5.2, CRAN and installed) enumerates every on-off pattern across samples
and cannot fit 23 samples a site. The first-user repo's `gocc_fit()` is a product form of the same
likelihood, equal to `goccu()` to 1e-10 at 8 samples, never tested for recovery. This issue
makes it peek's second model, on the pattern #3 set: `pk_sim_multiscale()`,
`pk_fit_multiscale()`, its checks, its recovery designs run live, a logged run, and an article.

The issue body already carries a plan and its decisions; the phases below are that plan, checked
against the code at `origin/main` `9d854e8`. The issue has no comments. Work runs in the
worktree `../peek-19` (its old branch, #19, is merged), on branch
`11-multi-scale-occupancy-for-edna-that-show`.

What the code moved since the issue was written:

- `data-raw/recovery_run.R` and `R/recovery-occupancy.R` name occupancy in three places (the
  goodness-of-fit scenarios, `recovery_gof_simulate()`, the starts table). Making them serve a
  second model changes files in occupancy's `recovery_sources`, so **occupancy's logged run is
  re-run and its bundle rebuilt** (25 minutes at its last run), and its numbers must come back
  the same (bar `split`'s third decimals if the machine differs: #35).
- `fit_checked()`, `state_checked()`, `pk_diag_boundary()` and `predict.pk_fit()` are already
  model-neutral: a third parameter and a second state table need no change to them.
- No file under `R/` needs unmarked for this model, so `backend` is peek and the examples run
  without it. unmarked stays in `Suggests`, as the oracle.

## Decided at the gate

Owner, 2026-11-18, by question:

1. **Fitter: peek's own likelihood**, `stats::optim()`, two starts. `goccu()` is the oracle at 8
   samples on every build, and a **version-gated test at 23 samples** skips unless the installed
   unmarked is newer than 1.5.2. It cannot be shown red until a release carries the product
   form: it is named in `research/recovery.md` as a test no mutation row turns red, and showing
   it red is owed (below).
2. **Names: the issue's.** Arguments `site`, `sample`, `replicate`; tables `fit$states$site` and
   `fit$states$sample`. `fit$states$sample` has one row per sample taken: `site`, `sample`,
   `detected`, and the probability the sample held DNA given the data (`estimate`, `se`,
   `lower`, `upper`), 1 where a replicate was positive.
3. **The review against the two books is a follow-up issue**, not this pull request (draft
   below). This pull request builds to the paragraph the review already wrote for #11.

Taken from the issue's own recommendations, and from the pattern (not asked):

4. **Covariate shapes:** `site` a data frame; `sample` a named list of sites x samples matrices;
   `replicate` a named list of sites x samples x replicates arrays. `psi` may use `site`;
   `theta` `site` and `sample`; `p` all three.
5. **Sample check** (`diag_sample.pk_multiscale`), each at least 1: `sites_with_detection`,
   `sites_resampled` (two or more samples: with one, psi and theta cannot be told apart),
   `samples_replicated` (two or more replicates: with one, theta and p cannot), and
   `replicates_without_detection`.
6. **Goodness of fit:** the issue's statistic, samples with 0, 1, ... k positive replicates
   against expectation, grouped by the replicates run. Its power is measured on three scenarios
   (below) and reported for what it sees.
7. **The stopping rule (#21 is open):** `gof_simulate` keeps the data's missing cells, as
   occupancy's does. This issue adds a recovery design under a stop-after-positive rule and
   measures what the check does with it; the number goes into #21's body, and #21 decides.
8. **The history array:** `pk_history_build(x, taxon, replicate = TRUE)` returns sites x visits x
   replicates, rows and columns as `visit = "visit"` gives them, replicates in label order;
   `replicate = TRUE` with any other `visit` is refused. The table's `visit` is the sample.
9. **The rule for a standard design**, written here before any result exists
   (`recovery_rule_multiscale`), read on a survey's mean over sites and on the replicates the
   protocol planned: at least 35 sites; psi from 0.3 to 0.7; theta from 0.1 to 0.9; a
   probability of at least 0.8 that the samples and replicates taken at a site detect the
   species where it is; at least 0.8 that a sample's replicates show DNA that is in it; at
   least half the sites with two or more samples.

## The designs, fixed here

| design | kind by the rule | survey |
|---|---|---|
| `goby_like` | standard | 39 sites, samples per site `rep_len(c(1, 2, 3, 4, 6, 8, 10, 12, 14, 16, 18, 20, 23), 39)`, 6 replicates, psi 0.5, theta 0.75, p 0.75 |
| `balanced` | standard | 40 x 5 x 3, psi 0.5, theta 0.6, p 0.6 |
| `theta_covariate` | standard | 60 x 6 x 3, 0.1 of replicates missing, psi 0.5, logit theta = 0.3 + 0.8 x (a sample covariate), p 0.6; held at theta for x = -1, 0, 1 |
| `long_weak` | standard | 60 x 12 x 3, psi 0.5, theta 0.15, p 0.6: DNA in few samples, the design the two starts are for |
| `stop_after_positive` | standard | 40 x 5 x 6, psi 0.5, theta 0.6, p 0.4, replicates after a sample's first positive not run |
| `one_sample` | hard | 40 x 1 x 6, psi 0.5, theta 0.6, p 0.6: asserts `sites_resampled` flags every fit |
| `theta_high` | hard | 40 x 5 x 3, psi 0.5, theta 0.97, p 0.6: a boundary, so no interval where flagged |
| `low_p` | hard | 40 x 5 x 3, psi 0.5, theta 0.6, p 0.15 |

Every design holds both unseen states (`site`, `sample`) for bias, coverage and calibration.
Goodness-of-fit scenarios (`recovery_gof_multiscale()`, 200 surveys, 99 simulations each, as
occupancy): the model holds (40 x 5 x 6, psi 0.5, theta 0.6, p 0.4); p differs among samples
(0.9 and 0.2, half each); theta differs among sites (0.9 and 0.2, half each). A standard design
that misses the bar goes to the owner with its numbers; no limit moves.

## Phase 1: The simulator

- [x] Write the gate decisions into #11's body (`## Decisions`), so the body is the spec.
- [x] Spawn the Plan review in the background (`planning/active/review-11.md`), and fold its
      findings in as they are verified.
- [x] `tests/testthat/test-pk_sim_multiscale.R`, red first: shape and values; psi, theta and p
      come out at the values put in; no DNA in a sample at a site without the species, no
      positive in a sample without DNA; unequal samples per site; missing replicates; the truth
      attribute (`psi`, `theta`, `p`, `z`, `a`); the same seed, the same survey; bad input refused.
- [x] `R/pk_sim_multiscale.R`: `pk_sim_multiscale(n_site, n_sample, n_replicate, psi, theta, p,
      missing = 0)`, `n_sample` one number or one per site, with a runnable example.

## Phase 2: The fit

- [x] `tests/testthat/test-pk_fit_multiscale.R`, red first, from occupancy's file: the constant
      fit; the scale; the level; covariates on each of the three parameters and where each may
      come from; a value where there is no data changes nothing (sites with no sample, samples
      with no replicate, replicates not run); text and factor covariates, `scale()`, `poly()`;
      an offset and a `|` refused; `loglik` and `aic`; `predict()` for each parameter; the
      boundary rule on `estimates` and `predict()`; the kept fit never worse than either start.
- [x] The oracle, in the same file: `goccu()` at 8 samples for constant, site, sample and
      replicate covariates, missing replicates and whole missing samples: log-likelihood at the
      estimates and at random parameter vectors, coefficients and standard errors, each to a
      tolerance stated in the test. `skip_if_not_installed("unmarked")` only.
- [x] The gated test at 23 samples: skips unless `packageVersion("unmarked") > "1.5.2"`, and
      says so in its skip message.
- [x] `R/pk_fit_multiscale.R`: `multiscale_data()` (checks; one design per parameter, built once
      from the data the fit keeps, zero rows where there is none), `multiscale_core()` (the
      product-form likelihood of the first-user repo's `gocc_fit()` at `9f3efd3`, `stats::optim()` BFGS with
      its Hessian, from zeros and from the data: share of sites with a positive, of their
      samples with one, of those samples' replicates; the first kept unless the other is better
      by more than 0.001), and `pk_fit_multiscale()` ending in `fit_checked()`. Estimates at the
      mean of each design; `fit$fitted` for psi, theta, p; `n` of sites, samples, replicates,
      detections; `backend` peek. Roxygen in the order of occupancy's, with a runnable example
      and the two-method model (`p ~ method`) as a replicate covariate.

## Phase 3: The two states

- [x] Tests, red first: `fit$states$site` and `fit$states$sample` by hand formula on a small
      survey; a detected site and a positive sample are 1 and known; a sample with no positive
      at a site with a positive elsewhere; each interval is a Wald interval on the logit from
      the gradient in every coefficient, held to a finite-difference gradient; the fit's level;
      no covariance, no interval; the boundary rule per table (a flagged parameter, a stuck
      state, a stuck fitted value behind it), as occupancy's tests hold `site`.
- [x] `multiscale_states()`: both tables with the four attributes `state_checked()` reads
      (`link`, `known`, `parameters`, `inputs`).

## Phase 4: The checks

- [x] Tests, red first: each row of the sample check on a survey built to fail it; the
      statistic by hand on a small survey, with unequal replicates; a simulated survey keeps
      the data's missing cells; the refit uses the fit's designs; the same seed, the same p-value.
- [x] `diag_sample.pk_multiscale`, `gof_statistic.pk_multiscale`, `gof_simulate.pk_multiscale`,
      `gof_refit.pk_multiscale`, beside the fit function.

## Phase 5: The history array

- [x] Tests in `tests/testthat/test-pk_history_build.R`, red first: a simulated array written
      out as records is built back cell for cell; the three states of a cell; replicate order;
      the array built is the one `pk_fit_multiscale()` takes, with the same estimates;
      `replicate = TRUE` with another `visit` refused; a unit with no `replicate` refused.
- [x] `pk_history_build(..., replicate = FALSE)` in `R/pk_history_build.R`, with its
      documentation and example.

## Phase 6: The designs, and recovery run live

- [x] Make the harness serve two models with no change to what occupancy's run computes:
      `recovery_gof_simulate()` and the goodness-of-fit and starts blocks of
      `data-raw/recovery_run.R` read the model's own functions; the log prints unmarked's
      version only where it is the backend or the oracle; `recovery_sources$multiscale` in
      `R/recovery.R`; `tests/testthat/test-recovery-bundle.R` holds both bundles.
- [x] `R/recovery-multiscale.R`: `recovery_rule_multiscale`, the eight designs from their
      `facts`, `states_multiscale()` (truth by the formula at the simulated values, and the
      states the simulator drew), `recovery_gof_multiscale()`.
- [x] `tests/testthat/test-recovery-multiscale.R`: the designs are the ones this plan fixed;
      every standard design meets the rule and every hard one breaks it; 1,000 seeded surveys
      a design, standard ones held to the bar with no error and at most 0.05 of fits flagged,
      both states held to their rule; each hard case asserts what its first run measures
      (`one_sample`: `sites_resampled` fails in every fit; `theta_high`: the boundary is flagged
      and those rows have no interval; `low_p`: its direction of bias); the goodness-of-fit
      check's rejection rates.
- [x] From the review: measure `long_weak` with peek's code first (A1); a miss goes to the
      owner with its numbers, and the design is not moved.
- [x] From the review: a fourth goodness-of-fit scenario, the model holding with replicates
      stopped at a sample's first positive (G2); a test on a survey where the start from the
      data wins (A3); a history test with visit labels that differ among sites.
- [x] From the review: `data-raw/recovery_mutate.R` takes a named list of the skips it expects
      (B1); the multi-scale rows and the two history rows Phase 5 broke (O2) are written here
      and run by id, before the logged runs (O1).
- [x] `/code-check` on the diff so far, before any long run reads it, and its fixes; `lintr`,
      `devtools::check()` and `data-raw/bayesian_alignment_check.R` before the logged runs (O4, H3).

## Phase 7: The logged runs and what they say

- [x] Commit, then `Rscript data-raw/recovery_run.R occupancy` (a copy of the script, under
      `caffeinate -i`): occupancy's rows in `research/recovery*.csv` come back identical, or the
      difference is `split`'s and is read against #35.
- [x] `Rscript data-raw/recovery_run.R multiscale`: 2,000 surveys a design, refusing on a
      standard design that misses the bar; `inst/vignette-data/recovery_multiscale.rds`. Logs to
      `data-raw/logs/recovery_run/`.
- [x] `data-raw/multiscale_time.R` and its log under `data-raw/logs/multiscale_time/` (with the
      directory's README): fit time at 23 samples beside `goccu()`'s at 8, 12 and 16, and the
      23-sample comparison run once if the installed unmarked has the new likelihood, logged as
      not run otherwise.
- [x] `data-raw/recovery_tables.R` and `research/recovery.md`: the multi-scale section (inside
      the range, outside it, the two states, goodness of fit, the starts, the stopping rule,
      the gated test), and the header line.
- [x] #21's body: the check's rejection rate on `stop_after_positive` for this model.

## Phase 8: Each guard shown red

- [x] Rows in `data-raw/recovery_mutate.R` for the simulator, the likelihood (each term of the
      product form, the two wrong terms the first-user repo planted), the starts, each design matrix, both
      state tables and their gradients, the sample check, the statistic, the designs and the
      history array, each naming the tests that must notice. (Written and run by id in Phase 6,
      after the review; this box is the rows as they stand at the full run.)
- [x] The full run, logged; every row noticed; the list of tests no row turned red read, each
      with its reason in `research/recovery.md` (the gated test among them).

## Phase 9: The article

- [x] `vignettes/multiscale.Rmd` in the order of `occupancy.Rmd`: what it estimates, one
      simulated survey fitted (the three estimates, the checks, a sample covariate, the
      two-method model, both state tables), how close it comes, where it breaks. Every number
      from the bundle or the fit under a `stopifnot()`; sites, samples and true values from the
      designs' `facts`. Simulated data only; no client, project or course name.
- [x] `data-raw/vignette_bib.R`: the article and its literature, each DOI resolved first;
      `vignettes/multiscale.bib` written by it.
- [x] `_pkgdown.yml`: the article under Models. Site built locally; the rendered article read
      at phone width and sent for review before the pull request.

## Phase 10: To the pull request

- [x] `NEWS.md`; `CLAUDE.md` (two models built, the names that now exist); `README.md` if it
      lists the models; `research/bayesian_alignment.md` only where a line cites code that moved.
- [x] File the follow-up issue (draft below) and attach it to the umbrella's track. Filed as #39; and #40,
      found in the plan review: a fit can stop short of its maximum on an uncentred polynomial.
- [x] `devtools::document()`, `lintr` compared per file with `origin/main`,
      `pkgdown::check_pkgdown()`, `devtools::check()`, `data-raw/bayesian_alignment_check.R`.
- [x] `/code-check branch`; an `R/` fix after the logged runs re-runs them and the mutation table.
- [x] `git merge origin/main` if it moved; `/planning-archive` (Measurement and Evidence in
      its README); `/gh-pr-push`.

## The follow-up issue (filed in Phase 10)

**Read multi-scale occupancy against Statistical Rethinking and BDA3.** If we do it: every
choice in `pk_fit_multiscale()` and `pk_sim_multiscale()` has a row and a verdict in
`research/bayesian_alignment.md`, and `data-raw/bayesian_alignment_check.R` holds them
(`models` gains `multiscale`). If we never do: the review covers the pattern through occupancy
only, and this model's own choices (its statistic, its second state, its starts) are unread.

## Owed at the end (reported, done after merge)

- [x] With #21, by whichever merges second: `gof_skip.pk_multiscale` for a sample whose replicates stop at
      its first positive (#21's generic is not on `main`); the scenario `stops`, the research section and the
      article change with it. In both issue bodies.

- [ ] Show the 23-sample gated test red, once an unmarked release newer than 1.5.2 is installed.
- [ ] #27's step 4 ("With #11: the array from `pk_history_build()`") ticked in its body at the merge.

## Validation

- [x] Tests pass
- [x] `/code-check` clean (Phase 6's, then once over the branch with `/code-check branch`)
- [x] PWF checkboxes match landed work
- [x] `/planning-archive` on completion

How each change is proved:

- **The likelihood:** equal to `goccu()` 1.5.2 at 8 samples at the estimates and at random
  parameter vectors, and each planted wrong term turns that test red (mutation rows).
- **The fit recovers:** 1,000 surveys a design live and 2,000 logged, standard designs to the
  bar set at #3's gate, the logged run refusing otherwise.
- **The states:** against the formula at the simulated values and against the states the
  simulator drew, on every design.
- **Every test is shown red:** the mutation run ends by listing the tests no row turned red.
- **Occupancy did not move:** its logged run re-run, its CSV rows compared.
- **The article:** builds under pkgdown against the installed branch, every quoted number
  under a `stopifnot()`; the built page read at its published width.
- **The package:** `devtools::check()`, `pkgdown::check_pkgdown()`, lintr per file against `origin/main`.
