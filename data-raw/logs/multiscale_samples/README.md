# Occupancy by the samples taken at a site

Logs of what `pk_fit_multiscale()` estimates as the samples at a site go from two to five, and
where only some sites have more than one.

- **What produced these.** `data-raw/multiscale_samples.R` builds each kind of survey as a
  recovery design (3 replicates of each sample, occupancy 0.5, detection in a replicate 0.6)
  and runs it through the package's harness, `recovery_run()`, 10,000 surveys a kind. It prints
  a line a kind: where the survey sits against the rule for a standard design, the bias and
  coverage of occupancy, the 5% and 95% points of its estimates, the share of fits with a
  failed check, the site state's bias and calibration, and whether the survey meets what a
  standard design is held to. It writes the same table to
  `inst/vignette-data/samples_multiscale.rds`, which the model's article reads.
- **The questions it answers.** Whether a survey at the floors of the rule for a standard
  design meets the bar the standard designs are held to (no recovery design sits at those
  floors), and how much a second, a third and a fifth sample at a site buy (peek#11).
- **The filename.** `yyyymmdd_multiscale_samples_occupancy.txt`: the UTC date the run started,
  the script, and the quantity it reports first. A sequence segment (`_02_`) tells the runs of
  one day apart.
- **Why they are kept.** Each is the contemporaneous record of a measurement: the commit it
  ran at, the machine, and every number `research/recovery.md` states from it. They are
  evidence, not leftovers.

`20261121_` is the run the bundle is from, made again because the model's sources changed
(peek#21's `gof_skip`): its table is the one `20261120_04_` printed, which `research/recovery.md`
cites. `_03_` is the same
surveys without the margin of each verdict from its line. The two before that
are the script before it used the harness: its own tally of occupancy alone, with 2,000
surveys for the kinds where few samples carry the DNA. They are kept because they put one
kind of survey inside the bar that 10,000 surveys and the site state put outside it
(`research/recovery.md`, "A first measurement, kept").

Naming: `yyyymmdd_noun_verb-detail_target.ext` from 2026-11-20, the first file here.
From 2026-11-22 a log made on a feature branch carries its issue as `i<N>` after the date
(`20261122_i12_…`), so two branches logging one run on one day do not collide; earlier files
are not renamed.

`20261123_i14_multiscale_samples_occupancy.txt` is the run made again on the Apple M4 Max on
peek#14's branch, which edits a file every model's recovery code rests on (`R/recovery.R`).
