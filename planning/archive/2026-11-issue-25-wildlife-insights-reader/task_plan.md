# Task: Read Wildlife Insights bundles into detection records, with their checks (#25)

The first-user repo reads a Wildlife Insights bundle with `wi_bundle_read.R` (329 lines), checks it with `wi_checks.R` (443 lines, about 30 checks), applies hand corrections from `wi_fixes.csv`, and builds its sampling units in `wi_course_tables.R`. None of it is a tested function in peek, and its output is the four tables the course's chapter reads, not the detection-record table (#2, `research/records.md`).

A reader in the `records` family takes a bundle's directory and returns the detection-record table, with the checks that need no network. It is the first reader on #8's bar ("each reader checked against the real tables"). The bundles are on the M4 Max.

## Decided at the gate

Carried from the issue body (owner, 2026-11-16): the table is fixed (`research/records.md`). Names are kept as the source wrote them (trimmed, genus initial removed). No network. Arguments are checked with chk. Names are `pk_records_<detail>`.

Owner, 2026-11-25, at this gate (asked with the measurements in `findings.md`):

1. **A detection outside its deployment's window** (gate question 4): an end written `00:00:00` is read as a date, so the deployment runs to the end of that day. Real times are kept wherever the bundle gives them. Whatever is still outside is dropped and counted in the checks.
2. **The same taxon in one deployment at one second** (new; `pk_records_check()` refuses it): such rows become one row. Its count sums the taxon's rows within each image, then keeps the largest total across the images taken in that second.
3. **Season units and a short first or last visit** (gate questions 2 and 3) are `pk_history_build()` changes and go to one follow-up issue under `track:detection`. This PR reads each deployment as one visit, unchanged.

Mechanism, decided here (promoted class; the owner can overturn any at the review):

4. **Split image files** (gate question 1) are read as the first-user repo reads them: `images.csv`, or `images_0.csv` ... with one shared header, no gap in the numbers, and never both forms. They are read with base `utils::read.csv`, so no `readr` goes in Imports. On the M4 Max one 500,000-row SIMDeer file reads in 3.0 s with `read.csv` against 1.4 s with readr 2.2.0, about 16 s against 8 s for the 2.6 million rows.
5. **What stops the read** (gate question 5): only what would make the returned table wrong. That is:
   - a missing file, or a broken split;
   - a missing column that the mapping reads;
   - a filled value (date, number or flag) that does not parse;
   - an `is_blank` that disagrees with the rule;
   - a `class` that is neither a taxon nor a known model code;
   - a repeated `deployment_id`;
   - a deployment with no start or end;
   - a fix whose `from` is not the bundle's text.

   Plan review (2026-11-25): a label with no class that the reader has not seen is a `found` row (`read_labels_new`), not a stop. It enters the table under its own name, as Vehicle does, so the table is not wrong. Also stops: a deployment ending before it starts, and a nameless deployment whose id is another deployment's place name. A fix naming an unknown deployment stops, and so does a drop with a from or a to.

   Everything else is a row of a checks table with columns `id`, `group`, `check`, `value`, `verdict` (`pass`, `found` or `info`) and `n`. That includes the first-user repo's three `stop` verdicts (one point per place, two names on one point, deployments that overlap at a place), which become `found`.
6. **Checks left to the caller:** inside the country's outline, and inside a protected area. Both need sf and a boundary file. Spacing and close pairs use a haversine distance in base R.
7. **The name and the return value.** Corrected before the baseline: #26 merged during the gate with `pk_records_fdis()`, which returns the table itself. The gate's draft had `pk_records_read_wi()` returning a list. So the reader is `pk_records_wi(dir, survey, fixes = NULL)`. It returns the detection-record table, which passes `pk_records_check()`, with two attributes:
   - `checks`;
   - `deployments`: one row per visit, with site, coordinates, `fuzzed`, `camera_id`, `feature_type` and `event_name` (added at the plan review, so a caller can build site-years), for covariates later.

   Coordinates stay out of the table by design. The attribute follows the pattern of a simulation's truth.

   `fixes` is a data frame or a CSV path with columns `deployment_id`, `field`, `from`, `to` and `reason`, holding the bundle's own rows. Its fields are `start_date`, `end_date`, `placename`, `longitude`, `latitude`, `feature_type` and `drop`. `accept` rows are skipped and counted.
8. **Taxon:** genus and species where both are given, otherwise the label (`common_name`). Every image that is not blank is a detection, Setup_Pickup, Human and Vehicle included. Plan review: decision 2's image is keyed by its `image_id`, else its `filename`, else its own row, since the bundles leave many ids empty. A count no row gives is left out of the sum and the max, and is `NA` where no row gives one. A row with no timestamp, and an image whose deployment is not in `deployments.csv`, are dropped and counted.
9. **The example bundle is simulated** (`data-raw/wi_example.R` writes `inst/extdata/wi_example/`). The real bundles are read only in Phase 5, and nothing from them ships.
10. **The known and required columns, and the label types,** are internal constants in `R/records-wi.R`, measured from the four held bundles. The first-user repo's `wi_columns.csv` carries course references.
11. **`R/pk_records_wi.R` and `R/records-wi.R` go in `records_readers`** (`R/records-columns.R`), outside every model's digest, as #26 set up. No recovery bundle is rebuilt.

## Phase 1: Tests and the example bundle
- [x] `data-raw/wi_example.R`: a seeded, simulated bundle written to `inst/extdata/wi_example/`, with one of each case the reader handles:
  - a fuzzed deployment with no placename, and a padded placename;
  - a "U. arctos" epithet;
  - Blank, No CV Result and CV Failed, and a Setup_Pickup;
  - a burst repeat, and one image written as two rows;
  - a midnight end with a detection on the end date, and a detection on a date outside its deployment;
  - an orphan image, and an image with no timestamp;
  - a deployment with only blanks, and a deployment with no images.
- [x] `tests/testthat/helper-wi.R`: writes a bundle to a tempdir from data frames, split image files included.
- [x] `tests/testthat/test-pk_records_wi.R`: the applicable assertions of the first-user repo's `wi_bundle_read_test.R` and `wi_checks_test.R` (about 71 between them; not ported: the course-data is_blank test, the sf country and protected-area checks, and the course tables), plus a timestamp on a deployment's first and last second, one test per decision above, and empty input (a bundle with no images; an image table with only blanks). Run red.

## Phase 2: The reader
- [x] `R/records-wi.R`:
  - constants: the known and required columns per table, the model codes, the label types;
  - internal readers for the files, the split images, the text read, parse-or-stop, the trims, the genus initial, the `is_blank` rule, and the class and label checks.
- [x] The fixes:
  - read and validate them: one reason a row, known fields, and no field of one deployment changed twice;
  - apply them, with `from` checked against the bundle's text, then the drops.

## Phase 3: The checks
- [x] One table in groups: structure, coordinates, time, effort, equipment and identifications. The first-user repo's checks are ported without sf or the network, with decision 5's verdicts, and with the counts of what the mapping dropped.

## Phase 4: The mapping to the detection-record table
- [x] `R/pk_records_wi.R` maps the bundle to the table:
  - site: the trimmed placename, or the `deployment_id` where a deployment has none;
  - visit, the midnight-end rule, and effort in days;
  - time, taxon, detected, and count with the same-second merge;
  - a no-taxon row with `detected` 0 for each deployment with no detection;
  - drops counted in the checks.
- [x] The three new files go in `records_readers`.
- [x] `pk_records_check()` passes on the example bundle (the real bundles: Phase 5, by the plan review).
- [x] `research/records.md`, Wildlife Insights section: the midnight rule, the merge rule, the drops and the taxon fallback, with the measurements.

## Phase 5: Compare against the current tables (on the M4 Max)
- [x] `pk_records_check()` passes on both real bundles through the reader.
- [x] `data-raw/records_wi_compare.R`, its inputs given as environment variables, as `records_fdis_compare.R` takes them:
  - it compares the reader's output for Volcán Barva and SIMDeer BC with the tables the owner uses now;
  - it compares deployments, sites, effort days, and detections by deployment and taxon;
  - every difference is counted under a named cause, and the script ends with an error on a difference it has no cause for.
- [x] Logs go under `data-raw/logs/records_wi_compare/` as `yyyymmdd_i25_…`, with a README. `research/records.md` explains every difference, and the bar row for readers in `research/public.md` is updated for #25.

## Phase 6: Guards shown red, the article, the follow-up
- [x] Mutation rows in `data-raw/recovery_mutate.R` for the reader's guards: each stop, the midnight rule, the merge and the drops. Run by id.
- [x] `vignettes/wildlife-insights.Rmd`, "Detection Records from a Wildlife Insights Download", with a `description:`:
  - it runs on the example bundle only;
  - every number in its prose is held by a `stopifnot()`;
  - citations get rows in `research/references.csv`, and the `.bib` is written by `data-raw/vignette_bib.R`.
- [x] Roxygen with a runnable example on the example bundle, a `NEWS.md` bullet, and `pk_records_wi()` named in CLAUDE.md's lists of built functions.
- [x] File the follow-up issue (season units, and a minimum share for a part period, in `pk_history_build()`) and attach it to the `track:detection` umbrella. Filed as #79, attached to #9 after #25; it names the site-year unit too (plan review).

## Owed at the end (reported, done after merge)

None.

## Validation

- [x] Tests pass (`devtools::test()`), with the whole suite timed against CI's 90-minute limit
- [x] Per-file `lintr` diff against `origin/main`, the package installed in a scratch library; `devtools::document()`; `pkgdown::check_pkgdown()`
- [x] `data-raw/bayesian_alignment_check.R` still passes
- [x] `/code-check` clean (once over the branch with `/code-check branch`)
- [x] PWF checkboxes match landed work
- [x] `/planning-archive` on completion

How each change is proved:
- each test is shown red against the defect it names (the mutation rows);
- the real bundles pass `pk_records_check()` through the reader;
- Phase 5's log accounts for every difference from the current tables;
- the article is rendered from an install of the branch in a scratch library, and offered for a phone read.
