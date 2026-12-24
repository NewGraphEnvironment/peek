# Plan review of the backlog sweep 2026-12-17 (#134)

Blockers raised: 0
Owner forks: 0

A Plan agent read the plan, the drafted text and the umbrella body against #135, #132, the
umbrellas of moves 12 and 13, pull requests #128 and #136 and the code batch 19 names, on
2026-12-17. Each finding was probed before it was folded.

## Findings and verdicts

1. **Gap: the shared unit key is missing from batch 19's Touches.** `records_unit_key()`
   (`R/records-columns.R:52`) pastes text and is the unit key of `pk_history_build()`,
   `pk_effort_tally()`, `pk_history_units()` and `pk_records_check()`, which also pastes its own
   keys (`:124`, `:128`). Confirmed by grep. Folded: `R/records-columns.R`,
   `R/pk_records_check.R` and `tests/testthat/test-pk_records_check.R` added; no lane changes
   (move 15 already clashes with moves 12, 13 and 14).
2. **Scope: `R/pk_events_group.R` will have no text key left.** Move 12's parked plan ranks the
   events group's keys with `text_rank()`. Confirmed on its branch's `task_plan.md`. Folded: the
   file and its test leave batch 19's Touches, and the text says the key is move 12's.
3. **Acceptance: three of the listed paste lines join integers, not text**
   (`R/pk_history_build.R:291`, `R/pk_history_units.R:214`, `R/pk_history_times.R:134`).
   Confirmed by reading them. Folded: findings.md lists the text keys a two-spelling name reaches.
4. **Assumption: "no gate" assumed every fix is a key alone.** `pk_history_units()` returns the
   pasted label as `site`, and `records_unit_key()` is also a message's text, so holding two
   spellings as one name chooses which spelling is shown. Folded as batch 19's gate, with the
   first spelling as `unique()` keeps it as the default; headless becomes `—`. A question for
   the move's own plan gate, not for this sweep, so not under `## Open decisions`.
5. **Ordering: pull request #128 edits four of batch 19's files.** Confirmed by its file list.
   Folded: the batch text says to merge `main` in first wherever it has merged.
6. **Ordering: moves 13 and 14 add steps batch 19 cannot cover.** Folded: one sentence in
   batches 17 and 18 says their new step keys names the way batch 19 settles.
7. **Acceptance: "move 13 edits two" is three** (`R/pk_history_build.R`, `R/pk_effort_tally.R`,
   `R/pk_history_units.R`). Confirmed against batch 17's Touches. Folded everywhere it appeared.
8. **Acceptance: "one site counted twice" says more than #135 measured.** The reproduction's
   20 rows are one site listed twice on each day, the days summed unchanged. Folded:
   "lists one site twice on each day".
9. **Acceptance: the Order row's "the same steps move 12 makes safe" overstates.** Move 12 does
   not touch `pk_history_units()`. Folded: the row names the shared key and what moves 12 and
   13 edit.
10. **Ordering: #132 follows more than pull request #136.** Pull request #128 also adds to
    `research/lessons.md`, and every branch adds a lesson at its archive. Confirmed by its file
    list. Folded in the Verified paragraph and the Singles line.
11. **Nit: findings.md listed four of pull request #136's files.** Folded.

Checked and held, by the review: the placement of #135 in a move other than move 12, the order
12, 15, 13, the 32/32 count with #134 exempt, no closure, and the public-repo text.

## Files the plan names

planning/backlog.md
planning/active/findings.md
R/records-columns.R
R/pk_records_check.R
R/pk_history_build.R
R/pk_effort_tally.R
R/pk_history_units.R
R/pk_history_times.R
R/pk_events_group.R
R/recovery.R
data-raw/recovery_mutate.R
