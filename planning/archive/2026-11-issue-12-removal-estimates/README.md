## Outcome

Removal, peek's third model, for catches on repeated passes through a closed site: `pk_sim_removal()`,
`pk_fit_removal()` (capture probability shared by every site, abundance at each, its checks and the
goodness-of-fit methods), `pk_history_build(count = TRUE)`, five recovery designs run live, 52
mutation rows, a logged run on the M4 Max, a section of `research/recovery.md` and an article
(`vignettes/removal.Rmd`). The pattern carried a count for the first time: abundance rows in
`fit$estimates`, the boundary check reading only probabilities, a flagged p blanking every abundance's
interval, and the recovery bar holding a count to 5% of its truth with Monte Carlo error taken over
surveys. Three things the gate's plan had wrong were found by measurement and decided by the owner by
question: N at each site as a parameter beside p biases p (the conditional likelihood replaced it); a
continuous interval on log(N − T) cannot hold N = T (widened to whole fish); and its first-order spread
blew up at high p (Chao 1987's form). The rule's catch floor came from Hedger et al. 2013's restatement
of Riley & Fausch (1992). Follow-up #52 reads the model against the two books.

## Measurement

- **The likelihood** (prototype, `findings.md`): with N at each site as a parameter, p averaged 0.447
  where the truth is 0.4 (30 sites, 3 passes, N 40) and 0.498 at N 20; the conditional likelihood gave
  0.399. BFGS from zero ran to p near 0 on 10 of 1,000 surveys; `optimize()` did not. The conditional
  fit equals FSA's Seber2 and Seber3 on one site exactly, and `multinomPois()`'s p, its standard error
  and lambda to 1e-5.
- **The interval:** continuous, it covered 0.33 at four passes and p 0.7; widened to whole fish, 1.00.
  The first-order spread put the upper end at 4,260 where 30 sites caught 40, 4, 0 (4.6e9 at p 0.95);
  Chao's, 46. Coverage on the standard designs moved from 0.970 / 1.000 / 0.978 to 0.965 / 1.000 / 0.972
  (1,000 surveys).
- **The logged run** (2,000 surveys a design, `research/recovery.md`, "Removal"): every standard design
  meets the bar, every verdict at least 9.1 Monte Carlo errors inside its line; p within 0.0005 of the
  truth and abundance within 0.15%. Two passes at p 0.2 leave the catch flat in 0.130 of fits, all
  flagged; a p that falls by pass puts abundance 12.6% low, seen only by goodness of fit, which rejects
  0.115 of such surveys against 0.045 where the model holds.
- **The logged runs side by side:** occupancy, multi-scale, removal and the samples run in separate
  clones on the M4 Max took 36 minutes, against about 52 one after another; occupancy's and multi-scale's rows
  came back identical in every earlier column of all six CSVs.
- **The mutation table:** 388 of 388 noticed at `22c0a06` in 3 hours 37 minutes, 316 of 328 tests red;
  two rows added for the two removal tests none reached, both noticed by id. Two earlier starts were
  stopped: a rewrap (`524ae86`) left one row with a single string, and another row's replacement did not
  parse, and the script counted both as noticed. Review rounds 4 and 5 found them; the script now
  refuses both shapes before it runs.
- **Code review:** five rounds, ended on round 5's enumeration (`review-verdict.md`); rounds 2 and 4 each
  found a defect inside earlier work (a cancellation at ten passes, the broken row).

## Evidence

- `data-raw/logs/recovery_run/20261122_i12_*`: the three logged runs, the full mutation table and the
  by-id run of the two later rows.
- `data-raw/logs/multiscale_samples/20261122_i12_*` and `data-raw/logs/bayesian_alignment/20261122_i12_*`.
- `research/recovery.md`, "Removal"; `research/recovery*.csv`; `research/dependencies.md`.

Closed by: the PR for branch `12-removal-estimates-for-electrofishing-pas`
