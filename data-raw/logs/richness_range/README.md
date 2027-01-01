# The range of sizes the richness estimate is held to

Logs of how close `pk_fit_richness()` comes to the number of species a survey was simulated
from, at each number of units, and of the range of sizes chosen from that.

- **What produced these.** `data-raw/richness_range.R` simulates 2,000 surveys of each of four
  spreads of detection among species at 60, 100, 150, 250, 400, 600, 1,000 and 2,000 units,
  one visit a site, and fits each. It prints, for each spread and size, how far richness's
  mean estimate is from the truth as a share of it, how often its interval holds the truth,
  and how far the coverage estimate's mean is from the surveys' own coverage, then the range
  `recovery_range_choose()` takes from the camera spread's rows. Beside those it measures the
  two intervals of iNEXT's that a fit does not report: its interval for richness, on the same
  surveys, and its interval for the sample coverage, on 500 surveys at each of three sizes. It
  writes `research/recovery_range.csv`, `research/recovery_range_theirs.csv` and
  `inst/vignette-data/range_richness.rds`, which the model's article reads.
- **The question it answers.** From how many units the estimate meets the bar a count is held
  to, on a spread of detection like a camera-trap survey's (peek#14). The spreads, the sizes
  and the rule were shown to the owner and written before the first run.
- **The filename.** `yyyymmdd_i<N>_richness_range_floor.txt`: the UTC date the run started,
  the issue of the branch it was made on, the script, and the quantity it chooses.
- **Why they are kept.** Each is the contemporaneous record of a measurement: the commit it
  ran at, the machine, and every number `research/recovery_richness.md` states from it. They are
  evidence, not leftovers.

Naming: `yyyymmdd_i<N>_noun_verb-detail_target.ext` from 2026-11-23, the first file here.

A sequence segment (`_02_`) tells the runs of one day apart: `20261123_i14_` is the run on the
Apple M1 Max that chose the range, made before the designs were fixed, and `20261123_i14_02_`
the same made again once the rule, the designs and the sample check's rows were in the code.
`20261123_i14_03_` is the run once the script also measured iNEXT's own two intervals: its
interval for richness on every cell, and its interval for the sample coverage on a second,
smaller run drawn afterwards from another seed. The three runs' cells are the same number for
number, and all chose 600 to 2,000 units. The first prints a share for a check, `seen_once`,
that the fit has since dropped. `20261123_i14_04_` is the run made again on the Apple M4 Max,
with the final code: the same choice, and both CSVs byte for byte the third run's.

`20261125_i68_` is the run made again on the Apple M4 Max on peek#68's branch at `867fa09`,
which edits a file every model's recovery code rests on (`R/utils.R`): the same choice, and
both CSVs byte for byte as they were. Which run the bundle is from is in the bundle itself
(`built$commit`, `built$date`): it is rebuilt after every change to the estimate's sources or
the script, so no line here names it.
