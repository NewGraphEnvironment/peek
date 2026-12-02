# Code-check round 3 (#55, branch 71-backlog-move-6-estimator-inputs-from-rec, HEAD 3c1f36f)

## Checklist read

- code-check-python.md: in full (none applies; the diff has no Python).
- code-check.md: the prose of every H3 under `## Mechanisms` (14), table rows and evidence skipped; none of the 23 headings under "Rules that stand alone", Security, or Spreadsheets and PDFs read in full (their index lines name nothing this diff uses).
- code-check-r.md: read in full: "Tests that silently do not run"; "`sort()` and `order()` collate by `LC_COLLATE`, so a canonical form is locale-dependent"; "`match()` treats NA as a matchable VALUE, so two unknowns join to each other"; "`ifelse()` with an all-NA test returns a logical vector, whatever `yes` and `no` are"; "Numeric routines that err at their edge, and `round()`"; "`tolerance` in testthat is RELATIVE, so it pins a published figure far more loosely than it looks"; "Under `R CMD check`, tests run from a temp dir against the INSTALLED package"; "A `pkg::` call in a test passes `devtools::test()` and fails `R CMD check` if `pkg` is undeclared"; "Cross-function consistency for label/string normalization"; "`paste()` with a zero-length argument returns length ONE, not zero"; "`data.frame()` recycles a scalar against a zero-length column"; "as.POSIXct on a Date pins UTC midnight; on a character it uses the machine zone". 12 read; the rest (about 150) not read, as their index lines name no tool or shape this diff uses.
- code-check-spatial.md: none read in full (the diff uses no sf, terra, GDAL or bcdata; the only geometry is latitude and longitude as numbers, and "`atan2(0, 0)` is 0" does not apply: `circular_mean()` of a non-empty set of anchors near sunrise or sunset is never at the origin).
- code-check-shell.md: none read (no shell in the diff).

## Mechanism

Both earlier rounds came from one assumption: the writer's picture of the method (what average anchoring means, what a site code is) stood in for the code path a real input takes. The picture and the code agree on the inputs the fixtures carry: character site codes, ASCII text, no `event` column, a noon-only sun about as good as two passes, a detection in daylight. They part only on an input no fixture carries, so the prose and the conversions read correct and the tests pass. Round 1 (the prose said noon only) and round 2b (the prose said the previous evening's sunset) were prose written from the method's idea. Round 2a was a key conversion written from the idea of a site code, which `as.character(1e5)` does not keep.

Where it reaches in this diff, each checked:

Sentences about what the code does:
- Roxygen, description ("0 at midnight and up to but not including `2 * pi`"): holds. A 2e6-draw fuzz of `anchor_average()` gave max 6.2831846, never `>= 2 * pi`. The mean-solar path is `(local %% 86400) / 86400 * 2 * pi`, which also stays below `2 * pi`.
- Roxygen, "Which time of day", anchoring sentence, own day's anchors (round-2 fix): holds, and matches activity 1.3.4's `transtime()` line for line (read).
- Roxygen, "The means are taken over every timed detection in the survey" (line 16), and `@param sites` "since every detection sets the means" (line 44): **does not hold with an `event` column.** Finding 2.
- Roxygen, the mean-solar date, the 90.833 horizon, `"mean_solar"` as 4 minutes a degree: hold (lines 159, 165, 219 of the function).
- Roxygen, "What is left out" (counted of the taxa asked for): holds (`untimed %in% wanted`, `polar %in% wanted`).
- Roxygen, "Events" (one time an event of a taxon at a site, the earliest; `NA` its own event): holds. `pk_events_group()` numbers events across the whole table by survey, site and taxon, so grouping by taxon, site and event agrees with it.
- Roxygen `@return` (text order, `numeric(0)`, order of the instants): holds.
- Roxygen example's WI recipe: holds (`attr(, "deployments")` has `site`, `latitude` and `longitude`, `R/pk_records_wi.R:169`).
- `sun_times()` comment (two passes): holds.
- research/records.md, new section: the own-day anchors hold. "after the event step" holds (it is the correct form of finding 2). "ours is suntools' to 0.003 minutes" holds: re-run against suntools::sunriset, max 0.0026 min. "its `transtime()` given our anchors and means is held to ours exactly" holds: `transtime()` computes the same `cmean` means when `mnanchor` is NULL, and the test passes at 1e-12.
- NEWS.md: holds (a polar day has no sunrise either, so "no sunrise" covers both kinds of day).
- vignettes/overlap.Rmd: holds.
- CLAUDE.md, `records-columns.R` and `recovery.R` comments ("outside every model's digest"): hold. `R/records-columns.R` is in `recovery_sources_none`. `R/recovery.R`'s edit is a comment, and the digest deparses with `keep.source = FALSE`.
- research/references.csv: the four new rows' anchors are each on exactly one line, and the cited line numbers (56 to 58, 60 to 62) match the file. research/references.md counts (118, 138, 150, 140 + 10, 25 of 28): re-derived from the removed and added rows, all hold. `tests/testthat/test-references.R` passes (295) in a copy.

Places the code converts or compares a caller's value against the table's:
- Site keys, `times_positions()` (round-2 fix, `format(..., scientific = FALSE, trim = TRUE, digits = 15)`): correct for integer-valued codes. Its edges fail loudly, never silently: non-integer codes get common decimals (`format(c(1, 2.5))` gives "1.0"), and a caller who turned `x$site` into text with `as.character()` holds "1e+05" against "100000". Each stops with "no row in `sites`: <code>". No finding.
- Site and taxon text, the radix sorts (lines 123, 126; 178, 187, 193 on error paths): **error on non-ASCII text that read.csv marks `unknown`.** Finding 1.
- `taxon` against `x$taxon`: exact character match, and `chk_character` refuses a factor. Holds.
- Times: `pk_records_check()` holds `time` to POSIXct in UTC, and `as.numeric()` is zone-free. Holds; the time-zone test is planted by `times-session-date`.
- Events: `ifelse(is.na(event), "rowN", event)` coerces a numeric or factor event injectively, so groups stay distinct. Holds.
- Latitude and longitude: checked for numeric, `NA`, range and one position a site. Holds.

## Findings

- **[severity: bug]** R/pk_history_times.R:126 (and :123): `order(group, ..., method = "radix")` and `sort(unique(d$taxon), method = "radix")` abort with "Character encoding must be UTF-8, Latin-1 or bytes" when the first detection's site or taxon holds a non-ASCII character marked `unknown`. That is what `utils::read.csv()` returns in a UTF-8 locale (measured, R 4.5.2: `Encoding()` is "unknown"). Reproduced in a copy at HEAD: a table whose site is a read.csv "Rivière", or whose taxon is a read.csv "élan", makes `pk_history_times()` stop at line 126. `pk_events_group()` on the same table runs, because its first radix key is `survey`, and radix checks only the first key's first element. `group` is `paste(taxon, site, ...)`, and paste keeps the `unknown` mark. The package already knows this trap and converts in the WI reader (`R/records-wi.R:347-350`, "a data frame from read.csv() carries text of unknown encoding, which a radix sort of the place names refuses"). The FDIS reader reads with `read.csv(colClasses = "character")` and no `encoding =`, and a caller's own table is documented input, so an accented site or taxon name stops the function on valid records.
  - **Rule:** code-check-r.md "`sort()` and `order()` collate by `LC_COLLATE`, so a canonical form is locale-dependent"

- **[severity: bug]** R/pk_history_times.R:16 and :44: the roxygen says "The means are taken over every timed detection in the survey, of every taxon", and `@param sites` says "since every detection sets the means". With an `event` column the means are taken over one detection per event: the earliest timed row of each, after the event step (lines 126-133). Measured in a copy: with a deer detection and two bear detections five minutes apart (55 N, 0 E), the deer's anchored time is 3.111905 without an `event` column. With `event = c(1, 2, 2)` it is 3.121465, because the second bear row no longer sets the means. research/records.md states it correctly ("after the event step and before a taxon is chosen"), so the two descriptions disagree, and the published help page is the one that is wrong. Same mechanism as round 1 and round 2b.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

Round-2 fixes reviewed: (a) the site-code `format()` is correct for the integer codes it was written for, and its edges fail loudly (above). Mutation row `times-site-scientific` is two strings and its target is on one line. (b) The research text on own-day anchors matches the code and activity's `transtime()`. Neither fix has a defect.

`tests/testthat/test-pk_history_times.R` passes 70 of 70 in a copy (`NOT_CRAN=true`). The planted `times-sites-columns` row turns its test red (an error, since the unguarded `data.frame()` call raises a message the `"latitude"` pattern does not match). Public-repo scan of the added lines: no host, home path or private repo.

index, diff and changed files read from file
