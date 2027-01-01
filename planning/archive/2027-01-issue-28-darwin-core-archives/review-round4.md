# Code-check round 4: the Darwin Core archive reader (#28), the enumeration again

Reviewed at `3ec9810`. `D:` is `R/pk_records_dwca.R` and `R:` is `R/records-dwca.R`, by line.

## Checklist read

- `code-check-python.md`: in full. The diff changes no Python.
- `code-check-r.md`: 45 of 141 headings read, 96 not. Read: A replacement function on an `xml_missing` node; A `data-raw/` script must load the source tree; `lintr` also resolves against the installed package; Tests that silently do not run; testthat counts an uncaught error under `error`; A testthat helper file cannot call a function defined in `setup.R`; A `skip_if_not()` skips only its own block; `expect_gt()` and friends take no `info`; Base name shadowing; Cross-function consistency for label/string normalization; `$` on a list partial-matches; as.POSIXct on a Date; as.POSIXct on character; Inserting a helper between a roxygen block and its function; `nzchar(NA)`; `paste()` with a zero-length argument; `strsplit()` drops a trailing empty field; `identical()` on two reader results; Under `R CMD check`, tests run from a temp dir; CSV whitespace; `sort()` and `order()`; A library call that dispatches on a global option; `identical(-0, 0)`; `file(open = "wb", encoding = )`; `stats::aggregate()`; `deparse()` re-encodes; `tryCatch(warning = )`; `match()` treats NA as a value; `as.integer("NaN")`; `expect_false(identical(x, y))`; `unlist()` prefixes a group's name; `tolerance` is RELATIVE; `[[` on a named ATOMIC vector; `data.frame()` recycles a scalar; `\<` and `\>`; Long non-ASCII text; `tempfile()`; Rscript reads a script as it runs; A `pkg::` call in a test; `c()` dispatches on its first argument; `c(name = x)`; `read.delim()` quotes by default; `tryCatch()` nests its handlers; `ifelse()` with an all-NA test; `sub()` takes one replacement.
- `code-check-shell.md`: 1 of 75 headings read (A value validated with one numeric grammar), 74 not. The diff holds no shell beyond a usage comment.
- `code-check-spatial.md`: 3 of 100 headings read, 97 not: An offset regex must be anchored to a time; A reader that accepts a UTC offset may not be applying it; A coordinate stored as an attribute.
- `code-check.md`: the prose of all 14 H3 under `## Mechanisms`, without the table rows, and 5 more (Do not edit files a long test run is reading; Documentation Staleness; An ordered dispatch; An assertion that matches an interpolated value; A pluralisation marker): 19 of 39 headings, 20 not.

index, diff and changed files read from file

## What is left of the mechanism

The rebuild holds for times and days: every pair of 9 spellings, as two records with no row, as such a record
beside a row of its name and as two rows, gives one event, two that are two, or a stop, with `dates = "event"`. Three things stand
outside it:

- **intervals**: two of them are never compared by how finely they are written (finding 1), and the two ends of one
  share one precision, the coarser (finding 2);
- **`dates = "record"`**: the naming step does no comparison there, though an event row's date is still an event's
  (finding 4), and joins by offsets the caller has set aside (finding 3);
- **numbers** other than the five in `dwca_numbers` (finding 5).

How it was measured: 16 spellings of a date (7 times of one day, 2 days, 7 intervals), every pair, as two
records with no row (F), a record with no row beside a row of its name (R) and two rows (W), with and without
`utc_offset = 10`, about 1,300 reads, each held to an overlap worked out in Python from the digits and offsets. With
`dates = "event"`: no pair of F or R that could be one time was read as two events unless both were intervals,
and no pair that is two times by digits and by offsets was read as one or stopped. Both published archives
read as before at `3ec9810`: `records_dwca_compare.R` ends "every difference has a cause".

## Enumeration

113 rows: round 3's 66, then 47 the rebuild made or that round had not listed. "Stops" is sound: no table comes back. "Probe" is an archive of
`helper-dwca.R` changed as said, read at `3ec9810`. F, R and W are as above.

| # | field | sources | step | verdict | shown by |
|---|---|---|---|---|---|
| 1 | `id`, `coreid` | event file, occurrences | link | sound | D:313; probe `a` beside `A`: an event of its own, `rec_event_missing` 1 |
| 2 | `id` | event file | one row an id | sound | R:227; probe: stops |
| 3 | `id` written `NA` | event file | link, name | sound | probe: stops, no `eventID` |
| 4 | `id` for an `eventID` left out | event file | name | sound | D:310; row `dwca-eventid-from-id` turns a test red |
| 5 | `coreid` of no row | occurrence | name by its `eventID`, else the id | sound | probe, both: B at B's place, `rec_event_missing` 0; `Q` with no `eventID`, 1. Help D:28 says it. With `dates = "record"` see 92 |
| 6 | `eventID` | record, event row | name | sound | probe: the row's, `rec_event_other_id` 3 |
| 7 | `eventID`, two rows alike | event file | one row a name | sound | D:206; probe: stops |
| 8 | `parentEventID` | event file | parents left out | sound | D:315-316, 378; probe; a parent named by an `id` that is not its `eventID` stays an empty event, counted |
| 9 | a parent's other values | event file | blanked | sound | D:318-319; probe: year and a latitude of `x` not read |
| 10 | `eventDate`, none on one side | record, event row | match | sound | probe, both ways: one event, the filled one's date |
| 11 | digits and offset alike, `:ss` or not | record, event row | match | sound | the sweep in the tests |
| 12 | digits alike, offsets not, or one missing | record, event row | match | sound | D:349; probe: stops; with an offset given, one event |
| 13 | one instant in two zones | record, event row | match | sound | probe: one event on the row's clock |
| 14 | the same, `utc_offset` one number | record, event row, caller | match | sound | D:431-440; probe: stops |
| 15 | the same, `utc_offset` by name | record, event row, caller | match | sound | round 3's finding 6: `visit` is read after naming; row `dwca-given-none` red |
| 16 | minute beside second | record, event row | match | sound | D:331-335; probe |
| 17 | second beside fraction | record, event row | match | sound | round 3's finding 4; probe, both modes: one event |
| 18 | a fraction in two zones (`.1`) | record, event row | match | sound | probe: one event |
| 19 | a date alone beside a time | record, event row | match | sound | probe, both ways: stops with `"event"`, one event with `"record"` |
| 20 | an interval to the minute beside one to the second | record, event row | match | sound where both ends agree by the minute | probe: one event; but see 99 |
| 21 | a date alone beside its whole day as an interval | record, event row | match | sound | probe, to the minute and to the second: one event, the row's clock |
| 22 | two dates | record, event row | match | sound | D:346; `rec_event_other_date` |
| 23 | records of one event row | record, event row | name | sound | D:376, the row's spelling |
| 24 | event row's date empty | record | name | sound | probe: two spellings by the minute and second stop (D:426) |
| 25 | `:ss` or not, or two zones | records with no row | name | sound | F: one event; two zones stop on the clock |
| 26 | digits alike, offsets not, or one missing | records with no row | name | sound | round 3's finding 1; F: stops on the clock |
| 27 | the same, `utc_offset` given | records with no row, caller | name | sound | F with 10: one event |
| 28 | minute beside second | records with no row | name | sound for a time, **finding 1** for an interval | F |
| 29 | the same three, another campaign's records | records whose row has another date | name | sound for a time, **finding 1** for an interval | tests; probe |
| 30 | two rows of one id and one moment | event file | name | sound | probe: stops |
| 31 | records under one name | records, event row | one date, `"event"` | sound | D:551-557; probe: 12:00 beside 12:00:30 stops, beside 12:00:00 is one |
| 32 | offset | records, event row | one clock | sound | D:537-546; probe: `+9:30`, `+0930`, `+09:30` one; `Z`, `+00:00` one |
| 33 | offset, an interval's two ends | record, event row | one clock | sound | R:309; probe: stops |
| 34 | offset | caller over archive | date | sound | D:548 |
| 35 | `utc_offset`'s names, `drop` | caller | name | sound | probe: an unused spelling stops, both |
| 36 | record to the minute at its event's start | record, event row | inside, `"record"` | sound | D:573, 585; probe |
| 37 | record to the second in its event's last minute | record, event row | inside, `"record"` | sound | round 3's finding 5; probe: 11:00:59 in, 11:01:00 out, `end` moved |
| 38 | record to the second, event to a fraction | record, event row | inside, `"record"` | sound | probe: one event |
| 39 | event row's date empty | records | `start`, `end`, `"record"` | sound | D:579-583; probe |
| 40 | two records of a taxon at one instant | records | added | sound | probe: `09:43+9:30` and `09:43:00+09:30` added, 3 |
| 41 | a constant of `meta.xml` | `default` | match, name | sound | probe: as if in a column |
| 42 | `eventTime` | both files | not read | sound | D:469, counted |
| 43 | the coordinates | record, event row | place | sound | D:364-373; probe: a record's half leaves the row's pair |
| 44 | `150` beside `150.0` | records | place | sound | D:613; probe |
| 45 | two places | records, event row | one place an event | sound | probe: stops |
| 46 | the coordinates named in `site` | record, event row | place | sound | round 3's finding 3; probe: the row's pair |
| 47 | the coordinates named in `event` | record, event row | name | sound | round 3's finding 3; tests: `151:-21` whole. A row whole beside a record whole: name the row's, site the record's, as D:26-28 says |
| 48 | `150` beside `150.0` in `event` | records with no row | name | sound for the five numbers, **finding 5** for others | R:381; probe, `1.5e2` too |
| 49 | `locality` and other text in `event` | records with no row | name | sound | as written; probe: one accent in two encodings is two names |
| 50 | the same | record, event row | name | sound | probe: the row's |
| 51 | terms in `site` | record, event row | place | sound | probe: two values stop, one of the record's is read over the row's |
| 52 | a visit's name beside another's place | visit, terms | its own site | sound | probe: stops |
| 53 | several terms joined to one name | terms | name | sound | D:419-423; tests |
| 54 | the two depths | record, event row | `events` | sound | round 3's finding 2; tests, and probe of 68 |
| 55 | `locality`, `samplingProtocol`, `eventID` | record, event row | `events` | sound | D:255-259, `NA` where records disagree |
| 56 | sample size and unit | record, event row, constant | effort | sound | probe: a constant unit in the occurrences leaves the row's 60 minute |
| 57 | `60` beside `60.0`; `minute` beside `minutes`; 60 minute beside 1 hour | records | one size an event | sound | probe: one; stops; stops |
| 58 | `individualCount`, `organismQuantity` | one record | count, absence | sound | round 3's finding 9; D:487-492, stops |
| 59 | `organismQuantityType` | record | count | sound | any case; `individual` leaves the count `NA`, counted |
| 60 | a quantity of 0 that is no count | record | detection | sound | probe: `rec_zero_quantity` 1 |
| 61 | `occurrenceStatus` | record, `default` | absence | sound | D:505-510; probe: a default `absent` beside a count stops |
| 62 | `occurrenceStatus` beside the count | one record | absence | sound | D:512-518; `present` with 0 is an absence by decision 7 |
| 63 | `scientificName` | record, `default` | taxon | sound | as written, decision 6 |
| 64 | `occurrenceID` | record | repeated ids, messages | sound | counted only |
| 65 | a term's address | `meta.xml` | which column is read | sound | R:62; probe: `https` reads, two tables called `Occurrence` stop |
| 66 | separators, line ends, header, prefix, encoding | `meta.xml` | the files | sound | probes give the same table: a prefix, `&#9;`, `&#10;`, `\r\n` stated on `\n`, windows-1252, `index="02"`, a `dateFormat` with a time |
| 67 | `settle()`: the first source whole | record, event row | D:369-371 | sound | probe: a record's whole pair over the row's half |
| 68 | `settle()`: a half in each, other halves | record, event row | D:370-371 | sound | probe: a record's minimum 5, the row's maximum 12: `NA` and 12, one source |
| 69 | `settle()`: a half in the first, none in the second | record, event row | D:371 | sound | probe: 5 and `NA`; half a position is no place |
| 70 | `settle()`: a term of no pair | record, event row | D:368 | sound | rows 50, 51 |
| 71 | `settle()`: rows with no record | event row | D:371 | sound | `lone` only, its own values |
| 72 | `settle()`: a record whose row has another date | record | D:359-365 | sound | `used` is `NA`, so nothing is taken; test of the two campaigns |
| 73 | `settle()` by a pair's one term named alone | record, event row | name, site | sound | probe: `event = "decimalLatitude"`, row half, record whole: the record's |
| 74 | `dwca_plain()`, the five numbers | name, `site` | R:381-384 | sound | probe: `150`, `150.0`, `1.5e2` one; `-0` and `0.0` one |
| 75 | `dwca_plain()`, any other number | name, `site` | R:382 | **finding 5** | probe |
| 76 | `dwca_plain()`, text in a number's term | name | R:383 | sound | probe: stops, not a number |
| 77 | `dwca_date_name()`, joined by digits | F, R, W | R:336-344 | sound | sweep; W then stops as two rows of one name |
| 78 | joined by instant, no offset given | F, R, W | R:334-344 | sound | sweep: always stops, on the clock or as two rows |
| 79 | joined by instant, an offset given | F, caller | R:334-344 | **finding 3** | probe |
| 80 | joined through a third spelling | F | R:340-344 | sound | probe: `10:20+10`, `00:20Z`, `00:20`: stops |
| 81 | `group`, the rest of the name | F | R:337, 351 | sound | tests; row `dwca-moment-alone` red |
| 82 | the spelling kept | F, R | R:371 | sound | the first, a record's before a row's; `drop` and `utc_offset` by another spelling stop |
| 83 | near: minute beside second | F, R, `"event"` | R:352-367 | sound | sweep: stops |
| 84 | near: a time beside a date alone or in an interval | F, R, `"event"` | R:353 | sound | sweep: stops |
| 85 | near: second beside fraction | F, R, `"event"` | R:349 | sound | sweep: stops; `.5` beside the next second is two |
| 86 | near: by offsets, the digits apart | F, `"event"` | R:346 | sound | probe: `10:20+10` beside `00:20:30Z` stops; no test reached it, finding 6 |
| 87 | near: times that touch and do not overlap | F | R:356-361 | sound | probe: `10:20Z` beside `10:21:00Z` is two |
| 88 | near: two intervals | F, R | R:352 | **finding 1** | sweep: 18 pairs of F, 18 of R either way round |
| 89 | near: two rows | W | R:362 | sound | sweep: two events; no test reached it, finding 6 |
| 90 | near: a record of a row with no date beside another's | record, row | D:416 | sound | `free` is by the row, and a row whose records have two names stops (probe of 24) |
| 91 | each record's own instant | F, `"record"` | R:345 | sound | two instants are two names by the rule the test pins |
| 92 | a record's instant beside a row's date | R, `"record"` | R:345 | **finding 4** | sweep: 77 pairs |
| 93 | a term of the name with no value | record, row | D:404-410 | sound | stops |
| 94 | no record, no event, a date in `event` | none | D:412-418 | sound | probe: stops, no event |
| 95 | digits apart, one side with no offset (`00:20` beside `10:20+10`) | record, event row | match | sound | cannot be known to be one: two events, `rec_event_other_date`, `rec_event_missing` and `rec_event_empty` count them |
| 96 | `dwca_floor()` at 60, 1, 0, `NA`, before 1970 | dates | R:324 | sound | probe: -30 to -60, 90.5 to 90 at 1 and kept at 0 |
| 97 | `dwca_floor()` of a date alone against a minute | record, event row | D:331-335 | sound | probe of 21 |
| 98 | `unit` of a time or a date | dates | R:289 | sound | probes of 16 to 21 |
| 99 | `unit` of an interval whose ends differ | dates | R:319 | **finding 2** | probe |
| 100 | `late`, the event to the minute or the second | record, event row | D:572 | sound | probe of 37; a date alone ends at the next midnight |
| 101 | `late`, the event to a fraction | record, event row | D:572 | sound | tests |
| 102 | `late`, the event's two ends unlike | record, event row | D:572 | **finding 2** | probe |
| 103 | `outside` at the start, by the record's unit | record, event row | D:573 | sound | probe: 10:00 in an event from 10:00:30 |
| 104 | `time` no earlier than `start` | record, event row | D:585 | sound | the same probe |
| 105 | `end` reaching the last record | record, event row | D:586 | sound where `late` is | row `dwca-minute-short` red; finding 2 where it is not |
| 106 | a record dated by the day in an event of hours | record, event row | D:572-573, 585 | sound | probe: in, no `time`, `end` not moved |
| 107 | `by_offset`, a record with no date | record, caller | D:345 | sound | probe: not flagged |
| 108 | `by_offset`, another event named | caller | D:431-432 | sound | test, `B`'s offset given |
| 109 | `by_offset`, `dates = "record"` | record, caller | D:573 | sound | probe: stops as outside, by the digits |
| 110 | counts 0 and 0.0; 0 and a cover of 5; 5 and 3 | one record | D:487-493 | sound | probe: 0; 0, by decision 8; 5, by decision 8 |
| 111 | `event_row` for a row read by its name | record, event row | D:267 | sound | round 3's finding 8; probe |
| 112 | `coreid` `1.0` beside `id` `1` | occurrence, event file | link | sound | ids are text: probe, `rec_event_missing`, `rec_event_empty` and `time_no_date` 1 each |
| 113 | every rule on the two published archives | both | all | sound | the comparison, run again |

## Findings

- **[severity: bug]** 1. R/records-dwca.R:352 — (Inside round 3's `dwca_date_name()`.) Two intervals of one event that no event row names are two events however they are written, so one drop is split where part of its records write the interval to the minute and part to the second. `y <- g[!d$wide[g]]` leaves every pair of intervals out of the comparison. Probe, occurrences alone, one `eventID` and place, `event = c("eventID", "eventDate")`:
  ```
  visit                                            start           taxon
  1:2020-03-01T10:00+10/2020-03-01T11:00+10        03-01 00:00:00  Aa
  1:2020-03-01T10:00:30+10/2020-03-01T11:00:15+10  03-01 00:00:30  Bb
  found: rec_event_empty (no event file), and nothing else
  pk_history_build(x, taxon = "Aa", visit = "visit"):  1  0
  ```
  The 0 is a false absence. A record and its event row written these two ways are one event, and `event = "eventID"` stops on two dates. Records of another campaign split the same way. So do an interval of days and one of hours inside it. The help page ("two names that may be one event, their dates one time written more and less finely") and `research/records.md` both say this stops, and the comment "Two intervals are two dates" says it does not. Two intervals written alike (`10:00/11:00` and `10:30/11:30`) are rightly two: compare the ends at the coarser of the two precisions, as the match at D:331-345 does, and for days beside hours ask whether one could be the other written less finely.
  - **Rule:** code-check.md "A fix lands in one of two callers that share a harness"

- **[severity: fragile]** 2. R/records-dwca.R:319 with R/pk_records_dwca.R:571-573, 586 and 331-335 — (Inside round 3's `unit`.) An interval has one `unit`, the coarser of its two ends, so an end written to the second is read as a minute wide where the start is to the minute. Probe, `dates = "record"`, event row `2020-03-01T10:00+10/2020-03-01T11:00:30+10`, records `2020-03-01T11:01:20+10`:
  ```
  row 10:00    / 11:00:30   read: end 01:01:20, time 01:01:20, no check
  row 10:00:00 / 11:00:30   STOP: 3 records are dated outside their events' `eventDate`
  ```
  The record is 50 seconds after the end, and the event's `end` is moved to it. An event from a minute to a date (`2020-03-01T10:00/2020-03-01`) takes a record of 00:00:30 the next day the same way. The help page says a time is as wide as it is written, and that a record outside its event's date stops. In the match, a record's `10:00/11:00:55` is taken as its row's `10:00/11:00:05`. Keep a unit for each end.
  - **Rule:** code-check.md "A proxy is not the property"

- **[severity: fragile]** 3. R/records-dwca.R:334-344, called at R/pk_records_dwca.R:416 — (Inside round 3's `dwca_date_name()`.) Names are joined by instant even where `utc_offset` is given, which sets the written offsets aside; the function never sees the argument. With `dates = "record"` nothing later stops it. Probe, two records with no row, `2020-03-01T10:20+10` and `2020-03-01T00:20Z`, `event = c("eventID", "eventDate")`, `utc_offset = 10`:
  ```
  visit                  start           end             time
  1:2020-03-01T10:20+10  02-29 14:20:00  03-01 00:20:00  02-29 14:20 and 03-01 00:20
  ```
  One event ten hours long, made because the two are one instant, and then dated as if they were not. Times with other digits are two events there. With `dates = "event"` the same pair stops, which is safe, but two rows of the event file ten hours apart by the caller's clock are also refused, as "more than one row", and `10:20+10` beside `00:20:30Z` as maybe one event. Where the event's offset is given, compare by the digits alone, here and in the near step at 346. Without one the join by instant has to stay: it is what makes the pair stop.
  - **Rule:** code-check.md "A fix lands in one of two callers that share a harness"

- **[severity: fragile]** 4. R/records-dwca.R:345 — With `dates = "record"` and `eventDate` in `event`, a record whose `coreid` is no row's is never compared with a row of its `eventID`, so it leaves that row a false empty drop. The comment's reason, that a time there is a record's and may be close to another's, holds between two records; a row's date is still an event's. Probe, row B `2020-03-01T10:20:30+10`, its fish under `coreid` `Q`, `eventID` `B`, `2020-03-01T10:20+10`:
  ```
  B:2020-03-01T10:20+10     Pagrus auratus  1
  B:2020-03-01T10:20:30+10  <NA>            0      <- the row
  ```
  A row's interval with the record inside it does the same. `dates = "event"` stops on both, and the same record under B's own id is read into B. `rec_event_missing` and `rec_event_empty` do count it, 1 each, so it is not wholly silent. Run the near step for a pair of a row and a record in either mode.
  - **Rule:** code-check.md "A fix lands in one of two callers that share a harness"

- **[severity: fragile]** 5. R/records-dwca.R:377, 381-384 with R/pk_records_dwca.R:17 — (Inside round 3's fix of its finding 7.) One number is one name for five terms only. `year`, `month` and `day` are Darwin Core's own numbers, and a natural name where `eventDate` is not usable. Probe, `event = c("month", "day")`, two records of one place and date, months `3` and `03`: visits `3:1` and `03:1`, both at `130.9_-12.5` on 1 March, nothing found. With an event file, row B of month `3` and its fish of no row with month `03` give `B:3` a false 0, counted by `rec_event_missing` and `rec_event_empty`. The help page says "`150.0` is `150`" of any term in `event`, which is not so of these, of `eventID` or of any other. Add the whole-number terms, or say which terms it holds for.
  - **Rule:** code-check-r.md "Cross-function consistency for label/string normalization"

- **[severity: bug]** 6. data-raw/recovery_mutate.R:9458, 9494, 9521 — Three of round 3's new rows go unnoticed at `3ec9810`, so the script exits 1. Each was planted in a copy of the commit and the reader's test file run: `dwca-moment-instants`, `dwca-near-rows` and `dwca-near-offsets`, 51 tests and 0 failures each. All three do change what is read, so the tests are weak, not the rows: without the first, `10:20+10` and `00:20Z` with `dates = "record"` are two events; without the second, two rows at `10:20Z` and `10:20:30Z` stop; without the third, `10:20+10` beside `00:20:30Z` is split in silence. An uncommitted edit of `tests/testthat/test-pk_records_dwca.R` was in the tree by the end of this review and adds the three cases. With that file all three rows are noticed.
  - **Rule:** code-check.md "Restore the bug and prove the guard fires"

## Checked and sound

- Mutation rows: 160 (`dwca-*` and `records-readers-missing`) each match their file once, change it and leave it parsing. I planted each in a copy at `3ec9810` and ran the reader's test file: 156 noticed, the three of finding 6 not, and `records-readers-missing` names another test file, which I did not run. Unplanted: 0 failures.
- The comparison script, run on the two published archives and the tables at `3ec9810`: exit 0, 2,922 drops and 33,850 rows, 567 and 4,002, 21 empty drops the tables lack, each with its cause. So no new stop refuses either archive. The committed log is of an earlier commit, and the session's notes list its re-run as owed after the last fix, so it is not a finding.
- Legitimate archives the new stops refuse: beyond finding 3, none found that has no way through. An archive of occurrences alone that dates some records by the day and others by the time, or some by an interval and others inside it, stops where `eventDate` is in `event`. The first reads with `event = "eventID"` and `dates = "record"`, where an `eventID` is one event. The second does not read until its dates are written one way, as the message says.
- Private text in the added lines: none found, searched for home paths, addresses and ports, e-mail addresses, remote-login commands and `name#N` references to other repositories. I did not search for bare names of private repositories.
- Not checked: the whole test suite, `R CMD check` and the built help page.
