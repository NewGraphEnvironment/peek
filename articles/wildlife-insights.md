# Detection Records from a Wildlife Insights Download

Wildlife Insights is a platform where camera-trap projects store,
identify and share their pictures, and a project’s public download (a
**bundle**) holds its cameras, where and when each was set, and one row
for each picture.
[`pk_records_wi()`](https://newgraphenvironment.github.io/peek/reference/pk_records_wi.md)
turns a bundle into peek’s table of detection records, the table every
later step reads. The simulated bundle below holds 8 deployments and
1,057 pictures. It reads into 529 detections, with a row for each
deployment that detected nothing, and a table of checks that says what
in the bundle is worth reading before a fit.

## What does a bundle hold?

A **deployment** is one camera set at one place from one date to
another. It is one survey unit in peek’s table: a visit, named by its
`deployment_id`, at a site, named by its place. A camera swapped at one
place is two visits at one site.

A **picture** is one row of `images.csv`, identified to a taxon, or
labelled. A picture of nothing is **blank**: its label is `Blank`, or
one of the two ways Wildlife Insights’ model writes that it returned
nothing (`No CV Result`, `CV Failed`). Every other picture is a
detection, under its genus and species where both are given, and
otherwise under its label.

A deployment is **fuzzed** where it recorded a threatened species:
Wildlife Insights hides its place and leaves its place name empty. Such
a deployment is a site of its own.

## What does one bundle look like?

``` r

dir <- system.file("extdata", "wi_example", package = "peek")
x <- pk_records_wi(dir, survey = "example")
head(x[c("site", "visit", "start", "end", "time", "taxon", "count")])
#>   site visit      start                 end                time                  taxon
#> 1  P01 P01_a 2021-03-01 2021-04-15 23:59:59 2021-03-01 00:10:00           Setup_Pickup
#> 2  P01 P01_a 2021-03-01 2021-04-15 23:59:59 2021-03-02 04:07:23          Pecari tajacu
#> 3  P01 P01_a 2021-03-01 2021-04-15 23:59:59 2021-03-02 23:39:24    Dasyprocta punctata
#> 4  P01 P01_a 2021-03-01 2021-04-15 23:59:59 2021-03-03 00:41:53 Odocoileus virginianus
#> 5  P01 P01_a 2021-03-01 2021-04-15 23:59:59 2021-03-03 20:37:33 Odocoileus virginianus
#> 6  P01 P01_a 2021-03-01 2021-04-15 23:59:59 2021-03-04 05:53:03          Pecari tajacu
#>   count
#> 1     1
#> 2     6
#> 3     1
#> 4     2
#> 5     1
#> 6     6
```

![Detections in each deployment of the simulated bundle, by taxon. P01
had two deployments, one after the other; F01 is fuzzed, so it is its
own site. P05's camera took only blank pictures and P06's took none, so
they have no bar, and each keeps one row that says it detected
nothing.](wildlife-insights_files/figure-html/per-deployment-1.png)

Detections in each deployment of the simulated bundle, by taxon. P01 had
two deployments, one after the other; F01 is fuzzed, so it is its own
site. P05’s camera took only blank pictures and P06’s took none, so they
have no bar, and each keeps one row that says it detected nothing.

The set-up shots are detections too, under their label `Setup_Pickup`,
as people and vehicles are. A history is built for one taxon, so they
stay out of it unless asked for.

## What does the reader decide?

**An end written at midnight is a date.** Many projects record a
deployment’s dates and not its times, and write each as midnight. Read
strictly, every picture taken on a deployment’s last day would fall
after its end. So an end written at `00:00:00` is read as the last
second of that date, and a real time is kept: 7 of the 8 deployments
here end at midnight.

**A picture outside its deployment is dropped, and counted.** A picture
timed before its deployment’s start or after its end has no unit to
belong to. In real bundles most such pictures are set-up shots, taken
before the recorded start. A deployment’s clock set wrong shows here
too, as many of its pictures outside its dates, and the checks name it.

**One row per taxon and second.** A camera fires bursts, and one picture
can be written as several rows (an adult and its young). The reader
keeps one row for each taxon at each second of a deployment. Its count
adds up the rows of one picture, which are different animals, and keeps
the largest total among the pictures of that second, which show the same
animals again.

**A picture only the model named is a detection, unless you ask
otherwise.** Wildlife Insights’ model names what it sees, and a person
may then confirm or change it. Where nobody did, the model can name a
species that does not live there. With `model_only = "drop"` those
pictures are left out: 74 of them here, which takes the detections from
529 to 502. The cost is that an animal in a picture nobody reviewed is
then read as not seen. The table counts what the default left out, so
its row for these pictures reads 0.

| what the reader did | how many |
|:---|---:|
| images of a deployment deployments.csv lacks, dropped | 1 |
| detections with no timestamp, dropped | 1 |
| images not blank that name no taxon and no label, dropped | 0 |
| detections outside their deployment’s start and end, dropped | 1 |
| detections only Wildlife Insights’ model identified, dropped (none unless `model_only = "drop"`) | 0 |
| detections of a taxon in a second the deployment already has, merged into it | 253 |
| deployments whose end, written at midnight, is read as the end of that date | 7 |
| deployments with no detection, kept as one no-taxon row | 2 |

What the reader dropped, merged and decided in the simulated bundle.
{.table}

Of the 785 pictures that are not blank, 3 were dropped and 253 merged
into a row of their second. The dropped ones come back beside the
records, a row each, with the reason and, for a picture outside its
deployment, how many days before its start or after its end it was
taken:

``` r

attr(x, "dropped")[c("deployment_id", "time", "taxon", "reason", "side", "gap_days")]
#>   deployment_id                time               taxon       reason  side gap_days
#> 1         P02_a 2021-05-30 03:12:44       Puma concolor      outside after     1.13
#> 2         P03_a                <NA>     Tapirus bairdii no_timestamp  <NA>       NA
#> 3         P09_a 2021-04-02 11:20:05 Dasyprocta punctata       orphan  <NA>       NA
```

Here `orphan` is a picture of a deployment the bundle does not hold.

## Which clock are the times on?

A camera writes its own clock, set to some time zone, and a bundle does
not say which. peek’s table holds instants in UTC, so the reader takes
the cameras’ **offset from UTC**: the hours a camera’s clock was ahead
of UTC, negative west of Greenwich. The simulated cameras keep Costa
Rica’s clock, six hours behind UTC, so their offset is -6.

``` r

x_utc <- pk_records_wi(dir, survey = "example", utc_offset = -6)
deer <- which(x$taxon == "Odocoileus virginianus")[1]
data.frame(camera = x$time[deer], utc = x_utc$time[deer], utc_offset = x_utc$utc_offset[deer])
#>                camera                 utc utc_offset
#> 1 2021-03-03 00:41:53 2021-03-03 06:41:53         -6
```

The first deer picture was taken at 00:41 on the camera’s clock, which
is 06:41 in UTC. Read without the offset, the times are the cameras’
clocks, `utc_offset` is `NA` on every row, and a check says so. The step
that turns times into times of day,
[`pk_history_times()`](https://newgraphenvironment.github.io/peek/reference/pk_history_times.md),
reads each time as an instant in UTC and moves it by its site’s
longitude, so it stops on such a table rather than move a camera’s clock
twice:

``` r

sites <- dep[!duplicated(dep$site), c("site", "latitude", "longitude")]
pk_history_times(x[deer, ], sites, time = "mean_solar")
#> Error:
#> ! `x` has 1 timed detection whose `utc_offset` is `NA`: its time is a camera's clock, not UTC, so no time of day can be read from it. Read the bundle again with `pk_records_wi(utc_offset = )`, the hours the cameras' clocks are ahead of UTC (negative west).
```

With the offset, the picture comes back at its time by the sun at its
site, 4 minutes for each degree of longitude east of the 90 degrees west
that the cameras’ clock keeps:

``` r

by_sun <- pk_history_times(x_utc[deer, ], sites, time = "mean_solar")[[1]]
format(as.POSIXct(by_sun / (2 * pi) * 86400, origin = "1970-01-01", tz = "UTC"), "%H:%M")
#> [1] "01:05"
```

The read’s own rules (the end at midnight, the pictures dropped and
merged, the checks) are decided on the camera’s clock, and the move to
UTC is made last, so the offset changes no count in the tables above.

## What if a camera’s clock reset?

A camera can lose its clock, when its batteries are changed for example,
and write a date years from the true one on every picture after. To show
one, the times of deployment `P04_a` are set back in a copy of the
bundle, as if its camera had started from midnight on 1 January 2018:

``` r

y <- pk_records_wi(reset_dir, survey = "example")
lost <- attr(y, "dropped")
lost <- lost[lost$deployment_id == "P04_a", ]
head(lost[c("image_id", "time", "taxon", "reason", "side", "gap_days")], 3)
#>   image_id                time         taxon  reason   side gap_days
#> 3 img00641 2018-01-01 00:00:00  Setup_Pickup outside before     1157
#> 4 img00715 2018-01-01 04:34:04 Pecari tajacu outside before     1157
#> 5 img00716 2018-01-01 04:34:04 Pecari tajacu outside before     1157
```

Every detection of the deployment is dropped, each more than 1,000 days
before its start, and the deployment reads as a camera that saw nothing.
The time one picture was really taken puts them all back. The first
picture is the set-up shot, and the camera was set up at 09:25 on 3
March 2021, so a **fix** gives the time the camera wrote on it, the time
it was taken, and the reason:

``` r

fix <- data.frame(
  deployment_id = "P04_a", field = "timestamp", from = "2018-01-01 00:00:00", to = "2021-03-03 09:25:00",
  reason = "clock reset; set up at 09:25 on 3 March 2021 by the field notes"
)
z <- pk_records_wi(reset_dir, survey = "example", fixes = fix)
c(reset = sum(y$detected[y$visit == "P04_a"]), fixed = sum(z$detected[z$visit == "P04_a"]))
#> reset fixed 
#>     0   108
```

Every picture of the deployment moves by the same amount, 200 here with
the blank ones, and the records are again those of the bundle with the
right times. The downloaded files are not changed. Where a clock reset
part way through a deployment, two more columns, `window_from` and
`window_to`, limit the fix to the pictures between two times, as the
camera wrote them. The read stops if no picture has the time the fix
names, or if a moved picture would fall on a date outside its
deployment’s.

## What if pictures were filed under two cameras?

Files from one camera’s card can be copied into another camera’s folder
before the upload. The bundle then holds those pictures twice, once at a
place they were not taken at, and where their dates lie inside the
second camera’s deployment no date gives them away. To show it, pictures
5 to 62 of deployment `P04_a` are filed under `P02_a` as well in a copy
of the bundle, where `P04_a`’s files are numbered in the order they were
taken, as a camera numbers them:

``` r

twice <- pk_records_wi(filed_dir, survey = "example")
checks <- attr(twice, "checks")
checks[checks$id == "time_shared_pictures", c("id", "value", "verdict")]
#>                      id                                value verdict
#> 30 time_shared_pictures 1 pairs: P02_a / P04_a (58 pictures)   found
```

The check is `found` where two deployments hold a picture of one file
name at one second. It counts such pairs of deployments and names the
first five. Which of a pair the pictures do not belong to, and from
which file to which, is for the caller to find, in `images.csv` and the
field notes. The fix `drop_files` then leaves the run out of that
deployment, by its first and last file names:

``` r

fix <- data.frame(
  deployment_id = "P02_a", field = "drop_files", from = "IMG_0005.JPG", to = "IMG_0062.JPG",
  reason = "P04's pictures, copied into P02's folder"
)
once <- pk_records_wi(filed_dir, survey = "example", fixes = fix)
c(filed_twice = sum(twice$detected[twice$visit == "P02_a"]), fixed = sum(once$detected[once$visit == "P02_a"]))
#> filed_twice       fixed 
#>         166         134
```

The 58 pictures leave `P02_a`, the blank ones too, and the records are
again those of the bundle that never held them there. File names are put
in the order of their numbers, and a run takes every picture between its
ends that is numbered the same way. The read stops where that order is
not the order the pictures were taken in, as where a camera’s names
started again inside the run. The check does not see a picture renamed
when it was copied, or one taken on a whole minute, since cameras set to
take one on the hour share names and times by chance.

## What should be read before a fit?

``` r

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
```

Each check is a row, and none stops the read. A `found` row is worth
reading before a fit: a place given two coordinates, two place names on
one point, deployments that overlap at one place, a deployment with more
than half its pictures outside its dates, two deployments that hold the
same pictures, a camera that took no pictures at all (its days still
count as effort, read as days with no animal), pictures identified by
the model alone, and a read given no offset from UTC, as this one was.
The read stops only where the table it would return would be wrong: a
file missing, a date that does not parse, a deployment with no end.

The deployments come back beside the records, with their coordinates,
camera, feature type and the bundle’s event name, for covariates and for
grouping deployments into units such as a place in one year:

``` r

head(attr(x, "deployments")[c("deployment_id", "site", "longitude", "latitude", "fuzzed", "feature_type")])
#>   deployment_id site longitude latitude fuzzed feature_type
#> 1         P01_a  P01       -84     10.4  FALSE   Trail game
#> 2         P01_b  P01       -84     10.4  FALSE   Trail game
#> 3         P02_a  P02       -84     10.4  FALSE    Road dirt
#> 4         P03_a  P03       -84     10.4  FALSE   Trail game
#> 5         P04_a  P04       -84     10.4  FALSE Water source
#> 6         P05_a  P05       -84     10.4  FALSE   Trail game
```

## From the records to a history

The records go straight to a history. With a week of camera days as one
visit:

``` r

y <- pk_history_build(x, taxon = "Odocoileus virginianus", visit = 7)
dim(y)
#> [1]  7 13
y[, 1:6]
#>       2021-03-01 2021-03-08 2021-03-15 2021-03-22 2021-03-29 2021-04-05
#> F01_a          1          1          0          1          1          0
#> P01            1          1          1          1          1          1
#> P02            1          1          1          1          1          1
#> P03            1          1          1          1          1          1
#> P04            1          1          1          0          1          1
#> P05            0          0          0          0          0          0
#> P06            0          0          0          0          0          0
```

There is one row for each of the 7 sites and one column for each of the
13 weeks. A week a camera was not out is `NA`.

A week begins at midnight on the cameras’ clock. The table read with the
offset holds its times in UTC, and its column `utc_offset` says what the
clock was, so both reads give this same history.

These weeks are the same dates at every site, so a site can have a short
week at each end: the one its camera went out in and the one it came
down in. With `from = "site"` each site’s weeks count from its own first
`start`, and here only a site’s last week is then short. The columns are
the site’s first week, its second and so on, not dates.
[`pk_history_days()`](https://newgraphenvironment.github.io/peek/reference/pk_history_days.md)
gives the days a site had a camera out in each visit:

``` r

own <- pk_history_build(x, taxon = "Odocoileus virginianus", visit = 7, from = "site")
days <- pk_history_days(x, visit = 7, from = "site")
round(days, 1)
#>       1 2 3 4 5 6 7 8 9 10 11 12  13
#> F01_a 7 7 7 7 7 7 7 7 7  7  7 NA  NA
#> P01   7 7 7 7 7 7 7 7 7  7  7  7 7.0
#> P02   7 7 7 7 7 7 7 7 7  7  7  7 4.0
#> P03   7 7 7 7 7 7 7 7 7  7  7  7 3.0
#> P04   7 7 7 7 7 7 7 7 7  7  7  7 0.3
#> P05   7 7 7 7 7 7 7 7 7  7  7  7 1.0
#> P06   7 7 7 7 7 7 7 7 7  7  7  6  NA
```

Of 88 weeks, 5 are short, where weeks on the same dates have 12 of 90. A
short week detects less than a full one. In a survey of more than these
7 sites, a fit can keep every week and let detection depend on the days,
`p = ~ log(days)` with `visit = list(days = days)`, or `min_share` can
leave the short weeks out of the history.

## What does it not do?

- **It does not check where a place is.** Whether a place lies inside
  its country or a protected area needs a boundary file, and is left to
  the caller.
- **It does not make units.** Each deployment is a visit at its place. A
  unit such as a place in one season or one year is a choice made after
  the read, with
  [`pk_history_units()`](https://newgraphenvironment.github.io/peek/reference/pk_history_units.md):
  from the deployments’ event name, joined by deployment, or by cutting
  the deployments at days of the year.
- **It does not resolve names.** A taxon is the bundle’s own text, its
  genus initial removed where an epithet is written “U. arctos”. A names
  file is joined by the caller.
- **It does not know the cameras’ time zone.** A bundle does not say it,
  so the caller gives it as `utc_offset`, and a check flags an offset
  more than 4 hours from its longitude’s.
- **It does not know when a clock reset.** The dropped pictures and the
  checks show where one may have; the true time of a picture comes from
  the caller.
- **It does not fetch.** It reads a bundle already downloaded and
  unzipped.

## How was it checked?

Its tests write bundles by hand, each rule with a case whose answer is
written down. On two published bundles, the reader’s table was compared,
deployment by deployment, with the tables an earlier, untested reader
built from the same files. The comparison covered the deployments, their
places and dates, the pictures dropped and merged, and the detections of
each taxon. No difference was left without a cause.

## Data and software

The bundle is simulated by `data-raw/wi_example.R` in the package’s
source, and ships with it. It is read with
[`pk_records_wi()`](https://newgraphenvironment.github.io/peek/reference/pk_records_wi.md)
in the R package `peek` (Irvine 2026), and the figure is drawn with
`ggplot2` (Wickham 2016).

## References

Irvine, Allan. 2026. *peek: Turn Detection Records into What Was There
and How Often It Was Missed*. New Graph Environment Ltd.
<https://github.com/NewGraphEnvironment/peek>.

Wickham, Hadley. 2016. *ggplot2: Elegant Graphics for Data Analysis*.
Springer-Verlag New York. <https://ggplot2.tidyverse.org>.
