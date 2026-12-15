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
