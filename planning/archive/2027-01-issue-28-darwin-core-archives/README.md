## Outcome

`pk_records_dwca()` reads a survey published as a Darwin Core archive, such as drops of a baited underwater camera,
into the detection-record table: what its `meta.xml` says each file holds, an event file with its occurrences or
occurrences alone. A drop the archive lists with no fish is an absence, and what the archive leaves in doubt comes back
as 19 checks. Reading it turned on one question, asked at every step: are two written values one fact? An id used
again by another campaign, a date to the minute beside one to the second, an offset that is not true and half a place
each decide whether a drop is one visit or two, and a drop read as two gives each half a false absence. Five review
rounds each found a gap the last fix had left, until one rule in one function answered it for dates, one for pairs of
values and one for numbers, and what could be one event but is not known to be stopped the read. The weir's counts
(#193) and the underwater camera's workbook (#194) were split out at the plan gate, one reader a pull request. What
outlives the issue is in `research/records.md` ("A Darwin Core archive") and `research/lessons.md` ("Readers").

## Measurement

- **Two published archives of baited video, against the tables the first user reads now:** 33,850 rows in one (2,922
  drops) and 4,002 in the other (567), every drop, taxon, time and count alike. The one difference is 21 empty drops
  those tables lack: an id shared with another campaign's fish hid them.
- **Archives drawn with a known answer** (`data-raw/records_dwca_random.R`): of the same 1,102, 75 were read wrong by the
  code after the third review round and none after the fourth. That script had itself passed a bug, since it never drew
  an offset given by name, nor held a time or an end to the truth. It does both now: in 2,542 archives, 1,407 read as
  they are, 1,135 stopped and none was wrong.
- **Mutation rows:** 169 of 169 noticed, and every test of the reader red under at least one.
- **The whole suite:** 8,041 expectations in 48 files, none failed, one skipped, 6 minutes 26 seconds on a busy machine.
- **Speed:** 30,000 drops with a date each, named by it, in 2.4 seconds, from 23 before the search for near dates was
  made one pass.

## Evidence

- `data-raw/logs/records_dwca_compare/20270101_i28_*`: the comparison and the random archives.
- `data-raw/logs/recovery_run/20270101_i28_recovery_mutate_dwca.txt`: the mutation rows.
- `data-raw/logs/dependencies_measure/20261231_i28_*`: what xml2 costs.

Closed by: the pull request for branch 28-read-the-fish-camera-sets-into-detection
