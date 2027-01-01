# Get started shows what a survey missed, on a survey a reader can rerun (#47)

## Outcome

The pipeline article, which the site links as Get started, was rewritten to open with its point: on one
survey, the share of sites where deer were photographed, the share peek estimates and the share they were
at. It is built on a second example file, `inst/extdata/records_start.rds`, which a reader loads with one
line (the owner's choice, 2027-01-01), so every line the page shows can be run. `data-raw/records_start.R`
draws that survey from the facts of occupancy's `long_weak` design, with a seed fixed before it was run.
The detection history is named where it is first described, and a figure puts the first 20 sites' records
beside the history they become. The last section now says what has shipped since it was written:
`min_share`, `pk_history_days()`, `pk_history_matrix()` and `pk_history_times()`. Nothing under `R/` changed.

What was learned: a survey with a few cut-short sites makes most sentences about "every site" false of some
of them, and a guard written beside such a sentence tends to let through the case that breaks it. Three
review rounds kept finding that one mechanism, and a walk of every sentence ended it.

## Measurement

- The survey: 60 sites, 12 weeks, 164 pictures. Deer were seen at 25 sites (42%), fitted at 52% (95%
  interval 35% to 68%) and were at 31 (52%); 6 sites had deer and no picture. The old page's survey gave 68%,
  72% and 78%, too small a gap to notice.
- It lands closer than most: over 1,000 draws made while planning, with other seeds, the fit was nearer the
  truth than the share seen was in 78.7% (`findings.md`), so the page says another survey can land farther off.
- Every one of the 58 conditions in the article's 8 `stopifnot()`s was broken once by a planted defect, and
  each stopped. 3 mutation rows were noticed, and all 4 new tests went red under at least one.
- The whole suite: 6,518 passes, 4 skips, none of a new test. `R CMD check`: no error, warning or note, in
  8 min 30 s. The review: 4 rounds, with 1, 3, 2 and 0 findings, the last a walk of 131 sentences.

Closed by: the pull request for branch 47-make-get-started-show-what-a-survey-miss
