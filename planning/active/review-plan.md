# Plan review: Read a digital PCR laboratory's per-well results into detection records (#104)

Blockers raised: 3
Owner forks: 3

One Plan agent read the draft against the issue, the code and the documents it names (2026-12-31), and
ran the numbering rule on about 1,500 random files. The numbers are its own. Findings 1, 3, 9 and 14
were run again here and hold; 2, 17 and 23 were read at the line.

| # | kind | finding | verdict |
|---|---|---|---|
| 1 | Blocker | `pcr_table()` drops every row whose `detected` is `NA`, so an ambiguous well never reaches the table and its sample reads 0 | folded: it is told which rows were run |
| 2 | Blocker | a sheet added to `pcr.xlsx` breaks a test on its four sheets | folded: a second workbook |
| 3 | Blocker | numbered before failed wells are left out, two targets listed in different orders are each unknown where both were negative | folded: numbered after |
| 4 | Gap | no signature | folded: written in full |
| 5 | Gap | what a rerun was can sit in two columns, and a list of every run's word means listing every plate | owner fork: decision 3 redrawn; the arguments take columns and values |
| 6 | Gap | the blanks rule forces an order of steps that was not stated | folded: nine steps |
| 7 | Gap | a flagged row with no site did not say which sample it marks | folded |
| 8 | Gap | `blank` had no stated default | folded: none, and the same for `retest` and `cleaned` |
| 9 | Gap | species are unknown where first wells differ in number, with no rerun, and nothing said so | folded: every such sample counted, and `taxa` the way out |
| 10 | Gap | keeping first runs is wrong for a cleaned sample | folded, in the help and its example |
| 11 | Gap | a default of 1 accepted droplet reads a poor well as a negative with no message | folded: no default, in decision 2 |
| 12 | Gap | a well listed twice: within a sample or the file | folded: the file |
| 13 | Gap | a run date given as `date` stops on a replicate number the user never wrote | folded: one date a sample, asked first |
| 14 | Gap | `pk_records_check()` drops the attribute `blanks` | folded: attached last |
| 15 | Acceptance | two of the claims on filtering were false as worded | folded: cells for one, `NA` for the other |
| 16 | Acceptance | the real season cannot be found from these files | folded: its place is given at the build, and the pull request waits |
| 17 | Ordering | `document()` came too late, and new code can break a mutation row whose own text never moved | folded |
| 18 | Scope | what an ambiguous well does to its sample is the owner's | owner fork: decision 5 |
| 19 | Scope | the least droplets a well needs, and the stored names, are the owner's | owner fork: decisions 2 and 6 |
| 20 | Gap | three decisions did not say whether they can be undone | folded |
| 21 | Assumption | a species found only in blanks reads 0 | folded: `NA` |
| 22 | Assumption | a warning on empty flags would fire on nearly every read | folded: dropped, and the help says a blank nobody flagged cannot be told |
| 23 | Gap | documents not listed | folded |

Found sound by the reviewer: one run to a unit in every random file; keeping the first runs gives the
history of a file that held only those; `pcr_read()` can be split with the present tests unedited; the
refusal of species run apart is rightly not asked; no logged run; one reviewable pull request unless
decision 4 (b) is chosen.

## Files the plan names

CLAUDE.md
NEWS.md
R/pk_history_build.R
R/pk_records_check.R
R/pk_records_pcr_long.R
R/pk_records_pcr_wide.R
R/records-columns.R
R/records-pcr.R
data-raw/bayesian_alignment_check.R
data-raw/fixtures_pcr.R
data-raw/public_scan.py
data-raw/recovery_mutate.R
research/boundary.md
research/dependencies.md
research/lessons.md
research/public.md
research/records.md
tests/testthat/fixtures/pcr.xlsx
tests/testthat/helper-records.R
tests/testthat/test-pk_records_pcr_long.R
tests/testthat/test-pk_records_pcr_wide.R
vignettes/peek.Rmd
