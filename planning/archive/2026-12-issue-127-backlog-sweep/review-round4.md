# Review round 4: the enumeration of batch 16's claims

## Checklist read

- `code-check-python.md`: in full.
- `code-check.md`: the prose of all 14 H3s under `## Mechanisms`, table rows skipped. Leaned on most:
  "A guard's scope, escape hatches, and remedies" (restatements, compression both ways, ending by
  enumeration) and "One fact derived twice" (a line number is a derived fact, read at one commit).
  Not read: the headings under `## Rules that stand alone`, `## Security` and `## Spreadsheets and PDFs`.
  None applies to a Markdown-only diff.
- `code-check-r.md`: read "`sort()` and `order()` collate by `LC_COLLATE`, so a canonical form is
  locale-dependent", which holds the radix-sort encoding rule the batch restates. The other headings
  were not read: the diff has no R code.
- `code-check-shell.md`, `code-check-spatial.md`: no heading read. The diff uses none of their tools.

Index, diff and changed files read from file.

## Clean

No claim in the 28 passages is false against its source. One restatement outside them overstates
the overlap between moves, and it is listed below as the round's only finding.

## Findings

- **[severity: fragile]** `planning/active/task_plan.md:237`, and #130's live body, line 14: "Waits on
  ... move 12, which edits the same steps." This is the same fact as C6, C12 and #129's line "move 13
  edits two of the same steps", seen from the other move, and it gets the fact wrong.
  - Move 12 edits `pk_history_build()`, `pk_events_group()` and `pk_effort_tally()`.
  - Move 13 edits `pk_history_build()`, `pk_effort_tally()`, `pk_history_units()`, the reader
    `pk_records_wi()` and a new `pk_history_days()`.
  - So the two moves share two steps, not "the same steps". Move 12 edits one step move 13 does not
    (`pk_events_group()`), and none of move 13's other three.

  The `waits on` is right. Only the reason is overstated: a reader of #130 is told that move 12 rewrites
  the units and days code. The claims file's word filter did not catch this passage because it names
  neither #118 nor a sort.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

## Enumeration

Sources:
- #118 is its live body. It has no comments, and it carries "Edited 2026-12-17".
- The code is HEAD `3564852`. Its `R/`, `tests/` and `data-raw/recovery_mutate.R` are identical to
  `76659e2`, and `origin/main` has not moved past `76659e2` (fetched 2026-12-17).
- Measurements were run on R 4.5.2 in `en_US.UTF-8`, with `pkgload::load_all()`. Each stop was located
  by its call stack. C-locale measurements are marked where used.

| passage | claim | source | verdict |
|---|---|---|---|
| C1 | radix sorts of text keys in `pk_history_build.R`, `pk_events_group.R`, `pk_effort_tally.R` | code | holds: lines 250 and 327; 59; 56 and 87 |
| C1 | the first stops on #118's reproduction (a site of unknown encoding) | measured | holds: #118's exact reprex stops with "Character encoding must be UTF-8, Latin-1 or bytes" |
| C1 | the other two stop on a survey name of unknown encoding, their first key | measured | holds: events at :59, effort at :56 (visit) and :87 (day, week). An accented site first does not stop either |
| C1 | `pk_history_units()` sorts only numbers | code | holds: :188 and :247 are numeric |
| C1 | `min_share`, and one calendar from the first UTC midnight, in `pk_history_build()` | code | holds: `origin <- floor(min(begin) / 86400) * 86400` |
| C1 | the `outside` drop is in `R/pk_records_wi.R`; there is no `R/pk_history_matrix.R` | code | holds: :146-148; the file is absent |
| C1 | the history steps are in `recovery_sources_none` and `records_steps`, so no logged run | `R/recovery.R:300`, `R/records-columns.R:75` | holds: build, events and effort are in `_none`; times and units are in `records_steps` |
| C1 | #99's two sentences are still in `vignettes/removal.Rmd` and `research/recovery.md` | grep | holds: `removal.Rmd:527`, `recovery.md:1682` |
| C1 | unmarked 1.5.2 is CRAN's latest | CRAN DESCRIPTION | holds |
| C1 | #121 is in PR #128, which is open | `gh pr view 128` | holds: OPEN |
| C2 | move 12 is umbrella #129, batch 16, lane A, waits on nothing, `sonnet`; moves 13 and 14 wait on 12 and 13 | the plan's lanes | holds, and is consistent with C13 |
| C3 row 16 | three steps after the read sort text keys by radix, five sorts in all | code | holds. `pk_history_times()` sorts text by radix too, but already through `text_order()`, which the row names |
| C3 row 16 | the bytes-marked sort is in `R/pk_history_times.R` already | code | holds: `text_order()` :287, `text_sorted()` :295; PR #128 does not touch them |
| C3 row 16 | a test and a mutation row for each sort | #118 ("a mutation row for each") | consistent: one per sort is the accepted reading |
| C4, C16, C24 | the batch title | — | not a factual claim |
| C5, C11 (16), C18, C26 | Touches: the three step files, their three tests, `recovery_mutate.R`, `NEWS.md` | file tree | holds: every file exists. `text_order()` is called, not edited, so `pk_history_times.R` is rightly absent |
| C6 | text beyond ASCII marked `unknown`, as `read.csv()` marks it | measured | holds: `read.csv()` returns `unknown` in both locales |
| C6 | it stops a radix sort when it is the first element of the first key | measured | holds: a second element, or a first element of a second key, sorts. Strictly the check is on the first *non-missing* element (an `NA` first moves it on), but `pk_records_check()` refuses a missing survey or site, and the replicate paths refuse a missing replicate, so within these steps the two are the same |
| C6 | the error names no site | measured | holds |
| C6 | `pk_history_build()` stops on a site so marked first in the table | measured | holds on all four paths (visit, replicate, `replicate = TRUE`, days). A visit or replicate label so marked also stops it, through `history_order()` → `history_sorted()` :327, which the fix at :327 covers. This is an omission, not a contradiction |
| C6 | `pk_events_group()` and `pk_effort_tally()` stop on a survey name so marked | measured | holds |
| C6 | the remedy is #118's body's, edited 2026-12-17 | #118 | holds: its Proposed Solution, with its "Edited 2026-12-17" sentence |
| C6 | :327 `history_sorted()` is on every path | code | holds: it is reached at :228, :240, :294, and via `history_order()` at :248 and :253. The only exception is the empty-table return at :173, which sorts nothing |
| C6 | :250 only with `visit = "replicate"` | code | holds: `replicate = TRUE` and `visit = "visit"` return earlier. Measured: on that path a site first stops at :250 |
| C6 | :59; :56 with `by = "visit"`; :87 with `by = "day"` or `"week"` | code, measured | holds |
| C6 | sort through `text_order()` or `text_sorted()`, called where they are | #118 | consistent: #118 says the same. How the multi-key orders at :59, :56, :87 and :250 use a one-vector helper is left to the move's plan (accepted) |
| C6 | a test whose first key is so marked, reached through its argument | #118 ("a test that sets a key's encoding to `unknown`") | consistent |
| C6 | `enc2utf8()` writes text beyond ASCII as escapes in a C locale | measured under `LC_ALL=C` | holds: `Rivi<c3><a8>re` |
| C6 | the mutation table plants it as `times-taxa-enc2utf8` | `data-raw/recovery_mutate.R:6161` | holds |
| C6 | `R/utils.R` is in every model's recovery sources | `R/recovery.R:273-298` | holds: all five |
| C6 | move 13 edits two of the same steps | C7 | holds: `pk_history_build`, `pk_effort_tally` |
| C7, C11 (17), C21 | Touches of move 13 | file tree | holds. Prior rounds checked these |
| C8 | #118 edits two of the steps move 13 edits; it needs no measurement | C5, C7 | holds |
| C8 | a site in `pk_history_build()`, a survey in the other two, measured 2026-12-17 | measured | holds |
| C8 | remedy `text_order()`/`text_sorted()`, not `enc2utf8()` (`times-taxa-enc2utf8`); not in `R/utils.R` | as C6 | holds |
| C8 | the history steps are in `recovery_sources_none` and `records_steps`; a new file joins `records_steps` | code | holds |
| C8 | `_pkgdown.yml` selects `starts_with("pk_history_")`; #55 and #79 did not edit it | `_pkgdown.yml:22`; `git log -- _pkgdown.yml` | holds: its last edit predates both |
| C8 | #121 is in PR #128, open | gh | holds |
| C9, C10 | move 12: `sonnet`, open, start here, lane A | the plan | holds. C10's "the bytes-marked sort they share" is true once the fix is in, and C3's wording names the file |
| C12.1 | #128 and move 12 share only the mutation table and `NEWS.md` | PR #128's files against C5 | holds. #128 edits `pk_history_times.R` but leaves `text_order()` and `text_sorted()` alone |
| C12.2 | an accented site first in a history, or survey first in events or effort, stops with an error naming neither | measured | holds |
| C12.2 | it clears two files move 13 edits | C5, C7 | holds |
| C13 | CLASH 12 13: build, effort, their tests, the mutation table, `NEWS.md` | C5, C7 Touches | holds |
| C13 | CLASH 12 14: the mutation table, `NEWS.md` | C5, C11 (18) | holds |
| C13 | CLASH 13 14: `records-columns.R`, the mutation table, `records.md`, `NEWS.md` | C7, C11 (18) | holds |
| C13 | #128 shares the mutation table and `NEWS.md` with 12, and the reader and article with 13 | PR #128's files | holds. Not "only": #128 also shares `research/records.md` with 13, and the sentence does not claim "only" |
| C14, C20, C28 | title of #118 | #118 | holds, verbatim |
| C15, C23 | if done, each step after the read takes accented names as `read.csv()` returns them | code | holds once the five sorts are fixed: `pk_history_times()` is already safe, `pk_history_units()` sorts numbers, and `pk_records_check()` sorts nothing |
| C15, C23 | a first site named "Rivière" in a history, or a first survey in events or effort, stops with an error naming neither | measured | holds |
| C17, C25 | one fix in each of the three steps; `pk_history_units()` sorts only numbers | code | holds |
| C17, C25 | no file here is in a model's recovery sources, so no logged run | `R/recovery.R` | holds: none of the eight Touches files is in `recovery_sources` |
| C19, C27 | the five sorts at their lines, the helpers, called where they are | as C6 | holds |
| C19, C27 | a radix sort checks only the first element of its first key | measured; `code-check-r.md` | holds, as in C6's note on `NA` |
| C19, C27 | a site first stops `pk_history_build()`; a survey stops the other two | measured | holds |
| C19, C27 | each sort gets a test with its first key so marked, reached through its argument, and a mutation row | #118 | consistent |
| C19, C27 | `enc2utf8()`, `times-taxa-enc2utf8`, `R/utils.R` | as C6 | holds |
| C22 | 5 batched, #118 among them; 20 singles; 28 open | prior rounds; C3 | holds: #118 is in batch 16 only |

### Restatements outside the 28 passages

Grepped the branch (`planning/backlog.md`, `planning/active/task_plan.md`, `progress.md`, `research/public.md`) and #129's and #130's live bodies. The search terms were: move 12, the steps after the read, "same steps", accent, Rivière, encoding, ASCII, sort, first key, survey name, `enc2utf8`, `text_order`, mutation row, and #118.

| where | claim | verdict |
|---|---|---|
| `task_plan.md:191`, #129 body line 12 | "First of three moves on the steps after the read: move 13 edits two of the same steps." | holds |
| `task_plan.md:237`, #130 body line 14 | "move 12, which edits the same steps" | **overstated**: the two moves share two steps (the finding above) |
| `task_plan.md:54` | move 12 is `sonnet`: "well-specified, tests in place: a small fix the issue spells out" | holds: the three test files exist, and #118 spells out the remedy |
| `backlog.md:356` | #27's line: `pk_history_build()`, "which moves 12 and 13 edit" | holds |
| `backlog.md:301` | "Carried by move 12, #129" | holds |
| `findings.md`, the `review-*.md` files | history | out of scope, as the brief says |

### Notes, not findings

- **The line numbers have no commit beside them.** #129, C6 and C19 cite `:327`, `:250`, `:59`, `:56`
  and `:87`. All five hold at HEAD and at `origin/main` (`76659e2`), and the only open PR (#128)
  touches none of the three files. C1's Verified line names `76659e2`, but #129's body does not.
  ("One fact derived twice": cite the commit beside a line number.) This becomes stale only if
  another branch edits those files before move 12 runs.
- **#118's own opening line is off.** It says `pk_history_build()` stops on "site or taxon names".
  Measured, a taxon of unknown encoding stops none of the three steps, since no taxon is a first key.
  The branch's copies are right, and #118's own body is the one off. That body is outside this diff;
  it is for the move-12 session to correct when it edits #118.
- **No private reference in the added lines.** The one "course" hit is the existing move 13 row,
  re-laid with its new `headless` cell. It does not name the course.
