# Code-check round 3, branch review (#79)

## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of all 14 H3s under `## Mechanisms` (table rows and evidence blocks skipped); none of the 25 other headings.
- code-check-r.md: 11 headings read ("`match()` treats NA as a matchable VALUE, so two unknowns join to each other"; "`paste()` with a zero-length argument returns length ONE, not zero"; "`strsplit()` drops a trailing empty field, so a trailing separator vanishes"; "`sort()` and `order()` collate by `LC_COLLATE`, so a canonical form is locale-dependent"; "as.POSIXct on character infers ONE format for the whole vector"; "as.POSIXct on a Date pins UTC midnight; on a character it uses the machine zone"; "`ifelse()` with an all-NA test returns a logical vector, whatever `yes` and `no` are"; "`data.frame()` recycles a scalar against a zero-length column"; "`identical(-0, 0)` is TRUE in R, and the two still digest differently"; "Numeric routines that err at their edge, and `round()`"; "A `data-raw/` script must load the source tree, not the installed package"); 125 not read.
- code-check-shell.md: 0 read, 77 not read (the diff has no shell).
- code-check-spatial.md: 0 read, 101 not read (the diff has no spatial code).
- Index, diff and changed files read from file.

## The mechanism behind rounds 1 and 2

Both rounds found a value or a claim carried into a second form and then tested in that form, where the second form cannot hold the state the test is about. Round 1: a missing number turned into the text `"NA"` before the `anyNA()` guard, so "absent" read as a value. Round 2: sentences (the fixes "applied", "each" camera cut, "most where ... most short weeks") that restate a property of the data in words the code or the logs never computed. The first is a serialised absence. The second is a compression that gained a quantifier.

Every place that mechanism reaches in this diff, checked:

- `units_by()`: numeric `by` (fixed in 5fd6d6f, probed again: `NA`, `NA_integer_` and `NaN` refused), factor and character (an `NA` is refused), logical, `Date` and `POSIXct` (go through `as.character()`, `NA` refused). **An empty string is not refused: finding 1.**
- `units_label()`: the label `site / value` and its clash check work on the formatted value on both sides, so they agree. Survey is in the unit key, so a shared label across surveys is not a clash, and that is correct.
- `units_cut()`: the piece keys `paste(unit, k) %in% paste(ui[row], k)` are integers on both sides (`findInterval()`, `match()`, `sequence()`), so `1e+05` vs `100000` cannot split them. Labels `site / yyyy-mm-dd` are fixed-width after the separator, so two sites cannot meet on one label. `units_agree()` matches with `match()`, where `NA` matches `NA`, so an all-`NA` column is carried as `NA`, which is harmless.
- `history_short()` and `history_by_days()`: the keys `paste(site, period)` and `paste(i, period)` against `paste(ui[d], at)` are built from one type on each side. `period + 1` indexes `cols <- seq(0, max(period))`, so it is contiguous from 0. `tapply()` returns cells in the order `1..K` that `first` assumes.
- `data-raw/history_units_measure.R`: `seen()` formats times over the whole vector, but it does so identically on both sides of an `identical()` of the same multiset, and `NA` count reads `"NA"` on both sides. The report's piece keys (`paste(own, <Date>)`) and ours (`paste(visit, <Date>)`) render a `Date` the same way. `at[0]` cannot occur, since the years start one before the first.
- Claims, checked against the code or the two logs in `data-raw/logs/history_units_measure/`:
  - research/records.md: every cell of the three tables.
  - The 18% and 7% (532 / 2,951; 1,196 / 17,253).
  - "at most 1.8 ... 2.2" points: the maximum moves are mule deer 78.0 to 79.8 and agouti 30.4 to 28.2.
  - "raises weekly detection": true at every share for all four taxa.
  - "most where they are the larger share": +6.2 and +5.9 points against +1.2 and +0.8 at half a week.
  - "costs units their every detection": 25, 23, 39 and 18.
  - "every detection and every day out is kept" and "the units are the report's own": both logs.
  - The logs README's "It stops unless every detection and every day out is kept": the script's two `stop()`s.
  - The `pk_history_build()` doc's "drops it with a warning": the logs' "sites with no visit left out" lines.
  - NEWS: `min_share` is 0 by default and the history is unchanged, which the test holds at 1, 7 and 14 days and at `visit = "visit"`.
  - The `pk_records_wi()` example's `dep$deployment_id`: a column of the attribute, R/pk_records_wi.R:177.
  - No R/ or script change since 7cb3169, the commit the logs name.
  - The mutation log holds 81 rows, all NOTICED, `units-by-number-na` included, at 5b7c074. The only later commit adds that log.

## Findings

- **[severity: fragile]** R/pk_history_units.R:126-136 (`units_by()`): a `by` value that is an empty string (or only spaces) passes the "every row needs a value" guard, and the deployments that hold it become one unit named `<site> / `. `anyNA(value)` is the only test for "no value", and `""` is not `NA`. Reproduced on a detached worktree at HEAD: three deployments at `P01` with `event = c("2021", "", "")` give sites `"P01 / 2021" "P01 / " "P01 / "`, with no error. The two deployments that have no round are merged into one place-in-a-round unit, which a history then fits as a real row. With `c("2021", " ", "  ")` they become two units, `"P01 /  "` and `"P01 /   "`.
  - The package's own reader treats a blank as missing (R/records-wi.R:154 `na.strings = ""` and :181 `x[x %in% ""] <- NA`). So the documented path (`dep$event_name` from `pk_records_wi()`) is safe, and the measured runs are unaffected.
  - The risk is a column the caller builds or joins from a file read with `utils::read.csv()`. For a character column that reader keeps a blank cell as `""`.
  - `@param by` says "Every row needs a value", and the refusal message is "rows have no `<by>`". A blank is the most common way a spreadsheet writes "no round".
  - Fix: count `!nzchar(trimws(value))` with `is.na(value)` in the same refusal, or turn blanks into `NA` before the guard, as the reader does.
  - **Rule:** code-check.md "Serialization loses meaning silently" ; code-check.md "A guard that fails toward pass" ; code-check.md "Zero-length, empty, and unset are three different things"

## Notes (not findings)

- tests/testthat/test-pk_history_build.R, in the first `min_share` block: `expect_true(all(is.na(all[is.na(half)]) | !is.na(all[is.na(half)])))` is `is.na(v) | !is.na(v)`, which is TRUE for any input, so it cannot fail. The property its comment names ("never adds one") is held by the next line, `expect_identical(half[!is.na(half)], all[!is.na(half)])`, so nothing is untested. The line is decoration.
- With `cuts`, a made no-taxon row sets `count` to `NA_real_`, so an integer `count` column comes back double (probed: `int` in, `num` out). `pk_records_check()` accepts either and nothing downstream keys on the type, so nothing breaks.
