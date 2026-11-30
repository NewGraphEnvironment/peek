## Outcome

`data-raw/recovery_mutate.R` now runs the mutation table's rows side by side: `--workers=N`
(4 by default, at most the machine's cores) worktrees of HEAD, each running one row at a time
as its own Rscript, started without waiting and polled for an exit-status file moved into
place; the rows that cost most in the run with no mutation start first. An interrupt ends
every running test process, the run with no mutation included, and removes every worktree.
The log prints a `done` line with counts as each row ends, then the rows in the table's order
with each row's seconds. `data-raw/recovery_mutate-compare.R` holds two logs to the same
result in every row, ignoring what only timing changes, and refuses a log that stopped before
its closing lines. A side-by-side run and `main`'s serial script found the same thing at one
commit, row by row, in half the time. Three wrong turns are kept in `findings.md`: a first
check on chosen rows outrun by a loaded M1 Max (then used to show the interrupt guard), a probe
whose BSD `sed` edit changed nothing and read as a script that missed it, and a slowdown first
put down to the rows alone. The serial run is also the full run after #14 merged that
`research/public.md`'s "Every guard shown red" row waited on, now met.

## Measurement

On the Apple M4 Max at `06c5ff5`, 537 rows: side by side at 4 workers 130.5 min, `main`'s
serial script (as at `4d14dbb`) 268.5 min, 2.06 times as fast; rows alone 112.4 min against
250.7. A row took 1.79 times as long side by side (the 52 rows over a minute alone, 84% of the
time: median 1.66, 1.19 to 3.06), so 4 workers gave about 2 times, not the 4 the gate's
estimate of 75 min assumed; other work on the machine during both runs is not separated from
that. Longest-first packing held: row seconds over 4, 112.1 min, against 112.4. Both runs: 537
of 537 noticed, 422 of 436 tests red, the same 14 under none; the comparison SAME. #67's two
rows, merged in afterwards, noticed by id at `38da9ef`. The durable statement is
`research/recovery.md`, "Richness and coverage", "Each guard shown red", and the method
paragraph under occupancy's "Each guard shown red".

## Evidence

`data-raw/logs/recovery_run/2026112*_i63_*` (the two full runs, their comparison, and #67's
rows at the merge); Phase 2's by-id runs on the M1 Max are recorded in `findings.md`.

## Owed

- Mark move 1 of `planning/backlog.md` (#66) done by hand once the pull request merges.

Closed by: the pull request for #63
