# Read a Wildlife Insights bundle into detection records

Reads the public download of a Wildlife Insights camera-trap project
(its `projects.csv`, `cameras.csv`, `deployments.csv` and `images.csv`)
and returns the detection-record table: one survey unit per camera
deployment, and one row for each taxon it detected at each second. The
checks the bundle needs before a fit, none of which needs the network,
come back with it.

## Usage

``` r
pk_records_wi(
  dir,
  survey,
  fixes = NULL,
  model_only = c("keep", "drop"),
  utc_offset = NULL
)
```

## Arguments

- dir:

  The directory of the bundle, as unzipped.

- survey:

  The name of the dataset, written in `survey`. One string.

- fixes:

  Corrections to the bundle: a data frame, the path to a CSV, or `NULL`,
  the default, for none. See "Fixes".

- model_only:

  What to do with detections only Wildlife Insights' model identified:
  `"keep"`, the default, or `"drop"`. See "Identifications no person
  made".

- utc_offset:

  The hours the cameras' clocks were ahead of UTC, negative west: one
  number, or a numeric vector named by `deployment_id`. `NULL`, the
  default, leaves the times on the cameras' clocks and marks them `NA`.
  See "The cameras' clock".

## Value

A detection-record table (see
[`pk_records_check()`](https://newgraphenvironment.github.io/peek/reference/pk_records_check.md),
which it passes), with a column `utc_offset` after the table's own, and
the attributes `checks`, `deployments` and `dropped` described above.

## What a row is

A deployment is a visit, named by its `deployment_id`, and its site is
its place name, trimmed of surrounding spaces. A camera swapped at one
place is two visits at one site. A deployment with no place name, as
every fuzzed deployment is (Wildlife Insights hides the place of one
that recorded a threatened species), is its own site, named by its
`deployment_id`. `start` and `end` are the deployment's dates as
written, on the cameras' clock, and moved to UTC where an offset is
given; an end written at midnight (`00:00:00`) is a date, so the
deployment runs to the last second of that date on the camera's clock.
`effort` is `end` minus `start`, in days. `utc_offset` is the hours the
camera's clock was ahead of UTC, `NA` where not given (see the next
section).

Every image that is not blank is a detection of its taxon at its
`timestamp`: the genus and species where both are given, and otherwise
the label Wildlife Insights wrote (`common_name`), so an animal
identified only to its family, a person setting up the camera
(`Setup_Pickup`) or a vehicle are rows too, under their labels. Choose
the taxon when you build a history. An image is blank when its label is
`Blank`, or `No CV Result` or `CV Failed` (Wildlife Insights' model
returned nothing). A species epithet written with its genus's initial
("U. arctos" under *Ursus*) loses the initial. Names are otherwise kept
as written: a names file is joined by the caller.

Rows naming one taxon at one second of a deployment, from a burst of
images or from one image written as several rows, are one row. Its
`count` adds up `number_of_objects` over the rows of each image, which
are different animals, and keeps the largest total among the images of
that second, which show the same animals again. A count no row of the
second gives is `NA`.

A deployment with no detection keeps one row with no taxon and
`detected` 0.

## The cameras' clock

A camera writes its own clock, set to some time zone, and a bundle does
not say which. peek's table holds instants in UTC, so `utc_offset` gives
the hours each camera's clock was ahead of UTC: negative west of
Greenwich (-6 in Costa Rica), 0 for a camera set to UTC. It is the
offset of the clock as it was set, not the place's time zone on the day:
a camera not changed for daylight saving keeps one offset throughout.
Give one number for every deployment, or a numeric vector named by
`deployment_id` with one for each (a deployment a fix drops may be
named), from -12 to 14.

The move to UTC is the read's last step, after the end at midnight, the
drops, the merge and the checks, so each of them reads the camera's own
dates. It moves `start`, `end` and `time`, and `start` and `end` in
`attr(x, "deployments")`, and leaves `effort` as it was. Each row
carries its deployment's offset in `utc_offset`.

Left out, the times are the cameras' clocks, as written, and
`utc_offset` is `NA`. A history or a tally of effort can be built from
them, but
[`pk_history_times()`](https://newgraphenvironment.github.io/peek/reference/pk_history_times.md)
stops on them, since it reads each time as an instant in UTC and moves
it by the site's longitude: a camera's own clock would be moved twice.
Either way the steps that cut time into days
([`pk_history_build()`](https://newgraphenvironment.github.io/peek/reference/pk_history_build.md),
[`pk_history_units()`](https://newgraphenvironment.github.io/peek/reference/pk_history_units.md),
[`pk_effort_tally()`](https://newgraphenvironment.github.io/peek/reference/pk_effort_tally.md))
cut it at the cameras' midnight, so the offset changes none of their
days.

## What is dropped, and counted

A detection that cannot be placed in a deployment is dropped, and the
checks count it: an image whose deployment is not in `deployments.csv`,
one with no timestamp, one not blank that names no taxon and no label,
and one timed before its deployment's start or after its end. Set-up
shots taken before a camera's recorded start are most of the last.

`attr(x, "dropped")` lists them, one row per row of `images.csv`, before
the rows of one second become one, with no rows where nothing was
dropped: `deployment_id`, `image_id`, `filename`, `time`, `taxon` (as
the table's), `count` (the row's own `number_of_objects`), `utc_offset`,
and

- `reason`, the name of its check after `rec_`: `orphan` (its deployment
  is not in `deployments.csv`; blank pictures too), `no_timestamp`,
  `no_name`, `outside`, or `model_only` where `model_only = "drop"`
  (next section). A row with two reasons is under the first of these.

- `side` and `gap_days`, for an `outside` row: `before` its deployment's
  start or `after` its end, and how many days from it.

`time` is moved to UTC as the table's is, but an `orphan`'s is as the
camera wrote it, since its deployment's offset is not known. The rows
follow the deployments, then time, with the orphans last. The pictures a
`drop` or a `drop_files` fix leaves out are not listed.

To put a picture back, correct what dropped it with a fix (its
deployment's dates, or a clock that reset: see "Fixes") and read the
bundle again. A row added to the table by hand must meet
[`pk_records_check()`](https://newgraphenvironment.github.io/peek/reference/pk_records_check.md),
which refuses a time outside its unit's `start` and `end` and two rows
of one taxon at one second.

## Identifications no person made

Wildlife Insights' model names what it sees in a picture, and a person
may then confirm or change it. An image whose `identified_by` is
`Computer vision` was named by the model alone. With
`model_only = "keep"`, the default, it is a detection like any other.
With `"drop"` it is left out, before the rows of one second become one,
so a second a person also identified keeps the person's taxon and count.
The check `rec_model_only` counts the rows left out. The camera was
still out, so a deployment left with no detection keeps its row with no
taxon: a picture nobody reviewed is then read as nothing seen. Rows
written by `Batch Upload`, and rows with no `identified_by`, are kept:
who identified them is not recorded. The check `id_model` counts the
images of an animal species the model alone named, whichever is chosen.

## What stops the read

Only what would make the table wrong: a missing file; a file that is not
clean CSV in UTF-8 (a line or a quoted field cut short, a stray quote, a
record with more or fewer fields than its header, a header that repeats
a column, lines ended by a carriage return alone, a NUL byte, text that
is not UTF-8); image files split as `images_0.csv`, `images_1.csv`, ...
that do not share one header, skip a number, or sit beside an
`images.csv`; a column the reader reads that is missing; a filled date,
number or flag that does not parse, or a count that is not a whole
number; an `is_blank` that disagrees with the label; a `class` that is
neither a taxon nor one of the model's codes; a repeated
`deployment_id`; no deployment at all; a deployment with no start or
end, or ending before it starts; a deployment with no place name whose
`deployment_id` is another deployment's place name; and a fix that does
not fit the bundle.

## The checks

`attr(x, "checks")` is a table with one row per check: `id`, `group`
(`read`, `coordinates`, `time`, `effort`, `equipment`,
`identifications`, `records`), `check`, `value`, `verdict` (`pass`,
`found` or `info`) and `n`, the count `value` states first. A `found`
row is worth reading before a fit: a place with two coordinates or two
names on one point, deployments that overlap at one place, a deployment
with more than half its images outside its dates (its clock set wrong?),
images identified by the model alone, a label with no class the reader
has not seen before, no `utc_offset` given (`time_utc_offset`), and a
deployment whose offset is more than 4 hours from its longitude's, one
hour for each 15 degrees, round the clock (`time_offset_longitude`): no
clock in the time zone database is set more than about 3 hours from its
place's, so such an offset may be given with its sign turned round, or
be a clock set to UTC far from Greenwich, which it also flags. A sign
turned round whose offset still lies within 4 hours of the longitude's
is not seen.

`time_shared_pictures` is `found` where two deployments hold a picture
of one file name at one second, by the times the cameras wrote: one
camera's pictures filed under another as well, which are then recorded
at a place they were not taken at. It counts the pairs of deployments
and names the first five, with how many pictures each shares. Where part
of a deployment is another's, a `drop_files` fix leaves it out; where a
whole deployment was uploaded twice, a `drop` fix does (see "Fixes"). A
file renamed when it was copied is not seen, nor is a picture on a whole
minute: cameras set to take one on the hour share names and times by
chance, and some cameras write no seconds.

Whether a named place lies inside its country or a protected area is not
checked: that needs a boundary file.

`attr(x, "deployments")` holds one row per deployment, with its `site`,
`placename`, `longitude`, `latitude`, `fuzzed`, `camera_id`,
`feature_type`, `event_name` (the bundle's name for a round of
deployments, such as a year), `start` and `end`, in UTC where an offset
was given, and `utc_offset`, for covariates and for grouping visits:
[`pk_history_units()`](https://newgraphenvironment.github.io/peek/reference/pk_history_units.md)
makes a place in one round a unit, by the event name joined to the
records by `visit`. A fuzzed deployment's coordinates are not where it
was.

These two attributes and `dropped` (above) are read from the result as
it comes back: taking columns from the table, or running
[`pk_records_check()`](https://newgraphenvironment.github.io/peek/reference/pk_records_check.md)
on it, drops them.

## Fixes

`fixes` corrects the bundle before it is read, one row per change, each
with its reason: `deployment_id`, `field`, `from`, `to` and `reason`.
`field` is `start_date`, `end_date`, `placename`, `longitude`,
`latitude` or `feature_type`, and the deployment's value is set to `to`,
once `from` is checked against the bundle's own text (a place name as
trimmed), so a fix stops rather than land on a bundle that has changed
under it; `timestamp`, which moves the times of its pictures (below);
`drop_files`, which leaves out a run of its pictures (below); or `drop`,
which removes the deployment and its images (a deployment uploaded
twice), with `from` and `to` empty. An `accept` row is counted and
changes nothing. Other columns are ignored, but for the two named below,
so pass only the bundle's own rows.

A camera whose clock reset, as one can when its batteries are changed,
writes times years from the true ones, and its pictures are dropped as
outside its deployment. A `timestamp` fix puts them back: `from` is the
time the camera wrote on one picture, `to` is that picture's true time,
and every picture of the deployment moves by the difference. Both are
written `YYYY-MM-DD HH:MM:SS`, on the camera's clock as `utc_offset`
describes it, not in UTC. A `time` in `attr(x, "dropped")` is what the
camera wrote where the read was given no `utc_offset` and no `timestamp`
fix moved it; read with an offset, add `utc_offset` hours to it first.

Where the clock reset part way through, two optional columns say which
pictures move: `window_from` and `window_to`, the first and last times
to move, as the camera wrote them, both included. An empty one is open,
and both empty, or the columns left out, move the whole deployment. A
deployment may have several windows, each with its own fix. Every window
is matched on the times as written, before any is moved, so two resets
to one date, whose pictures carry the same times, cannot be told apart
and move together.

The read stops where a `timestamp` fix names a time no picture in its
window has, where two windows share a picture, where a window is given
for another field, where the same deployment is dropped, and where any
picture it moves, a blank one too, falls on a date outside the
deployment's dates, as the other fixes leave them. A picture moved to a
time on those dates but before the start or after the end is dropped as
`outside`, as any other is. The check `read_fixes_timestamp` counts the
pictures moved, and `read_fixes` the changes to a deployment.

Pictures of one camera copied into another's folder before upload are in
the bundle twice, once at a place they were not taken at. A `drop_files`
fix leaves them out of the deployment it names: `from` and `to` are the
first and last file names of the run, as `images.csv` writes them
(`filename`), both left out with every picture between them, blank or
not. For one picture, give its name twice. Give the names as text: a
number does not keep a name's zeros or all its digits, so the read stops
on one (a CSV given by its path is read as text). Names are in the order
of their numbers, so `9.JPG` comes before `10.JPG`, and a run holds only
names that differ from its ends in nothing but their numbers. A video
(`.MP4`) or a renamed copy (`IMG_0412 - Copy.JPG`) between them stays,
as does a picture with no file name, and one with a file name can have a
fix of its own: a deployment may have several. **A run takes every
picture so numbered between its ends**, the deployment's own too if any
are there.

The read stops where either name is not one of the deployment's
pictures, where `from` comes after `to`, where the two names differ in
more than their numbers, where two runs share a picture, where the runs
hold all the deployment has or the same deployment is dropped (`drop` is
the fix for that), and where the names do not follow the order the
pictures were taken in, by the times the camera wrote. Where those times
go back inside a run, because the clock reset or the names started
again, give one fix for each side of the step. Where one name stands at
two times, a name cannot say which picture is meant, and this fix cannot
leave either out.

Runs are left out before a `timestamp` fix moves any picture, so that
fix must name a picture that is left. The records are then those of a
bundle that never held the run. The check `read_fixes_files` counts the
pictures left out; `read_rows`, `read_is_blank_filled`,
`read_padded_label`, `read_initial` and `read_labels_new` count the
files as they were read, the run's rows too.

## See also

[`pk_records_check()`](https://newgraphenvironment.github.io/peek/reference/pk_records_check.md),
[`pk_events_group()`](https://newgraphenvironment.github.io/peek/reference/pk_events_group.md),
[`pk_history_build()`](https://newgraphenvironment.github.io/peek/reference/pk_history_build.md)

## Examples

``` r
dir <- system.file("extdata", "wi_example", package = "peek")
x <- pk_records_wi(dir, survey = "example")
head(x)
#>    survey site visit replicate      start                 end   effort
#> 1 example  P01 P01_a      <NA> 2021-03-01 2021-04-15 23:59:59 45.99999
#> 2 example  P01 P01_a      <NA> 2021-03-01 2021-04-15 23:59:59 45.99999
#> 3 example  P01 P01_a      <NA> 2021-03-01 2021-04-15 23:59:59 45.99999
#> 4 example  P01 P01_a      <NA> 2021-03-01 2021-04-15 23:59:59 45.99999
#> 5 example  P01 P01_a      <NA> 2021-03-01 2021-04-15 23:59:59 45.99999
#> 6 example  P01 P01_a      <NA> 2021-03-01 2021-04-15 23:59:59 45.99999
#>   effort_unit                time                  taxon detected count
#> 1         day 2021-03-01 00:10:00           Setup_Pickup        1     1
#> 2         day 2021-03-02 04:07:23          Pecari tajacu        1     6
#> 3         day 2021-03-02 23:39:24    Dasyprocta punctata        1     1
#> 4         day 2021-03-03 00:41:53 Odocoileus virginianus        1     2
#> 5         day 2021-03-03 20:37:33 Odocoileus virginianus        1     1
#> 6         day 2021-03-04 05:53:03          Pecari tajacu        1     6
#>   utc_offset
#> 1         NA
#> 2         NA
#> 3         NA
#> 4         NA
#> 5         NA
#> 6         NA

# what the bundle holds that is worth reading before a fit
checks <- attr(x, "checks")
checks[checks$verdict == "found", c("id", "value")]
#>                       id                                            value
#> 5  read_padded_placename                                                1
#> 6           read_initial                                                1
#> 21    coord_design_point                                           1 of 6
#> 24     time_no_timestamp                       1 images, in 1 deployments
#> 25    time_outside_dates              1 of 1,055 images, in 1 deployments
#> 31       time_utc_offset none: the times are the cameras' clocks, not UTC
#> 37      effort_no_images                                    1 of 8: P06_a
#> 39           equip_model                         7 of 8: Model A, Model B
#> 40              id_model                                        74 of 772
#> 42            rec_orphan                                                1
#> 43      rec_no_timestamp                                                1
#> 45           rec_outside                                                1

# the pictures the read dropped, and why
attr(x, "dropped")[c("deployment_id", "time", "taxon", "reason", "side", "gap_days")]
#>   deployment_id                time               taxon       reason  side
#> 1         P02_a 2021-05-30 03:12:44       Puma concolor      outside after
#> 2         P03_a                <NA>     Tapirus bairdii no_timestamp  <NA>
#> 3         P09_a 2021-04-02 11:20:05 Dasyprocta punctata       orphan  <NA>
#>   gap_days
#> 1 1.133854
#> 2       NA
#> 3       NA

# only what a person identified, or may have
reviewed <- pk_records_wi(dir, survey = "example", model_only = "drop")
sum(x$detected) - sum(reviewed$detected)
#> [1] 27

# weeks of camera days as the visits, for one species
pk_history_build(x, taxon = "Odocoileus virginianus", visit = 7)
#>       2021-03-01 2021-03-08 2021-03-15 2021-03-22 2021-03-29 2021-04-05
#> F01_a          1          1          0          1          1          0
#> P01            1          1          1          1          1          1
#> P02            1          1          1          1          1          1
#> P03            1          1          1          1          1          1
#> P04            1          1          1          0          1          1
#> P05            0          0          0          0          0          0
#> P06            0          0          0          0          0          0
#>       2021-04-12 2021-04-19 2021-04-26 2021-05-03 2021-05-10 2021-05-17
#> F01_a          1          0          1          0          0          0
#> P01            1          0          1          0          1          0
#> P02            1          1          1          0          1          1
#> P03            1          0          1          1          0          1
#> P04            1          0          1          0          1          1
#> P05            0          0          0          0          0          0
#> P06            0          0          0          0          0          0
#>       2021-05-24
#> F01_a         NA
#> P01            1
#> P02            1
#> P03            1
#> P04            1
#> P05            0
#> P06            0

# the round of the survey each deployment was in, joined by deployment, makes a unit of a
# place in one round with pk_history_units(); this bundle leaves its event names empty
dep <- attr(x, "deployments")
x$event_name <- dep$event_name[match(x$visit, dep$deployment_id)]
# units <- pk_history_units(x, by = "event_name")

# the cameras were set to Costa Rica's clock, six hours behind UTC: read so, the times are
# instants in UTC, which times of day need
x <- pk_records_wi(dir, survey = "example", utc_offset = -6)
head(x[c("visit", "time", "utc_offset")])
#>   visit                time utc_offset
#> 1 P01_a 2021-03-01 06:10:00         -6
#> 2 P01_a 2021-03-02 10:07:23         -6
#> 3 P01_a 2021-03-03 05:39:24         -6
#> 4 P01_a 2021-03-03 06:41:53         -6
#> 5 P01_a 2021-03-04 02:37:33         -6
#> 6 P01_a 2021-03-04 11:53:03         -6
```
