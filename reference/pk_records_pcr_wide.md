# Read PCR results, one column per PCR, into detection records

Reads a file of environmental DNA (eDNA) results that has a row for each
water sample and a column for each PCR run on it, and returns the
detection-record table: one survey unit per PCR, a replicate of its
water sample. The columns are named by argument. For a file with a row
for each PCR, see
[`pk_records_pcr_long()`](https://newgraphenvironment.github.io/peek/reference/pk_records_pcr_long.md),
which writes the same table from the same results where that file labels
each sample's PCRs 1, 2, 3 and lists the ones with no result.

## Usage

``` r
pk_records_pcr_wide(
  path,
  survey,
  site,
  visit,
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

- site, visit:

  The names of the columns that hold the site and the water sample.

- result:

  The names of the columns that hold the results, one for each PCR, in
  order: 1 for a positive, 0 for a negative.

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
station, and `visit` is the water sample. Each is kept as the file
writes it, trimmed of surrounding spaces. `replicate` is the PCR,
numbered by its column's place in `result`: `"1"` for the first column
named, `"2"` for the second. Give the columns in the order the PCRs were
run, and the tenth stays the tenth, whatever the columns are called. A
sample of which only the last three of six were run keeps replicates 4,
5 and 6.

Each PCR has a row for every species in the file, with `detected` 1, 0,
or `NA` where that species was not run in it. `count`, `effort` and
`time` are missing: a PCR result has none. The file's other columns are
not carried: join them to the table by `site` and `visit`. To change a
site's name, change `x$site` after the read.

## A PCR not run, and a species not assayed

**A PCR that was run for no species has no row:** an empty cell among a
sample's results is no result, not a negative. A sample with no result
for any species was not taken, and is not in the table. A site left with
no PCR is not in it either, and a warning names it.

**A species that was not run in a PCR another species was run in has a
row there with `detected` `NA`,** since without one the table would read
as not detected. That holds for a species not assayed in the sample at
all, and for one whose own PCR failed. Where a sample's species had
different PCRs run, the reader warns, with the count of samples: in a
history that reads a sample's PCRs together, a species with no positive
of its own there is unknown if another was run in a PCR it was not. So
if each species was run in columns of its own, put each species' results
in the same columns first.

## What is refused

The read stops, naming the first case, on: a result that is not 0, 1 or
a code of `na` ("Undetermined" included, which in qPCR can mean a
negative or a PCR that failed); a row with no site, visit or species;
two rows for one sample and species; a date not written `YYYY-MM-DD`; a
PCR with results on two dates, or on a date and on none; and a CSV that
does not give up every one of its rows. A row with nothing in it is left
out. In a workbook each cell is read as what it holds: see
[`pk_records_pcr_long()`](https://newgraphenvironment.github.io/peek/reference/pk_records_pcr_long.md).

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

[`pk_records_pcr_long()`](https://newgraphenvironment.github.io/peek/reference/pk_records_pcr_long.md),
[`pk_records_check()`](https://newgraphenvironment.github.io/peek/reference/pk_records_check.md),
[`pk_history_build()`](https://newgraphenvironment.github.io/peek/reference/pk_history_build.md),
[`pk_fit_multiscale()`](https://newgraphenvironment.github.io/peek/reference/pk_fit_multiscale.md)

## Examples

``` r
# two ponds, one species, up to three PCRs a sample: Heron's second sample was not taken, and
# Otter's second had its first PCR fail
file <- tempfile(fileext = ".csv")
writeLines(c(
  "pond,sample,pcr1,pcr2,pcr3",
  "Otter,1,0,1,1",
  "Otter,2,NA,0,0",
  "Heron,1,0,0,0",
  "Heron,2,NA,NA,NA"
), file)
x <- pk_records_pcr_wide(
  file, survey = "ponds", site = "pond", visit = "sample", result = c("pcr1", "pcr2", "pcr3"),
  species = "goby"
)
x[c("site", "visit", "replicate", "taxon", "detected")]
#>    site visit replicate taxon detected
#> 1 Otter     1         1  goby        0
#> 2 Otter     1         2  goby        1
#> 3 Otter     1         3  goby        1
#> 4 Otter     2         2  goby        0
#> 5 Otter     2         3  goby        0
#> 6 Heron     1         1  goby        0
#> 7 Heron     1         2  goby        0
#> 8 Heron     1         3  goby        0

# the sites by samples by replicates array a multi-scale fit takes: the gap of the PCR that
# failed is closed, and the labels say which PCR each result is
h <- pk_history_build(x, taxon = "goby", replicate = TRUE)
h["Otter", , ]
#>   1 2  3
#> 1 0 1  1
#> 2 0 0 NA
attr(h, "replicates")["Otter", , ]
#>   1   2   3  
#> 1 "1" "2" "3"
#> 2 "2" "3" NA 
```
