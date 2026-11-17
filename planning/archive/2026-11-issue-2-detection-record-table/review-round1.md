# Review round 1: `git diff 603aeb5...14060de` (peek#2)

Reviewed 2026-11-16 (UTC) in a detached worktree of 14060de, removed afterwards. The checkout
was not edited; this file is the only thing written to it.

## Checklist read

- `code-check-python.md`: in full. No Python in the diff; nothing applies.
- `code-check.md` (38 headings): the prose of all 14 H3 under `## Mechanisms` (table rows
  skipped), plus "An assertion that matches an interpolated value cannot see the claim around
  it" and "Documentation Staleness". 22 not read (the other 12 stand-alone rules, Security,
  Spreadsheets and PDFs: no shell guard, config, URL, YAML boolean, secret or PDF in the diff).
- `code-check-r.md` (122 headings): 14 read: "`sort()` and `order()` collate by `LC_COLLATE`",
  "Cross-function consistency for label/string normalization", "`match()` treats NA as a
  matchable VALUE", "Under `R CMD check`, tests run from a temp dir against the INSTALLED
  package", "A `pkg::` call in a test passes `devtools::test()`…", "`paste()` with a zero-length
  argument returns length ONE", "as.POSIXct on a Date pins UTC midnight…", "`tolerance` in
  testthat is RELATIVE", "A duplicate knitr chunk label fails the build", "A `data-raw/` script
  must load the source tree", "Regenerated binaries churn git", "A library call that dispatches
  on a global option is not a pure function", "Tests that silently do not run". 108 not read
  in full (index line only).
- `code-check-shell.md` (72) and `code-check-spatial.md` (94): index only, 0 sections read. The
  diff has no shell, git, sf, terra or GDAL code.

## What was run (in the copy)

- 24 edge inputs through the four functions (zero rows, instant units, pre-1970 weeks,
  fractional seconds, non-integer and infinite `visit`, `"NA"` replicates, logical-NA columns,
  extra and duplicate columns, mixed dated and undated labels).
- 14 hand mutations beyond the script's rows, each run against the four new test files with
  `failed > 0 | error` counted. 4 went red, 10 stayed green (findings 1 to 3 use five of them).
- `data-raw/records_example.R` re-run: `inst/extdata/records_example.rds` came back the same
  bytes (md5 unchanged, `git status` clean).
- `vignettes/records.Rmd` rendered after `load_all()`: every `stopifnot()` passed; the printed
  numbers (301 pictures, 104 and 239 events, 3,297 camera days, 68/72/78%, 0.52 against 0.31)
  are all computed.
- `pkgdown::check_pkgdown()`: no problems. `tools:::.check_packages_used_in_tests()`: empty.
  Chunk labels in the article are unique.
- Public text (roxygen of the four functions, the article, NEWS): no client, private repo or
  course name found.

Not run, as instructed: the full suite, `recovery_mutate.R`, `recovery_run.R`. The 78 rows were
read, not executed; I found no row whose `tests` filter is wrong for its file.

## Findings

No finding is a wrong answer on ordinary input. The code paths I probed return what the
roxygen says for zero rows, one row, instant units, midnight and period boundaries, handovers,
pre-1970 dates, fractional seconds and undated units. What follows is two expectations that
cannot fail, fixtures that cannot reach three behaviours, and four edge cases.

1. **[severity: fragile]** `tests/testthat/test-pk_history_build.R:217`
   (`expect_error(pk_history_build(rec(), taxon = "deer", visit = "week"), "visit")`): the
   expectation cannot fail. With `chk::chk_subset(visit, c("visit", "replicate"))` deleted
   from `R/pk_history_build.R:72`, and separately with `chk::chk_string(visit)` deleted (line
   71), the four test files stay green: `"week"` falls through to the replicate branch, whose
   own error ("…so a visit's replicates cannot be its columns. Use `visit = "visit"`…")
   contains the word "visit". No row in `data-raw/recovery_mutate.R` deletes either line
   (`history-visit-any` removes only `chk_gt`). Without the guard, an unknown string is read
   as `"replicate"`, and on a table whose units all have a replicate it builds a replicate
   history without a word.
   - **Rule:** code-check.md "An assertion that matches an interpolated value cannot see the claim around it" ; code-check.md "Restore the bug and prove the guard fires"

2. **[severity: fragile]** `tests/testthat/test-pk_records_check.R:167-169` ("a replicate
   named "NA" is not a missing replicate"): the fixture puts `replicate = "NA"` in visit `v1`
   and the missing replicate in `v2`, so the two unit keys differ by visit whatever the key
   does with `NA`. Replacing `ifelse(is.na(x$replicate), "\001", x$replicate)` with
   `x$replicate` in `R/records-columns.R:52` (so a missing replicate and the string `"NA"`
   make one key) leaves all four test files green. Within one visit the two cannot meet,
   because the "replicate on some rows and not others" rule refuses that table first, so no
   input through `pk_records_check()` reaches the sentinel at all: the comment at
   `R/records-columns.R:49-50` describes a protection nothing exercises.
   - **Rule:** code-check.md "A fixture that cannot reach the failure mode"

3. **[severity: fragile]** `tests/testthat/test-pk_history_build.R:172-179` and the ordering
   tests: three behaviours the roxygen states are out of the fixtures' reach, each shown by a
   mutation that stayed green.
   - `R/pk_history_build.R:152`, `at[untimed] <- first[ui[d]][untimed]` changed to
     `at[untimed] <- 0`: unnoticed. The only untimed-detection fixture is a unit that starts
     on the survey's first day, so its first period is period 0. With the defect, an untimed
     detection in any later unit is dropped and its cell reads 0.
   - `R/pk_history_build.R:120`, the columns of a replicate history ordered by start
     (`history_order(u$replicate, u$start)` given one constant start): unnoticed. Every
     replicate fixture gives all its replicates one `start`, or none.
   - `R/pk_history_build.R:117`, rows of a replicate history ordered by visit label instead
     of by when the visit was made: unnoticed. The fixtures' visit labels (`v1`, `v2`, `s1`,
     `s2`) sort the same both ways.

   Also green, and not documented behaviour, so listed only for the record:
   `pk_effort_tally()`'s two final `order()` calls (every fixture arrives already sorted) and
   `rownames(x) <- NULL` in `pk_records_check()`.
   - **Rule:** code-check.md "A fixture that cannot reach the failure mode"

4. **[severity: fragile]** `R/pk_history_build.R:156-159` (`history_by_days()`): a `visit`
   that is not a whole number of days gives duplicate column names, because a column is named
   by the date its period begins. `visit = 0.5` over two days returns columns `2024-06-03,
   2024-06-03, 2024-06-04, 2024-06-04`; `visit = 0.7` repeats three of eight names;
   `visit = Inf` is accepted and names its one column `NaN`. The cells are right. The roxygen
   says "a number of days" and the test at line 192 runs `2.5`, which only happens to produce
   distinct names on a four-day fixture. Anything that later selects a column by name gets
   the first of a pair.
   - **Rule:** none

5. **[severity: fragile]** `R/pk_history_build.R:118-121`: with `visit = "replicate"` the row
   key is `paste(site, visit, sep = " / ")`, so two different site-visit pairs with one label
   are merged. `site = "a / b", visit = "c"` and `site = "a", visit = "b / c"` return two rows
   both named `a / b / c`: both units land in the first, and the second is a row of `NA` that
   no unit made. `records_unit_key()` avoids this with `\002`; the label does not. Needs a
   site or visit name containing ` / `, so it is rare, and it is silent when it happens.
   - **Rule:** none

6. **[severity: fragile]** `R/pk_records_check.R:109-112` (`differ()`): rows of a unit are
   compared as `as.character()` of the column. Verified here (R 4.5.2): two rows of one unit
   with `effort` `0.1 + 0.2` and `0.3` pass as agreeing (15 significant digits), and
   `pk_effort_tally()` then reports whichever row came first. Not reproduced, from memory of
   R's NEWS: before R 4.3.0 `as.character()` of a `POSIXct` went through `format()`, which
   drops fractional seconds and reads `options(digits.secs)`, so on the declared floor
   (`Depends: R (>= 4.1)`) two rows whose `start` differ by under a second would pass, where
   on 4.5.2 a 0.4 s difference is refused. Comparing `as.numeric()` for the two time columns
   and `effort` would not depend on either.
   - **Rule:** code-check-r.md "A library call that dispatches on a global option is not a pure function"

7. **[severity: fragile]** `vignettes/records.Rmd:92` ("Three cameras here came in after five
   weeks") and line 94 ("One camera here failed for its last three weeks"): the counts are
   typed. `short <- c(7L, 21L, 44L)` and `failed <- 12L` set them, and no `stopifnot()` holds
   `length(short) == 3`: the effort check at line 139 uses `3 * length(short)`, where the 3
   is the weeks missed, so adding a fourth short camera keeps every check green and leaves
   "Three" on the page. The other prose numbers are computed or held.
   - **Rule:** code-check.md "One fact derived twice"

8. **[severity: fragile]** `R/pk_history_build.R:169-179` (`history_order()`), with
   `visit = "replicate"`: a replicate label is placed by its earliest `start` anywhere in the
   table, so the columns need not follow the order of passes within a row. A visit on
   2024-06-03 with passes `2`, `3` and a later visit with passes `1`, `2` gives columns
   `2, 3, 1`, and the later visit's row reads pass 2 before pass 1. This matches the roxygen
   ("in time order where the units have a `start`") and does not change an occupancy fit,
   which does not use column order. It would matter to a removal model or a per-visit
   covariate, so it is worth a sentence in the Order section before peek#11 to peek#14 read
   the same matrix.
   - **Rule:** none

## Checked and found sound

- `pk_effort_tally()`: day and week arithmetic at midnight, at a handover, for an instant
  unit, before 1970 (1969-12-28 06:00 to 12-29 18:00 gives weeks of 1969-12-22 and 12-29, 0.75
  days each), with fractional seconds and with integer `effort`.
- `pk_history_build()`: I found no input where a cell reads 0 that should read `NA`, a 1 in
  the wrong period, or a detection dropped. A detection on the instant its unit ends, where
  that instant is also a period boundary and another unit's start, stays in the ending unit's
  period. `history_order()` is deterministic with some units of a label dated and others not
  (undated labels go last, by label).
- `pk_records_check()`: every documented rule refused its defect; `GMT`, `POSIXlt`, factor and
  logical-`NA` columns are refused with a sentence naming the column (a design choice: only
  `detected` accepts an all-`NA` logical). Nothing in it reads the locale or the machine's
  time zone.
- The research-table test skips outside a source tree and says so, which is the repo's stated
  convention for source-tree checks.
- `research/records.md` and the roxygen describe the code paths as run, apart from finding 2's
  comment.
