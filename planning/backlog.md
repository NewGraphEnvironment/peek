# peek backlog: move order

**Verified:** 2026-11-23 against 29 open issues · **Produced by:** a read of every open issue
body (`gh issue list --state open`) and its comments (none had any) · premises probed against
`origin/main` `7a9f862`: `check_terms()` only in `R/pk_fit_multiscale.R` (#44), the alignment
check's log named by date alone (#54), unmarked 1.5.2 still CRAN's latest (#51),
NewGraphEnvironment/knowledge#225 closed 2026-11-20 (so #26 no longer waits), flick with
functions in `R/` (so #15 no longer waits) · `research_check.sh` flagged
`research/bayesian_alignment.md` (6,928 words) and `research/recovery.md` (16,676), filed as
#64 and #65 · #14 was in flight on its own branch.

How to use this file: `/backlog-sweep` writes it. Take the first move in **Moves** that is not
ticked and not **waiting**; `/planning-init <umbrella>` plans it, one phase per batch, one PR.
A move that waits only on other moves is `open`, with them in `waits on`; `**waiting**` is for
a blocker outside this file (the owner, another repo, a PR, a count).
When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue, naming the move it was split from, and places it nowhere in this file. The split may be recorded by number only in a `**Verified:**` paragraph, the move's state cell, its batch's carry line or an `## Order` table's `gate` cell, which `backlog_moves.sh unplaced` reads as provenance (soul#1054): the next `/backlog-sweep` reads the issue as unplaced, and folds it into a move other than the one it was split from.
`/gh-pr-merge` step 9c ticks the move on merge, and opens a move `**waiting** on PR #N` (this
repo's PR, and no other condition) when that PR merges; `/compact-prep` names the next, skipping a
move whose `waits on` names a move not yet ticked. A plan that defers one of its batches sets that
section's first line to `- [ ] Not yet in a move`: the tick leaves it open and says so, and `next`
names it once the move is done, for the next pass to place. A `NONE` from
`backlog_moves.sh next` that names batch sections means those batches have no move yet, and a
plain `NONE` is not the end either while an open issue is named nowhere here (`/compact-prep`
counts them): run `/backlog-sweep` again, the backlog is not finished.

peek's order toward a public release also lives in #9's member table; this file orders the
moves, and #9 points here.

## Moves

| move | umbrella | batches | state | lane | waits on | model |
|---|---|---|---|---|---|---|
| - [x] 1 | #66 | 1: the mutation table side by side (1 issue) | done: https://github.com/NewGraphEnvironment/peek/pull/78 | A | — | opus |
| - [x] 2 | #67 | 2: the references (3 issues) | done: https://github.com/NewGraphEnvironment/peek/pull/75 | B | — | fable |
| - [x] 3 | #68 | 3: multi-scale occupancy and the shared fit code (4 issues) | done: https://github.com/NewGraphEnvironment/peek/pull/87 | A | 1, 2 | opus |
| - [x] 4 | #69 | 4: the models against the two books (2 issues) | done: https://github.com/NewGraphEnvironment/peek/pull/84 | B | 2 | fable |
| - [ ] 5 | #70 | 5: the penalised fit, measured further (2 issues) | open | A | 3 | opus |
| - [ ] 6 | #71 | 6: estimator inputs from records (2 issues) | open (#59 also needs #14 merged, which move 2 waits on) | A | 2, 3 | opus |

Tracks are separate efforts, not moves: #9 (`track:detection`), peek to a well-tested public
release. #8, going public, stays open until the flip and is last on it. #14 is in flight.

## Order

| # | tracking | batch | issues | gate | why here |
|---|---|---|---:|---|---|
| 1 | #66 | the mutation table side by side: #63 | 1 | worker count and its default; the proof that only time changes | moves 3 and 4 each end on the whole table, 4 hours on one core at #14 |
| 2 | #67 | the references: #62, #60, #54 | 3 | how much of the statistics store each article's read takes | #60 is on #8's bar and reads every `.bib` #62's script writes; #54 rides with the check this move runs |
| 3 | #68 | multi-scale occupancy and the shared fit code: #44, #40, #49, #50 | 4 | #40's remedy; #49's floor; #50's outcome | one occupancy and one multi-scale logged run, the samples run and the table, paid once |
| 4 | #69 | the models against the two books: #64, #39 | 2 | one pull request for all, or the first two and the rest split; answered 2026-11-25: the first two, with #52, #56 and #80 split | one consolidation, the check made to take a file per model, the first model read as the pattern |
| 5 | #70 | the penalised fit, measured further: #31, #33 | 2 | #31's survey count against its cost; #33's cut-off rule before results | both run `data-raw/recovery_run-penalised.R` on #23's designs |
| 6 | #71 | estimator inputs from records: #55, #59 | 2 | a mode of `pk_history_build()` or a function of its own, asked once | both in the `history` family, both write `research/records.md` |

### 1. The mutation table side by side

- [x] Carried by move 1, #66 (merged in https://github.com/NewGraphEnvironment/peek/pull/78)

**Touches:** `data-raw/recovery_mutate.R`, `data-raw/logs/recovery_run/`, `research/recovery.md`, `CLAUDE.md`

#63: run the table's rows across the machine's cores, each worker in its own worktree, slow
rows first, the log in the table's order. Gate: the worker count and its default (the machine
is a daily driver), and a serial and a parallel run of one commit compared row by row.

### 2. The references

- [x] Carried by move 2, #67 (merged in https://github.com/NewGraphEnvironment/peek/pull/75)

**Touches:** `data-raw/vignette_bib.R`, `vignettes/`, `research/bayesian_alignment.md`, `data-raw/bayesian_alignment_check.R`, `data-raw/logs/bayesian_alignment/`

#62 first (the `.bib` files written all or none, named fixes in one table), then #60 (every
article's citations checked against the page, the six rows #18 left outside its books given a
verdict with a source), and #54 (the check's log named `i<N>` off the default branch). Waits on
#14's pull request: its article is one of the five read.

### 3. Multi-scale occupancy and the shared fit code

- [x] Carried by move 3, #68 (merged in https://github.com/NewGraphEnvironment/peek/pull/87)

**Touches:** `R/pk_fit_multiscale.R`, `R/pk_fit_occupancy.R`, `R/utils.R`, `R/recovery-multiscale.R`, `data-raw/multiscale_samples.R`, `data-raw/recovery_mutate.R`, `research/recovery.md`, `vignettes/multiscale.Rmd`, `inst/vignette-data/`

#44 moves `check_terms()` to `R/utils.R` and calls it from occupancy; #40 gives a polynomial
far from zero its remedy; #49 decides the rule's floor on site detection; #50 measures sites
that share water. One occupancy and one multi-scale logged run, the samples run and the table.
#38, a single, comes after this move: it changes the same fits.

### 4. The models against the two books

- [x] Carried by move 4, #69 (#64 and #39; #52, #56 and #80 were split from it at its gate, 2026-11-25, each its own pull request) (merged in https://github.com/NewGraphEnvironment/peek/pull/84)

**Touches:** `research/bayesian_alignment.md`, `research/bayesian_alignment_multiscale.md`, `data-raw/bayesian_alignment_check.R`, `data-raw/bayesian_alignment_mutate.py`, `data-raw/bayesian_alignment_fixture.R`, `data-raw/logs/bayesian_alignment/`

#64 consolidates the file first; then #39 adds multi-scale occupancy to the check's `models`, in a
research file of its own, as the pattern the reads of removal, activity overlap and richness
follow. After move 2, which writes the same file.

### 5. The penalised fit, measured further

- [ ] Carried by move 5, #70

**Touches:** `data-raw/recovery_run-penalised.R`, `data-raw/logs/recovery_run/`, `research/recovery.md`

#31 measures occuPEN's bootstrap interval; #33 measures how far a weak penalty moves each
survey's estimate, with its cut-off set by a rule before the results. Nothing is built unless
#33's rule says it adds signal.

### 6. Estimator inputs from records

- [ ] Carried by move 6, #71

**Touches:** `R/`, `tests/testthat/`, `research/records.md`, `NEWS.md`, `_pkgdown.yml`, `vignettes/overlap.Rmd`, `vignettes/richness.Rmd`

#55 (times of day in radians from records, for overlap) and #59 (the species x units matrix,
for richness), with their shared gate question asked once. Waits on #14's pull request.

## Singles

- #25: the Wildlife Insights reader, one pull request; its bundles are on the M4 Max. First of the readers on #8's bar.
- #26: the electrofishing reader; no longer waits on knowledge's per-pass tables (published 2026-11-20).
- #27: the eDNA readers; four questions to the owner are open in its body.
- #28: the fish camera readers; its Darwin Core question meets #5's.
- #29: the record schema registered in crate, with a crate upgrade at its gate.
- #5: the platforms and standards survey; a stem for writing records out is the owner's at its gate.
- #4: report outputs and covariates; a stem for covariates is the owner's at its gate.
- #38: a stopping rule the goodness-of-fit check can simulate; after move 3, which changes the same fits.
- #47: Get started rebuilt around what a survey missed; how a reader gets the records table is decided first.
- #15: flick in the dependency survey; flick now has functions to measure.
- #51: waits on an unmarked release newer than 1.5.2.
- #65: consolidate `research/recovery.md`; its tables are written by `data-raw/recovery_tables.R`, which moves with it.

## Closed and transferred

None on this pass.
