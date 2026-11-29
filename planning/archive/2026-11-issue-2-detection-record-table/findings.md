# Findings — Detection records in, detection histories out: the core pipeline (#2)

## Issue context

**If we do it:** any survey (camera bundles, electrofishing passes, eDNA samples) becomes one checked table of detections, events, effort and histories, built by tested functions. **If we never do:** each report repeats its own version and runs the course's code.

## Problem

Each dataset here reaches its detection histories by its own path: `wi_bundle_read.R`, `wi_checks.R` and `wi_course_tables.R` for Wildlife Insights bundles, then the course's chapter 12 through `course_run.R`; `fdis_passes.R` for electrofishing; separate readers in `goby_occupancy.R` and `pike_occupancy.R` for eDNA. The first-user repo's issue 43 replaces the course step with our own, and the rename issue puts that pipeline in the new `peek` package.

## Proposed Solution

- **One detection-record table** (site, visit, replicate, time, taxon, detected, effort), mapped to Camtrap DP and to Darwin Core with its DNA-derived data extension, so reading from a platform or publishing to one is a mapping rather than a new model (NewGraphEnvironment/peek#5). Check `crate`'s schemas first.
- **Readers and checks**, carried over from `wi_bundle_read.R` and `wi_checks.R` (split image files included), `fdis_passes.R` and the eDNA readers.
- **Independent events** with a stated window, **effort** by day and week, and **detection histories** by any visit definition.
- **Checked against the current tables** on Volcán Barva, SIMDeer BC, Elk River FDIS and the fish camera sets. Every difference is explained.
- Tests carry each guard shown red with its defect restored.

Filed in the first-user repo as the first-user repo's issue 44; transferred here in #1.

## Settled in #7 (2026-11-15)

- **Names:** `pk_<family>_<detail>`. This issue's families are `records` (read and check), `events`, `effort` and `history`; a test fails on an export off the scheme (CLAUDE.md, "Names and families").
- **The schema lives in crate** (owner, 2026-11-15). This issue fixes the columns and registers them there; peek reads to that shape with crate's functions, and `crate` joins `Imports` with the first function that does. crate is public, so the issue filed there names nothing private and is shown to the owner first.
- **Readers, events, effort and histories are our own**, carried over from the first-user repo's scripts. camtrapdp is the one reading package taken, if #5 has peek read Camtrap DP. camtraptor and camtrapR build the same tables for cameras only and are the references to read (`research/dependencies.md`).
- **Argument checks use chk.**

## Settled in #3 (2026-11-15)

- **Detection histories are plain arrays, the ones the fits take.** #3 built the first fit on simulated data, so this issue shapes histories to it: a sites x visits matrix of 0, 1 and `NA` for occupancy (`pk_fit_occupancy()`); a sites x samples x replicates array for multi-scale occupancy (#11); sites x passes counts for removal (#12); detection times in radians for activity overlap (#13); a species x units incidence matrix for richness (#14). `pk_history_build()` returns these. #3 fixed no column of the detection-record table.
- **Visit covariates** reach a fit as a named list of matrices shaped like the history, and site covariates as a data frame with one row per site, in the history's row order.

### To decide at this issue's plan gate

1. **Does peek read the FDIS export itself, or take knowledge's site visits?** knowledge already reads the export and the Fish Data Submission workbooks into visits with catch, presence, absence and effort. It turns on whether its tables keep catch per pass (`research/boundary.md`).
2. **Where do species names and taxonomy go?** the first-user repo looks them up over the network, which is a fetch and so not peek's.

Was waiting on #7; its decisions are above and land with its pull request.

Relates to the first-user repo's issue 43, NewGraphEnvironment/peek#5, NewGraphEnvironment/peek#4, the first-user repo's issue 48

## Run beside other issues

Started 2026-11-16 on the M1 Max, in the worktree `../peek-2`, beside #19 (the M4 Max), #22 (the M4 Max), #23 (the M1 Max): one session and one worktree each, all cut from `main` after #18 merged. The pull requests share `data-raw/recovery_mutate.R`, `research/recovery.md`, `research/bayesian_alignment.md`, `_pkgdown.yml`, `DESCRIPTION` and `NEWS.md`, so before this issue's pull request is opened:

- `git fetch origin && git merge origin/main` (a merge, not a rebase), keeping both sides' rows in the shared files.
- If `main` changed a file listed in `recovery_sources` (`R/recovery.R`), re-run `data-raw/recovery_run.R` and the mutation table `data-raw/recovery_mutate.R` after the merge (the table took 48 minutes on 2026-11-16).
- If this branch or the merge changed any file under `R/`, re-run `Rscript data-raw/bayesian_alignment_check.R` and correct the `file:line` of each row of `research/bayesian_alignment.md` whose line moved. The check reads the two books' PDFs from Zotero's storage and needs `pdftotext`; both machines have them.
- `/gh-pr-merge` is run for one pull request at a time, each after the one before has settled on `main`.


## Plan-mode exploration (2026-11-16, peek at `603aeb5`, the first-user repo at `9f3efd3`)

### knowledge does not keep catch per pass (question 1)

Read from knowledge's `origin/main` (0.4.42; 0.4.40 installed here) by an Explore agent;
the quoted lines are its report, not yet re-read by me.

- `scripts/0230-fdis-load.R:7-9`: the grain is the site visit, and "Catch and effort sum
  over passes". The per-pass frame `passes` exists at line 141 and is rolled up at 155-165
  (`n_pass = n()`, `fishing_time_s = sum()`, `area_m2 = sum()`); catch is summed by
  `site_visit, species_code` near 245-250.
- `knw_fiss_visits()` (`R/fiss_visits.R:63`) sums `ef_seconds` over passes; the raw step-2
  CSVs carry `haul_pass`.
- `knw_fdis_species()` returns one row per visit and species.
- So a removal estimate cannot be fed from knowledge's tables as published. Its load
  script holds the per-pass tables before the sum: decision 3 asks it to publish them.

### crate (the schema's home)

Read from crate's `origin/main` (0.17.0; 0.16.0 installed here), same agent.

- A schema is a YAML file under `inst/extdata/schemas/<source>/`, registered by a row in
  `inst/extdata/crate_registry.csv`; `kind: schema_only` declares a shape the caller fills.
- `crt_schema_conform(df, source, file_name)` checks required columns, coerces types and
  returns a tibble; it errors on a missing required column. A value that does not fit its
  type becomes `NA` silently (crate's open issue 41), so peek's own check stays.
- Column types: `integer`, `double`, `string`, `logical`, `datetime`. `values` and `range`
  are declared, never enforced.
- No detection, Camtrap DP deployment or Darwin Core schema exists or is planned in an
  open issue. The nearest is the photo pair added in 0.17.0.
- crate's Imports: chk, cli, digest, dplyr, fs, jsonlite, readr, tibble, tidyr, yaml.

### Where the events, effort and histories come from today

- `wi_course_tables.R` does not build them: it writes the four tables the course's
  chapter 12 reads, and `fish-detection/scripts/course_run.R` runs the chapter's code on
  them. So the three functions after the read are written from the method, not ported.
- `course_run.R`'s header records two defects in the chapter's code, both carried as
  tests: the independence step sorted by deployment only (Los Amigos: 852 events against
  5,027 sorted by deployment, species and time), and week labels taken in the machine's
  time zone for detections but UTC for effort (258 of 4,939 detections on a Vancouver machine).
- `wi_bundle_read.R` (329 lines) and `wi_checks.R` (443) hold the reader and about 30
  checks; the split-image-file handling is in the reader (`wi_images_files()`,
  `wi_images_header()`, `wi_images_read()`), not in the checks.
- Network calls that stay out of peek: `wi_public_counts()` (`wi_bundle_read.R`),
  `wi_country_get()` and `wi_wdpa_get()` (`wi_checks.R`).

### Data on this machine (the M1 Max)

- `the first-user repo/courses/2026-camera-trap/data/` is absent: no Wildlife Insights bundle
  (Volcán Barva, SIMDeer BC) is here. It is gitignored.
- `the first-user repo/fish-detection/data/raw/` is present (218 MB with `data/fdis/`): the FDIS
  export, knowledge's v2 tables, goby, pike, the weir counts and the two baited-video
  archives. `data/wi/` (the converted fish camera tables) is absent.
- This is why decision 1 keeps survey data out of this pull request.

### Stale first-party installs (`check_pkg_stale.sh`)

crate 0.16.0 against 0.17.0 on `main` (from the agent's read; crate was not in the
script's printed tail), knowledge 0.4.40 -> 0.4.42, gq 0.22.0 -> 0.24.0, link 0.78.1 ->
0.83.0. None is used by this pull request. crate's upgrade goes to the crate issue's gate.

### Sizing

Sources in the first-user repo that feed #2 as written: `wi_bundle_read.R` 329, `wi_checks.R` 443,
`wi_course_tables.R` 197, `fdis_passes.R` 227, `fdis_functions.R` 84, the three
`*_to_wi.R` 472, `occupancy_by_days.R` 156, plus the reader parts of `goby_occupancy.R`
and `pike_occupancy.R`: about 2,000 lines before tests.

## Errors Encountered

| Error | Resolution |
|-------|------------|

## Phase 1: the columns stand (2026-11-16)

Five sources mapped on paper in `research/records.md`; none needs a column the table lacks,
so no question went back to the owner. What the mapping did settle beyond the gate's wording:

- A camera unit has one row per detection instant, so "one row per survey unit and taxon"
  holds for sources with no instants and is one row per unit, taxon and `time` for cameras.
- `start` and `end` may be `NA`: the goby sheet holds no dates.
- A taxon a unit could not assess needs an explicit `NA` row from the reader (pike: species
  not assayed at a station and date; electrofishing: a blocking code). The table cannot infer it.
- One effort measure per unit; a second rides as an extra column, which passes through.

A correction to the approved plan: its Verification said no file in a model's
`recovery_sources` changes. A new file under `R/` must be listed in `recovery_sources_none`
in `R/recovery.R`, which is itself one of occupancy's sources, so the digest moves and
`data-raw/recovery_run.R` is re-run in Phase 6.

## Errors Encountered (continued)

| Error | Resolution |
|-------|------------|
| `x$event <- NA_integer_` on a table with no rows: "replacement has 1 row, data has 0" | `rep(NA_integer_, nrow(x))`; caught by the zero-row test |

## Phase 5: what the history settled (2026-11-16)

- A column is a label shared across sites (a visit label, a replicate label, or a period),
  never "the site's j-th visit": a positional column would slide a site's later visits left
  wherever one was not made, and a visit covariate would then sit beside the wrong visit.
- A site that was never surveyed has no row in the table, so it has no row in the history.
- Order does not depend on the table's row order: sites as text, columns by earliest start,
  then by label (as numbers where every label is one).
- `visit` takes `"visit"`, `"replicate"` or a number of days; the gate's table listed one
  definition. Periods are calendar periods from the survey's first UTC midnight, as
  the first-user repo's `occupancy_by_days.R` used one window per project.
