# Task: Detection records in, detection histories out: the core pipeline (#2)

Each dataset here reaches its detection histories by its own path: `wi_bundle_read.R`,
`wi_checks.R` and `wi_course_tables.R` for Wildlife Insights bundles, then the course's
chapter 12 through `course_run.R`; `fdis_passes.R` for electrofishing; separate readers in
`goby_occupancy.R` and `pike_occupancy.R` for eDNA. The first-user repo's issue 43 replaces
the course step with our own, and the rename issue puts that pipeline in the new `peek`
package.

## Context

peek#2 asks for one checked table of detection records and, from it, independent events,
effort and detection histories, for cameras, electrofishing and eDNA. As written it holds
five deliverables: the table, readers for four kinds of source, about 30 data checks, the
pipeline after the read, and a comparison on four datasets. The sources in the first-user repo are
about 2,000 lines. CLAUDE.md ("Size a plan to one reviewable pull request") names this
issue as the next one to split, so the split is the plan.

This pull request builds the part every reader will write into: the table's columns and
the four functions after the read, tested on simulated records and ending in
`pk_fit_occupancy()`. Each reader becomes its own issue, with its comparison against the
current tables.

## Decided at the gate

All four by the owner, 2026-11-16, each the recommended option of a question asked in plan mode.

1. **Split: table and pipeline first.** #2 keeps the columns and everything after the read.
   Each reader is its own issue with its comparison. The four other history shapes land
   with their models (#11 to #14).
2. **One row per survey unit and taxon.** Columns: `survey`, `site`, `visit`, `replicate`,
   `start`, `end`, `effort`, `effort_unit`, `time`, `taxon`, `detected` (1, 0 or NA),
   `count`. A unit where nothing was recorded keeps one row with no taxon. Phase 1 maps
   five sources onto it on paper before code; a column that fails goes back to the owner
   as one question while the other phases continue.
3. **knowledge publishes passes.** Measured: knowledge sums catch and effort over passes
   per site visit (`scripts/0230-fdis-load.R:155-165`, `R/fiss_visits.R:63`), and builds
   per-pass tables before it sums. An issue in knowledge (public; draft shown first) asks
   it to publish them; peek reads those files. The electrofishing reader waits on it.
4. **bag fetches names, peek joins a file.** peek keeps each name as the source wrote it,
   cleaned only by rules that need no lookup. The lookup is an issue in bag (draft shown first).

Carried from the issue body, already settled: names `pk_<family>_<detail>`; the schema
lives in crate; argument checks use chk; histories are the plain arrays the fits take.

The issue has no comments (read 2026-11-16).

## What this pull request builds

Four exports, one file and one test file each:

| function | takes | returns |
|---|---|---|
| `pk_records_check(x)` | a data frame | the table, typed, or one error listing every violation |
| `pk_events_group(x, window)` | checked records | records with an `event` id: detections of one taxon at one site closer than `window` are one event |
| `pk_effort_tally(x, by)` | checked records | a tidy table of effort per site and period (`"visit"`, `"day"`, `"week"`), in UTC |
| `pk_history_build(x, taxon, visit)` | checked records | the sites x visits matrix of 0, 1 and `NA` that `pk_fit_occupancy()` takes |

The columns are written once, in `R/records-columns.R` (name, type, required, meaning);
the check, the docs, the research file and the article read them. They move to crate in
their own issue (below), which is when `crate` joins `Imports`.

Rules carried from the first-user repo, each with a test shown red:
- events sort by site, taxon and time and take the gap since the previous detection
  (`course_run.R` header: sorting by deployment only merged 5,027 events into 852);
- day and week labels for effort and for detections both use UTC (the same header: 258
  detections lost on a Vancouver machine);
- a unit with no record is `NA` in a history, never 0 (`fdis_passes.R`, pass status);
- a handover that shares only a date is not an overlap (`wi_checks.R`, `effort_overlap`).

## Phase 1: Fix the columns on paper
- [x] Write `research/records.md`: the columns, what a row is, and one mapping table per
      source (Wildlife Insights bundle, electrofishing passes, goby eDNA, pike eDNA, weir
      video counts), each source column to its table column, read from the first-user repo's scripts
- [x] List what each source cannot express in the columns; none means the columns stand,
      any means one question to the owner (decision 2)
- [x] Add the file to `research/README.md`; mark questions 1 and 2 settled in
      `research/boundary.md`

## Phase 2: The table and its check
- [x] Tests first: `tests/testthat/test-pk_records_check.R` (each violation alone, all
      listed in one error, zero rows, a unit whose rows disagree on `start`, `end` or effort)
- [x] `R/records-columns.R` and `R/pk_records_check.R`
- [x] Test helper `tests/testthat/helper-records.R`: a history from `pk_sim_occupancy()`
      written out as records, so the pipeline has a known answer
- [x] `data-raw/records_example.R` writes a small simulated table to `inst/extdata/` for
      the examples

## Phase 3: Events
- [x] Tests first: `test-pk_events_group.R` (the sort, the gap, a window of zero, rows
      with no `time`, one detection)
- [x] `R/pk_events_group.R`, with a runnable example

## Phase 4: Effort
- [x] Tests first: `test-pk_effort_tally.R` (UTC labels across a Sunday midnight, a
      handover, a unit spanning two weeks, a zero-effort unit)
- [x] `R/pk_effort_tally.R`, with a runnable example

## Phase 5: The occupancy history
- [x] Tests first: `test-pk_history_build.R`: the round trip (simulated history to records
      to history is `identical()`), no effort is `NA`, row order, a taxon never recorded,
      visits by replicate and by a length in days
- [x] `R/pk_history_build.R`; its result goes straight into `pk_fit_occupancy()` in a test
      and in the example

## Phase 6: Guards shown red, docs, article
- [x] One row per new guard in `data-raw/recovery_mutate.R`; run it and read the list of
      tests no row turned red
- [x] `vignettes/records.Rmd`: a simulated survey from records to a fitted history, every
      number held by a `stopifnot()`; add it to `_pkgdown.yml`; `pkgdown::check_pkgdown()`
- [x] `NEWS.md`; CLAUDE.md "Names and families" (which names now exist)
- [x] `Rscript data-raw/bayesian_alignment_check.R`, correcting any `file:line` that moved
- [x] Re-run `data-raw/recovery_run.R occupancy`: each new file under `R/` is listed in
      `recovery_sources_none` (`R/recovery.R`, an occupancy source), so the digest moved
      (plan review, finding 3)
- [x] `research/recovery.md`: a reason for each new test the mutation run leaves on its
      "no row turned red" list (plan review, finding 11)

## Phase 7: The split, written down
- [x] File the five peek issues below, each with `## Decisions` and `## Plan`, attached to
      `track:detection`
- [x] Edit #11 to #14: each model's history shape is built in its own issue, as a `shape`
      of `pk_history_build()`
- [x] Edit #2's body to this scope; edit #5 and #4 where they point at #2's table. Deferred
      by name (plan review, finding 10): the Camtrap DP and Darwin Core mapping to #5; split
      image files, day-length windows and season units to the Wildlife Insights reader
- [x] `git fetch origin && git merge origin/main`, re-run what the issue body lists, then
      `/code-check branch`, `/planning-archive`, `/gh-pr-push`

## The issues this files (peek, private)

1. **Read Wildlife Insights bundles into detection records, with their checks.** From
   `wi_bundle_read.R`, `wi_checks.R`, the fixes file and the unit rules in
   `wi_course_tables.R`. No network: the country and protected-area lookups stay out.
   Compared on Volcán Barva and SIMDeer BC; the bundles are not on the M1 Max.
2. **Read electrofishing passes into detection records.** Waits on knowledge's per-pass
   tables. Carries the per-species unknown (`fdis_detect`). Compared on Elk River.
   `fdis_catch_per_length` (no family) is decided at its gate.
3. **Read eDNA PCR replicates into detection records** (goby, pike). Pairs with #11.
4. **Read the fish camera sets into detection records** (weir video counts, baited video,
   underwater camera trap). Compared against the current tables.
5. **Register the detection-record schema in crate and read to it.** crate is 0.16.0 here
   and 0.17.0 on `main`; the upgrade is approved at that issue's gate.

## Owed at the end (reported, done after merge)

- [x] Drafts shown to the owner, not filed: knowledge (publish per-pass tables), bag
      (species-name lookup), crate (the schema). All three repos are public.
- [ ] The comparison against the current tables, which the issue asks for, happens in the
      reader issues; this pull request compares nothing on survey data.

## Validation

- [x] Tests pass
- [x] `/code-check` clean (each commit, or once over the branch with `/code-check branch`)
- [x] PWF checkboxes match landed work
- [x] `/planning-archive` on completion

- `devtools::test()`: the round trip in Phase 5 is the history's known answer; events and
  effort are held by answers worked by hand (plan review, finding 8).
- Each guard restored to its defect and seen red (`data-raw/recovery_mutate.R`).
- `lintr::lint_package()`, `devtools::document()`, `pkgdown::check_pkgdown()`,
  `devtools::check()`; the article renders with the branch installed.
- `tests/testthat/test-names.R` holds the four exports to the scheme.
- Corrected after review: new files under `R/` are listed in `R/recovery.R`, so the
  recovery digest moves and the logged run is repeated; `test-recovery-bundle.R` is green
  again only after Phase 6. The review is `planning/active/review-plan.md`.

## Noticed on the way

The newest `pages-build-deployment` run on `gh-pages` (43939845191) failed with a 500 from
GitHub when creating the deployment, after #18's merge. The pkgdown build itself passed.
Not touched: a re-run is the owner's call.

## How it ended (2026-11-16)

- `origin/main` had not moved when the branch was reviewed and when the pull request was
  opened (fetched at 22:20 UTC and again before the push), so there was nothing to merge.
- `/code-check branch`: four rounds, closed by enumeration (`review-close.md`).
- Tests at `4d80da9`: 966 expectations, 0 failed, 0 skipped. Mutation table: 181 of 181.
