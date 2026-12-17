# Plan review for #129 (backlog move 12: text keys before a radix sort)

Blockers raised: 0
Owner forks: 0

A `Plan` agent read the drafted plan against the two issues, the code, the tests and the
mutation table on 2026-12-17. Each finding was reproduced on `origin/main` `71545b9` and on a
scratch copy carrying the planned edits before it was folded or declined.

The review put two questions to the owner (findings 2 and 8: widen this work, or file it).
Neither is under `## Open decisions`, so `Owner forks` reads 0: the move's body limits the work
to the five radix sorts and says a further piece is filed as its own issue, so both defects are
filed as #135 and the scope is unchanged.

| # | finding | verdict |
|---|---|---|
| 1 | Acceptance: the two-spellings test can pass on `main` (U,L,L arrangements; a C locale with a set comparison) | Folded. Reproduced: U,L,L gives `1 2 3` on `main`, and C gives `2 1 3`. The plan names the arrangement and an exact vector |
| 2 | Assumption: `match()` and `paste()` do not agree in a C locale | Folded, and more than the review proposed. With ranks in the sort and pasted text in the group, a C locale gives `1 2 3` for one site seen 10 minutes apart, where `main` gives `2 1 2`: worse. The events group is now built from the same ranks (`1 1 1` in both locales). The history and effort keys that split the same way on `main`, sorting apart, are in #135 |
| 3 | Gap: the effort and replicate orders change too, and only events is tested | Folded: an effort two-spellings test and its row. The pair sort is covered by its own restore row |
| 4 | Ordering: `$T` is a placeholder the builder cannot run | Folded, in the words an earlier plan of this repository used and its build ran |
| 5 | Gap: the `text_rank()` row's `tests` and replacement | Folded |
| 6 | Gap: the effort visit line is over 120 characters unwrapped (123) | Folded |
| 7 | Ordering: the before/after comparison needs UTF-8 names; merge `origin/main` before the long checks | Folded. The open pull request reads as conflicting with `main` today |
| 8 | Scope: a Latin-1 visit or replicate label still stops `pk_history_build()`, at `as.numeric()` | Confirmed, and it does so on `main`. Not a radix sort, and #118 asks about site and taxon names: in #135, not in this work |

Checked out by the review: ordering unchanged on every table that works on `main` (random
tables in UTF-8 and C); no `NA` reaches `history_sorted()`; `replicate`'s `NA` keeps its place;
each planned test reaches its sort with the marked string first; no file is in a model's
recovery sources; `research/references.csv` anchors do not move.

## Files the plan names

```
R/pk_history_build.R
R/pk_events_group.R
R/pk_effort_tally.R
R/pk_history_times.R
tests/testthat/helper-records.R
tests/testthat/test-pk_history_build.R
tests/testthat/test-pk_events_group.R
tests/testthat/test-pk_effort_tally.R
tests/testthat/test-pk_history_times.R
tests/testthat/test-recovery-bundle.R
tests/testthat/test-references.R
data-raw/recovery_mutate.R
data-raw/public_scan.py
NEWS.md
research/lessons.md
```
