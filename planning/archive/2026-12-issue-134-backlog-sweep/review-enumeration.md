# Code-check enumeration, branch review (#134)

Round 3 found a defect inside round 1's fix: the count of move 13's shared files counted R files
alone while it said "files". The mechanism round 3 named: a count written from a source, then
kept in a new place or after its source changed, without saying what it counts. That sentence
had been found wrong twice, so its counts were cut rather than reworded a third time:
batch 19's text and #140's body now read "After move 12 (merged in pull request #138), and
before move 13, which edits some of the same steps" (`backlog_moves.sh lanes` prints the
overlap).

The set, by construction: every sentence of this branch's live text that carries a count, a
number or a quantifier (one, two, three, four, every, each, all, both, only, none, no, first, or
a figure with a noun), taken from the added lines of `planning/backlog.md` (`git diff
711c941...HEAD`) and from #140's body as it stands, by a grep over both split at sentence
ends. A claim made in both places is one row. The pre-merge draft in `findings.md` and the
review files are records, outside the set. 24 claims.

| # | claim | source checked | verdict |
|---|---|---|---|
| 1 | 32 open issues at the pass's read, moves 12 to 14 open | `findings.md`'s frozen set (32); the Moves table at `71545b9` | holds, as a dated record |
| 2 | two open issue bodies placed nowhere (#135, #132), with no comments | `unplaced` at `71545b9` (#135, #132 and the sweep's own #134); `gh` comments: none | holds |
| 3 | nothing under `R/` or `vignettes/` changed `76659e2` to `71545b9` | `git diff --stat` (rounds 1 to 3) | holds |
| 4 | batch 19's six R files split between `recovery_sources_none` (four) and `records_steps` (two) | `R/recovery.R`, `R/records-columns.R:75` | holds |
| 5 | unmarked 1.5.2 still CRAN's latest | CRAN (round 1) | holds |
| 6 | move 12 merged in PR #138, closing #118 and #129 | `gh` (rounds 1, 2) | holds |
| 7 | #135's two failures stand at `711c941` | re-run of #135's reproduction on the merged tree (this session and round 2) | holds |
| 8 | #135's added section names three keys and a Latin-1 session's sort, each in a file batch 19 touches | #135's body; Touches (`R/records-columns.R`, `R/pk_history_build.R`, `R/pk_history_times.R`) | holds |
| 9 | #137 and #139 filed since the report | `created_at` after the park (round 3) | holds |
| 10 | move 13 waits on PR #128 and now on move 15 | Moves row 13 | holds |
| 11 | PRs #128 and #136 both add to `research/lessons.md` | `gh pr view --json files` (rounds 1, 2) | holds |
| 12 | five research files and their word counts | `research_check.sh` at `71545b9` re-run (round 3) | holds |
| 13 | batch 19 has 1 issue | Order row 19, Moves row 15 | holds |
| 14 | one unit key shared by every step after the read | `records_unit_key()` in `pk_records_check()`, which every step runs first (`grep pk_records_check(` in all five step files) | holds |
| 15 | one test-and-mutation chain; no file in a model's recovery sources, so no logged run | `recovery_sources_none`, `records_steps` | holds |
| 16 | a name spelled two ways is two names to `paste()`, one to `match()` | #135's reproduction | holds |
| 17 | `pk_effort_tally(by = "day")` lists the one site twice on each day | 20 rows for one site and ten days, re-run | holds |
| 18 | the functions said to paste text (`records_unit_key()`, `pk_records_check()`, `key()`, `history_short()`, the day key, the unit's label, the place key) | grep of the files (Plan review, rounds 1 to 3) | holds |
| 19 | `text_order()` converts only strings declared `latin1` | `R/pk_history_times.R`, `text_order()` | holds |
| 20 | `text_rank()` holds two spellings as one rank; `pk_events_group()` ranks its keys with it | `R/pk_history_times.R`, `R/pk_events_group.R` | holds |
| 21 | the mutation row `times-taxa-enc2utf8` exists | `data-raw/recovery_mutate.R` (round 2) | holds |
| 22 | move 13 edits some of the same steps | `lanes`: `CLASH 13 15` names `R/pk_history_build.R`, `R/pk_effort_tally.R`, `R/pk_history_units.R` | holds (the cut sentence) |
| 23 | PR #128 edits `R/pk_history_times.R`, its test, `data-raw/recovery_mutate.R` and `NEWS.md` | `gh pr view 128 --json files` (rounds 1, 3) | holds |
| 24 | Order row 19: move 13 edits three of the steps | `pk_history_build()`, `pk_effort_tally()`, `pk_history_units()` | holds |

Nothing in the set sits above its source. The loop ends on this enumeration.
