# Plan review for #65, 2026-12-31

One reader with no part in the plan read it against the issue, batch 31, and the files at `1f97127`.
Each finding below was probed before it was folded in.

Blockers raised: 3
Owner forks: 0

1. **Blocker, folded.** The check on tables typed by hand compared single lines, and four separator
   lines repeat across sections. It now compares each table as one run of lines.
2. **Blocker, folded.** "Every old section identical in one file" was broken by the plan's own moves
   (two lists split, sections retitled, the header taken apart, four sections of one name). The check
   reads bodies without headings, the lists by point, and exempts the header by name.
3. **Blocker, folded.** Occupancy's named cuts save about 600 words, not 1,100, so the file would have
   ended near 3,200. The three sections on how a fit searches (258, 649 and 856 words) get a file of
   their own, and an expected count is said to be a forecast.
4. **Gap, folded.** Six cuts would have taken a fact cited from outside or a reason: each is now named
   as kept, and Phase 2 lists every such fact first.
5. **Ordering, folded.** The guards, the largest cut, came before the ledger. The ledger and its
   checks now open Phase 2.
6. **Acceptance, folded.** The words that mark a decision were too few, "a block no row names" could
   not be judged by heading, and rows keyed by number would shift at a merge. All three are changed.
   The block count is about 280; the script defines a block and prints its own.
7. **Acceptance, folded.** The search for old headings now takes a heading in quotes or beside
   `recovery`, and `planning/` is outside it.
8. **Gap, folded.** The file each comment and note should name is written beside it.
9. **Gap, folded.** The guards' file keeps the lesson on a guard seen red, and why a row that does not
   parse is refused.
10. **Gap, folded in part.** Of the logs said to be missing from the folder's README, seven are not in
    it and are listed; `20261116_02`, `20261116_03`, `20261121`, `20261122_i12` and `20261123_i14`
    match a line there, which the build reads.
11. **Assumption, folded.** Word counts corrected: the header 727, multi-scale 5,380, `CLAUDE.md`
    eight mentions; richness's cuts are about 200 words.
12. **Assumption, folded.** #99's sentence is no longer in the file; the passages on whole fish are
    named instead.
13. **Gap, folded.** The public scan's other arguments and the index's date are said. The research
    check is described and not named.
14. **Scope, folded.** The batch's **Touches** line gains the new files and log READMEs.

## Files the plan names

```
research/recovery.md
research/README.md
research/public.md
research/dependencies.md
research/histories.md
research/references.md
research/lessons_results.md
research/bayesian_alignment.md
research/bayesian_alignment_multiscale.md
research/bayesian_alignment_removal.md
data-raw/recovery_tables.R
data-raw/recovery_mutate.R
data-raw/recovery_run.R
data-raw/multiscale_starts.R
data-raw/bayesian_alignment_check.R
data-raw/public_scan.py
data-raw/logs/recovery_run/README.md
data-raw/logs/multiscale_samples/README.md
data-raw/logs/multiscale_shared/README.md
data-raw/logs/multiscale_starts/README.md
data-raw/logs/multiscale_time/README.md
data-raw/logs/overlap_interval/README.md
data-raw/logs/overlap_smoothing/README.md
data-raw/logs/removal_gof/README.md
data-raw/logs/richness_range/README.md
data-raw/logs/richness_units/README.md
R/pk_fit_multiscale.R
R/pk_fit_occupancy.R
R/recovery-multiscale.R
R/recovery.R
tests/testthat/test-pk_fit_overlap.R
tests/testthat/test-recovery-bundle.R
tests/testthat/test-recovery-occupancy.R
tests/testthat/test-recovery-occupancy-hard.R
tests/testthat/test-recovery-multiscale.R
tests/testthat/test-recovery-multiscale-hard.R
tests/testthat/test-recovery-removal.R
tests/testthat/test-recovery-overlap.R
tests/testthat/test-recovery-overlap-hard.R
tests/testthat/test-recovery-richness.R
planning/backlog.md
CLAUDE.md
```
