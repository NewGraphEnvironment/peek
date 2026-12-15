# Findings — pk_records_wi() keeps the camera's local clock, and pk_history_times() reads it as UTC (#121)

## Issue context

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

A picture taken at 00:41 by the camera's clock comes back at 19:06. With the default `time = "sun"` the result is worse than a shift, since each detection is anchored to the wrong side of sunrise or sunset. An overlap between two species can look reasonable all the same.

`research/records.md` says the move to UTC is each reader's, and the help for `pk_records_wi()` says the dates are "read as UTC". Nothing joins the two for a reader of the help.

## Proposed Solution

- Give `pk_records_wi()` an argument for the cameras' offset from UTC (hours, or one per deployment), applied to `start`, `end` and `time`. Decide whether leaving it out keeps today's reading, and whether that reading is marked on the table.
- Have the help of `pk_records_wi()` and `pk_history_times()` say what the pair needs, with the bundle example in the latter showing it.
- Test: the example bundle with its offset gives 00:41 back within the gap between clock and mean solar time.

Until then, add the offset to the three columns by hand before `pk_history_times()`.

Relates to #55, #25

## Phase 1, measured 2026-12-15

- **The 4 hours, held against the time zone database.** R's `zone1970.tab` (312 places, one
  point a zone), each zone's offset on 2026-01-15 and 2026-07-15 against its longitude / 15,
  round the clock: the largest gap is 3.03 hours (America/Nome), then America/Inuvik 2.91 and
  America/Adak 2.78; none over 4, one over 3. So 4 leaves about an hour for places that sit
  farther from their zone's point than the point does (western China under +8 is about 2.9).
- **Left out, the read is `main`'s.** The example bundle read on `origin/main` and on the branch,
  the new column and the two new checks set aside: the table, `deployments`, the weekly deer
  history, `pk_effort_tally()` and `pk_events_group()` are `identical()`; the checks differ only
  in their row names (two rows inserted, then filtered out).
- **A test's edge was mine.** -1.6 hours is 4.0007 hours from 84.01 degrees west, so the inside
  case is -1.61 and the outside -1.59.

## Phase 3, 2026-12-15

- **Two mutants that were not.** Anchoring one detection to the sun maps it back to its own
  mean-solar time (the means are its own day's anchors), so `time = "sun"` is no mutant of the
  article's mean-solar guard: the guard was shown red by adding 0.01 radians instead. And the
  `found` guard's first mutant tripped the clock guard first; it was shown red by reading the
  checks of the read with the offset.
- **An offset of 0 at 84 degrees west is flagged**, as intended: my first empty-input test
  expected one far deployment and there were two.

## Phase 4, 2026-12-15

- **The mutation run** (log `data-raw/logs/recovery_run/20261215_i121_recovery_mutate_clock.txt`):
  141 rows by id (the Wildlife Insights reader's, the times of day's, #79's 35 and this branch's
  21), 161 tests unmutated with 0 failed; all 141 noticed, in about 2 minutes on 4 workers.
- **Every new test turns red under a row**, counted from the log's `red:` lines: the 12 new
  tests of `test-pk_records_wi.R` under 1 to 9 rows each, the 4 of `test-pk_history_times.R`
  under 1 to 5.
- **The review's cost:** five rounds and the plan review, six reviewer spawns, past the bound
  of about five. Each of rounds 2 to 5 found a public claim made wrong by hand: a reworded
  sentence, a label copied from the plan, a time rounded, a reach in hours. What ended it was
  measuring the claim (the check run over the time zone table, every clock time matched to a run)
  rather than another rewording.
