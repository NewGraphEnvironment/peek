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
- While the logged run ran (started 20:45 UTC, from a copy of the script at 0448619): prose edits to the article, `research/recovery.md` and `research/bayesian_alignment.md` (verdicts: `recovery_gof_off` no bearing, `bar_errors_left_out` aligned; the #22 item off "What should change"; body cites `R/recovery.R:131`, `:93`, `data-raw/recovery_run.R:93`); the alignment check's anchors (a third for `bar_errors_left_out`, the new `stop(` line for `bar_refuses`).
- Phase 4: logged run 20:45 to 21:00 UTC, exit 0; tables rewritten; full suite 105/105; article built and its guard shown red on the old bundle (findings). Next: the mutation table (Phase 4b).
- Phase 5: alignment check run with `MD=` set (no log) while the mutation table runs: 9 expected failures fixed, then PASS (findings). The logged run of the check waits until the mutation log is committed, so the tree is as committed.
- `/code-check branch` (base 603aeb5): round 1 (21:05Z) one fragile finding, the article's `number_words[n_run]` printing NA past ten checks, fixed in 4840536 and shown to fire; round 2 (21:10Z) clean; round 3 (21:14Z) clean, naming the mechanism (a guard reading more columns than it checks) and walking every place it reaches. Accepted: `recovery_refused()` with no `kind` or `coverage` column returns `logical(0)`, unreachable since the script always builds both and the fingerprint stops a design without `kind`.
- Phase 4b: mutation table 21:04 to 21:37 UTC, 83 of 83 noticed, 98 of 105 tests red, the 7 others with stated reasons; `research/recovery.md`'s paragraph rewritten from it.
- Phase 5: logged alignment check at c427d7f, tree as committed, PASS (21:38 UTC); its log renamed `20261116_bayesian_alignment_check_recovery-log.txt` so #18's same-day log stays, and the log README names it.
- PR #30 opened 2026-11-16. Review copy: https://claude.ai/artifact/BrzRCG7oTSRZdraLEciZV4 (vignettes/occupancy.Rmd)
