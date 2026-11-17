# Review round 3: `git diff 603aeb5...4761968` (peek#2)

Reviewed 2026-11-16 (UTC), from 21:54, in a detached worktree of 4761968, removed afterwards
(`git worktree list` shows the three checkouts that were there before; `git status` of this
checkout was clean before this file). The checkout was not edited; this file is the only
thing written to it. R 4.5.2, chk 0.11.0, testthat 3.3.2.

## Checklist read

- `code-check-python.md` (8 headings): header and the first three rules in full, the other
  five by index line. No Python in the diff; nothing applies.
- `code-check.md` (38 headings): the prose of all 14 H3 under `## Mechanisms`, table rows
  skipped, plus "An assertion that matches an interpolated value cannot see the claim around
  it" (first 40 lines) and "Documentation Staleness". 22 not read (the other stand-alone
  rules, Security, Spreadsheets and PDFs: index line only).
- `code-check-r.md` (122 headings): 9 read, each from its heading to the first 15 to 30
  lines: "`match()` treats NA as a matchable VALUE", "`ifelse()` with an all-NA test",
  "Cross-function consistency for label/string normalization", "`tolerance` in testthat is
  RELATIVE", "`paste()` with a zero-length argument", "`sort()` and `order()` collate by
  `LC_COLLATE`", "Tests that silently do not run", "A `skip_if_not()` skips only its own
  `test_that()` block", "Under `R CMD check`, tests run from a temp dir against the
  INSTALLED package". 113 not read in full (index line only).
- `code-check-shell.md` (72) and `code-check-spatial.md` (94): index only, 0 sections read.
  The diff has no shell, git, sf, terra or GDAL code.

## What was run (in the copy)

- Baseline of the four new test files: 49 tests, 0 failed, 0 errors, 0 skipped.
- 19 hand mutations beyond the script's rows, each against the four files with
  `failed > 0 | error` counted. 4 red, 15 green; of the 15, 5 were no-ops or change
  undocumented behaviour and are not used below, and the other 10 are in finding 2 or the
  tables.
- 12 guard-removal rows of `data-raw/recovery_mutate.R`: the row's own fixture called under
  the row's defect, to see whether the defect is reached or another guard refuses first
  (finding 3).
- 26 odd tables through `pk_records_check()` and the five calls after it (finding 1).
- An invariant over 300 random tables built on boundaries (starts and ends on midnights,
  instant units, handovers): the cells of `pk_history_build()` that are not `NA` against the
  rows of `pk_effort_tally()`, for `visit = 1` against `by = "day"` and `visit = 7` against
  `by = "week"` in a survey that starts on a Monday. 4,088 visits, 0 disagreements. And
  6,000 detections at a unit's start, middle or end instant: each lands in exactly one
  period where its site has a visit.

Not run, as instructed: the full suite, `recovery_mutate.R` with no arguments,
`recovery_run.R`.

## The mechanism

No code path returned a wrong answer on a table a reader could plausibly write. What rounds
1 and 2 found, and what is left, is one mechanism seen from three sides:

**Each claim is written three times by hand (the roxygen sentence, the test fixture, the
mutation row's `what`), and nothing derives one from another.** The fixture is chosen from
the same reading of the code that wrote the code, so it sits on the happy path of the line
it was written for: a number that is whole, a unit that starts on the survey's first day, a
visit label that sorts the same both ways, an effort that equals its days. A mutation row
then inherits the fixture's blind axis, and where another guard refuses the fixture first
the row goes red on the wording of that other guard's message. That is
`code-check.md`, "A fixture that cannot reach the failure mode", with "Restore the bug and
prove the guard fires" as its tell.

**The enumeration in `review-enumeration-arguments.md` is complete for the cells it runs
and not for its mechanism.** It closes "an argument check that accepts a value the
arithmetic does not expect" for `window`, `by`, `taxon` and `visit` over 23 scalar values
(I re-read the 92 rows: each is refused or right). It leaves out `x`, the argument with the
largest space, whose check is `pk_records_check()` and whose arithmetic is the three
functions after it. That half is finding 1: one class found, nothing else in 26 tables.

**The second mechanism it does not cover** is the one above: a documented behaviour with no
fixture that reaches it. It is not about arguments at all, and the argument sweep cannot
see it. The table under "Every behaviour sentence, and what holds it" is its enumeration:
89 sentences walked, 10 with no expectation that would fail.

**Boundaries: the three functions agree.** Asked directly, so stated directly:

| instant | `pk_records_check()` | `pk_effort_tally()` | `pk_history_build(visit = <days>)` |
|---|---|---|---|
| a detection at its unit's `start` or `end` | allowed (closed on both sides, line 92) | not read | placed; at `end` it is held in the unit's last period (line 165) |
| a unit's `end` on a midnight or period boundary | allowed | the unit is not out in the period that begins there (line 68) | the same (line 149, the same expression) |
| a unit with `start == end` | allowed (line 90, `<`) | counted in `units` on its date, 0 `days` (`pmax(first, …)`) | a visit in the period that holds the instant (`pmax(first, …)`) |
| two units sharing a handover instant | allowed | counted once | a detection at that instant goes with the unit whose row carries it |
| a gap equal to `window` (`pk_events_group()`) | | | starts a new event (`>=`), tested both sides |

The one place the grids differ is known and documented since round 2: the tally's weeks
start on Monday, the history's periods on the survey's first day.

## Findings

- **[severity: fragile]** `R/pk_records_check.R:89-92` (and the `time` type at line 74),
  reaching `R/pk_effort_tally.R:68-70` and `R/pk_history_build.R:149-151`: the check tells
  a missing time by `is.na()`, and an infinite `POSIXct` is not `NA`, so a unit whose
  `start` or `end` is `Inf` or `-Inf` passes the check (a reader that writes `Inf` for a
  camera still out would produce one). `pk_effort_tally(by = "visit")` then returns `days`
  of `Inf` (`NaN` when both are infinite), and `by = "day"`, `by = "week"` and
  `pk_history_build(visit = 7)` stop with `invalid 'times' argument`, from `rep()`, with
  nothing naming the table, the column or the unit. `pk_events_group()` and
  `visit = "visit"` are unaffected. This is round 2's mechanism (a check that accepts what
  the arithmetic does not expect) on the one argument the 92-case enumeration leaves out.
  It fails toward an error, not a wrong number. The other 25 odd tables were refused by the
  check with its own sentence or came back right: `NaN` times (read as missing), `Inf`
  effort and count, `NaN` in `detected` (refused), integer-stored times, empty and
  blank-padded names, the text `"NA"` as a taxon or visit, every column twice, a list with
  every column, zero rows typed and untyped, a 300-year unit, pre-1970 dates, a sub-second
  end, and the row combinations in finding 2.
  - **Rule:** code-check.md "A guard that fails toward pass"

- **[severity: fragile]** `tests/testthat/test-pk_history_build.R` and
  `tests/testthat/test-pk_records_check.R`: six behaviours the documentation states, or the
  conventions call documented, are out of every fixture's reach. Each was shown by a hand
  mutation that left all 49 tests green, and for each I confirmed the mutation changes the
  answer on the input named (so none is a no-op).
  - `R/pk_history_build.R:107`, the inner `ifelse(among(mine & x$detected %in% 0L), 0L,
    silent)` replaced by `silent`: green. A unit with a row for the taxon saying
    `detected` 0 and a no-taxon row saying `NA` should read 0 (roxygen lines 27-30,
    `research/records.md` lines 25-26) and does today; under the defect it reads `NA`.
    Every fixture with an explicit 0 row has no `NA` no-taxon row beside it.
  - `R/pk_history_build.R:111`, `history_by_days(…, rest, …)` passed `silent` in place of
    `rest`: green. With visits of days, a unit's own row for the taxon (`detected` `NA`:
    an assay not run; or 0) is then ignored and the unit reads from its no-taxon row or as
    0. That is the reading "a zero is never read from silence" rules out, in the mode the
    article leads with. Every days fixture says "cannot say" with a no-taxon row only
    (lines 151, 176), for which `rest` and `silent` are equal. The script's row
    `history-unknown-zero` edits line 107, upstream of this call, and goes red in the
    replicate test.
  - `R/pk_history_build.R:108`, `NA` made to beat a detection within one unit
    (`ifelse(is.na(rest), NA, ifelse(among(detected), 1L, rest))`): green. A unit with a
    timed detection of the taxon and an `NA` row for it passes the check and reads 1
    today. No fixture puts both in one unit (`test-pk_records_check.R:156-161` allows deer
    1 beside bear `NA`, a different taxon).
  - `R/pk_records_check.R:89`, `is_na("start") != is_na("end")` narrowed to a `start` with
    no `end`: green. The message and the roxygen promise both directions; the one fixture
    (line 69) is a `start` with no `end`. The effort pair two lines down has both (lines
    80-81).
  - `R/pk_history_build.R:185`, `min(v, na.rm = TRUE)` to `max(…)`: green. The accepted
    convention is that a visit label is placed by its earliest `start` anywhere in the
    survey; no fixture gives one label two starts that order differently by earliest and
    by latest.
  - `R/pk_history_build.R:74`, `chk::chk_string(visit)` deleted: green, as round 1 reported
    for the line (its finding 1) and as it still is. The refusal list at lines 250-255
    passes a vector of two numbers and no vector of two strings. With the line gone
    `visit = c("visit", "replicate")` reaches `if (visit == "visit")`, an error on R 4.2
    and later and a warning that takes the first on R 4.1, the declared floor.
  - **Rule:** code-check.md "A fixture that cannot reach the failure mode"

- **[severity: fragile]** `data-raw/recovery_mutate.R`, six rows that are NOTICED on the
  wording of another guard's message, not on the defect in their `what`. Under each row's
  edit, its own fixture is still refused:

  | row | `what` | what the fixture does under the defect |
  |---|---|---|
  | `history-visit-string` | any string accepted as a visit, and read as replicates | refused: "1 of 1 survey units have no `replicate`…" |
  | `rec-not-frame` | something that is not a data frame let in | refused: "It lacks: `survey`, `visit`, …" |
  | `rec-columns` | a missing column let through | refused: "`taxon` must be text. `count` must be a number." |
  | `history-visit-any` | a visit of zero days accepted | stops: `invalid 'times' argument` |
  | `history-undated` | visits of days attempted on units with no dates | stops: `invalid 'times' argument` |
  | `effort-undated` | effort by day attempted on units with no dates | stops: `invalid 'times' argument` |

  The last four are honest about what the guard buys (a sentence in place of a bare R
  error, or the same refusal one step later), and their tests pin the sentence. The first
  is the one whose `what` no test can show: `tests/testthat/test-pk_history_build.R:250`
  passes `"week"` with a fixture whose unit has no replicate, so the replicate branch
  refuses it. On a table whose units all have a replicate, the defect builds a replicate
  history for `visit = "week"` without a word, and no fixture is such a table. Round 2
  made this point for `history-visit-fraction` (fixed, `visit = 1.5` now runs) and listed
  this row in its table without a finding. The six I checked that reach their defect:
  `events-window-any`, `effort-by-any`, `history-visit-fraction`, `history-surveys`,
  `history-no-replicate`, `history-untimed` (each ACCEPTED under its edit).
  - **Rule:** code-check.md "Restore the bug and prove the guard fires" ; code-check.md "A fixture that cannot reach the failure mode"

- **[severity: fragile]** three sentences the code path does not deliver as written.
  - `R/pk_records_check.R:4-5` (and `man/`, NEWS "lists every problem at once", the
    article line 89): "It stops with every problem it found in one message, so a table is
    fixed once and not once per problem." The check has three tiers and stops at the
    first that finds anything: a missing column (line 68), then a wrong type (line 79),
    then the row rules. Measured: a table lacking `count`, with `site` a factor and a
    negative `effort`, reports only "It lacks: `count`"; with the column restored, only
    "`site` must be text"; the negative effort is the third run. Within a tier every
    problem is listed, which is what `test-pk_records_check.R:133-146` pins.
  - `R/pk_history_build.R:22-23`: "Each detection goes to the period its `time` falls in."
    A detection on the instant its unit ended, where that instant begins a period, goes to
    the period before (line 165), also when a second unit at the site is out in the period
    the time falls in: `a` out 06-03 to 06-10 with a detection at 06-10 00:00 and `b` out
    06-10 to 06-17 at one site gives 1, 0 for `visit = 7`. The rule is deliberate and
    tested for a lone unit (`test-pk_history_build.R:185, 195`); it is in a code comment
    and a test title, and not in the roxygen.
  - `research/records.md:52-53`: "Columns beyond these pass through every step untouched,
    which is where a second effort measure … rides." `pk_effort_tally()` returns none of
    them (line 50 selects eight columns), so the fished length and area the electrofishing
    mapping sends as extra columns are not in the effort table; and
    `pk_events_group()` overwrites an extra column named `event`.
  - **Rule:** none

## Every behaviour sentence, and what holds it

`RC`, `EG`, `ET`, `HB` are `tests/testthat/test-pk_records_check.R`,
`test-pk_events_group.R`, `test-pk_effort_tally.R`, `test-pk_history_build.R`; numbers are
lines at 4761968. "none" means no expectation in the four files fails when the behaviour
changes; where I ran the change, the mutation is named.

### `pk_records_check()` (`R/pk_records_check.R`)

| lines | sentence | held by |
|---|---|---|
| 4-5 | stops with every problem in one message | RC:133-146 within the row rules; across the three tiers **none**, and the code does not do it (finding 4) |
| 6-7 | the three steps after it run it first | EG:113, ET:177, HB:246 |
| 11-12 | a unit is named by survey, site, visit, replicate; its rows carry one start, end, effort, effort_unit | RC:86-106 |
| 14-16 | one row per detection where the source has a time | RC:156-162 |
| 16-17 | a unit that recorded nothing keeps one no-taxon row | RC:9 allowed, RC:107 two refused |
| 21 | not surveyed: no row | HB:26-28 |
| 22-23 | not detected: rows and none for the taxon, or a row with 0 | HB:65 (passes 2, 5, 6) |
| 24-25 | unknown: a row with `NA`, or no row and a no-taxon `NA` | HB:65 (passes 3, 4) |
| 22-25 | a 0 row for the taxon beside a no-taxon `NA` row reads 0 | **none** (finding 2) |
| 29 | every column must be present | RC:37 |
| 29 | columns beyond these are kept and passed through | RC:11, 14 |
| 31 | the column table (type, may be missing) | RC:40-59 types; RC:65-67 and the defaults of `rec()` for missing |
| 35 | every column present and of its type | RC:37, 46-56 |
| 36 | survey, site, visit never missing | RC:65-67 |
| 37 | detected is 0, 1 or `NA` | RC:68, 56, 59 |
| 38 | start and end both or neither | RC:69 for a start with no end; an end with no start **none** (finding 2) |
| 38 | end not before start | RC:70; equal allowed RC:168 |
| 39 | a time is on a row with detected 1 | RC:71-74 |
| 39 | and falls between start and end | RC:75-78; the two edges allowed RC:150-154 |
| 40 | rows of a unit agree on the four columns | RC:86-106, one fixture a column |
| 41 | effort not negative; has a unit, and the reverse | RC:79, 80, 81 |
| 42 | count not negative; not above zero with detected 0 | RC:82, 83 |
| 43 | at most one no-taxon row; it does not say 1 | RC:107, 85 |
| 44 | no taxon repeated at one time; none both detected and not | RC:108-113, 114-116 |
| 45 | within a visit, replicate on every row or none | RC:117-119 |
| 50-51 | returns a plain data frame, table columns first in order, then others, detected integer | RC:10-15, 22-23, 29 |
| 51 | stops if not the table | RC:33, 122-131 |

### `pk_events_group()` (`R/pk_events_group.R`)

| lines | sentence | held by |
|---|---|---|
| 8 | one taxon at one site at a time, in time order | EG:16-22, 24-35, 74-77 |
| 8-10 | a new event when `window` minutes or more have passed | EG:42-45, 47-54 |
| 10-12 | the gap is from the previous detection | EG:37-40 |
| 12 | a window of 0 makes every detection its own event | EG:56-61 |
| 14-15 | grouped by site, not by visit | EG:63-72 |
| 15-16 | a detection with no time is its own event | EG:79-90 (two untimed alone); an untimed one beside timed ones at the site **none** (measured right: events 1, 2, 1) |
| 16 | a row that is not a detection has no event | EG:90, 106 |
| 22-23 | window: one number, 0 or more | EG:114-117 (red with `chk_number()` deleted) |
| 25-26 | `x`, checked, with one more column, an integer | EG:13, 21, 97 |
| 26 | rows keep their order | EG:21 |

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
| 25-26 | `by` is one of three | ET:178-179 (red with `chk_string()` deleted) |
| 28-30 | by visit: the nine columns; `days` from start to end; `NA` with no dates | ET:12-14, 17, 27 |
| 30-31 | by day or week: the five columns; `period` a Date; `units`; `days` | ET:32-36, 163-165 |

### `pk_history_build()` (`R/pk_history_build.R`)

| lines | sentence | held by |
|---|---|---|
| 3-5 | one row per site, one column per visit, 1, 0, `NA` | HB:21-39 |
| 5-6 | goes straight into `pk_fit_occupancy()` | HB:41-47 |
| 12-13 | `"visit"`: a visit's replicates are read together | HB:70-83 |
| 14-16 | `"replicate"`: rows a site on one visit, columns its replicates | HB:49-68, 85-87 |
| 17-18 | days: consecutive periods of that length | HB:141-178 |
| 18-19 | counted from midnight UTC on the survey's first day, the same for every site | HB:157, 160-164, 187-197 |
| 19-20 | a column is named by the date it begins | HB:155, 163, 172 |
| 20-21 | a visit wherever a unit was out for any part of the period | HB:156, 158 |
| 21-22 | add up `pk_effort_tally(by = "day")` to see how much | a pointer; no test. Invariant run here: 4,088 visits agree with the tally's rows |
| 22-23 | each detection goes to the period its time falls in | HB:180-197; not so at a unit's end instant (finding 4), held for a lone unit at HB:185, 195, at a handover **none** |
| 27-29 | a unit says detected, unknown or not detected | HB:49-68 |
| 27-29 | a unit with a 1 row and an `NA` row for the taxon is detected | **none** (finding 2) |
| 27-31 | the same, with visits of days, from a unit's own row for the taxon | **none** (finding 2: `rest` against `silent`) |
| 30-31 | a cell of several units: any 1, else any unknown, else 0 | HB:82-83, 176-177 |
| 31 | a cell with no unit is `NA` | HB:66, 83, 157 |
| 33 | a zero is never read from silence | HB:65-66 |
| 37-38 | rows in the text order of the site names | HB:132-139 |
| 38 | with replicates, a site's visits follow in the order below | HB:107-113 |
| 39 | visits in time order where they have a start | HB:123-129 |
| 39 | (convention) a label is placed by its earliest start | **none** (finding 2) |
| 39-41 | visits that share a start, or have none, by label; numbers, else text | HB:81 (no start, text); numbers and text through replicates at HB:93-99; a set mixing numbers and text **none** |
| 41-42 | replicates by label alone | HB:100-106 |
| 44-45 | one survey; the check runs first | HB:237, 246 |
| 46-48 | taxon one string; a name the table lacks warns | HB:247-248 (red with `chk_string()` deleted), 213-219 |
| 49-50 | visit: two strings or a whole number of days, 1 or more | HB:250-255, 166-169; a vector of two strings **none** (finding 2) |
| 52-53 | an integer matrix of 0, 1, `NA`; rows named `site / visit` for replicates | HB:29, 64, 86, 221-232 |

### `research/records.md`

| lines | statement | held by |
|---|---|---|
| 24 | not surveyed, no row, `NA` in a history | HB:26-28, 157 |
| 25 | not detected: rows and none for the taxon, or a row with 0; 0 in a history | HB:65 |
| 26 | unknown: a row with `NA`, or no row and a no-taxon `NA`; `NA` in a history | HB:65 |
| 28-29 | a taxon with no row takes the unit's no-taxon row, else not detected | HB:65-67, 217 |
| 39-41 | `survey`, `site`, `visit`: may not be `NA` | RC:65-67, and RC:174-190 to the code |
| 42 | `replicate` may be `NA` | every `rec()` default, RC:9 |
| 43-44 | `start`, `end` may be `NA` | RC:164-166 |
| 45-46 | `effort`, `effort_unit` may be `NA` | RC:164-166 |
| 47 | `time` may be `NA` | RC:9 |
| 48 | `taxon` may be `NA` | RC:9 |
| 49 | `detected` may be `NA` | RC:58-59, 160 |
| 50 | `count` may be `NA` | RC:9 |
| 52-53 | columns beyond these pass through every step | RC:11, 14 for the check, EG:21 for events; not so for the tally (finding 4) |

RC:174-190, the one test that holds this file's column table to the code, skips when the
file is absent, so it runs under `devtools::test()` and the mutation script and not under
`R CMD check`. The same is true of the repo's bundle digest test and is the repo's stated
pattern; noted, not raised.

Totals: 89 rows, 10 with a **none** (two of them the same gap seen from two documents).

## Checked and found sound

- **The round 2 fixes.** `visit <- round(visit)` after the check: `0.07 * 100` and
  `7 + 1e-9` cut the weeks of 7 (HB:166-167, and the script's row goes red on it);
  `1e308` is one column named by the survey's first day; `Inf` is refused. The roxygen and
  the article now point at `by = "day"`, which is the tally that lines up with any period
  (the invariant above).
- **The 92 cases.** Each is refused or right for its value. Not in it and worth one line
  each: a vector of two strings for `visit`, `taxon` or `by` (refused by `chk_string()`
  today), and `x` (finding 1).
- **The mutation rows that are not guards.** I read each `what` against the fixture that
  goes red in round 2's table and against the test files: `effort-days-given` is seen only
  by the undated fixture (ET:27; at ET:16-17 effort and days are both 10 and 1.5, so the
  dated one cannot tell), which is still the defect it names. I found no other row red for
  a reason beside its `what` apart from finding 3.
- **The article.** Its numbers are computed in the chunk that prints them and held by
  `stopifnot()`; the two typed counts round 1 found are `length(short)` and
  `length(failed)` now. `ggplot2`, `bookdown` and `unmarked` are in `Suggests`.
- **`data-raw/records_example.R`.** Rounding times after they are assigned to a unit can
  move one onto its unit's `end`, never past it (both ends are whole seconds), and the
  script ends in `pk_records_check()`.
