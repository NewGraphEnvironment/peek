# Plan review for #63 (Plan agent, 2026-11-24, background, after the baseline)

No blocker. Each finding probed against the code, with what was done.

1. **Gap: `rc` can be seen before it is written.** Real: `echo $? > rc` creates the file
   empty first. Fixed: the status goes to `rc.tmp` and is moved to `rc`. The quoting worry is
   moot: rows run one runner file with positional arguments, no code on the command line.
2. **Gap: children left running after a stop.** Already handled in Phase 1's code: each
   wrapper writes the Rscript's pid, and an `on.exit` registered `after = FALSE` kills the busy
   rows before the worktrees go; removal is registered before the first worktree, over the
   ones made so far. Shown red in Phase 2.
3. **Gap: guards not named.** The clean-tree refusal, apply-once-and-parse check and the
   baseline condition (with `identical(base$skipped, length(base$skips))`) are kept unchanged
   in the code; named here so the review counts them.
4. **`real` per test.** Confirmed by probe (testthat 3.3.2 frame has `real`). The code sums
   over every row, not `unique(name)`. `real` moved before the file and name in the `TEST`
   line, so the free-text name is last.
5. **Filter matching.** Agreed: `^test-?` against testthat's `^test[-_]` differs only for a
   `test_` file, and none exists. No change.
6. **Concurrent runs.** No shared paths, ports, caches or timing assertions found. No change;
   the Phase 4 comparison is the measurement.
7. **The serial proof.** The copy of `main`'s script goes outside the clone; the `mutations`
   digest is taken by parsing the file and evaluating only its `mutations <-` expression.
   The comparison ignores the header, the `done` lines, stamps, seconds and finish order.
8. **Gap: a stopped run loses its results.** Partly taken: each `done` line now carries the
   row's counts. Its red tests stay in the ordered blocks only: a stopped run is re-run in
   full, so it is not evidence either way.
9. **Text that reads the log.** Taken into Phase 5: the stamps in the new log are each row's
   finish time; the log README's filename shape gains `_workers<N>` and `_serial`. And
   `research/public.md`'s "Every guard shown red" row waits on one full run after #14 merges:
   the serial reference is exactly that run, so Phase 5 records it there with its result.
10. **Minor.** `detectCores()` counts efficiency cores (the M4 Max is 12 + 4), so the 16-worker
    estimate is optimistic; noted, the default is 4. A row's seconds include up to 2 s of
    polling. `min(N, rows)` worktrees: done. The dying row in Phase 2 is shown by killing its
    Rscript from outside by its pid, a real death rather than a planted one.
