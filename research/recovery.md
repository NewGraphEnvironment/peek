# What each model is measured to do on simulated surveys

**Verified:** 2026-12-02 · **Issues:** #3 (single-season occupancy, and the method); #65 (a file a model) · **Produced by:** `data-raw/recovery_run.R <model>` · **Log:** `data-raw/logs/recovery_run/`

## What was decided

A model is in peek once it has been shown to recover the values a survey was simulated from,
and to say when it cannot. The bar was set at #3's plan gate (owner, 2026-11-15): on a design
inside the range we run, the mean estimate is within 0.02 of the truth on the probability scale
and the 95% interval holds the truth in at least 90% of fits. A design outside that range is
held to what it is measured to do, and a threshold is never loosened to pass.

Single-season occupancy, fitted by `unmarked::occu()` behind `pk_fit_occupancy()`, meets the
bar on all six standard designs, after one change to how it is fitted (below, "The default
start").

## How a model is measured

- **A design** is a kind of survey: its sites, visits and true values, a simulator, a fit, and
  the quantities held to account. A model's designs are in `R/recovery-<model>.R`.
- **Standard or hard is a rule about the design, written before its results exist.** For
  occupancy: at least 60 sites, psi between 0.3 and 0.7, and a probability of at least 0.8 that
  the visits made detect the species at a site that holds it. That describes the fits the first-user repo
  runs, which are of its most-detected species.
- **Live, on every check:** `tests/testthat/test-recovery-<model>.R` (and its `-hard` file,
  where there is one) runs 1,000 seeded surveys
  of each design and holds the standard ones to the bar. The gate said about 300. It became
  1,000 because a fit takes about 10 ms, and at 300 the seed decides a design near the margin:
  the plan review measured block means of +0.015 to +0.036 around a true bias of +0.025.
- **Logged:** `data-raw/recovery_run.R` runs 2,000 of each and refuses to write if a standard
  design misses the bar or has a fit that raised an error (`recovery_refused()`). The tables
  here are that run.
- **Who is counted.** Every fit returned counts toward bias and coverage. A fit with no
  interval counts as not covering, and an estimate the boundary check flags has none (#19,
  below). A fit that raised an error is counted apart and left out,
  which on a standard design stops the logged run. "Among the rest" is the fits with no failed
  check. A share of fits with a failed check is over the checks the fits ran: the
  goodness-of-fit check is not run in recovery, since its power is measured apart (below), so
  it has no share, and the flags table lists it as not run, not as a check that never failed.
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
  depletion case ("Removal", above).
- **Bayesian fits.** None is taken. The convergence checks here are for an optimiser.
- **Richness beyond the communities tried.** The range a richness fit is held to rests on one
  spread of detection among 30 species, a camera-trap survey's; a second, of 62 species, is
  inside from 400 units. No community here has five species or five hundred, units of unequal
  effort, or species mistaken for one another, and a real survey does not know how rare its
  rarest species are, which is what decides whether the estimate holds.
