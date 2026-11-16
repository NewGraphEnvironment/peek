# Code check, round 3 — #22 (`git diff origin/main...HEAD`, HEAD 4840536)

## Checklist read

- code-check-python.md: read in full. The diff has no Python.
- code-check.md: read the index in full, and the prose of the 14 H3s under `## Mechanisms` (from the index plus round 2's reading). I read the rest from the index only: the 24 headings under "Rules that stand alone", "Security" and "Spreadsheets and PDFs".
- code-check-r.md: read the index in full. Round 1 and round 2 together read 9 sections in full ("Read-back shape must match write-back shape", "`vapply(..., USE.NAMES = FALSE)` strips ALL dimnames…", "`ifelse()` with an all-NA test…", "`$` on a list partial-matches…", "CSV whitespace…", "`data.frame()` recycles a scalar…", "`stats::aggregate()`…", "Under `R CMD check`…", "A `data-raw/` script must load the source tree…"). I relied on those readings and read none of the remaining sections again; about 114 come from the index only.
- code-check-shell.md: index only (73 headings). The diff has no shell.
- code-check-spatial.md: index only (94 headings). The diff has nothing spatial.

## The mechanism behind rounds 1 and 2

Both findings have one shape. R answers a lookup that misses with a filler, not an error. The miss can be an index past the end, an absent column, or a key not in the table. The filler is `NA`, `NULL`, which then compares to `logical(0)`, or the code's own `else 0`. A guard that validates only part of what it reads then lets the filler through as a pass. Each time, two lists happened to agree, and nothing held them together:

- Round 1: `number_words` had ten words, and the number of checks happened to fit.
- Round 2: `recovery_refused()` checks that `errors` is present, but it also reads `kind`, `bias` and `coverage`. The column it validates and the columns it reads are two lists.

## Every place the mechanism reaches in this diff, checked

Probes ran in a detached worktree of HEAD (`/tmp/peek22-r3`, now removed). The checkout was not edited. I ran no tests and no designs, apart from one 20-replicate stub run.

1. **`recovery_refused()` (R/recovery.R:35-39): the guarded column versus the columns read.** Probed:
   - With no `errors` column it aborts, as designed.
   - With no `bias` column it errors loudly, inside `abs()`.
   - With no `coverage` column it returns `logical(0)`. That makes `summary[..., ]` zero rows, so the refusal passes. This is a new instance of the class accepted in round 2 (no `kind`).
   - With `kind` NA it returns NA. `summary[NA, ]` then has one row, so the run refuses.
   - A zero-row summary returns `logical(0)`.

   The no-`coverage` case cannot be reached for the same reason as the no-`kind` case. `recovery_run()` always builds `coverage`. A design whose every fit errors stops `recovery_run()` itself (probed: `split.default(...): first argument must be a vector`), so a zero-row summary for a design never reaches the predicate. Not a finding. It falls under the accepted tradeoff (3).
2. **The article's `number_words[n_run]`.** Fixed in round 1. The `stopifnot()` evaluates `length(n_run) == 1`, then `n_run >= 1`, then `n_run <= length(number_words)`, all before any prose uses the value.
3. **The article's `flag()` (vignettes/occupancy.Rmd:46-49) and the test's `flag_share()` (test-recovery-occupancy.R:12-15).** Both have `if (length(x)) x else 0`, so a missing design or check reads as no failed fits. This code predates the branch, but the branch's new prose reads through it (`flag("small")`, `flag("rare")`, `flag("closure")`). It cannot be reached:
   - Every design named is held by `identical(names(labels), unique(s$design))` and by `row()`'s `nrow == 1`.
   - The flags and the summary come from the same runs.
   - The only check looked up by name, `boundary: psi`, is present on every design.
   - No call looks up `gof`, so the new NA share never meets `flag()`.
   - In the test, a NA would fail `expect_lte`/`expect_gte` loudly.
4. **`recovery_run.R:69-71`, the console line.** `r$flags$share[r$flags$check == "any"]` would be `numeric(0)` if there were no `any` row, and `sprintf()` would then return `character(0)`, dropping the design's header line. It cannot be reached: one returned fit always gives an `any` row, and zero returned fits stop `recovery_run()`. For a design with errors but some fits returned, a 20-replicate hard stub with every second fit erroring gave `any`/`stub` rows with `ran` 10 and errors 10.
5. **`recovery_tables.R`.**
   - "Not run" is read from `is.na(share)`. The vignette and the console read it from `ran == 0`. Same fact, two derivations. Probed on the bundle: `identical(is.na(share), ran == 0)` is TRUE for all 110 rows.
   - By construction they cannot disagree. `failed / n_fit` is never NA with `n_fit > 0`, and `n_fit == 0` stops the run.
   - A design with no flags rows would print "0 of 0", and an absent `any` row prints an empty cell. Both are visible, and neither can be reached.
   - The `everywhere` collapse with an empty `not_run` works through `logical(0)` correctly. Round 2 re-ran the script and got byte-identical output.
6. **The vignette's guards on `ran`.** They are one-directional: `ran == 0 ⇒ share NA` is asserted, the converse is not. The converse holds in the bundle (above). An old bundle without `ran` makes `not_run` `character(0)`, so `identical(not_run, "gof")` stops the build loudly. `all(each$ran %in% c(0L, b$built$reps))` also stops the article if any design, hard ones included, has an errored fit. That is loud, not silent, and no occupancy design has one.
7. **test-recovery-bundle.R:114, `expect_false(any(recovery_refused(s)))`.** `any(logical(0))` is FALSE, so this expectation alone would pass with no `kind` or no `coverage`. The lines before it cover both: `expect_gt(sum(s$kind == "standard"), 0)` covers `kind`, and `expect_identical(s$meets_bar, recovery_meets_bar(s))` fails on length if `coverage` is absent.
8. **Mutation rows.** Each `edits` string occurs exactly once in R/recovery.R: line 110 for both share rows, line 38 for the refusal row. Each row's restored defect turns a test in test-recovery.R red (expected NA share, the 0.25 share over 100 ran, and `errors = 1L`/`NA` refused).
9. **The alignment table's `file:line` cells.** Re-verified against HEAD: R/recovery.R:76, 92, 93, 95, 96 and 131; data-raw/recovery_run.R:28 and 93; test-recovery-occupancy.R:82 and 99. Each lands on its anchor.

## Clean

No issues found.

Every place the mechanism reaches in this diff either fails loudly or cannot be reached from the code that produces its input. The `coverage`-absent case of `recovery_refused()` behaves like the accepted `kind`-absent case, with the same reason it cannot be reached.
