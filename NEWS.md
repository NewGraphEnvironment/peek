# peek 0.0.0.9000 (development version)

- Package scaffold: structure, checks, CI and citation, with no functions yet (#1).
- Naming scheme: exported functions are `pk_<family>_<detail>`, with seven families (`records`, `events`, `effort`, `history`, `fit`, `sim`, `diag`), and a test fails on an export off the scheme (#7).
- Single-season occupancy, the first model: simulate a survey from known values, fit it, and read the estimates with the checks that say whether they can be trusted. The fit is tested on every build against simulated surveys, and [an article](https://newgraphenvironment.github.io/peek/articles/occupancy.html) shows how close it comes and where it breaks (#3).
- The detection-record table and the steps after the read: `pk_records_check()` says whether a data frame is the table and lists every problem at once, `pk_events_group()` groups detections into independent events, `pk_effort_tally()` counts effort by visit, day or week, and `pk_history_build()` builds the history `pk_fit_occupancy()` takes. [An article](https://newgraphenvironment.github.io/peek/articles/records.html) walks a simulated survey through them. No reader for a file format is included (#2).
