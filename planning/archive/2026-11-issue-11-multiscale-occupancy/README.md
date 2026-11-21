# Multi-scale occupancy for eDNA that shows it recovers the truth (#11)

## Outcome

peek has a second model. `pk_sim_multiscale()` and `pk_fit_multiscale()` simulate and fit a
survey with two levels of repeats (water samples at a site, PCR replicates of each sample),
estimating occupancy, the probability that a sample carries the species' DNA, and the
probability that a replicate shows it. The fitter is peek's own likelihood, a product over a
site's samples, where `unmarked::goccu()` 1.5.2 sums over every pattern of them and cannot fit
23 samples a site; `goccu()` is the test oracle at 8. The fit follows the pattern #3 set:
covariates on each part from one design built once, a `pk_fit` ending in `fit_checked()`, its
own sample check and goodness-of-fit methods, two unseen-state tables (`fit$states$site`,
`fit$states$sample`), eight recovery designs run live and logged, 97 mutation rows, a section
of `research/recovery.md` and an article. `pk_history_build(replicate = TRUE)` builds the array
the fit takes from detection records.

What was learned beyond the model:

- **The harness had been written for one model in three places.** The logged-run script now
  finds a model's scenarios, simulator and fit by name, and the recovery CSVs hold models with
  different columns. Occupancy's logged run was made again and reproduced every number.
- **A state table can name its parameters row by row.** An empty sample beside a positive one
  is computed from theta and p only, so it keeps its interval when occupancy alone is at a
  boundary. The plan had said the shared code needed no change.
- **The second start almost never matters for this likelihood** (0 of 2,000 on every standard
  design). It was kept, as the gate chose.
- **The goodness-of-fit statistic is blind to theta that differs among sites**, by algebra, and
  rejected every sound survey run under a stop-at-first-positive rule. Both are measured and
  written into the article; the first is #39's, and the second was closed on 2026-11-21 by
  `gof_skip.pk_multiscale`, once #21 had merged: the check is not run on such a survey.
- **A claim carried from a hand note is not a measurement.** The research section and #40, as
  first filed, said fits on an uncentred quadratic stopped short "with every check passing".
  The checks had never been run on them; the fourth review round ran them and all 120 fail the
  Hessian check. Corrected in the section, in `findings.md` and in #40.

The plan review and four code-check rounds are `review-11.md` and `review-round1.md` to
`review-round4.md`: five reviewer agents. The loop ended on enumerations (round 3's two
mechanisms and round 4's 23 sentences carried from prose), not on a clean round.

**After the pull request was opened** (2026-11-19 to 20; `progress.md`'s last session). The
owner asked for a section of the article on how many samples a site needs and for the article
in percent (#45). `main` had moved (#35) and was merged in. Four more review rounds
(`review-round5.md` to `review-round8.md`) ended on round 7's enumeration of every claim the
change added (114 rows) and round 8's re-verification of its open rows. What they taught:

- **A yes or no read off one run's mean needs its distance from the line beside it.** The
  section's first verdicts rested on 500, then 2,000 surveys and on occupancy alone; at 10,000
  through the harness, with the states held, one of them reversed.
- **A measurement the article quotes has one producer.** The article first simulated a subset
  of what a script logged, and the two disagreed in the first decimal of a percent.

## Measurement

All at 2,000 surveys a design, seed 20261115, 2026-11-18, unmarked 1.5.2 as the oracle only.

- **Inside the range:** all five standard designs meet the bar (bias within 0.02, coverage at
  least 0.90). Largest bias +0.008 (occupancy on `long_weak`), lowest coverage 0.943, no fit
  flagged. Both unseen states meet #20's rule on all five; the narrow one is `long_weak`'s site
  state, +0.0175 (Monte Carlo error 0.0017) against 0.02. The plan review's probe had predicted
  about +0.019 and a miss at three or four seeds in ten; the design was not moved.
- **Outside it:** one sample a site recovers psi x theta (-0.000) and not the split (+0.043,
  -0.057), flagged in every fit; theta 0.97 is flagged at its boundary in 0.316 of fits; p 0.15
  with three replicates biases occupancy +0.039, flagged in 0.224.
- **Goodness of fit** (200 surveys, 99 simulations): rejects 0.045 where the model holds, 1.000
  where p differs among samples, 0.020 where theta differs among sites, 1.000 under a stopping
  rule with the model true (until 2026-11-21: the check is now not run there, on none of 200).
- **Against `goccu()` 1.5.2:** log-likelihood equal to 1e-9 of its size at 8 samples;
  coefficients within 4.8e-4 where both ran. Fit time 0.035 s at 23 samples a site, against
  35.8 s for `goccu()` at 16 and no result at 23.
- **Occupancy unchanged:** its logged run, made again because shared files moved, left all six
  CSVs as committed.
- **The multi-scale run was made twice.** A design's description read "1 samples"; correcting
  it changed code the bundle is digested from. The second run differs from the first by that
  one line.
- **Mutation table, on the merged code (2026-11-21, `5ae5bc9`):** 338 of 338 defects noticed in
  211 minutes; 275 of 284 tests turned red, the other 9 each with a stated reason.
- **Mutation table, before the merges:** 323 of 323 defects noticed in 187 minutes; 263 of 272 tests turned red.
  Run by id before the logged runs, one row (`ms-state-inputs-own`) was not noticed, and a test
  was added for the arm it restores.
- **Wrong turn kept:** the first draft of the article's sentence on a boundary theta ("every
  sample at a site with a positive had one") was false in 300 of 300 surveys; its replacement
  held for two thirds of the flagged fits; the third states only what the check computes.

- **The rule's floor on site detection is below where the bar holds** (2026-11-20,
  `data-raw/multiscale_samples.R`, 10,000 surveys a kind through `recovery_run()`). Four
  surveys at a site detection of 0.808, against the rule's 0.8: the bias of psi is +0.0354,
  +0.0318, +0.0203 and +0.0199, and the site state's +0.040 to +0.069 against 0.02. None meets
  what a standard design is held to. Three samples a site (0.916) meet it by 1.4 Monte Carlo
  errors. No recovery design sits at that floor. The rule was not changed: the owner's.
- **Wrong turns kept:** a first probe of 1,000 surveys put the 40-site, two-sample bias at
  +0.021, inside noise of the bar; 10,000 put it at +0.032. A first script, on its own tally,
  put five samples a site with theta 0.3 inside the bar and led to the sentence "the miss
  comes with two samples a site, not with that site detection", told to the owner and written
  into the research file for an hour and a half; round 6 showed it false.
- **After #35's merge** both logged runs were made again (2026-11-20): every CSV as it was.

The verdicts are in `research/recovery.md`, "Multi-scale occupancy".

## Evidence

- `data-raw/logs/recovery_run/20261118_*recovery_run_multiscale.txt` (the `_02_` run is the one
  the bundle is from), `20261118_03_recovery_run_occupancy.txt`
- `data-raw/logs/recovery_run/20261118_recovery_mutate_multiscale.txt`
- `data-raw/logs/multiscale_time/20261118_*`
- `data-raw/logs/bayesian_alignment/20261118_*`
- `research/recovery*.csv` (rows with `model` multiscale), `inst/vignette-data/recovery_multiscale.rds`
- `data-raw/logs/recovery_run/20261120_02_recovery_run_occupancy.txt`, `20261120_recovery_run_multiscale.txt` (on the code with #35 merged in)
- `data-raw/logs/recovery_run/20261121_recovery_mutate_multiscale.txt` (the table on the merged code)
- `data-raw/logs/recovery_run/20261121_recovery_run_*.txt` (both models, with #21 merged in and
  the multi-scale skip), `data-raw/logs/multiscale_samples/20261121_*` (the bundle's run)
- `data-raw/logs/multiscale_samples/20261120_*` (`_04_` is the run `research/recovery.md` cites),
  `inst/vignette-data/samples_multiscale.rds`

## Owed

- Show the 23-sample gated test red, once an unmarked release newer than 1.5.2 is installed.
- #27's step 4 ("With #11: the array from `pk_history_build()`") ticked in its body at the merge.
- For the owner: whether the rule for a standard design should ask for more than a site
  detection of 0.8, given what was measured at that floor.

Also for the owner to decide, raised in the review and not built: whether
`pk_history_build(replicate = TRUE)` should index a site's samples by their position, since a
sample id unique to each sample gives a column for every sample in the survey (documented as
it stands; #27's reader is where it would matter first).

Follow-up issues filed: #39 (the review of this model against the two books), #40 (a
polynomial of a covariate far from zero costs a fit its standard errors, and nothing names the
remedy).

Closed by: PR #43.

The review files name logs as they were named when each was written. Three were renamed at the
merges of `main`, where both branches had used a name: this branch's
`20261118_recovery_run_occupancy.txt` is now `20261118_03_`, its
`20261120_recovery_run_occupancy.txt` is `20261120_02_`, and its
`20261118_bayesian_alignment_check.txt` is `20261118_02_`.
