# Task: Backlog move 13: a history's calendar, on the cameras' clock (#130)

**If we do it:** a detection history counts each unit's periods from its own start, cuts days
at the cameras' midnight, and comes with each visit's days out for a detection covariate, so a
short visit is read for what it is. **If we never do:** every unit runs on one UTC calendar
from the survey's first day, a deployment far from Greenwich runs hours into another day once
its read is moved to UTC, and a caller who wants days out builds the matrix by hand.

Batch 17 of `planning/backlog.md`: #123, #125 and #122, one pull request.

## Decided at the gate

No plan gate in this pane: the coordinator's plan gate, or the owner at the resume, takes this
plan. Every answer below was measured first, by a prototype kept outside the repository, on the
example bundle and #79's two camera surveys (the tables are in `findings.md`). All are mechanism,
decided here and reported, and nothing is left open.

**One pull request, not three.** One helper gives the clock, one gives the periods, and all three
issues read both; #122's matrix must keep #123's columns. One new export and one new argument.

**#125, whose midnight:**

- **Days are cut on the cameras' clock in every step that cuts them:** `pk_history_build()` with
  a number of days, `pk_effort_tally(by = "day" / "week")`, and `pk_history_units(cuts = )`. Each
  adds the row's `utc_offset` to its times, cuts, and returns instants in UTC as before. On the
  example bundle read at -6, the history and the day tally are then `identical()` to those of the
  read with no offset: 13 weeks, where UTC days give 14.
- **No new argument to switch it off.** A table read with an offset changes its answer, which is
  what #125 asks for; a caller who wants UTC days drops the `utc_offset` column, and the help
  says so. NEWS and the pull request body lead with it: a table read with an offset under 0.6.0
  gives a different history, tally and cut, which replaces "days stay UTC days" (#121's gate, which
  left the change to #125).
- **Rows with different offsets share one calendar of dates**, each row read on its own cameras'
  clock: 1 May is 1 May on every camera. Where two cameras at one site differ, time out is
  counted by the clock on the wall, so a swap that moves the clock an hour moves the count by up
  to that hour.
- **`NA` is read as it is written, not refused.** An `NA` marks times that are already the
  cameras' clock, so cutting them as they stand is the cameras' midnight, the same rule. A table
  with no column stays on UTC days.
- **An offset that cannot be read is refused:** not a number, infinite, outside -12 to 14, or
  two in one survey unit (an `NA` beside a number included). The reader can write none of these;
  a table made by hand can. A column that is all `NA` passes whatever its type, since `NA` typed by
  hand and a blank column from `read.csv()` are logical; `NaN` is read as `NA`.

**#123, where a row's periods begin:**

- **`pk_history_build(..., from = "survey")`, or `from = "site"`.** `"survey"` stays the default,
  so no history changes but by #125. `from` other than the default needs `visit` a number of days,
  as `min_share` does.
- **With `"site"`, a row's periods begin at its first unit's `start`, to the second, not at
  midnight on that day.** Then a unit out without a break has one short visit, its last. On the
  place-year survey the weeks not wholly out are 582 for 582 units, against 1,139 from midnight
  and 1,143 on one calendar; on the season survey, whose starts are midnights, the two agree.
  "First" is the least `start` on the cameras' clock among the site's units, not the first by
  instant: with two offsets at one site the two can be different units, and an origin from the
  first by instant would leave another unit before period 1.
- **The columns are named `"1"`, `"2"`, ...: the row's first, second, ... period**, not a date.
  A visit covariate then holds in column `k` each row's value for its own `k`th period, and the
  help shows how to get the date a row's period began. A place with a gap of years between units
  keeps the gap as `NA` columns, so `pk_history_units()` comes first.
- **`min_share` means the same** and reads the same periods.

**#122, each visit's days out:**

- **`pk_history_days(x, visit, from = "survey")`** returns a matrix of days with
  `pk_history_build()`'s rows and columns for the same `visit` and `from`. It takes no `taxon`.
- **Days, not a share of the period:** the share is the matrix over `visit`.
- **Counted as `min_share` counts:** cameras out together once, an end to the end of its second.
  So the visits whose days are under a share of the period are the ones that `min_share` leaves
  out. The comparison stays in seconds, in one division, as now: `days / visit` divides twice, and
  puts a visit exactly at some shares (0.1 of a week) under the bar.
- **`NA` where no unit was out**, as in the history.
- **No `min_share` argument.** A visit a `min_share` leaves out keeps its days here: the history
  is `NA` there, and a fit reads no covariate where no visit was made.
- **A unit that began and ended at one instant holds the rest of its second** (one second where the
  time is a whole one, never 0), by the end-of-second rule, so its log is finite. The place-year survey has two; leaving them out moves no estimate of
  occupancy or slope in the fourth decimal.

## Phase 1: Days on the cameras' clock (#125)

- [x] Before building: the backlog's members re-check for batch 17, as /planning-init step 4 gives it
- [x] Tests first, red on `main`'s code:
  - the example bundle read at -6 gives the same history (`visit` 1, 7, 14; `min_share` 0 and 0.5) and the same day and week tally as the read with no offset, `identical()`
  - `pk_history_units(cuts = )` on the two reads gives the same units, `place`, `period` and effort, with `start`, `end` and `time` of the -6 read 6 hours later, and the days out adding up as before
  - a hand-worked table of two sites at -6 and +10, written out, each cut at its own midnight on one calendar of dates; a detection just before and just after the local midnight
  - a column of `NA`, and no column, each give what the same table gives today
  - every quarter hour from -12 to 14: a deployment set at local midnight begins on that date and one ended at 23:59:59 ends on it
  - refusals in each of the three steps: text, `Inf`, 15, two offsets in one unit, `NA` beside a number in one unit; a zero-row table with the column passes, and so do an all-`NA` logical column, an all-`NA_real_` one and `NaN`
- [x] `records_clock(x)` in `R/records-columns.R`: the seconds to add to each row's times, 0 where there is no column or an `NA`, refusing what is listed above and naming a unit with `records_unit_label()`. The range is the reader's: write -12 and 14 once and have `wi_offset_read()` (`R/records-wi.R:470`, not in the move's Touches) read them there
- [x] `R/pk_history_build.R`, `R/pk_effort_tally.R` (`by = "day"` and `"week"` only; `by = "visit"` returns instants and is unchanged) and `units_cut()` in `R/pk_history_units.R` read it. In `units_cut()` a time is replaced only at a cut, as `cut - clock`, so an uncut deployment's times stay bit for bit
- [x] Help of the three steps and of `pk_records_wi()` ("Times and the cameras' clock"): days are the cameras' where the table says its offset
- [x] The three test files and `test-pk_records_wi.R` (the reader's refusals read the shared range) run side by side, all green

## Phase 2: Periods from each row's own start (#123)

- [x] Before building: the backlog's members re-check for batch 17, as /planning-init step 4 gives it
- [x] Tests first: a hand-worked table (a camera set at 16:00 for 16 days gives full, full, short; two units at one site share the first one's start; a gap between units is `NA`; a detection on a period's edge, and on the instant a unit ends); columns `"1"`, `"2"`, ...; a short first visit under `"survey"` that `"site"` does not have; `from = "site"` against the same table, with no offset, each site moved whole so its first start is one common midnight (the first user's hand-built copy; the survey's calendar begins at a midnight, so any other start differs), compared without column names; one row alone; `min_share` with `"site"`; `visit = 1`; two offsets at one site, where the first unit by the cameras' clock is not the first by instant; the default `identical()` to `from = "survey"`; refusals (`from` with `visit = "visit"` or `"replicate"`, a value not one of the two, `NA`, two values)
- [x] `history_periods()` in `R/pk_history_build.R`: from the units, the days, `from` and the clock, each unit's periods, each row's origin (one for all, or its site's least start on the cameras' clock, sites told apart by `match()`) and the column names. `history_by_days()` reads it
- [x] `history_out()` beside it: the seconds each cell was out for, lifted out of `history_short()`, which then only compares it with the share, in seconds. It takes times on the cameras' clock, since an end is floored to its second and an offset such as 9.667 hours leaves a fraction in the UTC time. `history_short()`'s local `from` is renamed, since `from` is now the argument
- [x] Every history of the example records and the example bundle at `from = "survey"` `identical()` before and after, against a worktree of `origin/main`, for the tables with no offset
- [x] Help: "What a visit is" and "Short visits" say what `from` does, what a column is, and how to get a period's date, with an example that runs

## Phase 3: Each visit's days out (#122)

- [ ] Before building: the backlog's members re-check for batch 17, as /planning-init step 4 gives it
- [ ] Tests first (`tests/testthat/test-pk_history_days.R`): the hand-worked table of `min_share`'s test with its days written out; `dimnames()` and `NA`s `identical()` to the history's for both `from`s and several lengths, on a table where every unit can say; days where the history is `NA` because a unit could not say; under a share, compared as `round(days * 86400) / (visit * 86400) < share`, exactly the cells `min_share = share` takes out of those the history does not already hold as `NA`, at shares 0.1, 0.25, 0.5 and 1 with a visit exactly at 0.1; an instant unit one second, and one at half a second half of one; no cell over `visit`; one matrix whatever the taxa; the sum against `pk_effort_tally(by = "day")` where no units overlap, to one second a unit; the refusals; a zero-row table; a fit `p = ~ log(days)` that runs
- [ ] `R/pk_history_days.R`: checks its arguments through the helpers `pk_history_build()` uses, then `history_periods()` and `history_out()`. Help with an example into `pk_fit_occupancy(p = ~ log(days), visit = list(days = ))` on `records_example.rds`, and `seealso` both ways
- [ ] `records_steps` gains the file (no model's digest moves, so no logged run: `test-recovery-bundle.R` says so); `CLAUDE.md`'s list of functions above its marker; `devtools::document()`; `pkgdown::check_pkgdown()`

## Phase 4: The measurement, logged

- [ ] `data-raw/history_units_measure.R`: an optional `WI_OFFSET`, an optional `WI_FIXES` (a survey with no fixes file reads with none), `UNITS` optional (the example bundle has none), and one taxon or two. It reports, through the exported functions, for the UTC days (`utc_offset` dropped from `x` *before* `pk_history_units()` makes the units again: dropped after a cut, the pieces are still the cameras'), the cameras' days and `from = "site"`: width, weeks, weeks under half, weeks not wholly out, the shortest visit; and the fits at `min_share` 0 and 0.5 and with log days. It stops unless the days matrix's cells are the history's and its share under a half is what `min_share = 0.5` takes out. Only the cameras' units are held to `WI_REPORT`, whose periods are camera dates, and line 58's "(midnight UTC)" says whose midnight it is
- [ ] The log says the offset given; it names every input by file name and sha256, never by path, as now
- [ ] Commit the code, then run it on the three surveys side by side (example at -6, place-year at -6, season at -8), one log each, `<yyyymmdd>_i130_history_units_measure_<name>.txt`; the season survey's read takes about a minute and a half. The two surveys' bundles are the first user's, outside the repository, so this phase runs where they are: find them by the sha256 lines of `data-raw/logs/history_units_measure/20261215_i79_*`, and if they are not on the machine, stop and report rather than skip. Settings:
  - place-year: `WI_DATASET=wi_volcan_barva`, `UNITS=event_name`, `TAXA="Dicotyles tajacu,Dasyprocta punctata"`, `WI_OFFSET=-6`, no fixes rows
  - season: `WI_DATASET=wi_simdeer_bc`, `UNITS=04-01,10-01`, `TAXA="Odocoileus hemionus,Ursus americanus"`, `WI_OFFSET=-8`, and its fixes file is needed (17 rows)
  - example: the shipped bundle, `TAXA="Odocoileus virginianus"`, `WI_OFFSET=-6`, no `UNITS`, no fixes
- [ ] Hold the logs to `findings.md`'s tables. A number that differs, or an answer above it no longer supports, is written there and the answer read again before going on
- [ ] `data-raw/logs/history_units_measure/README.md` says what the new logs hold
- [ ] `research/records.md`: "The cameras' clock" (its last bullet) and "Units larger than a deployment, and short visits" revised in place with the three answers and one table; the header's dates and issues; the paragraph on `utc_offset` under "The columns" (the column now also decides where days are cut, and taking columns by name drops it); "a matrix of days out ... is an issue of its own" and "a cut falls at midnight UTC" go. It stands at 3,270 words by the research check, over its 3,000: it ends no longer than it began

## Phase 5: Article, NEWS, mutation rows

- [ ] `vignettes/wildlife-insights.Rmd`: the paragraph on UTC days becomes one on the cameras' days (the two reads give one history, held by `stopifnot(identical())`), and the history section shows `from = "site"` and `pk_history_days()` in a few lines, numbers computed. Render it against the branch, installed to a scratch library
- [ ] `vignettes/peek.Rmd:147`: "Days and weeks are counted in UTC" is true of its own table and not of every one; one clause says a table that carries its cameras' offset is counted on their clock
- [ ] `NEWS.md` under a development heading: the clock change first, since a table read with an offset now gives a different history, tally or cut; then `from`; then `pk_history_days()`
- [ ] `data-raw/recovery_mutate.R`: re-point each row whose source line moved (57 rows name `R/pk_history_build.R`, 20 the effort tally, 31 the units, 7 `R/records-columns.R`, the two that quote `records_steps`, and `wi-offset-range` and `wi-offset-range-edge`, which quote the range in `R/records-wi.R`): the script stops on a source line it does not find once; add a row for each new test's defect: the offset taken off instead of added, each step left on UTC, a cut returned on the cameras' clock, `NA` refused, each refusal dropped, an origin from midnight, one origin for every row, a site's origin from its last unit, or from its first by instant, dates kept as names under `"site"`, the days counting overlap twice, an instant unit at 0, a cell not out at 0
- [ ] `/code-check branch`, its fixes in, `main` merged in, before the mutation rows run
- [ ] The rows on the touched files run by id with `--workers=8`, logged as `<yyyymmdd>_i130_recovery_mutate_calendar.txt`, all noticed. Not the whole table: no model's source changes
- [ ] `research/lessons.md`: what the branch learned, under its topic

## Plan review

`review-plan.md`: 11 findings, all folded in above: the share compared in seconds, the reader's
range and its two mutation rows, three more places that say UTC days, where the script drops the
column, the surveys' settings, `NA` of any type, whose start is first, and three test wordings.

## Validation

- [ ] Tests pass
- [ ] `/code-check` clean (each commit, or once over the branch with `/code-check branch`)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

How each change is proved: the clock by two reads of one bundle that must agree, and by a
hand-worked table at two offsets; `from = "site"` by a hand-worked table and by the same survey
moved by hand to one start; the days matrix by its identity with what `min_share` leaves out; the
whole by three logged runs that reproduce the prototype. `devtools::test()` split by file group and
run side by side, `lintr` compared with `origin/main` by file and line, `R CMD check`, and
`pkgdown::check_pkgdown()`. The pull request says `Bump: minor`, and closes #122, #123, #125 and
#130.
