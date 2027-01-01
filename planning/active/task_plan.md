# Task: Read a weir's hourly video counts into detection records (#193)

A published dataset of hourly video counts at a salmon weir (the Andreafsky River, Alaska) holds
89,280 rows: 5,952 hour slots of 15 count codes, June to July over several years. The first-user
repo turns it into camera-trap tables to read it, and those tables have no place for an hour the
video feed was down or a species that was not counted. This builds one reader, in the `records`
family, from the published CSV to the detection-record table.

## Open decisions

1. **What is the weir reader called?** The name is what people type and find in the help, and it can be changed freely until the release; after that the old name has to be kept working beside the new one. Whichever it is, the reader takes only files laid out like the published one, so another weir's file with other columns is refused, and the help says so.
   - (a) Recommended: `pk_records_weir()`. It says where the counts come from, in the word people who have such a file use. Someone with another weir's file may try it first and be told it does not fit.
   - (b) `pk_records_hourly()`. It says what the file looks like, hourly counts by species, so it would still suit if it later read a counting tower's or a sonar's. Someone with a weir file may not recognise it.
   If not answered: the reader is `pk_records_weir()`, as (a).

## Decided at the gate

By the owner, in the issue body (2026-11-16, 2026-11-27):

- The table is fixed (`research/records.md`): the hour is the `replicate`, the season the `visit`, an
  outage hour has no row, and a species not counted gets `NA` rows.
- Times are UTC; the file's hours are local, and the reader moves them.
- The weir gets a reader of its own. The dataset is published.
- The 2,520 rows dated 2021-02-21 to 02-27 are left out and named in a row of the checks: the dates,
  the count, the season they fall outside and the likely intent, 07-21 to 07-27. The help says how to
  read the row back and how to correct the dates before reading. The reader moves nothing.

Mechanism, decided in this plan (2026-12-31); `pk_records_weir()` stands for whatever decision 1 says:

- **One file, `R/pk_records_weir.R`, listed in `records_readers`,** so no model's recovery sources change
  and there is no logged run. It reads through `wi_csv_read(whose = "The file", by_hand = TRUE)`, looks for
  the file first as the PCR readers do, and uses their `pcr_abort()`, `pcr_count()` and `pcr_at()`.
- **Signature: `pk_records_weir(path, survey, site, utc_offset = -8)`.** The file names no site, so the
  caller does: here `site` is the site's own name, where the PCR readers take a column's, and its help says
  so. The four columns (`Date`, `Hour`, `species`, `Count`) are the published file's, not
  arguments: no second file of this kind is known.
- **The offset is a default the help explains.** Neither the file nor its metadata states a clock; -8 is
  Alaska daylight time, the local time in June and July. The issue's
  "UTC-8" is that inference, not a statement of the source. It is a default where `pk_records_wi()` has none,
  since the layout is one dataset's; a check says which was used. One number, checked against
  `records_offset_range`, never `NA`. A wrong one moves the UTC times and not the local days.
- **`utc_offset` is written as a column,** as `pk_records_wi()` does, so a history cut by days begins each
  day at the weir's midnight.
- **`visit` is the year of the local date, `replicate` the hour's local start as `MM-DD HH:00`:** unique in
  a season, in time order as text, and the same column for the same hour of each year with
  `visit = "replicate"` (7 seasons by 1,144 hours on the published file, where a label with the year in
  it gives 5,668 columns).
- **`start` is the hour, `end` an hour later, `effort` 1 `hour`, `time` `NA`.** An hour that ends at local
  midnight stays in its own day (`history_periods()`), which a test holds.
- **`taxon` is the code as the file writes it** (`Chinook_Count`), by the owner's rule that names are the
  source's own text. Any code is read. The help lists what the 15 published ones mean.
- **Which hours are rows:** an hour with no code counted has none. In any other hour every code the file
  names has a row: 1 and the count above zero, 0 and a count of 0 at zero, `NA` where its count is `NA`,
  empty, or its row is not in the file.
- **Hour labels:** `HH00-HH59` for 00 to 23, `2400-0059` as 00:00 of its own date, and `0400-0559` as 04:00,
  the hours by the dataset's dictionary, the date by the file, where that label is first in each date.
  Anything else is refused.
- **Rows are by hour, then by code in the file's first order,** whatever order the file is in.
- **A line with nothing in it is left out** before anything is refused, as `pcr_read()` does, and a message
  still names the file's own row (`attr(, "row")`).
- **The dates left out are the seven the owner named, and no others:** 2021-02-21 to 02-27 and the likely
  intent are written once, as a constant. *Changed by the review:* the draft had a rule (any block more than
  30 days from the rest of its year), which would have dropped a true autumn run or the second half of a
  winter's count from another file, and could name a wrong intent. A file where the holder has corrected the
  dates has none to leave out. The help says no other date error is looked for.
- **The checks are `attr(x, "checks")`,** with `pk_records_wi()`'s columns (`id`, `group`, `check`, `value`,
  `verdict`, `n`), one row each, in this order:

  | id | group | verdict | `n` counts |
  |---|---|---|---|
  | `read_rows` | `read` | `info` | rows in the file |
  | `time_out_of_season` | `time` | `found`, or `pass` at 0 | rows left out; `value` gives the dates, the file's other dates that year and the likely intent |
  | `time_utc_offset` | `time` | `info` | none; `value` is the offset used |
  | `effort_no_count` | `effort` | `info` | hours the file lists with nothing counted, so no row |
  | `id_not_counted` | `identifications` | `found`, or `pass` at 0 | codes and seasons `NA` in every hour others were counted, each named |
  | `id_part_counted` | `identifications` | `found`, or `pass` at 0 | hours in which a code counted that season is `NA`, by code and season |

  An hour the file does not list has no row either, and only the help says so.
- **Refused, each naming the first case:** a missing column, no rows, a date not `YYYY-MM-DD`, an unknown hour
  label, a count that is not a whole number from 0 up, a row with no species, two rows for one date, hour
  and species (`2400-0059` and `0000-0059` of one date are one hour), no hour with a count.
- **No hiding rule for unidentified fish:** `UnidentifiedWF_Count` is never above zero in the published file,
  so it hides no whitefish.
- **No new article, no example data shipped.** The help's example writes a few made-up rows.

## Phase 1: the reader, tests first

- [ ] Read the owner's answer on the name; where it is (b), rename the files, tests and ids in this plan with it
- [ ] `tests/testthat/helper-records.R`: a maker of made-up hourly rows (dates, hours, codes, counts) written to a CSV, two seasons, three codes
- [ ] Tests of the mapping, red first: each column; the two odd hour labels; UTC across midnight; zero, count, `NA`, empty and absent rows for one code; an outage hour has no row; a code `NA` in part of a season and in all of it
- [ ] Tests of the dates left out: the count, dates, season and likely intent in the checks; planted February rows corrected by the help's own lines (the same few lines in both, each saying so) read `identical()`, checks included, to the file written with the right dates, with the rows planted out of order; a second run in autumn and other February dates are kept; a file with no other 2021 dates
- [ ] Tests of each check's row, `id` to `n`, on a file with a case of each and a file with none
- [ ] Tests of the steps after: `pk_history_build()` with `visit = 1` after `pk_history_units(by = "visit")` gives local days, the 23:00 hour in its own day, and an outage day `NA`, an uncounted species `NA`, never 0; `visit = "replicate", count = TRUE` gives the counts; `pk_effort_tally()` by day gives 24 hours for a whole day; `pk_history_matrix()` stops on a code not counted in a season, and runs without it; `pk_events_group()` makes each hour with fish an event
- [ ] Tests of what is refused, each with its message and row, and of the file itself: no rows, CRLF, a byte-order mark, no final newline, surrounding spaces, a `,,,` line and an empty line with the row number in a later message still right; `survey`, `site` and `utc_offset` of a wrong type, missing or out of range
- [ ] `R/pk_records_weir.R`; `records_readers` and its mutation row `records-readers-missing` take it together
- [ ] Help page: what a row is, the codes, what an `NA` means (the dataset's metadata says every species was counted every year and `NA` is only an outage; the file says otherwise), the clock, the seven dates with the correction as runnable code, and that hours of a run are not repeat looks at one closed state nor removal passes; that with no instant there are no times of day for `pk_fit_overlap()`, an event is an hour with fish and not a passage, and a code not counted in a season is left out of `pk_history_matrix()` or the season is
- [ ] The comments that open `R/records-pcr.R` and stand above `wi_csv_read()` name the PCR readers as the only users: say this one too
- [ ] `devtools::document()`, `pkgdown::check_pkgdown()`

## Phase 2: the published file, against the tables read now

- [ ] `data-raw/records_weir_compare.R`, shaped as `data-raw/records_pcr_compare.R` (paths from environment variables, sha256 of each input, stops on any difference with no cause), its README and its log. It runs in seconds
- [ ] It holds: 5,784 hours on 241 days less 116 outages are 5,668 units; 85,020 rows, 11,545 `NA`; 17 codes and seasons `NA` throughout and Chinook `NA` in 9 hours of 2021; 14,716 detections, the same set of hour, code and count as the converter's `images.csv`; 674,623 fish; 2,520 rows out of season
- [ ] It runs the help's correction on the published file and holds the result: 5,836 units, 87,540 rows, 12,217 `NA`, 14,885 detections, 676,123 fish. The February hours have the 2021 season's four codes `NA` in all 168, which supports the intent

## Phase 3: what the documents say

- [ ] `research/records.md`: the weir's section from "on paper" to built (`NA` is by hour, not "that season"; the labels, the offset, the seven dates, the comparison's counts) and its header
- [ ] `research/boundary.md` (the row of three converters) and `research/public.md` (the row on readers checked against real tables)
- [ ] `vignettes/peek.Rmd`, "What does it not do?": the sources it reads, with their count
- [ ] `CLAUDE.md` above the conventions marker, `NEWS.md` under the development heading, `research/lessons.md` under "Readers" only where something was learned
- [ ] `python3 data-raw/public_scan.py --only tree`

## Phase 4: guards shown red, and the whole suite

- [ ] A mutation row in `data-raw/recovery_mutate.R` for each rule of the reader, each shown to find its source once
- [ ] Merge `origin/main` (two sibling readers edit the same lists, article line and documents), then `/code-check branch`, before the long runs
- [ ] `data-raw/records_weir_compare.R` again after the last change to the reader, its log the one committed
- [ ] The whole suite with `TESTTHAT_CPUS=4`; after it, never beside it, the mutation table by id for the rows added or changed, its log and README line committed

## Validation

- [ ] Tests pass
- [ ] `/code-check` clean (each commit, or once over the branch with `/code-check branch`)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

How each change is proved: the mapping by made-up rows with known answers and by the published file,
detection for detection, against the tables made from it without peek; the dates left out by a planted
error undone; each guard by a mutation row that turns its test red. While building, run only the touched
test files. The pull request carries `Bump: minor`.
