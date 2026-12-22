# Task: Backlog sweep 2026-12-22 (#149)

**If we do it:** this repo's `planning/backlog.md` places every open issue in a move again, so the next move can be started. **If we never do:** the issues filed since the last sweep stay in no move, and nothing starts them.

A backlog sweep, run as planned work (`/backlog-sweep`, "At scale the sweep is planned work"). Its plan session runs the sweep's steps 0 to 4 and parks the report as its plan. The report goes to the owner, whose yes is the go. The build then writes `planning/backlog.md`, files the umbrella issues, comments each agreed closure's reason, and opens one pull request that closes this issue and the agreed closures when it merges. A no closes this issue, with the owner's words as its comment, and the next sweep reads them.

Start it with `/planning-init <this issue> park review`.

Sweep: 0 moves, 0 batches, 0 closures, 33/33 placed

## Decided at the gate

Explored and drafted on 2026-12-22 (UTC) in a session a coordinator dispatched, with no plan gate
in its pane: parked for the coordinator's plan gate. Mechanism decided in the draft:

- #148 is a single: pull request #150, opened while this pass was being drafted, builds and closes
  it. The first draft made it a move with #126; the Plan review found the pull request, and the
  move is gone.
- #126 stays a single. It now follows two pull requests, #128 and #150, and its bullet carries the
  two questions its body leaves open, for its own plan. This pass decides neither.
- No new research issue: each file the research check flags is in an issue (#65, #132), in pull
  request #136, or was settled at an earlier pass.

## The report

### Proposed closures

None. unmarked 1.5.2 is still CRAN's latest (#51), and the three issues built in open pull requests
(#121 in #128, #15 in #136, #148 in #150) close when those merge.

### The moves and their batches

No new move or batch, and no existing row changes. **No move can start now:** move 13 (#130) waits
on pull request #128, and move 14 (#131) on move 13. Finishing #128 is what frees one.

Singles:

- **#148**, added: leave out the detections only Wildlife Insights' model identified. Built, in
  pull request #150.
- **#126**, its bullet rewritten: keep the detections the reader drops, with the reason. It waits on
  #150 as well as #128. Model `opus`, as before.

### Ranked top three

1. #148, by merging pull request #150: built, with no conflict.
2. #121, by finishing pull request #128: built, and in conflict with `main` in three files, and in
   four more once #150 merges. It frees move 13.
3. #15, by finishing pull request #136: it conflicts in `research/lessons.md` only. Its merge frees
   #137, and #132 once #128 has merged too.

First among what is not built is #99, one sentence in the removal article and in
`research/recovery.md`: the article is public, and it waits on nothing. No failure recurred since
the last pass, so nothing is promoted.

### The lanes the pass makes

None. `backlog_moves.sh lanes` prints the same line on the draft as on the file now: moves 13 and
14 clash, and 14 waits on 13.

### Research issues and umbrellas

None to file.

### The placed count

Frozen set: 33 open issues. Batched 4 (#59, #122, #123, #125), singles 25, umbrellas 2 (#130, #131
in the Moves table), track 1 (#9), and this sweep's own issue (#149), named only in the
`**Verified:**` paragraph. None closed, none transferred, none left open in a ticked batch.
`backlog_moves.sh unplaced` on the draft names only #149.

public repo: the file and the umbrella bodies will be scanned before writing.

## Phase 1: Write the pass

- [ ] Merge `origin/main` into this branch first, whatever has landed
- [ ] The sweep's step 0 again (`NWO`, `VIS`, `T`); write `findings.md`'s `## Frozen set` to
  `$GD/backlog_frozen.txt` every time, replacing whatever file is there (an earlier run's set must
  not stand), and refuse when that section is missing or empty
- [ ] The sweep's step 5: re-list against the frozen set, and leave each `GO-NEW`. List the open pull
  requests too (`gh pr list --state open`), since the re-list reads issues only: one not named in the
  paragraph that closes a placed issue is written in that issue's bullet and in the paragraph
- [ ] Write `planning/backlog.md` from `findings.md`, "The pass's text, as drafted". Run the research
  check again after the merge and write the counts it prints; a file it flags for the first time is
  named and left for the next pass. Change the rest only for what has merged since, and drop no
  merged move's row or batch:
  - #150 merged: #148 goes to a "Closed since" line and not to Singles; #126's bullet loses that
    wait; the paragraph's sentences on #150 are written again.
  - #128 merged: #121's bullet leaves Singles for a "Closed since" line; move 13's state becomes
    `open` (by `main`'s own edit or step 8's `unwait`); #126's and #132's bullets lose that wait; the
    paragraph's sentences on #128 and on no move being free are written again.
  - #136 merged: #15's bullet leaves Singles for a "Closed since" line; #137's and #132's bullets
    lose that wait; the paragraph's sentence on #136 and the words of `research/dependencies.md` are
    written again.
- [ ] The coverage check with `SWEEP_ISSUE=149`; then step 6 with `UMBRELLAS=0`, and the public scan
- [ ] Step 7: no umbrella to file and no closure to comment; run the tick check on a copy, the lanes
  and the model check
- [ ] Step 8 on this branch, never the default branch
- [ ] `/code-check` after the last edit to `planning/backlog.md`
- [ ] `/planning-archive`, then `/gh-pr-push`, the PR body carrying `Closes #149` outside any code
  span, and no closing word before another issue

## Validation

- [ ] Tests pass (no code changes: `planning/backlog.md` only)
- [ ] `/code-check` clean (once over the branch with `/code-check branch`)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

The coverage check prints `COVERAGE: all 33 frozen issues placed` (#149 exempt); the tick check
prints `TICK: every open move ticks cleanly on a copy`; the lanes match `main`'s file after the
merge; the model check names no move outside the rubric; the public scan prints `SCAN: clean`.
