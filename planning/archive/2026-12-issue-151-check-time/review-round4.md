# Code-check review, round 4: the merge of main (#151)

Reviewed at a0b8dd5.

## Checklist read

- `code-check-python.md`: in full.
- `code-check-r.md`: "Tests that silently do not run"; "testthat counts an uncaught error under `error`, not `failed`"; "A `skip_if_not()` skips only its own `test_that()` block"; "Under `R CMD check`, tests run from a temp dir against the INSTALLED package"; "testthat's failure snapshots land in `tests/` and ride in on `git add -A`"; "Rscript reads a script as it runs, so never edit a script while a run of it is in flight"; "A `data-raw/` script must load the source tree, not the installed package"; "A `pkg::` call in a test passes `devtools::test()` and fails `R CMD check` if `pkg` is undeclared". 8 read, 131 not.
- `code-check-shell.md`: "`git diff a..b` compares TIPS; a change on `a` shows up as the branch's"; "Parallel writers sharing one output file interleave mid-record"; "A verification command can be shadowed by a shell function or alias"; "`git checkout <path>` restores from the index, not from HEAD". 4 read, 74 not.
- `code-check-spatial.md`: none read, 103 not: the diff has no spatial code.
- `code-check.md`: the prose of all 14 headings under "Mechanisms", without the table rows; "Do not edit files a long test run is reading"; "Documentation Staleness". 16 read, 23 not.
- index, diff and changed files read from file.

## Clean

No issues found.

## What was checked and held

The hand resolution (`data-raw/logs/recovery_run/README.md`):

- Its non-blank lines are exactly the branch's plus main's less the merge base's, counted as a multiset: nothing lost, reworded or doubled. The three added paragraphs are in date order (#151, #155, #131). No conflict marker is in any tracked file.
- The four logs those paragraphs name are tracked, and the commits `fcc524f`, `a1a8376` and `2e1cff8` are ancestors of the merge.
- #151's paragraph: the log has 27 rows, 27 noticed. Recomputed from the two logs, all 27 turn red the same tests as in the #109 table by model and test name. The #109 rows only those three models' files turned red are 24, all in the log, and the other three are the rows whose filter changed.
- #155's paragraph: 116 rows, all `wi-*`, 116 noticed, 40 of them `wi-dropped-*` or `wi-shift-*`, 2 minutes 12 seconds by the log's stamps, 26 tests left green, all in the times-of-day file.
- #131's paragraph: 114 of 114 noticed, 2 minutes 17 seconds. Its description of how the rows were chosen was not recomputed.

Git's own merge:

- In the other five files both sides changed, each side's added and removed lines are the same after the merge as before it. Every other changed path is one side's version.
- `data-raw/recovery_mutate.R`: 950 rows, no id twice; every edit is two strings and its source is found once in the merged file it names; every `tests` pattern picks at least one test file. Main's added rows name only `pk_history_matrix`, `pk_records_wi` and `recovery-bundle`. The table was read, not run.
- `data-raw/check_time-split.R 9c47b48e`, its code half, passes on the merged tree.
- Main's added lines outside logs and archives name none of the three split test files. No function is defined in two test helpers.
- Line citations: of the 257 checks of a `file:line` in tracked prose and code (logs and archives left out), each against both parents, one target moved: `R/pk_history_build.R:327`, cited in `planning/backlog.md`. It reads the same on main as in the merge, so the merge did not cause it. `data-raw/bayesian_alignment_check.R` passes.
- Side by side: main's new tests write only to a `tempfile()`. `test-pk_history_matrix.R`, `test-pk_records_wi.R`, `test-recovery-bundle.R`, `test-references.R`, `test-names.R` and `test-peek-package.R` each pass alone in a fresh process in a clone (137 tests, no failure, error, skip or warning), so none leans on another file's state. They were not run side by side, nor under `R CMD check`.
- Private text: the diff and the merge message were searched for home paths, credentials, ports and host names; none found.
