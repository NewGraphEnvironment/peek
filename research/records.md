# The detection-record table: its columns, and how each source fills them

**Verified:** 2026-11-16; electrofishing and Wildlife Insights 2026-11-25 (#26, #25); identifications by the model alone 2026-12-22 (#148); which species a fish code hides 2026-12-25 (#159); dropped rows and reset clocks 2026-12-25 (#126, #153); several taxa as one species 2026-12-29 (#161); pictures filed twice 2026-12-29 (#162); eDNA 2026-12-31 (#27); Darwin Core archives 2027-01-01 (#28) · **Issues:** #2, #26, #25, #27, #28, #55, #121, #126, #148, #153, #159, #161, #162 · **Produced
by:** the reading scripts in the first-user repo at `9f3efd3` (`wi_bundle_read.R`, `wi_course_tables.R`,
`fdis_passes.R`, `fdis_functions.R`, `goby_occupancy.R`, `pike_occupancy.R`,
`andreafsky_to_wi.R`), read for the columns each one builds; for electrofishing, the reader
`pk_records_fdis()` and `data-raw/records_fdis_compare.R` (log
`data-raw/logs/records_fdis_compare/20261125_i26_*`); for Wildlife Insights, the reader
`pk_records_wi()` and `data-raw/records_wi_compare.R` (logs
`data-raw/logs/records_wi_compare/20261125_i25_*`); for eDNA, the readers `pk_records_pcr_wide()`
and `pk_records_pcr_long()` and `data-raw/records_pcr_compare.R` (log
`data-raw/logs/records_pcr_compare/20270101_i27_*`); for Darwin Core archives, the reader
`pk_records_dwca()` and `data-raw/records_dwca_compare.R` (log
`data-raw/logs/records_dwca_compare/20270101_i28_*`) · **Status:** columns settled at #2's plan
gate (owner, 2026-11-16). Electrofishing is read by `pk_records_fdis()`, Wildlife Insights
bundles by `pk_records_wi()`, PCR results by the two `pk_records_pcr_*()` and Darwin Core archives by
`pk_records_dwca()`; the hourly video counts are on paper until their reader's issue confirms or
corrects them.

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
attribute, for covariates and for units such as site-years (`pk_history_units()`: `histories.md`, "Units larger than a deployment, and short visits").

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

### A Darwin Core archive (baited video)

Read by `pk_records_dwca()` (#28) from an archive as unzipped: the files its `meta.xml` names, which
says what each column is. Two published archives of baited video shaped it: one whose core is its
occurrences, and one with an event file and its occurrences as an extension.

| column | from |
|---|---|
| `survey` | the dataset's name, given by the caller |
| `site` | `decimalLongitude` and `decimalLatitude`, in full, as `longitude_latitude`; other terms where the caller names them; an event with neither is its own site, named by its visit |
| `visit` | the event: `eventID`, other terms joined by `:`, or a function of the occurrences |
| `replicate` | `NA` |
| `start`, `end` | `eventDate`, a date alone running to its last second; where each record has its own (`dates = "record"`), the event file's interval or else the first and last of the event's records; moved to UTC by the offset |
| `effort`, `effort_unit` | `sampleSizeValue` and `sampleSizeUnit`, where both are filled, both from the record or both from its event row, as a place and a depth range are |
| `time` | `NA`, or with `dates = "record"` the record's own `eventDate` |
| `taxon` | `scientificName`, as written |
| `detected` | 0 where `occurrenceStatus` is `absent` or the count is 0, otherwise 1; an event with no record is one no-taxon row of 0, or `NA` if the caller says so |
| `count` | `individualCount`, else `organismQuantity` where its type is `individuals`, added up over an event's records of a taxon; a quantity of another type is not read |
| `utc_offset` (beyond the table's columns) | the caller's, else the offset `eventDate` is written with; `NA` where it has none |

Each rule comes from what the two archives hold (read 2026-12-31):

- **`eventID` does not always name an event.** One archive leaves it empty and holds the drop inside
  `occurrenceID`; the other's 514 ids are 567 drops, since its campaigns numbered theirs alike. So
  the caller says what names one, and a name with two dates, places or clocks, or with two rows of
  the event file, stops the read. So do two names whose dates may be one time written more and less
  finely, where no event row says they are two: read as two, each fish one half lacks would be a
  false absence.
- **An event file can have lost rows.** It keeps one row an id, so 74 of the 567 drops have none at
  their own date, and 3,261 records carry the id of another campaign's row. A record is matched to its
  row by id and date. 144 drops are listed with no fish, and 21 of them have an id that another
  campaign's fish are under, which a match by id alone misses. Empty drops may be lost the same way,
  and nothing in the archive can say.
- **An empty event is an absence** (owner, 2027-01-01), as a camera with no pictures is, unless the
  caller says it is unknown. An archive of occurrences alone lists none.
- **A `Z` is not always true.** One archive writes it on every date, at hours 06 to 15 in Western
  Australia: a clock 8 hours ahead. The other has no offset on 4,839 of its 33,851 records.
- **The author stays in the name.** `scientificNameAuthorship` is filled on 23,713 of 43,049 rows, so
  taking it off by that column made 154 names 217.

**Checked against the tables the first user reads now** (`data-raw/records_dwca_compare.R`, 2027-01-01),
row by row: every drop's place and date, and every drop, taxon, clock time and count, agree, 33,850
rows in one archive and 4,002 in the other. The one difference is the 21 empty drops above, which
those tables lack.

**And against archives drawn with a known answer** (`data-raw/records_dwca_random.R`): in 2,542 whose dates, places,
ids and offsets were each written a random way, 1,407 were read as they are, 1,135 stopped and none was read wrong.
Many are drawn to disagree with themselves, so the share that stops says nothing of real archives.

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

### eDNA: PCR results

Read by `pk_records_pcr_wide()` from a file with a row for each water sample and a column for each
PCR, and by `pk_records_pcr_long()` from one with a row for each PCR (#27). Both take a CSV or a
workbook, name the file's columns by argument, and share every rule (`R/records-pcr.R`) but one, on
species run apart (below). So one survey reads to one table in both shapes, where the long file
numbers each sample's PCRs from 1 and lists the ones with no result. The two published surveys below
are one of each.

- **A PCR run for no species has no row,** listed with an empty result or not listed. As an `NA` row it
  would turn a sample of two negatives and a failed PCR from a 0 into an `NA` in a history that reads
  a sample's PCRs together.
- **A species not run in a PCR that another was has an `NA` row there,** not assayed or its own PCR
  failed, or the table would read a 0. So two species run in a sample that a long file labels 1 to 3
  and 4 to 6 would leave every negative sample unknown: refused. Other species run in different PCRs of
  a sample are read, with a warning that counts the samples, and so is every such sheet, whose columns
  are the same for each species.
- **A result is 0, 1 or a code the caller names as missing.** "Undetermined" is refused, since in
  qPCR it can mean a negative.
- **A PCR listed twice is refused,** and a rerun needs a label of its own. What a rerun was (a retest,
  a rerun after cleaning), blanks and droplet counts are a laboratory export's, #104.
- **Other columns are not carried.** The caller joins them by site and visit, or by PCR.

Against the arrays the first-user repo's scripts build from the same files, both agree cell for cell
(2026-12-31). Goby: 39 sites, 358 samples (356 of 6 PCRs, 2 of 3), 2,142 PCRs, 740 positive, and a
multi-scale fit of the two arrays differs by less than 1e-8. Pike: 2,103 PCRs, 958 positive, at 179
station-dates, with 45 `NA` rows where a species was not assayed.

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
| `visit` | the date, which is the water sample; a treatment meant to remove the pike falls between dates, so a station's dates are not repeat samples of one closed state (owner, 2026-11-27) |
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
  turns them into times of day from each site's position, for `pk_fit_overlap()`: see `histories.md`, "Times of day from records". A
  reader that cannot place its times in UTC marks them in `utc_offset` (above).
- **Resolved names.** `taxon` is the source's own text (owner, 2026-11-16); a names file from
  disk is joined by the caller.

## Several taxa as one species

**Verified:** 2026-12-29 · **Issues:** #161 · **Produced by:** `pk_records_pool()` and its tests.

- **A unit says of the pool what its names say together:** caught
  where any was, else unknown where any is, else not caught. A name its survey never holds is not read.
- **An unknown row stays where every detection has a time:** a camera that saw one name in week 1 and cannot
  say of the other is unknown in week 2, not a miss.
- **A joint code (`BT/DV`) is a name of its own.** Left out, a pass catching only it is unknown where it hides the others.
- **The pool's rows replace the names'** (owner, 2026-12-29).
