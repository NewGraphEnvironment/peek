## Outcome

A unit, site or visit in a detection-record table is now keyed by place, not by pasted text, in
every step after the read: `records_key()` takes the `match()` code of each column and pastes the
codes, so a name spelled in Latin-1 and in UTF-8 is one name in a C locale (`pk_records_check()`,
`pk_history_build()`, `pk_effort_tally()`, `pk_history_units()`, `pk_history_times()`). A name in a
message or a returned name is the first row's own text, in UTF-8 where it is declared Latin-1
(`records_text()`, `records_first()`). A Latin-1 visit or replicate label no longer stops
`pk_history_build()` (`history_order()` reads a number from ASCII text only), and in a Latin-1
session `text_order()` reads text of unknown encoding as Latin-1. The gate's one question, which
spelling a unit carries, was answered by mechanism: the first row's characters in UTF-8. A
three-round `/code-check branch` found one defect, `text_order()` on an empty vector in a Latin-1
session (`Encoding<-` takes no zero-length value), which only a run of the files in that locale
reaches; it was found in round 2 and fixed with a test and a mutation row.

## Measurement

On `main` at the plan: a Latin-1 visit label stopped with `invalid multibyte string`; in a C locale
a site in two spellings gave an `NA` where the taxon was detected, 20 rows of effort by day where
10 are right, and 4 by week where 2 are right. On the branch each is right in the session's UTF-8
locale, in a C locale and in `en_US.ISO8859-1` (`findings.md`). The mutation rows: 25 of 25
noticed, then 3 of 3 after round 2; all 823 rows' sources are found exactly once. The whole suite
ran green (623 tests, 1 skipped) before round 2's one-line fix, and the six touched test files
ran green in all three locales after it.

## Evidence

`data-raw/logs/recovery_run/20261219_i140_recovery_mutate_latin1*`

Closed by: the pull request for branch 140-backlog-move-15-latin-1-names-in-the-his
