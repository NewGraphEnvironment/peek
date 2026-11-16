# Code check, round 2 — #22 (`git diff origin/main...HEAD`, HEAD 4840536)

## Checklist read

- code-check-python.md: in full (no Python in the diff).
- code-check.md: the prose of all 14 H3s under `## Mechanisms` (table rows and evidence blocks skipped). The 24 headings under "Rules that stand alone", "Security" and "Spreadsheets and PDFs" from the index only.
- code-check-r.md: 5 sections read in full: "Read-back shape must match write-back shape"; "`vapply(..., USE.NAMES = FALSE)` strips ALL dimnames, row names included"; "`ifelse()` with an all-NA test returns a logical vector, whatever `yes` and `no` are"; "`$` on a list partial-matches, so a longer sibling key answers for a missing one"; "CSV whitespace: `trim_ws` and `strip.white` do not do what the name suggests". The other 118 were read from the index only. Round 1 had already read "`data.frame()` recycles…", "`stats::aggregate()`…", "Under `R CMD check`…" and "A `data-raw/` script must load the source tree…".
- code-check-shell.md: none read beyond the index (73 headings). The diff has no shell.
- code-check-spatial.md: none read beyond the index (94 headings). The diff has nothing spatial.

## What was probed

All probes ran in a detached worktree of HEAD (`/tmp/peek22-r2probe`, now removed). The checkout was not edited.

- **Round 1's fix.** The article's setup chunk was evaluated against the committed bundle. It passes, with `n_run = 8` giving "eight" and `not_run = "gof"`. The installed bundle has the same md5 as the source bundle, so pkgdown reads the same data. With `number_words` cut to seven words, the chunk stops with `n_run <= length(number_words) is not TRUE`, so the fix fires. The zero case is covered too. `n_run` can only be 0 when gof is the only check, and then `n_run >= 1` fails. If `n_run` has more than one value, `length(n_run) == 1` fails first, before `number_words[n_run]` is used.
- **The tables script.** `Rscript data-raw/recovery_tables.R` was run on HEAD's CSVs, and `research/recovery.md` came out byte-identical (`git status` clean). The script reads back what it writes, so a second run is a no-op. `read.csv` reads the empty `share` cell as numeric NA. The `ran` column comes back as an integer.
- **The bundle.** `flags` has 110 rows. The 11 rows with `ran == 0` are exactly the rows with NA `share` (gof), and the 99 others have `ran == 2000`. The summary has the `kind` and `errors` columns that `recovery_refused()` reads. Between 0448619 (the commit the bundle was built at) and HEAD, no file in `recovery_sources` changed (`git diff --stat`).
- **Other readers of `recovery_flags.csv`.** The alignment check's number pool drops non-finite values (`is.finite`). It reads only the `model` and `check` columns of the flags file, so the NA share and the new `ran` column do not affect it. The alignment check's mutation fixture renames `"model",`, which still matches the new header.
- **The new tests, by arithmetic.** `stub_checks` with `i %% 4 != 0` and `NA` gives shares 0.25, 0.25 and NA, with `ran` 200, 200 and 0. The every-second-survey stub gives `ran` 100 and share 0.25, or 0.5 under the `harness-share-over-ran` mutation. `expect_true(is.na(gof$share))` and `expect_identical(gof$ran, 0L)` both fail on a missing gof row, so they do not pass on nothing.
- **The anchors.** The alignment check's anchor for `bar_refuses` matches `data-raw/recovery_run.R:93` character for character. The third anchor for `bar_errors_left_out` matches `R/recovery.R:38`. The moved `file:line` cells land on their tokens.

## Clean

No issues found.

The fix from round 1 holds and fires. The harness's `ran` and NA share, `recovery_refused()`, the logged run's refusal and console lines, the tables script, the tests, the three mutation rows, the rebuilt CSV and bundle, the article's guards, and the anchors in the alignment check all agree with each other and with the code at HEAD.

Probed and not a finding: given a summary with no `kind` column, `recovery_refused()` returns `logical(0)`, and `summary[logical(0), ]` has no rows, so the refusal in `data-raw/recovery_run.R` would pass. It checks that `errors` is present but not `kind`. This cannot be reached today. The script always binds `kind`, and a design with no `kind` makes `recovery_fingerprint()`'s `vapply(..., logical(1))` stop (line 144) before any write. The bundle test's `expect_gt(sum(s$kind == "standard"), 0)` would also fail. So the asymmetry is noted here and not reported as a finding.
