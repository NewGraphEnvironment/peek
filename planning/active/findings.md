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

## Errors Encountered

| Error | Resolution |
|-------|------------|
| The first verdict edit compared SAME | `/usr/bin/sed` is BSD and has no `0,/re/` address, so the "edited" file was byte-identical (`cmp` silent). Edited with `perl` instead; then red. The probe was broken, not the script |
