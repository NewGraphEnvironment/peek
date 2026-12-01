# The fit object: its tables, and predictions from it

Every `pk_fit_*()` function returns an object of class `pk_fit`. The
tables made from a fit are parts of it, so there is nothing more to call
to read a result:

## Usage

``` r
# S3 method for class 'pk_fit'
predict(object, newdata = NULL, parameter = NULL, level = object$level, ...)

# S3 method for class 'pk_fit'
print(x, ...)
```

## Arguments

- object, x:

  A fit returned by a `pk_fit_*()` function.

- newdata:

  A data frame with a column for each covariate the parameter's formula
  uses, one row per prediction. Left out, the parameter's row of
  `fit$estimates` is returned.

- parameter:

  Which parameter to predict, for example `"psi"` or `"p"`. Default: the
  first the fit has.

- level:

  The level of the interval. Default: the level the fit was made with.

- ...:

  Not used.

## Value

[`predict()`](https://rdrr.io/r/stats/predict.html) returns a data
frame: the covariate columns of `newdata` that were used, then
`estimate`, `se`, `lower` and `upper` on the probability scale.
[`print()`](https://rdrr.io/r/base/print.html) returns the fit,
invisibly.

## Details

- `fit$estimates`: one row per parameter on the probability scale, with
  its standard error and interval. A model that estimates a count adds
  its rows on the count's own scale, such as the abundance at each site
  of
  [`pk_fit_removal()`](https://newgraphenvironment.github.io/peek/reference/pk_fit_removal.md)
  or the species of
  [`pk_fit_richness()`](https://newgraphenvironment.github.io/peek/reference/pk_fit_richness.md).
  Where a parameter has covariates, the row is its value at the mean of
  each column of the design: the mean of the fitted logits, carried back
  to a probability. That is not the mean over sites or visits, and for a
  factor it is a value no level has. Use
  [`predict()`](https://rdrr.io/r/stats/predict.html) for the value at
  covariates you choose.

- `fit$coefficients`: one row per coefficient on the logit scale.

- `fit$diagnostics`: one row per check, with the value it found, the
  limit it was held to and whether it passed. A check that fails is part
  of the result, and a check that was not run is a row that says so. A
  pass means the check did not flag the fit against its limit. It does
  not say an estimate is sound: a survey too small for the model can
  pass every check and still give an estimate that runs high.

- `fit$loglik` and `fit$aic`: the log-likelihood and Akaike's
  information criterion, for comparing fits of different formulas to the
  same data. A fit with no likelihood, such as
  [`pk_fit_overlap()`](https://newgraphenvironment.github.io/peek/reference/pk_fit_overlap.md)'s
  or
  [`pk_fit_richness()`](https://newgraphenvironment.github.io/peek/reference/pk_fit_richness.md)'s,
  has `NA` for both.

- `fit$states`: a list with one table for each state the model cannot
  see and sums out, such as whether a site holds the species. A table
  has one row per unit, with the probability of the state given that
  unit's data (`estimate`) and its `se`, `lower` and `upper`. A unit
  whose data settle its state has 1, with no uncertainty. Each model's
  page says which tables it has.

[`predict()`](https://rdrr.io/r/stats/predict.html) returns the same
kind of table for covariate values you choose, for a parameter that has
a formula. A fit with none, such as
[`pk_fit_overlap()`](https://newgraphenvironment.github.io/peek/reference/pk_fit_overlap.md)'s
or
[`pk_fit_richness()`](https://newgraphenvironment.github.io/peek/reference/pk_fit_richness.md)'s,
has nothing to predict, and
[`predict()`](https://rdrr.io/r/stats/predict.html) says so.

The interval of a probability fitted by likelihood is a Wald interval
taken on the logit scale, so it stays inside 0 and 1; a model that takes
an interval another way says so on its own page. A standard error that
could not be computed gives an estimate with no interval. So does an
estimate the boundary check flags
([`pk_diag_boundary()`](https://newgraphenvironment.github.io/peek/reference/pk_diag_boundary.md)):
it comes back with `NA` for `se`, `lower` and `upper`, in
`fit$estimates` and from
[`predict()`](https://rdrr.io/r/stats/predict.html), because what a fit
returns at a boundary is where its search stopped.
[`predict()`](https://rdrr.io/r/stats/predict.html) holds each value it
returns to the same rule: one within the check's distance of 0 or 1
whose interval, at the level asked for, would reach past one half has no
interval. `fit$coefficients` keeps what the search returned. The tables
of `fit$states` are held to it too. Where the `boundary` row of a
parameter a unit's state is computed from fails, the unit, if its state
is estimated, has no interval. In any other fit such a unit has none
where its probability, or a fitted value it is computed from, is itself
stuck, or where no standard error could be computed. A unit whose data
settle its state keeps what it has.

## Examples

``` r
set.seed(1)
site <- data.frame(elev = rnorm(150))
y <- pk_sim_occupancy(150, n_visit = 5, psi = plogis(0.2 + 1 * site$elev), p = 0.4)
fit <- pk_fit_occupancy(y, psi = ~elev, site = site, nsim = 0)

fit$estimates
#>   parameter  estimate         se     lower     upper
#> 1       psi 0.5134947 0.04656826 0.4227822 0.6033269
#> 2         p 0.4244344 0.02904012 0.3687489 0.4821067
fit$coefficients
#>   parameter        term    estimate        se      lower       upper
#> 1       psi (Intercept)  0.03927397 0.1861515 -0.3255763  0.40412421
#> 2       psi        elev  0.67627883 0.2203130  0.2444732  1.10808445
#> 3         p (Intercept) -0.30459591 0.1188757 -0.5375880 -0.07160386

# occupancy one standard deviation below the mean elevation, at it, and above it
predict(fit, data.frame(elev = c(-1, 0, 1)))
#>   elev  estimate         se     lower     upper
#> 1   -1 0.3459239 0.06393276 0.2331128 0.4792139
#> 2    0 0.5098172 0.04651993 0.4193174 0.5996781
#> 3    1 0.6716270 0.06487855 0.5346894 0.7845066
```
