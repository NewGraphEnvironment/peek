# Code check, round 2 (#109)

## Checklist read

- code-check-python.md: not read in full; no Python is in the diff (headings from the index only).
- code-check-r.md: headings read: "A `data-raw/` script must load the source tree, not the installed package"; "Under `R CMD check`, tests run from a temp dir against the INSTALLED package"; "`deparse(body(f))` excludes formal defaults, so a body scan cannot see a default"; "`$` on a list partial-matches, so a longer sibling key answers for a missing one"; "`modifyList()` can ignore an unnamed or empty list"; "`tolerance` in testthat is RELATIVE, so it pins a published figure far more loosely than it looks"; "`expect_false(identical(x, y))` cannot fail when the two are different types"; "`vapply(..., USE.NAMES = FALSE)` strips ALL dimnames, row names included"; "`system2(stdout = TRUE)` warns on a non-zero exit instead of raising, so a `tryCatch(error =)` around it never fires"; "`data.frame()` recycles a scalar against a zero-length column". About 160 headings not read.
- code-check-shell.md: no heading read; the diff has no shell code.
- code-check-spatial.md: no heading read; the diff has no spatial code.
- code-check.md: Mechanisms prose read for "A guard that fails toward pass", "A fixture that cannot reach the failure mode", "A proxy is not the property", "Verification that reads its own output" and "A guard's scope, escape hatches, and remedies". The other nine Mechanism H3s were not read in full. Also read: "Documentation Staleness".

## What the digest covers, against what data-raw/removal_gof_choose.R reads

`recovery_code_digest("removal", script = running)` digests `recovery_sources$removal`, parsed with comments dropped, with the running script standing in for `data-raw/recovery_run.R`: R/utils.R, R/fit-object.R, R/pk_sim_removal.R, R/pk_fit_removal.R, R/pk_diag_convergence.R, R/pk_diag_boundary.R, R/pk_diag_sample.R, R/pk_diag_gof.R, R/recovery.R, R/recovery-removal.R, and the script itself.

| what the script reads | defined in | covered |
|---|---|---|
| `recovery_gof_removal()`, `recovery_gof_sim_removal()` | R/recovery-removal.R | yes |
| `recovery_gof_choose_removal()`, `recovery_gof_rule_removal` | R/recovery-removal.R | yes |
| `removal_core()` and what it calls (`removal_nll`, `removal_score`; `wald_logit`, `wald_link`, `no_interval`) | R/pk_fit_removal.R; R/utils.R | yes |
| `removal_chisq()`, `removal_mean_pass()`, `removal_chisq_sites()` | R/pk_fit_removal.R | yes |
| `pk_sim_removal()` (as `peek::`, the loaded namespace under load_all) | R/pk_sim_removal.R | yes |
| `recovery_machine()`, `machine_cpu()`, `home_tilde()`, `recovery_code_digest()` | R/recovery.R | yes |
| the candidates `chisq_sites` and `mean_pass`, the seed, surveys, nsim, alpha, the local `check()` | the script | yes (script slot) |
| the chk package (`pk_sim_removal()`'s argument checks) | dependency | no; it validates and cannot move a number |
| base R and stats (RNG, `optimize`, `optimHess`, `rbinom`) | R | no; accepted tradeoff, R is recorded |
| DESCRIPTION, NAMESPACE, data/ | | no; the script calls no S3 generic and reads no dataset, and its clean-tree check covers them |

No package code the script reads is outside the digest.

I also ran the round-1 fix in data-raw/runs_compare.R in a scratch worktree: main's removal bundle against a copy that has a `check` column and `gof_sites` rows. It keyed on `scenario, check`, listed the three `gof_sites` keys as new, compared the three `gof` keys and reported the change I planted (rejected 0.01). The fix holds. Every edit in data-raw/recovery_mutate.R (761 rows) matches its file exactly once, and no id repeats.

## Findings

- **[severity: bug]** research/bayesian_alignment_removal.md:268-269. data-raw/bayesian_alignment_check.R fails at the branch's HEAD, 88f5d1b: `FAILED: 2 problems`. One row, `recovery_false_alarm`, cites tests/testthat/test-recovery-removal.R:232, but its anchor is now at line 245. Another, `hard_case_measured`, cites line 269, but its anchor is now at line 282. Commit 88f5d1b, which came after the diff under review, added 13 lines to the choose-rule test above both anchors. The check is not a test and CI does not run it, so this would merge with the check red. CLAUDE.md records the same thing happening on peek#35. Fix: re-point both rows (245, 282) and run the check again.
  - **Rule:** none

- **[severity: fragile]** research/bayesian_alignment_removal.md:32-34 and :268. The file's counts went stale when this branch added the `gof_sites_statistic` row. The prose still says "Thirty-five choices ... seventeen ... and eighteen are its own", but the check now reads "36 rows for 36", so the model's own count is nineteen. The `recovery_false_alarm` row still says "five of the seven [checks] a fit has, the goodness-of-fit check being off". A removal fit now has eight rows, and two goodness-of-fit rows are off. The check does not hold this prose, so it stays wrong silently.
  - **Rule:** code-check.md "Documentation Staleness" ; code-check.md "A guard's scope, escape hatches, and remedies"

Nothing else found. The other files I checked hold:

- R/pk_diag_gof.R: the single-statistic path keeps its RNG draws and p-values. Named and unnamed reasons are handled, and each statistic filters its own surveys.
- R/pk_fit_removal.R: the order of the reasons in `gof_skip`.
- R/recovery-removal.R: the choosing rule. Its level line is equal to the test's to the last bit.
- R/recovery-multiscale.R: the floor rule. Its rbind-built `floors` is `identical()` to `recovery_rule_multiscale_high`, so the stop in data-raw/multiscale_samples.R and the bundle test can both pass. In `recovery_in_rule_multiscale()`, the `findInterval` bins work at the grid points.
- data-raw/recovery_run.R and recovery_tables.R: the `check` column. The shared CSV stays readable by `one_run()`, since the new column goes last and other models' rows hold NA.

index, diff and changed files read from file
