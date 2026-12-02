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

## Phases 4-5 and the branch review, 2026-12-01 (UTC 2026-12-02)

- Phase 4: NEWS (a development heading and one bullet), the overlap article's assumption
  bullet, CLAUDE.md, research/references.md counts, 0f12c10. Article rendered locally.
- Phase 5: 25 mutation rows plus `records-steps-missing`, 5b08834; alignment check PASS, 7e40b83.
- `/code-check branch`, five rounds (review-round1.md to review-round5.md):
  1. research prose said the sun is taken at noon only (a8c15c2);
  2. numeric site codes became "1e+05"; prose said a pre-dawn detection takes the previous
     evening's sunset (b195f74);
  3. radix sort aborted on text of unknown encoding; help page said every detection sets the
     means (9fe57ce, with enc2utf8());
  4. inside round 3's fix: enc2utf8() writes escapes in a C locale; text now ordered from a
     bytes-marked copy, events told apart by number (9f7395c);
  5. the enumeration round (every call on a caller's value, every copied number): inside
     round 4's fix, the output order went untested once groups kept input order (5ba5e9e).
- Filed #118: the same encoding defect in `pk_history_build()` and the other steps after the read.
- Next: the 29 mutation rows by id, then a narrow round 6 over 5ba5e9e, then the verdict.

## The host fold, 2026-12-02

- The tree scan found a host name in this file (a measured run's machine); the branch was unpushed, so
  the fix was folded into the commit that wrote it, which rewrote every later commit. The shas
  cited here and in the round files are re-pointed. The two logs keep the commit each ran at,
  before the fold; the same trees are now:
  `3d95c60` is `6da2c64` (Mutation rows for the polar labels, the names and)
  `6354531` is `5b08834` (Mutation rows for pk_history_times() and records_s)
