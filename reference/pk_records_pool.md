# Read several taxa as one species

Some surveys cannot always tell two species apart, or write them under
one another's names: bull trout and Dolly Varden in electrofishing
records, two deer in night pictures. Asked for one of the names,
[`pk_history_build()`](https://newgraphenvironment.github.io/peek/reference/pk_history_build.md)
reads a unit that detected only the other as a miss, unless the table
says the unit could not tell. `pk_records_pool()` takes the table and
gives it back with the names read as one species, under a name of its
own, so histories, catches and the species matrix all see that species.

## Usage

``` r
pk_records_pool(x, taxa, name)
```

## Arguments

- x:

  A data frame of detection records: see
  [`pk_records_check()`](https://newgraphenvironment.github.io/peek/reference/pk_records_check.md),
  which is run first.

- taxa:

  The taxa to read as one, as the table writes them: one string or more.

- name:

  What the pool is called in `taxon`. One string. It may be one of
  `taxa`, and is refused where it names another taxon of the table.

## Value

`x`, checked, with the rows of `taxa` replaced by the pool's and `count`
as a decimal number (a double). It passes
[`pk_records_check()`](https://newgraphenvironment.github.io/peek/reference/pk_records_check.md).
A table that holds none of `taxa` comes back checked and otherwise as it
was. Attributes a reader added are dropped, as
[`pk_records_check()`](https://newgraphenvironment.github.io/peek/reference/pk_records_check.md)
drops them.

## Details

Renaming the taxa in the table does not do it. Where a unit detected
both at one `time`, or with no `time` as an electrofishing pass does,
the table then says one thing twice and
[`pk_records_check()`](https://newgraphenvironment.github.io/peek/reference/pk_records_check.md)
refuses it.

## What a unit says of the pool

What its names say together, each read as
[`pk_history_build()`](https://newgraphenvironment.github.io/peek/reference/pk_history_build.md)
reads it: detected where any name was detected; otherwise unknown where
any name is unknown; otherwise not detected. So the pool's history is
the names' own histories put together, cell by cell, whatever a visit
is.

Each survey in the table is read by the names it holds. A name in no row
of the table is left out with a warning, since it may be misspelt. One
that only another survey of the table holds is left out where it is not
held, without one.

## The rows that come back

The pool's rows take the place of the names' own, so each detection is
in the table once; keep the table you started with for the separate
species. A unit with no row for any of the names is left as it is. In
any other:

- Where a name was detected, there is one row for each `time` one was
  detected at. Two names at one time are one row, with their counts
  added, or no `count` where one of them has none.

- Where none was, there is one row, with `detected` `NA` or 0. The
  `count` of a row of 0 is 0 where every row it stands for has 0; any
  other is `NA`.

- Where every detection has a `time` and a row of one of the names says
  unknown, one unknown row is kept beside the detections: a camera that
  saw one species in its first week and cannot say of the other does not
  know what it missed in its second.

A pooled row sits where the first row it stands for was. Columns beyond
the table's own, such as a pass's `KEY`, are kept where the rows made
into one agree and are `NA` where they differ; a column that is a list
or a matrix is `NA` on such a row.

## What it cannot know

- A joint code, such as `BT/DV` for a char that is either, is a name of
  its own. Leave it out of `taxa` and a unit that detected only it is
  not a detection of the pool: it is unknown where the table says the
  code hides the others, as
  [`pk_records_fdis()`](https://newgraphenvironment.github.io/peek/reference/pk_records_fdis.md)
  writes it, and a miss where it does not. What was counted under a code
  left out is not in the count.

- Where one name was counted and another is unknown, the count is the
  least that was caught.

- Counts at one `time` are added, so one animal given two names in the
  same second is counted twice.

- Pool before
  [`pk_events_group()`](https://newgraphenvironment.github.io/peek/reference/pk_events_group.md),
  which numbers the events of each taxon apart; a table with its column
  `event` is refused. One animal given two names is then one event, not
  two, which can move the times of day
  [`pk_history_times()`](https://newgraphenvironment.github.io/peek/reference/pk_history_times.md)
  gives for every species a little, since it takes the survey's average
  sunrise and sunset over all the events.

## See also

[`pk_history_build()`](https://newgraphenvironment.github.io/peek/reference/pk_history_build.md),
[`pk_history_matrix()`](https://newgraphenvironment.github.io/peek/reference/pk_history_matrix.md),
[`pk_records_fdis()`](https://newgraphenvironment.github.io/peek/reference/pk_records_fdis.md),
[`pk_records_check()`](https://newgraphenvironment.github.io/peek/reference/pk_records_check.md)

## Examples

``` r
# two electrofishing passes at each of two sites: bull trout (BT) and Dolly Varden (DV),
# written for one another
no_time <- as.POSIXct(NA, tz = "UTC")
x <- data.frame(
  survey = "creek", site = c("a", "a", "a", "b", "b"), visit = "2024-08",
  replicate = c("1", "1", "2", "1", "2"), start = no_time, end = no_time, effort = 600,
  effort_unit = "s", time = no_time, taxon = c("DV", "BT", "BT", "DV", NA),
  detected = c(1L, 1L, 1L, 1L, 0L), count = c(2, 1, 1, 3, NA)
)
# bull trout alone: the first pass at site b reads as a miss
pk_history_build(x, "BT", visit = "replicate")
#>             1 2
#> a / 2024-08 1 1
#> b / 2024-08 0 0

char <- pk_records_pool(x, taxa = c("BT", "DV"), name = "char")
char[c("site", "replicate", "taxon", "detected", "count")]
#>   site replicate taxon detected count
#> 1    a         1  char        1     3
#> 2    a         2  char        1     1
#> 3    b         1  char        1     3
#> 4    b         2  <NA>        0    NA
pk_history_build(char, "char", visit = "replicate")
#>             1 2
#> a / 2024-08 1 1
#> b / 2024-08 1 0

# the catch on each pass, as a removal fit takes it
pk_history_build(char, "char", visit = "replicate", count = TRUE)
#>             1 2
#> a / 2024-08 3 1
#> b / 2024-08 3 0
```
