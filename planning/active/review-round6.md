## Checklist read

- code-check.md: every H3 under `## Mechanisms` in full (14), with "Restore the bug and prove the guard fires" read closely for the mutation rows; `## Rules that stand alone` and later sections by heading only.
- code-check-r.md: by heading; read "Tests that silently do not run", "testthat counts an uncaught error under `error`, not `failed`" and "`sort()` and `order()` collate by `LC_COLLATE`, so a canonical form is locale-dependent"; the rest (about 140) not read, as the diff touches no code they cover.
- code-check-shell.md, code-check-spatial.md: by heading only; none applies to this diff (a reordered test, three mutation rows, a log).
- code-check-python.md: not applicable (no Python in the diff); not read.

## Clean

No issues found.

What was checked, each by a probe, not by reading alone:

- **The reordered hand-worked test** (tests/testthat/test-pk_history_times.R, first block). Its comments still hold: 20:00 UTC at 120 W is 12:00 mean solar, 23:00 UTC at 30 E is 01:00 the next day. With east's row first, `group` puts east before west, so the rows reach the final `lapply()` in row order (east, west) while the instants run west, east: the expected `c(hours(12), hours(1))` is the instants' order and differs from the rows'. Restoring `times-unordered` in a scratch worktree of HEAD and running the file turned exactly that block red; before 5ba5e9e the rows were already in instant order, so nothing could notice it.
- **times-polar-labels**: source string occurs once in R/ (line 234); the swap changes only the `day` labels (both swapped branches still set `NA` through `day != ""`), so no other behaviour moves. Probed in the worktree: only "a day with no sunrise or no sunset has none, and one just inside has both" goes red, by `expect_identical(got$day, ...)`, the assertion about the labels. The `day` column is read by no caller (`pk_history_times()` keys on `is.na()`), so the row pins the internal function's stated labels, which is what it claims.
- **times-unnamed**: `"  stats::setNames(out, wanted)\n"` occurs once in the file; the result is an unnamed list, a real breach of the documented return. It is noticed by `expect_named()` and `got$<taxon>` assertions failing (29 failures across 14 blocks) and the empty-list `expect_identical()`; the one error is a `NULL` reaching an `expect_lt()`, a consequence of the same defect, not an incidental one.
- **times-event-text-keys**: source string occurs once; the replacement is the pre-9f7395c keying (`row<k>` for a detection with no event, the event's text otherwise) with `seq_along(event)` for `seq_len(nrow(d))`, the same length. On the test's events `c(NA, "row1", "zzz")` the first two key alike and merge, so "a detection with no event is its own, whatever the events are called" fails for the reason it exists; the log shows no other block red.
- **The log** (data-raw/logs/recovery_run/20261202_i71_recovery_mutate_times.txt): run at 6da2c64, and 6a5a74a adds only the log and a planning tick, so it describes HEAD's R/ and tests. Base run 48 tests (20 test blocks in the times file, counted, plus 28 bundle tests), 0 failed, 0 errors, 0 skipped, so both `skip_if_not_installed("activity")` blocks ran. 32 "done" lines, 32 detail blocks, each NOTICED, "32 of 32 mutations noticed", exit 0. All 20 times blocks are red under some row (25 red minus 5 bundle tests); the 23 under none are all bundle tests outside this run's rows. No host name, home path or user name; the core count on line 5 is the script's standard header, already in ten committed logs of the same directory.

diff read from file
