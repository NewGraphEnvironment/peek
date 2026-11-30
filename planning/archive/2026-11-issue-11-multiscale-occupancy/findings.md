# Findings — Multi-scale occupancy for eDNA that shows it recovers the truth (#11)

## Issue context

**If we do it:** site occupancy, DNA in a sample and detection in a PCR are estimated by a fit shown to recover known values at the sample counts we run, and the eDNA reports can move onto peek. **If we never do:** those reports keep a likelihood that lives in one script, checked once.

## Problem

`unmarked::goccu()` cannot fit our design. It enumerates every on-off pattern across samples, and at 23 samples a site (the first-user repo's `goby_occupancy.R`) it held 6.2 GB after five minutes with no result. The first-user repo's `gocc_fit()` is a product form of the same likelihood, equal to `goccu()` to 1e-10 at 8 samples (`goccu_check.R`), with no test of whether it recovers the truth.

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
- **Where the likelihood comes from:** `gocc_fit()` in the first-user repo's `fish-detection/scripts/goby_occupancy.R` and `nll_product()` in `goccu_check.R`, read at the first-user repo `9f3efd3`. The report on `goccu()`'s enumeration was closed as done on 2026-11-13 (`ecoverseR/unmarked` issue 67, named in `goccu_check.R`'s header); our likelihood does not wait on it.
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

Relates to #3, #8, #9, the first-user repo's issue 43

## The first run of each design (2026-11-18, 1,000 surveys, seed 20261115, before any logged run)

Run with peek's code at the working tree after `aa44897`, by `peek:::recovery_run("multiscale", <design>, reps = 1000, seed = 20261115)`.
The hard cases' test assertions are set from these.

| design | kind | psi bias | theta bias | p bias | lowest coverage | site state bias | sample state bias | fits flagged |
|---|---|---|---|---|---|---|---|---|
| `goby_like` | standard | +0.0014 | -0.0002 | +0.0009 | 0.947 | +0.0015 | +0.0000 | 0 |
| `balanced` | standard | +0.0024 | +0.0031 | -0.0034 | 0.949 | +0.0036 | +0.0024 | 0 |
| `theta_covariate` | standard | +0.0000 | -0.0022 to +0.0034 | +0.0012 | 0.944 | +0.0018 | +0.0009 | 0 |
| `long_weak` | standard | +0.0074 | +0.0008 | -0.0014 | 0.954 | +0.0155 (MCSE 0.0023) | +0.0004 | 0 |
| `stop_after_positive` | standard | +0.0036 | +0.0032 | +0.0042 | 0.949 | +0.0033 | +0.0026 | 0 |
| `one_sample` | hard | +0.0439 | -0.0561 | -0.0002 | 0.150 | +0.0657 | +0.0007 | 1.000 |
| `theta_high` | hard | +0.0009 | -0.0015 | +0.0003 | 0.605 | 0 | -0.0009 | 0.326 |
| `low_p` | hard | +0.0376 | +0.0549 | +0.0030 | 0.743 | +0.0663 | +0.0466 | 0.218 |

- `long_weak` is inside the state rule (0.02) by two Monte Carlo standard errors at this seed; its calibration is +0.0164 (0.0030). The review's probe put it at about +0.019. The logged run decides.
- `one_sample`: the product psi x theta is recovered (+0.0004, 0.0023); psi and theta come out equal, since the two starts agree and the likelihood is flat between them.
- The goodness-of-fit check at test size (40 surveys, 39 simulations, seed 61): rejects 0 where the model holds, 40 where p differs among samples, 2 where theta differs among sites, 40 under the stopping rule with the model true.

## The two starts (2026-11-18)

With peek's likelihood on the log scale and its analytic gradient, the start from the data almost never ends anywhere else: 0 of 400 `theta_high` surveys, 0 of 150 on each of five other weak or unscaled designs, 1 of 150 with an uncentred quadratic on x ~ N(10, 1) (ahead by 0.002). The reviewer's probe, with a numeric gradient, had it ahead in 29 of 1,000 `theta_high` surveys.

It matters where the search stops short from either start: with psi ~ x + I(x^2) and x ~ N(30, 1), of 120 surveys the data's start ended more than 0.001 ahead in 21 and the start of zeros in 25, by up to 0.24 and 0.35, each time with convergence code 0. So an uncentred polynomial can leave a fit short of the top of its likelihood with no check failing. The two-start rule keeps the better end; it does not find the top. To be filed as its own issue.

## Errors Encountered

| Error | Resolution |
|-------|------------|
| `unmarked::vcov(m)` on a `goccu()` fit fails with "length of 'dimnames' [1] not equal to array extent" after `m@nllFun()` has been called at other parameter values | Read the standard errors before probing the objective (the TMB rule in `code-check-r.md`) |
| `no applicable method for 'gof_statistic'` when a test calls `peek:::gof_statistic()` | The S3 methods were not registered: `devtools::document()` after adding `#' @export` to a method |
| Mutation rows `history-no-replicate`, `history-replicate-start` and `history-empty-type` no longer matched their source once after `replicate = TRUE` landed | Re-pointed each at a piece of source only its own branch has |
| An article chunk fails with `argument "parameter" is missing`, far from its cause | The article defines a helper `row()`, as `occupancy.Rmd` does, and it shadows `base::row()` for every later chunk. Call `base::row()` by name where the base function is meant. |
| `rmarkdown::render()` of an article after `pkgload::load_all()`, in this worktree, fails at `citation("peek")` | Render from an install of the branch in a scratch library (`R CMD INSTALL --library=<scratch>`, then `R_LIBS=<scratch>`), which is also what pkgdown reads and changes no user library. Whether a plain clone fails the same way was not measured. |
| `ggplot2::position_jitter()` on `geom_linerange()` errors for want of a `y` aesthetic | Offset the x position in the data by a fixed amount per group. It is also reproducible, which jitter is not. |

## Correction, 2026-11-18T19:45Z: the uncentred quadratic fits do fail checks

The paragraph under "The two starts" says those fits stopped "each time with convergence code 0" and "with no check failing". Neither was measured when it was written: the scan read each search's value and code from `optim()` alone and never ran the fit's checks. The fourth code-check round ran them, and it is false. Reproduced here on the same 120 surveys (seeds 1 to 120, 150 sites, 3 samples, 3 replicates, `psi ~ x + I(x^2)`, x ~ N(30, 1)): the kept fit fails a check in 120 of 120 (`hessian` 120, `standard_errors` 120, `optimiser` 17, `boundary_fitted` 6), and its convergence code is not 0 in 17. On 60 of those surveys, with `poly(x, 2)` or with x centred first, 6 fail a check; with x ~ N(10, 1), 5 of 60; with `psi ~ x` and x ~ N(30, 1), 0 of 60.

So the checks do their work on this design. What is left for #40 is narrower: a polynomial of a covariate far from zero costs a fit its standard errors, and nothing tells the reader that centring it is the remedy.

## The code for the hand measurements of the two starts

Run from the package root at the branch's `e87e84e` to `aa44897`, with `Rscript <file>`. The first scans six weak or unscaled settings, 150 surveys each; the second the quadratic at three centres, 120 surveys each.

```r
pkgload::load_all(quiet = TRUE)
try_one <- function(y, psi = ~1, theta = ~1, p = ~1, site = NULL, sample = NULL, replicate = NULL) {
  d <- peek:::multiscale_data(y, psi, theta, p, site, sample, replicate); lay <- peek:::multiscale_layout(d$y)
  run <- function(start) tryCatch(stats::optim(start, peek:::multiscale_nll, peek:::multiscale_gradient, d = d, layout = lay, method = "BFGS", control = list(maxit = 1000, reltol = 1e-12)), error = function(e) list(value = Inf, convergence = -1))
  a <- run(rep(0, length(unlist(d$index)))); b <- run(peek:::multiscale_start(d, lay))
  c(default = a$value, data = b$value, code_a = a$convergence, code_b = b$convergence)
}
scan <- function(label, make, n = 150) { wins <- 0; loses <- 0; first <- NA; codes <- 0
  for (seed in seq_len(n)) { set.seed(seed); r <- do.call(try_one, make())
    if (r[["data"]] < r[["default"]] - 1e-3) { wins <- wins + 1; if (is.na(first)) first <- seed }
    if (r[["default"]] < r[["data"]] - 1e-3) loses <- loses + 1
    codes <- codes + (r[["code_a"]] != 0) }
  cat(sprintf("%-28s data start wins %3d, default wins %3d of %d; default code != 0 in %d; first win at seed %s\n", label, wins, loses, n, codes, first)) }
scan("low_p", function() list(y = pk_sim_multiscale(40, 5, 3, psi = 0.5, theta = 0.6, p = 0.15)))
scan("very weak", function() list(y = pk_sim_multiscale(60, 12, 2, psi = 0.5, theta = 0.05, p = 0.3)))
scan("psi ~ x + x^2, x ~ N(10,1)", function() { x <- rnorm(150, 10, 1); list(y = pk_sim_multiscale(150, 3, 3, psi = plogis(1.5 * (x - 10)), theta = 0.6, p = 0.6), psi = ~ x + I(x^2), site = data.frame(x = x)) })
scan("theta ~ ml, ml ~ 1000", function() { ml <- matrix(runif(400, 500, 2000), 100, 4); list(y = pk_sim_multiscale(100, 4, 3, psi = 0.6, theta = plogis(-2 + 0.002 * ml), p = 0.6), theta = ~ml, sample = list(ml = ml)) })
scan("p ~ temp, temp ~ 300", function() { temp <- array(rnorm(1200, 300, 5), c(100, 4, 3)); list(y = pk_sim_multiscale(100, 4, 3, psi = 0.6, theta = 0.6, p = plogis(0.1 * (temp - 300))), p = ~temp, replicate = list(temp = temp)) })
scan("psi 0.95 theta 0.2 p 0.2", function() list(y = pk_sim_multiscale(60, 4, 2, psi = 0.95, theta = 0.2, p = 0.2)))
```

```r
pkgload::load_all(quiet = TRUE)
for (centre in c(10, 30, 100)) { gaps <- numeric()
  for (seed in 1:120) { set.seed(seed); x <- rnorm(150, centre, 1); y <- pk_sim_multiscale(150, 3, 3, psi = plogis(1.5 * (x - centre)), theta = 0.6, p = 0.6)
    d <- peek:::multiscale_data(y, ~ x + I(x^2), ~1, ~1, data.frame(x = x), NULL, NULL); lay <- peek:::multiscale_layout(d$y)
    run <- function(start) tryCatch(stats::optim(start, peek:::multiscale_nll, peek:::multiscale_gradient, d = d, layout = lay, method = "BFGS", control = list(maxit = 1000, reltol = 1e-12))$value, error = function(e) NA)
    gaps[seed] <- run(rep(0, 5)) - run(peek:::multiscale_start(d, lay)) }
  cat("centre", centre, ": data ahead by >1e-3 in", sum(gaps > 1e-3, na.rm = TRUE), "; by >0.1 in", sum(gaps > 0.1, na.rm = TRUE), "; default ahead >1e-3 in", sum(gaps < -1e-3, na.rm = TRUE), "; NA", sum(is.na(gaps)), "; largest", round(max(gaps, na.rm = TRUE), 3), "at seed", which.max(gaps), "; most negative", round(min(gaps, na.rm = TRUE), 3), "\n") }
```

And the 400 `theta_high` surveys, with the same two searches (`planning` scratch script `measure2.R`, its last block):

```r
found <- 0
for (seed in 1:400) { set.seed(seed); y <- pk_sim_multiscale(40, 5, 3, psi = 0.5, theta = 0.97, p = 0.6)
  d <- peek:::multiscale_data(y, ~1, ~1, ~1, NULL, NULL, NULL); lay <- peek:::multiscale_layout(d$y)
  run <- function(start) stats::optim(start, peek:::multiscale_nll, peek:::multiscale_gradient, d = d, layout = lay,
                                      method = "BFGS", control = list(maxit = 1000, reltol = 1e-12))
  a <- run(rep(0, 3)); b <- run(peek:::multiscale_start(d, lay))
  if (b$value < a$value - 1e-3) found <- found + 1 }
found # 0
```

## How long each long run took (2026-11-18, this branch)

For planning the next model's runs. Each is read from the run's own log or `date -u`.

- `devtools::check()`: 10 minutes 24 seconds on the final tree.
- Occupancy's logged run: 17 minutes (17:49:22Z to 18:06:18Z). Each multi-scale logged run: about 23 minutes.
- `tests/testthat/test-recovery-multiscale.R` alone: about 323 seconds.
- The mutation table, 323 rows: 187 minutes. The 96 rows run by id at `e87e84e`: 16:36Z to 18:18Z.
- The pull request's CI on `dfcf5d6`: R CMD check and pkgdown both passed, 22 minutes after the push.

