# Read a Wildlife Insights bundle into detection records

Reads the public download of a Wildlife Insights camera-trap project
(its `projects.csv`, `cameras.csv`, `deployments.csv` and `images.csv`)
and returns the detection-record table: one survey unit per camera
deployment, and one row for each taxon it detected at each second. The
checks the bundle needs before a fit, none of which needs the network,
come back with it.

## Usage

``` r
pk_records_wi(dir, survey, fixes = NULL, model_only = c("keep", "drop"))
```

## Arguments

- dir:

  The directory of the bundle, as unzipped.

- survey:

  The name of the dataset, written in `survey`. One string.

- fixes:

  Corrections to the bundle: a data frame, the path to a CSV, or `NULL`,
  the default, for none. See the section above.

- model_only:

  What to do with detections only Wildlife Insights' model identified:
  `"keep"`, the default, or `"drop"`. See the section above.

## Value

A detection-record table (see
[`pk_records_check()`](https://newgraphenvironment.github.io/peek/reference/pk_records_check.md),
which it passes), with the attributes `checks` and `deployments`
described above.

## What a row is

A deployment is a visit, named by its `deployment_id`, and its site is
its place name, trimmed of surrounding spaces. A camera swapped at one
place is two visits at one site. A deployment with no place name, as
every fuzzed deployment is (Wildlife Insights hides the place of one
that recorded a threatened species), is its own site, named by its
`deployment_id`. `start` and `end` are the deployment's dates as
written, read as UTC; an end written at midnight (`00:00:00`) is a date,
so the deployment runs to the last second of that date. `effort` is
`end` minus `start`, in days.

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

## What is dropped, and counted

A detection that cannot be placed in a deployment is dropped, and the
checks count it: an image whose deployment is not in `deployments.csv`,
one with no timestamp, one not blank that names no taxon and no label,
and one timed before its deployment's start or after its end. Set-up
shots taken before a camera's recorded start are most of the last.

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
has not seen before. Whether a named place lies inside its country or a
protected area is not checked: that needs a boundary file.

`attr(x, "deployments")` holds one row per deployment, with its `site`,
`placename`, `longitude`, `latitude`, `fuzzed`, `camera_id`,
`feature_type`, `event_name` (the bundle's name for a round of
deployments, such as a year) and `start` and `end`, for covariates and
for grouping visits:
[`pk_history_units()`](https://newgraphenvironment.github.io/peek/reference/pk_history_units.md)
makes a place in one round a unit, by the event name joined to the
records by `visit`. A fuzzed deployment's coordinates are not where it
was.

Both attributes are read from the result as it comes back: taking
columns from the table, or running
[`pk_records_check()`](https://newgraphenvironment.github.io/peek/reference/pk_records_check.md)
on it, drops them.

## Fixes

`fixes` corrects the bundle before it is read, one row per change, each
with its reason: `deployment_id`, `field`, `from`, `to` and `reason`.
`field` is `start_date`, `end_date`, `placename`, `longitude`,
`latitude` or `feature_type`, and the deployment's value is set to `to`,
once `from` is checked against the bundle's own text (a place name as
trimmed), so a fix stops rather than land on a bundle that has changed
under it; or `drop`, which removes the deployment and its images (a
deployment uploaded twice), with `from` and `to` empty. An `accept` row
is counted and changes nothing. Other columns are ignored, so pass only
the bundle's own rows.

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

# what the bundle holds that is worth reading before a fit
checks <- attr(x, "checks")
checks[checks$verdict == "found", c("id", "value")]
#>                       id                               value
#> 5  read_padded_placename                                   1
#> 6           read_initial                                   1
#> 19    coord_design_point                              1 of 6
#> 22     time_no_timestamp          1 images, in 1 deployments
#> 23    time_outside_dates 1 of 1,055 images, in 1 deployments
#> 32      effort_no_images                       1 of 8: P06_a
#> 34           equip_model            7 of 8: Model A, Model B
#> 35              id_model                           74 of 772
#> 37            rec_orphan                                   1
#> 38      rec_no_timestamp                                   1
#> 40           rec_outside                                   1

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
```
