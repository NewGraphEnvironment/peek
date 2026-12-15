# Plan review, #79 (Plan agent, 2026-12-15, spawned 15:16 UTC, in the background beside Phase 1)

Findings, each with what was done. Probed before acting.

| id | kind | finding | verdict and action |
|---|---|---|---|
| B1 | Blocker | Edits to `R/pk_history_build.R` and `records_steps` move the sources of existing mutation rows (`history-own-row-ignored` matches the `history_by_days()` call; `records-steps-missing` the old list); a run of new rows by id does not check them | Right. Phase 5 runs every row whose file is `R/pk_history_build.R`, `R/records-columns.R` or `R/pk_history_units.R` by id; `records-steps-missing` updated, and a row added that drops only the new file |
| G1 | Gap | Sharing effort by time divides by zero on a zero-length deployment, and rescales an uncut one | Already so in Phase 1: only a deployment a cut divides (which has length) is rescaled. Probed on a zero-length one: effort 0 kept. A test added |
| G2 | Gap | A detection on a cut vs. on the deployment's end | Already in code and tests; written into the plan below |
| G3 | Gap | A number in `by` formatted as `1e+05` | Already formatted value by value with `scientific = FALSE`; test passes |
| G4 | Gap | The made no-taxon row carries a detection's own column (`event` from `pk_events_group()`) | Confirmed by probe (event 1 on a `detected` 0 row). `event` is never carried; other columns by agreement, as documented |
| G5 | Gap | Label collisions for `by` | Already refused and tested; added to the plan and to Phase 5's mutation rows |
| G6 | Gap | The share counts an end to the end of its second; `pk_effort_tally()` does not | Gate decision (mechanism). The help says the two differ by that second; `min_share = 0` skips the share entirely |
| G7 | Gap | The shipped records cross no season cut | The `cuts` example uses the Wildlife Insights example, which crosses 1 April |
| A1 | Assumption | One calendar splits a week at every season cut, so `min_share` drops weeks for the calendar's reason, and each season unit has a column for every week | Gate kept one calendar. Phase 4 logs the matrix width and the short weeks the cuts make; Phase 5 files "weeks from each unit's own start" as an issue beside the days-out matrix |
| A2 | Assumption | "Midnight on the table's clock" is midnight UTC | The help says midnight UTC; research keeps the #121 caveat |
| S1 | Scope | `by` then `cuts` is refused by the `place` rule | Said in the help |
| S2 | Scope | `records_steps`' comment says each step makes an estimator's input | Reworded |
| S3 | Scope | "unit" means a survey unit and a history row | Help says "survey unit" for the table's and "unit" for a history row, defined at the top |
| AC1 | Acceptance | Two cameras named bush and road in one unit read against the plan | Visits renamed |
| AC2 | Acceptance | Tests for a zero-length deployment, an uncut deployment's effort identical, `event` after grouping | Added |
