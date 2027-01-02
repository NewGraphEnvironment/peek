# records_weir_compare logs

Written by `data-raw/records_weir_compare.R` (peek#193), which reads the published hourly video counts of
the Andreafsky River weir with `pk_records_weir()` and compares its detections with the camera-trap tables
made from the same file without peek, by hour, code and count, and the rest with the counts measured while
the reader was planned. It then runs the help page's correction of the file's seven dates and holds what that
gives. The run ends with an error on any difference.

Each log records the sha256 of both inputs and the commit of peek it ran with. They are kept as the record
of each comparison, not accumulated by accident.

Naming: `yyyymmdd_i<N>_records_weir_compare_andreafsky.txt` (`i<N>` on a feature branch), from
2027-01-02: the date is UTC at the run's start.
