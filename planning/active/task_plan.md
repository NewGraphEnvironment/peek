# Task: Backlog sweep 2027-01-02 (#205)

**If we do it:** this repo's `planning/backlog.md` places every open issue in a move again, so the next move can be started. **If we never do:** the issues filed since the last sweep stay in no move, and nothing starts them.

A backlog sweep, run as planned work. Its plan session read the open issues and parks the report below as its plan. The build then writes `planning/backlog.md` and opens one pull request that closes this issue when it merges. It files no umbrella: the one new move has its member as umbrella. A no closes this issue, with the owner's words as its comment, and the next sweep reads them.

Sweep: 1 moves, 1 batches, 0 closures, 29/29 placed

## Decided at the gate

Explored and drafted on 2027-01-02 in a session a coordinator dispatched, with no plan gate in its pane: parked for the
coordinator's plan gate. Mechanism decided in the draft:

- #201 is the one issue placed nowhere. It is a move of its own, 36, and not a fold: every open move but 32 is claimed, and
  a claimed move takes no fold. Move 32 measures activity overlap and richness, edits no file of multi-scale's, and waits on
  move 31, so #201 would wait there for nothing.
- Move 36 waits on nothing. It shares `research/bayesian_alignment_multiscale.md` with moves 26 and 33, and a shared file is
  no wait.
- The batch points at #201's body for the counts and does not repeat them, which is what the last pass learned.
- No research issue is filed for the four alignment files over their line, as at the last two passes. Two are over by 3 words
  and by 2, and move 33's branch already has both under it. Open moves are editing all four, so what a cut would have to
  remove is not known until those merge. Their counts are recorded and the next pass reads them again.
- The Plan review raised no blocker and no fork for the owner. What it changed is in `review-plan.md`.
- The eight singles stay as the last two passes left them: no condition has been met.

## The report

### Proposed closures

None. No open issue's asks are all met on `main`. #28, #65, #185 and move 31's four are met, or being met, on branches whose
pull requests close them.

### The move and its batch

- **Move 36, umbrella #201**, batch 42, the multi-scale read's counts of the samples run. Model `sonnet`: well-specified
  prose, with a check in place. No gate, so `likely` headless. It can start once this merges. One part of
  `research/bayesian_alignment_multiscale.md` gives the counts of a run the repo no longer has. No fit, help page or
  article changes.

### Ranked top three

1. Move 36: the only move that can start when this merges, and short.
2. Move 32: what move 31's help can only state, it measures. It can start once move 31's pull request #206 merges.
3. #97, a single: whether removal takes sites with different numbers of passes. It needs the owner's answer first, and one of
   the two answers is a sentence in the help page.

Once the claimed moves merge, moves 32 and 36 are all that is left in the table, and each single but #29 and #51 waits on an
answer of the owner's.

### The singles that stay

- #38, #97, #107, #139: each asks the owner whether a fit should take or return something new. None has an answer in its body
  or comments.
- #4 and #5: each has a function family's stem to ask the owner for, and #5 is a survey of platforms first.
- #29: needs a schema in crate. crate's own issue for it is open, and its latest release (0.29.0) has none.
- #51: waits on an unmarked release newer than 1.5.2, which is still CRAN's latest.

### The waits, and what claimed branches build

No row waits on anything outside the file, no member was dropped from a move, and no batch is in no move. Moves 24, 26, 27, 30,
31, 33, 34 and 35 are claimed, each with its branch on origin. Moves 24, 26, 30, 31 and 34 have pull requests open: #203,
#192, #204, #206 and #207. Move 32 is unclaimed.

- No claimed branch names #201 or rewrites the counts it is about.
- Move 26's branch edits two lines of the same part, where it cites the recovery notes, since it splits that file. Move 33's
  adds a row, `rule_grids`, to the same file, with its count of rows, its list of pages and a date in its header. Neither settles any of #201.
- Files a claimed branch edits that its batch's Touches line lacks, for that move's own plan: move 24,
  `R/pk_history_times.R` with its help and test, and the files of its reader under other names; move 26, eight log READMEs more,
  `research/bayesian_alignment_overlap.md` and four recovery notes under other names; move 31,
  `research/lessons_results.md`; move 34, `R/records-pcr.R` and `R/records-wi.R`; move 35, `R/records-wi.R` and
  the files of its reader under other names. Read 2027-01-02; the branches are still being built.

### Other repos' open work

Every title of the 2,008 open issues across the organisation was read once against the batches (read 2027-01-02, 18:42 UTC).
Nothing outside this repo blocks or repeats #201 or any batch. For #29, crate's issue is the one blocker. The batch changes
no other repo, so no other repo's pull requests or branches were searched.

### The lanes the pass makes

Move 36 clashes with moves 26 and 33 on `research/bayesian_alignment_multiscale.md`, and with no other move. Both pairs are
unordered, and neither is a wait: whichever merges second brings `main` in. No older batch's Touches line changes and no row's `waits on`
changes. No document takes a section per move. No open pull request belongs to no move.

### Orders outside the moves

#38, #97, #107 and #139 would edit the alignment files, and each waits on the owner's answer, so move 36 goes first. #201
carries no track label, and #9's body says the order of its open members is this file's.

### Research issues

None to file. `research/recovery.md` (24,282 words) is #65's; `research/lessons.md` (3,396) and `research/lessons_results.md`
(3,069) are #185's. `research/bayesian_alignment.md` (5,423, from 4,865 at the last pass),
`research/bayesian_alignment_removal.md` (3,221), `research/bayesian_alignment_overlap.md` (3,003) and
`research/bayesian_alignment_richness.md` (3,002) are recorded, for the reason above.

### The umbrella

Move 36 has its one member as umbrella, #201, so none is filed. The body of #201 stays as it is: it holds the counts.

### The placed count

Frozen set: 29 open issues. Batched 16: #201, placed by this pass, and fifteen in open moves already (#28, #65, #104, #179 to
#183, #185 to #189, #193, #194). Umbrellas 3 (#196, #197, #198). Singles 8 (#4, #5, #29, #38, #51, #97, #107, #139). The track
(#9), and this sweep's own issue (#205), named only in the `**Verified:**` paragraph. None closed, none transferred, none left
open in a ticked batch. The coverage check on the draft names only #205.

public repo: the file will be scanned before writing.

## Phase 1: Write the pass

- [ ] Merge `origin/main` into this branch first, whatever has landed
- [ ] `/backlog-sweep` step 0 again (`NWO`, `VIS`, `T`); write `findings.md`'s `## Frozen set` to the sweep's
  frozen file in the git directory every time, replacing whatever is there, and refuse when that section is
  missing or empty. The record stays in `findings.md`, where the go reads it
- [ ] `/backlog-sweep` step 5 with this pass's issue number, the draft made by `planning/active/backlog_edits.py` over
  origin's file, then step 6 with no umbrella body to draft, and the scan. Step 5's re-read prints what has landed since the
  park: apply each line to the strings of the script, `VERIFIED` above all (the open moves, the commit, the count of open
  issues, which moves are claimed, the word counts), then make the draft again from origin's file and run the re-read once
  more. Where move 26 or 33 has merged, read batch 42 against the file as it then stands
- [ ] Step 7: no umbrella to file and no closure to comment. Run the tick, lanes, model and umbrella checks. Move 36 has its
  one member as umbrella: what the umbrella check prints of it is read, and its body is left
- [ ] Step 8 on this branch, never the default branch
- [ ] `/code-check branch` after the last edit to `planning/backlog.md`: before each round, merge
  `origin/main` and run step 8's re-read with `MODE=round` and this pass's issue number, applying each new line before the round reads
- [ ] Step 8's re-read with `MODE=push` and this pass's issue number before each push
- [ ] `/planning-archive`, then `/gh-pr-push`, with the push re-read between them over the archived
  `findings.md` (`FROZEN=` its path); the pull request's body carries `Closes #205` outside any code span, and no closing word
  before another issue

## Validation

- [ ] No code changes (`planning/` only): the pull request's check runs the suite
- [ ] `/code-check` clean (once over the branch with `/code-check branch`)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

The coverage check places all 29 frozen issues (#205 exempt); the tick check says every open move ticks cleanly on a copy; the
lanes print one new pair for each of moves 26 and 33 still open, both with move 36, and no move as unknown; the model check names no move outside the rubric; the
scan is clean.
