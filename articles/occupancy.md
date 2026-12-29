# Occupancy from Repeat Visits

A survey that finds no sign of a species at a site has not shown the
species is absent: it may have been there and been missed, which is
called **imperfect detection**. Monitoring that informs a conservation
or restoration decision needs both numbers: **occupancy**, where the
species is, and **detection**, how often a survey finds it where it is.
[`pk_fit_occupancy()`](https://newgraphenvironment.github.io/peek/reference/pk_fit_occupancy.md)
in the R package `peek` ([Irvine 2026](#ref-peek)) estimates both from
repeat visits to each site. It also returns **checks**: tests the
package runs on every fit. Each asks one yes-or-no question about
whether something looks wrong, such as whether the species was detected
at any site, and either fails or finds nothing wrong. Their statistical
name is **diagnostics**. Every survey in this article is simulated, so
where the species is and how often a visit finds it are known, and the
estimates can be held to them.

**Does it find what was there?** To find out, surveys where the truth is
known were simulated, 2,000 of each kind, and every one was fitted. The
answer depends on the survey:

- **On surveys of at least 60 sites, with the species at 30% to 70% of
  them and enough visits that a site holding it shows it at least 80% of
  the time, fitted with a model that matches how they were drawn, the
  estimates are right on average.** The farthest, occupancy in the
  survey called “Many visits, weak detection” in the figure below,
  averages 50.7% where the truth is 50.0%. The intervals, built to hold
  the truth in 95% of surveys, hold it in 94% to 97%.
- **On the other surveys tried, the estimate of occupancy, where there
  is one, is off, most often high.** They are a survey of 20 sites; a
  species at 10% of sites, looked for on 3 visits with detection of 30%;
  detection of 10% with 3 visits; and surveys fitted with a model that
  does not match how they were drawn: a species that moves between
  visits, detection that falls from pass to pass, and a covariate that
  splits the sites.
- **The checks flag only some of those.** They flag 28% of the fits with
  detection of 10% on 3 visits, 2% of the small survey’s and of the rare
  species’, 12% where the species moves between visits, under 1% where
  detection falls from pass to pass, and every fit where a covariate
  splits the sites. A fit can fail none of the checks run and still be
  off.

The figure below sets each kind of survey’s average estimate of
occupancy beside its truth.

![The estimate of occupancy beside the truth, for each kind of survey:
the open circle is the truth and the filled dot the average estimate
over 2,000 simulated surveys, and the line joins them. The longer the
line, the farther the estimates land from the truth on average. The
survey with a covariate that splits the sites has no row: occupancy
there is 0% or 100% at every site, so there is no estimate of it to set
against a truth. The three rows for surveys with covariates are, from
the top, occupancy at an elevation one standard deviation below the
mean, at the mean and one above it. The two for a species that moves
between visits are the same estimate held against two truths: from the
top, the share of sites holding it at any one visit and the share it
used at some point in the survey. Blue marks are surveys that meet the
conditions in the answer, fitted with a model that matches how they were
drawn. Red marks are the other surveys tried. "How close does it come?"
and "Where does it break?" describe each
kind.](occupancy_files/figure-html/fig-estimates-1.png)

The estimate of occupancy beside the truth, for each kind of survey: the
open circle is the truth and the filled dot the average estimate over
2,000 simulated surveys, and the line joins them. The longer the line,
the farther the estimates land from the truth on average. The survey
with a covariate that splits the sites has no row: occupancy there is 0%
or 100% at every site, so there is no estimate of it to set against a
truth. The three rows for surveys with covariates are, from the top,
occupancy at an elevation one standard deviation below the mean, at the
mean and one above it. The two for a species that moves between visits
are the same estimate held against two truths: from the top, the share
of sites holding it at any one visit and the share it used at some point
in the survey. Blue marks are surveys that meet the conditions in the
answer, fitted with a model that matches how they were drawn. Red marks
are the other surveys tried. “How close does it come?” and “Where does
it break?” describe each kind.

## What does it estimate?

Four words carry the rest of this article.

- **A site** is the unit the visits were repeated at: a camera station,
  a stream reach, a water sample, a group of baited cameras dropped near
  each other. Every estimate is a statement about that unit. Where the
  site is a water sample, occupancy is the share of samples holding the
  species’ DNA, not the share of streams.
- **A visit** is whatever was repeated at a site: a week of camera days,
  an electrofishing pass, a PCR replicate of a water sample, one baited
  camera drop in a group. The model does not know which.
- **Occupancy**, written `psi` in the code and tables, is the
  probability that a site holds the species. The share of sites with a
  detection, called **naive occupancy**, understates it, because some
  sites that hold the species show nothing.
- **Detection**, in full the detection probability and written `p`, is
  the probability that one visit finds the species at a site that holds
  it.

Repeat visits are what separate the two. A site with a detection on one
visit and none on the next shows the species being missed, and the model
uses how often that happens to estimate how many sites with no detection
at all still hold the species.

The model makes three assumptions:

- the species does not arrive at a site or leave it between visits,
  which is called **closure**;
- one visit’s result does not depend on another’s, which is called
  **independence**;
- nothing is detected where the species is absent: there are **no false
  positives**.

It is the single-season occupancy model ([MacKenzie et al.
2002](#ref-mackenzie_etal2002EstimatingSite)), single-season because the
survey is treated as one period with no arrivals or departures. It is
fitted by **maximum likelihood**, a search for the values under which
the data that were seen are most probable, with the R package
[`unmarked`](https://ecoverseR.github.io/unmarked/) ([Kellner et al.
2023](#ref-kellner_etal2023unmarkedpackage)).

## What does one survey look like?

The data are a table with a row for each site and a column for each
visit: 1 for a detection, 0 for none, and `NA` for a visit that was not
made. This one is simulated by
[`pk_sim_occupancy()`](https://newgraphenvironment.github.io/peek/reference/pk_sim_occupancy.md),
so the truth is known. Here it is 100 sites visited 5 times, where each
site has a 60% chance of holding the species (`psi`) and each visit a
30% chance of finding it there (`p`). The code writes a share as a
decimal, 60% as 0.6:

``` r

set.seed(1)
y <- pk_sim_occupancy(n_site = 100, n_visit = 5, psi = 0.6, p = 0.3)
head(y, 4)
#>      [,1] [,2] [,3] [,4] [,5]
#> [1,]    0    0    0    0    0
#> [2,]    0    0    0    0    0
#> [3,]    0    0    0    1    0
#> [4,]    0    0    0    0    0
```

A 60% chance for each site put the species at 57 of the 100 in this
draw. It was detected at 45. At the other 12 it was present and all 5
visits missed it, as the figure below shows.

![One simulated survey of 100 sites, each visited 5 times. The bars
count the sites by how many of their 5 visits found the species, from
none to all 5. At none, orange is the sites that held the species and
every visit missed: a real survey cannot tell them from the grey sites
without it.](occupancy_files/figure-html/fig-history-1.png)

One simulated survey of 100 sites, each visited 5 times. The bars count
the sites by how many of their 5 visits found the species, from none to
all 5. At none, orange is the sites that held the species and every
visit missed: a real survey cannot tell them from the grey sites without
it.

The fit takes the table of detections and nothing else:

``` r

fit <- pk_fit_occupancy(y)
fit$estimates
#>   parameter estimate     se lower upper
#> 1       psi    0.537 0.0654 0.409 0.660
#> 2         p    0.306 0.0370 0.238 0.383
```

Each row is an estimate, its standard error (how much the estimate would
move from one survey to the next) and the two ends of its 95% confidence
interval, which is built to hold the truth in 95% of surveys. With
covariates, described below, a row is the value at the mean of the
covariates. The estimate of occupancy, 54%, is well above the 45% of
sites with a detection, and its interval holds the 60% the survey was
drawn from. It is still below 60%: one survey’s estimate carries that
survey’s luck, which is what the next section measures. The interval for
detection holds the true 30%.

The checks come back with the fit, in `fit$diagnostics`. Each asks one
question:

| Check | What it asks | Result |
|:---|:---|:--:|
| `optimiser` | Did the search for the best-fitting values finish? | no problem |
| `hessian` | Do the data pin the estimates down, or would very different values fit as well? | no problem |
| `standard_errors` | Could an uncertainty be worked out for every estimate? | no problem |
| `boundary psi` | Is occupancy stuck at 0% or 100%? | no problem |
| `boundary p` | Is detection stuck at 0% or 100%? | no problem |
| `sites_with_detection` | Was the species detected at any site? | no problem |
| `sites_revisited` | Was any site visited more than once? | no problem |
| `visits_without_detection` | Did any visit find nothing? | no problem |
| `gof` | Do the data look like data this model could have produced? | no problem |

The nine checks returned with the example’s fit. {.table}

None of the nine fails here: each found nothing against its limit. That
does not show that an estimate is right: “Where does it break?” has
surveys that fail none of the checks run on them and still run high. The
last one, goodness of fit, simulates 199 surveys from the fit and fails
when the real data fit worse than nearly all of them, a method called a
**parametric bootstrap** ([MacKenzie and Bailey
2004](#ref-mackenzie_bailey2004Assessingfit)). A check that fails does
not stop the fit: the estimates come back with the failure beside them,
and printing the fit names the checks that failed. One failure changes
what comes back. An estimate stuck at 0% or 100%, called a **boundary
estimate**, is where the search for the best-fitting values stopped, not
a measurement, so the fit returns it with no standard error and no
interval. Boundary estimates are most likely with few sites, low
occupancy or detection and few visits ([Guillera-Arroita et al.
2010](#ref-guillera-arroita_etal2010Designoccupancy)).

Occupancy and detection can each depend on a covariate, such as
elevation or the number of days a camera worked in a week. The
covariates are given as formulas, and
[`predict()`](https://rdrr.io/r/stats/predict.html) returns the estimate
at values you choose. The survey here is 150 sites, each visited 8
times. Occupancy rises with elevation, which is measured in standard
deviations from the mean, so 0 is the average site and 1 is a site well
above it. Detection rises with the number of days the camera worked in
the week, 1 to 7:

``` r

fit2 <- pk_fit_occupancy(y2, psi = ~elev, p = ~ log(days), site = site, visit = list(days = days))
predict(fit2, data.frame(elev = c(-1, 0, 1)))
#>   elev estimate     se  lower upper
#> 1   -1    0.157 0.0479 0.0841 0.275
#> 2    0    0.403 0.0529 0.3045 0.509
#> 3    1    0.709 0.0688 0.5587 0.824
```

`site` is a table with one row per site, and `days` a table shaped like
the detections. A fit with covariates comes back with one more check for
occupancy and one for detection, `boundary_fitted`, which asks the
boundary question of every site and visit and not only of the estimate
at the mean of the covariates: is any fitted value stuck at 0% or 100%?

A survey is most often asked a plainer question: was the species at a
site where it was never detected? The fit answers it for every site.
`fit2$states$site` has one row per site, with the probability that the
site holds the species given what its visits showed, called
**conditional occupancy**:

``` r

head(fit2$states$site[!fit2$states$site$detected, ], 3)
#>   site detected estimate      se   lower  upper
#> 1    1    FALSE   0.0186 0.00819 0.00781 0.0437
#> 2    2    FALSE   0.0256 0.01033 0.01154 0.0559
#> 3    3    FALSE   0.0419 0.01515 0.02045 0.0839
```

A site with a detection has a probability of 100%. At the 92 sites with
none, eight empty visits leave every site less likely to hold the
species than its elevation alone suggests, and the figure shows by how
much: 24 of them still have more than a 10% chance.

![The 92 sites of the survey above where the species was never detected,
by elevation. The line is the fitted occupancy at that elevation, before
any visit. Each point is the probability that the site holds the species
after its eight empty visits, and the bar through it is its 95%
interval. Points differ at one elevation because the cameras at each
site worked a different number of
days.](occupancy_files/figure-html/fig-states-1.png)

The 92 sites of the survey above where the species was never detected,
by elevation. The line is the fitted occupancy at that elevation, before
any visit. Each point is the probability that the site holds the species
after its eight empty visits, and the bar through it is its 95%
interval. Points differ at one elevation because the cameras at each
site worked a different number of days.

## How close does it come?

One survey says little about a method. To see how close the estimates
come in general, each kind of survey below was simulated 2,000 times
from known values and fitted each time. Two numbers summarise the result
([Morris et al. 2019](#ref-morris_etal2019Usingsimulation)):

- **Bias** is how far the estimates land from the truth on average. Any
  one survey comes out a little high or a little low by chance. Over
  2,000 surveys the chance cancels, and what is left is the method
  leaning one way: if the truth is 40% and the estimates average 45%,
  the method leans high. The tables below put the truth and the average
  estimate side by side, so the bias is the distance between them.
- **Coverage** is the share of surveys whose 95% interval holds the
  truth. It should be near 95%. Well below that, the intervals claim
  more certainty than the data give; well above, they are wider than
  they need to be.

The conditions in the answer above were set before any result was seen:
at least 60 sites, a species at 30% to 70% of them, and enough visits
that a site holding the species has at least an 80% chance of showing
it. That chance is 100% less the chance that every visit misses: with a
detection of 30%, each visit misses 70% of the time, all five miss about
17% of the time (70% of 70% of 70% of 70% of 70%), and so 83% of the
sites holding the species show it. MacKenzie and Royle
([2005](#ref-mackenzie_royle2005Designingoccupancy)) call this chance
p\*, and the most efficient designs they found generally reach 85% to
95%.

The surveys in the table below meet those conditions, and each is held
to two bars. The average estimate must sit within 2 **percentage
points** of the truth, a difference measured on the 0–100% scale: where
the truth is 50% it must fall from 48% to 52%, and where it is 15%, from
13% to 17%. That is not 2% of the truth, which at 50% would be 49% to
51%. And coverage must be at least 90%.

| Survey | Quantity | Truth | Average estimate | Coverage |
|:---|:---|---:|---:|---:|
| Camera weeks: 100 sites, 8 visits | occupancy | 50.0% | 50.0% | 95% |
|  | detection | 30.0% | 30.0% | 94% |
| PCR replicates: 175 water samples, 3 replicates each | occupancy | 40.0% | 40.0% | 95% |
|  | detection | 70.0% | 69.9% | 95% |
| Baited camera drops: 138 groups of 4 to 6 drops | occupancy | 60.0% | 60.1% | 95% |
|  | detection | 40.0% | 39.9% | 94% |
| Many visits, weak detection: 60 sites, 12 visits | occupancy | 50.0% | 50.7% | 97% |
|  | detection | 15.0% | 14.9% | 95% |
| With covariates: 150 sites, 8 visits, 10% of visits not made | occupancy, low elevation | 26.9% | 26.7% | 96% |
|  | occupancy, mean elevation | 50.0% | 50.5% | 96% |
|  | occupancy, high elevation | 73.1% | 73.8% | 96% |
|  | detection, camera working 2 days | 20.0% | 19.9% | 94% |
|  | detection, camera working 7 days | 34.7% | 34.6% | 95% |

Surveys that meet the conditions, each simulated 2,000 times. Low and
high elevation are one standard deviation below and above the mean.
{.table}

Every row meets the bar, and none of the fits behind the table came back
with a failed check. Those fits run eight of the checks, and the survey
with covariates the two more that covariates bring; the goodness-of-fit
check is not run on them, and how often it rejects is measured apart,
below.

The same simulations also tested the answer to “was it here?”. For each
site with no detection, the fit gives the probability that the species
was there anyway, and three things should hold. The probability should
be close to what the true occupancy and detection give: at its farthest,
in the survey called “Many visits, weak detection”, it averages 14.1%
where the true values give 12.5%, within 2 percentage points as the
estimates above are. Its interval should hold that value about as often
as it claims: in each of these kinds of survey it does so at 93.6% or
more of a survey’s sites with no detection, on average. And the
probabilities should come true as often as they say, which is called
being **calibrated**: in the same survey, the sites given 14.1% on
average held the species 12.4% of the time.

## Where does it break?

Each row below is a survey that misses at least one of the conditions,
or one fitted with a model that does not match how it was drawn. The
last row is the one above it fitted correctly, for comparison.

| Survey | Truth | Average estimate | Coverage | Fits with a failed check |
|:---|---:|---:|---:|---:|
| Low detection, few visits: 100 sites, 3 visits, detection 10% | 50% | 62% | 64% | 28% |
| Small survey: 20 sites, 5 visits | 50% | 54% | 97% | 2% |
| Rare species: occupancy 10%, 175 sites, 3 visits, detection 30% | 10% | 13% | 96% | 2% |
| Species moves between visits: before each visit after the first, each site has a 30% chance of being drawn again as holding the species or not | 50% | 77% | 3% | 12% |
| Detection falling by pass (60%, 40%, 20%), fitted as if every pass had the same detection | 70% | 76% | 99% | 0% |
| The same surveys, fitted with a detection for each pass | 70% | 70% | 95% | 0% |

Surveys that miss a condition or are fitted with a model that does not
match them, and in the last row the same surveys fitted with one that
does, each simulated 2,000 times. Truth, average estimate and coverage
are for occupancy. A fit that returns no interval counts as not holding
the truth. Where the species moves between visits, the truth is the
share of sites holding it at any one visit. A failed check is any of the
checks these fits run, which is every one but goodness of fit. {.table}

- **Low detection, few visits.** In 28% of these surveys the fit answers
  that every site is occupied, and the `boundary` check flags it. Those
  fits return no interval, which is most of why coverage is 64%; among
  the fits with no failed check it is 88%. The fits with no failed check
  are off the other way: among them the estimates average 47% where the
  truth is 50%.

- **A small survey and a rare species.** Occupancy runs high: the
  estimates average 54% where the truth is 50% for the small survey, and
  13% where it is 10% for the rare species. Yet 98% or more of the fits
  fail none of the checks run. Their intervals are wide, which is why
  they still hold the truth.

- **A species that moves between visits.** This breaks closure, and the
  estimate is neither of the two things it might be read as. The
  estimates average 77%, where the share of sites holding the species at
  any one visit is 50% and the share it used at some point in the
  survey, which is called **use**, is 84% ([MacKenzie and Royle
  2005](#ref-mackenzie_royle2005Designingoccupancy); [Rota et al.
  2009](#ref-rota_etal2009Occupancyestimation)). 12% of these fits fail
  one of the checks run.

- **Detection falling by pass.** Fitted as if every pass had the same
  detection, occupancy runs high: 76% where the truth is 70%. Fitted
  with a detection for each pass (`p = ~pass`), it meets the bar. These
  surveys only have detection that differs from pass to pass. Passes
  that remove fish, called **removal sampling**, are a different case,
  not tested here: there each pass depends on the one before.

- **A covariate that splits the sites.** Here the species is at every
  site above the average elevation and at none below (80 sites, 4
  visits), and occupancy is fitted against elevation. This is called
  **complete separation**. No slope is steep enough, so the search runs
  until it is stopped and the occupancy it returns for a site is not a
  measurement. The estimate of occupancy at the mean elevation is
  flagged in 77% of these fits. The `boundary_fitted` check reads every
  site and flags 100%, and
  [`predict()`](https://rdrr.io/r/stats/predict.html) then returns a
  site’s occupancy on either side with no interval. The same happens to
  one level of a factor when the species was found at every site of that
  level: that level has no interval, and the others keep theirs.
  Detection is still estimated well. This survey is not in the table
  above, which is about occupancy, and here there is no single occupancy
  to hold against a truth.

- **A false answer that every site is occupied.** `unmarked` can stop
  its search early at an occupancy of 100% and report success.
  [`pk_fit_occupancy()`](https://newgraphenvironment.github.io/peek/reference/pk_fit_occupancy.md)
  fits a second time from a different starting point and keeps that fit
  when it fits the data better, which it did in 5% of the surveys with
  many visits and weak detection.

- **Goodness of fit finding nothing does not show the model is right.**
  The last of the checks, goodness of fit, asks whether the real data
  look like data the fitted model would produce. It works like a smoke
  alarm. When the model is badly wrong it nearly always fails. When the
  model is moderately wrong it often finds nothing. And when the model
  is right it still fails about 5% of surveys, which is how the check is
  set. So a failure is worth acting on, and a check that finds nothing
  says little.

  The check also assumes something about how the survey was run. Each
  simulated survey is given the same missed visits as the real one, as
  if they had been set before the survey began. A protocol that stops
  visiting a site once the species is found there does not work that
  way: which visits are missed depends on what was seen. The simulated
  surveys are then not ones that protocol could have produced. So where
  no site was visited after its first detection, though some had visits
  left, the check is not run, and the fit says why. The estimates are
  not affected.

  The table below has how often the check failed, with such a survey in
  its last row.

| The survey | Surveys the check failed |
|:---|---:|
| The model is right | 4% |
| Detection differs a lot among sites, and the model allows one detection for all of them | 100% |
| Detection differs moderately among sites | 55% |
| The species moves between visits | 13% |
| The model is right, and visits to a site stop at its first detection | not run |

How often the goodness-of-fit check failed, over 200 simulated surveys a
row. In the last row it was not run on any of them. Detection that
differs among sites in a way the model does not hold is called detection
heterogeneity. A lot is half the sites with a detection of 95% and half
5%; moderately is 60% and 10%. {.table}

## Data and software

- **Data.** Every survey in this article is simulated by
  [`pk_sim_occupancy()`](https://newgraphenvironment.github.io/peek/reference/pk_sim_occupancy.md).
  The simulation results were built on 2026-12-02 with `unmarked` 1.5.2.
- **Software.** The R packages `peek` ([Irvine 2026](#ref-peek)),
  `unmarked` ([Kellner et al.
  2023](#ref-kellner_etal2023unmarkedpackage)) and, for the figures,
  [`ggplot2`](https://ggplot2.tidyverse.org) ([Wickham
  2016](#ref-ggplot2)).

To cite `peek`:

    Irvine A (2026). _peek: Turn Detection Records into What Was There and
    How Often It Was Missed_. New Graph Environment Ltd.
    doi:10.5281/zenodo.24726219 <https://doi.org/10.5281/zenodo.24726219>.
    Version 0.10.0, <https://github.com/NewGraphEnvironment/peek>.

## References

Guillera-Arroita, Gurutzeta, Martin S. Ridout, and Byron J. T. Morgan.
2010. “Design of occupancy studies with imperfect detection.” *Methods
in Ecology and Evolution* 1 (2): 131–39.
<https://doi.org/10.1111/j.2041-210X.2010.00017.x>.

Irvine, Allan. 2026. *peek: Turn Detection Records into What Was There
and How Often It Was Missed*. New Graph Environment Ltd.
<https://github.com/NewGraphEnvironment/peek>.

Kellner, Kenneth F., Adam D. Smith, J. Andrew Royle, Marc Kéry, Jerrold
L. Belant, and Richard B. Chandler. 2023. “The unmarked R package:
Twelve years of advances in occurrence and abundance modelling in
ecology.” *Methods in Ecology and Evolution* 14 (6): 1408–15.
<https://doi.org/10.1111/2041-210X.14123>.

MacKenzie, Darryl I., and Larissa L. Bailey. 2004. “Assessing the fit of
site-occupancy models.” *Journal of Agricultural, Biological, and
Environmental Statistics* 9 (3): 300–318.
<https://doi.org/10.1198/108571104X3361>.

MacKenzie, Darryl I., James D. Nichols, Gideon B. Lachman, Sam Droege,
J. Andrew Royle, and Catherine A. Langtimm. 2002. “Estimating Site
Occupancy Rates When Detection Probabilities Are Less Than One.”
*Ecology* 83 (8): 2248–55.
<https://doi.org/10.1890/0012-9658(2002)083%5B2248:ESORWD%5D2.0.CO;2>.

MacKenzie, Darryl I., and J. Andrew Royle. 2005. “Designing occupancy
studies: general advice and allocating survey effort.” *Journal of
Applied Ecology* 42 (6): 1105–14.
<https://doi.org/10.1111/j.1365-2664.2005.01098.x>.

Morris, Tim P., Ian R. White, and Michael J. Crowther. 2019. “Using
simulation studies to evaluate statistical methods.” *Statistics in
Medicine* 38 (11): 2074–102. <https://doi.org/10.1002/sim.8086>.

Rota, Christopher T., Robert J. Fletcher Jr, Robert M. Dorazio, and
Matthew G. Betts. 2009. “Occupancy estimation and the closure
assumption.” *Journal of Applied Ecology* 46 (6): 1173–81.
<https://doi.org/10.1111/j.1365-2664.2009.01734.x>.

Wickham, Hadley. 2016. *ggplot2: Elegant Graphics for Data Analysis*.
Springer-Verlag New York. <https://ggplot2.tidyverse.org>.
