# Plan review of #109 (Plan agent, spawned 2026-12-02T15:46Z, delivered by reply; written here by the session)

Blockers raised: 2
Owner forks: 0

Each finding with its verdict after a probe. "Folded" means `task_plan.md` now carries it.

## Blocker 1: the samples script's own in-rule read is not in the reader list
`data-raw/multiscale_samples.R:265-268` writes `in_rule` for every kind with `psi <= rule[["psi_high"]]`.
Probed: true. Folded into decision 5 and Phase 3: the script's in-rule read goes through `recovery_in_rule_multiscale()`.

## Blocker 2: the multi-scale article's guards on in-rule kinds
`vignettes/multiscale.Rmd:312` asserts `min(inside_rule$margin) > 3` and `n_inside == 31`, which kinds admitted at
the rising floor (inside by 2) can break. Probed: true. Folded into Phase 5: those guards are rewritten from what the run measures.

## Gap: at nsim = 0 `pk_diag_gof()` cannot know the statistic names
True (`R/pk_diag_gof.R:75-77`; overlap and richness have no `gof_statistic` method). Already met by the build:
a `gof_checks()` generic, default "gof", written into the tests before the review returned. Folded into decision 5.

## Gap: the bundle test assumes one gof row per scenario
`test-recovery-bundle.R:95`, `:98-105`, `:110-112`, `:144`, `:214`. Probed in part (`:144`, `:214`). Folded into Phase 2 (gof fields) and Phase 3 (`floor_high` line).

## Gap: `runs_compare.R` keys a table on design and scenario only
`data-raw/runs_compare.R:108-110`: a key with a different number of rows on each side is listed and not compared
(`:83-85`), so removal's tables would print as "uneven" and compare no number. Probed: true, except that it says so rather than staying silent. Folded into Phase 2: `check` joins the default key where both sides have it.

## Gap: the removal article breaks further
`vignettes/removal.Rmd:519-533`, `:629`, `:376-394` ("seven checks", `n_pass == 6`). Folded into Phase 5.

## Gap: each statistic keeps its own filter of finite simulated values; the integer-range reason applies to both rows
Folded into Phase 2 (the pooled p-value is held unchanged at a seed by a test written before the change).

## Gap: the alignment check's inventory needs `check: gof_sites`; `recovery_rule_multiscale_high` is unseen by it
Folded into the alignment checkbox, which moves before `/code-check branch`.

## Assumption: the floor between grid occupancies is undefined
Folded into decision 2: a survey's mean occupancy takes the floor of the lowest grid occupancy at or above it
(0.55 reads 0.6's floor); above the range's high end it is outside.

## Assumption: a 1,000-survey probe has errors about 3.2 times the full run's
Accepted: the probe's verdicts are expectations, and decision 2's cost of a different answer (multi-scale's three
runs again) stands. A probe cell within 6.4 of its line (2 full-run errors scaled by 3.2) is named as uncertain when the constant is set.

## Acceptance: the "may move" list is incomplete
Folded into Phase 4: removal's flags and the fingerprint's diagnostics gain `gof_sites` rows, every model's
`recovery_gof.csv` gains a `check` column, and the gof tables in `research/recovery.md` may change shape.

## Acceptance: nothing holds the chosen statistic to its measurement
Probed against `research/lessons.md` ("a script, a log and a bundle, and a test holds the package's constant to the
bundle's choice"). Folded into Phase 1: after its first run, `data-raw/removal_gof_choose.R` writes a bundle
(`inst/vignette-data/gof_removal.rds`, with the removal digest), joins `runs_list.tsv` as `remgof`, is rebuilt on the M4 Max with the others,
and a bundle test holds the package's statistic to the bundle's choice; the article reads the candidates' rates from it.

## Ordering: mutation rows whose tests include the bundle tests stop at the clean-run check until the bundles are rebuilt
`data-raw/recovery_mutate.R:6381-6384`. Probed: true. Folded into Phase 4: those rows are run by id after the rebuild is committed.

## Ordering: the alignment reading before the long runs, and merge main before `/code-check branch`
Folded into Phase 4's order.

## Files the plan names
R/pk_diag_gof.R
R/pk_fit_removal.R
R/recovery-removal.R
R/recovery-multiscale.R
R/recovery.R
data-raw/removal_gof_choose.R
data-raw/recovery_run.R
data-raw/multiscale_samples.R
data-raw/multiscale_shared.R
data-raw/runs_list.tsv
data-raw/runs_compare.R
data-raw/recovery_tables.R
data-raw/recovery_mutate.R
data-raw/bayesian_alignment_check.R
research/bayesian_alignment_removal.md
research/recovery.md
research/lessons.md
tests/testthat/test-pk_diag_gof.R
tests/testthat/test-pk_fit_removal.R
tests/testthat/test-recovery-removal.R
tests/testthat/test-recovery-multiscale-designs.R
tests/testthat/test-recovery-multiscale.R
tests/testthat/test-recovery-bundle.R
vignettes/removal.Rmd
vignettes/multiscale.Rmd
NEWS.md
