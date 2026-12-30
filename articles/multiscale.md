# Occupancy from Samples and Replicates

A water sample tested for a species’ DNA can miss the species twice. The
sample may not have caught any of its DNA, though the species is at the
site. And where the DNA is in the sample, a PCR run on it may not show
it. So a site with no positive result has not been shown to be empty,
and monitoring that informs a conservation or restoration decision needs
three numbers: **occupancy**, where the species is; how often a sample
from a site that holds it carries its **DNA**; and how often one PCR
**replicate** shows DNA that is there.
[`pk_fit_multiscale()`](https://newgraphenvironment.github.io/peek/reference/pk_fit_multiscale.md)
in the R package `peek` ([Irvine 2026](#ref-peek)) estimates all three
from a survey with several samples at each site and several replicates
of each sample. It also returns **checks**: tests the package runs on
every fit. Each asks one yes-or-no question about whether something
looks wrong, such as whether any site was sampled more than once, and
passes or fails. Their statistical name is **diagnostics**.

**Does it find what was there?** To find out, surveys where the truth is
known were simulated, 2,000 or 10,000 of each kind, and every one was
fitted. The answer depends on the survey:

- **On the four kinds of survey the model was held to, the estimates are
  right on average.** Each meets a set of **conditions** on the survey,
  all but four of them fixed before any result was seen: at least 35
  sites, at least half of them with three or more samples; a species at
  30% to 70% of sites, with its DNA in 10% to 90% of the samples taken
  where it is; enough replicates that a sample carrying the DNA shows it
  at least 80% of the time; and enough samples that a site holding the
  species gives a positive at least 93% of the time where the species is
  at up to 50% of sites, 96% up to 60% and 98% up to 70%. The farthest,
  DNA in a sample in the survey called “Replicates stopped at a first
  positive” in the figure below, averages 60.4% where the truth is
  60.0%. The intervals, built to hold the truth in 95% of surveys, hold
  it in 94% to 96%.
- **Four conditions were set by measurement.** The four kinds passed two
  tests, called the **bars** here: the average estimate close enough to
  the truth, and the interval holding the truth often enough. “How close
  does it come?” gives both as numbers. The conditions first asked that
  a site holding the species give a positive 80% of the time, with two
  samples at half the sites, and allowed a species at up to 70% of
  sites. Surveys simulated at that floor missed the bars; a floor raised
  to 96% still allowed two samples a site that missed; and occupancy
  away from 50% had not been measured. So each was set by a rule written
  before its surveys were run, but for one choice made on the results,
  which number of samples the floor is read on: the floor is now 93%,
  with three samples at half the sites or more; at that floor occupancy
  stops at 50%, since some surveys at 60% missed; and above it a site
  must give a positive more often: 96% of the time at 60% and 98% of the
  time at 70% occupancy. In the measurement those rules read, all 49
  kinds of survey inside the conditions meet the bars, the closest with
  room. “How many samples does a site need?” has those.
- **The other surveys tried show three ways it goes wrong.** With too
  few samples at a site: with one, occupancy and DNA in a sample cannot
  be told apart, and with two where few samples carry the DNA the
  estimates of occupancy average 62% where the truth is 50%. With DNA in
  nearly every sample, that share comes back stuck at the edge of its
  range in 32% of surveys, with no interval. And with few replicates
  that seldom show the DNA, occupancy averages 54% where the truth is
  50%. A fourth survey misses the condition on site detection and still
  meets the bars, narrowly: twelve samples a site, with DNA in 15% of
  them.
- **The checks flag only some of those.** They flag every survey with
  one sample a site and every fit with a share stuck at the edge, 27% of
  the surveys with two samples where few carry the DNA, and 22% of those
  with few replicates. A fit can pass every check run and still be off.

The figure below sets each estimate beside its truth, for the eight
kinds of survey in the two tables of surveys that meet the conditions
and surveys that miss one.

![Each estimate beside its truth, for each kind of survey: the open
circle is the truth and the filled dot the average estimate over 2,000
simulated surveys, and the line joins them. The longer the line, the
farther the estimates land from the truth on average. Each panel is one
of the three numbers. The three rows for DNA in a sample in the survey
with a covariate are, from the top, its value one standard deviation
below the mean of the covariate, at the mean and one above it. Blue
marks are the kinds of survey that meet the conditions in the answer.
Red marks are the other surveys tried. "How close does it come?" and
"Where does it break?" describe each
kind.](multiscale_files/figure-html/fig-estimates-1.png)

Each estimate beside its truth, for each kind of survey: the open circle
is the truth and the filled dot the average estimate over 2,000
simulated surveys, and the line joins them. The longer the line, the
farther the estimates land from the truth on average. Each panel is one
of the three numbers. The three rows for DNA in a sample in the survey
with a covariate are, from the top, its value one standard deviation
below the mean of the covariate, at the mean and one above it. Blue
marks are the kinds of survey that meet the conditions in the answer.
Red marks are the other surveys tried. “How close does it come?” and
“Where does it break?” describe each kind.

## What does it estimate?

Six words carry the rest of this article.

- **A site** is the place whose state is asked about: a pond, a stream
  reach, an estuary.
- **A sample** is whatever was repeated at a site: most often a water
  sample.
- **A replicate** is whatever was repeated on a sample: most often one
  PCR run on it.
- **Occupancy**, written `psi` in the code and tables, is the
  probability that a site holds the species. The share of sites with a
  positive result understates it.
- **DNA in a sample**, written `theta`, is the probability that a sample
  taken at a site that holds the species carries its DNA.
- **Detection in a replicate**, written `p`, is the probability that one
  replicate is positive when its sample carries the DNA.

This article writes each of the three as a percent. The code and what it
prints write a decimal, so 60% is `0.6`.

The two levels of repeats are what separate the three. A site with a
positive sample and an empty one shows a sample missing the species, and
a sample with a positive replicate and an empty one shows a replicate
missing the DNA. The model uses how often each happens to estimate how
many sites with nothing positive still hold the species.

The model makes three assumptions:

- the species does not arrive at a site or leave it between samples,
  which is called **closure**;
- one site’s state does not depend on another’s, one sample’s result
  does not depend on another’s at the same site, nor one replicate’s on
  another’s in the same sample, which is called **independence**. Two
  sites a short way apart on the same water, such as either side of a
  road crossing, share its DNA and are not independent;
- nothing is positive where the DNA is absent: there are **no false
  positives**. A positive from contamination is outside the model.

It is the multi-scale occupancy model ([Nichols et al.
2008](#ref-nichols_etal2008Multiscaleoccupancy)), which Schmidt et al.
([2013](#ref-schmidt_etal2013Siteoccupancy)) applied to environmental
DNA. It is fitted by **maximum likelihood**, a search for the values
under which the data that were seen are most probable.

## What does one survey look like?

The data are an array with a row for each site, a column for each sample
and a layer for each replicate: 1 for a positive, 0 for none, and `NA`
for a replicate that was not run.
[`pk_sim_multiscale()`](https://newgraphenvironment.github.io/peek/reference/pk_sim_multiscale.md)
draws one for a survey where the truth is known. Here it is 80 sites, 3
samples at each and 3 replicates of each sample. Each site has a 50%
chance of holding the species (`psi = 0.5`), each sample there a 50%
chance of carrying its DNA (`theta = 0.5`), and each replicate a 60%
chance of showing DNA that is in its sample (`p = 0.6`). The table is
the number of positive replicates in each sample at the first four
sites:

``` r

set.seed(5)
y <- pk_sim_multiscale(n_site = 80, n_sample = 3, n_replicate = 3, psi = 0.5, theta = 0.5, p = 0.6)
head(apply(y, c(1, 2), sum), 4)
#>      [,1] [,2] [,3]
#> [1,]    0    0    0
#> [2,]    0    0    0
#> [3,]    0    0    2
#> [4,]    0    0    0
```

A 50% chance for each site put the species at 41 of the 80 in this draw.
A replicate was positive at 31 of them. At the other 10 the species was
present and nothing showed. Both ways of missing are in the figure
below: at the sites that held the species, 65 samples carried no DNA,
and 10 carried it and came back empty from all three replicates.

![One simulated survey of 80 sites, 3 samples at each and 3 replicates
of each sample. The top bars count the sites by how many of their 3
samples had a positive replicate, and the bottom bars count the samples
by how many of their 3 replicates were positive, each from none to all
3. At none, orange is what was missed: in the top panel the sites that
held the species and showed nothing, and in the bottom the samples that
carried the DNA and showed nothing in 3 replicates. Mid-blue is the
samples that carried no DNA though their site held the species. A real
survey cannot tell either from the grey, where the species was
absent.](multiscale_files/figure-html/fig-survey-1.png)

One simulated survey of 80 sites, 3 samples at each and 3 replicates of
each sample. The top bars count the sites by how many of their 3 samples
had a positive replicate, and the bottom bars count the samples by how
many of their 3 replicates were positive, each from none to all 3. At
none, orange is what was missed: in the top panel the sites that held
the species and showed nothing, and in the bottom the samples that
carried the DNA and showed nothing in 3 replicates. Mid-blue is the
samples that carried no DNA though their site held the species. A real
survey cannot tell either from the grey, where the species was absent.

The fit takes the array of results and nothing else:

``` r

fit <- pk_fit_multiscale(y)
fit$estimates
#>   parameter estimate     se lower upper
#> 1       psi    0.487 0.0808 0.335 0.642
#> 2     theta    0.446 0.0740 0.309 0.592
#> 3         p    0.568 0.0489 0.471 0.661
```

Each row is an estimate, its standard error (how much the estimate would
move from one survey to the next) and the two ends of its 95% confidence
interval, which is built to hold the truth in 95% of surveys. With
covariates, described below, a row is the value at the mean of the
covariates. Each interval here holds the value the survey was drawn
from. The estimate of occupancy, 0.49 or 49%, is well above the 39% of
sites with a positive. It is still below the true 50%: one survey’s
estimate carries that survey’s luck, which is what the next section
measures.

The checks come back with the fit, in `fit$diagnostics`. Each asks one
question:

| Check | What it asks | Passed |
|:---|:---|:--:|
| `optimiser` | Did the search for the best-fitting values finish? | yes |
| `hessian` | Do the data pin the estimates down, or would very different values fit as well? | yes |
| `standard_errors` | Could an uncertainty be worked out for every estimate? | yes |
| `boundary psi` | Is occupancy stuck at 0% or 100%? | yes |
| `boundary theta` | Is DNA in a sample stuck at 0% or 100%? | yes |
| `boundary p` | Is detection in a replicate stuck at 0% or 100%? | yes |
| `sites_with_detection` | Was any replicate positive at any site? | yes |
| `sites_resampled` | Was any site sampled more than once? | yes |
| `samples_replicated` | Was any sample run more than once? | yes |
| `replicates_without_detection` | Did any replicate show nothing? | yes |
| `gof` | Do the data look like data this model could have produced? | yes |

The eleven checks returned with the example’s fit. {.table}

All eleven pass here. A pass means the check found nothing against its
limit. It does not show that an estimate is right: “Where does it
break?” has surveys that pass the checks and still run high.

The last check, goodness of fit, counts the samples with no positive
replicate, with one, with two and so on, and compares the counts with
what the fit expects. It simulates 199 surveys from the fit and fails
when the real data fit worse than nearly all of them, a method called a
**parametric bootstrap** ([MacKenzie and Bailey
2004](#ref-mackenzie_bailey2004Assessingfit)).

A check that fails does not stop the fit: the estimates come back with
the failure beside them, and printing the fit names the checks that
failed. One failure changes what comes back. An estimate stuck at 0% or
100%, called a **boundary estimate**, is where the search for the
best-fitting values stopped, not a measurement, so the fit returns it
with no standard error and no interval.

Each of the three numbers can depend on a covariate. Occupancy takes
covariates of the site; DNA in a sample takes those and covariates of
the sample; detection in a replicate takes those and covariates of the
replicate. They are given as formulas, and
[`predict()`](https://rdrr.io/r/stats/predict.html) returns the estimate
at values you choose. The survey here is 150 sites with 4 samples each,
every sample run twice, where a sample is more likely to carry the DNA
the more water was filtered, 0.5 to 2 litres:

``` r

fit2 <- pk_fit_multiscale(y2, theta = ~litres, sample = list(litres = litres))
predict(fit2, data.frame(litres = c(0.5, 1, 2)), parameter = "theta")
#>   litres estimate     se lower upper
#> 1    0.5    0.264 0.0579 0.167 0.391
#> 2    1.0    0.505 0.0590 0.391 0.618
#> 3    2.0    0.892 0.0600 0.709 0.965
```

`litres` is a table with a row for each site and a column for each
sample. A site covariate is a table with one row per site, and a
replicate covariate an array shaped like the results. A fit with a
covariate comes back with one more check for the number that has it,
`boundary_fitted`, which asks the boundary question of every sample and
not only of the estimate at the mean of the covariate: is any fitted
value stuck at 0% or 100%?

Two ways of testing one sample are two replicates with a covariate that
says which is which. Here each sample is tested once by each of two
assays, one that shows the DNA 80% of the time and one 40%:

``` r

set.seed(2029)
assay <- array(rep(c("first", "second"), each = 150 * 4), c(150, 4, 2))
y3 <- pk_sim_multiscale(150, 4, 2, psi = 0.5, theta = 0.6, p = c(0.8, 0.4))
fit3 <- pk_fit_multiscale(y3, p = ~assay, replicate = list(assay = assay))
predict(fit3, data.frame(assay = c("first", "second")), parameter = "p")
#>    assay estimate     se lower upper
#> 1  first    0.776 0.0421 0.682 0.847
#> 2 second    0.472 0.0393 0.396 0.549
```

A survey is most often asked two plainer questions. Was the species at a
site where nothing was positive? And was its DNA in a sample that showed
none? The fit answers both. `fit2$states$site` has one row per site,
with the probability that the site holds the species given what its
samples showed, and `fit2$states$sample` one row per sample, with the
probability that it carried the DNA given what its replicates showed:

``` r

head(fit2$states$site[!fit2$states$site$detected, ], 3)
#>   site detected estimate     se  lower upper
#> 2    2    FALSE   0.0976 0.0315 0.0510 0.179
#> 3    3    FALSE   0.0692 0.0230 0.0356 0.130
#> 6    6    FALSE   0.0788 0.0271 0.0395 0.151
head(fit2$states$sample[!fit2$states$sample$detected, ], 3)
#>   site sample detected estimate      se  lower  upper
#> 3    1      3    FALSE   0.6276 0.15962 0.3065 0.8653
#> 5    2      1    FALSE   0.0317 0.01006 0.0170 0.0586
#> 6    2      2    FALSE   0.0169 0.00577 0.0086 0.0328
```

A site or a sample with a positive has a probability of 1. An empty
sample is less likely to have carried the DNA than the water filtered
alone suggests, and how much less depends on its site, as the figure
shows. At a site with a positive in another sample, the species is known
to be there, and the 158 empty samples at such sites keep a real chance
of having carried its DNA, more where more water was filtered. At a site
with no positive at all, the species is probably absent, and the 296
samples there have little.

![The 454 samples of the survey above with no positive replicate, by the
water filtered. The line is the fitted chance that a sample carries the
DNA at a site that holds the species, before any replicate is run. Each
point is the probability that the sample carried the DNA after its two
empty replicates, and the bar through it is its 95% interval. Points are
spread a little sideways so that samples filtered from the same volume
can be told apart.](multiscale_files/figure-html/fig-states-1.png)

The 454 samples of the survey above with no positive replicate, by the
water filtered. The line is the fitted chance that a sample carries the
DNA at a site that holds the species, before any replicate is run. Each
point is the probability that the sample carried the DNA after its two
empty replicates, and the bar through it is its 95% interval. Points are
spread a little sideways so that samples filtered from the same volume
can be told apart.

## How close does it come?

One survey says little about a method. To see how close the estimates
come in general, each kind of survey in the next two tables was
simulated 2,000 times from known values and fitted each time. Two
numbers summarise the result ([Morris et al.
2019](#ref-morris_etal2019Usingsimulation)):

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

The conditions in the answer above are a rule about the survey, set
before any result was seen but for four of its numbers:

- at least 35 sites, at least half of them with three or more samples;
- a species at 30% to 70% of sites, with its DNA in 10% to 90% of the
  samples taken where it is;
- enough replicates that a sample carrying the DNA shows it at least 80%
  of the time, and enough samples that a site holding the species gives
  a positive at least 93% of the time where the species is at up to 50%
  of sites, 96% up to 60% and 98% up to 70%.

The floor on that last chance, the three samples and how many sites need
them, the upper end of occupancy at that floor, and the floor above it
were not set in advance: the first three were 80%, two and 70%, and the
last did not exist. “How many samples does a site need?” says how each
came to be what it is.

Those chances are 100% less the chance of missing every time. With a
replicate that shows the DNA 60% of the time, each replicate misses it
40% of the time, three replicates all miss it about 6% of the time (40%
of 40% of 40%), and so the sample shows it 94% of the time. With DNA in
60% of samples, one sample then gives a positive 60% of 94%, or 56%, of
the time, and five samples give the site at least one 98% of the time.
That survey meets both floors.

The surveys in the table below meet those conditions, and each is held
to two bars. The average estimate must sit within 2 **percentage
points** of the truth, a difference measured on the 0–100% scale: where
the truth is 50% it must fall from 48% to 52%, and where it is 40%, from
38% to 42%. That is not 2% of the truth, which at 50% would be 49% to
51%. And coverage must be at least 90%.

| Survey | Quantity | Truth | Average estimate | Coverage |
|:---|:---|---:|---:|---:|
| Samples that differ in number: 39 sites, 1 to 23 samples, 6 replicates | occupancy | 50.0% | 50.1% | 95% |
|  | DNA in a sample | 75.0% | 75.0% | 95% |
|  | detection in a replicate | 75.0% | 75.0% | 95% |
| A balanced survey: 40 sites, 5 samples, 3 replicates | occupancy | 50.0% | 50.3% | 96% |
|  | DNA in a sample | 60.0% | 60.2% | 96% |
|  | detection in a replicate | 60.0% | 59.8% | 95% |
| With a covariate: 60 sites, 6 samples, 3 replicates, 10% of replicates not run | occupancy | 50.0% | 49.9% | 96% |
|  | DNA in a sample, covariate low | 37.8% | 37.5% | 94% |
|  | DNA in a sample, covariate at its mean | 57.4% | 57.6% | 95% |
|  | DNA in a sample, covariate high | 75.0% | 75.3% | 95% |
|  | detection in a replicate | 60.0% | 60.3% | 94% |
| Replicates stopped at a first positive: 40 sites, 5 samples, up to 6 replicates | occupancy | 50.0% | 50.0% | 96% |
|  | DNA in a sample | 60.0% | 60.4% | 96% |
|  | detection in a replicate | 40.0% | 40.3% | 95% |

Surveys that meet the conditions, each simulated 2,000 times. A low and
a high covariate are one standard deviation below and above its mean.
{.table}

Every row meets both bars, and none of the fits behind the table came
back with a failed check. “How many samples does a site need?” has
surveys at the floor of the condition on site detection, and below it.
The fits behind the table run ten of the checks, and the survey with a
covariate the one more that it brings; the goodness-of-fit check is not
run on them, and how often it rejects is measured apart, below.

The last survey is run as some laboratories run it: a sample’s
replicates stop at its first positive. What is skipped depends only on
what the earlier replicates showed, so the estimates are as sound as
when every replicate is run. The goodness-of-fit check is not run on
such a survey: “What does the goodness-of-fit check see?” says why.

The same simulations also tested the answers to “was it here?” and “was
its DNA in this sample?”. For each site and each sample with no
positive, the fit gives the probability that the species, or its DNA,
was there anyway, and three things should hold. The probability should
be close to what the true occupancy, DNA in a sample and detection give:
at its farthest, for the sites of the survey called “A balanced survey”,
it averages 2.0% where the true values give 1.6%, within 2 percentage
points as the estimates above are. Its interval should hold that value
about as often as it claims: in each of these kinds of survey it does so
at 94.6% or more of a survey’s sites, and of its samples, with no
positive, on average. And the probabilities should come true as often as
they say, which is called being **calibrated**: for the same sites,
those given 2.0% on average held the species 1.6% of the time.

## Where does it break?

Each row below is a survey that misses at least one of the conditions.

| Survey | Quantity | Truth | Average estimate | Coverage | Fits with a failed check |
|:---|:---|---:|---:|---:|---:|
| One sample a site: 40 sites, 6 replicates | occupancy | 50% | 54% | 16% | 100% |
|  | DNA in a sample | 60% | 54% | 16% |  |
| DNA in nearly every sample (97%): 40 sites, 5 samples, 3 replicates | DNA in a sample | 97% | 97% | 62% | 32% |
| Few replicates, low detection (15%): 40 sites, 5 samples, 3 replicates | occupancy | 50% | 54% | 95% | 22% |
|  | DNA in a sample | 60% | 66% | 74% |  |
| Many samples, DNA in few (15%): 60 sites, 12 samples, 3 replicates | occupancy | 50% | 51% | 97% | 0% |
|  | DNA in a sample | 15% | 15% | 96% |  |

Surveys that miss a condition, each simulated 2,000 times. A fit that
returns no interval counts as not holding the truth. A failed check is
any of the checks these fits run, which is every one but goodness of
fit. {.table}

- **One sample a site.** The data then hold only how often a site’s one
  sample is positive, which is occupancy times DNA in a sample, and
  nothing that separates the two. That product is estimated well: it
  averages 30% where the truth is 30%. The split is not: the fit returns
  the same value for both. The `sites_resampled` check fails on every
  such survey, and nearly every fit also fails the check that asks
  whether the data pin the estimates down. Detection in a replicate is
  still estimated well. The next section has what more samples add.
- **DNA in nearly every sample.** The `boundary` check flags DNA in a
  sample in 32% of these surveys: its estimate comes back below 1% or
  above 99%. Those fits return no interval for it, which is most of why
  coverage is 62%; among the fits with no failed check it is 90%.
  Occupancy and detection in a replicate still meet the bar.
- **Few replicates, low detection.** A sample that carries the DNA shows
  it only 39% of the time, so most of the DNA collected goes unseen.
  Occupancy runs high: the estimates average 54% where the truth is 50%.
  The `boundary` check flags DNA in a sample in 21% of these surveys;
  among the fits with no failed check it runs low, averaging 58% where
  the truth is 60%.
- **Many samples, DNA in few.** This survey misses one condition and
  meets the bars, narrowly. Its twelve samples give a site that holds
  the species a positive 84% of the time, under the 93% the conditions
  ask, and no fit fails a check. What comes close to missing is the
  answer to “was it here?”: at the sites with no positive the fit gives
  15.7% on average where the true values give 14.0%. It was held to the
  bars as a survey that met the conditions until the floor on site
  detection was raised.

### How many samples does a site need?

One sample cannot separate a site without the species from a sample that
missed it. Take 100 sites with one sample at each, 30 of them positive,
and suppose for the moment that a sample carrying the DNA always shows
it. Each row below gives exactly that result:

| Sites that hold the species | Samples there that carry its DNA | Sites with a positive |
|---:|---:|---:|
| 30 | 100% | 30 |
| 50 | 60% | 30 |
| 100 | 30% | 30 |

Three surveys of 100 sites, one sample at each, that the data cannot
tell apart. {.table}

Nothing in the data favours one row over another: the species at 30
sites and the species at all 100 fit equally well. A second sample at a
site is what separates them. Where two samples from one site often
disagree, samples miss, and the species is at more sites than the
positives show. Where they nearly always agree, samples seldom miss.

The table below has what a second, a third and a fifth sample buy, and
what a survey gets where only some sites have more than one. Every row
is a survey of 40 sites with 3 replicates of each sample, a species at
50% of sites and replicates that show the DNA 60% of the time, simulated
10,000 times. The last two columns give two verdicts on each row:

- **Meets the conditions** is about the survey as designed: whether it
  has the sites, the samples and the chances of a positive that “How
  close does it come?” lists. It says nothing about how the estimates
  came out.
- **Meets the bars** is about the result: whether the average estimates
  sit within 2 percentage points of the truth and the intervals hold it
  in at least 90% of surveys, for the three estimates and for the
  answers to “was it here?” and “was its DNA in this sample?”. These are
  the bars the surveys of the first table were held to.

A survey can miss a condition and still meet the bars, as one row of the
table does, narrowly. “Narrowly” is a survey so close to a bar that
another 10,000 simulated surveys could put it on the other side.

| Samples that carry the DNA | Samples at a site | Average estimate of occupancy | 90% of estimates fall between | Fits with a failed check | Meets the conditions | Meets the bars |
|---:|:---|---:|---:|---:|:--:|:--:|
| 60% | 2 | 53.2% | 34% and 80% | 2% | no | no |
|  | 3 | 50.8% | 36% and 66% | 0% | no | yes, narrowly |
|  | 5 | 50.1% | 36% and 63% | 0% | yes | yes |
|  | 3 at 12 sites, 1 at the other 28 | 52.8% | 30% and 82% | 3% | no | no |
| 30% | 2 | 62.0% | 22% and 100% | 27% | no | no |
|  | 3 | 56.9% | 29% and 100% | 9% | no | no |
|  | 5 | 52.0% | 34% and 72% | 0% | no | no |
|  | 3 at 12 sites, 1 at the other 28 | 61.8% | 20% and 100% | 30% | no | no |

Occupancy estimated from surveys that differ in the samples taken at a
site and in how many of them carry the DNA. The truth is 50% in every
row. {.table}

Where 60% of samples carry the DNA, three samples a site are the fewest
in the table that meet the bars, and they meet them narrowly: what comes
close to missing is the answer to “was it here?”. A third sample there
narrows the estimates markedly over two, and a fifth adds little; the
row with five is the balanced survey of the first table, measured again.
Where few samples carry the DNA, none of these surveys meets the bars.
With two samples a site there, 27% of fits fail a check, and the fit
reports no interval for occupancy on nearly as many.

Two rows are why one condition changed. The conditions first asked that
a site holding the species give a positive at least 80% of the time. Two
samples where 60% of samples carry the DNA, and five where 30% do, both
give one 81% of the time, and both miss the bars. With two samples,
occupancy averages 53.2% where the truth is 50%. With five it averages
52.0%, at the bar’s edge, and what misses is the answer to “was it
here?”: at the sites with no positive the fit gives 20.3% on average
where the true values give 16.1%. The same measurement ran two samples a
site at 35 and at 60 sites, and both miss the bars too. So at 80% the
conditions were wider than what was shown to work.

To find where that floor belongs, surveys were simulated on a grid: a
site that holds the species gives a positive 84%, 87%, 90%, 93% and 96%
of the time, at 35, 40 and 60 sites, with three samples at every site
and with two. In each, the share of samples that carry the DNA is the
one that gives that chance of a positive. The rule was written before
the grid was run: the floor is the lowest such chance at which every
survey, at that value and at every higher one, meets the bars with room,
and the grid’s highest value if none does. “With room” means not
narrowly.

| A site that holds the species gives a positive | 3 samples, 35 sites | 3 samples, 40 sites | 3 samples, 60 sites | 2 samples, 35 sites | 2 samples, 40 sites | 2 samples, 60 sites |
|---:|:--:|:--:|:--:|:--:|:--:|:--:|
| 84% | no | no | no | no | no | no |
| 87% | no | no | yes, narrowly | no | no | no |
| 90% | no | no | yes | no | no | yes |
| 93% | yes | yes | yes | no | no | yes |
| 96% | yes | yes | yes | no | yes, narrowly | yes |

Whether a survey meets the bars, by how often a site that holds the
species gives a positive and by the number of sites, for surveys with
three samples at every site and with two. Every survey has 3 replicates
of each sample, a species at 50% of sites and replicates that show the
DNA 60% of the time, and was simulated 10,000 times. {.table}

With three samples a site the rule puts the floor at 93%: every survey
from there up meets the bars with room, and under it no survey of 35 or
40 sites meets them. That is the floor the conditions now have, with
three samples counted. Which number of samples the rule is read on was
chosen after both columns had been seen, so that choice was made on
results; the next rule, written before its surveys were run, tests it.

With two samples a site no value of the grid qualifies. At its highest,
96%, a survey of 35 sites still misses the bars, and one of 40 meets
them narrowly. The cause is not the one lower down, where occupancy and
the answer to “was it here?” run high. Two samples reach 96% only where
85% of samples carry the DNA, near the top of what that share can be. A
fit whose estimate of it comes back stuck at the edge of its range fails
the `boundary` check and reports no interval for it, and an interval
that is not there cannot hold the truth. Here 7% of the fits of 35 sites
and 6% of 40 fail a check, and the interval for DNA in a sample holds
the truth in 89.6% and 90.4% of surveys, against the bar’s 90%.

**How many of the sites need three samples?** The conditions ask for at
least half. Whether half is enough was settled by a rule written before
its surveys were run: the weakest surveys “half” allows must all meet
the bars with room, or the conditions would ask for three samples at
every site. Those surveys have three samples at half the sites, rounded
up, and fewer at the rest, with the share of samples that carry the DNA
set so that, on average over all the sites, a site that holds the
species gives a positive 93% or 96% of the time. With one sample at the
rest, replicates that show the DNA 60% of the time reach the floor only
with DNA in more samples than the conditions allow, so that row has
replicates that show it 90% of the time, and is at the floor alone.

| At the other sites | A site that holds the species gives a positive | 35 sites | 40 sites | 60 sites |
|:---|:---|:--:|:--:|:--:|
| 2 samples at the rest, replicates 60% | 93% | yes | yes | yes |
| 2 samples at the rest, replicates 60% | 96% | yes | yes | yes |
| 1 sample at the rest, replicates 90% | 93% | yes | yes | yes |

Whether a survey meets the bars where three samples are taken at half
the sites and fewer at the rest. Every survey has 3 replicates of each
sample and a species at 50% of sites, and was simulated 10,000 times.
{.table style="width:100%;"}

All 9 meet the bars with room, so the conditions keep “at least half”.

**Over what occupancy?** Every survey so far has a species at 50% of
sites, and the conditions first allowed 30% to 70%. A rule written
before its surveys were run walked out from 50%: surveys at the floor,
with three and five samples at every site and a species at 30%, 40%,
50%, 60% and 70% of sites, and each end of the range the farthest share
at which every survey at it, and at every share between it and 50%,
meets the bars with room.

| Sites that hold the species | 3 samples, 35 sites | 3 samples, 40 sites | 3 samples, 60 sites | 5 samples, 35 sites | 5 samples, 40 sites | 5 samples, 60 sites |
|---:|:--:|:--:|:--:|:--:|:--:|:--:|
| 30% | yes | yes | yes | yes | yes | yes |
| 40% | yes | yes | yes | yes | yes | yes |
| 50% | yes | yes | yes | yes | yes | yes |
| 60% | no | no | yes | no | yes | yes |
| 70% | no | no | no | no | no | yes |

Whether a survey meets the bars, by the share of sites that hold the
species, the samples at every site and the number of sites, at a site
detection of 93%. Every survey has 3 replicates of each sample that show
the DNA 60% of the time, and was simulated 10,000 times. {.table
style="width:100%;"}

From 30% to 50% every survey meets the bars with room. At 60%, three
surveys miss, and each misses on the answer to “was it here?”: at the
sites with no positive, the fit’s chance that the species is there
anyway runs high, by more than the bar’s 2 percentage points, as it did
below the first floor. That chance grows with occupancy, and so does how
far it runs high. So at this floor the upper end of the range stays at
50%.

**And above 50%?** The chance runs high less where a site that holds the
species gives a positive more often. So a second rule, written before
its surveys were run, asks each share above 50% for a chance of a
positive, the lowest of 93%, 96% and 98% at which every survey at that
chance or a higher one, with three and five samples at every site and
35, 40 and 60 sites, meets the bars with room; never less than a lower
share asks; and the range climbs while each share has one.

| Sites that hold the species, and how often a site that holds it gives a positive | 3 samples, 35 sites | 3 samples, 40 sites | 3 samples, 60 sites | 5 samples, 35 sites | 5 samples, 40 sites | 5 samples, 60 sites |
|---:|:--:|:--:|:--:|:--:|:--:|:--:|
| 60%, 93% | no | no | yes | no | yes | yes |
| 60%, 96% | yes | yes | yes | yes | yes | yes |
| 60%, 98% | yes | yes | yes | yes | yes | yes |
| 70%, 93% | no | no | no | no | no | yes |
| 70%, 96% | no | yes, narrowly | yes | no | yes | yes |
| 70%, 98% | yes | yes | yes | yes | yes | yes |

Whether a survey meets the bars above 50% occupancy, by how often a site
that holds the species gives a positive. The rows at 93% are the table
above’s. Every survey has 3 replicates of each sample that show the DNA
60% of the time, and was simulated 10,000 times. {.table}

At 60% every survey meets the bars with room once a site gives a
positive 96% of the time, and at 70% once it does 98% of the time. Where
70% of sites hold the species and a site gives a positive 96% of the
time, three surveys of 35 and 40 sites miss the bars or meet them
without room. So the conditions allow a species at 30% to 70% of sites,
asking for a positive at least 93% of the time where the species is at
up to 50% of sites, 96% up to 60% and 98% up to 70%.

Extra samples at only some of the sites help, but at this size not
enough. With three samples at 12 of the 40 sites and one at the rest,
the sites with three show how often a sample misses, and the fit uses
that at the sites with one. So occupancy can be told apart from DNA in a
sample, which one sample at every site does not allow. But this survey
misses two of the conditions, and it misses the bars too. Fewer than
half its sites have three samples, and where most samples carry the DNA
its samples give a site that holds the species a positive only 67% of
the time. Its estimates of occupancy there average 52.8% where the truth
is 50%: about as far off as two samples at every site (53.2%), on 64
samples against 80. A larger survey of the same shape does meet the
bars, though it misses the same two conditions: with three samples at 30
of 100 sites and one at the rest, occupancy averages 50.8%. Where few
samples carry the DNA, neither survey meets them.

### What does the goodness-of-fit check see?

The last of the checks asks whether the real data look like data the
fitted model would produce. A pass does not show the model is right:

- When the model is right, the check still fails about 5% of surveys,
  which is how it is set.
- It sees replicates of one sample that agree more than one detection
  allows, as when some samples hold much DNA and others little.
- It does not see DNA that is commoner at some sites than others. The
  check counts positive replicates within a sample, and those say
  nothing about how samples differ among sites.

The check also assumes something about how the survey was run. Each
simulated survey is given the same replicates not run as the real one,
as if they had been set before the survey began. A laboratory that stops
running a sample once one of its replicates is positive does not work
that way: which replicates are not run depends on what was seen. The
simulated surveys are then not ones that protocol could have produced.
So where no sample had a replicate run after its first positive, though
some had replicates left, the check is not run, and the fit says why.
The estimates are not affected.

Only that pattern is read. A laboratory that runs a sample’s replicates
in batches, and runs the next batch only where the first showed nothing,
also decides on what was seen. Its check is still run, and it can fail a
survey the model fits.

The table below has how often the check failed, with such a survey in
its last row.

| The survey | Surveys the check failed |
|:---|---:|
| The model is right | 4% |
| Detection in a replicate differs among samples, and the model allows one value for all of them | 100% |
| DNA in a sample differs among sites, and the model allows one value for all of them | 2% |
| The model is right, and a sample’s replicates stop at its first positive | not run |

How often the goodness-of-fit check failed, over 200 simulated surveys a
row. In the last row it was not run on any of them. Each survey is of 40
sites, 5 samples and 6 replicates. Where detection differs, a replicate
shows the DNA 90% of the time in half the samples and 20% in the other
half; where DNA in a sample differs, 90% of samples carry it at half the
sites and 20% at the other half. {.table}

### What do sites that share water do?

Every survey so far has sites that are independent: what one holds says
nothing about another. The fit takes that for granted. Sites on one
stream often are not independent, in two ways, and each was measured on
surveys of 40 **pairs** of sites, an upper and a lower one on the same
water. Each site has the samples, replicates and true values of the
balanced survey above, which meets every condition, and each kind was
simulated 10,000 times.

**Sites that tend to hold the species together.** The lower site was
given the upper site’s state with a set probability, and a draw of its
own otherwise. That probability is the **correlation** between the two:
0 where the sites are independent, 1 where the two of a pair always
agree. The estimates do not move: at every correlation occupancy
averages 50.0% to 50.3% where the truth is 50%. What goes wrong is the
interval. It is built as if 80 sites were 80 separate pieces of
evidence, and the more the pairs agree the less often it holds the
truth:

![How often the 95% interval for occupancy holds the truth, by how
strongly the two sites of a pair go together. Each dot is 10,000
simulated surveys of 40 pairs of sites, and the line joins them. The
upper dashed line is the 95% the interval is built for, and the lower
one the bar of 90%.](multiscale_files/figure-html/fig-shared-1.png)

How often the 95% interval for occupancy holds the truth, by how
strongly the two sites of a pair go together. Each dot is 10,000
simulated surveys of 40 pairs of sites, and the line joins them. The
upper dashed line is the 95% the interval is built for, and the lower
one the bar of 90%.

At a correlation of 0.5 the interval holds the truth in 89.9% of
surveys, narrowly under the bar. Where the two sites of a pair always
agree it holds it in 85.1%: the estimates then spread 41% wider from
survey to survey than the standard error the fit reports. DNA in a
sample, detection in a replicate and the answers to “was it here?” are
little changed: at every correlation their averages stay where they
were, and their intervals hold the truth within 3 percentage points of
as often as with independent sites.

**DNA carried downstream.** Here the two sites of a pair hold the
species independently, but water carries DNA from an upper site that
holds it into the lower site’s samples. The amount carried is given as a
share of the 60% of samples a site’s own DNA is in: at a half, 30% of
the samples at a lower site without the species, below an upper site
with it, carry DNA.

| DNA carried, as a share of a site’s own | Average estimate of occupancy | Coverage | Average estimate of DNA in a sample | Sites with a positive that did not hold the species |
|---:|---:|---:|---:|---:|
| 25% | 57.3% | 75% | 57.2% | 12% |
| 50% | 60.7% | 54% | 58.2% | 17% |
| 100% | 62.3% | 43% | 65.1% | 20% |

Surveys of 40 pairs of sites where water carries DNA from the upper site
into the lower site’s samples. Each estimate is held against where the
species is: it is at 50% of sites, and a site that holds it puts its DNA
in 60% of the samples taken there, before any that is carried in.
{.table}

The fit answers where the DNA is, and the table holds it to where the
species is. A positive at a lower site is read as the species at that
site, so occupancy runs high, by 7.3 to 12.3 percentage points, and
11.8% to 19.9% of the sites with a positive did not hold the species.
DNA in a sample moves too, either way: it averages 57.2% to 65.1% where
a site’s own DNA is in 60% of its samples.

**Two more surveys.** The same was measured on two surveys chosen before
they were run, each inside the conditions and near the floor on site
detection: three samples a site with DNA in 65% of them, and nine with
DNA in 30%. Both show what the balanced survey shows. The estimates do
not move as the pairs agree, and the interval for occupancy holds the
truth less often: at a correlation of 0.5 in 90.5% and 90.4% of surveys,
narrowly over the bar where the balanced survey is narrowly under it,
and where the two sites of a pair always agree in 86.5% and 85.3%.
Carried DNA puts the estimates of occupancy at 56.5% to 62.2% and 57.2%
to 61.7%, where the truth is 50%.

**No check sees either.** No fit in any of these surveys failed a check:
nothing in a survey’s results says its sites were paired, or which way
the water runs. The fit does not correct for either. It treats every
site as independent, and a positive as the species at that site.

### What was not tried?

Three things. No survey here has a species that arrives or leaves
between samples, a positive from contamination, or a covariate on
detection in a replicate held to the bar. And above 70% occupancy
nothing was measured. Between 50% and 70% the floor on a site’s
detection was measured at 60% and 70% only, and a share between them is
asked for the higher one’s. More sites also help there, as the table of
occupancy shows, but the conditions ask every size of survey for the
same floor.

## Data and software

- **Data.** Every survey in this article is simulated by
  [`pk_sim_multiscale()`](https://newgraphenvironment.github.io/peek/reference/pk_sim_multiscale.md);
  for the paired sites, the states of each pair were drawn first and
  handed to it. The simulation results were built on 2026-12-02.
- **Software.** The R package `peek` ([Irvine 2026](#ref-peek)) and, for
  the figures, [`ggplot2`](https://ggplot2.tidyverse.org) ([Wickham
  2016](#ref-ggplot2)).

To cite `peek`:

    Irvine A (2026). _peek: Turn Detection Records into What Was There and
    How Often It Was Missed_. New Graph Environment Ltd.
    doi:10.5281/zenodo.24726219 <https://doi.org/10.5281/zenodo.24726219>.
    Version 0.11.0, <https://github.com/NewGraphEnvironment/peek>.

## References

Irvine, Allan. 2026. *peek: Turn Detection Records into What Was There
and How Often It Was Missed*. New Graph Environment Ltd.
<https://github.com/NewGraphEnvironment/peek>.

MacKenzie, Darryl I., and Larissa L. Bailey. 2004. “Assessing the fit of
site-occupancy models.” *Journal of Agricultural, Biological, and
Environmental Statistics* 9 (3): 300–318.
<https://doi.org/10.1198/108571104X3361>.

Morris, Tim P., Ian R. White, and Michael J. Crowther. 2019. “Using
simulation studies to evaluate statistical methods.” *Statistics in
Medicine* 38 (11): 2074–102. <https://doi.org/10.1002/sim.8086>.

Nichols, James D., Larissa L. Bailey, Allan F. O’Connell Jr., et al.
2008. “Multi‐scale occupancy estimation and modelling using multiple
detection methods.” *Journal of Applied Ecology* 45 (5): 1321–29.
<https://doi.org/10.1111/j.1365-2664.2008.01509.x>.

Schmidt, Benedikt R., Marc Kéry, Sylvain Ursenbacher, Oliver J. Hyman,
and James P. Collins. 2013. “Site occupancy models in the analysis of
environmental DNA presence/absence surveys: a case study of an emerging
amphibian pathogen.” *Methods in Ecology and Evolution* 4 (7): 646–53.
<https://doi.org/10.1111/2041-210X.12052>.

Wickham, Hadley. 2016. *ggplot2: Elegant Graphics for Data Analysis*.
Springer-Verlag New York. <https://ggplot2.tidyverse.org>.
