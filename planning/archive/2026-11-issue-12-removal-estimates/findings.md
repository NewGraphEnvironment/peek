# Findings — Removal estimates for electrofishing passes that show they recover the truth (#12)

## Issue context

**If we do it:** abundance and capture probability from multi-pass electrofishing come from an estimator shown to recover known values at 2 to 4 passes, and flagged when catches do not decline. **If we never do:** pass data keeps going to occupancy models whose independence assumption it breaks (the first-user repo's issue 6).

## Problem

The first-user repo has no removal code. `FSA::removal()` installs 63 packages for one function (`research/dependencies.md`), and nothing shows any removal estimator recovers the truth at the pass counts and capture probabilities we see.

## Proposed Solution

Our own estimator, tested against `FSA::removal()` and `unmarked::multinomPois()` and against simulated passes.

## What the review of the pattern means here

From #18's read of the pattern against *Statistical Rethinking* and *Bayesian Data Analysis* (`research/bayesian_alignment.md`, "What this means for each model"; the names in backticks are that file's rows). Read it before this issue's plan.

It plans peek's own likelihood with abundance as a parameter, so abundance at a site is already a statement about that site, the kind of estimand `estimate_at_mean`'s page favours. Catches that do not decline put the estimate at infinity, which is like the case on BDA3's separation page in a model that is not a logistic regression (`boundary_limit`, `se_delta`): whatever the optimiser returns there is not a measurement. Leaving such a site out of a mean is selection on the estimate (`bar_among_the_rest`); the issue leaves the rule to its gate, and what this review adds is that a rule which drops them should say how many. Decide the scale its interval is taken on by where the normal approximation is better (`interval_wald_logit`). The issue plans a fixed number of passes. If a protocol ever stops on what earlier passes caught, that leaves the likelihood as it was; for occupancy it was measured to leave the estimate sound, and for removal nothing is measured, so a recovery design should then include the rule, and a goodness-of-fit simulation has to reproduce it, or the model says with `gof_skip` that its check does not apply, as occupancy's does since #21 (`gof_keeps_missing`). Its optimiser can raise (`bar_errors_left_out`).

The owner's order (2026-11-16): #21 lands before this issue starts.

## Plan

- [ ] Machine change, approved by the owner 2026-11-21 (decision 11): install FSA from CRAN as a test oracle (`pak::pak("FSA")`, into the user library, replacing nothing; undo with `remove.packages("FSA")`).
- [ ] `pk_sim_removal()`: sites x passes catches from known abundance and capture probability, with p falling across passes for the hard case.
- [ ] `pk_fit_removal(y)`: our own multinomial likelihood for constant p; one site is one row.
- [ ] Oracle tests against `FSA::removal()` on single catch vectors and `unmarked::multinomPois()` across sites; where the estimators differ by definition, the test says by how much and why.
- [ ] Diagnostics: convergence, boundary, a chi-square of catch by pass, and a sample check that flags catches that do not decline.
- [ ] Recovery. Standard: 3 and 4 passes, p 0.4 to 0.7. Hard: 2 passes, p 0.2, small abundance, p falling by pass (abundance biased low; direction asserted).
- [ ] Mutation rows, the logged run, the research section, the article.

## To settle at this issue's gate

Nothing: the owner settled every open question on 2026-11-21 (decisions 7 to 12 below), so the gate approves the plan alone.

## Decisions

Settled at #3's plan gate (owner, 2026-11-15), and not re-asked here:

1. **Tables made from a fit live on the fit.** Every fit carries a tidy `estimates` table and a tidy `diagnostics` table, and `predict()` returns a tidy table. No eighth stem.
2. **Fits take plain arrays, and simulations return them.** Sites x visits matrix (occupancy), sites x samples x replicates array (multi-scale), sites x passes counts (removal), detection times in radians (overlap), species x units incidence (richness). #2 built `pk_history_build()` for the occupancy matrix only (owner, 2026-11-16): this issue adds the sites x passes counts to it, from the table's `count`, where the pass is the `replicate` (`research/records.md`). The electrofishing reader is #26.
3. **Covariates on occupancy and multi-scale only.** Formulas for psi, theta and p with site, sample and replicate covariates. Removal, overlap and richness are constant-only. Reading covariates from our tools stays #4's.
4. **The bar.** On designs inside the range we run, with 1,000 seeded replicates run live in the tests (the gate said about 300; #3 raised it, because a fit takes milliseconds and at 300 the seed decides a design near the margin; the bar is unchanged): the mean estimate is within 0.02 of truth on the probability scale (5% relative for counts), and the 95% interval covers truth in at least 90% of fits. A covariate slope is held to the same bar through the probability it predicts one SD either side of the mean. Hard cases assert the measured direction of bias and that a diagnostic flags the fit where one can. A 2,000-replicate run is logged as evidence. A threshold is never loosened to pass: a model that misses the bar on a standard design goes to the owner with its numbers.
5. **The pkgdown site deploys while the repo stays private, with one article per model**, marked no-index until #8's flip. Articles use simulated data only and follow the public-text rules.
6. **The classic removal estimators are checked against their restatements, and the article says so** (owner, 2026-11-21). NewGraphEnvironment/knowledge#216 found no PDF for Zippin 1958, Carle & Strub 1978, Moran 1951 or Riley & Fausch 1992, and the owner kept them as a gap. So the Zippin, Carle & Strub and Moran formulas are checked against Hedger et al. 2013 and Royle 2004 in the `statistics` store, and the article says plainly that the originals were not read. Peterson et al. 2004 (in the store) covers the falling capture probability Riley & Fausch 1992 was listed for.
7. **The estimand: abundance at each site, with one capture probability shared across sites** (owner, 2026-11-21). This is the multinomial removal model across sites (Royle 2004; Dorazio et al. 2005; `unmarked::multinomPois()`), steadier with few passes than each site alone, and a site whose catch does not fall can still be fitted.
8. **The abundance interval is a Wald interval on log(N minus the fish caught)** (owner, 2026-11-21), so it never falls below the fish actually caught and is skewed upward.
9. **Catches that do not decline: every fit counts** (owner, 2026-11-21). As for occupancy, every fit returned counts toward bias and coverage; the sample check flags a survey whose catch does not fall, and a hard design asserts what happens there.
10. **The standard designs' abundance rule is set from the papers, before any result** (owner, 2026-11-21). The plan reads Hedger et al. 2013 and Peterson et al. 2004 in the `statistics` store and writes the abundance (and site-count) floor from where they find removal reliable, beside the passes (3 and 4) and p (0.4 to 0.7) already in the plan.
11. **FSA is installed as a test oracle and added to `Suggests`** (owner, 2026-11-21): `pak::pak("FSA")` into the user library, replacing nothing, undone with `remove.packages("FSA")`. The plan's machine-change box is approved.
12. **Figure 1 draws abundance as the average estimate as a percent of the truth**, with the truth at 100% (owner, 2026-11-21), as `CLAUDE.md`'s rule for a count reads; capture probability stays on the 0 to 100% axis.

**It follows the pattern #3 set** (CLAUDE.md, "The pattern every model follows"):

- a `pk_fit` with this model's estimates on their own scale and with their own interval (`wald_logit()` is for a probability), `predict()` where the model has covariates, and `loglik` and `aic` where it has a likelihood;
- its sample check (`diag_sample.<class>`) and, where it has a likelihood, the three methods the goodness-of-fit bootstrap needs (`gof_statistic`, `gof_simulate`, `gof_refit`), and a fourth, `gof_skip`, where the check does not apply to how the data were collected (#21), beside its fit function. A failed check is a row, never an error;
- its designs in `R/recovery-<model>.R`, with the rule for which designs are standard written before any result exists, and `tests/testthat/test-recovery-<model>.R` running each design live;
- its rows in `data-raw/recovery_mutate.R`, the logged run (`data-raw/recovery_run.R <model>`) and its bundle, a section in `research/recovery.md`, and an article in the order of `vignettes/occupancy.Rmd`;
- a package used as a test oracle goes in `Suggests`, so its tests run in CI and are not skipped.

The four model issues (#11 to #14) share `data-raw/recovery_mutate.R`, `research/recovery.md`, `_pkgdown.yml`, `DESCRIPTION` and `NEWS.md`, so they run one after another, or merge `main` in before the pull request.

## The article: what has landed since this issue was written (2026-11-21)

Start from `vignettes/multiscale.Rmd` (#11), the newest model article. It carries everything below, and `occupancy.Rmd` was rewritten to the same rules (#45).

- **peek's `CLAUDE.md`, "One article per model":**
  - the first section defines the few words the article depends on, each in a sentence or two with its standard name, in bold where it is described;
  - a share is a percent in prose, tables and axes; truth and average estimate are side by side, never a signed gap;
  - the bar is in **percentage points**, defined once with worked bounds;
  - for a count, such as removal's abundance, a gap is "percent of the truth", in those words;
  - **bias** is defined once and is never a column or an axis;
  - a verdict read off one run carries its margin, and says "narrowly" under 2 Monte Carlo standard errors;
  - the title says what you get from what you collected; the front matter carries a one-line `description:`; no `articles:` block in `_pkgdown.yml`.
- **The conventions repo's `writing.md`** (landed 2026-11-21, reaching peek through the `CLAUDE.md` sync):
  - a number says what it is of, in the sentence that carries it;
  - each section, bullet and caption reads alone;
  - say what a statistic tells before how it is computed;
  - a short term list in the first section, and a standard name once, in bold.
- **The shape both model articles share:**
  - **The answer comes first:** the question and how it was tested, then three bullets: where the estimates are right, the other surveys tried, and what the checks flag. It names only surveys that were simulated, and names a survey outside the range by the conditions it misses.
  - **Figure 1:** each simulated survey is a row, with an open circle for the truth and a filled dot for the average estimate, joined by a segment and coloured by whether the survey is inside the range. A probability's axis runs 0 to 100%; abundance is drawn as a percent of the truth (decision 12).
  - **The sections:** "What does it estimate?"; "What does one survey look like?", with the worked survey as bars (for removal, the catch at each pass); a figure of the fit against the truth (a line for the truth, intervals and points for the estimates); "How close does it come?"; "Where does it break?"; "Data and software"; "References".
  - Every number in the prose is computed from the bundle or the fit and held by a `stopifnot()`, and surveys are described in the reader's words around numbers read from the design's `facts`.

Methods are cited to the primary literature, each DOI resolved before it is written, and checked against knowledge's `statistics` store. NewGraphEnvironment/knowledge#216 has landed; for the removal papers, see decision 6.

Waits on NewGraphEnvironment/knowledge#223, which rebuilds the `statistics` store so Hedger et al. 2013 joins it: start after it merges. Split from #3 at its plan gate.

Relates to #3, #8, #9, the first-user repo's issue 6







## The papers at the gate (2026-11-21, a first read, from the Zotero copies)

A grep of each PDF's text for a size floor, before the plan gate:

- Hedger et al. 2013 (10.1016/j.fishres.2012.09.015): closed sites fished to 10-13 passes;
  Carle & Strub the most robust of Zippin, Seber and Carle & Strub with no prior. Of 404 open
  sites, about a fifth had no catch (0+ 20.0%, 1+ 22.8%), and a third of the rest did not decline
  across passes (0+ 33.1%, 1+ 37.2%). Estimated capture probability fell with total catch. No
  abundance floor stated.
- Peterson et al. 2004 (10.1577/03-044): removal overestimated three-pass capture efficiency by
  39% on average and underestimated abundance; bias smaller with more passes. No floor stated.
- Royle 2004 (10.32800/abc.2004.27.0375) and Dorazio et al. 2005 (10.1111/j.1541-0420.2005.00360.x):
  the multinomial removal model across sites; Dorazio's darter example has 20 sites. No floor.

So decision 15's fallback applied unless Phase 1's full read found one.

## The floor, from the full read (Phase 1, 2026-11-21)

Hedger et al. 2013 states one, restating Riley & Fausch (1992): "multi-pass removal methods do not
provide robust estimates of abundance when numbers captured are low: Riley and Fausch (1992) set a
threshold of there being at least 30 individuals before estimating abundance using multi-pass
removal" (accepted manuscript, lines 94-96), and again in the discussion (lines 478-482: ~45% of 0+
and ~80% of 1+ site captures in the Burrishoole were below 30, so multi-pass "is not valid" there).
Riley & Fausch 1992 itself was not read (decision 6: a gap the owner kept), so the article cites
the floor to Hedger et al. 2013's restatement and says so. Peterson et al. 2004, Royle 2004 and
Dorazio et al. 2005 state no floor; Peterson cites Riley & Fausch 1992 only for capture
efficiency falling across passes.

So by decision 15 the rule takes the paper's floor, on the catch, not the abundance: **a
survey's expected catch a site, N(1 - (1 - p)^K) averaged over sites, at least 30**; with
at least 30 sites (ours: no paper sets a site count; Dorazio et al. 2005's darters had 20),
3 or 4 passes, and one p from 0.4 to 0.7 for every pass. The designs move with it before any
fit: `floor` goes from N 20 to N 40 (expected catch 31.4 at p 0.4, 3 passes). `four_pass`
(49.6) and `varied_n` (36.4) already meet it. `two_pass_low_p` (3.6) and `falling_p` (p not
one value) break it, as hard designs must.

## The likelihood: N at each site as a parameter biases p (Phase 3, 2026-11-21)

Prototype in the session scratchpad (`proto2.R`, `proto3.R`), 400 to 1,000 surveys each, seed 1:

| design | joint p (N free at each site) | conditional p | N rel. bias (cond.) | N cover, continuous | N cover, whole fish |
|---|---|---|---|---|---|
| 30 x 3, N 40, p 0.4 | 0.447 | 0.3994 (optimize) | ~0 | 0.921 | 0.958 |
| 30 x 4, N 50, p 0.7 | 0.717 | 0.700 | ~0 | 0.333 | 1.000 |
| 40 x 3, N 40, p 0.55 | | 0.549 | ~0 | 0.890 | 0.976 |
| 30 x 3, N 20, p 0.4 | 0.498 | 0.399 | | | |
| 30 x 2, N 10, p 0.2 | 0.690 | 0.1925 | median +5% | | |

One survey for the oracles (30 x 3, N 40, p 0.5): ours joint p 0.560, mean N 37.6; `multinomPois()`
p 0.519, lambda 39.2. The conditional p equals `multinomPois()`'s by construction (in the Poisson
model the catches given the total are the same multinomial), and the mean of N = T / pi equals
its lambda. `FSA::removal()` 0.10.1 returns whole-fish N: (45, 22, 10) gives Zippin 85 and
p 0.5385, Carle & Strub 84 and 0.55; our one-site continuous fit 84.66 and 0.5424.

BFGS on the conditional likelihood from logit(p) = 0 with a numerical gradient ran to p near 0
on 10 of 1,000 floor surveys (24 at N 20, 480 at 2 passes and p 0.2); `optimize()` did not.

## First recovery run (Phase 7, 2026-11-21, 1,000 surveys a design, seed 20261115)

| design | p truth / mean / coverage | N bias % of truth / coverage | flagged |
|---|---|---|---|
| floor | 0.4 / 0.4004 / 0.944 | +0.19% / 0.970 | 0 |
| four_pass | 0.7 / 0.7007 / 0.938 | -0.00% / 1.000 | 0 |
| varied_n | 0.55 / 0.5502 / 0.955 | +0.02% / 0.978 | 0 |
| two_pass_low_p | 0.2 / 0.2045 / 0.796 (0.904 among the rest) | mean ~9e7 (fits at the edge); +43% among the rest / 0.871 | 0.119, all `catch_declines` and `boundary: p` |
| falling_p | 0.45 (mean) / 0.680 / 0 | -12.5% / 0.848 | 0 |

Goodness of fit, 40 surveys each, nsim 39: rejected 0 where the model holds, 5 where p falls by
pass, 5 where p differs among sites. Pooled over three passes a falling p still gives catches a
single p fits (expected 24, 7.2, 2.6 a site of 40 at 0.6, 0.45, 0.3), so the check has little power.

## Code-check round 1 (2026-11-21): three findings, all reproduced

- N's interval at high p: (40, 4, 0) at 30 sites gave [44, 4260]; median upper 47 / 69 / 749 /
  4.6e9 at p 0.7 / 0.85 / 0.9 / 0.95. Chao 1987 eq. 12 (p. 787, read in the Zotero copy) gives
  45 / 43 / 42 / 41; coverage 0.965 / 1.000 / 0.972 (floor / four_pass / varied_n, 1,000 surveys)
  against 0.970 / 1.000 / 0.978. Owner chose Chao's form.
- Goodness of fit at two passes ranks rounding error (statistic ~1e-15): p-values 0.1 to 1 in 40
  surveys here, 4 of 60 failed in the reviewer's. Now skipped, with the reason.
- `pk_history_build(count = TRUE)` rounded a count that is not whole: now refused.

## Code-check rounds 2 and 3 (2026-11-21)

- Round 2: at ten passes and p 0.98, `1 - caught` and `n_hat - total` cancelled to 0 and every
  site lost its interval with p unflagged. Fixed: the missed share is exp(K log q) itself.
- Round 3 named the mechanism behind rounds 1 and 2 (the fish missed, T q^K / (1 - q^K), treated as
  an ordinary-sized number) and enumerated every expression it reaches against a 300-bit reference,
  p from plogis(-20) to plogis(20), K 2 to 20, T 0 to 2e9: all sound inside p in [0.01, 0.99], the
  range in which an N interval reaches a user (`review-round3.md`).
- Round 3's one finding, a new class: whole numbers past `.Machine$integer.max` became NA in
  `as.integer()`. Enumerated by grep of every `as.integer` and integer sum in the changed files
  (seven places): the fit keeps catches as doubles; the simulator refuses past the range; a pass's
  summed count is refused past it; the gof check is skipped where a fitted N is past it. The rest
  are index conversions, sound.

## Errors Encountered

| Error | Resolution |
|-------|------------|
