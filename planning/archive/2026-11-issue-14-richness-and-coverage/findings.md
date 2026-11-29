# Findings — Richness and coverage that show they recover the truth (#14)

## Issue context

**If we do it:** the number of species at a set of sites, and how complete the sample is, come from a wrapped estimator tested on communities of known size, and flagged where it is only a lower bound. **If we never do:** richness rests on a package with 2 test files (`research/dependencies.md`).

## Problem

The first-user repo calls `iNEXT::iNEXT()` on incidence frequencies (`wi_models.R`). Nothing shows what it returns on a community like ours when many species are rare.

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
- **Detection spread in the standard designs:** taken from the species lists of the first-user repo's camera sets, as numbers, with the rule for which designs are standard written before any result.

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

**The two camera sets**, from the first-user repo's saved model outputs on the M4 Max (numbers only,
decision 18):

| | units | incidences | observed | seen once, twice | sample coverage | iNEXT's estimate |
|---|---|---|---|---|---|---|
| set A | 565 | 1,324 | 30 | 6, 3 | 0.9955 | 36.0 (30 to 54.8) |
| set B | 1,255 | 3,519 | 62 | 20, 6 | not read | 95.3 (62 to 140.3) |

Set A by elevation band: 227, 67 and 51 units with 23, 19 and 9 species observed and coverage
0.989, 0.927 and 0.901. Set B by band: 492, 315 and 446 units with 40, 36 and 42 species,
12 to 13 seen once and 4 to 6 twice, coverage about 0.99. Both sets' units are site-years or
site-seasons: the same places more than once.

## The papers (Phase 1, read 2026-11-23)

Each DOI resolved at doi.org to the paper named. Five are in the group library and were read
from its full text; the sixth is not, and its publisher's page refuses an automated read.

| paper | DOI | read |
|---|---|---|
| Chao (1987), Biometrics 43, 783-791 | 10.2307/2531532 | in full |
| Colwell et al. (2012), J. Plant Ecology 5, 3-21 | 10.1093/jpe/rtr044 | the incidence sections |
| Chao et al. (2014), Ecological Monographs 84, 45-67 | 10.1890/13-0133.1 | the incidence sections; appendices G and H are not in the library |
| Chao and Jost (2012), Ecology 93, 2533-2547 | 10.1890/11-1952.1 | the coverage estimator (abundance data) |
| Hsieh, Ma and Chao (2016), Methods Ecol. Evol. 7, 1451-1456 | 10.1111/2041-210X.12613 | what each function is said to return |
| Chao et al. (2009), Ecology 90, 1125-1133 | 10.1890/07-2147.1 | **not read**: nothing is taken from it |

What they say:

- **The estimator** (Chao 1987, eq. 8): species observed plus `f1^2 / (2 f2)`, with `f1` and `f2`
  the species caught once and twice. The paper derives it as "a lower bound of the population
  size", by Jensen's inequality, for capture probabilities that differ among individuals and
  occasions that are independent. It "relies on the condition that t is large and the p are
  small"; it recommends at least 5 samples; "if (f3, f4, ...) carry nonnegligible information,
  our estimator can be regarded only as a lower bound"; and where the average capture
  probability is large "the present method will fail to work".
- **Its interval** (Chao 1987, eq. 12, credited to Burnham): the count of species not seen is
  taken as log-normal, so the interval starts above the species observed. In the paper's own
  simulations (100 trials each, 5 to 10 occasions, mean capture probability 0.05 or 0.1) that
  interval covered 73 to 99%, lowest where capture probabilities were most spread and the
  occasions most, and the estimate ran low as occasions grew. So coverage under 90% on a
  spread like the camera set's would repeat the paper, not contradict it.
- **The form for sampling units** (Colwell et al. 2012, eq. 21 and 22): the same with a factor
  `(T - 1) / T` for `T` units, and `Q1 (Q1 - 1) / 2` in place of `Q1^2 / (2 Q2)` where no
  species was seen twice. They call it "a minimum estimator of asymptotic species richness"
  and say that with many rare species another estimator (ICE) "is often a more appropriate"
  one. Their model is the Bernoulli product model: each species has one probability of being
  detected in "any randomly selected sampling unit", and cells are independent. Repeat visits
  to one site are not randomly selected units.
- **Sample coverage for sampling units** (Chao et al. 2014, table 2's note):
  `1 - (Q1 / U) * [(T - 1) Q1] / [(T - 1) Q1 + 2 Q2]`, with `U` the incidences. Its intervals
  are by a bootstrap (appendix G, not read). Richness extrapolated past double the units is
  called unreliable "because our asymptotic estimator ... is a lower bound only".
- **No floor is published** in the five read: none on sample coverage, none on the species
  seen once or twice. By decision 14 the floors are ours: coverage of at least 0.9, and at
  least one species seen twice.

## iNEXT 3.0.2, read in source (Phase 1)

- `ChaoRichness()`: Colwell et al.'s eq. 21 where `Q1 > 0` and `Q2 > 0`; eq. 22 where
  `Q1 > 1` and `Q2 = 0`; the species observed otherwise. The variance carries the `(T - 1) / T`
  factor through Chao (1987)'s; the interval is Chao (1987)'s eq. 12. With no species seen once
  it uses another variance and a normal interval kept at or above the observed count, which
  none of the papers read gives. Everything but the observed count is rounded to 3 decimals.
- `DataInfo()`: `T`, `U`, the species observed, the coverage above rounded to 4 decimals, and
  the counts of species seen 1 to 10 times.
- `iNEXT()` (through `iNEXT.Sam()`): at `size = T` it returns the coverage unrounded, with
  `SC.LCL` and `SC.UCL` as the estimate plus or minus `qnorm` times the standard deviation of
  the coverage over `nboot` bootstrap communities, cut at 0 and 1. It returns no standard
  error, so a fit reads it back from the lower end. A bootstrap community
  (`EstiBootComm.Sam()`) is the observed species with their shares shrunk, plus
  `ceiling(Q0)` unseen species sharing the estimated missing coverage; each species' count is
  a binomial draw over the `T` units.
- So decision 9 is kept with one change of source: the coverage estimate, its standard error
  and its interval all come from the one `iNEXT()` call (unrounded), and `DataInfo()` gives
  the counts.

## The camera spread, and the designs' facts (Phase 1, before any fit)

The 30 shares, by the rule in `task_plan.md` (set A, 565 units, sorted, 3 decimals):

    0.504 0.308 0.281 0.280 0.271 0.267 0.083 0.074 0.071 0.062
    0.028 0.019 0.012 0.012 0.009 0.007 0.007 0.007 0.007 0.005
    0.005 0.004 0.004 0.004 0.002 0.002 0.002 0.002 0.002 0.002

They sum to 2.343: a unit detects 2.3 species on average. From each design's facts, by
arithmetic and with no survey drawn:

| design | units | expected coverage | species expected observed | expected at the sampled sites | of |
|---|---|---|---|---|---|
| `sixty` | 60 | 0.9671 | 16.12 | 29.50 | 30 |
| `one_fifty` | 150 | 0.9839 | 20.92 | 29.99 | 30 |
| `few_units` | 15 | 0.9056 | 10.61 | 23.32 | 30 |
| `many_rare` | 60 | 0.9827 | 12.21 | 28.72 | 30 |
| `repeat_visits` | 150 | 0.9758 | 19.05 | 23.32 | 30 |
| `even` | 60 | 0.8392 | 25.18 | 30.00 | 30 |

**`many_rare` is inside the rule**, which the plan did not expect: its coverage is high because
ten common species carry nearly every incidence, whatever the twenty rare ones do. The rule is
followed: it is a standard design, held to the bar, and its "low coverage flagged" in the
plan's table was wrong.

## The prototype (Phase 1, 2026-11-23): the standard designs miss the bound's bar

Plain R and iNEXT 3.0.2, no package code: 1,000 surveys a design, `set.seed(20261123)` before
each design, on the M1 Max. `ChaoRichness()` for richness and its 95% interval; the coverage
estimate from iNEXT's formula; the truth is 30 species in every design. A fit takes 0.09 ms
without coverage's bootstrap.

| design | by the rule | observed | at the sites | estimate | bias (in Monte Carlo errors) | interval holds 30 | upper end below 30 |
|---|---|---|---|---|---|---|---|
| `sixty` | standard | 16.03 | 29.52 | 24.49 | -5.51 (-18.3) | 0.848 | 0.149 |
| `one_fifty` | standard | 20.82 | 29.99 | 30.03 | +0.03 (+0.1) | 0.896 | 0.088 |
| `many_rare` | standard | 12.23 | 28.73 | 15.13 | -14.87 (-93.9) | 0.489 | 0.511 |
| `few_units` | hard | 10.65 | 23.28 | 15.65 | -14.35 (-71.8) | 0.574 | 0.426 |
| `repeat_visits` | hard | 19.06 | 23.29 | 24.48 | -5.52 (-26.2) | 0.788 | 0.210 |
| `even` | hard | 25.28 | 30.00 | 31.70 | +1.70 (+9.0) | 0.875 | 0.016 |

- **Decision 7's bar is missed on all three standard designs**, by its coverage half: 0.848,
  0.896 and 0.489 against 0.90. `one_fifty` is 0.4 of a Monte Carlo error under the line,
  which settles nothing at 1,000 surveys. The other half holds: no standard design's mean is
  above the truth, though `one_fifty`'s is only 1.9 Monte Carlo errors inside that line.
- **The estimate is not always a lower bound.** With equal detection (`even`) it averages 1.7
  species above the truth, 9 Monte Carlo errors: the ratio it is built on runs high where few
  species are seen twice.
- **Its spread is wide:** a standard deviation of 9.5 species on a truth of 30 at 60 and at
  150 units; the median interval is 36 to 39 species wide.
- **No check sees a miss.** Estimated sample coverage is under the 0.9 floor in none of the
  3,000 standard surveys (it averages 0.968, 0.984 and 0.984), while `many_rare` finds half
  the community. Coverage counts detections, and the rare species have almost none to count.
  The other row, a species seen twice, fails in 16%, 5% and 53% of surveys.
- **Sample coverage itself is close:** its estimate averages within 0.0011 of each survey's
  true coverage on the three standard designs. With repeat visits it runs 0.013 high, and with
  equal detection 0.011 low.
- **Against the species at the sampled sites:** with one visit a site, nearly all 30 are at
  the sites (29.5 at 60 units), so the two counts differ little. With 15 sites visited 10
  times, 23.3 are at the sites and the estimate averages 24.5, above that count in 44% of
  surveys.

Output: the session's scratch directory, `prototype_plain.txt`; the script is `prototype.R`
there, and is not kept in the repo.

## The prototype, continued: coverage's interval, and more units (2026-11-23)

All plain R and iNEXT, exploratory, each with its own seed (20261123 to 20261126), so none is
the run a rule would be read on.

**Sample coverage's interval** (`iNEXT()`, 50 resamples, 1,000 surveys a design, two runs):

| design | holds the survey's own coverage | holds the coverage expected of such a survey |
|---|---|---|
| `sixty` | 0.776, 0.774 | 0.885 |
| `one_fifty` | 0.737, 0.750 | 0.930 |
| `many_rare` | 0.756, 0.739 | 0.789 |

The interval is the estimate plus or minus a multiple of the estimate's own spread (0.014 at
60 units). A survey's own coverage moves too (0.010), and the estimate less it spreads 0.020:
the interval is built for a fixed number and is too narrow for the survey's own. The estimate
itself averages within 0.001 of the truth either way. A fit with the bootstrap takes 0.08 to
0.19 s.

**The camera spread at more units** (2,000 surveys each, richness only; the truth is 30):

| units | observed | estimate | off by | iNEXT's interval holds 30 | from the observed count to iNEXT's upper end |
|---|---|---|---|---|---|
| 60 | 16.2 | 25.2 | -16.2% | 0.865 | 0.869 |
| 100 | 18.7 | 28.9 | -3.6% | 0.893 | 0.904 |
| 150 | 21.0 | 30.5 | +1.7% | 0.897 | 0.924 |
| 250 | 23.8 | 30.6 | +2.0% | 0.916 | 0.947 |
| 400 | 26.1 | 31.0 | +3.5% | 0.891 | 0.951 |
| 565 | 27.6 | 31.0 | +3.4% | 0.832 | 0.948 |
| 1,000 | 29.1 | 30.7 | +2.4% | 0.605 | 0.966 |
| 2,000 | 29.9 | 30.1 | +0.2% | 0.760 | 0.966 |

- **iNEXT's interval gets worse with more units.** It starts above the species observed, so
  once a survey has found every species and one is still seen in a single unit, the interval
  cannot hold the truth. No number of units holds 90% with room: the best is 0.916 at 250.
- **The estimate is not a lower bound from about 150 units**: it runs 2 to 4% high (up to 11
  Monte Carlo errors above the truth). Decision 7's "not above the truth" fails there.
- **An interval from the species observed to iNEXT's upper end** holds the truth in 0.92 to
  0.97 from 150 units, with the mean within 5% of the truth: decision 4's own bar, on these
  exploratory runs.
- Other spreads: `many_rare` is 50% low at 60 units (interval 0.51 either way), 9.5% high at
  250 and 4.8% high at 1,000; equal detection at 3% is 4.0% high at 60 units and 1.5% at 150,
  where iNEXT's interval holds the truth in 0.436 and the other in 0.999; `few_units` is 48%
  low (0.586); `repeat_visits` is 18% low (0.774).

Output: `prototype2.txt` to `prototype4.txt` in the session's scratch directory.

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
