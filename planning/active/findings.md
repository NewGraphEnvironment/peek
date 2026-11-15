# Findings — Models that show they recover the truth: occupancy, removal, activity, diversity (#3)

## Issue context

The body as filed, read 2026-11-15 before the plan gate. Phase 0 narrows it to occupancy and the pattern.

**If we do it:** every estimate the package returns has been shown to recover known values on simulated surveys, and says when it cannot be trusted. That is the bar for the package going public. **If we never do:** we publish numbers we cannot vouch for.

## Problem

`wi_models.R`, `goby_occupancy.R` and `pike_occupancy.R` fit models with standard packages, but nothing shows those fits recover the truth on the designs we run, or flags the fits that should not be read.

## Proposed Solution

- **The models:**
  - single-season occupancy, with passes or cameras as visits;
  - multi-scale occupancy for eDNA (sample and PCR);
  - removal estimates for electrofishing passes (NewGraphEnvironment/peeking#6);
  - activity overlap;
  - richness and coverage.

  #7's survey gives each model a provisional choice (`research/dependencies.md`), and this issue's recovery test confirms or replaces it:
  - occupancy and multi-scale occupancy: **unmarked, wrapped** (`occu()`, `goccu()`), with spOccupancy second if a spatial or multi-species model is needed. peeking's `goccu_check.R` holds a product form of the multi-scale likelihood that matches `goccu()` to 1e-10, as our own alternative where many primary periods make `goccu()` slow;
  - removal: **our own**, tested against `FSA::removal()` and `unmarked::multinomPois()`;
  - activity overlap: **our own**, tested against overlap and activity. activity is unmaintained by the survey's rule, and overlap was last published in January 2024 with no repository to measure;
  - richness and coverage: **iNEXT, wrapped**. It has 2 test files, so the simulation here is the test it does not carry.

  Poisson Consulting's model-builder family (embr, jmbr, smbr, smbr2, tmbr) is a way to write our own models, not a package to wrap. It is not taken now and comes back if a model here fits nothing above.
- **A simulation for each model.** Data are drawn from known ψ and p over the designs we run. The tests assert bias and interval coverage, including the hard cases: low p, few visits, closure broken.
- **Diagnostics are returned with every fit**, never dropped: convergence, goodness of fit, a boundary estimate. A failed check is part of the result.
- **Methods are cited from the statistics store** (knowledge's `statistics` ragnar store, extended with the detection and occupancy literature).

**Names (settled in #7):** `pk_fit_<model>()`, `pk_sim_<model>()` and `pk_diag_<check>()`. A wrapped package sits in `Suggests`, and a fit object carries peek's diagnostics whatever fitted it.

**To decide at this issue's plan gate:** tables made from a fit (estimates, intervals, predictions) have no family. They can be methods on the fit object, which need no name, or functions under a new stem (`research/boundary.md`, question 5).

Works on simulated data, so it does not wait on #2. Was waiting on #7; its decisions are above and land with its pull request. Filed in peeking as NewGraphEnvironment/peeking#45; transferred here in #1.

Relates to NewGraphEnvironment/peeking#43, NewGraphEnvironment/peeking#6, NewGraphEnvironment/peeking#48

