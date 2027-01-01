# Read PCR results, one row per PCR, into detection records

Reads a file of environmental DNA (eDNA) results that has a row for each
PCR, and returns the detection-record table: one survey unit per PCR, a
replicate of its water sample. The columns are named by argument, so any
such file can be read, whatever it calls them. For a file with a row for
each water sample and a column for each PCR, see
[`pk_records_pcr_wide()`](https://newgraphenvironment.github.io/peek/reference/pk_records_pcr_wide.md).

## Usage

``` r
pk_records_pcr_long(
  path,
  survey,
  site,
  visit,
  replicate,
  result,
  taxon = NULL,
  species = NULL,
  date = NULL,
  na = c("", "NA"),
  sheet = NULL
)
```

## Arguments

- path:

  Path to the file: a CSV, or a workbook (`.xls` or `.xlsx`), which
  needs the readxl package.

- survey:

  The name of the dataset, written in `survey`. One string.

- site, visit, replicate:

  The names of the columns that hold the site, the water sample and the
  PCR.

- result:

  The name of the column that holds the result: 1 for a positive, 0 for
  a negative.

- taxon:

  The name of the column that holds the species. Give this or `species`.

- species:

  The name of the species, one for every row, for a file with no such
  column.

- date:

  The name of the column that holds the date the sample was taken, as
  `YYYY-MM-DD` or, in a workbook, a date cell. It is written in both
  `start` and `end`, at midnight UTC. Default `NULL`: the table has no
  dates.

- na:

  The codes that mean a value is missing, in the columns of results,
  species and dates. An empty cell is missing whatever this says.
  Default `c("", "NA")`. A site, visit or replicate called `NA` is a
  name.

- sheet:

  The name of the workbook's sheet. Needed where it has more than one.

## Value

A detection-record table (see
[`pk_records_check()`](https://newgraphenvironment.github.io/peek/reference/pk_records_check.md),
which it passes). The rows of one PCR are together; find a row by its
`site`, `visit`, `replicate` and `taxon`, not by its place.

## What a row is

`site` is the place whose state is asked about, a pond or a sampling
station; `visit` is the water sample; and `replicate` is the PCR, one of
the several run on that sample. Each is kept as the file writes it,
trimmed of surrounding spaces, so `007` stays `007`. Each PCR has a row
for every species in the file, with `detected` 1, 0, or `NA` where that
species was not run in it. `count`, `effort` and `time` are missing: a
PCR result has none.

Two columns of the table can come from one of the file's: where a
station was sampled once a day and the file has no name for the sample,
its date is both the `visit` and the `date`.

The file's other columns (habitat, water temperature, volume filtered)
are not carried. Join them to the table by `site` and `visit`, or by
`site`, `visit`, `replicate` and `taxon` where they differ by PCR. To
change a site's name, change `x$site` after the read: see the examples.

## A PCR not run, and a species not assayed

**A PCR that was run for no species has no row,** whether the file lists
it with an empty result or leaves it out. So in a file of one species,
two negatives and a PCR that was not run are a sample of two negatives.
A site left with no PCR is not in the table, and a warning names it.

**A species that was not run in a PCR another species was run in has a
row there with `detected` `NA`,** since without one the table would read
as not detected. That holds for a species not assayed in the sample at
all, and for one whose own PCR failed. So where a species has two
negatives and a third PCR that only another species has a result for,
the sample is unknown for it in a history that reads a sample's PCRs
together, and the reader warns, with the count of samples.

For that, `replicate` must name a sample's PCRs the same way for each
species. Where two species were both run in a sample and the file gives
them no label in common there (1 to 3 for one, 4 to 6 for the other),
every PCR would leave one of them unknown. The reader refuses such a
file: label each species' PCRs from the first within the sample, or,
where they were run in the same PCRs and some failed, list each failed
one with an empty result.

## What is refused

The read stops, naming the first case, on: a result that is not 0, 1 or
a code of `na`; a row with no site, visit, replicate or species; two
rows for one PCR and species, where a rerun needs a label of its own; a
date not written `YYYY-MM-DD`; a PCR with results on two dates, or on a
date and on none; two species run in a sample with no replicate label in
common; and a CSV that does not give up every one of its rows.
"Undetermined" is refused too: in qPCR it can mean a negative or a PCR
that failed, and the file's author knows which.

A row with nothing in it is left out. In a workbook each cell is read as
what it holds, so a date cell is a date whatever its display, and a
number is written in full. Two kinds of cell read as empty, so a result
in one is a PCR that was not run: an Excel error (`#N/A`), and a formula
with no value stored beside it, as in a workbook a program wrote and no
spreadsheet has opened and saved.

## Before a multi-scale fit

`pk_history_build(x, taxon, replicate = TRUE)` gives the sites by
samples by replicates array
[`pk_fit_multiscale()`](https://newgraphenvironment.github.io/peek/reference/pk_fit_multiscale.md)
takes. That model asks whether the species was at a site, and takes the
site's samples as repeat looks at one unchanging state. **A station's
dates are often not that.** Samples taken over months, or before and
after a treatment meant to remove the species, are looks at a state that
may have changed. The table keeps the structure the file has, and
whether its visits are repeats of one state is for whoever fits it to
say.

## See also

[`pk_records_pcr_wide()`](https://newgraphenvironment.github.io/peek/reference/pk_records_pcr_wide.md),
[`pk_records_check()`](https://newgraphenvironment.github.io/peek/reference/pk_records_check.md),
[`pk_history_build()`](https://newgraphenvironment.github.io/peek/reference/pk_history_build.md),
[`pk_fit_multiscale()`](https://newgraphenvironment.github.io/peek/reference/pk_fit_multiscale.md)

## Examples

``` r
# two ponds, a water sample from each on one or two days, three PCRs a sample; char was not
# assayed on the second day, and one PCR failed
file <- tempfile(fileext = ".csv")
writeLines(c(
  "pond,day,well,fish,pcr",
  "Otter,2026-06-01,A,pike,0", "Otter,2026-06-01,B,pike,1", "Otter,2026-06-01,C,pike,1",
  "Otter,2026-06-01,A,char,0", "Otter,2026-06-01,B,char,0", "Otter,2026-06-01,C,char,0",
  "Otter,2026-06-15,A,pike,0", "Otter,2026-06-15,B,pike,0", "Otter,2026-06-15,C,pike,",
  "Heron,2026-06-01,A,pike,0", "Heron,2026-06-01,B,pike,0", "Heron,2026-06-01,C,pike,0",
  "Heron,2026-06-01,A,char,1", "Heron,2026-06-01,B,char,0", "Heron,2026-06-01,C,char,1"
), file)
x <- pk_records_pcr_long(
  file, survey = "ponds", site = "pond", visit = "day", replicate = "well", result = "pcr",
  taxon = "fish", date = "day"
)
x[c("site", "visit", "replicate", "taxon", "detected")]
#>     site      visit replicate taxon detected
#> 1  Otter 2026-06-01         A  pike        0
#> 2  Otter 2026-06-01         A  char        0
#> 3  Otter 2026-06-01         B  pike        1
#> 4  Otter 2026-06-01         B  char        0
#> 5  Otter 2026-06-01         C  pike        1
#> 6  Otter 2026-06-01         C  char        0
#> 7  Otter 2026-06-15         A  pike        0
#> 8  Otter 2026-06-15         A  char       NA
#> 9  Otter 2026-06-15         B  pike        0
#> 10 Otter 2026-06-15         B  char       NA
#> 11 Heron 2026-06-01         A  pike        0
#> 12 Heron 2026-06-01         A  char        1
#> 13 Heron 2026-06-01         B  pike        0
#> 14 Heron 2026-06-01         B  char        0
#> 15 Heron 2026-06-01         C  pike        0
#> 16 Heron 2026-06-01         C  char        1

# a site's name changed after the read
x$site[x$site == "Otter"] <- "Otter Pond"

# each sample's PCRs read together: char is unknown on the day it was not assayed
pk_history_build(x, taxon = "char")
#>            2026-06-01 2026-06-15
#> Heron               1         NA
#> Otter Pond          0         NA
# and kept apart, as a multi-scale fit takes them
pk_history_build(x, taxon = "pike", replicate = TRUE)[, , ]
#> , , 1
#> 
#>            1  2
#> Heron      0 NA
#> Otter Pond 0  0
#> 
#> , , 2
#> 
#>            1  2
#> Heron      0 NA
#> Otter Pond 1  0
#> 
#> , , 3
#> 
#>            1  2
#> Heron      0 NA
#> Otter Pond 1 NA
#> 
```
