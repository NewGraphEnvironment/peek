# Plan review of #28, 2026-12-31

Blockers raised: 2
Owner forks: 1

Each finding was read against the code; B1, B2, G2, G3, G7 and G8 were also reproduced by a probe.
All are folded into `task_plan.md`; none was declined.

| finding | verdict |
|---|---|
| B1 the event file has no campaign column, so an empty drop could not be named by campaign and id | true: folded, the key is `eventID` and `eventDate` (567 pairs, 146 empty); both calls are written out (2, 3) |
| B2 an absent record with a time, or a taxon absent and present in one event, is refused by `pk_records_check()` | true: folded, presence is settled per event and taxon first (7) |
| G1 which file supplies a value in an Event-core archive | folded (3, 9) |
| G2 an event at two sites; the text `NA` as a locality | true, 154 event rows: folded (3, 4) |
| G3 two offsets in one event pass the check and stop a later step | true: folded (3, 12) |
| G4 the date forms, `+9:30` among them | folded as a list (5) |
| G5 status words, a count beside `absent`, a record with no name | folded (6, 7, 8) |
| G6 the attributes had no contents and no test | folded (13, Phase 2) |
| G7 `pk_history_times()` names one reader in its message | true: folded (12, Phase 3) |
| G8 measuring one package alone overwrites the survey | true: folded (Phase 1) |
| G9 a visit's bounds under `dates = "record"` | folded (5) |
| G10 the issue drafts miss two lines | folded in `findings.md` |
| A1 a `Z` that is not true passes unseen | folded, a check by longitude (13) |
| A2 whether an empty event is an absence | the owner's: open decision 4 |
| C1 totals can agree while rows are wrong | folded, compared by key (Phase 4) |
| C2 a test that only runs the later steps | folded, typed values (Phase 3) |

The review found the scope, the phase order and the archives' counts sound. It did not recheck the
weir's or the underwater camera's counts.

## Files the plan names

```
R/pk_records_dwca.R
R/records-dwca.R
R/records-columns.R
R/pk_history_times.R
R/pk_records_check.R
R/pk_records_wi.R
R/records-wi.R
R/records-wi-checks.R
R/pk_records_fdis.R
R/pk_records_pool.R
R/pk_history_build.R
R/pk_history_units.R
NAMESPACE
DESCRIPTION
NEWS.md
CLAUDE.md
tests/testthat/helper-dwca.R
tests/testthat/test-pk_records_dwca.R
tests/testthat/test-pk_history_times.R
tests/testthat/test-recovery-bundle.R
data-raw/records_dwca_compare.R
data-raw/records_wi_compare.R
data-raw/recovery_mutate.R
data-raw/dependencies_measure.R
data-raw/dependencies_candidates.csv
data-raw/dependencies_tables.py
data-raw/bayesian_alignment_check.R
data-raw/public_scan.py
research/records.md
research/boundary.md
research/public.md
research/dependencies.md
research/dependencies.csv
research/lessons.md
research/recovery.md
vignettes/peek.Rmd
planning/backlog.md
```
