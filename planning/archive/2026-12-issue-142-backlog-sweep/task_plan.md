# Task: Backlog sweep 2026-12-18 (#142)

**If we do it:** this repo's `planning/backlog.md` places every open issue in a move again, so the
next move can be started. **If we never do:** the issues filed since the last sweep stay in no
move, and nothing starts them.

A backlog sweep, run as planned work. Its plan session runs the sweep's steps 0 to 4 and parks
the report as its plan. The build then writes `planning/backlog.md` and opens one pull request
that closes this issue when it merges. A no closes this issue, with the owner's words as its
comment, and the next sweep reads them.

Sweep: 0 moves, 0 batches, 0 closures, 33/33 placed

## Decided at the gate

Explored and drafted on 2026-12-18 in a session a coordinator dispatched, with no plan gate in its
pane: parked for the coordinator's plan gate. Mechanism decided in the draft:

- #137 is a single, after pull request #136. That pull request edits the three files #137
  corrects and corrects none of its claims; an edit on `main` now would meet it in the same lines
  of `research/dependencies.md`. No open batch edits any of the three files.
- #139 is a single. No open batch edits the fits, and a term or a coded refusal in
  `pk_fit_occupancy()` costs occupancy's logged run, which no open move pays for. #107 and #38
  edit the same fit, but whether each of the three is built is its own gate, and the owner kept
  #38 a single (2026-11-26); so they are named beside each other, not batched. Which option to
  build is the owner's, at #139's own plan gate, and this pass decides nothing about it.
- #137 and #132 are not made a batch: both wait on pull request #136, but they share no file, no
  setup and no run, so one pull request for both saves nothing.
- The build adds a fourth option and its measurement to #139's body: `unmarked::occu()`, which
  peek already wraps, fits the random intercept the issue asks for (`findings.md`, "#139's body,
  as drafted"). It changes what someone would build, so it belongs in the body.
- The Plan review's eight corrections are folded (`review-plan.md`): #139's cost by option and the
  singles beside it, the order of the top three, and the drafted text for #139's body among them.
- No new research issue: each file the research check flags is in an issue (#65, #132), in pull
  request #136 (`research/dependencies.md`), or was left by the owner's word at an earlier pass
  (the two alignment files).

## The report

### Proposed closures

None. No issue's asks were met since the last pass: nothing under `R/`, `tests/`, `vignettes/` or
`data-raw/` changed from `711c941` to `9b3d87d`, unmarked 1.5.2 is still CRAN's latest (#51), and
the two issues built in open pull requests (#121 in #128, #15 in #136) close when those merge.

### The moves and their batches

No new move or batch, and no existing row changes. Moves 13 (#130), 14 (#131) and 15 (#140) stand
as they are: move 15 is planned and parked on its branch, move 13 waits on pull request #128 and
on move 15, and move 14 waits on move 13.

Singles added:

- **#137**, three stale claims in the research notes and `CLAUDE.md`. Model `sonnet`:
  well-specified prose edits. After pull request #136.
- **#139**, a survey that visits the same place in several years. Model `fable then opus`: the
  choice of backend is the hard part. Its gate is the owner's.

### Ranked top three

1. #121, by finishing pull request #128: built, and in conflict with `main` in `NEWS.md` and
   `research/lessons.md`. Move 13 waits on it, and #126 and #132 follow it. First, because it and
   move 15 both edit `R/pk_history_times.R`, its test, `data-raw/recovery_mutate.R` and `NEWS.md`,
   so merging it after move 15 may widen the conflict.
2. Move 15 (#140, Latin-1 names): planned, reviewed and parked, no code yet. Move 13 waits on it
   too. It can start beside the first, and whichever merges second brings `main` in.
3. #15, by finishing pull request #136: it conflicts with `main` in `research/lessons.md` only.
   Its merge frees #137, and #132 once #128 has merged too.

No failure recurred since the last pass, so nothing is promoted. #99 (one sentence in the removal
article and in `research/recovery.md`) waits on nothing and can start at any time.

### The lanes the pass makes

None. `backlog_moves.sh lanes` prints the same lines on the draft as on the file now.

### Research issues and umbrellas

None to file.

### The placed count

Frozen set: 33 open issues. Batched 5 (#59, #122, #123, #125, #135), singles 23, umbrellas 3
(#130, #131, #140 in the Moves table), track 1 (#9), and this sweep's own issue (#142), named only
in the `**Verified:**` paragraph. None closed, none transferred, none left open in a ticked batch.
`backlog_moves.sh unplaced` on the draft names only #142.

public repo: the file and the umbrella bodies will be scanned before writing.

## Phase 1: Write the pass

- [x] The sweep's step 0 again (`NWO`, `VIS`, `T`); write `findings.md`'s `## Frozen set` to
  `$GD/backlog_frozen.txt` every time, replacing whatever file is there (an earlier run's set
  must not stand), and refuse when that section is missing or empty
- [x] The sweep's step 5: re-list against the frozen set, apply each `GO-CLOSED`, leave each
  `GO-NEW`; write `planning/backlog.md` from `findings.md`, "The pass's text, as drafted",
  re-reading each sentence about a pull request or move 15 against its state that day; the
  coverage check with `SWEEP_ISSUE=142`. Then step 6 with `UMBRELLAS=0`, and the public scan
- [x] Step 7: no umbrella to file and no closure to comment; run the tick check on a copy, the
  lanes and the model check
- [x] Edit #139's body: add the text in `findings.md`, "#139's body, as drafted", after its third
  option, keeping the three options it has
- [x] Step 8 on this branch, never the default branch
- [x] `/code-check` after the last edit to `planning/backlog.md`
- [x] `/planning-archive`, then `/gh-pr-push`, the PR body carrying `Closes #142` outside any
  code span

## Validation

- [x] Tests pass (no code changes: `planning/backlog.md` only)
- [x] `/code-check` clean (once over the branch with `/code-check branch`)
- [x] PWF checkboxes match landed work
- [x] `/planning-archive` on completion

The coverage check prints `COVERAGE: all 33 frozen issues placed` (#142 exempt); the tick check
prints `TICK: every open move ticks cleanly on a copy`; the lanes match the file before the pass;
the model check names no move outside the rubric; the public scan prints `SCAN: clean`.
