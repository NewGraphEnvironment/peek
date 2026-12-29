# Plan review for #161, 2026-12-27

Blockers raised: 1
Owner forks: 0

A `Plan` agent read the plan against the issue, the backlog's batch 23 and the code, and ran its own probes. It found
the rule true for every route it ran: visits, replicates, the array, days, days from each site's start with a share, and
cuts made before or after pooling. Findings marked "reproduced" were run again before being folded in.

1. **Blocker. A name in no row turns a known "not caught" into "cannot say".** Reproduced. Folded: only the names a survey
   holds are read, the rest warned about; a hand-worked test, the drawn test and a mutation row.
2. **Assumption. Open decision 3 gave shifted times of day as a cost of one option only.** Reproduced: both move them.
   Folded: the option names the double counting, and the help says pooling can move other species' times.
3. **Assumption. Open decision 1 said renaming reads a catch as a miss.** Reproduced: it is refused or reads "cannot say" as a
   miss. Folded.
4. **Acceptance. The matrix comparison would compare almost nothing,** since the matrix refuses unknown cells. Its
   mechanism is in the code (`R/pk_history_matrix.R`, the refusal); its counts, 3 and 126 of 150, were not run again. Folded: compared with the site's own state,
   on tables with few unknown cells, the number compared asserted.
5. **Acceptance. The pooled catch is not the sum of the names' catches where one is unknown.** Reproduced. Folded: the sum over
   the names caught, and the help says it is the least that was caught.
6. **Acceptance. The last call of the table check has no test that can go red.** Read, not run: a valid table gives valid rows. Folded: the mutation row
   removes the first call, and the last is a safeguard, said so.
7. **Gap. Pooling can hide a table the history refuses, two offsets in one unit.** Reproduced. Folded: `records_clock()` is
   called first, with tests and a row.
8. **Gap. The returned rows were not fully specified.** Reproduced for the count on an unknown row. Folded: place, count, and list and matrix columns.
9. **Gap. Nothing ran the function on a reader's output.** Folded: a test through `pk_records_fdis()`, and the example camera
   bundle once.
10. **Gap. Open decisions 1 and 3 did not say what cannot be undone.** Folded.
11. **Ordering. The knowledge update came after the tests that need it.** The library holds 0.19.0. Folded: first in Phase 1.

## Files the plan names

R/pk_records_pool.R
R/records-columns.R
R/pk_history_build.R
R/pk_history_matrix.R
R/pk_records_fdis.R
R/pk_records_check.R
R/pk_history_units.R
R/pk_history_times.R
R/pk_events_group.R
NAMESPACE
man/pk_records_pool.Rd
man/pk_history_build.Rd
man/pk_history_matrix.Rd
man/pk_records_fdis.Rd
_pkgdown.yml
tests/testthat/test-pk_records_pool.R
tests/testthat/test-pk_history_build.R
tests/testthat/test-pk_history_matrix.R
tests/testthat/test-pk_history_units.R
tests/testthat/test-pk_records_fdis.R
tests/testthat/test-recovery-bundle.R
tests/testthat/helper-records.R
research/records.md
research/lessons.md
CLAUDE.md
NEWS.md
data-raw/recovery_mutate.R
data-raw/logs/recovery_run/README.md
data-raw/bayesian_alignment_check.R
planning/backlog.md
