# The site by site goodness-of-fit statistic for removal

Logs of how often each candidate goodness-of-fit statistic for `pk_fit_removal()` rejects at
0.05 on the goodness-of-fit scenarios, and of the statistic chosen from that.

- **What produced these.** `data-raw/removal_gof_choose.R` simulates 1,000 surveys of each of
  `recovery_gof_removal()`'s five scenarios, fits each and checks it against 99 surveys simulated
  from its fit, reading the pooled statistic and two that keep the sites apart on the same
  surveys. It prints each share rejected with its Monte Carlo error, then the statistic that
  `recovery_gof_choose_removal()` takes from that table. From its second run it also writes
  `inst/vignette-data/gof_removal.rds`, which the model's article and the tests read.
- **The question it answers.** Which statistic that keeps sites apart a removal fit carries
  beside the pooled one (peek#105). The candidates and the rule were written at peek#109's gate
  before the first run.
- **The filename.** `yyyymmdd_i<N>_removal_gof_choose.txt`: the UTC date the run started, the
  issue of the branch it was made on, and the script.
- **Why they are kept.** Each is the contemporaneous record of a measurement: the commit it
  ran at, the machine, and every number `research/recovery_removal.md` states from it.

Naming: `yyyymmdd_i<N>_noun_verb-detail.ext` from 2026-12-02, the first file here.

`20261202_i109_` is the first run, on the Apple M1 Max, before the statistic was written into
`R/` and before the script wrote a bundle: it chose `chisq_sites`, by the rule's last step.
