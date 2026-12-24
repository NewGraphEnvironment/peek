## Checklist read
- code-check-python.md: in full.
- code-check-r.md: by heading. Read "Tests that silently do not run", "testthat counts an uncaught error under `error`, not `failed`", "Inserting a helper between a roxygen block and its function rebinds `@export`", "Under `R CMD check`, tests run from a temp dir against the INSTALLED package" (the selection also matched no section for "`on.exit()` at a script's top level never fires", "`ifelse()` with an all-NA test...", "`match()` treats NA...", "A `function(...)` mock hides arguments...", "A `skip_if_not()` skips only its own `test_that()` block"; for those I worked from their index lines, checked against the code: the offset shift's `ifelse()` test `is.na(h)` is never NA, `on.exit()` sits inside `test_that()`, deployment ids are never NA, and `read_wi()` names `model_only` and `utc_offset` as formals, so neither falls into `...`). About 130 other headings not read; none names a tool or shape the merge uses.
- code-check-shell.md: no headings read; the merge has no shell code. All headings unread.
- code-check-spatial.md: no headings read; the merge uses no spatial library. All headings unread.
- code-check.md: the prose of every H3 under `## Mechanisms` (table rows skipped), including "A fix lands in one of two callers that share a harness", whose merge paragraph I applied: main's added lines since the old merge base, grepped for the reader and for times of day.

## What was checked
- The resolution in the seven conflicted files, against both sides (`git diff 5216b45 HEAD` and `git diff origin/main HEAD`).
- The automatic merges: `R/records-wi.R`, `R/records-wi-checks.R` (both sides' new checks are present, and the offset checks read `dep$utc_offset`, set on `b$deployments` before `wi_checks()`), `R/pk_history_times.R` (the stop on an `NA` offset comes after main's encoding-safe `pk_records_check()`), `vignettes/wildlife-insights.Rmd` (main's `reviewed` chunk reads `n_of()` and `detections` from the `read` chunk; the clock chunks use the `x` of the default read, and `dep` from the `read` chunk), and `data-raw/recovery_mutate.R`.
- Positional calls: main's released 4th position, `model_only`, is kept, so `pk_records_wi(dir, survey, NULL, "drop")` behaves as in 0.5.0. `utc_offset` comes last.
- Mutation table: I evaluated `mutations` from the merged script in a detached worktree and applied the script's own pre-run check to each row: each of the 849 sources is found exactly once in its file, every planted file parses, and no id repeats.
- In the detached worktree: `NOT_CRAN=true devtools::test(filter = "pk_records_wi|pk_history_times")` gave 94 tests, 0 failed, 0 errors, 0 skipped. `devtools::document()` left the tree unchanged, so man/ matches the roxygen. The examples of `pk_records_wi`, `pk_history_times`, `pk_history_units` and `pk_history_build` run.
- Main's added lines since the old merge base: no new caller takes Wildlife Insights times to `pk_history_times()` without an offset. The only tests outside `test-pk_records_wi.R` that use a WI bundle are the branch's own, in `test-pk_history_times.R`. The data-raw scripts call the reader with named arguments. No file in any model's `recovery_sources` is changed by either side.
- No line over 120 characters in the merged R and test files.
- No private text checked or found: the merge adds none of the kinds the repo bars (home paths, host names, private repository names).

## Clean
No issues found.

index, diff and changed files read from file
