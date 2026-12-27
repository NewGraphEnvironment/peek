# Code-check review, round 3 (#151)

Reviewed at 3dcc38c.

## Checklist read

- `code-check-python.md`: in full.
- `code-check-r.md`: "A `data-raw/` script must load the source tree, not the installed package", "Tests that silently do not run", "testthat counts an uncaught error under `error`, not `failed`", "A `skip_if_not()` skips only its own `test_that()` block", "`R CMD build` ships every top-level directory not in `.Rbuildignore`", "Under `R CMD check`, tests run from a temp dir against the INSTALLED package", "`sort()` and `order()` collate by `LC_COLLATE`", "A scalar helper called from `glue()` or `mutate()`", "`unlist()` prefixes a `split()` group's name", "Rscript reads a script as it runs", "A `pkg::` call in a test", "testthat's failure snapshots", "`system2(stdout = TRUE)` warns on a non-zero exit", "Forked `parallel::mclapply()` workers"; 14 read, the other 124 not read beyond their index lines.
- `code-check-shell.md`: "`&` binds to the whole `&&` list", "`wait` with no argument", "Paths", "Quoting", "Parallel writers sharing one output file", "An Actions `run:` step", "A second `trap`", "`timeout` is GNU coreutils" (opening part of each); 8 read, the other 69 not read beyond their index lines.
- `code-check-spatial.md`: none read (the diff does nothing spatial); 103 not read.
- `code-check.md`: the prose of all 14 H3 under `## Mechanisms`, plus "Do not edit files a long test run is reading" and "Documentation Staleness"; the other 23 not read beyond their index lines.

index, diff and changed files read from file

## Clean

No issues found.

## The mechanisms behind the earlier findings, and where they reach

1. **A second list that agreed with the file layout only while each model had one recovery file** (a test named by file stem, by file and line, or by position). Each place it reaches was checked, and none is stale at this commit:
   - mutation rows' `tests` patterns: `data-raw/check_time-split.R` against 9c47b48 passes (same top-level expressions for the three models; 881 rows, each picking the same tests and counts, 3 with a changed pattern);
   - the mutation script's `expected_skips`, keyed by file name: its one key is not in a split file;
   - alignment check rows and `research/bayesian_alignment*.md` file and line pointers: each lands on the line it names, and the check run on a clone reads PASS;
   - prose naming a test file (`research/recovery.md`, `CLAUDE.md`, the test headers, comments under `R/` and `data-raw/`);
   - positional comments in the split files;
   - helper names against definitions elsewhere in `tests/testthat/`: removal and richness keep their own local ones;
   - `start-first` names against `testthat`'s own ordering.

   The private-name finding is a different mechanism (text written for a session, committed to a public tree). The tree scan (`data-raw/public_scan.py --only tree`) gives the same tree hits at HEAD as at `origin/main`, so the branch adds none.
2. **A condition re-derived from a library's own.** `NOT_CRAN` now reads as `testthat` reads it. The other values derived from `testthat`'s behaviour (the worker count order in `CLAUDE.md` and `tests/testthat.R`, `TESTTHAT_PARALLEL=FALSE` in the mutation runner) agree with 3.3.2.

## What else was checked and held

- The time-limit comment: check-step times of runs 51888284409 and 51847835424 and setup time of run 44745017582 read from GitHub, and the arithmetic (44 and 62 minutes) follows.
- `data-raw/logs/check_time/README.md`, `research/lessons.md`, `data-raw/logs/recovery_run/README.md` and `tests/testthat.R`'s comment against their CSVs, job logs and installed builds. The 27 mutation rows turn red the same tests as in the #109 log, compared by script, and the 24 is the count of rows only those three files turned red there.
- `data-raw/check_time.R --compare`: same tests and counts across the runner tables (667) and the local tables (640).

One difference not counted as a finding (round 2 saw it too): the logs README gives the first run's one-after-another range as ending at 2,358 s; the arm on the tree before the split took 2,359 s.
