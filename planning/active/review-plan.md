# Plan review for #21, with what each finding came to

A `Plan` agent read `task_plan.md` against the issue and the code, spawned 2026-11-18T15:32Z and
back at 15:39Z. It ran nothing. Each finding below was probed here before it was folded in or
set aside. The probes' code is in `findings.md`.

| # | finding | probe | verdict |
|---|---|---|---|
| 1 | Blocker, ordering: `recovery_mutate.R` first runs the whole suite on a worktree of HEAD and stops on a failure, and until the logged run is committed the bundle tests are red. So the logged run and its commit come before the mutation run, which took about 90 minutes for #20 | `data-raw/recovery_mutate.R:1486-1491`; the #20 log ran 04:28:13Z to 05:57:04Z at `a89daa1`, the commit that logged the run | **right; folded.** Phase 3 runs the logged run, commits, then mutates, in the background |
| 2 | Ordering: the row's test draws from the `stops` scenario, which Phase 3 made, so Phase 2 could not turn it green and Phase 1's red was an error on a missing scenario | the red run of Phase 1: four errors | **right; folded.** The scenario and its simulator move to the head of Phase 2. The red as a number was measured apart: 40 run, 40 rejected (`progress.md`) |
| 3 | Ordering: lint, the code review and these fold-ins sat after the logged run and the renumbered anchors, so any change they bring repeats both | `recovery_sources`, `R/recovery.R:219`; the alignment check holds `file:line` | **right; folded.** The code is linted and reviewed before the logged run; the new issue is filed before anything cites it; anchors are renumbered last |
| 4 | Acceptance: with the row not run, the logged run records `ran` 0 and no rate, so "the measurement is in the logged run" was not true of the 12 of 12, which the merged package cannot reproduce | the plan's own Context | **right; folded.** The rate with the check run is the 40 of 40 measured at `457a297`'s parent code, with its seed and code in `findings.md`, and `research/recovery.md` names that as its producer. The logged run shows what a fit now reports |
| 5 | Assumption: the rule shows with one site, so a design that plans fewer visits at some sites, with few detections, shows it with no stopping rule. The twelve-design test cannot see this: ten designs have no missing visit | 2,000 surveys each, half the sites visited once and half twice (seed 71): psi 0.3, p = 0.3 showed the pattern in 374 at 30 sites, 107 at 60 and 7 at 120; psi 0.5, p = 0.4 at 60 sites in 2 | **right, and measured; the rule stands as the owner approved it.** The documentation says the pattern is read from the history and what else can show it, with these rates in `research/recovery.md`; a test pins the smallest case; the new issue carries it, since naming the rule ends the guess. Reported to the owner at the end as a question, not decided here |
| 6 | Assumption: one site visited again among many stopped ones and the rule does not show, so the check runs | 12 stopped surveys with one site's later visits restored (seed 72, 39 simulated surveys): 12 run, 12 rejected | **right, and measured; same handling as 5.** The documentation says the row is not run only where no site at all was visited after a detection |
| 7 | Hand cases: no smallest true case and no row with every visit missing; the recovery test calls the rule on a raw history, where such a row can be | the test file | **right; folded.** Both cases added |
| 8 | Acceptance: no mutation row turns red the test of `gof_skip.default`, and the hand-case test goes red only if the second row is planted inside `occupancy_stopped()`. The `ran` and `NA` logic of `data-raw/recovery_run.R` is outside the mutation script's reach | `recovery_mutate.R` header: a test under no row needs a row | **right; folded.** Four rows, the second inside `occupancy_stopped()`, one for the default; the script's logic is shown red by hand |
| 9 | Gap: `research/bayesian_alignment.md` says the same thing in two more places (the goodness-of-fit section, and "four scenarios" in the `heterogeneity_case` row). That row's anchor is the whole first line of the `differs` scenario, which is also the source of mutation row `bundle-scenario-moved`, so `stop = FALSE` goes on its continuation line. #20 also logged the planted defects after editing the check | `data-raw/bayesian_alignment_check.R:157`; `recovery_mutate.R:354`; `data-raw/bayesian_alignment_mutate.py` exists | **right; folded** into Phase 5 |
| 10 | Gap: a line of code under `R/` holding "prior" fails the alignment check's count for `likelihood_no_prior` | `bayesian_alignment_check.R:168` | **right; noted.** No new line uses the word |

Its reading of what else reads the scenarios, the CSV and the bundle found nothing unlisted:
the article's guards read scenarios by name, the alignment check drops cells that are not
numbers, the fingerprint fits a survey with no missing visit, and the earlier four scenarios
keep their numbers only if `stops` is last, since one seed is set before all of them. One
caption in the article ("over N simulated surveys a row") is not true of the new row and is
reworded in Phase 4.

Not verified by the reviewer: the probe's counts in the plan. They are this session's, with
seeds, in `findings.md`.

## Files the plan names

R/pk_diag_gof.R
R/pk_fit_occupancy.R
R/recovery-occupancy.R
tests/testthat/test-pk_diag_gof.R
tests/testthat/test-recovery-occupancy.R
tests/testthat/test-recovery-bundle.R
data-raw/recovery_run.R
data-raw/recovery_tables.R
data-raw/recovery_mutate.R
data-raw/bayesian_alignment_check.R
vignettes/occupancy.Rmd
research/bayesian_alignment.md
research/recovery.md
research/recovery_gof.csv
inst/vignette-data/recovery_occupancy.rds
NEWS.md
CLAUDE.md
