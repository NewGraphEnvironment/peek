# Code-check round 1, branch review (#79)

## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of all 14 H3s under `## Mechanisms` (table rows skipped); none of the 25 other headings.
- code-check-r.md: 8 headings read ("`match()` treats NA as a matchable VALUE, so two unknowns join to each other"; "`ifelse()` with an all-NA test returns a logical vector, whatever `yes` and `no` are"; "`paste()` with a zero-length argument returns length ONE, not zero"; "A `data-raw/` script must load the source tree, not the installed package"; "as.POSIXct on a Date pins UTC midnight; on a character it uses the machine zone"; "`sort()` and `order()` collate by `LC_COLLATE`, so a canonical form is locale-dependent"; "`data.frame()` recycles a scalar against a zero-length column"; "Inserting a helper between a roxygen block and its function rebinds `@export`"); 128 not read.
- code-check-shell.md: 0 read, 77 not read (the diff has no shell).
- code-check-spatial.md: 0 read, 101 not read (the diff has no spatial code).
- Index, diff and changed files read from file.

## Findings

- **[severity: bug]** R/pk_history_units.R:132-141 (`units_by()`) — a numeric `by` column with a missing value is not refused. For a numeric `v`, `value` is built with `vapply(v, function(n) format(n, scientific = FALSE, trim = TRUE, digits = 15), character(1))`, and `format(NA_real_)` (and `format(NA_integer_)`) returns the two-character string `"NA"`, not `NA`. So the guard `if (anyNA(value))` that follows can never fire for a numeric column, and every row with no round is silently put in a unit named `<site> / NA` (and `NaN` in `<site> / NaN`). This contradicts the documented contract ("Every row needs a value", `@param by`) and the error the character path gives ("1 row has no `event`, so no unit to be in"). Reproduced on a detached worktree at HEAD: two `camera()` rows with `x$event <- c(2021, NA)` give `pk_history_units(x, by = "event")$site` = `"P01 / 2021" "P01 / NA"`, no error. A survey whose round column is numeric (a year, an event number) and has a gap therefore gets a spurious unit that a history then treats as a real place-in-a-round. The tests (test-pk_history_units.R:42) and the mutation row `units-by-na` only exercise a character column, so both stay green. Fix: test `is.na(v)` on the column before formatting (or set `value[is.na(v)] <- NA_character_` after it).
  - **Rule:** code-check.md "Serialization loses meaning silently" ; code-check.md "A guard that fails toward pass"

Everything else probed held: `history_short()` matched a brute-force union of each site's time out in 300 random cases (0 mismatches); `units_cut()` placed detections, spread non-detections, made empty-piece rows and shared effort as documented, including a deployment running over two years with one cut; the examples of `pk_history_units()`, `pk_history_build()` and `pk_records_wi()` ran.
