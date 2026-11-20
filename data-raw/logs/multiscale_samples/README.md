# Occupancy by the samples taken at a site

Logs of what `pk_fit_multiscale()` estimates occupancy to be as the samples at a site go from
one to five, and where only some sites have more than one.

- **What produced these.** `data-raw/multiscale_samples.R` simulates surveys with 3 replicates
  of each sample, occupancy 0.5 and detection in a replicate 0.6, fits each, and prints a line a
  kind of survey: the mean estimate of occupancy with its Monte Carlo standard error, the 5%
  and 95% points of the estimates, the coverage of the interval, and the share of fits with a
  failed check and with no interval.
- **The questions it answers.** Whether a survey at the floors of the rule for a standard
  design meets the bar the standard designs are held to (no recovery design sits at those
  floors), and how much a second, a third and a fifth sample at a site buy (peek#11).
- **The filename.** `yyyymmdd_multiscale_samples_occupancy.txt`: the UTC date the run started,
  the script, and the quantity it reports.
- **Why they are kept.** Each is the contemporaneous record of a measurement: the commit it
  ran at, the machine, and every number `research/recovery.md` states from it. They are
  evidence, not leftovers.

`20261120_multiscale_samples_occupancy.txt` is the first run. `20261120_02_` is the run the
article's bundle (`inst/vignette-data/samples_multiscale.rds`) is from: the same surveys, made
again once the script wrote the bundle and refused an uncommitted tree.

Naming: `yyyymmdd_noun_verb-detail_target.ext` from 2026-11-20, the first file here.
