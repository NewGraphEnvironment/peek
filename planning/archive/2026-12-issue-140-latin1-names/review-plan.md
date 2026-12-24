# Plan review of #140 (Plan agent, 2026-12-18, read against `main` at 9b3d87d)

Blockers raised: 1
Owner forks: 0

Each finding was probed or read before it was folded or declined.

- **Blocker, folded.** The planned test of `history_by_days()`'s `paste(i, period)` cannot fail on
  `main`: it pastes two numbers (`R/pk_history_build.R:291`). Dropped from the tests and from
  Phase 3 (the key phase).
- **Gap, folded (probed).** A first spelling is not what `paste()` returns: in a C locale
  `paste()` of a Latin-1-marked name writes the literal text `Rivi<e8>re` (bytes `3c 65 38 3e`;
  `enc2utf8()` of it gives the characters). The label rule is now `enc2utf8()` on strings
  marked Latin-1 only, then paste; and the issue's gate question (which spelling) is answered
  as the first spelling's characters in UTF-8, which is the same text as the UTF-8 spelling, so it
  is a mechanism and is no longer listed under open decisions (the owner can overrule at the resume).
- **Gap, folded.** `units_label()` pastes `value` as well as `site`; a `by` column spelled two ways has
  the same split. Added to the fix and the test.
- **Gap, folded.** The clash check's meaning is stated: it keeps comparing the label text, built from
  first spellings, so the test at `test-pk_history_units.R:65` stays.
- **Gap, folded.** `records_unit_label()` is also read for a visit (no replicate,
  `pk_records_check.R:133`): it takes a column set. A missing replicate prints `NA`, as now.
- **Gap, folded.** `tapply()` group names are digit strings under a number key: `as.integer()` and then
  the first row. The message's example unit moves from sorted text to table order.
- **Gap, folded.** The number key is `match()` of the pasted integer codes, not a product; `pair` and
  `where` carry the taxon's code.
- **Gap, folded.** The `history_short` test is `visit = <days>`, `min_share > 0`, two spellings, one row
  each; the times test needs an `event` column and a `sites` table; the `history_order()` test
  runs in the session's own UTF-8 locale (a C pass is vacuous); the text-order test makes its
  text `Encoding<- "unknown"`.
- **Ordering, folded.** Existing mutation rows whose exact source is rewritten stop the script
  (`history-row-key`, `effort-surveys-merged`, `history-replicate-start`, and perhaps
  `history-row-visit-label`, `times-event-text-keys`, `rank-latin1-bytes`): Phase 4 re-anchors
  them first.
- **Assumption, folded.** The `text_order()` flag is sound (reproduced the `1 1 2` against `2 1 1`
  ranks on `main`); `text_sorted()` and `text_rank()` take the default, so two mutation rows: one
  deletes the branch (noticed by the flag test), one flips the default (noticed only where
  `en_US.ISO8859-1` exists).
- **Scope, declined as a split.** Six R files, five test files and about twelve rows is heavy; the
  two mechanisms are independent. Kept as one PR with the Latin-1 phase built first, as one
  measured issue and one mutation chain; the review of the branch can cut it.
- **Callers, checked.** `records_unit_key()` is read at `pk_records_check.R:103`,
  `pk_history_build.R:183`, `pk_effort_tally.R:50`, `pk_history_units.R:138,173`;
  `records_unit_label()` at `pk_records_check.R:109,133` and `pk_history_units.R:144,182,202`;
  none in tests, vignettes or `data-raw/` bar the `recovery_mutate.R` row text.
- **Collisions, checked.** A number key built through `match()` cannot collide where text did not; a
  unit with `replicate = NA` and one with the text `"NA"` in one visit are two units now, as the
  mixed-replicate check reports.

## Files the plan names

R/records-columns.R
R/pk_records_check.R
R/pk_history_build.R
R/pk_effort_tally.R
R/pk_history_units.R
R/pk_history_times.R
R/recovery.R
tests/testthat/helper-records.R
tests/testthat/test-pk_history_build.R
tests/testthat/test-pk_effort_tally.R
tests/testthat/test-pk_records_check.R
tests/testthat/test-pk_history_units.R
tests/testthat/test-pk_history_times.R
tests/testthat/test-recovery-bundle.R
data-raw/recovery_mutate.R
data-raw/public_scan.py
NEWS.md
research/lessons.md
research/records.md
research/recovery.md
planning/backlog.md
