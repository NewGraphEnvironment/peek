# Check a table of detection records

Every survey reaches peek as one table: what each stretch of looking
found, for each taxon. `pk_records_check()` says whether a data frame is
that table. It stops with every problem it found in one message, so a
table is not fixed one problem at a time: first every column that is
missing or holds the wrong type, and once the columns are right,
everything wrong with the rows. The steps after it
([`pk_events_group()`](https://newgraphenvironment.github.io/peek/reference/pk_events_group.md),
[`pk_effort_tally()`](https://newgraphenvironment.github.io/peek/reference/pk_effort_tally.md),
[`pk_history_build()`](https://newgraphenvironment.github.io/peek/reference/pk_history_build.md))
run it first, so they never work on a table that would mislead them.

## Usage

``` r
pk_records_check(x)
```

## Arguments

- x:

  A data frame of detection records.

## Value

`x` as a plain data frame: the table's columns first, in order, then any
others; `detected` as an integer. It stops if `x` is not a
detection-record table.

## What a row is

A *survey unit* is one stretch of looking: a camera deployment, an
electrofishing pass, a PCR replicate. It is named by `survey`, `site`,
`visit` and `replicate`, and every row of a unit carries the same
`start`, `end`, `effort` and `effort_unit`.

A row says what one unit found for one taxon. Where the source records
the instant of a detection, the row carries it in `time`, and a unit
then has one row per detection. A unit that recorded nothing keeps one
row with no taxon, so a place that was surveyed and came up empty is
still in the table.

That gives three states, which a detection history keeps apart:

- **Not surveyed:** the unit has no row.

- **Surveyed, not detected:** the unit has rows and none for the taxon,
  or a row for it with `detected` 0.

- **Surveyed, unknown:** a row for the taxon with `detected` `NA`, or no
  row for it in a unit whose no-taxon row is `NA`.

## The columns

Every column must be present. Columns beyond these are kept and passed
through.

|  |  |  |  |
|----|----|----|----|
| **column** | **holds** | **may be missing** | **meaning** |
| `survey` | text | no | The dataset the unit belongs to. |
| `site` | text | no | The place whose state is asked about. |
| `visit` | text | no | One occasion at the site: a deployment, a site visit, a water sample. |
| `replicate` | text | yes | A repeat within the visit: a pass, a PCR replicate, an hour. |
| `start` | a time (`POSIXct`, time zone UTC) | yes | When the unit began, in UTC. |
| `end` | a time (`POSIXct`, time zone UTC) | yes | When the unit ended, in UTC. |
| `effort` | a number | yes | How much looking the unit holds, in `effort_unit`. |
| `effort_unit` | text | yes | The unit of `effort`: `day`, `s`, `hour`. |
| `time` | a time (`POSIXct`, time zone UTC) | yes | The instant of the detection, in UTC, where the source has one. |
| `taxon` | text | yes | The name as the source wrote it. `NA` on a unit's no-taxon row. |
| `detected` | 0, 1 or `NA` | yes | Whether the unit detected the taxon. |
| `count` | a number | yes | How many were recorded. |

## What is checked

- Every column is present and holds its type.

- `survey`, `site` and `visit` are never missing.

- `detected` is 0, 1 or `NA`.

- `start` and `end` are both given or both missing, and `end` is not
  before `start`.

- No `start`, `end`, `time`, `effort` or `count` is infinite.

- A `time` is on a row with `detected` 1, and falls between its unit's
  `start` and `end`.

- The rows of a unit agree on `start`, `end`, `effort` and
  `effort_unit`.

- `effort` is not negative, and has an `effort_unit` (and the reverse).

- `count` is not negative, and is not above zero on a row with
  `detected` 0.

- A unit has at most one no-taxon row, and it does not say `detected` 1.

- No unit repeats a taxon at one `time`, or says a taxon was both
  detected and not.

- Within a visit, `replicate` is given on every row or on none.

## See also

[`pk_events_group()`](https://newgraphenvironment.github.io/peek/reference/pk_events_group.md),
[`pk_effort_tally()`](https://newgraphenvironment.github.io/peek/reference/pk_effort_tally.md),
[`pk_history_build()`](https://newgraphenvironment.github.io/peek/reference/pk_history_build.md)

## Examples

``` r
x <- readRDS(system.file("extdata", "records_example.rds", package = "peek"))
head(pk_records_check(x))
#>    survey   site    visit replicate      start        end effort effort_unit
#> 1 example site01 site01-a      <NA> 2025-06-02 2025-06-30     28         day
#> 2 example site02 site02-a      <NA> 2025-06-02 2025-06-30     28         day
#> 3 example site02 site02-a      <NA> 2025-06-02 2025-06-30     28         day
#> 4 example site02 site02-a      <NA> 2025-06-02 2025-06-30     28         day
#> 5 example site02 site02-a      <NA> 2025-06-02 2025-06-30     28         day
#> 6 example site02 site02-a      <NA> 2025-06-02 2025-06-30     28         day
#>                  time               taxon detected count
#> 1                <NA>                <NA>        0    NA
#> 2 2025-06-02 00:04:53 Odocoileus hemionus        1     3
#> 3 2025-06-02 00:14:44 Odocoileus hemionus        1     3
#> 4 2025-06-19 15:42:21 Odocoileus hemionus        1     2
#> 5 2025-06-19 15:45:44 Odocoileus hemionus        1     3
#> 6 2025-06-22 07:34:46    Ursus americanus        1     3

# a detection timed after its camera was taken down
seen <- which(x$detected == 1)[1]
x$time[seen] <- x$end[seen] + 3600
try(pk_records_check(x))
#> Error in pk_records_check(x) : `x` is not a detection-record table:
#> * 1 row with a `time` outside the unit's `start` and `end`.
```
