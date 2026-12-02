## Outcome

Backlog move 6 (#71) asked how the inputs of overlap and richness come from the detection-record
table. Its gate (owner, 2026-12-01) split it: this branch settles the shape for all three members
(functions of their own in the `history` family; `pk_history_build()` unchanged) and builds #55,
`pk_history_times()`. #79 and then #59 follow as their own pull requests, with the decisions in
their bodies. `pk_history_times()` turns UTC instants and a sites table of positions into each
taxon's times of day in radians, anchored to sunrise and sunset by average anchoring (Vazquez et
al. 2019), the default, or by mean solar time; sunrise and sunset are NOAA's equations, written in
the file, with activity as the oracle only (`research/dependencies.md` rules it out as
unmaintained). The plan review's blocker was that average anchoring maps onto the mean anchors,
not pi/2, so the rows the means are taken over had to be named: every timed detection in the
survey, one per event. Neither work's PDF could be had by script, so both were added to the group
library with a note holding the abstract and read from that (`research/records.md`, "Times of day
from records"). Six review rounds: rounds 1 to 3 found claims written from the method's idea rather
than the code (prose of the sun's pass and the night interval, numeric site codes, encoding), and
rounds 4 and 5 each found a defect inside the fix before it (`enc2utf8()` writes escapes in a C
locale; the output order went untested once groups kept input order), so the loop ended on an
enumeration. The same encoding defect in the older steps after the read is #118. A host name in a
progress note was folded into its commit before the first push.

## Measurement

- Sunrise and sunset: within 0.003 minutes of suntools 1.1.0 (an independent NOAA implementation)
  at four places and dates; taking the sun at noon alone, not again at each event, put the
  equinox's sunrise at 49 degrees 0.52 minutes off, which is why the second pass exists.
  activity's coarser approximation is within 9.6 minutes of ours over the test's grid.
- Whole suite at the function's first commit: 565 tests, 0 failed, 1 skipped (goccu at 23
  samples), 31 minutes on this machine. The bundle tests ran under the bundles' R: no model's
  digest moved, so no logged run was owed.
- Mutation rows for the new file and `records_steps`: 32 of 32 noticed; every test of
  `test-pk_history_times.R` is turned red by at least one row.
- The alignment check: PASS.

## Evidence

`data-raw/logs/recovery_run/20261202_i71_*` and `data-raw/logs/bayesian_alignment/20261202_i71_*`.
Both logs name the commit they ran at before the host fold; `progress.md` maps each to its commit
now.

## Owed

- Once the owner adds the two PDFs to the group library: read Vazquez et al. (2019)'s methods for the rows its mean anchors are taken over and the anchoring's formula, read both works' rows against their pages, and run `data-raw/references_check.R`.
- #79's PR, then #59's: each its own `/planning-init`, from the decisions now in their bodies.

Closed by: the pull request for branch 71-backlog-move-6-estimator-inputs-from-rec
