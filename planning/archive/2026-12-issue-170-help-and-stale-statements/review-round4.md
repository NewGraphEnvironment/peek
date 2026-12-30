## Checklist read

- code-check-python.md: in full.
- code-check-r.md: by heading. Read: "Moving prose into a code chunk hides it from tools that scan the document", "Regenerated binaries churn git even when nothing changed", "testthat counts an uncaught error under `error`, not `failed`", "Inserting a helper between a roxygen block and its function rebinds `@export`", "`tolerance` in testthat is RELATIVE, so it pins a published figure far more loosely than it looks" (its first part). 137 of 142 not read beyond the index.
- code-check-shell.md: no heading matched (the diff has no shell code). 79 of 79 not read beyond the index.
- code-check-spatial.md: no heading matched (nothing spatial in the diff). 103 of 103 not read beyond the index.
- code-check.md: the prose of all 14 H3s under "Mechanisms" (table rows skipped), "Documentation Staleness", "An assertion that matches an interpolated value cannot see the claim around it", "Do not edit files a long test run is reading". 22 of 39 not read beyond the index.
- index, diff and changed files read from file (of the changed files, the parts the diff touches, read in the checkout)

## What was checked

Since round 3 (`git diff dcb61e5..HEAD`):

- **What changed.** Four files: the alignment log, `progress.md`, `task_plan.md` and `review-round3.md`. Nothing else.
- **The log's commit.** It names `dea0a4d`, with the tree as committed. From there to HEAD only the log itself and two planning files change, so every file the check reads is the same.
- **The log's md5s.** The three it prints, one a research file, equal those of the files at HEAD. It prints no md5 of the check's scripts: a plain check log never does, by its README only the planted-defects log does. Both scripts are unchanged from `dea0a4d` to HEAD.
- **The log's result.** A block each for occupancy, multi-scale and removal, no failure line, and one closing `PASS`, which by the README covers every model. The quotes checked (25, 4 and 4) equal the `ok` lines of each block.
- **Naming and shape.** UTC date, then `i170`, then the script's name, as the README says. Against the last log on `main` only four lines differ: the time, the commit, and the md5s of the two research files this branch changed.
- **`task_plan.md`.** `origin/main` is in the branch and has not moved. The mutation row's log is at `a2d2cee`, and its test, its row and `R/pk_fit_occupancy.R` have not changed since, so no second run was due. The alignment check ran after the last edit to a file it reads. The boxes for the archive and the pull request are still open, as they should be.
- **`progress.md`.** 44 test files is right. The three skips for a newer knowledge match the three tests that ask for 0.22.0, in two files, and the fourth matches the skip on `goccu()`. The multi-scale sentence and its measurement are in `dcb61e5`.
- **Not checkable.** The whole suite's result and its 4 minutes 40 seconds, the run on knowledge 0.24.1, the lint count, `check_pkgdown()` and the public scan left no log. The commit times leave room for the suite's.
- **Private text.** The branch's added lines were searched for home paths, network addresses, email addresses, tokens, remote-login commands, this machine's name and the name of every private repository of the organisation, as a whole word: none found.

The whole branch (`git diff origin/main...HEAD`), read once:

- **Code.** Under `R/` only roxygen lines change since `main`, and `man/` carries the same text. The new expectation, its mutation row and the row's log agree.
- **Cited lines.** 128 `file:line` references in the three alignment files: each names the same line text on `main` and at HEAD, and nothing but line numbers changed in those files. The six line ranges in `research/references.csv` match the files.
- **Statements.** None of the plan's six old strings is left outside `planning/`. `NEWS.md`'s bullets sit under a development heading above 0.11.0, the version in `DESCRIPTION`. The prose of `boundary.md`, `dependencies.md`, `recovery.md`, `lessons.md` and the article agrees with the help and with each other.

Not run here: the test suite and the alignment check.

## Clean
No issues found.
