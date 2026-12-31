# Activity overlap against the two books (#56)

## Outcome

The activity-overlap estimator is read against *Statistical Rethinking* and *Bayesian Data
Analysis* in `research/bayesian_alignment_overlap.md`: 33 choices, each tied to its line of
code with a verdict, and a page where the verdict is about the books. The alignment check
holds it as its fourth model, with 18 settings owned, and gained one setting for a model
whose own run is logged in a file with no `model` column (`csvs_own`). The pattern file
gained two rows for what overlap put into shared code. One row should change (#179, the
fit's help says nothing of what the estimate takes as given), three questions are filed
(#180, #181, #183) and one sentence of the pattern file is found short of pages (#182). No
file under `R/` or `tests/` changed. What was learned is mostly about the review: every round
found a sentence written from another account of a fact (a finding, a search's snippet, a
reviewer's wording) and not from the fact, and a fact written twice fixed in one place. The
lessons are in `research/lessons.md` under the reads against the two books.

## Measurement

- **The read.** 33 rows: 11 under the pattern's names, 22 its own; aligned 11, differs 12,
  differs by design 1, no bearing 8, should change 1. Six quotes and 58 page citations over 10
  pages of Rethinking and 15 of BDA3. 2,995 prose words. The first full draft had aligned 10,
  differs 11 and no bearing 10: round 1 moved three verdicts (two rows the book does take up,
  one floor the book would not call enough).
- **The pattern file.** 58 rows from 56, 124 page citations as before.
- **The check.** 18 settings asked of overlap, as predicted before the entry was written (13
  owned by its own rows, 5 by the pattern's). Shown red first on a stub (24 failures, as
  predicted). PASS on the four models from the tree as committed. The number pool covers 0.16
  of the three-decimal values from 0 to 1 with neither of overlap's run files, 0.18 with the
  interval run's (kept) and 0.52 with the smoothing run's as well (left out).
- **The planted defects.** 131 runs, 125 defects each failing as expected, 68 of the 70
  failures the check can report seen red and 2 excused. The baseline before the branch was 123
  runs and 118 defects; each count was written before its run. About 3 minutes on the M4 Max, load
  not read. A first run found a row anchored at a line that holds a failure call of the
  package's, which the runner's scan read as one of the check's; the row was re-anchored.
- **The constants.** 9 top-level constants in the estimator's three files, 29 lines that hold
  a value: 19 were on no cited line after round 1's fixes, none after round 2's (19 anchors on
  six rows), counted by a script that parses the files.
- **The review.** Seven agents: a Plan review (no blocker; 26 findings, 25 folded before the
  build and one declined as measured) and six readers over four rounds, with 19, 6, 6 and 5 findings, 36 in all, each
  reproduced before its fix. Rounds 2 and 3 each found defects inside the fixes of the round
  before, so it ended on an enumeration: 168 units, every sentence, quotation, heading and row
  the branch adds to the three research files it changes, the research README and
  `CLAUDE.md`, each with what it rests on and the round that read it as it stands
  (`review-enumeration.md`, made by `enumeration/`). No reader read round 4's five fixes: a
  decision, said in the pull request.
- **The spread the smoothing's rule did not weigh**, computed for the read from the run's
  table at 400 detections: 2.77 points of overlap at the paper's constant and 2.79 at the one
  chosen.

Wrong turns, kept:

- **"Neither book has data on a circle"** was found wider than its search in three wordings
  (a periodic covariance, a day of the year, a date taken modulo the year, each found by one
  more word family) and is cut; the limit gives the searches and #183 the passages.
- **"The rule read bias alone"** was written in a fix from the rule's aim; the rule reads the
  Monte Carlo error at both of its steps.
- **"Four of the 45 pairs, among them the pair furthest from its truth"** stood from the first
  draft through two rounds: the superlative is of the 25 pairs the rule chose on, at 400
  detections.
- **An interval's end held at 0 or 1 was called a rounding**, from a comment about the
  estimate; the move carries an end past the edge by 0.03 of overlap in one fit of 400
  detections given twice.
- **A branch listing that printed nothing** was read at the plan stage as two other issues
  having no branch; the Plan review found both parked.

## Evidence

`data-raw/logs/bayesian_alignment/20261231_i56_*`

## Owed

- `research/lessons.md` passed its line of 3,000 prose words with this branch's four lessons
  (3,106, from 2,999); the next backlog sweep proposes what is done with it
- #80's body says where its read starts: this read's archive, what its review found, and
  the `csvs_own` setting its two files need
- The next backlog sweep places the issues this read files

Closed by: the pull request for branch 56-read-activity-overlap-against-statistica
