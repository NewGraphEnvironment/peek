# Progress — Backlog move 6: Estimator inputs from records (#71)

## Session 2026-12-01

- Plan-mode exploration — phases approved by user (split: #55 here, #79 then #59 their own PRs;
  functions of their own; sun-anchored time with mean solar as the alternative)
- Created branch `71-backlog-move-6-estimator-inputs-from-rec` off origin/main; claimed #71
- Scaffolded PWF baseline from issue #71 with approved phases
- Next: start Phase 1

## Phases 1-3 and 6, 2026-12-01

- Phase 1: the two works (Vazquez et al. 2019, Nouvellet et al. 2012) added to the group
  library with a note each holding the abstract; no PDF could be had by script (Wiley and the
  KNAW repository refuse a script; Nouvellet is behind a subscription). Read from the abstracts
  and activity 1.3.4's `transtime()`; written into `research/records.md`. Commit e42b7da.
- Plan review folded (13 findings, 1 blocker: average anchoring maps to the mean anchors, not
  pi/2, so the mean's rows are named: every timed detection in the survey). `review-plan.md`.
- Phase 2: 18 tests red first, b08db49. Phase 3: `pk_history_times()`, `records_steps`, refs
  rows, 92dc1b4; three stale NEWS.md rows dropped from the references record (the release's
  NEWS cites no work; the test failed on main, unseen by CI since it skips without research/).
- Whole suite at 92dc1b4: 565 tests, 0 failed, 1 skipped (goccu at 23 samples), 31 minutes on
  this machine (04:36Z to 05:07Z). Bundle tests ran under R 4.5.2, the bundles' R: no digest moved.
- Phase 6: #59, #79 and #71's bodies carry the gate decisions; backlog carry line, bcbbc8d.
- Tests strengthened for the mutation rows: output order, two NA events, no warning on
  non-detections, the NOAA tolerance made absolute (testthat 3e ignores `scale =`).
- Next: Phase 4 docs, Phase 5 mutation rows, /code-check branch.
