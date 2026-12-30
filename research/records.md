# The detection-record table: its columns, and how each source fills them

**Verified:** 2026-11-16; electrofishing and Wildlife Insights 2026-11-25 (#26, #25); times of day 2026-12-01 (#55); units, short visits, a history's calendar and the cameras' clock 2026-12-24 (#79, #121, #130); identifications by the model alone 2026-12-22 (#148); which species a fish code hides 2026-12-25 (#159); dropped rows and reset clocks 2026-12-25 (#126, #153); the species by units matrix 2026-12-26 (#59); several taxa as one species 2026-12-29 (#161); pictures filed twice 2026-12-29 (#162) · **Issues:** #2, #26, #25, #55, #59, #79, #121, #126, #130, #148, #153, #159, #161, #162 · **Produced
by:** the reading scripts in the first-user repo at `9f3efd3` (`wi_bundle_read.R`, `wi_course_tables.R`,
`fdis_passes.R`, `fdis_functions.R`, `goby_occupancy.R`, `pike_occupancy.R`,
`andreafsky_to_wi.R`), read for the columns each one builds; for electrofishing, the reader
`pk_records_fdis()` and `data-raw/records_fdis_compare.R` (log
`data-raw/logs/records_fdis_compare/20261125_i26_*`); for Wildlife Insights, the reader
`pk_records_wi()` and `data-raw/records_wi_compare.R` (logs
`data-raw/logs/records_wi_compare/20261125_i25_*`) · **Status:** columns settled at #2's plan
gate (owner, 2026-11-16). Electrofishing is read by `pk_records_fdis()` and Wildlife Insights
bundles by `pk_records_wi()`; the other mappings are on paper until each reader's issue
confirms or corrects them.

## What a row is

A **survey unit** is one stretch of looking: a camera deployment, an electrofishing pass, a PCR
replicate, an hour of video. It is named by `survey`, `site`, `visit` and `replicate`, and every
row of a unit carries the same `start`, `end`, `effort` and `effort_unit`.

A row says what one unit found for one taxon: `detected` is 1, 0 or `NA` (looked, and cannot
say). Where the source records the instant of a detection, the row carries it in `time`, and a
unit then has one row per detection. A unit that recorded nothing keeps one row with no taxon.

Three states follow, and the steps after the read depend on telling them apart:

| state | in the table | in a history |
|---|---|---|
| not surveyed | the unit has no row | `NA` |
| surveyed, taxon not detected | the unit has rows and none for the taxon, or a row with `detected` 0 | 0 |
| surveyed, taxon unknown | a row for the taxon with `detected` `NA`, or no row for it and the unit's no-taxon row is `NA` | `NA` |

So a taxon with no row takes the unit's no-taxon row, and with neither is not detected. **A reader writes an `NA` row for every taxon a unit could not assess**
(an assay not run for that species, a catch code that hides it): the table cannot infer it.

## The columns

Written once in `R/records-columns.R`; `tests/testthat/test-pk_records_check.R` holds this
table to it.

| column | type | may be `NA` | meaning |
|---|---|---|---|
| `survey` | text | no | The dataset the unit belongs to. |
| `site` | text | no | The place whose state is asked about. |
| `visit` | text | no | One occasion at the site: a deployment, a site visit, a water sample. |
| `replicate` | text | yes | A repeat within the visit: a pass, a PCR replicate, an hour. |
| `start` | time | yes | When the unit began, in UTC. |
| `end` | time | yes | When the unit ended, in UTC. |
| `effort` | number | yes | How much looking the unit holds, in `effort_unit`. |
| `effort_unit` | text | yes | The unit of `effort`: `day`, `s`, `hour`. |
| `time` | time | yes | The instant of the detection, in UTC, where the source has one. |
| `taxon` | text | yes | The name as the source wrote it. `NA` on a unit's no-taxon row. |
| `detected` | 0, 1 or `NA` | yes | Whether the unit detected the taxon. |
| `count` | number | yes | How many were recorded. |

Columns beyond these are kept by `pk_records_check()` and `pk_events_group()` (which adds
`event`, replacing a column of that name), such as a second effort
measure or a source's identifier.

One such column has a meaning: `utc_offset` (#121), the hours a camera's clock was ahead of
UTC, `NA` where the times are a camera's clock not placed in UTC. It decides whose midnight a day
begins at (#125), and `pk_history_times()` refuses a timed detection marked `NA`. A table with no
such column is taken as UTC, so a table that loses its offsets is counted in UTC days.

## How each source fills them

### A Wildlife Insights bundle (cameras)

Read by `pk_records_wi()` (#25) from the platform's public download (`projects.csv`,
`cameras.csv`, `deployments.csv`, and `images.csv` or `images_0.csv`, `images_1.csv`, ...).

| column | from |
|---|---|
| `survey` | the dataset's name, given by the caller |
| `site` | `deployments.placename`, trimmed; a deployment with none (every fuzzed one) is its own site, keyed by `deployment_id` |
| `visit` | `deployments.deployment_id` |
| `replicate` | `NA` |
| `start`, `end` | `deployments.start_date`, `end_date`, on the cameras' clock; an end written at `00:00:00` is a date, read as its last second; then moved to UTC by the offset, where given |
| `effort`, `effort_unit` | `end` minus `start`, in `day` |
| `time` | `images.timestamp`, on the cameras' clock, then moved to UTC by the offset, where given |
| `taxon` | `images.genus` and `species` where both are given, otherwise the label (`common_name`) |
| `detected` | 1 for each taxon and second of an image that is not blank; a deployment with no such row keeps one no-taxon row with 0 |
| `count` | `images.number_of_objects`, summed over an image's rows and the largest kept across the images of one second |
| `utc_offset` (beyond the table's columns) | the caller's `utc_offset`, one number or one a deployment; `NA` where not given |

A camera swapped at one place is two visits at one site. Visits for a history are cut from
`start` and `end` by a length in days, so a deployment is not itself the repeat. The
deployments' coordinates, camera, feature type and event name come back in the `deployments`
attribute, for covariates and for units such as site-years (`pk_history_units()`, below).

Five rules were set at #25 (owner and plan review, 2026-11-25), each from a count on the first
user's four bundles:

- **An end written at midnight is a date.** Two of the four bundles write every start and end at
  midnight, and a third every start and two thirds of its ends; the fourth writes real times.
  Read strictly, every picture on an end date falls outside its deployment.
- **Pictures outside their deployment are dropped and counted.** In the bundle with real times,
  5,958 of 53,533 pictures that are not blank do, 5,759 of them set-up shots; in the largest,
  14,637 of 662,273, the midnight rule applied. `attr(x, "dropped")` lists every row dropped, with its reason (#126).
- **One row per taxon and second.** Bursts and images written as several rows (an image's sex
  and age classes) repeat a taxon at one second: 7,584 rows in one bundle and 53,414 in
  another, after the drops. `pk_records_check()` refuses such repeats. The count sums
  `number_of_objects` within an image and keeps the largest across the images of the second.
  An image is its `image_id`, else its `filename`, since the bundles leave the id empty on
  thousands of rows.
- **A picture that names nothing is dropped and counted.** One bundle has 10,756 pictures that
  are not blank and carry no class, taxon, label or count, all written by the model.
- **Every other picture that is not blank is a detection,** set-up shots, people and vehicles
  included, under their labels.

**A sixth rule came later (#148, 2026-12-22): what the model alone identified is kept, or left out by
`model_only = "drop"`.** One public bundle of the four has 3,693 of its 8,816 pictures of an animal species from the model
alone, 1,546 of them a species its country does not have; the caller chooses. They go before the merge, which makes a person's row and the model's one record. `Batch Upload` and an empty `identified_by` stay, since
neither says that nobody looked.

**A run of pictures filed under the wrong deployment is left out by a `drop_files` fix** (#162),
its file names in the order of their numbers. The times never go back in that order in 580 of 582
name series of one survey and 521 of 625 of another. `time_shared_pictures` finds the case by file
name and time, whole minutes left out: no pair in the first, one in the second, the real case (543
rows).

**Checked against the tables the first user reads now** (`data-raw/records_wi_compare.R`,
2026-11-25, two bundles, the earlier reader's fixes applied to both sides). Every
difference had a cause, in the deployments, their places and first and last dates, the blank
pictures, the pictures dropped and merged, each taxon's detections in each deployment, and the
count of a second with one picture. The report counts
effort in whole dates, so the reader's effort is 0.16 to 1.57 days less a deployment where the
bundle writes real times, and one second less where it writes dates.

### Electrofishing passes

Read by `pk_records_fdis()` (#26) from the files knowledge writes from the provincial export
(`fdis_passes.csv`, `fdis_pass_catch.csv`, `fdis_sites.csv` and its species-code table), not
from the export itself: knowledge keeps one parser of it.

| column | from |
|---|---|
| `survey` | the dataset's name |
| `site` | the visit's UTM point, written in full as `zone_easting_northing`; a visit knowledge flags `flag_no_utm` is its own site, named by its site visit |
| `visit` | the site visit (the first three parts of the export's `KEY`) |
| `replicate` | the pass, numbered by method then haul (knowledge's `pass_index`) |
| `start`, `end` | the pass date at midnight UTC, both; `NA` where knowledge flags `flag_junk_date` |
| `effort`, `effort_unit` | fishing time, in `s`; fished length, width and area ride as extra columns, read from knowledge's text by R (an area can land one unit in its last binary digit off) |
| `time` | `NA` |
| `taxon` | the species code |
| `detected` | 1 caught, 0 absent, `NA` where another code on the pass hides the species |
| `count` | the number caught, `NA` where the count was a sentinel |

A pass where only "no fish caught" is recorded is one no-taxon row with 0. A pass with no
catch record, as every pass of a visit whose catch is unknown has, is one with `NA`.
Which species a code hides is knowledge's rule (`knw_fdis_species()`, run on each pass, with no
pooling of Dolly Varden into bull trout) and its code table's. Both changed in knowledge 0.22.0
(#159, read 2026-12-25): a fish nobody identified (`SP`, `AF`) hides every fish code, where it hid
only the species knowledge models and the chars; unidentified trout fry (`TR`) and a char of no
species (`SLV`) hide brook trout too; an unidentified whitefish (`WF`) hides mountain whitefish;
and a char given as a hybrid, as either of two species or with no species hides Dolly Varden as
well as bull trout. A width recorded as 0 is kept, with an area of 0, as knowledge
keeps it. The files carry no fish lengths, so capture that differs with a fish's size cannot be
read from them (2026-11-28).

Against the first-user repo's own pass tables on the Elk River group (2,930 passes), the reader
agrees on every pass's replicate, site, date, fishing time, length and status, on every catch
by pass and code, and on every row it writes for WCT, BT, EB and MW where a code hid them, once
that repo's overlay for EB and MW is applied to the code table. Four differences have causes:
one visit knowledge's newer placement leaves outside the group; 143 areas one unit apart in
their last binary digit; two passes called `unknown` there where the reader writes no record,
which says the same; and, without the overlay, 15 rows for EB and MW (knowledge's code table
holds that rule from 0.22.0; the comparison, of 2026-11-25, has not been run again on it). The
whole province reads: 61,388 passes in 51,587 visits at 41,691 sites.

A removal fit reads these with `pk_history_build(x, taxon, visit = "replicate", count = TRUE)`
(#12): one row per site and visit, one column per pass, each cell the `count` of the taxon,
summed over its rows. A detection with no `count` is
refused. `pk_fit_removal()` needs a catch for every pass, so an `NA` is settled before the fit.

### eDNA, three levels (tidewater goby)

| column | from |
|---|---|
| `site` | the water body |
| `visit` | the water sample |
| `replicate` | the PCR replicate, 1 to 6 |
| `start`, `end`, `time`, `effort` | `NA`: the sheet holds no dates |
| `taxon` | the one species |
| `detected` | the PCR result, 0 or 1; a PCR not run has no row |

### eDNA, station by date (northern pike and three other fish)

| column | from |
|---|---|
| `site` | the station |
| `visit` | the date, which is the water sample |
| `replicate` | the PCR, A to C |
| `start`, `end` | the date, both |
| `taxon` | the species |
| `detected` | the PCR result; a species not assayed at a station and date gets `NA` rows |

### Hourly video counts at a weir

| column | from |
|---|---|
| `site` | the weir |
| `visit` | the season |
| `replicate` | the hour slot |
| `start`, `end` | the hour's bounds, moved from local time to UTC |
| `effort`, `effort_unit` | 1, in `hour` |
| `time` | `NA`: a count belongs to the hour, not an instant |
| `taxon` | the species the count code names |
| `detected`, `count` | 1 and the count where it is above zero, 0 where it is zero, `NA` where the species was not counted that season |

An hour with the video feed down has no row.

## What the columns do not hold, by design

- **Where a site is, and what it is like.** Coordinates, a camera's model and a site's habitat
  describe the site, not a detection, and go with the covariates (`research/boundary.md`,
  question 3).
- **Who or what made the identification**, and how sure it was. A reader decides what counts
  as a detection before it writes the row.
- **Local time.** `start`, `end` and `time` are instants in UTC. `pk_history_times()` (#55)
  turns them into times of day from each site's position, for `pk_fit_overlap()`: see below. A
  reader that cannot place its times in UTC marks them in `utc_offset` (above).
- **Resolved names.** `taxon` is the source's own text (owner, 2026-11-16); a names file from
  disk is joined by the caller.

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
and the example's log of the next section.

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
`data-raw/richness_units.R` (`recovery.md`, "Repeat visits", has its numbers).

- **A column is a site**, its visits and replicates read together by the rule a history pools
  by. The richness estimate takes units as independent, and visits to one site are not.
  `pk_history_units()` makes a round, a season or a visit the table's `site` first.
- **An unknown cell refuses the table**, or its site is left out by `drop_unknown = TRUE`,
  counted. On electrofishing passes a fish nobody identified hides every fish code, so leaving
  taxa out can leave none.
- **Rows are the taxa the caller names.** The table holds text, not ranks, and labels such as
  `Setup_Pickup`. A name in no row is a row of zeros with a warning: by the history's rule it
  is unknown wherever a unit cannot say of anything, so a misspelt name would refuse the table.

## Several taxa as one species

**Verified:** 2026-12-29 · **Issues:** #161 · **Produced by:** `pk_records_pool()` and its tests.

- **A unit says of the pool what its names say together:** caught
  where any was, else unknown where any is, else not caught. A name its survey never holds is not read.
- **An unknown row stays where every detection has a time:** a camera that saw one name in week 1 and cannot
  say of the other is unknown in week 2, not a miss.
- **A joint code (`BT/DV`) is a name of its own.** Left out, a pass catching only it is unknown where it hides the others.
- **The pool's rows replace the names'** (owner, 2026-12-29).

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

