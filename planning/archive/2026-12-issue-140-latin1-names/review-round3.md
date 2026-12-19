# Code-check review, round 3 (#140)

## Checklist read
No full-text checklist file was opened (code-check-python.md, -r.md, -shell.md, -spatial.md, code-check.md: 0 of 5 read by heading). The review rests on the diff, the code and the measurements below. The index headings it leaned on, from the index only: code-check-r.md "`paste()` with a zero-length argument returns length ONE, not zero", "`sort()` and `order()` collate by `LC_COLLATE`...", "`match()` treats NA as a matchable VALUE...", "`tryCatch()` nests its handlers..."; code-check.md "Zero-length, empty, and unset are three different things" and "Restore the bug and prove the guard fires".

## Mechanism behind the round-2 defect
A branch taken only in a session one locale reaches (`native_latin1`, true only in a Latin-1 session) that applies a replacement
function through `[<-` (`Encoding(k)[idx] <- "latin1"`). `Encoding<-` is vectorised over `value` and errors on a zero-length
value; `Encoding(k)[idx] <- v` hands it the whole `Encoding(k)` vector, which is zero-length only when `k` itself is. The
default locales (C, UTF-8) never take the branch, so the suite was green. The guard `any(beyond)` is TRUE only when `k` has length
at least 1, so it covers it (and an all-FALSE index on a non-empty `k` passes a full-length value, which is fine).

## Every place the mechanism reaches (in the diff and in R/)
- `Encoding<-` / `enc2utf8()` in R/: pk_history_times.R:296 (guarded by `any(beyond)`), :298 (`any(l)`), :300 (`any(u)`);
  records-columns.R:73 `records_text()` (`any(l)`; `v[l] <- enc2utf8(v[l])` has equal lengths); records-wi.R:350 (`enc2utf8(as.character(v))`, a
  whole-vector call, no index, not changed by this branch). No unguarded `Encoding<-` remains.
- `[<-` with a possibly zero-length index or value: only the lines above; `number[ascii] <- ...` in `history_order()` (empty `ascii`
  index with a zero-length value is legal), `out$effort[cut_here] <- ...` unchanged.
- `vapply(..., character(1))` in `records_unit_label()`: needs `records_text(x[[col]][row])` of length 1, so `row` must be length 1. Every caller
  runs only after a count of at least 1 (`length(keys)`, `n > 0`, `m > 0`, `length(mixed)`, `length(two)`), so `row` is never `integer(0)`.
- `paste()` of a zero-length column: `records_key()` pastes integer codes of columns of length 0 and returns `character(0)`, so
  `match()` gives `integer(0)`; `paste(match(..), match(..), out$day)` in `pk_effort_tally()`, `pk_history_times()`, `history_short()` likewise.
- `tapply` over a zero-length `unit`: `as.integer(names(which(...)))` of `NULL` is `integer(0)`, same as before.

## Measurements
- Each touched test file, in `LC_ALL=C`, `en_US.UTF-8` and `en_US.ISO8859-1` (NOT_CRAN=true, test_file): pk_history_times (97 passes), pk_effort_tally (101),
  pk_history_build (212), pk_history_units (107), pk_records_check (183), pk_events_group (44): 0 failed, 0 errors, 0 skipped in all 18 runs.
- Zero-row table through pk_records_check, pk_effort_tally (visit, week, day; month/year refuse as on main), pk_history_build
  (visit, "replicate", 7 days, replicate = TRUE, count = TRUE), pk_history_units (by, cuts), pk_history_times, `history_order(character(0))`, in all three
  locales, branch against `origin/main` in a scratch worktree: output byte-identical (the only differences were the new functions and
  argument absent on main). `text_order(character(0), TRUE)`, `text_order(NA_character_, TRUE)` and `text_order(c(NA, "a"), TRUE)` return `integer(0)`, `1`, `2 1`.
- A name in two spellings (Latin-1 declared, UTF-8, mixed in either order, unknown-encoding bytes in the Latin-1 session) in each of site, visit, replicate, survey, taxon;
  two table shapes (one row a unit; two spellings in one unit); every step above plus pk_events_group and `min_share`, `by = "site"`:
  result equal to the all-UTF-8 table's, as UTF-8 bytes, in all three locales. The same harness on `origin/main` shows 82 differences in C
  (and none in the UTF-8 session), so it can fail. pk_records_check's three duplicate/mixed-replicate messages with mixed spellings fire in all locales (on main the mixed-replicate one does not in C).
- Mutation table: all 823 rows' edit anchors found exactly once, and each planted file parses (the script's own pre-check, run read-only here).

## Clean
No issues found.
