# Plan review (#2)

A Plan subagent read `task_plan.md` at the baseline (`42d052f`) against the issue, the code
and the first-user repo's scripts, 2026-11-16. It ran nothing. Its findings, condensed, each with what
was done. It read the plan before `research/records.md` existed.

| # | kind | finding | verdict | what was done |
|---|---|---|---|---|
| 1 | Blocker | "One row per survey unit and taxon" contradicts events: a deployment with 500 images of one species needs 500 rows | right | `research/records.md`, "What a row is": a unit has one row per detection where the source records the instant. Reported to the owner as a refinement of gate decision 2 |
| 2 | Blocker | 0, `NA` and "not surveyed" cannot be told apart; implied absence is wrong for pike (species not assayed), the weir (species not counted in a season) and electrofishing (blocked codes; `nfc` against `no_record`) | right | The three-state table in `research/records.md`: a no-taxon row carries 0 or `NA`, and a reader writes an `NA` row for a taxon a unit could not assess. Tested in Phase 5 |
| 3 | Blocker | The plan's claim that no `recovery_sources` file changes is false: a new file under `R/` must be listed in `R/recovery.R`, which is an occupancy source, so the digest moves | right; reproduced from `test-recovery-bundle.R:13-18` and `R/recovery.R:140-147` | Each new file is added to `recovery_sources_none` as it lands; `data-raw/recovery_run.R` and the mutation table are re-run in Phase 6. Until then `test-recovery-bundle.R`'s digest line is red, knowingly |
| 4 | Gap | No column for a deployment; what a history's row is differs by source; `survey` undefined | partly | A deployment is a `visit`, so a swapped camera is two visits at one site. `pk_history_build(visit =)` takes `"visit"` (rows are sites), `"replicate"` (rows are site and visit: pike, passes) or a length in days. One survey per call. Position-by-season units are the Wildlife Insights reader's |
| 5 | Gap | Three-level eDNA: which level is the column | right | Sample is `visit`, PCR is `replicate`; `"visit"` collapses a sample's PCRs, `"replicate"` keeps them. The sites x samples x replicates array is #11's |
| 6 | Gap | Events, effort and history underspecified (window units, ties, rows with no time, effort from `start`/`end` or `effort`, week start, anchoring, column order, time zones) | right | Each is stated in the function's documentation and held by a test: minutes; a gap equal to the window splits; ISO weeks from Monday in UTC; calendar periods anchored to the survey's first day; columns ordered by `start`, then as given; times must be UTC |
| 7 | Acceptance | `pk_fit_occupancy()` takes a matrix of 0, 1, `NA`, matches `site` by position, ignores dimnames; `identical()` against a simulated history fails on attributes | right | The history returns site names as rownames in a stated order; the round trip compares after `unname()` and dropping `truth` |
| 8 | Acceptance | The round trip cannot see: events at all, the taxon filter, blocked against absent, the shared `NA` convention, `missing = 0`, duplicate detections, label sort, row order, midnight and handover | right | The fixture gains `missing > 0`, two taxa, shuffled rows, more than ten visits and repeated detections; each function also has direct tests with answers worked by hand. The plan's "the pipeline's known answer" is the history's |
| 9 | Ordering | Phases 2 to 5 depend on the columns | moot | Phase 1 closed with no open question |
| 10 | Scope | Neither done nor deferred by name: the Camtrap DP and Darwin Core mapping, split image files, `occupancy_by_days.R`, who clips deployments into seasons | right | Deferred by name in Phase 7: the mapping to #5, the other three to the Wildlife Insights reader's issue. `occupancy_by_days.R` read: one calendar window per project, which the day-length visits follow |
| 11 | Assumption | Mutation rows fit non-model functions; a test left on the "no row turned red" list needs a reason in `research/recovery.md`; public docs must not cite the course; the article needs an `articles:` section | right | Added to Phase 6. No documentation names the course; the two defects it carried are described as rules, not as its errors |

Not checked by the reviewer: the knowledge and crate claims in `findings.md` (the knowledge
claim was reproduced separately from its `origin/main`; the crate claims are the Explore
agent's and are re-read in the crate issue).
