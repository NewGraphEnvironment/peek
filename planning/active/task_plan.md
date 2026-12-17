# Task: Backlog move 12: text keys before a radix sort (#129)

**If we do it:** each step after the read takes a table whose names carry accents, as
`read.csv()` returns them. **If we never do:** a history whose first site is named "Rivière",
or an event grouping or effort tally whose first survey is, stops at a radix sort with an error
that names neither.

Move 12 of `planning/backlog.md`: batch 16, one member, #118. First of three moves on the steps
after the read; move 13 edits two of the same steps.

## Decided at the gate

No decision was left for the gate (the issue body: "At the gate: nothing"). The remedy is the
one #118's body names: each of the five radix sorts of text keys goes through the bytes-marked
sort in `R/pk_history_times.R`, called where the sorts are, not through `enc2utf8()`, and not
moved into `R/utils.R`. The mechanism choices below were made while planning and in its review,
on 2026-12-17 (`review-plan.md`).

- **A sort of several keys sorts each text key's rank, not a bytes-marked column.** One helper,
  `text_rank(v)`, beside `text_order()`: `match(v, text_sorted(unique(v)))`. Why: marking each
  column splits one name spelled Latin-1 in some rows and UTF-8 in others into two places in
  the sort, though `match()` holds them one name. `text_sorted(unique(v))` alone covers the one
  single-key sort (`history_sorted()`).
- **`pk_events_group()` groups by the same ranks it sorts by** (the review). Its group is a
  paste of the three keys, and in a C locale `paste()` keeps two spellings apart where `match()`
  does not; with ranks in the sort and text in the group, one site seen 10 minutes apart would
  come out worse than on `origin/main` (`1 2 3` for `2 1 2`). From the ranks it is `1 1 1` in
  both locales.
- **This also fixes a case that is wrong today:** one site spelled both ways, detected at
  10:00, 11:00 and 12:00 with a 30-minute window, gives events `1 1 2` on `origin/main` and
  `1 2 3` here. A table spelling one name two ways now sorts and groups it as one, which also
  changes the order of an effort tally by visit and of a history by replicate on such a table.
- **The helper goes in `R/pk_history_times.R`,** which is not in the move's `Touches:` line.
  It is in `records_steps`, outside every model's code digest, so it calls for no logged run.
- **The tests run in the session's locale and in C, with no skip,** as the existing test of
  `pk_history_times()` does, in place of #118's "skipped outside a UTF-8 locale".
- **Two neighbouring defects are not in this work** and are filed as #135: a Latin-1 visit or
  replicate label stops `pk_history_build()` at `as.numeric()`, and in a C locale the keys a
  history and an effort tally paste keep two spellings apart. Neither is a radix sort, and both
  are on `origin/main`. This PR does not close #135.

## Phase 1: Batch 16, a test for each sort and the fix (#118)

- [ ] Before building: `bash "$T/skills/_shared/members_check.sh" "$(git remote get-url origin)" 129 "$(git branch --show-current)" --batch 16`, with `T` set first by `source <the conventions repo's checkout>/skills/_shared/<conventions repo>_shared.sh; T=$(<conventions repo>_published_tree <the conventions repo's checkout>)`: it is a function of that file, not a command. On a non-zero exit or any line but `FREE`, build nothing of this batch: write the line under `## Open decisions` and stop.
- [ ] Tests first, one per sort, each with its first key marked `unknown` (`Encoding(s) <- "unknown"` on a `\u` literal) and each run in the session's locale and then in C, as `test-pk_history_times.R` does it; names and order compared by bytes (`charToRaw`), values written out:
  - `history_sorted()` (`tests/testthat/test-pk_history_build.R`): a site first (`visit = "visit"` and a number of days), and a visit label and a replicate label (`replicate = TRUE`), with several names so the order is asserted
  - the pair sort (same file): `visit = "replicate"` with a site first; this path reaches that sort and no sort of site names
  - `pk_events_group()` (`test-pk_events_group.R`): the marked survey on the first row that is a detection, with a site and a taxon beyond ASCII too; `out$event` written out, which follows the sort
  - `pk_effort_tally(by = "visit")`, and `by = "day"` with `"week"` (`test-pk_effort_tally.R`): a survey first, one test for each of the two sorts
- [ ] Two tests of one name in two spellings, `latin1 <- "Rivi\xe8re"; Encoding(latin1) <- "latin1"` and `utf8 <- "Rivi\u00e8re"` (two strings: one literal cannot mix `\x` and `\u`), run in both locales, each asserting the exact vector (a set of events passes on `origin/main` in C):
  - `test-pk_events_group.R`: sites `c(latin1, utf8, latin1)` detected at 10:00, 11:00, 12:00 give `out$event` `c(1L, 2L, 3L)`. No other arrangement: U,L,L is right already
  - `test-pk_effort_tally.R`: sites `c(latin1, utf8, latin1)`, visits `c("v2", "v3", "v1")` starting 2024-06-05, 06-07 and 06-03; `pk_effort_tally(x)$visit` is `c("v1", "v2", "v3")`
- [ ] Run the three test files: every new test fails, the first-key ones with "Character encoding must be UTF-8, Latin-1 or bytes", the two-spellings ones on their values (say so in `progress.md`)
- [ ] `text_rank()` beside `text_order()` in `R/pk_history_times.R`: `text_rank <- function(v) match(v, text_sorted(unique(v)))`, with a comment saying why a rank and not a marked column: strings `match()` holds equal share a place
- [ ] `R/pk_history_build.R`: `history_sorted()` becomes `function(v) text_sorted(unique(v))` (no `NA` reaches it: `site` and `visit` are never missing and both replicate paths refuse one first, which matters because `sort()` drops `NA` and `text_sorted()` keeps it); the pair sort takes `text_rank(pair$site)`
- [ ] `R/pk_events_group.R`, ranks computed once and used by the sort and by the group:
  ```r
  survey <- text_rank(x$survey[det])
  site <- text_rank(x$site[det])
  taxon <- text_rank(x$taxon[det])
  o <- order(survey, site, taxon, seconds, method = "radix")
  det <- det[o]
  seconds <- seconds[o]
  group <- paste(survey[o], site[o], taxon[o], sep = "\002")
  ```
- [ ] `R/pk_effort_tally.R`: both sorts' text keys through `text_rank()` (`survey`, `site`, `visit`, `replicate`; `survey`, `site`), each as `o <- order(...)` then `x[o, ]`; `replicate`'s `NA` keeps its place last. The visit sort's call is 123 characters on one line, so wrap it, keeping `order(text_rank(u$survey), text_rank(u$site), ` whole on its first line for the rows below
- [ ] The same outputs before and after, on the example bundle and on a shuffled copy of it with names beyond ASCII written as `\u` literals (marked UTF-8, so `origin/main` can read them): every history, events and tally identical. Run the comparison from a script outside the repository, against a worktree of `origin/main`

## Phase 2: Mutation rows, NEWS and checks

- [ ] `data-raw/recovery_mutate.R`: re-point the eight rows whose source the change removes: `history-row-order`, `history-row-visit-label`, `events-unsorted`, `events-any-taxon` (both its edits), `events-by-visit`, `events-any-site`, `effort-visit-unsorted`, `effort-period-unsorted`
- [ ] Add a row restoring the plain text key for each of the five sorts: `history_sorted()` back to `sort(unique(v), method = "radix")`; `text_rank(pair$site)` to `pair$site`; in events `survey <- text_rank(x$survey[det])` to `survey <- x$survey[det]`; and `text_rank(u$survey)`, `text_rank(tally$survey)` to the bare column
- [ ] Add two rows for the two-spellings tests: (a) `file = "R/pk_history_times.R"`, `tests = "pk_events_group|pk_effort_tally"` (not `pk_history_times`, where nothing notices it), replacing `text_rank()` with one that marks the column "bytes" as `text_order()` does, its `if (any(u))` guard included, and returns it; (b) `order(text_rank(u$survey), text_rank(u$site), ` to `order(text_rank(u$survey), u$site, `, `tests = "pk_effort_tally"`
- [ ] Check that every row's source is found exactly once, by parsing `mutations` and counting, without running any
- [ ] `git merge origin/main` (the open pull request for #121 edits `NEWS.md`, the mutation table and `R/pk_history_times.R`), then commit, then run by id every row on the four `R/` files touched (rows `main` added to them included), from a copy of the script; all noticed, and each new test turned red by a row. Log to `data-raw/logs/recovery_run/<yyyymmdd>_i129_recovery_mutate_rows.txt`
- [ ] `NEWS.md`: one bullet under `# peek (development version)` (add the heading if `main` has none), no version change: the steps after the read take names beyond ASCII of unknown encoding, and hold one name spelled two ways as one in a UTF-8 locale. PR body `Bump: patch`, closing #118 and #129
- [ ] `lintr` compared per file with `origin/main`, against a scratch install of the branch (the installed peek is a release behind and would not know `text_rank()`)
- [ ] `devtools::test()` once on the final code (about half an hour); `test-recovery-bundle.R` and `test-references.R` pass, so no model's digest moved and no cited line broke
- [ ] A lesson, if the build learns one, in `research/lessons.md`: the candidate from the review is that a sort and the grouping after it must hold the same strings equal

## Validation

- [ ] Tests pass
- [ ] `/code-check` clean (once over the branch with `/code-check branch`)
- [ ] PWF checkboxes match landed work
- [ ] `python3 data-raw/public_scan.py --only tree`, with the terms its header names, before the archive
- [ ] `/planning-archive` on completion

How each change is proved: each sort by a test that errors before the fix and passes after, in
both locales, and by a row that restores that sort and is noticed; the choice of ranks by the
two-spellings tests and their rows; "nothing else moved" by the identical outputs.
