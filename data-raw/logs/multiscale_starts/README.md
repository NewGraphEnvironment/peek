# The two starts of a multi-scale fit

Logs of the scan of where the two searches of `pk_fit_multiscale()` end apart, on surveys with
theta near 1.

- **What produced these.** `data-raw/multiscale_starts.R` (peek#89): 24 settings of theta, psi
  and p at 80 sites, 4 samples and 3 replicates, 25 surveys each from one seed; both searches of
  every survey, held to the fit's own, and how often each start ended more than 0.001 ahead, how
  many of the fits kept from the data's start failed no check, and the optimiser's code from zero
  where the data's start was ahead. It writes no bundle: the log is the record, and the counts
  `research/recovery_search.md` ("Multi-scale occupancy: the two starts") and `research/bayesian_alignment_multiscale.md`
  (`two_starts`) quote are its.
- **The filename.** `yyyymmdd_i<N>_multiscale_starts_scan.txt`: the UTC date the run started,
  the issue of the branch it ran on (none on the default branch), the script, and what it counts.
  A second run on one day carries a sequence number after the issue.
- **Why they are kept.** Each is the contemporaneous record of a measurement: the commit and
  machine it ran on and every count the pages quote. They are evidence, not leftovers.

Naming: `yyyymmdd_i<N>_noun_verb-detail_target.ext` from 2026-11-27, the first file here.

`20261127_i92_multiscale_starts_scan.txt` is the first run, at `656be18`, beside the samples
script's evidence run; `_02_` is the run at `962c446`, beside the bundles' runs: the same counts,
line for line.
