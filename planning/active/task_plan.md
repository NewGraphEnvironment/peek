# Task: Units larger than a deployment, and short first and last visits, in detection histories (#79)

**If we do it:** a camera survey's history can take a unit larger than a deployment, such as a camera position in one season or a place in one year, and can leave out a first or last period a camera covered for only a day or two. **If we never do:** each caller cuts deployments into units by hand before `pk_history_build()`. A two-day first week also stays a visit like any other.

## Problem

`pk_records_wi()` (#25) reads each Wildlife Insights deployment as one visit at its place, unchanged. Two questions from #25's gate are about histories, not the reader, and were moved here (owner, 2026-11-25):

1. **Units larger than a deployment.** One survey the first user reports on cuts each deployment into summer (1 April to 30 September) and winter pieces. Its unit is a camera position in one season, and it pairs a bush camera with a road camera at one position. Another survey's unit is a place in one sampling year, from the bundle's `event_name`. Today `pk_history_build()` has one row per site and nothing to name a row by a site and a period. `attr(x, "deployments")` from `pk_records_wi()` now carries `event_name` for this.
2. **A short first or last visit.** `pk_history_build(visit = 7)` makes a visit of any period a unit was out for part of, so a camera set two days before a week ends gives a visit of two days. Should a minimum share of the period be an argument?

## Context

`pk_history_build()` has one row per `site` and one visit per period a unit was out for any part
of. Two surveys need more: one's unit is a camera position in one season, the other's a place in
one sampling year, and both have first and last weeks a camera covered for only a day or two.
Today each caller cuts deployments by hand. #59's `pk_history_matrix()` waits on what a unit is.

**Measured while planning** (a prototype over both bundles, not kept; Phase 4 makes the kept
producer, and only its numbers are quoted anywhere):

| | place-year survey | season survey |
|---|---|---|
| deployments / places | 582 / 281 | 618 / 233 |
| event name | on every deployment, one deployment per place and event | on none |
| units | 582, by naming alone | 1,255, from 1,332 pieces cut at 1 April and 1 October |
| weeks; under half covered | 2,951; 532 | 16,544; 487 uncut, 17,253; 1,196 once cut |

- A short week detects less: the commonest species in the place-year survey, at units that ever
  detected it, 14% at a day or less against 58% in a full week.
- Leaving out weeks under half covered: that species' weekly detection 49% to 55%, occupancy 52%
  both ways; 20 of 582 units lose every visit, and 7 lose every detection. In the season survey
  its commonest species goes 36% to 37%, occupancy 78% to 80%.
- Keeping only full weeks costs more (25 units lose every detection). In the season survey, log
  days out as a detection covariate keeps every visit and gives occupancy within 1 point of the
  half rule.
- An event name is not a calendar year (`2007.01` began in 2008), so both ways of making a unit
  are needed.

## Decided at the gate

Owner, 2026-12-15:

1. **Units: a function of the `history` family cuts records first**, `pk_history_units()`. It
   returns a records table with each unit as its `site`, so `pk_history_build()`,
   `pk_effort_tally()` and #59's `pk_history_matrix()` take units unchanged.
2. **Short visits: an argument, `min_share`, default 0.** Every history built today is unchanged.
   A matrix of days out per visit, for a detection covariate, is an issue of its own.

Mechanism, decided here (reported, not asked):

- **`pk_history_units(x, by = NULL, cuts = NULL)`**, exactly one of the two given.
  - `by`: one column of `x`. The unit is `site / value`. Refused: an absent column, an `NA`, or a
    survey unit holding two values.
  - `cuts`: the days of the year a period begins, as `"MM-DD"`, at midnight on the table's clock.
    The unit is `site / <date its period began>`, such as `P01 / 2021-04-01`: no season names, so
    labels sort in time. Refused: a day not in every year (`02-29`), a repeat, a unit with no
    `start`.
  - Adds `place` (the site as it was) and, for `cuts`, `period` (a `Date`). A table that already
    has a column it would add is refused, so a place is never lost.
- **What a cut does to a row.** A piece exists only where a deployment's `end` is after a cut,
  so one that ends on a cut is not cut there. A detection goes to the piece its `time` is in, one
  on the instant of a cut to the later piece, and one on the deployment's own `end` stays in its
  last piece. One with no `time` in a unit that spans a cut is refused
  and counted. Rows that are not detections (a taxon's 0 or `NA`, a no-taxon row) go to every
  piece. A piece left with no row gets a no-taxon row with 0, carrying a column beyond the table's
  where every row of the deployment holds one value, except `event`, a detection's own. `effort`
  is shared by time on a deployment a cut divides; any other keeps it unchanged.
- **`by` refuses two places and values whose labels meet** (`a / b` in `c`, `a` in `b / c`).
- **`min_share`**: 0 to 1, only with `visit` as a number of days. The share is the time at least
  one unit was out (overlapping cameras count once), over the period, with an `end` counted to
  the end of its second, so a deployment ending 23:59:59 can fill its week. A shorter visit is
  `NA` whether or not it detected: dropping only the empty ones would bias detection upward. A
  site left with no visit keeps its row, so a `site` covariate table stays in step.
- **Periods stay on one calendar for every site.** Counting from each unit's own start is not added.
- **No logged run is owed.** `R/pk_history_build.R` is in `recovery_sources_none`; the new file
  goes in `records_steps` (`R/records-columns.R`), which no digest reads.
- **Bush and road cameras stay two units**, as that survey's own report has them. A caller who
  wants them as one gives them one `site` first.

## Phase 1: Units, tests first

- [x] `tests/testthat/test-pk_history_units.R`, red first, on small tables worked by hand: `by`
      names units and changes nothing else; a deployment across one cut and across two; a
      detection on the cut, at the unit's `end`, and with no `time`; `NA` and 0 rows reach every
      piece; an empty piece is surveyed, not missing; `end` at 23:59:59 the day before a cut makes
      no extra piece; two cameras in one unit; effort sums to the original; each refusal; an
      empty table; the result passes `pk_records_check()`
- [x] `R/pk_history_units.R`, with a runnable example on the shipped records; add it to
      `records_steps`
- [x] Through the later steps: `pk_history_build()` and `pk_effort_tally()` on units; total days
      out unchanged by a cut

## Phase 2: `min_share`, tests first

- [x] Tests red first in `test-pk_history_build.R`: 0 is identical to today's history; a short
      first and last visit; a visit exactly at the share; overlapping cameras counted once; a
      swap within a week; a full last week ending 23:59:59 kept at 1; a short visit that detected
      is `NA`; a site left with no visit keeps its row; a zero-length unit; refused with
      `"visit"` and `"replicate"` and outside 0 to 1
- [x] The argument in `pk_history_build()` and `history_by_days()`; rewrite the help's "What a
      visit is", which now sends the reader to `pk_effort_tally()` for this

## Phase 3: Documentation

- [ ] Help: `pk_records_wi()` shows joining `event_name` from its `deployments` attribute by
      `visit`; `pk_history_times()` is run on the uncut records, since its `sites` are places
- [ ] `vignettes/wildlife-insights.Rmd`: "It does not make units" names the function
- [ ] `NEWS.md` under a development heading, no version change; `CLAUDE.md`'s list of exports
- [ ] `devtools::document()`, `pkgdown::check_pkgdown()` (the `pk_history_` selector already
      covers it), lint against an install of the branch in a scratch library

## Phase 4: The measurement, kept

- [ ] `data-raw/history_units_measure.R` (it also logs each history's width and the short weeks
      the cuts make, review A1): paths from the environment, as
      `data-raw/records_wi_compare.R` takes them; the table above and the fits at shares of 0,
      half and 1, through the exported functions. It stops unless every detection is kept by the
      cut. One log a survey in `data-raw/logs/history_units_measure/`, with a README
- [ ] Hold the season survey's units to the first user's own table: 1,255 units from 1,332 pieces
- [ ] `research/records.md`: a section on units and short visits, its numbers from those logs, and
      its header line. It says a cut falls at midnight on the table's clock, which #121 may move

## Phase 5: Guards, review, close

- [ ] Mutation rows in `data-raw/recovery_mutate.R` for each rule above, and the row
      `records-steps-missing` updated for the longer list, with one more that drops only
      `R/pk_history_units.R`; run by id every row whose file is `R/pk_history_build.R`,
      `R/records-columns.R` or `R/pk_history_units.R`, not only the new ones (review B1)
- [ ] `/code-check branch`, then merge `main`, then the whole suite under R 4.5.2
- [ ] File the days-out matrix issue, and one for weeks counted from each unit's own start (review
      A1), attach both to the umbrella's track; #59's body gets the
      answer to "what a unit is"
- [ ] `python3 data-raw/public_scan.py --only tree`, `/planning-archive`, `/gh-pr-push`
      (`Bump: minor`)

## Critical files

New: `R/pk_history_units.R`, its test, `data-raw/history_units_measure.R` and its log directory.
Changed: `R/pk_history_build.R`, `R/records-columns.R`, `R/pk_records_wi.R` and
`R/pk_history_times.R` (help only), `tests/testthat/test-pk_history_build.R`,
`data-raw/recovery_mutate.R`, `vignettes/wildlife-insights.Rmd`, `research/records.md`, `NEWS.md`,
`CLAUDE.md`, `man/`, `NAMESPACE`.
Reused: `pk_records_check()`, `records_unit_key()`, `history_by_days()`'s period arithmetic,
`tests/testthat/helper-records.R`.

## Validation

- [ ] Tests pass
- [ ] `/code-check` clean (once over the branch with `/code-check branch`)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

- Every new test is red before its code, and each mutation row is noticed.
- `min_share = 0` gives histories identical to today's on the shipped records and both surveys.
- Both surveys: units, pieces and detections kept match the table above, and the season units
  match the first user's own.
- The whole suite, `R CMD check`, `check_pkgdown()` and the rendered article pass; no model's
  digest moves.
