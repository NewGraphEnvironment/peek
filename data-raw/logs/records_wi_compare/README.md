# records_wi_compare logs

Written by `data-raw/records_wi_compare.R` (peek#25), which reads a Wildlife Insights bundle
with `pk_records_wi()`, its fixes applied, and compares it with the four tables the first
user's camera report reads now, built from the same bundle by an earlier, untested reader.
The comparison is made by the bundle's deployment. Every difference is counted under a named
cause, and the run ends with an error on one it cannot name.

Each log records the sha256 of every input (by file name, never by path) and the commit of
peek it ran with. They are kept as the record of each comparison, not accumulated by accident.

Naming: `yyyymmdd_i<N>_records_wi_compare_<dataset>.txt` (`i<N>` on a feature branch), from
2026-11-25: the date is UTC at the run's start.
