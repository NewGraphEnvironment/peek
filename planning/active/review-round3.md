# Code-check round 3: the Darwin Core archive reader (#28), an enumeration

Reviewed at `b7d4f32`; the reader's two files are `37fb63f`'s. `D:` is `R/pk_records_dwca.R` and `R:` is
`R/records-dwca.R`, by line.

## Checklist read

- `code-check-python.md`: in full. The diff changes no Python.
- `code-check-r.md`: 41 of 144 headings read, 103 not. Read: Read-back shape must match write-back shape; A replacement function on an `xml_missing` node; A `data-raw/` script must load the source tree; `lintr` also resolves against the installed package; Tests that silently do not run; testthat counts an uncaught error under `error`; Base name shadowing; Cross-function consistency for label/string normalization; `$` on a list partial-matches; as.POSIXct on a Date; as.POSIXct on character; `nzchar(NA)`; `paste()` with a zero-length argument; `strsplit()` drops a trailing empty field; `identical()` on two reader results; Under `R CMD check`, tests run from a temp dir; CSV whitespace; `sort()` and `order()`; `identical(-0, 0)`; Inserting a helper between a roxygen block and its function; A library call that dispatches on a global option; `file(open = "wb", encoding = )`; `tryCatch(warning = )`; `match()` treats NA as a value; `as.integer("NaN")`; `expect_false(identical(x, y))`; `unlist()` prefixes a group's name; `tolerance` is RELATIVE; `[[` on a named ATOMIC vector; `data.frame()` recycles a scalar; `\<` and `\>`; Long non-ASCII text; `tempfile()`; Rscript reads a script as it runs; A `pkg::` call in a test; `c()` dispatches on its first argument; `c(name = x)`; `read.delim()` quotes by default; `tryCatch()` nests its handlers; `ifelse()` with an all-NA test; `sub()` takes one replacement.
- `code-check-shell.md`: 1 of 81 headings read (A value validated with one numeric grammar), 80 not. The diff holds no shell beyond a usage comment.
- `code-check-spatial.md`: 3 of 103 headings read, 100 not: An offset regex must be anchored to a time; A reader that accepts a UTC offset may not be applying it; A coordinate stored as an attribute.
- `code-check.md`: the prose of all 14 H3 under `## Mechanisms`, without the table rows, and 4 more (Do not edit files a long test run is reading; Documentation Staleness; An ordered dispatch; An assertion that matches an interpolated value): 18 of 39 headings, 21 not.

index, diff and changed files read from file

## The mechanism

**Whether two written values are one fact is decided again at each step, each with its own rule.** The steps are:
link, match to the event row, name, date, place, size, count. Each earlier finding is a pair of steps whose rules
differ, or one value put together from two sources. Rounds 1 and 2 fixed the step where each was seen. For a date,
three rules are left:

| step | digits alike, offsets not | minute beside second | second beside fraction | the caller's offset |
|---|---|---|---|---|
| match a record to its event row (D:316-359) | one date, clocks not settled: stop | one date | two dates | read: digits decide |
| name events by `eventDate` (D:409-415) | **two events** | **two events** | two events | **not read** |
| one date an event (D:542-551) | one date, two clocks: stop | two dates: stop | two dates: stop | read |
| a record inside its event, `dates = "record"` (D:560-576) | two clocks: stop | inside at the start, **outside at the end** | outside: stop | read |

## Enumeration

66 rows. "Stops" is sound: no table comes back. A probe is an archive of `helper-dwca.R` changed as said.

| # | field | sources | step | verdict | shown by |
|---|---|---|---|---|---|
| 1 | `id`, `coreid` | event file, occurrences | link | sound | D:303, exact text after trimming, `NA` matches nothing; `a` beside `A` gives an event of its own and `rec_event_missing` 1 |
| 2 | `id` | event file | one row an id | sound | R:227, stops |
| 3 | `id` written `NA` | event file, occurrences | link, name | sound | probe: stops, no `eventID` |
| 4 | `id` for an `eventID` left out | event file | name | sound | D:301-302; test "`event` names terms both files hold" |
| 5 | `coreid` of no row | occurrence | name by its own `eventID`, else the id | finding 8 | D:380-381; a row of that name is then read |
| 6 | `eventID` | record, event row | name | sound | D:377, the row's; `rec_event_other_id` counts the others |
| 7 | `eventID`, two rows alike | event file | one row a name | sound | D:199-203, stops |
| 8 | `parentEventID` | event file | parents left out | sound | D:305-306, against `eventID`, as the standard has it; a parent named by a core `id` that is not its `eventID` stays an empty event and is counted |
| 9 | `parentEventID`, a parent's other values | event file | blanked before they are read | sound | D:308-309 |
| 10 | `eventDate`, no value on one side | record, event row | match | sound | D:347, not another date; the filled one is used |
| 11 | `eventDate`, digits and offset alike, `:ss` or not | record, event row | match | sound | the sweep of pairs |
| 12 | `eventDate`, digits alike, offsets not, or one missing | record, event row | match | sound | D:350, stops unless an offset is given |
| 13 | `eventDate`, one instant in two zones | record, event row | match | sound | D:333; the row's clock is used |
| 14 | the same, `utc_offset` one number | record, event row, caller | match | sound | D:338-346, stops |
| 15 | the same, `utc_offset` by name | record, event row, caller | match | finding 6 | D:335-337, the name is the row's alone |
| 16 | `eventDate`, minute beside second | record, event row | match | sound | D:320-324 |
| 17 | `eventDate`, second beside fraction | record, event row | match | finding 4 | R:288, `minute` is the only precision kept |
| 18 | a fraction in two zones (`.1`) | record, event row | match by instant | sound | probe: one event |
| 19 | `eventDate`, a date alone beside a time | record, event row | match | sound | probe, both ways: stops as across |
| 20 | `eventDate`, an interval to the minute beside one to the second | record, event row | match | sound | probe: one event |
| 21 | `eventDate`, a date alone beside its whole day as an interval | record, event row | match | sound | probe: one event; the record's offset is not taken, and the clock reads as not known |
| 22 | `eventDate`, two dates | record, event row | match | sound | D:347, the row is not used; `rec_event_other_date` |
| 23 | `eventDate`, records of one event row | record, event row | name | sound | D:369-371, the row's spelling |
| 24 | `eventDate`, event row's empty | record | name | sound | two names for one row stop, D:422-426 |
| 25 | `eventDate`, `:ss` or not, or two zones | records with no row | name | sound | D:409-415; two zones then stop on the clock |
| 26 | `eventDate`, digits alike, offsets not, or one missing | records with no row | name | finding 1 | D:411-412 |
| 27 | the same, `utc_offset` given | records with no row, caller | name | finding 1 | D:409-415 never sees the argument |
| 28 | `eventDate`, minute beside second | records with no row | name | finding 1 | D:412 |
| 29 | the same three, records of another campaign | records whose row has another date | name | finding 1 | probe 3 there |
| 30 | `eventDate`, two rows of one id and one moment | event file | name | sound | they take one name, then stop at D:199 |
| 31 | `eventDate`, records under one name | records, event row | one date, `"event"` | sound | D:543-549, stops on any two spans |
| 32 | offset | records, event row | one clock | sound | D:529-538, stops; numbers compared, so `+9:30` is `+0930` and `Z` is `+00:00` |
| 33 | offset, an interval's two ends | record, event row | one clock | sound | R:308, stops |
| 34 | offset | caller over archive | date | sound | D:540 |
| 35 | `utc_offset`'s names, `drop` | caller | name | sound | D:186, R:359: a spelling not used in `visit` stops |
| 36 | `eventDate`, record to the minute at its event's start | record, event row | inside, `"record"` | sound | D:563, D:576 |
| 37 | `eventDate`, record to the second in its event's last minute | record, event row | inside, `"record"` | finding 5 | D:564 |
| 38 | `eventDate`, record to the second, event to a fraction of it | record, event row | inside, `"record"` | finding 4 | probe: stops |
| 39 | `eventDate`, event row's empty | records | `start`, `end`, `"record"` | sound | D:570-574, the records' first and last |
| 40 | `eventDate`, two records of a taxon at one instant | records | added | sound | D:222, by number, not by text |
| 41 | `eventDate`, a constant of `meta.xml` | `default` | match, name | sound | probe: as if in a column |
| 42 | `eventTime` | both files | not read | sound | D:468, counted |
| 43 | `decimalLongitude`, `decimalLatitude` | record, event row | place | sound | D:430-434, a whole pair from one source |
| 44 | the same, `150` beside `150.0` | records | place | sound | D:603, by number |
| 45 | the same, two places | records, event row | one place an event | sound | D:609, stops |
| 46 | the same, named in `site` | record, event row | place | finding 3 | D:443, a term at a time |
| 47 | the same, named in `event` | record, event row | name | finding 3 | D:369-371, a term at a time |
| 48 | the same, named in `event`, `150` beside `150.0` | records with no row | name | finding 7 | D:398, as text |
| 49 | `locality` and other text terms in `event` | records with no row | name | sound | as written, as `taxon` is; the two encodings of one accent are two names |
| 50 | the same, records of one event row | record, event row | name | sound | D:369-371, D:422 |
| 51 | terms in `site` | record, event row | place | sound but for 46 | D:363-366; two values in an event stop |
| 52 | a visit's name beside another's place | visit, terms | its own site | sound | D:614, stops |
| 53 | several terms joined to one name | terms | name | sound | D:417-421, stops |
| 54 | `minimumDepthInMeters`, `maximumDepthInMeters` | record, event row | `events` | finding 2 | D:455-456, a term at a time |
| 55 | `locality`, `samplingProtocol`, `eventID` | record, event row | `events` | sound | D:248-252, `NA` where records disagree |
| 56 | `sampleSizeValue`, `sampleSizeUnit` | record, event row, constant | effort | sound | D:436-440, whole from one source; a constant unit in the occurrences leaves the row's pair |
| 57 | the same, `60` beside `60.0`; `minute` beside `minutes` | records | one size an event | sound | by number: one size; units by text: stops |
| 58 | `individualCount`, `organismQuantity` | one record, two terms | count, absence | finding 9 | D:485, D:510 |
| 59 | `organismQuantityType` | record | count | sound | D:481-483, any case; another word leaves the count `NA`, counted |
| 60 | a quantity of 0 that is no count | record | detection | sound | `rec_zero_quantity` |
| 61 | `occurrenceStatus` | record, `default` | absence | sound | R:196-198, D:497-511; any case, another word stops, `NA` written out stops |
| 62 | `occurrenceStatus` beside the count | one record, two terms | absence | sound | D:505-510; `absent` with a count stops, and 0 is an absence by decision 7 |
| 63 | `scientificName` | record, `default` | taxon | sound | as written, by decision 6 |
| 64 | `occurrenceID` | record | repeated ids, messages | sound | counted only, no step joins by it |
| 65 | a term's address | `meta.xml` | which column is read | sound | R:62-63; `https` reads too. A row type is still read by its last part (R:38, R:77), and two called `Occurrence` stop |
| 66 | separators, line ends, header, prefix, encoding | `meta.xml`, `default` | the files | sound | probes: a namespace prefix, `&#9;`, `&#10;`, `\r\n` stated on `\n` lines, windows-1252, `index="02"`, a `dateFormat` with a time |

## Findings

- **[severity: bug]** 1. R/pk_records_dwca.R:408-415 — (Round 2 wrote this rule.) Where no event row names them, records of one drop are still split into two visits unless their dates are one moment with an offset on both, or on neither. The key is the moment in UTC and whether an offset is written, so three spellings that the match at 316-359 reads as one date are two names here: the same digits with two offsets, the same digits with an offset on some records only, and a time to the minute beside one to the second. `utc_offset`, which says the digits are the clock's, is not read by this step, so giving it does not join them. Each taxon that only one half has is then a non-detection in the other. `event = c("eventID", "eventDate")` is the key the help page recommends, and an archive that leaves the offset off part of its records is one of the two this reader was written for.

  Probe 1, occurrences alone, one `eventID` and place, `2020-03-01T10:20Z` with taxon Aa and `2020-03-01T10:20` with Bb, `utc_offset = 10`:
  ```
                visit    site               start taxon detected utc_offset
  1:2020-03-01T10:20Z 150_-20 2020-03-01 00:20:00    Aa        1         10
   1:2020-03-01T10:20 150_-20 2020-03-01 00:20:00    Bb        1         10
  found: rec_event_empty (no event file), and nothing else
  pk_history_build(x, taxon = "Aa", visit = "visit"):  0  1
  ```
  One start, one place, one clock, two visits, and a false 0. `10:20Z` beside `10:20+10` with `utc_offset = 10` gives the same. With no offset given both pairs are split too, where `event = "eventID"` stops on "more than one clock".

  Probe 2, `10:20Z` beside `10:20:30Z`: two visits; `event = "eventID"` stops on two dates.

  Probe 3, an archive of events, two records under A's id dated `2020-05-01T10:20Z` and `2020-05-01T10:20`, A's row in March, `utc_offset = 10`: two visits in May at one instant. `rec_event_missing` counts 2 where the archive lacks one row.

  Name by the rule the match uses: the digits where the offset is given; where it is not, the same digits on two clocks stop.
  - **Rule:** code-check.md "A fix lands in one of two callers that share a harness"

- **[severity: fragile]** 2. R/pk_records_dwca.R:455-456 — A depth range is made of a record's half and its event row's. Round 2 made the sample size one pair, and `coordinate()` does so for a place; the two depths are still filled a term at a time. Probe, event row 10 to 12, its records `minimumDepthInMeters` 30 and no maximum: `attr(x, "events")` gives `depth_min_m` 30, `depth_max_m` 12, which neither file says. The help page offers these columns as covariates.
  - **Rule:** code-check.md "A fix lands in one of two callers that share a harness"

- **[severity: fragile]** 3. R/pk_records_dwca.R:441-444, 369-371 — A place is made of two halves where the caller names the coordinates. "A place is one pair" (429) holds for the default only. Probe, event row 150, -20, its records `decimalLongitude` 151 with no latitude, `site = c("decimalLongitude", "decimalLatitude")`: site `151:-20`. The default gives `150_-20`. The same in a name: a row with longitude 150 and no latitude, its records at 151, -21, `event = c("decimalLongitude", "decimalLatitude")`: visit `150:-21` at site `151_-21`.
  - **Rule:** code-check.md "A fix lands in one of two callers that share a harness"

- **[severity: fragile]** 4. R/records-dwca.R:288, 316-317 with R/pk_records_dwca.R:319-324 — (Round 2 wrote `minute`.) A time to the second beside one with a fraction is the case round 2 fixed for the minute, one precision down. Fractions are a form the reader takes. Probe, A's row `2020-03-01T10:20:30.5+10`, its records `2020-03-01T10:20:30+10`, `event = c("eventID", "eventDate")`:
  ```
  visit                        site                       detected
  A:2020-03-01T10:20:30+10     A:2020-03-01T10:20:30+10   0, 1
  A:2020-03-01T10:20:30.5+10   150_-20                    0      <- a false empty drop
  ```
  The fish lose their place. `rec_event_other_date` 3, `rec_event_missing` 1 and `rec_event_empty` do count it. With `event = "eventID"`, or `dates = "record"`, it stops. The sweep in the tests says it reads "every way" the two can write a date, and none of its nine forms has a fraction.
  - **Rule:** code-check.md "A fixture that cannot reach the failure mode"

- **[severity: fragile]** 5. R/pk_records_dwca.R:562-576 — (Round 2 wrote `first`.) With `dates = "record"` a time to the minute is read as its whole minute at the event's start, not at its end. So an event dated to the minute refuses its own records to the second. Probe, records `2020-03-01T10:20:30+10`, the event row `2020-03-01T10:20+10`, and again with the row `2020-03-01T10:00+10/2020-03-01T10:20+10`: both stop, `3 records are dated outside their events' eventDate`. With `dates = "event"` the first pair is one date. The table would not be wrong, so "What stops the read: Only what would make the table wrong" is not true of it. If it is read, `end` has to reach the record, since `pk_records_check()` holds `time` within it.
  - **Rule:** code-check.md "A fix lands in one of two callers that share a harness"

- **[severity: fragile]** 6. R/pk_records_dwca.R:335-337 — (Round 2 wrote `given`.) The stop on a date matched only by its offsets is missed where `utc_offset` is given by name and the event row leaves a naming term empty. `row_name` is built from the row alone, and the visit takes that term from its records (`name()`, 369-371). Probe, `event = c("eventID", "locality")`, A's row with no locality and `2020-03-01T10:00:00+10:00`, its records `reef` and `2020-03-01T00:00Z`:
  ```
  utc_offset = 8               STOP: 3 records and their event rows agree on a time only by the offsets ...
  utc_offset = c("A:reef" = 8) A:reef starts 2020-03-01 02:00:00, no stop, no check
  ```
  Both files say 00:00 UTC. Look the offset up by the name the visit gets.
  - **Rule:** code-check.md "One fact derived twice"

- **[severity: fragile]** 7. R/pk_records_dwca.R:389-407 — A number that names an event is compared as text, where the same number as a place is compared as a number (603). An archive of occurrences with no `eventID` is naturally named by place and date. Probe, `event = c("decimalLongitude", "decimalLatitude", "eventDate")`, one drop written `150` and `150.0`: visits `150:-20:2020-03-01` and `150.0:-20:2020-03-01`, both at site `150_-20` with one start, and no check says so.
  - **Rule:** code-check-r.md "Cross-function consistency for label/string normalization"

- **[severity: fragile]** 8. R/pk_records_dwca.R:260, 265 with 380-381 — `rec_event_missing` counts an event whose row was read. An occurrence whose `coreid` is no row's is named by its own `eventID`. Where a row has that name, the two are one visit, and its place and date are the row's. Probe, records with `coreid` `Q` and `eventID` `B`: visit B at B's place and date, and the check says `1 of 1 events with records: B`, "no event row of their own". The help page's "An occurrence belongs to the event row whose id it carries" does not say a name joins them too. The table is right; the count is not.
  - **Rule:** code-check.md "A proxy is not the property"

- **[severity: fragile]** 9. R/pk_records_dwca.R:485, 510 — A record whose two counts disagree, 0 and some, is an absence. Probe, `individualCount` `0`, `organismQuantity` `5` of `individuals`, status `present`, on both records of A: `detected` 0, `count` 0, nothing found. Decision 8 reads `individualCount` first, so the code follows the plan. It is reported because the result is an absence made from a record that says 5 twice over, where `absent` with a count above 0 stops as the same contradiction.
  - **Rule:** code-check.md "A guard that fails toward pass"

- **[severity: fragile]** 10. R/pk_records_dwca.R:64-66, 88-97 — Two sentences of the help page are narrower than the code. "`start` and `end` are then the event file's interval, or with no event file the first and last of the event's records": an event file whose row has no date, or no row for the event, gives the first and last too (570-574; probe, A's row undated). "What stops the read: Only what would make the table wrong" lists the stops, and lacks the two on clocks: times of one event on two clocks (532), and a date matched only by offsets `utc_offset` sets aside (339). The second is named nowhere on the page.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

## Checked and sound

- Mutation rows: the 146 `dwca-*` rows and `records-readers-missing` each match their file once, change it and leave it parsing. The session's own log has 146 of the 147 noticed at `37fb63f`. I planted the last, `dwca-minute-all`, in a copy of `b7d4f32`: 12 failures, and none unplanted. I did not run the other rows again.
- The comparison script can fail: its expected side is read by `read.delim()`, and its excuse for an extra empty drop looks at the date. I did not run it. The committed log is still of `dede4f3`; the session's notes list its re-run as owed after the last fix, so it is not a finding.
- Private text in the added lines: none found, searched for home paths, addresses and ports, e-mail addresses, remote-login commands and `name#N` references to other repositories. I did not search for bare names of private repositories.
