# Fit time of a multi-scale fit

Logs of how long `pk_fit_multiscale()` takes as the samples at a site grow, beside
`unmarked::goccu()` on the same surveys.

- **What produced these.** `data-raw/multiscale_time.R` draws surveys of 39 sites and 6
  replicates with 8, 12, 16 and 23 samples at every site, and one with 1 to 23 samples a site
  (the `goby_like` recovery design), and times a fit of each: peek's as the median of 20, and
  `goccu()`'s once, wherever the installed unmarked can run it. It prints how far the two fits
  are apart where both ran.
- **The question it answers.** Whether peek's own likelihood was needed: `goccu()` of unmarked
  1.5.2 and before sums over 2^samples patterns, so the log shows where it stops being usable.
  A run under a later unmarked is also the comparison at 23 samples that the test
  suite skips until then (peek#11).
- **The filename.** `yyyymmdd_multiscale_time_goccu.txt`: the UTC date the run started, the
  script, and what peek's fit is timed beside.
- **Why they are kept.** Each is the contemporaneous record of a measurement: the commit it
  ran at, the versions of R and unmarked, and every time `research/recovery_multiscale.md` states. They
  are evidence, not leftovers.

Naming: `yyyymmdd_noun_verb-detail_target.ext` from 2026-11-18, the first file here.
