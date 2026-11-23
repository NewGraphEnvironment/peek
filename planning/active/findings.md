# Findings — Richness and coverage that show they recover the truth (#14)

## Issue context

**If we do it:** the number of species at a set of sites, and how complete the sample is, come from a wrapped estimator tested on communities of known size, and flagged where it is only a lower bound. **If we never do:** richness rests on a package with 2 test files (`research/dependencies.md`).

## Problem

peeking calls `iNEXT::iNEXT()` on incidence frequencies (`wi_models.R`). Nothing shows what it returns on a community like ours when many species are rare.

## Proposed Solution

Wrap iNEXT's incidence estimators, and let the simulation be the test it does not carry.

## What the review of the pattern means here

From #18's read of the pattern against *Statistical Rethinking* and *Bayesian Data Analysis* (`research/bayesian_alignment.md`, "What this means for each model"; the names in backticks are that file's rows). Read it before this issue's plan.

Like #13 it has no likelihood, so the same parts of the fit are empty, and its interval is the wrapped package's (`aic`, `gof_refit`). It wraps estimators, not a model of the species. The nearest thing the books offer is to treat the species' detection probabilities as draws from one distribution, the pooling of `no_pooling`'s pages; those pages pool units that were observed, and counting species never seen is outside both books (#8). That is a difference for its gate to choose and its article to state. An estimator that is a lower bound may not meet a two-sided coverage bar (`bar_coverage`); the issue plans to measure it, and its gate should say what the bar is for a bound before any result exists. Its truth can be the species at these sites or in a wider pool, and the gate should say which (`estimand_parameter`).

## Plan

- [ ] `pk_sim_richness()`: a species x units incidence matrix from a known number of species and known per-species detection, with true sample coverage.
- [ ] `pk_fit_richness(y)`: wraps iNEXT's incidence estimators; observed and estimated richness and sample coverage, with intervals.
- [ ] Diagnostics: a sample check on coverage and on the species seen once and twice.
- [ ] Recovery. Standard: 30 species over 60 and 150 units, detection spread as in our camera sets. Hard: many rare species (a lower bound: bias at or below zero, low coverage flagged), 15 units.
- [ ] If iNEXT misses the bar on a standard design: the numbers and the choice (our own estimator, a narrower stated range, or reported as a bound) go to the owner.
- [ ] Mutation rows, the logged run, the research section, the article.

## To settle at this issue's gate

- **Which iNEXT function is wrapped:** `iNEXT::iNEXT()` bootstraps on every call, which 1,000 live fits cannot afford; a closed-form estimator with an analytic interval is the alternative.
- **Detection spread in the standard designs:** taken from the species lists of peeking's camera sets, as numbers, with the rule for which designs are standard written before any result.

## Decisions

Settled at #3's plan gate (owner, 2026-11-15), and not re-asked here:

1. **Tables made from a fit live on the fit.** Every fit carries a tidy `estimates` table and a tidy `diagnostics` table, and `predict()` returns a tidy table. No eighth stem.
2. **Fits take plain arrays, and simulations return them.** Sites x visits matrix (occupancy), sites x samples x replicates array (multi-scale), sites x passes counts (removal), detection times in radians (overlap), species x units incidence (richness). #2 built `pk_history_build()` for the occupancy matrix only (owner, 2026-11-16): this issue adds the species x units incidence matrix to it (`research/records.md`). The camera reader is #25.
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




## Measured before the plan (2026-11-23 UTC, M1 Max, R 4.5.2, iNEXT 3.0.2)

One test survey: 30 species, 60 units, detection probabilities drawn from Beta(0.6, 3) with
`set.seed(1)`; 26 species observed, 304 incidences, 3 species seen once and 2 seen twice.

| call | returns | time |
|---|---|---|
| `ChaoRichness(f, "incidence_freq")` | 28.212, s.e. 3.345, 26.261 to 44.76 | 45 µs |
| `DataInfo(f, "incidence_freq")` | sample coverage 0.9903, the counts seen 1 to 10 times | 85 µs |
| `iNEXT(f, q = 0, knots = 40, nboot = 50)` | richness 28.2125, s.e. 5.016, 18.38 to 38.04 | 0.85 s |
| `iNEXT(f, q = 0, size = T, nboot = 50)` | coverage 0.9903, 0.9803 to 1; "observed" 26, 23.31 to 28.69 | 0.12 s |
| the same at `nboot = 200` | coverage 0.9903, 0.9803 to 1 | 0.27 s |
| `estimateD(f, base = "size", level = T, nboot = 50)` | coverage 0.9903 with no interval | 0.025 s |

The true sample coverage of that draw (the detected species' share of the summed detection
probabilities) was 0.9877.

`ChaoRichness()` read in source: three branches (species seen once and twice; seen once and
none twice; none seen once), a log-normal interval on the species not seen in the first two,
and `round(, 3)` on everything but the observed count. `Chat.Sam` is the coverage estimate:
`1 - Q1 / U * A`, with `A` built from the estimated count of unseen species.

iNEXT 3.0.2 is installed on both Macs; vegan too (2.7.6 here, 2.7.2 on the M4 Max); SpadeR on
neither.

**The two camera sets**, from peeking's saved model outputs on the M4 Max (numbers only,
decision 18):

| | units | incidences | observed | seen once, twice | sample coverage | iNEXT's estimate |
|---|---|---|---|---|---|---|
| set A | 565 | 1,324 | 30 | 6, 3 | 0.9955 | 36.0 (30 to 54.8) |
| set B | not read (the table's first row was cut off) | | 62 | | | 95.3 (62 to 140.3) |

Set A by elevation band: 227, 67 and 51 units with 23, 19 and 9 species observed and coverage
0.989, 0.927 and 0.901. Set B by band: 492, 315 and 446 units with 40, 36 and 42 species,
12 to 13 seen once and 4 to 6 twice, coverage about 0.99. Both sets' units are site-years or
site-seasons: the same places more than once.

## Draft of the split issue (decision 8), as approved at the gate

````markdown
**Title:** The species by units matrix from records, for richness

**If we do it:** the matrix `pk_fit_richness()` takes comes from the detection-record table
by one tested step, with what a unit is stated. **If we never do:** every user builds it by
hand, and two surveys' richness can differ by what each called a unit.

## Problem

`pk_history_build()` builds one taxon's history. Richness needs every taxon at once: a row
per species and a column per unit, 1 where the unit detected it. #14 builds the estimator on
a matrix already in that shape and leaves this step out (owner, 2026-11-23, #14's gate).

## Proposed Solution

A function of the `history` family that returns the species x units matrix of 0 and 1 from
the table.

## To settle at this issue's gate

- **Its name**, and whether it is a mode of `pk_history_build()` or a function of its own.
- **What a unit is:** a site, a visit, or a period of days, as `visit` already chooses for one
  taxon; and what repeat visits to one site mean for an estimator that takes units as
  independent (#14's `repeat_visits` design measures it).
- **What an unknown cell does:** a unit that could not assess a taxon has an `NA` row, and
  the estimator takes none. Dropped units, dropped taxa or a refusal, each counted.
- **Which taxa are rows:** ranks above species, and codes that name a group.

## Decisions

Settled, and not re-asked here:

1. **Split from #14** (owner, 2026-11-23): #14 is the estimator; this is the step from records
   to the matrix it takes.
2. **The matrix is plain:** integer, species x units, 0 and 1, the shape
   `pk_fit_richness(y)` takes (#14, decisions 2 and 10).
3. **`pk_records_check()` runs first**, as in every function after the read.
4. **Public text rules** of #14's decision 5 apply: simulated or published data only.

## Plan

- [ ] Tests, red first: a small table worked by hand; a taxon in no unit; a unit with no
      detection is a column of zeros; an unknown cell, by the gate's choice; the three
      meanings of a unit.
- [ ] The function, with a runnable example on a simulated survey written out as records.
- [ ] `research/records.md`, `NEWS.md`, and the richness article's one sentence on where its
      matrix comes from.

Relates to #14, #9, #25

````
