# Findings — The logged recovery run gives different third decimals on the two machines, on the split design (#35)

## Issue context

**If we do it:** a logged recovery run made on either machine gives the same file, or the files say which machine made them, so a third-decimal change in `research/recovery.csv` is never mistaken for a change in the code. **If we never do:** every time the bundle is rebuilt on the other machine, three numbers of the `split` design move and someone has to work out again that the code did not.

## Problem

The logged recovery run (`data-raw/recovery_run.R occupancy`, 2,000 surveys a design, one seed) gives different numbers on our two machines for one design, `split`, and identical numbers for every other:

| quantity, `split` | run logged at `61b569c` | run logged at `458de81` |
|---|---|---|
| coverage of p | 0.948 | 0.949 |
| fits the optimiser's check flags | 0.949 | 0.947 |
| fits flagged at the boundary, headline row | 0.658 | 0.6585 |

That is 1 to 4 fits of 2,000. The second column was made twice on one machine: from the branch of #2, and from `origin/main`'s own code in a worktree (2026-11-17), with the same three numbers. So the code is not the cause. `split` is the design where occupancy has no finite best slope and fits stop at a limit, which is where the last digits of an optimiser would matter; that reading is a guess, not measured.

`tests/testthat/test-recovery-bundle.R` is not affected: its digest is of the code, and its fingerprint runs the standard designs.

## Proposed Solution

One of:

1. **Record the machine in the run.** The log and the bundle's `built` gain the machine's BLAS and platform (`sessionInfo()`), and `research/recovery.md` says which machine its tables are from. Cheapest, and it makes the difference legible.
2. **Round what is written** for hard designs to what both machines agree on.
3. **Find the cause** (the optimiser's stopping rule on `split`, the linear algebra library) and remove it.

Until then: rebuild the bundle on one machine, and read a third-decimal change on `split` against this issue.

Found while merging `main` into #2's branch. `research/recovery.md`, "Outside it", carries the two sets of numbers.

Relates to #2, #19

## The two machines, read on 2026-11-18 (plan mode, both checkouts at `9d854e8`)

| | this Mac | the other Mac |
|---|---|---|
| R | 4.5.2, `aarch64-apple-darwin20` | the same |
| unmarked | 1.5.2 | 1.5.2 |
| BLAS | Accelerate (`libRblas.dylib -> libRblas.vecLib.dylib`) | the same |
| LAPACK | R's own `libRlapack.dylib`, 3.12.1 | the same |
| macOS | 15.6.1 (Darwin 24.6.0) | 26.6.2 (Darwin 25.6.0) |
| CPU | Apple M1 Max | Apple M4 Max |

Over a non-login ssh, `sysctl` is not on `PATH` on the other Mac: call `/usr/sbin/sysctl`.

## The cause, measured before the plan (2026-11-18, 14:58 to 15:01 UTC)

The probe: `recovery_designs("occupancy")$split`, `set.seed(20261115L)`, 2,000 times
`simulate()`, `fit()`, `targets()`, `states()` in `recovery_run()`'s order, one line a fit, on
both Macs at once from the same code piped to `R --vanilla -s`; the two outputs pasted side by
side and counted with awk. Nothing was written to either checkout, and the output was not kept:
Phase 3 repeats it with a committed script and log.

| | M1 | M4 |
|---|---|---|
| fits the optimiser's check flags | 1894 (0.947) | 1898 (0.949) |
| fits flagged at the boundary, headline row | 1317 (0.6585) | 1316 (0.658) |
| fits whose interval covers p | 1898 (0.949) | 1896 (0.948) |

So the issue's first column (`61b569c`, and `main`'s tables and bundle) is the M4, and its
second (`458de81`) is the M1.

Of the 2,000 fits: 556 differ in something printed; 551 in the log-likelihood at 5 decimals,
148 by more than 0.001, the largest by 0.49976; the start kept differs in 9; the optimiser's
code in 10; the headline boundary flag in 1; whether p is covered in 2; the estimate of p at 5
decimals in 248, the largest by 0.00639. 22 fits differ in a start, a code or a flag.

One `split` fit from unmarked's default start: `optim` counts 128 function and 100 gradient
evaluations, convergence code 1 (BFGS's default `maxit` of 100 reached).

`data-raw/logs/recovery_run/20261116_04_recovery_run-penalised_occupancy.txt` (split at 0.658)
prints `Darwin 25.6.0`; the penalised logs before it print `Darwin 24.6.0`.

Timings of the long runs, from their logs, on the M4: logged run 16 min
(`20261117_02_recovery_run_occupancy.txt`), mutation table 89 min
(`20261117_02_recovery_mutate_occupancy.txt`), penalised run 26 min.

## Errors Encountered

| Error | Resolution |
|-------|------------|
| A probe wrote its diff to `"$TMPDIR/..."` with `TMPDIR` unset, so the path was `/split_diff_<pid>.txt` on a read-only root, and the run ended in a second | Keep a probe's output in a shell variable, or name the scratchpad |
| `A=$(local run) &` beside a foreground `B=$(ssh run)`: the assignment is made in a subshell and lost | Start the remote side with `exec 3< <(ssh ...)`, run the local side in the foreground, then `B=$(cat <&3)` |
| `diff` in this shell is a wrapper that prints a coloured word diff | Compare with `paste` and `awk`, or call `command diff` |
