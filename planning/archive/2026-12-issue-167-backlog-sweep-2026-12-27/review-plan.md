# Plan review of the backlog sweep 2026-12-27 (#167)

Blockers raised: 1
Owner forks: 0

A Plan agent read the plan, the edit script and its draft, the members' bodies, both parked plans and
the code the batches name, on 2026-12-27. Every finding was checked on the files before it was folded.

## Findings and verdicts

1. **Blocker: batch 24's members were invisible to the backlog's reader.** Confirmed: `Members:` ended a
   line and the numbers stood on the next, so the reader listed none and the re-reads would have passed
   over #145 and #166. Fixed: each new batch's members sentence is a line of its own, and Validation reads
   the list.
2. **Ordering: move 21's wait on moves 18 and 19 is a shared file, not a need.** Confirmed against the
   sweep's rule, the owner's of 2026-12-14 and 2026-12-15. Folded: the wait is gone.
3. **Gap: batch 26's Touches lacked the README of the history units' logs,** which its own text names.
   Confirmed. Folded.
4. **Gap: the test holds two headings of `research/records.md`, not only the table.** Confirmed at
   `tests/testthat/test-pk_records_check.R:195`. Folded.
5. **Gap: two of #166's options were not in batch 24's gate,** a warning and the largest term's share.
   Confirmed; the warning's cost measured again here, occupancy's run alone. Folded.
6. **Gap: the note that a code change to #145 shares runs with #38, #81, #107 and #139 was lost** with its
   bullet. Confirmed. Folded.
7. **Scope: folding #99 reverses a go, and only the plan said so.** Confirmed. The pass's paragraph says it.
8. **Gap: orders stated in the report were written nowhere durable.** Confirmed. Folded into batches 24 and
   25; the plan says why only #65's body is edited.
9. **Assumption: move 19's plan writes `research/lessons.md`, where the text said "may".** Confirmed. The
   sentence went with the wait.

Checked and held, by the review: the edit script on origin's file and with move 18 or 19 ticked first;
the digests; the counts; the word counts; #166's and #99's examples, run again; the six clashes; the
placed count; that the text names nothing private. It did not repeat the 24-survey simulation or the
search of other repos.

## Files the plan names

planning/backlog.md
planning/active/backlog_edits.py
R/pk_diag_gof.R
R/pk_fit_occupancy.R
R/pk_fit_multiscale.R
R/pk_fit_removal.R
R/recovery.R
man/pk_diag_gof.Rd
man/pk_fit_occupancy.Rd
man/pk_fit_multiscale.Rd
tests/testthat/test-pk_fit_occupancy.R
tests/testthat/test-pk_records_check.R
data-raw/recovery_mutate.R
data-raw/logs/history_units_measure/README.md
research/bayesian_alignment.md
research/bayesian_alignment_multiscale.md
research/references.csv
research/references.md
research/lessons.md
research/records.md
research/recovery.md
research/boundary.md
research/dependencies.md
research/README.md
vignettes/removal.Rmd
DESCRIPTION
CLAUDE.md
NEWS.md
