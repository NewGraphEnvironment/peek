# Review round 2: `pk_records_pool()` (#161)

## Checklist read

- `code-check-python.md`: in full.
- `code-check.md`: the prose of all 14 H3 under `## Mechanisms`, tables skipped; plus "Documentation Staleness", "An assertion that matches an interpolated value cannot see the claim around it", "A pluralisation marker takes the quantity of whatever was substituted last", "An ordered dispatch makes severity ordering load-bearing, and nothing enforces it". The other 21 H3 were read in the index only.
- `code-check-r.md`: 27 of its 142 H3 (the ones on `match()` and `NA`, `ifelse()`, `identical()` and signed zero, reader results, `tolerance`, `paste()` with a zero-length argument, `nzchar(NA)`, `$` partial matching, `sort()`/`order()`, `deparse()` twice, `unlist()`, `c()` dispatch, `data.frame()` recycling, POSIXct twice, formal-argument names, label consistency, `R CMD check` against the installed package, `pkg::` in tests, silent and skipped tests, `error` against `failed`, assertions across types, roxygen rebinding, `lintr`, a script edited in flight). The remaining 115 were read in the index only.
- `code-check-shell.md`, `code-check-spatial.md`: 0 of 79 and 0 of 103 headings read; the diff has no shell or spatial code.

index, diff and changed files read from file

## Findings

- **[severity: bug]** R/pk_records_pool.R:136-138 — a column that is a one-dimensional array stops the pool with R's own error, whenever any two rows are merged. `is.null(dim(v))` is FALSE for it, so it takes the matrix branch, and `x[[col]][differ, ] <- NA` fails. This is what a column looked up from `tapply()` or `table()` is, since `[` keeps the one dimension: a total by site, joined by name, is enough. `pk_records_check()` accepts the table, and `pk_history_units()` handles such a column. The values may agree on the merged rows, where the help says the column is kept.
  ```r
  no_time <- as.POSIXct(NA, tz = "UTC")
  x <- data.frame(survey = "creek", site = c("a", "a", "b"), visit = "1", replicate = "1", start = no_time,
                  end = no_time, effort = 600, effort_unit = "s", time = no_time, taxon = c("BT", "DV", "BT"),
                  detected = 1L, count = c(2, 1, 4))
  x$total <- tapply(x$count, x$site, sum)[x$site]   # 3, 3, 4
  pk_records_pool(x, c("BT", "DV"), "char")
  # Error in x[[col]][differ, ] <- NA : incorrect number of subscripts on matrix
  x$total <- as.vector(x$total)
  pk_records_pool(x, c("BT", "DV"), "char")$total   # 3, 4
  ```
  Both tests of `dim(v)` need to ask for two dimensions, and `units_agree()` needs the plain vector, since it calls any value with a `dim` a difference.
  - **Rule:** code-check.md "A proxy is not the property"

- **[severity: fragile]** R/pk_records_pool.R:5 and R/pk_history_build.R:91-92 (and their Rd files) — "reads a unit that detected only the other as a miss" and "asked for one name, a unit that detected only the other is a miss" are false where the unit also says it cannot tell of the name asked for: that cell is `NA`. It is the case the pool's own help describes, "a camera that saw one species in its first week and cannot say of the other", and an electrofishing pass that caught Dolly Varden beside an unidentified fish. The history builder's "What a cell holds" says it correctly.
  ```r
  x <- data.frame(survey = "s", site = "a", visit = "v", replicate = NA_character_, start = no_time, end = no_time,
                  effort = NA_real_, effort_unit = NA_character_, time = no_time, taxon = c("BT", "DV"),
                  detected = c(NA, 1L), count = NA_real_)
  pk_history_build(x, "BT")   # NA, not 0
  ```
  "can read as a miss", or "unless the table says it cannot tell", makes both true.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** planning/active/task_plan.md:37, "Decided at the gate" — "Only the names a survey holds are read; the rest are warned about and left out." The code and the help warn only of a name in no row of the table; one that another survey holds is left out with no warning. The same bullet then says "Holds" is per survey, so read as written it promises a warning that is never given.
  - **Rule:** code-check.md "Documentation Staleness"

## Checked, with nothing found

- **Round 1's fixes.** The reworded help, the comment above `row <- which(seen | other)` and the bullet in `research/records.md` hold against the code. The pool's test file passes, 16 of 16 with no skip.
- **The mutation rows.** All 980 rows find their source exactly once. Each of the 29 `pool-` rows was planted in a scratch copy, and each turned at least one test red; the unmutated copy passed. That run used a library whose knowledge is below 0.22.0, so the electrofishing test was skipped and no row depends on it. The header's order of row groups matches the table. `records-steps-pool-missing` was not planted.
- **Other input forms.** Tibbles, factors, dates, POSIXlt, data-frame and `I()` columns, 64-bit integers, repeated column names, a missing `replicate`, `NaN` counts, `NaN` beside `NA` in `utc_offset`, and names holding quotes, braces or percent signs, in the refusal and in the warning.
- **A `NaN` time beside an `NA` one** is held apart, so a unit then gets two rows with no time where the help says one. The table check holds them apart too, and no history or catch changes, so it is not a finding.
- **A row dropped because its unit detected another name** takes its other columns with it. A unit whose two rows named two rounds is refused by `pk_history_units(by = )` before pooling and accepted after, under the detection's round. Only a table that contradicts itself is affected.
- **The later steps, on the example camera bundle with two species pooled.** Effort by visit and by day, and the days out, are identical before and after. Events then times of day run, and `by` before or after pooling gives one history.
- **The help example** runs and prints what its comments say.
- **NEWS, CLAUDE.md, the pointers in the matrix and fish-reader help, and the reworded lines of `research/records.md`.** No false claim found; that file has as many words as on `origin/main`.
- **Private text.** The added lines were searched for home and temporary paths, network addresses, host names, ports, remote-login commands, email addresses and credential words: none found.
- **Not run:** the whole suite, `devtools::check()`, `recovery_mutate.R` itself and `data-raw/bayesian_alignment_check.R`.
