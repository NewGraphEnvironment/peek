# Code review, round 3, an enumeration (branch, at 2fb3b51)

## Checklist read

- `code-check-python.md`: in full.
- `code-check.md`: the prose of all 14 H3 sections under `## Mechanisms`, table rows skipped, and
  "Documentation Staleness", "An assertion that matches an interpolated value cannot see the claim
  around it", "Do not edit files a long test run is reading" and "A pluralisation marker takes the
  quantity of whatever was substituted last". 21 headings not read.
- `code-check-r.md`, 29 headings, evidence blocks skipped, 109 not read: as.POSIXct on a Date;
  as.POSIXct on character; `identical(-0, 0)`; `chk_whole_number()`; testthat `tolerance`;
  `ifelse()` with an all-NA test; `match()` and NA; `data.frame()` recycling; `sort()` and
  `LC_COLLATE`; tests that silently do not run; testthat `error` and `failed`; `skip_if_not()`;
  cross-function consistency; duplicate chunk label; helper between a roxygen block and its
  function; `data-raw/` script and the source tree; tests under `R CMD check`;
  `expect_false(identical())`; `$` partial matching; range total as a difference; `c()` dispatch;
  prose moved into a chunk; design matrix and formula; base name shadowing; `nzchar(NA)`;
  zero-length `paste()`; numeric routines at their edge; `pkg::` in a test; Rscript reads as it runs.
- `code-check-shell.md`: "`pipefail` fails `cmd | head -N | grep -q` on SIGPIPE" and "A
  verification command can be shadowed by a shell function or alias". 75 not read.
- `code-check-spatial.md`: "An offset regex must be anchored to a time, or a date looks like a zone"
  and "A reader that accepts a UTC offset may not be applying it". 101 not read.
- index, diff and changed files read from file. For the index, every heading was read; the changed
  files were read in the repository, not the bundled copy.

## Findings

No defect in the code. Two false claims in the help, each with a copy elsewhere, and one false test
comment. The first two are the mechanism of rounds 1 and 2: a sentence true of the shipped example
published as true of every site or table.

- **[severity: bug]** R/pk_history_build.R, "Where periods begin", the `"site"` paragraph (copy at
  man/pk_history_build.Rd:110) — "Its first visit is then a full one if a unit was out that long" is
  false where the site's first unit came down early and a later one was out that long. A gap inside
  the first period leaves the first visit short.
  - Reproduced: one site, a camera out 1 to 2 April and a second out 4 April to 4 May 2024.
    `pk_history_days(x, 7, from = "site")` gives `5 7 7 7 5`. A unit was out 30 days and the first
    week is short.
  - True if it is about the site and has the condition the rest of the sentence has: the first visit
    is full where the site was out that long without a break. 300 random unbroken sites (1 to 3
    units, swapped or overlapping; visits of 1, 7 and 10 days) had no short visit but the last.
  - The same claim with no condition is the test title at
    tests/testthat/test-pk_history_build.R:691, "counts each row's periods from its own first start,
    so its last alone is short". The case above makes it false; its fixture and assertions are right.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: bug]** R/pk_history_build.R:36 (copy at man/pk_history_build.Rd:97) — "drop the column
  to have UTC days from any table" is false for a table whose `utc_offset` is `NA`, which is what
  `pk_records_wi()` returns when no offset is given. Its times are the cameras' clocks, as the
  sentence before says, so dropping the column changes nothing: the days stay the cameras'.
  - Reproduced on the example bundle, weekly deer history. Read with no offset, column dropped: 13
    weeks, `identical()` to the history with the column kept. Its UTC days (read at -6, column
    dropped) are 14 weeks. The day tally does the same: 596 rows, where UTC days have 602.
  - A reader who follows it gets camera days and believes they are UTC days. True of a table whose
    offsets are numbers. NEWS says it of "a table read with an offset", and holds.
  - A copy with the same gap: research/records.md:64, "taking columns by name, without it, moves the
    days". Where the column is `NA` no day moves; what is lost is the mark `pk_history_times()`
    stops on.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** tests/testthat/test-pk_history_days.R:49 — "an offset in thirds of an hour
  leaves a part of one in UTC" is false: a third of an hour is 1,200 whole seconds. The offset in the
  test is 9 + 2/3 + 1/7 hours, and the seventh (514.29 seconds) is what leaves the part. Someone who
  trimmed the offset to match the comment would empty the test of its case. The assertion is right.
  - Reproduced: `c(1/3, 2/3, 9 + 2/3, 1/7) * 3600` is 1200, 2400, 34800 and 514.285714.
  - **Rule:** code-check.md "Documentation Staleness"

## Enumeration

**How the set was built.** A script took `git diff -U0 origin/main...HEAD`, without `planning/`,
`man/` and the logs' text files, and kept every added line that is roxygen, a comment, prose, a table
row, a `test_that()` title or a `what =` string. It joined each run of lines and split it at sentence
ends. That gives **276 sentences and fragments in 22 files**, all read, each in its file rather than
from the split. Beside them: 4 new refusal messages in `R/`, and 14 passages in unchanged lines that
state a fact the diff changed, found by searching `R/`, `vignettes/`, `research/`, `README.md`,
`_pkgdown.yml`, `CLAUDE.md` and `data-raw/` for UTC, midnight, calendar, week, short visit, days out
and `min_share`. Of the 276: **270 hold, 5 are false** (the findings above), **1 cannot be told**.

**The runs named in the table.**

- **Grid:** six sites (one camera; two swapped part way through a period; two overlapping; two with a
  gap longer than a period; one out three whole weeks; one that began and ended at one instant), at
  offsets of -6, 5.75, `NA` and mixed (-6 and 10), on both calendars, at `min_share` 0, 0.5 and 1. The
  days and the history's `NA`s were held to a count of the seconds each site was out, written apart
  from the code: 144 of 144 agree.
- **Clocks:** the example bundle with its offset, with `NA`, and each with the column dropped.
- **Tests:** the four changed test files, 736 expectations, none failed, errored or skipped, and the
  same with the machine's zone set to Tokyo and to Vancouver.
- **Rows:** the mutation table parsed and compared with its log.

| file | n | sentences | verdict | checked against |
|---|---|---|---|---|
| CLAUDE.md:112 | 2 | the new function, and three files in `records_steps` | hold | `records_steps`; dimnames test |
| NEWS.md, clock | 5 | whose midnight; what changes; drop the column; refusals; no column as before | hold | Clocks; round 1's comparison with main. A cut's place is the same as a read with no offset; its times stay in UTC, as the help says |
| NEWS.md, `from` and days | 6 | "one short visit at most, its last"; columns; default; the new function | hold | Grid; 300 unbroken sites |
| R/pk_effort_tally.R | 4 | days and weeks begin at midnight; two comments | hold | Clocks; Tests in three zones |
| R/pk_history_build.R, "What a visit is" | 3 | where periods are counted from; a detection's period | hold | Grid; Tests |
| same, "Whose days" | 6 | a day's start; last second; shared dates; `NA`; no column; refusals | 5 hold | Clocks; mixed offsets in Grid |
| same | | "drop the column to have UTC days from any table" | **false** | finding 2 |
| same, "Where periods begin", `"survey"` | 3 | one calendar; same dates; "a short visit in any period it had a camera out for only part of" (round 2's fix) | hold | Grid: a swap or overlap inside a week gives 7 days, a gap gives a short one. "It" is the site |
| same, `"site"` | 5 | to the second; column names; the covariate; width; one unit a year | 4 hold | Grid; the example's third weeks |
| same | | "Its first visit is then a full one if a unit was out that long" | **false** | finding 1 |
| same, "Short visits" | 2 | "For a site out without a break ... one short visit at most" (round 1's fix) | hold | 300 unbroken sites; a site out whole weeks has none |
| same, `@param`, `@return`, `@seealso`, example, section heads | 9 | `from`; column names; third week's day | hold | code; example run |
| same, comments | 12 | periods cut in one place; `history_out()` never 0; one division | hold | code; Grid; 60480/86400/7 < 0.1 is TRUE |
| R/pk_history_days.R | 17 | cell contents; never 0; `NA`; days kept where the history is `NA`; both example comments | hold | Grid; both examples run: every last visit of 10 days is 8, and no site of the bundle has a break |
| R/pk_history_units.R | 5 | whose midnight a cut falls at; pieces in UTC | hold | Clocks; Tests |
| R/pk_records_wi.R | 2 | "the offset changes none of their days" | hold | Clocks |
| R/records-columns.R, R/records-wi.R | 8 | the range; what is added; `NA` and `NaN`; blank columns | hold | code; `read.csv()` of a blank column is logical |
| `R/`, refusal messages | 4 (beside the 276) | `from` with labels; not a number; out of range; two offsets | hold | Tests; each raised |
| data-raw/history_units_measure.R | 8 | three calendars; settings; what stops it | hold | code against the three logs |
| data-raw/logs/history_units_measure/README.md | 7 | what each set of logs holds | hold | the logs |
| data-raw/logs/recovery_run/README.md | 3 | 149 rows, 147 and 2; 149 noticed in 1 minute 22 seconds; none of the tests left green is new | hold | Rows: 147 name the five files and all 147 ran, with the two on the range; 14:51:55 to 14:53:17; 102 tests left green, none among the branch's 25 |
| data-raw/recovery_mutate.R | 34 | 32 `what =` strings and 2 comments | hold | each against its edit; every search string of the 147 found once in its file |
| research/lessons.md, one function; `is.numeric(NA)`; one division | 5 | with the header | hold | code; R |
| same, the row that showed nothing | 2 | adding and taking off is exact from 2004 to 2038 | holds | 4 million times at 6 offsets, none changed |
| same | | "went unnoticed at every offset tried" | **cannot tell** | no log or planning note records those tries |
| same, a sentence true of one camera a site (new) | 2 | what two rounds found and where | hold | review-round1.md, review-round2.md |
| research/records.md, columns | 4 | what `utc_offset` decides | 3 hold | code |
| same, :64 | | "taking columns by name, without it, moves the days" | **false** | finding 2 |
| same, "The cameras' clock" | 11 | moved twice; marked; the check; days are the cameras'; 13 and 14 weeks | hold | Clocks; the example's log |
| same, units and short visits | 9 | sources; offsets; the units table | hold | both surveys' logs. The surveys were not run again; the season survey's deployments file was read for its dates alone |
| same, "Where a row's weeks begin" (round 2's cut) | 9 | short at both ends; the place-year survey's 582; the calendar table | hold | logs, every cell; 582 units of one piece each; 1,139 is in findings.md, as it says. "A season's cut splits a week" holds of the season survey's first 6 cuts of 8; the last 2, with 5 of 720 crossings, fall on a week's first day |
| same, "Days out as a covariate" | 12 | never 0; the fits table | hold | logs, every cell |
| same, last paragraph (round 1's fix) | 2 | up to 1.8 and 2.2; 14 and 39; within 0.3 | hold | logs: mule deer 78.0 to 79.8; agouti 30.4 to 28.2; largest gap between calendars 0.3, mule deer |
| tests/testthat/helper-records.R | 3 | what each helper returns | hold | code |
| test-pk_effort_tally.R | 6 | 3 titles, 3 comments | hold | Tests |
| test-pk_history_build.R | 25 | 10 titles, 15 comments | 24 hold | Tests; fixture dates worked by hand |
| same, :691 | | "so its last alone is short" | **false** | finding 1 |
| test-pk_history_days.R | 23 | 8 titles, 15 comments; "three days, not four" and "one full week, then a short one" (round 2's fixes) | 22 hold | fixture worked by hand; site b gives 7 and 5.500012 |
| same, :49 | | "an offset in thirds of an hour" | **false** | finding 3 |
| test-pk_history_units.R | 8 | 4 titles, 4 comments | hold | Tests |
| vignettes/peek.Rmd | 2 | days on the cameras' clock where the table has their offset | hold | Clocks |
| vignettes/wildlife-insights.Rmd | 12 | one history from both reads; "as each is here"; 88 weeks and 5, 90 and 12 | hold | rendered from the branch, every `stopifnot()` passing |
| copies in unchanged lines | 14 passages (beside the 276) | R/pk_fit_occupancy.R (2), R/pk_history_times.R (1), R/pk_records_fdis.R (1), R/pk_records_wi.R (3), vignettes/peek.Rmd (1), vignettes/wildlife-insights.Rmd (2), research/records.md (4) | hold | code; none contradicts the change |

**Generated help.** `devtools::document()` in a copy changed no file, and `check_pkgdown()` finds no
problem.

**The code, read again.** Nothing to report in the six files. Cases tried beyond the grid: a start with
no end (refused by the check), an offset of 99 with visits by label (not read, as documented), an
offset held as text with one `NA` (refused), and a fit on a history with `min_share` leaving visits
out beside a full matrix of days (runs).

**Private text.** Searched the added lines for home paths, addresses, local hosts and words for
credentials: none.
