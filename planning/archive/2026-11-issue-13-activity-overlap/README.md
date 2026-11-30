## Outcome

Activity overlap, peek's fourth estimate and the first with no model behind it: how much two
species' daily activity overlaps, from the times of day each was detected. `pk_sim_overlap()`
draws detection times from known patterns and `pk_fit_overlap()` estimates the coefficient of
overlapping from von Mises kernel densities (Ridout and Linkie 2009), with a bootstrap interval
and a check on each species' detections. The pattern took a fit with no likelihood, design or
optimiser: convergence rows that are not run and say why, no boundary row, no goodness-of-fit
table. Nine recovery designs run live, 76 mutation rows, logged runs on the M4 Max, a section of
`research/recovery.md` and an article (`vignettes/overlap.Rmd`). Detection times from records
were split out as #55, and the review against the two books is #56.

Three things the gate's plan assumed were wrong and were found by reading or measuring. The
paper gives no count at which its two estimators change; the 50 is the overlap package's help
page (owner, by question). The published estimator, which peek's equals, misses the bar: its
mean runs 2 to 3 points high where one species has two peaks and low near the top of the range,
so its smoothing was set by a logged run whose rule was written first (owner, by question),
and that rule put the standard range at 400 detections of each species, not the 100 and 200
the issue named. And the interval the first prototype kept covered 0.81 at the top of the
range once the smoothing changed; the rule written at the gate, applied again, keeps the
percentile interval moved by the bootstrap's own bias. Two outcomes are the owner's alone to
change and were told with their numbers: the floor of 400 (200 with the range cut at 0.75),
and the choice of c = 1.5 over 1.25, which is narrow and turns on the rule's tie unit
(decisions 19 and 21).

## Measurement

- **Against the oracles** (`tests/testthat/test-pk_fit_overlap.R`): the density equals
  activity's and overlap's to 1e-10, the bandwidth to 1e-4 (their root-finders stop sooner),
  both estimators overlap's to 1e-6 where it reads the density at each detection; past 140
  detections it reads a grid of 128, and the two differ by 1e-4 to 3.4e-4 on smooth patterns
  and 1.4e-3 to 3.6e-3 on two peaks of concentration 30 an hour apart.
- **The paper's smoothing** (prototype, `findings.md`): the mean 0.025 to 0.028 above the truth
  on two of three first-proposed designs, at 100 to 400 detections; 0.03 to 0.05 below near a
  true overlap of 0.88. A smoothed-bootstrap correction over-corrected and widened the spread
  by 12 to 35%; not pursued.
- **The smoothing run** (45 pairs, 1,000 surveys a pair and size): the worst pair in range at
  c = 1, 1.25, 1.5, 2 is 0.0292, 0.0365, 0.0423, 0.0515 at 100 detections; 0.0253, 0.0229,
  0.0270, 0.0334 at 200; 0.0206, 0.0155, 0.0131, 0.0174 at 400. The rule chose c = 1.5 from 400, 7.8 Monte
  Carlo errors inside the bar and 0.59 of one past its tie line with 1.25. Made again on the M4
  Max it wrote the same CSV byte for byte.
- **The interval run** (2,000 surveys a standard design): lowest coverage 0.821 for the
  percentile interval, 0.8865 for the basic, 0.908 for the moved percentile (1.2 Monte Carlo
  errors above 0.90); 0.934 at 999 resamples on one design.
- **The logged run** (2,000 surveys a design, `research/recovery.md`, "Activity overlap"):
  every standard design meets the bar, the mean within 0.015 of the truth and coverage 0.9095
  to 0.9395. At 100 and 200 detections near the top of the range the mean is 0.043 and 0.024
  low with no check failing; a true overlap of 1 is estimated at 0.933, and 7 of 2,000
  intervals hold it. The other three models' rows came back identical in every column.
- **The fit's time:** the density as a trigonometric series, a resample as weights: 0.04 to
  0.11 s for 200 resamples, against 0.27 to 0.64 s for the kernel sum. The live recovery file
  takes 712 s on the M1 Max, over the ten minutes the plan review's fold-in set; kept at nine designs.
- **The mutation table:** 466 of 466 noticed at `910b471` in 4 hours 7 minutes on the M4 Max;
  374 of 387 tests red. Running the rows by id first found a test no row reached and a row
  that planted its defect on one species only.
- **Code review:** five rounds, ended by an enumeration of 525 claims (`review-verdict.md`).
  Round 1 found the only code defects (an estimate a rounding hair outside 0 to 1; a true
  overlap of 1 that was 1 only where a sum rounded up). Rounds 2 to 5 found prose claiming
  more than its guard held, three times inside the previous round's fix.
- **The seven logged runs side by side on the M4 Max:** 39 minutes.
- **Which model builds it** (asked at the gate): no measured comparison of error rates exists.
  Commits on `origin/main` then were 254 by Fable 5.2, 109 by Opus 5.5 and 11 by Opus 5; #11
  was 49 Fable commits and #12 was 30 Opus 5.5 and 1 Fable, on different problems. Built on
  Fable throughout. Review spend: the plan review and five `/code-check` reviewers.

## Evidence

- `data-raw/logs/overlap_smoothing/20261122_i13_*` and `data-raw/logs/overlap_interval/20261122_i13_*`:
  the runs that chose, on the M1 Max, and the same made again on the M4 Max (`_02_`).
- `data-raw/logs/recovery_run/20261122_i13_*`: the four logged recovery runs and the mutation table.
- `data-raw/logs/multiscale_samples/20261122_i13_*` and `data-raw/logs/bayesian_alignment/20261123_i13_*`.
- `research/recovery.md`, "Activity overlap"; `research/recovery_smoothing.csv`,
  `research/recovery_interval.csv`, `research/recovery*.csv`; `research/dependencies.md`.

## Owed

- the first-user repo's `wi_models.R` moves from `overlap::overlapEst()` to `pk_fit_overlap()`: an issue in the first-user repo, drafted and shown, once this is merged. Done: the first-user repo's issue 50, filed 2026-11-23.

Closed by: PR #57, merged 2026-11-23 at `713ab9b`
