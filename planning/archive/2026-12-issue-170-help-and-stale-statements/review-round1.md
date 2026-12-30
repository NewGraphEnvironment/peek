## Checklist read

- code-check-python.md: in full.
- code-check-r.md: by heading. Read: "`tolerance` in testthat is RELATIVE, so it pins a published figure far more loosely than it looks" (first 4,500 characters), "testthat counts an uncaught error under `error`, not `failed`", "Tests that silently do not run", "Moving prose into a code chunk hides it from tools that scan the document", "Inserting a helper between a roxygen block and its function rebinds `@export`". 137 of 142 not read beyond the index.
- code-check-shell.md: no heading matched (the diff has no shell code). 79 of 79 not read beyond the index.
- code-check-spatial.md: no heading matched (nothing spatial in the diff). 103 of 103 not read beyond the index.
- code-check.md: the prose of all 14 H3s under "Mechanisms" (table rows and evidence blocks skipped), "Documentation Staleness", "Do not edit files a long test run is reading". 23 of 39 not read beyond the index.
- index, diff and changed files read from file

## What was checked

- **Order of `fit$fitted` (#145).** Both new examples run with no warning; the value left out is `NA` at row 3 and the rest sit on their own sites (occupancy's equal the value from the coefficients at each site, difference 0). The shapes are as the help says: `psi` 99, `p` 99 x 5; multi-scale `psi` 79, `theta` 79 x 3, `p` 79 x 3 x 3. Every example on the two pages runs, and `checkRd` reports nothing on the three pages.
- **Test and mutation row.** The edit's target is in `R/pk_fit_occupancy.R` once. In a scratch copy the file passes, 51 tests. With the rows of `p` reversed always, 5 tests fail: the changed one and four others, so "four tests noticed it already" holds.
- **c-hat (#166).** 6 sound surveys of 150 sites and 27 visits gave c-hat 0.01 to 1.29, with 76% to 97% of distinct histories seen once, and the check passed all 6. "In the hundreds" and "in the billions" rest on the figures in the issue (503 with the model true; 286,579,917,369 in its example), which were not run again.
- **Abundance's interval (#99).** `floor()` and `ceiling()` in `R/pk_fit_removal.R` are the rounding named. 400 surveys a design, coverage without and with it: 93.0% and 96.6% at `floor`, 33.5% and 100.0% at `four_pass`, 89.0% and 97.3% at `varied_n`. The new wording holds at all three.
- **Cited lines.** Each of the 45 `file.R:N` references to the three changed files in the two alignment files names the same line text at the merge base and at HEAD. The line ranges in `research/references.csv` for the three pages' reference entries match the files, as do its mentions of lines 10, 12, 31 and 32. The alignment check itself was not run, since it writes a log into the repository.
- **`research/boundary.md`, `research/dependencies.md`, `CLAUDE.md` (#137).** `DESCRIPTION` imports chk, stats and utils. Each group in the boundary table that goes to a family is in `NAMESPACE` or behind an export, but for the two named. #2 is closed and #28 and #29 are open. No other copy of the stale claims was found outside `planning/`.
- **Private text.** The added lines were searched for home paths, host names, ports, email addresses and tokens: none found.

The whole test suite, the lint count and the render of the article were not run here.

## Clean
No issues found.
