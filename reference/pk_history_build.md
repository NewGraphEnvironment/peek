# Build a detection history

Turns a table of detection records into the history a fit takes: one row
per site, one column per visit, 1 where the taxon was detected, 0 where
the visit was made and it was not, and `NA` where no visit was made or
the visit cannot say. The result goes straight into
[`pk_fit_occupancy()`](https://newgraphenvironment.github.io/peek/reference/pk_fit_occupancy.md).
With `replicate = TRUE` each visit's replicates are kept apart, as a
third dimension, and the result goes straight into
[`pk_fit_multiscale()`](https://newgraphenvironment.github.io/peek/reference/pk_fit_multiscale.md).
With `count = TRUE` and `visit = "replicate"` each cell holds the number
caught, from the table's `count`, and the result goes straight into
[`pk_fit_removal()`](https://newgraphenvironment.github.io/peek/reference/pk_fit_removal.md).

## Usage

``` r
pk_history_build(
  x,
  taxon,
  visit = "visit",
  replicate = FALSE,
  count = FALSE,
  min_share = 0,
  from = "survey"
)
```

## Arguments

- x:

  A data frame of detection records from one survey: see
  [`pk_records_check()`](https://newgraphenvironment.github.io/peek/reference/pk_records_check.md),
  which is run first.

- taxon:

  The taxon to build the history for, as the table writes it. One
  string. A taxon the table never names gives a warning, since a
  misspelt name and a species never seen look the same. To read several
  as one species, such as two the survey could not always tell apart,
  pool them first with
  [`pk_records_pool()`](https://newgraphenvironment.github.io/peek/reference/pk_records_pool.md):
  asked for one name, a unit that detected only the other can read as a
  miss.

- visit:

  What one visit is: `"visit"`, `"replicate"`, or a whole number of
  days, 1 or more. Default `"visit"`.

- replicate:

  `TRUE` keeps the replicates of each visit apart, for a model with two
  levels of repeats, such as water samples (the table's visits) each run
  as several PCR replicates. It needs `visit = "visit"`, and a
  `replicate` for every survey unit. Default `FALSE`. Visits are
  numbered within their site and replicates within their visit, and the
  labels come back as attributes: see "Replicates kept apart". With
  `FALSE` and `visit = "visit"` a column is still a label, so there an
  id unique to each sample gives a column for every sample in the
  survey.

- count:

  `TRUE` gives the number caught in each cell, from the table's `count`,
  for a model of counts such as removal: the passes of an electrofishing
  visit as the columns. It needs `visit = "replicate"`. A cell is the
  sum of the taxon's counts in its rows, 0 where the pass was fished and
  caught none, and `NA` where it cannot say. A row that detected the
  taxon with no `count` is refused. Default `FALSE`.

- min_share:

  With `visit` a number of days, the share of a period, from 0 to 1, a
  site must have been out for to have a visit in it: see "Short visits".
  Default 0, which keeps every visit. Only with `visit` a number of
  days.

- from:

  Where periods of a number of days begin: `"survey"`, one calendar from
  midnight on the survey's first day, or `"site"`, each site's own from
  its first `start`: see "Where periods begin". Default `"survey"`.
  `"site"` only with `visit` a number of days.

## Value

An integer matrix of 0, 1 and `NA`, with one row per site (or per site
and visit, named `site / visit`, for `visit = "replicate"`) and one
column per visit, named by the visit's label, by the date it begins or,
with `from = "site"`, by its number. With `replicate = TRUE`, an integer
array with one row per site, a column for each place a site's visits
take and a slice for each place a visit's replicates take, both named
`"1"`, `"2"` and so on, in the orders above; a site with fewer visits
than the most, or a visit with fewer replicates, has `NA` in the rest.
Its attributes `visits` and `replicates` hold the labels. With
`count = TRUE`, the same matrix as `visit = "replicate"` gives, holding
the number caught.

## What a visit is

A fit needs the same site looked at more than once. What counts as one
look is a choice, made with `visit`:

- `"visit"`: rows are sites and columns are the table's visits, such as
  the water samples taken at a pond. A visit's replicates are read
  together.

- `"replicate"`: rows are a site on one visit and columns are that
  visit's replicates, such as the passes of one electrofishing visit or
  the PCR replicates of one water sample.

- A whole number of days: rows are sites and columns are consecutive
  periods of that length, such as weeks of camera days. Periods are
  counted from midnight on the survey's first day, the same for every
  site, and a column is named by the date it begins; or, with
  `from = "site"`, from each site's own first `start`: see "Where
  periods begin". Each detection goes to the period its `time` falls in,
  but for one on the instant its unit ended, where that instant also
  begins a period: it stays in the unit's last period.

## Whose days

A day begins at midnight on the cameras' clock where the table says what
that clock was: its times are instants in UTC, and a column `utc_offset`
holds the hours each row's clock was ahead of UTC, as
[`pk_records_wi()`](https://newgraphenvironment.github.io/peek/reference/pk_records_wi.md)
writes it. So a camera set to end at the last second of a date ends
there, however far it is from Greenwich. Cameras on different clocks
share one calendar of dates, each read on its own clock. Where
`utc_offset` is `NA` the times are a camera's clock already, and are cut
as they are written. In a table with no such column a day is a UTC day,
so dropping a column of offsets gives UTC days. An offset that is not a
number, is outside -12 to 14 or differs within a survey unit is refused.

## Where periods begin

With visits of a number of days, `from` says where the first period
begins.

`"survey"`, the default, counts from midnight on the survey's first day,
one calendar for every site. A column is the same dates at every site,
and a site has a short visit in any period it had a camera out for only
part of, so often at both ends.

`"site"` counts from each site's own first `start`, to the second, so
its first period begins as one of its cameras goes out. Columns are
named `"1"`, `"2"` and so on: the site's first period, its second, not a
date, so a `visit` covariate holds in column 2 each site's value for its
own second period, which began `visit` days after the site's first
`start`. The history is as wide as the longest site, gaps between its
units included. A place with cameras out in several years is better made
one unit a year first, with
[`pk_history_units()`](https://newgraphenvironment.github.io/peek/reference/pk_history_units.md).

## Short visits

With visits of a number of days, a site has a visit wherever a unit was
out for any part of the period, so a camera set two days before a week
ends gives a visit of two days, which detects less than a full week.
`min_share` leaves such a visit out: a visit whose site was out for less
than that share of the period is `NA`, whether or not it detected the
taxon, since leaving out only the short visits that saw nothing would
raise the detection rate. The share is the time at least one of the
site's units was out in the period, so cameras out together count once,
over the period's length. An `end` is counted to the end of its second,
so a camera taken down at 23:59:59 on a period's last day was out for
all of it; this is one second a unit more than
[`pk_effort_tally()`](https://newgraphenvironment.github.io/peek/reference/pk_effort_tally.md)
counts, whose `by = "day"` shows the days out by date. A site left with
no visit keeps its row, so a `site` covariate table stays in step;
[`pk_fit_occupancy()`](https://newgraphenvironment.github.io/peek/reference/pk_fit_occupancy.md)
drops it with a warning. With `min_share = 0`, the default, every visit
is kept, and
[`pk_history_days()`](https://newgraphenvironment.github.io/peek/reference/pk_history_days.md)
gives each visit's days out, so a fit can keep the short ones and let
detection depend on them.

## What a cell holds

Each survey unit says one of three things about the taxon: detected (a
row for it with `detected` 1), unknown (a row for it with `detected`
`NA`, or no row for it in a unit whose no-taxon row is `NA`), or not
detected (anything else: the unit is in the table, so it was surveyed).
A cell that takes in more than one unit is 1 if any of them detected the
taxon, otherwise `NA` if any is unknown, otherwise 0. A cell with no
unit is `NA`.

So a zero is never read from silence. A species that an assay did not
test for, or that a catch code hides, needs an `NA` row in the table:
see
[`pk_records_check()`](https://newgraphenvironment.github.io/peek/reference/pk_records_check.md).

## Order

Rows are in the text order of the site names, and that is the order a
`site` covariate table must be in; with `visit = "replicate"` a site's
visits follow in the order below. A visit's label has one place for the
whole survey, by the earliest `start` any site gives it; labels that
share one, or have none, are ordered as numbers where every label is a
number and as text otherwise. So where sites share labels, a site's rows
with `visit = "replicate"` need not be in the order that site was
visited: match a covariate table to the row names, never by sorting it
by `start`. Replicates are ordered by their label alone, so with
`visit = "replicate"` pass 2 is the second column at every site.

With `replicate = TRUE` the order is each site's own: its visits by
their `start` there, then by label, and each visit's replicates by
label. See "Replicates kept apart".

## Replicates kept apart

With `replicate = TRUE` a column is a place, not a label: column 1 is
each site's first visit and slice 1 each visit's first replicate. So the
array is as wide as the site with the most visits and as deep as the
visit with the most replicates, whether a laboratory numbers its samples
1, 2, 3 at each site or gives every sample in the survey an id of its
own.

The labels come back as two attributes of the array: `visits`, a matrix
of sites by visits, and `replicates`, an array of the history's own
shape. Each holds text, and `NA` where there is no visit or replicate.
Three things follow:

- **Gaps are closed.** A sample of which only PCRs 4, 5 and 6 were run
  fills slices 1 to 3, so a slice is not the same well, or the same
  gear, in every sample. A covariate of the visits or the replicates is
  built from the two attributes, never from the column or slice number:
  see the examples.

- **A subset of the array loses its labels,** as any subset of an R
  array loses its attributes. A fit that leaves out a site with no
  sample subsets it too, so keep the history as it was built.

- **A fit names a sample by its column.** The label of a row of
  `fit$states$sample` is read at that row's `site` and `sample` from the
  `visits` of the array the fit was given. Where that was some of the
  history's sites, take the same rows of `visits` first.

## See also

[`pk_history_matrix()`](https://newgraphenvironment.github.io/peek/reference/pk_history_matrix.md)
for several taxa at once, a site's visits read together,
[`pk_records_pool()`](https://newgraphenvironment.github.io/peek/reference/pk_records_pool.md)
for several names read as one species,
[`pk_history_days()`](https://newgraphenvironment.github.io/peek/reference/pk_history_days.md),
[`pk_history_units()`](https://newgraphenvironment.github.io/peek/reference/pk_history_units.md),
[`pk_fit_occupancy()`](https://newgraphenvironment.github.io/peek/reference/pk_fit_occupancy.md),
[`pk_fit_multiscale()`](https://newgraphenvironment.github.io/peek/reference/pk_fit_multiscale.md),
[`pk_records_check()`](https://newgraphenvironment.github.io/peek/reference/pk_records_check.md),
[`pk_effort_tally()`](https://newgraphenvironment.github.io/peek/reference/pk_effort_tally.md)

## Examples

``` r
x <- readRDS(system.file("extdata", "records_example.rds", package = "peek"))

# weeks of camera days as the visits
y <- pk_history_build(x, taxon = "Odocoileus hemionus", visit = 7)
y
#>        2025-06-02 2025-06-09 2025-06-16 2025-06-23
#> site01          0          0          0          0
#> site02          1          0          1          1
#> site03          1          0          0          1
#> site04          0          0          0          0
#> site05          0          1          0          1
#> site06          0          1          1          1
#> site07          1          0          0          1
#> site08          0          1          0          0
#> site09          0          0          0          1
#> site10          0          0          1          1
#> site11          1          0          0          0
#> site12          1          0          0          0

# the same records, cut into fortnights
pk_history_build(x, taxon = "Odocoileus hemionus", visit = 14)
#>        2025-06-02 2025-06-16
#> site01          0          0
#> site02          1          1
#> site03          1          1
#> site04          0          0
#> site05          1          1
#> site06          1          1
#> site07          1          1
#> site08          1          0
#> site09          0          1
#> site10          0          1
#> site11          1          0
#> site12          1          0

# cameras set and taken down part way through a week: weeks a site was out for less than
# half of are left out, two of them with a detection
wi <- pk_records_wi(system.file("extdata", "wi_example", package = "peek"), survey = "example")
every <- pk_history_build(wi, taxon = "Odocoileus virginianus", visit = 7)
half <- pk_history_build(wi, taxon = "Odocoileus virginianus", visit = 7, min_share = 0.5)
every[is.na(half) & !is.na(every)]
#> [1] 1 1 0 0

# weeks counted from each site's own first start, and the day each site's third week began
own <- pk_history_build(wi, taxon = "Odocoileus virginianus", visit = 7, from = "site")
own[, 1:4]
#>       1 2 3 4
#> F01_a 1 0 1 1
#> P01   1 1 1 1
#> P02   1 1 1 1
#> P03   1 1 1 1
#> P04   1 1 1 1
#> P05   0 0 0 0
#> P06   0 0 0 0
began <- tapply(as.numeric(wi$start), wi$site, min)[rownames(own)]
as.Date((began + (3 - 1) * 7 * 86400) / 86400, origin = "1970-01-01")
#>        F01_a          P01          P02          P03          P04          P05 
#> "2021-03-19" "2021-03-15" "2021-03-16" "2021-03-16" "2021-03-17" "2021-03-17" 
#>          P06 
#> "2021-03-18" 

if (requireNamespace("unmarked", quietly = TRUE)) {
  fit <- pk_fit_occupancy(y, nsim = 0)
  fit$estimates
}
#>   parameter  estimate         se        lower     upper
#> 1       psi 0.9709879 0.15814732 0.0005569092 0.9999995
#> 2         p 0.3861947 0.09311717 0.2256134621 0.5760492

# two water samples at each of two ponds, each run as two PCR replicates
no_time <- as.POSIXct(NA, tz = "UTC")
pcr <- data.frame(
  survey = "ponds", site = rep(c("a", "b"), each = 4),
  visit = rep(c("s1", "s2", "s1", "s2"), each = 2), replicate = rep(c("1", "2"), 4),
  start = no_time, end = no_time, effort = NA_real_, effort_unit = NA_character_,
  time = no_time, taxon = "goby", detected = c(1L, 0L, 0L, 0L, 0L, 0L, 0L, 0L),
  count = NA_real_
)
pk_history_build(pcr, taxon = "goby") # a sample's replicates read together
#>   s1 s2
#> a  1  0
#> b  0  0
h <- pk_history_build(pcr, taxon = "goby", replicate = TRUE) # and kept apart
h[, , "1"]
#>   1 2
#> a 1 0
#> b 0 0
attr(h, "visits") # which sample each column is, at each pond
#>   1    2   
#> a "s1" "s2"
#> b "s1" "s2"

# a covariate of the samples, known by sample: each put in the column its label has at its site
litres <- data.frame(site = c("b", "b", "a", "a"), visit = c("s1", "s2", "s1", "s2"), litres = c(2, 1, 1.5, 2))
labels <- attr(h, "visits")
row <- match(litres$site, rownames(labels))
column <- mapply(function(i, visit) match(visit, labels[i, ]), row, litres$visit)
volume <- array(NA_real_, dim(labels))
volume[cbind(row, column)] <- litres$litres
volume
#>      [,1] [,2]
#> [1,]  1.5    2
#> [2,]  2.0    1

# the same of the replicates, where a visit's two are a PCR and a seine haul and one visit had
# the haul alone: slice 1 is the haul there, so the gear is read from the labels
gear <- pcr
gear$replicate <- rep(c("pcr", "seine"), 4)
g <- pk_history_build(gear[-7, ], taxon = "goby", replicate = TRUE)
seine <- array(as.integer(attr(g, "replicates") == "seine"), dim(g))
seine["b" == rownames(g), , ]
#>      [,1] [,2]
#> [1,]    0    1
#> [2,]    1   NA

# the label of a sample a fit names by its column
sample <- data.frame(site = c(1, 2), sample = c(2, 1)) # two rows such as fit$states$sample holds
attr(h, "visits")[cbind(sample$site, sample$sample)]
#> [1] "s2" "s1"

# three electrofishing passes at one reach: the catch on each
ef <- data.frame(
  survey = "creek", site = "reach 1", visit = "2024-08", replicate = c("1", "2", "3"),
  start = no_time, end = no_time, effort = 300, effort_unit = "s", time = no_time,
  taxon = "coho", detected = 1L, count = c(23, 9, 4)
)
pk_history_build(ef, taxon = "coho", visit = "replicate", count = TRUE)
#>                    1 2 3
#> reach 1 / 2024-08 23 9 4
```
