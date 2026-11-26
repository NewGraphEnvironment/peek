# Findings — Backlog move 7: Multi-scale's rule, measured where it claims, and a driver for the runs (#92)

## Issue context

**If we do it:** the rule for a standard multi-scale design names only surveys measured to meet the bar, over the range of occupancy it claims, and the long runs behind it are started and collected by a script. **If we never do:** the rule keeps one floor, 0.96, that admits a survey measured to miss and turns away one measured to meet, claims occupancy from 0.3 to 0.7 on measurements at 0.5 only, and each branch that pays for the runs writes its driver again.

Move 7 of `planning/backlog.md`. Run `/planning-init <this issue>`.

When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 7, and places it nowhere in `planning/backlog.md`.

## Batch 7: the driver for the logged runs

**Why here:** this move pays for multi-scale's logged run, the samples run and the shared-water run; the driver is written once, first, and used for them.

**Touches:** `data-raw/`, `data-raw/logs/recovery_run/README.md`, `CLAUDE.md`

**At the gate:** the names of the three scripts, and the one place the list of runs is read from.

| issue | title |
|---|---|
| #91 | A data-raw driver for the logged runs made side by side, and their collection |

## Batch 8: multi-scale's rule, and what is measured beside it

**Why here:** #88 and #86 both end in `recovery_rule_multiscale`, a recovery source of multi-scale, so one logged run, one samples run and one mutation table serve both; #90 and #89 are measurements through the same harness, written into the same section of `research/recovery.md`.

**Touches:** `R/recovery-multiscale.R`, `data-raw/multiscale_samples.R`, `data-raw/multiscale_shared.R`, `data-raw/recovery_mutate.R`, `tests/testthat/test-recovery-multiscale-designs.R`, `tests/testthat/test-recovery-bundle.R`, `research/recovery.md`, `research/bayesian_alignment_multiscale.md`, `vignettes/multiscale.Rmd`, `inst/vignette-data/`

**At the gate:** #88's rule that chooses the rule's form, written before any new run, and "at least half the sites" or "every site"; #86's rule for what the range of occupancy becomes, written before its run; #90's two designs, named before the run; #89's choice between a seeded script and a reworded paragraph. The alignment read's row `standard_rule` is `should change` under #88, and its `two_starts` row quotes #89's counts: both are read again here, with the check run.

| issue | title |
|---|---|
| #88 | The floor on site detection as one number admits a survey that misses and turns away one that passes: three samples a site and 0.93 |
| #86 | The rule for a standard multi-scale design has not been measured away from an occupancy of 0.5 |
| #90 | Sites that share water are measured on one design: run the shared-water script on two more |
| #89 | The counts for multi-scale occupancy's two starts in research/recovery.md have no seeded producer |

Relates to #9, #68
