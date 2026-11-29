## Checklist read

- `code-check-python.md`: read in full (nothing in it applies; the diff holds no Python).
- `code-check.md`: the prose of every H3 under `## Mechanisms` (tables and evidence blocks
  skipped); used most: "The probe is broken before the world is" ("Before attributing a
  difference"), "A guard's scope, escape hatches, and remedies" (claims a diff makes about
  behaviour elsewhere), "Written data outlives the fix" (enumerate every artifact quoting a
  value that changed), "Restore the bug and prove the guard fires".
- `code-check-r.md`, `code-check-shell.md`, `code-check-spatial.md`: by heading; the only code
  change is a wrapped `stop()`, which matches no pattern there.
- The conventions repo `writing.md`: "State each claim by the code's definition", "Check that each guard covers
  the set its sentence names", "A number says what it is of, in the sentence that carries it".

## How the numbers were checked

Parsed both logs (python, `-I`): each row's id from the line above its `tests:` line; side by
side, the row's own seconds; serial, the gap from the previous stamp (the first row's from the
`no mutation` stamp). Results:

| claim | from the logs | verdict |
|---|---|---|
| side by side, whole table "2 hours 11 minutes" | 19:22:57Z to 21:33:24Z = 2:10:27 = 130.45 min | **does not hold** (2 h 10 min) |
| serial "4 hours 29 minutes" | 21:33:30Z to 02:02:02Z = 4:28:32 = 268.5 min | holds |
| no mutation "18 minutes each" | 18.0 and 17.9 min | holds |
| rows "112 minutes against 251" | 112.45 and 250.65 min | holds |
| "2.1 times as fast" | 268.53 / 130.45 = 2.06 | holds |
| "1.79 times as long over all the rows" | 448.53 / 250.65 = 1.789 | holds |
| 52 rows over a minute alone, median 1.66 (1.19 to 3.06) | 52 rows; median 1.662, range 1.193 to 3.062 | holds |
| "84% of the time" | 84.4% of serial row seconds (83.5% of side-by-side row seconds) | holds either way |
| row seconds over 4 = 112.1 against 112.4 | 112.13 against 112.45 | holds |
| 537 noticed, 422 of 436, 14 under none, same 14 in both | both logs' closing lines; compare log SAME | holds |
| 14 = printing 2, naming 2, tagline 1, same seed 8, goccu 1 | the list in both logs | holds (2+2+1+8+1) |
| the 14 are #14's 16 less the two that got rows | diff of the two lists: exactly those two gone | holds |
| `public.md` status "three of its ten rows are not met" | table: references, readers, release not met; 7 met | holds |
| `--workers` default 4; a worktree a worker; a row's tests a separate Rscript; longest first by the no-mutation run's file times | `main()` in `data-raw/recovery_mutate.R` (`min(4L, cores)`, `copies`, `tests_start`, `cost`/`queue`) | holds |
| 06c5ff5 is "after #14 merged" | #14's merge (b899acc) is an ancestor of 06c5ff5 | holds |
| wrapped `stop()` | same condition and message, inside braces | no behaviour change |

## Findings

- **[severity: claim]** research/recovery.md:1941-1942 and CLAUDE.md:140 — "Side by side the
  table took 2 hours 11 minutes" / "the whole table took 2 hours 11 minutes that way". The log
  runs from `started 2026-11-24T19:22:57Z` to `finished 2026-11-24T21:33:24Z`: 2:10:27, which is
  2 hours 10 minutes. The 11 comes from rounding twice (130.45 min written as 130.5 in
  `findings.md`, then rounded up again). The serial figure, 4:28:32, is correctly 4 hours 29
  minutes, so the two are rounded in different directions.
  - **Rule:** code-check.md "The probe is broken before the world is" ("Write the numbers last",
    each one from the artifact it names)

- **[severity: claim]** research/recovery.md:1943-1944 and CLAUDE.md:141-142 — "because a row
  runs slower beside three others than alone, on cores that are otherwise idle" and "since a
  row runs about 1.8 times slower beside three others". The 1.79 is put down entirely to
  running beside the other three rows. But `planning/active/findings.md` (Phase 4) records that
  "Another session ran short R jobs on the M4 Max meanwhile; the load average stayed 7 to 9" for the
  whole side-by-side run. The serial reference also ran with "another session's test suite
  [holding] one core for part of it", and its rows were a median 5% slower than #14's. So the
  machine was not otherwise idle, and the two runs did not have the same outside load. The
  factor mixes contention between the rows with load from another session. Nothing measured
  separates them, for example a side-by-side run on a quiet machine. CLAUDE.md turns the number
  into a rule a later session will use to estimate the table's time. The fix is to say what
  was measured: "1.79 times as long, with another session's jobs on the machine during the
  side-by-side run". Or drop "on cores that are otherwise idle" and keep the slowdown as what
  this pair of runs measured.
  - **Rule:** code-check.md "The probe is broken before the world is" ("Before attributing a
    difference. Enumerate everything else that differs between the two sides")

- **[severity: claim]** research/public.md:24 (the "Every guard shown red" row, marked met)
  and research/recovery.md:1934-1938 ("Both noticed all 537 defects ... The 14 that did not are
  the fourteen kinds above, and no other") — these go stale once `main` is merged, which this
  branch has to do before its pull request. `origin/main` has moved since the branch point
  (`4d14dbb`): #67 (PR #75, merged) added two rows to `mutations` (`keys-first`, `refs-entry`;
  539 rows), four tests in `tests/testthat/test-references.R` (a 440-test suite), and a
  paragraph in this same "Each guard shown red" section. That paragraph says one of the new
  tests (that each `.bib` literature entry has a row) "stays on the list of tests no row turns
  red", with a reason. The full run at `06c5ff5` covers neither the two new rows nor those four
  tests.
  - The row's literal rule ("one full run ... at a named commit, after #14 merges") is still
    met by `06c5ff5`.
  - But its "waits on" cell reads only "any reader that adds rows", and #67 is not a reader,
    so a reader of the merged file would see nothing outstanding against the current table.
  - Once merged, "and no other" also sits beside #67's paragraph naming a fifteenth test with
    no row.
  - Merging `main` also conflicts on line 3 of `public.md`: main's header adds "and the
    references row the same day, at #67's", and the branch keeps the "not met: not started"
    references row that main has rewritten.
  - The fix, after `git merge origin/main`: say the run covers the 537-row table from before
    #67, and that #67's two rows were noticed by id and its `.bib` test has its own reason. Or
    widen "waits on" to any change that adds rows or tests, and say whether the row stays met
    for the merged tree. That decision belongs to the owner, as the row itself says of #14's
    "after #14 merges".
  - **Rule:** code-check.md "Written data outlives the fix" ("When a derived value changes,
    enumerate every artifact quoting it"); and writing.md "Check that each guard covers the set
    its sentence names" (a moved sentence is re-read in its new company)

- **[severity: claim]** research/recovery.md:1937 — "The 14 that did not are the fourteen kinds
  above". The section above lists five kinds covering 14 tests: how a fit prints (2), the
  naming scheme (2), DESCRIPTION's tagline (1), eight same-seed tests, and `goccu()` at 23
  samples. `public.md`'s row puts it correctly ("the kinds ... gives a reason for", then lists
  five). Here, "fourteen kinds" states a count that does not match the list it points to.
  - **Rule:** writing.md "A number says what it is of, in the sentence that carries it"

Not findings, checked and holding: the logs README's account of the new log format and the
compare script (`mutate_log_read()` refuses a log missing any of its four closing lines, and
drops stamps and seconds); recovery.md:468's description of the driver against `main()`; the
wrapped `stop()` (no behaviour change); `public.md`'s count of unmet rows (3 of 10).
