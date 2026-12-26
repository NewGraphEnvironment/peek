# Days out in each visit of a detection history

How long each site was looked at in each visit, as a matrix with the
rows and columns of the history
[`pk_history_build()`](https://newgraphenvironment.github.io/peek/reference/pk_history_build.md)
makes for the same `visit` and `from`. It is a detection covariate: a
week a camera was out for two days of detects less than a full one, and
`p = ~ log(days)` lets a fit read it for what it is, where `min_share`
leaves it out.

## Usage

``` r
pk_history_days(x, visit, from = "survey")
```

## Arguments

- x:

  A data frame of detection records from one survey: see
  [`pk_records_check()`](https://newgraphenvironment.github.io/peek/reference/pk_records_check.md),
  which is run first. Every survey unit needs a `start` and an `end`.

- visit:

  What one visit is: a whole number of days, 1 or more, as given to
  [`pk_history_build()`](https://newgraphenvironment.github.io/peek/reference/pk_history_build.md).

- from:

  Where the periods begin, `"survey"` or `"site"`, as given to
  [`pk_history_build()`](https://newgraphenvironment.github.io/peek/reference/pk_history_build.md):
  see "Where periods begin" there. Default `"survey"`.

## Value

A numeric matrix of days, with one row per site and one column per
visit, named as the history is.

## What a cell holds

The days, or part of one, that at least one of the site's units was out
in the period, so cameras out together count once. An end is counted to
the end of its second, as `min_share` counts it in
[`pk_history_build()`](https://newgraphenvironment.github.io/peek/reference/pk_history_build.md),
so a camera taken down at 23:59:59 was out all day. Divide the matrix by
`visit` for the share of the period.

- `NA` where the site had no unit out, as in the history.

- Never 0: a unit that began and ended at one instant holds the rest of
  that second, so the log of the days is finite wherever there was a
  visit.

- The days whatever the units saw. Where the history is `NA` because a
  unit cannot say of the taxon, or because `min_share` left a short
  visit out, the days are still here; a fit reads no covariate where the
  history has no visit.

[`pk_effort_tally()`](https://newgraphenvironment.github.io/peek/reference/pk_effort_tally.md)
with `by = "day"` counts something else, the time of every unit added
up, by date.

## See also

[`pk_history_build()`](https://newgraphenvironment.github.io/peek/reference/pk_history_build.md),
[`pk_fit_occupancy()`](https://newgraphenvironment.github.io/peek/reference/pk_fit_occupancy.md),
[`pk_effort_tally()`](https://newgraphenvironment.github.io/peek/reference/pk_effort_tally.md)

## Examples

``` r
# the cameras were out 14 or 28 days, so of three visits of 10 days the last is a short one
x <- readRDS(system.file("extdata", "records_example.rds", package = "peek"))
y <- pk_history_build(x, taxon = "Odocoileus hemionus", visit = 10)
days <- pk_history_days(x, visit = 10)
days
#>        2025-06-02 2025-06-12 2025-06-22
#> site01         10         10   8.000012
#> site02         10         10   8.000012
#> site03         10         10   8.000012
#> site04         10         10   8.000012
#> site05         10         10   8.000012
#> site06         10         10   8.000012
#> site07         10         10   8.000012
#> site08         10         10   8.000012
#> site09         10         10   8.000012
#> site10         10         10   8.000012
#> site11         10         10   8.000012
#> site12         10         10   8.000012

if (requireNamespace("unmarked", quietly = TRUE)) {
  fit <- pk_fit_occupancy(y, p = ~ log(days), visit = list(days = days), nsim = 0)
  fit$coefficients
}
#>   parameter        term  estimate       se     lower     upper
#> 1       psi (Intercept)  2.898599 3.086155 -3.150153  8.947351
#> 2         p (Intercept)  7.115435 7.568586 -7.718721 21.949591
#> 3         p   log(days) -3.195590 3.366192 -9.793205  3.402024

# weeks from each site's own start: here only a site's last week is short
wi <- pk_records_wi(system.file("extdata", "wi_example", package = "peek"), survey = "example")
round(pk_history_days(wi, visit = 7, from = "site"), 1)
#>       1 2 3 4 5 6 7 8 9 10 11 12  13
#> F01_a 7 7 7 7 7 7 7 7 7  7  7 NA  NA
#> P01   7 7 7 7 7 7 7 7 7  7  7  7 7.0
#> P02   7 7 7 7 7 7 7 7 7  7  7  7 4.0
#> P03   7 7 7 7 7 7 7 7 7  7  7  7 3.0
#> P04   7 7 7 7 7 7 7 7 7  7  7  7 0.3
#> P05   7 7 7 7 7 7 7 7 7  7  7  7 1.0
#> P06   7 7 7 7 7 7 7 7 7  7  7  6  NA
```
