# Code-check round 3 (#26), branch against 101d1b7

## Checklist read

- code-check-python.md: in full. The diff has no Python, so none of its rules applies.
- code-check-r.md, by heading. Read in full:
  - `data.frame()` recycles a scalar against a zero-length column
  - `ifelse()` with an all-NA test returns a logical vector
  - `match()` treats NA as a matchable VALUE
  - as.POSIXct on character infers ONE format for the whole vector
  - `read.delim()` quotes by default
  - `sort()` and `order()` collate by `LC_COLLATE`, including the radix paragraph on unmarked encodings
  - A `data-raw/` script must load the source tree
  - `as.integer("NaN")` is `0`

  The rest (about 190 headings) were checked against their index lines only.
- code-check-shell.md and code-check-spatial.md: no sections read. The diff has no shell, git or spatial code.
- code-check.md: read the prose of every H3 under `## Mechanisms`, without the table rows. Rules that stand alone and Security: index only.

## The mechanism behind rounds 1 and 2

All three earlier findings come from one assumption. **Each vectorised step was written as if it returns one known value per element.** That holds on populated, fully known input. At the edges, R returns something of a different shape:

- no rows: `data.frame()` stops when a scalar sits beside a zero-length column, and `ifelse()` returns logical;
- a missing value: `==` returns NA, and the NA then reaches an `if ()` or a `[` subscript;
- a string that only starts with a valid value: `strptime()` parses the prefix, so a successful parse stood in for "is a date".

The reader's own refusals hide most of these edges, because they run first. What is left is code that either runs before a refusal or does not go through one. That means the comparison script, which reads a second source (the first-user repo's parquet), and the test helper.

## Where it reaches, and whether each place holds

### R/pk_records_fdis.R

All of these hold.

- **`data.frame()` builders (163, 175, 179, 286, 289, 291, 293-294, 308).** Holds.
  - Every column is built from `p`, `pc` or `empty`, or with `rep()`.
  - `units` (289) is built only after `if (!length(fish) || !length(taxa)) return(none)`.
  - The final frame (308) is built only after `if (!nrow(hid)) return(none)`.
  - The zero-row `cbind()` at 187 is covered by the test "files with no catch, or no passes, still read".
- **`ifelse()` (165, 167, 180).** Holds. None of the tests can be NA: `point` is built from flags and `!is.na()`, and `pass_status` is refused when NA (247 uses `%in%`). Each result is cast with `as.character()` or `as.integer()`.
- **`==` / `!=` on `pass_status` and `status` (178, 180, 285, 299, 306).** Holds.
  - `pass_status` cannot be NA once `fdis_refuse()` has run.
  - knowledge's `status` comes from nested `ifelse()` on `present` and `catch_status`. The reader passes `catch_status = "fish"`, so `status` is never NA. A `status == "blocked"` that is NA could otherwise insert an all-NA row at 306.
- **Logical subscripts.** Holds.
  - `day[sv$flag_junk_date]` (160): no flag can be NA after `fdis_typed()` (`toupper() %in%`).
  - `sv` (157): a site visit missing from `sites` is refused as `lost`.
- **`fdis_refuse()`'s `add(n, ...)`.** Holds. Every `n` is a `sum()`, `length()`, `anyDuplicated()` or `anyNA()` of logicals built with `%in%`, `is.na()` or `grepl()`, so `if (n > 0)` cannot see NA.
  - The refusals all run even when an earlier one fails. So a missing `pass_index` also makes 261's `!=` NA, and the numbering refusal adds "for example NA" beside the correct "no `pass_index`" line. This is loud and correct.
- **`match()` (157, 174, 252, 308).** Holds. An NA key on the left is refused before it is used:
  - `stray`: `setdiff()` keeps NA;
  - `anyNA(p$site_visit)`;
  - 308 matches `p$KEY[fish]` by construction.
- **The date shape (253-254).** Holds. R's TRE `$` does not match before a trailing newline, a trailing space, or non-ASCII digits: `grepl()` returns FALSE for `"2010-08-01\n"`, `"2010-08-01 "` and `"٢٠١٠-08-01"`, checked on this machine. The `as.POSIXct(format =)` at 159 runs only after the refusal.
- **`fdis_number()` on NA.** Holds. `"NA"` is pasted only where `point` is FALSE, and `ifelse()` then takes `site_visit`.
- **The `order(..., method = "radix")` calls (185, 259).** Hold. The first key is an integer row index (185) or an ASCII `site_visit` (259), so radix's check on an unmarked-encoding string does not fire.

### data-raw/records_fdis_compare.R

- **40, 83-84, 128 (`differ()`), 135, 141-142, 159-166 (round 2's fix), 170, 174-179 (round 2's fix), 182, 205, 213, 220.** Hold.
  - 213: knowledge's `status` cannot be NA, because `catch_status` is built with `ifelse(... %in% ...)`.
- **117-123.** Holds, with one note. `placed` is NA for a visit that `sites` holds with no `watershed_group_code`; the logged run has one, `38570_3_1`. `!placed %in% group` counts it under the cause "knowledge's newer placement puts outside ELKR". It is not stated as a group outside, but it is outside the cut, and the log prints it with `group_now <NA>`. No failure.
- **137, `ifelse(b$flag_junk_date, NA, b$date)`.** Holds on the logged input.
  - An NA flag gives an NA date, which `differ()` counts as a difference. That is loud.
  - The line depends on `b$date` being character: `ifelse()` would strip a `Date` class to day numbers, and every date would differ. The log's `date 0 of 2930 differ` shows it is character in the first-user repo's parquet.
- **171 and 203, `pcat[pcat$caught, ]`.** Hold under the accepted rule that the script fails loudly. An NA in `caught` inserts an all-NA row. At 171 it becomes an "only in the first-user repo" row with NA `KEY`, which is not in `only_peeking`, so the script stops with the row printed.
- **226, `x$method_number == 1`.** Does not hold. This is the finding below.
- **229, `h[, 1:3]`.** Holds on the logged input: 381 visits have a third method-1 pass. It would fail with "undefined columns" only if the group had none.

### tests/testthat/helper-fdis.R and test-pk_records_fdis.R

- **`fdis_from_catches()` (114-118).** Does not hold, but cannot be reached. It is round 1's exact shape: `species_code = taxon`, `n_measured = 0L` and the other scalars sit beside `key[hit]`, so a matrix with no catch at all stops inside `data.frame()`. It is called once, with `set.seed(26); pk_sim_removal(12, 3, n_fish = 6, p = 0.5)`, which has catches. No failure today. Not a finding: it is test scaffolding that no input the suite gives can reach.
- **`pass_rows()`.** Holds: `x$KEY == key` has no NA `KEY`, and the `ifelse(is.na(...))` test cannot be NA.
- **The test bodies.** Hold. They build vectors of fixed length and use no comparison that can be NA.

### data-raw/recovery_mutate.R (the new rows)

Text substitutions only, so the mechanism does not apply. Each `old` string occurs in the source as written. `fdis-sentinel-zero`'s `ifelse(is.na(...))` test cannot be NA.

## Findings

- **[severity: fragile]** data-raw/records_fdis_compare.R:226. `multi <- x[x$visit %in% ... & x$method_number == 1, ]` uses `==` on a column the reader lets be NA.
  - **Why NA is valid input.** `fdis_typed()` accepts NA for `method_number`, and the numbering refusal sorts NA last, as knowledge's `knw_fdis_passes()` does. So a file with a missing method number is input the reader accepts.
  - **What happens.** For such a pass in a visit with a third pass, `TRUE & NA` is NA. `x[NA, ]` then inserts a row with every column NA; this was checked on a three-row frame. `pk_history_build()` then stops in `pk_records_check()`, on a missing `survey`, `site` and so on. That message names no pass and no difference, which is the same failure round 2 fixed at lines 163 and 175.
  - **Reach.** Not reached on the logged inputs: `method_number` has 0 NA in the province file whose sha256 starts `925c7156…`, the same file as the log, measured this round. The script is pinned to that file set, so this costs nothing today. It matters only if the script is re-run on a later knowledge export.
  - **Fix.** `x$method_number %in% 1`.
  - **Rule:** none

No other issues in R/pk_records_fdis.R, R/records-columns.R, R/recovery.R, the tests, the helper or the new mutation rows.

## Triage (session, 2026-11-25)

Real, not inside a previous fix: line 226 now `%in% 1`. The mechanism the round named (a
vectorised step written as if each element has one known value: zero length, NA, a parse that
succeeds on a prefix) was then enumerated by the session over every `==` and `!=` in
`R/pk_records_fdis.R` and `data-raw/records_fdis_compare.R` (16 sites, headers excluded): each
operand is refused NA upstream, guarded by `is.na()`, or built from a non-NA test, except
`d$status` at the reader's two `knw_fdis_species()` subscripts, which knowledge documents as
four values and never NA; those two become `%in%` regardless. The helper's
`fdis_from_catches()` gets `rep()` for its scalars beside `key[hit]`. Both edits wait for the
running suite.
