# Findings — Backlog move 6: Estimator inputs from records (#71)

## Issue context

**If we do it:** the inputs of the two estimators with no model behind them (times of day for overlap, the species x units matrix for richness) come from the detection-record table by tested steps. **If we never do:** every user builds both by hand.

Move 6 of `planning/backlog.md`. Run `/planning-init <this issue>` after moves 7, 8 and 9, which touch the same files (`planning/backlog.md`, pass of 2026-11-26). #14's pull request, which this waited on, has merged.

When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 6, and places it nowhere in `planning/backlog.md`.

## Batch 6: estimator inputs from records

**Why here:** both ask one question at their gates (a mode of `pk_history_build()` or a function of its own in the `history` family) and both write `research/records.md`.

**Touches:** `R/` (new history functions), `tests/testthat/`, `research/records.md`, `NEWS.md`, `_pkgdown.yml`, `vignettes/overlap.Rmd`, `vignettes/richness.Rmd`

**At the gate:** the shape asked once for both; which time of day (#55); what a unit is and what an unknown cell does (#59).

| issue | title |
|---|---|
| #55 | Detection times of day from records, in local or solar time |
| #59 | The species by units matrix from records, for richness |
| #79 | Units larger than a deployment, and short first and last visits, in detection histories |

**Joined 2026-11-26 (backlog pass):** #79 asks what a unit is in `pk_history_build()` (a camera position in a season, a place in a year) and whether a short first or last visit counts, in the same family and files as #55 and #59, whose species by units matrix turns on the same question. Its gate measures both on two surveys before choosing.

## #55, the member this branch carries

**If we do it:** the times `pk_fit_overlap()` takes come from the detection-record table by one tested step, with the move from UTC to the sun's time stated. **If we never do:** every user converts instants to radians by hand, and two surveys' overlaps can differ by the clock each camera kept.

## Problem

The table's `time` is an instant in UTC, and the table holds no position (`research/records.md`). Activity is read against the sun: the same instant is a different time of day at another longitude, and sits differently against sunrise and sunset at another latitude or season. #13 builds the overlap estimator on times already in radians and leaves this step out (owner, 2026-11-22, #13's gate).

## Proposed Solution

A function of the `history` family that returns each taxon's detection times of day in radians, 0 at midnight, from the table and a table of site positions.

## To settle at this issue's gate

- **Its name**, and whether it is a mode of `pk_history_build()` or a function of its own.
- **Which time:** clock time at a stated offset, mean solar time from longitude, or time anchored to sunrise and sunset. Each is cited to the primary literature, read first.
- **Where positions come from:** a `site` table the caller passes, and its columns.
- **The oracle:** `activity::solartime()`, already in `Suggests` since #13.

## Decisions

Settled, and not re-asked here:

1. **Split from #13** (owner, 2026-11-22): #13 is the estimator; this issue is the step from records to the times it takes.
2. **Times are plain numeric vectors in radians**, 0 at midnight and up to but not including 2π, one vector per taxon, the shape `pk_fit_overlap(a, b)` takes (#13, decisions 2 and 7).
3. **`pk_records_check()` runs first**, as in every function after the read. A row with no `time` has no time of day: it is left out and counted, never guessed.
4. **Public text rules** of #13's decision 5 apply: simulated or published data only.

## Plan

- [ ] Read the primary literature on which time of day an activity analysis should use, resolve each DOI, and write what each choice does into `research/records.md`.
- [ ] Tests, red first: instants at a known longitude come back at the hour worked by hand; a time just before midnight UTC wraps; two sites at different longitudes; rows with no `time` are left out and counted; a taxon the table never names warns; a site with no position is refused.
- [ ] The function, with a runnable example on `pk_sim_overlap()`-style data written out as records.
- [ ] Oracle test against `activity::solartime()`, with the tolerance stated.
- [ ] `research/records.md`, `NEWS.md`, `_pkgdown.yml` if a new topic needs a section, and the overlap article's one sentence on where its times come from.

Relates to #13, #9, #25, #28

## Exploration (2026-12-01)

- `R/recovery.R` is part of every model's digest (`recovery_sources`), and `recovery_sources_none`
  lives in it, so listing a new file there would call for every logged run again. Readers sit in
  `records_readers` (`R/records-columns.R`), which no digest reads; `test-recovery-bundle.R`
  requires every `R/` file in one of the three lists.
- The digest parses and deparses code, so a roxygen-only edit (an `@seealso`) moves nothing.
- `research/dependencies.md` rules activity (1.3.4) out as unmaintained; it is in Suggests as an
  oracle since #13. `activity::solartime(dat, lat, lon, tz)` returns `clock` and `solar`, the
  latter "anchored to average sun rise and sun set times" ("average anchoring").
- `pk_events_group()` adds `event` (integer, `NA` on rows that are not detections), grouped by
  taxon and site with a window in minutes.
- `pk_records_wi()`'s `deployments` attribute has `site`, `longitude`, `latitude` per deployment.
- Mutation rows for steps after the read (e.g. `pk_history_build()`) are in
  `data-raw/recovery_mutate.R`; reader branches (#25, #26) ran their rows by id.

## Errors Encountered

| Error | Resolution |
|-------|------------|
