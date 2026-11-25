# Plan review for #69 (carrying #64 and #39)

A Plan agent, read-only, spawned 2026-11-25 at 15:17 UTC beside Phase 0 and returned while
Phase 1 was being committed. It read the plan, `findings.md`, the issues and the code at HEAD,
and ran nothing. Its findings are below in its own order, each with what was done; a claim was
probed before it was folded or declined. No blocker.

## Gap

| # | finding | verdict |
|---|---|---|
| 1 | The pinned counts are held only for a file named `bayesian_alignment.md` (check L330, L421), so a second model's file would never be held to its pins and would print PASS | **Folded** (read at L328-332: true). Phase 2 box: the name test goes; Phase 3 plants a wrong pin of each count on the second file |
| 2 | `MD=` reads one path and has no design for two files | **Folded.** Phase 2 box: `MD=` stands in for one model's file and is refused unless one model is named |
| 3 | `mentions` counts a model's shared files too: multi-scale's `/aic/` is 4, `/c.?hat/` 1, not the 2 and 0 `findings.md` gave | **Folded** (counted: `R/fit-object.R` 2 and `R/pk_fit_multiscale.R` 2 for `/aic/`; `R/pk_diag_gof.R` 1 for `/c.?hat/`). The tripwire keeps reading every file of the model; `findings.md` corrected |
| 4 | A run of one model overwrites the day's log, which then reads as a full run | **Folded** (`data-raw/log_name.R` L40-41: one name a day a branch). A subset run writes no log, and a log's head names the models run |
| 5 | The numbers pool per model has no place for an occupancy number, and #39's three points each compare with occupancy | **Folded.** A model's pool is its own rows and the pattern model's |
| 6 | What the check asks of any file is not in Phase 3's template: a page in the row itself, a page of each book, the two headings | **Folded** into Phase 3's box for the file. The pages a model's file lists are the ones read for its rows |
| 7 | Decision 3 has no home for a fact no row restates (the three passes' values; closure's coverage and "none of the eight checks"; "every quantity inside the bar"; sites sharing one occupancy) | **Folded.** The first, second and fourth were already written into their rows or kept in *Where it stands* by Phase 1's commit. The third was missed: `falling_p_case` said "brings it inside the bar", and now says "every quantity". Decision 3 carries the sentence |
| 8 | #64's "sections a reader can navigate by" has no box | **Declined.** #64's `## Decisions` (written in Phase 0) says it is met by a file per model; the table is not split, so `table_rows()` is not at risk |
| 9 | "Limits of this review", the check's header and the runner's docstring go stale with Phase 2 | **Folded** into Phase 2's runner box; "Limits" was revised in Phase 1 and is revised again when multi-scale's file exists |
| 10 | A model's own id equal to a pattern id without being declared the pattern's is not guarded | **Folded.** The listing is held both ways |

## Ordering

| # | finding | verdict |
|---|---|---|
| 1 | Phase 2's "second small fixture model" has to be a model the package lists, with a rule, a small fit and logged checks: that is multi-scale's entry, which Phase 3 builds | **Folded.** The second model's planted cases moved to Phase 3 |
| 2 | Phase 1's log must be committed before Phase 2's first run replaces it | **Folded.** Committed with this file |
| 3 | Move 3 (#68) is open and edits what #39 anchors: #44 moves `check_terms()` out of `R/pk_fit_multiscale.R`, #49 decides a rule value, its logged run rewrites the numbers pool | **Folded.** A `## Decisions` line on #68: its pull request owes the check on both files |

## Assumption

| # | finding | verdict |
|---|---|---|
| 1 | "25 settings" for multi-scale is untrue; the check would ask 29 (9 defaults, 2 of the bar, 8 of the rule, 10 check names) | **Folded.** It agrees with the count `findings.md` gave for occupancy's 24. Phase 3 says 29 |
| 2 | A per-model file must own the 11 shared settings too, under decision 4 as written | **Folded**, with Scope 1: decision 4 revised |
| 3 | Unheld `file:line` citations also sat in *Where it stands* (`R/recovery.R:216`) | **Already done**: the rule written before the edit says none stays, and none does (counted: 0 of 41) |
| 4 | The store's md5 has changed: `a607e293…` on this machine, not `75f15d9a…` | **Folded** (read: true). The pattern file's header now says the md5 is the store's as it was on 2026-11-16; Phase 3 records the one it reads |

## Scope

| # | finding | verdict |
|---|---|---|
| 1 | Owning shared settings in every model's file repeats about seven pattern rows, against "a fact is said once"; an owner could name a pattern row instead | **Folded.** Decision 4 revised, and #69's and #39's bodies with it |
| 2 | "Keeps *Where it stands*" is a rewrite: two paragraphs leaned on the deleted one | **Already done**: both were rewritten in Phase 1 ("recovery reports every quantity twice"; "where a hard case breaks an assumption on purpose") |
| 3 | The second fixture model is not small: 29 settings | **Noted.** It is the real entry, built once in Phase 3 |

## Acceptance

| # | finding | verdict |
|---|---|---|
| 1 | "The refactor moved nothing", shown by a PASS log, passes on a broken refactor: the log does not show which settings were asked or that the pins were compared | **Folded.** The proof is the planted-defects run diffed before and after, with the log beside it |
| 2 | "ALL AS EXPECTED" needs its numbers stated before the run | **Folded.** Phase 1's were: 103 cases, 58 failures, 56 seen, 2 excused, and the run gave them |
| 3 | The runner's substitutions after Phase 2: a `count=1` regex rewrites only the first entry and its assert still holds; four strings would be in both entries; FAIL lines name no model | **Folded.** Each substitution asserts one match inside the entry it means, and a planted case always runs one named model, so it cannot pass on another model's failure |
| 4 | "Re-pinned to the file" is vacuous unless the pin is derived | **Already done**: `findings.md` derives 27 less 2 and 124 less 5, each named, by a count made apart from the check |
| 5 | "53 rows and 24 settings before and after" holds under any deletion of prose | **Already done** in `findings.md`: the verdict line is unchanged, and the four numbers and five citations that left are named |
| 6 | The word count rewards moving prose into rows, which it does not count | **Folded.** `findings.md` gives the table's words: 3,398 before, 3,465 after |
| 7 | "Ids declared that way" has no stated syntax | **Folded**: `pattern = c(...)` in the model's entry |

## What it checked and found sound

The counts the plan starts from (53, 27, 124, 15 and 24; the last runner log's 104, 59, 57, 2);
every direct dependant of "The starting list"; "What should change" with no backticked id; the
four paragraphs and #13's two quotes in the closed issues' bodies; and every reader of the file
outside the named ones. One it names that the plan did not: `research/references.md` L131-147
names six row ids and "six `outside the books`", safe while no verdict moves, and none moved.
