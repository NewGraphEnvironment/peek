# Plan review of #11 (multi-scale occupancy)

Reviewer: a `Plan` subagent, spawned 2026-11-18T15:38:12Z, reported 2026-11-18T15:59Z. It read
the plan at `ee5c6d3` and the branch up to `70790e5`. Its numbers marked "probe" are from its
own constant-model likelihood, not peek's code. Each finding below has the verdict of a probe
made here before it was folded in or declined.

## Blockers

| # | finding | probe here | verdict |
|---|---|---|---|
| B1 | The 23-sample test is a skip on unmarked 1.5.2, and `data-raw/recovery_mutate.R` stops when the unmutated suite has any skip, so Phase 8's run cannot start. | `recovery_mutate.R:1489` stops on `base$skipped > 0`. | Confirmed. The owner chose the gated test, so the script learns of it: a named list of skips it expects, each with its reason; any other skip still stops it. |
| B2 | `research/recovery_gof.csv` cannot hold two models: `keep_others()` selects the new frame's columns from the old rows. `recovery_tables.R` prints `visits` and `turnover`, and its states table has no `state` column. | Read `recovery_run.R:139-143,172-180` and `recovery_tables.R:91-112`. | Confirmed, and already in Phase 6's work. Folded in: the CSV takes the union of columns in the file's own order; the tables script describes a scenario from its own columns and names the state where a model has more than one. |

## Likely to bite

| # | finding | verdict |
|---|---|---|
| A1 | `long_weak` (site detection 0.837) sits about 0.001 inside the state rule on the reviewer's probe: bias about +0.019 against 0.02, so a seed misses 3 to 4 times in 10. | Not moved. The design was fixed at the gate; a probe that predicts a miss is not a reason to move it, and a miss goes to the owner with its numbers. Measured with peek's code in Phase 6 before anything else is built on it. |
| A2 | The rule admits surveys that miss the bar where two floors meet (35 sites and detection near 0.8: psi bias +0.018, site-state bias +0.037 on the probe). The designs exercise each floor alone. | A fair statement about the rule, which is the gate's. Written into `research/recovery.md` as what the designs do not show, and reported. |
| A3 | The two starts almost never differ on the standard designs (probe: 2 of 2,000 on `long_weak`, 29 of 1,000 on `theta_high`), so "the design the two starts are for" is not supported, and the planted one-start row needs a survey where the second start wins. | Folded in: the starts table reports what it measures, the research section says so, and a test holds a survey found where the start from the data is ahead by more than the margin. |

## Shared code

- **S1.** The claim that the shared code needs no change held for everything but
  `state_checked()`. Already corrected in `70790e5` (a set of parameters per row).
- **S2.** The `inputs` contract and the gradients are as built; the reviewer's formulas match
  `multiscale_states()`.
- **S3.** The sample state's truth is 0.0007 on `goby_like` and 0.011 on `long_weak`, so a row
  planting a wrong sample state must name a test on `balanced`, `stop_after_positive` or
  `theta_covariate`. Folded into Phase 8.

## The harness with two models

- **H1.** What names occupancy in `data-raw/recovery_run.R` and `R/recovery-occupancy.R`: as
  listed in Phase 6. Each block keeps its own `set.seed(seed)` and its order of draws, and the
  literal `gof_datasets <- 200L` stays.
- **H2.** Confirmed (`data-raw/bayesian_alignment_check.R:182`): a `pk_fit_occupancy(` added to
  `R/recovery-occupancy.R` without `nsim = 0` fails the alignment check. The script dispatches
  to the model's fit function itself.
- **H3.** Confirmed: no checkbox ran `data-raw/bayesian_alignment_check.R`, and
  `research/bayesian_alignment.md:318,476,479` cite `recovery_run.R:103` and `:31`. Added to
  Phase 6 and Phase 10.
- **H4.** Scenarios and `facts` stay plain data.

## Goodness of fit

- **G1.** With equal samples and replicates the statistic is blind to theta that differs among
  sites, by algebra: at the maximum the fitted number of positive samples equals the observed.
  Kept as a scenario, since decision 6 is to report what the check sees; the research section
  and the article say it is blind there and why.
- **G2.** No scenario produced the stop-after-positive rejection rate Phase 7 sends to #21.
  Folded in: a fourth scenario, the model holding with replicates stopped at a sample's first
  positive.
- **G3.** A tiny expected count is not guarded (one sample in a class expecting 0.008 adds
  123). The bootstrap draws from the same distribution, so the test's size holds; its power is
  what the scenarios measure. Stated in the research section. The assignment of the two p
  values is fixed in the scenario.

## Ordering

- **O1.** Mutation rows found defects after the logged runs in #20. Folded in: the new rows are
  written and run by id before the logged runs (a run by id reads only the files its rows
  name, so the bundle test being red does not stop it), and the full table runs after.
- **O2.** Confirmed: `if (anyNA(u$replicate)) {` and `history_order(u$replicate)` each occur
  twice in `R/pk_history_build.R` since Phase 5, so rows `history-no-replicate` and
  `history-replicate-start` no longer match once. Fixed with the new rows.
- **O3.** `R/recovery-multiscale.R` is listed in `recovery_sources` in the commit that adds it.
- **O4.** `lintr` and `devtools::check()` run before the logged runs as well as at the end.

## Smaller

- Each hard case says which quantity it asserts: `low_p` psi biased high; `one_sample` the
  flag, the product psi x theta, and the share of fits the Hessian check fails; `theta_high`
  a share of fits flagged, not every fit.
- `theta_covariate`'s covariate is standard normal, written in its `facts`.
- The history array's second dimension is the union of visit labels: a test with labels that
  differ among sites.
- Not taken in, and said in the research section: no recovery design exercises
  `boundary_fitted` for theta or p, and none holds a replicate covariate to the bar.
- "Occupancy's rows come back identical" is `git diff --stat research/` after its run.

## Not checked by the reviewer

No test or package code was run; issues #21, #27 and #35 were not read; the fit was not compared
line by line with `gocc_fit()`; unmarked's development `goccu()` was not checked.
