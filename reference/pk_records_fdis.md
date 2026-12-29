# Read electrofishing passes into detection records

Reads the per-pass electrofishing tables the knowledge package writes
from the provincial FDIS export, and returns the detection-record table:
one survey unit per pass, a replicate of its site visit. knowledge
parses the export once and keeps the passes of the visits it keeps; peek
reads what it wrote, so the rules for which code counts as which species
stay in one place.

## Usage

``` r
pk_records_fdis(passes, pass_catch, sites, codes, survey, taxa = NULL)
```

## Arguments

- passes:

  Path to knowledge's `fdis_passes.csv`: one row per pass of a kept site
  visit.

- pass_catch:

  Path to knowledge's `fdis_pass_catch.csv`: one row per pass and
  species code caught.

- sites:

  Path to knowledge's `fdis_sites.csv`: one row per kept site visit,
  with its UTM point, watershed group and year.

- codes:

  Path to knowledge's species-code table, `fdis_species_codes.csv`.

- survey:

  The name of the dataset, written in `survey`. One string.

- taxa:

  The species codes to write a row for where a code hid them. `NULL`,
  the default, is every code the code table classes as a fish. Each must
  be one of those. Codes caught are written whatever `taxa` says.

## Value

A detection-record table (see
[`pk_records_check()`](https://newgraphenvironment.github.io/peek/reference/pk_records_check.md),
which it passes), with the columns above after the table's own.

## What a row is

A pass is a replicate of its site visit, numbered by method and then
haul, as knowledge numbers it (`pass_index`). The site is the visit's
UTM point, written as `zone_easting_northing`, so two visits at one
point are one site; a visit knowledge flags as having no usable point
(`flag_no_utm`) is its own site, named by its site visit. `start` and
`end` are both the pass's date, at midnight UTC, and are missing where
knowledge flags the date as junk (`flag_junk_date`). `effort` is the
fishing time, in seconds (`s`).

Each species code caught on a pass is a row with `detected` 1 and the
number caught as `count`, which is `NA` where the count was a sentinel
(caught, number unknown). A pass where only "no fish caught" was
recorded is one row with no taxon and `detected` 0. A pass with no catch
record is one row with no taxon and `detected` `NA`: it was fished, and
what it caught is not known.

## A species a code hid

Where a code caught on a pass could be a species (an unidentified fish,
cutthroat trout not given to species, a char code that could be bull
trout), that species was not assessed on that pass, and the reader
writes a row for it with `detected` `NA`. Which codes hide which species
is decided by
[`knowledge::knw_fdis_species()`](https://newgraphenvironment.github.io/knowledge/reference/knw_fdis_species.html)
from the code table given in `codes`, run on each pass as its own unit,
with no pooling of Dolly Varden into bull trout: a Dolly Varden caught
alone counts as a bull trout absence, as knowledge counts it where it
does not pool. Only a pass that caught a fish is asked, and as one whose
catch is known.

Three consequences of those rules are worth knowing before a history is
read. They hold from knowledge 0.22.0, with the code table of that
version; before it, fewer species were hidden.

- A fish nobody identified (`SP`, `AF`) hides every species: with `taxa`
  left at its default, its pass has a row for every fish code in the
  table.

- Any other code outside the chars hides only what its list in the table
  names. A whitefish not given to species (`WF`) hides mountain
  whitefish and no other whitefish, and a sculpin or a sucker not given
  to species (`CC`, `SU`) hides nothing, so the species it may have been
  reads as absent there.

- A char given as either of two species, as a hybrid or with no species
  (`BT/DV`, `DV/BT`, `DVxBT`, `SLV`) hides both bull trout and Dolly
  Varden. A bull trout caught alone counts as a Dolly Varden absence, as
  a Dolly Varden caught alone counts as a bull trout one.

Species codes are kept as the source wrote them. A names file is joined
by the caller.
[`pk_records_pool()`](https://newgraphenvironment.github.io/peek/reference/pk_records_pool.md)
reads several codes as one species, such as bull trout, Dolly Varden and
the codes that could be either. Name those codes too: a pass that caught
only a code left out is not a detection of the pool.

## The columns kept

Beyond the table's columns, each row keeps its pass's `KEY` (the
export's identifier), `method_number`, `haul_or_pass`,
`fished_length_m`, `fished_width_m`, `area_m2` and
`flag_effort_sentinel`. A visit fished by more than one method keeps all
its passes, and `method_number` says which is which: which passes form
one closed population, for a removal estimate, is the caller's choice.

## From the table to a removal fit

`pk_history_build(x, taxon, visit = "replicate", count = TRUE)` gives
each site visit's catch on each pass. It refuses a taxon with any
detection whose count is not known, so a catch of that taxon of unknown
size anywhere in the table is settled first.
[`pk_fit_removal()`](https://newgraphenvironment.github.io/peek/reference/pk_fit_removal.md)
needs a catch on every pass of every site, so the passes that form one
closed population are chosen first, by `replicate` and `method_number`,
and a visit with fewer of them than the others is left out. `replicate`
numbers a visit's passes across all its methods, and some visits give
each pass its own method number, so keeping only the first method can
leave such a visit with one pass.

## See also

[`pk_records_check()`](https://newgraphenvironment.github.io/peek/reference/pk_records_check.md),
[`pk_records_pool()`](https://newgraphenvironment.github.io/peek/reference/pk_records_pool.md),
[`pk_history_build()`](https://newgraphenvironment.github.io/peek/reference/pk_history_build.md),
[`pk_fit_removal()`](https://newgraphenvironment.github.io/peek/reference/pk_fit_removal.md)

## Examples

``` r
if (requireNamespace("knowledge", quietly = TRUE)) {
  # two passes at one site visit, written as knowledge writes its files
  dir <- tempfile("fdis")
  dir.create(dir)
  path <- function(f) file.path(dir, f)
  write <- function(x, f) utils::write.csv(x, path(f), row.names = FALSE, na = "")
  write(data.frame(
    KEY = c("1_1_1_1_1", "1_1_1_1_2"), site_visit = "1_1_1", pass_index = 1:2, n_pass = 2L,
    method_number = 1L, haul_or_pass = 1:2, date = "2010-08-01", fishing_time_s = c(600, 550),
    fished_length_m = 100, fished_width_m = 5, area_m2 = 500, flag_effort_sentinel = FALSE,
    pass_status = "fish", flag_nfc_conflict = FALSE
  ), "fdis_passes.csv")
  write(data.frame(
    KEY = c("1_1_1_1_1", "1_1_1_1_1", "1_1_1_1_2"), site_visit = "1_1_1",
    species_code = c("BT", "CT", "BT"), n_counted = c(10, 1, 4), n_measured = 0L,
    n_caught = c(10, 1, 4), flag_count_sentinel = FALSE, flag_counts_lt_measured = FALSE
  ), "fdis_pass_catch.csv")
  write(data.frame(
    site_visit = "1_1_1", watershed_group_code = "ELKR", utm_zone = 11, utm_easting = 600000,
    utm_northing = 5500000, year = 2010L, flag_no_utm = FALSE, flag_junk_date = FALSE
  ), "fdis_sites.csv")
  write(data.frame(
    code = c("BT", "CT", "WCT"), catch_class = "fish", species_group = c("char", NA, NA),
    blocks_absence_of = c(NA, "WCT", NA)
  ), "fdis_species_codes.csv")

  x <- pk_records_fdis(
    path("fdis_passes.csv"), path("fdis_pass_catch.csv"), path("fdis_sites.csv"),
    path("fdis_species_codes.csv"), survey = "example"
  )
  # cutthroat on the first pass could be westslope cutthroat, so WCT is unknown there
  x[c("site", "visit", "replicate", "taxon", "detected", "count")]

  # the catches on each pass, as a removal fit takes them
  pk_history_build(x, taxon = "BT", visit = "replicate", count = TRUE)
}
#>                            1 2
#> 11_600000_5500000 / 1_1_1 10 4
```
