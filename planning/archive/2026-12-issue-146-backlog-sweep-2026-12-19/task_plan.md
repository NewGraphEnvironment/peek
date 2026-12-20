# Task: Backlog sweep 2026-12-19 (#146)

**If we do it:** this repo's `planning/backlog.md` places every open issue in a move again, so the
next move can be started. **If we never do:** the issues filed since the last sweep stay in no
move, and nothing starts them.

A backlog sweep, run as planned work. Its plan session runs the sweep's steps 0 to 4 and parks
the report as its plan. The build then writes `planning/backlog.md` and opens one pull request
that closes this issue when it merges. A no closes this issue, with the owner's words as its
comment, and the next sweep reads them.

Sweep: 0 moves, 0 batches, 0 closures, 32/32 placed

## Decided at the gate

Explored and drafted on 2026-12-19 in a session a coordinator dispatched, with no plan gate in its
pane: parked for the coordinator's plan gate. Mechanism decided in the draft:

- #145 is a single. No open batch edits `R/pk_fit_occupancy.R` or `R/pk_fit_multiscale.R`. Its
  smallest remedy is help text, with no logged run; a code change costs the logged run
  of each model changed, which no open move pays for. Which remedy is enough is settled at #145's
  own plan, and this pass decides nothing about it.
- #145 is not closed, though the fit already returns what it says is missing (`states$site$site`):
  its other ask, that the help say so for `fitted`, is still open.
- The build corrects two issue bodies (`findings.md` has the text of each). #145's says nothing in
  the returned object names the kept rows, and the fit does; its two proposed remedies stay, with a
  smaller one before them and what each costs. #130's still waits on move 15, which has merged.
- No new research issue: each file the research check flags is in an issue (#65, #132), in pull
  request #136 (`research/dependencies.md`), or was settled at an earlier pass
  (the removal alignment file by the owner's word, the pattern's by the floor recorded when #64 closed).
- The Plan review's corrections are folded (`review-plan.md`). Pull request #144 merged while it
  ran, so the plan was drafted again on the `main` that holds it.

## The report

### Proposed closures

None. unmarked 1.5.2 is still CRAN's latest (#51), and the two issues built in open pull requests
(#121 in #128, #15 in #136) close when those merge. #135 and #140 closed with pull request #144.

### The moves and their batches

No new move or batch, and no existing row changes. **No move can start now:** move 13 (#130) waits
on pull request #128, and move 14 (#131) on move 13. Finishing #128 is what frees one.

Single added:

- **#145**, which sites `fitted$psi` holds where a site with no visit was left out. Model
  `sonnet`: a small, well-specified change with tests in place. It waits on nothing.

### Ranked top three

1. #121, by finishing pull request #128: built, and in conflict with `main` in `NEWS.md`,
   `research/lessons.md` and `tests/testthat/test-pk_history_times.R`. It frees move 13, and #126.
2. #15, by finishing pull request #136: it conflicts in `research/lessons.md` only. Its merge
   frees #137, and #132 once #128 has merged too.
3. #99, the one sentence in the removal article and in `research/recovery.md`: the article is
   public, and it waits on nothing. #145 waits on nothing either.

No failure recurred since the last pass, so nothing is promoted.

### The lanes the pass makes

None. `backlog_moves.sh lanes` prints the same line on the draft as on the file now: moves 13 and
14 clash, and 14 waits on 13.

### Research issues and umbrellas

None to file.

### The placed count

Frozen set: 32 open issues, listed after pull request #144 merged. Batched 4 (#59, #122, #123,
#125), singles 24, umbrellas 2 (#130, #131 in the Moves table), track 1 (#9), and this sweep's own
issue (#146), named only in the `**Verified:**` paragraph. None closed, none transferred, none left
open in a ticked batch. `backlog_moves.sh unplaced` on the draft names only #146.

public repo: the file and the umbrella bodies will be scanned before writing.

## Phase 1: Write the pass

- [x] Merge `origin/main` into this branch first, whatever has landed
- [x] The sweep's step 0 again (`NWO`, `VIS`, `T`); write `findings.md`'s `## Frozen set` to
  `$GD/backlog_frozen.txt` every time, replacing whatever file is there (an earlier run's set
  must not stand), and refuse when that section is missing or empty
- [x] The sweep's step 5: re-list against the frozen set, leave each `GO-NEW`, and write
  `planning/backlog.md` from `findings.md`, "The pass's text, as drafted". Change it only for what
  has merged since, and drop no merged move's row or batch:
  - #128 merged: #121's bullet leaves Singles for a "Closed since" line; move 13's state becomes
    `open` (by `main`'s own edit or step 8's `unwait`); #126's and #132's bullets lose that wait;
    the paragraph's sentences on #128 and on no move being free are written again.
  - #136 merged: #15's bullet leaves Singles for a "Closed since" line; #137's and #132's bullets
    lose that wait; the paragraph's sentence on #136 and the words of `research/dependencies.md`
    are written again.
- [x] The coverage check with `SWEEP_ISSUE=146`; then step 6 with `UMBRELLAS=0`, and the public
  scan, run as well on the two issue bodies as drafted
- [x] Step 7: no umbrella to file and no closure to comment; run the tick check on a copy, the
  lanes and the model check
- [x] Edit #145's and #130's bodies as `findings.md` says (`gh issue edit --body-file`), each read
  again first; #130's only if #128 is still open, else with that wait dropped too
- [x] Step 8 on this branch, never the default branch
- [x] `/code-check` after the last edit to `planning/backlog.md`
- [x] `/planning-archive`, then `/gh-pr-push`, the PR body carrying `Closes #146` outside any
  code span

## Validation

- [x] Tests pass (no code changes: `planning/backlog.md` only)
- [x] `/code-check` clean (once over the branch with `/code-check branch`)
- [x] PWF checkboxes match landed work
- [x] `/planning-archive` on completion

The coverage check prints `COVERAGE: all 32 frozen issues placed` (#146 exempt); the tick check
prints `TICK: every open move ticks cleanly on a copy`; the lanes match `main`'s file after the
merge; the model check names no move outside the rubric; the public scan prints `SCAN: clean`.
