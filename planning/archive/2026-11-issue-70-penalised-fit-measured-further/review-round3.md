# Code-check round 3: #70 penalised-fit measurement (branch at 8456056, base c2d014b)

## Checklist read

- code-check-python.md: read in full (no Python in the diff).
- code-check.md: the prose of every H3 under `## Mechanisms`, table rows skipped (all fourteen;
  the last two, "Serialization loses meaning silently" and "One fact derived twice", read as far
  as their remedies). Under "Rules that stand alone": "Do not edit files a long test run is
  reading". Remaining standalone headings not read: about 20.
- code-check-r.md, by heading: "Forked `parallel::mclapply()` workers segfault in `glm.fit` under
  macOS Accelerate BLAS"; "`clusterApply()` returns `NULL` for no tasks, not an empty list";
  "Rscript reads a script as it runs, so never edit a script while a run of it is in flight";
  "`tryCatch()` nests its handlers, so a `stop()` in one is caught by a later one"; "testthat
  counts an uncaught error under `error`, not `failed`"; "A `function(...)` mock hides arguments
  the real callee no longer accepts". The rest of the file's headings (about 140) not read: none
  names a tool or shape this diff uses beyond these.
- code-check-shell.md: index entries only for the shell the diff reaches (runs_launch.sh word
  splitting of the list's `command`, which is unchanged); no section read in full. About 110 not
  read.
- code-check-spatial.md: not applicable (no spatial code); no section read.

index, diff and changed files read from file. Round 2's fixes read from round2-fixes.diff.

## Mechanism

The shared assumption behind R1's and R2's findings: **where (and when) the main process observes
a result is where (and when) the work and its checks happen.** R1: errors surfaced only where
results were collected, at the end. R1: a test file was "owned" by the row that named it, while
other rows' filters also reached it. R2: stopping the main process was taken to stop the work on
the workers. Round 2's task split moved part of the work's own checking into the place where
results are printed, and printing runs in design order, not in the order the work finishes.

Each place that assumption reaches in this diff:

| place | holds? |
|---|---|
| A task's own errors and guards (the stand-in at lambda 0, `calls != 4L * reps`, `calls != 2L * reps`, the refit errors): they run inside `design_part()` on the process that does the work and come back as an error value at once | holds: `stop_on()` is reached on the first receive of a failed task |
| The checks that read more than one part ("moved no estimate", the refits at sd 2.5 equal the sd 2.5 run's mean) in `finish_design()` | **does not hold**: Finding 1 |
| Stopping the run stops the workers (`tools::pskill(pids)` in `finally`) | holds: measured, a PSOCK worker busy in a 60 s loop was gone 1 s after the main process's `stop()`, and `stopCluster()` after the kill neither hung nor errored |
| `calls`, `dropped`, `unconverged` counted by the stand-in where the fit runs and read by the same task | holds: one part runs wholly on one process, and each part resets them |
| The generator: the bootstrap stand-in saves and restores `.Random.seed` in the globalenv of the process `recovery_run()` seeded | holds: on a worker both are the worker's globalenv (functions exported from globalenv bind to the worker's) |
| The failure branch's `flush_designs()` before `stop_on()` printing an earlier design that would preempt the failing task's message | holds: every flushable design was already flushed after the previous success, and the failing task is not put in `done`, so the call has nothing new to do |
| The new test file reached only by its own mutation row | holds: no row's `tests` pattern (alternatives included) matches `penalty-units` |
| `finish_design()`'s `got[[1]]` is the ml part, and `res$part == paste0("sd_", sensitivity$prior_sd)` names a part that exists | holds today (parts are built `c("ml", sd_...)`, and 2.5 is among the penalties) |

## Findings

- **[severity: bug]** data-raw/recovery_run-penalised.R:408-431, 446-453, 482-491 — On workers,
  the checks that read more than one part of a design run only when `flush_designs()` reaches
  that design in design order, not when its parts are done. `finish_design()` holds both
  cross-part guards ("the penalty of part ... moved no estimate", line 415; "the refits at sd 2.5
  are not the run's fits at that scale", line 423), and `flush_designs()` calls it for design k
  only once designs 1 to k-1 are complete. `hand_out` deliberately runs `covariates`, `split` and
  `falling_p_by_pass` first, and `split` and `falling_p_by_pass` are the 11th and 12th of the 14
  designs, so their guards fire only after every design before them has finished: in the `pen`
  and `penboot` runs of runs_list.tsv, at about the end of the run. Before round 2 both guards
  ran inside `design_body()` on the worker and failed at once; the split moved them into the
  print path, so this is round 1's defect (a stop held until results are collected) back for
  these two guards, and it contradicts the usage text at lines 24-27 ("a design that stops ...
  ends the run at once"). A serial run is unaffected (tasks run in design order, so the guard
  runs right after the design's last part), so a worker run and a serial run differ in when a
  stop lands. Measured in a copy of the script with `design_part()` replaced by sleeps and the
  `split` penalty made to move nothing (`--workers=2 1 bootstrap 2
  camera_weeks,pcr_visits,drops,split`): all four of `split`'s parts were done about 2 s in, and
  its guard fired at 21.6 s, after every part of the three earlier designs. Running the
  cross-part checks when a design's last part arrives, and deferring only the printing, would
  keep the log order and the fail-fast contract both.
  - **Rule:** none

## Verified clean (round 2's fixes)

- The task split's claim that a part's numbers do not depend on where or after what it runs:
  every part starts from `recovery_run()`'s `set.seed(seed)` or the ml loop's own, the counters
  are reset per part, and the bootstrap stand-in restores the generator.
- The kill: `pids` come from the cluster's own nodes; `finished` is set only after the last
  receive and flush; every stop inside the `tryCatch` (a task error, a `finish_design()` guard, a
  dead worker's read error in `recvOneResult()`) reaches `finally` with `finished` FALSE.
- tests/testthat/test-penalty-units.R passes in a clone at 8456056 (13 expectations, 0 failed,
  no error).
