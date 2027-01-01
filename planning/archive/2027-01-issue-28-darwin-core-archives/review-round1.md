# Code-check round 1: the Darwin Core archive reader (#28)

Reviewed at `3fcf084`. The branch moved to `60f2586` during the review, changing tests and one mutation row only; line numbers are `3fcf084`'s.

## Checklist read

- `code-check-python.md`: in full.
- `code-check.md`: 17 headings read, 22 not. Read: the prose of all 14 mechanisms, and "Documentation Staleness", "An ordered dispatch makes severity ordering load-bearing, and nothing enforces it", "An assertion that matches an interpolated value cannot see the claim around it".
- `code-check-r.md`: 26 headings read, 118 not. Read: `xml_missing`, `data-raw/` loads the source tree, tests that do not run, base name shadowing, label normalization, `$` partial match, `as.POSIXct` (two), a helper between roxygen and its function, `nzchar(NA)`, `paste()` of zero length, `strsplit()`, CSV whitespace, `sort()`/`order()`, `identical(-0, 0)`, `file(open = "wb")`, `tryCatch(warning = )`, `match()` and NA, `[[` on an atomic vector, `data.frame()` recycling, long non-ASCII text, `tempfile()`, `pkg::` in a test, `read.delim()` quotes, `ifelse()`, `sub()`.
- `code-check-shell.md`: 2 headings read, 79 not: "BSD vs GNU sed/grep portability", "A value validated with one numeric grammar and consumed with another". The diff adds no shell.
- `code-check-spatial.md`: 4 headings read, 99 not: the offset regex, a reader that accepts a UTC offset, field names, a coordinate stored as an attribute.

index, diff and changed files read from file.

## Findings

Archives below are `tests/testthat/helper-dwca.R`'s, changed as said. `dwca_events()` has events A, B, C; `dwca_fish()` has three records under A and one under C.

### The reader

- **[severity: bug]** R/records-dwca.R:99-101, 135-136 — A file whose line ends are not the ones `meta.xml` names is one line to the split. With `ignoreHeaderLines="1"` that line is passed over as the header, so the table reads as having no rows, and **every event becomes a visit that found nothing**. The comment at 80 says every line is accounted for as `wi_csv_read()` does, but that function refuses this case (R/records-wi.R:125-126) and this one does not. It happens both ways: a file ended by `\r` alone under `linesTerminatedBy="\n"`, and a file ended by `\n` under `linesTerminatedBy="\r"`.
  Probe, `\n` bytes of occurrence.txt written as `\r`, meta.xml unchanged; the second form gave the same table:
  ```
  visit taxon detected
      A  <NA>        0      (the archive holds 5 Pagrus auratus there)
      B  <NA>        0
      C  <NA>        0
  found: rec_event_empty "3, read as nothing seen: A, B, C"
  ```
  With only event.txt so written, the event file reads as empty: B is gone, and A and C lose their date and place (`rec_event_missing` 2 of 2). Refuse a line-end byte of the other kind left inside the lines, or a file that is nothing but header while it holds one.
  - **Rule:** code-check.md "A guard that fails toward pass"

- **[severity: bug]** R/pk_records_dwca.R:310, 343, 353 — One event row can become two visits. A visit's name is built from each record's own value of an `event` term, then the event row's. Where records of one event row differ in how the term is written, or only some fill it, the event is split, its counts are split, and nothing in `checks` says so. The help page says an occurrence belongs to the event row whose id it carries.
  Probe 1, `event = c("eventID", "eventDate")`, event A dated `2020-03-01T10:00+10:00`, record o1 `2020-03-01T10:00:00+10:00`, o2 and o3 blank (the code has just judged the two dates equal):
  ```
  visit                        start                taxon                  detected count
  A:2020-03-01T10:00:00+10:00  2020-03-01 00:00:00  Pagrus auratus         1        2
  A:2020-03-01T10:00+10:00     2020-03-01 00:00:00  Carcharhinus limbatus  0        0
  A:2020-03-01T10:00+10:00     2020-03-01 00:00:00  Pagrus auratus         1        3
  found: rec_event_empty (B), rec_no_name (C); nothing about A
  ```
  Probe 2, `event = c("eventID", "locality")`, o1's own locality `Reef`, the row's `reef`: visits `A:Reef` and `A:reef`, and no check is `found`.
  Probe 3, the same `event` as probe 1 with `dates = "record"` and A dated by an interval: each instant is a visit (three for A), each given the whole interval and the whole `sampleSizeValue`, so `pk_effort_tally()` returns 60 minutes three times.
  Where a record uses an event row, the name should come from that row, or the read should stop on a row that gets two names.
  - **Rule:** code-check.md "One fact derived twice"

- **[severity: bug]** R/pk_records_dwca.R:285-296 with 434-456 — `utc_offset` is not used when a record is matched to its event row. Item 12 and the help page say it is the clock the digits were written on, whatever the archive says, but `dwca_lines()` compares the two dates by the archive's own offsets and is never given the argument. Two dates with the same digits and different written offsets are then "another date", and the event row becomes a false empty drop.
  Probe, event file `...+08:00`, A's records `2020-03-01T10:00Z`, `event = c("eventID", "eventDate")`, `utc_offset = 8`:
  ```
  visit                     start                taxon           detected
  A:2020-03-01T10:00Z       2020-03-01 02:00:00  Pagrus auratus  1
  A:2020-03-01T10:00+08:00  2020-03-01 02:00:00  <NA>            0        <- the same drop, same instant
  ```
  The first visit also loses its place. With `event = "eventID"` the table is right, but `rec_event_other_date` is 3 and `rec_event_missing` 1, both false.
  - **Rule:** code-check.md "One fact derived twice"

- **[severity: fragile]** R/pk_records_dwca.R:280, 314, 319 — A record whose `eventID` is not its event row's renames the visit, and the row it links to by `coreid` leaves the table uncounted. Item 9 and the help page make every listed event a visit, parents aside.
  Probe, events A, B, C with no date or place, A's records given `eventID` `B`: the visits are B (with A's fish) and C. A has no row, B's own empty row is merged into the detection, and the only checks found are `time_no_date` and `rec_no_name`. With dates and places filled the read mostly stops on "more than one `eventDate`", so the silent case needs events that agree or are blank there.
  - **Rule:** code-check.md "One fact derived twice"

- **[severity: fragile]** R/records-dwca.R:68-71 with R/pk_records_dwca.R:280 — An Event core whose `meta.xml` gives no `<id>` is read, though its occurrences then link to nothing. Where the event file's `eventID` is not the occurrences' `coreid`, every event row becomes an empty drop.
  Probe, `<id index="0"/>` removed, `eventID` `eA`, `eB`, `eC`, `coreid` `A`, `A`, `A`, `C`: five visits, `eA`, `eB` and `eC` with `detected` 0, and A and C with no date or place. `rec_event_missing` does say 2 of 2. Stop where the core is events and either table names no id column.
  - **Rule:** code-check.md "A guard that fails toward pass"

- **[severity: fragile]** R/records-dwca.R:5, 36-73, 238 — `dateFormat` is ignored. The Darwin Core text guide lets the core or an extension state one (default `YYYY-MM-DD`), and "`meta.xml` is followed, never guessed at". Most other formats stop the read by their shape, but a file that states `YYYY-DD-MM` is read as year-month-day wherever the day is 12 or less.
  Probe, `dateFormat="YYYY-DD-MM"` on both tables, dates `2020-03-01`, `2020-04-01`, `2020-05-01` (3, 4 and 5 January): `start` is 1 March, 1 April and 1 May, and no check mentions it. Stop on a `dateFormat` other than `YYYY-MM-DD`.
  - **Rule:** none

- **[severity: fragile]** R/records-dwca.R:128-135 — The lines `ignoreHeaderLines` passes over are held to the table's shape, so a legitimate archive is refused. The guide says the attribute may be used for "column headings or preamble comments".
  Probe, a title line above the header of occurrence.txt and `ignoreHeaderLines="2"`: `5 records have a different number of fields from the first line`. The message also blames the records, where the first line is the title. Take the header lines off before the quote and field checks.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** R/pk_records_dwca.R:386-389 — `site = character(0)` passes the argument checks and fails inside with `replacement has 0 rows, data has 5`. `event` has `chk_not_empty()`; `site` does not.
  - **Rule:** code-check.md "Zero-length, empty, and unset are three different things"

### Claims the code does not do

- **[severity: fragile]** R/pk_records_dwca.R:20-21 — "An event has one date, one place, one clock and one sample size. The read stops where one name has two." It does not stop where the event row says one place or sample size and its records another: the records' is used and no check says so.
  Probe, A's row at 150, -20 with 60 minute, its records at 151, -21 with 2 hour: site `151_-21`, effort 2 hour, and only `rec_event_empty` and `rec_no_name` found. Using the record's own value is item 3's rule; the sentence, or a check, should say it happens.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** R/pk_records_dwca.R:23-25 — "Where the two are dated differently the row is another event's with the same id: nothing is taken from it, and `rec_event_other_date` counts the records." True only with `dates = "event"` and dates wholly apart. With `dates = "record"` the row is always used, and a record outside its dates stops the read (482-487); with `dates = "event"` a record dated inside or across the row's interval stops it too (297-304). `rec_event_other_date` is always 0 under `"record"`.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** R/pk_records_dwca.R:73 — "`n`, the count `value` states first" is false for `read_rows` in an archive of events: `value` is `3 / 4` and `n` is 4, the second (R/records-dwca.R:355-357). `pk_records_wi()`'s page has the same sentence and the same exception.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

### The mutation rows and the comparison

- **[severity: bug]** data-raw/recovery_mutate.R:9203, 9878, 9896, 10148 — Four of the new rows go unnoticed, so the script exits 1. (`fceb677` and `60f2586`, landed during the review, address these four; I have not re-run the rows.) The session's first run of the rows at `3fcf084` ends `UNNOTICED: dwca-absent-kept, dwca-mark, dwca-line-crlf, dwca-offset-text`; the causes below are mine.
  - `dwca-absent-kept`: no test has an absent record before a present one of its taxon and event, so `!duplicated(pair)` hides the defect. With A's records reordered absent, present, present, the mutated reader stops in `pk_records_check()` ("say a taxon was both detected and not"), and the shipped one returns one row, count 5. The fixture is what to change.
  - `dwca-mark` and `dwca-line-crlf`: on unquoted files they change nothing, since the later read drops the mark and `wi_trim()` takes a trailing `\r`. Both lines matter for a quoted file, where the byte beside the quote fails the shape. I reasoned this from the pattern and did not run the two mutants; the shipped code reads a quoted file with both a mark and `\r\n` correctly.
  - `dwca-offset-text`: with the guard off, `"8"` is compared as text and refused by the range check, whose message also matches the test's pattern `utc_offset`. `"12"` is then returned as 12. Match the guard's own words.
  - **Rule:** code-check.md "Restore the bug and prove the guard fires"

- **[severity: bug]** data-raw/recovery_mutate.R:9185 — `dwca-nameless-zero` does not plant the defect it names. `ifelse(empty == "none", 0L, ...)` has a test of length one, so it returns one value and `data.frame()` stops with `arguments imply differing number of rows: 4, 3`. It is counted as noticed for a crash (33 errors of 41 tests), not for a nameless event read as empty. `ifelse(silent %in% silent & empty == "none", 0L,` plants it: C then reads `detected` 0, which the first test's typed `NA` catches.
  - **Rule:** code-check.md "Restore the bug and prove the guard fires"

- **[severity: fragile]** data-raw/records_dwca_compare.R:143-148 — The cause given to an extra empty drop cannot fail where it matters. An empty drop the tables lack is excused when its `eventID` is anywhere in the occurrences, with no look at the date, though the named cause is "an id that another campaign's fish are under". A reader that made a false empty drop beside a drop's own fish, at the same id and date, would be excused, and the run would still end "every difference has a cause". The count of 21 is printed and not held.
  Probe of those lines with fish under id 7 at date d1 and a false empty drop of 7 at d1: `unexplained` is `character(0)`. Require that no occurrence has that id at that date, which the archive's own text can say.
  - **Rule:** code-check.md "A guard that fails toward pass"

## Checked and clean

- Times: offsets of `+9:30`, `-03:30` and `+13`, a date with no time under an offset, and one result in two machine time zones (identical).
- Text: a UTF-16 archive, a mark with `\r\n` with and without quotes, and accented names under `LC_ALL=C`.
- Counts: sums with a missing count, absences beside detections, and a file named twice (found by `rec_repeated_id`).
- Private text in the lines the branch adds: searched for home paths, host names, e-mail addresses at our domain and IP addresses; none found. I did not run a search for private repository names.
