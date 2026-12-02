# Code check, round 3 (#109): branch diff against origin/main (f390c2a), HEAD 51c48eb

## Checklist read

- code-check-python.md: in full (no Python in the diff; nothing applies).
- code-check.md: the prose of all fourteen H3s under `## Mechanisms`, without their table rows, with "One fact derived twice", "A guard's scope, escape hatches, and remedies" and "Restore the bug and prove the guard fires" read most closely. None of the stand-alone rules apply beyond "Documentation Staleness".
- code-check-r.md, by heading, 16 read: "A `data-raw/` script must load the source tree, not the installed package"; "`system2(stdout = TRUE)` warns on a non-zero exit instead of raising, so a `tryCatch(error =)` around it never fires"; "Rscript reads a script as it runs, so never edit a script while a run of it is in flight"; "`$` on a list partial-matches, so a longer sibling key answers for a missing one"; "`tolerance` in testthat is RELATIVE, so it pins a published figure far more loosely than it looks"; "testthat counts an uncaught error under `error`, not `failed`"; "`expect_gt()` and friends take no `info` argument"; "A `function(...)` mock hides arguments the real callee no longer accepts"; "`identical(-0, 0)` is TRUE in R, and the two still digest differently"; "Never name a durable artifact by a hash the library reserves the right to change"; "Under `R CMD check`, tests run from a temp dir against the INSTALLED package"; "`vapply(..., USE.NAMES = FALSE)` strips ALL dimnames, row names included"; "`paste()` with a zero-length argument returns length ONE, not zero"; "`bind_rows()` of all-`NULL` is a 0 x 0 tibble, and a typed template must take its types from the rows' source"; "`clusterApply()` returns `NULL` for no tasks, not an empty list"; "`data.frame()` recycles a scalar against a zero-length column". About 150 not read, since none names a tool or shape the diff uses.
- code-check-shell.md: no heading read. The diff has no shell; the git calls in data-raw/removal_gof_choose.R are covered by the R `system2()` heading above. About 115 not read.
- code-check-spatial.md: no heading read. Nothing spatial in the diff. About 120 not read.

## Mechanism of rounds 1 and 2

Both earlier findings are cases of **one fact derived twice** (code-check.md): a second copy of a fact kept in another file by hand, with nothing tying it to where the fact comes from. In round 1 runs_compare.R assumed main's gof table shape, one row per scenario and no `check` column. In round 2 the alignment file held source lines as anchors plus prose counts (thirty-five choices, five of seven checks). Each copy stayed right until the branch changed the original. The shared assumption is that a copy of a shape, a line or a count still matches its source after the source is edited.

## Where that mechanism reaches in this diff, each checked

1. **The gof table's new shape: one row per scenario and check, with a `check` column.** It is produced by data-raw/recovery_run.R. Each consumer was checked:
   - data-raw/recovery_tables.R `one_run()`: a CSV column a stale bundle lacks must be all NA in that model's rows, and `keep_others()` fills it that way, so the occupancy, multiscale and richness bundles keep passing until they are rebuilt. The `gof` table adds a `check` column only when a model has more than one check.
   - data-raw/recovery_run.R and data-raw/recovery_run-merge.R `keep_others()`: they write the union of the columns, other models' rows get NA, and columns that are all NA are dropped on merge.
   - data-raw/runs_compare.R: the round-1 fix holds. The new gof_removal bundle's `rows` has no `check` column on either side, so its key is `scenario` and its three rows compare by position.
   - tests/testthat/test-recovery-bundle.R: it reads the checks from `gof_checks()`, not a literal.
   - R/recovery.R fingerprint: `statistic` has length 2 for removal, and the first standard removal design has three passes, so both rows run.
   - Flags: the new `gof_sites` key in removal's flags is data-driven ("checks run" becomes "N of 9").
   - vignettes/removal.Rmd reads `b$gof$rejected[b$gof$scenario == ...]`, which will return two values once the bundle is rebuilt. This is out of scope: the articles are rewritten after the rebuild.
2. **Copies of source text.**
   - All 761 rows of data-raw/recovery_mutate.R were applied mechanically at HEAD. Each edit's source occurs exactly once in its file, every planted R file parses, and every `tests` filter names an existing test file.
   - data-raw/bayesian_alignment_check.R was run at HEAD in a detached worktree: PASS, 36 rows for 36 and 71 page citations, matching `n_pages <- 71L`.
   - `devtools::document()` in the copy left man/ unchanged.
3. **Copies of package logic in data-raw/removal_gof_choose.R.**
   - `chisq_sites` is held to `removal_chisq_sites()` by the bundle's probe, tested through `gof_statistic()` too.
   - The skip predicate, the simulation and the refit copy `gof_skip`, `gof_simulate` and `gof_refit` of pk_removal. The digest covers R/, so a change there makes the bundle stale. That is the accepted tradeoff, re-confirmed rather than redone.
   - The header's claims ("first run chose chisq_sites, by the last step") match the committed log: decided at "prefer", both candidates eligible at 0.0638.
4. **Copies of the multiscale rule.** Every inline reading in R/, data-raw/ and tests/ now goes through `recovery_in_rule_multiscale()`. Inline readings remain only in vignettes/multiscale.Rmd, which is out of scope. For data-raw/multiscale_shared.R the change to its rule reading (a 1e-9 tolerance, occupancy up to `top`) is moot, since it stops unless psi is 0.5. `recovery_psi_floor_choose()`'s `floors` is `identical()` to `recovery_rule_multiscale_high` when built by the rule, so the run's stop in multiscale_samples.R cannot fire on row-name representation alone (probed).
5. **Other models keep one gof row with the p-value they had.** Every other `gof_statistic` method returns an unnamed `sum`, so `read()` names it `gof`. The tests in test-pk_diag_gof.R, test-pk_fit_removal.R and test-recovery-multiscale-designs.R ran in a detached worktree at HEAD with NOT_CRAN=true: 63 tests, 0 failed, 0 errors, 0 skipped.

## Clean

No issues found.

index, diff and changed files read from file
