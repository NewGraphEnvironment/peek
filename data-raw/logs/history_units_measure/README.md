# history_units_measure logs

Written by `data-raw/history_units_measure.R`, which reads a Wildlife Insights bundle with
`pk_records_wi()`, with the fixes file's rows for it (the log counts them), makes units larger
than a deployment with `pk_history_units()`, holds them to the first user's report's own units
piece for piece, builds weekly histories with `pk_history_build()` and fits each with
`pk_fit_occupancy()`. It stops unless every detection and every day out is kept.

| logs | what they measure |
|---|---|
| `20261215_i79_*` | the units, and the weeks kept at `min_share` 0, 1/2 and 1, on the cameras' days (no offset given) |
| `20261224_i130_*` | the same units read with the cameras' offset: weeks on UTC days, on the cameras' days and from each site's own start, each fitted with every week, with weeks out at least half, and with log days out on detection; stops unless `pk_history_days()` agrees with each history |

Each log records the sha256 of every input (by file name, never by path) and the commit of
peek it ran with. `research/histories.md`, "The cameras' clock" and "Units larger than a
deployment, and short visits", quotes their numbers. The two camera surveys are the first
user's; the example is the bundle the package ships.

Naming: `yyyymmdd_i<N>_history_units_measure_<dataset>.txt` (`i<N>` on a feature branch), from
2026-12-15: the date is UTC at the run's start.
