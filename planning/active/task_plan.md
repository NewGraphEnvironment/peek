# Task: Backlog sweep 2026-12-26 (#164)

**If we do it:** this repo's `planning/backlog.md` places every open issue in a move again, so the next move can be started. **If we never do:** the issues filed since the last sweep stay in no move, and nothing starts them.

A backlog sweep, run as planned work (`/backlog-sweep`, "At scale the sweep is planned work"). Its plan session runs the sweep's steps 0 to 4 and parks the report as its plan. The report goes to the owner, whose yes is the go. The build then writes `planning/backlog.md`, files the umbrella issues, comments each agreed closure's reason, and opens one pull request that closes this issue and the agreed closures when it merges. A no closes this issue, with the owner's words as its comment, and the next sweep reads them.

Start it with `/planning-init <this issue> park review`.

Sweep: 2 moves, 2 batches, 0 closures, 28/28 placed

## Decided at the gate

Explored and drafted on 2026-12-26 in a session a coordinator dispatched, with no plan gate in its
pane: parked for the coordinator's plan gate. Mechanism decided in the draft:

- #162 and #161 are two moves, not one. They share the mutation table and the notes but no code: one
  changes the Wildlife Insights reader, the other adds a step after every reader. Two small pull
  requests are easier to review, and #162 need not wait for what #161 waits on.
- Each issue is its own umbrella, as #151 is for move 17, so no umbrella is filed.
- Move 19 waits on move 14 (the review narrowed the reason): pull request #163 moves the reading of what
  a survey unit says of a taxon into one helper, which #161's first option would edit and its second
  would be tested against, and #163 is nearly in. Every other shared file is a
  clash and not a wait: whichever merges second brings `main` in.
- The singles stay singles. Four are free now that were waiting at the last pass or read as waiting:
  #27, #137, #139's helper option, and #99 as before.
- No new research issue: the two files the research check flags that no earlier pass settled are in
  #132, and `research/recovery.md` is in #65.
- The report counts 0 closures, so the coordinator's plan gate may pass it without the owner's go.

## At the resume, 2026-12-26

Pull request #163 (move 14) merged after the park, so what the report below says of it is as it was
then. `main` is at `4198f48` (peek 0.9.0): move 14 is ticked, #59 and #131 are closed, 26 issues are
open, and move 19 is free as move 18 is. #160 (move 17) is still open. #161's probes gave the same
answers there, and the sentences of #99 and #137 still stand. No issue was filed since the freeze. The
comment on #161 below is reworded for the merge.

## The report

### Proposed closures

None. unmarked 1.5.2 is still CRAN's latest (#51), and the issues built in open pull requests (#59 and
#131 in #163, #151 in #160) close when those merge.

### The moves and their batches

- **Move 18, umbrella #162, batch 22: pictures filed under the wrong deployment** (#162). A correction
  that leaves out a run of one deployment's pictures, by its first and last file name, so pictures of
  one camera also filed under another stop counting twice. It waits on nothing. Its gate: the
  fix's field name and whether one deployment may have two runs, since callers keep their fixes in files
  of their own, and whether a check that finds the case comes with it. Model `opus`: code with design choices. Headless: no, its gate has questions.
- **Move 19, umbrella #161, batch 23: several taxa read as one species** (#161). Bull trout and Dolly
  Varden, say, read as one where crews could not tell them apart. It waits on move 14. Its gate: which
  of the issue's three options, the second suggested (a function beside the readers, records in and
  records out), and the function's name. Model `opus`: a new exported function with design choices.
  Headless: no, its gate has questions.

**Move 18 can start now.** Moves 14 and 17 are built and in open pull requests.

### Ranked top three

1. #151, move 17, by finishing pull request #160: its checks passed, and the check step fell from 56
   minutes on `main` to 25 on one run and 15 on another. It conflicts with `main` in one log directory's
   README, so it needs `main` merged in. Every later pull request gains from it.
2. #59, move 14, by merging pull request #163 once its package check ends: it opens move 19. The two pull
   requests conflict with each other in that same README only.
3. #162, move 18: free now, and nobody can correct the case without editing the bundle by hand.

First among the singles is still #99, one sentence in the public removal article and in
`research/recovery.md`. No failure recurred since the last pass, so nothing is promoted.

### The waits, and what claimed branches build

No move waits on anything outside the backlog. Moves 14 and 17 are claimed, each on its pull request's
branch, and neither branch's diff or plan names #161 or #162. No member was dropped from a move, and
every batch not ticked is in an open move.

### The lanes the pass makes

Five new clashes. Move 19 with 14 is ordered, 19 waiting on 14. The rest are UNORDERED and add no wait,
since neither move needs the other's code: 14 with 18 (`research/records.md`,
`data-raw/recovery_mutate.R`, `NEWS.md`); 17 with 18 (that script and its log directory); 17 with 19
(those and `CLAUDE.md`); and 18 with 19 (the script, its logs, `research/records.md`, `NEWS.md`). 14
and 17 clash as before.

Both open pull requests are a move's own, so neither is compared as one no move owns.

### Research issues and umbrellas

No research issue, and no umbrella to file. One comment on each new umbrella, since neither body has
its batch's warnings:

On #162:

> Move 18 of `planning/backlog.md`: read batch 22 there before planning. It names what this fix meets in
> the reader: two runs in one deployment, a picture that is several rows, file names that start again,
> a `timestamp` fix on the same deployment, and whether `attr(x, "dropped")` lists the run.

On #161:

> Move 19 of `planning/backlog.md`: read batch 23 there before planning. Move 14 has merged (pull
> request #163), so this move can start. The helper it added, `history_state()`, already reads caught,
> cannot say and not caught over several names, but gives no counts, and differs from this issue's rule
> in the cases the batch names.

### The placed count

Frozen set: 28 open issues. Batched 4 (#59, #151, #161, #162), singles 21, umbrella 1 (#131, in the
Moves table), track 1 (#9), and this sweep's own issue (#164), named only in the `**Verified:**`
paragraph. None closed, none transferred, none left open in a ticked batch. The coverage check on the
draft names only #164.

public repo: the file will be scanned before writing.

## Phase 1: Write the pass

- [x] Merge `origin/main` into this branch first, whatever has landed
- [x] The sweep's step 0 again (`NWO`, `VIS`, `T`); write `findings.md`'s `## Frozen set` to
  `$GD/backlog_frozen.txt` every time, replacing whatever file is there (an earlier run's set must
  not stand), and refuse when that section is missing or empty
- [x] The sweep's step 5: re-list against the frozen set, and leave each `GO-NEW` for the next pass. List
  the open pull requests too, since the re-list reads issues only
- [x] Write `planning/backlog.md` by applying `planning/active/backlog_draft.patch` with `git apply`. It
  applies after move 14 is ticked. Once move 17 is ticked `git apply` refuses it whole: run
  `patch -p1 < planning/active/backlog_draft.patch`, add the rows of moves 18 and 19 (the one hunk that
  fails) by hand under move 17's, keep `main`'s tick, and delete the `.rej` and `.orig` files. Run the
  research check again and write the counts it prints, in the paragraph and, for `research/records.md`,
  in batch 22 too. Then change only what has merged since, the paragraph's count of open issues, its
  "moves 14 and 17 open" and its sentence on the two pull requests included. If a pull request has
  merged and `main` has not ticked its move, tick it as the merge step does,
  naming the file `planning/backlog.md`:
  - #163 merged: move 14 is ticked by its merge, and #59 and #131 are written as closed since the
    report; the paragraph and batch 23 say it merged; move 19 stays `open` with `14` in `waits on`, which
    reads as free once 14 is ticked; #132's bullet loses that wait; and the comment on #161 says move 14
    has merged and move 19 can start, in place of "It waits on move 14 (pull request #163)"
  - #160 merged: move 17 is ticked, and #151 is written as closed since the report; the paragraph and
    #132's bullet say so
- [x] The coverage check with `SWEEP_ISSUE=164`, then step 6 with `UMBRELLAS=0` and the public scan
- [ ] `/code-check` on the written file, before anything is posted
- [ ] Step 7: post the two comments above on #162 and #161; no umbrella to file and no closure to
  comment; run the tick check on a copy, the lanes and the model check
- [ ] Step 8 on this branch, never the default branch
- [ ] `/code-check` after the last edit to `planning/backlog.md`
- [ ] `/planning-archive`, then `/gh-pr-push`, the PR body carrying `Closes #164` outside any code
  span, and no closing word before another issue

## Validation

- [ ] No code changes (`planning/backlog.md` only): the suite is not run here, and the pull request's check runs it
- [ ] `/code-check` clean (once over the branch with `/code-check branch`)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

The coverage check prints `COVERAGE: all 28 frozen issues placed` (#164 exempt); the tick check
prints `TICK: every open move ticks cleanly on a copy`; the lanes print the six clashes above, fewer
where a move has merged (three, with move 14 merged); the model check names no move outside the rubric; the public scan prints
`SCAN: clean`.
