# Build the species by units matrix that richness is estimated from

Turns a table of detection records into the matrix
[`pk_fit_richness()`](https://newgraphenvironment.github.io/peek/reference/pk_fit_richness.md)
takes: one row per taxon and one column per unit, 1 where the unit
detected the taxon and 0 where it was surveyed and did not. A unit is a
site for as long as it was surveyed.

## Usage

``` r
pk_history_matrix(x, taxa, drop_unknown = FALSE)
```

## Arguments

- x:

  A data frame of detection records from one survey: see
  [`pk_records_check()`](https://newgraphenvironment.github.io/peek/reference/pk_records_check.md),
  which is run first.

- taxa:

  The taxa to have as rows, as the table writes them: one string or
  more. A name given twice is one row.

- drop_unknown:

  `TRUE` leaves out the sites with an unknown cell; `FALSE`, the
  default, stops where there is one. See "Cells that are not known".

## Value

An integer matrix of 0 and 1, with one row per taxon, in the order of
`taxa`, and one column per site, in the text order of the sites' names.
A site that detected none of `taxa` is a column of zeros. A table with
no rows gives no columns.

## What a unit is

Each `site` of the table is one unit, with all its visits and replicates
read together: a taxon found on any of them was found there. The
estimate takes units as independent, and repeat visits to one site are
not: a species absent from the site is missed on every one of them, so
counting each visit as a unit makes a survey look larger than it is.

To have another unit, make it the table's `site` first, with
[`pk_history_units()`](https://newgraphenvironment.github.io/peek/reference/pk_history_units.md):

- `by`, a column that names a round of the survey: a site in one round,
  such as one year.

- `cuts`, days of the year: a site in one season.

- `by = "visit"`: each visit a unit of its own, which are then not
  independent. It must be the first step, since
  [`pk_history_units()`](https://newgraphenvironment.github.io/peek/reference/pk_history_units.md)
  takes a table once: a visit within a season cannot be made a unit this
  way.

Units of several rounds or seasons at one site are repeat looks at it
too.

A site visited more often, or for longer, is a unit with more effort and
detects more. The matrix does not say which those are, and how unequal
effort moves the estimate has not been measured.

## Which taxa are rows

The table holds each taxon as its source wrote it, so nothing here can
tell a species from a genus, a code that stands for a group, or the
label of a set-up picture. List what the table names with
`unique(x$taxon)` and leave out what is not a species. A genus given
beside one of its own species may count one animal twice. Two names used
for one species count it twice too: make them one first, with
[`pk_records_pool()`](https://newgraphenvironment.github.io/peek/reference/pk_records_pool.md).

A name in no row of the table gets a row of zeros and a warning, since a
misspelt name and a species never seen look the same. It adds nothing to
the estimate.

## Cells that are not known

A cell is 1 if any of the site's survey units detected the taxon;
otherwise it is unknown if any of them cannot say (see "What a cell
holds" in
[`pk_history_build()`](https://newgraphenvironment.github.io/peek/reference/pk_history_build.md)),
and otherwise 0. The estimate has no place for an unknown cell, so a
table that gives one is refused, and the message counts the sites and
says which taxa. There are two ways on:

- Leave the taxon out of `taxa`, where few taxa are unknown.

- `drop_unknown = TRUE` leaves out every site with an unknown cell, with
  a warning that counts them. Those sites may differ from the rest: a
  site where a fish could not be identified had a fish.

## See also

[`pk_fit_richness()`](https://newgraphenvironment.github.io/peek/reference/pk_fit_richness.md),
[`pk_history_units()`](https://newgraphenvironment.github.io/peek/reference/pk_history_units.md),
[`pk_history_build()`](https://newgraphenvironment.github.io/peek/reference/pk_history_build.md)
for one taxon's history,
[`pk_records_pool()`](https://newgraphenvironment.github.io/peek/reference/pk_records_pool.md),
[`pk_records_check()`](https://newgraphenvironment.github.io/peek/reference/pk_records_check.md)

## Examples

``` r
# the example camera survey: seven places. Its labels include one that is not an animal
x <- pk_records_wi(system.file("extdata", "wi_example", package = "peek"), survey = "example")
taxa <- setdiff(unique(x$taxon), c(NA, "Setup_Pickup"))
pk_history_matrix(x, taxa)
#>                        F01_a P01 P02 P03 P04 P05 P06
#> Pecari tajacu              1   1   1   1   1   0   0
#> Dasyprocta punctata        1   1   1   1   1   0   0
#> Odocoileus virginianus     1   1   1   1   1   0   0
#> Tapirus bairdii            1   1   1   1   1   0   0
#> Puma concolor              1   1   1   1   1   0   0

# each visit a unit, which the estimate would wrongly take as independent
dim(pk_history_matrix(pk_history_units(x, by = "visit"), taxa))
#> [1] 5 8

# a simulated survey of 20 species at 40 camera stations, written out as records: a row for
# each detection, and one with no taxon for a station that detected nothing
set.seed(1)
y <- pk_sim_richness(n_species = 20, n_site = 40, p = c(rep(0.4, 5), rep(0.03, 15)))
seen <- which(y == 1, arr.ind = TRUE)
empty <- which(colSums(y) == 0)
no_time <- as.POSIXct(NA, tz = "UTC")
records <- data.frame(
  survey = "simulated", site = sprintf("station %02d", c(seen[, 2], empty)), visit = "1",
  replicate = NA_character_, start = no_time, end = no_time, effort = NA_real_,
  effort_unit = NA_character_, time = no_time,
  taxon = c(sprintf("species %02d", seen[, 1]), rep(NA, length(empty))),
  detected = rep(c(1L, 0L), c(nrow(seen), length(empty))), count = NA_real_
)
m <- pk_history_matrix(records, taxa = sort(unique(records$taxon)))
dim(m) # a species never detected is in no record, so it has no row
#> [1] 15 40

if (requireNamespace("iNEXT", quietly = TRUE) && utils::packageVersion("iNEXT") >= "3.0.0") {
  pk_fit_richness(m)$estimates
}
#>   parameter  estimate    se lower  upper
#> 1  richness 18.047000 3.577    15 33.886
#> 2  coverage  0.952446    NA    NA     NA
```
