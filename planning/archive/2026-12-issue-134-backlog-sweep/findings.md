# Findings — Backlog sweep 2026-12-17 (#134)

## Issue context

**If we do it:** this repo's `planning/backlog.md` places every open issue in a move again, so the next move can be started. **If we never do:** the issues filed since the last sweep stay in no move, and nothing starts them.

A backlog sweep, run as planned work (`/backlog-sweep`, "At scale the sweep is planned work"). Its plan session runs the sweep's steps 0 to 4 and parks the report as its plan. The report goes to the owner, whose yes is the go. The build then writes `planning/backlog.md`, files the umbrella issues, comments each agreed closure's reason, and opens one pull request that closes this issue and the agreed closures when it merges. A no closes this issue, with the owner's words as its comment, and the next sweep reads them.

Start it with `/planning-init <this issue> park review`.

## Frozen set

#4
#5
#9
#15
#27
#28
#29
#38
#47
#51
#56
#59
#65
#80
#81
#83
#97
#99
#104
#107
#118
#121
#122
#123
#125
#126
#129
#130
#131
#132
#134
#135

## What the pass read and measured (2026-12-17)

- Open issues: 32. Unplaced by `backlog_moves.sh unplaced`: #135 (filed 2026-12-17 by move 12's
  plan), #132 (filed by the last pass for `research/lessons.md`, left for this one) and #134
  (this sweep). Neither #135 nor #132 has a comment. The last sweep's issue (#127) closed with no
  comment from the owner beyond its claim.
- Placed issues changed since the last pass: #118 (body edited 2026-12-17, which the file
  already records), #129 (claimed, branch `129-backlog-move-12-text-keys-before-a-radix`, its
  diff only `planning/active/`; its parked plan puts `text_rank()` in `R/pk_history_times.R` and
  ranks the events group's keys), #130, #131 (filed by the last pass), #15 (pull request #136
  open, which edits `research/dependencies.md`, `research/dependencies.csv`,
  `research/lessons.md`, `research/boundary.md`, `data-raw/dependencies_*` and `CLAUDE.md`), #121
  (pull request #128 still open, last updated 2026-12-15, which edits `R/pk_history_times.R`,
  `tests/testthat/test-pk_history_times.R`, `data-raw/recovery_mutate.R`, `NEWS.md` and
  `research/lessons.md`, among others).
- `git diff --stat 76659e2 origin/main -- R/ vignettes/` is empty: the last pass's premise probes
  still hold.
- unmarked on CRAN: 1.5.2, published 2026-08-20 (#51 still waits).
- Pasted text keys a two-spelling name reaches in the steps after the read: the shared unit key
  `records_unit_key()` (`R/records-columns.R:52`, used at `R/pk_history_build.R:183`,
  `R/pk_effort_tally.R:50`, `R/pk_history_units.R:138` and `:173`, `R/pk_records_check.R:103`,
  and as a message's text through `records_unit_label()`); `R/pk_records_check.R:124` and `:128`;
  `R/pk_history_build.R:220` and `:310` (`history_short()`); `R/pk_effort_tally.R:78`;
  `R/pk_history_units.R:154` and `:245` (the label that becomes the returned `site`);
  `R/pk_history_times.R:133`. `R/pk_events_group.R:62` too, which move 12's plan ranks.
  `R/pk_history_build.R:291`, `R/pk_history_units.R:214` and `R/pk_history_times.R:134` paste
  integers. `as.numeric()` on labels: `R/pk_history_build.R:339`. None of these files is in a
  model's recovery sources (`recovery_sources_none` in `R/recovery.R`, `records_steps` in
  `R/records-columns.R`).
- The mutation table's row `times-taxa-enc2utf8` exists (`data-raw/recovery_mutate.R`).
- Research check: `research/recovery.md` 24,071 words, `research/lessons.md` 6,681,
  `research/bayesian_alignment.md` 4,838, `research/bayesian_alignment_removal.md` 3,221,
  `research/dependencies.md` 3,080; each flagged for words only.
- Other repos' open work on #135's subject (an org search for encoding and Latin-1): none on the
  history steps' text handling. The first-user repo's camera-survey moves wait on the history
  steps, as the last pass recorded.

## The pass's text, as drafted

The draft was `planning/backlog.md` at `71545b9` with these changes (`#9015` stands in for move
15's umbrella until step 7 files it). Step 5 writes them; the hunk headers give the lines of
`main`'s file at `71545b9`.

```diff
@@ -75,0 +76,16 @@ move 6 (#71) and is placed here in a move of its own · #132, filed by this pass
+**Verified:** 2026-12-17 against 32 open issues, moves 12 to 14 open · **Produced by:** a read
+of the two open issue bodies this file placed nowhere (#135, #132) and their comments (none had
+any), and of every placed issue changed since the last pass · probed against `origin/main`
+`71545b9`: nothing under `R/` or `vignettes/` changed since the last pass's `76659e2`; each file
+batch 19 edits (`R/records-columns.R`, `R/pk_records_check.R`, `R/pk_history_build.R` and
+`R/pk_effort_tally.R` in `recovery_sources_none`, `R/pk_history_units.R` and
+`R/pk_history_times.R` in `records_steps`) is outside every model's digest, so it pays for no
+logged run; unmarked 1.5.2 is still CRAN's latest (#51) · #135 was filed by move 12's plan
+(#129), which left it out as no radix sort, so it joins a move of its own: it goes before move
+13, which waits on pull request #128, and move 13 now waits on it · #15 is built, in pull request
+#136, open; it and pull request #128 both add to `research/lessons.md`, so #132 follows them · `research_check.sh`
+flagged `research/recovery.md` (24,071 words, #65), `research/lessons.md` (6,681, #132),
+`research/bayesian_alignment.md` (4,838), `research/bayesian_alignment_removal.md` (3,221) and
+`research/dependencies.md` (3,080 on `main`, which pull request #136 revises): no new issue · no
+closure proposed · this pass is #134.
+
@@ -109 +125 @@ moves, and #9 points here.
-| - [ ] 13 | #130 | 17: a history's calendar (3 issues) | **waiting** on PR #128 | A | 12 | opus |
+| - [ ] 13 | #130 | 17: a history's calendar (3 issues) | **waiting** on PR #128 | A | 12, 15 | opus |
@@ -110,0 +127 @@ moves, and #9 points here.
+| - [ ] 15 | #9015 | 19: Latin-1 names in the history steps (1 issue) | open | A | 12 | sonnet |
@@ -136,0 +154 @@ release.
+| 19 | #9015 | Latin-1 names in the history steps: #135 | 1 | which spelling a unit's name carries where one name comes in two, in what `pk_history_units()` returns and in a check's message | — | one unit key shared by every step after the read, and the steps' own text keys, fixed with one test-and-mutation chain; after move 12, which ranks the events group's keys, and before move 13, which edits three of the steps |
@@ -339 +357,2 @@ in `records_steps`, outside every model's digest; the file name is the gate's.
-#122, or #125, into a pull request of its own.
+#122, or #125, into a pull request of its own. Its new step keys names the way batch 19
+settles (move 15 goes first).
@@ -352 +371,29 @@ bundle is held by `tests/testthat/test-recovery-bundle.R`, as every bundle in
-`inst/vignette-data/` is. After move 13, whose answer on what a column is its gate reads.
+`inst/vignette-data/` is. After move 13, whose answer on what a column is its gate reads. Its new step keys names the
+way batch 19 settles.
+
+### 19. Latin-1 names in the history steps
+
+- [ ] Carried by move 15, #9015
+
+**Touches:** `R/records-columns.R`, `R/pk_records_check.R`, `R/pk_history_build.R`, `R/pk_effort_tally.R`, `R/pk_history_units.R`, `R/pk_history_times.R`, `tests/testthat/test-pk_records_check.R`, `tests/testthat/test-pk_history_build.R`, `tests/testthat/test-pk_effort_tally.R`, `tests/testthat/test-pk_history_units.R`, `tests/testthat/test-pk_history_times.R`, `data-raw/recovery_mutate.R`, `NEWS.md`
+
+#135: two failures move 12's plan found and left out, neither a radix sort, measured on `main`
+at `71545b9`. A visit or replicate label in Latin-1 beyond ASCII stops `pk_history_build()` with
+`invalid multibyte string`, at `as.numeric()` in `history_order()`. And in a C locale a name
+spelled once in Latin-1 and once in UTF-8 is two names to `paste()` though one to `match()`, so a
+key built by pasting splits the site: `pk_history_build()` gives `NA` where the taxon was
+detected, and `pk_effort_tally(by = "day")` lists the one site twice on each day. The unit key
+every step after the read shares, `records_unit_key()` in `R/records-columns.R`, pastes text, as
+`pk_records_check()` does for its own keys, and so do `R/pk_history_build.R` (`key()` and
+`history_short()`), `R/pk_effort_tally.R` (the day key), `R/pk_history_units.R` (the unit's
+label, which becomes the returned `site`) and `R/pk_history_times.R` (the event's place). The plan
+fixes every one a two-spelling name reaches, with a test in a C locale reached through the
+argument that reaches it, and a mutation row for each fix. Not `enc2utf8()`, which writes text
+beyond ASCII as escapes in a C locale and which the mutation table plants as a defect
+(`times-taxa-enc2utf8`). `pk_events_group()` is move 12's: its plan ranks that key. No file here
+is in a model's recovery sources, so no logged run. Gate: which spelling a unit's name carries
+where one name comes in two, in what `pk_history_units()` returns and in a check's message (the
+first, as `unique()` keeps it, unless the owner says otherwise). After move 12, which edits three
+of the same files, and before move 13, which edits three. Pull request #128, open, edits
+`R/pk_history_times.R`, its test, `data-raw/recovery_mutate.R` and `NEWS.md`: merge `main` in
+first wherever it has merged.
@@ -364 +411 @@ bundle is held by `tests/testthat/test-recovery-bundle.R`, as every bundle in
-- #15: flick in the dependency survey; flick now has functions to measure.
+- #15: flick in the dependency survey; built, in pull request #136, open.
@@ -374,0 +422 @@ bundle is held by `tests/testthat/test-recovery-bundle.R`, as every bundle in
+- #132: consolidate `research/lessons.md`, which every branch writes at its archive; after the open pull requests that add to it (#128, #136), and with any lesson a merged branch adds since merged in (model: sonnet).
```

## Umbrella body: move 15

Title: `Backlog move 15: Latin-1 names in the history steps`

```markdown
**If we do it:** a history builds from a table whose visit or replicate labels are spelled in
Latin-1, and in a C locale a name spelled both in Latin-1 and in UTF-8 stays one name in every
step after the read. **If we never do:** such a label stops `pk_history_build()` with `invalid
multibyte string`, and in a C locale a two-spelling name gives an `NA` where the taxon was
detected and an effort tally that lists one site twice on each day, with no error.

Move 15 of `planning/backlog.md`. Run `/planning-init <this issue>`.

When the plan finds that a batch, or one of its members, is more than one PR's work, it carries
the first piece and files each other piece as its own issue naming move 15, and places it
nowhere in `planning/backlog.md`.

After move 12, which edits three of the same files, and before move 13, which edits three.

## Batch 19: Latin-1 names in the history steps

**Why here:** one unit key shared by every step after the read, and the steps' own text keys,
fixed with one test-and-mutation chain; no file here is in a model's recovery sources, so no
logged run.

**Touches:** `R/records-columns.R`, `R/pk_records_check.R`, `R/pk_history_build.R`,
`R/pk_effort_tally.R`, `R/pk_history_units.R`, `R/pk_history_times.R`,
`tests/testthat/test-pk_records_check.R`, `tests/testthat/test-pk_history_build.R`,
`tests/testthat/test-pk_effort_tally.R`, `tests/testthat/test-pk_history_units.R`,
`tests/testthat/test-pk_history_times.R`, `data-raw/recovery_mutate.R`, `NEWS.md`

**The remedy:** #135's body measures both failures on `main` at `71545b9`. A visit or replicate
label in Latin-1 beyond ASCII stops `pk_history_build()` at `as.numeric()` in `history_order()`.
In a C locale `paste()` keeps a name's Latin-1 and UTF-8 spellings apart though `match()` holds
them one name, so a key built by pasting splits the site. The unit key every step shares,
`records_unit_key()`, pastes text, as `pk_records_check()` does for its own keys, and so do
`pk_history_build()` (`key()` and `history_short()`), `pk_effort_tally()` (the day key),
`pk_history_units()` (the unit's label, which becomes the returned `site`) and
`pk_history_times()` (the event's place). The plan fixes every one a two-spelling name reaches,
with a test in a C locale reached through the argument that reaches it, and a mutation row for
each fix. Not `enc2utf8()`, which writes text beyond ASCII as escapes in a C locale and which the
mutation table plants as a defect (`times-taxa-enc2utf8`). `pk_events_group()` is move 12's: its
plan ranks that key. Pull request #128, open, edits `R/pk_history_times.R`, its test,
`data-raw/recovery_mutate.R` and `NEWS.md`: merge `main` in first wherever it has merged.

**At the gate:** which spelling a unit's name carries where one name comes in two, in what
`pk_history_units()` returns and in a check's message (the first, as `unique()` keeps it, unless
the owner says otherwise).

| issue | title |
|---|---|
| #135 | Latin-1 names still stop or split the history steps |
```
