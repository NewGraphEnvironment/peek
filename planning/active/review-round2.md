# Code-check round 2: peek#20, `fit$states$site`

Reviewed `git diff f3ccce626ae6142405dd84c96634b56dbb6d4d44...HEAD` at 5591494 (round 1's fix
included), in a detached worktree of HEAD under a temporary directory, removed afterwards.
Nothing in the checkout was touched except this file. No subagent was spawned.

## Checklist read

- `INDEX.md`: every heading and first sentence (334 headings; the same lines the repo's
  `CLAUDE.md` carries, and the heading sets match with none missing).
- `code-check-python.md`: in full.
- `code-check.md`: the prose of all 14 H3s under `## Mechanisms` (table rows skipped). The other
  24 H3s: index line only, 24 not read in full.
- `code-check-r.md`, read in full: "A `function(...)` mock hides arguments the real callee no
  longer accepts", "`tolerance` in testthat is RELATIVE, so it pins a published figure far more
  loosely than it looks", "`data.frame()` recycles a scalar against a zero-length column",
  "`unlist()` prefixes a `split()` group's name, so reassembling by name silently yields
  all-NA", "A `data-raw/` script must load the source tree, not the installed package",
  "`system2(stdout = TRUE)` warns on a non-zero exit instead of raising…", "Rscript reads a
  script as it runs…". 7 read, 115 not (index line only).
- `code-check-shell.md`: 0 read, 72 not (the diff adds no shell).
- `code-check-spatial.md`: 0 read, 94 not (no spatial code).

## Findings

- **[severity: bug]** data-raw/recovery_mutate.R:642 (row `state-boundary-kept`), with
  R/fit-object.R:94 and tests/testthat/test-pk_fit_occupancy.R:785-813 — the row goes
  **UNNOTICED**, so the full mutation run will exit 1 after its 48 minutes. Run by id in the
  copy (`Rscript data-raw/recovery_mutate.R state-detected-estimated state-boundary-kept
  states-detected-counted`, baseline 76 tests clean): `state-boundary-kept UNNOTICED … 0 failed,
  0 errors of 57`; the other two NOTICED. The cause is the fixtures, not the mutation: on both
  tests written for the `flagged` branch, `stuck` already blanks every row, so
  `flagged <- FALSE` changes no output. Measured with the fit's `boundary` rows set to pass (the
  same thing as the mutation, same distance):

  | fit | undetected sites | blank as shipped | blank with `flagged` off |
  |---|---|---|---|
  | the test's psi at 1 (seed 65, 100 x 3, p 0.1) | 83 | 83 | 83 |
  | the test's p at 1 (seed 66) | 59 | 59 | 59 |
  | `set.seed(5); pk_sim_occupancy(5000, 5, psi = 0.995, p = 0.8)` | 27 | 27 | 0 |

  The third fit is where the branch is the only thing acting: psi is estimated at 0.9949 (se
  0.0010, so `boundary: psi` fails at distance 0.0051 and the fitted psi is not stuck), and a
  site with no detection has 0.055 (0.037 to 0.081) until `flagged` takes the interval. No test
  holds that case, and the recovery designs do not reach it either (the row names
  `recovery-occupancy` too and it stayed green). The test's own closing comment, "the table as
  the fit computed it had intervals: the boundary took them" (line 811), asserts only that the
  estimates are identical, and on that fit it is `stuck`, not the flag, that takes them. The
  same test opens with a comment and two lines of a 34 x 3 survey that the loop below
  overwrites before anything reads them (lines 787-789). (inside round 1's fix: no; round 1
  listed this row as not run)
  - **Rule:** code-check.md "A fixture that cannot reach the failure mode"

- **[severity: bug]** R/pk_fit_occupancy.R:49-50 (and man/pk_fit_occupancy.Rd:90),
  research/bayesian_alignment.md:175-176 — "Where occupancy is fitted at 1, every site's
  probability is 1" (roxygen, public) and "where it is occupancy that is fitted at 1, the value
  is 1 at every site" (the sentence round 1's fix wrote) hold only with one occupancy for every
  site. With a covariate on occupancy the estimate at 1 is the value at the mean of the design,
  and sites elsewhere are nowhere near 1. The first example of `?pk_diag_boundary` shows it
  (`set.seed(1)`, 80 sites, `psi ~ elev`, the species above elev 0 only):
  `fit$estimates$estimate[1]` is 1, `boundary: psi` fails, and the 37 sites with no detection
  have probabilities from 1.1e-168 to 6.4e-05. Seed 4 of the same survey gives 0.9999994 and a
  largest state of 1.4e-05. The roxygen's reading of it, "the survey could not tell a missed
  species from an absent one", is also wrong of that fit, which tells them apart almost
  perfectly. Round 1 called the roxygen sentence correct and carried it into the alignment
  review, which peek#11 to peek#14 are told to read. (inside round 1's fix: yes, for
  research/bayesian_alignment.md; no, for the roxygen)
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** research/bayesian_alignment.md:174 and :490, R/pk_fit_occupancy.R:44-45,
  R/fit-object.R:142-143 (and man/) — "In a fit the boundary check flags, a site with no
  detection reports no interval" is true of a fit whose `boundary` row fails, not of one the
  check flags by its `boundary_fitted` row alone, and `pk_diag_boundary()`'s own page calls both
  rows the check. The branch's own test fit says so (`steep(81)`: `boundary` passes for both
  parameters, `boundary_fitted: psi` fails at 1.26 against 1.96): 183 of its 189 sites with no
  detection keep their interval. The roxygen's "if the boundary check flags `psi` or `p`" and
  `?pk_fit`'s "where the boundary check flags a parameter a state is computed from" read the
  same way to someone looking at a diagnostics table with `boundary_fitted psi NO` in it; the
  sentence after each ("Otherwise … stuck") describes that fit correctly, so the two halves
  disagree about it. The code comment has the precise words ("the parameters whose row of
  `estimates` the boundary check flags", R/fit-object.R:58). The table row at :490 has the same
  clause and one more: "a site of a fit the boundary check flags … has none" is also untrue of a
  site with a detection, which keeps 1, 0, 1, 1 in every fit (round 1 said so, and its fix
  reworded line 174 only). (inside round 1's fix: yes for :174; no for :490 and the roxygen)
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

## Checked, no finding

Run in the copy unless it says read.

- **`state_checked()` and `inputs`.** `inputs$row` is the fitted site (1 to `nrow(d$y)`), built
  from `which(as.vector(t(made)))` in the same site-then-visit order as detection's design, so
  it is right with missing visits, with a site with no visit dropped, and with covariates on
  `p`; only visits made are in it, so a design row of zeros is never read. A factor on `p` with
  one level detected on every visit, five visits missing: every site with no detection blank,
  every detected site 1, 0, 1, 1. `level = 0.5` gives the narrower interval and no blank row.
  `pk_diag_boundary(fit, distance =)` does not reach the stored table, which uses the stored
  row's limit. A fit with no `boundary` row cannot come from `fit_checked()` (`diagnostics_all()`
  always writes one). If one were built, `distance` is `NA`, `fitted_ratio()` returns a ratio
  for every row and 60 of 100 sound states lose their interval; `predict()` has had the same
  read since peek#19, so it is not this branch's and not reachable.
- **`occupancy_states()` numerics.** One site and one visit with no detection, five sites and
  one visit, every site detected, no detection anywhere (psi and p both flagged): each returns a
  table, never an error, with `NA` intervals where there is no covariance. `log(1 - p)` is taken
  on the logit, and a visit not made has a design row of zero, so no `-Inf * 0` arises.
- **The harness.** `units[[r]] <- NULL` only ever removes a slot at or after the survey being
  written (read; round 1 measured it). A run with no survey holding an undetected unit gives
  `do.call(rbind, list())`, `NULL`, and no `states` entry, and `recovery_fingerprint()` then
  carries `states = NULL` with its name kept. A truth of `NA` can only be a site with psi 1 and
  a visit with p 1, which is always detected and overwritten with 1.
- **data-raw/recovery_run.R.** Read: `round_cols()` rounds doubles only, so `n`, `reps` and
  `meets_rule` keep their types; `keep_others()` writes a file that does not exist yet; a model
  with no states skips the refusal, the CSV and leaves `bundle$states` `NULL`.
- **The alignment check.** `Rscript data-raw/bayesian_alignment_check.R` stops at the missing
  `research/recovery_states.csv` (known). With a one-row stand-in for that file in the copy it
  runs to the end: 27 quotes, 124 page citations, "What should change: 1 rows, 1 named", and 30
  failures, every one a `file:line` that moved (known). Nothing in either script still refers
  to the removed `mentions` entry or its planted case; the comment at
  data-raw/bayesian_alignment_check.R:508 still says the pool is "four files" where there are
  five.
- **The three `recovery-bundle` rows, read.** `states-rule-no-calibration` and
  `states-rule-no-coverage` are each turned red by test-recovery.R's "the rule for a state is
  the bar's two numbers, and can fail three ways" (calibration 0.021 and coverage 0.899 expected
  `FALSE`); `states-not-returned` by `expect_named(s, …)` on a `NULL` in "an unbiased state…".
  All three are reachable through `recovery$` without the bundle.
- **Round 1's other two fixes.** The article's three new guards (`ncol(y2) == 8`,
  `!anyNA(y2)`, `fit2$level == 0.95`) cover the words they were added for, and the comment's
  count of four attributes matches the code.
