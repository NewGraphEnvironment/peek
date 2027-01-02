## Outcome

Backlog move 25 answered the two questions the reads against *Statistical Rethinking* and
*Bayesian Data Analysis* had left (#81, #83), by the owner's three answers of 2027-01-01.
`?pk_diag_gof` and `?pk_fit_multiscale` now say what a multi-scale fit's goodness-of-fit check
does not see, and the check stays one statistic. In the pattern's file and multi-scale's,
`no_false_positive` reads `differs` and the pattern's `bar_refuses` reads `aligned`, each on
pages read open, and `standard_rule` cites the page for a rule written before its results. No
code under `R/` changed what it does, so no logged run and no mutation table were needed.

What was learned is in `research/lessons.md`, under "The references and the reads against the two
books" (the five entries tagged #177). The short form: the pages and the rows held from the first
review round, and what six rounds kept finding was this plan's own record, in sentences that
stood for a set and in sentences a fix had added to explain itself. Found and left for later:
#201 (counts of the samples run in multi-scale's read that predate this branch), and the items
the pull request's body lists.

## Measurement

- The alignment check, four models, at `48dd47b`: PASS. The pattern's file has 27 quotes and 140
  page citations (25 and 124 before), multi-scale's 4 and 61 (4 and 57). Verdicts: the pattern's
  aligned 35, differs 10, differs by design 4, no bearing 5, outside the books 4; multi-scale's
  aligned 24, differs 6, differs by design 3, no bearing 2, outside the books 1.
- The check's planted defects at `29cf4aa`: 125 of 125 failed as expected, in 4 minutes 18
  seconds.
- The suite at `48dd47b`: 0 failed, 6,713 passed, 4 skipped (three need a newer copy of the
  package that reads the electrofishing files than the machine had; one skips by its own rule).
- The help sentence, held to the code: the statistic was 1.982111 on one seeded survey and
  1.982111 with its samples dealt to other sites; the logged rates it rests on are 0.02 against
  0.045.
- Cited lines renumbered from the check's output: 4 rows of the pattern's file and 23 of
  multi-scale's; three rows of `research/references.csv` had a line number corrected.
- Words outside tables at `e346474`: the pattern's file 5,345 (4,865 at the first merge-base),
  multi-scale's 2,848, overlap's 2,998.
- The review: six rounds; rounds 3 to 6 were enumerations, of 250, 214, 118 and 66 members, and
  the sixth found nothing. `findings.md` has each round's fixes and what was left.

## Evidence

`data-raw/logs/bayesian_alignment/20270101_i177_*`

Closed by: the pull request for branch 177-backlog-move-25-two-questions-the-reads
