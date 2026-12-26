## Checklist read

- `code-check-python.md`: in full.
- `code-check-r.md`: read "Cross-function consistency for label/string normalization", "Tests that silently do not run", "testthat counts an uncaught error under `error`, not `failed`" (its opening part), "A `skip_if_not()` skips only its own `test_that()` block", "Under `R CMD check`, tests run from a temp dir against the INSTALLED package", "A `data-raw/` script must load the source tree, not the installed package", "`system2(stdout = TRUE)` warns on a non-zero exit", "Rscript reads a script as it runs". The other 130 headings were not read beyond their index lines.
- `code-check-shell.md`: read "A `pgrep -f` waiter", "An Actions `run:` step", "Parallel writers sharing one output file" (first part of each). The other 74 were not read beyond their index lines.
- `code-check-spatial.md`: no heading read in full (nothing spatial in the diff); 103 not read.
- `code-check.md`: the prose of all 14 H3 under `## Mechanisms`, and "Documentation Staleness". The other 24 were not read beyond their index lines.
- index, diff and changed files read from file (the CSV logs sampled by their headers and summary rows, and compared by script).

## What was checked and held

- `check_time-split.R` against 9c47b48 with the runner tables: same top-level expressions for all three models, and every one of 881 mutation rows picks the same tests.
- `check_time.R --compare`: same tests and counts across all runner tables (667) and all local tables (640).
- `research/`, `CLAUDE.md`, `tests/testthat.R` and the logs README: the worker-count table, mean ratios, serial and side-by-side times, probe times, the 24 + 3 mutation rows and the Mac OpenMP claim match the CSVs, logs, job logs or installed builds.
- Text for home paths, temp paths and host names in the new logs, scripts and planning files: none found. One private repository name, below.

## Findings

- **[severity: security]** planning/active/progress.md:37 (kind: private repository name).
  - **Rule:** none
- **[severity: bug]** research/bayesian_alignment_multiscale.md:220 — the `gof_keeps_missing` row still says the stop-after-a-batch construction is in `tests/testthat/test-recovery-multiscale.R`. The split moved that test ("replicates stopped after a batch with a positive are not read as a stopping rule, and the check fails") to `tests/testthat/test-recovery-multiscale-hard.R`, and the main file no longer mentions it. `research/recovery.md` was re-pointed for the same test; this copy was missed, and the alignment check does not read a path in a row's prose, so it passes.
  - **Rule:** code-check.md "Documentation Staleness"
- **[severity: fragile]** tests/testthat.R:16 — the thread and worker settings apply only when `NOT_CRAN` is exactly `"true"`, while testthat 3.3.2's `skip_on_cran()` runs every test for any `as.logical()` true value (`TRUE`, `True`, `T`). With `NOT_CRAN=TRUE` on Linux, `R CMD check` runs the full recovery suite side by side with 2 processes and OpenMP left at a thread a core: the case the branch measured at several times the serial time. The check's own runner sets `true`, so CI is not affected. `isTRUE(as.logical(Sys.getenv("NOT_CRAN")))` matches testthat.
  - **Rule:** code-check-r.md "Cross-function consistency for label/string normalization"
