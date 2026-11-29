# Code-check round 2: #70 (branch at 371b998, base c2d014b)

## Checklist read

- code-check-python.md: in full.
- code-check-r.md: read 11 headings: "Forked `parallel::mclapply()` workers segfault in `glm.fit` under macOS Accelerate BLAS"; "`clusterApply()` returns `NULL` for no tasks, not an empty list"; "`tryCatch()` nests its handlers, so a `stop()` in one is caught by a later one"; "`tolerance` in testthat is RELATIVE, so it pins a published figure far more loosely than it looks"; "A `function(...)` mock hides arguments the real callee no longer accepts"; "`on.exit()` at a script's top level never fires"; "`ifelse()` with an all-NA test returns a logical vector, whatever `yes` and `no` are"; "`[[` on a named ATOMIC vector with an absent key is an error, not `NULL`"; "Rscript reads a script as it runs, so never edit a script while a run of it is in flight"; "`system2(stdout = TRUE)` warns on a non-zero exit instead of raising, so a `tryCatch(error =)` around it never fires"; "Tests that silently do not run". 123 not read.
- code-check-shell.md: none read (the only shell-facing change is two rows of a TSV read by unchanged scripts, which I read directly). 75 not read.
- code-check-spatial.md: none read (nothing spatial). 99 not read.
- code-check.md: the prose of all 14 H3s under `## Mechanisms` (tables skipped). The other 24 headings not read.

## What was run (in a clone under the session scratchpad, never in the repo)

- Short runs serially and on workers (3 designs, 3 surveys, hessian; 3 designs, 4 surveys, bootstrap B = 6): logs identical apart from the timing, start/finish and workers lines.
- The full-run-only path, via a copy of the script with `logged_reps` set to 3 and the
  reproduction guard turned off: on all 14 designs, on 4 and 6 workers, both intervals. Both wrote
  their CSVs (`recovery_penalised.csv` with an unchanged header, `recovery_sensitivity.csv`,
  `recovery_penalised_bootstrap.csv` with `resamples`/`not_inverted`/`not_converged`), the verdict
  table printed, and the guard that the sd 2.5 refits equal the run's means held on every design.
- `tests/testthat/test-penalty-units.R`: 13 passes at HEAD; with the row
  `occ-search-penalty-units`'s edit planted (its old string occurs once in R/utils.R), 8 of 13 fail.
  Of the 60 row filters in recovery_mutate.R, only `penalty-units` matches the new stem.
- unmarked 1.5.2's `nonparboot_internal` read: it retries until the *original* fit's convergence
  is 0, so skipping a fit that did not converge is the right fix; occuPEN has its own
  `nonparboot_update` method, so no `se =` reaches optim.
- A planted stop in one design (3 workers, 300 surveys): finding 1.

## Findings

- **[severity: fragile]** data-raw/recovery_run-penalised.R:417-456 — when a design stops, the
  run ends at once but the other workers do not. `finally = parallel::stopCluster(cl)` only posts
  "DONE" to each socket and closes it. A PSOCK worker reads that only after its current task is
  done, so each busy worker keeps computing its whole design and then exits when it fails to send
  the result. Measured: one design planted to stop, 3 workers, 300 surveys a design. The main
  process exited (rc 1) at 22:56:13Z, and two worker processes, now parented to PID 1, ran until
  22:56:45Z, the end of their designs. On the `penboot` row (14 workers, 2,000 surveys, 100
  resamples) that means up to 13 orphaned R processes, each running for the length of a bootstrap
  design (hours) after the log has ended. On the machine the bundles name, they compete with a
  relaunch after the fix and with the other runs runs_launch.sh starts side by side. That inflates
  the per-design seconds those logs print, and nothing reports them: runs_launch.sh waits only on
  the Rscript it started. The same happens when a worker dies: `recvOneResult()` errors, and
  `stopCluster()` writing to the dead node's socket can raise inside `finally`, stopping before
  the other nodes are told. One fix is to take each worker's PID once the cluster is made
  (`pids <- unlist(parallel::clusterCall(cl, Sys.getpid))`) and `tools::pskill(pids)` in the
  `finally`, before or instead of `stopCluster()`.
  - **Rule:** none

Nothing else found. The round 1 fixes hold as far as I ran them:
- Results print in design order, and a stopped design ends the main process at once (finding 1 is
  the part that does not).
- The new test file's stem matches no other row's filter.
- The share margins are finite at a share of 0. `margin_a` is 6.4 at 2,000 surveys, and the
  short run printed 0.247 at 3.
- `optimHess(control = step)`: the package passes only `reltol` and `maxit`, so `step` is an empty
  list and the Hessian is unchanged. The lambda-0 guard held identical targets and diagnostics on
  every design.

index, diff and changed files read from file
