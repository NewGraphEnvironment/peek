# Findings — Read an underwater camera trap's workbook into detection records (#194)

## Issue context

**If we do it:** a camera trap that records video in a pond becomes detection records, with the hours it worked as its effort. **If we never do:** a converter counts whole days and drops the videos nobody annotated without saying so.

## Problem

A published dataset from an underwater camera trap (six devices in one pond, 2019) is one Excel workbook of three sheets: 21,789 video rows in 81 working windows of 3 to 137 hours. The first-user repo turns it into camera-trap tables to read it, which hold neither the hours a device worked nor the videos nobody looked at.

## Proposed Solution

A reader in the `records` family that goes from the published file to the detection-record table.

## Decisions

Moved from #28 (owner, 2026-11-16 and 2026-11-27):

- **The table is fixed** (`research/records.md`).
- **Times are UTC.**
- **The dataset is published.**
- **The underwater camera traps get a reader of their own.**

## To plan for

Measured on the published file, 2026-12-31:

- Its mapping is written in `research/records.md` first: the device is the `site` and its working window the `visit`.
- **Dates come in two forms in one column:** text (`dd/mm/yyyy hh:mm:ss`) on 17,207 rows and an Excel serial day on 4,582. Read so, both agree with the sheet's own day of the year on every row.
- **Whole rows repeat:** of 10,670 rows naming an animal, 4,585 repeat a taxon in one second of a window, and 4,012 of them repeat the whole row.
- 29 rows are before their window and 34 after; 19 of those are inside its last written minute.
- The operating-day sheet lists 165 device-days, all inside the windows, which cover 323.

## Open for the gate

1. The reader's name.
2. ~~Whether a reader opens a workbook or is given a table already read.~~ Answered on #27 (owner, 2027-01-01): a reader opens a workbook, with readxl as an optional package.
3. What a video nobody annotated means for a species not seen. 11,019 rows are `Unannotated`, and every one of the 81 windows has some, so calling each such window unknown leaves no absences at all.

Split from #28 (move 24 of `planning/backlog.md`) at its plan gate, 2027-01-01. Relates to #2, #27, #28.

Move 35 of `planning/backlog.md`: read batch 41 there before planning. After move 22 (#27), whose readers open a workbook the same way.


## What the published workbook holds

Measured 2026-12-31 on `UCT_Bascharage_2019_FullDataset.xlsx` (Zenodo 15591408, CC-BY 4.0, 1,806,164
bytes) with readxl 1.5.0. `readxl` reads it in 0.5 s and `pcr_workbook_read()` in 1.6 s.

- **Sheets:** `UCT_Full_Dataset` (21,789 rows, 24 columns), `UCT_CMR_Full_Operating_Day_GCN` (808 rows,
  individuals caught again), `UCT_Full_Operating_Day` (6 devices by day of the year, 1 where it worked).
- **Columns of the first:** Site_Name, Scheme_Name, Device_ID, Camera_Type, StartSurveyDate,
  EndSurveyDate, StartWorkingSurveyDate, EndWorkingSurveyDate, VideoDateHour, YEAR_DAY, YEAR_WEEK,
  Timetable_DAY, ClasseName, SubclasseName, OrderName, FamillyName, GenusName, SpeciesName,
  spDetReliability, Sex, Number, NumberType, Stage, Comment. `Number` is text; the last three date
  columns are text but for 4,582 date cells of `VideoDateHour`.
- **Dates:** sessions `2019-07-03 10:37:00.0`, windows `03/07/2019 11:24`, videos `03/07/2019 11:23:54`
  (17,207) or a date cell (4,582). `pcr_workbook_read()` gives each date cell as the second the serial
  day rounds to (0 s apart on all 4,582). Day of the year and hour agree with the sheet's on every row.
- **Windows:** 81, one a device and session, unique by device and start; 2.75 to 137.5 hours, 227.6 days
  in all; none overlap, one pair touches at one minute. 13 to 15 a device.
- **Operating-day sheet:** 165 device-days, the same 165 as the whole calendar days inside the windows.
  The windows touch 323.
- **Clock:** nothing names it, in the workbook or on its Zenodo page. The windows run from 2019-03-19 to
  2019-07-22, across the change to summer time on 2019-03-31; none spans that night, no video is in
  the hour skipped. One comment says a camera stopped "the 31/03/2019 at 00h15".
- **Rows:** 11,019 `Unannotated`, 100 `False triggering`, 10,670 animals in 6 classes. `Und.` stands for
  no name. Names by the most exact rank: Triturus cristatus 7,090, Salamandridae 1,588, Lissotriton
  vulgaris 1,066, L. helveticus 317, Dytiscidae 133, Notonectidae 111, Gasteropoda 90, Anura 69, Ranatra
  linearis 68, Hirudinea 42, Ichthyosaura alpestris 38, Insecta 21, Stratiomyidae 15, Natrix natrix
  10, Lissotriton 8, Pelophylax 4.
- **Windows with a newt named no further than family or genus and none of a species:** 19 for
  L. vulgaris, 21 for L. helveticus, 23 for I. alpestris, 1 for T. cristatus.
- **Repeats:** 4,585 of the animal rows repeat a taxon in a second of a window, up to 86 in one; 4,012
  repeat the whole row. After the drops 6,069 taxon-seconds are left and 4,577 rows merge. The largest
  `Number` in each sex and stage, added up, gives counts of 1 to 8 (5,512 of them 1); adding every row
  gives up to 86.
- **Outside the window:** 29 rows before it (0.1 to 116 minutes), 34 after (to 100 minutes), 19 of those
  inside its last written minute. With that minute kept, 44 are outside: 24 animals, 13 unannotated, 7
  false triggers.

## What an unannotated video does to an absence

A video is a device and a second: 16,797 inside their windows, 5,874 with any annotated row.

| share of a window's videos not annotated | windows |
|---|---|
| to 10% | 2 |
| 10 to 25% | 9 |
| 25 to 50% | 18 |
| 50 to 75% | 21 |
| 75 to 90% | 18 |
| 90% to all but one | 7 |
| all | 6 |

By rows, as the issue counts it, the shares run lower (from 2%), since an annotated video often has many
rows and an unannotated one has one.

Within a window the two kinds are mixed in time, not in one block: the number of runs is 0.83 of what a
random order gives (median). The share is 26% in April and 68% in May, and 43% to 62% by hour of the day.

Detection follows the share. In a logistic regression over the 75 windows with an annotated video, the
smooth newt (Lissotriton vulgaris) is detected more where more was annotated (slope 3.1, SE 1.1). So the
rule moves the answer:

| rule | L. vulgaris | L. helveticus | Ranatra linearis |
|---|---|---|---|
| every window with an annotated video | 24 of 75 (32%) | 25 of 75 (33%) | 15 of 75 (20%) |
| windows over half unannotated left out whole | 14 of 29 (48%) | 13 of 29 (45%) | 8 of 29 (28%) |
| those windows unknown, their detections kept | 24 of 39 (62%) | 25 of 41 (61%) | 15 of 36 (42%) |

The third keeps the detections of 52 windows and not their misses, so it is biased upward: the reason
`min_share` of `pk_history_build()` leaves a short visit out whether or not it detected.

By rows, as the backlog counts it, the third rule gives 24 of 43 windows (56%) for the smooth newt.

A newt named only to its family or genus, in the 75 windows with an annotated video: of the windows
with no smooth newt, 19 of 51 hold one; palmate newt (L. helveticus) 21 of 50; alpine newt 23 of 66.
Reading those as unknown gives the smooth newt 24 of 56 (43%).

By day, the smooth newt's history has 261 zeros, 16 on a device-day with no annotated video, 3 of them with
no video at all. The best window of one device is 71% annotated, so a bar of 75% leaves five devices.

Left out at half: 52 of 81 windows, 6 of them wholly unannotated; 1,712 of 5,463 hours stay.

**Not known:** how the authors chose which videos to annotate, and whether an unannotated one was watched.
The Zenodo page does not say, and the article (doi 10.1111/2041-210X.70097) could not be opened by script
(HTTP 403), with no copy found in the group library. If it says an unannotated video was watched and
held nothing, decision 2 changes.

## The branches beside this one

- **#28** (`28-read-the-fish-camera-sets-into-detection`, unmerged 2026-12-31) changes the message of
  `pk_history_times()` to "Read the source again with its reader's `utc_offset`", its help and its test,
  and adds to `records_readers`, `research/`, `CLAUDE.md`, `NEWS.md` and `vignettes/peek.Rmd`.
- **#193** is being planned at the same time, for the same lines.
