# Plan review — #22

Background `Plan` agent, spawned 2026-11-16T20:38:21Z against `task_plan.md` at e79e907 and the Phase 1–2 edits then in the tree; report delivered by message and written here by the session. Each finding was probed before it was acted on.

| # | class | finding | verified | disposition |
|---|---|---|---|---|
| 1 | Blocker (ordering) | Phase 2 cannot be green: the digest and the fingerprint's `flags` move, so the bundle tests fail until the logged run; the mutation table's baseline runs the whole suite (`recovery_mutate.R`, "the tests with no mutation: they must pass") and would stop | yes: suite 103/105 at 20:43 UTC, the two bundle tests | already reordered: logged run, then mutation table (findings, "Order of the long runs") |
| 2 | Gap | "a check run on some fits only…" is turned red by no row | yes by arithmetic: `harness-not-run-zero` never takes the NA branch there | row `harness-share-over-ran` added (`failed / ran`: 0.5 for 0.25) |
| 3 | Gap (scope) | prose the plan missed: bayesian_alignment.md `:11`, `:42`, `:314-320`, the `bar_refuses` row text, body cites `R/recovery.R:114`, `recovery_run.R:88`, `R/recovery.R:79` (the check reads only the table's cell); recovery.md `:110-112`, `:117`, `:200-204`; the article's "No check flags a small survey…", "pass every check", "fail a check" | yes (grep) | added to Phases 4 and 5 |
| 4 | Gap (acceptance) | the issue's own test, `gof` NA on a real `nsim = 0` run, is not in the plan | yes (issue body's Plan) | added to the standard-design loop in `test-recovery-occupancy.R`; `recovery_refused()` also held on the bundle |
| 5 | Assumption | `n_pages` counts citations, not distinct pages | to check at Phase 5 | plan reworded: re-pin to the new count |
| 6 | Assumption | a quote mark within `near` of a page citation fails the check; no new 3-decimal number outside the CSVs | noted | write `not run` in backticks in the review file |
| 7 | Assumption | `bar_errors_left_out` turns `aligned` on the refusal, but its anchors do not include the rule | yes | third anchor: the `recovery_refused()` rule line |
| 8 | Ordering | merge `origin/main` before the long runs; add the bundle `.rds` and `research/recovery*.csv` to the conflict list and resolve them by re-running | `origin/main` at 603aeb5, no new commits at 20:5x UTC | merge before the logged run; list extended |
| 9 | Ordering | same-day log names overwrite #18's evidence | yes: README asks for a sequence number | `20261116_02_…` names; the alignment check's own log renamed or run after UTC midnight |
| 10 | Assumption | a small-`reps` copy may refuse for missing the bar, not for errors | n/a | already done that way: the block evaluated on crafted summaries (findings) |
