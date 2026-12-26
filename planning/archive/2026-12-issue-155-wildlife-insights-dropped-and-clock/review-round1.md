## Checklist read
- code-check-python.md: in full.
- code-check.md: the prose of all 14 H3s under Mechanisms (table rows skipped), plus "Documentation Staleness" and the start of "An assertion that matches an interpolated value cannot see the claim around it". The other H3s were not read.
- code-check-r.md, sections opened (some long lines cut at 700 to 900 characters, and the end of the last two batches truncated): "as.POSIXct on character infers ONE format for the whole vector"; "as.POSIXct on a Date pins UTC midnight; on a character it uses the machine zone"; "`nzchar(NA)` is TRUE"; "`match()` treats NA as a matchable VALUE"; "`ifelse()` with an all-NA test"; "`data.frame()` recycles a scalar against a zero-length column"; "`sort()` and `order()` collate by `LC_COLLATE`"; "`identical(-0, 0)` is TRUE in R"; "Inserting a helper between a roxygen block and its function"; "Read-back shape must match write-back shape"; "`vapply(..., USE.NAMES = FALSE)`"; "`expect_message(expr, regexp)` checks only the FIRST condition"; "testthat counts an uncaught error under `error`"; "`identical()` on two reader results"; "Moving prose into a code chunk"; "Tests that silently do not run"; "`source()`ing a config"; "`c()` dispatches on its first argument"; "A scalar helper called from `glue()` or `mutate()`"; "`strsplit()` drops a trailing empty field"; "`as.integer("NaN")` is `0`"; "Regenerated binaries churn git"; "`kable()` with no `format`"; "Under `R CMD check`, tests run from a temp dir" (start only). The remaining headings were checked against their index lines only.
- code-check-shell.md and code-check-spatial.md: no section read; the diff has no shell and no spatial code.

index, diff and changed files read from file (the changed code, tests, article and help also read in the repo).

## Findings
- **[severity: security]** planning/active/progress.md:33 — a private repository's bare name, in a tracked file. No tracked file on `origin/main` outside `CLAUDE.md` holds it, and this repo's `CLAUDE.md` asks for that repository to be named by its role.
  - **Rule:** none
- **[severity: fragile]** R/pk_history_times.R:33 (and its man page) — the help still says "A camera whose own clock was wrong is not corrected." That is true of this function alone, but `pk_records_wi()` now corrects a clock that reset, by a `timestamp` fix. The branch reworded the same sentence in research/records.md ("Not corrected here: ...") and left this copy, so a reader of this help is told there is no correction. Found by grep; no code misbehaves.
  - **Rule:** code-check.md "Documentation Staleness"

No bug was found in the reader's code, its tests, the mutation rows, the article, NEWS or research/records.md.

## What was run, in a detached worktree of HEAD (since removed)
- `devtools::test(filter = "^pk_records_wi$")`: 452 pass, 0 fail, 0 skip.
- 60 random bundles of 60 rows (offsets -6, 0, 5.5; `model_only` keep and drop; missing times): each `rec_` count equals its rows in `dropped`; dropped + blank + detected + merged accounts for every row; `time` plus offset gives the written time; `side` and `gap_days` agree with the deployment's ends. 0 mismatches. No `timestamp` fix was in these.
- Fixes as a tibble, as factors, as date-times, with zero rows, with logical `NA` windows, with a reversed window, duplicated, and with `from` equal to `to`: each read or refused as the plan says. A window cell written `NA` by `write.csv()`, and a midnight date-time, are refused, as decision 9 has it.
- Images with no deployment id, repeated image rows, split image files: listed and counted correctly.
- Help claims run: taking columns, and `pk_records_check()`, drop the three attributes; a row added by hand outside the unit, or repeating a taxon at one second, is refused.
- `devtools::document()` leaves the tree unchanged. The article renders from the source tree (`load_all()`, not an install), with every `stopifnot()` passing.
- Mutation rows for the reader and history files: each edit's text is found exactly once and each planted file parses. The new rows' edits were read against their `what` and match. The rows were not run, as instructed, so whether each is noticed is not shown here.
- Private text in the diff's added lines: home paths, host names and private repository names searched, by a short list of patterns, not the repo's own scan. One hit, the first finding.
