# records_fdis_compare logs

Written by `data-raw/records_fdis_compare.R` (peek#26), which reads knowledge's per-pass
electrofishing files with `pk_records_fdis()`, first for every kept pass in the province and
then cut to one watershed group, and compares the group's table with the pass tables the owner
built from the raw export. Every difference is counted under a named cause, and the run ends
with an error on one it cannot name.

Each log records the sha256 of every input, the commit of peek and the version of knowledge
it ran with. They are kept as the record of each comparison, not accumulated by accident.

Naming: `yyyymmdd_i<N>_records_fdis_compare_<group>.txt` (`i<N>` on a feature branch), from
2026-11-25: the date is UTC at the run's start.

On 2026-11-29 (#103) the script's names for the owner's tables changed (its environment variable, named for the first-user repo, is now
`OWNER_TABLES_DIR`, and its printed labels say "the owner's tables"), and the lines of the
2026-11-25 log that printed the old labels were reworded to match; every count and sha256 is as
that run printed it.
