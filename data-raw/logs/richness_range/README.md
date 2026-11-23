# The range of sizes the richness estimate is held to

Logs of how close `pk_fit_richness()` comes to the number of species a survey was simulated
from, at each number of units, and of the range of sizes chosen from that.

- **What produced these.** `data-raw/richness_range.R` simulates 2,000 surveys of each of four
  spreads of detection among species at 60, 100, 150, 250, 400, 600, 1,000 and 2,000 units,
  one visit a site, and fits each. It prints, for each spread and size, how far richness's
  mean estimate is from the truth as a share of it, how often its interval holds the truth,
  and how far the coverage estimate's mean is from the surveys' own coverage, then the range
  `recovery_range_choose()` takes from the camera spread's rows. It writes
  `research/recovery_range.csv` and `inst/vignette-data/range_richness.rds`, which the model's
  article reads.
- **The question it answers.** From how many units the estimate meets the bar a count is held
  to, on a spread of detection like a camera-trap survey's (peek#14). The spreads, the sizes
  and the rule were shown to the owner and written before the first run.
- **The filename.** `yyyymmdd_i<N>_richness_range_floor.txt`: the UTC date the run started,
  the issue of the branch it was made on, the script, and the quantity it chooses.
- **Why they are kept.** Each is the contemporaneous record of a measurement: the commit it
  ran at, the machine, and every number `research/recovery.md` states from it. They are
  evidence, not leftovers.

Naming: `yyyymmdd_i<N>_noun_verb-detail_target.ext` from 2026-11-23, the first file here.

A sequence segment (`_02_`) tells the runs of one day apart: `20261123_i14_` is the run on the
Apple M1 Max that chose the range, made before the designs were fixed, and `20261123_i14_02_`
the same made again once the rule, the designs and the sample check's rows were in the code.
Their cells are the same number for number, and both chose 600 to 2,000 units. The first
prints a share for a check, `seen_once`, that the fit has since dropped.
