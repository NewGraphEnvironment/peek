# Findings — Backlog move 13: a history's calendar, on the cameras' clock (#130)

## Issue context

**If we do it:** a detection history counts each unit's periods from its own start, cuts days
at the cameras' midnight, and comes with each visit's days out for a detection covariate, so a
short visit is read for what it is. **If we never do:** every unit runs on one UTC calendar
from the survey's first day, a deployment far from Greenwich runs hours into another day once
its read is moved to UTC, and a caller who wants days out builds the matrix by hand.

Move 13 of `planning/backlog.md`. Run `/planning-init <this issue>`.

When the plan finds that a batch, or one of its members, is more than one PR's work, it carries
the first piece and files each other piece as its own issue naming move 13, and places it
nowhere in `planning/backlog.md`.

Waited on pull request #128 (#121), which gives `pk_records_wi()` the cameras' offset; it merged on
2026-12-24 (peek 0.6.0). Moves 12 and 15, which it also waited on, have merged (pull requests #138 and #144). This move's new step keys
names as #144 does, through `records_key()` and `records_unit_label()` in `R/records-columns.R`.

## Batch 17: A history's calendar

**Why here:** one calendar in `pk_history_build()` decides all three: where a row's periods
begin, on whose midnight, and which columns the days-out matrix keeps (#122 must keep #123's).
#79's `data-raw/history_units_measure.R`, extended to take the offset and to run without a
fixes file, measures each answer before it is chosen, once on each of the example bundle and
#79's two camera surveys; the two surveys are the first user's bundles, outside the repository,
so the move runs where they are. #125 also changes what the reader's help and the Wildlife
Insights article say of UTC days, as #128 leaves them. No logged run: the new function's file
joins `records_steps`. `research/records.md` is near the research check's 3,000 words after
#128.

**Touches:** `R/pk_history_build.R`, `R/pk_effort_tally.R`, `R/pk_history_units.R`,
`R/pk_records_wi.R`, a new `R/pk_history_days.R`, `R/records-columns.R`,
`tests/testthat/test-pk_history_build.R`, `tests/testthat/test-pk_effort_tally.R`,
`tests/testthat/test-pk_history_units.R`, a new `tests/testthat/test-pk_history_days.R`,
`data-raw/history_units_measure.R`, `data-raw/logs/history_units_measure/`,
`data-raw/recovery_mutate.R`, `research/records.md`, `vignettes/wildlife-insights.Rmd`,
`NEWS.md`

**At the gate:** #123's columns and what a column means when it is not one date, where a row's
periods begin, and how they meet `min_share`; #125's steps, one calendar or each row's own
offset, and a row whose `utc_offset` is `NA`; #122's visit of zero days, days or a share of the
period, and a visit `min_share` leaves out. The plan may split #122 into a pull request of its
own, or #125.

| issue | title |
|---|---|
| #123 | Count a detection history's periods from each unit's own start |
| #125 | Count days in histories and effort on the cameras' clock, once a camera read is moved to UTC |
| #122 | A matrix of each visit's days out, for a detection covariate |


## The four calendars, measured (2026-12-24 UTC)

A prototype outside the repository, on `main` at `2febeef`, through the exported functions: each
table's times moved to the calendar asked about, then `pk_history_build(visit = 7)`. Offsets: -6
for the example bundle and the place-year survey, -8 for the season survey (the first user's
settings). "From site, midnight" starts a row's periods at midnight on its first day; "from site,
instant" at its first `start`.

| survey | calendar | rows | columns | weeks | under half | not wholly out |
|---|---|---|---|---|---|---|
| example (deer) | UTC days | 7 | 14 | 91 | 5 | 14 |
| | cameras' days | 7 | 13 | 90 | 4 | 12 |
| | from site, midnight | 7 | 13 | 88 | 3 | 6 |
| | from site, instant | 7 | 13 | 88 | 3 | 5 |
| place-year | UTC days | 582 | 472 | 2,959 | 519 | 1,145 |
| | cameras' days | 582 | 472 | 2,951 | 532 | 1,143 |
| | from site, midnight | 582 | 6 | 2,786 | 359 | 1,139 |
| | from site, instant | 582 | 6 | 2,673 | 254 | 582 |
| season | UTC days | 1,255 | 203 | 17,305 | 1,248 | 2,526 |
| | cameras' days | 1,255 | 203 | 17,253 | 1,196 | 2,341 |
| | from site, midnight | 1,255 | 27 | 16,647 | 566 | 1,091 |
| | from site, instant | 1,255 | 27 | 16,647 | 566 | 1,091 |

- The cameras' days give #79's published counts (2,951 and 532; 17,253 and 1,196), since #79 read
  the cameras' clock as UTC.
- The season survey's UTC table was cut at UTC midnights and its other three at the cameras':
  1,255 units from 1,332 pieces either way.
- The place-year survey's starts carry times of day, so from midnight nearly every unit's first
  week is short too; from the instant only each unit's last is. The season survey's starts are
  midnights, so its two rows agree.
- In every one of these histories the days matrix had the history's `NA`s, and its share under a
  half was exactly what `min_share = 0.5` left out (checked by the prototype).
- Shortest visit: one second on the place-year survey (its two units that began and ended at one
  instant), a day on the season survey on the cameras' days.

## The fits

Occupancy (weekly detection) from `pk_fit_occupancy(nsim = 0)`; "log days" is `p = ~ log(days)`
with every visit kept, its detection at the mean of the covariate as the fit reports it.

| survey, taxon | calendar | every visit | at least half | log days (slope) |
|---|---|---|---|---|
| place-year, `Dicotyles tajacu` | UTC days | 0.521 (0.486) | 0.517 (0.548) | 0.526 (0.84) |
| | cameras' days | 0.521 (0.488) | 0.517 (0.550) | 0.525 (0.80) |
| | from site, midnight | 0.520 (0.517) | 0.521 (0.555) | 0.525 (0.75) |
| | from site, instant | 0.520 (0.534) | 0.523 (0.561) | 0.525 (0.65) |
| place-year, `Dasyprocta punctata` | UTC days | 0.304 (0.377) | 0.299 (0.436) | 0.305 (0.91) |
| | cameras' days | 0.304 (0.377) | 0.302 (0.436) | 0.306 (0.95) |
| | from site, midnight | 0.305 (0.394) | 0.309 (0.425) | 0.307 (0.75) |
| | from site, instant | 0.304 (0.408) | 0.310 (0.434) | 0.306 (0.83) |
| season, `Odocoileus hemionus` | UTC days | 0.783 (0.356) | 0.799 (0.369) | 0.800 (0.91) |
| | cameras' days | 0.780 (0.359) | 0.798 (0.371) | 0.797 (0.91) |
| | from site, either | 0.794 (0.364) | 0.799 (0.371) | 0.800 (0.90) |
| season, `Ursus americanus` | UTC days | 0.352 (0.158) | 0.363 (0.166) | 0.366 (1.47) |
| | cameras' days | 0.351 (0.160) | 0.362 (0.168) | 0.366 (1.50) |
| | from site, either | 0.359 (0.164) | 0.363 (0.168) | 0.364 (1.17) |

- With log days, occupancy is within 0.4 percentage points across the calendars for every taxon.
  Every fit on these two surveys passed its checks (goodness of fit not run, `nsim = 0`).
- Leaving out the two one-second units on the place-year survey changes neither occupancy nor the
  slope to four decimals, on the cameras' days and from the instant.
- The example bundle has 7 sites, too few for the covariate: from the instant, `~ log(days)` fails
  the `optimiser` and `boundary_fitted` checks. So a help example that fits uses
  `records_example.rds`.

## Probes

- The example bundle read at -6 and moved back to the cameras' clock gives a history and a day
  tally `identical()` to the read with no offset.
- `pk_history_units(cuts = )` keeps `utc_offset` on every row, made rows included when a unit has
  one offset.
- Taking an offset off and adding it back lost no midnight over 2,001 days at -6, 5.75, -3.5, -6.1,
  0.35 and 9.667 hours, so no rounding is planned; the quarter-hour test holds it.
- A covariate of 0 days logged is refused by the fit ("a value that is not finite where there is
  data"); one second is not.
- `R/pk_history_build.R`, `R/pk_effort_tally.R` and `R/records-columns.R` are in
  `recovery_sources_none`, `R/pk_history_units.R` in `records_steps`: no model's digest moves.
- The research check reads `research/records.md` at 3,270 words, over its 3,000.
- No comment on #122, #123 or #125; #130's one comment is its claim.

## The logged run against the prototype (2026-12-24 UTC)

- `data-raw/logs/history_units_measure/20261224_i130_*`, at `d52971b`. Every count above
  (rows, columns, weeks, under half, not wholly out, on the three calendars built) is the log's.
- Fits: occupancy differs by 0.001 in two cells, weekly detection by 0.001 in one and a slope by
  0.01 in one; the cause was not looked for. `research/records.md` quotes the log.
- The two surveys' inputs have the sha256 of #79's logs, and its cameras' days counts come back.
- No answer changed: log days still puts occupancy within 0.3 points across the calendars.

## Errors Encountered

| Error | Resolution |
|-------|------------|
