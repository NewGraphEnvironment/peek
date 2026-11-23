# Progress — Richness and coverage that show they recover the truth (#14)

## Session 2026-11-23

- Plan-mode exploration — phases approved by user
- Created branch `14-richness-and-coverage-that-show-they-rec` off origin/main
- Scaffolded PWF baseline from issue #14 with approved phases (`aecffaf`)

## Phase 1, 2026-11-23

- Completed: the gate's decisions in #14's body; #59 filed for the step from records to the
  species x units matrix and attached to #9's track; five of six papers read, with iNEXT's
  source; the camera spread read on the M4 Max and each design's expected coverage computed
  from its facts; the prototype (`findings.md`).
- The plan review (`review-14.md`), run beside it, measured the same miss on its own.
- What the prototype found went to the owner by question: iNEXT's richness interval misses
  90% on every standard design and falls with more units; the estimate runs high from about
  150 units; iNEXT's coverage interval holds a survey's own coverage in three surveys in four.
  Decisions 19 and 20, then the range rule, approved before its run.
- Commits: `5e9af01`, `35f5d53`, `1d3f7d5`, `e3aa229`
- Next: the fit as the two answers ask.

## Phase 2, 2026-11-23

- Completed: `pk_sim_richness()` (7 tests) and `pk_fit_richness()` (14 tests), each shown
  red first; iNEXT in `Suggests`; then the fit after the prototype, with its interval from
  the species observed and coverage with no interval, 7 of 12 tests red against the fit as it
  was.
- Commits: `42cb8fc`, `98996f9`, `8fe9855`
- Next: the range run.

## Phase 3, 2026-11-23

- Completed: the `"point"` scale in `recovery_meets_bar()`; the spreads, the rule as code and
  `data-raw/richness_range.R`; the run on the M1 Max, which chose 600 to 2,000 units
  (decision 25), with a floor of 150 named as not taken; the sample check reduced to the
  one informative row the run showed it should be (decision 27); thirteen designs, the three
  standard ones meeting the bar on their first run; the bundle tests, the tables and the
  merge script; the logged-run script taking richness with no new branch (200 surveys in a
  throwaway clone, 17 s).
- The range run was made three times at one seed, with the same cells each time: before the
  designs (`_i14_`), on the final fit and designs (`_02_`), and with iNEXT's own two
  intervals measured beside the fit's (`_03_`).
- Two rule tests, on the range rule and on the new sample check, were written with their
  code and not run red against its absence; the mutation rows turned both red.
- Commits: `28c52ed`, `155998a`, `e5f3483`, `603e3a3`, `bc10cc6`, `3b70651`, `32b56d4`,
  `3e93261`, `530058f`
- Next: mutation rows by id.

## Phase 4, 2026-11-23

- Completed: 67 rows for richness in `data-raw/recovery_mutate.R` and the one stale row
  repaired; run by id at `93a36af`, 66 of 67 noticed in 8 minutes. The miss, the range
  rule's margin for the interval taken in the mean's error, was a made-up table whose two
  errors had one value; fixed and held by the row since. Two tests no row turned red got one.
- Commits: `93a36af`, `f24e4b7`
- Next: `/code-check branch`, the merge of `main`, the logged runs on the M4 Max.

## Phase 5 and 6, in flight

- `lintr::lint_package()` per file, linter and line against a worktree of `origin/main`, both
  resolved against an install of the branch in a scratch library: 8 on each side, the same
  set. The branch adds none.
- `/code-check branch`: round 1 at `f24e4b7` (six findings, fixed in `af464b5`), round 2 at
  `8b2998a` (six, two of them inside round 1's fixes, fixed in `220dc5d`), round 3 spawned
  2026-11-23T16:32Z at `220dc5d` with the three mechanisms named and an enumeration asked
  for. Two defects in `data-raw/recovery_run-fits.R` older than the branch were fixed on the
  way and shown by hand in a scratch clone: its run mode reproduces the logged rows for
  `sixty`, and its compare mode reads a fit with no likelihood.
- The alignment check passes at `af464b5` with six citations renumbered
  (`data-raw/logs/bayesian_alignment/20261123_i14_*`).
- The rows added or changed after the first by-id run: 7 of 7 noticed at `8b2998a`.
- The article is drafted against a provisional 2,000-survey bundle made in a scratch clone
  (`821463e`), with the README, NEWS and `CLAUDE.md`; it waits for the logged run's bundle.
- `origin/main` has not moved since the branch was cut (checked 16:32Z), so there is nothing
  to merge.
- The logged runs were launched on the M4 Max at `220dc5d` at 16:33Z, nine clones side by
  side under `/tmp/peek-14-runs.*` there, while round 3 reads: if round 3 changes code under
  `R/`, they are made again.
