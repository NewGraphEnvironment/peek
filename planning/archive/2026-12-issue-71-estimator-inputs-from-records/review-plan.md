# Plan review for #71 (carrying #55), 2026-12-01

A Plan agent read `task_plan.md` against #71's and #55's bodies and the code. It cannot write
files, so its reply is recorded here. Each finding has its verdict after a probe.

Blockers raised: 1
Owner forks: 0

1. **Blocker, folded.** Average anchoring maps each day's sunrise to the circular mean sunrise
   over every row passed in (`activity:::transtime`, `mnanchor <- apply(anchor, 2, cmean)`), not
   to π/2. Mapping to π/2 and 3π/2 is the equinoctial type. The plan must name the rows the mean
   is taken over, so that a taxon's times do not change with `taxon =`. Probed: confirmed by
   reading `transtime`. Folded: the mean is taken over every timed detection in the survey,
   before the taxon filter and after the event step, as activity's own code takes it over the
   rows it is given. A test holds `taxon = "A"` identical to the `A` element of `taxon = NULL`.
   This is a mechanism decision inside the gate's choice of average anchoring. It is read again
   against the paper's methods once its PDF is in the library.
2. **Gap, folded.** `solartime()` reads the clock in `dat`'s own zone; for a like-for-like
   oracle, shift by longitude and pass `tz = lon / 15`, or call `transtime()` with our anchors
   and our mean anchors. Its sunrise approximation (ε = 23.45°, approximate equation of time)
   means the sunrise tolerance is measured in minutes, through `activity:::get_suntimes`.
3. **Gap, folded.** `test-references.R` (lines 120-155) splits `@references` into entries at
   blank roxygen lines, matches a row whose anchor is a fixed substring of the entry, and maps
   an entry's `\doi{}` to `research/references_sources.csv`. So sources rows are needed too.
   Prose mentions by author and year are not found by the test, so add those rows by hand.
4. **Gap, folded.** No mutation row empties the new file list, as `records-readers-missing`
   (`data-raw/recovery_mutate.R:5425`) does for readers.
5. **Gap, folded.** Missing tests: which day's sunrise (the local mean-solar date, not the UTC
   date), the date line at ±179.9, a hand-worked negative longitude, the southern hemisphere,
   output that does not depend on the session's time zone, an equinox tolerance that covers the
   equation of time and refraction, a day just inside the polar threshold.
6. **Assumption, folded.** `event` is numbered across survey, site and taxon, and rows keep
   their input order. So "first" means the earliest `time`, tested on unsorted input. Rows left
   out are counted per row; a detected row with `event` `NA` is its own event.
7. **Assumption, folded.** `deployments` has a row per deployment, so the example reduces it to
   one row per site, and the help page mentions fuzzed coordinates.
8. **Ordering, folded.** `/code-check branch` and a merge of `main` come before the mutation
   run (CLAUDE.md, "How to apply").
9. **Ordering, folded.** Rows anchored in `R/pk_history_times.R` are written in Phase 3, once
   the file exists (`test-references.R` fails on a missing file).
10. **Acceptance, folded.** The digest claim holds (`deparse(parse(keep.source = FALSE))`,
    `R/recovery.R:316-318`). The bundle test skips under another R, so state that it ran
    locally under R 4.5.2. The new vector gets its own name and comment.
11. **Scope, folded.** `_pkgdown.yml` already selects `starts_with("pk_history_")` (line 22):
    no edit, only `check_pkgdown()`.
12. **Scope, folded.** The article sentence goes in the assumption bullet on sunrise (about
    `vignettes/overlap.Rmd:252-254`), which the function makes partly stale.
13. **Acceptance, folded.** Record why clock time at an offset was dropped (the gate), and say
    that a camera's own clock error is not corrected. `vignettes/richness.Rmd` belongs to #59.

## Files the plan names

R/pk_history_times.R
R/records-columns.R
R/recovery.R
R/pk_fit_overlap.R
tests/testthat/test-pk_history_times.R
tests/testthat/test-recovery-bundle.R
tests/testthat/test-references.R
research/records.md
research/references.csv
research/references_sources.csv
data-raw/recovery_mutate.R
vignettes/overlap.Rmd
NEWS.md
CLAUDE.md
planning/backlog.md
