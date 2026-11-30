# Task: Activity overlap that shows it recovers the truth (#13)

The first-user repo uses `overlap::overlapEst()` and `activity::fitact()` (`wi_models.R`). The estimator is a kernel density on a circle and an integral, small enough to hold and test ourselves, and nothing shows it recovers a known overlap at 25 to 200 detections.

## Context

peek has three models (occupancy #3, multi-scale #11, removal #12). This issue adds the fourth
and the first with no likelihood: how much two species' daily activity overlaps, from a von
Mises kernel density on the circle and the overlap coefficient, with a bootstrap interval.
The first-user repo gets this today from `overlap::overlapEst()` and `activity::fitact()`, one last
published in January 2024 and one unmaintained (`research/dependencies.md`), and nothing shows
either recovers a known overlap at 25 to 200 detections. Both become test oracles.

The issue body carries the plan and decisions 1 to 5. The phases below are that plan, checked
against `origin/main` `14855f3`. The issue has no comments. It waited on #3, which is merged.
The work runs in the worktree `peek-23` on the M1 Max, on branch
`13-activity-overlap-that-shows-it-recovers`; the long runs are made on the M4 Max, which the
three bundles name.

What the code lacks for a model with no likelihood (read 2026-11-22):

- **`pk_diag_convergence()` has no "not run"** (`R/pk_diag_convergence.R`): a fit with no
  optimiser would get an `optimiser`, `hessian` and `standard_errors` row that each read as
  failed.
- **`data-raw/recovery_run.R` requires `recovery_gof_<model>()` and
  `recovery_gof_sim_<model>`**, and writes a goodness-of-fit table for every model.
  `tests/testthat/test-recovery-bundle.R` and `data-raw/recovery_tables.R` read one too.
- Both files are in every model's `recovery_sources`, so **the occupancy, multi-scale and
  removal bundles and the samples bundle are rebuilt**, and their CSV rows must come back
  identical in every column they had.
- `pk_diag_boundary()` reads only rows whose parameter has a design. Overlap has none, so it
  gets no boundary row, and `predict()` has nothing to predict. Nothing changes there.
- `new_pk_fit()` takes `loglik`, `aic`, `vcov` and `coefficients`: overlap passes `NA`, `NA`,
  `NULL` and a table with no rows.
- overlap is not installed on the M1 Max (activity 1.3.4 is). The M4 Max has overlap, activity and suntools.

## Decided at the gate

Decisions 1 to 5 are in the issue body and are not re-asked. By the owner on 2026-11-22, by
question:

6. **Records to time of day is split out.** Decision 2's "this issue adds detection times to
   `pk_history_build()`" becomes its own issue under the detection umbrella (#9): the table
   holds no position, and solar time has its own method choices and its own oracle. This pull
   request is the estimator on times already in radians. The draft is below; it is shown again
   before it is filed.
7. **`pk_fit_overlap(a, b, level = 0.95, nboot = 999)`**: `a` and `b` are the two species'
   detection times in radians, 0 to 2π. `pk_sim_overlap()` returns `list(a, b)` with the truth
   as an attribute, and `fit$data` holds `a` and `b`.
8. **The designs use 200 bootstrap resamples** a fit; the function's default is 999. Measured
   on the M1 Max with a plain R prototype at 200: 0.27 s a fit at 100 detections each, 0.64 s
   at 200 each (about 4 and 11 minutes per 1,000 surveys), before the pairwise angles are
   reused across resamples.

Proposed here, settled by this plan's approval:

9. **The rule for small and large samples** is Ridout and Linkie (2009), as the issue says.
   Phase 1 reads the paper in full and writes the rule, the bandwidth choice and their
   constants into `findings.md` and #13's body before any fit; nothing is taken from the
   overlap package's defaults unread.
10. **The interval is chosen by a rule written now.** Candidates, all from plain resampling of
    each species' times with replacement: the percentile interval; the basic interval; the
    percentile interval moved by the bootstrap's own bias (overlap's `basic0`), each kept
    inside 0 and 1. Phase 1's prototype runs 1,000 surveys of each standard design at 200
    resamples, and one design also at 999. The interval kept is the one whose lowest coverage
    over the standard designs is highest; candidates within 2 Monte Carlo standard errors are
    tied, and a tie goes to the simpler, in the order above. If none covers at least 0.90 on
    every standard design, or the mean misses 0.02 on one, the numbers go to the owner by
    question and the phases that do not depend on the answer carry on. The article says the
    interval was chosen on these designs; the logged run uses another seed and 2,000 surveys.
11. **What the fit carries.** `fit$estimates` has one row, `overlap`, with the bootstrap
    standard deviation as `se` and the interval; `nboot = 0` gives the estimate with no
    interval. `fit$fitted` holds each species' density on a grid, for a figure. `loglik` and
    `aic` are `NA`, `coefficients` has no rows, and there is no `predict()`. The recovery bar
    holds `overlap` as a probability: mean within 0.02, coverage at least 0.90.
12. **Checks.** Convergence rows are "not run: the estimator has no optimiser" (a field of
    `fit$convergence` says why, and `pk_diag_convergence()` reads it). No boundary row: the
    estimate has no design, and the hard case is a truth at 1, which no flag on the estimate
    sees; the article says so. `gof_skip.pk_overlap` gives "there is no model to simulate
    from". `diag_sample.pk_overlap` has `detections_a` and `detections_b` against a floor.
13. **The detections floor.** Phase 1 reads for a published minimum number of detections for
    an activity estimate. If one is found, the sample check and the rule use it, and the
    designs move with it before any fit. If none is, the floor is ours: 50 for the check, 100
    for the rule, the two counts the issue names.
14. **The review against the two books is a follow-up issue**, as #39 and #52 are. The
    alignment check's `models` stays as it is; the check still runs before the long runs.
15. **Machine change on the M1 Max:** overlap 0.3.9 and its one missing dependency, suntools 1.1.0,
    from CRAN binaries (`pak::pak("overlap")`), into the user library
    (`~/Library/R/arm64/4.5/library`). It replaces nothing; overlap's binary is 0.4 MB. Undo:
    `remove.packages(c("overlap", "suntools"))`. The M4 Max already has both. overlap and activity go
    in `Suggests`.

By the owner on 2026-11-22, by question, after Phase 1's reading and prototype (`findings.md`):

16. **The smoothing is tuned by a logged run whose rule is written first.** The paper's
    estimator (c = 1 for Δ̂4) equals both packages and misses the 0.02 bar: 2.1 to 2.8 points
    high where one species has two peaks, at 100 to 400 detections, and 3 to 5 low near 0.88.
    The rule is the next section. The article says the estimator departs from the paper's
    c = 1 and why, and `overlap::overlapEst()` stays the oracle at the matching `adjust`.
17. **The switch is at 50 detections of the scarcer species:** Δ̂1 with the paper's c = 1.25
    below it, Δ̂4 at 50 or more. Ridout and Linkie give no count; 50 is the overlap package's
    help page, cited as that. The sample check flags a species with fewer than 50, so
    decision 13's floor is this count.
18. **The split issue is filed as #55**, attached to #9, with `## Decisions` and `## Plan` in
    its body as the review asked.

By decision 10's rule, measured: **the interval is the percentile interval** (lowest coverage
over the three designs 0.931, against 0.891 and 0.812 for the other two).

## The smoothing rule, written before its run (decision 16)

`data-raw/overlap_smoothing.R`, logged under `data-raw/logs/overlap_smoothing/`, bundled as
`inst/vignette-data/smoothing_overlap.rds`. Nothing below is changed after the run is read.

- **Ten patterns** (hour of each peak, concentration, share): `night_1` 00:00, 1; `night_2`
  00:00, 2; `night_4` 00:00, 4; `late` 03:00, 1.5; `morning` 07:00, 3; `day` 12:00, 2;
  `evening` 20:00, 2; `dusk_even` 05:00 and 19:00, 3 and 3, half each; `dusk_uneven` 06:00 and
  19:00, 4 and 2, 0.35 and 0.65; `dusk_wide` 04:00 and 20:00, 2 and 2, 0.3 and 0.7.
- **All 45 pairs.** A pair is in range where its true overlap is from 0.4 to 0.8; the rest are
  run and reported, and choose nothing.
- **100, 200 and 400 detections of each species; c of 1, 1.25, 1.5 and 2;** 1,000 surveys a
  pair and size, the same surveys for every c, seed 20261122. The estimator is Δ̂4; Δ̂1 keeps
  the paper's 1.25 and is not tuned.
- **For each c and size, W** is the largest distance of a pair's mean estimate from its truth,
  over the pairs in range, and the Monte Carlo standard error (MCSE) is that pair's.
- **The floor** is the smallest size at which some c has W + 2 MCSE at or below 0.02 at that
  size and at every larger size run. **c** is, among those, the one whose largest W over those
  sizes is smallest; where two are within 2 MCSE, the one nearer the paper's 1.
- **If no c does at any size,** the table goes to the owner.
- The standard rule then reads: each species at least the floor's detections; a true overlap
  from 0.4 to 0.8; one or two peaks, none above a concentration of 5. The designs are fixed
  again once c and the floor are known, before any recovery run of the package's code, and
  written into this file then.
- The run is made again on the M4 Max with the final code (Phase 7). If c or the floor comes out
  otherwise there, it goes to the owner.

## What the smoothing run chose (2026-11-22, `data-raw/logs/overlap_smoothing/20261122_i13_*`)

19. **c = 1.5 for Δ̂4, and a standard range from 400 detections of each species**, by the rule
    above, read as written. At 400 the worst of the 25 pairs in range is 0.0131 from its truth
    (MCSE 0.0009, 7.8 MCSE inside the bar). At 200 no c is inside: with c = 1.5, 24 of 25 pairs
    are within 0.016, and `dusk_even` × `dusk_wide` (two peaks each, a true overlap of 0.794)
    is 0.027 low. At 100 none is. The prototype had pointed to 200, on 12 pairs with none like
    that one, and the owner was told so with the result. **Not taken, and the owner's alone to
    take:** a floor of 200 with the range narrowed to 0.4 to 0.75, where c = 1.5 is inside at
    200 (worst 0.0158, 3.5 MCSE inside): it changes a range written before the run.

20. **The interval is the percentile interval moved by the bootstrap's own bias**, by decision
    10's rule applied again to the standard designs as they now are (c = 1.5, 400 detections).
    On their first run (1,000 surveys, seed 20261123) the lowest coverage over the four was
    0.814 for the percentile interval (at `high_end`), 0.892 for the basic interval and 0.917
    for the moved percentile, which is at or above 0.90 on all four (0.917, 0.928, 0.923,
    0.921) and the only one that is. Phase 1's prototype had kept the percentile interval, at
    the paper's c and on designs since replaced. The margins are narrow (1.9 to 3.2 Monte
    Carlo errors above 0.90), and the logged run, on another seed, is the test of them.

21. **The margin of c = 1.5 over 1.25 is narrow, and turns on what the rule calls a tie**
    (code review round 3, 2026-11-22). Three values of c are inside the bar at 400 detections:
    1.25 (worst pair 0.01545), 1.5 (0.01308) and 2 (0.01743). The rule as committed before the
    run (`recovery_smoothing_choose()` at `061330f`, the commit the run's log names) ties two
    values whose worst pairs are within twice the larger of their Monte Carlo standard errors:
    the gap is 0.00237 against a tie line of 0.00183, so 1.5 stands, 0.59 of a standard error
    clear. Read instead as twice the standard error of the difference (0.00256), the two would
    tie and the rule would give 1.25, the nearer the paper's. The plan's words, "within 2
    MCSE", do not say which; the code written before the run does, and it is followed. **The
    owner's alone to change**, and told with the result: it would cost every long run again.
    The article says the choice was narrow and what a tie would have given.

## The designs, fixed again (decision 19), before any recovery run of the package's code

Standard: at least 400 detections of each species; a true overlap from 0.4 to 0.8; one or two
peaks, none above a concentration of 5. Patterns are the smoothing run's, by name. 200
resamples a fit (decision 8).

| design | kind | survey |
|---|---|---|
| `one_two_peaks` | standard | 400 each; `night_2` × `dusk_even` (0.515) |
| `shifted` | standard | 400 each; `night_2` × `late` (0.649) |
| `unequal` | standard | 400 and 800; `night_2` × `dusk_uneven` (0.477), the pair that ran highest at the paper's c |
| `high_end` | standard | 400 each; `dusk_even` × `dusk_wide` (0.794): the rule's corner, and the run's worst pair |
| `few` | hard | 25 each; `night_2` × `dusk_even`: the small-sample estimator, flagged by the sample check |
| `hundred` | hard | 100 each; `dusk_even` × `dusk_wide`: below the floor |
| `two_hundred` | hard | 200 each; the same pair: the pair that keeps 200 out of the range |
| `sharp_peaks` | hard | 400 each; `night_2` × two peaks at 05:00 and 19:00 of concentration 30 (also below 0.4) |
| `identical` | hard | 400 each from `night_2`: a true overlap of 1 |

Each hard case asserts what its first run measures, with its margin. A standard design that
misses the bar goes to the owner with its numbers; no limit moves.

## The designs, as first proposed (overtaken by decisions 16 and 19)

"Standard" is a rule on the values a survey is drawn from: each species has at least 100
detections; the true overlap is from 0.4 to 0.8; each species' activity is one or two von
Mises peaks, none with a concentration above 5. The numbers are ours; Phase 1's read of
Ridout and Linkie may move them, before any fit. Times are radians, 0 at midnight. Each
design's true overlap is computed from its facts by numerical integration, and a test holds
every standard design inside the rule and every hard one outside it.

| design | kind | survey |
|---|---|---|
| `night_dusk_100` | standard | 100 detections each; a: one peak at midnight, concentration 2; b: peaks at 06:00 and 18:00, concentration 3, equal weight |
| `shifted_200` | standard | 200 each; a: one peak at midnight, concentration 1.5; b: the same peak three hours later |
| `unequal` | standard | 100 and 200 detections, the patterns of `night_dusk_100` |
| `few` | hard | 25 each, the patterns of `night_dusk_100`: the sample check flags it; the direction of bias and the coverage are asserted as measured |
| `sharp_peaks` | hard | 100 each; b's two peaks at concentration 30: the kernel smooths them; direction asserted |
| `identical` | hard | 100 each from one pattern, true overlap 1: biased low, asserted; its coverage measured, not assumed |

If a standard design's computed truth falls outside 0.4 to 0.8, its peak positions move until
it is inside, before any fit, and `findings.md` says so. A standard design that misses the bar
goes to the owner with its numbers; no limit moves.

## Phase 1: Setup, the reading, the prototype

- [x] Write decisions 6 to 15 and the designs table into #13's body (`## Decisions`), and take the `pk_history_build()` sentence out of decision 2 with a pointer to the new issue. (Done once the smoothing run and the interval were settled, 2026-11-22, so the body states what was decided and not what was proposed; its numbering there runs 6 to 15.)
- [x] Show the draft of the split issue (below), file it, attach it to the detection umbrella (#9). (Filed as #55 by the owner's answer, 2026-11-22.)
- [x] Spawn the Plan review in the background (`planning/active/review-13.md`); fold in each finding once verified. (Returned 2026-11-22: two blockers, both confirmed. `pk_diag_boundary()` stops on a fit with no design, so Phase 4 changes it and now runs before the fit wrapper; the first design's truth was outside the rule and its peaks moved. The rest are folded into Phases 4, 6, 7 and 10; each verdict is in the review file.)
- [x] Machine change (decision 15) on the M1 Max; add overlap and activity to `Suggests`.
- [x] Read Ridout and Linkie (2009) in full, and the paper it takes its bandwidth from, from the Zotero copies or the `statistics` store; resolve each DOI. Write the estimators, the small and large rule, the bandwidth and the floor (decision 13), each with its source, into `findings.md` and #13's body. Commit before any fit.
- [x] (Measured 2026-11-22: the percentile interval is kept by decision 10's rule; the mean misses 0.02 on two of the three standard designs, and the paper gives no count for small against large, so both are before the owner. `findings.md`.) Prototype in the scratchpad, results in `findings.md`: the density against `activity::fitact()` and the coefficient against `overlap::overlapEst()` on simulated times; the time a fit takes with the pairwise angles reused; bias and coverage of the three intervals on the standard designs (decision 10); coverage at 200 against 999 resamples on one design. Apply decision 10's rule, or put the numbers to the owner.

## Phase 2: The simulator

- [x] `tests/testthat/test-pk_sim_overlap.R`, red first: two vectors in 0 to 2π of the lengths asked for; each pattern's mean direction and resultant length come out at the values put in (against `besselI()`); the weights of two peaks; the true overlap by hand for two cases with a known answer (identical patterns give 1, opposite sharp peaks near 0) and against a fine-grid sum; the `truth` attribute; same seed, same survey; bad input refused.
- [x] `R/pk_sim_overlap.R`: `pk_sim_overlap(n_a, n_b, a, b)`, each pattern a list of `mu`, `kappa` and `weight`; von Mises draws by our own sampler; the true overlap by the trapezoidal rule on 65,536 times of day (not between the crossings, as first written: on a circle the rule is an equal-weight sum, and it needs no root-finding), refusing a peak too sharp for that grid. Runnable example, references.

## Phase 3: The fit

- [x] `data-raw/overlap_smoothing.R` by the rule above, run on the M1 Max once the estimator's core exists and before any design is fixed; its log committed; c and the floor written into this file and #13's body; a test holds its bundle to the code by the digest, as the samples bundle is held.
- [x] `tests/testthat/test-pk_fit_overlap.R`, red first: the density by hand on three times; it integrates to 1 and wraps at midnight; the coefficient by hand; the small and large rule switches at the paper's count, on the smaller sample; the `estimates` row, `se` and the interval kept by decision 10; `nboot = 0`; the level; `fit$fitted`, `fit$n` (detections of each, resamples), `loglik` and `aic` `NA`; same seed, same interval; refusals (times outside 0 to 2π, a missing time, fewer than two detections, hours passed as radians where that can be told).
- [x] Oracles in the same file, each under `skip_if_not_installed()` only: the density against `activity::fitact()` at the same bandwidth, the bandwidth against `activity::bwcalc()`, the coefficient against `overlap::overlapEst()` for each estimator; tolerances stated from Phase 1's measurement, with the reason for any difference.
- [x] `R/pk_fit_overlap.R`: `overlap_data()`, `overlap_core()` (bandwidth, densities, coefficient, with the angles between detections computed once and reused by every resample), the bootstrap, and `pk_fit_overlap()` ending in `fit_checked()`. Backend peek. Roxygen in the order of removal's: what it estimates, the interval, the diagnostics, that it is an estimator judged by how it behaves over repeated surveys and not a model checked against the data.

(Phase 3 as landed: the density is computed as a trigonometric series, equal to the kernel sum to rounding, with a resample carried as weights; the concentration's roots are found by Newton's method with `uniroot()` behind it. Measured against the oracles in its tests: activity's density and overlap's to 1e-10, their bandwidths to 1e-4, overlap's two estimators to 1e-6 where it reads the density at the detections.)

## Phase 4: The shared pieces, model-neutral

- [x] Tests, red first: `pk_diag_convergence()` gives three "not run" rows, each with the reason, for a fit that says it has no optimiser, and the rows it gave before for every other fit; `fit_checked()` and `print()` on a fit with no design, no coefficient and no likelihood; occupancy, multi-scale and removal fits give the same estimates and diagnostics as before (`helper-fits.R`).
- [x] `R/pk_diag_convergence.R` and `R/fit-object.R` (the documentation of `loglik`, `aic` and `predict()` says what a model with no likelihood has).
- [x] From the review (`review-13.md`): `pk_diag_boundary()` returns no row for a fit with no design, where it stopped; `predict()` on such a fit says there is nothing to predict; the models with no goodness-of-fit check are written once in `R/recovery.R`, and the script and the bundle test read that, so a model not named there is still held to its table; `data-raw/recovery_run-merge.R` takes overlap's clone; the pages of `pk_diag_boundary()`, `pk_diag_convergence()` and `pk_fit` that say every estimate is a probability with a Wald interval are reworded. The script's no-table branch is shown red by hand.
- [x] `data-raw/recovery_run.R`: a model with no `recovery_gof_<model>()` has no goodness-of-fit table, said in the log as the starts are; `tests/testthat/test-recovery-bundle.R` and `data-raw/recovery_tables.R` take a bundle with none. (The version line stays as it is: review, Scope 2.)
- [x] Re-point the mutation rows and the alignment check's rows that cite a line this phase moves; run those rows by id; `research/bayesian_alignment.md` follows.

(Phase 4 as landed, 2026-11-22: `fit_checked()` on a fit with no design is tested through `pk_fit_overlap()` in Phase 3, and the script's no-table branch is shown red by hand in Phase 6, when overlap has designs to run. No mutation row cited a line that moved; thirteen alignment rows did and were re-pointed, and the check passes. The suite is 2,701 passes and 7 failures, all the bundle tests that wait for Phase 7's rebuild.)

## Phase 5: The checks

- [x] Tests, red first: each sample-check row on a survey built to fail it and one built to pass; the goodness-of-fit row says it was not run and why; a fit of `few` fails the sample check and a fit of `night_dusk_100` passes every check that ran.
- [x] `diag_sample.pk_overlap` and `gof_skip.pk_overlap`, beside the fit function; `pk_diag_sample()` and `pk_diag_gof()` documentation gains the overlap paragraph.

## Phase 6: The designs, and recovery run live

- [x] `R/recovery-overlap.R`: `recovery_rule_overlap`, `recovery_in_rule_overlap()`, the six designs from their `facts` at 200 resamples; `recovery_sources$overlap` in `R/recovery.R`.
- [x] `tests/testthat/test-recovery-overlap.R`: the designs are the ones fixed here; each standard design meets the rule and each hard one breaks it; 1,000 seeded surveys a design, standard ones held to the bar with no error; each hard case asserts what its first run measures, with its margin. `test-recovery-bundle.R` holds four bundles.
- [x] Overlap's rows in `data-raw/recovery_mutate.R` (75 rows; the 70 that name no bundle test run by id at `039a4a6` and `b0b9941`: every one noticed. Three of overlap's tests were turned red by none: two that the same seed gives the same result, and one that a fit with no resamples has no interval, which got a row.) (the sampler, the true overlap, the kernel, the wrap at midnight, the bandwidth, each estimator, the rule's switch, each interval end, the resample, the convergence reason, each sample-check row, the designs), run by id before the long runs.
- [x] From the review: a `data-raw/` script with a log and a bundle produces the interval's coverage numbers (`data-raw/overlap_interval.R`; the script's no-table branch shown both ways in a clone; the live file takes 712 s, recorded above; the live seed is 20261123.) and the 200-against-999 comparison the research section and the article quote; `data-raw/recovery_run.R overlap` run at 20 surveys in a throwaway clone, so a mistake in its no-table branch shows in minutes; the recovery test file under ten minutes on the M1 Max, or the question returns to the owner; the live test's seed is not the logged run's. Rows naming `recovery-bundle` run after the logged run, which makes the bundle they need.
- [x] `/code-check branch` and its fixes; `lintr` per file against `origin/main`; (Rounds 1 to 4 fixed; round 5 re-verdicts the enumeration's 21 rows. lintr: no lint in overlap's files but lintr's reading of the installed package; `check_pkgdown()` and `devtools::check()` without tests clean; the alignment check passes; `origin/main` had not moved.) `devtools::check()`; `data-raw/bayesian_alignment_check.R`; `git merge origin/main` if it moved.

(Phase 6 as landed so far: nine designs, not six, by decision 19; the live file takes 712 s on the M1 Max, over the ten minutes the review's fold-in set, with the fit at about 0.08 s for 200 resamples at 400 detections. Kept at nine designs: the three below the floor are the counts the issue asks about. The fast tests of the designs and the rules are in `test-recovery-overlap-designs.R`, so only two mutation rows pay for the live file.)

## Phase 7: The logged runs (on the M4 Max)

- [x] Commit and push. On the M4 Max, in a fresh clone each under `/tmp`, (Seven clones at `413bfde`, started 2026-11-22T19:56Z, the last done at 20:35Z; 52 files' checksums equal at both ends. The six recovery CSVs gained overlap's rows and lost none: occupancy's, multi-scale's and removal's rows are identical in every column, and the samples bundle's table is identical.) under `caffeinate -i`, from a copy of the script: `recovery_run.R` for occupancy, multiscale and removal, and `multiscale_samples.R`, side by side. Their rows in `research/recovery*.csv` come back identical in every column they had, or the difference is `split`'s and is read against #35.
- [x] `Rscript data-raw/recovery_run.R overlap` on the M4 Max: (Every standard design meets the bar: coverage 0.9245, 0.9395, 0.9095, 0.9145. The smoothing and interval runs made again there chose the same, and wrote the same CSVs byte for byte as the runs on the M1 Max.) 2,000 surveys a design, refusing on a standard design that misses the bar; `inst/vignette-data/recovery_overlap.rds`. Logs under `data-raw/logs/recovery_run/` with the `i13` segment; `recovery_run-merge.R` puts each clone's rows into `research/`; checksums equal at both ends.
- [x] `data-raw/recovery_tables.R` and `research/recovery.md`: the overlap section (The mutation paragraph waits for Phase 8.) (machine table, inside the range, outside it, a truth of 1, the interval and how it was chosen, the oracles and their tolerances), each verdict with its margin in Monte Carlo standard errors. `research/dependencies.md`: overlap's verdict is no longer provisional.

## Phase 8: Each guard shown red

- [x] (466 of 466 noticed at `910b471`, 4 h 7 min; 374 of 387 tests red, and each of the 13 left has its reason in the research file.) The full mutation table on the M4 Max after the bundles are committed, logged. Every row noticed; each test no row turned red gets a reason in `research/recovery.md` or a row.

## Phase 9: The article

- [x] `vignettes/overlap.Rmd`, started from `removal.Rmd` (Drafted before the logged run, against a preview of it made in a scratch clone on the M1 Max at 2,000 surveys of the logged run's seed, where every standard design meets the bar: coverage 0.9095 to 0.9395. Its numbers are re-read after the run on the M4 Max.) in the shape `CLAUDE.md` sets: the answer first; figure 1 with each simulated survey as a row on a 0 to 100% axis; what it estimates; one survey as bars of detections by hour for the two species; the fitted densities against the true ones, the overlap shaded; how close it comes; where it breaks (few detections, sharp peaks, a truth of 100%). It says once, in plain words, that this is an estimator judged over repeated surveys with no model behind it to check against the data, and cites the page. Every number from the bundle or the fit under a `stopifnot()`. Title in the "what you get from what you collected" form, with a `description:`. Simulated data only.
- [x] `data-raw/vignette_bib.R` writes `vignettes/overlap.bib`, each DOI resolved first. (Built by pkgdown against an install of the branch in a scratch library and read at 500 px; the rendered page sent to the owner 2026-11-22.) Install the branch into a scratch library, build the site, read the page at phone width, and send it for review before the pull request.

## Phase 10: To the pull request

- [x] `NEWS.md`; `CLAUDE.md` (four models built, the names that now exist, what #13 added to the order); `README.md` if it lists models; `_pkgdown.yml` only if `check_pkgdown()` asks.
- [x] Draft the follow-up issue for the two books (decision 14), show it, file it, attach it to #9. (Filed as #56 by the owner's answer, 2026-11-22.)
- [x] (`devtools::check()` with every test: 0 errors, 0 warnings, 0 notes, at `9b0ce3b`. The review ran once over the branch, five rounds, and its last fixes were after the logged runs but touched no code a digest reads: the bundle tests pass at HEAD.) `devtools::document()`, `pkgdown::check_pkgdown()`, `devtools::check()`, the alignment check, `/code-check branch` once more. An `R/` fix after the logged runs re-runs them and the mutation table.
- [x] `git merge origin/main` if it moved; `/planning-archive` (Measurement and Evidence in its README); `/gh-pr-push`. (`origin/main` had not moved, 2026-11-23.)

## The split issue, as drafted

**Title:** Detection times of day from records, in local or solar time

**If we do it:** the times `pk_fit_overlap()` takes come from the detection-record table by one
tested step, with the move from UTC to the sun's time stated. **If we never do:** every user
converts instants to radians by hand, and two surveys' overlaps can differ by the clock each
camera kept.

**Problem.** The table's `time` is an instant in UTC and holds no position. Activity is read
against the sun, so the same instant is a different time of day at another longitude, and
against sunrise and sunset at another latitude or season.

**Proposed solution.** A function of the `history` family that returns each taxon's detection
times in radians, from the table and a table of site positions. To settle at its gate: its
name, and whether it is a mode of `pk_history_build()`; which time (clock time at a stated
offset, mean solar time from longitude, time anchored to sunrise and sunset), each cited to
the primary literature; where positions come from; `activity::solartime()` as the oracle.
Decisions 1 to 5 of #13 apply. Relates to #13, #9, #25, #28.

## Owed at the end (reported, done after merge)

- [ ] the first-user repo's `wi_models.R` moves from `overlap::overlapEst()` to `pk_fit_overlap()`: an issue in the first-user repo, drafted and shown, once this is merged.

## The code review (`/code-check branch`, 2026-11-22)

Five rounds, ended by enumeration at `ff066a1` (`review-verdict.md`). Round 1: five defects,
two in the estimator's edges (an estimate a rounding hair outside 0 to 1; a true overlap of 1
that was 1 only where a sum rounded up). Round 2: six claims in the article and the pages that
said more than was measured. Round 3: eleven more, some inside round 2's fixes, and the
mechanism: a sentence and its guard are two derivations of one fact. Round 4 enumerated 525
claims: 379 held, 79 true of fixed code, 46 that assert nothing, 13 failed, 8 true of data
with no guard. Round 5 re-verdicted those 21: 16 held, 3 acceptable, 2 fixed after it and
verified by running their test.

## Validation

- [x] Tests pass
- [x] `/code-check` clean (Phase 6's over the branch, then once more before the pull request)
- [x] PWF checkboxes match landed work
- [x] `/planning-archive` on completion

How each change is proved:

- **The estimator:** by hand on three times; against `activity::fitact()` and `overlap::overlapEst()` to stated tolerances; each planted wrong term turns a test red.
- **It recovers:** 1,000 surveys a design live and 2,000 logged, standard designs held to the bar (mean within 0.02, coverage at least 0.90); the logged run refuses otherwise. A truth of 1 is asserted as measured.
- **The other three models did not move:** their logged runs re-run on the M4 Max, their CSV rows compared.
- **Every test is shown red:** the mutation table ends by listing the tests no row turned red.
- **The article:** built under pkgdown against the installed branch, every quoted number under a `stopifnot()`, the built page read at its published width.
- **The package:** `devtools::check()`, `pkgdown::check_pkgdown()`, lintr per file against `origin/main`.

## Which model builds it (asked at the gate, 2026-11-22)

Recommended: Fable through Phase 6, and simplest to stay on it to the end. No measurement
shows Fable makes fewer false assumptions than Opus here: #11 was committed by Fable and #12
by Opus 5.5, but they were different problems, so the three plan errors #12 records are not a
comparison. The reason is where the cost falls. Phase 1 (the paper turned into an estimator),
Phases 3 and 4 (a difference from an oracle judged as bug or definition, and shared files
three bundles depend on) have no mechanical guard, and a wrong assumption found after Phase 7
costs the logged runs and the mutation table again, four to five hours on the M4 Max. Phases 7 to 10
are waiting on runs and written procedure, which Opus does adequately; to split it that way,
reject with `park review` now and not partway.
