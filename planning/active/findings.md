# Findings — Backlog move 14: the species by units matrix, for richness (#131)

## Issue context

**If we do it:** the matrix `pk_fit_richness()` takes comes from the detection-record table by
one tested step, with what a unit is stated. **If we never do:** every user builds it by hand,
and two surveys' richness can differ by what each called a unit.

Move 14 of `planning/backlog.md`. Run `/planning-init <this issue>`.

When the plan finds that a batch, or one of its members, is more than one PR's work, it carries
the first piece and files each other piece as its own issue naming move 14, and places it
nowhere in `planning/backlog.md`.

Waits on move 13, whose answer on what a column is this move's gate reads.

## Batch 18: The species by units matrix

**Why here:** split from move 6 at its gate (2026-12-01), after #79, which has merged. Its plan
and seven decisions are in #59's body. Its measurement of the richness article's two
repeat-visit designs (`repeat_visits`, `repeat_few`) reads their facts from
`R/recovery-richness.R` and adds nothing there: that file is in richness's recovery sources,
and an edit costs a richness logged run. Its bundle is held by
`tests/testthat/test-recovery-bundle.R`, as every bundle in `inst/vignette-data/` is.

**Touches:** a new `R/pk_history_matrix.R`, `R/records-columns.R`, a new
`tests/testthat/test-pk_history_matrix.R`, `tests/testthat/test-recovery-bundle.R`, a new
`data-raw/richness_units.R`, a new `data-raw/logs/richness_units/`, `inst/vignette-data/`,
`vignettes/richness.Rmd`, `research/records.md`, `data-raw/recovery_mutate.R`, `NEWS.md`

**At the gate:** its columns (sites, visits or periods), what an unknown cell does, and which
taxa are rows (its name and shape were settled on 2026-12-01, in its body).

| issue | title |
|---|---|
| #59 | The species by units matrix from records, for richness |


## #59, the one member

Read in full on 2026-12-25; no comments. Its seven decisions are taken as settled. Its plan asks
for tests of "the three meanings of a unit", a runnable example on a simulated survey written as
records, a kept measurement of `repeat_visits` and `repeat_few` both ways, and the article's
definition of a unit made to match the function.

## Probes (2026-12-25, not kept)

**The two designs both ways.** 400 surveys each, seed 3, the camera spread, truth 30:

| design | form | mean | SD | interval holds 30 | coverage estimate less own | flagged |
|---|---|---|---|---|---|---|
| 15 sites x 10 | visits | 23.92 | 6.98 | 0.740 | 0.013 | 0.058 |
| | pooled | 28.95 | 11.62 | 0.895 | 0.001 | 0.192 |
| 60 sites x 10 | visits | 30.50 | 5.21 | 0.915 | 0.002 | 0.045 |
| | pooled | 31.59 | 6.98 | 0.955 | 0.000 | 0.020 |

About 2.5 seconds a design. The logged recovery run has the visits form at 24.20 and 30.32. #59's
own probe, at its seed, had 24.4 and 29.6 at 15 sites and 30.2 and 31.1 at 60. Pooled estimates
vary more from survey to survey. Pooled at 60 sites is 5.3% above the truth with a Monte Carlo
error of 1.2%, so its side of the 5% bar is not known.

**One estimate, not the average.** 700 surveys each, seed 5:

| design | form | mean | SD | RMSE | median interval width |
|---|---|---|---|---|---|
| 15 sites x 10 | visits | 24.6 | 7.0 | 8.9 | 25 |
| | pooled | 28.9 | 10.5 | 10.6 | 38 |
| 60 sites x 10 | visits | 30.2 | 4.9 | 4.9 | 14 |
| | pooled | 31.2 | 5.7 | 5.8 | 19 |

The pooled estimate was the closer of the two in 61% of surveys at 15 sites and 50% at 60.

**A name in no row of the table** is `NA` in `pk_history_build()` wherever a unit's no-taxon row is
`NA`, so that function's rule cannot be carried over to it unchanged.

**Units through the table.** `pk_history_units(x, by = "visit")` runs on the example records and
names units `site04 / site04-a` and `site04 / site04-b`.

**What the taxa of a table are.** The example Wildlife Insights bundle has five species and
`Setup_Pickup` (12 rows). Its matrix is 5 species by 7 sites, two of the sites all zeros.

**How often a cell is unknown.** In the provincial electrofishing files, 1.0% of 51,587 visits hold
a fish nobody identified (`SP`, `AF`), which hides every fish code from knowledge 0.22.0, and 467
of 61,388 passes have no record. So on such a table every taxon is unknown somewhere: leaving taxa
out would leave none, and leaving sites out costs few.

## The code it meets

- `pk_history_build()` works out what each survey unit says of a taxon in about ten lines
  (`detected`, `rest`, `state`), used by its visit, replicate, count and day branches.
  `history_fill()` already pools units into a cell by the rule wanted here.
- `R/pk_history_build.R` and `R/records-columns.R` are in `recovery_sources_none`: no digest reads
  them. A new step goes in `records_steps`.
- The code digest is of parsed code, so a roxygen line in `R/pk_fit_richness.R` moves nothing.
- `richness_incidence()` refuses an `NA` cell and says to leave out the unit or the species.
- `_pkgdown.yml` takes any `pk_history_*` export.
- 881 mutation rows on `main`. Eleven quote the lines around the helper, three quote `records_steps`.

## Errors Encountered

| Error | Resolution |
|-------|------------|
| A probe counted passes that caught nothing as unknown (46% of visits) | Read `pass_status`: `nfc` is a known zero, `no_record` is the unknown one |
