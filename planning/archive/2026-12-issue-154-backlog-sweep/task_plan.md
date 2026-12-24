# Task: Backlog sweep 2026-12-24 (#154)

**If we do it:** this repo's `planning/backlog.md` places every open issue in a move again, so the next move can be started. **If we never do:** the issues filed since the last sweep stay in no move, and nothing starts them.

A backlog sweep, run as planned work (`/backlog-sweep`, "At scale the sweep is planned work"). Its plan session runs the sweep's steps 0 to 4 and parks the report as its plan. The report goes to the owner, whose yes is the go. The build then writes `planning/backlog.md`, files the umbrella issues, comments each agreed closure's reason, and opens one pull request that closes this issue and the agreed closures when it merges. A no closes this issue, with the owner's words as its comment, and the next sweep reads them.

Start it with `/planning-init <this issue> park review`.

Sweep: 2 moves, 2 batches, 0 closures, 34/34 placed

## Decided at the gate

Explored and drafted on 2026-12-24 (UTC) in a session a coordinator dispatched, with no plan gate
in its pane: parked for the coordinator's plan gate. Mechanism decided in the draft:

- #126 leaves the singles and joins #153 in one move: they share a reader, its made-up bundles, a
  help page, an article section and one run of mutation rows, and what #126 keeps shows which
  deployments need #153's shift. No owner's word kept it single: earlier passes kept #126 single when no other open issue touched the reader.
- #151 is a move of its own with the issue itself as the umbrella, so no umbrella is filed for it.
- The report counts 0 closures, so the coordinator's plan gate may pass it without the owner's go;
  the regrouping of #126 is named here for that reason.
- A file two moves both edit adds no wait: whichever merges second brings `main` in.
- No new research issue: each file the research check flags on `main` is in an issue (#65, #132), in
  pull request #136, or was settled at an earlier pass.

## The report

### Proposed closures

None. unmarked 1.5.2 is still CRAN's latest (#51), and the two issues built in open pull requests
(#121 in #128, #15 in #136) close when those merge.

### The moves and their batches

- **Move 16, a new umbrella, batch 20: what the Wildlife Insights reader drops and corrects** (#126,
  #153). Keep the detections the reader drops, with the reason, and add a correction that moves the
  picture times of a camera whose clock reset. It waits on pull request #128. Its gate is two
  questions: whether #126 keeps the pictures of a deployment the bundle lacks, and how #153's shift is
  written. The rest its plan decides, with suggested answers in the batch section. Model `opus`: code with design
  choices. Headless: no, its gate has questions for the owner.
- **Move 17, umbrella #151, batch 21: the slow recovery tests, side by side** (#151). Split the three
  slowest recovery test files and run the suite in parallel in the check, with no test dropped or
  shortened. It waits on nothing. Model `sonnet`: well specified, with the tests themselves in place.
  Headless: likely.

**Move 17 can start now.** Move 13 (#130) waits on pull request #128 and move 14 (#131) on move 13,
as before. No single is added, and #126's bullet leaves the singles.

### Ranked top three

1. #121, by merging pull request #128: built, every check passed, no conflict with `main`. It opens
   moves 13 and 16.
2. #151, move 17: free now, and every pull request waits on the step it shortens, 39 to 65
   minutes on the last eleven runs that passed.
3. #15, by finishing pull request #136: built and no conflict with `main`. Its site check was still
   running an hour after it started, stuck installing packages, so it needs a cancel and a re-run.
   Its merge frees #137. #128 and #136 conflict with each other in `research/lessons.md` only, so
   whichever merges second brings `main` in.

First among the singles not built is #99, one sentence in the removal article and in
`research/recovery.md`. No failure recurred since the last pass, so nothing is promoted.

### The waits, and what claimed branches build

Moves 13 and 16 wait on pull request #128, still open. No open move is claimed. The one other claim,
#121's, is on pull request #128's branch, and neither it nor #136's names #126, #151 or #153.

### The lanes the pass makes

Five new clashes, all UNORDERED, and no new wait, since no move needs another's merged code:
13 and 16 (the reader's help, `data-raw/recovery_mutate.R`, `research/records.md`, the Wildlife
Insights article, `NEWS.md`); 14 and 16 (`research/records.md`, `data-raw/recovery_mutate.R`,
`NEWS.md`); and 17 with each of 13, 14 and 16 (`data-raw/recovery_mutate.R`, and with 16 its log directory). Pull
request #128 edits that script too, so move 17 brings `main` in once #128 merges. 13 and 14 clash as before,
ordered.

### Research issues and umbrellas

No research issue. One umbrella to file, titled "Backlog move 16: what the Wildlife Insights reader
drops and corrects", with no label, as the earlier umbrellas have none; its body is in
`findings.md`, "The umbrella's body". One comment on #151, pointing its plan to batch 21, since the
issue is its own umbrella and its body has none of the batch's four warnings:

> Move 17 of `planning/backlog.md`: read batch 21 there before planning. It names what a split of
> these files touches: the mutation table's name patterns, the lines the alignment check cites, and
> workers started inside workers. It also says that the suite already keeps nearly three cores busy on
> the check's runner, so what more workers gain is measured first.

### The placed count

Frozen set: 34 open issues. Batched 7 (#59, #122, #123, #125, #126, #151, #153), singles 23, umbrellas
2 (#130, #131 in the Moves table), track 1 (#9), and this sweep's own issue (#154), named only in the
`**Verified:**` paragraph. None closed, none transferred, none left open in a ticked batch. The
coverage check on the draft names only #154.

public repo: the file and the umbrella bodies will be scanned before writing.

## Phase 1: Write the pass

- [x] Merge `origin/main` into this branch first, whatever has landed
- [x] The sweep's step 0 again (`NWO`, `VIS`, `T`); write `findings.md`'s `## Frozen set` to
  `$GD/backlog_frozen.txt` every time, replacing whatever file is there (an earlier run's set must
  not stand), and refuse when that section is missing or empty
- [x] The sweep's step 5: re-list against the frozen set, and leave each `GO-NEW` (but an issue with
  move 16's title is this pass's own, filed by a run that stopped: use its number). List the open pull
  requests too, since the re-list reads issues only: one that builds a placed issue and is not named
  in the paragraph is written in that issue's bullet or batch and in the paragraph
- [x] Write `planning/backlog.md` from `findings.md`, "The pass's text, as drafted". Run the research
  check again after the merge and write the counts it prints; a file it flags for the first time is
  named and left for the next pass. Change the rest only for what has merged since, and drop no
  merged move's row or batch:
  - #128 merged: #121's bullet leaves Singles for a "Closed since" line; moves 13 and 16 are `open`
    (13 by `main`'s own edit, 16 written so); #132's bullet loses that wait; batch 20's text, the
    umbrella's body and the paragraph say it merged; `research/records.md` is flagged on `main`; move 17
    reads `open`, since `next` then names move 13; and #136 now conflicts with `main` in
    `research/lessons.md`, which the paragraph says.
  - #136 merged: #15's bullet leaves Singles for a "Closed since" line; #137's and #132's bullets
    lose that wait; the paragraph's sentence on #136 and the words of `research/dependencies.md` are
    written again; and #128 now conflicts with `main` in `research/lessons.md`, which it says.
- [x] The coverage check with `SWEEP_ISSUE=154`. Write the umbrella's body to `$GD/umbrella_16.md`, after
  step 5 stamps the go (step 6 refuses an older draft); then step 6 with `UMBRELLAS=1`, and the public
  scan
- [x] `/code-check` on the written file and the umbrella's draft, before anything is filed
- [x] Step 7: file move 16's umbrella, write its number in place of `#<umbrella 16>` in the Moves row,
  the Order row and the carry line; post the comment on #151; no closure to comment; run the tick check on a copy, the lanes and
  the model check
- [x] Step 8 on this branch, never the default branch
- [x] `/code-check` after the last edit to `planning/backlog.md`; a fix to batch 20 is made in the filed
  umbrella's body too
- [x] `/planning-archive`, then `/gh-pr-push`, the PR body carrying `Closes #154` outside any code
  span, and no closing word before another issue

## Validation

- [x] No code changes (`planning/backlog.md` only): the suite was not run here, and the pull request's check runs it
- [x] `/code-check` clean (once over the branch with `/code-check branch`)
- [x] PWF checkboxes match landed work
- [x] `/planning-archive` on completion

The coverage check prints `COVERAGE: all 34 frozen issues placed` (#154 exempt); the tick check
prints `TICK: every open move ticks cleanly on a copy`; the lanes print the six clashes above; the
model check names no move outside the rubric; the public scan prints `SCAN: clean`.
