## Checklist read
- code-check.md: the index in full; the prose of each H3 under `## Mechanisms` was read through the index lines (14 shapes); I did not read the full text of the "Rules that stand alone" sections (none touches this diff).
- code-check-r.md: by heading, the sections on `match()` treating NA as a value, `paste()` with a zero-length argument, `unlist()`/`split()` naming, `strsplit`, `as.POSIXct`, `sort()`/`order()` collation, `nzchar(NA)`, `[[` on a named vector, `data.frame()` recycling, `tolerance` and `identical()`. About 130 headings not read (spatial, DBI, plotting, packaging and similar).
- code-check-shell.md, code-check-spatial.md, code-check-python.md: indexes only; no heading names a tool or pattern this diff uses.
- Method: a scratch worktree of origin/main, which is an ancestor of HEAD (`git merge-base` = 8d9fa28), against this checkout. A 55-case battery ran in a UTF-8 locale, a C locale and `en_US.ISO8859-1`. It covered NA and "NA" replicate and taxon, 0-row tables, factor input, numeric-looking visit labels, `by` as number, Date, factor or NA, cuts, min_share, count, replicate arrays, the pair-key and tapply messages, row names, and pk_history_times with and without events. The WI example data was run through every step in two locales and was `identical()` to main. The 16 new mutation rows were each planted in a worktree of HEAD, and each named test file was run.

## Findings
- **[severity: bug]** R/pk_history_times.R:292-293 (`text_order`, new line `if (native_latin1) Encoding(k)[beyond & Encoding(k) == "unknown"] <- "latin1"`) — in a Latin-1 session an empty vector stops the sort, because `Encoding<-` refuses a zero-length value. `text_sorted()` and `text_rank()` are called on empty sets on ordinary paths, so a normal call fails in that session where it ran before:
  - `times_positions()` (R/pk_history_times.R:188, 199, 205) sorts `setdiff(needed, s$site)`, which is empty whenever every site has a position. So **every** successful `pk_history_times()` call errors in a Latin-1 session.
  - `pk_effort_tally()` on a 0-row table (R/pk_effort_tally.R:90) errors the same way. Main returns a 0-row frame.

  The new Latin-1 test passes only non-empty vectors, and the mutation row `text-order-latin1-branch-removed` can't see this. The fix is to guard the assignment (`if (native_latin1 && any(beyond))`, as the `any(l)` and `any(u)` lines below it already are).

  Reproduction, from a scratch directory; `devtools::load_all()` of the branch and of origin/main in turn, then `source()` of tests/testthat/helper-records.R:
  ```r
  Sys.setlocale("LC_CTYPE", "en_US.ISO8859-1")
  pk_history_times(seen_at("10:00:00"), data.frame(site="a", latitude=49, longitude=-123))
  pk_effort_tally(rec()[0, ])
  text_order(character(0))
  ```
  Branch, for each of the three calls: `Error in Encoding<-(*tmp*, value = *vtmp*) : 'value' must be of positive length`.
  Origin/main: `$deer [1] 0.4712389`; a 0-row frame with the columns survey ... days; `integer(0)`.

  Running the test files themselves in that session (`Sys.setlocale("LC_CTYPE","en_US.ISO8859-1")` before `testthat::test_file`, NOT_CRAN=true) gives test-pk_history_times.R: 16 errors of 23 tests, and test-pk_effort_tally.R: 1 error of 18. In UTF-8 and C all five touched test files pass (0 failed, 0 errors).
  - **Rule:** code-check-r.md "paste() with a zero-length argument returns length ONE, not zero" (the zero-length/empty-set shape; also code-check.md "Zero-length, empty, and unset are three different things")

- **[severity: fragile]** R/pk_records_check.R:119-122 (`differ()`), 128-130 (`mixed`) — the unit named in "for example ..." changes for tables that have nothing to do with Latin-1. The old key was text, so `tapply(v, unit, ...)` named the units sorted as text, and the first unit alphabetically came first. The new key is an integer in order of first appearance, so the example is the first unit in table order. The example now depends on the row order of the table, where it did not before. The message is also less informative than before in one case: a visit with the text "NA" and a true `NA` replicate in one unit used to also report "1 survey unit with more than one no-taxon row"; those two rows are now two units, so that bullet is gone. The table is still refused by the `mixed` bullet. Output of the battery, same input in both trees, UTF-8 and C and Latin-1 alike:
  ```r
  bad <- rbind(rec(site="b", visit="v2", effort=1), rec(site="b", visit="v2", effort=2),
               rec(site="a", visit="v1", effort=1), rec(site="a", visit="v1", effort=2))
  pk_records_check(bad)
  ```
  Main: `... disagree on start, end, effort or effort_unit, for example s / a / v1 / NA.` Branch: `... for example s / b / v2 / NA.` Likewise `rbind(rec(site="b", replicate="1"), rec(site="b"), rec(site="a", replicate="1"), rec(site="a"))`: main `s / a / v1`, branch `s / b / v1`. No table that was refused is now accepted and none that was accepted is refused. Report only; no fix is needed if first-row order is intended, but the NEWS entry says nothing of it.
  - **Rule:** none

## Checked and found sound
- All 16 new rows of data-raw/recovery_mutate.R ("Latin-1 names in the history steps (#140)"), from `records-key-pasted` to `text-order-flag-default-false`, apply exactly once (`count_fixed` = 1 for every edit in the whole table, 822 rows). Each, planted alone in a worktree of HEAD, turns at least one test of the file it names red. In every row it is a test of the intended behaviour, not a load error. `records-key-pasted` is noticed by pk_records_check and pk_history_units, but not by the pk_effort_tally file in the filter. `text-order-flag-default-false` is noticed only where `en_US.ISO8859-1` exists, as lessons.md says.
- Non-Latin-1 behaviour against origin/main: identical, by `identical()`, for histories (visit, replicate array, replicate columns, count, days, min_share), `pk_effort_tally` by visit, day and week, `pk_history_units` by (character, integer, NA, Date, factor, clash and two-values cases) and cuts (no start, untimed, clash), `pk_history_times`, 0-row `pk_records_check`, `pk_history_build` and `pk_history_units`, a unit with "NA" as replicate in another visit, a taxon "NA", and labels such as "10", "2", "1e1", " 3", "0x10", "Inf", "NaN", "-1" and "2.50" that `history_order` reads as numbers. The two differences are the message ones above, and the Latin-1 session error.
- `tapply()` over the integer unit key names its groups in numeric order and `as.integer(names())` restores them; there is no overflow or collision. `paste()` of codes with a space cannot join two codes.
- The new tests' expectations are not vacuous: each is a test of the byte content of a name or the count of rows, and the mutation rows above turn them red. The one gap is the zero-length case in the first finding.

index, diff and changed files read from file
