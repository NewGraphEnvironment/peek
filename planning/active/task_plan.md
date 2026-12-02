# Task: Backlog move 11: Removal's statistic that keeps sites apart, and multi-scale above 0.5 (#109)

**If we do it:** removal and multi-scale occupancy each get what their last measurement asked for: a goodness-of-fit statistic that sees capture differing among sites, and a rule for occupancy above 0.5 where the surveys measured there hold the bar. **If we never do:** a removal survey whose capture differs among sites passes its check about four times in five while abundance at the low-capture sites runs a quarter short, and every multi-scale survey above 0.5 stays outside the rule.

## Context

Two batches, one move: both end in logged runs on the M4 Max, one mutation table and one
write-up in `research/recovery.md`. Both members are free (members check, 2026-12-02).

- **#105, removal.** `removal_chisq()` (`R/pk_fit_removal.R:276`) sums the catch on each pass
  over all sites, so capture that differs among sites (half at p 0.7, half at 0.3) still sums
  to one smooth decline. The check rejects 18% of such surveys, while abundance at the
  low-capture sites runs 27.8% short.
- **#102, multi-scale.** The rule's occupancy stops at 0.5 (`recovery_psi_range_choose()`):
  at 0.6 and 0.7 the cells at a site detection of 0.93 miss on the site state's bias, at sites
  with no positive.

## Decided at the gate

Owner, 2026-12-02, at the plan gate: decisions 1 and 2 by question; decisions 3 to 6 in the approved plan.

1. **Removal: a second goodness-of-fit row beside the pooled one**, not in its place. The
   pooled row keeps its small power where capture falls by pass, and the new row sees capture
   that differs among sites. Accepted cost: the shared bootstrap (`R/pk_diag_gof.R`) and
   `data-raw/recovery_run.R` change, and every model's digest with them, so all ten bundles
   are rebuilt. Their numbers are expected not to move outside removal's goodness-of-fit
   results and the samples run's new table.
2. **Multi-scale: a floor on site detection that rises with occupancy** (#86's second option),
   chosen before any run. The grid: occupancy 0.6 and 0.7 × site detection 0.93 (the range
   run's own kinds, reused), 0.96 and 0.98 × 3 and 5 samples at every site × 35, 40 and 60
   sites, theta solved for each detection (3 replicates, p 0.6). That is 24 new kinds at 10,000
   surveys each. **The rule, written now:** for each occupancy above 0.5, in order, its floor is
   the lowest detection in the grid at which every cell at that occupancy and at every higher
   detection, at every number of samples and sites, meets with a margin of at least 2 Monte
   Carlo errors. A floor is never below the floor of a lower occupancy (the higher of the two
   is taken). The range climbs while each occupancy has a floor and stops at the first that
   has none. With no floor at 0.6, the high end stays 0.5 and `qualified` is FALSE: the owner
   is told what was not taken. A survey whose mean occupancy lies between grid values takes the
   floor of the lowest grid occupancy at or above it (0.55 reads 0.6's floor), and one above the
   range's high end is outside (added after the Plan review).
3. **Which site-apart statistic, by a rule written now** (the gate asked for a measurement
   before the choice). A 100-survey probe on 2026-12-02 (the M1 Max, in memory, no producer, so these
   numbers are expectations only) gave, for pooled / per-site chi-square / spread of each
   site's mean pass:
   - model holds, 3 passes: 0.07 / 0.04 / 0.06
   - p falls by pass: 0.21 / 0.06 / 0.04
   - p differs among sites: 0.22 / 1.00 / 1.00
   - model holds, 2 passes: 0.04 / 0.04 / 0.04
   - p differs, 2 passes: 0.00 / 0.91 / 0.91

   The rule: (i) a candidate is eligible if it rejects at most 0.05 + 2 Monte Carlo errors
   where the model holds, at three and at two passes; (ii) the highest rejection on `p_differs`
   at three passes wins, candidates within 2 Monte Carlo errors of the best tying; (iii) ties go
   to the higher rejection on `p_differs` at two passes, by the same test; (iv) a tie left after
   that goes to the per-site chi-square, which reads every pass of a site and not only its mean
   (and is #105's first example); (v) with no candidate eligible, there is no second row and the
   owner is told. Expected answer: the per-site chi-square, by (iv).
4. **At two passes** (mechanism, decided here): the site-apart row runs where the catch fell,
   since it is not exact there; the pooled row stays not run there, with its reason. Both rows
   are not run where the catch did not fall. Two-pass scenarios join the goodness-of-fit
   scenarios, so the logged run measures both rows there.
5. **Mechanism, decided here, not asked:**
   - `gof_statistic()` may return a named vector, and `pk_diag_gof()` returns one row per
     statistic (`gof`, `gof_sites`) from one bootstrap: each simulated survey is refitted once.
   - `gof_skip()` may return a reason for each statistic.
   - The rising floor is stored as `recovery_rule_multiscale_high`, a table of occupancy and
     floor beside the rule's named vector, which keeps `psi_high = 0.5` at `detected = 0.93`.
   - One reader, `recovery_in_rule_multiscale()`, replaces the in-rule reads now copied inline:
     `tests/testthat/test-recovery-bundle.R:235`, `:399`, `tests/testthat/test-recovery-multiscale.R:75`,
     `data-raw/multiscale_shared.R:126`, `data-raw/multiscale_samples.R:265` and the article.
   - A `gof_checks()` generic names a fit's goodness-of-fit rows without computing them
     (default `"gof"`), so a fit has its rows at `nsim = 0` and where a reason stops them.
   - The candidate statistics live in the choosing script. Only the chosen one goes into `R/`,
     and a bundle written by the script holds it to the choice (added after the Plan review).
6. **One pull request.** The move was sized as one, the runs are shared and the code in each
   batch is small, so no piece is split out.

## Phase 1: Removal: choose the site-apart statistic (batch 14)

- [x] Before building: `bash "$T/skills/_shared/members_check.sh" <origin> 109 <branch> --batch 14` (T is the conventions repo's published tree); on a non-zero exit or any line but `FREE`, build nothing of this batch, write the line under `## Open decisions` and stop
- [x] Tests first (`tests/testthat/test-recovery-removal.R`): `recovery_gof_choose_removal()` on hand-made tables. Each step of decision 3 is shown deciding: a candidate over the level, a clear winner, a tie broken at two passes, a tie left to the per-site chi-square, none eligible
- [x] `recovery_gof_choose_removal()` in `R/recovery-removal.R`; two-pass scenarios `holds_two` and `differs_two` added to `recovery_gof_removal()` (`recovery_gof_sim_removal()` already reads `passes`); the scenario-names test updated
- [x] `data-raw/removal_gof_choose.R`: the pooled statistic and both candidates on the five scenarios, 1,000 surveys each with 99 simulated surveys, one seed, through the package's own `removal_core()` and `pk_sim_removal()`; it prints each rate with its Monte Carlo error, then the rule's answer. Run on the M1 Max (a log, no bundle): `data-raw/logs/removal_gof/<yyyymmdd>_i109_removal_gof_choose.txt`, with the log directory's README. If the answer is not the expected one, follow the rule and say so in the report
- [x] After that run (the Plan review): the script writes `inst/vignette-data/gof_removal.rds` (its table, the rule's facts and answer, the removal digest, commit, date and machine), joins `data-raw/runs_list.tsv` as `remgof`, and a bundle test holds the package's site-apart statistic to the bundle's choice; it is rebuilt on the M4 Max with the other bundles

## Phase 2: The second goodness-of-fit row (batch 14)

- [x] Tests first:
  - `tests/testthat/test-pk_diag_gof.R`: a named vector gives one row per statistic from one bootstrap; a reason given for one statistic leaves the other running; the occupancy and multi-scale rows are unchanged at a seed
  - `tests/testthat/test-pk_fit_removal.R`: the site-apart statistic by hand on a worked survey; `gof_sites` runs at two passes where the catch fell, and `gof` does not; neither runs where the catch did not fall; the diagnostics row list gains `gof_sites`
- [x] `R/pk_diag_gof.R`: rows per statistic and per-statistic reasons; its help page (`@return`, the removal paragraph) updated
- [x] `R/pk_fit_removal.R`: the chosen statistic, `gof_statistic.pk_removal()` returning both, and `gof_skip.pk_removal()` giving a reason for each; the Diagnostics section of its help page updated; `devtools::document()`
- [x] `data-raw/recovery_run.R`: the goodness-of-fit table gets one row per scenario and check (the check's name in a `check` column; a row not run on any survey has `ran` 0 and no rate); `tests/testthat/test-recovery-bundle.R` (`:95`, `:98-112`, `:141-144`, the fingerprint's statistic now a named vector) and the table writer behind `<!-- table: removal gof -->` follow it
- [x] `data-raw/runs_compare.R`: `check` joins a table's default key where both sides have it, so removal's tables are compared and not only listed as uneven
- [x] Each statistic keeps its own filter of finite simulated values, so the pooled row's p-value is unchanged at a seed; the integer-range reason stops both rows
- [x] `tests/testthat/test-recovery-removal.R` live test: `gof_sites` holds its level where the model holds, at three and at two passes, and rejects most `p_differs` surveys; the pooled row's assertions are kept

## Phase 3: Multi-scale above 0.5: the rising floor (batch 15)

- [x] Before building: `bash "$T/skills/_shared/members_check.sh" <origin> 109 <branch> --batch 15` (as Phase 1)
- [x] Tests first (`tests/testthat/test-recovery-multiscale-designs.R`): `recovery_psi_floor_choose()` on hand-made tables (a floor at each occupancy; a floor raised to the lower occupancy's; a stop at 0.7; none at 0.6, which is the fallback; malformed tables refused); `recovery_psi_floor_cells()` theta at or under the rule's 0.9 for every cell; `recovery_in_rule_multiscale()` on facts on each side of each floor, read at the floor less 1e-9
- [x] `R/recovery-multiscale.R`: `recovery_psi_floor_multiscale` (facts), `recovery_psi_floor_cells()`, `recovery_psi_floor_choose()`, `recovery_rule_multiscale_high` and `recovery_in_rule_multiscale()`; the inline in-rule reads replaced by the reader, the samples script's own (`data-raw/multiscale_samples.R:265`) included; `test-recovery-bundle.R:214`'s list of lines gains `floor_high`
- [x] `data-raw/multiscale_samples.R`: the 24 kinds as a new line, `floor_high`; the 0.93 cells taken from the range line, not run twice; the table and the answer printed; the bundle carries facts, table and answer; the closing stop also refuses a run whose answer is not the `recovery_rule_multiscale_high` it was built with. `test-recovery-bundle.R` holds `recovery_rule_multiscale_high` to the bundle's choice
- [x] Set the expected `recovery_rule_multiscale_high` from a short probe of the 24 kinds on the M1 Max (1,000 surveys each, an expectation only, its errors about 3.2 times the full run's: a cell within 6.4 errors of its line is named as uncertain). Should the full run read differently, the rule is followed: the constant is changed and multi-scale's three runs are run again

## Phase 4: Mutation rows, logged runs, mutation table (M4 Max)

- [x] Mutation rows in `data-raw/recovery_mutate.R` for each new guard: rows per statistic, `gof_checks()`, the per-statistic skip, the site-apart statistic, the two-pass reasons, the choosing rule's steps, the two-pass scenarios, the rising floor's rule (raise, walk, fallback, the floor between grid values), the cells' theta, the in-rule reader, the gof table's check column, and `runs_compare.R`'s key. Each new test stem is unmatched by an old row's filter. Rows whose tests leave out the bundle tests are run by id now; the samples script's new stop is shown red by hand
- [x] `data-raw/bayesian_alignment_check.R` before the long runs (the Plan review): removal's rows `gof_statistic` and `gof_reason_two_passes` and the shared `pk_diag_gof.R` anchors moved to the new lines, removal's entry gains `check: gof_sites`, and multi-scale's entry decides on `recovery_rule_multiscale_high`; the site-apart statistic and its two-pass behaviour read in `research/bayesian_alignment_removal.md`; the check run clean
- [x] `git merge origin/main`, then `/code-check branch`
- [x] Time one new kind of the samples run on the M4 before launching (`uptime` first)
- [x] `data-raw/runs_launch.sh <commit> <dir> occ ms rem ovl rich samples shared smoothing interval range remgof` from a clone on the M4 Max; collect in the launch clone (`runs_collect.sh`); copy back and compare checksums; `runs_compare.R origin/main` read against what may move: removal's goodness-of-fit table, flags and fingerprint (a `gof_sites` row per design and scenario), every model's `recovery_gof.csv` gaining a `check` column, and the samples run's new line, answer and bundle fields. Every other number is expected identical
- [x] Commit the bundles, the CSVs and the logs; `devtools::test()` all green, the bundle tests included; then the mutation rows whose tests include the bundle tests, by id
- [x] The whole mutation table at 4 workers on the M4 Max, run from a copy; read the list of tests no row turned red, each kept only for a reason `research/recovery.md` gives

## Phase 5: Write-up

- [x] `research/recovery.md`: Removal "Goodness of fit" (both rows, the choice and its log, two passes) and "Each guard shown red"; Multi-scale "The range of occupancy" gets the rising floor's table, its answer and anything not taken; each section's run table, machine and date
- [x] `vignettes/removal.Rmd`: the answer bullets, the checks section and its table (`:376-394`: the count of checks, `n_pass`), "What does the goodness-of-fit check see?" with both rows and the candidates' rates from `gof_removal.rds`, `gof_rate()` and the `ran`/`rejected` guards (`:519-533`), the caption (`:629`), and its `stopifnot()` guards (the `g_differs < 0.3` guard reverses for the new row), held well inside what was measured
- [x] `vignettes/multiscale.Rmd`: the rule's statement with the floor by occupancy, figure 1's in-range colouring through the reader, the range section, and the guards on in-rule kinds (`:190-195`, `:312`: `n_inside`, the smallest margin), rewritten from what the run measures
- [x] `NEWS.md` bullet; `research/lessons.md` entries under their topics; `tests/testthat/test-references.R` green; both articles rendered and offered as rendered pages; `pkgdown::check_pkgdown()`
- [x] `python3 data-raw/public_scan.py --only tree` clean before the archive

## Validation

- [x] Tests pass
- [x] `/code-check` clean (each commit, or once over the branch with `/code-check branch`)
- [x] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

How each change is proved:
- Tests first, shown red against the code before each change.
- Every new guard has a mutation row run by id, then the whole table.
- The ten bundles rebuilt on the M4 Max and compared with `main`'s by `runs_compare.R`: only the numbers named in Phase 4 may move.
- The two choices are read by their rules as written. Wherever the answer differs from the expectation above, the rule is followed and the report says what was not taken.
- `lintr` is compared per file and line against `main`; the suite is timed against CI's 90-minute limit; the PR body carries `Closes #105`, `Closes #102`, `Closes #109` and `Bump: minor`.
