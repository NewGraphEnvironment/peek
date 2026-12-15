# history_units_measure logs

Written by `data-raw/history_units_measure.R` (peek#79), which reads a Wildlife Insights bundle
with `pk_records_wi()`, with the fixes file's rows for it (the log counts them), makes units larger than a deployment with
`pk_history_units()`, holds them to the first user's report's own units piece for piece, and
builds weekly histories with `pk_history_build()` at `min_share` 0, 1/2 and 1, each fitted with
`pk_fit_occupancy()`. It stops unless every detection and every day out is kept.

Each log records the sha256 of every input (by file name, never by path) and the commit of
peek it ran with. `research/records.md`, "Units larger than a deployment, and short visits",
quotes its numbers.

Naming: `yyyymmdd_i<N>_history_units_measure_<dataset>.txt` (`i<N>` on a feature branch), from
2026-12-15: the date is UTC at the run's start.
