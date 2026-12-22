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
into a row of their second.

## What should be read before a fit?

``` r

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
```

Each check is a row, and none stops the read. A `found` row is worth
reading before a fit: a place given two coordinates, two place names on
one point, deployments that overlap at one place, a deployment with more
than half its pictures outside its dates, a camera that took no pictures
at all (its days still count as effort, read as days with no animal),
and pictures identified by the model alone. The read stops only where
the table it would return would be wrong: a file missing, a date that
does not parse, a deployment with no end.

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
