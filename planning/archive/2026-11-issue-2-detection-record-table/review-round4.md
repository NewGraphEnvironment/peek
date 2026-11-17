# Review round 4: round 3's fixes (`git diff 4761968 e1ba9ae`), closed by enumeration (peek#2)

Reviewed 2026-11-16 (UTC), 22:07 to 22:15, in a detached worktree of e1ba9ae, removed
afterwards (`git worktree list` shows the three checkouts that were there before). The
checkout was not edited, staged or stashed; this file is the only thing written to it.
R 4.5.2, chk 0.11.0, testthat 3.3.2.

**The checkout moved while this ran.** It was at e1ba9ae when the worktree was cut and is at
6d46f9c now ("Keep the tests' fixture builders in the shared helper"), which is not mine. This
review is of e1ba9ae, as asked, and every `file:line` below is a line at e1ba9ae. 6d46f9c
touches only the four test files: `test-pk_records_check.R` is unchanged, and lines in
`test-pk_effort_tally.R`, `test-pk_events_group.R` and `test-pk_history_build.R` sit 3, 5 and
14 lower in number there (the builders left the top of each file). No `R/` file differs, so
the verdicts carry; the line numbers do not.

## Checklist read

- The index (`checklist.txt`, 1,038 lines): read in full.
- `code-check.md`: the prose of all 14 H3 under `## Mechanisms`, in full (the 395 evidence
  table rows under them skipped), and "An assertion that matches an interpolated value cannot
  see the claim around it" (first 40 lines). The other stand-alone rules, Security,
  Spreadsheets and PDFs: index line only.
- `code-check-r.md`: four sections opened, each from its heading for 20 to 30 lines:
  "testthat counts an uncaught error under `error`, not `failed`", "`ifelse()` with an
  all-NA test returns a logical vector", "`match()` treats NA as a matchable VALUE",
  "`paste()` with a zero-length argument returns length ONE". The rest: index line only.
- `code-check-python.md`, `code-check-shell.md`, `code-check-spatial.md`: index only. The
  diff has no Python, shell, git, sf, terra or GDAL code.

## What was run (in the copy)

- Baseline of the four test files: 49 tests, 360 expectations, 0 failed, 0 errors, 0 skipped.
- 43 odd tables through `pk_records_check()` and the calls after it (finding list and
  "Checked and found sound").
- `Rscript data-raw/recovery_mutate.R` with the nine ids: 9 of 9 NOTICED. Then each of the
  nine again through a runner of my own that prints the expectation (file line and message)
  that went red, counting `failed > 0 | error`, and calls the row's own fixture under the
  row's edit to see whether the defect is reached.
- 21 hand mutations, same runner: 17 red, 4 green. The 4 green are finding 1 (two, each
  run a second time with a probe showing the edit is not a no-op) and finding 3 (two).
- `roxygen2::roxygenise()` in the copy: `man/` unchanged, so the Rd files match the roxygen.

Not run, as instructed: the full suite, `recovery_mutate.R` with no arguments,
`recovery_run.R`.

## Findings

No code path returned a wrong answer. The round 3 fix in `R/pk_records_check.R` does what its
roxygen now says on every table tried. What is left is three places where the mechanism round
3 named is still open, two of them inside round 3's own fix.

- **[severity: fragile]** `tests/testthat/test-pk_records_check.R:77-81` against
  `R/pk_records_check.R:93-94`: the refusal of an infinite `start` and of an infinite `time`
  has no fixture. The roxygen (line 41) names five columns; the three fixtures are an
  infinite `end`, `effort` and `count`. Taking `"start"` out of the vector at line 93 leaves
  all 49 tests green, and it is not a no-op: `rec(start = -Inf)` is then accepted,
  `pk_effort_tally()` returns `days` of `Inf`, and `by = "day"` and
  `pk_history_build(visit = 7)` stop with `invalid 'times' argument`. That is round 3's
  finding 1 back, for the one value of the one column no other rule catches (`start = Inf` is
  caught by "`end` is before `start`"; `-Inf` is not). Taking `"time"` out is green too; it
  matters less (an infinite `time` in a dated unit is still refused as outside the unit; in
  an undated unit it is accepted and then read as a time: its own event, a detection in the
  history). Taking out `"end"`, `"effort"` or `"count"` each goes red at RC:136 on its own
  fixture. Two fixtures close it: `rec(start = as.POSIXct(-Inf, origin = "1970-01-01", tz =
  "UTC"))`, and a detection with an infinite `time` in a unit with no dates.
  - **Rule:** code-check.md "A fixture that cannot reach the failure mode"

- **[severity: fragile]** `data-raw/recovery_mutate.R`, row `history-visit-strings` ("two
  strings accepted as a visit"): under its edit the fixture
  (`tests/testthat/test-pk_history_build.R:292`, `visit = c("visit", "replicate")`) is not
  accepted. It stops with R's own `the condition has length > 1` at `if (visit == "visit")`,
  and the test goes red on the wording. This is the class the five accepted guard rows are
  in (still refused, by a later guard with other words), and this row is not on that list,
  so it is reported and not judged. The `what` is true only on R 4.1, the declared floor,
  where the same line warns and takes the first string. The test pins the sentence a caller
  reads, which is what the guard buys on R 4.2 and later.
  - **Rule:** code-check.md "Restore the bug and prove the guard fires"

- **[severity: fragile]** two documented behaviours of `pk_events_group()` with no test.
  - `R/pk_events_group.R:23` "Default 30": with the default set to 0 all 13 tests of the
    file are green. The three calls that leave `window` out (EG:96, 100-102) hold one
    detection, none, or check only the column's type.
  - `R/pk_events_group.R:25` "`x`, checked, with one more column" and
    `research/records.md:52` "Columns beyond these are kept by `pk_records_check()` and
    `pk_events_group()`": with `pk_events_group()` made to drop every column beyond the
    table's, all 13 tests are green. EG:21 compares `out[names(x)]` on a table with no extra
    column, and the one fixture with an extra column (EG:95) names it `event`, the column
    that is meant to be replaced. `pk_records_check()` keeping them is held (RC:11, 14: red
    with the check made to drop them).
  - **Rule:** code-check.md "A fixture that cannot reach the failure mode"

## Checked and found sound

- **Missing columns and wrong types together** (`R/pk_records_check.R:70-83`). A table
  lacking `count`, with `site` a factor and a negative `effort`: "It lacks `count`." and
  "`site` must be text." in one message, nothing about the row (as the roxygen now says).
  Zero rows with a wrong type, and zero rows with a missing column and a wrong type: both
  reported. No column present, and a data frame with no columns: all twelve named, no type
  line. `wrong[present] <- !vapply(which(present), …)` is right when nothing is present
  (`vapply` over `integer(0)`) and when everything is.
- **A column present twice.** The first copy is read, typed and returned, the second is
  dropped by name; a second copy of the wrong type passes, a first copy of the wrong type is
  refused. As before the fix.
- **Infinite values** (line 93-94). `Inf` and `-Inf` in each of `start`, `end`, `effort`,
  `count`, and in `time` on a detection, on a row that is not one, and in a unit with no
  dates: each refused with the new sentence (beside the older sentence where one also
  applies: `end` before `start`, negative `effort` or `count`, `time` outside the unit).
  Both ends infinite: refused. The three functions after the check refuse the same tables
  with the check's message, so the bare `invalid 'times' argument` is gone.
- **`NaN`** is not infinite and is read as missing throughout, as round 3 found: `NaN`
  `effort` with a unit is refused as "an `effort` and no `effort_unit`, or the reverse",
  `NaN` `effort` with no unit, `NaN` `count` and a `NaN` `time` on a detection are accepted.
- **Types unchanged by the fix:** integer `effort` and `count` and an integer-stored
  `POSIXct` are accepted; a logical `NA` column for `count`, `effort` or `time`, a `Date`, a
  `difftime`, a factor, a list column, complex, `POSIXlt`, a `tzone` of `"GMT"` or of length
  three are refused by name. (A matrix column passes `is.numeric()` and is then refused or
  not by the row rules; as before the fix, and not a table a reader writes.)
- **The wording.** `NEWS.md`, the roxygen of the three functions and
  `research/records.md:52-54` say what the code does on the tables above. `man/` is what
  `roxygenise()` writes. `vignettes/records.Rmd:89` ("stops with every problem it found") is
  unchanged and still true under the accepted reading.
- **The new fixtures.** Each of the nine reaches the line it was written for: see the two
  sections below, where each is shown red by its defect and green without it.

## The behaviour table

`RC`, `EG`, `ET`, `HB` are `tests/testthat/test-pk_records_check.R`,
`test-pk_events_group.R`, `test-pk_effort_tally.R`, `test-pk_history_build.R`; all lines are
at e1ba9ae. The first column is the line of the sentence in the `R/` file's roxygen, or in
`research/records.md`. "none" means no expectation in the four files fails when the behaviour
changes. Where the cell names a mutation in brackets, I ran it and that expectation went red;
the other cells are read from the test and the code. `pk_effort_tally()` and its test file did
not change after round 3, so its rows are round 3's, re-read against the files.

### `pk_records_check()` (`R/pk_records_check.R`)

| lines | sentence | held by |
|---|---|---|
| 4-6 | stops with every problem in one message: first every column missing or of the wrong type | RC:40-42 [`h1-tiers`: RC:42; `rec-types`: RC:42] |
| 6-7 | once the columns are right, everything wrong with the rows | RC:144-157 |
| 7-9 | the three steps after it run it first | EG:119, ET:177, HB:282 |
| 13-14 | a unit is named by survey, site, visit, replicate; its rows carry one start, end, effort, effort_unit | RC:97-117 |
| 16-17 | one row per detection where the source has a time | RC:167-173 |
| 17-19 | a unit that recorded nothing keeps one no-taxon row | RC:9 allowed, RC:118 two refused |
| 23 | not surveyed: no row | HB:26-28 |
| 24-25 | not detected: rows and none for the taxon, or a row with 0 | HB:67 (passes 2, 5, 6) |
| 26-27 | unknown: a row with `NA`, or no row and a no-taxon `NA` | HB:67 (passes 3, 4) |
| 24-27 | a 0 row for the taxon beside a no-taxon `NA` row reads 0 | HB:62, 67 (pass 7) [`history-zero-row-ignored`: HB:67] |
| 31 | every column must be present | RC:37 [`rec-columns`: RC:37] |
| 31 | columns beyond these are kept and passed through | RC:11, 14 [`check-drop-extra`: RC:11, 14] |
| 33 | the column table (type, may be missing) | RC:45-64 types; RC:70-72 and the defaults of `rec()` for missing |
| 37 | every column present and of its type | RC:37, 51-61 [`rec-types`: RC:51] |
| 38 | survey, site, visit never missing | RC:70-72 |
| 39 | detected is 0, 1 or `NA` | RC:73, 61, 64 |
| 40 | start and end both or neither: a start with no end | RC:74 [`start-pair-other-way`: RC:136 "start without end"] |
| 40 | start and end both or neither: an end with no start | RC:75 [`rec-end-no-start`: RC:136 "end without start"] |
| 40 | end not before start | RC:76; equal allowed RC:179 |
| 41 | no `end` is infinite | RC:77 [`endless-drop-end`: RC:136] |
| 41 | no `effort` is infinite | RC:79 [`endless-drop-effort`: RC:136] |
| 41 | no `count` is infinite | RC:80 [`endless-drop-count`: RC:136] |
| 41 | no `start` is infinite | **none** (finding 1; `endless-drop-start` green) |
| 41 | no `time` is infinite | **none** (finding 1; `endless-drop-time` green; a dated unit's is still refused by line 96) |
| 42 | a time is on a row with detected 1 | RC:82-85 |
| 42 | and falls between start and end | RC:86-89; the two edges allowed RC:161-165 |
| 43 | rows of a unit agree on the four columns | RC:97-117, one fixture a column |
| 44 | effort not negative; has a unit, and the reverse | RC:90, 91, 92 [`effort-pair-one-way-a`, `-b`: RC:136, each on the other's fixture] |
| 45 | count not negative; not above zero with detected 0 | RC:93, 94 |
| 46 | at most one no-taxon row; it does not say 1 | RC:118, 96 |
| 47 | no taxon repeated at one time; none both detected and not | RC:119-124, 125-127 |
| 48 | within a visit, replicate on every row or none | RC:128-130 |
| 53-54 | returns a plain data frame, table columns first in order, then others, detected integer | RC:10-15, 22-23, 29 [`check-others-first`: RC:11] |
| 54 | stops if not the table | RC:33, 133-142 |

### `pk_events_group()` (`R/pk_events_group.R`)

| lines | sentence | held by |
|---|---|---|
| 8 | one taxon at one site at a time, in time order | EG:16-22, 24-35, 74-77 [`events-no-survey`: EG:76] |
| 8-10 | a new event when `window` minutes or more have passed | EG:42-45, 47-54 |
| 10-12 | the gap is from the previous detection | EG:37-40 |
| 12 | a window of 0 makes every detection its own event | EG:56-61 |
| 14-15 | grouped by site, not by visit | EG:63-72 |
| 15-16 | a detection with no time is its own event: two untimed alone | EG:79-89 |
| 15-16 | a detection with no time is its own event: beside timed ones at the site | EG:92-93 [`h4-untimed-joins-timed`: EG:93] |
| 16 | a row that is not a detection has no event | EG:90, 112 |
| 22-23 | window: one number, 0 or more | EG:118-124 |
| 23 | default 30 | **none** (finding 3; `window-default-0` green) |
| 25 | `x`, checked, with one more column: columns beyond the table's kept | **none** (finding 3; `events-drop-extra` green) |
| 25-26 | `event`, an integer, the same within an event, `NA` on a row that is not a detection | EG:13, 90, 103, 110-112 |
| 26 | rows keep their order | EG:21 |
| 27 | a column already called `event` is replaced | EG:94-96 [`events-keep-old-event`: EG:96] |

### `pk_effort_tally()` (`R/pk_effort_tally.R`)

| lines | sentence | held by |
|---|---|---|
| 5-6 | read off units, however many detection rows | ET:4-19 |
| 8 | by visit: one row per unit, with the effort the source gave | ET:15-16, 21-28 |
| 9-10 | by day or week: one row per site and period with a unit out | ET:123-135, 153 |
| 12-13 | days and weeks in UTC | ET:45-61 |
| 14 | a week runs Monday to Sunday, named by its Monday | ET:63-70, 155 |
| 15-16 | `days` is the time out within the period | ET:30-37, 72-78, 151 |
| 16-17 | two units out together add up | ET:97-107 |
| 17 | a handover instant is counted once | ET:80-95 |
| 18-20 | an instant unit is counted in `units`, adds no `days`, keeps its effort | ET:109-121 |
| 21 | a period with no unit out has no row | ET:123-135 |
| 25-26 | `by` is one of three; default `"visit"` | ET:176-180; ET:11 with 18 |
| 28-30 | by visit: the nine columns; `days` from start to end; `NA` with no dates | ET:12-14, 17, 27 |
| 30-31 | by day or week: the five columns; `period` a Date; `units`; `days` | ET:32-36, 163-165 |

### `pk_history_build()` (`R/pk_history_build.R`)

| lines | sentence | held by |
|---|---|---|
| 3-5 | one row per site, one column per visit, 1, 0, `NA` | HB:21-39 |
| 5-6 | goes straight into `pk_fit_occupancy()` | HB:41-47 |
| 12-13 | `"visit"`: a visit's replicates are read together | HB:79-92 |
| 14-16 | `"replicate"`: rows a site on one visit, columns its replicates | HB:49-71, 94-96 |
| 17-18 | days: consecutive periods of that length | HB:162-214 |
| 18-19 | counted from midnight UTC on the survey's first day, the same for every site | HB:176, 178, 196-200 |
| 19-20 | a column is named by the date it begins | HB:38, 176, 208 |
| 20-21 | a visit wherever a unit was out for any part of the period | HB:177, 179 |
| 21-22 | add up `pk_effort_tally(by = "day")` to see how much | a pointer; no test (round 3's invariant: 4,088 visits agree) |
| 22-23 | each detection goes to the period its time falls in | HB:177, 216-234 |
| 23-24 | but one on the instant its unit ended, where that begins a period, stays in the unit's last period: a lone unit | HB:221, 231 [`history-end-instant`: HB:231] |
| 23-24 | the same, at a handover to a second unit at the site | HB:191-195 [`h5-handover-only`: HB:195 alone; `history-end-instant`: HB:195 and 231] |
| 28-31 | a unit says detected, unknown or not detected | HB:49-71 |
| 28-31 | a unit with a 1 row and an `NA` row for the taxon is detected | HB:73-76 [`history-unknown-over-detected`: HB:76] |
| 28-31 | the same reading, with visits of days, from a unit's own row for the taxon | HB:183-188 [`history-own-row-ignored`: HB:188] |
| 31-32 | a cell of several units: any 1, else any unknown, else 0 | HB:91-92, 210, 213 |
| 32 | a cell with no unit is `NA` | HB:68, 92, 178 |
| 34 | a zero is never read from silence | HB:67-68 |
| 38-39 | rows in the text order of the site names | HB:153-160 |
| 39 | with replicates, a site's visits follow in the order below | HB:116-122 |
| 40 | visits in time order where they have a start | HB:144-150 |
| 40 | (convention) a label is placed by its earliest start | HB:136-143 [`history-latest-start`: HB:143] |
| 40-42 | visits that share a start, or have none, by label; numbers, else text | HB:90 (no start, text); HB:101-108 through replicates |
| 41-42 | a set of labels that are not all numbers is ordered as text | HB:133-134 [`h9-numbers-first`: HB:134] |
| 42-43 | replicates by label alone | HB:109-115 |
| 45-46 | one survey; the check runs first | HB:273, 282 |
| 47-49 | taxon one string; a name the table lacks warns | HB:283-284, 249-255 [`history-no-warning`: HB:252, 142] |
| 50-51 | visit: two strings or a whole number of days, 1 or more; default `"visit"` | HB:285-297, 201-205; HB:27 |
| 50 | visit: one string, not two | HB:292 [`history-visit-strings`: HB:292, by R's own error; finding 2] |
| 53-54 | an integer matrix of 0, 1, `NA`; rows named `site / visit` for replicates | HB:29, 66, 95, 257-268 [`history-rowname-sep`: HB:66, 95, 122] |

### `research/records.md`

| lines | statement | held by |
|---|---|---|
| 24 | not surveyed, no row, `NA` in a history | HB:26-28, 178 |
| 25 | not detected: rows and none for the taxon, or a row with 0; 0 in a history | HB:67 (passes 2, 5, 6, 7) |
| 26 | unknown: a row with `NA`, or no row and a no-taxon `NA`; `NA` in a history | HB:67 (passes 3, 4) |
| 28-29 | a taxon with no row takes the unit's no-taxon row, else not detected | HB:67-70, 253 |
| 39-41 | `survey`, `site`, `visit`: may not be `NA` | RC:70-72, and RC:185-200 to the code |
| 42 | `replicate` may be `NA` | every `rec()` default, RC:9 |
| 43-44 | `start`, `end` may be `NA` | RC:175-177 |
| 45-46 | `effort`, `effort_unit` may be `NA` | RC:175-177 |
| 47 | `time` may be `NA` | RC:9 |
| 48 | `taxon` may be `NA` | RC:9 |
| 49 | `detected` may be `NA` | RC:63-64, 171 |
| 50 | `count` may be `NA` | RC:9 |
| 52 | columns beyond these are kept by `pk_records_check()` | RC:11, 14 |
| 52 | and by `pk_events_group()` | **none** (finding 3; the same gap as `R/pk_events_group.R:25`) |
| 53 | which adds `event`, replacing a column of that name | EG:94-96 |

Totals: 106 rows, 5 with a **none** (two of them the same gap seen from two documents, so
four gaps: an infinite `start`, an infinite `time`, the default `window`, an extra column
through `pk_events_group()`). Round 3's table had 89 rows; the 17 more are the new sentences
(the infinite rule, one row a column; `event` replaced; the end-instant rule) and rows round
3 held in one line that are split here where one half had no test (the two directions of the
start and end pair, the two cases of an untimed detection, the kept-columns sentence).

## The ten rows

Each defect was restored in the copy and the test file run with `failed > 0 | error`
counted; the line is the expectation that went red. Rows 2, 3, 6, 7, 8 and 10 are also rows
of `data-raw/recovery_mutate.R` and were run both ways.

| # | round 3's "none" | held now by | defect restored | red |
|---|---|---|---|---|
| 1 | every problem in one message, across the column tiers | RC:39-42 | a missing column stops the check before the types are read (`h1-tiers`, by hand, the new wording kept so only the behaviour differs) | RC:42, alone |
| 2 | a 0 row beside a no-taxon `NA` row reads 0 | HB:62 (pass 7), HB:67 | `history-zero-row-ignored` | HB:67, alone (cell 7: `NA` for 0) |
| 3 | an `end` with no `start` | RC:75 | `rec-end-no-start` | RC:136 "refused: end without start" (then RC:137 stops the loop) |
| 4 | an untimed detection beside timed ones at the site | EG:92-93 | an untimed detection joins the timed one before it, two untimed still apart (`h4-untimed-joins-timed`, by hand) | EG:93, alone |
| 5 | a detection at a handover instant | HB:191-195 | `history-end-instant` (the `pmin()` line removed): HB:195 and HB:231. And by hand, the detection credited to the period its time falls in only where another unit at the site is out in it (`h5-handover-only`) | HB:195, alone (`0 1` for `1 0`) |
| 6 | a 1 row and an `NA` row for the taxon in one unit | HB:73-76 | `history-unknown-over-detected` | HB:76, alone |
| 7 | with visits of days, a unit's own row for the taxon | HB:183-188 | `history-own-row-ignored` | HB:188, alone (`1 0` for `1 NA`) |
| 8 | a label placed by its earliest start | HB:136-143 | `history-latest-start` | HB:143, alone |
| 9 | a set of labels mixing numbers and text | HB:133-134 | numbers ranked first, text after (`h9-numbers-first`, by hand) | HB:134, alone (`2 10 b` for `10 2 b`) |
| 10 | a vector of two strings for `visit` | HB:292 | `history-visit-strings` | HB:292, as an error: the call stops with R's `the condition has length > 1`, not the sentence (finding 2) |

All ten have an expectation that goes red. Nine go red because the answer changed; the tenth
because the words of the refusal changed.

## The mutation rows

`Rscript data-raw/recovery_mutate.R <the nine ids>` in the copy: baseline 21 tests, 0 failed,
0 errors, 0 skipped; 9 of 9 NOTICED. The script names the test that went red; the line and
the fixture's behaviour under the edit are from my runner.

| row | `what` | red at | under the edit, the row's fixture | for its `what`? |
|---|---|---|---|---|
| `rec-columns` (new edit) | a missing column let through | RC:37 (error) | still refused, by `undefined columns selected` at the new line 93 (the fixture lacks `count`) | no: an accepted guard row, still refused with other wording |
| `rec-types` (new edit) | a column of the wrong type let through | RC:42 (failed), RC:51 (error) | accepted: a factor `site` with a text `effort`, and a text `detected`, come back as a data frame | yes |
| `rec-endless` | an infinite time, effort or count let through | RC:136 "an end that never comes" (then RC:137 stops the loop) | accepted, all three (`end`, `effort`, `count`) | yes, for the three columns that have a fixture; `start` and `time` have none (finding 1) |
| `rec-end-no-start` | an end with no start let through | RC:136 "end without start" | accepted; a start with no end is still refused | yes |
| `history-zero-row-ignored` | a row saying not detected outranked by a unit that cannot say | HB:67 | accepted, cell 7 reads `NA` | yes |
| `history-own-row-ignored` | with visits of days, a unit's own row for the taxon ignored | HB:188 | accepted, reads `1 0` | yes |
| `history-unknown-over-detected` | a unit that detected the taxon read as unknown | HB:76 | accepted, reads `NA` | yes |
| `history-latest-start` | a visit placed by the latest start any site gives it | HB:143 | accepted, columns `early`, `late` | yes |
| `history-visit-strings` | two strings accepted as a visit | HB:292 (error) | not accepted on R 4.5: stops with `the condition has length > 1` | no: red on the wording (finding 2) |

Seven of the nine go red in the test written for the defect, for the reason the `what`
gives. `rec-columns` is one of the accepted guard rows. `history-visit-strings` is the same
class and is not on the accepted list.
