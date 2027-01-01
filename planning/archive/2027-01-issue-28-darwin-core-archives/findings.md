# Findings — Read the fish camera sets into detection records (#28)

## What the sources hold

Read on 2026-12-31 from the published files, with base R and readxl.

**First Darwin Core archive (AIMS BRUVS, v1.11).** Occurrence core, tab-separated, no quotes; 33,851
records, all `present`, all counted in `individuals`, no `eventID`.

- The drop is `occurrenceID` without its last `_` part: 2,922 drops at 2,888 places. 32 places have
  more than one drop (66 drops), and 5 drops share a place and a day with another, so place and day
  do not name a drop.
- `eventDate` is per record: a drop's records span up to an hour. Offsets: `+10:00` on 28,520, `+9:30`
  on 492, none on 4,839; never two in one drop.
- One pair of records repeats a taxon at one second of a drop (counts 1 and 3); 345 repeat a taxon in
  a drop at different times.

**Second (GlobalArchive South-west Corner, v1.6, CC-BY-NC, so never shipped as an example).** Event core with Occurrence and
measurement extensions; 639 events, 43,049 occurrences, all `present`, all `individuals`.

- `collectionCode` is the campaign (five). 514 `eventID`s in the occurrences are 567 drops by campaign
  and id, each with one date and one place (566 places).
- 3,261 occurrence rows link to an event row of another date. 74 of the 567 drops have no event row at
  their own date: the event file keeps one row an id, so empty drops may be lost from it too, and
  nothing in the archive can say.
- 146 event rows match no occurrence by id and date: 125 whose id no occurrence has (two of them
  "failed") and 21 whose id another campaign's drop used. So 144 empty drops, where the current
  converter finds 123.
- Every date ends in `Z` with hours 06 to 15, and seconds equal minutes in all 639: local clock times.
- `scientificName` carries its author whether or not `scientificNameAuthorship` is filled (23,713 of
  43,049): 154 names as written, 217 once the author is taken off by that column.
- `sampleSizeValue`, `samplingProtocol` and `parentEventID` are empty in both archives.

**Weir (hourly counts).** 89,280 rows: 5,952 hour slots of 15 count codes, no repeats.

- 2,520 rows are dated 2021-02-21 to 02-27 (1,500 fish, 672 `NA`); the rest of 2021 is 06-18 to 07-20.
- Without them 5,784 slots on 241 days, each day with all 24, no gap within a season. 116 slots have
  every code `NA`: outages.
- 17 species-seasons are `NA` in every hour the others were counted: Burbot, Dolly Varden, longnose
  sucker and round whitefish in 2018, 2019, 2021 and 2023, unidentified whitefish in 2018. **Chinook is
  `NA` in 9 working hours of 2021**, so an `NA` is not always a whole season.
- Hour labels: `2400-0059` is 00:00, and `0400-0559` is 04:00 (the metadata says so).

**Underwater camera trap (workbook, three sheets).** 21,789 video rows, six devices in one pond, 81
working windows of 3 to 137 hours, one a device and session.

- `VideoDateHour` is text (`dd/mm/yyyy hh:mm:ss`) on 17,207 rows and an Excel serial day on 4,582. Both
  read as written agree with the sheet's own `YEAR_DAY` on every row, so no day and month are swapped.
- 11,019 rows are `Unannotated`, in all 81 windows (2% to 100% of a window's rows); 6 windows have no
  annotated animal. 100 rows are `False triggering`.
- Of 10,670 rows naming an animal, 4,585 repeat a taxon in one second of a window, and 4,012 of them
  repeat the whole row.
- 29 rows are before their window and 34 after; 19 of those are inside its last written minute.
- The operating-day sheet's 165 device-days all lie in the windows, which cover 323.

## Drafts of the two issues decision 1 would file

### Read a weir's hourly video counts into detection records

**If we do it:** hourly counts at a weir become detection records in which an hour the feed was down is
not a zero. **If we never do:** a converter writes them as pictures, and an outage and a species nobody
counted both read as nothing seen.

Decisions, moved from #28 (owner, 2026-11-16 and 2026-11-27): the hour is the `replicate`, the season
the `visit`, an outage hour has no row, and a species not counted gets `NA` rows; the hours are local
time and the reader moves them to UTC; the 2,520 rows dated 2021-02-21 to 02-27 are left out and
reported as a check of their own (the dates, the count, the season they fall outside, and that 07-21
to 07-27 is the likely intent), the help page says how to read the checks and how to correct the dates
before reading once the data holder confirms them, a test on made-up rows holds the count, and the
reader moves nothing.

To plan for: an `NA` can be some hours and not a season (Chinook, 9 hours of 2021), so the rule is
"`NA` where another species was counted that hour", never "`NA` all season", and `research/records.md`'s row for the weir, which says "that season", is corrected; the two odd hour labels;
hours are in daylight time (UTC-8). For the gate: the reader's name.

### Read an underwater camera trap's workbook into detection records

**If we do it:** a camera trap that records video in a pond becomes detection records, with the hours it
worked as its effort. **If we never do:** a converter counts whole days and drops the videos nobody
annotated without saying so.

Decisions, moved from #28 (owner, 2026-11-16 and 2026-11-27): the table is fixed, times are UTC, the
dataset is published, and it gets a reader of its own.

To plan for: its mapping is written in `research/records.md` first; the device is the `site` and its working window the `visit`; dates in two forms in one
column; whole rows repeated; videos a few minutes outside their window. For the gate: the reader's
name; whether a reader opens a workbook, unless #27 has answered it; and what a video nobody annotated
means for a species not seen: every one of the 81 windows has some, so calling each such window
unknown leaves no absences at all.

## Issue context

**If we do it:** video counts at a weir, baited underwater video and an underwater camera trap become detection records without passing through a camera-trap platform's format. **If we never do:** three converters keep writing four-table bundles that only the course's code reads.

## Problem

`andreafsky_to_wi.R`, `bruv_to_wi.R` and `lhoste_to_wi.R` in the first-user repo convert three published fish datasets into Wildlife Insights tables (`write_wi()`), so the course's chapter can run on them. The detour loses what those tables cannot say: an hour the video feed was down, and a species nobody counted that season.

## Proposed Solution

Readers in the `records` family that go from each source's files to the detection-record table.

## Decisions

Settled at #2's gate (owner, 2026-11-16):

- **The table is fixed** (`research/records.md`). For hourly counts the hour is the `replicate`, an outage hour has no row, and a species not counted in a season gets `NA` rows.
- **Times are UTC.** The weir's hours are local time; the reader moves them.
- **All three datasets are published.**

Decided at this issue's gate (owner, 2026-11-27):

1. **A Darwin Core archive reader, and one reader each for the weir and the underwater camera traps.** The archive reader takes both baited-video sets and any survey published in that form; writing Darwin Core out stays with #5.
2. **The 2,520 rows dated 2021-02-21 to 02-27 are left out and reported, made easy to find and fix:** the reader's checks attribute names them as a row of their own (the dates, the count, the season they fall outside, and that 07-21 to 07-27 is the likely intent), the help page says how to read them back (`attr(x, "checks")`) and how a user who confirms the dates with the data holder would correct them before reading, and a test holds the count. Nothing is moved by the reader.

## Plan

1. Tests first, on a few rows per source.
2. The three readers.
3. Compare against the current tables for each set, and explain every difference.
4. Guards shown red.

Relates to #2, #5, the first-user repo's issue 43

Move 24 of `planning/backlog.md`: read batch 29 there before planning.

## Learned in the build

- **A text file's line ends are part of what `meta.xml` claims.** With a header passed over, a file cut at the wrong
  line end is all header, and a reader of events then writes every one as an absence.
- **A name built from two files takes one file's word.** Where a record's own value came first, one event became two.
- **Two written offsets can disagree about one moment,** so a match tries the digits and the instant, and what
  neither settles is refused.
- **R drops a byte-order mark itself in a UTF-8 session,** and `scan()` turns a carriage return inside quotes into a
  line feed, so a guard on either shows red only where the field is quoted.
- **`is.na()`-first `ifelse()` with a scalar test returns one value,** so a mutation row written that way crashes and
  reads as noticed: run a new row's planted code once and read what it returns.
