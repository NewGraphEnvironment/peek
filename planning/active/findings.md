# Findings — Multi-scale occupancy for eDNA that shows it recovers the truth (#11)

## Issue context

**If we do it:** site occupancy, DNA in a sample and detection in a PCR are estimated by a fit shown to recover known values at the sample counts we run, and the eDNA reports can move onto peek. **If we never do:** those reports keep a likelihood that lives in one script, checked once.

## Problem

`unmarked::goccu()` cannot fit our design. It enumerates every on-off pattern across samples, and at 23 samples a site (peeking's `goby_occupancy.R`) it held 6.2 GB after five minutes with no result. peeking's `gocc_fit()` is a product form of the same likelihood, equal to `goccu()` to 1e-10 at 8 samples (`goccu_check.R`), with no test of whether it recovers the truth.

**Changed upstream since this was filed (read 2026-11-16).** unmarked's maintainer applied the product form on 2026-11-13, after our report: on its `main` (1.5.2.9001) `goccu()` no longer enumerates the patterns. CRAN still has 1.5.2, which does. So "cannot fit our design" is true of the released package and no longer of the development one.

## Proposed Solution

Our own likelihood is the fitter and `goccu()` is its oracle at small sample counts. This replaces #7's provisional "wrap `goccu()`" with the measurement above.

## What the review of the pattern means here

From #18's read of the pattern against *Statistical Rethinking* and *Bayesian Data Analysis* (`research/bayesian_alignment.md`, "What this means for each model"; the names in backticks are that file's rows). Read it before this issue's plan.

Its recommendation is peek's own likelihood and optimiser, with wrapping `goccu()` still a question at its gate; if it keeps its own, the optimiser rows apply in full: fit from more than one start, one of them a crude estimate from the data, and check the curvature (`two_starts`, `start_from_data`, `hessian_limit`). It is the only other model with covariates, on three parameters, and what it copies there is settled (#19, merged 2026-11-17): the headline row stays the value at the mean of the design, the boundary check reads every fitted value of each parameter (`boundary_fitted`), an estimate it flags reports no standard error and no interval, and `predict()` gives none for a value that is itself stuck at 0 or 1 (`estimate_at_mean`, `boundary_reads_headline`, `se_delta`); its hard case with DNA in nearly every sample is a boundary, so those rows will have no interval. Each of its fit functions ends in `fit_checked()` (`R/fit-object.R`), which is where that happens; what the rule catches and misses is in `research/recovery.md`, "The boundary, and what a fit reports there". It has two unseen states where occupancy has one, and the place for each is settled (#20, merged 2026-11-17): a table of `fit$states` named for the state (`fit$states$site`, and `fit$states$sample` beside it), one row per unit, the probability of the state given that unit's data, with a Wald interval on the logit scale and #19's boundary rule applied in `fit_checked()`, and held in recovery for bias, coverage and calibration by the bar's two numbers (`no_site_state`). Its gate decides only what its second table is called and what its rows are. With one sample a site the likelihood is flat between occupancy and DNA in a sample, which its planned sample check is right to flag (`sample_checks`). Choose its goodness-of-fit statistic for the failure that matters to it (`gof_statistic`). A protocol that skips replicates because of what earlier ones showed leaves the likelihood as it was; whether the estimate stays sound is measured for occupancy and not for this model, so its recovery designs should include such a rule, and the check's simulation has to reproduce it (`gof_keeps_missing`). Its optimiser can raise, and its logged run then refuses on a standard design, as the harness does for every model since #22 (`bar_errors_left_out`). A false positive from contamination is outside the model and outside both books (`no_false_positive`).

The owner's order (2026-11-16): #19, #20 and #22 land before this issue starts. All three are merged (2026-11-17).

## Plan

- [ ] `pk_sim_multiscale()`: a sites x samples x replicates array from known psi, theta and p, with unequal samples per site and missing replicates.
- [ ] `pk_fit_multiscale(y, psi, theta, p, site, sample, replicate)`: the product-form likelihood, optimised with `stats::optim()`. A replicate covariate covers the two-method model (`p ~ method`). Covariates follow the rule #3 ended on: each design matrix is built once, from the data the fit keeps (sites with a sample, samples with a replicate, replicates that were run), so a value where there is no data changes nothing; an offset and a random-effect term are refused.
- [ ] Oracle test against `goccu()` at 8 samples: constant, site, sample and replicate covariates, missing replicates and whole missing samples; tolerance stated in the test.
- [ ] Goodness of fit: samples with 1, 2, ... k positive replicates against expectation.
- [ ] Recovery. Standard: 39 sites with 1 to 23 samples and 6 replicates, and a balanced 40 x 5 x 3; one covariate design on theta. Hard: one sample a site (psi and theta cannot be told apart: flagged), theta near 1, 3 replicates with low p.
- [ ] Fit time at 23 samples logged beside `goccu()`'s at 8, 12 and 16.
- [ ] Mutation rows, the logged 2,000-replicate run, the research section, the article.

## To settle at this issue's gate

- **Wrap `goccu()` after all, or keep our own likelihood?** With the product form on unmarked's `main`, a wrapped `goccu()` becomes possible once a release carries it, and it is then an oracle at every sample count, not only at 8. Our own likelihood needs no unreleased dependency and is the one already checked. Recommended: keep our own as the fitter, and test against `goccu()` at the full 23 samples wherever the installed unmarked has the new likelihood.
- **Where the likelihood comes from:** `gocc_fit()` in peeking's `fish-detection/scripts/goby_occupancy.R` and `nll_product()` in `goccu_check.R`, read at peeking `9f3efd3`. The report on `goccu()`'s enumeration was closed as done on 2026-11-13 (`ecoverseR/unmarked` issue 67, named in `goccu_check.R`'s header); our likelihood does not wait on it.
- **The shapes of the covariates:** `sample` as a named list of sites x samples matrices and `replicate` as a named list of sites x samples x replicates arrays, as `visit` is for occupancy.
- **Its sample check:** sites with two or more samples. With one sample a site, psi and theta cannot be told apart.
- **Starting values:** #3 found `occu()` stopping at psi = 1 from a start of all zeros, so this fit starts from the data too, and the recovery test includes a long, weak design.

## Decisions

Settled at #3's plan gate (owner, 2026-11-15), and not re-asked here:

1. **Tables made from a fit live on the fit.** Every fit carries a tidy `estimates` table and a tidy `diagnostics` table, and `predict()` returns a tidy table. No eighth stem.
2. **Fits take plain arrays, and simulations return them.** Sites x visits matrix (occupancy), sites x samples x replicates array (multi-scale), sites x passes counts (removal), detection times in radians (overlap), species x units incidence (richness). #2 built `pk_history_build()` for the occupancy matrix only (owner, 2026-11-16): this issue adds the sites x samples x replicates array to it, where the water sample is the table's `visit` and the PCR its `replicate` (`research/records.md`). The eDNA readers are #27.
3. **Covariates on occupancy and multi-scale only.** Formulas for psi, theta and p with site, sample and replicate covariates. Removal, overlap and richness are constant-only. Reading covariates from our tools stays #4's.
4. **The bar.** On designs inside the range we run, with 1,000 seeded replicates run live in the tests (the gate said about 300; #3 raised it, because a fit takes milliseconds and at 300 the seed decides a design near the margin; the bar is unchanged): the mean estimate is within 0.02 of truth on the probability scale (5% relative for counts), and the 95% interval covers truth in at least 90% of fits. A covariate slope is held to the same bar through the probability it predicts one SD either side of the mean. Hard cases assert the measured direction of bias and that a diagnostic flags the fit where one can. A 2,000-replicate run is logged as evidence. A threshold is never loosened to pass: a model that misses the bar on a standard design goes to the owner with its numbers.
5. **The pkgdown site deploys while the repo stays private, with one article per model**, marked no-index until #8's flip. Articles use simulated data only and follow the public-text rules.

**It follows the pattern #3 set** (CLAUDE.md, "The pattern every model follows"):

- a `pk_fit` with this model's estimates on their own scale and with their own interval (`wald_logit()` is for a probability), `predict()` where the model has covariates, and `loglik` and `aic` where it has a likelihood;
- its sample check (`diag_sample.<class>`) and, where it has a likelihood, the three methods the goodness-of-fit bootstrap needs (`gof_statistic`, `gof_simulate`, `gof_refit`), beside its fit function. A failed check is a row, never an error;
- its designs in `R/recovery-<model>.R`, with the rule for which designs are standard written before any result exists, and `tests/testthat/test-recovery-<model>.R` running each design live;
- its rows in `data-raw/recovery_mutate.R`, the logged run (`data-raw/recovery_run.R <model>`) and its bundle, a section in `research/recovery.md`, and an article in the order of `vignettes/occupancy.Rmd`;
- a package used as a test oracle goes in `Suggests`, so its tests run in CI and are not skipped.

The four model issues (#11 to #14) share `data-raw/recovery_mutate.R`, `research/recovery.md`, `_pkgdown.yml`, `DESCRIPTION` and `NEWS.md`, so they run one after another, or merge `main` in before the pull request.

Methods are cited to the primary literature, each DOI resolved before it is written, and checked against knowledge's `statistics` store once NewGraphEnvironment/knowledge#216 lands.

Waits on #3's merge. Split from #3 at its plan gate.

Relates to #3, #8, #9, NewGraphEnvironment/peeking#43
