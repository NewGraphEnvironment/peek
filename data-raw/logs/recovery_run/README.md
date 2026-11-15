# Recovery runs

Logs of the runs that show a fit recovers the values a survey was simulated from, and that the
tests which hold that would notice if it did not.

- **What produced these.** `data-raw/recovery_run.R <model>` simulates every design of a model
  2,000 times, fits each survey, and prints bias, interval coverage and the share of fits each
  check flagged; for occupancy it also prints how often the goodness-of-fit check rejects. It
  writes `research/recovery.csv`, `research/recovery_flags.csv`, `research/recovery_gof.csv` and
  the bundle a model's article reads. `data-raw/recovery_mutate.R` restores one defect at a
  time in a copy of the package and prints whether the tests noticed it.
- **The filename.** `yyyymmdd_recovery_<run or mutate>_<model>.txt`: the UTC date the run
  started, which script, and the model. A second run on one day carries a sequence number after
  the date.
- **Why they are kept.** Each is the contemporaneous record of a measurement: the commit it
  ran at, the versions, and every number `research/recovery.md` states. They are evidence, not
  leftovers.

Naming: `yyyymmdd_noun_verb-detail_target.ext` from 2026-11-15, the first file here.
