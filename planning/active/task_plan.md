# Task: pk_records_wi() keeps the camera's local clock, and pk_history_times() reads it as UTC (#121)

**If we do it:** times of day from a Wildlife Insights bundle are right, or the step that takes them says what it needs. **If we never do:** a user who goes from `pk_records_wi()` to `pk_history_times()` gets every time of day wrong by the site's offset from UTC, with no warning.

## Problem

`pk_records_wi()` reads a bundle's timestamps as they are written, and a camera writes its own local clock. `pk_history_times()` takes `time` as an instant in UTC and moves it by the site's longitude. Run one after the other, the move is made twice: once by the camera, once by peek.

On the example bundle the package ships (sites near 84° W), peek 0.3.0:

```r
dir <- system.file("extdata", "wi_example", package = "peek")
x <- pk_records_wi(dir, survey = "example")
d <- attr(x, "deployments")
sites <- d[!duplicated(d$site), c("site", "latitude", "longitude")]
one <- x[which(x$taxon == "Odocoileus virginianus")[1], ]
format(one$time, "%H:%M")
#> "00:41"
pk_history_times(one, sites, time = "mean_solar")[[1]] / (2 * pi) * 24
#> 19.1
```

A picture taken at 00:41 by the camera's clock comes back at 19:05. With the default `time = "sun"` the result is worse than a shift, since each detection is anchored to the wrong side of sunrise or sunset. An overlap between two species can look reasonable all the same.

`research/records.md` says the move to UTC is each reader's, and the help for `pk_records_wi()` says the dates are "read as UTC". Nothing joins the two for a reader of the help.

## Context

A camera writes its own local clock. `pk_records_wi()` labels that as UTC (`wi_time()`,
`R/records-wi.R`), and `pk_history_times()` then moves it by the site's longitude, so the move is
made twice and nothing warns. After this, the reader takes the cameras' offset from UTC, and the
times step stops when it was not given.

Measured on the shipped example bundle, 2026-12-15, at `7c1ee06`:

| | as read now | moved by 6 hours |
|---|---|---|
| first deer picture, 00:41 on the camera, in mean solar time | 19:05 | 01:05 |
| deer detections between 06:00 and 18:00, anchored to the sun | 47% | 54% |
| weekly deer history: weeks; cells not surveyed; cells with a detection | 13; 1; 49 | 14; 7; 48 |

- The last row is a side effect: histories and effort cut days at UTC midnight, so a deployment
  ending at 23:59:59 on the camera's clock runs six hours into another UTC day.
- A column survives `pk_records_check()` and `pk_events_group()`; an attribute is dropped by both.

## Decided at the gate

Owner, 2026-12-15:

1. **Left out, the offset is marked and the times step stops.** The read works as today, the table
   gains a `utc_offset` column (`NA` when not given), and `pk_history_times()` refuses a table
   with a timed detection whose `utc_offset` is `NA`.

Mechanism, decided here (reported, not asked):

- **`pk_records_wi(dir, survey, fixes = NULL, utc_offset = NULL)`**: hours the cameras' clocks are
  ahead of UTC, negative west (-6 in Costa Rica), 0 for cameras set to UTC. One number, or a
  numeric vector named by `deployment_id`. Refused: missing or not finite, outside -12 to 14, a
  repeated name, a name the bundle lacks, a deployment left without one. A deployment a fix drops
  may be named.
- **It is the offset of the clock as set**, not the place's zone on the day. A camera that was not
  changed for daylight saving keeps one offset throughout.
- **The move is the last step**, after the midnight-end rule, the drops, the merge and the checks,
  so each still reads the camera's own dates. It applies to `start`, `end` and `time`, and to
  `start` and `end` in the `deployments` attribute, which also gains `utc_offset`.
- **A table with no `utc_offset` column is taken as UTC**, as now: other readers and hand-made
  tables are unchanged.
- **Two new checks in the `time` group.** `time_utc_offset`: the offset given, `found` where none
  was (`info` where one was). `time_offset_longitude`: deployments whose offset is more than 4
  hours from longitude / 15, round the clock, `found` where any; `info` where no offset was
  given; a deployment with no longitude is not judged. A sign turned round whose offset still
  lies within 4 hours of the longitude's is not seen; where it is seen depends on how far the
  right offset sits from its place's sun (round 5, 2026-12-15, after three rewordings of a
  reach in hours were each found short). An offset of 0 far from Greenwich is
  `found`, as intended.
- **Names:** a vector is named in full or refused; a named vector of one is one deployment.
- **Days stay UTC days in histories and effort.** The help and the article say so, with the 13 and
  14 weeks above. Counting them on the cameras' clock is an issue of its own, filed in Phase 4.
- **No logged run is owed.** The files are in `records_readers` and `records_steps`, and no model's
  digest reads `R/records-columns.R`.

**#79 is in flight** and edits the help of both functions, `wildlife-insights.Rmd`,
`research/records.md`, `recovery_mutate.R` and `NEWS.md`. Neither waits on the other; whichever
merges second merges `main` and re-reads the sentences on midnight and the table's clock.

## Phase 1: The reader takes the offset, tests first

- [x] `tests/testthat/test-pk_records_wi.R`, red first: one offset moves `start`, `end` and `time`
      and leaves `effort`, `count` and the row order; one per deployment moves each by its own,
      whatever order it is given in; 5.75 and 0; left out, everything but the new column and
      checks is identical to today; an end at midnight, a picture on the last second and the
      drops are decided on the camera's clock; all other checks are identical with and without
      an offset; the `deployments` attribute agrees with the table; each refusal
- [x] Update the test that holds the result to the table's columns alone: those, then `utc_offset`
- [x] `wi_offset_read()` in `R/records-wi.R`, and the move in `pk_records_wi()`
- [x] The two checks in `R/records-wi-checks.R`, each with a `pass` or `info` and a `found` case.
      Hold the 4 hours against the time zone database's own places before keeping it

## Phase 2: The times step stops without it, tests first

- [x] `tests/testthat/test-pk_history_times.R`, red first: a table marked `NA` stops, with a
      message naming `pk_records_wi(utc_offset =)`, for both kinds of time and after
      `pk_events_group()`; one `NA` among given offsets stops; `NA` only on rows with no time, or
      not detections, does not; no column is as today
- [x] The issue's case: the example bundle at -6 gives 00:41:53 back as that plus the gap between
      its clock and mean solar time (24 minutes), worked by hand from the longitude
- [x] The refusal in `pk_history_times()`, before positions are read

## Phase 3: Documentation

- [x] File the issue on counting days on the cameras' clock first, and attach it to the
      umbrella's track (plan review: the docs cite it)
- [x] Empty input (plan review): a bundle with no images read with an offset; `pk_history_times()`
      on a table with `utc_offset` and no detection
- [x] Show each new `stopifnot()` in the article red by hand

- [x] Help for `pk_records_wi()`: the argument, a section on the cameras' clock, the new column and
      checks, what the move does to days; correct "read as UTC"
- [x] Help for `pk_history_times()`: what it needs from a reader, and the bundle example run for
      real in place of the commented lines. The lines `research/references.csv` anchors stay
- [x] `vignettes/wildlife-insights.Rmd`: a section on which clock the times are on, showing the 00:41
      picture and a read with the offset, its numbers held by `stopifnot()`
- [x] `research/records.md`: the mapping rows, `utc_offset` beside the columns, the local-time
      paragraphs and the header line
- [x] `NEWS.md` under a development heading, saying a script that goes from this reader to times of
      day now stops until it gives the offset; no version change
- [x] `devtools::document()`, `pkgdown::check_pkgdown()`, lint against a scratch install

## Phase 4: Guards, review, close

- [x] `/code-check branch`, then merge `main` (plan review: before the rows, CLAUDE.md)
- [x] A review round over the merge's resolution and the rows, and the verdict written again
- [x] Rows in `data-raw/recovery_mutate.R`: the sign turned round; the move made before the checks;
      offsets matched by order, not name; the `deployments` attribute left unmoved; the mark
      left out; the times step's stop removed; each refusal; the 4 hours; a deployment with no
      longitude judged; the no-offset verdict. Run these and every `wi-` and `times-` row by id,
      log under `data-raw/logs/recovery_run/`, and check by hand each new test turns red under
      some row
- [x] The whole suite and `R CMD check`
- [ ] `python3 data-raw/public_scan.py --only tree`, `/planning-archive`, `/gh-pr-push`
      (`Bump: minor`)

## Critical files

Changed: `R/pk_records_wi.R`, `R/records-wi.R`, `R/records-wi-checks.R`, `R/pk_history_times.R`, their
two test files, `tests/testthat/helper-wi.R`, `research/references.csv`, `data-raw/recovery_mutate.R`, `vignettes/wildlife-insights.Rmd`,
`research/records.md`, `NEWS.md`, `man/`.
Reused: `wi_abort()`, `wi_deployments_type()`, the `add()` and `seen()` pattern in `wi_checks()`,
`read_wi()` and `wi_check()` in `tests/testthat/helper-wi.R`, `timed()` and `at()` in the times tests.

## Validation

- [x] Tests pass
- [x] `/code-check` clean (once over the branch with `/code-check branch`)
- [x] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

- Every new test is red before its code, and every new mutation row is noticed.
- The issue's script, run as written, stops; with `utc_offset = -6` it gives 01:05 (01:05:52).
- With no offset, the example bundle's history, effort and events are identical to `main`'s.
- The article renders, the suite, `R CMD check` and `check_pkgdown()` pass, and no model's digest
  moves.
