# Tally survey effort

How much looking was done, where and when. A species not detected means
little without it: a site watched for two days and a site watched for
sixty are different kinds of zero. `pk_effort_tally()` reads effort off
the survey units in a table of detection records, however many detection
rows each unit holds.

## Usage

``` r
pk_effort_tally(x, by = "visit")
```

## Arguments

- x:

  A data frame of detection records: see
  [`pk_records_check()`](https://newgraphenvironment.github.io/peek/reference/pk_records_check.md),
  which is run first.

- by:

  `"visit"` for one row per survey unit, `"day"` or `"week"` for one row
  per site and period. Default `"visit"`.

## Value

A data frame. For `by = "visit"`: `survey`, `site`, `visit`,
`replicate`, `start`, `end`, `effort`, `effort_unit` and `days` (from
`start` to `end`, `NA` where a unit has no dates), one row per survey
unit. For `"day"` or `"week"`: `survey`, `site`, `period` (a `Date`: the
day, or the week's Monday), `units` (how many units were out) and
`days`.

## Details

With `by = "visit"` it returns one row per survey unit, with the effort
the source gave it. With `by = "day"` or `"week"` it returns one row per
site and period that had a unit out, counted from each unit's `start`
and `end`:

- Days and weeks begin at midnight on the cameras' clock where the
  table's column `utc_offset` gives its hours ahead of UTC, and at
  midnight UTC in a table with no such column, as in
  [`pk_history_build()`](https://newgraphenvironment.github.io/peek/reference/pk_history_build.md)
  (see "Whose days" there). So a detection and the effort around it fall
  in the same period on every machine.

- A week runs from Monday to Sunday, and is named by its Monday.

- `days` is the time units were out within the period, in days, so a
  camera set at 16:00 adds a third of a day to its first date. Two units
  out together add up; two that hand over at one instant count that
  instant once.

- A unit that began and ended at one instant, such as an electrofishing
  pass that was dated and not timed, is counted in `units` for its date
  and adds nothing to `days`. Its effort is in the `effort` column,
  which `by = "visit"` returns.

- A period with no unit out has no row: it was not surveyed.

## See also

[`pk_records_check()`](https://newgraphenvironment.github.io/peek/reference/pk_records_check.md),
[`pk_events_group()`](https://newgraphenvironment.github.io/peek/reference/pk_events_group.md),
[`pk_history_build()`](https://newgraphenvironment.github.io/peek/reference/pk_history_build.md)

## Examples

``` r
x <- readRDS(system.file("extdata", "records_example.rds", package = "peek"))

# one row per camera deployment
head(pk_effort_tally(x))
#>    survey   site    visit replicate      start        end effort effort_unit
#> 1 example site01 site01-a      <NA> 2025-06-02 2025-06-30     28         day
#> 2 example site02 site02-a      <NA> 2025-06-02 2025-06-30     28         day
#> 3 example site03 site03-a      <NA> 2025-06-02 2025-06-30     28         day
#> 4 example site04 site04-a      <NA> 2025-06-02 2025-06-16     14         day
#> 5 example site04 site04-b      <NA> 2025-06-16 2025-06-30     14         day
#> 6 example site05 site05-a      <NA> 2025-06-02 2025-06-30     28         day
#>   days
#> 1   28
#> 2   28
#> 3   28
#> 4   14
#> 5   14
#> 6   28

# camera days per site and week
head(pk_effort_tally(x, by = "week"))
#>    survey   site     period units days
#> 1 example site01 2025-06-02     1    7
#> 2 example site01 2025-06-09     1    7
#> 3 example site01 2025-06-16     1    7
#> 4 example site01 2025-06-23     1    7
#> 5 example site02 2025-06-02     1    7
#> 6 example site02 2025-06-09     1    7

# the survey's effort, in camera days
sum(pk_effort_tally(x, by = "day")$days)
#> [1] 336
```
