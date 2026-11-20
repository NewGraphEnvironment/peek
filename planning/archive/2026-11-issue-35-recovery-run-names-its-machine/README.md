## Outcome

A logged recovery run now says which machine made it, and the reason one design's third
decimals differ between two machines is measured and written down. `recovery_machine()`
(`R/recovery.R`) names a machine by what can move a number: R's platform, the OS and its
version, the CPU, and the BLAS and LAPACK libraries, never the host's name. The logged run and
the penalised run print it, the logged run stores it in the bundle (`built$machine`), and
`data-raw/recovery_tables.R` writes it into `research/recovery.md` as a table of the logged
run, refusing a bundle that is not of the run the six CSVs are of. The logged run prints a
note when it replaces a bundle made on another machine. `data-raw/recovery_run-fits.R` prints
one design's fits a line each and compares two machines' outputs. The logged run was made
again on the machine `main`'s bundle came from, and no number moved. The owner chose this at
the gate over rounding and over trying to remove the cause (2026-11-18).

What was learned. The issue asked for the BLAS and the platform, and both were the same on the
two machines, as was every field the log already printed: they differed in macOS and CPU, so
the record carries those. The difference was thought to be 1 to 4 fits of 2,000; it is 579,
of which the three shares are what is left after counting. The plan review moved a comment
pass ahead of the long runs and had the copy back from the other machine proved by checksum.
Four rounds of the branch review found twelve fragile points and no bug, every one in the new
comparison script, the tables script or the dirty-tree list the run scripts share, and
rounds 2, 3 and 4 each found something inside the fix before. Round 3 named the mechanism: a
claim about a whole, held by a hand-kept list of its parts written apart from the code that
reads or prints. The fixes that ended it took the second list away (a checksum of the whole
output in place of per-field checks; the bundle as the one source of the logged run's rows,
seed and digest; every recorded field compared by its own name, an unknown one a stop). It
ended on an enumeration of 47 places, not on a quiet round.

Two wrong turns are in `progress.md` and `findings.md`: a probe whose output path began with
an unset `TMPDIR`, which ended in a second with nothing run; and a waiter that exited at once
on a `pgrep` error and read as the runs having finished.

## Measurement

The two machines, 2026-11-18: R 4.5.2 `aarch64-apple-darwin20`, unmarked 1.5.2, Accelerate
BLAS and R's LAPACK 3.12.1 on both; macOS 15.6.1 on an Apple M1 Max, macOS 26.6.2 on an Apple
M4 Max.

The same 2,000 surveys of three designs, fitted on both at `39f26ef` and compared fit by fit:

| design | fits that differ in a column | in a start, code, failed check or coverage |
|---|---|---|
| `split` | 579 | 22 |
| `camera_weeks` | 0 (the same 2,000 lines) | 0 |
| `low_p` | 0 (the same 2,000 lines) | 0 |

On `split`: 551 fits differ in the log-likelihood at 5 decimals, 148 by more than 0.001, 65 by
more than 0.01, the largest by 0.49976; 421 in a coefficient at 4 figures; 248 in the estimate
of p, 23 by more than 0.001, the largest by 0.00639; the start kept in 9, the optimiser's code
in 10, the failed checks in 11, coverage in 2. The logged run's three shares are 1,898, 1,316
and 1,896 fits of 2,000 on the M4 (0.949, 0.658, 0.948) and 1,894, 1,317 and 1,898 on the M1
(0.947, 0.6585, 0.949). One `split` fit from the default start: 100 gradient evaluations,
convergence code 1. On the M1 the script's footer reads `split`'s rows "not reproduced" with
the code, R, unmarked, seed and count of surveys the logged run's and the machine not; on the
M4, "reproduced" for all three with nothing differing.

What changed because of them: the remedy (the cause cannot be removed without changing how
peek fits, and rounding cannot promise agreement, so the run records its machine); the fields
recorded (OS and CPU, which the issue did not ask for and which are what differ); and
`CLAUDE.md`'s rule to rebuild on the machine the bundle names.

The logged run at `dda8c19` on the M4, 21 minutes: the six CSVs byte for byte as committed
(on the M4, `git status` after the run showed the bundle alone changed), and all 11 elements
of the bundle but `built` and `digest` `identical()` to `main`'s. The mutation table at
`39f26ef` on the M4, 108 minutes: 230 of 230 defects noticed, 191 of 198 tests red under at
least one, the 7 under none the seven `research/recovery.md` gives reasons for. The suite: 198
tests, 0 failed, 0 skipped. `R CMD check`: 0 errors, 0 warnings, 1 note (a clock check).

The verdict is in `research/recovery.md`: "Outside it", `split`, and the table at the head of
"## Occupancy".

## Evidence

`data-raw/logs/recovery_run/20261118_*`: the fit-by-fit comparisons of the three designs
(`_recovery_run-fits_occupancy_*`, with `split`'s two outputs), the logged run
(`_recovery_run_occupancy.txt`) and the mutation table (`_recovery_mutate_occupancy.txt`).
The two `20261118_02_*` files there are not this issue's: they are #21's first run and
mutation table, given those names when `main` was merged into its branch.
The plan review and the four rounds of the branch review are `review-35.md` and
`review-round1.md` to `review-round4.md` here.

Closed by: PR #41
