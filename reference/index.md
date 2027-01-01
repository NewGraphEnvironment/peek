# Package index

## Read and check records

Read detection records from files on disk into one table, check them,
and read several taxa as one species.

- [`pk_records_check()`](https://newgraphenvironment.github.io/peek/reference/pk_records_check.md)
  : Check a table of detection records
- [`pk_records_fdis()`](https://newgraphenvironment.github.io/peek/reference/pk_records_fdis.md)
  : Read electrofishing passes into detection records
- [`pk_records_pcr_long()`](https://newgraphenvironment.github.io/peek/reference/pk_records_pcr_long.md)
  : Read PCR results, one row per PCR, into detection records
- [`pk_records_pcr_wide()`](https://newgraphenvironment.github.io/peek/reference/pk_records_pcr_wide.md)
  : Read PCR results, one column per PCR, into detection records
- [`pk_records_pool()`](https://newgraphenvironment.github.io/peek/reference/pk_records_pool.md)
  : Read several taxa as one species
- [`pk_records_wi()`](https://newgraphenvironment.github.io/peek/reference/pk_records_wi.md)
  : Read a Wildlife Insights bundle into detection records

## Events

Group detections into independent events.

- [`pk_events_group()`](https://newgraphenvironment.github.io/peek/reference/pk_events_group.md)
  : Group detections into independent events

## Effort

Tally survey effort by visit.

- [`pk_effort_tally()`](https://newgraphenvironment.github.io/peek/reference/pk_effort_tally.md)
  : Tally survey effort

## Detection histories

Build detection histories from events and effort.

- [`pk_history_build()`](https://newgraphenvironment.github.io/peek/reference/pk_history_build.md)
  : Build a detection history
- [`pk_history_days()`](https://newgraphenvironment.github.io/peek/reference/pk_history_days.md)
  : Days out in each visit of a detection history
- [`pk_history_matrix()`](https://newgraphenvironment.github.io/peek/reference/pk_history_matrix.md)
  : Build the species by units matrix that richness is estimated from
- [`pk_history_times()`](https://newgraphenvironment.github.io/peek/reference/pk_history_times.md)
  : Detection times of day, from records
- [`pk_history_units()`](https://newgraphenvironment.github.io/peek/reference/pk_history_units.md)
  : Survey units larger than a deployment

## Fit

Fit models to detection histories.

- [`pk_fit_multiscale()`](https://newgraphenvironment.github.io/peek/reference/pk_fit_multiscale.md)
  : Fit multi-scale occupancy to a survey with two levels of repeats
- [`pk_fit_occupancy()`](https://newgraphenvironment.github.io/peek/reference/pk_fit_occupancy.md)
  : Fit single-season occupancy to a detection history
- [`pk_fit_overlap()`](https://newgraphenvironment.github.io/peek/reference/pk_fit_overlap.md)
  : Estimate how much two species' daily activity overlaps
- [`pk_fit_removal()`](https://newgraphenvironment.github.io/peek/reference/pk_fit_removal.md)
  : Fit a removal model to catches from repeated passes
- [`pk_fit_richness()`](https://newgraphenvironment.github.io/peek/reference/pk_fit_richness.md)
  : Estimate how many species a community holds, and how complete the
  survey is

## The fit object

What every fit returns, its tables, and predictions from it.

- [`predict(`*`<pk_fit>`*`)`](https://newgraphenvironment.github.io/peek/reference/pk_fit.md)
  [`print(`*`<pk_fit>`*`)`](https://newgraphenvironment.github.io/peek/reference/pk_fit.md)
  : The fit object: its tables, and predictions from it

## Simulate

Simulate surveys from known values.

- [`pk_sim_multiscale()`](https://newgraphenvironment.github.io/peek/reference/pk_sim_multiscale.md)
  : Simulate a multi-scale occupancy survey from known values
- [`pk_sim_occupancy()`](https://newgraphenvironment.github.io/peek/reference/pk_sim_occupancy.md)
  : Simulate an occupancy survey from known values
- [`pk_sim_overlap()`](https://newgraphenvironment.github.io/peek/reference/pk_sim_overlap.md)
  : Simulate two species' detection times from known activity patterns
- [`pk_sim_removal()`](https://newgraphenvironment.github.io/peek/reference/pk_sim_removal.md)
  : Simulate a removal survey from known values
- [`pk_sim_richness()`](https://newgraphenvironment.github.io/peek/reference/pk_sim_richness.md)
  : Simulate which species a survey detected, from a community of known
  size

## Diagnose

Check a fit before it is read.

- [`pk_diag_boundary()`](https://newgraphenvironment.github.io/peek/reference/pk_diag_boundary.md)
  : Check whether an estimate sits on a boundary
- [`pk_diag_convergence()`](https://newgraphenvironment.github.io/peek/reference/pk_diag_convergence.md)
  : Check that a fit converged
- [`pk_diag_gof()`](https://newgraphenvironment.github.io/peek/reference/pk_diag_gof.md)
  : Check goodness of fit by simulation
- [`pk_diag_sample()`](https://newgraphenvironment.github.io/peek/reference/pk_diag_sample.md)
  : Check that the data can inform the estimates
