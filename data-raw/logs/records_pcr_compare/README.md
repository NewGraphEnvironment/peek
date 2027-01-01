# records_pcr_compare logs

Written by `data-raw/records_pcr_compare.R` (peek#27), which reads two published eDNA surveys with
`pk_records_pcr_wide()` and `pk_records_pcr_long()` and compares each with the array the script that
fitted it builds from the same file, cell for cell, and with the counts that script asserts. The run
ends with an error on any difference.

Each log records the sha256 of both inputs, the commit of peek and the version of readxl it ran
with. They are kept as the record of each comparison, not accumulated by accident.

Naming: `yyyymmdd_i<N>_records_pcr_compare_<surveys>.txt` (`i<N>` on a feature branch), from
2027-01-01: the date is UTC at the run's start.
