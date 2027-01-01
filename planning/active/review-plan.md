# Plan review: read an underwater camera trap's workbook into detection records (#194)

Blockers raised: 1
Owner forks: 3

Read 2027-01-01 (UTC) by a fresh reader against the issue, the code and the published workbook, before the
baseline. Each claim with a number was run again here before it was folded; all reproduced. The
counts the plan holds in Phase 3 reproduced too.

| | finding | verdict |
|---|---|---|
| R1 | Blocker: one offset a window cannot be named by its visit, since 81 windows have 69 starts, and `wi_offset_read()` refuses a repeated name | folded: named `site / visit` |
| R2 | Gap: an unannotated window was unknown by one rule and left out by another, and leaving it out turns an unknown day into a 0 | folded: a window under the bar stays as one unknown row |
| R3 | Gap: leaving windows out can lose a site and shorten the history (five of six devices at 75%) | folded with R2 |
| R4 | Gap: the share is by window, so a history cut by days cannot use it (16 of 261 daily zeros have no annotated video) | folded: a `videos` attribute, from which a share by day is built |
| R5 | Assumption: a newt named only to its family read as a miss for each newt species moves the answer (32% or 43%), and the readers' precedents differ | owner fork: decision 3 |
| R6 | Gap: decision 2 did not say that nobody knows whether the unannotated videos were watched | owner fork: in decision 2, with the article to open |
| R7 | Gap: decision 2's options were not described evenly, and the backlog's rule counts rows, not videos | owner fork: in decision 2, (a) said to be too low without allowing for the share |
| R8 | Assumption: the count rule is not the cameras' rule, and can count one animal twice (278 of 557 counts above 1) | folded: called this reader's own, the double count said |
| R9 | Gap: no rule or test for a window with no video inside it, one start with two ends, `windows`, a bad `min_annotated`, spaces and empty rows | folded: a rule and a test each |
| R10 | Gap: a date cell at midnight has no time | folded: named as a third form |
| R11 | Assumption: the added 59 seconds count twice in a day's effort where windows touch | folded: in the help, with a test |
| R12 | Ordering: the comparison's log would predate the last fixes | folded: run again in Phase 5 |
| R13 | Gap: generated files not named | folded |
| R14 | Ordering: #104's parked plan edits the same file and mutation row | folded: in Phase 1's merge |

Nothing found wrong in the date forms, a video as a device and a second (no two in a window are under 60 s
apart), decision 1, or what #28's branch changes.

## Files the plan names

```
R/pk_records_uct.R
R/records-uct.R
R/records-pcr.R
R/records-wi.R
R/pk_records_wi.R
R/records-columns.R
R/pk_records_check.R
R/pk_records_pool.R
R/pk_effort_tally.R
R/pk_history_build.R
R/pk_history_times.R
NAMESPACE
man/pk_records_uct.Rd
man/pk_history_times.Rd
inst/extdata/uct_example.xlsx
tests/testthat/fixtures/uct.xlsx
tests/testthat/test-pk_records_uct.R
tests/testthat/test-pk_history_times.R
tests/testthat/test-recovery-bundle.R
data-raw/fixtures_uct.R
data-raw/records_uct_compare.R
data-raw/records_pcr_compare.R
data-raw/logs/records_uct_compare
data-raw/logs/recovery_run
data-raw/recovery_mutate.R
data-raw/bayesian_alignment_check.R
research/records.md
research/boundary.md
research/public.md
research/dependencies.md
research/lessons.md
vignettes/peek.Rmd
CLAUDE.md
NEWS.md
planning/backlog.md
```
