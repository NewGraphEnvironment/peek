# Findings — Activity overlap that shows it recovers the truth (#13)

## Issue context

**If we do it:** how much two species' daily activity overlaps comes from an estimator shown to recover a known overlap, with an interval that covers it, at the detection counts our cameras give. **If we never do:** overlap stays on two packages, one unmaintained and one last published in January 2024 (`research/dependencies.md`).

## Problem

peeking uses `overlap::overlapEst()` and `activity::fitact()` (`wi_models.R`). The estimator is a kernel density on a circle and an integral, small enough to hold and test ourselves, and nothing shows it recovers a known overlap at 25 to 200 detections.

## Proposed Solution

Our own estimator, tested against both packages and against simulated detection times. Activity level (the share of the day active) is not part of this issue.

## What the review of the pattern means here

From #18's read of the pattern against *Statistical Rethinking* and *Bayesian Data Analysis* (`research/bayesian_alignment.md`, "What this means for each model"; the names in backticks are that file's rows). Read it before this issue's plan.

It has no likelihood, so the log-likelihood, AIC, the two starts and the goodness-of-fit bootstrap have nothing to hold (`aic`, `two_starts`, `gof_refit`). It is an estimator with a resampling interval, judged by its frequency properties, which BDA3 finds the less satisfactory way: "we find it more satisfactory to construct a joint probability distribution and check it against the data (as in Chapter 6) than to construct an estimator and evaluate its frequency properties" (gelman_etal2013Bayesiandata, p. 96). That is a difference for its article to state, not one to remove: the bar is how peek judges every model (`bar`). Its hard case is a true overlap of 1, where the truth and not the estimate is at the edge, and the issue expects the estimator to be biased low there, so a flag on the estimate's distance from 1, as `boundary_limit` is, would not fire. The nearest thing in the books is an analogy, since #13 has no model: for a true value on the boundary, "the normal distribution will not necessarily be appropriate, even in the limit" (gelman_etal2013Bayesiandata, p. 90). Its interval there has to be measured and not assumed (`bar_coverage`).

## Plan

- [ ] Machine change, for this issue's gate: install overlap from CRAN as a test oracle (`pak::pak("overlap")`, into the user library, replacing nothing; undo with `remove.packages("overlap")`).
- [ ] `pk_sim_overlap()`: detection times for two species from known circular densities, with the true overlap computed by numerical integration.
- [ ] `pk_fit_overlap(x, y)`: von Mises kernel densities and the overlap coefficient, with a bootstrap interval; the estimator for small and for large samples chosen by the rule in the cited paper.
- [ ] Oracle tests: the density against `activity::fitact()`, the coefficient against `overlap::overlapEst()`; tolerances stated.
- [ ] Diagnostics: a sample check on detections per species.
- [ ] Recovery. Standard: 100 and 200 detections each, moderate overlap. Hard: 25 detections, sharp two-peaked activity, identical distributions (true overlap 1: biased low, asserted).
- [ ] Mutation rows, the logged run, the research section, the article.

## To settle at this issue's gate

- **The rule for small and large samples** is Ridout and Linkie (2009), doi:10.1198/jabes.2009.08038.
- **The interval:** which bootstrap interval, shown by simulation to hold its coverage at the detection counts in the designs. A bootstrap inside each of 1,000 live fits is slow, so the gate sets the bootstrap size the tests use.
- **The arguments:** the pattern's `y` is the data, so the two species' detection times need names of their own.
- **Overlap near 1** is biased low by a kernel estimator; whether a standard design can meet the bar is measured first, and the owner decides if it cannot.

## Decisions

Settled at #3's plan gate (owner, 2026-11-15), and not re-asked here:

1. **Tables made from a fit live on the fit.** Every fit carries a tidy `estimates` table and a tidy `diagnostics` table, and `predict()` returns a tidy table. No eighth stem.
2. **Fits take plain arrays, and simulations return them.** Sites x visits matrix (occupancy), sites x samples x replicates array (multi-scale), sites x passes counts (removal), detection times in radians (overlap), species x units incidence (richness). #2 built `pk_history_build()` for the occupancy matrix only (owner, 2026-11-16): this issue adds detection times to it. The table's `time` is an instant in UTC, so the move to local or solar time is made here, from the site's position (`research/records.md`). The camera readers are #25 and #28.
3. **Covariates on occupancy and multi-scale only.** Formulas for psi, theta and p with site, sample and replicate covariates. Removal, overlap and richness are constant-only. Reading covariates from our tools stays #4's.
4. **The bar.** On designs inside the range we run, with 1,000 seeded replicates run live in the tests (the gate said about 300; #3 raised it, because a fit takes milliseconds and at 300 the seed decides a design near the margin; the bar is unchanged): the mean estimate is within 0.02 of truth on the probability scale (5% relative for counts), and the 95% interval covers truth in at least 90% of fits. A covariate slope is held to the same bar through the probability it predicts one SD either side of the mean. Hard cases assert the measured direction of bias and that a diagnostic flags the fit where one can. A 2,000-replicate run is logged as evidence. A threshold is never loosened to pass: a model that misses the bar on a standard design goes to the owner with its numbers.
5. **The pkgdown site deploys while the repo stays private, with one article per model**, marked no-index until #8's flip. Articles use simulated data only and follow the public-text rules.

**It follows the pattern #3 set** (CLAUDE.md, "The pattern every model follows"):

- a `pk_fit` with this model's estimates on their own scale and with their own interval (`wald_logit()` is for a probability), `predict()` where the model has covariates, and `loglik` and `aic` where it has a likelihood;
- its sample check (`diag_sample.<class>`) and, where it has a likelihood, the three methods the goodness-of-fit bootstrap needs (`gof_statistic`, `gof_simulate`, `gof_refit`), and a fourth, `gof_skip`, where the check does not apply to how the data were collected (#21), beside its fit function. A failed check is a row, never an error;
- its designs in `R/recovery-<model>.R`, with the rule for which designs are standard written before any result exists, and `tests/testthat/test-recovery-<model>.R` running each design live;
- its rows in `data-raw/recovery_mutate.R`, the logged run (`data-raw/recovery_run.R <model>`) and its bundle, a section in `research/recovery.md`, and an article in the order of `vignettes/occupancy.Rmd`;
- a package used as a test oracle goes in `Suggests`, so its tests run in CI and are not skipped.

The four model issues (#11 to #14) share `data-raw/recovery_mutate.R`, `research/recovery.md`, `_pkgdown.yml`, `DESCRIPTION` and `NEWS.md`, so they run one after another, or merge `main` in before the pull request.

Methods are cited to the primary literature, each DOI resolved before it is written, and checked against knowledge's `statistics` store once NewGraphEnvironment/knowledge#216 lands.

Waits on #3's merge. Split from #3 at its plan gate.

Relates to #3, #8, #9

## Errors Encountered

| Error | Resolution |
|-------|------------|
