# peek 0.0.0.9000 (development version)

- Package scaffold: structure, checks, CI and citation, with no functions yet (#1).
- Naming scheme: exported functions are `pk_<family>_<detail>`, with seven families (`records`, `events`, `effort`, `history`, `fit`, `sim`, `diag`), and a test fails on an export off the scheme (#7).
- Single-season occupancy, the first model: simulate a survey from known values, fit it, and read the estimates with the checks that say whether they can be trusted. The fit is tested on every build against simulated surveys, and [an article](https://newgraphenvironment.github.io/peek/articles/occupancy.html) shows how close it comes and where it breaks (#3).
- The recovery log says what ran: a check no fit ran is logged as not run rather than as one that never failed, and the logged run refuses when a standard design has a fit that raised an error (#22).
- A fit at a boundary no longer reports a standard error and interval it cannot measure: an estimate the boundary check flags keeps its value and has `NA` for `se`, `lower` and `upper`, in `fit$estimates` and from `predict()`. With covariates the check also reads every fitted value (`boundary_fitted`), so it flags a covariate that splits the sites and a factor level where the species was always found, and `predict()` returns such a value with no interval (#19).
- Was it here? An occupancy fit now carries, at `fit$states$site`, the probability that each site holds the species given what its visits showed, with an interval: 1 at a site with a detection, and lower than occupancy at a site with none (#20).
