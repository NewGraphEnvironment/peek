# Code review, round 1 (branch, at 726ca6e)

## Checklist read

- `code-check-python.md`: in full.
- `code-check.md`: the prose of all 14 H3 sections under `## Mechanisms`, table rows skipped, and
  "Do not edit files a long test run is reading", "Documentation Staleness" and "An assertion that
  matches an interpolated value cannot see the claim around it". 22 headings not read.
- `code-check-r.md`, 28 headings, 109 not read: `data-raw/` script and the source tree; duplicate
  chunk label; as.POSIXct on a Date; `sort()` and `LC_COLLATE`; `identical(-0, 0)`; design matrix and
  formula; `chk_whole_number()`; `as.integer("NaN")`; testthat `tolerance`; range total as a
  difference; `c()` dispatch; `ifelse()` with an all-NA test; tests under `R CMD check`; numeric
  routines at their edge; `match()` and NA; Rscript reads as it runs; testthat `error` and `failed`;
  `skip_if_not()`; `expect_gt()` and `info`; base name shadowing; cross-function consistency; `$`
  partial matching; helper between a roxygen block and its function; `nzchar(NA)`; zero-length
  `paste()`; `data.frame()` recycling; `pkg::` in a test; `c(name = x)`.
- `code-check-shell.md`: "`pipefail` fails `cmd | head -N | grep -q` on SIGPIPE". 76 not read: the
  diff has no shell but one usage comment.
- `code-check-spatial.md`: 0 of 103 read: no spatial code in the diff.
- The diff was read from file. The changed code was read in the repository rather than from the
  bundled copy, and the headings from the checklist files themselves rather than the index file.

## Findings

- **[severity: bug]** research/records.md:379 — "Short weeks lower weekly detection and move
  occupancy by at most 1.8 percentage points" is false for one of the two rules the paragraph
  covers. Its next sentence is about both rules, half a week and a full one ("39 at a full one"),
  and at a full week the agouti's occupancy moves 2.2 points. The text this replaced gave both
  figures ("1.8 percentage points at half a week, 2.2 at a full week").
  - Reproduced: `grep -n "0.304\|0.282"` on the `20261215_i79_*_volcan_barva.txt` log prints
    `Dasyprocta punctata 0.0 2951 582 0 0.304 0.377` and
    `Dasyprocta punctata 1.0 1808 550 23 0.282 0.471`: 30.4% against 28.2%.
  - 1.8 is right for weeks out at least half and for log days (mule deer, 78.0% to 79.8%), so
    saying which rule it is for, or giving 2.2 for the full week again, makes it true.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: bug]** vignettes/wildlife-insights.Rmd:237, research/records.md:351 and
  R/pk_history_build.R:66 (with its copy in man/pk_history_build.Rd) — three sentences about
  `from = "site"` drop the condition that makes them true, a site out without a break. The help's
  own section "Where periods begin" and NEWS both state it.
  - The article: "each site's weeks count from its own first `start`, and only its last can be
    short". The research file: "so only a unit's last week is short". Both are false for a site or
    unit with a gap. The article's `stopifnot()` holds the sentence for the example's seven sites
    alone. The season survey the research file describes makes 1,255 units from 1,332 pieces, so
    some of its units have more than one piece and could have a gap.
  - Reproduced with one site, two deployments (1 to 10 April, 1 to 10 May 2024),
    `pk_history_days(x, 7, from = "site")`: `7  2.000012  NA  NA  5  4.000012`. Three visits are
    short, two of them not the last. A three-hour gap at a camera swap does it too:
    `6.875012  7  5.000012`.
  - The help, "`from = "site"` leaves fewer short visits to begin with", has the same gap. With one
    site out 1 to 21 April and another out 4 April and then 8 to 21 April, weeks under 7 days are 1
    with `from = "survey"` and 2 with `from = "site"`.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

## Checked, with nothing to report

- **The cut, against an oracle written apart from it:** 6,000 random cases (3,000 tables on each
  calendar; 1, 3, 7 and 30 days; offsets of -12, -6, -3.5, 5.75, 9.5, 14 and `NA`, mixed in one
  table; half the tables with fractional seconds; units of no length, ends at 23:59:59, detections
  on a unit's end). History cells, days, names and `NA` pattern all agreed, and no visit had 0
  seconds.
- **Period boundaries:** for 200,000 whole-second origins that are not midnights, visits of 1 to
  400 days and up to 500 periods, a time on a boundary, a second before and a second after each
  fell in the right period.
- **Tables with no `utc_offset`:** 3,000 random tables through the merge base and the branch gave
  identical histories (with `min_share` 0 and 0.5, and by visit), tallies by day and week, and cuts.
- **The example bundle:** `pk_history_days()` was the same read at -12, -6, 5.75 and 14 as with no
  offset, on both calendars. `pk_events_group()` keeps the column.
- **Other readers of days:** the remaining uses of 86400, `as.Date()` and `format()` in `R/` are the
  time-of-day step, which works by longitude, and the readers and their checks, which run before
  the move to UTC. None cuts days in UTC where it should not.
- **The mutation table:** 881 rows, no repeated id, and every search string found exactly once in
  its file. The 52 rows I ran in copies (the new ones but `records-steps-days-missing`, and the
  re-pointed ones on the history, share, units, effort and offset range) each turned a named test
  file red.
- **The numbers in research/records.md:** both new tables match the `20261224_i130_*` logs in every
  cell. The 1,139 weeks from midnight are in the planning findings, not in a log, as the text says.
- **The logs' code:** the commit they name differs from HEAD under `R/` only in how a cut's times go
  back to UTC, and the no-offset and oracle runs above were made on HEAD.
- **Help pages:** `devtools::document()` in a copy changed no file.
- **Private text:** no home path, host name, login or address among the lines the diff adds.
