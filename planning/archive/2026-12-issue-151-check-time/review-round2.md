# Code-check review, round 2 (#151)

Reviewed at 87137e2.

## Checklist read

- `code-check-python.md`: in full.
- `code-check.md`: the prose of all 14 H3 under `## Mechanisms`, plus "Do not edit files a long test run is reading" and "Documentation Staleness"; 16 H3 read, the other 23 not read beyond their index lines.
- `code-check-r.md`: "Tests that silently do not run", "testthat counts an uncaught error under `error`, not `failed`", "Under `R CMD check`, tests run from a temp dir against the INSTALLED package", "A `data-raw/` script must load the source tree, not the installed package", "Rscript reads a script as it runs", "A `pkg::` call in a test", "`system2(stdout = TRUE)` warns on a non-zero exit", "A library call that dispatches on a global option"; 8 read, 130 not.
- `code-check-shell.md`: "Paths", "Parallel writers sharing one output file", "git pathspec excludes", "A Python CLI redirected to a log"; 4 read, 73 not.
- `code-check-spatial.md`: none read (the diff does nothing spatial); 103 not read.

The diff and the changed test, helper and configuration files were read; the large changed files (`data-raw/recovery_mutate.R`, `data-raw/bayesian_alignment_check.R`, `research/*.md`, `CLAUDE.md`) were read by their diff hunks and the parts around them.

index, diff and changed files read from file

## Findings

- **[severity: fragile]** tests/testthat/test-recovery-occupancy-hard.R:98 — the comment says the standard design (the same surveys with a p for each pass) is "held to the bar above". The split moved that test (`falling_p_by_pass`, in the `standard` loop) to `test-recovery-occupancy.R`, so nothing above this line in the `-hard` file holds any design to the bar. A reader looking for the counterpart of the `falling_p` case finds nothing there. Comment only; no test behaviour changes. Not one of the three earlier-round changes.
  - **Rule:** code-check.md "Documentation Staleness"

## What was checked and held

- The split: `data-raw/check_time-split.R` against the merge base passes (same top-level expressions; 881 mutation rows, each picking the same tests and counts with the 3 changed patterns).
- Test names and counts: `check_time.R --compare` over the committed runner tables (667 tests) and local tables (640), and over the downloaded artifacts of run 51873652888 (all 19 arms), reports the same.
- Mutation log: the red tests of the 27 rows that the three recovery files turn red equal those in the earlier logged table.
- `tests/testthat.R`: the condition changed by round 1 agrees with how testthat reads `NOT_CRAN`; the thread variables are set only where unset.
- `DESCRIPTION` `start-first`: all eight names exist and match by file stem.
- Alignment rows re-pointed to the moved tests (including the one round 1 changed) land on the lines they name. The check itself was not re-run here; its committed log at ee2f9d7 passes.
- Places naming a test by file, line or position (prose, scripts, tables, comments): only the finding above was stale.
- Quoted numbers in `data-raw/logs/check_time/README.md`, the test headers and `tests/testthat.R`'s comment match their CSVs or job logs. One 1 s difference, not counted as a finding: the README's first-run serial range ends at 2,358 s, which holds for the split tree's arms; the arm on the tree before the split took 2,359 s.
- Private text in the added lines and commit messages (kinds searched: private repository links, references and names, home paths, host names): nothing found.
