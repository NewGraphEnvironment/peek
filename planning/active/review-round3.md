# Code-check round 3 for #63 (branch diff against main, at 5ba512b)

## Checklist read

- `code-check-python.md`: in full (nothing in this diff is Python).
- `code-check-r.md`: read 7 headings: "`system2(stdout = TRUE)` warns on a non-zero exit instead of raising, so a `tryCatch(error =)` around it never fires"; "`on.exit()` at a script's top level never fires"; "`tempfile()` lives in the session tempdir, so a path printed in an error names a file R is about to delete"; "`strsplit()` drops a trailing empty field, so a trailing separator vanishes"; "`sort()` and `order()` collate by `LC_COLLATE`, so a canonical form is locale-dependent"; "testthat counts an uncaught error under `error`, not `failed`"; "A `data-raw/` script must load the source tree, not the installed package". The rest not read (about 125).
- `code-check-shell.md`: read 4 headings: "`wait` with no argument waits for every background job in the shell"; "Quoting"; "A `pgrep -f` waiter matches a waiter's command line, so it never exits"; "`git worktree prune` deregisters every missing worktree in the repo, not only yours". The rest not read (about 71).
- `code-check-spatial.md`: no heading applies (no spatial code); none read.
- `code-check.md`: the prose of all 14 H3s under `## Mechanisms` (table rows skipped); the other headings not read.

## The mechanism behind round 1's two findings

Both were a check that decides from an **index it keeps of a state**, not from the state:
the comparison decided "the logs agree" from the lines its regexes found, and the kill handler
decided "nothing is running" from `busy`, the list of rows the dispatcher recorded. Each index
had a second producer it only happened to agree with (the driver's printed log; every call of
`tests_start()`, the run with no mutation among them), so an entry missing from the index read
as "nothing to compare" / "nothing to kill": a loop over a computed list that runs zero times
and passes (code-check.md "A guard that fails toward pass" ; "One fact derived twice").

## Every place it reaches in this diff, checked

| # | where | index read | its other producer | verdict |
|---|---|---|---|---|
| 1 | compare: closing lines | the four `once` regexes | the driver's last lines | holds (round 1 fix): exactly one each, in order, else stop |
| 2 | compare: rows | `row_at`, the verdict-line regex | the driver's `%-22s %-9s` block per row, and its "N of M" line | holds today, not cross-checked: a row whose id had a space would fold into the row above in both logs. Measured: 537 rows, every `id`/`what`/`file`/`tests` a single non-empty string, 0 ids with a space, 0 `what` or `tests` with a newline or parenthesis, 0 duplicate ids. No row can miss the regex now, so not raised |
| 3 | compare: per-row loop | `intersect()` of row names | the two logs' rows | holds: a name mismatch is noted before the loop |
| 4 | compare: red tests | lines under each row block | `res$red` per row | holds: compared per row, sorted both sides; never-red lines (3 spaces) and `done` lines cannot match `^      red: ` or the row regex |
| 5 | compare: never-red list | lines between two anchored lines | `sort(never)` | holds |
| 6 | driver: kill handler | `.pid` present and `.rc` absent, over every `outs[k]` | every `tests_start()` | holds (round 1 fix); `.pid`/`.rc` are unlinked before each start, so neither is stale |
| 7 | driver: worktree removal | `made` | each `git worktree add` | holds: appended right after each successful add |
| 8 | driver: copies left changed | `copies`, read through `git status` | the disk | holds: every copy, read from disk; ignored `_problems/` is gitignored |
| 9 | driver: row restored | `readLines(b$path)` | the disk | holds |
| 10 | driver: a row has ended | `.rc` exists | the wrapper's `mv` | holds; its content (the exit status) is not read, as the serial script ignored `system2`'s status: parity, not a regression |
| 11 | driver: every row has a result | `done` against `length(mutations)` | `results[[i]]` | holds: each index is dispatched once and counted once on its `.rc` |
| 12 | driver: row cost | `test_files[grepl()]` ∩ `names(base$seconds)` | testthat's `r$file` | ordering only, not a guard; a mismatch gives cost 0. Probed: `tapply()` on no tests gives an empty 1-d array, summing to 0 without error; 0 rows' filters select no test file |

## Probes

- Evaluated only the `mutations <-` expression of `data-raw/recovery_mutate.R`: the shape counts in row 2 above, and every filter selects at least one file in `tests/testthat`.
- `on.exit()` with one expression that errors: the later expressions still run (R 4.x), so a fault in the kill handler would not skip the worktree removal.
- `tapply(numeric(0), character(0), sum)`: an empty 1-d logical array; `sum()` of an empty index of it is 0.

## Clean

No issues found.

Considered and not raised:

- The comparison leaves out the `commit` line, so it does not itself show the two logs are of one commit; a pair of different commits would almost always differ in rows or in the no-mutation counts anyway, and the plan's Phase 4 runs both in one clone.
- A stray `sh` job message (`Terminated: 15`, `Killed: 9`) from a crashed row's wrapper reaches the log through `2>&1 | tee`; it is written during the dispatch phase among the `done` lines, matches none of the comparison's regexes, and R flushes each `cat()`, so it cannot split a row block.
- If a test Rscript died after printing `RESULT` but before all its `TEST` lines, its red list would be short; R prints them in one `cat()` after the tests end, and the serial script read the same way.
