# dependencies_measure logs

Written by `data-raw/dependencies_measure.R`, which measures every candidate dependency in
`data-raw/dependencies_candidates.csv` and writes `research/dependencies.csv` (peek#7).

Each log is one run: the candidates in order, every read that failed and why, the commits
counted as organisation-wide sweeps by day, and the last-push days of any organisation with
three or more candidates. They are kept as the record of what each survey could and could not
read on its day. A re-run on the same day overwrites that day's log.

Naming: `yyyymmdd_dependencies_measure_candidates.txt`, from 2026-11-15.
