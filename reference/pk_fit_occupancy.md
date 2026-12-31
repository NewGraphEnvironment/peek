# Fit single-season occupancy to a detection history

Estimates the probability that a site holds a species (`psi`) and the
probability that one visit detects it where it is present (`p`), from
repeat visits to each site. A site where the species was never detected
may still hold it; the repeat visits are what let the two be told apart.

## Usage

``` r
pk_fit_occupancy(
  y,
  psi = ~1,
  p = ~1,
  site = NULL,
  visit = NULL,
  level = 0.95,
  nsim = 199
)
```

## Arguments

- y:

  A sites x visits matrix: 1 for a detection, 0 for none, `NA` for a
  visit not made.

- psi, p:

  One-sided formulas for occupancy and detection. Default `~ 1`, one
  value for every site and visit. `psi` may use columns of `site`; `p`
  may use columns of `site` and members of `visit`.

- site:

  A data frame of site covariates, one row per row of `y`, in the same
  order. Columns the formulas do not use are ignored.

- visit:

  A named list of visit covariates, each a sites x visits matrix shaped
  like `y`. A value may be missing only where the visit was not made.
  Members the formula for `p` does not use are ignored.

- level:

  The level of the intervals. Default 0.95.

- nsim:

  Number of simulated surveys for the goodness-of-fit check.
  Default 199. 0 skips the check, and the diagnostics say it was not
  run.

## Value

A fit of class `pk_fit` (see
[pk_fit](https://newgraphenvironment.github.io/peek/reference/pk_fit.md)).
`fit$estimates` has a row for `psi` and a row for `p` on the probability
scale, each at the mean of its covariates; `fit$coefficients` has the
logit-scale coefficients; `fit$diagnostics` has the checks;
`fit$states$site` has, for each site, the probability that it holds the
species. A site with no visit at all is left out, with a warning.
`fit$fitted` holds only the sites that are kept: `psi` has a value for
each, and `p` a row for each and a column for each visit, both in the
order of `fit$states$site$site`, which gives each one's row of `y`.

## Details

The model is the single-season occupancy model of MacKenzie et al.
(2002), fitted by maximum likelihood with
[`unmarked::occu()`](https://ecoverseR.github.io/unmarked/reference/occu.html).
It assumes a site's state does not change between visits, that visits
are independent, and that nothing is detected where the species is
absent. The fit comes back with the checks that say whether it can be
read; see **Diagnostics**.

A "visit" is whatever was repeated: a week of camera days, an
electrofishing pass, a PCR replicate, a baited drop in a group of drops.
`y` does not record which.

## Diagnostics

`fit$diagnostics` has one row per check. `pass` is `FALSE` where a check
failed and `NA` where it was not run. Nothing is dropped and nothing
stops the fit: a failed check is part of the result. A pass means the
check did not flag the fit against its limit, not that the estimates are
sound.

An estimate the boundary check flags at 0 or 1 is returned with no
standard error and no interval: see
[`pk_diag_boundary()`](https://newgraphenvironment.github.io/peek/reference/pk_diag_boundary.md).

The goodness-of-fit check takes the visits that were not made as fixed
before the survey began. Where no site was visited after its first
detection, and some site had an occasion left, as when a protocol stops
at a detection, its row says it was not run: see
[`pk_diag_gof()`](https://newgraphenvironment.github.io/peek/reference/pk_diag_gof.md).
The estimates do not need that assumption. The likelihood is of the
visits that were made, and stopping on what earlier visits showed does
not change it. MacKenzie and Royle (2005) call this a removal design,
and note that its data leave less to tell variation in detection from.

With many visits the c-hat in that row's `note` may measure nothing: see
[`pk_diag_gof()`](https://newgraphenvironment.github.io/peek/reference/pk_diag_gof.md).

## Was it here?

`fit$states$site` answers for each site: one row per site, with
`detected` and the probability (`estimate`) that the site holds the
species given what its visits showed. At a site with a detection that
is 1. At a site with none it is

`psi * prod(1 - p) / (psi * prod(1 - p) + 1 - psi)`

over the visits made there, from the fitted `psi` and `p`: lower than
`psi`, and lower still with each empty visit. `fit$fitted$psi` is
occupancy before the visits; this is occupancy after them. Its interval
is a Wald interval on the logit scale, from the uncertainty in every
coefficient. `site` is the row of `y`, so a site with no visit, which is
left out, is a gap in it.

With one `psi` for every site, the mean of `estimate` over the sites is
the estimate of `psi` again, not a second measurement of it.

At a boundary the table follows the estimates. If the `boundary` row of
`psi` or of `p` fails in `fit$diagnostics`, the row that reads the
estimate in `fit$estimates`, every site with no detection keeps its
probability and has no standard error or interval. In any other fit, one
flagged by a `boundary_fitted` row alone included, a site with no
detection has none where its probability is itself stuck at 0 or 1,
where the fitted `psi` or a fitted `p` it is computed from is (see
[`pk_diag_boundary()`](https://newgraphenvironment.github.io/peek/reference/pk_diag_boundary.md)),
or where the fit has no covariance to take a standard error from; with
no covariates the first two are rare, and the row's `NA` is the only
sign of them. A site with a detection always keeps its 1. With one `psi`
for every site, a fit whose search ran occupancy to 1 gives every site a
probability of nearly 1, which says the survey could not tell a missed
species from an absent one.

## Covariates

Each formula is read against the data the fit keeps: the sites with a
visit for `psi`, the visits that were made for `p`. A value where there
is no data, at a site with no visit or at a visit not made, changes
nothing, whatever it is, missing included.

A function of a covariate is worked out from those data alone.
[`unmarked::occu()`](https://ecoverseR.github.io/unmarked/reference/occu.html)
called directly works it out over every cell it is given, so the two can
differ where a covariate holds values at visits not made:

- for [`scale()`](https://rdrr.io/r/base/scale.html) and
  [`poly()`](https://rdrr.io/r/stats/poly.html) the fitted model is the
  same and only the coefficients differ;

- for a term whose shape is set by the data, such as a split at the
  median or a spline's knots, the model is the one the kept data define.

[predict()](https://newgraphenvironment.github.io/peek/reference/pk_fit.md)
carries [`scale()`](https://rdrr.io/r/base/scale.html),
[`poly()`](https://rdrr.io/r/stats/poly.html) and splines to new values.
An expression that takes a summary of the covariate itself, such as
`I(x > median(x))`, is worked out again from the new values, as in any R
model: give it the cut-off as a number.

Wherever a formula gives two or more columns, an intercept included, the
search is made on columns built from them that are on one scale and do
not move together, held to a tighter tolerance than unmarked's default,
and the coefficients and their intervals are then given for the formula
as written. So with an intercept in the formula the units of a covariate
do not change the fit, and `~ x + I(x^2)` with `x` far from zero is the
fit `~ poly(x, 2)` gives:
[predict()](https://newgraphenvironment.github.io/peek/reference/pk_fit.md)
says the same from either. Its coefficients are still those of `x` and
of its square, which move together: each has a wide interval and none
can be read alone. Where a coefficient is what is wanted, centre the
covariate before squaring it, or write `poly(x, 2)`.

Four kinds of formula are searched as written. The tolerance is the
whole fit's, so such a formula keeps unmarked's own only where the other
formula is searched as written too. An intercept alone, `~ 1`, which
such columns would leave as it is. One with a single column and no
intercept, such as `~ 0 + x`, which no such columns change; with `x`
near 30, the fits measured came within 0.001 in log-likelihood of the
same model with `x` divided by 30. One whose columns repeat one another,
such as a covariate beside a multiple of it: no search can tell them
apart, and the fit fails its `hessian` check. And one with a covariate
whose spread is a tiny share of its distance from zero, beside its
square: the two are then the same column to within R's tolerance, and
every fit measured at a spread of 1e-4 of the mean failed the same
check. Centre such a covariate.

An offset and a random-effect term (`(1 | g)`) are refused.

## Starting values

The model is fitted twice, once from unmarked's default starting values
and once from values taken from the data (the share of sites with a
detection, and the detection rate at those sites), and the fit from the
default is kept unless the other has a log-likelihood more than 0.001
higher. From the default alone the optimiser can stop at `psi` = 1 and
report that it converged. `fit$convergence$start` says which start the
kept fit came from.

## References

MacKenzie, D. I., Nichols, J. D., Lachman, G. B., Droege, S., Royle, J.
A. and Langtimm, C. A. (2002). Estimating site occupancy rates when
detection probabilities are less than one. *Ecology* 83, 2248-2255.
[doi:10.1890/0012-9658(2002)083\[2248:ESORWD\]2.0.CO;2](https://doi.org/10.1890/0012-9658%282002%29083%5B2248%3AESORWD%5D2.0.CO%3B2)

MacKenzie, D. I. and Royle, J. A. (2005). Designing occupancy studies:
general advice and allocating survey effort. *Journal of Applied
Ecology* 42, 1105-1114.
[doi:10.1111/j.1365-2664.2005.01098.x](https://doi.org/10.1111/j.1365-2664.2005.01098.x)

Kellner, K. F., Smith, A. D., Royle, J. A., Kery, M., Belant, J. L. and
Chandler, R. B. (2023). The unmarked R package: Twelve years of advances
in occurrence and abundance modelling in ecology. *Methods in Ecology
and Evolution* 14, 1408-1415.
[doi:10.1111/2041-210X.14123](https://doi.org/10.1111/2041-210X.14123)

## See also

[`pk_sim_occupancy()`](https://newgraphenvironment.github.io/peek/reference/pk_sim_occupancy.md)
to draw a survey from known values;
[pk_fit](https://newgraphenvironment.github.io/peek/reference/pk_fit.md)
for the object returned.

## Examples

``` r
# 100 sites visited 5 times; the species is at 6 sites in 10 and seen on 3 visits in 10
set.seed(1)
y <- pk_sim_occupancy(n_site = 100, n_visit = 5, psi = 0.6, p = 0.3)
mean(rowSums(y) > 0) # the share of sites with a detection understates occupancy
#> [1] 0.45

fit <- pk_fit_occupancy(y, nsim = 0)
fit$estimates
#>   parameter  estimate         se     lower     upper
#> 1       psi 0.5366386 0.06541619 0.4088299 0.6598083
#> 2         p 0.3056060 0.03704430 0.2381442 0.3825817

# was it here? Each site with no detection, after its five empty visits
head(fit$states$site[!fit$states$site$detected, ], 3)
#>   site detected  estimate         se      lower     upper
#> 1    1    FALSE 0.1575248 0.05927363 0.07228183 0.3097331
#> 2    2    FALSE 0.1575248 0.05927363 0.07228183 0.3097331
#> 4    4    FALSE 0.1575248 0.05927363 0.07228183 0.3097331

# a site with no visit is left out: put the fitted values back beside the sites passed in
sites <- data.frame(elevation = runif(100, 200, 1200))
y[3, ] <- NA
fit <- suppressWarnings(pk_fit_occupancy(y, psi = ~elevation, site = sites, nsim = 0))
psi <- rep(NA_real_, nrow(y))
psi[fit$states$site$site] <- fit$fitted$psi
head(cbind(sites, psi), 4)
#>   elevation       psi
#> 1 1014.2518 0.5114388
#> 2 1128.7772 0.5056567
#> 3  347.4810        NA
#> 4  949.8217 0.5146904

# detection that depends on the days a camera worked in each week
days <- matrix(sample(1:7, 500, replace = TRUE), 100, 5)
y <- pk_sim_occupancy(100, 5, psi = 0.6, p = plogis(-2 + 0.35 * days))
fit <- pk_fit_occupancy(y, p = ~days, visit = list(days = days), nsim = 0)
predict(fit, data.frame(days = c(1, 7)), parameter = "p")
#>   days  estimate         se      lower     upper
#> 1    1 0.1574894 0.03772058 0.09671988 0.2460404
#> 2    7 0.5804809 0.05733205 0.46588252 0.6870100
```
