# Review round 2: `git diff 603aeb5...0e627b9` (peek#2)

Reviewed 2026-11-16 (UTC) in a detached worktree of 0e627b9, removed afterwards
(`git worktree list` shows only the three checkouts that were there before). The checkout was
not edited; this file is the only thing written to it.

## Checklist read

- `code-check-python.md`: in full. No Python in the diff; nothing applies.
- `code-check.md` (38 headings): the prose of all 14 H3 under `## Mechanisms`, table rows
  skipped. 24 not read in full (the stand-alone rules, Security, Spreadsheets and PDFs: index
  line only; the diff has no shell guard, config, URL, YAML boolean, secret or PDF).
- `code-check-r.md` (122 headings): 22 read in full: "A `data-raw/` script must load the
  source tree", "Regenerated binaries churn git", "Tests that silently do not run", "testthat
  counts an uncaught error under `error`", "A `skip_if_not()` skips only its own
  `test_that()` block", "A duplicate knitr chunk label", "Cross-function consistency for
  label/string normalization", "as.POSIXct on a Date pins UTC midnight", "`paste()` with a
  zero-length argument", "`strsplit()` drops a trailing empty field", "Under `R CMD check`,
  tests run from a temp dir", "`sort()` and `order()` collate by `LC_COLLATE`", "A library
  call that dispatches on a global option", "`vapply(..., USE.NAMES = FALSE)`", "`match()`
  treats NA as a matchable VALUE", "`as.integer("NaN")` is `0`", "`expect_false(identical(x,
  y))`", "`unlist()` prefixes a `split()` group's name", "`tolerance` in testthat is
  RELATIVE", "`data.frame()` recycles a scalar", "`c()` dispatches on its first argument",
  "`ifelse()` with an all-NA test". 100 not read in full (index line only).
- `code-check-shell.md` (72) and `code-check-spatial.md` (94): index only, 0 sections read.
  The diff has no shell, git, sf, terra or GDAL code.

## What was run (in the copy, R 4.5.2, chk 0.11.0)

- The twelve rows named in the brief, through `Rscript data-raw/recovery_mutate.R <ids>`:
  12 of 12 NOTICED, baseline 36 tests, 0 failed, 0 errors, 0 skipped. Each went red in the
  test its fixture was written for (table under "Mutation rows").
- About 60 edge inputs through the four functions: every kind of `visit` (`TRUE`, `7L`,
  `1e10`, `NA`, `NULL`, a factor, a list, a `Date`, a `difftime`, near-whole doubles, `2e303`,
  `1e308`), `match()` over `POSIXct` with and without `NA`, `NA` against `NaN`, all-`NA`
  columns, sub-second starts down to 5e-7 s, `"NA"` replicates, a `\002` inside a name,
  `history_order()` on mixed, padded, empty, hex and negative labels, zero rows in every mode,
  pre-1970 dates, a 324-year span at `visit = 1` (118,500 columns), instant units on a period
  boundary, `options(scipen = -9)` and `OutDec = ","`.
- `data-raw/records_example.R` re-run: `inst/extdata/records_example.rds` came back the same
  bytes (md5 `61af62f5…` before and after, `git status` clean).
- `devtools::document()`: no file changed, so `man/*.Rd` match the roxygen.
  `pkgdown::check_pkgdown()`: no problems.
- `vignettes/records.Rmd` rendered after `load_all()`: every `stopifnot()` passed, and the
  figure was read as an image. It draws what its caption says (grey bars, one pale bar at
  site12, points, nine dashed lines, site07's bar ending after five weeks).
- Public text (roxygen and Rd of the four functions, the article, NEWS, README): grep for
  private repo, course, client and source-dataset names found nothing.

Not run, as instructed: the full suite, `recovery_mutate.R` with no arguments,
`recovery_run.R`.

## Findings

- **[severity: fragile]** `R/pk_history_build.R:76` (`chk::chk_whole_number(visit)`), used at
  lines 140-144: round 1's fix for a fractional `visit` accepts a number that is only nearly
  whole, and the code then cuts periods with it unrounded. `chk_whole_number()` tests
  `all.equal(x, trunc(x))`, which has a relative tolerance of 1.5e-8, so `7.000000000000001`
  (what `0.07 * 100` and `0.1 * 70` evaluate to), `7 + 1e-9` and `1 + 1e-9` all pass.
  `width` is then a hair over 604,800 s, and a unit that starts exactly on a period boundary
  falls into the period before it. Measured: site `a` out 2024-06-03 to 06-10 and site `b`
  out 06-10 to 06-17, both from midnight.

  ```
  visit = 7             visit = 0.07 * 100
    06-03 06-10           06-03 06-10
  a     0    NA         a     0    NA
  b    NA     0         b     0     0
  ```

  Site `b` gains a 0 in a week it had no camera out: a visit that was not made reads as made
  and empty, which is the reading the function exists to prevent, and it goes into the fit as
  a non-detection. No warning, and the column names are unchanged. Values a hair under a whole
  number are refused (`7 - 1e-9`, `6.9999999999`), so only the upward side is open. The same
  check also passes any finite size: `visit = 1e308` makes `width` `Inf` and returns one
  column named `NaN` (the outcome round 1 reported for `Inf`, one step over). Rounding after
  the check (`visit <- round(visit)`), or testing `visit == trunc(visit)`, closes the first;
  the second needs an upper bound that keeps `visit * 86400` finite. No test passes a
  near-whole value: the fractional fixture is 0.5.
  - **Rule:** code-check.md "A guard that fails toward pass" ; code-check.md "A fixture that cannot reach the failure mode"

- **[severity: fragile]** `R/pk_history_build.R:20-22` (roxygen, and `man/pk_history_build.Rd`)
  and `vignettes/records.Rmd:241-243`: both say that where a visit of days holds only part of
  a period, `pk_effort_tally()` says how much looking it holds. No call of `pk_effort_tally()`
  returns effort by the history's periods. Its weeks run Monday to Sunday; the history's
  periods run from the survey's first day and are `visit` days long. They coincide only for
  `visit = 1`, or `visit = 7` in a survey whose first day is a Monday (the article's survey
  and the example data both start on Monday 2025-06-02, so neither shows it). Measured on a
  survey starting Wednesday 2024-06-05, site `b` set 06-07 12:00, both out to 06-19:
  `pk_history_build(visit = 7)` has columns `2024-06-05` and `2024-06-12`, and
  `pk_effort_tally(by = "week")` has periods `2024-06-03`, `06-10`, `06-17` with 2.5, 7 and 2
  days for `b`. The 4.5 days `b`'s first visit holds is in neither table, and for
  `visit = 14` there is no tally to read at all. The article's own sentence, "A camera set on
  a Friday has a first week of three days", is likewise true only when the survey's first day
  is a Monday. This is the pointer the documentation gives for the accepted "any part of a
  period is a visit" behaviour (issue 25), so a reader who follows it to weigh a short first
  visit gets Monday weeks and may not notice they are other weeks. Either the sentence says
  what does line up (`by = "day"`, summed over a period's dates), or issue 25 carries the
  tally by period.
  - **Rule:** none

- **[severity: fragile]** `tests/testthat/test-pk_history_build.R:247` with the row
  `history-visit-fraction` in `data-raw/recovery_mutate.R` ("a visit of part of a day
  accepted"): the row is NOTICED, but not by a fraction being accepted. With
  `chk::chk_whole_number(visit)` deleted, `visit = 0.5` is still refused, by `chk_gte(visit,
  1)`, and the test reddens only because that message is not the "whole number" one (1 error,
  raised at line 247, so line 249's `c(7, 14)` never runs). No fixture passes a fraction of 1
  or more, so nothing shows `visit = 1.5` or `2.5` refused: with the line deleted both build
  a history and no assertion sees it. The guard is held by its wording alone. A fixture of
  `visit = 1.5` reaches what the row's `what` names; a near-whole one (finding 1) reaches
  what the guard lets through today.
  - **Rule:** code-check.md "A fixture that cannot reach the failure mode"

## Mutation rows (the twelve named)

| id | outcome | red in |
|---|---|---|
| `history-visit-any` | 1 error of 12 | what a history cannot be built from is refused |
| `rec-rownames` | 1 failed of 9 | a sound table comes back typed, its columns first |
| `rec-differ-text` | 1 failed, 1 error of 9 | each defect alone is refused (the 0.3 against 0.1 + 0.2 fixture) |
| `effort-visit-unsorted` | 1 failed of 15 | the days tallied are the time the units were out (shuffled) |
| `effort-period-unsorted` | 2 failed of 15 | the same test, both `by` values |
| `history-visit-endless` | 1 failed of 12 | what a history cannot be built from is refused |
| `history-visit-string` | 1 error of 12 | the same (message of the replicate branch, not "`visit` must match") |
| `history-visit-fraction` | 1 error of 12 | the same; see finding 3 |
| `history-untimed-first` | 1 failed of 12 | a detection with no time is placed only where its unit holds one visit |
| `history-replicate-start` | 1 failed of 12 | columns are in time order, then in the order of their labels |
| `history-row-visit-label` | 1 failed of 12 | the same |
| `history-row-key` | 1 failed of 12 | the same (row 1 reads 1 and row 3 `NA` under the defect) |

Eleven go red for the reason their `what` gives. `history-visit-any` and
`history-visit-string` are caught by message: under each defect the call still stops, with
another error, and the pattern (now the full chk sentence, not the bare word "visit" round 1
found) does not match it.

## Checked and found sound

Answers to the brief's questions that are not findings.

- **`match(x, unique(x))` in `differ()`.** `POSIXct` with `NA`, `NA_character_`, an all-`NA`
  column and integer-stored `POSIXct` all compare as one value per distinct value. Starts
  5e-7 s apart are refused, and so are efforts 1e-15 apart, as the convention says. One edge:
  a unit whose rows hold `effort` `NA` on one and `NaN` on another is refused as disagreeing
  (`match(NaN, NA)` is `NA`), though both read as missing to the pairing rule. It refuses, it
  does not let anything through, and a reader would have to write both spellings in one unit.
- **`records_unit_key()` without the sentinel.** A missing replicate and the text `"NA"` can
  share survey, site and visit only in a table the "replicate on some rows and not others"
  rule refuses, and `survey`, `site` and `visit` cannot be missing, so no table that passes
  the check has two units on one key by that route. The one route I found needs the separator
  itself in the data: `site = "a\002b", visit = "c"` and `site = "a", visit = "b\002c"` pass
  as one unit when their dates and effort agree. A control character in a site name is not
  something a reader produces; not raised as a finding.
- **Replicate rows keyed by `\002`.** No input merged two rows. Two rows can print one name
  (the accepted case); the matrix keeps both and they index by position. Row order is site
  in text order, then the site's visits by earliest start, then label: what the roxygen says.
- **`history_order(label)` with no start.** All-number labels sort as numbers (`"01"` before
  `"1"`, both kept, as two columns); one text label anywhere puts every label in text order
  (`1, 10, 2, A`), as documented; `""` and `"NaN"` make the set text; `" 3"`, `"1e1"` and
  `"0x10"` count as numbers (R's `as.numeric()`), which orders them 3, 9, 10, 16 and changes
  no cell.
- **`chk_whole_number()`**: refuses `TRUE`, `NA`, `NULL`, a factor, a list, a `Date`, a
  `difftime`, a length-2 vector, with its own sentence; accepts `7L` and `1e10` (one column).
  What it accepts that the code does not expect is finding 1.
- **Options.** `scipen = -9` and `OutDec = ","` change no cell, key or column name in
  `pk_history_build()` or `pk_effort_tally()`; the keys pasted from numbers are whole-valued
  on both sides of each comparison.
- **`ifelse()`** in `history_fill()` and the state vectors: no test vector holds `NA`, so the
  all-`NA`-test case cannot arise, and the result is assigned into an integer matrix.
- **Documentation against the code after the fixes.** The Order section, `@param visit`,
  `@return`, `research/records.md` and the article describe the column and row order and what
  `visit` accepts as the code does them, apart from findings 1 and 2. `R/recovery.R` lists
  all five new files in `recovery_sources_none`; NAMESPACE exports the four functions and
  nothing else new.
- **Not a finding, already on the plan:** no logged full run of `recovery_mutate.R` includes
  the records rows (the committed log is 80 rows at `7175d6a`), and `research/recovery.md`
  gives no reason yet for any records test a full run leaves on its "under none" list. Both
  are unchecked boxes in `planning/active/task_plan.md` (lines 107 and 116).
