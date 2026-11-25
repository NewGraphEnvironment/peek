# records_fdis_compare logs

Written by `data-raw/records_fdis_compare.R` (peek#26), which reads knowledge's per-pass
electrofishing files with `pk_records_fdis()`, first for every kept pass in the province and
then cut to one watershed group, and compares the group's table with the pass tables peeking
built from the raw export. Every difference is counted under a named cause, and the run ends
with an error on one it cannot name.

Each log records the sha256 of every input, the commit of peek and the version of knowledge
it ran with. They are kept as the record of each comparison, not accumulated by accident.

Naming: `yyyymmdd_i<N>_records_fdis_compare_<group>.txt` (`i<N>` on a feature branch), from
2026-11-25: the date is UTC at the run's start.
