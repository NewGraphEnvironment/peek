# From Detection Records to a History

A survey arrives as records: a camera was out from one date to another
and took these pictures; a pass was fished and caught these fish. A
model of what was missed needs something else: for each site, a row of
visits, each marked detected, not detected or not made. peek gets from
the first to the second in three steps, and each one is a choice you
state: how close two pictures must be to count as one event, what a day
or a week of effort is, and what one visit is.

## What goes in?

One table, the same for every kind of survey. Each row says what one
stretch of looking found for one taxon. The survey used here is
simulated: 60 sites with a camera at each for 8 weeks, where deer have a
60% chance of holding a site and a week at a site that holds them a 30%
chance of detecting them. Because it is simulated, the history it was
drawn from is known, and the last step can be checked against it.

``` r

records <- pk_records_check(records)
head(records[c("site", "visit", "start", "end", "time", "taxon", "detected")], 4)
#>     site    visit      start        end                time               taxon detected
#> 1 site01 site01-a 2025-06-02 2025-07-28 2025-06-07 08:27:44 Odocoileus hemionus        1
#> 2 site01 site01-a 2025-06-02 2025-07-28 2025-06-13 06:23:30 Odocoileus hemionus        1
#> 3 site01 site01-a 2025-06-02 2025-07-28 2025-06-13 06:26:42 Odocoileus hemionus        1
#> 4 site01 site01-a 2025-06-02 2025-07-28 2025-07-11 12:50:21 Odocoileus hemionus        1
```

[`pk_records_check()`](https://newgraphenvironment.github.io/peek/reference/pk_records_check.md)
returns the table or stops with every problem it found. Three things a
table can say, and the rest of the pipeline keeps apart:

- **Not surveyed.** There is no row. Three cameras here came in after
  five weeks.
- **Surveyed, nothing detected.** The row has no taxon: the camera was
  out and took no picture.
- **Surveyed, and cannot say.** `detected` is `NA`. One camera here
  failed for its last three weeks.

## How many times was it seen?

The cameras took 301 pictures of deer. A deer that stands in front of a
camera is photographed several times, so pictures are grouped into
events: a picture joins the event of the one before it unless a set time
has passed.

``` r

events <- pk_events_group(records, window = 30)
length(unique(na.omit(events$event)))
#> [1] 104
```

With a 30 minute window the 301 pictures are 104 events. With a 5 minute
window they are 239: the window is a choice, and a count of events means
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
#> [1] 3297
```

The survey holds 3,297 camera days. Days and weeks are counted in UTC,
the time zone the table’s times are in, so a picture and the effort
around it fall in the same week on any computer. In a table that carries
its cameras’ offset from UTC, as
[`pk_records_wi()`](https://newgraphenvironment.github.io/peek/reference/pk_records_wi.md)
writes it, they are counted on the cameras’ clock.

## What is a visit?

A model needs each site looked at more than once. For cameras a visit is
a stretch of days, and its length is yours to choose. Here it is a week:

``` r

history <- pk_history_build(records, taxon = "Odocoileus hemionus", visit = 7)
history[c(1, short[1], failed), ]
#>        2025-06-02 2025-06-09 2025-06-16 2025-06-23 2025-06-30 2025-07-07 2025-07-14
#> site01          1          1          0          0          0          1          1
#> site07          1          0          0          0          0         NA         NA
#> site12          0          0          0          0          0         NA         NA
#>        2025-07-21
#> site01          0
#> site07         NA
#> site12         NA
```

Site 7’s camera came in after five weeks and site 12’s failed after
five, so both end in `NA`: for different reasons, and with the same
meaning for a fit. The history built from the records is, cell for cell,
the one the survey was drawn from.

![Twenty rows, one per site, each a horizontal bar spanning eight weeks
with points where deer were
photographed.](peek_files/figure-html/picture-1.png)

The first 20 sites. A grey bar is a camera that was out, a pale bar one
that failed, a point a picture of deer, and a dashed line the start of a
week. A week with a point in it is a 1 in that site’s history, a week
with only a grey bar a 0, and a week with a pale bar or none an NA.

The history goes straight into a fit, which writes a share as a decimal,
60% as 0.6:

``` r

fit <- pk_fit_occupancy(history, nsim = 0)
fit$estimates
#>   parameter estimate     se lower upper
#> 1       psi    0.725 0.0651 0.581 0.833
#> 2         p    0.308 0.0282 0.255 0.365
```

Deer were photographed at 68% of sites. The fit puts them at 72%, and in
this simulated survey they held 78%. What the fit does, how close it
comes and where it fails is in [Occupancy from Repeat
Visits](https://newgraphenvironment.github.io/peek/articles/occupancy.md).

## What does the choice of visit change?

``` r

fortnight <- pk_history_build(records, taxon = "Odocoileus hemionus", visit = 14)
dim(fortnight)
#> [1] 60  4
pk_fit_occupancy(fortnight, nsim = 0)$estimates
#>   parameter estimate     se lower upper
#> 1       psi    0.726 0.0654 0.582 0.835
#> 2         p    0.522 0.0441 0.436 0.607
```

The same records cut into fortnights give four visits where there were
eight, and a detection probability of 52% where it was 31%: a fortnight
is more likely to detect deer than a week. Detection probability is
always per visit, so it is reported with the visit’s length.

Other surveys come with their visits made. An electrofishing visit’s
passes, or the PCR replicates run on one water sample, are the repeats:
`visit = "replicate"` puts them in the columns, with one row for each
site on each visit. A survey with both levels of repeats, several water
samples at a site and several PCR replicates of each, keeps them apart
with `replicate = TRUE`: sites by visits by replicates, which is what
[`pk_fit_multiscale()`](https://newgraphenvironment.github.io/peek/reference/pk_fit_multiscale.md)
takes.

## What does it not do?

- **It reads two sources so far.**
  [`pk_records_fdis()`](https://newgraphenvironment.github.io/peek/reference/pk_records_fdis.md)
  reads electrofishing passes from the files the knowledge package
  writes from the provincial electrofishing export, and
  [`pk_records_wi()`](https://newgraphenvironment.github.io/peek/reference/pk_records_wi.md)
  reads a camera-trap project’s Wildlife Insights download. eDNA results
  have no reader yet, and for them the table is the starting point.
- **It does not guess a zero.** A unit in the table was surveyed, and a
  taxon it does not name was not detected there. Where a survey could
  not have recorded a species (an assay not run, a catch too mixed to
  tell), the table needs a row for that species with `detected` `NA`,
  and whoever builds the table has to write it.
- **A visit of days counts any part of a period.** A camera set two days
  before a period ends has a first visit of two days, and it is a visit
  like the others. The days `pk_effort_tally(by = "day")` gives, added
  up over a period, show how much looking it holds.
- **Two history shapes.** Sites by visits, for occupancy (or the catch
  on each pass, with `count = TRUE`, for a removal fit), and sites by
  visits by replicates, for multi-scale occupancy. It does not build
  detection times.
