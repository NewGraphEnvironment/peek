# Task: Backlog move 6: Estimator inputs from records (#71)

**If we do it:** the inputs of the two estimators with no model behind them (times of day for overlap, the species x units matrix for richness) come from the detection-record table by tested steps. **If we never do:** every user builds both by hand.

Members: #55 (times of day, carried here), #59 (species x units matrix) and #79 (units larger than a deployment, short first and last visits), the last two split off at the gate.

## Context

Move 6 holds #55 (times of day from records, for `pk_fit_overlap()`), #59 (the species x units
matrix, for `pk_fit_richness()`) and #79 (units larger than a deployment, and short first or
last visits, in `pk_history_build()`). The record table's `time` is a UTC instant with no
position, so today every user converts instants to radians by hand, and two surveys' overlaps
can differ by the clock each camera kept. This PR settles the shape all three take (the gate
question asked once) and builds #55. #79 and #59 follow as their own PRs.

## Decided at the gate (owner, 2026-12-01)

1. **Split:** this PR builds #55 and settles the shape for all three. #79 and #59 each get their
   own PR, #79 first, because the unit #59's matrix uses is the question #79 answers. The move
   counts as done when this PR merges. The split issues go in the move's state cell and are placed
   nowhere else (the umbrella's rule).
2. **Shape:** functions of their own in the `history` family. `pk_history_build()` is unchanged.
   This PR adds `pk_history_times()`; #59 gets `pk_history_matrix()` (written into #59's body as
   a decision, so its gate does not ask again).
3. **Which time:** the default is anchored to each day's sunrise and sunset at the site
   (`time = "sun"`, average anchoring, as `activity::solartime()`'s `solar` gives it), with
   `time = "mean_solar"` (longitude only) as the one alternative. Both work from a UTC instant and
   a position, so no time zone is needed. The literature read (Phase 1) comes first. If it points
   elsewhere, the rule is followed and the owner is told, with the option not taken.

Mechanism, decided here (promoted class; reported, not asked):

- **Own sun calculation, activity as the oracle only.** `research/dependencies.md` rules
  activity out as unmaintained, so sunrise and sunset come from the NOAA solar equations,
  written in the new file, and `activity::solartime()` (already in Suggests) is the oracle. No
  new dependency.
- **Positions come from a `sites` data frame** with columns `site`, `latitude` and `longitude`
  (decimal degrees, WGS84), one row per site. Duplicate rows that disagree are refused. A site
  with a detection and no position, or an `NA` position, is refused. The help page shows the
  table being built from `pk_records_wi()`'s `deployments` attribute.
- **Return value:** a named list with one numeric vector per taxon, radians in [0, 2π), the shape
  `pk_fit_overlap(a, b)` takes. `taxon = NULL` gives every taxon detected. Naming a taxon the
  table never mentions gives a warning, as `pk_history_build()` does.
- **Rows left out are counted and never guessed.** A detection with no `time`, or on a day its
  site has no sunrise or sunset (polar day or night, `time = "sun"` only), is left out, and a
  warning gives the count per reason.
- **Events:** where `x` carries `event` (from `pk_events_group()`), each event gives one time,
  that of its first detection. Otherwise every detected row gives one. The help page says to
  group first. *Why:* overlap is estimated from independent records, and a burst counted as ten
  would weight one visit tenfold.
- **One survey at a time**, as `pk_history_build()` does, since `sites` is keyed by site alone.
- **No logged run is owed.** `R/recovery.R` is part of every model's digest, so the new file is
  not added to `recovery_sources_none` there. It goes in a new vector beside `records_readers` in
  `R/records-columns.R`, which no digest reads, and `test-recovery-bundle.R` reads that vector
  too. Roxygen-only edits elsewhere (an `@seealso` in `R/pk_fit_overlap.R`) do not move a digest,
  which parses and deparses the code.

## Phase 1: The literature on which time of day
- [ ] Find the primary papers on clock, mean solar and sun-anchored time for activity analyses
      (Nouvellet et al. 2012 and Vazquez et al. 2019 are the expected starting points), and
      resolve each DOI. Add a paper missing from the group Zotero library through the Web API
      (new items only; no field of an existing item is edited without the owner's yes).
- [ ] Read each paper against its PDF. Write into `research/records.md` what each choice does
      and which one the paper supports, including the anchoring's exact formula and what it does
      on a day with no sunrise. Confirm or report against decision 3.
- [ ] Rows in `research/references.csv` for each work the function's `@references` will cite,
      with page and quote. Run `data-raw/references_check.R` on this machine if it holds the
      library's files; otherwise say so.

## Phase 2: Tests, red first (`tests/testthat/test-pk_history_times.R`)
- [ ] Instants at a known longitude come back at the hour worked by hand (mean solar). A time
      just before midnight UTC wraps into [0, 2π). Two sites at different longitudes give
      different times for one instant.
- [ ] Sun-anchored: sunrise maps to π/2 and sunset to 3π/2 (or whatever the read settles), and
      a day at the equinox matches mean solar to a stated tolerance.
- [ ] Left out and counted: rows with no `time`; days with no sunrise or sunset at a high-latitude
      site in summer and in winter. One warning, with the counts.
- [ ] Refusals: a site with a detection and no row in `sites`, an `NA` position, duplicate site
      rows that disagree, a latitude outside ±90, a longitude outside ±180, more than one survey.
- [ ] A taxon the table never names warns. `taxon = NULL` gives every detected taxon. An input
      with no rows, and one with no detections, each return an empty list.
- [ ] With `event`, one time per event, its first. Without it, one per detected row.
- [ ] Rows with `detected` 0 or `NA` give no time.
- [ ] Oracle: `activity::solartime()` `solar` against `time = "sun"`, and its sunrise against
      ours, at several latitudes and dates, with the tolerance stated
      (`skip_if_not_installed("activity")`).

## Phase 3: The function (`R/pk_history_times.R`)
- [ ] `pk_history_times(x, sites, taxon = NULL, time = "sun")`, with `pk_records_check()` run
      first, `chk` argument checks, and the NOAA sunrise and sunset helpers in the same file.
- [ ] Roxygen in the house style: what it returns, "Which time of day" and "What is left out"
      sections, `@references` matching Phase 1's rows, and `@seealso` to `pk_fit_overlap()`,
      `pk_events_group()` and `pk_records_wi()`. A runnable `@examples` that turns
      `pk_sim_overlap()`-style times into records at two simulated sites, gets them back, and
      fits `pk_fit_overlap()` with `nboot = 0`.
- [ ] `@seealso [pk_history_times()]` in `R/pk_fit_overlap.R` (roxygen only).
- [ ] The new vector in `R/records-columns.R`, read by `test-recovery-bundle.R`, with the
      comment in `R/recovery.R` updated to name it (a comment, so no digest moves).
- [ ] `devtools::document()`, `lintr::lint_package()` per file against `origin/main`, and the
      whole suite.

## Phase 4: Docs and site
- [ ] `_pkgdown.yml`: `pk_history_times` in the `history` section. Run `pkgdown::check_pkgdown()`.
- [ ] `NEWS.md` bullet under the development heading. The PR body carries `Bump: minor`.
- [ ] `vignettes/overlap.Rmd`: one sentence where the article defines a time of day, saying where
      times come from in a real survey (`pk_history_times()`, sun-anchored by default). Its `.bib`
      is regenerated by `data-raw/vignette_bib.R` only if the sentence cites a work, and gets a
      `references.csv` row if so.
- [ ] `research/records.md`: the "What the columns do not hold" bullet on local time now names
      the function; the header's Verified line and Issues updated.
- [ ] `CLAUDE.md` above the marker: name `pk_history_times()` among the functions that exist
      (Names and families paragraph).

## Phase 5: Mutation rows and checks
- [ ] Rows in `data-raw/recovery_mutate.R` for `R/pk_history_times.R`, after the readers'
      rows: the wrap, the longitude sign, the anchoring's ends, left-out rows not counted, the
      event rule, each refusal. Run them by id once the suite passes at HEAD; every row must be
      noticed. Log to `data-raw/logs/recovery_run/<yyyymmdd>_i71_recovery_mutate_times.txt`.
- [ ] `data-raw/bayesian_alignment_check.R` (it is not run by CI; run it after the `R/` edits).
- [ ] `/code-check branch`, three-round floor, fixes as follow-up commits.

## Phase 6: The split issues and the move
- [ ] #59's body: add decision "a function of its own, `pk_history_matrix()`" (owner,
      2026-12-01, at move 6's gate), and that it follows #79.
- [ ] #79's body: add the shape decision (functions of their own; whether `pk_history_build()`
      gains a row-naming argument stays #79's own gate question), and that it runs before #59.
- [ ] #71's body: record the split and the decisions (`## Decisions`).
- [ ] `planning/backlog.md` move 6: the state cell and carry line say #55 is carried and #79 and
      #59 are split off, placed nowhere else.

## Phase 7: Archive and PR
- [ ] `python3 data-raw/public_scan.py --only tree`, and reword what it finds.
- [ ] `/planning-archive`, then `/gh-pr-push`. The PR body says `Closes #55` and `Closes #71`,
      leaves #59 and #79 open, and carries `Bump: minor`.

## Owed at the end (reported, done after merge)
- [ ] #79's PR, then #59's: each its own `/planning-init`, from the decisions now in their bodies.

## Validation
- [ ] Tests pass: the whole suite, including the bundle test with the new file listed.
- [ ] `/code-check` clean (once over the branch with `/code-check branch`).
- [ ] PWF checkboxes match landed work.
- [ ] `/planning-archive` on completion.

How each change is proved: hand-worked hours and the activity oracle hold the arithmetic;
mutation rows by id show each guard going red; `pkgdown::check_pkgdown()` and the article build
show the site; the bundle test passing unchanged shows no model's digest moved, so no logged
run is owed.

