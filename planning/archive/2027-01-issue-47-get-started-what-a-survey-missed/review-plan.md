# Plan review for #47

Blockers raised: 0
Owner forks: 1

A fresh reader held the plan against the issue, its comment and the code it names, on 2026-12-31. Each
finding was checked before it was folded in. The fixed seed was not run by the reviewer or the planner.

| # | kind | finding | verdict |
|---|---|---|---|
| 1 | Gap | the issue's fourth way to get the records, a Wildlife Insights download, was missing from the open decision | holds; added as (e) |
| 2 | Assumption | in about 1 draw in 5 the fit is farther from the truth than the share seen, and the plan did not say so | holds (78.7% nearer, `findings.md`); the plan says what the page then says |
| 3 | Acceptance | "about 30 percentage points" was typed, from a measurement no script reproduces | holds; the page computes this survey's own width |
| 4 | Gap | later chunks and one visible line use names the hidden chunk defines | holds: `short`, `failed`, `y`, `n_site`, `n_week`, `origin` and `week` are each used below it; a step says what replaces them |
| 5 | Assumption | the `truth` attribute's shape is not the simulator's | holds, read in `R/pk_sim_occupancy.R`; reworded |
| 6 | Gap | the visible-chunks test would skip under `R CMD check` | holds for `vignettes/`; it falls back to the installed article, and the step reads the log to see that it ran |
| 7 | Assumption | how that test must be built | holds: `system.file()` found the example under `globalenv()` and not under `baseenv()` (run) |
| 8 | Ordering | the example file must be committed before the mutation row is run | holds, read in the script; added |
| 9 | Acceptance | a plain `Rscript` prints more digits than the page | holds; compared at 3 digits |
| 10 | Scope | the phases fit only answer (a) | holds; the plan says so |
| 11 | Gap | "without breaking anyone's code" was too strong in (a) | holds; reworded |
| 12 | Scope | `progress.md` names the plan gate and a resume block | declined: both are the planning notes' set wording, and the block is added when the plan is parked |

Checked by the reviewer and found right: every checkbox of the issue has a home; which steps drop the
`truth` attribute; the 10-week cut and the 80% rule; no logged run is due under (a); the mutation row's
source is found once; both figures can be built without a new package; the stale claims in the last
section.

## Files the plan names

```
vignettes/peek.Rmd
data-raw/records_example.R
data-raw/recovery_mutate.R
R/recovery-occupancy.R
R/pk_sim_occupancy.R
R/pk_records_check.R
R/pk_history_build.R
R/pk_history_days.R
R/pk_history_matrix.R
R/pk_history_times.R
R/pk_effort_tally.R
R/pk_events_group.R
R/records-columns.R
tests/testthat/test-recovery-bundle.R
NEWS.md
_pkgdown.yml
```
