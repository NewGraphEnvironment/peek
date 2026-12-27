# Plan review, #155 (Plan agent, 2026-12-25 UTC)

Blockers raised: 0
Owner forks: 1

Read against the issue, its two members and the code at `42c6487`. Seventeen findings, all folded
into `task_plan.md`, none declined. Findings 3, 4, 5, 9, 12, 13 and 14 were run on the code or read
off the made-up bundle first, and 6 and 7 read at the lines they name; each held.

**Gap**
1. The plan built only the recommended answers. *Folded: what each (b) changes, above the open decisions.*
2. A shifted picture still dropped has a moved time, which the planned help denied. *Folded: decision 5, Phase 2's help.*
3. A row put back by hand can also repeat a taxon at one second, which `pk_records_check()` refuses. *Folded: decision 7.*
4. Pictures of a deployment a `drop` fix removes: not said. *Folded: decision 1, not listed.*
5. What an empty window cell is, from a CSV and from a data frame. *Folded: decision 9. A date-time column is refused by the parse, with no message of its own.*
6. Five mutation rows' source lines are in the function Phase 2 edits. *Folded: Phase 2.*
7. `changed` would count shifts, and the new check's verdict was not said. *Folded: decision 13.*
8. Where the two surveys are, how they are read, and what a trial shift proves. *Folded: Phase 4.*

**Ordering**
9. The dropped table's row order was ambiguous, and naming the taxon first gives a logical column with no images. *Folded: Phase 1.*
10. `research/records.md` is counted before the last merge. *Folded: Phases 3 and 4.*

**Assumption**
11. A window cannot tell apart two resets to one factory date. *Folded: decision 10, Phase 2's help.*

**Scope:** none.

**Acceptance**
12. "By date, not time" had no test that needs it. *Folded: the whole-run reset is d1's.*
13. Some listed tests pass before the change. *Folded: Phases 1 and 2.*
14. Eight listed tests had no mutation row. *Folded: Phase 4.*
15. The checks compared with `main`'s need the new row out and row names reset. *Folded: Phase 4.*

**Open decisions**
16. Decision 1 did not say whether it can be undone. *Folded.*
17. The names `timestamp`, `window_from` and `window_to` are kept in people's files too, so they are the owner's. *Folded: open decision 2.*

## Files the plan names

R/pk_records_wi.R
R/records-wi.R
R/records-wi-checks.R
R/pk_records_check.R
man/pk_records_wi.Rd
tests/testthat/test-pk_records_wi.R
tests/testthat/helper-wi.R
data-raw/recovery_mutate.R
data-raw/logs/recovery_run/README.md
data-raw/logs/history_units_measure/README.md
vignettes/wildlife-insights.Rmd
research/records.md
research/lessons.md
NEWS.md
