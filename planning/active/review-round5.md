# Code-check round 5 (#55, branch 71-backlog-move-6-estimator-inputs-from-rec, HEAD 7aa6f36)

## Checklist read

- code-check-python.md: in full.
- code-check-r.md: by heading. Read 10: "`match()` treats NA as a matchable VALUE", "`sort()` and `order()` collate by `LC_COLLATE`", "`paste()` with a zero-length argument returns length ONE", "`ifelse()` with an all-NA test returns a logical vector", "`identical(-0, 0)` is TRUE in R", "`tolerance` in testthat is RELATIVE", "`expect_false(identical(x, y))` cannot fail", "A `skip_if_not()` skips only its own `test_that()` block", "Under `R CMD check`, tests run from a temp dir against the INSTALLED package", "A library call that dispatches on a global option is not a pure function". 126 not read.
- code-check-shell.md: no heading names a tool the diff uses; 76 not read.
- code-check-spatial.md: no heading names a tool the diff uses; 99 not read.
- code-check.md: the prose of all 14 H3s under `## Mechanisms` (table rows and evidence skipped); the 25 other headings not read.

index, diff and changed files read from file

## Enumeration

Probes ran in a detached worktree of HEAD under the scratchpad (since removed); the checkout was not touched.

### (A) Every call on a caller's value, R/pk_history_times.R (from `getParseData()`)

Caller types tried: `event` as integer, double (non-whole, NaN, 1e5), character, factor, logical all-NA, Date, POSIXct, list column; `x` and `sites` as tibbles; `sites$site` as double, integer, factor, character, Date; `sites$latitude` as character, factor, logical, Date, integer, all-NA; text in UTF-8, latin1 and unknown encodings, under a UTF-8 and a C `LC_CTYPE`; options `OutDec = ","`, `scipen = -9`, `digits = 1`.

| line | call | what reaches it | verdict |
|---|---|---|---|
| 103-108 | `chk_string`, `chk_subset`, `chk_character`, `chk_not_any_na`, `chk_unique` on `time`, `taxon` | any | refuses a non-string, a factor, NA, repeats: loud |
| 110 | `chk_data(sites)` | non-data-frame | loud |
| 111 | `pk_records_check(x)` | `x` | own columns typed from here on (accepted) |
| 112-113 | `length(unique(x$survey))` | text | loud for more than one survey |
| 115 | `setdiff(taxon, x$taxon)` | text, any marks | `match()` rules: a mark mismatch (unknown in C vs UTF-8) gives a warning naming the taxon, so loud (accepted edge) |
| 126 | `x$detected %in% 1L` | 0/1/NA | correct |
| 127 | `text_sorted(unique(d$taxon))` | ASCII, UTF-8, latin1, unknown, both locales | measured: no abort; names come back byte-identical to the input; order is byte order |
| 128 | `d$event` | every type above | measured: grouping correct for all ten types; tibble too |
| 129 | `match(event, unique(event))` | as 128 | integer ids; NaN and NA are both `is.na()` and get their own ids at 130 |
| 130 | `event_id[is.na(event)] <- -seq_len(...)` | logical all-NA, factor NA, NaN | each its own event (measured: 4 of 4 for all-NA) |
| 131 | `paste(d$taxon, d$site, sep = "\002")` | text, any marks | output per row is deterministic for the same bytes and marks, so ids are consistent; only identical text with differing marks can split (accepted edge) |
| 132-133 | `paste(<int>, <int>)`, `match` | integers only | injective; no text, no scientific notation |
| 134 | `order(group, as.numeric(d$time), method = "radix")` | integer, double | no text sorted |
| 136-138 | `duplicated`, `is.na`, subsetting | | correct |
| 140, 183-185 | `format(sites$site, scientific = FALSE, trim = TRUE, digits = 15)` / `as.character()` | double, integer, factor, Date, character | measured: 1e5, 100000L, factor and text all match "100000"; `OutDec`, `scipen`, `digits` move nothing for a whole number; a decimal in the column pads the others ("1.0") and stops with "no row in `sites`" (accepted edge, loud) |
| 186 | `text_sorted(setdiff(needed, s$site))` | text | message only; loud |
| 191 | `unique(s[s$site %in% needed, ])` | doubles compared exactly | a near-duplicate position stops with "2 positions": loud |
| 193-195 | `number()` | character, factor, logical, Date, integer, all-NA | non-numbers refused; an all-NA column passes to 197 and is refused there (measured) |
| 197, 203 | `is.na`, `abs(...) > 90` | NA, NaN, Inf | refused, loud |
| 208-211 | `duplicated`, `==` | text | loud |
| 141 | `match(d$site, pos$site)` | same predicate as the `missing` check (186, `match()`), so never NA | correct |
| 143-147 | `as.numeric(time) + longitude * 240`, `%%`, `floor`, `as.Date` | POSIXct, integer or double longitude | session TZ cannot reach it (test, and mutation `times-session-date`) |
| 228-264 | `sun_position`, `sun_times` | validated numbers | `cos_ha` is never NA after position checks; the `ifelse()` at 234-236 cannot meet an all-NA test |
| 270-279 | `anchor_average` | finite times, non-polar anchors | `share` is 0/0 only where sunrise equals sunset exactly (measure-zero threshold) |
| 155-163 | `%in% wanted`, `sum`, `warning` | | counts match the set returned |
| 168-169 | `d$taxon == tx`, `order(inst, method = "radix")` | text, double | `==` and `unique()` use the same translation, so a name picks up the rows it collapsed |
| 286-289 | `text_order`: `grepl("[^\001-\177]", useBytes = TRUE)`, `Encoding<- "bytes"`, radix `order` | text of any mark, NA | every non-ASCII string is bytes and the rest ASCII, so the radix check cannot abort; originals are indexed |

Nothing on this list fails silently. The paths that differ from the writer's picture (decimal site codes, marks that differ between `x` and `sites` or `taxon`) each stop or warn, and are the accepted edges.

### (B) Copied facts, re-derived

| fact | where | re-derived | verdict |
|---|---|---|---|
| 0.003 min, ours vs suntools | test comment; research/records.md (at 49°) | 0.0026 sunrise / 0.0014 sunset on the four test points; at most 0.0029 at 49° over a weekly grid in 2024 (0.008 at 64°, which no sentence claims) | holds |
| test literal reference values | test | suntools 1.1.0 `sunriset()` gives the eight values to 0.001 | holds |
| 0.52 min, one pass at the equinox, 49° | test comment; "half a minute" in code comment and records.md | 0.525 vs suntools, 0.528 vs ours | holds |
| 9.6 min, activity vs ours | test comment | 9.566 | holds |
| "poleward of about 66°" | records.md | polar day from 65.73°N on 21 June, polar night from 67.40° on 21 December | holds |
| 48 s for 0.2° | test | 0.2 × 240 | holds |
| hand-worked hours (12:00, 01:00, 19:00 on 4 June) | tests | by arithmetic | hold |
| lines 58-60 and 62-64 | references.csv notes | the two @references entries are on exactly those lines | holds |
| 118 places, 138 rows, 150 rows, 140 + 10 | references.md | references.csv has 150 rows (110 supports, 30 names the work, 10 in part); 12 are research/references.md's, 20 are `.bib` | holds |
| 25 of 28 works with a PDF; four rows of #55 | references.md | references_sources.csv: 28 works, 25 with an attachment; 4 rows for R/pk_history_times.R | holds |
| NEWS's three rows removed | references.csv | NEWS.md names no work now | holds |
| quotes from the two abstracts (p. 179, p. 2057); the 20° / under a month below 40° conclusion | references.csv, records.md | read against Crossref's abstracts | hold |
| activity's fixed obliquity of 23.45° and two-term equation of time | records.md | `activity:::get_suntimes()` 1.3.4 source | holds |
| records_steps outside every digest; mutate header's row order | CLAUDE.md, R/recovery.R, mutate header | test-recovery-bundle passes at HEAD; WI rows come before the times rows | holds |

### (C) The round-4 fixes and the mutation rows

- `text_order()` / `text_sorted()`: correct in both locales for all three marks (table above); `if (any(u))` guards the zero-length case.
- Event ids: all ten event types group correctly; an NA event cannot meet "row1" (test "a detection with no event is its own" would catch the round-3 form).
- C-locale test: `times-taxa-enc2utf8` turns it red, which shows the C locale took effect; locale and TZ are back as they were after the file.
- Planted each of the 28 `times-*` rows and `records-steps-missing` in a copy (each edit matched once): 28 of 29 noticed by their named tests, including all four rows named in the brief. **`times-unordered` is noticed by none** (finding 1).

## Findings

- **[severity: bug]** tests/testthat/test-pk_history_times.R:29-42 (with R/pk_history_times.R:132-134 and data-raw/recovery_mutate.R, row `times-unordered`): no test can catch a taxon's times not being put in time order any more, so the mutation table will report the row as unnoticed and exit 1. Planted at HEAD, `unname(clock[mine][order(inst[mine], method = "radix")])` → `unname(clock[mine])` leaves all 20 tests green. The round-4 fix caused it. Round 3 ordered `d` by text keys, so in the "mean solar time ... worked by hand" test the east row (01:00) sorted ahead of the west row, and that test failed under the mutation (re-run here on f6dfa1b's code and test file with the row planted: 1 failure, that test). Round 4 numbers groups by first appearance (`group <- match(key, unique(key))`), so `d` keeps the input order. That fixture is already in time order (west's 20:00 UTC before east's 23:00), so its comment "in the order of the instants" no longer checks anything. The defect is still real: with the same two rows given east first, HEAD returns 12, 1 hours and the mutated code returns 1, 12. Without the order the @return promise "in the order of the instants" would not hold for unsorted input, and no test would notice. A fixture with rows out of time order (east first) restores the check.
  - **Rule:** code-check.md "Restore the bug and prove the guard fires" (de-vacuuming one assertion moves other variants' counts, so re-measure the whole table against the final tree); code-check.md "A fixture that cannot reach the failure mode" (the order in which the real consumer supplies its inputs)
