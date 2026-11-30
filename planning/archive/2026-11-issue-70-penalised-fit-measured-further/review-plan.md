# Plan review for #70 (Plan agent, spawned 2026-11-28T22:29Z, read the plan and 6d27cdc)

Its report came back as reply text; condensed here with a verdict on each, probed against the tree
at 1b7ca60 (Phase 2 landed while it read).

| id | finding | verdict |
|---|---|---|
| Q1 | stand-in dropped `control`; fix right; nothing else drifted | agreed (shown red/green in findings) |
| Q2 | bootstrap's update() keeps `control` (run) | agreed |
| O1 | worker counts fixed in runs_list.tsv at the commit, not at launch | true: counts set in the row before the run's commit; Phase 3 text changed |
| G1 | workers must load_all before unserialising closures; rebuild designs | done in 1b7ca60 (load_all, then `make_designs()` on each worker) |
| G2 | globals and printed lines on workers | done in 1b7ca60 (export, sink per design, printed in order; logs compared) |
| G3 | the mutation row breaks the fit, not just the penalty (`back` still built from the form) | true: row changed to `design_search()` returning the design as written |
| G4 | test changes only a site covariate; p's form over visits made untested | taken: a visit covariate with visits missing added; write-up limits a shift to designs with an intercept |
| G5 | call guard at 2 x reps would stop the run | done in 1b7ca60 (4 x reps) |
| G6 | ratio's margin needs a formula fixed before the run | done in 1b7ca60 (delta method, in the script) |
| G7 | "small or rare" ambiguous | done: either holding suffices (`any`), shown on planted cases |
| G8 | failed fits and per-survey storage | done: a survey counts only with both fits; refit errors counted; per-design summary only |
| G9 | full bootstrap run undefined; ML rows stamped bootstrap; counter from workers | full defined and `not_inverted` returned in 1b7ca60; ML rows now say hessian |
| G10 | recovery_tables.R refuses new sources | Phase 4 |
| G11 | recovery.md "Two limits" bullet says raw columns; factor wording | Phase 4 |
| G12 | upstream stub needs reprex, versions, lines, the sure hang; no fork exists | Phase 4: stub in the conventions repo, led by the hang |
| G13 | logs README | Phase 4 |
| A1 | a fit with convergence != 0 hangs nonparboot forever | taken: such a fit is not bootstrapped, its Hessian left NULL and counted |
| A2 | wall time is the slowest design's | measure a short covariates bootstrap before launch |
| A3 | optimHess ignores control | taken: control passed |
| A4 | vecLib threads | the serial/worker comparison is the check; not changed |
| Acc1 | ML rows of the three form designs move too | Phase 3's list changed |
| Acc2 | runs_compare.R sees no CSV | Phase 3: compare the CSVs against origin/main by row |
| Acc3 | loop's sd 2.5 means equal recovery_run's | taken as a guard |
| Acc4 | overlap with the boundary check; cost per survey | overlap count added; cost from the log in the write-up |
