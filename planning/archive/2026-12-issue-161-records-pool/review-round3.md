# Review round 3: `pk_records_pool()` (#161)

## Checklist read

- `code-check-python.md`: in full.
- `code-check.md`: the prose of all 14 H3 under `## Mechanisms`, tables skipped; plus "Documentation Staleness", "An ordered dispatch makes severity ordering load-bearing, and nothing enforces it", "An assertion that matches an interpolated value cannot see the claim around it", "A pluralisation marker takes the quantity of whatever was substituted last". The other 21 H3 were read in the index only.
- `code-check-r.md`: 25 of its 142 H3, the long ones to about their first 1,800 characters and without their evidence blocks (the ones on `match()` and `NA`, `ifelse()`, `identical()` on reader results, `expect_false(identical())`, `tolerance`, `paste()` with a zero-length argument, `nzchar(NA)`, `$` partial matching, `sort()`/`order()`, `aggregate()`, `unlist()`, `data.frame()` recycling, POSIXct twice, formal-argument names, label consistency, `R CMD check` against the installed package, `pkg::` in tests, tests that do not run, `error` against `failed`, `skip_if_not()`, roxygen rebinding, `lintr`, `data-raw/` loading, a script edited in flight). The remaining 117 were read in the index only.
- `code-check-shell.md`, `code-check-spatial.md`: 0 of their headings read in full, the index only; the diff has no shell or spatial code.

index, diff and changed files read from file

## The mechanism behind the earlier rounds' false sentences

What a unit says of a name comes from three places: the name's own row, the unit's no-taxon row, and having neither, which is "not detected". The false sentences were written from units where each name has a row of its own, then worded for every unit. So each sentence was checked over every one-unit table of two names (seen, 0, `NA`, no row), a no-taxon row (none, 0, `NA`) and another taxon caught or not: 95 tables with a row, all accepted by the table check. The two findings below are what that left; both are about wording, and the function's own answer was right in all 95.

## Findings

- **[severity: fragile]** R/pk_records_pool.R:12-13 (and man/pk_records_pool.Rd) — "Where a unit did not detect one and could not say of the other, the table is refused or the unit reads as a miss." False where the name that was not detected has no row: the renamed table passes the check and the unit reads `NA`, which is right. Of the six ways a unit can be 0 for one name and `NA` for the other (no other taxon caught), three are refused, one reads as a miss, and two come out right. This is the case of a species not looked for in a unit whose other species has no row, which is how the table writes "not detected". `findings.md` on this branch already counts renamed tables that come out right (18 of 47). The defect is INSIDE round 1's rewrite of this paragraph.
  ```r
  x <- rec(taxon = c("DV", "RB"), detected = c(NA, 1L), count = c(NA, 1))
  pk_history_build(x, "BT")     # 0, with the warning: not detected
  pk_history_build(x, "DV")     # NA: cannot say
  x$taxon[1] <- "char"          # renamed
  pk_history_build(x, "char")   # NA: not refused, and not a miss
  ```
  "the table can be refused or the unit read as a miss" is true. The paragraph's first sentence, that renaming does not do it, stands.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** research/records.md:329, "Several taxa as one species" — "A joint code (`BT/DV`) is a name of its own. Left out, a pass catching only it is unknown." True of a table from `pk_records_fdis()`, which writes the `NA` rows. In a table that does not say the code hides the others, the pass is a miss, as the function's own help says ("and a miss where it does not"). The section is about the table in general, and the condition was dropped in shortening. The defect is beside round 1's fix in that section, not inside it.
  ```r
  j <- rbind(rec("a", taxon = "BT/DV", detected = 1L, count = 1),
             rec("b", taxon = c("BT", "DV"), detected = 1L, count = 1))
  pk_history_build(pk_records_pool(j, c("BT", "DV"), "char"), "char")   # a: 0, b: 1
  ```
  "is unknown where the table says it hides them" is true.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

## Checked, with nothing found

- **The other sentences the branch wrote or changed**, read against the code and the 95 tables: the rest of the pool's help, the pointers in the other three help pages, `NEWS.md`, `CLAUDE.md`, `_pkgdown.yml`, the comments in `R/pk_records_pool.R` and `R/records-columns.R`. The comment above `row <- which(seen | other)` holds: the table check refuses a `time` on a row that is not a detection.
- **The lines of `research/records.md` reworded to shorten it.** Each still says what it said. Dropped, and not found relied on elsewhere: that the first user's units are built from the deployments, and that the reader cannot tell which of the model's identifications are right.
- **The new logs and their README entry.** 159 rows done, 159 noticed; 31 `pool-` rows; the 159 are exactly the rows naming one of the five files; started 17:21:04Z and finished 17:23:50Z, so 2 minutes 46 seconds; 8 workers of 16 cores; 0 skipped at the start. No test of the pool is in the list of tests no row turned red. The alignment log ends in PASS. The knowledge version is not in the log, so it was not checked against it.
- **`research/lessons.md`.** 78 histories over 150 drawn tables matches `findings.md`; the lesson on the first check matches round 1's reprex; the one on arrays of one dimension matches round 2's.
- **Every branch on a column's form**, with two rows merged: a vector, a named vector, a factor, a list, a list and a factor of one dimension, a `table`, `tapply()`'s array, a matrix, a list matrix, a data frame, `I()`, a time series, a difftime, an octmode, a complex, a POSIXlt. All kept or `NA` as the help says. A `numeric_version` column cannot take `NA` and stops with R's own error, the same class as the accepted `sfc` and raw columns.
- **Generated files.** `man/` and `NAMESPACE` match a fresh `document()` in a scratch copy. The help example runs and prints what its comments say.
- **Tests run.** The pool's file, 16 of 16, and the table check's, 10 of 10; no failure, error or skip.
- **Private text.** The added lines were searched for home and temporary paths, network addresses, ports, remote-login commands, email addresses and credential words: none found.
- **Not run:** the whole suite, `devtools::check()`, `recovery_mutate.R` and `data-raw/bayesian_alignment_check.R`.
