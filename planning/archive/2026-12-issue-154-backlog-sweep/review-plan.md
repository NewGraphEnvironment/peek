# Plan review of the backlog sweep 2026-12-24 (#154)

Blockers raised: 0
Owner forks: 0

A Plan agent read the plan, the drafted text, the issues, the open pull requests and the code the
batches name on 2026-12-24 (UTC). Each finding was checked before it was folded.

## Findings and verdicts

1. **Assumption: "it shares its files with no other open issue", of #151, was false.** Confirmed in the
   singles' own bullets and pull request #128's diff. Folded: it shares no run or decision, and the
   issues and the pull request that edit its files are named.
2. **Assumption: "41 to 49 minutes" was the last four runs only.** Confirmed: the last eleven passing
   runs took 39 to 65. Folded everywhere, and batch 21 asks for more than one run a side.
3. **Assumption: a shifted picture "still outside its deployment stays in" #126's table, where #153's
   body refuses such a shift.** Confirmed. Folded: the table shows which deployments need a shift.
4. **Gap: batch 21's Touches line lacked `CLAUDE.md` and two log directories.** Confirmed. Folded.
5. **Gap: most of move 16's gate questions are not the owner's.** Confirmed in #153's body, which
   refuses a shift outside the dates and leaves its form to the plan. Folded: two questions stay at
   its gate, and the rest are the plan's, with suggested answers.
6. **Ordering: the umbrella was filed before the review of its text.** Confirmed. Folded: a review
   before step 7 and another after the last edit; the umbrella's draft is written after the go's stamp.
7. **Gap: once #128 or #136 merges, the other conflicts with `main`.** Confirmed by `git merge-tree`.
   Folded in both merge cases, with move 17's state cell.
8. **Scope: which gate passes this plan.** Confirmed: 0 closures. Folded under "Decided at the gate".
9. **Gap: #151, as its own umbrella, does not carry batch 21's warnings.** Confirmed. Folded: one
   comment on #151, shown in the report. The runner's core count is left to the move's plan.

Checked and held, by the review: the frozen set and the placed count, the six clashes, the waits, no
closure missed, both pull requests' state, the word counts, the reader's and the tests' claims, and
nothing private in the text.

## Files the plan names

```
planning/backlog.md
planning/active/findings.md
R/pk_records_wi.R
R/records-wi.R
R/records-wi-checks.R
R/records-columns.R
tests/testthat/test-pk_records_wi.R
tests/testthat/test-recovery-overlap.R
tests/testthat/test-recovery-multiscale.R
tests/testthat/test-recovery-occupancy.R
data-raw/recovery_mutate.R
data-raw/bayesian_alignment_check.R
DESCRIPTION
.github/workflows/R-CMD-check.yaml
research/records.md
research/lessons.md
research/dependencies.md
```
