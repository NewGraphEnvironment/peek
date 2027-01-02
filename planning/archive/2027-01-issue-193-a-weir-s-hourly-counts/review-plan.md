# Plan review for #193, 2026-12-31

Blockers raised: 0
Owner forks: 1

One Plan reviewer read the plan against the issue, the code and the published file. Each finding was
checked before it was folded or declined; the numbers it gave were run again and agree.

1. **Scope: the 30-day rule drops real data from other files** (a second run in autumn, a winter's count).
   Folded, by removing the rule: only the seven dates the owner named are left out.
2. **Gap: the likely intent can be wrong** for a block across a month end, or longer than the true season.
   Settled by 1: the intent is the owner's, written with the dates.
3. **Gap: date errors the rule misses are not stated.** Folded: the help says no other is looked for.
4. **Acceptance: the 30 and 31 day boundary is ambiguous.** Settled by 1.
5. **Gap: the checks have no ids, groups or verdicts, and several blocks no defined output.** Folded: a table
   of the six rows; one block only, by 1.
6. **Gap: the matrix refuses this table, and events and times of day say less than they seem to.** Folded:
   tests for the matrix, effort and events, and help lines.
7. **Gap: a line of commas alone would stop the read.** Folded, with a test.
8. **Assumption: -8 is an inference, and a default other readers do not have.** Folded as a stated reason and a
   check row; the default stays, since the layout is one dataset's.
9. **Assumption, the owner's: the question on the name left out that only this layout is read, and until when
   the name can change.** Folded into the open decision.
10. **Gap: `site` is a name here and a column in the PCR readers.** Folded: the help says so.
11. **Acceptance: the correction on the published file had no pass condition.** Folded, with the five counts.
12. **Acceptance: nothing ties the help's correction to its test.** Folded: the same lines in both, each saying so.
13. **Gap: row order not stated.** Folded, tested on rows out of order.
14. **Gap: an hour the file does not list is not counted.** Folded as a help line; the published file has none.
15. **Ordering: the comparison's log can go stale.** Folded: run again after the last change.
16. **Scope: the alignment check's box does nothing.** Folded: dropped; no row cites a file the plan changes.
17. **Gap: two comments name the PCR readers as the only users.** Folded.
18. **Assumption: the dictionary gives the hour of `2400-0059`, not its date.** Folded: both are cited.

## Files the plan names

R/pk_records_weir.R
R/records-columns.R
R/records-pcr.R
R/records-wi.R
R/pk_records_wi.R
R/pk_records_check.R
R/pk_history_build.R
R/pk_history_units.R
R/pk_history_matrix.R
R/pk_effort_tally.R
R/pk_events_group.R
tests/testthat/helper-records.R
tests/testthat/test-pk_records_weir.R
data-raw/records_weir_compare.R
data-raw/records_pcr_compare.R
data-raw/recovery_mutate.R
data-raw/public_scan.py
research/records.md
research/boundary.md
research/public.md
research/lessons.md
vignettes/peek.Rmd
CLAUDE.md
NEWS.md
