# What each model is measured to do on simulated surveys

**Verified:** 2026-12-02 · **Issues:** #3 (single-season occupancy, and the method); #65 (a file a model) · **Produced by:** `data-raw/recovery_run.R <model>` · **Log:** `data-raw/logs/recovery_run/` · **Status:** all five models measured and inside the bar on every standard design

One file a model. This one holds what they share: the bar, how a model is measured, what no
model's measurements show, and where each part is. `split`, the design the logged run's message
sends its reader here for, is in `research/recovery_occupancy.md`, "Outside it".

## The files

| model | verdict | designs, standard and hard | article | file |
|---|---|---|---|---|
| single-season occupancy | inside the bar on every standard design; at low detection, with few sites or for a rare species, occupancy runs high | 6 and 6 | `vignettes/occupancy.Rmd` | [`recovery_occupancy.md`](recovery_occupancy.md) |
| multi-scale occupancy | inside the bar on every standard design; with one sample a site occupancy and theta are not told apart, and with few replicate detections occupancy runs high | 4 and 4 | `vignettes/multiscale.Rmd` | [`recovery_multiscale.md`](recovery_multiscale.md), its rule in [`recovery_multiscale_rule.md`](recovery_multiscale_rule.md) |
| removal | inside the bar on every standard design; capture that falls by pass or differs among sites biases abundance, and no check sees the first reliably | 3 and 3 | `vignettes/removal.Rmd` | [`recovery_removal.md`](recovery_removal.md) |
| activity overlap | inside the bar on every standard design; at 100 and 200 detections of the pair tried it runs low with no check failing, and a true overlap of 1 reads 0.93 | 4 and 5 | `vignettes/overlap.Rmd` | [`recovery_overlap.md`](recovery_overlap.md) |
| richness and sample coverage | inside the bar on every standard design, 600 to 2,000 units; at 60 units or fewer, or with many rare species, richness can be far off | 3 and 10 | `vignettes/richness.Rmd` | [`recovery_richness.md`](recovery_richness.md) |

Three parts belong to more than one model or would outgrow their model's file:
[`recovery_search.md`](recovery_search.md) (how the two occupancy fits search),
[`recovery_penalised.md`](recovery_penalised.md) (occupancy fitted with a weak penalty) and
[`recovery_guards.md`](recovery_guards.md) (each guard shown red, and the tests no mutation row
turns red).

## What was decided

A model is in peek once it has been shown to recover the values a survey was simulated from,
and to say when it cannot. The bar was set at #3's plan gate (owner, 2026-11-15): on a design
inside the range we run, the mean estimate is within 0.02 of the truth on the probability scale
and the 95% interval holds the truth in at least 90% of fits. A design outside that range is
held to what it is measured to do, and a threshold is never loosened to pass.

All five models meet it on every standard design, occupancy after one change to how it is
fitted (`research/recovery_search.md`, "Occupancy: the default start").

## How a model is measured

- **A design** is a kind of survey: its sites, visits and true values, a simulator, a fit, and
  the quantities held to account. A model's designs are in `R/recovery-<model>.R`.
- **Standard or hard is a rule about the design, written before its results exist.** Each
  model's file states its own.
- **Live, on every check:** `tests/testthat/test-recovery-<model>.R` (and its `-hard` file,
  where there is one) runs 1,000 seeded surveys
  of each design and holds the standard ones to the bar. The gate said about 300. It became
  1,000 because a fit takes about 10 ms, and at 300 the seed decides a design near the margin:
  the plan review measured block means of +0.015 to +0.036 around a true bias of +0.025.
- **Logged:** `data-raw/recovery_run.R` runs 2,000 of each and refuses to write if a standard
  design misses the bar or has a fit that raised an error (`recovery_refused()`). Each
  model's file holds that run's tables.
- **Who is counted.** Every fit returned counts toward bias and coverage. A fit with no interval
  counts as not covering, and an estimate the boundary check flags has none (#19;
  `research/recovery_occupancy.md`, "The boundary, and what a fit reports there"). A fit that
  raised an error is counted apart and left out, which on a standard design stops the logged
  run. "Among the rest" is the fits with no failed check. A share of fits with a failed check is
  over the checks the fits ran: the goodness-of-fit check is not run in recovery, since its
  power is measured apart, in the file of each model that has it, so it has no share, and each
  model's flags table lists it as not run, not as a check that never failed.
- **A count, and an estimate with no interval.** A count (removal's abundance, #12; the
  species of a richness fit, #14) is held to its bias as a share of its truth, 5%, with the
  same coverage. An estimate a fit reports with no interval (a richness fit's sample coverage)
  is a `"point"` in `recovery_meets_bar()`: held to its bias alone, with "no interval" where a
  table would give its coverage.
- **What the tests cannot see.** At 1,000 surveys the Monte Carlo error of a coverage is
  0.007, so the tests tell a 95% interval from an 80% one and not from a 91% one. The bar's
  0.90 is a floor, not a claim that coverage is 95%.

## What this does not show

- **Real data.** Every survey here is simulated from the model that is then fitted, apart from
  the hard cases that break one assumption on purpose. Heterogeneity among sites, observers
  who differ, and detections that are not independent are not here.
- **Depletion.** Occupancy's `falling_p` is detection that differs by pass. It has no abundance
  and no dependence between passes, so it does not answer whether occupancy can be fitted to
  electrofishing passes; removal's simulator has abundance, and its own `falling_p` is the
  depletion case (`research/recovery_removal.md`).
- **Bayesian fits.** None is taken. The convergence checks here are for an optimiser.
- **Richness beyond the communities tried.** The range a richness fit is held to rests on one
  spread of detection among 30 species, a camera-trap survey's; a second, of 62 species, is
  inside from 400 units. No community here has five species or five hundred, units of unequal
  effort, or species mistaken for one another, and a real survey does not know how rare its
  rarest species are, which is what decides whether the estimate holds.

## Where each old section went

Archives and dated logs cite the one file this was until #65. Its headings, and where each is:

| old heading | now in |
|---|---|
| What was decided, How a model is measured, What this does not show | here |
| Occupancy, Inside the range, Outside it, The boundary, and what a fit reports there, The state of a site with no detection, Goodness of fit | `recovery_occupancy.md` |
| The default start, The search on each design's form, The two starts | `recovery_search.md` |
| A penalised fit, The bootstrap interval, How far a weak penalty moves one survey | `recovery_penalised.md` |
| Each guard shown red (under each of four models) | `recovery_guards.md` |
| Multi-scale occupancy, The likelihood, The designs, Inside the range, Outside it, The two unseen states, Goodness of fit | `recovery_multiscale.md` |
| The floor on site detection, How much of a survey needs three samples, The range of occupancy, Above 0.5, a floor that rises with occupancy, Sites that share water, A first measurement, kept | `recovery_multiscale_rule.md` |
| What this does not show for multi-scale occupancy | its last two points `recovery_multiscale.md`, the others `recovery_multiscale_rule.md` |
| Removal and its sections | `recovery_removal.md` |
| Activity overlap and its sections | `recovery_overlap.md` |
| Richness and coverage and its sections, Repeat visits | `recovery_richness.md` |
