# Code review, round 4 (branch, at 2fd7462)

## Checklist read

- `code-check.md`: "A guard's scope, escape hatches, and remedies" (in full), "One fact derived twice" (in full),
  "A proxy is not the property" (prose, not its table) and "Documentation Staleness". The other headings of the
  index, 371 of its 375 lines that start with `#` (file and group titles among them), were seen as headings only.
- The round 4 folder held neither `code-check.md` nor `index`, only `code-check-python.md`, `changed`, `diff` and
  `since_round3`. The sections and headings above were read from round 3's copies.
- Index, diff and changed files read from file. The diff since round 3 was read whole; the branch diff was not
  read whole: the changed passages were read in the files themselves.

## Findings

- **[severity: bug]** R/pk_history_build.R:46 — "`"site"` counts from each site's own first `start`, to the second,
  so a site out without a break has one short visit at most, its last" is false for a site whose cameras kept
  different clocks. Periods are cut on each camera's own clock, so where one camera takes over from another set an
  hour ahead of it, at the same instant, the clocks jump an hour and the visit that holds the swap is an hour short.
  - Reproduced through the reader: the example bundle in a temporary copy, site P01's first camera at offset -7 down
    on 14 April at 10:00 on its clock, its second at -6 out at 11:00 on its own, both 17:00 UTC.
    `pk_history_days(z, 7, from = "site")` gives thirteen weeks, all 7 but the seventh, 6.958345; the last is full.
    `min_share = 1` leaves that seventh week, which has a detection, out of the history.
  - By hand (1 to 29 March, -7 then -6, swapped at one instant): `7 6.958345 7 7 0.041678`, two short visits. With
    the column dropped, so in UTC, the same table gives `7 7 7 7`.
  - Random sites unbroken in UTC, 1 to 3 cameras, visits of 1, 7 and 10 days: on one clock 0 of 600 had a short
    visit that was not the last; on a mix of -7 and -6, 80 of 600 did.
  - It is a use the package takes: `pk_records_wi()` has one offset for each deployment, its help speaks of cameras
    not changed for daylight saving, and the mutation row `from-site-first-instant` is about a site on two clocks.
    The size is the difference between the clocks, usually an hour, so it matters most at `min_share = 1`.
  - Four copies: R/pk_history_build.R:66 ("For a site out without a break, `from = "site"` leaves one short visit at
    most"), NEWS.md:12, vignettes/wildlife-insights.Rmd:237, and man/pk_history_build.Rd:109 and :131 for the two in
    the help.
  - True with the clock in the condition: a site out without a break, its cameras on one clock.
  - **Inside an earlier fix?** Partly. The claim is older than the reviews (NEWS and the help had it before round 1).
    Round 1's fix wrote it into the article and "Short visits", and round 3's rewrote this sentence and kept it. No
    round's fix made it false, and round 3's check of 300 unbroken sites does not say it varied the clocks.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

The six fixes of commit 2fd7462 correct what round 3 found, and none broke anything. No defect in the code.

## Enumeration

Runs: the package loaded from the repository, which only read it (`git status` was clean after). The help and the two
test files were run in an exported copy. Scripts and output are beside this file: `run.R`, `run.txt`, `exact.R`, `wi2.R`.

| # | sentence | verdict | evidence |
|---|---|---|---|
| 1 | help, "Whose days": "In a table with no such column a day is a UTC day" | holds | 300 random units at -12, -6, -3.5, 5.75 and 14, column dropped: history columns and tally dates equal the UTC dates, 0 mismatches |
| 2 | same: "so dropping a column of offsets gives UTC days" | holds | at -6, a 20:00 detection moves from 4 to 5 June, the tally gains 6 June, and a cut moves from 06:00 to 00:00 UTC. The example: 13 weeks, 14 dropped. All `NA`: nothing changes, and such a column holds no offsets. Mixed: the rows with an offset go to UTC days, the `NA` rows stay on their camera's clock, whose place in UTC the table does not know. Read as said of the rows that have offsets |
| 3 | help, "Where periods begin": "counts from each site's own first `start`, to the second" | holds | a detection at 15:59:59 is in period 1 and at 16:00:00 in period 2, start 16:00:00 |
| 4 | same: "a site out without a break has one short visit at most, its last" | **false** on two clocks | the finding. On one clock it holds: one camera `7 7 2.00001`; swapped and overlapping, the same; whole weeks `7 7 7`, no short one; one instant, one short visit, its only one; 600 random sites. Gaps, which it does not cover: shorter than a period `5.00001 7 7 7 5.00001`, longer `7 NA NA NA 7 4.00001` |
| 5 | same: columns "1", "2", the first period, the second, not a date | holds | printed names |
| 6 | same: column 2 is each site's own second period, which began `visit` days after its first `start` | holds | row 3's edge |
| 7 | same: "as wide as the longest site, gaps between its units included" | holds | a site out 1 to 5 April and 1 to 5 June beside one out 19 days: 10 columns |
| 8 | same: several years are better made one unit a year | holds | follows from 7 |
| 9 | help, "Short visits": "For a site out without a break ... one short visit at most" | **false** on two clocks | copy of 4 |
| 10 | help, `"survey"`: "a short visit in any period it had a camera out for only part of" | holds | the code; round 3's grid |
| 11 | help, "Whose days": `NA` times "are cut as they are written" | holds | the `NA` run, kept and dropped identical |
| 12 | R/pk_history_build.R:393, seconds whole on the clock "where an offset in parts of an hour leaves the UTC time's not" | holds | a condition, not a claim about every part of an hour: a seventh does it, a third does not |
| 13 | man/pk_history_build.Rd against the roxygen | holds | `document()` in the copy changed no file in man/ and not NAMESPACE |
| 14 | R/pk_history_days.R:48, "none of these had a break, so only a last week is short" | holds | the example's units checked for breaks: none, and one clock |
| 15 | R/pk_effort_tally.R, days begin at midnight on the clock, at midnight UTC with no column | holds | runs of 1 and 2 |
| 16 | R/pk_history_units.R, a cut at the cameras' midnight, midnight UTC with no column (help and comment) | holds | the cut in 2 |
| 17 | R/pk_records_wi.R, "the offset changes none of their days" | holds | the example read at -6 and with none: 13 weeks each |
| 18 | R/pk_history_times.R, "A table with no `utc_offset` column is read as UTC" | holds | the code: the stop is only for a table with the column |
| 19 | R/records-columns.R:87, 0 with no column, "whose days are UTC days", and 0 for `NA` | holds | the code; 1 and 11 |
| 20 | NEWS.md, "Drop the column to have UTC days" | holds | said of a table read with an offset |
| 21 | NEWS.md, "A table with no such column is counted as before" | holds | `records_clock()` is 0 there; round 1 compared it with main |
| 22 | NEWS.md, `from`: "one short visit at most, its last" | **false** on two clocks | copy of 4 |
| 23 | NEWS.md under 0.6.0, "count UTC days" | holds | the note of that release; the new entry says what changed |
| 24 | vignettes/peek.Rmd, days in UTC, and on the cameras' clock where the table has its offset | holds | the article's own table has no such column; 1 and 2 |
| 25 | vignettes/wildlife-insights.Rmd, "both reads give this same history" | holds | 17; its own `stopifnot()` |
| 26 | same, "a site can have a short week at each end" | holds | "can" |
| 27 | same, "a site out without a break, as each is here, has one short week at most, its last" | **false** on two clocks | copy of 4; true of the article's seven sites |
| 28 | research/records.md:63, "A table with no such column is taken as UTC, so a table that loses its offsets is counted in UTC days" | holds | 1 and 2; an all-`NA` table has no offsets to lose |
| 29 | research/records.md:312, days are the cameras' days; 13 weeks, where UTC days give 14 | holds | 13 and 14 |
| 30 | research/records.md:349, a short week often at both ends; 582 not whole, one a unit | holds | "often"; the calendar table beside it. Surveys not run again |
| 31 | research/lessons.md, "A defect no row can show red may be guarding nothing", its account | holds | the branch's commit "Return a cut's times to UTC in one expression" took the branch out |
| 32 | same: "adding and taking off one number is exact while a time keeps its power of two (2004 to 2038)" | holds for any offset a clock has | 0 changed of 2.1 million at quarter hours, 4 million at whole minutes, 4 million at whole seconds, 20,000 at the test's offset. Dates right: 2^30 is 10 January 2004, 2^31 is 19 January 2038. Not for literally any number: random fractions changed 69,012 of 4 million by 0.24 microseconds, where the number falls half way between two times a double holds |
| 33 | research/lessons.md, "A sentence true of one camera a site ..." | holds | it reports what the rounds found; it does not name the clock, the condition still missing |
| 34 | test title, test-pk_history_build.R:691, "from its own first start, to the second" | holds | fixture starts at 16:00:00 and 09:30:15, a detection at 15:59:59 and others on the edge; the file passes |
| 35 | comment, test-pk_history_build.R:712, the short visits "are each site's last alone" | holds | of its four sites: `a` third, `b` second, `c` none, `d` its only one |
| 36 | comment, test-pk_history_days.R:49, "an offset with a seventh of an hour leaves a part of one in UTC" | holds | the offset is 35,314.2857 seconds; without the seventh 34,800, whole |
| 37 | comments, test-pk_history_build.R:634 and test-pk_effort_tally.R:231, without the column the days are UTC days | holds | both tables carry -6 |
| 38 | data-raw/history_units_measure.R:6, "`utc_offset` dropped before the units are made, so days and cuts are UTC's" | holds | that calendar is made only when an offset is given |
| 39 | data-raw/recovery_mutate.R, `what` of the rows `clock-*` and `from-site-*` | hold | read against their edits; none states the claim in 4 |

README.md and CLAUDE.md (above its synced conventions) state none of the three facts.

Total: 39 rows, 35 hold, 4 false (rows 4, 9, 22 and 27, one claim). The two test files, in the copy: 489 expectations,
none failed, errored or skipped.
