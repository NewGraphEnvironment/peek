# Findings — The recovery log says what ran: a check not run, and fits that raised an error (#22)

## Issue context

**If we do it:** `research/recovery_flags.csv` says a check was not run where it was not, the share of fits "with a failed check" says how many checks it is over, and a logged run refuses when a fit on a standard design raised an error. **If we never do:** every model's flags table prints 0 for goodness of fit, which reads as a check that ran on 2,000 surveys and never failed, and #11 and #12, whose own optimisers can raise, log a run with errored fits left out of it.

## Problem

Two small things in the harness, found by #18's review (`research/bayesian_alignment.md`, rows `recovery_gof_off` and `bar_errors_left_out`).

- Every recovery fit runs with `nsim = 0`, so the goodness-of-fit check is not run and its `pass` is `NA`. `recovery_run()` counts a failure as `!is.na(pass) & !pass`, so a check not run has a share of 0, and `recovery_flags.csv` carries `gof, 0` for all eleven designs. The check's power is measured apart, which is sound; the 0 is not. So "at most 0.001 of the fits on a standard design have a failed check" is over eight checks of nine; the ninth rejects about 0.04 of sound surveys by construction.
- A fit that raises an error is left out of bias and coverage. The tests assert there are none on a standard design; `data-raw/recovery_run.R`'s refusal to write does not read the count.

## Proposed Solution

The share is `NA` where a check was not run on any fit, and the tables and the article print "not run" and say how many checks a share is over. The logged run refuses when a standard design has an errored fit. No estimate, bias or coverage moves.

## Run beside other issues

Started 2026-11-16 on the M4 Max, in the worktree `../peek-22`, beside #19 (the M4 Max), #23 (the M1 Max), #2 (the M1 Max): one session and one worktree each, all cut from `main` after #18 merged. The pull requests share `data-raw/recovery_mutate.R`, `research/recovery.md`, `research/bayesian_alignment.md`, `_pkgdown.yml`, `DESCRIPTION` and `NEWS.md`, so before this issue's pull request is opened:

- `git fetch origin && git merge origin/main` (a merge, not a rebase), keeping both sides' rows in the shared files.
- If `main` changed a file listed in `recovery_sources` (`R/recovery.R`), re-run `data-raw/recovery_run.R` and the mutation table `data-raw/recovery_mutate.R` after the merge (the table took 48 minutes on 2026-11-16).
- If this branch or the merge changed any file under `R/`, re-run `Rscript data-raw/bayesian_alignment_check.R` and correct the `file:line` of each row of `research/bayesian_alignment.md` whose line moved. The check reads the two books' PDFs from Zotero's storage and needs `pdftotext`; both machines have them.
- `/gh-pr-merge` is run for one pull request at a time, each after the one before has settled on `main`.

## Plan

- [ ] Tests that fail today: a run with `nsim = 0` has `NA`, not 0, for `gof`; a design whose fit raises is refused by the logged run's rule.
- [ ] `recovery_run()`, `data-raw/recovery_run.R`, `data-raw/recovery_tables.R` and the article where they read the column; mutation rows.
- [ ] The logged run again (the code digest changes), showing every other number unchanged.
- [ ] `research/bayesian_alignment.md`: the row's verdict, and the check re-run.

Relates to #18


## From the plan-mode exploration (2026-11-16)

- `pass = NA` means "not run" everywhere: only `pk_diag_gof()` writes it (`R/pk_diag_gof.R:49`, `:60`), and `print.pk_fit` reads NA as "not run" (`R/fit-object.R:163`).
- `data-raw/recovery_run.R` prints `r$flags[r$flags$share > 0 ...]`, and `recovery_tables.R` subsets on `share > 0`: both meet NA once a not-run share is NA, so both need an NA-aware subset.
- The article already refuses a bundle with errored fits (`all(s$errors == 0)`, `vignettes/occupancy.Rmd:29`); its `flag()` returns 0 for an absent check.
- `data-raw/bayesian_alignment_check.R` anchors `bar_refuses` on the refusal's `stop()` text and `bar_errors_left_out` on `R/recovery.R`'s `tryCatch` line; `every$recovery_gof_off` holds every `pk_fit_occupancy(` line in `R/recovery-occupancy.R` to `nsim = 0`, which stays true.
- Timings from the last runs: the logged run took 23 min (04:14 to 04:37 UTC, 2026-11-16); the mutation table 48 min (the issue body).
- Stale first-party installs (`check_pkg_stale.sh`): none that peek uses.

## Errors Encountered

| Error | Resolution |
|-------|------------|

## The logged run's refusal, shown red by hand (2026-11-16)

No test reaches `data-raw/`, so the refusal block was read out of `data-raw/recovery_run.R` as committed (from `missed <- summary[recovery_refused(summary), ]` to its closing brace) and evaluated on three one-row summaries:

| summary | result |
|---|---|
| standard, bias 0.001, coverage 0.95, errors 0 | passed |
| the same with errors 1 | stopped: "a standard design misses the bar or has a fit that raised an error at 2000 replicates; nothing was written" |
| hard, errors 1 | passed |

On `origin/main` the block read `summary$kind == "standard" & !summary$meets_bar`, which passes the second row.

## Order of the long runs

The mutation table runs each named test with no mutation first and refuses if it fails. `bar-reversed` names `recovery-bundle`, and the bundle tests fail until the logged run rebuilds the bundle (the digest covers `R/recovery.R` and `data-raw/recovery_run.R`). So the logged run goes first, then the mutation table, the reverse of the order the plan listed.

## The logged run at 0448619 (2026-11-16, 20:45:25 to 21:00:12 UTC)

Log `data-raw/logs/recovery_run/20261116_02_recovery_run_occupancy.txt`. Every standard design meets the bar with no errored fit; every design prints `of the 8 of 9 checks run` and `not run on any fit: gof`.

- `research/recovery.csv`, `recovery_gof.csv`, `recovery_starts.csv`, `recovery_designs.csv`: byte-identical to `origin/main`.
- `research/recovery_flags.csv`: same keys; every share but gof's identical; gof 0 → empty (NA); new `ran` is 2,000 everywhere but gof, 0 there.
- `research/recovery.md` tables: with the new `checks run` column taken out, identical but for one added row, `every design | gof | not run`.
- The bundle: `gof`, `gof_scenarios`, `starts`, `descriptions`, `facts`, `rule`, `bar` identical; `flags`, `fingerprint`, `digest`, `built` changed as intended; `summary` all.equal but not identical: `mean`, `bias` and `bias_rest` differ by at most 7.2e-11 and `mcse` by 2.1e-12. The summary code did not change and the CSVs (5 digits) are identical, so this is run-to-run floating-point variation (the earlier bundle was built at 35252e8, 04:37 UTC), below any published number.
- The article's new guard, run on the old bundle: `identical(not_run, "gof") is not TRUE`; on the new one it passes with `n_run = 8`. The article builds (`pkgdown::build_article("occupancy")` after `R CMD INSTALL .`).
- Full suite at 21:00:55 to 21:03:20 UTC: 105 tests, 0 failed, 0 skipped.

## The alignment check (2026-11-16, 21:04 UTC, `MD=` set, so no log)

First run: 9 failures, every one expected. `n_pages` read 124 for 123 (the added Rethinking ch. 6, p. 161 in `bar_errors_left_out`; it counts citations, as the review said), and eight rows' `file:line` cells moved (`bar_mean_error`, `bar_coverage`, `bar_mc_error`, `bar_errors_left_out`, `bar_among_the_rest`, `bar_refuses`, `recovery_logged`, `hard_case_measured`). Fixed; second run PASS: 53 rows, aligned 28, differs 9, differs by design 3, no bearing 3, outside the books 6, should change 4; "What should change" 4 rows, 4 named. No prose states the old tallies. The planted-defects run (`bayesian_alignment_mutate.py`) was not re-run: only the check's `choices` anchors and `n_pages` changed, which its fixture overrides.

## The mutation table at c87d6e4 (2026-11-16, 21:04:06 to 21:37:27 UTC)

Log `data-raw/logs/recovery_run/20261116_02_recovery_mutate_occupancy.txt`. Baseline: 105 tests, 0 failed, 0 skipped. 83 of 83 rows noticed; the three new rows each turn their test red (`harness-not-run-zero`, `harness-share-over-ran`, `refuse-ignores-errors`). 98 of 105 tests turned red under at least one row; the 7 under none are the classes `research/recovery.md` already gives reasons for (printing 1, seeds 3, naming 2, tagline 1).
