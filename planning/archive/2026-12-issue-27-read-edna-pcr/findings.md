# Findings — Read eDNA PCR replicates into detection records (#27)

## Issue context

**If we do it:** published eDNA surveys (water samples, each run as several PCR replicates) become detection records, and the multi-scale model (#11) has real data beside its simulations. **If we never do:** each eDNA dataset keeps a reader inside its model script.

## Problem

`goby_occupancy.R` and `pike_occupancy.R` in the first-user repo each read their own files and shape them inside the script that fits them, with the counts measured on one day asserted in `stopifnot()`.

## Proposed Solution

Readers in the `records` family for the two shapes eDNA data comes in: wide (one row per sample, one column per PCR) and long (one row per PCR).

## Decisions

Settled at #2's gate (owner, 2026-11-16):

- **The table is fixed** (`research/records.md`): the water body or station is the `site`, the water sample the `visit`, the PCR the `replicate`. The goby sheet holds no dates, so `start` and `end` are `NA`.
- **A species not assayed gets `NA` rows.** The pike data is not balanced (not every species at every station and date); without the rows a missing assay reads as not detected.
- **Both datasets are published**, so they can be in an article.

Decided at this issue's gate (owner, 2026-11-27):

1. **One reader per shape, not per dataset:** a long reader (one row per PCR or well) whose columns are named by argument, and a wide reader for sheets with one column per PCR (`pcr1` to `pcrN`). Each dataset's missing-value codes and site names are arguments or a documented step, not a reader of their own.
2. **The pike levels are written as recorded:** `site` the station, `visit` the date, `replicate` the PCR. The help page and the article say a station's dates are not repeat samples of one closed state (a treatment meant to change occupancy falls between them), so a multi-scale fit of this output is not what it supports. Closure is the fit's question; the reader keeps the structure the data has.
3. **Sample and replicate ids (the open question below): `pk_history_build(replicate = TRUE)` indexes by position.** It numbers visits within their site and replicates within their visit, and returns the labels as an attribute. Every reader then keeps the ids the source wrote, and the array's size is the survey's, not its square.
4. **A laboratory's per-well export is its own issue**, #104: this issue reads the two published sets and is compared against the counts in its Plan.

## Plan

1. Tests first, on a few rows in each shape.
2. The readers; the counts the first-user repo asserts become the comparison.
3. Compare: 39 sites, 358 samples and 740 positive PCRs for goby; 2,103 PCRs in 701 samples for pike.
4. ~~With #11: the sites x samples x replicates array from `pk_history_build()`.~~ Done in #11's pull request (PR #43, merged 2026-11-21): `pk_history_build(x, taxon, replicate = TRUE)`. Its shape for sample ids unique to each sample is the open question below.
5. Guards shown red.

Relates to #2, #11

## Open question from #11

`pk_history_build(replicate = TRUE)` (built in #11) makes one column for every distinct `visit` label in the table and one slice for every distinct `replicate` label. A reader that gives each water sample its own id therefore produces a very wide, mostly `NA` array: 30 sites with 4 samples and 3 PCRs each, ids unique to each sample and replicate, comes out 30 x 120 x 360. The fit gives the same estimates, since cells not run are skipped, but the array grows with the square of the survey.

Two ways to settle it, for the owner at this issue's gate:

1. **The reader numbers samples within their site** (1, 2, 3, ...) and replicates within their sample, and carries the lab's ids in other columns. Nothing in `pk_history_build()` changes.
2. **`pk_history_build(replicate = TRUE)` indexes by position itself**, and returns the labels as an attribute.

Documented as it stands in `?pk_history_build`; raised in #11's review and not built.

## Answered (owner, 2026-11-24)

Asked during #11 (2026-11-20) and settled on 2026-11-24. Each changes what the reader builds or what a fit of its output can say:

- **Does the laboratory report each PCR replicate, or one result per filter?** Each replicate, as one row per well. So the data are the sites x samples x replicates array `pk_fit_multiscale()` takes; one result per filter is not what the laboratory sends.
- **How many sites in all, and how many had more than one sample?** Some sites have one sample and some have more, the mixed design #11 measured (`research/recovery.md`, "Sites with one sample beside sites with three"; #49). A blank can sit in a site's rows with its blank flag unset.
- **Does the laboratory re-run only ambiguous samples, or run replicates in batches and stop after a batch with a positive?** It re-runs ambiguous wells, and cleans and re-runs an inhibited sample. A rerun chosen by the first result is a rule the goodness-of-fit check does not see, so its verdict on these data is not to be trusted until #38 names it; the reader keeps each well with what it was (first run, retest, rerun after cleaning), so a fit can be told.
- **Are sites paired on one stream?** Yes, often. The fit treats sites as independent; what that costs is #50.

For the reader this means: one row per well, `replicate` the well within its sample and target, a rerun or a cleaned rerun kept and marked, and a blank never a field sample, whichever of its flags is set.

Move 22 of `planning/backlog.md`: read batch 27 there before planning.


## Measured while planning (2026-12-31)

**The published files.** The goby sheet `edna_p6` has 897 rows, 39 sites by 23 sample slots, with the
text `NA` in the PCR cells of a sample not taken: 539 rows hold no PCR, 356 hold 6 and 2 hold 3. That is
358 samples, 2,142 PCRs, 740 positive. No site's sample numbers have a gap. One of the two samples with 3
PCRs has only `pcr4` to `pcr6`. PCR cells are numeric or text; sample numbers are numeric.

The pike file has 2,103 rows, CRLF line ends, no final newline and no byte-order mark. It holds 537 units
(station, date, PCR) at 179 of 180 station-dates; 4 species in each would be 2,148 rows, so 45 `NA` rows
are owed, 15 species-by-station-dates of 3 PCRs.

**The array today.** 30 sites of 4 samples and 3 PCRs with unique ids: 30 x 120 x 360 with
`replicate = TRUE`, 30 x 120 with `visit = "visit"`, 120 x 360 with `visit = "replicate"`.

**A prototype by position,** outside the package: 30 lines on `history_order()` within each site and visit.
On a simulated survey of 20 sites with a fifth of its replicates not run, the array put back by its labels
is `identical()` to the one drawn; estimates of the two fits differ by at most 2e-16 and the
log-likelihood by 3e-14. 500 sites of 8 samples and 6 PCRs with unique ids take 0.5 s.

**Attributes on the array.** `pk_fit_multiscale()` gives identical estimates, states and goodness-of-fit
rows with and without them. They stay on `fit$data$y` only where every site had a sample: leaving
one out subsets the array, and a subset (`h[1:3, , ]`) drops them.

**Closing gaps can change one check.** `multiscale_stopped()` reads where replicates were not run, by
place: a sample run as (not run, 0, 1) becomes (0, 1, not run), which looks like a laboratory that
stopped at a positive. It matters only where no sample in the survey has a replicate run after its first
positive. The other way, ids unique to each sample gave every sample a run of `NA` after its own
replicates, which positions remove.

**What reads these files.** `R/pk_history_build.R` is in no model's recovery sources, and readers are in
`records_readers`, so no logged run. `starts_with("pk_records_")` in `_pkgdown.yml` takes the new topics.

**Machine.** readxl 1.5.0 and openxlsx are installed here; writexl is not. The first-user repo's copies of
the files are untracked, so a clone does not have them.

**An unknown PCR in the default history** (from the plan's review, reproduced). A sample read 0, 0, blank is
`NA` by `visit = "visit"` if the blank is an `NA` row, and 0 if it has no row. Two species in wells of their
own, all negative, read 0 for each with no `NA` rows, wells of the other species included, and `NA` for each
with them. The four pike species lack 2, 10, 1 and 2 of the 179 station-dates.

**Cut from the help, after two wordings each found false (rounds 1 and 2 of Phase 1's review, 2026-12-31).** What
closing a gap does to the multi-scale fit's goodness-of-fit check. By label, a sample run as (not run, 0, 1) has
no empty place after its positive; by position it may have one, and a sample run in places 4 to 6 may lose the one
it had. So `multiscale_stopped()` can go either way, and only where no sample had a replicate run after its first
positive. `?pk_fit_multiscale` says when the check is not run, and that is read on the array as it is given.
