# Findings — Run the mutation table's rows side by side (#63)

## Issue context

**If we do it:** the whole mutation table takes a fraction of its wall-clock time, so the run every model's pull request ends on stops being an evening's wait. **If we never do:** the table runs one row at a time on one core, and grows by 60 to 70 rows a model; nothing breaks.

## Problem

`data-raw/recovery_mutate.R` runs its rows one after another in one copy of the package: plant a defect, run the tests the row names, restore the file. It uses one core. At #14 the table has 536 rows and was 3.5 hours in, with about an hour to go, when this was filed, on the machine the bundles name, which has 16 cores.

The time is uneven, which also makes a progress-based estimate of when it ends wrong. In the run at `115ab9c` (#14), measured from the log's stamps:

- the whole suite before any row: 17 minutes;
- 30 rows naming `recovery-occupancy`: about 3 minutes each; 20 naming `recovery-multiscale`: about 5 minutes each (#13's log: medians 172 s and 292 s);
- these 50 rows are about 90% of the time; the median row takes 8 s.

## Proposed Solution

Run rows side by side, each worker with its own `git worktree` of the commit (a row edits a file in place, so workers cannot share a copy), on socket workers (`parallel::makeCluster()`, not forks: `code-check-r.md`, forked `mclapply()` and Accelerate BLAS). Start the slow rows first so the long ones do not end the run alone. The log keeps one block per row in the table's order, so a log stays comparable with earlier ones, and the end-of-run list of tests no row turned red is computed as now.

Things to settle in the plan:

- **How many workers.** The machine is someone's daily driver; a worker count argument with a modest default, and the log records it.
- **Whether a live recovery file is itself parallel anywhere.** Measured at #14: one R process at 100% of one core, so no.
- **Proof it changes nothing but time:** the by-id rows and one full run compared with a serial run of the same commit, row by row (`NOTICED`, counts, red tests).
- **The guards in the script stay:** clean tree, every edit applying once and parsing, the suite clean with no mutation, every copy left unchanged and removed at the end.

A rough bound: with 8 workers and the 50 slow rows spread across them, the table runs in the suite's 17 minutes plus about 25 to 35 minutes.

Relates to #14


## Row times at #14 (measured 2026-11-24 from the log's stamps)

From `data-raw/logs/recovery_run/20261123_i14_recovery_mutate_richness.txt` (commit `115ab9c`, M4 Max): no-mutation run 17.45 min; 536 rows, 233.1 min of rows, median 2 s (stamps are whole seconds). 52 rows over 60 s carry 84% of the row time. Longest: `ovl-series-half` and `ovl-interval-unmoved` 446 s (`pk_fit_overlap|recovery-overlap$`), then multi-scale rows at 292 to 323 s. Longest-first greedy over those times, no contention: 2 workers 116.5 min, 4 58.3, 6 38.9, 8 29.1, 10 23.3, 12 19.4, 16 14.6.

## The comparison script shown red by hand (2026-11-24)

`data-raw/recovery_mutate-compare.R` on #14's log (`20261123_i14_recovery_mutate_richness.txt`)
against itself: SAME, exit 0. Against copies edited by `perl` in one place each, exit 1 every
time: the first `red:` line removed (`sim-swap: red only in a: ...`); the first verdict flipped
to UNNOTICED; the first row's failed count set to 0; one test removed from the never-red
list; and `/dev/null` (no rows). Against #13's log: DIFFERENT, 70 rows only in a.

## Phase 2, first attempt: the M1 Max too loaded, and the interrupt guard shown (2026-11-24)

Nine rows by id (`sim-swap interval-90 state-gradient-psi-only ms-gof-no-zero ovl-sim-lengths
point-held-to-coverage effort-period-unsorted ovl-series-half ms-stop-rule`), three runs at
once from 17:33Z: the new script at `--workers=1` and `--workers=3`, and `main`'s script.
Each no-mutation run took 35 min (214 tests, 0 failed, 1 skipped as expected). The M1 Max's load
average was 37 on 10 cores (another session's four `build.R` jobs), and the test processes
got 6 to 11% of a core, so the overlap and multi-scale rows would have outrun the 3 h cap.
`main`'s script had finished 3 rows, all NOTICED.

The interrupt, shown: `kill -INT` to the two new runs at 18:30Z, during their first rows (four
test processes between them, all overlap or multi-scale). Within 15 s every test process was
gone (the wrappers print `Terminated: 15`), the four worktrees were deregistered and their
temp directories removed, and each run ended `Execution halted`, exit 1. `main`'s script, sent
the same signal, kept going: R waits out a synchronous `system2()`. Killing its test process
made it log that row as "the test run itself stopped" and start the next; it was ended with
TERM and its worktree removed by hand.

## Phase 2, on fast rows: the three ways agree (2026-11-24)

Twelve rows (`state-inputs-no-psi rich-range-margin visit-flatten ms-lik-theta-order
rich-fit-nan rec-repeat rich-rule-floor ms-lik-hit sim-absent ovl-design-fit-resamples
rich-design-fit-level bar-count-in-units`) at `8402612`, three runs at once on the M1 Max from 18:32Z:
the new script at `--workers=1` and `--workers=3`, and `main`'s script. Each: 191 tests with
no mutation, 0 failed, 1 skipped as expected; 12 of 12 noticed; 52 of 191 tests turned red,
139 under none. `data-raw/recovery_mutate-compare.R` on each pair (w1 and serial, w3 and
serial, w1 and w3): SAME. At 3 workers the two rows the run with no mutation priced highest,
`bar-count-in-units` (303 s) and `rich-design-fit-level` (362 s), started first, at 18:49:45Z,
and ended last, after the ten others. Times are not comparable here: the three ran at once on
a loaded machine. Every worktree was removed.

A dying row, shown: `--workers=2` on `rich-design-fit-level sim-absent rich-fit-nan`, and
`kill -KILL` to the test process of `rich-design-fit-level` 8 s after the run with no
mutation. The run logged it `NOTICED`, "the test run itself stopped" (11 s), finished the
other two, exited 0 and removed its worktrees. A stopped run counts as noticed, as it did when
rows ran one after another.

## Code review round 1: two findings, both reproduced and fixed (2026-11-24)

1. The comparison script read two logs cut short before their closing lines as SAME (two
   copies of #14's log cut before `mutations noticed`: SAME, exit 0, reproduced). It now
   refuses a log without exactly one `no mutation:`, noticed, turned-red and `finished` line,
   in that order: the cut copies stop with exit 1; the whole log against itself, the edited
   red line and the Phase 2 pairs read as before.
2. On a stop during the run with no mutation, the handler that ends running tests skipped it,
   since it read only `busy`. Shown: `--workers=2 rich-design-fit-level sim-absent`, INT to the
   main R once the run's pid file existed. At `fabd08e` (before) the log has no `Terminated`:
   the test process was not ended; its wrapper failed only because the temp directory had gone
   (`rc.tmp: No such file or directory`), which a run past loading would not notice. At
   `3337bb3` (after) the log has `Terminated: 15`, the process is gone within 15 s, and the
   worktrees and temp directory are removed. The handler now ends any run whose pid is written
   and whose exit status is not.

## Phase 4: the side-by-side run on the M4 Max (2026-11-24)

At `06c5ff5`, in a fresh clone (`/tmp/peek-63-table.XEiuRQ` on the M4 Max), `--workers` at its default
4, of 16 cores (12 performance, 4 efficiency). Started 19:22:57Z, finished 21:33:24Z: 130.5 min,
exit 0. No mutation: 436 tests, 0 failed, 1 skipped as expected, 18.0 min. Rows: 112.4 min.
537 of 537 noticed; 422 of 436 tests turned red, 14 under none. Log copied back, md5
`43bd100eeb104d46ff10a9608f6600a8` at both ends. Another session ran short R jobs on the M4 Max meanwhile;
the load average stayed 7 to 9 with this run's four test processes at about 95% each.

Rows ran slower side by side than alone. Against #14's serial run (`115ab9c`, a few rows
fewer and comment-only changes since): the row seconds sum to 448.5 min here against 233.1
there. The 52 rows over 60 s there took 374.5 min here against 196.3 (median 1.72 times, from
1.39 to 3.17); the rest 74 min against 36.7. The longest-first order packed the workers: summed
row seconds over 4 is 112.1 min against the 112.4 the rows took, and the last row over 60 s
ended 17.8 min before the run did. So 4 workers gave the whole table 1.9 times, not 4: the
gate's estimate of 75 min assumed a row runs as fast beside three others as alone. The serial
run at the same commit, on the same machine, measures the slowdown row by row.

## Phase 4: the serial reference, and the comparison (2026-11-25)

`main`'s script (`git show origin/main:data-raw/recovery_mutate.R`, `mutations` digest
`138d19df644888db936894a47dcca36d`, 537 rows, the same as the branch's) run in the same clone at
`06c5ff5` after the side-by-side run: started 21:33:30Z, finished 02:02:02Z, exit 0. No mutation
17.9 min (436 tests, 0 failed, 1 skipped as expected), rows 250.7 min, whole 268.5 min. 537 of
537 noticed; 422 of 436 turned red, the same 14 under none. md5 `85de000d9c99f989cded3968b4f62382`
at both ends. `data-raw/recovery_mutate-compare.R` on the two logs: SAME, exit 0, saved as
`20261124_i63_recovery_mutate-compare_workers4-serial.txt`. Both logs name `06c5ff5`.

Time, same commit and machine: 130.5 min against 268.5 (2.06 times), rows 112.4 against 250.7
(2.23 times). Row seconds side by side 448.5 min against 250.7 serial: 1.79 times as long. The 52
rows over 60 s serial (84% of serial row time): median 1.66 times, 1.19 to 3.06. The other rows
74.0 min against 39.1. Longest row serial `ovl-series-half` 484 s; side by side
`ovl-interval-unmoved` 827 s. The serial run's rows were a median 5% slower than #14's (another
session's test suite held one core for part of it).

The 14 tests no row turned red are each a kind `research/recovery.md` gives a reason for (how
a fit prints 2, the naming scheme 2, DESCRIPTION's tagline 1, eight same-seed tests, `goccu()`
at 23 samples, skipped), so `research/public.md`'s "Every guard shown red" row is met by the
serial log, a full run at a named commit after #14 merged.

One line of `data-raw/recovery_mutate.R` (the restore check) was wrapped after the runs for
lintr's 120 characters; no behaviour changed, and the logs name `06c5ff5`, where they ran.

## Code review round 4 (the docs after the runs), and `main` merged in (2026-11-25)

Four findings, each checked and taken. (1) "2 hours 11 minutes" was 130.45 min rounded twice:
now 2 hours 10 minutes in `research/recovery.md` and `CLAUDE.md`. (2) The slowdown was put down
to the rows alone, on idle cores; other work ran on the M4 Max during both runs, so the 1.79 is
now stated as measured, with what it does not separate. (3) `main` had moved: #67 (PR #75) added
two rows (`keys-first`, `refs-entry`; 539 rows), four tests and a paragraph to richness's "Each
guard shown red". Merged at `38da9ef`: `research/public.md`'s header and `research/recovery.md`'s
paragraph conflicted and were joined, ours first, saying the run came before #67's rows. `main`'s
changes under `R/` are comments only. The two rows run by id at `38da9ef` on the M1 Max: both noticed,
three of the four references tests red, the fourth the `.bib` test #67 gave its reason for
(`20261125_i63_recovery_mutate_references.txt`). The guard row names it, and its "waits on"
cell now says any change that adds rows is run by id and the whole table again before the flip.
(4) "the fourteen kinds above" named tests, not kinds: now "the fourteen tests".

## Errors Encountered

| Error | Resolution |
|-------|------------|
| The first verdict edit compared SAME | `/usr/bin/sed` is BSD and has no `0,/re/` address, so the "edited" file was byte-identical (`cmp` silent). Edited with `perl` instead; then red. The probe was broken, not the script |
| A first interrupt probe hit the run before its worktrees existed | On the loaded M1 Max the run took longer than 25 s to set up; the probe now waits for the worktree and the pid file |
