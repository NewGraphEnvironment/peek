# Findings — Read a weir's hourly video counts into detection records (#193)

## Issue context

**If we do it:** hourly counts at a weir become detection records in which an hour the feed was down is not a zero. **If we never do:** a converter writes them as pictures, and an outage and a species nobody counted both read as nothing seen.

## Problem

A published dataset of hourly video counts at a salmon weir (the Andreafsky River, Alaska) holds 89,280 rows: 5,952 hour slots of 15 count codes, June to July over several years. The first-user repo turns it into camera-trap tables to read it, and those tables have no place for an hour the video feed was down or a species that was not counted that season.

## Proposed Solution

A reader in the `records` family that goes from the published CSV to the detection-record table, by the mapping in `research/records.md` ("Hourly video counts at a weir").

## Decisions

Moved from #28 (owner, 2026-11-16 and 2026-11-27):

- **The table is fixed** (`research/records.md`). The hour is the `replicate`, the season the `visit`, an outage hour has no row, and a species not counted gets `NA` rows.
- **Times are UTC.** The hours are local time; the reader moves them.
- **The dataset is published.**
- **The weir gets a reader of its own.**
- **The 2,520 rows dated 2021-02-21 to 02-27 are left out and reported, made easy to find and fix:** the reader's checks attribute names them as a row of their own (the dates, the count, the season they fall outside, and that 07-21 to 07-27 is the likely intent), the help page says how to read them back (`attr(x, "checks")`) and how a user who confirms the dates with the data holder would correct them before reading, and a test on made-up rows holds the count. Nothing is moved by the reader.

## To plan for

Measured on the published file, 2026-12-31:

- **An `NA` is not always a whole season.** 17 species and seasons are `NA` in every hour the others were counted, but Chinook is `NA` in 9 working hours of 2021. So the rule is "`NA` where another species was counted that hour", never "`NA` all season", and the weir's row in `research/records.md`, which says "that season", is corrected.
- **Two hour labels are odd:** `2400-0059` is 00:00, and `0400-0559` is 04:00 to 04:59 (the dataset's metadata says so).
- The hours are in Alaska daylight time, UTC-8.
- Without the February rows there are 5,784 hour slots on 241 days, 116 of them with every code `NA`: outages.

## Open for the gate

The reader's name.

Split from #28 (move 24 of `planning/backlog.md`) at its plan gate, 2027-01-01. Relates to #2, #28.

Move 34 of `planning/backlog.md`: read batch 40 there before planning.


## Measured while planning (2026-12-31)

On the published `andreafsky_weir_video_counts.csv`, read with base R, then through a trial of the
planned mapping on this branch's base (a scratch script, not kept):

- 89,280 rows, 5,952 hour slots of exactly 15 rows, no repeated date, hour and species. `Count` is a whole
  number or the text `NA`. 24 hour labels, 3,720 rows each.
- Dates are `YYYY-MM-DD`, though the metadata's dictionary says `mm/dd/yyyy`. No season has a missing date.
- February 2021: 2,520 rows, 7 dates, 672 `NA`, 1,500 fish. The 2021 season is 06-18 to 07-20, so 07-21 to
  07-27 follows it with no gap.
- Without them: 5,784 slots on 241 days, 116 with nothing counted, 5,668 left.
- `NA` in every counted hour: Burbot, DV, LNS and Round in 2018, 2019, 2021 and 2023, and UnidentifiedWF in
  2018 (17). In part: Chinook, 9 hours, 2021-07-16 09:00 to 17:59.
- The metadata says `NA` is a feed that was down and that every species was counted every year. The file
  contradicts both.
- The metadata states no clock for the hours. Its one mention of a UTC offset is an office's opening hours
  (Alaska Time, -8 in summer). That the hours are local is the owner's decision; -8 follows from the dates.
- `UnidentifiedWF_Count` is 0 or `NA` in every row, so the question of whether an unidentified whitefish
  hides the three named ones does not arise.
- The trial: `wi_csv_read()` 0.7 s, the whole read 1.6 s; 85,020 rows, 5,668 units, 11,545 `NA`, 14,716
  detections, 674,623 fish. The detections are the same set of hour, code and count as the converter's
  `images.csv` (its `image_id` carries the code).
- Seasons as sites, by local day: Burbot is 0 on 126 days (2015 to 2017) and `NA` everywhere else.
- `visit = "replicate", count = TRUE` gives 7 seasons by 1,144 hours with `MM-DD HH:00` labels.
- February corrected to July: 5,836 units, 87,540 rows, 12,217 `NA`, 14,885 detections, 676,123 fish; no
  outage among its 168 hours, and the same four codes `NA` as the rest of 2021.
- `pk_history_matrix()` stops on all 15 codes (raw, and at 4 of 7 seasons taken as sites) and gives 10 by 7
  without the five not counted in some season. `pk_events_group()` makes 2,383 events of Chinook's 2,383 hours.
- No row of the alignment files or their check cites a file this plan changes, so that check is not run.
