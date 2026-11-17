# Progress — Carry the probability that a site holds the species on the fit (#20)

## Session 2026-11-17

- Plan-mode exploration — phases approved by user
- Gate: four questions answered by the owner (place and name, interval, #19 merged, no share
  of sites); a read-only probe of the interval is in `findings.md`
- Created branch `20-carry-the-probability-that-a-site-holds` off origin/main at `f3ccce6`
- Scaffolded PWF baseline from issue #20 with approved phases
- Next: start Phase 1
- Phase 1: tests written and run red before any code under `R/` changed (02:40 UTC): the
  summary reporter stopped at its first ten failures, all in "a fit carries its unseen states"
  and "the state table has one row per fitted site" (`fit$states` is NULL)
- Plan review (Plan agent) returned in about six minutes: one blocker, confirmed and fixed
  (the `@export` tag), and G1 taken as a change to the rule; verdicts in `findings.md`
- Phase 2 and the harness half of Phase 3 in `0697518`: `fit$states$site`, `state_checked()`,
  the `states` summary of `recovery_run()`; the three test files green
- Next: the designs' `states` and their live tests (Phase 3)
- Phase 3 (`git log` has the commit): every design's `states`, the live assertions inside each
  design's block, the logged run's `research/recovery_states.csv` and refusal, the bundle
  test. Live recovery tests green in 3 min. The bundle tests stay red until Phase 5's run.
- Measured at 1,000 surveys (seed 20261115), the state of a site with no detection:
  camera_weeks bias +0.0044, coverage 0.952, calibration +0.0051; pcr_visits +0.0008, 0.950,
  0.0000; drops +0.0051, 0.939, +0.0043; long_weak +0.0190, 0.965, +0.0197; covariates
  +0.0074, 0.954, +0.0062; falling_p_by_pass +0.0099, 0.959, +0.0106. Hard: low_p +0.147,
  0.666, 0.285 of sites with no interval; small +0.079; rare +0.029; closure +0.352 against
  the formula and +0.149 against ever used; falling_p +0.139; split 0.0000 with 0.985 blank.
- `long_weak` meets the rule at 1,000 by one standard error (0.019, se 0.0023). At 2,000 it
  is +0.0167 (this seed) and +0.0155 (seed 7), se 0.0016, calibration +0.0170 and +0.0174:
  inside the rule by about two standard errors. Reported to the owner with the PR, not hidden.
- The times I wrote above for the red run and the review were not read from a clock; the red
  run and the review's return both fell between 02:29 and 02:38 UTC.
- Correction: `closure`'s calibration above was read against the first visit (a lazy argument
  in the loop that makes the designs' states). Against ever used it is -0.167.
- `/code-check branch`, three rounds (reviewers in their own worktrees; 32, 15 and 8 minutes):
  round 1, three prose findings, none in `R/`; round 2, three, two of them inside round 1's
  fix (sentences) and one mutation row that went unnoticed because the test fits had every
  state stuck as well; round 3, asked for the mechanism: a rule with several arms written and
  tested from the one fit where they coincide. Four findings, three inside round 2's fix.
  Ended on an enumeration, not a quiet round: the rule's eight arms (psi's flag, p's flag, the
  state's own value, the occupancy behind it, a detection behind it, the fit's level, a known
  unit kept, the attributes removed) each have a fit only that arm reaches and a mutation
  row; 13 rows run by id at the round 3 commit, 13 noticed. Ten findings, ten taken.
- `main` merged in at `0f65285` (PR #36, the detection-record pipeline): two conflicts,
  `NEWS.md` and the mutation table, both sides kept; 224 mutation rows, no duplicate id.
- Logged run at `0f65285` (2,000 surveys a design, 16 min, log
  `data-raw/logs/recovery_run/20261117_02_recovery_run_occupancy.txt`): every standard design
  meets the bar and the state's rule. States: camera_weeks +0.004, 0.953; pcr_visits +0.001,
  0.954; drops +0.006, 0.936; long_weak +0.017 (MC error 0.002), 0.967; covariates +0.006,
  0.955; falling_p_by_pass +0.010, 0.958. Hard: low_p +0.144 with 0.281 of sites blank; small
  +0.075; rare +0.032; closure +0.355 against the formula and -0.163 against ever used;
  falling_p +0.138; split 0.000 with 0.986 blank. The estimates' CSVs moved only on `split`'s
  machine-dependent last digits, which `research/recovery.md` already explains.
- Words written from the run: `research/recovery.md` section and its table (a `states` table
  in `data-raw/recovery_tables.R`), the article's sentence with its guards (one stopped the
  build once: a count compared with the formatted "2,000").
- Alignment check passes after 31 stale line references were rewritten from its own output.
  It overwrote main's log of the day; restored from HEAD, mine saved as `..._site-state.txt`.
  That log says the tree was not as committed, so the check is re-run once the mutation log
  is committed.
- `devtools::check()`: 0 errors, 0 warnings, 0 notes. `pkgdown::check_pkgdown()` clean.
- Mutation table running (started after `a89daa1`).
- Mutation table at `a89daa1` (89 min, 04:28 to 05:57 UTC, log
  `data-raw/logs/recovery_run/20261117_02_recovery_mutate_occupancy.txt`): 224 of 224 noticed;
  187 of 196 tests red. Two of the 9 not red were this issue's (the shape of `fit$states`; a
  design with no `states`). Two rows added (`state-unnamed`, `states-always-returned`) and run
  by id at `a0ee327`: both noticed, both tests red (`..._states-shape.txt`). The other seven
  are the seven `research/recovery.md` gives reasons for. 226 rows.
- Alignment check re-run at `90d9c6a` on a tree as committed: PASS (aligned 31, should change
  1), log `data-raw/logs/bayesian_alignment/20261117_bayesian_alignment_check_site-state.txt`;
  planted defects: 104 of 104 failed as expected (`..._planted-defects-site-state.txt`).
- The branch installed to a scratch library and the article rendered from it, for review on a
  phone. Nothing under `R/` or `tests/` changed after `devtools::check()`.
- Review copy: https://claude.ai/artifact/8Rjr1tRPGnWVo6d4zXx4Vk (vignettes/occupancy.Rmd)
