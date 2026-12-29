# Task: Backlog sweep 2026-12-27 (#167)

**If we do it:** this repo's `planning/backlog.md` places every open issue in a move again, so the next move can be started. **If we never do:** the issues filed since the last sweep stay in no move, and nothing starts them.

A backlog sweep, run as planned work. Its plan session read the open issues and parks the report below as its plan. The build then writes `planning/backlog.md`, files one umbrella issue, and opens one pull request that closes this issue when it merges. A no closes this issue, with the owner's words as its comment, and the next sweep reads them.

Sweep: 2 moves, 3 batches, 0 closures, 26/26 placed

## Decided at the gate

Explored and drafted on 2026-12-27 in a session a coordinator dispatched, with no plan gate in its
pane: parked for the coordinator's plan gate. Mechanism decided in the draft:

- #166 is batched with #145, not alone: both add to the help of the same fits, and both move lines the
  two alignment files cite, so those rows are updated and the alignment check run once.
- #99 and #137 leave the singles for the same move. Each is a small edit to prose that waits on nothing,
  and nothing starts a single; #99's clause is on a
  public page, and the issue has stood since 2026-11-27. The owner's go of
  2026-11-27 had #99 as a single, as that pass proposed, with no reason that still holds.
- #132 is a move of its own, its own umbrella. The draft had it wait on moves 18 and 19; the Plan review
  showed that they share files with it and give it nothing it needs, so it waits on nothing, by the
  owner's rule that a shared file is no wait.
- Moves 18 and 19 are claimed, so nothing is folded into them and their rows are not touched.
- The singles #38, #56 and #80 stay singles on the owner's word (2026-11-25 and 2026-11-26).
- No open decision here: each batch's gate is put to the owner by that move's own plan.
- The report counts 0 closures, so the coordinator's plan gate may pass it without the owner's go.

## The report

### Proposed closures

None. unmarked 1.5.2 is still CRAN's latest (#51), and no open issue's asks are all met on `main`.

### The moves and their batches

- **Move 20, a new umbrella** (4 issues), model `opus`: the wording is short, and its gate weighs what a
  statistic can say.
  - **Batch 24, what the help says of a fit's values** (#145, #166). The help does not say which sites
    `fitted$psi` holds, and says that a c-hat well above 1 is overdispersion, which is false of a
    survey with many visits. Gate: help text alone for each (suggested, no logged run) or a change to
    code: a note or the largest term's share in the row (five logged runs), a warning or a statistic of
    occupancy's own (one). The note #166 proposes would cost five logged runs, and its rule was measured not to work: it
    marks sound surveys whose c-hat is near 1. Headless: no, its gate has questions.
  - **Batch 25, statements that no longer hold** (#99, #137). One clause in the removal article and in
    `research/recovery.md`, and three stale claims in `research/boundary.md`, `research/dependencies.md`
    and `CLAUDE.md`. Gate: whether an abundance interval of width 0 is reported as it is (suggested).
    Headless: no, for that question.
- **Move 21, umbrella #132** (1 issue), model `sonnet`: prose, with the test that reads one table named.
  - **Batch 26, the lessons and records notes, cut to what holds** (#132). `research/lessons.md` and
    `research/records.md` are cut to what holds now. It waits on nothing. No gate. Headless: likely.

**Moves 20 and 21 can start once this merges.** Moves 18 and 19 are planned and parked, each with three open
decisions for the owner in its plan (read 2026-12-27).

### Ranked top three

1. Move 18 (#162) and 2. move 19 (#161), by answering the three questions each plan holds: the plans
   are reviewed and nothing else stands before their builds.
3. Move 20: it corrects two statements users read, one of them on a public article.

No failure recurred since the last pass, so nothing is promoted. #27 and #28, the eDNA and fish camera
readers, had their gates answered on 2026-11-27 and wait on nothing. They stay singles, since each is a
pull request of its own and shares no run, and a session starts one only when the owner names it.

### The waits, and what claimed branches build

No move waits on anything outside the backlog. Moves 18 and 19 are claimed, each on a branch that holds
its plan and no code yet. Neither names an issue this pass places. No member was dropped from a move,
and every batch not ticked is in an open move. There is no open pull request.

The re-read calls #65, #81 and #99 tracked, by the label of #9. #9's body says the order of its open
members is this file's, so placing #99 here breaks no order the owner wrote.

### The lanes the pass makes

Five new clashes, all UNORDERED, and none adds a wait, since neither move of a pair needs the other's
code: 21 with 18 and 21 with 19 (`research/records.md`), 20 with 18 and 20 with 19
(`data-raw/recovery_mutate.R`, its log directory, `NEWS.md`), and 20 with 21 (`research/lessons.md`). 18 and 19 clash as before.

### Orders outside the moves

Each of these singles would edit a file of move 20 and waits on an answer or on a plan of its own, so
move 20 goes first: #38, #81, #107 and #139 (the fits, or `R/pk_diag_gof.R`); #56, #80 and #83 (the
alignment files or their check); #65 (`research/recovery.md`); #29 (`research/dependencies.md`). #27,
#28 and #104 each add to `research/records.md`, as move 21 does: whichever merges second brings `main`
in. Batches 24 and 25 say the order, and the line of #65 says its own.

### Research issues

None to file. The two files flagged and not settled by an earlier pass are #132's, and
`research/recovery.md` is #65's.

### The umbrella for move 20

Title: `Backlog move 20: what the help, an article and the notes say that no longer holds`

Its head, as filed; the start line and the two batch sections follow it, written from
`planning/backlog.md` by script and never typed:

> **If we do it:** a user of `pk_fit_occupancy()` can line `fitted$psi` up with the sites they passed and
> does not widen standard errors by a c-hat that measures nothing, and the removal article and the
> research notes say what holds now. **If we never do:** a user who matches those
> values to sites by row number puts them on the wrong sites wherever a site had no visit, c-hat values in the billions print with help that calls them overdispersion, and four
> statements stay false.
>
> Move 20 of `planning/backlog.md`, which holds each batch as it stands. Start it with `/planning-init`
> on this issue's number: one phase per batch, one pull request. When the plan finds that a batch, or
> one of its members, is more than one pull request's work, it carries the first piece and files each
> other piece as its own issue naming move 20.

### Edits to members' bodies

- **#166**, under "Proposed Solution", because the rule it proposes was measured not to work:

  > **Measured 2026-12-27** (24 surveys a setting, 39 simulated surveys each, the model true). The share
  > of distinct histories seen once was over one half on every survey of 100 sites and 10 visits, at a
  > detection of 0.2 (c-hat 0.24 to 2.85) and of 0.3 (c-hat 0.71 to 1.50), so the rule would mark a
  > c-hat that can be read. The largest term's share of the chi-square does not separate them either:
  > 0.15 to 1 at 150 sites, 27 visits and a detection of 0.08, where c-hat ran from 0.00 to 503, and up
  > to 0.65 at 10 visits. A note is written in `R/pk_diag_gof.R`, which is in all five models' recovery
  > sources, so it costs five logged runs; a sentence in the help costs none.

- **#132**, at its end: "Move 21 of `planning/backlog.md`: read batch 26 there before planning. Moves 18
  and 19 (#162, #161) add to the same files, so whichever merges second brings `main` in. On 2026-12-27
  the files stand at 8,580 and 3,382 words."
- **#65**, at its end: "After move 20 of `planning/backlog.md`, which rewords one sentence of the removal
  section (#99)."
- **#29**, at its end, added on 2026-12-29 after review round 3: "After move 20 of `planning/backlog.md`,
  which makes what `research/dependencies.md` says of crate true of today (#137)."

### The placed count

Frozen set: 26 open issues. Batched 7 (#99, #132, #137, #145, #161, #162, #166), singles 17, track 1
(#9), and this sweep's own issue (#167), named only in the `**Verified:**` paragraph. None closed, none
transferred, none left open in a ticked batch. The coverage check on the draft names only #167.

public repo: the file, the umbrella's body and the body edits will be scanned before writing.

## Phase 1: Write the pass

- [x] Merge `origin/main` into this branch first, whatever has landed
- [x] `/backlog-sweep` step 0 again (`NWO`, `VIS`, `T`); write `findings.md`'s `## Frozen set` to the
  sweep's frozen file in the git directory every time, replacing whatever is there, and refuse when
  that section is missing or empty. The record stays in `findings.md`, where the go reads it
- [x] `/backlog-sweep` step 5 with this pass's issue number, the draft made by
  `planning/active/backlog_edits.py` over origin's file. If move 18 or 19 has merged, `main`'s tick
  stands (no edit touches their rows), "moves 18 and 19 open" and the sentence on their claims are
  corrected, and the word counts of batch 26 are read again
- [x] `/backlog-sweep` step 6, with one umbrella body drafted, and the scan
- [x] Step 7: file the umbrella with no label, write its number in the file in place of
  the stand-in, make the body edits above, and run the tick, lanes, model and umbrella checks. No
  closure to comment
- [x] Step 8 on this branch, never the default branch
- [x] `/code-check branch` after the last edit to `planning/backlog.md`: before each round, merge
  `origin/main` and run step 8's re-read with `MODE=round`, applying each new line before the round reads
- [x] Step 8's re-read with `MODE=push` before each push
- [x] `/planning-archive`, then `/gh-pr-push`, with the push re-read between them over the archived
  `findings.md`; the pull request's body carries `Closes #167` outside any code span, and no closing
  word before another issue

## Validation

- [x] No code changes (`planning/backlog.md` only): the pull request's check runs the suite
- [x] `/code-check` clean (once over the branch with `/code-check branch`)
- [x] PWF checkboxes match landed work
- [x] `/planning-archive` on completion

The coverage check places all 26 frozen issues (#167 exempt); the reader of members lists 7 of them in
moves 18 to 21, #145 and #166 included; the tick check says every open move ticks
cleanly on a copy; the lanes print the six clashes above, fewer where a move has merged; the model check
names no move outside the rubric; the scan is clean.
