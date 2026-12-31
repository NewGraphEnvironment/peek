# Activity Overlap from Detection Times

Every camera trap picture has a time on it. Over a season those times of
day add up to a pattern: one species mostly at night, another at dawn
and dusk. How far two species’ patterns coincide matters to a
conservation or restoration decision wherever being active at the same
time is the question: a predator and its prey, a native species and one
that displaces it, wildlife and the hours people use a trail.
**Overlap** puts a number on it: 100% where the two species are active
at the same times of day, 0% where they never are.
[`pk_fit_overlap()`](https://newgraphenvironment.github.io/peek/reference/pk_fit_overlap.md)
in the R package `peek` ([Irvine 2026](#ref-peek)) estimates it from the
two species’ detection times, by the method of Ridout and Linkie
([2009](#ref-ridout_linkie2009Estimatingoverlap)) with one change this
article measures. It also returns **checks**: tests the package runs on
every fit. Each asks one yes-or-no question about whether something
looks wrong, and passes or fails. Their statistical name is
**diagnostics**.

**Does it find what was there?** To find out, surveys where the truth is
known were simulated, 2,000 of each kind, and every one was fitted. The
answer depends on the survey:

- **On the four kinds of survey the estimate was held to, it is right on
  average.** Each meets a set of **conditions** on the survey: at least
  400 detections of each species; a true overlap from 40% to 80%; and,
  for each species, one or two peaks of activity in the day, none
  narrower than about 4 hours. The estimates average 77.9% at their
  farthest, where the truth is 79.4%. The intervals, built to hold the
  truth in 95% of surveys, hold it in 91% to 94%.
- **The other surveys tried show where it goes wrong.** With 25
  detections of each species the estimates are about 3 times as
  scattered from one survey to the next. With 100 or 200 detections of
  each, and two species whose patterns nearly coincide, they average
  75.1% and 77.0% where the truth is 79.4%. And where two species have
  the same pattern, so the truth is 100%, they average 93.3% at 400
  detections of each, and the interval holds the truth in 0.4% of
  surveys.
- **The checks flag the first and not the others.** A fit with fewer
  than 50 detections of either species is flagged. No check can see an
  estimate that runs low because the truth is high. A fit can pass every
  check and still be off.

The figure below sets each estimate beside its truth, for the nine kinds
of survey in the two tables of surveys that meet the conditions and
surveys that miss one.

![Each estimate of overlap beside its truth, for each kind of survey:
the open circle is the truth and the filled dot the average estimate
over 2,000 simulated surveys, and the line joins them. The longer the
line, the farther the estimates land from the truth on average. Blue
marks are the kinds of survey that meet the conditions in the answer.
Red marks are the other surveys tried. "How close does it come?" and
"Where does it break?" describe each
kind.](overlap_files/figure-html/fig-estimates-1.png)

Each estimate of overlap beside its truth, for each kind of survey: the
open circle is the truth and the filled dot the average estimate over
2,000 simulated surveys, and the line joins them. The longer the line,
the farther the estimates land from the truth on average. Blue marks are
the kinds of survey that meet the conditions in the answer. Red marks
are the other surveys tried. “How close does it come?” and “Where does
it break?” describe each kind.

## What does it estimate?

Four words carry the rest of this article.

- **A detection** is one record of a species at a known time, such as
  one camera trap event.
- **A time of day** is where a detection falls on the 24-hour clock,
  whatever the date. The clock is a circle: 23:00 and 01:00 are two
  hours apart.
- **An activity pattern** is how a species’ detections are spread round
  that clock: the share of its activity that falls at each time of day.
  Its statistical name is a **density**.
- **Overlap** is the share of the two species’ activity that falls at
  the same times of day: the area under the lower of the two patterns at
  every time. It is 100% where the patterns are the same and 0% where
  the species are never active at the same time. Its statistical name is
  the **coefficient of overlapping** ([Ridout and Linkie
  2009](#ref-ridout_linkie2009Estimatingoverlap)).

This article writes overlap as a percent and times of day as hours. The
code writes a decimal, so 60% is `0.6`, and a time of day as an angle in
radians, where a whole day is `2 * pi`: 06:00 is `2 * pi * 6 / 24`.

The estimate is made in two steps. First each species’ pattern is drawn
from its detections: every detection is spread into a small hump on the
clock, and the humps are added up. The method is called a **kernel
density estimate**. How wide the hump is decides how smooth the pattern
comes out, and it is set from the detections themselves, by a rule for
data on a circle ([Taylor 2008](#ref-taylor2008Automaticbandwidth)) as
Ridout and Linkie ([2009](#ref-ridout_linkie2009Estimatingoverlap))
apply it. Then the overlap of the two drawn patterns is read off. With
fewer than 50 detections of either species it is the area the two
patterns share. With 50 or more of each it is read at the detections
themselves: how high the other species’ pattern is, at the times this
species was detected, against its own. Ridout and Linkie
([2009](#ref-ridout_linkie2009Estimatingoverlap)) found the first better
for small samples and the second for large, without giving a count; 50
is the count the `overlap` package gives ([Meredith et al.
2024](#ref-overlap)).

One thing differs from the paper. For the estimate read at the
detections, the humps here are narrower than the rule makes them: the
rule’s measure of narrowness is multiplied by 1.5, where the paper uses
it as it is. “Why is the smoothing not the paper’s?” below has the
measurement that set it.

The estimate takes three things as given:

- each detection is its own event, so a burst of pictures of one animal
  has been counted once;
- a species has one pattern over the places and dates the detections
  come from. Pooling places where its pattern differs makes two species
  look more alike than they are on average across the places pooled
  ([Ridout and Linkie 2009](#ref-ridout_linkie2009Estimatingoverlap));
- the times of day are the ones that matter to the animals. Sunrise
  moves through the year and with latitude, so a real survey’s times are
  best read against the sun:
  [`pk_history_times()`](https://newgraphenvironment.github.io/peek/reference/pk_history_times.md)
  takes them from the detection records anchored to each day’s sunrise
  and sunset. The simulated times in this article are taken as they are
  given.

Unlike the other estimates in this package, there is no model behind
this one: nothing says how the detections arose, so nothing is fitted to
them and nothing can be checked against them. What can be asked is how
the estimate behaves over many surveys where the truth is known, which
is what the rest of this article does. Gelman et al. ([2013,
96](#ref-gelman_etal2013Bayesiandata)) find that the less satisfactory
way to judge a method, beside building a model and checking it against
the data. It is the only way an estimate of this kind allows.

## What does one survey look like?

The data are two lists of times of day, one for each species.
[`pk_sim_overlap()`](https://newgraphenvironment.github.io/peek/reference/pk_sim_overlap.md)
draws them for a survey where the truth is known. Here one species is
active around midnight and the other at dawn and dusk, with 400
detections of each. These are the first six detections of each species,
as hours of the day:

``` r

night <- list(mu = 0, kappa = 2)
dusk <- list(mu = 2 * pi * c(5, 19) / 24, kappa = c(3, 3), weight = c(0.5, 0.5))
set.seed(12)
y <- pk_sim_overlap(n_a = 400, n_b = 400, a = night, b = dusk)
round(head(y$a) * 24 / (2 * pi), 1)
#> [1]  0.3  6.7  0.3  1.2 21.3 23.9
round(head(y$b) * 24 / (2 * pi), 1)
#> [1] 17.2  7.9 20.7 18.1  4.8  3.4
```

Of species a’s 400 detections, 269 fall in the six hours around
midnight; of species b’s, 96. The two patterns the detections were drawn
from overlap by 51.5%, and the figure below counts the detections of
each species by the hour.

![The detections of one simulated survey by hour of the day, 400 of each
species. Species a's pattern has one peak at midnight; species b's has
peaks at 05:00 and 19:00.](overlap_files/figure-html/fig-survey-1.png)

The detections of one simulated survey by hour of the day, 400 of each
species. Species a’s pattern has one peak at midnight; species b’s has
peaks at 05:00 and 19:00.

The fit takes the two lists of times and nothing else:

``` r

set.seed(13)
fit <- pk_fit_overlap(y$a, y$b)
fit$estimates
#>   parameter estimate     se lower upper
#> 1   overlap    0.563 0.0276  0.51 0.617
```

The row is the estimate of overlap, 56.3% here where the truth is 51.5%;
its standard error, how much the estimate would move from one survey to
the next; and the two ends of its 95% confidence interval, which is
built to hold the truth in 95% of surveys and here runs from 51.0% to
61.7%. Both come from a **bootstrap**: each species’ detections are
drawn again from themselves, with some repeated and some left out, 999
times, and the overlap is estimated from each draw. The standard error
is how much those estimates vary. The interval runs between the values
that cut off the lowest and highest 2.5% of them, moved by how far their
average sits from the estimate itself. A draw that repeats detections
makes the two patterns look less alike than the data do, so the draws
mostly sit a little below the estimate, and the move takes that out.
“Which interval?” below has the measurement behind that choice. The
draws are random, so the interval changes a little from one run to the
next unless [`set.seed()`](https://rdrr.io/r/base/Random.html) is called
first.

![The two species' activity patterns for the survey above: the pale
lines are the patterns the detections were drawn from, and the dark
lines the patterns estimated from them. The shaded area is what the two
estimated patterns share, 57.2% of each species' activity. The estimate
of overlap is read at the detections and not off that area, and is
56.3%, where the truth is 51.5% and the 95% interval runs from 51.0% to
61.7%.](overlap_files/figure-html/fig-fit-1.png)

The two species’ activity patterns for the survey above: the pale lines
are the patterns the detections were drawn from, and the dark lines the
patterns estimated from them. The shaded area is what the two estimated
patterns share, 57.2% of each species’ activity. The estimate of overlap
is read at the detections and not off that area, and is 56.3%, where the
truth is 51.5% and the 95% interval runs from 51.0% to 61.7%.

The checks come back with the fit, in `fit$diagnostics`. Each asks one
question:

| Check | What it asks | Passed | Why not run |
|:---|:---|:--:|:---|
| `optimiser` | Did the search for the best-fitting values finish? | not run | the estimate is computed from the data, with no likelihood to maximise |
| `hessian` | Do the data pin the estimate down, or would very different values fit as well? | not run | the estimate is computed from the data, with no likelihood to maximise |
| `standard_errors` | Could an uncertainty be worked out for every fitted value? | not run | the estimate is computed from the data, with no likelihood to maximise |
| `detections_a` | Are there at least 50 detections of species a? | yes |  |
| `detections_b` | Are there at least 50 detections of species b? | yes |  |
| `gof` | Do the data look like data this model could have produced? | not run | the estimate has no model of the detections behind it, so there is no survey to simulate |

The six checks returned with the example’s fit. {.table}

Four of the six are not run, and the last column gives the reason the
fit records for each. That leaves the two counts of detections, which
pass here. A pass means the check found nothing against its limit. It
does not show that an estimate is right: “Where does it break?” has
surveys that pass both and still run low.

## How close does it come?

One survey says little about a method. To see how close the estimates
come in general, each kind of survey in the two tables of surveys below,
those that meet the conditions and those that miss one, was simulated
2,000 times from known patterns and fitted each time, with 200 bootstrap
draws a fit. Two numbers summarise the result ([Morris et al.
2019](#ref-morris_etal2019Usingsimulation)):

- **Bias** is how far the estimates land from the truth on average. Any
  one survey comes out a little high or a little low by chance. Over
  2,000 surveys the chance cancels, and what is left is the method
  leaning one way. The tables below put the truth and the average
  estimate side by side, so the bias is the distance between them.
- **Coverage** is the share of surveys whose 95% interval holds the
  truth. It should be near 95%. Well below that, the intervals claim
  more certainty than the data give; well above, they are wider than
  they need to be.

The conditions in the answer above are a rule about the survey:

- at least 400 detections of each species;
- a true overlap from 40% to 80%;
- for each species, one or two peaks of activity in the day, none
  narrower than about 4 hours across at half its height.

The range of overlap and the limits on the peaks were set before any
result was seen. The number of detections was not known then: it came
out of the measurement in “Why is the smoothing not the paper’s?”, by a
rule written before that measurement was made.

The surveys in the table below meet those conditions, and each is held
to two bars. The average estimate must sit within 2 **percentage
points** of the truth, a difference measured on the 0–100% scale: where
the truth is 51.5% it must fall from 49.5% to 53.5%. That is not 2% of
the truth, which at 51.5% would be 50.5% to 52.6%. And coverage must be
at least 90%.

| Survey | True overlap | Average estimate | Coverage |
|:---|---:|---:|---:|
| One peak against two: 400 detections of species a, one peak at 00:00; 400 of species b, peaks at 05:00 and 19:00 | 51.5% | 52.7% | 92.5% |
| One peak each, three hours apart: 400 detections of species a, one peak at 00:00; 400 of species b, one peak at 03:00 | 64.9% | 65.5% | 94.0% |
| Twice the detections of one species: 400 detections of species a, one peak at 00:00; 800 of species b, peaks at 06:00 and 19:00 (35% and 65% of its detections) | 47.7% | 48.8% | 91.0% |
| Two peaks each, high overlap: 400 detections of species a, peaks at 05:00 and 19:00; 400 of species b, peaks at 04:00 and 20:00 (30% and 70% of its detections) | 79.4% | 77.9% | 91.5% |

Surveys that meet the conditions, each simulated 2,000 times. {.table
style="width:100%;"}

Every row meets both bars, and none of the fits behind the table came
back with a failed check. The estimate leans up where the two patterns
differ most and down where they nearly coincide: the three surveys with
a true overlap below 70% average a little above it, and the one near 80%
a little below. Coverage clears its bar narrowly: the lowest row is
91.0%. A fit was given 200 draws here, to keep 2,000 fits of each survey
affordable, where a fit draws 999 unless told otherwise. To see that the
coverage is not a matter of 200 draws, the first survey in the table was
run again with 999: the interval held the truth in 93.4% of those fits,
against 91.5% of another set of surveys at 200. The two are different
surveys, and their difference is 1.8 times its standard error, short of
the 2 that would set it apart from chance: this says the interval holds
at the larger number, and does not show that more draws help.

### Why is the smoothing not the paper’s?

With the smoothing as Ridout and Linkie
([2009](#ref-ridout_linkie2009Estimatingoverlap)) set it, the estimate
here is the one the `overlap` package gives ([Meredith et al.
2024](#ref-overlap)), and the pattern it draws is the one the `activity`
package draws ([Rowcliffe 2023](#ref-activity)). (Once there are more
than 140 detections in all, `overlap` reads the patterns off 128 times
of day, where this package reads them at each detection, and the two
numbers then differ a little: in the fourth decimal for patterns like
those above, and in the third for sharp peaks.) It also misses the bar
above. To see by how much, and what would not, 45 pairs of patterns were
simulated, 1,000 surveys of each at 100, 200 and 400 detections of each
species, and every survey was estimated four times, with the humps left
as the rule makes them and made narrower by three amounts. The table
gives, for the 25 pairs whose true overlap is from 40% to 80%, how far
the worst pair’s average estimate sat from its truth.

| Detections of each species | The paper’s | 1.25 times | 1.5 times | 2 times |
|---------------------------:|------------:|-----------:|----------:|--------:|
|                        100 |         2.9 |        3.6 |       4.2 |     5.1 |
|                        200 |         2.5 |        2.3 |       2.7 |     3.3 |
|                        400 |         2.1 |        1.5 |       1.3 |     1.7 |

How far the average estimate sat from the truth for the pair of patterns
where it sat farthest, in percentage points, by the number of detections
and by how many times the rule’s measure of narrowness was multiplied:
the paper’s leaves it as it is. {.table}

At the paper’s smoothing the worst pair is more than 2 percentage points
off at every number of detections tried, though at 400 only just. At 200
and 400 detections it is a pair the estimate puts too high: the patterns
come out too smooth, which makes two different species look more alike
than they are. Narrower humps bring that down, and push the estimate low
where the true overlap is high, since rougher patterns look less alike.
At 100 detections the worst pair is one of those, low at every smoothing
tried. The smoothing was chosen by a rule written before these surveys
were run, and read on the 25 pairs of the table alone: the smallest
number of detections at which some smoothing puts every one of them
within the bar, by twice the uncertainty of the simulation, there and at
every larger number run; and, of the smoothings that do, the one whose
worst pair is nearest its truth, a near tie going to the one nearest the
paper’s. It gave 400 detections, where three of the four smoothings put
all 25 within the bar, and of those 1.5, whose worst pair is 1.3 points
off. That choice was made narrowly: the next, 1.25, has a worst pair 1.5
points off, just past what the rule counts as a tie, and a tie would
have gone to 1.25 as the nearer the paper’s. At 200 detections and the
same smoothing, 24 of the 25 pairs are within the bar and one is not:
two species with two peaks each and a true overlap of 79.4%, whose
estimates average 76.7%.

So with 50 or more detections of each species, this package’s estimate
is not the number the `overlap` package gives for the same estimator by
default. That package gives it, but for the difference its grid makes,
with `adjust = 1 / 1.5`.

### Which interval?

A bootstrap’s draws can be turned into an interval in more than one way,
and three were tried on the four kinds of survey that meet the
conditions, in a run of 2,000 surveys of each, separate from the one
behind their table. The rule for choosing was written first: the
interval whose lowest coverage over the four is highest, among those
that reach 90% on every one.

| The interval | Lowest coverage | Highest coverage |
|:---|---:|---:|
| The values that cut off the lowest and highest 2.5% of the draws | 82.1% | 94.5% |
| Those values, reflected about the estimate | 88.6% | 91.1% |
| Those values, moved by how far the draws’ average sits from the estimate | 90.8% | 93.0% |

The coverage of three intervals taken from the same bootstrap draws,
over the four kinds of survey that meet the conditions: the lowest and
the highest of the four. {.table style="width:100%;"}

Only the last reaches 90% on all four, narrowly, and it is the one a fit
reports. The second misses it on two of the four, narrowly too, so the
choice between those two could go the other way on other surveys. The
first falls to 82.1% on the survey near the top of the range, where the
estimate leans low.

## Where does it break?

Each row below is a survey that misses at least one of the conditions.

| Survey | True overlap | Average estimate | Coverage | Fits with a failed check |
|:---|---:|---:|---:|---:|
| Few detections: 25 detections of species a, one peak at 00:00; 25 of species b, peaks at 05:00 and 19:00 | 51.5% | 53.4% | 91.5% | 100% |
| A hundred detections, high overlap: 100 detections of species a, peaks at 05:00 and 19:00; 100 of species b, peaks at 04:00 and 20:00 (30% and 70% of its detections) | 79.4% | 75.1% | 86.5% | 0% |
| Two hundred detections, high overlap: 200 detections of species a, peaks at 05:00 and 19:00; 200 of species b, peaks at 04:00 and 20:00 (30% and 70% of its detections) | 79.4% | 77.0% | 89.8% | 0% |
| Sharp peaks: 400 detections of each; species b’s two peaks about 1.6 hours across | 22.1% | 22.9% | 92.1% | 0% |
| The same pattern twice: 400 detections of each, both with one peak at 00:00 | 100.0% | 93.3% | 0.4% | 0% |

Surveys that miss a condition, each simulated 2,000 times. {.table}

- **Few detections.** With 25 detections of each species the estimates
  average 53.4% where the truth is 51.5%, and one survey’s estimate can
  be far from either: from survey to survey the estimates vary by about
  10 percentage points (their standard deviation), against 3 at 400
  detections of the same two patterns. Every one of these fits is
  flagged by the counts of detections.
- **A hundred or two hundred detections, high overlap.** These are the
  two patterns of the last row of the table of surveys that meet the
  conditions, with fewer detections. The estimate leans low by more the
  fewer there are: it averages 75.1% at 100 detections of each and 77.0%
  at 200, where the truth is 79.4%. No check flags either. Not every
  pair of patterns does this at these numbers: in the measurement of the
  smoothing above, 24 of the 25 pairs with a true overlap from 40% to
  80% were within the bar at 200 detections.
- **Sharp peaks.** Peaks narrower than the conditions allow did no harm
  here: the humps are made as narrow as the detections call for, and the
  estimate averages 22.9% where the truth is 22.1%.
- **The same pattern twice.** Two samples from one pattern never look
  quite the same, so the estimate of an overlap that is truly 100% falls
  below it, and averages 93.3%. The interval holds 100% in 0.4% of
  surveys. No check can flag it: nothing about the estimate is wrong but
  the truth it is near. At 400 detections of each, an estimate near 93%
  with an interval that stops short of 100% is what two species with the
  same pattern give.

### What was not tried?

Four things. No survey here has detections that come in bursts, one
animal pictured many times. None pools places or seasons where a
species’ pattern differs. None has a species with three or more peaks of
activity. And the interval was checked only on the nine kinds of survey
in the two tables, none of which has a true overlap below 22%: the
measurement of the smoothing went down to 7%, for the average estimate
alone.

## Data and software

- **Data.** Every survey in this article is simulated by
  [`pk_sim_overlap()`](https://newgraphenvironment.github.io/peek/reference/pk_sim_overlap.md).
  The simulation results were built on 2026-12-02.
- **Software.** The R package `peek` ([Irvine 2026](#ref-peek)) and, for
  the figures, [`ggplot2`](https://ggplot2.tidyverse.org) ([Wickham
  2016](#ref-ggplot2)). The estimate is checked in the package’s tests
  against `overlap` ([Meredith et al. 2024](#ref-overlap)), which gives
  the same number at the same smoothing where it reads the patterns at
  each detection and one that differs in the third or fourth decimal
  where it reads them off its grid, and against `activity` ([Rowcliffe
  2023](#ref-activity)), which draws the same pattern.

To cite `peek`:

    Irvine A (2026). _peek: Turn Detection Records into What Was There and
    How Often It Was Missed_. New Graph Environment Ltd.
    doi:10.5281/zenodo.24726219 <https://doi.org/10.5281/zenodo.24726219>.
    Version 0.11.1, <https://github.com/NewGraphEnvironment/peek>.

## References

Gelman, Andrew, John B. Carlin, Hal S. Stern, David B. Dunson, Aki
Vehtari, and Donald B. Rubin. 2013. *Bayesian data analysis*. 3rd ed.
Chapman and Hall/CRC. <https://sites.stat.columbia.edu/gelman/book/>.

Irvine, Allan. 2026. *peek: Turn Detection Records into What Was There
and How Often It Was Missed*. New Graph Environment Ltd.
<https://github.com/NewGraphEnvironment/peek>.

Meredith, Mike, Martin Ridout, and Liz A. D. Campbell. 2024. *overlap:
Estimates of Coefficient of Overlapping for Animal Activity Patterns*.
<https://doi.org/10.32614/CRAN.package.overlap>.

Morris, Tim P., Ian R. White, and Michael J. Crowther. 2019. “Using
simulation studies to evaluate statistical methods.” *Statistics in
Medicine* 38 (11): 2074–102. <https://doi.org/10.1002/sim.8086>.

Ridout, M. S., and M. Linkie. 2009. “Estimating overlap of daily
activity patterns from camera trap data.” *Journal of Agricultural,
Biological, and Environmental Statistics* 14 (3): 322–37.
<https://doi.org/10.1198/jabes.2009.08038>.

Rowcliffe, Marcus. 2023. *activity: Animal Activity Statistics*.
<https://doi.org/10.32614/CRAN.package.activity>.

Taylor, Charles C. 2008. “Automatic bandwidth selection for circular
density estimation.” *Computational Statistics & Data Analysis* 52 (7):
3493–500. <https://doi.org/10.1016/j.csda.2007.11.003>.

Wickham, Hadley. 2016. *ggplot2: Elegant Graphics for Data Analysis*.
Springer-Verlag New York. <https://ggplot2.tidyverse.org>.
