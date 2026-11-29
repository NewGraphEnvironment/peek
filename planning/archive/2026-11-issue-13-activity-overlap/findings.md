# Findings — Activity overlap that shows it recovers the truth (#13)

## Issue context

**If we do it:** how much two species' daily activity overlaps comes from an estimator shown to recover a known overlap, with an interval that covers it, at the detection counts our cameras give. **If we never do:** overlap stays on two packages, one unmaintained and one last published in January 2024 (`research/dependencies.md`).

## Problem

The first-user repo uses `overlap::overlapEst()` and `activity::fitact()` (`wi_models.R`). The estimator is a kernel density on a circle and an integral, small enough to hold and test ourselves, and nothing shows it recovers a known overlap at 25 to 200 detections.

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

## The reading (Phase 1, 2026-11-22)

Ridout and Linkie (2009), doi:10.1198/jabes.2009.08038, read in full from the Zotero copy
(`2S2RHACK`). What it says, against what the plan assumed:

- **The estimators.** Δ̂1 is the integral of the lower of the two kernel densities, by the
  trapezoidal rule on 512 equally spaced points (Δ̂2 equals it on a circle). Δ̂4 is the mean
  over each species' detections of the smaller of 1 and the other density over its own, the two
  means averaged. Δ̂5 is not used.
- **The density** is a von Mises kernel with concentration ν = c × [3 n κ̂² I₂(2κ̂) /
  (4 π^½ I₀(κ̂)²)]^(2/5) (Taylor 2008, doi:10.1016/j.csda.2007.11.003, through the paper's
  eq. 6), where κ̂ is the largest of κ̂₁, κ̂₂, κ̂₃ and κ̂ₖ solves Iₖ(κ)/I₀(κ) = the length of
  the kth trigonometric moment. c = 1.25 for Δ̂1 and c = 1 for Δ̂4, chosen for root mean squared
  error over 66 pairs of patterns at 25, 50, 100 and 200 detections each, 100 simulations a
  cell. "For Δ̂1 and Δ̂4, the optimal choice of c increases with sample size."
- **The small and large rule has no number.** "it was generally best to use Δ̂1 for small
  sample sizes and Δ̂4 for large sample sizes". The 50 is the overlap package's help page
  ("Dhat4 is best when the smallest sample has at least 50 observations"), which names no
  simulation. Decision 9 took the rule to be the paper's; it is before the owner.
- **The bootstrap** in the paper gives standard errors, from 200 resamples. It gives no
  interval.
- **True overlaps simulated** ran from 0.015 to 0.862. A truth of 1 is outside what the paper
  measured.
- **No minimum number of detections** is stated. Rowcliffe et al. (2014,
  doi:10.1111/2041-210X.12278, Zotero `SW86JDTM`) is about activity level, not overlap: its
  coefficient of variation fell to about 10% by 100 records. The library holds no other paper
  on activity sample size. So decision 13's fallback (ours) applies unless the owner says
  otherwise.
- Taylor (2008) and Best and Fisher (1979, doi:10.2307/2346732) are cited through their
  restatements and their DOIs were resolved; neither is in the library and neither was read.

## The prototype (Phase 1, 2026-11-22, scratchpad `proto/`, the M1 Max)

**Against the oracles**, on 100 detections each: the density equals `activity::fitact()`'s at
its own bandwidth to 4e-16 and `overlap::densityFit()`'s to 2e-16; the bandwidth equals
`overlap::getBandWidth()` and `activity::bwcalc()` to 5e-5 (their root-finders stop sooner);
Δ̂1 equals `overlapEst(type = "Dhat1")` to 2e-7 on a grid of 513 and to 4e-5 on its default
128; Δ̂4 differs from `overlapEst(type = "Dhat4")` by 1.5e-4 where the detections number more
than 140, because the package then reads the density off its grid by interpolation.
`besselI(x, nu, expon.scaled = TRUE)` returns 0 past about 1.5e5, so a concentration there
has no density.

**The density as a trigonometric series.** f(x) = (1 + 2 Σₖ Aₖ(ν)(cₖ cos kx + sₖ sin kx)) / 2π,
with Aₖ = Iₖ/I₀ and cₖ, sₖ the sample's moments, equals the kernel sum to 1e-15 with the terms
below 1e-12 left out. A resample is then a vector of weights on the detections, and its
moments are one matrix product: a fit with 200 resamples takes about 0.1 s at 25, 100 and 200
detections each, against 0.27 and 0.64 s for the kernel sum. In the prototype a resample
whose bandwidth needed more terms than were laid out was done by the kernel sum (19,237 of
400,000 at 25 detections); the package lays the terms out for the resample.

**The designs.** `night_dusk_100` as first written (b's peaks at 06:00 and 18:00) has a true
overlap of 0.398, outside the rule. b's peaks moved to 05:00 and 19:00, before any fit: 0.5155.
`sharp_peaks` then has 0.2205.

**Recovery, 1,000 surveys a design, 200 resamples** (seed 1300 + the design's place + the
resamples), Δ̂4 with c = 1 unless said:

| design | truth | mean | bias (MCSE) | percentile | basic | moved percentile |
|---|---|---|---|---|---|---|
| `night_dusk_100` | 0.5155 | 0.5404 | +0.0249 (0.0018) | 0.949 | 0.831 | 0.908 |
| `night_dusk_100`, 999 resamples | 0.5155 | 0.5418 | +0.0264 (0.0017) | 0.953 | 0.855 | 0.930 |
| `shifted_200` | 0.6900 | 0.7007 | +0.0107 (0.0013) | 0.951 | 0.875 | 0.933 |
| `unequal` | 0.5155 | 0.5434 | +0.0279 (0.0016) | 0.931 | 0.812 | 0.891 |
| `few` (Δ̂1, c = 1.25) | 0.5155 | 0.5356 | +0.0201 (0.0031) | 0.916 | 0.776 | 0.912 |
| `sharp_peaks` | 0.2205 | 0.2429 | +0.0224 (0.0011) | 0.934 | 0.855 | 0.903 |
| `identical` | 1 | 0.8972 | −0.1028 (0.0011) | 0.000 | 0.000 | 0.000 |

- **The interval, by decision 10's rule: the percentile interval.** Its lowest coverage over
  the three standard designs is 0.931; the moved percentile's is 0.891 and the basic
  interval's 0.812. The plain bootstrap's own bias has the other sign from the estimator's
  (−0.018 where the estimator is +0.025 high), which is why the two intervals that subtract
  it cover less.
- **The mean misses 0.02 on `night_dusk_100` and `unequal`.** By decision 10 the numbers go to
  the owner.
- **A truth of 1:** the estimates average 0.897, and no interval of any kind covers 1.

**The bias by smoothing and sample size** (1,000 surveys a cell, point estimates only, seed
77 + n and 900 + n; Δ̂4; MCSE 0.0008 to 0.0025):

| pair | truth | n | c = 1 | c = 1.25 | c = 1.5 | c = 2 |
|---|---|---|---|---|---|---|
| one peak × two peaks (`night` × `dusk`) | 0.515 | 50 | +0.023 | +0.011 | +0.002 | −0.011 |
| | | 100 | +0.027 | +0.017 | +0.010 | +0.001 |
| | | 200 | +0.024 | +0.017 | +0.012 | +0.005 |
| | | 400 | +0.021 | +0.015 | +0.012 | +0.007 |
| one peak × the same 4 h later, κ 2 | 0.516 | 100 | +0.023 | +0.016 | +0.011 | +0.003 |
| | | 200 | +0.018 | +0.012 | +0.008 | +0.002 |
| one peak × the same 3 h later, κ 1.5 | 0.690 | 100 | +0.010 | +0.003 | −0.002 | −0.010 |
| | | 200 | +0.012 | +0.006 | +0.003 | −0.003 |
| midnight × noon, κ 2 | 0.150 | 100 | +0.004 | +0.001 | −0.001 | −0.004 |
| two peaks × two uneven peaks | 0.878 | 100 | −0.051 | −0.060 | −0.067 | −0.079 |
| | | 200 | −0.026 | −0.032 | −0.037 | −0.045 |

Ten more pairs between 0.45 and 0.79 at c = 1 and c = 1.5 (`op_100.txt`, `op_200.txt`):
at c = 1 the bias runs from −0.014 to +0.025 at 100 detections and from −0.001 to +0.023 at
200; at c = 1.5, from −0.029 to +0.013 at 100 and from −0.012 to +0.013 at 200. So with the
paper's c the estimate runs high in the middle of the range, by more than 0.02 for some
pairs at every size tried, and low above about 0.8; with less smoothing every pair measured
between 0.45 and 0.79 is within 0.014 at 200 detections, and the high end is lower still.

**Small against large:** at 25 detections each Δ̂1 has the smaller root mean squared error
(0.099 and 0.101 against 0.104 and 0.106); at 50 the two are level (0.0810 and 0.0807; 0.0734
and 0.0758); at 75 and 100 Δ̂4 is level or better on one pair and Δ̂1 on the other, within
0.002.

**A smoothed bootstrap to correct the bias** (400 surveys, 100 resamples, seed 5): the
resamples' bias has the estimator's sign (+0.043 where the estimator is +0.031 high), but
the corrected estimate over-corrects (−0.011 at 100, −0.016 at 200 on `night` × `dusk`), its
spread is 12 to 35% wider, and its basic interval covers 0.84 to 0.91. Not better; not pursued.

## The smoothing run, the designs' first run and the interval (2026-11-22)

**The smoothing run** (`data-raw/logs/overlap_smoothing/20261122_i13_*`, commit `061330f`, the M1 Max,
12 minutes): 25 of the 45 pairs have a true overlap from 0.4 to 0.8. The worst pair in range,
by detections of each species and c:

| detections | c = 1 | c = 1.25 | c = 1.5 | c = 2 |
|---|---|---|---|---|
| 100 | 0.0292 | 0.0365 | 0.0423 | 0.0515 |
| 200 | 0.0253 | 0.0229 | 0.0270 | 0.0334 |
| 400 | 0.0206 | 0.0155 | 0.0131 | 0.0174 |

At 100 and 200 the worst pair is `dusk_even` × `dusk_wide` (0.794, two peaks each), low at
every c but the paper's at 200, where `night_2` × `dusk_uneven` (0.477) is 0.0253 high. The
rule's choice: c = 1.5 and a floor of 400 (7.8 MCSE inside). With the range cut at 0.75, c = 1.5
is inside at 200 (worst 0.0158); not taken (decision 19).

**The designs' first run** (1,000 surveys, seed 20261123, 200 resamples, c = 1.5; scratchpad
`first_*.txt`, `iv_*.txt`):

| design | truth | bias (MCSE) | percentile | basic | moved |
|---|---|---|---|---|---|
| `one_two_peaks` | 0.5155 | +0.0116 (0.0009) | 0.936 | 0.892 | 0.917 |
| `shifted` | 0.6494 | +0.0066 (0.0010) | 0.935 | 0.892 | 0.928 |
| `unequal` | 0.4769 | +0.0106 (0.0008) | 0.932 | 0.897 | 0.923 |
| `high_end` | 0.7941 | −0.0143 (0.0009) | 0.814 | 0.924 | 0.921 |
| `few` | 0.5155 | +0.0189 (0.0031) | 0.924 | 0.796 | 0.916 |
| `hundred` | 0.7941 | −0.0414 (0.0016) | 0.649 | 0.881 | 0.872 |
| `two_hundred` | 0.7941 | −0.0248 (0.0012) | 0.762 | 0.896 | 0.901 |
| `sharp_peaks` | 0.2205 | +0.0085 (0.0006) | 0.936 | 0.899 | 0.914 |
| `identical` | 1 | −0.0663 (0.0006) | 0.000 | 0.661 | 0.006 |

The resamples' own bias is negative on every design (−0.003 to −0.055): a resample repeats
detections, so its two densities are rougher and overlap less. Where the estimator itself
runs low (the top of the range) the percentile interval is low twice over, and the move puts
it back; where the estimator runs high the move costs one to two points of coverage. By
decision 10's rule the moved percentile is kept (decision 20). A logit-scale version of it
covered no better (0.899 at `high_end`) and is not a candidate.

**The live test file** takes 712 s on the M1 Max. A fit of 200 resamples takes 0.04 to 0.11 s: the
matrix products are about a quarter of it, the Bessel functions a fifth.

**The logged-run script's branch for a model with no goodness-of-fit check, shown both ways by
hand** in a throwaway clone at `391d72a`, with the refusal after a missed bar switched off in a
copy so the branch after it is reached at 30 surveys: with `overlap` named in
`recovery_no_gof` it prints "the model has no goodness-of-fit check", writes overlap's rows to
`recovery.csv`, `recovery_designs.csv` and `recovery_flags.csv`, none to `recovery_gof.csv`,
and a bundle whose `gof`, `gof_scenarios` and fingerprint statistic are `NULL`; with nothing
named it stops at "object 'recovery_gof_overlap' not found" and writes nothing. The same clone
at 200 surveys of the logged run's seed was refused, as it should be: `unequal` covered 0.890
and `high_end` 0.885, each within one Monte Carlo error (0.022) of what 1,000 surveys of
another seed gave.

## Errors Encountered

| Error | Resolution |
|-------|------------|
| `besselI(1e6, 0, expon.scaled = TRUE)` is 0, so a density at that concentration is `NaN` and an `if` on it stops | The simulator refuses a pattern whose density does not sum to 1 on the grid |
| The series form was slower than the kernel sum (2.3 s a fit) | Subsetting the rows of the cosine matrix copies it each resample: lay the coefficients out at full length and multiply the whole matrix |
| A hard case's assertion set at the margin its first run measured (`two_hundred`: 4.0 MCSE past the bar, asserted as more than 4) failed on the next run of the same seed by 6e-6 | Assert well inside what was measured: 2 MCSE past the bar |
| `overlap_kernels()` took one species' moments before the other species' kernel grew the basis, so the two had different lengths | Find both concentrations first, grow once, then take the moments; caught by the by-hand tests |
