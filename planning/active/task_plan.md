# Task: Read several taxa as one species: should the history builder pool them? (#161)

**If we do it:** a survey whose crews could not always tell two species apart can be read for the two
together, in one call that keeps the difference between "not caught" and "cannot say". **If we never
do:** each user pools by hand, and the easy ways to do it write a miss where one of the two was caught.

Batch 23 of `planning/backlog.md` (move 19): #161, one pull request.

## Decided by the owner

Answered at the plan gate, 2026-12-29 (issue body, "Answered at the plan gate"), each as (a):

1. **How peek reads several names as one species:** a small function that takes a table of records and gives
   one back with the names read as one species. Histories, catches and the species matrix all see it, and no
   existing function changes. Once released it cannot be withdrawn without breaking users' scripts.
2. **Its name:** `pk_records_pool()`, in the help with the readers and the table check.
3. **The pooled rows take the place of the separate names' rows.** Each detection is in the table once, and
   the user keeps the table they started with for the separate species.

## Decided at the gate

What follows is mechanism, decided at the park, written for (a) of each question above.

**The call: `pk_records_pool(x, taxa, name)`.** `taxa` is the names to read as one, as the table writes
them; `name` is what the pooled species is called. `name` may be one of `taxa`. A `name` the table
already uses for a taxon outside `taxa` is refused, since its rows would be mixed with the pool's.

**One rule: a unit says of the pool what its names say together.** Each name is read by
`history_state()`, the one place a unit's word on a taxon is read, so the two cannot drift:

- caught where any name was caught; otherwise unknown where any name is unknown; otherwise not caught.
- So the pooled history is the names' own histories put together cell by cell, by that same rule. This
  is the test the function is held to, for every kind of visit.
- It settles the two cases where #161's rule and the helper over several names differ, both in a unit
  whose no-taxon row says it cannot tell: with a 0 for only some of the names the pool is unknown;
  with a 0 for every name it is not caught.
- Only the names a survey holds are read; the rest are left out, with a warning for a name in no row of the table. A name in no row of its survey would
  otherwise be unknown wherever a unit's no-taxon row is `NA`, and turn a known 0 into unknown (plan
  review, reproduced). `pk_history_matrix()` treats such a name the same way. "Holds" is per survey, so two surveys
  in one table are pooled as each would be alone.

**The rows written.** A unit with no row for any of the names is left as it is: its other rows already
say the right thing. In a unit with one:

- caught: one row for each `time` a name was detected at (two names at one time become one row, which the
  table check requires), with the sum of their counts, or no count where one of them has none.
- not caught: one row, `NA` or 0.
- caught **and** another name unknown, with every detection timed: the unknown row is kept beside the
  detections. #161's rule drops it. Dropping it is wrong for a camera: a deployment that saw one name in
  week 1 and cannot say of the other reads weeks 2 and 3 as misses. In the prototype's 150 drawn tables
  the rule with the row kept gave no difference from the names' own histories; dropping it gave 78 in
  the histories of days (`findings.md`). An electrofishing pass has no times, so it gets one row a pass, as #161 asks.
  The pull request says where this departs from #161's text.

A pooled row sits where the first row merged into it was. `count` is a number (double), and is `NA` on an
unknown row even where the source gave one; on a row of 0 it is 0 where every row merged has 0, else `NA`.

**Other columns** are kept where the rows merged into one agree, and are `NA` where they differ; a
column that is a list or a matrix is `NA` on a merged row. `records_clock()` is called before pooling, so a unit whose
rows give two `utc_offset`s is refused as a history of days refuses it, and pooling cannot hide it. A table
with an `event` column is refused: `pk_events_group()` numbers events for each taxon apart, so the pool
comes first, and the message says so.

**A name in no row gives a warning**, as `pk_history_build()` gives. With
no row for any name the table comes back as it was, with the warning.

**The help says what the function cannot know:** a joint code (`BT/DV`) is a name of its own and hides
both species where the table says so, so a group that leaves it out reads a pass that caught only it as unknown there and as a miss elsewhere; fish counted
under a code left out are not in the count; where one name was caught and another is unknown the count is the
least that was caught; pooling before events are grouped can move other species' times of day a little, since
one animal is no longer two events; counts at one time are added, so an animal given two names in one second is
counted twice. The help of `pk_history_build()`, `pk_history_matrix()` and `pk_records_fdis()` points to it.

**No logged run and no article.** `R/pk_history_build.R` and `R/records-columns.R` are in no model's
recovery sources, and the new file goes in `records_steps`.

## Phase 1: The function

- [x] Read the owner's answers to the three open decisions first; where one is not (a), revise this phase before writing code: all three are (a)
- [x] knowledge 0.22.0 or later in the library the tests run against, before any test is read as passing: the fish-reader tests skip below it and the mutation script stops at a skip. Update it, or use a private library where other work is using the shared one, and report it: 0.23.7 in a private library, the shared one left at 0.19.0
- [x] Tests first, red (`tests/testthat/test-pk_records_pool.R`):
  - #161's example: pooled as "char", every cell of the history but the last is 1, and the catch is 2, 1, 3, 0; the whole returned table is the one worked by hand, rows and order
  - each state worked by hand, one unit each: both caught; one caught and one unknown; one unknown and one 0; 0 for some names beside a no-taxon `NA` row (unknown); 0 for every name beside one (0), and the same with a third name the survey never holds (0, with the warning); a third name held by the other survey of a table only; no row for any name beside a no-taxon `NA`, a no-taxon 0, and another taxon only (unit untouched)
  - tables drawn at random with a set seed, timed and untimed: the pooled history `identical()` to the names' own put together (only the names the table holds), for `visit = "visit"`, `"replicate"`, `replicate = TRUE`, a number of days, and `from = "site"` with `min_share`; the pooled catch the sum over the names caught, unknown only where the pool is; and `pk_history_matrix()` on the pool against each site's state from `pk_history_build()` on a copy whose visit and replicate are joined, as `test-pk_history_matrix.R` does, on tables drawn with few unknown cells, with the number compared asserted (the matrix refuses an unknown cell, so freely drawn tables would compare 3 in 150). The put-together side is written in the test from `pk_history_build()` on the names, never from the function
  - a camera with one name seen in week 1 and the other unknown: weeks 2 and 3 are unknown, worked by hand
  - two names at one time: one row, counts added; a missing count among them gives no count, and `count = TRUE` then refuses it as it does today; an untimed and a timed detection in one unit stay two rows; two times under a second apart stay two rows
  - other columns: agreeing kept (`utc_offset`, `KEY`), differing `NA`, a list column and a matrix column; rows of other taxa come back unchanged, in their order
  - the returned `count` in each form: a double from an integer column; `NA` on an unknown row that had one; 0 and `NA` merged
  - each of `bad_offsets` (`tests/testthat/helper-records.R`) refused, the offsets on two names of one unit
  - through `pk_records_fdis()` on passes with `BT`, `DV`, `BT/DV` and an unidentified fish: with the joint code and without it, each pass's state and catch worked by hand (skipped below knowledge 0.22.0)
  - names spelled in Latin-1 and UTF-8 are one name, in both locales; two surveys in one table are pooled apart
  - `name` one of `taxa`; one name in `taxa`; a name given twice; pooling again under another name
  - refused: `name` already used by another taxon, an `event` column, `taxa` that is `NA`, empty, `NULL`, a factor, blank or white space, and `name` that is `NA`, blank, or not one string. A table with no rows comes back with no warning; a name in no row warns
  - the two orders give one history: pooled then `pk_history_units(cuts = )`, and the reverse (the histories, not the rows, which may differ)
- [x] `R/pk_records_pool.R`: `pk_records_check()` first (called again on the result only as a safeguard, said so in a comment, since no valid input should fail it); `records_clock()`; `matrix_taxa()` checks `taxa`; units by `records_unit_key()`; times told apart by `as.numeric()`, as the table check does; no loop over units. An example on #161's records, and one that ends in `pk_history_build(count = TRUE)`. Run it once on the example Wildlife Insights bundle before the review
- [x] `records_steps` in `R/records-columns.R` gains the file, with its comment; one sentence and a `seealso` in the help of `pk_history_build()`, `pk_history_matrix()` and `pk_records_fdis()` (roxygen only: every history is unchanged); `_pkgdown.yml`'s sentence on the first section; `devtools::document()`; `pkgdown::check_pkgdown()`
- [x] `lintr` on the changed files against `origin/main`'s count; `/code-check` or the branch review below

## Phase 2: Notes, NEWS, mutation rows

- [x] `research/records.md`: a short section on several names as one species (the rule, the unknown row kept, the joint code) and the header's dates and issues. It is past the research check's length (4,530 words by `wc -w`), so it ends no longer than it began
- [x] `CLAUDE.md` above its marker: the function in the list, "All four are listed in `records_steps`" made five, and the `records` row of the names table, which says reading and checking only
- [x] `NEWS.md` under a development heading: `pk_records_pool()`, with #161
- [x] `data-raw/recovery_mutate.R`:
  - re-point the rows that quote `records_steps`' lines where the new entry moves them (`records-steps-missing`, `-units-missing`, `-days-missing`, `-matrix-missing`), and add one for the new file
  - a row for each guard and rule of the function: any name caught read as a miss; an unknown name read as 0; the unknown row beside timed detections dropped; two names at one time left as two rows; counts not added; a missing count read as 0; the names' rows left in; another taxon's rows taken; differing columns kept; `event` let through; `name` in use let through; the no-row warning silent; the first check of the table removed; two offsets in one unit let through; a name the survey never holds read by the rule; the row order lost
  - the header's list of row groups gains this one
  - check every row's source against the tree without running any, before running rows by id
- [x] `/code-check branch`, its fixes in, and `main` merged in (the open pull request for #151 edits `CLAUDE.md`, `data-raw/recovery_mutate.R`, `research/lessons.md` and `data-raw/logs/recovery_run/README.md`; the work on #162 may edit those, `research/records.md` and `NEWS.md`), before the rows run
- [x] The rows on every file the branch touched run by id with `--workers=8`, logged as `data-raw/logs/recovery_run/<yyyymmdd>_i161_recovery_mutate_pool.txt` and described in that folder's `README.md`, all noticed. Not the whole table: no model's source changes
- [x] The whole suite, test files split into groups and run side by side, never one after another; `R CMD check`'s examples; `data-raw/bayesian_alignment_check.R` once
- [x] `research/lessons.md`: what the branch learned, under its topic

## Plan review

`review-plan.md`: 11 findings, all folded in above. The one Blocker was the rule for a name the survey never holds.

## Validation

- [x] Tests pass
- [x] `/code-check` clean (each commit, or once over the branch with `/code-check branch`)
- [x] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

How each change is proved: the pooled table by #161's example and each state worked by hand; the rule by
the drawn tables, against the names' own histories; each guard by its mutation row; that nothing else
moved by the existing history tests and `test-recovery-bundle.R`. The pull request says `Bump: minor`.
