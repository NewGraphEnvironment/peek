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

## Plan-mode probe: candidate removal statistics (2026-12-02, the M1 Max)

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

## Probe of the floor above occupancy 0.5 (2026-12-02, the M1 Max, 1,000 surveys a kind)

A copy of `data-raw/multiscale_samples.R` at commit `28a574f` in the scratch directory, cut to
the 36 kinds the floor reads (the 24 new and the range's 12 at 0.93), 2 min on 8 workers. The
rule read a floor of **0.96 at occupancy 0.6 and 0.98 at 0.7**, the value
`recovery_rule_multiscale_high` was set to before the probe. Expectations only: a margin at
1,000 surveys is about a third of the same cell's at 10,000.

- At 0.6, every cell at 0.96 and 0.98 is inside, the smallest probe margin 2.59 (3 samples, 35
  sites, at 0.96). The cells at 0.93 are the range's kinds, which the full run makes again at the
  same seed: at 10,000 surveys (#92's run) three of them miss, so 0.6 cannot read 0.93.
- At 0.7, the cells at 0.96 have probe margins -1.18 (3 samples, 35 sites), 0.05 (5, 35) and
  0.25 (5, 40): even three times larger they stay under 2, so the floor stays 0.98. Every cell
  at 0.98 is inside, the smallest probe margin 2.99.
- Uncertain cells, named as the plan asks: 0.7 at 0.96 with 5 samples at 35 and at 40 sites.
  Only if both, and the 3-sample cell at 35 sites, came out inside by 2 at 10,000 would 0.7's
  floor read 0.96.

## The site-apart statistic's run (2026-12-02, the M1 Max)

`data-raw/logs/removal_gof/20261202_i109_removal_gof_choose.txt`: chisq_sites by the rule's last
step. Level where the model holds 0.037 and 0.036 (three passes), 0.046 and 0.046 (two); power
1.000 and 1.000 where p differs among sites at three passes, 0.881 and 0.881 at two; where p
falls by pass 0.066 and 0.053 against the pooled statistic's 0.150. A second run with the bundle
written gave the same answer and wrote a bundle the tests accepted; that bundle was not kept,
since the M4 Max rebuilds it.

## The logged runs on the M4 Max (2026-12-02, launched 16:49Z at e23e9dd, all ended by 18:50Z)

Eleven runs side by side through `data-raw/runs_launch.sh`, every rc 0, about 2 h (load near 42).
Collected in the launch clone, 24 files tarred back, checksums equal. `runs_compare.R origin/main`:

- occupancy and multi-scale: the gof table gains `check`; every number identical.
- removal: `gof_sites` rows new in flags, gof and the fingerprint, and the two two-pass scenarios;
  every pooled `gof` number and every flag identical (0.045, 0.115, 0.180 as before).
  `gof_sites`: 0.035 where the model holds, 0.070 where p falls, 1.000 where p differs; at two
  passes 0.020 and 0.885.
- samples: 24 kinds new (the floor above 0.5), the 78 old identical. The rule read 0.96 at 0.6 and
  0.98 at 0.7, as the probe and the package; every cell at and above each floor inside by 7.0
  Monte Carlo errors or more (0.6: smallest 7.02, 3 samples, 35 sites, at 0.96; 0.7: smallest 9.70
  at 0.98). At 0.7 and 0.96, three cells outside: 3 samples at 35 (-2.11) and 40 (+1.46, short of
  2), 5 samples at 35 (-0.61).
- overlap, richness, shared, smoothing, interval, range: identical but for built and digest.
- `research/recovery.csv` byte for byte as it was.

## Errors Encountered

| Error | Resolution |
|-------|------------|
