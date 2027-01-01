## Checklist read

- `code-check-python.md`: in full. The diff changes no Python.
- `code-check-r.md`: 37 of 144 headings read, 107 not. Read: Read-back shape must match write-back shape; A replacement function on an `xml_missing` node is a silent no-op; A `data-raw/` script must load the source tree; `lintr` also resolves against the installed package; Tests that silently do not run; testthat counts an uncaught error under `error`; `R CMD build` ships every top-level directory; Base name shadowing in formal args; Cross-function consistency for label/string normalization; `$` on a list partial-matches; as.POSIXct on a Date; as.POSIXct on character; `nzchar(NA)` is TRUE; `paste()` with a zero-length argument; `strsplit()` drops a trailing empty field; `identical()` on two reader results; Under `R CMD check`, tests run from a temp dir; CSV whitespace; `sort()` and `order()` collate by `LC_COLLATE`; `file(open = "wb", encoding = )`; `tryCatch(warning = )` DISCARDS the value; `match()` treats NA as a matchable VALUE; `expect_false(identical(x, y))`; `unlist()` prefixes a `split()` group's name; `tolerance` in testthat is RELATIVE; `[[` on a named ATOMIC vector; `data.frame()` recycles a scalar; `\<` and `\>` are word boundaries; Long non-ASCII text; `tempfile()` lives in the session tempdir; Rscript reads a script as it runs; A `pkg::` call in a test; `c()` dispatches on its first argument; `tryCatch()` nests its handlers; `c(name = x)` keeps `x`'s own name; `read.delim()` quotes by default; `ifelse()` with an all-NA test.
- `code-check-shell.md`: 0 of 81 headings read in full, 81 not; the diff holds no shell beyond a usage comment. The index was checked.
- `code-check-spatial.md`: 3 of 103 headings read, 100 not. Read: An offset regex must be anchored to a time; A reader that accepts a UTC offset may not be applying it; A coordinate stored as an attribute can disagree with the geometry it describes.
- `code-check.md`: the prose of all 14 H3 under `## Mechanisms`, without the table rows, and 4 more (Do not edit files a long test run is reading; Documentation Staleness; An ordered dispatch makes severity ordering load-bearing; An assertion that matches an interpolated value): 18 of 39 headings, 21 not.

index, diff and changed files read from file

## Findings

- **[severity: bug]** R/pk_records_dwca.R:192-194 and 371-382 — Two rows of the event file under one name are read as one event, and nothing says so, wherever they agree on date, place, clock and sample size or leave them empty. The ids are held unique (`dwca_read()`), but the name is the `eventID` or the caller's terms, and the "one name for two events" check runs only where several terms are joined. So counts of two drops are added up and an empty drop beside one with fish disappears, a non-detection lost. The help page says "a name that stands for two events" stops the read.

  Probe, two event rows `id` `u1`, `u2`, both `eventID` `1`, one date and place; fish under both (2 and 3), under `u1` alone (2), under none:
  ```
  visits 1 detected 1 count 5 | found:
  visits 1 detected 1 count 2 | found:
  visits 1 detected 0 count NA | found: rec_event_empty
  ```
  With fish under `u1` alone no check is `found` and `rec_event_empty` is "0"; with none it counts 1 event of 2. `event = "locality"` on rows `x` and `y`, both `reef`, does the same. Decision 3 stops on two dates, sites or offsets, so it does not cover this. Two rows of the event file under one name are two events: stop, naming it, or at the least count them in a check.
  - **Rule:** code-check.md "A proxy is not the property"

- **[severity: bug]** R/pk_records_dwca.R:301-303 — (Round 1 wrote this match.) Record and event row are matched by digits or by instant without regard to a `utc_offset` the caller gives. Given one, the digits are the clock's whatever the archive says, so two dates that agree only as instants are two times. They are still taken as one date, the record's digits are used, and the event moves by hours. The documented stop for an event with two dates does not fire, and no check can see it.

  Probe, event A `2020-03-01T10:00:00+10:00`, its record `2020-03-01T00:00:00Z`, `utc_offset = 10` (which agrees with the event row, so A began at 00:00 UTC on 1 March):
  ```
  visit               start utc_offset
      A 2020-02-29 14:00:00         10
  ```
  Without `utc_offset` the start is right (`2020-03-01 00:00:00`). The case needs an archive whose two files write different offsets and a caller who gives one. Where the event's offset is given, match by digits alone.
  - **Rule:** code-check.md "A fix lands in one of two callers that share a harness"

- **[severity: bug]** R/pk_records_dwca.R:361-371 — An event is split where its records write one `eventDate` two ways. Round 1 took the name from the event row for records that use one; records with no row of their own are still named by the text of `eventDate`. That is every record of an archive of occurrences alone, and the other campaigns' records where there is an event file. `c("eventID", "eventDate")` is the key the help page recommends.

  Probe, occurrences alone, `eventID` `1` twice, one place, the same fish, `2020-03-01T10:20Z` and `2020-03-01T10:20:00Z`, `event = c("eventID", "eventDate")`:
  ```
                     visit               start count
  1    1:2020-03-01T10:20Z 2020-03-01 10:20:00     2
  2 1:2020-03-01T10:20:00Z 2020-03-01 10:20:00     3
  ```
  One drop is two visits with the same `eventID`, site, start and end. A taxon only one of them has is a non-detection in the other. The checks found are `time_offset_longitude` and `rec_event_empty`, neither about the split.
  - **Rule:** code-check-r.md "Cross-function consistency for label/string normalization"

- **[severity: fragile]** R/records-dwca.R:283 with R/pk_records_dwca.R:302-304 — A time to the minute is read as an instant at second 0, where a date alone is read as its whole span. So a record to the minute and its event row to the second are "different dates". The row is used for nothing and becomes an empty drop, a false absence beside the real detection, and the record loses its place.

  Probe, event A `2020-03-01T10:20:30`, its record `2020-03-01T10:20`, `event = c("eventID", "eventDate")`:
  ```
                    visit               start taxon detected
  1    A:2020-03-01T10:20 2020-03-01 10:20:00     P        1
  2 A:2020-03-01T10:20:30 2020-03-01 10:20:30  <NA>        0
  ```
  `rec_event_other_date`, `rec_event_missing` and `rec_event_empty` do count it. With `event = "eventID"` it stops. With `dates = "record"`, a record `10:20` in an event from `10:20:30` is refused as outside it. Round 1 changed this match, and this case is left.
  - **Rule:** none

- **[severity: fragile]** R/pk_records_dwca.R:427-433, 450 — A quantity of 0 whose type is not `individuals` is a detection. In an archive of densities or `MaxN` that writes its zeros and leaves `occurrenceStatus` out, every taxon is then detected at every event.

  Probe, `organismQuantity` `4` and `0`, type `individuals per hectare`, no status: both rows `detected` 1, `count` `NA`. The only trace is `rec_count_unknown` 2, whose text says the count is unknown, not that the archive wrote 0. Decision 8 says the zero test reads the same field as the count, so the code follows the plan. It is reported because the result is a detection made from an absence with no check that says so. A 0 of any quantity with no status could be counted in `checks`, or stop the read.
  - **Rule:** code-check.md "Zero-length, empty, and unset are three different things"

- **[severity: fragile]** R/pk_records_dwca.R:294 — With `dates = "event"` the `eventDate` of every event row is parsed, those of parents that are then left out included, so a parent dated `2020` stops the whole read. A cruise or a season above its drops is often dated that way. `drop` cannot help, as it is applied after the parse. The same archive reads with `dates = "record"`, where only the rows used are parsed. "What stops the read: Only what would make the table wrong" is not true of it.

  Probe, parent C `2020`, children A and B with full dates: `1 value of eventDate is not a date the reader reads, for example '2020'`, and the same with `drop = "C"`.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** R/records-dwca.R:36-77, 80 — `meta.xml`'s rules are applied to extensions that are never read, so one of them stops a good archive. Round 1's `dateFormat` stop widened this. The same help sentence is untrue of it.

  Probe, an unread extension with `dateFormat="DD/MM/YYYY"`: `it writes dates as DD/MM/YYYY, not as YYYY-MM-DD`. With `fieldsTerminatedBy="||"`: `its fieldsTerminatedBy is not one character`. Only the core and the occurrences need to hold to these.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** R/pk_records_dwca.R:405-406 — A sample size can be made of a record's half and its event row's, which `coordinate()` was written to prevent for a place.

  Probe, event row `60` `minute`, its record `sampleSizeValue` `1` with no unit: `effort` 1 `minute`, and `rec_effort` reports 0 events with a half missing. Occurrence tables seldom fill this term, so it is rare, but the effort is one no row of the archive states.
  - **Rule:** code-check.md "A fix lands in one of two callers that share a harness"

- **[severity: fragile]** R/records-dwca.R:55-58 — Another vocabulary's term is read as Darwin Core's where the file does not also hold Darwin Core's own. `meta.xml` names a term by its whole address, and the address is looked at only when a name is shared within one file.

  Probe, `http://example.org/x/individualCount` as the file's only count column: `count` 3. I know of no published extension that does this with a term the reader uses. Keeping the whole address of any term outside Darwin Core would close it.
  - **Rule:** code-check.md "A proxy is not the property"

- **[severity: fragile]** R/pk_records_dwca.R:40-41 — "an event left with no other is unknown (`detected` `NA`), since something was seen" is not true of a nameless record that is itself an absence, a form an archive can use to write an empty drop.

  Probe, event B with one record, no `scientificName`, `occurrenceStatus` `absent`, count 0: `detected` `NA`, and `rec_no_name` 1. Decision 6 makes it `NA`, never 0, so the value stands and only the reason given is wrong.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** data-raw/logs/records_dwca_compare/20270101_i28_records_dwca_compare_bruvs.txt:3 — The committed comparison is of `dede4f3`, before round 1 changed how a record is matched to its event row and named. It has no `rec_event_other_id` row and writes `read_rows` the old way round. `research/records.md` and `research/public.md` cite it for the reader that ships. I ran the script on HEAD's files against the same archives and tables: exit 0, "every difference has a cause", with the same counts as the committed log. So only the log is behind. Commit a run made after the last change to the reader.
  - **Rule:** code-check.md "Written data outlives the fix"

## Checked and sound

- Mutation rows: each of the 129 `dwca-*` rows was planted in a copy of HEAD and `test-pk_records_dwca.R` run on it. Every edit matched once and every row turned at least one test red. This was my own runner, not `recovery_mutate.R`. `records-readers-missing` was not run; its edit matches once.
- Two tests were turned red by no row: "the checks are a table of one shape, one row an id" and "a record that names nothing is left out and listed". Phase 6 asks for a row or a reason in `research/recovery.md` for each.
- The comparison script can fail: its expected side reads the archive with `read.delim()`, and its excuse for an extra empty drop now looks at the date.
- `man/` and `NAMESPACE` are what roxygen writes from the source.
- Read as they should be: quoted fields of 1,000,000 characters, UTF-16 files, and separators and line ends written as XML character references.
- Private text in the added lines: none found, searched for home paths, host names and remote-login commands, and `name#N` references to other repositories.
