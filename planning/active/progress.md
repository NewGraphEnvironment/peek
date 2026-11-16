# Progress — The recovery log says what ran: a check not run, and fits that raised an error (#22)

## Session 2026-11-16

- Plan-mode exploration — phases approved by user
- Created branch `22-the-recovery-log-says-what-ran-a-check-n` off origin/main
- Scaffolded PWF baseline from issue #22 with approved phases
- Next: start Phase 1
- Phase 1: five tests added to `tests/testthat/test-recovery.R`; run against the unchanged harness, 5 of 12 tests red (the four new or extended ones on `ran`, and `recovery_refused()` absent).
- Phase 2: `recovery_run()` gains `ran` and an NA share for a check no fit ran; `recovery_refused()` added and read by the logged run; tables print "not run" (one "every design" row for a check no design ran) and a "checks run" column, tried on a copy of the CSVs with gof set to NA; the article counts the checks run from the bundle. Full suite at 20:40-20:43 UTC: 105 tests, the two bundle tests failing as expected until Phase 4. Every one of the 80 mutation rows' sources still matches once. The article cannot render until the bundle carries `ran` (Phase 4).
- Phase 3: rows `harness-not-run-zero` and `refuse-ignores-errors` added (82 rows, every source found once); the script's refusal shown red by hand (findings). The full table moved after the logged run.
- Plan review returned (spawned 20:38:21Z): ten findings, recorded with dispositions in `review-plan.md`; folded into Phases 4, 4b, 5 and 6. Added the real-path gof assertion, the bundle's refusal assertion, and row `harness-share-over-ran` (83 rows, every source found once).
