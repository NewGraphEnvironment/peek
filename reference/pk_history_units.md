# Survey units larger than a deployment

Renames each row's `site` as the unit a detection history is to have as
its row, so
[`pk_history_build()`](https://newgraphenvironment.github.io/peek/reference/pk_history_build.md),
[`pk_effort_tally()`](https://newgraphenvironment.github.io/peek/reference/pk_effort_tally.md)
and the steps after them take the units as they take sites. Here a
*unit* is a history's row, and a *survey unit* is the table's own: one
stretch of looking, such as a camera deployment (see
[`pk_records_check()`](https://newgraphenvironment.github.io/peek/reference/pk_records_check.md)).
A camera survey reads each deployment as one visit at its place, and a
history has one row per place. Two kinds of unit are larger than a
deployment and smaller than a place's whole survey:

- `by`: a place in one round of the survey, such as one sampling year,
  named by a column of the table. The unit is `site / value`.

- `cuts`: a place in one period of each year, such as summer from 1
  April and winter from 1 October. A deployment that runs across a cut
  is cut there, and the unit is `site / date`, the date its period
  began, such as `P01 / 2021-04-01`. The labels sort in time.

The site as it was is kept in a new column, `place`, and with `cuts` the
date the period began in another, `period`. A table that already has
`place` is refused, so a place is never lost: the two kinds cannot be
stacked.

## Usage

``` r
pk_history_units(x, by = NULL, cuts = NULL)
```

## Arguments

- x:

  A data frame of detection records: see
  [`pk_records_check()`](https://newgraphenvironment.github.io/peek/reference/pk_records_check.md),
  which is run first. It must not have a column `place`, nor with `cuts`
  one named `period`.

- by:

  The name of a column of `x` that names the round each row belongs to,
  such as an event name. Every row needs a value, and the rows of a
  survey unit one value: a value that is missing, blank or white space
  alone is refused. A number is written with its digits, so `1e5` is
  `100000`.

- cuts:

  The days of the year a period begins, as `"MM-DD"`, such as
  `c("04-01", "10-01")`. A day not in every year (`"02-29"`) is refused,
  and so is a survey unit with no `start`.

  Give exactly one of `by` and `cuts`.

## Value

`x`, checked, with each `site` replaced by its unit and the column
`place` added; with `cuts`, also `period` (a `Date`), and a row for each
piece of a deployment a cut divides. It passes
[`pk_records_check()`](https://newgraphenvironment.github.io/peek/reference/pk_records_check.md).

## What a cut does to a row

A cut falls at midnight on its day of each year: the cameras' midnight
where the table's column `utc_offset` gives its hours ahead of UTC, and
midnight UTC in a table with no such column (see "Whose days" in
[`pk_history_build()`](https://newgraphenvironment.github.io/peek/reference/pk_history_build.md)).
The times of the pieces are in UTC, as the table's are. A deployment out
across one becomes one survey unit on each side, each with its own
`start` and `end` and a share of the `effort` by time. Its rows go to
the pieces as follows:

- A detection goes to the piece its `time` falls in, and one on the
  instant of a cut to the later piece, unless the deployment ended at
  that instant.

- A detection with no `time`, in a deployment a cut divides, cannot be
  placed, and is refused.

- A row that is not a detection, of a taxon (`detected` 0 or `NA`) or
  with no taxon, goes to every piece: what the deployment said of the
  whole, it says of each part.

- A piece left with no row gets one with no taxon and `detected` 0,
  since it was surveyed and saw nothing. A column beyond the table's own
  is carried onto it where every row of the deployment holds one value,
  such as a camera's id, and is `NA` otherwise; so a column that is a
  detection's own, such as an image's id, reaches it from a deployment
  with one row. The `event` that
  [`pk_events_group()`](https://newgraphenvironment.github.io/peek/reference/pk_events_group.md)
  adds is a detection's own, and is never carried.

So no detection is lost or counted twice, and the days out add up as
before. A deployment that starts on a cut, or ends on one, is not cut
there.

## See also

[`pk_history_build()`](https://newgraphenvironment.github.io/peek/reference/pk_history_build.md),
[`pk_history_matrix()`](https://newgraphenvironment.github.io/peek/reference/pk_history_matrix.md),
[`pk_effort_tally()`](https://newgraphenvironment.github.io/peek/reference/pk_effort_tally.md),
[`pk_records_wi()`](https://newgraphenvironment.github.io/peek/reference/pk_records_wi.md)

## Examples

``` r
x <- pk_records_wi(system.file("extdata", "wi_example", package = "peek"), survey = "example")

# each place in summer from 1 April and winter from 1 October: these places' cameras ran
# from March into May, so each place is cut at the cameras' midnight on 1 April
seasons <- pk_history_units(x, cuts = c("04-01", "10-01"))
unique(seasons[c("site", "place", "period")])
#>                   site place     period
#> 1     P01 / 2020-10-01   P01 2020-10-01
#> 44    P01 / 2021-04-01   P01 2021-04-01
#> 115   P02 / 2020-10-01   P02 2020-10-01
#> 146   P02 / 2021-04-01   P02 2021-04-01
#> 249   P03 / 2020-10-01   P03 2020-10-01
#> 284   P03 / 2021-04-01   P03 2021-04-01
#> 345   P04 / 2020-10-01   P04 2020-10-01
#> 382   P04 / 2021-04-01   P04 2021-04-01
#> 453   P05 / 2020-10-01   P05 2020-10-01
#> 454   P05 / 2021-04-01   P05 2021-04-01
#> 455   P06 / 2020-10-01   P06 2020-10-01
#> 456   P06 / 2021-04-01   P06 2021-04-01
#> 457 F01_a / 2020-10-01 F01_a 2020-10-01
#> 488 F01_a / 2021-04-01 F01_a 2021-04-01
pk_history_build(seasons, taxon = "Odocoileus virginianus", visit = 7)
#>                    2021-03-01 2021-03-08 2021-03-15 2021-03-22 2021-03-29
#> F01_a / 2020-10-01          1          1          0          1          1
#> F01_a / 2021-04-01         NA         NA         NA         NA          0
#> P01 / 2020-10-01            1          1          1          1          1
#> P01 / 2021-04-01           NA         NA         NA         NA          0
#> P02 / 2020-10-01            1          1          1          1          0
#> P02 / 2021-04-01           NA         NA         NA         NA          1
#> P03 / 2020-10-01            1          1          1          1          1
#> P03 / 2021-04-01           NA         NA         NA         NA          0
#> P04 / 2020-10-01            1          1          1          0          1
#> P04 / 2021-04-01           NA         NA         NA         NA          1
#> P05 / 2020-10-01            0          0          0          0          0
#> P05 / 2021-04-01           NA         NA         NA         NA          0
#> P06 / 2020-10-01            0          0          0          0          0
#> P06 / 2021-04-01           NA         NA         NA         NA          0
#>                    2021-04-05 2021-04-12 2021-04-19 2021-04-26 2021-05-03
#> F01_a / 2020-10-01         NA         NA         NA         NA         NA
#> F01_a / 2021-04-01          0          1          0          1          0
#> P01 / 2020-10-01           NA         NA         NA         NA         NA
#> P01 / 2021-04-01            1          1          0          1          0
#> P02 / 2020-10-01           NA         NA         NA         NA         NA
#> P02 / 2021-04-01            1          1          1          1          0
#> P03 / 2020-10-01           NA         NA         NA         NA         NA
#> P03 / 2021-04-01            1          1          0          1          1
#> P04 / 2020-10-01           NA         NA         NA         NA         NA
#> P04 / 2021-04-01            1          1          0          1          0
#> P05 / 2020-10-01           NA         NA         NA         NA         NA
#> P05 / 2021-04-01            0          0          0          0          0
#> P06 / 2020-10-01           NA         NA         NA         NA         NA
#> P06 / 2021-04-01            0          0          0          0          0
#>                    2021-05-10 2021-05-17 2021-05-24
#> F01_a / 2020-10-01         NA         NA         NA
#> F01_a / 2021-04-01          0          0         NA
#> P01 / 2020-10-01           NA         NA         NA
#> P01 / 2021-04-01            1          0          1
#> P02 / 2020-10-01           NA         NA         NA
#> P02 / 2021-04-01            1          1          1
#> P03 / 2020-10-01           NA         NA         NA
#> P03 / 2021-04-01            0          1          1
#> P04 / 2020-10-01           NA         NA         NA
#> P04 / 2021-04-01            1          1          1
#> P05 / 2020-10-01           NA         NA         NA
#> P05 / 2021-04-01            0          0          0
#> P06 / 2020-10-01           NA         NA         NA
#> P06 / 2021-04-01            0          0          0

# each place in one round of the survey, named by a column. A bundle names each
# deployment's round in its event name (this one leaves it empty), joined by deployment:
dep <- attr(x, "deployments")
x$event_name <- dep$event_name[match(x$visit, dep$deployment_id)]
x$round <- ifelse(x$start < as.POSIXct("2021-03-03", tz = "UTC"), "first", "second")
rounds <- pk_history_units(x, by = "round")
unique(rounds$site)
#> [1] "P01 / first"    "P01 / second"   "P02 / first"    "P03 / first"   
#> [5] "P04 / second"   "P05 / second"   "P06 / second"   "F01_a / second"
```
