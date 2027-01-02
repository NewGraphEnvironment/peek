# A weir's hourly video counts as detection records (#193)

## Outcome

`pk_records_weir()` reads the hourly video counts published for the salmon weir on the Andreafsky River,
Alaska, into the detection-record table. Only a counted hour, one in which at least one species was counted,
has rows, and a species not counted in such an hour is unknown there, never a zero. The seven dates of
February 2021 are left out and named in the checks, and the help page shows how to correct them once the data
holder has confirmed them. The name was the owner's choice (2027-01-02). Five review rounds found no defect in
the table. Nearly every finding was a sentence about it: most named a set ("the hours", "a season") by its
usual member, and were false for an hour with the feed down or a date left out. Defining "a
counted hour" once ended them (`research/lessons.md`, "Readers").

## Measurement

On the published file (89,280 rows), what the reader gives is in `research/records.md`, "Hourly video counts at
a weir":

- 5,668 hours and 85,020 rows, 11,545 of them unknown; 116 of 5,784 hours have nothing counted, and no row.
- 14,716 detections and 674,623 fish, the same hours, codes and counts as the tables made from the file without
  peek.
- 17 species and seasons `NA` in every counted hour, and Chinook in 9 counted hours of one day. So `NA` is by
  hour and not by season, which corrected `research/records.md`.
- With the seven dates corrected by the help page's lines: 5,836 hours, 14,885 detections, 676,123 fish, and
  every other row as it was.

A wrong turn: the help's first example counted days with `from = "site"`, which begins them at a season's first
counted hour. That is not midnight in 4 of the 7 seasons, and the test could not see it, since its seasons began
at 00:00.

## Evidence

- `data-raw/logs/records_weir_compare/20270102_i193_*`: the comparison, no differences.
- `data-raw/logs/recovery_run/20270102_i193_*`: 52 of 52 mutation rows noticed.
- `review-round1.md` to `review-round5.md` here; the fifth gives 333 sentences a verdict each.

Closed by: the pull request for branch 193-read-a-weir-s-hourly-video-counts-into-d
