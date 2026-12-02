# Backlog move 11: removal's statistic that keeps sites apart, and multi-scale above 0.5 (#109)

## Outcome

Two batches, one pull request. **Removal (#105):** `pk_diag_gof()` now gives a row for each
statistic a model names (`gof_checks()`, one bootstrap for all, a reason that may stop one row),
and a removal fit has `gof_sites`, a chi-square taken site by site, beside the pooled `gof` (the
owner chose "beside" at the gate, after a plain-language example of what each check sees). It was
chosen over a mean-pass statistic by a rule written before its run
(`recovery_gof_choose_removal()`, `data-raw/removal_gof_choose.R`, which writes a bundle a test
holds the package's statistic to). It runs at two passes, where `gof` cannot. **Multi-scale
(#102):** the rule gains a floor on site detection that rises with occupancy (the owner's choice of
form, before any run), read by a rule written before the samples run, and one reader of the rule,
`recovery_in_rule_multiscale()`, replaces six inline copies. Learned: a second statistic in a check
every model shares costs every bundle, and reading every statistic on one set of simulated
surveys kept every other number identical; a comparison script that skipped keys still said
"every number identical"; a rule's step is shown red only by a case that reaches it; and in prose,
a description of a rule lives in several copies, so a fix to one is checked against all
(`research/lessons.md`).

## Measurement

- **The site by site statistic** (200 surveys a scenario, 99 simulated, M4 Max): rejects 0.035
  where the model holds (pooled 0.045), 1.000 where p differs among sites (pooled 0.180), 0.070
  where p falls by pass (pooled 0.115); at two passes 0.020 and 0.885 (pooled not run). The choosing
  run, 1,000 surveys a scenario: both candidates eligible (line 0.0638) and tied at both powers, so
  the rule's last step took the per-site chi-square. Every pooled number is the one `main` had.
- **The floor above 0.5** (10,000 surveys a kind, M4 Max): 0.96 at occupancy 0.6 and 0.98 at 0.7,
  every cell at and above each floor inside by 7.0 Monte Carlo errors or more; the rule's
  occupancy now reaches 0.7. A probe at 1,000 surveys a kind on the M1 Max had read the same answer,
  which the package was set to before the run.
- **What did not move:** `runs_compare.R` against `main` on all ten bundles: only removal's gof
  rows and two-pass scenarios, every gof table's `check` column, and the samples run's 24 new kinds.
  `research/recovery.csv` byte for byte as it was.
- **Mutation table:** 761 of 761 defects noticed, 2 h 17 min at 4 workers on the M4 Max; 566 of
  582 tests red. Run by id first, 2 of 39 new rows went unnoticed until their tests were
  strengthened.
- **Review:** the Plan review (2 blockers, folded in) and seven code-check rounds; round 6 found a
  defect inside round 5's fix, and the loop ended on enumeration (`review-verdict.md`).
- The write-up is in `research/recovery.md` ("Goodness of fit" under Removal, with how `gof_sites`
  was chosen; "Above 0.5, a floor that rises with occupancy" under Multi-scale; "Each guard shown
  red") and `research/bayesian_alignment_removal.md` (`gof_sites_statistic`).

## Evidence

- `data-raw/logs/*/20261202_i109_*` (the eleven logged runs, the two choosing runs, the by-id and
  whole mutation runs, the alignment check)

Closed by: the pull request for branch 109-backlog-move-11-removal-s-statistic-that
