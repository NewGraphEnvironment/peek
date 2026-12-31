# Plan review: #176, backlog sweep 2026-12-31

Blockers raised: 1
Owner forks: 1

One reviewer, on 2026-12-30, read the plan, the draft, the edit script and all 18 other open issues, and gave its
results as tables: Touches, each added sentence, the report, the waits, the umbrella and the placed count. It ran no
tests and did not open the published source files, the two books or other repos beyond crate. Each finding was checked
against the file it names before it was folded.

| finding | verdict |
|---|---|
| B1, Blocker: #56 and #80 became moves against the owner's answer of 2026-11-26, singles in order, unsaid | held; they stay singles in the draft, and the change is asked under Open decisions |
| G1: `data-raw/recovery_run.R` names the recovery notes in a string that every digest reads; some comments say that file has the tables | held; batch 31 |
| G2: batch 30 lacked the references record and notes, and listed removal's alignment file with no reason | held; both added, one dropped |
| G3: the reads need the check's body file or named numbers, since their CSVs are not among its five | held; batches 33 and 34. The planted-defects script is dropped from both, as #56's body says it needs no edit |
| G4: a reader that takes a table contradicts the family's definition | held; the suggestion is now a path, and the three options are in the gate |
| G5: nothing said how a Darwin Core archive's XML is read | held; batch 29 and its gate |
| G6: batch 29's gate left out the workbook question | held; added |
| G7: a new suggested package changes the dependency survey's files | held; batches 27 and 29 |
| G8: batch 31 lacked two log READMEs and the alignment check's logs | held; added |
| G9: `research/lessons.md` was in no Touches line and is a word under its limit | held; added to 27, 29, 32, 33 and 34, with no net length said in 27 |
| G10: "no file under `R/`" holds for batch 28's suggested answer only | held; reworded |
| O1: the order of #80 after #56 rests on the owner's word of 2026-11-26 | held; dated so, with the check's body as a second reason |
| O2: move 22 could ship the wide reader first | held; the long reader goes first |
| O3: #56 and #80 meet #83's question | held; one line in batch 30 |
| A1, A2, A4, A5, A6: five sentences false or misleading | held; each reworded |
| A3: the reason for keeping singles fits #81 too | held in part; the reason now says a yes is a design and logged runs of its own, which #81's suggested answer is not |
| S1: #81 and #83 got no line in their bodies | held; added. They share one pull request, and each stays short |
| S2: batch 32 also changes the first page's last section | held; added |
| C1, C2: batch 31 had no finish line, and its list of tests is four lists | held; a done-when, and one list |

After the folds the edit script was run with both answers to the open decision: each applies once, refuses a second
run, and leaves only this pass's own issue unplaced.

## Files the plan names

planning/backlog.md
CLAUDE.md
DESCRIPTION
_pkgdown.yml
R/records-columns.R
R/pk_history_build.R
R/pk_diag_gof.R
R/pk_fit_multiscale.R
R/recovery.R
R/recovery-occupancy.R
data-raw/recovery_run.R
data-raw/recovery_tables.R
data-raw/bayesian_alignment_check.R
data-raw/bayesian_alignment_check-model.R
inst/extdata/records_example.rds
vignettes/peek.Rmd
tests/testthat/test-pk_history_build.R
research/README.md
research/records.md
research/boundary.md
research/public.md
research/dependencies.md
research/recovery.md
research/recovery_gof.csv
research/references.csv
research/references.md
research/lessons.md
research/lessons_results.md
research/bayesian_alignment.md
research/bayesian_alignment_multiscale.md
research/bayesian_alignment_removal.md
