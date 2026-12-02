# Findings — Backlog move 11: Removal's statistic that keeps sites apart, and multi-scale above 0.5 (#109)

## Issue context

**If we do it:** removal and multi-scale occupancy each get what their last measurement asked for: a goodness-of-fit statistic that sees capture differing among sites, and a rule for occupancy above 0.5 where the surveys measured there hold the bar. **If we never do:** a removal survey whose capture differs among sites passes its check about four times in five while abundance at the low-capture sites runs a quarter short, and every multi-scale survey above 0.5 stays outside the rule.

Move 11 of `planning/backlog.md`. Run `/planning-init <this issue>`.

When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 11, and places it nowhere in `planning/backlog.md`.

Both batches end in a logged run on the M4 Max through `data-raw/runs_launch.sh` (removal's recovery run beside the samples run), one mutation table and one write-up in `research/recovery.md`, so they are one move. Waits on move 9 (#94), which edits every article.

## Batch 14: Removal's statistic that keeps sites apart

**Why here:** filed by move 8 (#93), whose rule written before its run said a second statistic is worth having; it runs on removal's recovery sources, which this move's logged run rebuilds.

**Touches:** `R/pk_fit_removal.R`, `R/recovery-removal.R`, `tests/testthat/test-pk_fit_removal.R`, `tests/testthat/test-recovery-removal.R`, `data-raw/recovery_mutate.R`, `research/recovery.md`, `vignettes/removal.Rmd`, `inst/vignette-data/`

**At the gate:** which statistic; beside the pooled chi-square or in its place; its power on `p_differs` and its level where the model holds, measured on the goodness-of-fit scenarios before it is chosen; what it does at two passes.

| issue | title |
|---|---|
| #105 | Removal: a goodness-of-fit statistic that keeps the sites apart |

## Batch 15: Multi-scale above 0.5

**Why here:** split from move 7 (#92), whose range rule fell back at the high end; the samples run is the producer, and it runs beside batch 14's removal run.

**Touches:** `R/recovery-multiscale.R`, `data-raw/multiscale_samples.R`, `tests/testthat/test-recovery-multiscale-designs.R`, `data-raw/recovery_mutate.R`, `research/recovery.md`, `vignettes/multiscale.Rmd`, `inst/vignette-data/`

**At the gate:** the form before any run (a floor on site detection that rises with occupancy, a range that widens with the number of sites, or both); the grid at 0.6 and 0.7 and its rule, written before the samples run.

| issue | title |
|---|---|
| #102 | Multi-scale occupancy above 0.5 is outside the rule: measure what holds the bar there |

## Plan-mode probe: candidate removal statistics (2026-12-02, m1)

In memory, no producer, 100 surveys a scenario, 99 simulated surveys each, seed 1, through
`removal_core()` and `pk_sim_removal()`, 47 s. Share rejected at 0.05:

| scenario | pooled | per-site chi-square | spread of each site's mean pass |
|---|---|---|---|
| model holds, 3 passes | 0.07 | 0.04 | 0.06 |
| p falls by pass | 0.21 | 0.06 | 0.04 |
| p differs among sites | 0.22 | 1.00 | 1.00 |
| model holds, 2 passes | 0.04 | 0.04 | 0.04 |
| p differs, 2 passes | 0.00 | 0.91 | 0.91 |

At two passes the two candidates are the same statistic (each site's split between its two
passes). Expectations only: `data-raw/removal_gof_choose.R` is the producer.

## What the gate's choices cost

- Every bundle digests `R/pk_diag_gof.R` or `data-raw/recovery_run.R` (`recovery_sources`,
  `R/recovery.R`), so a second goodness-of-fit row rebuilds all ten: occ, ms, rem, ovl, rich,
  samples, shared, smoothing, interval, range. `pen`, `penboot` and `starts` write no bundle.
- The samples run took 2 h 50 min on the M4 Max at #93 (42 kinds, under load); the rising floor
  adds 24 kinds at 10,000 surveys.
- `R/recovery-multiscale.R` is in multi-scale's sources, so `recovery_rule_multiscale_high` is
  set to its expected answer before the run, as the floor was at #92; a different answer costs
  multi-scale's three runs again.

## Errors Encountered

| Error | Resolution |
|-------|------------|
