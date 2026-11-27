# Removal read against Statistical Rethinking and BDA3 (#52)

## Outcome

`research/bayesian_alignment_removal.md` reads every choice `pk_fit_removal()` and
`pk_sim_removal()` make against *Statistical Rethinking* and *Bayesian Data Analysis*, in the
shape #39 set for multi-scale occupancy: 35 rows, each tied to its line of code with a verdict
and, where the verdict is about the books, a page. `data-raw/bayesian_alignment_check.R` holds
it as its third model. The pattern file gained two rows for what removal put into code every
model shares (the bar for a count, and an interval taken from an estimate computed from a
flagged parameter). No file under `R/` or `tests/` changed.

What the read found. What is new in kind stands: an abundance is the quantity of the units in
hand that BDA3 separates from a parameter and reaches in two steps, its standard error is the
delta method the book names, and its interval is on the scale where it cannot fall below the
catch. Three differences are the model's own: a parameter for every site is conditioned away
where the books average over it or give the sites a distribution, one capture probability is
complete pooling beside an abundance with none, and a missing catch is refused. Two rows should
change, each a check's row that says something it has not read: `optimiser` passes on every
removal fit because the fit writes the code it reads (#95), and at two passes the
goodness-of-fit row says the fit matches the catch exactly, also where the catch rose and it
does not (#98). Two questions are filed (#96, p that differs among sites; #97, a site with
fewer passes), and one false sentence of the article and `research/recovery.md` (#99, "cannot
be narrower than a fish").

What was learned is, again, about the review, and it is #69's lesson one and two generations
on. Round 2 found my fix of round 1 repeating the reviewer's account and its one example with
nothing else run; round 3 found the list made to end the loop accepting a comment in the code
as evidence for the sentence written from that comment, and running two of them found a
defect in the package; round 4 found a fix carrying a setting of the reviewer's run. What
worked was running the sentence on the thing across the settings it does not state: the last
finding was already on my screen, from eight cases run while round 4 worked.

## Measurement

- **The read.** 35 rows: 17 under the pattern's names and 18 the model's own; aligned 21,
  differs 3, differs by design 4, no bearing 4, outside the books 1, should change 2. Four
  quotes; 68 page citations over 8 pages of Rethinking and 21 of BDA3; 11 numbers to three or
  more decimals. 3,123 prose words by `research_check.sh`, 123 over the line it flags (2,826
  before the review, which added scope to sentences). The plan expected about 30 rows.
- **The pattern file.** 55 rows from 53, 120 page citations from 118, the same pages.
- **The check.** 20 settings asked of removal, as predicted before the entry was written: 10
  owned by its own rows and 10 by the pattern's. Shown red first on a stub (27 failures, the
  20 settings among them). PASS on the three models from the tree as committed.
- **The planted defects.** 123 runs, 118 defects each failing as expected, 66 of the 68
  failures the check can report seen red and 2 excused: the counts written before the first
  run. The plan had said 119 cases; the Plan review counted the runner's own line. 3 minutes
  51 seconds for the logged run on the M1 Max, 6 minutes 26 seconds for the first, with the
  machine's load not read either time.
- **The review.** Seven agents: a Plan review (no blocker; its corrections folded in during
  Phase 3) and six readers over four rounds, with 9, 3, 6 and 4 findings, 22 in all, each
  reproduced and fixed. It ended on an enumeration of 177 units, every sentence, heading and
  row the branch added to the research files, the research README and `CLAUDE.md`, each with
  what it rests on; rows are credited from git to the reader who read them as they stand.
  No reader was run on round 4's four small changes: a decision, said in the pull request.
- **Five issues filed:** #95 to #99.

Wrong turns, kept:

- **"Three checks fail where the catch did not fall"** was one design's result written as the
  code's (round 1). The fix said the Hessian check "passes once the catch is large", from the
  reviewer's account and one survey; a flat catch of any size fails it (round 2). The sentence
  now says what was run and gives no account.
- **"Each book has a population of unknown size sampled more than once"** was written of
  Rethinking from a reviewer's sentence about BDA3, without the page (round 2). Opening the
  page gave a better citation for another row (Rethinking p. 546).
- **The first enumeration took prose about the code as evidence.** "The fit reproduces the
  mean pass of capture" rested on a comment; run, it fails where the catch rose, and the
  goodness-of-fit row gives a false reason there (round 3, #98). "Never narrower than a fish"
  rested on `research/recovery.md`; it fails from about 15 passes (#99).
- **"Every two-pass fit is told"** carried the reviewer's `nsim`: with the check off the row
  says so at any number of passes (round 4, and my own run before its report).
- **A note of Phase 2 said neither book conditions a likelihood on a statistic.** Rethinking
  p. 365 derives the multinomial as Poisson counts given their total; round 1b's reader found
  the page, and the file never carried the claim.
- **"0.1295 ended at the lower edge"** in the notes and in #95: it is the share whose catch
  did not fall, and some of those stop short of the edge.
- **Mid-run I told the owner the check would ask for 18 settings.** It was 20, as the plan
  said.
- **A pin was raised and put back** (a citation added and another removed in one edit), and
  two scripted edits did not land at first; each was caught by its assertion or by reading
  the result.

## Evidence

- `data-raw/logs/bayesian_alignment/20261127_i52_*`: the check on three models at `d2b003a`
  and the planted defects at `793758d`, each from a tree as committed; each log's md5 lines
  were held to the files as committed.
- In this directory: `review-plan.md`; `review-round1.md`, `review-round1b.md`,
  `review-round2.md`, `review-round3.md`, `review-round4.md`; `review-enumeration.md` and the
  two scripts under `enumeration/` that make it; `review-verdict.md`; and `findings.md`, which
  has the pages read in Phase 2, each round's findings with its probe and fix, and the logged
  runs.

The verdict layer is `research/bayesian_alignment_removal.md`, the two rows added to
`research/bayesian_alignment.md`, and `research/README.md`'s rows for them.

## Owed

- `CLAUDE.md`, "What peek#52 added", written after the merge if the read taught something
  the next two reads (#56, #80) should start from
- The backlog's line for the three reads says #56 follows; the next `/backlog-sweep`
  places what this read files
- Whether a fifth reader of the last round's four small changes is wanted is the owner's; the pull request asks
- `research/bayesian_alignment_removal.md` ended at 3,123 prose words, 123 over the line `research_check.sh` flags; the next `/backlog-sweep` proposes its issue

Closed by: the pull request for branch `52-read-removal-against-statistical-rethink`.
