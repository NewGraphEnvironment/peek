## Checklist read
- code-check-python.md: in full.
- code-check.md: the prose of the 14 H3s under Mechanisms (table rows and evidence blocks skipped, lines cut at 900 characters), plus "Documentation Staleness" and "An assertion that matches an interpolated value cannot see the claim around it". The other H3s were not read.
- code-check-r.md, sections opened (lines cut at 900 characters): "as.POSIXct on character infers ONE format for the whole vector"; "as.POSIXct on a Date pins UTC midnight; on a character it uses the machine zone"; "`nzchar(NA)` is TRUE"; "`match()` treats NA as a matchable VALUE"; "`ifelse()` with an all-NA test"; "`data.frame()` recycles a scalar against a zero-length column"; "`sort()` and `order()` collate by `LC_COLLATE`"; "Inserting a helper between a roxygen block and its function"; "Read-back shape must match write-back shape"; "`identical()` on two reader results"; "`$` on a list partial-matches"; "`expect_gt()` and friends"; "Tests that silently do not run"; "Moving prose into a code chunk"; "`expect_false(identical(x, y))`"; "Under `R CMD check`, tests run from a temp dir"; "Rscript reads a script as it runs"; "`paste()` with a zero-length argument"; "A `pkg::` call in a test"; "`vapply(..., USE.NAMES = FALSE)`"; "testthat counts an uncaught error under `error`"; "`tolerance` in testthat is RELATIVE" (its end cut off). 22 sections; the remaining headings were checked against their index lines only.
- code-check-shell.md and code-check-spatial.md: no section read; the diff has no shell and no spatial code.

index, diff and changed files read from file (the changed code, tests, article, help, log and planning files read in the repo at 97dc669; the index partly as this session's own copy of it).

## Clean
No issues found.

## What was run, in a detached worktree of HEAD (since removed)
- `devtools::test()` on the reader's file: 452 pass, 0 fail, 0 skip. On the references file: 295 pass. `devtools::document()` leaves the tree unchanged. The article renders from the source tree (`load_all()`, not an install) with every `stopifnot()` passing.
- The new tests' assertions, one source line at a time (62 lines): each of the 40 new mutation rows planted in turn, then 8 defects of my own, reading which lines went red. 60 of 62 lines went red under at least one. The other two are premises of the reset test, and neither is a tautology: line 1204 checks the planted times of the fixture, and line 1207 that the reset bundle reads d1 with no detection before the fix.

## The mechanism of the first round's stale copy: each changed fact against its copies
Searched in R/, man/, vignettes/, research/, README.md, _pkgdown.yml, CLAUDE.md above its marker, and comments in tests/ and data-raw/.
- **What a read returns as attributes:** R/pk_records_wi.R ("The checks", `@return`, "What is dropped") and its man page, tests/testthat/helper-wi.R:106, research/records.md:102, vignettes/wildlife-insights.Rmd: all current. Two copies name fewer than three and are still true: CLAUDE.md:53 ("with its checks as an attribute", which already left out `deployments` before this branch) and the article's opening ("a table of checks").
- **What a fix can be:** R/records-wi.R:93 and :380, the help's "Fixes", tests/testthat/helper-wi.R:96, the headers of data-raw/history_units_measure.R and data-raw/records_wi_compare.R: none contradicts the new field or its columns.
- **How many checks:** no copy states a number for this reader.
- **What is dropped and can be recovered:** the help, the article (lines 99 and 131), research/records.md:99 and :109, data-raw/records_wi_compare.R:22: agree.
- **A clock not corrected:** R/pk_history_times.R:33 (changed by round 1) and its man page, research/records.md:286, the article's "What does it not do?": agree. No other copy found.

## The later additions
- **data-raw/logs/recovery_run/README.md against the log:** commit a1a8376, 8 workers, 116 of 116 noticed, 18:49:17 to 18:51:29 (2 minutes 12 seconds), 26 tests under none, all of the times of day; all 85 tests of the reader red under at least one; one `wi-` row names the times-of-day file. Parsed from the mutation script: 116 ids start `wi-`, 40 are `wi-dropped-*` or `wi-shift-*`, no id is repeated, and no row with another prefix edits the reader. Since a1a8376 the only change under R/ and tests/ is the help sentence in R/pk_history_times.R, so the log still describes the code.
- **research/lessons.md:** both sit under "Readers". The first is what the reset test does; the row `wi-shift-dates-by-time` turns that test red. The second's figures (three deployments, 7 seconds, about 85) agree with planning/active/findings.md; the survey itself was not read.
- **planning/active/task_plan.md:** each ticked test, refusal and mutation row was found in the test file or the script. "A fixes file without the window columns reads as before" is held by the older fixes test (line 270), not by the new one. The unticked boxes are work not yet done. Decisions 1 to 16 were read against the code, and it meets them.
- **planning/active/progress.md** (changed by round 1): the phrase reads correctly. It has no Phase 4 entry yet.
- research/records.md is 8 words shorter than on `main` by a plain count, the same difference progress.md gives by the research check.
- Private text in the diff's added lines: home paths, host names, port numbers and private repository names searched, by a short list of patterns, not the repo's own scan. Nothing found.
