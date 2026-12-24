## Outcome

The five radix sorts of text keys in `pk_history_build()`, `pk_events_group()` and
`pk_effort_tally()` (#118) now sort through `text_rank()` and `text_order()`
(`R/pk_history_times.R`), so a site, survey, visit or replicate name of unknown encoding, as
`read.csv()` returns it, no longer stops them at "Character encoding must be UTF-8, Latin-1 or
bytes". A text key is sorted by its rank among the sorted distinct strings, so one name spelled
in Latin-1 in some rows and in UTF-8 in others is one place; a string declared Latin-1 is sorted
by its UTF-8 bytes, so the spelling that comes first does not set the order; and
`pk_events_group()` groups by the same ranks it sorts by. Learned in the review: a fix placed in
`text_rank()` left the same defect in `history_sorted()`, and a test that put its detections past
the window left the grouping half unguarded. The pasted keys that still split in a C locale, a
Latin-1 visit label, and a Latin-1 native session are left to #135.

## Measurement

Before the fix every new first-key test errored, and the two-spellings tests gave events `1 1 2`
(session locale) and `2 1 3` (C) for `1 2 3`, and an effort order `v3 v1 v2` for `v1 v2 v3`.
After it, histories (by visit, by 7 days, with `min_share`), events and the three tallies are
`identical()` to `origin/main`'s on the example bundle and on a shuffled copy with names beyond
ASCII. 121 of 121 mutation rows on the four touched `R/` files are noticed (eight re-pointed,
ten added); the full suite had 0 failures in 611 tests. The public scan of the tree finds the
same hits on the branch and on `main`.

## Evidence

`data-raw/logs/recovery_run/20261217_i129_recovery_mutate_rows.txt`

Closed by: the pull request for branch 129-backlog-move-12-text-keys-before-a-radix
