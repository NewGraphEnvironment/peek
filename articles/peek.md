# From Detection Records to What Was Missed

Cameras at 60 sites photographed deer at 42% of them. Deer were at 52%:
at 6 more sites they were there, and no camera caught them in 12 weeks.
From the same pictures, peek puts deer at 52% of sites, with a 95%
interval from 35% to 68%.

The survey is simulated, which is how the share deer were at is known.
The fit landed close to it here. On another survey it can land farther
off, and the interval is there to say so: one survey of this size puts
deer at somewhere between about a third and two thirds of sites.

![Three rows on an axis from 0 to 100% of sites. Deer were photographed
at 42%, fitted at 52% with an interval from 35% to 68%, and were at
52%.](peek_files/figure-html/answer-figure-1.png)

One survey, three shares of its sites: where cameras photographed deer
(filled square), what peek estimates from those pictures (filled dot,
with its 95% interval as a line), and where deer were (open circle, and
the dashed line through all three rows).

A survey arrives as records: a camera was out from one date to another
and took these pictures; a pass was fished and caught these fish. A
model of what was missed needs something else: for each site, a row of
visits, each marked detected, not detected or not made. That table is a
**detection history**. peek gets from the first to the second in three
steps, and each one is a choice you state: how close two pictures must
be to count as one event, what a day or a week of effort is, and what
one visit is.

## What goes in?

One table, the same for every kind of survey. Each row says what one
stretch of looking found for one taxon. The survey above comes with the
package, so every line on this page can be run:

``` r

library(peek)
records <- readRDS(system.file("extdata", "records_start.rds", package = "peek"))
```

It is 60 sites with a camera at each for up to 12 weeks, drawn so that a
site has a 50% chance of having mule deer (`Odocoileus hemionus`), and a
week at a site that has them a 15% chance of detecting them.

``` r

pk_records_check(records)[5:8, c("site", "start", "end", "time", "taxon", "detected")]
#>     site      start        end                time               taxon detected
#> 5 site05 2025-06-02 2025-08-25                <NA>                <NA>        0
#> 6 site06 2025-06-02 2025-08-25 2025-06-02 07:10:09 Odocoileus hemionus        1
#> 7 site06 2025-06-02 2025-08-25 2025-06-02 07:16:34 Odocoileus hemionus        1
#> 8 site06 2025-06-02 2025-08-25 2025-06-02 07:31:24 Odocoileus hemionus        1
```

[`pk_records_check()`](https://newgraphenvironment.github.io/peek/reference/pk_records_check.md)
returns the table or stops with every problem it found. Three things a
table can say, and the rest of the pipeline keeps apart:

- **Not surveyed.** There is no row. Three cameras here came in after 10
  weeks.
- **Surveyed, nothing detected.** The row has no taxon: the camera was
  out and took no picture, as at site05 above.
- **Surveyed, and cannot say.** `detected` is `NA`. One camera here
  failed for its last 2 weeks.

## How many times was it seen?

The cameras took 164 pictures of deer. A deer that stands in front of a
camera is photographed several times, so pictures are grouped into
events: a picture joins the event of the one before it unless a set time
has passed.

``` r

events <- pk_events_group(records, window = 30)
length(unique(na.omit(events$event)))
#> [1] 48
```

With a 30 minute window the 164 pictures are 48 events. With a 5 minute
window they are 131: the window is a choice, and a count of events means
nothing without it.

## How much looking was done?

``` r

effort <- pk_effort_tally(records, by = "week")
head(effort, 3)
#>      survey   site     period units days
#> 1 simulated site01 2025-06-02     1    7
#> 2 simulated site01 2025-06-09     1    7
#> 3 simulated site01 2025-06-16     1    7
sum(effort$days)
#> [1] 4998
```

The survey holds 4,998 camera days, the failed camera’s last weeks among
them. Days and weeks are counted in UTC, the time zone the table’s times
are in, so a picture and the effort around it fall in the same week on
any computer. In a table that carries its cameras’ offset from UTC, as
[`pk_records_wi()`](https://newgraphenvironment.github.io/peek/reference/pk_records_wi.md)
writes it, they are counted on the cameras’ clock.

## What is a visit?

A model needs each site looked at more than once. For cameras a visit is
a stretch of days, and its length is yours to choose. Here it is a week,
and these are three sites’ last five:

``` r

history <- pk_history_build(records, taxon = "Odocoileus hemionus", visit = 7)
dim(history)
#> [1] 60 12
history[c("site07", "site09", "site12"), 8:12]
#>        2025-07-21 2025-07-28 2025-08-04 2025-08-11 2025-08-18
#> site07          0          0          0         NA         NA
#> site09          0          1          1          0          0
#> site12          0          0          0         NA         NA
```

site07’s camera came in after 10 weeks and site12’s failed after 10, so
both end in `NA`: for different reasons, and with the same meaning for a
fit.

![Two panels side by side with the same 20 sites as rows and 12 weeks
across. The left shows each camera's time out as a bar with points for
pictures of deer; the right shows a grid of ones, zeros and NAs, with a
one in each week that has a
point.](peek_files/figure-html/picture-1.png)

The first 20 sites, as records and as the detection history they become.
On the left a grey bar is a camera that was out, an orange bar one that
failed, and a point a picture of deer, or several taken minutes apart.
On the right each cell is one week at one site: 1 where there is a
picture (dark), 0 where the camera was out and took none (grey), and NA
where no camera was out or it failed (blank). Dashed lines on the left
mark where weeks begin.

Deer were at site04, site05, site18 and site20, and no picture shows it.
There is no 1 in their rows, nor in those of sites with no deer, such as
site01: nothing in a site’s own row tells the two apart.

## What was missed?

A fit cannot say which of those sites had deer, but it can say how many.
At the sites that did show deer, most weeks did not, so a week often
misses them, and how often says how many sites with deer would show none
in the whole survey. The fit needs the unmarked package, which
`pak::pak("unmarked")` installs, and it writes a share as a decimal, 60%
as 0.6:

``` r

# the share of sites where deer were photographed
mean(rowSums(history, na.rm = TRUE) > 0)
#> [1] 0.417

fit <- pk_fit_occupancy(history, nsim = 0)
fit$estimates
#>   parameter estimate     se  lower upper
#> 1       psi    0.516 0.0875 0.3488 0.679
#> 2         p    0.130 0.0230 0.0916 0.182

# the share deer were at, which only a simulated survey can tell you
mean(attr(records, "truth")$z)
#> [1] 0.517
```

`psi` is the share of sites deer were at, called **occupancy**, and `p`
is the chance that one visit detects them at a site they were at, called
**detection**. Cameras photographed deer at 42% of sites, the fit puts
them at 52%, and they were at 52%. The fit puts the chance that a week
detects them at 13%, and the survey was drawn with 15%. What the fit
does, how close it comes over thousands of surveys and where it fails is
in [Occupancy from Repeat
Visits](https://newgraphenvironment.github.io/peek/articles/occupancy.md).

## What does the choice of visit change?

``` r

fortnight <- pk_history_build(records, taxon = "Odocoileus hemionus", visit = 14)
dim(fortnight)
#> [1] 60  6
pk_fit_occupancy(fortnight, nsim = 0)$estimates
#>   parameter estimate     se lower upper
#> 1       psi    0.535 0.0952 0.352 0.709
#> 2         p    0.225 0.0421 0.153 0.318
```

The same records cut into fortnights give 6 visits where there were 12,
and a detection probability of 23% where it was 13%: a fortnight is more
likely to detect deer than a week. Detection probability is always per
visit, so it is reported with the visit’s length. Occupancy is a share
of sites, whatever the visit, and moves little: 54% where it was 52%.

Other surveys come with their visits made. An electrofishing visit’s
passes, or the PCR replicates run on one water sample, are the repeats:
`visit = "replicate"` puts them in the columns, with one row for each
site on each visit. A survey with both levels of repeats, several water
samples at a site and several PCR replicates of each, keeps them apart
with `replicate = TRUE`: sites by visits by replicates, which is what
[`pk_fit_multiscale()`](https://newgraphenvironment.github.io/peek/reference/pk_fit_multiscale.md)
takes. Each site’s visits are numbered from 1 there, and each visit’s
replicates, with their own names kept beside the array.

## What does it not do?

- **It reads three sources so far.**
  [`pk_records_fdis()`](https://newgraphenvironment.github.io/peek/reference/pk_records_fdis.md)
  reads electrofishing passes from the files the knowledge package
  writes from the provincial electrofishing export.
  [`pk_records_wi()`](https://newgraphenvironment.github.io/peek/reference/pk_records_wi.md)
  reads a camera-trap project’s Wildlife Insights download. And eDNA
  results, as a CSV or a workbook, are read by
  [`pk_records_pcr_long()`](https://newgraphenvironment.github.io/peek/reference/pk_records_pcr_long.md)
  where the file has a row for each PCR and by
  [`pk_records_pcr_wide()`](https://newgraphenvironment.github.io/peek/reference/pk_records_pcr_wide.md)
  where it has a column for each. For anything else the table is the
  starting point.
- **It does not know whether a site’s visits are repeats of one state.**
  A multi-scale or an occupancy fit takes them to be. A station sampled
  for eDNA on dates months apart, or before and after a treatment meant
  to remove the species, may have changed in between, and the records
  look the same either way.
- **It does not guess a zero.** A unit in the table was surveyed, and a
  taxon it does not name was not detected there. Where a survey could
  not have recorded a species (an assay not run, a catch too mixed to
  tell), the table needs a row for that species with `detected` `NA`.
  The readers write it; whoever builds the table by hand has to.
- **It does not leave out a short visit unless told to.** A camera set
  two days before a period ends has a first visit of two days, and it is
  a visit like the others. `min_share` in
  [`pk_history_build()`](https://newgraphenvironment.github.io/peek/reference/pk_history_build.md)
  leaves out a visit shorter than the share of the period you give, and
  [`pk_history_days()`](https://newgraphenvironment.github.io/peek/reference/pk_history_days.md)
  gives each visit’s days, which a fit can take as a covariate of
  detection.
- **One detection history does not serve every fit.** It holds one
  species. How many species there are is estimated from a table of
  species by sites, which
  [`pk_history_matrix()`](https://newgraphenvironment.github.io/peek/reference/pk_history_matrix.md)
  makes, and how much two species’ daily activity overlaps from the
  times of day they were detected, which
  [`pk_history_times()`](https://newgraphenvironment.github.io/peek/reference/pk_history_times.md)
  gives. A removal fit takes the catch on each pass, which
  [`pk_history_build()`](https://newgraphenvironment.github.io/peek/reference/pk_history_build.md)
  gives with `count = TRUE`.
