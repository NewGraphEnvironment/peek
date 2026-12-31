# Task: Backlog sweep 2026-12-31 (#176)

**If we do it:** this repo's `planning/backlog.md` places every open issue in a move again, so the next move can be started. **If we never do:** the issues filed since the last sweep stay in no move, and nothing starts them.

A backlog sweep, run as planned work. Its plan session read the open issues and parks the report below as its plan. The build then writes `planning/backlog.md`, files one umbrella issue, and opens one pull request that closes this issue when it merges. A no closes this issue, with the owner's words as its comment, and the next sweep reads them.

Sweep: 8 moves, 8 batches, 0 closures, 19/19 placed

## Decided at the gate

Explored and drafted on 2026-12-30 (31 in UTC) in a session a coordinator dispatched, with no plan gate in
its pane: parked for the coordinator's plan gate. Mechanism decided in the draft:

- Every earlier move is ticked and every open issue was placed, so this pass places nothing new. It turns
  nine singles into moves, since nothing starts a single and each of the nine waits on nothing outside the
  backlog, or on an answer that a move's own gate can ask for.
- Seven of the eight moves are one issue each, with the issue as its umbrella: each is a pull request of its own.
- #81 and #83 share a move: both turn on the same two alignment files, and one run of the check serves both.
- #104 waits on move 22, since it is built on that move's long reader. #80 waits on move 28, as decision 1 has it. No other move waits: a shared file is
  no wait, and whichever merges second brings `main` in.
- #38 stays a single on the owner's word (2026-11-26). The Plan review found that the first draft made moves of
  #56 and #80 against that same word without saying so; it was asked, and the answer is 1 below.
- #97 and #107 stay singles: a yes to either is a design and logged runs of its own. #139 stays one until the
  owner picks among the ways its line in the file gives, which run from help text to a term in the fit.
- `research/lessons_results.md` is 69 words over the research check's line since move 20 added to it. That is
  recorded and no issue is filed.
- The report counts 0 closures. It had one open decision, so it went to the owner.
- **1. Activity overlap (#56) and richness (#80) become moves: (a), yes** (the owner's answer at the plan gate,
  2026-12-31, in #176's body): moves 28 and 29, richness after overlap, each a pull request of its own. This
  changes the answer of 2026-11-26, which kept them as singles in order. The counts are 8 moves, 8 batches,
  9 batched, 8 singles.

## The report

### Proposed closures

None. unmarked 1.5.2 is still CRAN's latest (#51), and no open issue's asks are all met on `main`.

### The moves and their batches

- **Move 22, umbrella #27**, batch 27, the eDNA readers. Model `opus`: two readers and a change to how a
  history is indexed. Gate: the readers' names, and what a reader takes (suggested: a path, workbooks included).
- **Move 23, umbrella #47**, batch 28, Get started built around what a survey missed. Model `opus`: a public
  page with real design choices. Gate: how a reader gets the records table; a fifth way is suggested.
- **Move 24, umbrella #28**, batch 29, the fish camera readers. Model `opus`: three sources. Gate: their
  names, and which packages they may suggest. It may split into one reader and two issues.
- **Move 25, a new umbrella** (#81, #83), batch 30, two questions the reads left. Model `fable`: a read where a
  missed defect is expensive. Gate: a help sentence or a second statistic for #81; the verdict of each of two
  rows for #83.
- **Move 26, umbrella #65**, batch 31, the recovery notes cut to what holds. Model `opus then sonnet`: what to
  cut is the hard part, the moving is routine. Gate: a file per model (suggested), or one cut in place.
- **Move 27, umbrella #104**, batch 32, a digital PCR laboratory's results. Model `opus`. Gate: the reader's
  name, the threshold, and the columns for a rerun. Waits on move 22.

On decision 1's yes, two more, both model `fable`, no gate, headless likely:

- **Move 28, umbrella #56**, batch 33, activity overlap against the two books.
- **Move 29, umbrella #80**, batch 34, richness against the two books. Waits on move 28.

**Moves 22 to 26 can start once this merges**, and 28.

### Ranked top three

1. Move 22 (#27): most of its decisions were made on 2026-11-27, and move 27 is built on it.
2. Move 23 (#47): the first page a user opens, public, leaves its point until after the fit.
3. Move 24 (#28): most of its decisions were made on 2026-11-27 too.

No issue filed since the last pass names a failure that came back, so nothing is promoted.

### The singles that stay

- #38, #97, #107, #139: each asks the owner whether a fit should take or return something new. The question
  and its options are in each issue's body.
- #4 and #5: each has a function family's stem to ask the owner for, and #5 is a survey of platforms first.
- #29: needs a schema in crate, whose own issue for it (73) is open.
- #51: waits on an unmarked release.

### The waits, and what claimed branches build

No move was open, so no row waits and no branch but this one holds a claim. No member was dropped from a
move, no batch is in no move, and there is no open pull request.

The re-read calls #29, #81 and #83 tracked, by the label of #9. #9's body says the order of its open members
is this file's, so placing #81 and #83 here breaks no order the owner wrote.

### Other repos' open work

Searched for the readers' and the schema's subjects in the repos that write or read these records: only
crate's issue 73, for #29. Nothing open elsewhere changes a file these moves edit.

### The lanes the pass makes

- **Ordered:** 27 after 22, and 29 after 28.
- **The readers and Get started** (22, 23, 24, 27) all edit `vignettes/peek.Rmd` and `NEWS.md`; the three
  reader moves share `R/records-columns.R`, the mutation table and the notes on records, and 22 and 24 the
  dependency survey's files and `research/boundary.md`.
- **The notes:** 25 and 26 share the alignment files and `research/references.md`; 26 shares `research/public.md`
  with 22, 24 and 27, `research/dependencies.md` with 22 and 24, `data-raw/recovery_mutate.R` with 22, 24 and
  27, and `R/pk_fit_multiscale.R` with 25, for comments that name the notes.
- **Logs and news:** 25 shares `NEWS.md` with 22, 23, 24 and 27, and the alignment check's logs are written by
  every move but 23.
- **The reads:** 28 and 29 share the alignment check with 25, the pattern's file with 25 and 26, and
  `research/lessons.md` with 22, 24 and 27.
- **Index files:** `CLAUDE.md` is on the lines of 22, 24, 26, 27, 28 and 29 and `research/README.md` on those of 26, 28
  and 29. Each move edits its own line there, so `lanes` does not print them.

None but the ordered pairs needs the other's code, so none adds a wait. No document takes a section per
move: each move edits its own place in the shared ones.

### Orders outside the moves

These singles would edit a file of a new move, and each waits on an answer, so the moves go first: #38, #97,
#107 and #139 (the fits, `R/pk_diag_gof.R`, the alignment rows, the recovery notes); #29
(`R/records-columns.R`, `research/dependencies.md`, `research/records.md`).

### Research issues

None to file. `research/recovery.md` is #65's, in move 26.

### The umbrella for move 25

Title: `Backlog move 25: two questions the reads against the books left`

Its head, as filed:

> **If we do it:** a user of `pk_fit_multiscale()` reads in its help what its goodness-of-fit check cannot see,
> and two rows of the alignment read carry a verdict their pages bear out. **If we never do:** the help stays
> silent where the article is not, and both rows keep a verdict that predates the passages found.
>
> Move 25 of `planning/backlog.md`, which holds the batch as it stands. Start it with `/planning-init` on this
> issue's number: one phase per batch, one pull request. When the plan finds that a batch, or one of its
> members, is more than one pull request's work, it carries the first piece and files each other piece as its
> own issue naming move 25.

The start line and the batch section follow it, as the file gives them:

> **Waits on:** no other move.
>
> ## Batch 30: Two questions the reads left
>
> **Why here:** both turn on the same two alignment files, and one run of the alignment check serves both
>
> **Touches:** `research/bayesian_alignment.md`, `research/bayesian_alignment_multiscale.md`, `research/references.csv`, `research/references.md`, `data-raw/bayesian_alignment_check.R`, `data-raw/logs/bayesian_alignment/`, `R/pk_diag_gof.R`, `R/pk_fit_multiscale.R`, `man/pk_diag_gof.Rd`, `man/pk_fit_multiscale.Rd`, `NEWS.md`
>
> #81: multi-scale's goodness-of-fit check does not see DNA that is likelier in some sites' samples than in
> others': in the logged run it rejected 2% of such surveys and 4.5% of sound ones. The article says so and
> the two help pages do not. #83: two rows of the pattern's file, a false detection and a run that refuses
> to write a result, keep a verdict given before the passages #83 lists were found; multi-scale's file has
> the first of them too. A help line moves no model's digest, so the suggested answer costs no logged run; it
> does move the lines that the two alignment files and `research/references.csv` cite, so those rows are updated and the
> check is run with its planted defects. `research/references.md` counts six rows as outside the books, which a
> changed verdict makes stale. A new page or quote changes the counts the check pins for each file. #83 reads each
> passage on its printed page before its verdict is written. The reads of #56 and #80 meet the same question, a rule
> fixed before its results, so whichever is second reads the first's verdict.
>
> **Gate:** for #81, a sentence in `?pk_diag_gof` and `?pk_fit_multiscale` (suggested), or a second statistic,
> which is measured first and costs multi-scale's logged run, so it is split from this move as an issue of
> its own. For #83, the verdict of each row, from the options in its body, which the plan puts to the owner with the
> passages beside them.
>
> Members: #81, #83.
>
> | issue | title |
> |---|---|
> | #81 | Multi-scale occupancy's goodness-of-fit check cannot see theta that differs among sites: a second statistic, or one as now |
> | #83 | Two verdicts of the alignment read, with pages found since: a false detection, and a rule that refuses a result |

### Edits to members' bodies

Each line goes at the end of the issue's body.

- **#27, #28, #47, #65, #81, #83**: "Move N of `planning/backlog.md`: read batch B there before planning.", with N
  and B 22 and 27, 24 and 29, 23 and 28, 26 and 31, and 25 and 30 for the last two.
- **#104**: the same with 27 and 32, and "After move 22 (#27), whose long reader it is built on."
- **#65** and **#29**: the line on move 20 is taken out of each, since move 20 has merged.
- **#56**: "The check's `models` now holds occupancy, multi-scale occupancy and removal; the sentence above that
  says it holds occupancy alone is from before #39 and #52." By decision 1, the move line too, with
  28 and 33; and on **#80**, with 29 and 34 and "After move 28 (#56)."

### The placed count

Frozen set: 19 open issues. Batched 9 (#27, #28, #47, #56, #65, #80, #81, #83, #104), singles 8 (#4, #5, #29,
#38, #51, #97, #107, #139), track 1 (#9), and this sweep's own issue (#176), named only in the
`**Verified:**` paragraph. None closed, none transferred, none left open in a ticked batch. The coverage
check on the draft names only #176.

public repo: the file, the umbrella's body and the body edits will be scanned before writing.

## Phase 1: Write the pass

- [x] Merge `origin/main` into this branch first, whatever has landed
- [x] `/backlog-sweep` step 0 again (`NWO`, `VIS`, `T`); write `findings.md`'s `## Frozen set` to the sweep's
  frozen file in the git directory every time, replacing whatever is there, and refuse when that section is
  missing or empty. The record stays in `findings.md`, where the go reads it
- [x] Read the owner's answer to the open decision in the issue's body. On (a), set `READS_AS_MOVES = True` in
  `planning/active/backlog_edits.py`, and the counts above become 8 moves, 8 batches and 9 batched, 8 singles
- [x] `/backlog-sweep` step 5 with this pass's issue number, the draft made by
  `planning/active/backlog_edits.py` over origin's file, then step 6, with one umbrella body drafted, and the scan
- [x] Step 7: file the umbrella with no label, write its number in the file in place of the stand-in, make the
  body edits above, and run the tick, lanes, model and umbrella checks. A move whose umbrella is its one member
  has no batch section in its body: what the umbrella check prints of those is read, and their bodies take
  only the lines above. No closure to comment
- [x] Step 8 on this branch, never the default branch
- [ ] `/code-check branch` after the last edit to `planning/backlog.md`: before each round, merge
  `origin/main` and run step 8's re-read with `MODE=round`, applying each new line before the round reads
- [ ] Step 8's re-read with `MODE=push` before each push
- [ ] `/planning-archive`, then `/gh-pr-push`, with the push re-read between them over the archived
  `findings.md`; the pull request's body carries `Closes #176` outside any code span, and no closing word
  before another issue

## Validation

- [ ] No code changes (`planning/` only): the pull request's check runs the suite
- [ ] `/code-check` clean (once over the branch with `/code-check branch`)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

The coverage check places all 19 frozen issues (#176 exempt); the reader of members lists nine of them in moves
22 to 29; the tick check says every open move ticks cleanly on a copy; the lanes print the clashes above, two of
them ordered; the model check names no move outside the rubric; the scan is clean.
