# Estimate how much two species' daily activity overlaps

Estimates the overlap of two species' activity through the day from the
times of day each was detected, such as by camera traps: 1 where the two
are active at the same times, 0 where they never are. The detections of
each species are smoothed into a pattern of activity round the clock,
and the overlap is read from the two patterns.

## Usage

``` r
pk_fit_overlap(a, b, level = 0.95, nboot = 999)
```

## Arguments

- a, b:

  The detection times of each species, in radians from 0 to `2 * pi`:
  two numeric vectors, each with at least two times and none missing.

- level:

  The level of the interval. Default 0.95.

- nboot:

  Number of bootstrap resamples. Default 999. 0 gives the estimate with
  no standard error or interval.

## Value

A fit of class `pk_fit` (see
[pk_fit](https://newgraphenvironment.github.io/peek/reference/pk_fit.md)).
`fit$estimates` has one row, `overlap`; `fit$fitted$estimator` is
`"delta1"` or `"delta4"`, `fit$fitted$concentration` the kernel's
concentration for each species, `fit$fitted$density` each species'
density on 512 times of day, and `fit$fitted$resamples` the bootstrap
estimates; `fit$n` the detections of each species and the resamples.

## Details

The estimate is the coefficient of overlapping of Ridout and Linkie
(2009). Each species' pattern is a kernel density on the circle: a von
Mises kernel at every detection, whose concentration is set from the
data by Taylor's (2008) rule, with the data's concentration taken as the
largest of the three that its first three trigonometric moments give.
Two estimators are used, as Ridout and Linkie recommend. Where the
scarcer species has fewer than 50 detections, the overlap is the area
under the lower of the two densities, on 512 equally spaced times of day
(their estimator 1). With 50 or more, it is read at the detections
themselves: the mean, over each species' detections, of the other
species' density as a share of its own, counted as 1 where it is higher
(their estimator 4). `fit$fitted$estimator` says which was used. The
count of 50 is the one the overlap package gives; the paper states none.

One thing differs from the paper. For the estimator read at the
detections, the kernel's concentration is 1.5 times Taylor's rule, where
the paper uses the rule as it is. With the paper's value the estimates
averaged 0.02 or more from the truth for some pairs of activity
patterns, at 100, 200 and 400 detections of each species; at 1.5 every
pair simulated with a true overlap from 0.4 to 0.8 averaged within 0.02
of it at 400 detections
([`vignette("overlap")`](https://newgraphenvironment.github.io/peek/articles/overlap.md)).
[`overlap::overlapEst()`](https://rdrr.io/pkg/overlap/man/overlapEst.html)
gives this estimate with `adjust = 1 / 1.5`, and the paper's with its
default, where it reads the densities at each detection. Once there are
more than 140 detections in all it reads them off 128 times of day, and
its number then differs from this function's, in the fourth decimal for
smooth patterns and the third for sharp peaks.

Times of day are angles in radians: 0 is midnight, `pi` is noon, and
`2 * pi` is midnight again. An hour of the day is `2 * pi * hour / 24`.

## The interval

`fit$estimates` has one row, `overlap`. Its standard error and interval
come from a bootstrap: each species' detections are drawn again with
replacement, `nboot` times, and the overlap is estimated from each draw.
`se` is the standard deviation of those estimates. The interval runs
between their quantiles, moved by how far their mean sits from the
estimate, and kept inside 0 and 1. A draw repeats some detections and
leaves others out, which makes its two patterns look less alike than the
data's, so the draws' estimates mostly sit below the estimate itself;
the move takes that out. `nboot = 0` gives the estimate alone. The draws
use R's random number generator, so call
[`set.seed()`](https://rdrr.io/r/base/Random.html) first for an interval
that can be reproduced.

## What kind of estimate this is

There is no model of the detections behind this estimate, so it has no
likelihood: `fit$loglik` and `fit$aic` are `NA`, there is nothing for
[predict()](https://newgraphenvironment.github.io/peek/reference/pk_fit.md)
to predict, and no goodness-of-fit check can be run, because there is no
fitted model to simulate a survey from. What stands in for those is how
the estimator behaves over many surveys simulated from known patterns:
see
[`vignette("overlap")`](https://newgraphenvironment.github.io/peek/articles/overlap.md).

## Diagnostics

`fit$diagnostics` has one row per check. `detections_a` and
`detections_b` count each species' detections, and fail below 50: the
estimate then rests on few detections and on the small-sample estimator.
The convergence rows and the goodness-of-fit row are there and not run,
and each says why. There is no boundary row: the estimate is computed
from the data with no search that could stop at 0 or 1. An overlap that
is truly 1 is estimated below 1, and no check can see that.

## References

Ridout, M. S. and Linkie, M. (2009). Estimating overlap of daily
activity patterns from camera trap data. *Journal of Agricultural,
Biological, and Environmental Statistics* 14, 322-337.
[doi:10.1198/jabes.2009.08038](https://doi.org/10.1198/jabes.2009.08038)

Taylor, C. C. (2008). Automatic bandwidth selection for circular density
estimation. *Computational Statistics and Data Analysis* 52, 3493-3500.
[doi:10.1016/j.csda.2007.11.003](https://doi.org/10.1016/j.csda.2007.11.003)

## See also

[`pk_history_times()`](https://newgraphenvironment.github.io/peek/reference/pk_history_times.md)
to take the times from a table of detection records;
[`pk_sim_overlap()`](https://newgraphenvironment.github.io/peek/reference/pk_sim_overlap.md)
to draw them from known patterns;
[pk_fit](https://newgraphenvironment.github.io/peek/reference/pk_fit.md)
for the object returned.

## Examples

``` r
set.seed(1)
night <- list(mu = 0, kappa = 2)
dusk <- list(mu = 2 * pi * c(5, 19) / 24, kappa = c(3, 3), weight = c(0.5, 0.5))
y <- pk_sim_overlap(n_a = 200, n_b = 200, a = night, b = dusk)
fit <- pk_fit_overlap(y$a, y$b, nboot = 200)
fit
#> <pk_fit> overlap, fitted with peek 0.11.1
#> 200 detections a, 200 detections b, 200 resamples
#> 
#> Estimates (95% interval):
#>  parameter estimate    se lower upper
#>    overlap    0.544 0.042 0.462 0.641
#> 
#> Diagnostics:
#>  check           parameter value limit pass   
#>  optimiser                          0  not run
#>  hessian                         1e-06 not run
#>  standard_errors                    0  not run
#>  detections_a               200    50  yes    
#>  detections_b               200    50  yes    
#>  gof                             0.05  not run
#>   optimiser: not run: the estimate is computed from the data, with no likelihood to maximise
#>   hessian: not run: the estimate is computed from the data, with no likelihood to maximise
#>   standard_errors: not run: the estimate is computed from the data, with no likelihood to maximise
#>   gof: not run: the estimate has no model of the detections behind it, so there is no survey to simulate
#> 4 checks not run.

# the overlap the two patterns have
attr(y, "truth")$overlap
#> [1] 0.5154898

# each species' estimated activity through the day
head(fit$fitted$density)
#>         time         a          b
#> 1 0.00000000 0.4163348 0.04816285
#> 2 0.01227185 0.4166514 0.04835067
#> 3 0.02454369 0.4170533 0.04872332
#> 4 0.03681554 0.4175419 0.04927159
#> 5 0.04908739 0.4181177 0.04998558
#> 6 0.06135923 0.4187802 0.05085488
```
