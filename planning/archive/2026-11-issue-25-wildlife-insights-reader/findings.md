# Findings — Read Wildlife Insights bundles into detection records, with their checks (#25)

## Issue context

**If we do it:** a Wildlife Insights bundle on disk becomes checked detection records in one call, and the camera reports stop running the course's code. **If we never do:** the table and the steps after it (#2) have no camera data to work on, and each report keeps its own reader.

## Problem

The first-user repo reads a Wildlife Insights bundle with `wi_bundle_read.R` (329 lines), checks it with `wi_checks.R` (443 lines, about 30 checks), applies hand corrections from `wi_fixes.csv`, and builds its sampling units in `wi_course_tables.R`. None of it is a tested function in peek, and its output is the four tables the course's chapter reads, not the detection-record table (#2, `research/records.md`).

## Proposed Solution

A reader in the `records` family that takes a bundle's directory and returns the detection-record table, with the checks that need no network.

## Decisions

Settled at #2's gate (owner, 2026-11-16) and before:

- **The table is fixed** (`research/records.md`): a deployment is a `visit`, its place the `site`, each image that is not blank a row with its `time`, and a deployment with no such image keeps one no-taxon row. A fuzzed deployment has no place name and is its own site.
- **Names as the source wrote them.** The reader trims and removes a genus initial ("U. arctos"), and looks nothing up.
- **No network.** `wi_public_counts()`, `wi_country_get()` and `wi_wdpa_get()` stay out: fetching is bag's. The country and protected-area checks take a file from disk or are left to the caller.
- **Argument checks use chk.** Names are `pk_records_<detail>`.

To decide at this issue's gate:

1. **Split image files** (`images_0.csv`, `images_1.csv`, ...): carried as the reader has them (one header, no gap in the numbers), and whether `readr` joins `Imports` for the 2.6 million row bundle or base R is fast enough.
2. **Season units.** `wi_course_tables.R` cuts a deployment into summer and winter pieces for one dataset. Either the reader takes a rule for the unit, or `pk_history_build()` gains a way to name the rows.
3. **A short first or last visit.** `pk_history_build(visit = 7)` makes a visit of any period a camera was out for part of. Whether a minimum share of the period is an argument.
4. **A detection outside its deployment's dates.** `pk_records_check()` refuses it; the reader drops and reports, or the fixes file corrects the dates.
5. **What a failed check is.** the first-user repo's checks have four verdicts (pass, found, info, stop). In peek a failed diagnostic is a row, never an error; say which of these stop the read and which are returned as a table.

## Plan

1. Tests first, from `wi_bundle_read_test.R` and `wi_checks_test.R` (52 assertions), on a small bundle built in the test.
2. The reader: four CSVs, split image files, types, the trims, `is_blank`, the fixes file.
3. The checks, as a table returned with the records.
4. The mapping to the detection-record table, and the `NA` rows it owes.
5. Compare against the current tables on Volcán Barva and SIMDeer BC, and explain every difference. The bundles are gitignored and are not on the M1 Max; run it where they are, or fetch them again.
6. Guards shown red; an article on a published or simulated bundle only.

Relates to #2, the first-user repo's issue 43, #5


## Measured at the plan gate (2026-11-25, the M4 Max, the bundles held for the first user)

Probes run from the first-user repo's `wi_bundle_read.R` (and `wi_fixes_apply()` for SIMDeer BC) at its
`9f3efd3`; the scripts were scratch, so the numbers are recorded here.

- **Base R is fast enough.** One SIMDeer image file (500,000 rows): `read.csv(colClasses =
  "character")` 3.0 s, `readr::read_csv` 1.4 s (readr 2.2.0). The whole SIMDeer read through
  the first-user repo's readr path, checks included, took 28 s.
- **Deployment times.** Volcán Barva: 582 deployments, none starting or ending at 00:00:00.
  Las Alturas: 70 of 70 start and end at midnight. Wildlife Corridor: 56 of 56. SIMDeer BC:
  618 of 618 start at midnight, 414 end there (the rest end 23:59:59).
- **Detections outside the strict window** [start, end] (images not blank, with a timestamp,
  whose deployment exists):
  - Volcán Barva: 5,958 of 53,533. 5,953 of those fall on an active date (set-up and take-down
    shots: 5,759 are Setup_Pickup), and 139 are wild mammal rows.
  - Las Alturas: 1,940 of 44,316, 160 of them on an active date.
  - Wildlife Corridor: 3,029 of 26,191, 2,963 of them on an active date.
  - SIMDeer BC: 32,390 of 662,273. 11,961 are wild mammal rows, 2,055 of those on an active
    date. The labels most often outside are Human-Camera Trapper 13,057, Domestic Cattle 5,310,
    Human 3,344, Mule Deer 2,683, White-tailed Deer 1,286 and Setup_Pickup 1,215.
- **The same taxon at one second in one deployment** (taxon = genus and species, else the
  label), the rows after the first:
  - Volcán Barva: 8,136 of 53,533.
  - Las Alturas: 9,700 of 44,316.
  - Wildlife Corridor: 5,668 of 26,193.
  - SIMDeer BC: 53,704 of 662,273.

  Rows repeating image and taxon: 485, 8,234, 18,610 and 129,780 respectively. One image is
  often written as several rows of one taxon.
- **Rows with a class but no genus or species** (identified above species, so the label is the
  taxon): Barva 0, Las Alturas 3,710, Wildlife Corridor 1,706, SIMDeer 41,928.
- **Fuzzed deployments, all with no placename:** Barva 221 of 582, Las Alturas 58 of 70,
  Wildlife Corridor 29 of 56, SIMDeer 1 of 618.
- **Deployments with no image that is not blank:** Barva 2, Las Alturas 0, Wildlife Corridor 0,
  SIMDeer 1.

## The first reader, merged during the gate (#26)

`pk_records_fdis()` returns the records table directly. Its files are listed in
`records_readers` (`R/records-columns.R`), which keeps them outside the recovery digests. Its
comparison script, `data-raw/records_fdis_compare.R`, takes its inputs as environment
variables, counts each difference under a named cause, and ends with an error on a difference
it has no cause for. This reader follows all three, so decision 7 was renamed before the
baseline.

## Errors Encountered

| Error | Resolution |
|-------|------------|
