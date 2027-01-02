# The history steps: times of day, clocks, units and the matrix

**Verified:** 2026-12-01 times of day (#55); 2026-12-24 units, short visits, a history's calendar and the cameras' clock (#79, #121, #130); 2026-12-26 the species by units matrix (#59) · **Issues:** #55, #59, #71, #79, #121, #122, #123, #125, #130, #131, #153 · **Produced by:** what each section's own line names; split from records.md by #132.

## Times of day from records

**Verified:** 2026-12-01 · **Issues:** #55, #71 · **Produced by:** a read of the two works
below, from their abstracts on each article's first page (no PDF could be had: the publisher's
copy of the open one and its repository copy both refused a script, and the other is behind a
subscription), and of activity 1.3.4's `transtime()` and `get_suntimes()`, the code the first
work says its transformation is in.

An activity pattern is read against the sun, and a record's `time` is an instant in UTC. Three
ways to turn one into a time of day were weighed at #71's gate (owner, 2026-12-01):

- **Clock time at a stated offset.** What a camera prints. It moves with the time zone and with
  daylight saving, and sunrise and sunset move against it. Nouvellet et al. (2012) show that it
  gives faulty timings, and that "behaviour timing should be recorded relative to these events"
  (p. 179). Dropped at the gate: it needs a zone for every site.
- **Mean solar time.** The UTC instant moved by the site's longitude, 4 minutes a degree: noon is
  when the mean sun crosses the site's meridian. It needs no zone and makes sites at different
  longitudes comparable, but sunrise and sunset still move through the year and with latitude.
  `pk_history_times(time = "mean_solar")`.
- **Time anchored to sunrise and sunset.** Vazquez et al. (2019) compare single anchoring (to one
  solar event), equinoctial anchoring (sunrise to 06:00 and sunset to
  18:00) and average anchoring on simulated surveys, and find that "average anchoring best
  retrieved the original diel activity pattern" (p. 2057), the other two doing less well. They
  find a transformation may not be needed below 20° latitude, or for a study under a month below
  40°. The default, `time = "sun"`.

**Average anchoring**, as activity's `transtime(type = "average")` does it: a detection in
daylight lies between its day's sunrise and sunset, and one in the dark between its day's
sunset and sunrise, both anchors taken from the detection's own day (not the previous evening's
sunset before dawn, nor the next morning's sunrise after dusk, which differ from them by the
day-to-day change in sunrise or sunset); its place in that
interval, as a share of it, is kept, and the interval is mapped onto the mean sunrise to the
mean sunset (or the mean sunset to the mean sunrise). The
means are taken over the anchors of the rows given, by circular mean, so the times depend on
which rows those are. `pk_history_times()` takes them over every timed detection in the survey,
of every taxon, after the event step and before a taxon is chosen, so taxa compared share one
anchor and choosing a taxon changes none of its times. Whether the paper takes the means over
detections or over the study's days is to be read in its methods once its PDF is held.

**The day and the sun.** A detection's day is its site's mean-solar date. Sunrise and sunset are
NOAA's solar calculator's equations (the sun's declination and the equation of time, with the
horizon at 90.833° for refraction and the sun's disc), taken at that date's local mean noon and
then again at each event's first estimate (near an equinox the declination moves enough in six
hours to move sunrise at 49° by half a minute; with the second pass ours is suntools' to 0.003
minutes), and are written in mean solar time, where they no longer depend on longitude. activity's
`get_suntimes()` uses a coarser approximation (a fixed obliquity of 23.45° and a two-term
equation of time), so its sunrise is held to ours in minutes, and its `transtime()` given our
anchors and means is held to ours exactly. A day with no sunrise or no sunset at its site (polar
night or polar day, poleward of about 66° near a solstice) has no anchored time: its detections
are left out and counted.

**Not corrected here:** a camera's clock. The reader moves it to UTC, and puts back one that
reset by a `timestamp` fix (#153); a table marked with a `utc_offset` of `NA` stops this step.

## The cameras' clock

**Verified:** 2026-12-24 (offsets against longitude 2026-12-15) · **Issues:** #121, #125 (#130) ·
**Produced by:** `pk_records_wi()` on the example bundle the package ships, R's `zone1970.tab`,
and the example's log that "Units larger than a deployment, and short visits" names.

A camera writes its own clock, and a Wildlife Insights bundle does not say which zone it was set
to. Read as UTC and then moved by longitude, it is moved twice: on the example bundle (sites near
84° W, cameras six hours behind UTC) the first deer picture, at 00:41 on the camera, came back at
19:05 by the mean sun, where with the offset it is 01:05. Settled at #121's gate (owner, 2026-12-15):

- **The caller gives the offset**, `utc_offset`, hours ahead of UTC: one number, or one for each
  deployment, named by `deployment_id`, from -12 to 14. It is the clock as set, not the place's
  zone on the day.
- **Left out, the read is marked:** the times are the cameras' clocks, `utc_offset` is `NA`,
  a check (`time_utc_offset`) is `found`, and `pk_history_times()` stops.
- **The move is the read's last step**, so the end at midnight, the drops, the merge and every
  other check read the camera's own dates.
- **An offset far from the sun is flagged** (`time_offset_longitude`): more than 4 hours from
  longitude / 15, round the clock. Across the 312 places of `zone1970.tab`, each zone's offset on
  15 January and 15 July 2026 lies at most 3.03 hours from its place's longitude / 15
  (America/Nome), so 4 leaves an hour to spare. A sign turned round whose offset still lies
  within 4 hours of the longitude's is not seen.
- **Days are the cameras' days** (#125) in `pk_history_build()`, `pk_history_units()` and
  `pk_effort_tally()`: `utc_offset` is added before a day is cut, and times come back in UTC.
  Cameras on different clocks share one calendar of dates, `NA` is cut as written, and two
  offsets in one survey unit are refused. So a read with the offset and one without give one
  history: the example's weekly deer history spans 13 weeks, where UTC days give 14.

## The species by units matrix

**Verified:** 2026-12-26 · **Issues:** #59 (#131) · **Produced by:** `pk_history_matrix()` and
`data-raw/richness_units.R` (`recovery_richness.md`, "Repeat visits", has its numbers).

- **A column is a site**, its visits and replicates read together by the rule a history pools
  by. The richness estimate takes units as independent, and visits to one site are not.
  `pk_history_units()` makes a round, a season or a visit the table's `site` first.
- **An unknown cell refuses the table**, or its site is left out by `drop_unknown = TRUE`,
  counted. On electrofishing passes a fish nobody identified hides every fish code, so leaving
  taxa out can leave none.
- **Rows are the taxa the caller names.** The table holds text, not ranks, and labels such as
  `Setup_Pickup`. A name in no row is a row of zeros with a warning: by the history's rule it
  is unknown wherever a unit cannot say of anything, so a misspelt name would refuse the table.

## Units larger than a deployment, and short visits

**Verified:** 2026-12-24 · **Issues:** #79, #122 and #123 (#130) · **Produced by:**
`data-raw/history_units_measure.R` on both Wildlife Insights surveys the first user reports on,
with the fixes file's rows for each (17 for the season survey, none for the place-year survey), at
offsets of -8 and -6 hours; logs `data-raw/logs/history_units_measure/20261224_i130_*`, and
`20261215_i79_*` where only full weeks are kept.

A history has one row per site, and a camera survey's row is often larger than a deployment and
smaller than a place's whole survey. Two shapes are in the first user's reports: a place in one
sampling year, named by the bundle's event name, and a camera position in one season, summer from
1 April and winter from 1 October. `pk_history_units()` makes either before the history is built
(owner, 2026-12-15): `by` names the unit by a column, `site / value`, and `cuts` cuts each
deployment at days of the year, `site / date` for the date its period began. An event name is not
a calendar year (`2007.01` began in 2008), so both are needed. A cut falls at the cameras'
midnight. Bush and road cameras at one position stay two units.

The units are the report's own, piece for piece, and every detection and day out is kept:

| | place-year survey | season survey |
|---|---|---|
| deployments / places | 582 / 281 | 618 / 233 |
| units | 582, by the event name | 1,255, from 1,332 pieces cut at 1 April and 1 October |
| detections | 39,991 | 594,222 |

**Short visits.** A week a unit was out for part of is a visit, and detects less than a full one.
`pk_history_build(min_share =)` leaves out a visit a site was out for less than that share of the
period, detected or not, since leaving out only the empty ones would raise detection; the
default, 0, keeps every visit (owner, 2026-12-15). The share counts cameras out together once,
and an end to the end of its second, so a camera taken down at 23:59:59 fills its last day.

**Where a row's weeks begin** (#123). On one calendar for every row, from the survey's first day,
a unit often has a short week at both ends, and a season's cut splits a week between two units.
`from = "site"` counts from each row's first `start`, and columns are its first week, its second,
not dates. The start is to the second: the place-year cameras went out part way through a day, and
counted from midnight 1,139 weeks were not whole, where from the second 582 are, one a unit (#130's
prototype).

| survey | weeks begin | columns | weeks | out less than half | not whole |
|---|---|---|---|---|---|
| place-year | one calendar | 472 | 2,951 | 532 | 1,143 |
| | each unit's start | 6 | 2,673 | 254 | 582 |
| season | one calendar | 203 | 17,253 | 1,196 | 2,341 |
| | each unit's start | 27 | 16,647 | 566 | 1,091 |

**Days out as a covariate** (#122). `pk_history_days()` gives each visit's days out, the time
`min_share` compares, in the history's cells; it is never 0, so its log is finite. Occupancy
(weekly detection) with every week, only weeks out at least half, or every week and detection
depending on log days:

| survey, taxon | weeks begin | every week | at least half | log days |
|---|---|---|---|---|
| place-year, collared peccary | one calendar | 52.1% (48.8%) | 51.7% (55.0%) | 52.5% (47.1%) |
| | each unit's start | 52.0% (53.4%) | 52.3% (56.1%) | 52.5% (52.0%) |
| place-year, Central American agouti | one calendar | 30.4% (37.7%) | 30.2% (43.6%) | 30.6% (34.8%) |
| | each unit's start | 30.4% (40.8%) | 31.0% (43.4%) | 30.6% (38.8%) |
| season, mule deer | one calendar | 78.0% (35.9%) | 79.8% (37.1%) | 79.7% (35.1%) |
| | each unit's start | 79.3% (36.4%) | 79.9% (37.1%) | 80.0% (36.1%) |
| season, black bear | one calendar | 35.1% (16.0%) | 36.2% (16.8%) | 36.6% (14.8%) |
| | each unit's start | 35.9% (16.4%) | 36.3% (16.8%) | 36.4% (16.0%) |

Short weeks lower weekly detection and move occupancy by up to 1.8 percentage points at half a
week and 2.2 at a full one, where leaving them out costs up to 14 and 39 units their every
detection; the log of days keeps every week, its occupancy within 0.3 points on the two
calendars. The collared peccary is `Dicotyles tajacu` in the bundle.
