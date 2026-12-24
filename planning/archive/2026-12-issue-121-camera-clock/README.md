## Outcome

`pk_records_wi()` read a camera's own clock as UTC, and `pk_history_times()` then moved it by
longitude, so every time of day from a Wildlife Insights bundle was moved twice. The reader now
takes `utc_offset` (hours the cameras' clocks are ahead of UTC: one number, or one per
deployment by name, -12 to 14) and moves `start`, `end` and `time` to UTC as its last step, so the
end at midnight, the drops, the merge and every other check still read the camera's own dates.
Left out, the read is `main`'s, marked by a `utc_offset` column of `NA` and a `found` check, and
`pk_history_times()` stops on a timed detection so marked. A second check flags an offset more
than 4 hours from longitude / 15. Days in histories, units and effort stay UTC days; counting
them on the cameras' clock is #125, filed here. The help, the Wildlife Insights article (a
section on which clock the times are on), `research/records.md` and NEWS say so. #79 merged
during the work; its `pk_history_units()` joined the steps that count UTC days. The review took
six rounds and five enumerations: each of rounds 2 to 5 found a public claim made wrong by hand
(a reworded sentence, a label copied from the plan, a rounded time, a reach in hours), and two
passages were cut to what holds rather than reworded a third time. Lessons are in
`research/lessons.md` (#121 entries); the settled design is `research/records.md`, "The cameras'
clock".

## Measurement

- **The double move, on the example bundle** (sites near 84° W, cameras six hours behind UTC):
  the first deer picture, 00:41:53 on the camera, came back at 19:05:52 by the mean sun; with
  `utc_offset = -6` it is 01:05:52, the camera's time plus 24 minutes for the site's 6 degrees
  east of 90° W.
- **The 4-hour bar, held against the time zone database:** across R's `zone1970.tab` (312
  places, offsets on 15 January and 15 July 2026), no zone's offset is more than 3.03 hours from
  its place's longitude / 15 (America/Nome; Inuvik 2.91, Adak 2.78). Round 5 ran the check over
  the same 624 place-dates and showed that where it sees a sign turned round depends on how far
  the right offset sits from its place's sun, so the plan's "about 2 to 10 hours" was cut.
- **Days:** with the offset the weekly deer history spans 14 weeks where the cameras' clock
  gives 13 (cells not surveyed 7 where 1, cells with a detection 48 where 49), since a
  deployment ending at 23:59:59 on its clock ends at 05:59:59 UTC. The plan's table had
  labelled 48 and 49 "weeks"; they are cells, and weeks with a detection are 13 in both.
- **Left out, the read is `main`'s:** table, `deployments`, history, effort and events
  `identical()` with the new column and checks set aside.
- **Guards:** 21 mutation rows, run by id with the Wildlife Insights reader's, the times of
  day's and #79's rows, 141 in all, all noticed; each of the 16 new tests red under at least one
  row. The article's four new `stopifnot()`s were each shown red on an altered copy. Whole suite
  5,222 pass with 1 expected skip; `R CMD check` 0 errors, 0 warnings, 1 note (unable to verify
  current time).

## Evidence

`data-raw/logs/recovery_run/20261215_i121_*`

Closed by: the pull request for branch 121-pk-records-wi-keeps-the-camera-s-local-c
