# Findings — Backlog move 12: text keys before a radix sort (#129)

## Issue context

**If we do it:** each step after the read takes a table whose names carry accents, as
`read.csv()` returns them. **If we never do:** a history whose first site is named "Rivière",
or an event grouping or effort tally whose first survey is, stops at a radix sort with an error
that names neither.

Move 12 of `planning/backlog.md`. Run `/planning-init <this issue>`.

When the plan finds that a batch, or one of its members, is more than one PR's work, it carries
the first piece and files each other piece as its own issue naming move 12, and places it
nowhere in `planning/backlog.md`.

First of three moves on the steps after the read: move 13 edits two of the same steps.

## Batch 16: Text keys before a radix sort

**Why here:** one fix in each of the three steps that sort text keys by radix
(`pk_history_build()`, `pk_events_group()`, `pk_effort_tally()`; `pk_history_units()` sorts only
numbers); no file here is in a model's recovery sources, so no logged run.

**Touches:** `R/pk_history_build.R`, `R/pk_events_group.R`, `R/pk_effort_tally.R`,
`tests/testthat/test-pk_history_build.R`, `tests/testthat/test-pk_events_group.R`,
`tests/testthat/test-pk_effort_tally.R`, `data-raw/recovery_mutate.R`, `NEWS.md`

**The remedy, decided:** #118's body's (edited 2026-12-17). Each of the three steps'
five radix sorts of text keys, `R/pk_history_build.R:327` (`history_sorted()`, on every path)
and `:250` (only with `visit = "replicate"`), `R/pk_events_group.R:59`, and
`R/pk_effort_tally.R:56` (`by = "visit"`) and `:87` (`by = "day"` or `"week"`), sorts through
`text_order()` or `text_sorted()`, the bytes-marked sort `R/pk_history_times.R` already has,
called where they are. A radix sort checks the encoding of only the first element of its first
key: measured on 2026-12-17, a site of unknown encoding first in the table stops
`pk_history_build()`, and a survey name so marked stops the other two. So each sort gets a test
whose first key is so marked, reached through the argument that reaches it, and a mutation row.
Not `enc2utf8()`, which writes text beyond ASCII as escapes in a C locale, and which the
mutation table plants as a defect (`times-taxa-enc2utf8`). Not moved into `R/utils.R`, which
is in every model's recovery sources.

**At the gate:** nothing.

| issue | title |
|---|---|
| #118 | Text of unknown encoding stops the steps after the read at a radix sort |

### The member, #118

Its problem statement is the one above, with a reprex on a site named "Rivière". Its proposed
solution: every text key sorted through `text_order()` or `text_sorted()`, not `enc2utf8()`,
with a test per encoding case (skipped outside a UTF-8 locale) and a mutation row each. The
plan runs the tests in both locales instead. Neither issue carries a comment that asks for
anything (#129's one comment is the claim).

## Measured at planning (2026-12-17, R 4.5.2, `origin/main` at `71545b9`)

- **All five sorts fail as the issue says, in a UTF-8 and in a C locale.** Every history path
  stops on a site, a visit label or a replicate label so marked first; events and all three
  tallies stop on a survey name so marked, and not on a site.
- **The check is on the first element of the first key only:** `order(c("a", river), method =
  "radix")` and `order(c("a", "a"), c(river, river), method = "radix")` run.
- **The prototype** (a scratch clone, the plan's edits): every probe above runs in both
  locales, and histories (by visit and by 7 days, with and without `min_share`), events and
  tallies are `identical()` before and after on the example bundle and on a shuffled copy of it
  with site, survey and visit names beyond ASCII.
- **Two spellings of one name** (Latin-1 and UTF-8), three detections an hour apart: events
  `1 1 2` today, `1 2 3` with ranks. Marking each column instead puts the two spellings apart in
  the sort. In a C locale `paste()` keeps a Latin-1 and a UTF-8 spelling apart though
  `match()` does not (an unmarked and a UTF-8 spelling are two strings to both): the history
  by replicate gives `0 NA` for `0 1` and the effort by day two rows for one, on `main` (#135).
- **Eight mutation rows' sources** are removed by the edits (797 rows counted on the final
  design): `history-row-order`, `history-row-visit-label`, `events-unsorted`,
  `events-any-taxon`, `events-by-visit`, `events-any-site`, `effort-visit-unsorted`,
  `effort-period-unsorted`.
- **The design after review** (events' group from the sort's ranks): `1 2 3` and `1 1 1` in
  both locales, identical to `main` on the two comparison tables, and each of the two
  two-spellings rows, planted by hand, turns its assertion wrong.
- **Nothing else moves:** none of the six `research/references.csv` rows on these files anchors
  on a line that changes, the alignment check's files name none of them, and `man/` is
  unchanged.
- **The open pull request for #121** edits `R/pk_history_times.R` (other hunks than the
  helpers), `data-raw/recovery_mutate.R` and `NEWS.md`. Whichever merges second merges the
  first in; any row it adds on `pk_history_times.R` is run by id with the rest.
- **Not looked into:** the readers have radix sorts of their own (`R/pk_records_fdis.R`,
  `R/pk_records_wi.R`). They are not steps after the read and are outside #118.
