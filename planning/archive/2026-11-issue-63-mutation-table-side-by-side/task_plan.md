# Task: Run the mutation table's rows side by side (#63)

`data-raw/recovery_mutate.R` runs its rows one after another in one copy of the package: plant a defect, run the tests the row names, restore the file. It uses one core. At #14 the table has 536 rows and took 4 h 10 min on the machine the bundles name, which has 16 cores.

Plan approved by the owner at the gate, 2026-11-24 (decisions below are the plan's recommendations, approved with it).

## Context

`data-raw/recovery_mutate.R` plants one defect at a time in a single worktree and runs the
tests that row names, on one core. At #14 (536 rows, `20261123_i14_recovery_mutate_richness.txt`)
the run took 4 h 10 min: 17.5 min for the suite with no mutation, then 233 min of rows. Rows over
60 s (52 of them: overlap's live file at 446 s, multi-scale's at about 300 s) take 84% of that
time; the median row takes 2 s. Each row already runs in its own `Rscript` (`run_tests()` calls
`system2`), so rows can run side by side as separate processes, each in its own worktree.

Estimated from #14's row times, with the longest rows started first (no allowance for
contention): rows alone take 58 min at 4 workers, 39 at 6, 29 at 8 and 15 at 16. The longest
row is 7.4 min, which sets the floor. Add the 17.5-min no-mutation run.

## Decided at the gate

- **Workers:** `--workers=N`, **default 4**. That is a quarter of the M4 Max's 16 cores, the
  machine the bundles name and the owner's daily driver: about 75 min for the whole table
  instead of 4 h 10 min. `--workers=8` takes about 46 min. N is refused unless it is a whole
  number from 1 to `parallel::detectCores()`. The log's header records N and the core count.
- **Mechanism (decided, not asked):** the main process runs each row as its own `Rscript`, with
  `system2(wait = FALSE)` through `sh -c '… > out 2>&1; echo $? > rc'`, and polls the `rc`
  files. There is no `makeCluster` and no fork. A cluster's `clusterApplyLB` would hold back
  every result until the end, so a 75-min log would print nothing until it finished. With
  polling, each row writes a line as it ends, and a row that crashes still leaves its `rc`
  file. Every `R` process stays single-threaded, so the issue's BLAS concern does not arise.
- **Order:** the slow rows start first. A row's expected cost is the seconds the no-mutation run
  spent on the tests in the files the row's filter selects. testthat's frame gives each test's
  `real` time. The filter is matched against file stems as in the existing "no test ran in"
  check. Rows are sorted by that cost, longest first, with ties kept in table order. Because the
  costs are measured in the same run, no timing table has to be maintained.
- **The no-mutation run stays one serial process.** It is the guard the table rests on, and its
  file list feeds the "no test ran in" check. Splitting it across workers would save about
  13 min, and it is left out of this pull request.
- **The log:** one progress line per finished row (`done k of n: <id> NOTICED (stamp, s)`). Then
  the row blocks in table order, in the current format plus the row's own seconds, followed by
  the noticed count and the list of tests no row turned red, computed as now.
- **Proof that only the time changes:** both runs on the M4 Max, at the same commit (this
  branch's tip after review). First the parallel run at the default of 4 workers, alone, so its
  time is clean. Then the serial reference: `main`'s current script, copied out, run against
  that commit. This works because the branch changes the driver and not the `mutations` list,
  and the copy shows that list is identical. The two logs are compared row by row by a new
  script. That keeps the daily driver busy for about 5.5 h, run unattended from the M1 Max over ssh as
  `long-runs-on-the-other-mac` describes.
- **No NEWS entry:** `data-raw/` is not part of the installed package.

## Phase 1: Run the rows side by side

- [x] Split `run_tests()` into building the code, running it, and parsing the output. The
      `TEST` line gains the test's `real` seconds, and the parsed result keeps them by file.
- [x] Parse `--workers=N` apart from the row ids. Refuse a bad N. Record N and
      `detectCores()` in the header.
- [x] Create one worktree of HEAD per worker (`tempdir()/peek_mutate_<k>`). Each is removed by
      `git worktree remove --force` on exit, and each must be clean at the end.
- [x] Compute each row's expected cost from the no-mutation run and order the rows by it.
- [x] The dispatcher: plant the row in a free worker's copy, start its run, and poll the `rc`
      files every 2 s. When a row ends: restore the file, confirm it equals the original
      (`identical(readLines())`), parse the output, record the result and print the progress
      line. A missing `RESULT` line still reads as "the test run itself stopped".
- [x] Print the row blocks in table order, then the counts and the never-red list, unchanged.
- [x] Update the header comment: usage with `--workers`, and how a run works now.

## Phase 2: Check it on chosen rows, and show the new guards red

- [x] On the M1 Max, by id, about 8 rows (done with 12 fast rows after the first attempt, at 9 rows with the slow ones, outran a loaded M1 Max: `findings.md`) mixing fast and slow (including one `recovery-overlap$` row and
      one `recovery-multiscale` row). Run them at `--workers=1` and at `--workers=3`, and with
      `main`'s script, and compare verdicts, counts and red tests.
- [x] Show each new guard red by hand, recording it in `findings.md`: a bad `--workers`; a
      worker copy left changed; a row whose `Rscript` dies (a planted `quit(status = 2)` in its
      code) read as stopped, not as hanging the run. (After the plan review: the Rscript is
      killed from outside by its pid; and an interrupt mid-run leaves no Rscript and no worktree.)

## Phase 3: The comparison script

- [x] `data-raw/recovery_mutate-compare.R <log a> <log b>` checks:
  - the same rows in the same order, with the same verdict, the same failed, error and test
    counts, and the same red tests for each row;
  - the same noticed count and the same never-red list.
  It exits 1 on any difference and prints each one.
- [x] Show it red by hand: two logs that differ in one row's red line.

## Phase 4: Review, then the two full runs

- [x] `/code-check branch`, then merge `origin/main` (before the long runs, as `CLAUDE.md` says).
      Clean after 3 rounds (round 1: two findings, fixed; rounds 2 and 3 clean); `main` had not moved.
- [x] Push. On the M4 Max, in a fresh clone under `/tmp` at the tip:
  - the parallel run at the default of 4 workers →
    `data-raw/logs/recovery_run/<date>_i63_recovery_mutate_workers4.txt`;
  - then `main`'s script, copied out, at the same commit →
    `<date>_i63_recovery_mutate_serial.txt`.
  Before the serial run, check the copied script's `mutations` list against the branch's by
  `digest`.
- [x] Copy both logs back with checksums, run the comparison, and commit the logs with its
      output.

## Phase 5: What the repo says about the table

- [x] `research/recovery.md`, "Each guard shown red": how the table runs now, the timing at 4
      workers against the serial run's, and the row-by-row result.
- [x] `CLAUDE.md`: the timing in "What peek#11 added" (211 min at 338 rows) and the instruction
      to run the table: give `--workers` and the new time.
- [x] `data-raw/logs/recovery_run/README.md`: the `_workers<N>` and `_serial` segments, and the
      comparison script.
- [x] (After the plan review) `research/public.md`, "Every guard shown red": the serial run is one
      full run at a named commit after #14 merged; record it there with its result.
- [x] (After the plan review) say where the new log's stamps are each row's finish time.

## Owed at the end (reported, done after merge)

- [ ] Mark move 1 of `planning/backlog.md` (#66) done by hand once the pull request merges.

## Validation

- [x] Tests pass (the suite is unchanged; the no-mutation run in Phase 4 is the full suite)
- [x] `/code-check` clean (once over the branch with `/code-check branch`)
- [x] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

The proof is the Phase 4 comparison: every row's verdict, counts and red tests, and the
never-red list, identical between the parallel run and `main`'s serial script at one commit
on one machine. The time is read from each log's `started` and `finished` stamps.

