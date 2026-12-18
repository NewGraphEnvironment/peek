# Task: Backlog sweep 2026-12-17 (#134)

**If we do it:** this repo's `planning/backlog.md` places every open issue in a move again, so the
next move can be started. **If we never do:** the issues filed since the last sweep stay in no
move, and nothing starts them.

A backlog sweep, run as planned work. Its plan session runs the sweep's steps 0 to 4 and parks
the report as its plan. The report goes to the owner, whose yes is the go. The build then writes
`planning/backlog.md`, files the umbrella issues, comments each agreed closure's reason, and opens
one pull request that closes this issue and the agreed closures when it merges. A no closes this
issue, with the owner's words as its comment, and the next sweep reads them.

Sweep: 1 moves, 1 batches, 0 closures, 32/32 placed

**At the go (2026-12-18 UTC):** move 12 merged in pull request #138 (v0.4.1) while this plan was parked, closing #118 and #129; both go to `## Closed and transferred`. #135's two failures were measured again on `main` at `711c941` and stand; #135's body gained a section after the park (the same split in the shared unit key, `history_short()` and the place key, and a Latin-1 session's `text_order()`), every file of it already in batch 19's Touches, so the batch text names it. #137 and #139, filed since the report, are left for the next pass. Move 15's umbrella is #140.

## Decided at the gate

Explored and drafted on 2026-12-17 in a session a coordinator dispatched, with no plan gate in its
pane: the coordinator's plan gate never passes a sweep, and the owner's yes to the report below is
the go. Mechanism decided in the draft, each named in the report:

- #135 joins a move of its own (move 15, batch 19), not move 12: move 12's plan found it and left
  it out as no radix sort, and an issue split from a move joins a move other than that one.
- #132 is a single, like #65 (the other research file to consolidate): it shares no file or
  setup with any batch.
- The Plan review's corrections are folded (see `review-plan.md`): batch 19's Touches gains the
  shared unit key's file and the record check, loses the events group (move 12's), and its gate
  is the one question the review found: which spelling a merged name carries.
- No new research issue: the files the research check flags are each already in an issue (#65,
  #132), in pull request #136 (`research/dependencies.md`), or were left by the owner's word at
  earlier passes (the two alignment files).

## The report

### Proposed closures

None. Every open issue still has an open ask: nothing under `R/` or `vignettes/` changed since the
last pass verified the placed issues' premises on 2026-12-15 (`76659e2` to `71545b9`), unmarked
1.5.2 is still CRAN's latest (#51), and the two issues in open pull requests (#121 in #128, #15 in
#136) close when those merge.

### The moves and their batches

One new move, and one existing row's `waits on` changed.

- **Move 15**, umbrella to be filed (title below), model `sonnet`: "well-specified work with tests
  in place: small fixes". Lane A, waits on move 12.
  - **Batch 19, Latin-1 names in the history steps: #135.** Gate: which spelling a unit's name
    carries where one name comes in two, in what `pk_history_units()` returns and in a check's
    message (the first, as `unique()` keeps it, unless the owner says otherwise); headless: `—`.
    Why here: two failures in the steps after the read that move 12's plan found and left out
    as no radix sort, measured on `main` at `71545b9`: a Latin-1 visit or replicate label stops
    `pk_history_build()` at `as.numeric()` in `history_order()`, and in a C locale a name spelled
    in Latin-1 and in UTF-8 is split by every key built with `paste()` (an `NA` where the taxon
    was detected; `pk_effort_tally(by = "day")` lists the one site twice on each day). The unit
    key every step shares (`records_unit_key()`) and `pk_records_check()`'s keys paste text too.
    One test-and-mutation chain over the steps; no file is in a model's recovery sources, so no
    logged run. `pk_events_group()` is left to move 12, whose plan ranks its key.
    Touches: `R/records-columns.R`, `R/pk_records_check.R`, `R/pk_history_build.R`,
    `R/pk_effort_tally.R`, `R/pk_history_units.R`, `R/pk_history_times.R`,
    `tests/testthat/test-pk_records_check.R`, `tests/testthat/test-pk_history_build.R`,
    `tests/testthat/test-pk_effort_tally.R`, `tests/testthat/test-pk_history_units.R`,
    `tests/testthat/test-pk_history_times.R`, `data-raw/recovery_mutate.R`, `NEWS.md`. Pull
    request #128, open, edits four of these files: merge `main` in first wherever it has merged.
- **Move 13** (#130): `waits on` goes from `12` to `12, 15`. It cannot start before pull request
  #128 merges anyway, and move 15 edits three of its steps. Batches 17 and 18 each gain a
  sentence: their new step keys names the way batch 19 settles.
- **Singles:** #132 added (consolidate `research/lessons.md`, after the open pull requests that
  add to it, #128 and #136; model: sonnet); #15's line now says it is built, in pull request #136, open.

### Ranked top three

1. Move 12 (#129): text keys before a radix sort; in flight on its branch.
2. Move 15 (#135): the same failure class as move 12 (text beyond ASCII stops or splits the
   history steps), found again in more places since #118 was filed; one gate question with a
   default, and free as soon as move 12 merges, while move 13 waits on pull request #128.
3. Move 13 (#130): a history's calendar, once pull request #128 merges.

### The lanes the pass makes

`backlog_moves.sh lanes` on the draft (rc 0): move 15 clashes with moves 12, 13 and 14 (all
lane A). Move 15 waits on move 12; move 13 now waits on move 15 (the changed row above); move 14
already waits on move 13, so it follows move 15 too. No older batch's Touches line narrowed;
no `UNKNOWN`.

### Research issues

None proposed (see "Decided at the gate").

### The umbrella, as step 7 files it

Title: `Backlog move 15: Latin-1 names in the history steps`. The body is in `findings.md`,
"Umbrella body: move 15".

### The placed count

Frozen set: 32 open issues. Batched 6 (#118, #123, #125, #122, #59, #135), singles 21, umbrellas
3 (#129, #130, #131 in the Moves table), track 1 (#9), and this sweep's own issue (#134), named
only on the `**Verified:**` line. None closed, none transferred, none left open in a ticked
batch. `backlog_moves.sh unplaced` on the draft names only #134.

public repo: the file and the umbrella bodies will be scanned before writing.

## Phase 1: Write the pass

- [x] The sweep's step 0 again (`NWO`, `VIS`, `T`); write `findings.md`'s `## Frozen set` to
  `$GD/backlog_frozen.txt` every time, replacing whatever file is there (an earlier run's set
  must not stand), and refuse when that section is missing or empty
- [x] The sweep's step 5 (re-list against the frozen set, apply each `GO-CLOSED`, leave each
  `GO-NEW`; write `planning/backlog.md` from `findings.md`, "The pass's text, as drafted"; the
  coverage check with `SWEEP_ISSUE=134`), then step 6 (umbrella body to
  `$GD/umbrella_15.md`, `UMBRELLAS=1`, the public scan)
- [x] Step 7: file the umbrella (replace the stand-in `#9015` in the Moves row, the Order row and
  batch 19's carry line with its number), run the tick check on a copy, the lanes and the model
  check; there is no closure to comment
- [x] Step 8 on this branch, never the default branch
- [x] `/code-check` after the last edit to `planning/backlog.md`
- [ ] `/planning-archive`, then `/gh-pr-push`, the PR body carrying `Closes #134` outside any
  code span

## Validation

- [ ] Tests pass (no code changes: `planning/backlog.md` only)
- [x] `/code-check` clean (once over the branch with `/code-check branch`)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

The coverage check of step 5 prints `COVERAGE: all 32 frozen issues placed` (#134 exempt); the
tick check prints `TICK: every open move ticks cleanly on a copy`; the model check names no move
outside the rubric; the public scan prints `SCAN: clean`.
