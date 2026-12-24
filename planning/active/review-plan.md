# Plan review for #130 (2026-12-24 UTC)

Blockers raised: 0
Owner forks: 0

A reviewer that had not written the plan read it against #130, #122, #123, #125 and the code. Each
finding was probed before it was folded in; all eleven held.

1. **Acceptance: `days / visit < share` is not exactly what `min_share` leaves out.** Confirmed:
   60,480 s of a week at a share of 0.1 is kept by one division (`60480 / 604800 < 0.1` is FALSE)
   and lost by two (`60480 / 86400 / 7 < 0.1` is TRUE); rounded back to seconds it agrees. Folded:
   the comparison stays in seconds, the claim and the test reworded, cells already `NA` left out.
2. **Gap: `wi-offset-range` and `wi-offset-range-edge` quote the range in `R/records-wi.R`.**
   Confirmed (`data-raw/recovery_mutate.R:6704`, `:6710`; `R/records-wi.R:470`). Folded into
   Phase 5, and the reader's test file into Phase 1.
3. **Gap: three more places say UTC days or what `utc_offset` means.** Confirmed:
   `vignettes/peek.Rmd:147`, `research/records.md:61`, `data-raw/history_units_measure.R:58`.
   Folded into Phases 4 and 5.
4. **Ordering: the UTC table must lose its column before the units are cut.** Agreed by reading
   `units_cut()`; the prototype cut its UTC table so. Folded into Phase 4, with only the cameras'
   units held to the report.
5. **Gap: Phase 4 did not say how to run the surveys.** Folded: dataset, units, taxa, offset and
   fixes for each, the bundles found by the sha256 in #79's logs.
6. **Gap: an all-`NA` logical column would be refused as not a number.** Confirmed
   (`is.numeric(NA)` is FALSE). Folded: all-`NA` of any type passes, `NaN` reads as `NA`.
7. **Assumption: a site's first unit differs by instant and by clock where offsets differ.** Agreed
   by reasoning: an origin by instant can leave a unit before period 1. Folded: the least start on
   the cameras' clock, with a test and a mutation row.
8. **Acceptance: the hand-moved copy must start at a midnight.** Confirmed: a 16-day unit from 16:00
   has 1 full week on the survey's calendar, from 00:00 it has 2. Folded into Phase 2's test.
9. **Acceptance: an instant unit holds one second only at a whole second.** Agreed by reading
   `floor(finish) + 1`. Folded: never 0, and the floor taken on the cameras' clock.
10. **Gap: `history_short()` has a local named `from`.** Confirmed (`R/pk_history_build.R:307`).
    Folded: renamed.
11. **Scope: the changed default is mechanism, and must be reported.** Folded: NEWS and the pull
    request body lead with it.

Checked by the reviewer and right: offsets taken off and added back over 2 million random times
lost none; a fit reads no covariate where no visit was made; `_pkgdown.yml` takes the new export; no
model's digest moves; every question the issues left to the gate has an answer in the plan.

## Files the plan names

R/pk_history_build.R
R/pk_effort_tally.R
R/pk_history_units.R
R/pk_history_times.R
R/pk_records_wi.R
R/records-wi.R
R/records-columns.R
R/recovery.R
tests/testthat/test-pk_history_build.R
tests/testthat/test-pk_effort_tally.R
tests/testthat/test-pk_history_units.R
tests/testthat/test-pk_records_wi.R
tests/testthat/test-recovery-bundle.R
data-raw/history_units_measure.R
data-raw/logs/history_units_measure
data-raw/recovery_mutate.R
research/records.md
research/lessons.md
vignettes/wildlife-insights.Rmd
vignettes/peek.Rmd
_pkgdown.yml
CLAUDE.md
NEWS.md
planning/backlog.md
