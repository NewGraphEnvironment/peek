# Code-check round 1 (branch 109, base origin/main f390c2a)

## Checklist read

- code-check-python.md: in full (no Python in the diff).
- code-check-r.md: read by heading, 18 sections: "A `data-raw/` script must load the source tree, not the installed package"; "Tests that silently do not run"; "testthat counts an uncaught error under `error`, not `failed`"; "A `skip_if_not()` skips only its own `test_that()` block"; "`$` on a list partial-matches, so a longer sibling key answers for a missing one"; "`modifyList()` can ignore an unnamed or empty list"; "Under `R CMD check`, tests run from a temp dir against the INSTALLED package"; "A library call that dispatches on a global option is not a pure function"; "`identical(-0, 0)` is TRUE in R, and the two still digest differently"; "`vapply(..., USE.NAMES = FALSE)` strips ALL dimnames, row names included"; "`deparse()` re-encodes non-ASCII, so it answers about itself rather than the file"; "`expect_false(identical(x, y))` cannot fail when the two are different types"; "`unlist()` prefixes a `split()` group's name, so reassembling by name silently yields all-NA"; "`tolerance` in testthat is RELATIVE, so it pins a published figure far more loosely than it looks"; "`[[` on a named ATOMIC vector with an absent key is an error, not `NULL`"; "Rscript reads a script as it runs, so never edit a script while a run of it is in flight"; "`system2(stdout = TRUE)` warns on a non-zero exit instead of raising, so a `tryCatch(error =)` around it never fires"; "`clusterApply()` returns `NULL` for no tasks, not an empty list"; "`c(name = x)` keeps `x`'s own name, so a value from a named vector becomes `name.X`". The rest (about 100) not read: no tool or shape of theirs in the diff.
- code-check-shell.md: no heading read; the diff has no shell code beyond one TSV row.
- code-check-spatial.md: no heading read; nothing spatial in the diff.
- code-check.md: the prose of all fourteen H3s under `## Mechanisms` (table rows skipped). Under "Rules that stand alone" and later sections, none read.

## The digest against what `data-raw/removal_gof_choose.R` reads

`recovery_code_digest("removal", script = running)` (R/recovery.R:311) is an md5 of the parsed and deparsed code of `recovery_sources$removal`, with the running script put where `data-raw/recovery_run.R` would be. The list: R/utils.R, R/fit-object.R, R/pk_sim_removal.R, R/pk_fit_removal.R, R/pk_diag_convergence.R, R/pk_diag_boundary.R, R/pk_diag_sample.R, R/pk_diag_gof.R, R/recovery.R, R/recovery-removal.R, and the script in recovery_run.R's slot.

| what the script reads | defined in | in the digest |
|---|---|---|
| its own code (`chisq_sites`, `mean_pass`, `check()`, the skip rule copied inline, `surveys`, `nsim`, `seed`, `alpha`) | data-raw/removal_gof_choose.R | yes, as `script` |
| `recovery_gof_removal()`, `recovery_gof_sim_removal()`, `recovery_gof_rule_removal`, `recovery_gof_choose_removal()` | R/recovery-removal.R | yes |
| `removal_core()`, `removal_chisq()`, `removal_mean_pass()`, `removal_chisq_sites()`, and what `removal_core()` calls in the file (`removal_nll`) | R/pk_fit_removal.R | yes |
| `wald_logit()`, `wald_link()`, `no_interval()` (called by `removal_core()`) | R/utils.R | yes |
| `peek::pk_sim_removal()` (the dev copy once `load_all()` has run) | R/pk_sim_removal.R | yes |
| `recovery_code_digest()`, `recovery_machine()` (provenance only) | R/recovery.R | yes |
| R's RNG, `stats::optimize()`, `optimHess()`, `rbinom()` | R itself | no; test 1 skips under another `R.version.string`, as the samples bundle's test does |
| `data-raw/recovery_run.R` | in the list | no: replaced by the script, and the script never reads it |
| other R/ files `load_all()` sources (records-*, the other models) | not in the list | no; the script calls nothing from them |

Every input from the source tree that the script reads is in the digest. There is one gap, and it cannot be closed from the source tree: the base R numerics, which the R-version skip and the recorded `machine` cover, as they do for the other bundles. The digest also covers files the script does not read (R/pk_diag_*.R, R/fit-object.R, most of R/recovery.R). That errs toward calling the bundle stale and asking for a rerun, which is the safe direction. Test 2 holds the choice to the bundle's own rows by re-running `recovery_gof_choose_removal()`, and holds `removal_chisq_sites()` and `gof_statistic(...)[["gof_sites"]]` to the chosen candidate's value on the stored probe survey. At three passes the two candidates' formulas differ, so the probe can tell them apart. (At two passes they are the same number, since both reduce to `(y1 - n s1)^2 / (n s1 s2)` per site. So the rule's "power at two passes" step can never break a tie, and the probe is rightly taken at three.)

## Findings

- **[severity: fragile]** data-raw/runs_compare.R:110 (the new key line) with `compare_table()` at :80-90. The key is now `intersect(c("design", "scenario", "check"), intersect(names(a), names(b)))`. The run this branch plans, `runs_compare.R origin/main` (task_plan "Time one new kind..." / runs_launch step), compares removal's goodness-of-fit table from main (no `check` column, one row a scenario) with the branch's (two rows a scenario). There the key falls back to `scenario` alone. Every common key (holds, p_falls, p_differs) then has 1 row before and 2 now, so each goes to `uneven` and is skipped, and `largest` stays all 0. The script prints "3 keys in common: every number identical: TRUE" without having compared one number. So the pooled `gof` row, which the branch expects to be unchanged (same seeds, same simulated surveys; test-pk_diag_gof.R pins it at a seed), is never checked against main, and the summary line says it was. `fill_key()` already exists to take a key column the older bundle lacks. It is bypassed for `check` because the bundle's facts have no `check`. A remedy: before keying, give the side without `check` the value `"gof"` (the only statistic before #109), e.g. `if ("check" %in% names(b) && !"check" %in% names(a)) a$check <- "gof"`. Or have `compare_table()` print "every number identical" only over keys that were actually compared, and fail toward "not compared" when every common key is uneven.
  - **Rule:** code-check.md "A guard that fails toward pass" ; code-check.md "Zero-length, empty, and unset are three different things"

Nothing else found. Checked and clean:
- `pk_diag_gof()`: the one-statistic path gives the same p-value and note as before. Named and unnamed reasons, an all-skipped `run`, and the per-statistic `is.finite` filter were each probed. A zero-column `simulated` matrix takes its assignment without error.
- `recovery_gof_choose_removal()`'s steps.
- `recovery_psi_floor_choose()`: tested whether the floors built by `rbind()` are `identical()` to the literal `recovery_rule_multiscale_high`. They are, compact row names included.
- `recovery_in_rule_multiscale()`'s `findInterval(left.open = TRUE)` mapping, and the empty `high` case.
- The samples script's matching of the floor-above-0.5 cells.
- `recovery_run.R`'s check column and its `keep_others()` merge.
- `recovery_tables.R`'s `cbind(check = ...)` (column named `check`, spaces kept).
- Every mutation row's source string: all 761 rows match exactly once in their files, and no id repeats.
- No non-ASCII outside comments in any digested file, so the deparse is locale-stable.
- The removal and multi-scale articles still read one `gof` row and the old in-rule wording. task_plan lists both rewrites after the rebuild, so neither is a finding here.

index, diff and changed files read from file
