# Code-check round 5: the Darwin Core archive reader (#28), ended by enumeration

Reviewed at `aabd2a7`. `D:` is `R/pk_records_dwca.R` and `R:` is `R/records-dwca.R`, by line.

## Checklist read

- `code-check-python.md`: in full. The diff changes no Python.
- `code-check-r.md`: 15 of 144 headings read, 129 not. Read: `$` on a list partial-matches; `ifelse()` with an all-NA test; `strsplit()` drops a trailing empty field; `match()` treats NA as a matchable VALUE; `sort()` and `order()` collate by `LC_COLLATE`; Cross-function consistency for label/string normalization; `paste()` with a zero-length argument; A `data-raw/` script must load the source tree; A replacement function on an `xml_missing` node; `tryCatch(warning = )` DISCARDS the value; Verify a float-formatting fix in its consumer; `tolerance` in testthat is RELATIVE; Tests that silently do not run; testthat counts an uncaught error under `error`; Long non-ASCII text.
- `code-check-shell.md`: 1 of 81 headings read (A value validated with one numeric grammar), 80 not.
- `code-check-spatial.md`: 3 of 103 headings read, 100 not: An offset regex must be anchored to a time; A reader that accepts a UTC offset may not be applying it; A coordinate stored as an attribute.
- `code-check.md`: the prose of all 14 H3 under `## Mechanisms`, without the table rows, and 3 more (Documentation Staleness; An ordered dispatch; An assertion that matches an interpolated value): 17 of 39, 22 not.
- In the sections read by heading, the evidence blocks were mostly left out.

index, diff and changed files read from file (of the index, lines 1 to 600 whole and the headings after them; of the diff, the new mutation rows by script, not by eye)

## Result

One mechanism still gives a wrong table, and it is in round 4's fix: an offset given **by name** (finding 1). Every
wrong table in this round's runs is that one. With a trial fix in a copy, the same four seeds gave none.

## Findings

- **[severity: bug]** 1. R/records-dwca.R:346 and 369, with `given` at R/pk_records_dwca.R:417-421 — (Round 4's fix wrote this: `given`, in `dwca_date_name()`.) Where `utc_offset` names one event, that event's offset becomes `NA` in the join by instant, and it then joins nothing by instant and is compared with nothing by instant. Its clock is known, though: it is the one the caller gives. So one drop whose records are written in two true zones is split in two, silently. The read's own message leads there. Occurrences alone, one `eventID`, `event = c("eventID", "eventDate")`, records at `2020-03-01T10:20+10` and `2020-03-01T00:20Z`, which are one instant:
  ```
  no utc_offset:  STOP: 1 event holds times on more than one clock, for example 1:2020-03-01T10:20+10 ...
                  Give the clock they were written on in `utc_offset`.
  utc_offset = c("1:2020-03-01T10:20+10" = 10):
  visit                  start                taxon  count  utc_offset
  1:2020-03-01T10:20+10  2020-03-01 00:20:00  Aa     1      10
  1:2020-03-01T00:20Z    2020-03-01 00:20:00  Bb     2      0
  ```
  Each fish is then absent from the other half. With an event file, a record of no row (`coreid` `Q`, `eventID` `B`, `00:20Z`) beside B's row (`10:20+10`), B's offset given by name:
  ```
  B:2020-03-01T00:20Z    Pagrus auratus  1
  B:2020-03-01T10:20+10  <NA>            0      <- a false empty drop
  ```
  `rec_event_missing` and `rec_event_empty` count that one, 1 each. In the first case nothing but `time_offset_longitude` shows. `dates = "record"` does the same. So does a time half a minute off, `00:20:30Z`, which stops as "Two names may be one event" until the offset is named. The offset given was the one the archive writes, or 10 where it writes none, so the caller said nothing false.
  - How often: 23 of 12,168 random archives, all with `utc_offset` by name (the 22 I printed each have two true zones), and 0 with one number or none. In the sweep below, 76 of 232 reads that could be one event were two.
  - Trial fix, in a copy: let `given()` return the caller's hours, and use them in place of the written offset (`hours` the caller's where given, else the archive's) instead of `NA`. The reader's tests pass, the random archives give 0 wrong in 12,168, and the sweep's 76 falls to 4, each a date with no time.
  - It is not enough for `dates = "record"`. There the pair is joined, then both are read on the caller's clock, and the event is ten hours long, which is round 4's finding 3 again. That mode needs the stop `by_offset` gives a record and its row: names joined only by offsets, one of which the caller's sets aside.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** 2. R/pk_records_dwca.R:578-584, with the messages at 354-357, 545-551 and 561-562 — A legitimate archive no argument can read: an event file that dates each drop by when it **began**, one time and no interval, with records that each have their own later time. The time is taken as the event's whole length. Row A `2020-03-01T10:00+10`, records 10:12:05, 10:30 and 10:31:
  ```
  event = "eventID"                 STOP: more than one `eventDate` ... add a term to `event`, such as "eventDate";
                                    where each record has its own date, read it with `dates = "record"`.
  the same, dates = "record"        STOP: 4 records are dated outside their events' `eventDate`
  c("eventID", "eventDate")         7 events for 3 drops: each record a drop, and A, B and C each read as empty
  c("eventID", "eventDate"), record STOP: dated outside
  ```
  The first message offers two ways. One stops, and the other gives the 7 events, with A and C falsely empty (`rec_event_other_date` 4, `rec_event_missing` 4, `rec_event_empty` 3). Decision 5 says `start` and `end` are "the event row's interval where it has one". A start time alone is no interval, and a test pins the stop (an event at 10:19, its record at 10:20:30), so what to do is the owner's to settle: read such a row as the start and let the records give the end, or say on the help page that such an archive is not read.
  The same dead end with `dates = "record"`: a row's interval in `+10` and its records in `Z`, both true. The message says to give the clock in `utc_offset`; 10 and 0 each then stop as "outside". `dates = "event"` reads two zones as one instant.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** 3. data-raw/records_dwca_random.R:2-3, 88-105 — The header says "a moved time fails". `agrees()` reads only each event's `start`, so a moved `time` or `end` passes. Two defects, each planted in a copy and run with seed 11 and 1,500 archives:
  ```
  every record's `time` set to its event's start   1121 archives, 684 read as they are, 437 stopped, 0 wrong, exit 0
  every event's `end` an hour late                 1121 archives, 684 read as they are, 437 stopped, 0 wrong, exit 0
  ```
  Both are the unplanted run's numbers. It also leaves unread the offset, `n_records`, and the place and date of an empty drop. It counts any `chk` error as a stop, so a table `pk_records_check()` refuses would be one too; none of my runs met that. And it never draws an offset by name, which is why it did not find finding 1. What it never draws is in the second table below.
  - **Rule:** code-check.md "A guard that fails toward pass"

- **[severity: fragile]** 4. R/pk_records_dwca.R:471 — **Contrived: needs a `:` inside two site terms.** Terms joined into a name are checked for two events under one name (D:425-429), and terms joined into a site are not. `site = c("locality", "locationID")`, `a:b` with `c` and `a` with `b:c`: both are site `a:b:c`, two places read as one site visited twice, with nothing found.
  - **Rule:** code-check.md "A fix lands in one of two callers that share a harness"

## Enumeration

### 1. Round 4's rows again

47 of its 113 rows were walked: each with a finding, and each whose code round 4's fixes changed (rows 16, 17, 19 to 21, 24 to 30, 36 to 38, 46, 48, 74 to 92 and 96 to 106). The other 66 were not walked again.

The sweep behind most of them: 15 spellings of a date (times to the minute, second and fraction, three offsets and none, a date alone, four intervals), every ordered pair, as two records with no row (F), a record of no row beside a row of its name (R) and two rows (W), in both modes, with no offset, 10, and the first name's own offset by name: 3,780 archives. Each was held to an overlap typed from the digits and offsets, by digits or by instant.

| could they be one event? | shape, `dates` | offset | one | stop | two |
|---|---|---|---|---|---|
| yes | F, `"event"` | none / one number / by name | 2 / 12 / 12 | 108 / 66 / 66 | 0 / 0 / **38** |
| yes | R, `"event"` | none / one number / by name | 2 / 12 / 0 | 108 / 66 / 78 | 0 / 0 / **38** |
| yes | R, `"record"` | none / one number / by name | 2 / 12 / 0 | 108 / 66 / 88 | 0 / 0 / **28** |
| yes | F, `"record"` | none / one number / by name | 2 / 12 / 12 | 74 / 42 / 60 | 34 / 24 / 44, two instants by rule, and finding 1 in the last |
| no | F and R, `"event"` | all three | 0 | 0 | 652 |

| rows of round 4 | place | verdict now | shown by |
|---|---|---|---|
| 16, 17 | minute beside second, second beside fraction, record and row | sound | the reader's tests; a second in an event at a fraction |
| 19, 21 | a date alone beside a time, and beside its whole day | sound | probes, to the minute and to the second: one event on the row's clock |
| 20, 99 (finding 2) | an interval whose ends differ in precision, in the match | sound | `10:00/11:00:55` beside `10:00/11:00:05`: stops; `dwca-minute-ends` red |
| 24, 90 | a row with no date | sound | its records' date is used; two spellings of it stop |
| 25 to 27 | `:ss` or not, two zones, offset given as one number | sound | sweep F |
| 28, 29, 88 (finding 1) | two intervals written more and less finely | sound | `10:00/11:00` beside `10:00:30/11:00:15` stops, days beside hours stop, `10:30/11:30` is two |
| 30, 89 | two rows of one id | sound | sweep W: one moment stops, two times are two |
| 36 to 38, 100, 101, 103 to 106 | a record at its event's first or last minute, second or fraction | sound | probes: 10:00 in from 10:00:30; `.4` in and `.6` out of an end at `.5`; a date in an event of hours |
| 102 (finding 2) | `late`, the two ends unlike | sound | end 11:00:30: 11:00:30 in, 11:00:31 and 11:01:20 stop; a date as the end: 00:00:30 next day stops |
| 46, 48, 74 to 76 (finding 5) | numbers in `site` and in a name | sound for the terms the help page lists | `3` and `03` are `3`; `1st` stays; `1.5e2` and `-0` |
| 77, 78, 80, 82, 83 to 87 | joined, and near, with no offset or one number | sound | sweep; a third spelling stops; `10:20Z` beside `10:21:00Z` is two |
| 79 (finding 3) | joined by instant, an offset given | sound for one number, **finding 1** by name | sweep, random archives |
| 81 | the rest of the name | sound | random archives, ids reused and not |
| 91 | each record's own instant | sound | sweep F, `"record"` |
| 92 (finding 4) | a record of no row beside a row, `"record"` | sound with no offset or one number, **finding 1** by name | sweep R |
| 96 to 98 | `dwca_floor()` and the units | sound | -30 to -60, 90.5 to 90 at 1 and kept at 0, `NA` kept |

### 2. What the random script never draws

An extended copy, in my own folder, holds every column of the table and of `events` to the truth, in four seeds: 12,168 archives, 7,438 read as they are, 4,707 stopped, 23 wrong. Each read archive is read again with one event in `drop`, and the rest must not change.

| combination | read right | stopped | wrong |
|---|---|---|---|
| `utc_offset` by name | 1,513 | 989 | **23**, all finding 1 |
| `utc_offset` one number | 2,590 | 584 | 0 |
| no `utc_offset` | 3,335 | 3,134 | 0 |
| offsets of -3:30, each written three ways | 1,480 | 977 | 8, finding 1 |
| offsets of -8 | 1,465 | 901 | 7, finding 1 |
| offsets of +9:30, each written three ways | 1,431 | 979 | 3, finding 1 |
| `Z` that is true | 1,568 | 801 | 0 |
| drops of one day, as near as 50 minutes | 3,157 | 1,718 | 10, finding 1 |
| `dates = "record"`, records at instants inside their row's interval | 3,034 | 1,115 | 0 |
| an event named by `eventID` and `locality` | 2,699 | 1,512 | 0 |

Every archive also drew these, with no other wrong table: absences by status, by a count of 0 and by both; taxa repeated in a drop, counts added up or unknown; a count in `organismQuantity`; depths, sample sizes and localities left empty on a record, whole or by half; `site` by coordinates, by `locality`, by two terms; empty drops with `empty` either way; records under another drop's id or under none; comma and tab, quoted and not; `drop`.

Of 3,026 archives in one seed, no archive written in one true offset, no time cut short, was refused, but for an offset given under a spelling that is not the event's first, which the help page says.

Not drawn by it either: an event row dated by one time with later records (finding 2), a parent event, `event` as a function.

### 3. Legitimate archives refused with no way through

| archive | what it says | way through |
|---|---|---|
| a drop dated by its start alone, its records later | stops in `"record"`; in `"event"` stops or splits | none, **finding 2** |
| a row in one zone and its records in another, each record its own instant | stops on two clocks, then as outside | none, finding 2; a stop by decision 3 |
| a row dated by the local day, records in `Z` the evening before in UTC | stops as outside, or as inside or across | none but editing the file. The stop is right: nothing says what clock the day is on |
| one event with records dated by a year or a month | not a date the reader reads; `drop` cannot leave it out, since dates are read first | none, by decision 5 |
| an id used by two campaigns, each record its own instant | stops as outside | none with `dates = "record"`, as the help page says |
| two drops of one id, one starting the minute the other ends, both intervals | stops as across | none by the date; `locality` in `event` does not help, since the match is by id. Contrived |
| a span over a change of clocks (`-08:00` to `-07:00`) | stops on two clocks | `utc_offset`, an hour out at one end; decision 3 |

## Checked and sound

- Mutation rows: all 166 match their file once, change it and leave it parsing, and no id repeats. The 18 that are new or changed since round 4 were each planted in a copy and the reader's test file run: all 18 turned it red. Unplanted: 0 failures in 53 tests, in Tokyo's time zone too.
- `data-raw/records_dwca_random.R` at this commit: seeds 11 and 12, 0 wrong, exit 0.
- The help page, `NEWS.md` and `research/records.md` against the code: beyond findings 1 and 2 and the two zones of one instant (read as one, by the row's clock), no sentence found that the code does not do.
- Private text in the added lines: none found, searched for home paths, addresses, e-mail addresses, remote-login commands and `name#N` references to other repositories. I did not search for bare names of private repositories.
- Not checked: the whole test suite, `R CMD check`, the built help page, and `records_dwca_compare.R` on the published archives, which I did not run again after round 4's fixes.
