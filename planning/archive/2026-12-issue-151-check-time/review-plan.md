# Plan review of #151: split the three slowest recovery test files (2026-12-25 UTC)

Blockers raised: 1
Owner forks: 0

A `Plan` agent read the plan against the issue, batch 21 and the code. Each verdict below says
what was probed before folding. No finding was declined.

1. **Blocker: every parallel arm of the measurement would have run one worker.** `setup-r` writes
   `options(Ncpus = 1)` to the runner's R profile, and testthat reads `Ncpus` before
   `TESTTHAT_CPUS`. **Confirmed** in `r-lib/actions` `setup-r/src/installer.ts` and by calling
   `testthat:::default_num_cpus()` with both set (it returns 1). `R CMD check` itself runs tests
   with `--vanilla` and is not affected. Folded: Phase 1.
2. **Acceptance: a 10% rule over two runs on different runners would pick noise.** The check
   workflow's own comment records 1.8 times between runners on the same code. Folded: the rule and
   Phase 4 (arms back to back on one runner, compared within it).
3. **Assumption: `OPENBLAS_NUM_THREADS` set from R reaches parallel workers, not a serial run.** The
   serial process has already loaded BLAS. Accepted as inferred, at no cost. Folded: Phase 4.
4. **Gap: per-test seconds are near zero in a parallel run, and `proc.time()` misses live
   workers.** **Confirmed** for seconds with a two-file package: two tests sleeping 2 s read 0.003
   and 0.019 s. Folded: Phases 1 and 4.
5. **Gap: the measuring workflow would not run as described** (the package is never installed,
   `main` has no `check_time.R`, `main` moves). Accepted from the files. Folded: Phases 1 and 4.
6. **Acceptance: nothing checked the worker count under the real `R CMD check`.** Folded:
   Validation.
7. **Acceptance: the identity check misses a weakened test, and two tests share a name.**
   **Confirmed**: "the designs are the ones the plan fixed, each marked standard or hard" is in both
   the occupancy and multi-scale files. Folded: Phase 2 and Validation.
8. **Acceptance: "still noticed" can pass while a moved block no longer turns red.** **Confirmed**:
   24 rows of the last full table were turned red only by the three files. Folded: Phase 2.
9. **Gap: the claim about a local run was not measured, and a user environment may already set
   `TESTTHAT_CPUS`** (this session's does, to 4). **Confirmed**. Folded: Phases 1, 3 and 5.
10. **Gap: record items** (two designs test headers name the live files; `start-first` globs are
    anchored; the alignment and mutation-row logs are committed). **Confirmed** for the headers.
    Folded: Phases 2 and 3.

Found sound by the review: `TESTTHAT_CPUS` decides the count under `R CMD check`; `--as-cran`'s
core limit does not reach callr; only the three anchored mutation rows miss a `-hard` file; the
four alignment citations the plan moves are the right ones.

## Files the plan names

```
tests/testthat.R
tests/testthat/helper-recovery.R
tests/testthat/test-recovery-overlap.R
tests/testthat/test-recovery-multiscale.R
tests/testthat/test-recovery-occupancy.R
tests/testthat/test-recovery-overlap-hard.R
tests/testthat/test-recovery-multiscale-hard.R
tests/testthat/test-recovery-occupancy-hard.R
tests/testthat/test-recovery-overlap-designs.R
tests/testthat/test-recovery-multiscale-designs.R
DESCRIPTION
.github/workflows/R-CMD-check.yaml
.github/workflows/check-time.yaml
data-raw/check_time.R
data-raw/recovery_mutate.R
data-raw/bayesian_alignment_check.R
data-raw/logs/recovery_run/20261202_i109_recovery_mutate_table.txt
research/bayesian_alignment.md
research/bayesian_alignment_multiscale.md
research/recovery.md
research/lessons.md
CLAUDE.md
planning/backlog.md
```
