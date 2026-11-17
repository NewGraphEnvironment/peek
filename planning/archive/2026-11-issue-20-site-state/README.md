## Outcome

A fit now gives back the state its likelihood sums out. `fit$states$site` has one row per
fitted site: the probability the site holds the species given its visits, with `se`, `lower`
and `upper` (Wald on the logit, whose gradient is exact), and 1 at a site with a detection.
`fit_checked()` holds the table to #19's boundary rule through `state_checked()`: a row loses
its interval where the headline boundary check flags psi or p, where its own value is stuck,
or where a fitted occupancy or detection behind it is stuck. A design's `states` holds it in
recovery in the same loop as the estimates, by the bar's two numbers and no new one: bias and
coverage against the formula at the simulated values, calibration against the states the
simulator drew. No new exported function and no new file under `R/`. The pattern is in
`CLAUDE.md` ("A state the model sums out is given back") for #11 to #14, and
`research/bayesian_alignment.md`'s row `no_site_state` is now `aligned`.

What was learned. The plan review widened the boundary rule before any code: a state can be
free while the occupancy behind it is stuck, so the rule reads the inputs as well as the
value. A loop that made each design's `states` read its argument lazily, so every design was
judged by the last design's choice of truth; `closure`'s calibration was first written as
+0.149 and is -0.163. Three review rounds found ten things, six inside the fix of the round
before, and the mechanism was one: a rule with several arms written and tested from the one
fit where the arms coincide. It ended on an enumeration of the rule's eight arms, each with a
fit only that arm reaches and a mutation row. The share of surveyed sites occupied was not
built and no issue filed: with one occupancy the table's mean is psi's estimate again.

## Measurement

Gate probe (400 surveys a design, before any code): the Wald interval covered the true
probability at 0.931 to 0.989 of sites with no detection on the standard designs; an interval
simulated from the covariance covered 0.890 to 0.943. That chose the interval.

Logged run, 2,000 surveys a design, at `0f65285` (`research/recovery_states.csv`). Bias,
coverage and calibration of the state over sites with no detection:

| design | kind | bias | coverage | calibration |
|---|---|---|---|---|
| camera_weeks | standard | +0.004 | 0.953 | +0.003 |
| pcr_visits | standard | +0.001 | 0.954 | +0.001 |
| drops | standard | +0.006 | 0.936 | +0.005 |
| long_weak | standard | +0.017 | 0.967 | +0.017 |
| covariates | standard | +0.006 | 0.955 | +0.005 |
| falling_p_by_pass | standard | +0.010 | 0.958 | +0.010 |
| low_p | hard | +0.144 | 0.668 | +0.143 |
| small | hard | +0.075 | 0.969 | +0.075 |
| rare | hard | +0.032 | 0.962 | +0.032 |
| closure | hard | +0.355 | 0.001 | -0.163 |
| falling_p | hard | +0.138 | 0.994 | +0.137 |
| split | hard | 0.000 | 0.000 | 0.000 (0.986 of sites blank) |

Every standard design meets the rule (0.02, 0.90, 0.02). `long_weak` is the near one: +0.017
with a Monte Carlo error of 0.002, so about one and a half errors inside the bar; it was
+0.0155 on another seed at 1,000 surveys. The estimates' own tables did not move, bar
`split`'s machine-dependent last digits.

Mutation table: 224 of 224 defects noticed at `a89daa1` in 89 minutes, 187 of 196 tests red.
Two of the nine not red were this issue's own tests; two rows were added and each turned its
test red at `a0ee327` (226 rows). The seven left are the seven `research/recovery.md` gives
reasons for. Alignment check at `90d9c6a`, tree as committed: PASS, aligned 31, should change
1; 104 of 104 planted defects failed as expected. `devtools::check()`: 0 errors, 0 warnings,
0 notes.

Wrong turns kept: the first alignment log of the day was taken on an uncommitted tree and was
re-run; the times in `progress.md` for the red run and the plan review were not read from a
clock and are marked so.

## Evidence

`data-raw/logs/recovery_run/20261117_02_*` and
`data-raw/logs/bayesian_alignment/20261117_bayesian_alignment_check*site-state.txt`. The
verdict is `research/recovery.md`, "The state of a site with no detection".

## Owed

- #11's body: its paragraph from "What this means for each model", saying the unseen
  state is settled as `fit$states$<state>` with a logit-scale interval and #19's boundary
  rule. Done after the merge.
- `/gh-pr-merge` is the owner's.

Closed by: the pull request for #20.
