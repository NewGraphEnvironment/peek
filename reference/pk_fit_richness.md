# Estimate how many species a community holds, and how complete the survey is

Estimates the number of species in the community a survey sampled, from
which species each unit detected, such as each camera station. A survey
misses rare species, so the count it observed is too low; the estimate
adds the species it judges were missed, from how many were detected in
one unit only and in two. It also estimates the survey's sample
coverage: of all the detections a unit is expected to make, the share
that belongs to species the survey detected.

## Usage

``` r
pk_fit_richness(y, level = 0.95)
```

## Arguments

- y:

  A species x units matrix of 0 and 1, or of `TRUE` and `FALSE`: one row
  per species and one column per unit, 1 where the unit detected the
  species. At least two units, at least one detection, and no missing
  value. A species with no detection is not a species observed, so a row
  of zeros changes nothing.

- level:

  The level of richness's interval. Default 0.95.

## Value

A fit of class `pk_fit` (see
[pk_fit](https://newgraphenvironment.github.io/peek/reference/pk_fit.md)).
`fit$estimates` has the rows `richness`, a count of species, and
`coverage`, a share from 0 to 1 with no interval. `fit$n` has the
species observed, the units and the detections (`incidences`).
`fit$fitted$incidences` is the number of units each observed species was
detected in, named where `y` has row names, and `fit$fitted$once` and
`fit$fitted$twice` the species detected in exactly one unit and in
exactly two.

## Details

Both estimates are computed by the iNEXT package (Hsieh, Ma and Chao
2016), which this function wraps. Richness is
[`iNEXT::ChaoRichness()`](https://rdrr.io/pkg/iNEXT/man/ChaoRichness.html):
the estimator of Chao (1987), known as Chao2, in the form Colwell et al.
(2012) give for sampling units. With `T` units, `Q1` species detected in
exactly one and `Q2` in exactly two, it is the species observed plus
`(T - 1) / T * Q1^2 / (2 * Q2)`, or plus
`(T - 1) / T * Q1 * (Q1 - 1) / 2` where no species was detected in
exactly two. Where none was detected in exactly one it is the count
observed. Coverage is the estimator of Chao et al. (2014) for sampling
units, from the same counts and the total number of detections.

## What the estimate is of

The community is every species with some chance of being detected in a
unit like these: the count a survey with more and more units would level
off at. It is not the species present at these particular units, which
can be fewer. The estimator takes each unit as drawn at random and on
its own, with one probability of detecting each species. Repeat visits
to the same sites are not such units: a species absent from every site
visited is never detected, however many visits are made.

Chao (1987) derives the estimate as a lower bound. That it is close to
the truth where the species missed are about as hard to detect as those
detected once or twice, and below it where some are much harder, is
peek's own reading, measured in the article on richness
([`vignette("richness", package = "peek")`](https://newgraphenvironment.github.io/peek/articles/richness.md)).
It is not a bound in every survey, or on average in every design: where
few species are detected in exactly two units it can run above the
truth.

## The interval, and what has none

`fit$estimates` has two rows. `richness` has iNEXT's standard error and
an interval that runs from the species observed, since the community
holds at least those, to the upper end iNEXT gives. Where iNEXT's
estimate adds species to those observed, its interval takes the species
not observed as log-normal (Chao 1987) and starts above the species
observed, so a survey that has found every species gets an interval that
is wholly above the truth. Over simulated surveys of one community
iNEXT's interval held the truth in 61 to 91% of surveys, by the number
of units a survey had, where the interval reported here held it in 86 to
97%
([`vignette("richness")`](https://newgraphenvironment.github.io/peek/articles/richness.md)).
iNEXT rounds richness, its standard error and its upper end to 3
decimals.

Where no species was detected in exactly one unit, or one was and none
in exactly two, the estimate is the species observed, and iNEXT's
standard error and upper end are of another kind, which none of the
papers above gives: a normal interval about a count a little above the
species observed. It is short. With no species detected once, nothing in
the data says one was missed, and the interval says so too, whether or
not one was. iNEXT's variance can also come out below zero there;
richness then has its estimate and no standard error or interval.

`coverage` is an estimate with no standard error and no interval. iNEXT
offers one by bootstrap, built for the coverage surveys like this one
have on average; over simulated surveys it held a survey's own coverage
about three times in four, so it is not reported.

## What kind of estimate this is

No detection probability is fitted to any species, so there is no
likelihood: `fit$loglik` and `fit$aic` are `NA`, there is nothing for
[predict()](https://newgraphenvironment.github.io/peek/reference/pk_fit.md)
to predict, and no goodness-of-fit check can be run, because there is no
fitted model to simulate a survey from.

## Diagnostics

`fit$diagnostics` has one row per check. `coverage` is the estimated
sample coverage, and fails under 0.9: the species detected carry less
than nine tenths of the detections. A high coverage does not say most
species were found: coverage counts detections, and rare species have
few to count. `seen_twice` counts the species detected in exactly two
units, and fails where there is none and two or more species were
detected in exactly one: the estimate then uses its second form and
rests on the species detected once alone. Where the estimate adds no
species to those observed (none detected in exactly one unit, or one and
none in exactly two), the row passes: that is what a survey with nothing
left to find looks like, and no check here can tell it from one that
missed every rare species. The convergence rows and the goodness-of-fit
row are there and not run, and each says why. There is no boundary row:
the estimate is computed from the data with no search that could stop at
a boundary.

## References

Chao, A. (1987). Estimating the population size for capture-recapture
data with unequal catchability. *Biometrics* 43, 783-791.
[doi:10.2307/2531532](https://doi.org/10.2307/2531532)

Chao, A., Gotelli, N. J., Hsieh, T. C., Sander, E. L., Ma, K. H.,
Colwell, R. K. and Ellison, A. M. (2014). Rarefaction and extrapolation
with Hill numbers: a framework for sampling and estimation in species
diversity studies. *Ecological Monographs* 84, 45-67.
[doi:10.1890/13-0133.1](https://doi.org/10.1890/13-0133.1)

Colwell, R. K., Chao, A., Gotelli, N. J., Lin, S.-Y., Mao, C. X.,
Chazdon, R. L. and Longino, J. T. (2012). Models and estimators linking
individual-based and sample-based rarefaction, extrapolation and
comparison of assemblages. *Journal of Plant Ecology* 5, 3-21.
[doi:10.1093/jpe/rtr044](https://doi.org/10.1093/jpe/rtr044)

Hsieh, T. C., Ma, K. H. and Chao, A. (2016). iNEXT: an R package for
rarefaction and extrapolation of species diversity (Hill numbers).
*Methods in Ecology and Evolution* 7, 1451-1456.
[doi:10.1111/2041-210X.12613](https://doi.org/10.1111/2041-210X.12613)

## See also

[`pk_history_matrix()`](https://newgraphenvironment.github.io/peek/reference/pk_history_matrix.md)
to make `y` from detection records;
[`pk_sim_richness()`](https://newgraphenvironment.github.io/peek/reference/pk_sim_richness.md)
to draw a survey from a community of known size;
[pk_fit](https://newgraphenvironment.github.io/peek/reference/pk_fit.md)
for the object returned.

## Examples

``` r
set.seed(1)
# 20 species over 40 camera stations: 5 common, 15 detected at about 1 station in 30
y <- pk_sim_richness(n_species = 20, n_site = 40, p = c(rep(0.4, 5), rep(0.03, 15)))
fit <- pk_fit_richness(y)
fit
#> <pk_fit> richness, fitted with iNEXT 3.0.2
#> 15 species, 40 units, 101 incidences
#> 
#> Estimates (95% interval):
#>  parameter estimate    se lower  upper
#>   richness   18.047 3.577    15 33.886
#>   coverage    0.952    NA    NA     NA
#> 
#> Diagnostics:
#>  check           parameter value limit pass   
#>  optimiser                          0  not run
#>  hessian                         1e-06 not run
#>  standard_errors                    0  not run
#>  coverage                  0.952  0.9  yes    
#>  seen_twice                   4     1  yes    
#>  gof                             0.05  not run
#>   optimiser: not run: the estimate is computed from the data, with no likelihood to maximise
#>   hessian: not run: the estimate is computed from the data, with no likelihood to maximise
#>   standard_errors: not run: the estimate is computed from the data, with no likelihood to maximise
#>   gof: not run: the estimate fits no detection probability to any species, so there is no survey to simulate
#> 4 checks not run.

# the species in the community, and this survey's true coverage
attr(y, "truth")[c("richness", "coverage")]
#> $richness
#> [1] 20
#> 
#> $coverage
#> [1] 0.9387755
#> 

# the species detected in exactly one station, and in exactly two
fit$fitted[c("once", "twice")]
#> $once
#> [1] 5
#> 
#> $twice
#> [1] 4
#> 
```
