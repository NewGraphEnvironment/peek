# The smoothing of the overlap estimator

Logs of how far `pk_fit_overlap()`'s large-sample estimator sits from the truth, on average,
as its kernel is made sharper, and of the smoothing and the detections floor chosen from that.

- **What produced these.** `data-raw/overlap_smoothing.R` simulates 1,000 surveys of each of
  45 pairs of activity patterns at 100, 200 and 400 detections of each species, and estimates
  every survey at four values of c, the multiplier of the kernel's concentration. It prints,
  for each size and c, the pair with a true overlap from 0.4 to 0.8 whose mean estimate is
  furthest from its truth, then the c and the floor that `recovery_smoothing_choose()` takes
  from that table. It writes `research/recovery_smoothing.csv` and
  `inst/vignette-data/smoothing_overlap.rds`, which the model's article reads.
- **The question it answers.** Which smoothing puts the estimator's mean within the bar, and
  from how many detections (peek#13). The patterns, the sizes, the values of c and the rule
  were written before the first run.
- **The filename.** `yyyymmdd_i<N>_overlap_smoothing_bias.txt`: the UTC date the run started,
  the issue of the branch it was made on, the script, and the quantity it reports.
- **Why they are kept.** Each is the contemporaneous record of a measurement: the commit it
  ran at, the machine, and every number `research/recovery_overlap.md` states from it. They are
  evidence, not leftovers.

Naming: `yyyymmdd_i<N>_noun_verb-detail_target.ext` from 2026-11-22, the first file here.

A sequence segment (`_02_`) tells the runs of one day apart: `20261122_i13_` is the run on the
Apple M1 Max that chose the smoothing and the floor, and `20261122_i13_02_` the one made again
on the Apple M4 Max, with the final code. Both chose the same.

`20261123_i14_` is the run made again on the Apple M4 Max on peek#14's branch, which edits a
file every model's recovery code rests on (`R/recovery.R`): the same choice, and
`research/recovery_smoothing.csv` byte for byte as it was.

`20261125_i68_` is the run made again on the Apple M4 Max on peek#68's branch at `867fa09`,
which edits a file every model's recovery code rests on (`R/utils.R`): the same choice, and
`research/recovery_smoothing.csv` byte for byte as it was. Which run the bundle is from is in the bundle itself
(`built$commit`, `built$date`): it is rebuilt after every change to the estimator's sources or
the script, so no line here names it.
