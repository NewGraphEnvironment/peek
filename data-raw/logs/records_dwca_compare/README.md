# records_dwca_compare logs

Written by `data-raw/records_dwca_compare.R` (peek#28), which reads two published Darwin Core
archives of baited video with `pk_records_dwca()` and compares them, row by row on a key, with the
camera-trap tables the first user reads now, built from the same archives by another script. Every
difference is counted under a named cause, and the run ends with an error on one it cannot name.

Each log records the sha256 of every input (by file, never by path) and the commit of peek it ran
with. They are kept as the record of each comparison, not accumulated by accident.

Naming: `yyyymmdd_i<N>_records_dwca_compare_<dataset>.txt` (`i<N>` on a feature branch), from
2027-01-01: the date is UTC at the run's start.

`yyyymmdd_i<N>_records_dwca_random.txt` is from `data-raw/records_dwca_random.R`, which draws archives whose drops
are known, each fact written a random way, and fails on a table that is not the truth. A line a seed: how many were
read as they are, how many stopped, how many were wrong. To show it can fail, two defects were planted in a copy
(each record's time set to its event's start, each event's end an hour late): 27 and 328 wrong of 834.
