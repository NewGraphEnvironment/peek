# Review round 1: `pk_records_pool()` (#161)

## Checklist read

- `code-check-python.md`: in full.
- `code-check.md`: the prose of all 14 H3 under `## Mechanisms`, tables skipped; plus "Documentation Staleness", "An assertion that matches an interpolated value cannot see the claim around it", "A pluralisation marker takes the quantity of whatever was substituted last", "An ordered dispatch makes severity ordering load-bearing, and nothing enforces it". The other 21 H3 were read in the index only.
- `code-check-r.md`: 31 of its 142 H3 read (the ones on `ifelse()`, `match()` and `NA`, `identical()`, `tolerance`, `paste()` with a zero-length argument, `nzchar(NA)`, `$` partial matching, `sort()`/`order()`, `deparse()`, `aggregate()`, `unlist()`, `c()` dispatch, `data.frame()` recycling, POSIXct, formal-argument names, label consistency, global options, `pkg::` in tests, silent and skipped tests, `error` against `failed`, `info =`, roxygen rebinding, `lintr`, `data-raw/` loading, a script edited in flight). "Under `R CMD check`, tests run from a temp dir against the INSTALLED package" was read in part. The remaining 110 were read in the index only.
- `code-check-shell.md`, `code-check-spatial.md`: 0 of 79 and 0 of 103 headings read; only the index was read, and the diff has no shell or spatial code.

index, diff and changed files read from file

## Findings

### Mutation rows

Each of the 31 new rows was planted in a scratch copy and its named test file run there. The unmutated copy passed all 16 tests with no skip. 28 rows were noticed; the three below were not (0 failed, 0 errors of 16, with the edit confirmed in the file). `recovery_mutate.R` exits 1 on any unnoticed row, so the planned run by id will fail.

- **[severity: bug]** data-raw/recovery_mutate.R:8584 (`pool-unchecked`), tests/testthat/test-pk_records_pool.R:388 — the row goes unnoticed, because the only invalid table the tests give is one that lacks `effort`, and the last `pk_records_check()` refuses that with the same message. The defect itself is real: with the first check removed, a contradictory table is pooled into a plausible one.
  ```r
  w <- rec(taxon = c("BT", "BT"), detected = c(1L, 0L))
  pk_records_pool(w, c("BT", "DV"), "char")   # as shipped: refused, "both detected and not"
                                              # first check removed: one row, char, detected 1
  w <- rec(taxon = c("BT", "BT"), detected = 1L, count = 1)
  pk_records_pool(w, "BT", "char")            # as shipped: refused, "repeat a taxon at one `time`"
                                              # first check removed: one row, count 2
  ```
  A refusal of either table turns the row red.
  - **Rule:** code-check.md "Restore the bug and prove the guard fires" ; code-check.md "A fixture that cannot reach the failure mode"

- **[severity: fragile]** data-raw/recovery_mutate.R:8454 (`pool-count-integer`), R/pk_records_pool.R:132, tests/testthat/test-pk_records_pool.R:283 — the row plants no defect. R's `sum()` of integers has returned a double past the integer range since R 3.5.0, and DESCRIPTION asks for R 4.1, so "counts added as integers, which overflow" cannot happen. `sum(c(.Machine$integer.max, .Machine$integer.max))` is the double 4294967294 on R 4.5.2, and the mutated function returns that same value. The inner `as.numeric()` does nothing, since the outer one sets the type, and the "past the largest integer" assertion cannot fail for the reason it gives.
  - **Rule:** code-check.md "Restore the bug and prove the guard fires"

- **[severity: fragile]** data-raw/recovery_mutate.R:8614 (`pool-nothing-held`), R/pk_records_pool.R:115 — the row plants no defect. Without `if (!any(mine)) return(x)` the rest of the function works on empty vectors and gives back an identical table, integer `count` included. Checked on the test's own table and on one with only a no-taxon row. Either the early return and its row go, or the row needs a defect that changes the result.
  - **Rule:** code-check.md "Restore the bug and prove the guard fires"

### Documented claims that are false

- **[severity: bug]** R/pk_records_pool.R:31 (and man/pk_records_pool.Rd) — "there is one row, with `detected` `NA` or 0. Its `count` is 0 where every row it stands for has 0, and `NA` otherwise." The count is `NA` on every unknown row, whatever the rows it stands for held. The function's own test expects this ("one not caught, unit unknown").
  ```r
  x <- rec(taxon = c("BT", NA), detected = c(0L, NA), count = c(0, NA))
  x <- rbind(x, rec("k", taxon = c("BT", "DV"), detected = 0L, count = 0))
  pk_records_pool(x, c("BT", "DV"), "char")
  # site a: char, detected NA, count NA, though the one row it stands for has count 0
  ```
  The code matches the plan; the sentence needs "where `detected` is 0".
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: bug]** R/pk_records_pool.R:9 (and man/pk_records_pool.Rd) — "where a unit detected both, the table then says one thing twice and `pk_records_check()` refuses it". That holds only where both were detected at one `time` or both have none. A camera that saw each at its own time passes the check once renamed, and the paragraph above names deer in night pictures as a use.
  ```r
  x <- rec(time = utc(c("2024-06-04 12:00:00", "2024-06-05 12:00:00")), taxon = c("BT", "DV"), detected = 1L)
  x$taxon <- "char"
  pk_records_check(x)   # passes
  ```
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** R/pk_records_pool.R:33 (and man/pk_records_pool.Rd), research/records.md:327 — "Where one name was detected, at a `time`, and another has a row that says unknown, the unknown row is kept beside the detections"; records.md says "An unknown row stays beside timed detections". It is dropped where the unit also has a detection with no `time`. The histories stay right: a history of days refuses an untimed detection in a unit longer than one period. Only the description of the rows is wrong.
  ```r
  x <- rec(time = c(utc("2024-06-04 12:00:00"), utc(NA), utc(NA)), taxon = c("BT", "DV", "BT/DV"), detected = c(1L, 1L, NA))
  pk_records_pool(x, c("BT", "DV", "BT/DV"), "char")   # two rows, both detected 1; no unknown row
  ```
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** R/pk_records_pool.R:127 — the comment "No unit has here both an untimed detection and another row" is false: a unit with an untimed and a timed detection has both, and the test at tests/testthat/test-pk_records_pool.R:226 pins it as two rows. What the code needs is narrower and does hold: no unit has both an untimed detection and a row that is not a detection.
  - **Rule:** code-check.md "A guard that fails toward pass"

## Checked, with nothing found

- **The rule itself.** An independent brute force gave no difference between the pool's history and its names' own put together, or in the catch. It covered:
  - every combination of three names by a no-taxon row of none, 0 or `NA`: 7 timed states a name (1,029 units), and 9 with untimed detections (2,187 units);
  - `visit = "visit"`, `"replicate"`, `replicate = TRUE`, and days with `from = "site"` and `min_share`;
  - a name in no row of the table; 349 units each pooled as a table of its own; two surveys pooled together against each alone; and units grouped at random into cells of several units.
- **The mutation table.** All 981 rows find their source exactly once and parse with the edit made; no id repeats. This includes the re-pointed `records_steps` row.
- **Generated files.** `man/` and `NAMESPACE` match a fresh `document()`, and `check_pkgdown()` passes.
- **Other tests.** The names, references, `pk_records_check` and `pk_history_matrix` test files pass.
- **CLAUDE.md, NEWS and the pointers in the other help pages.** No false claim found; `records_steps` does hold five files. `research/records.md` is no longer than on `origin/main`.
- **Private text.** The diff's added lines were searched for home and temporary paths, email addresses, host names, ports and remote-login commands: none found.
- **Not run:** the whole suite, `devtools::check()`, `recovery_mutate.R` itself, and `data-raw/bayesian_alignment_check.R`.
