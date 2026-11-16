# peek 0.0.0.9000 (development version)

- Package scaffold: structure, checks, CI and citation, with no functions yet (#1).
- Naming scheme: exported functions are `pk_<family>_<detail>`, with seven families (`records`, `events`, `effort`, `history`, `fit`, `sim`, `diag`), and a test fails on an export off the scheme (#7).
- Single-season occupancy, the first model: simulate a survey from known values, fit it, and read the estimates with the checks that say whether they can be trusted. The fit is tested on every build against simulated surveys, and [an article](https://newgraphenvironment.github.io/peek/articles/occupancy.html) shows how close it comes and where it breaks (#3).
- The recovery log says what ran: a check no fit ran is logged as not run rather than as one that never failed, and the logged run refuses when a standard design has a fit that raised an error (#22).
