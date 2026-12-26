# Detection times of day, from records

Turns a table of detection records into the times of day
[`pk_fit_overlap()`](https://newgraphenvironment.github.io/peek/reference/pk_fit_overlap.md)
takes: for each taxon, a numeric vector of the times of day its
detections fell at, in radians, 0 at midnight and up to but not
including `2 * pi`. The table's `time` is an instant in UTC, and an
animal keeps time by the sun, so each instant is read against its site's
position, given in `sites`.

## Usage

``` r
pk_history_times(x, sites, taxon = NULL, time = "sun")
```

## Arguments

- x:

  A data frame of detection records from one survey: see
  [`pk_records_check()`](https://newgraphenvironment.github.io/peek/reference/pk_records_check.md),
  which is run first.

- sites:

  A data frame with one row per site: `site`, as `x` names it, and its
  `latitude` and `longitude` in decimal degrees (WGS84), positive north
  and east. Every site with a timed detection needs one, since the
  detections of every taxon set the means. A site given more than once
  must have one position. A site is a place, so take the times from the
  records before
  [`pk_history_units()`](https://newgraphenvironment.github.io/peek/reference/pk_history_units.md)
  names them by units, such as a place in one season, that have no
  position.

- taxon:

  The taxa to return, as the table writes them. `NULL` (the default)
  gives every taxon detected. A taxon the table never names gives a
  warning, since a misspelt name and a species never seen look the same.

- time:

  Which time of day: `"sun"` (the default) or `"mean_solar"`.

## Value

A named list with one numeric vector per taxon, in radians from 0 to
`2 * pi`, in the order of the instants: the shape
[`pk_fit_overlap()`](https://newgraphenvironment.github.io/peek/reference/pk_fit_overlap.md)
takes as `a` and `b`. With `taxon = NULL` the taxa are in text order. A
taxon with no time gives `numeric(0)`.

## What it needs from a reader

Each `time` an instant in UTC. A camera writes its own clock, so a
reader whose source does not say the clock's offset from UTC marks its
table with a column `utc_offset`, `NA` where not known, as
[`pk_records_wi()`](https://newgraphenvironment.github.io/peek/reference/pk_records_wi.md)
does when its `utc_offset` is not given. A timed detection whose
`utc_offset` is `NA` stops this step, since its time, read as UTC and
moved by the site's longitude, would be moved twice. A table with no
`utc_offset` column is read as UTC.

## Which time of day

- `"sun"` (the default): time anchored to sunrise and sunset, by average
  anchoring (Vazquez et al. 2019). A detection keeps its place between
  the day's sunrise and sunset, or between its sunset and sunrise, as a
  share of that interval, and the interval is laid on the survey's mean
  sunrise to its mean sunset. So a detection at sunrise comes back at
  the mean sunrise, whatever the season or the latitude. The means are
  taken over every timed detection in the survey, of every taxon, one
  for each event where `x` has events (see "Events"), so the taxa
  compared share one anchor and choosing a taxon changes none of its
  times.

- `"mean_solar"`: the instant moved by the site's longitude, 4 minutes a
  degree, so noon is when the mean sun crosses the site's meridian.
  Sites at different longitudes compare, but sunrise and sunset still
  move through the year.

Neither needs a time zone, and neither is clock time: an activity
pattern read by the clock moves with the season and the latitude, as
Nouvellet et al. (2012) show. A detection's day is its site's mean-solar
date. Sunrise and sunset are computed with the horizon at 90.833
degrees, for refraction and the sun's disc. A camera whose own clock was
wrong is not corrected here:
[`pk_records_wi()`](https://newgraphenvironment.github.io/peek/reference/pk_records_wi.md)
puts back one that reset, by a `timestamp` fix.

## What is left out

A detection with no `time` has no time of day, and with `time = "sun"`
neither has one on a day its site has no sunrise or no sunset (polar day
or night). Each is left out, never guessed, and a warning gives how
many, of the taxa asked for, and why.

## Events

A camera that sees one animal can record it many times in a minute, and
a burst counted as ten detections weighs ten times in the pattern. Where
`x` has an `event` column, as
[`pk_events_group()`](https://newgraphenvironment.github.io/peek/reference/pk_events_group.md)
adds, each event of a taxon at a site gives one time: that of its
earliest detection. A detection whose `event` is `NA` is its own event.
Without an `event` column every detection gives one time, so group
first.

## References

Nouvellet, P., Rasmussen, G. S. A., Macdonald, D. W. and Courchamp, F.
(2012). Noisy clocks and silent sunrises: measurement methods of daily
activity pattern. *Journal of Zoology* 286, 179-184.
[doi:10.1111/j.1469-7998.2011.00864.x](https://doi.org/10.1111/j.1469-7998.2011.00864.x)

Vazquez, C., Rowcliffe, J. M., Spoelstra, K. and Jansen, P. A. (2019).
Comparing diel activity patterns of wildlife across latitudes and
seasons: time transformations using day length. *Methods in Ecology and
Evolution* 10, 2057-2066.
[doi:10.1111/2041-210X.13290](https://doi.org/10.1111/2041-210X.13290)

## See also

[`pk_fit_overlap()`](https://newgraphenvironment.github.io/peek/reference/pk_fit_overlap.md),
[`pk_events_group()`](https://newgraphenvironment.github.io/peek/reference/pk_events_group.md),
[`pk_records_check()`](https://newgraphenvironment.github.io/peek/reference/pk_records_check.md),
[`pk_records_wi()`](https://newgraphenvironment.github.io/peek/reference/pk_records_wi.md)

## Examples

``` r
# two species' activity, drawn by pk_sim_overlap() and written out as camera records at two
# sites in March and April
set.seed(1)
sim <- pk_sim_overlap(
  60, 60, a = list(mu = pi / 2, kappa = 2),
  b = list(mu = c(pi / 2, 3 * pi / 2), kappa = c(2, 2), weight = c(0.5, 0.5))
)
day <- as.POSIXct("2024-03-01", tz = "UTC") + 86400 * sample(0:60, 120, replace = TRUE)
site <- rep(c("north", "south"), 60)
longitude <- ifelse(site == "north", -127, -122)
# each time of day was drawn at the site, so back to the instant in UTC
instant <- day + (c(sim$a, sim$b) / (2 * pi) * 86400) - longitude * 240
x <- data.frame(
  survey = "valley", site = site, visit = site, replicate = NA_character_,
  start = as.POSIXct("2024-02-28", tz = "UTC"), end = as.POSIXct("2024-05-02", tz = "UTC"),
  effort = 64, effort_unit = "day", time = instant,
  taxon = rep(c("hare", "lynx"), each = 60), detected = 1L, count = 1
)
sites <- data.frame(site = c("north", "south"), latitude = c(55, 49), longitude = c(-127, -122))

times <- pk_history_times(x, sites)
lengths(times)
#> hare lynx 
#>   60   60 

# by the mean sun alone
mean_solar <- pk_history_times(x, sites, time = "mean_solar")

fit <- pk_fit_overlap(times$hare, times$lynx, nboot = 0)
fit$estimates
#>   parameter estimate se lower upper
#> 1   overlap 0.416991 NA    NA    NA

# from a Wildlife Insights bundle, read with its cameras' offset from UTC (six hours behind)
dir <- system.file("extdata", "wi_example", package = "peek")
wi <- pk_records_wi(dir, survey = "example", utc_offset = -6)
# the sites come from its deployments: one row a site, where a site's deployments may carry
# several positions, and a fuzzed one is fuzzed
dep <- attr(wi, "deployments")
wi_sites <- dep[!duplicated(dep$site), c("site", "latitude", "longitude")]
deer <- pk_history_times(pk_events_group(wi), wi_sites, taxon = "Odocoileus virginianus")
# in hours of the day
head(deer[[1]] / (2 * pi) * 24)
#> [1]  0.9069151 20.9610169  7.4237849  1.7933941 16.9659977 21.1199203
```
