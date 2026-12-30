# Species Richness from Detections Across Sites

A survey finds some of the species that are there and misses others, and
the ones it misses are the rare ones. So the number of species a survey
recorded is a floor, and how far below the truth it sits depends on how
long the survey ran. Two surveys of the same place, one with twice the
cameras, record different counts. A conservation or restoration decision
that compares places, or the same place before and after, needs a count
that does not move with effort. **Species richness** is the number of
species in a place, and
[`pk_fit_richness()`](https://newgraphenvironment.github.io/peek/reference/pk_fit_richness.md)
in the R package `peek` ([Irvine 2026](#ref-peek)) estimates it from
which species each unit of a survey detected. It also estimates how
complete the survey is. Both estimates are computed by the `iNEXT`
package ([Hsieh et al. 2025](#ref-iNEXT),
[2016](#ref-hsieh_etal2016iNEXTpackage)), by the methods of Chao
([1987](#ref-chao1987EstimatingPopulation)) and Chao et al.
([2014](#ref-chao_etal2014Rarefactionextrapolation)), with two changes
to what `iNEXT` reports that this article measures. The fit also returns
**checks**: tests the package runs on every fit. Each asks one yes-or-no
question about whether something looks wrong, and passes or fails. Their
statistical name is **diagnostics**.

**Does it find what was there?** To find out, surveys of communities of
known size were simulated, 2,000 of each kind, and every one was fitted.
The answer depends on the survey:

- **On the three kinds of survey the estimate was held to, it is right
  on average.** Each meets a set of **conditions**: 600 to 2,000 units,
  each at a site of its own, in a community where a few species are
  detected often and most are detected rarely, as in a camera-trap
  survey. The estimates average 31.0 species at their farthest, where
  the truth is 30. The intervals, built to hold the truth in 95% of
  surveys, hold it in 95% to 97%.
- **The other surveys tried show where it goes wrong.** With 60 units of
  the same community the estimates average 24.5 species where the truth
  is 30, and with 15 units, 15.7. Where most species are very rare they
  average 15.1 at 60 units and 34.8 at 400, where the truth is 30: too
  few, then too many. Where the same 15 sites are visited 10 times each,
  they average 24.2 with each visit counted as a unit. With each site’s
  visits taken together as one unit they average 29.1: an average closer
  to the truth, from estimates that vary more.
- **The checks flag little of this.** A survey of 15 units fails a check
  in 51% of cases. A survey that found half the species of a community
  of rare ones is never flagged as incomplete. A fit can pass every
  check and still be far off.

The figure below sets each estimate beside its truth, for the thirteen
kinds of survey in the two tables of surveys that meet the conditions
and surveys that do not.

![Each estimate of richness beside its truth, as a percent of the truth,
for each kind of survey: the open circle is the truth, the filled dot
the average estimate over 2,000 simulated surveys, and the line joins
them. The longer the line, the farther the estimates land from the truth
on average. The cross is the species observed: the number such a survey
records on average, which is where an estimate starts. Blue marks are
the kinds of survey that meet the conditions in the answer. Red marks
are the other surveys tried. "How close does it come?" and "Where does
it break?" describe each
kind.](richness_files/figure-html/fig-estimates-1.png)

Each estimate of richness beside its truth, as a percent of the truth,
for each kind of survey: the open circle is the truth, the filled dot
the average estimate over 2,000 simulated surveys, and the line joins
them. The longer the line, the farther the estimates land from the truth
on average. The cross is the species observed: the number such a survey
records on average, which is where an estimate starts. Blue marks are
the kinds of survey that meet the conditions in the answer. Red marks
are the other surveys tried. “How close does it come?” and “Where does
it break?” describe each kind.

## What does it estimate?

Six words carry the rest of this article.

- **A unit** is one piece of a survey that either detected a species or
  did not. In the data
  [`pk_history_matrix()`](https://newgraphenvironment.github.io/peek/reference/pk_history_matrix.md)
  makes from a survey’s records it is one site for as long as it was
  surveyed, all its visits together: one camera station across its
  deployments, one pond across its water samples. The estimate takes
  units to be independent, each sampling the community afresh. Repeat
  visits to one site are not, so one station’s 30 days are one unit,
  not 30. Its statistical name is a **sampling unit**.
- **A detection** is one species found by one unit. However many times a
  unit recorded a species, it counts once. Data of this kind are called
  **incidence** data.
- **The community** is every species with some chance of being detected
  by a unit like these: the count a survey with more and more units
  would level off at. Its statistical name is the **assemblage**.
- **Species richness** is the number of species in the community.
- **Sample coverage** is how complete a survey is, as a share: of all
  the detections a unit is expected to make, the part that belongs to
  species the survey has already detected ([Chao et al.
  2014](#ref-chao_etal2014Rarefactionextrapolation)). A common species
  still missing costs a lot of coverage, and a rare one very little.
- **An interval** is a range around an estimate, meant to hold the true
  number in 95% of surveys. Its statistical name is a **confidence
  interval**. For richness, where `iNEXT` can compute one, it runs from
  the species the survey observed, which the community holds at least,
  to an upper end `iNEXT` computes. Sample coverage is reported with no
  interval.

This article writes sample coverage as a percent. The code writes a
decimal, so 98% is `0.98`.

The estimate starts from the species a survey observed and adds the
species it judges were missed. The judgement rests on two counts: the
species detected in exactly one unit, and the species detected in
exactly two. Many species found once and few found twice means the
survey was still turning up new species when it stopped, so many more
are out there. The estimate, known as **Chao2** ([Chao
1987](#ref-chao1987EstimatingPopulation); [Colwell et al.
2012](#ref-colwell_etal2012Modelsestimators)), takes one of three forms,
by those two counts:

- **Some species found once and some twice.** It adds the square of the
  first count, divided by twice the second, less a small correction for
  the number of units.
- **Two or more found once and none twice.** It uses a second form,
  built on the first count alone.
- **None found once, or one found once and none twice.** It adds
  nothing: the estimate is the count observed, and its interval, where
  `iNEXT` can compute one, is short. With no species found once, nothing
  in the data says one was missed, whether or not one was.

Chao ([1987](#ref-chao1987EstimatingPopulation)) derived it as a **lower
bound**: a count the community holds at least. That it comes close to
the truth where the species missed are about as hard to detect as the
ones found once or twice, and falls below it where some are much harder,
is this article’s reading, and the surveys below measure both. They also
show that it is not always a bound: with few species found twice it can
land above the truth.

Two things differ from what `iNEXT` reports, and “How close does it
come?” has the measurement behind each.

- **The interval for richness starts at the species observed.** The
  community holds at least those. Wherever its estimate adds species,
  `iNEXT`’s interval starts above them, so for a survey that has found
  every species it can sit wholly above the truth. The fit keeps
  `iNEXT`’s upper end.
- **Sample coverage has no interval.** `iNEXT` offers one, and it held a
  survey’s own coverage too rarely to report.

The estimate takes three things as given:

- each unit is drawn on its own from the places the community lives, so
  what one unit detects says nothing about another. Repeat visits to one
  site are not such units: a species absent from every site visited is
  never found, however many visits are made;
- a species has one chance of being detected in any unit ([Colwell et
  al. 2012](#ref-colwell_etal2012Modelsestimators));
- the species are told apart correctly, and the community does not
  change while the survey runs.

No chance of detection is fitted to any species, so there is no model
that could be checked against the data. What can be asked is how the
estimate behaves over many surveys where the truth is known, which is
what the rest of this article does.

## What does one survey look like?

The data are a table with a row for each species and a column for each
unit: 1 where the unit detected the species and 0 where it did not.
[`pk_history_matrix()`](https://newgraphenvironment.github.io/peek/reference/pk_history_matrix.md)
makes it from a survey’s detection records, with a column for each site.
[`pk_sim_richness()`](https://newgraphenvironment.github.io/peek/reference/pk_sim_richness.md)
draws one for a survey where the truth is known. Here the community has
30 species. `shares` holds the share of units each is detected in: six
species in a fifth of the units or more, up to 50%, and six in 0.2%,
which is one unit in 500. The shares are those of the species in a
published camera-trap survey. The survey has 600 units, each at a site
of its own. A species is present at some of the sites and detected at
some of those, and the simulation splits each share evenly between the
two.

``` r

shares
#>  [1] 0.504 0.308 0.281 0.280 0.271 0.267 0.083 0.074 0.071 0.062 0.028 0.019
#> [13] 0.012 0.012 0.009 0.007 0.007 0.007 0.007 0.005 0.005 0.004 0.004 0.004
#> [25] 0.002 0.002 0.002 0.002 0.002 0.002
n_site
#> [1] 600
```

``` r

set.seed(11)
n_species <- length(shares)
y <- pk_sim_richness(n_species = n_species, n_site = n_site, psi = sqrt(shares), p = sqrt(shares))
dim(y)
#> [1]  30 600

# the species this survey detected, and the units each was detected in
found <- rowSums(y)
sum(found > 0)
#> [1] 28
sort(found[found > 0])
#>  [1]   1   1   1   1   2   2   2   4   4   4   5   5   5   8   9   9  10  17  36
#> [20]  43  49  52 146 147 160 168 200 325
```

This survey detected 28 of the 30 species. Of those, four were detected
in one unit only and three in two. The figure below counts the species
by how many units detected them, with the two this survey missed at the
left.

![The example survey's 30 species, by the number of its 600 units that
detected each. The red bar is the species it missed, which only a
simulation knows. The blue bars are the species detected in one unit and
in two, the two counts the estimate of the missed species is built from.
The grey bars are the
rest.](richness_files/figure-html/fig-survey-1.png)

The example survey’s 30 species, by the number of its 600 units that
detected each. The red bar is the species it missed, which only a
simulation knows. The blue bars are the species detected in one unit and
in two, the two counts the estimate of the missed species is built from.
The grey bars are the rest.

[`pk_fit_richness()`](https://newgraphenvironment.github.io/peek/reference/pk_fit_richness.md)
takes the table and returns a fit.

``` r

fit <- pk_fit_richness(y)
fit
#> <pk_fit> richness, fitted with iNEXT 3.0.2
#> 28 species, 600 units, 1416 incidences
#> 
#> Estimates (95% interval):
#>  parameter estimate   se lower upper
#>   richness   30.662 3.48    28  46.8
#>   coverage    0.997   NA    NA    NA
#> 
#> Diagnostics:
#>  check           parameter value limit pass   
#>  optimiser                          0  not run
#>  hessian                         1e-06 not run
#>  standard_errors                    0  not run
#>  coverage                  0.997  0.9  yes    
#>  seen_twice                   3     1  yes    
#>  gof                             0.05  not run
#>   optimiser: not run: the estimate is computed from the data, with no likelihood to maximise
#>   hessian: not run: the estimate is computed from the data, with no likelihood to maximise
#>   standard_errors: not run: the estimate is computed from the data, with no likelihood to maximise
#>   gof: not run: the estimate fits no detection probability to any species, so there is no survey to simulate
#> 4 checks not run.
```

The first table has the two estimates. `richness` is the estimate of the
species in the community: 30.7, where this survey observed 28 and the
truth is 30. Its interval runs from the 28 observed to 46.8. `coverage`
is the estimate of the sample coverage, 99.7%: of all the detections a
unit is expected to make, that share belongs to the species already
found. The truth for this survey is 99.6%. It has no interval.

The code writes both as it stores them: richness as a number of species,
and sample coverage as a decimal.

The figure below shows what the interval does over thirty surveys of
this kind, each drawn again from the same community.

![Thirty surveys of the example's kind, each drawn from the same
community of 30 species and fitted, in the order of their estimates. The
dot is a survey's estimate of richness and the bar its 95% interval,
which starts at the species that survey observed. The vertical line is
the truth. The example is in blue. The interval holds the truth in 30 of
the 30.](richness_files/figure-html/fig-fit-1.png)

Thirty surveys of the example’s kind, each drawn from the same community
of 30 species and fitted, in the order of their estimates. The dot is a
survey’s estimate of richness and the bar its 95% interval, which starts
at the species that survey observed. The vertical line is the truth. The
example is in blue. The interval holds the truth in 30 of the 30.

The second table of the fit is its checks.

| Check | What it asks | Passed | Why not run |
|:---|:---|:--:|:---|
| `optimiser` | Did the search for the best-fitting values finish? | not run | the estimate is computed from the data, with no likelihood to maximise |
| `hessian` | Do the data pin the estimate down, or would very different values fit as well? | not run | the estimate is computed from the data, with no likelihood to maximise |
| `standard_errors` | Could an uncertainty be worked out for every fitted value? | not run | the estimate is computed from the data, with no likelihood to maximise |
| `coverage` | Is the estimated sample coverage at least 90%? | yes |  |
| `seen_twice` | Was a species detected in exactly two units, where two or more were detected in exactly one? | yes |  |
| `gof` | Do the data look like data this model could have produced? | not run | the estimate fits no detection probability to any species, so there is no survey to simulate |

The six checks returned with the example’s fit. {.table
style="width:100%;"}

Four of the six are not run, and the last column gives the reason the
fit records for each. That leaves two. `coverage` fails where the
estimated sample coverage is under 90%. `seen_twice` fails where no
species was detected in exactly two units and two or more were detected
in exactly one: the estimate then rests on the species found once alone.
Both pass here. A pass means the check found nothing against its limit.
It does not show that an estimate is right: “Where does it break?” has
surveys that pass both and miss half the community.

## How close does it come?

One survey says little about a method. To see how close the estimates
come in general, each kind of survey in the two tables below, those that
meet the conditions and those that do not, was simulated 2,000 times
from a known community and fitted each time. Two numbers summarise the
result:

- **Bias** is how far the estimates land from the truth on average. Any
  one survey comes out a little high or a little low by chance. Over
  2,000 surveys the chance cancels, and what is left is the method
  leaning one way. The tables below put the truth and the average
  estimate side by side, so the bias is the distance between them.
- **Coverage of the interval** is the share of surveys whose 95%
  interval holds the truth. It should be near 95%. Well below that, the
  intervals claim more certainty than the data give. It is a different
  thing from the sample coverage a fit estimates, and this article gives
  it its full name each time.

The conditions in the answer above are a rule about the survey:

- the species’ chances of detection are spread as in the example: the 30
  shares of a camera-trap survey;
- each unit is at a site of its own;
- 600 to 2,000 units.

The first two were set before any result was seen. The number of units
was not known then: it came out of the measurement in “How was the range
of sizes set?”, by a rule written before that measurement was made.

The surveys in the table below meet those conditions, and each is held
to three bars. The average estimate of richness must sit within 5% of
the truth: where the truth is 30 species, from 28.5 to 31.5. Its
interval must hold the truth in at least 90% of surveys. And the average
estimate of sample coverage must sit within 2 **percentage points** of
the surveys’ own coverage, a difference measured on the 0–100% scale:
where the coverage is 99.8% it must fall from 97.8% to 100%. That is not
2% of the coverage.

| Kind of survey | Species | Observed, on average | Average estimate | As a percent of the truth | Interval holds the truth | Sample coverage, average estimate | Fits with a failed check |
|:---|---:|---:|---:|---:|---:|:---|---:|
| 600 units | 30 | 27.8 | 31.0 | 103.5% | 94.8% | 99.8% where it is 99.8% | 2.8% |
| 1,000 units | 30 | 29.1 | 30.6 | 101.9% | 96.4% | 99.9% where it is 99.9% | 5.7% |
| 2,000 units | 30 | 29.9 | 30.1 | 100.2% | 96.7% | 100.0% where it is 100.0% | 3.1% |

The kinds of survey that meet the conditions, over 2,000 simulated
surveys each. Species is the number in the community, the truth.
Observed is the number such a survey is expected to record. {.table}

Every kind meets all three. The average estimate is above the truth in
each, by 3.5% of the truth at most, and closer the more units the survey
has: here the estimate is not a lower bound. The interval holds the
truth in 94.8% of surveys at the least. Up to 5.7% of fits fail a check,
each for no species detected in exactly two units.

### How was the range of sizes set?

To find the sizes the estimate can be held to, the example’s community
was surveyed at eight sizes from 60 to 2,000 units, 2,000 surveys a
size, and every survey fitted. The sizes and the rule for reading them
were written before the surveys were drawn. A size is inside where all
three bars are met with room to spare, the room being twice the **Monte
Carlo standard error**: how far an average over 2,000 surveys can be
expected to sit from the average over endlessly many. The range starts
at the smallest size that is inside at that size and at every larger
one.

| Units | Observed, on average | Average estimate | As a percent of the truth | Its standard error | Interval holds the truth | iNEXT’s interval holds it | Inside |
|---:|---:|---:|---:|---:|---:|---:|:--:|
| 60 | 16.1 | 24.9 | 83.1% | 0.7% | 86.5% | 86.1% | no |
| 100 | 18.7 | 28.8 | 96.1% | 0.8% | 90.9% | 89.5% | no |
| 150 | 20.9 | 30.8 | 102.7% | 0.8% | 92.7% | 89.8% | yes |
| 250 | 23.8 | 30.7 | 102.4% | 0.6% | 95.0% | 91.3% | yes |
| 400 | 26.2 | 31.3 | 104.2% | 0.5% | 95.6% | 88.0% | no |
| 600 | 27.8 | 31.1 | 103.8% | 0.3% | 94.9% | 82.5% | yes |
| 1,000 | 29.1 | 30.7 | 102.2% | 0.2% | 97.4% | 61.1% | yes |
| 2,000 | 29.9 | 30.1 | 100.2% | 0.0% | 96.6% | 74.7% | yes |

The example’s community of 30 species at each size, over 2,000 simulated
surveys a size. The standard error is the Monte Carlo standard error of
the average estimate, as a percent of the truth. {.table}

The range starts at 600 units. At 400 the average estimate is 4.2% above
the truth, inside the bar’s 5% but with less than two standard errors to
spare, so 400 is outside, and the sizes below it do not count however
well they do. At 150 and 250 units the estimate is inside the bars on
its own. Read without the room to spare, the range would start at 100
units. The stricter reading is the one that was written first, and it is
kept.

The pattern in the table is the estimator’s. With few units it runs low,
because the species it has no trace of are much rarer than the ones it
found once or twice. In the middle it runs a little high: the estimate
divides by the number of species found exactly twice, which is small
there, and a small count in a divisor pulls an average up. With many
units it settles on the truth.

Three other communities were surveyed at the same sizes and chose
nothing. A second camera-trap survey’s community, of 62 species with a
longer tail of rare ones, is inside from 400 units. Had a size needed
both communities inside, the range would have been the same. The other
two are in “Where does it break?”.

### Why is the interval not iNEXT’s?

`iNEXT`’s interval for richness takes the number of species not observed
as uncertain and adds it to the number observed. Wherever the estimate
adds species, the interval’s lower end is above the species observed.
For a survey that has missed many species that is reasonable. For one
that has found them all, the estimate is then above the truth and so is
the whole interval. With few units a survey has not found every species.
With very many, the estimate more often adds nothing, and `iNEXT`’s
interval can then start at the species observed, as the fit’s does. The
last column but one of the table above shows it: `iNEXT`’s interval
holds the truth in 91.3% of surveys at its best, and in 61.1% at 1,000
units, where the interval that starts at the species observed holds it
in 97.4%. The two were measured on the same surveys, and share their
upper end.

### Why does sample coverage have no interval?

`iNEXT` gives sample coverage an interval by a bootstrap: it draws 50
surveys from the community it has estimated and reads how much the
coverage estimate moves among them. That measures how far the estimate
would move from one survey to another. It does not measure how far the
estimate is from this survey’s own coverage, which moves too, with the
species this survey happened to find. On 500 surveys at each of three
sizes the interval held the survey’s own coverage in 70% to 78% of them,
where an interval built for 95% should hold it in about that. Against
the coverage such surveys have on average, a fixed number, it did
better: 88% to 96%.

| Units | Holds the survey’s own coverage | Holds the coverage such surveys average | Mean width, in percentage points |
|---:|---:|---:|---:|
| 60 | 78.0% | 88.4% | 4.8 |
| 150 | 73.0% | 90.2% | 2.1 |
| 600 | 70.0% | 96.2% | 0.4 |

The interval iNEXT gives for sample coverage, on 500 simulated surveys
of the example’s community at each size, with 50 bootstrap surveys each.
A fit does not report it. {.table}

A reader asks how complete their survey is, not how complete surveys
like it are on average. So the fit reports the estimate, which from 60
units up lands within 0.2 percentage points of the surveys’ own coverage
on average, and no interval.

## Where does it break?

The surveys in the table below each miss one or two of the conditions.
They are held to no bar: the table says what the estimate does.

| Kind of survey | Species | Observed, on average | Average estimate | As a percent of the truth | Interval holds the truth | Sample coverage, average estimate | Fits with a failed check |
|:---|---:|---:|---:|---:|---:|:---|---:|
| 60 units | 30 | 16.1 | 24.5 | 81.6% | 85.2% | 96.7% where it is 96.7% | 14.4% |
| 150 units | 30 | 20.9 | 30.1 | 100.5% | 91.5% | 98.4% where it is 98.4% | 4.2% |
| 400 units | 30 | 26.1 | 31.2 | 104.1% | 95.9% | 99.5% where it is 99.5% | 1.7% |
| 15 units | 30 | 10.6 | 15.7 | 52.3% | 59.0% | 90.6% where it is 90.5% | 50.7% |
| 60 sites, 10 visits each | 30 | 26.9 | 30.3 | 101.1% | 92.2% | 99.8% where it is 99.6% | 3.8% |
| 15 sites, 10 visits each | 30 | 19.0 | 24.2 | 80.7% | 77.1% | 98.9% where it is 97.6% | 7.6% |
| Many rare species, 60 units | 30 | 12.2 | 15.1 | 50.4% | 50.3% | 98.4% where it is 98.3% | 36.0% |
| Many rare species, 400 units | 30 | 21.0 | 34.8 | 115.8% | 96.3% | 99.2% where it is 99.2% | 4.1% |
| A longer tail, 250 units | 62 | 36.3 | 56.0 | 90.4% | 88.2% | 98.3% where it is 98.3% | 0.5% |
| Every species alike, 60 units | 30 | 25.2 | 31.4 | 104.7% | 98.8% | 83.2% where it is 83.8% | 88.4% |

The other surveys tried, over 2,000 simulated surveys each. {.table
style="width:100%;"}

**Fewer units of the same community.** At 60 units a survey observes
16.1 species on average and the estimate adds about 8 more, which leaves
it at 24.5 where the truth is 30. The six rarest species are each
detected in one unit in 500, and a survey of 60 units has no trace of
most of them. At 15 units the estimate is half the community, and 51% of
fits fail a check; the ones that pass are further off. At 150 and 400
units the estimate meets the bars: they are outside the conditions only
because the range was read with room to spare.

**Many rare species.** Here the example’s ten most detected species are
joined by 20 that are each detected in one unit in 500. At 60 units the
estimate averages 15.1 species of 30, and the interval holds the truth
in 50% of surveys. The estimated sample coverage is 98.4%, and it is
right: the ten common species make nearly every detection. A high sample
coverage says most detections belong to species already found. It does
not say most species were found. At 400 units the estimate averages
34.8: too many. The rare species are now found once often and twice
seldom, and the estimate divides by a count that is often 1.

**A longer tail.** The second camera-trap survey’s community has 62
species, 20 of them detected in about one unit in 1,000. At 250 units
the estimate averages 56.0, and 0.5% of fits fail a check.

**The same sites visited again.** The two kinds of survey in the table
that visit sites again count each visit as a unit of its own, as
[`pk_sim_richness()`](https://newgraphenvironment.github.io/peek/reference/pk_sim_richness.md)
does. The estimate takes units to be independent, and visits to one site
are not: “What does it estimate?” says why. With 60 sites visited 10
times each, the estimate is as close as with 600 sites visited once:
nearly every species is at one or more of 60 sites. With 15 sites it is
not. 23.3 of the 30 species are expected at one or more of them, and the
estimates average 24.2: above the species at the sites, and well below
the community. The same number of units at sites of their own, 150 sites
each visited once, give estimates averaging 30.1. Visiting again finds
more of the species that are there, and never one that is somewhere
else. The coverage estimate runs 1.3 percentage points high here, its
largest miss in the table.

Taking each site’s visits together makes each site one unit, as
[`pk_history_matrix()`](https://newgraphenvironment.github.io/peek/reference/pk_history_matrix.md)
does. The table below sets the two side by side on the same surveys.

| Kind of survey | A unit is | Units | Average estimate | Root mean square error | Interval holds the truth | Width of the interval | Fits with a failed check |
|:---|:---|---:|---:|---:|---:|---:|---:|
| 60 sites, 10 visits each | a visit | 600 | 30.2 | 4.7 | 92.2% | 14.3 | 3.6% |
| 60 sites, 10 visits each | a site | 60 | 31.4 | 6.1 | 95.6% | 18.6 | 1.4% |
| 15 sites, 10 visits each | a visit | 150 | 24.1 | 8.9 | 77.5% | 22.0 | 6.3% |
| 15 sites, 10 visits each | a site | 15 | 29.1 | 11.4 | 90.5% | 37.6 | 18.4% |

The two kinds of survey that visit sites again, over 2,000 simulated
surveys each, with every survey fitted both ways. The truth is 30
species. The root mean square error sums up how far the estimates land
from the truth, in species, and counts large misses most. The width is
the median, in species. These surveys were drawn apart from those in the
table above, so an average can differ a little from the one there.
{.table style="width:100%;"}

With 15 sites the average is much closer to the truth once the visits
are taken together, and the interval holds the truth more often. With 60
sites the average is a little above the truth either way, and further
above it with the visits taken together. In both kinds of survey the
estimates vary more from survey to survey with a site as the unit, their
root mean square error is larger and the intervals are wider. With 15
sites the estimate with a site as the unit is still the closer of the
two in 61% of surveys: the larger error comes from the large misses.
With 15 sites more fits fail a check, most of them because the estimated
sample coverage is under 90%.

Both kinds of survey make 10 visits to each site, and it is those visits
that bring the average close. With 15 sites visited once each, a visit
and a site are the same unit, and the estimates average 15.7.

**Every species detected alike.** With 60 units and every species
detected in 3% of them, the estimate is close and 88% of fits fail the
coverage check: with no common species, the species still missing carry
a real share of the detections. The check fails this often in no other
kind of survey here, and in this one the estimate holds.

### What was not tried?

Five things. No survey here has units of different sizes, such as
cameras left out for different lengths of time or sites visited an
unequal number of times. None has species mistaken for one another. None
has a community that changes while the survey runs. None visits each
site a number of times other than once or 10. And every community has 30
or 62 species: nothing here says how the estimate does for a community
of five, or of five hundred.

## Data and software

- **Data.** Every survey in this article is simulated by
  [`pk_sim_richness()`](https://newgraphenvironment.github.io/peek/reference/pk_sim_richness.md).
  In ten of the thirteen kinds of survey the shares of units each
  species is detected in are those of two published camera-trap surveys;
  the other three are built from the first of them or set by hand, as
  “Where does it break?” says. The simulation results were built on
  2026-12-02 and 2026-12-26.
- **Software.** The R package `peek` ([Irvine 2026](#ref-peek)), which
  computes both estimates with `iNEXT` 3.0.2 ([Hsieh et al.
  2025](#ref-iNEXT), [2016](#ref-hsieh_etal2016iNEXTpackage)) and, for
  the figures, [`ggplot2`](https://ggplot2.tidyverse.org) ([Wickham
  2016](#ref-ggplot2)). The package’s tests work the estimate of
  richness, in each of its forms, and the sample coverage by hand from
  the papers’ formulas, and hold `iNEXT`’s numbers to them.

To cite `peek`:

    Irvine A (2026). _peek: Turn Detection Records into What Was There and
    How Often It Was Missed_. New Graph Environment Ltd.
    doi:10.5281/zenodo.24726219 <https://doi.org/10.5281/zenodo.24726219>.
    Version 0.11.0, <https://github.com/NewGraphEnvironment/peek>.

## References

Chao, Anne. 1987. “Estimating the Population Size for Capture-Recapture
Data with Unequal Catchability.” *Biometrics* 43 (4): 783–91.
<https://doi.org/10.2307/2531532>.

Chao, Anne, Nicholas J. Gotelli, T. C. Hsieh, et al. 2014. “Rarefaction
and extrapolation with Hill numbers: a framework for sampling and
estimation in species diversity studies.” *Ecological Monographs* 84
(1): 45–67. <https://doi.org/10.1890/13-0133.1>.

Colwell, R. K., A. Chao, N. J. Gotelli, et al. 2012. “Models and
estimators linking individual-based and sample-based rarefaction,
extrapolation and comparison of assemblages.” *Journal of Plant Ecology*
5 (1): 3–21. <https://doi.org/10.1093/jpe/rtr044>.

Hsieh, T. C., K. H. Ma, and Anne Chao. 2016. “iNEXT: an R package for
rarefaction and extrapolation of species diversity (Hill numbers).”
*Methods in Ecology and Evolution* 7 (12): 1451–56.
<https://doi.org/10.1111/2041-210X.12613>.

Hsieh, T. C., K. H. Ma, and Anne Chao. 2025. *iNEXT: Interpolation and
Extrapolation for Species Diversity*.
<http://chao.stat.nthu.edu.tw/wordpress/software_download/>.

Irvine, Allan. 2026. *peek: Turn Detection Records into What Was There
and How Often It Was Missed*. New Graph Environment Ltd.
<https://github.com/NewGraphEnvironment/peek>.

Wickham, Hadley. 2016. *ggplot2: Elegant Graphics for Data Analysis*.
Springer-Verlag New York. <https://ggplot2.tidyverse.org>.
