# The interval of the overlap estimate

Logs of how often each of three bootstrap intervals of `pk_fit_overlap()`'s estimate covers
the truth, on the standard designs, and of the one kept.

- **What produced these.** `data-raw/overlap_interval.R` runs every standard design, 2,000
  surveys each, fits each survey once and reads three intervals from that fit's resamples: the
  resamples' quantiles, those reflected about the estimate, and those moved by the bootstrap's
  own bias. It prints each interval's coverage on each design with its Monte Carlo standard
  error and mean width, one design again at 999 resamples, and the interval that
  `recovery_interval_choose()` keeps. It writes `research/recovery_interval.csv` and
  `inst/vignette-data/interval_overlap.rds`, which the model's article reads.
- **The question it answers.** Which interval a fit should report (peek#13). The three
  candidates and the rule were written at the plan gate, before any was measured.
- **The filename.** `yyyymmdd_i<N>_overlap_interval_coverage.txt`: the UTC date the run
  started, the issue of the branch it was made on, the script, and the quantity it reports.
- **Why they are kept.** Each is the contemporaneous record of a measurement: the commit it
  ran at, the machine, and every number `research/recovery_overlap.md` states from it. They are
  evidence, not leftovers.

Naming: `yyyymmdd_i<N>_noun_verb-detail_target.ext` from 2026-11-22, the first file here.

A sequence segment (`_02_`) tells the runs of one day apart: `20261122_i13_` is the run on the
Apple M1 Max that chose the interval, and `20261122_i13_02_` the one made again on the Apple
M4 Max, with the final code. Both chose the same.

`20261123_i14_` is the run made again on the Apple M4 Max on peek#14's branch, which edits a
file every model's recovery code rests on (`R/recovery.R`): the same choice, and
`research/recovery_interval.csv` byte for byte as it was.

`20261125_i68_` is the run made again on the Apple M4 Max on peek#68's branch at `867fa09`,
which edits a file every model's recovery code rests on (`R/utils.R`): the same choice, and
`research/recovery_interval.csv` byte for byte as it was. Which run the bundle is from is in the bundle itself
(`built$commit`, `built$date`): it is rebuilt after every change to the estimator's sources or
the script, so no line here names it.
