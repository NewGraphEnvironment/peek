# Code check, round 1 — #22 (`git diff origin/main...HEAD`, HEAD 5195adb)

## Checklist read

- code-check-python.md: in full (no Python in the diff).
- code-check.md: the prose of all 14 H3s under `## Mechanisms` (table rows and evidence blocks skipped); the 24 headings under "Rules that stand alone", "Security" and "Spreadsheets and PDFs" from the index only.
- code-check-r.md: read in full 6 headings: "`ifelse()` with an all-NA test returns a logical vector, whatever `yes` and `no` are"; "`vapply(..., USE.NAMES = FALSE)` strips ALL dimnames, row names included"; "`data.frame()` recycles a scalar against a zero-length column"; "`stats::aggregate()` has three separate silent behaviours, and each fails in a different direction"; "Under `R CMD check`, tests run from a temp dir against the INSTALLED package"; "A `data-raw/` script must load the source tree, not the installed package". 116 not read beyond the index.
- code-check-shell.md: 0 read beyond the index (72); the diff has no shell.
- code-check-spatial.md: 0 read beyond the index (94); the diff has nothing spatial.

## What was probed (not just read)

- `recovery_run()` on a design whose every fit errors: still stops (`first argument must be a vector`, from `split()` on a NULL `est`), so the replacement of `aggregate()` did not turn that case into a quiet 0-row summary the refusal could miss.
- `recovery_run()` on fits that return different check sets (a check present on half the fits): `ran` counts the fits that carried it, share stays over `n_fit`, as the comment says.
- `recovery_refused()`: a 0-row summary gives `logical(0)`; an NA `kind` gives FALSE on a row that meets the bar and NA (so `summary[NA, ]` -> one row -> the script stops) on a row that misses it. Both fail toward refuse or are unreachable (the script's `recovery_fingerprint()` and `standard <-` vapplys error on a design with no `kind` before anything is written).
- `ifelse(ran > 0, failed / n_fit, NA_real_)`: the test is never NA (`ran` is a count), so the all-NA-test trap does not apply; an all-zero `ran` gives double NA.
- `recovery_tables.R` flags table on an empty `not_run` (split -> `logical(0)`, `if (any(...))` -> NULL): rbinds cleanly.
- The bundle (`inst/vignette-data/recovery_occupancy.rds`): `flags$ran` integer, 99 rows at 2000 and 11 at 0 (gof), `share` NA on exactly those; built at 0448619, and no file in `recovery_sources` or `DESCRIPTION` changed between 0448619 and HEAD.
- The three new mutation rows each turn a named `test-recovery.R` assertion red by arithmetic (`harness-not-run-zero`: `skipped` share 0 not NA; `harness-share-over-ran`: `half` share 0.5 not 0.25; `refuse-ignores-errors`: `errors = 1L` row FALSE not TRUE), and each `edits` source string occurs once in `R/recovery.R`.
- The moved `file:line` cells in `research/bayesian_alignment.md` checked by hand against HEAD (`R/recovery.R:76`, `:92`, `:93`, `:95`, `:96`, `:131`; `data-raw/recovery_run.R:28`, `:93`; `test-recovery-occupancy.R:99`): each lands on its anchor.
- knitr inline of `number_words[11L]`: renders the text "NA" with no error (probe below).

## Findings

- **[severity: fragile]** vignettes/occupancy.Rmd:56-60 (used at :108, :410, :477) — `number_words[n_run]` is NA for any `n_run` above 10 (and `character(0)` at 0), and nothing holds it: the `stopifnot()` checks that `n_run` is one number equal to the checks run, not that the vector has a word for it. knitr then prints the literal "NA" into the published sentences ("Of the NA checks run on these surveys…", the caption "one of the NA checks"), with the build green. Probed: a one-chunk Rmd with `number_words <- c("one","ten"); n_run <- 11L` knits to "Of the NA checks run." This is reachable, not hypothetical: the count is 8 of 9 today, the boundary check is one row per parameter, and the open alignment issues (e.g. `boundary_reads_headline`, a boundary value per parameter under covariates) are the kind of change that adds check rows. The repo's own convention is that a number in the article's prose is held by a `stopifnot()`; this one is held only up to the vector's length. Add `n_run >= 1, n_run <= length(number_words)` to the `stopifnot()` (or fall back to the numeral).
  - **Rule:** code-check.md "A guard that fails toward pass" ; code-check.md "Zero-length, empty, and unset are three different things"

No other issue found. The harness change, the refusal predicate, the logged-run script, the tables script, the tests, the mutation rows, the rebuilt CSV and bundle, and the alignment check's anchors agree with each other and with the code at HEAD.

Not a finding, noted for the record: `research/recovery.md`'s mutation paragraph (row count, log name) is not yet updated for the three new rows; `task_plan.md` defers it to Phase 4b, whose run is in flight (the untracked `20261116_02_recovery_mutate_occupancy.txt`).
