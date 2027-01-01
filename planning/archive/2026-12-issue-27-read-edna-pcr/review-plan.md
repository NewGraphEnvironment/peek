# Review of the plan for #27, before the baseline (2026-12-31)

Blockers raised: 1
Owner forks: 0

A fresh read-only reviewer read the draft against the issue, the backlog and the code. "Reproduced" means
the claim was run again here before it was acted on; "read" means it was checked in the file.

1. **Blocker, folded (reproduced).** `NA` rows and blank cells turn negatives into unknowns in the default
   history: 0, 0, blank read `NA` from a long file and 0 from a wide one, and species in wells of their own
   read `NA` for every negative sample. Now a blank gives no row in both shapes, a sample whose species
   share no replicate label is refused, labels shared in part are warned about, and both kinds of history
   are tested. The reviewer would put this to the owner; it is not, since the rule kept is the one the
   table already has ("a PCR not run has no row") and the ids stay as the source wrote them.
2. **Gap, folded (read).** The pike file needs `date` named by two arguments; "named twice" now means a
   header the file repeats.
3. **Gap, folded in part.** #104 needs columns by well. The shared function takes extra columns; the readers
   get no argument for them, since neither published survey needs one and the help says how to join.
4. **Gap, folded (reproduced: a date cell and a number come back as their own types).** The workbook rules are written out.
5. **Gap, folded.** A blank species, the reach of `na`, a blank date, a unit with two dates, trimming.
6. **Gap, folded.** The wide reader has its own list of refusals.
7. **Acceptance, folded.** One blank rule for both shapes, and the long file is tested both ways.
8. **Acceptance, folded (reproduced).** Only a quoted header fails on a byte-order mark today.
9. **Gap, folded (read).** The seven mutation rows on `wi_csv_read()` are run too.
10. **Gap, folded.** Replicate covariates built by column are wrong once gaps close: help, example, NEWS.
11. **Assumption, corrected (reproduced).** A fit that leaves out a site drops the labels.
12. **Acceptance, folded (read).** Compared after putting back by label, and the fit to 1e-8.
13. **Gap, folded.** Renaming sites is a documented step.
14. **Acceptance, folded (measured).** The arrays compared are rebuilt here; species not assayed at 2, 10, 1 and
    2 of 179 station-dates are set aside first.
15. **Ordering, folded (read).** Each reader's file joins `records_readers` in its own phase.
16. **Ordering, folded.** Mutation rows are written with their tests; the last phase only runs them.
17. **Gap, folded (read).** The next full survey is told to add readxl's verdict.
18. **Scope, declined in part.** Kept as one pull request, since the owner's decision 3 is part of this issue;
    Phase 1 is committed and reviewed on its own.
19. **Gap, folded in part.** Decision 2 is rewritten for the owner and says what each choice costs to undo.
    The blank rule and the columns not carried stay decided here, for the reasons in 1 and 3.

## Files the plan names

```
R/pk_history_build.R
R/pk_history_matrix.R
R/pk_fit_multiscale.R
R/pk_records_check.R
R/pk_records_fdis.R
R/records-columns.R
R/records-wi.R
R/recovery.R
tests/testthat/test-pk_history_build.R
tests/testthat/test-pk_records_pool.R
tests/testthat/test-pk_records_wi.R
tests/testthat/test-recovery-bundle.R
tests/testthat/helper-records.R
data-raw/recovery_mutate.R
data-raw/records_fdis_compare.R
data-raw/dependencies_measure.R
data-raw/dependencies_candidates.csv
data-raw/dependencies_tables.py
data-raw/logs/dependencies_measure/README.md
data-raw/bayesian_alignment_check.R
data-raw/public_scan.py
research/records.md
research/boundary.md
research/public.md
research/dependencies.md
research/lessons.md
vignettes/peek.Rmd
DESCRIPTION
NAMESPACE
NEWS.md
_pkgdown.yml
CLAUDE.md
```
