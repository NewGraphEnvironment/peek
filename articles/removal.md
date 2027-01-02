# Abundance from Removal Passes

Electrofishing a stream reach closed off by nets does not catch every
fish. A pass catches some, and the next pass, fishing the same water,
catches some of those that are left. The count of fish caught is
therefore less than the fish that were there, and how far less depends
on how easily they are caught. Monitoring that informs a conservation or
restoration decision needs both: **abundance**, how many fish a site
held, and the **capture probability**, how likely one pass is to catch a
fish that is still there. How fast the catch falls from pass to pass is
what tells them apart, and
[`pk_fit_removal()`](https://newgraphenvironment.github.io/peek/reference/pk_fit_removal.md)
in the R package `peek` ([Irvine 2026](#ref-peek)) estimates both from
it. It also returns **checks**: tests the package runs on every fit.
Each asks one yes-or-no question about whether something looks wrong,
such as whether the catch fell at all, and either fails or finds nothing
wrong. Their statistical name is **diagnostics**. Every survey in this
article is simulated, so the fish each site held and the capture
probability are known, and the estimates can be held to them.

**Does it find what was there?** To find out, surveys where the truth is
known were simulated, 2,000 of each kind, and every one was fitted. The
answer depends on the survey:

- **On the three kinds of survey the model was held to, the estimates
  are right on average.** Each meets a set of **conditions** on the
  survey, fixed before any result was seen: at least 30 sites; enough
  fish that 30 or more are expected to be caught at a site; 3 or 4
  passes; and one capture probability, from 40% to 70%, for every pass.
  Capture probability averages 40.1% at its farthest, where the truth is
  40.0%, and abundance comes within 0.14% of the truth on average. The
  intervals, built to hold the truth in 95% of surveys, hold it in 95%
  to 100%.
- **The other surveys tried show three ways it goes wrong.** With two
  passes, a capture probability of 20% and 10 fish a site, the catch
  does not fall at all in 13% of surveys, and the estimate of abundance
  then runs off without bound; in the rest it averages 145% of the
  truth. Where a pass catches fewer of the fish left than the pass
  before it did, abundance averages 87% of the truth. And where capture
  is 70% at half the sites and 30% at the other half, abundance averages
  72% of the truth at the sites where it is lower and 107% where it is
  higher.
- **The checks flag the first and the third, and seldom the second.**
  Every survey whose catch did not fall is flagged. Where capture
  differed among sites, the goodness-of-fit check that compares each
  site’s catch with the fit fails 100% of surveys, against 4% where the
  model holds. Where the capture probability fell from pass to pass, no
  check flags a survey but goodness of fit, and that seldom: the check
  on the catch summed over the sites fails 12% of them and the one site
  by site 7%, against 4% and 4% where the model holds. A fit can fail no
  check and still be off.

The figure below sets each estimate beside its truth, for the six kinds
of survey in the two tables of surveys that meet the conditions and
surveys that miss one.

![Each estimate beside its truth, for each kind of survey: the open
circle is the truth and the filled dot the average estimate over 2,000
simulated surveys, and the line joins them. The longer the line, the
farther the estimates land from the truth on average. The top panel is
the capture probability; the bottom is abundance, written as a percent
of the truth, so the truth is at 100%. The triangle is an average beyond
200%: in the survey with two passes, the fits whose catch did not fall
put abundance without bound. Where capture differs among sites,
abundance has a row for each half of the sites, named by that half's
capture probability. Blue marks are the kinds of survey that meet the
conditions in the answer. Red marks are the other surveys tried. "How
close does it come?" and "Where does it break?" describe each
kind.](removal_files/figure-html/fig-estimates-1.png)

Each estimate beside its truth, for each kind of survey: the open circle
is the truth and the filled dot the average estimate over 2,000
simulated surveys, and the line joins them. The longer the line, the
farther the estimates land from the truth on average. The top panel is
the capture probability; the bottom is abundance, written as a percent
of the truth, so the truth is at 100%. The triangle is an average beyond
200%: in the survey with two passes, the fits whose catch did not fall
put abundance without bound. Where capture differs among sites,
abundance has a row for each half of the sites, named by that half’s
capture probability. Blue marks are the kinds of survey that meet the
conditions in the answer. Red marks are the other surveys tried. “How
close does it come?” and “Where does it break?” describe each kind.

## What does it estimate?

Five words carry the rest of this article.

- **A site** is a stretch of stream closed off so that no fish come or
  go while it is fished.
- **A pass** is one sweep of the whole site with the electrofisher, the
  fish caught kept out of the water until the last pass is done.
- **The catch** is the number of fish caught on a pass.
- **Abundance**, written `N` in the code and tables, is the number of
  fish the site held when the first pass began. The total catch
  understates it.
- **Capture probability**, written `p`, is the probability that one pass
  catches a fish that is still in the site.

This article writes capture probability as a percent. The code and what
it prints write a decimal, so 60% is `0.6`.

If a pass catches half the fish that are there, a site of 40 gives up
about 20 on the first pass, 10 on the second and 5 on the third. A low
capture probability gives a catch that falls slowly, and a high one a
catch that falls fast. The model reads capture probability from how fast
the catch falls, and abundance from the catch and the chance a fish is
caught on one of the passes.

The model makes three assumptions:

- no fish arrives at the site or leaves it during the passes, which is
  called **closure**;
- every fish still in the site has the same chance of being caught on
  every pass, and that chance is the same at every site;
- one fish’s capture does not depend on another’s, which is called
  **independence**.

It is the multinomial removal model across sites ([Royle
2004](#ref-royle2004Generalizedestimators); [Dorazio et al.
2005](#ref-dorazio_etal2005ImprovingRemovalBased)), fitted by **maximum
likelihood**, a search for the values under which the data that were
seen are most probable. The likelihood is that of each site’s catches on
the passes given its total catch, which is the part of the model that
carries capture probability; abundance at a site is then its total catch
divided by the chance a fish is caught on one of the passes. One capture
probability is shared by every site, so a site whose own catch did not
fall is still read with the capture probability the other sites show. On
a single site it gives the same estimate as the method the `FSA` package
calls Seber’s. The classic single-site estimators are known here through
papers that restate them: Hedger et al.
([2013](#ref-hedger_etal2013Improvingabundance)) compare Zippin’s,
Seber’s, and Carle and Strub’s on electrofishing surveys and give the
floor on the catch in the conditions below, from Riley and Fausch; and
Dorazio et al. ([2005](#ref-dorazio_etal2005ImprovingRemovalBased))
start from Moran’s and Zippin’s model. The original papers were not
read.

## What does one survey look like?

The data are a table with a row for each site and a column for each
pass, holding the catch. This one is simulated by
[`pk_sim_removal()`](https://newgraphenvironment.github.io/peek/reference/pk_sim_removal.md),
so the truth is known. Here it is 30 sites and 3 passes, each site
holding a number of fish drawn around 40, and each pass catching half
the fish still there (`p = 0.5`). These are the first four sites:

``` r

set.seed(12)
y <- pk_sim_removal(n_site = 30, n_pass = 3, n_fish = rpois(30, 40), p = 0.5)
head(y, 4)
#>      [,1] [,2] [,3]
#> [1,]   14   10    2
#> [2,]   17   10    1
#> [3,]   22    7    4
#> [4,]   14    8    2
```

The 1157 fish of the 30 sites gave up 572 on the first pass, 316 on the
second and 132 on the third. The other 137 were never caught, and the
figure below sets them beside the passes.

![The catch on each pass of one simulated survey of 30 sites, summed
over the sites, and, in orange, the fish the simulation knows were there
and no pass caught. A real survey sees only the blue
bars.](removal_files/figure-html/fig-survey-1.png)

The catch on each pass of one simulated survey of 30 sites, summed over
the sites, and, in orange, the fish the simulation knows were there and
no pass caught. A real survey sees only the blue bars.

The fit takes the table of catches and nothing else:

``` r

fit <- pk_fit_removal(y)
head(fit$estimates, 4)
#>   parameter site estimate     se  lower  upper
#> 1         p <NA>    0.503 0.0214  0.461  0.544
#> 2         N    1   29.648 2.1090 27.000 37.000
#> 3         N    2   31.928 2.1941 29.000 39.000
#> 4         N    3   37.630 2.3967 34.000 46.000
```

The first row is capture probability, and each row after it is one
site’s abundance: the estimate, its standard error (how much the
estimate would move from one survey to the next) and the two ends of its
95% confidence interval, which is built to hold the truth in 95% of
surveys. Here 29 of the 30 sites’ intervals hold the number of fish the
site held. An interval for abundance never starts below the catch, since
those fish were seen, and it is given in whole fish. It takes the log of
the fish not caught as normal ([Chao 1987,
787](#ref-chao1987EstimatingPopulation)), so it reaches further above
the estimate than below it. A site where nothing was caught has an
abundance of 0 and no interval.

![Abundance at each of the 30 sites of the survey above, the sites in
order of the fish they held. The line is the truth; each point is the
estimate and the bar through it its 95% interval. The grey crosses are
the fish caught.](removal_files/figure-html/fig-fit-1.png)

Abundance at each of the 30 sites of the survey above, the sites in
order of the fish they held. The line is the truth; each point is the
estimate and the bar through it its 95% interval. The grey crosses are
the fish caught.

The checks come back with the fit, in `fit$diagnostics`. Each asks one
question:

| Check | What it asks | Result | Why not run |
|:---|:---|:--:|:---|
| `optimiser` | Did the search for the best-fitting values finish? | not run | stats::optimize() returns no convergence code |
| `hessian` | Do the data pin capture probability down, or would very different values fit as well? | no problem |  |
| `standard_errors` | Could an uncertainty be worked out for capture probability? | no problem |  |
| `boundary p` | Is capture probability stuck at 0% or 100%? | no problem |  |
| `sites_with_catch` | Was any fish caught at any site? | no problem |  |
| `catch_declines` | Did the catch fall from pass to pass, over all the sites? | no problem |  |
| `gof` | Does the catch on each pass, summed over the sites, look like one this model could have produced? | no problem |  |
| `gof_sites` | Does each site’s catch on each pass look like one this model could have produced? | no problem |  |

The eight checks returned with the example’s fit. {.table}

Here `optimiser` is not run, since the search for capture probability,
[`stats::optimize()`](https://rdrr.io/r/stats/optimize.html), returns no
convergence code for it to read, and the other seven find nothing
against their limits. That does not show that an estimate is right:
“Where does it break?” has surveys that fail no check and still run low.

`catch_declines` reads the pass on which a fish was caught, averaged
over every fish caught. Where that average is not below the middle pass,
the catch did not fall, and the likelihood is highest at a capture
probability of 0: abundance then has no estimate, only the place the
search stopped. The fit comes back flagged, with no interval for any
estimate. The note beside the check counts the sites whose own catch did
not fall, and those that caught nothing.

The last two checks, **goodness of fit**, ask whether the real data look
like data the fitted model would produce. Both simulate 199 surveys from
the fit and fail when the real data fit worse than nearly all of them, a
method called a **parametric bootstrap**. `gof` compares the catch on
each pass, summed over the sites, with what the fit expects; `gof_sites`
makes the same comparison site by site. Neither is run where the catch
did not fall, at any number of passes, since the fit then has no
abundance to simulate from. With two passes where the catch fell, `gof`
is not run, since the model then matches the summed catch exactly, and
`gof_sites` is. Each row says why it was not run.

## How close does it come?

One survey says little about a method. To see how close the estimates
come in general, each kind of survey in the next two tables was
simulated 2,000 times from known values and fitted each time. Two
numbers summarise the result ([Morris et al.
2019](#ref-morris_etal2019Usingsimulation)):

- **Bias** is how far the estimates land from the truth on average. Any
  one survey comes out a little high or a little low by chance. Over
  2,000 surveys the chance cancels, and what is left is the method
  leaning one way. The tables below put the truth and the average
  estimate side by side, so the bias is the distance between them.
- **Coverage** is the share of surveys whose 95% interval holds the
  truth. It should be near 95%. Well below that, the intervals claim
  more certainty than the data give; well above, they are wider than
  they need to be. For abundance it is the share of sites, over every
  survey.

The conditions in the answer above are a rule about the survey, set
before any result was seen:

- at least 30 sites;
- 3 or 4 passes, each with the same capture probability, from 40% to
  70%;
- enough fish that 30 or more are expected to be caught at a site, on
  average over the sites.

The floor on the catch is the one Hedger et al.
([2013](#ref-hedger_etal2013Improvingabundance)) give for a removal
estimate from several passes: at least 30 fish caught. The expected
catch is the fish at the site times the chance one of them is caught,
which is 100% less the chance every pass misses it. With 40 fish and a
capture probability of 40%, three passes all miss a fish 60% of 60% of
60% of the time, so 78.4% of the fish are caught, about 31.4. No paper
read sets a number of sites; 30 is this package’s.

The surveys in the table below meet those conditions, and each is held
to two bars. The average estimate of capture probability must sit within
2 **percentage points** of the truth, a difference measured on the
0–100% scale: where the truth is 40% it must fall from 38% to 42%. That
is not 2% of the truth, which at 40% would be 39.2% to 40.8%. The
average estimate of abundance must sit within 5% of the truth: where the
truth is 40 fish, from 38 to 42. And coverage must be at least 90%.

| Survey | Quantity | Truth | Average estimate | Coverage |
|:---|:---|---:|---:|---:|
| At the floor of the conditions: 30 sites, 3 passes, 40 fish a site, capture 40% | Capture probability | 40.0% | 40.1% | 95% |
|  | Abundance | 40.0 fish | 40.1 fish | 97% |
| Four passes, high capture: 30 sites, 4 passes, 50 fish a site, capture 70% | Capture probability | 70.0% | 70.0% | 95% |
|  | Abundance | 50.0 fish | 50.0 fish | 100% |
| Abundance that differs by site: 40 sites, 3 passes, about 40 fish a site, capture 55% | Capture probability | 55.0% | 55.0% | 96% |
|  | Abundance | 40.0 fish | 40.0 fish | 97% |

Surveys that meet the conditions, each simulated 2,000 times.
Abundance’s truth is the average over the sites; where it differs by
site, each site is held to its own. {.table}

Every row meets both bars, and none of the fits behind the table came
back with a failed check. Where capture is high, few fish are left after
the passes, and the interval for abundance, given in whole fish, holds
the truth in 99.99% of sites: it is wider than it needs to be, since its
ends are rounded out to whole fish.

## Where does it break?

Each row below is a survey that misses at least one of the conditions.
For abundance in the survey with two passes, the table gives the average
over the fits with no failed check, since the flagged fits put it
without bound.

| Survey | Quantity | Truth | Average estimate | Coverage | Fits with a failed check |
|:---|:---|---:|---:|---:|---:|
| Two passes, low capture, few fish: 30 sites, 2 passes, 10 fish a site, capture 20% | Capture probability | 20.0% | 19.9% | 80% | 13% |
|  | Abundance | 10.0 fish | 14.5 fish, among the fits with no failed check | 84% |  |
| Capture that falls by pass: 30 sites, 3 passes, 40 fish a site, capture 60%, 45%, 30% on the passes in turn | Capture probability | 45.0% (their average) | 68.0% | 0% | 0% |
|  | Abundance | 40.0 fish | 35.0 fish | 59% |  |
| Capture that differs among sites: 30 sites, 3 passes, 40 fish a site, capture 70% and 30% at half the sites each | Capture probability | 50.0% (their average) | 55.2% | 28% | 0% |
|  | Abundance where capture is 70% | 40.0 fish | 42.8 fish | 66% |  |
|  | Abundance where capture is 30% | 40.0 fish | 28.9 fish | 12% |  |

Surveys that miss a condition, each simulated 2,000 times. A fit that
returns no interval counts as not holding the truth. A failed check is
any of the checks these fits run, which is every one but goodness of
fit. {.table style="width:100%;"}

- **Two passes, low capture, few fish.** Over two passes, a site of 10
  fish caught at 20% a pass gives up about 3.6 fish, and in 13% of
  surveys as many were caught on the second pass as on the first, summed
  over the sites. Each of those fits is flagged by `catch_declines` and
  by the `boundary` check, which finds capture probability below 1%, and
  comes back with no interval. The fits that fail no check still run
  high: abundance averages 14.5 fish where the truth is 10.
- **Capture that falls by pass.** In streams where marked fish were
  counted, each pass caught a smaller share of the fish left than the
  pass before it, on average 1.71 times smaller, and removal estimates
  there ran low ([Peterson et al. 2004,
  462](#ref-peterson_etal2004EvaluationMultipass)). The catch then falls
  faster than one capture probability explains, the fit reads capture
  probability as 68%, above even the first pass’s 60%, and abundance
  averages 87% of the truth. No check but goodness of fit flags it, and
  that seldom (below).
- **Capture that differs among sites.** Where one pass catches 70% of
  the fish at half the sites and 30% at the other half, the fit still
  has one capture probability for every site. It reads it as 55%, near
  the average of the two, which no site has. Abundance then averages
  28.9 fish where the truth is 40 at the sites where capture is lower,
  72% of the truth, with intervals that hold the truth at 12% of them;
  and 42.8 fish, 107% of the truth, where it is higher. Goodness of fit
  site by site flags nearly every such survey (below).

### What does the goodness-of-fit check see?

The last two checks ask whether the real data look like data the fitted
model would produce. A check that finds nothing does not show the model
is right. When the model is right, each fails about 5% of surveys, which
is how it is set. The check on the catch summed over the sites seldom
sees a capture probability that falls by pass, or one that differs among
sites: summed over the sites, those catches still fall much as one
capture probability’s would. The check site by site sees capture that
differs among sites, at three passes and at two, where the summed check
cannot run; it sees a capture probability that falls by pass less often
than the summed check does.

| The survey | `gof`, summed over the sites | `gof_sites`, site by site |
|:---|---:|---:|
| The model is right | 4% | 4% |
| Capture probability falls by pass, and the model allows one value for every pass | 12% | 7% |
| Capture probability differs among sites, and the model allows one value for every site | 18% | 100% |
| The model is right, two passes | not run | 2% |
| Capture probability differs among sites, two passes | not run | 88% |

How often each goodness-of-fit check failed, over 200 simulated surveys
a row, each of 30 sites, 3 passes but where the row says two, and 40
fish a site. Where capture falls, the passes catch 60%, 45%, 30% in
turn; where it differs among sites, 70% at half the sites and 30% at the
other half. With two passes the check summed over the sites is not run,
since the fit matches the summed catch exactly. {.table}

### What was not tried?

Two things. No survey here has fish that move into or out of the site
between passes, or passes that stop once a pass catches nothing.

## Data and software

- **Data.** Every survey in this article is simulated by
  [`pk_sim_removal()`](https://newgraphenvironment.github.io/peek/reference/pk_sim_removal.md).
  The simulation results were built on 2026-12-02.
- **Software.** The R package `peek` ([Irvine 2026](#ref-peek)) and, for
  the figures, [`ggplot2`](https://ggplot2.tidyverse.org) ([Wickham
  2016](#ref-ggplot2)). The fit is checked in the package’s tests
  against `FSA` ([Ogle et al. 2026](#ref-FSA)), whose estimator for one
  site is the same, and against `multinomPois()` in `unmarked` ([Kellner
  et al. 2023](#ref-kellner_etal2023unmarkedpackage)), whose capture
  probability is the same across sites.

To cite `peek`:

    Irvine A (2027). _peek: Turn Detection Records into What Was There and
    How Often It Was Missed_. New Graph Environment Ltd.
    doi:10.5281/zenodo.24726219 <https://doi.org/10.5281/zenodo.24726219>.
    Version 0.12.1, <https://github.com/NewGraphEnvironment/peek>.

## References

Chao, Anne. 1987. “Estimating the Population Size for Capture-Recapture
Data with Unequal Catchability.” *Biometrics* 43 (4): 783–91.
<https://doi.org/10.2307/2531532>.

Dorazio, Robert M., Howard L. Jelks, and Frank Jordan. 2005. “Improving
Removal‐Based Estimates of Abundance by Sampling a Population of
Spatially Distinct Subpopulations.” *Biometrics* 61 (4): 1093–101.
<https://doi.org/10.1111/j.1541-0420.2005.00360.x>.

Hedger, Richard D., Elvira de Eyto, Mary Dillane, et al. 2013.
“Improving abundance estimates from electrofishing removal sampling.”
*Fisheries Research* 137: 104–15.
<https://doi.org/10.1016/j.fishres.2012.09.015>.

Irvine, Allan. 2026. *peek: Turn Detection Records into What Was There
and How Often It Was Missed*. New Graph Environment Ltd.
<https://github.com/NewGraphEnvironment/peek>.

Kellner, Kenneth F., Adam D. Smith, J. Andrew Royle, Marc Kéry, Jerrold
L. Belant, and Richard B. Chandler. 2023. “The unmarked R package:
Twelve years of advances in occurrence and abundance modelling in
ecology.” *Methods in Ecology and Evolution* 14 (6): 1408–15.
<https://doi.org/10.1111/2041-210X.14123>.

Morris, Tim P., Ian R. White, and Michael J. Crowther. 2019. “Using
simulation studies to evaluate statistical methods.” *Statistics in
Medicine* 38 (11): 2074–102. <https://doi.org/10.1002/sim.8086>.

Ogle, Derek H., Jason C. Doll, A. Powell Wheeler, and Alexis Dinno.
2026. *FSA: Simple Fisheries Stock Assessment Methods*.
<https://doi.org/10.32614/CRAN.package.FSA>.

Peterson, James T., Russell F. Thurow, and John W. Guzevich. 2004. “An
Evaluation of Multipass Electrofishing for Estimating the Abundance of
Stream-Dwelling Salmonids.” *Transactions of the American Fisheries
Society* 133 (2): 462–75. <https://doi.org/10.1577/03-044>.

Royle, J. A. 2004. “Generalized estimators of avian abundance from count
survey data.” *Animal Biodiversity and Conservation* 27 (1): 375–86.
<https://doi.org/10.32800/abc.2004.27.0375>.

Wickham, Hadley. 2016. *ggplot2: Elegant Graphics for Data Analysis*.
Springer-Verlag New York. <https://ggplot2.tidyverse.org>.
