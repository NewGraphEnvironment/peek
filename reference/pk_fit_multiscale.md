# Fit multi-scale occupancy to a survey with two levels of repeats

Estimates the probability that a site holds a species (`psi`), the
probability that a sample taken there holds what detects it, such as its
DNA (`theta`), and the probability that one replicate of such a sample
shows it (`p`). Water samples at a site, each run as several PCR
replicates, are the case it was written for: a sample can miss the
species at a site that holds it, and a PCR can miss DNA that is in the
sample.

## Usage

``` r
pk_fit_multiscale(
  y,
  psi = ~1,
  theta = ~1,
  p = ~1,
  site = NULL,
  sample = NULL,
  replicate = NULL,
  level = 0.95,
  nsim = 199
)
```

## Arguments

- y:

  A sites x samples x replicates array: 1 for a positive, 0 for none,
  `NA` for a replicate not run. A sample with no replicate run was not
  taken.

- psi, theta, p:

  One-sided formulas for occupancy, for a sample holding the species'
  DNA, and for a replicate showing it. Default `~ 1`, one value each.
  `psi` may use columns of `site`; `theta` columns of `site` and members
  of `sample`; `p` those and members of `replicate`.

- site:

  A data frame of site covariates, one row per row of `y`, in the same
  order. Columns the formulas do not use are ignored.

- sample:

  A named list of sample covariates, each a sites x samples matrix. A
  value may be missing only where the sample was not taken. Members the
  formulas do not use are ignored.

- replicate:

  A named list of replicate covariates, each a sites x samples x
  replicates array shaped like `y`. A value may be missing only where
  the replicate was not run. Members the formula for `p` does not use
  are ignored.

- level:

  The level of the intervals. Default 0.95.

- nsim:

  Number of simulated surveys for the goodness-of-fit check.
  Default 199. 0 skips the check, and the diagnostics say it was not
  run.

## Value

A fit of class `pk_fit` (see
[pk_fit](https://newgraphenvironment.github.io/peek/reference/pk_fit.md)).
`fit$estimates` has a row for `psi`, for `theta` and for `p` on the
probability scale, each at the mean of its covariates;
`fit$coefficients` has the logit-scale coefficients; `fit$diagnostics`
has the checks; `fit$states$site` and `fit$states$sample` have, for each
site and each sample taken, the probability that it holds the species or
its DNA. A site with no sample at all is left out, with a warning.
`fit$fitted` holds only the sites that are kept: `psi` has a value for
each, `theta` a row for each and a column for each sample, and `p` a
sites x samples x replicates array, all three in the order of
`fit$states$site$site`, which gives each one's row of `y`.

## Details

The model is the multi-scale occupancy model of Nichols et al. (2008),
used for environmental DNA by Schmidt et al. (2013), fitted by maximum
likelihood. It assumes a site's state does not change between samples,
that samples are independent given the site's state and replicates
independent given the sample's, and that nothing is detected where the
species or its DNA is absent: a positive from contamination is outside
the model. The fit comes back with the checks that say whether it can be
read; see **Diagnostics**.

A "sample" is whatever was repeated at the site and a "replicate"
whatever was repeated within it. Two ways of looking at the same sample,
such as a water sample and a seine haul, are two replicates with a
covariate that says which is which (`p = ~ method`).

## Diagnostics

`fit$diagnostics` has one row per check. `pass` is `FALSE` where a check
failed and `NA` where it was not run. Nothing is dropped and nothing
stops the fit: a failed check is part of the result. A pass means the
check did not flag the fit against its limit, not that the estimates are
sound.

Four rows say whether the survey can inform the three estimates at all:
sites with a positive, sites with two or more samples
(`sites_resampled`), samples with two or more replicates
(`samples_replicated`), and replicates that were not positive. With one
sample a site, `psi` and `theta` cannot be told apart: only their
product is estimated. With one replicate a sample, `theta` and `p`
cannot.

An estimate the boundary check flags at 0 or 1 is returned with no
standard error and no interval: see
[`pk_diag_boundary()`](https://newgraphenvironment.github.io/peek/reference/pk_diag_boundary.md).

The goodness-of-fit check takes the replicates that were not run as
fixed before the survey began. Where no sample had a replicate run after
its first positive, and some sample had one left, as when a laboratory
stops at a positive, its row says it was not run: see
[`pk_diag_gof()`](https://newgraphenvironment.github.io/peek/reference/pk_diag_gof.md).
The estimates do not need that assumption. The likelihood is of the
replicates that were run, and stopping on what earlier replicates showed
does not change it. Only that pattern is read: replicates run in
batches, with the next batch run only where the first showed nothing,
keep a check that runs, and it can fail a survey the model fits.

The check does not see DNA that is likelier in some sites' samples than
in others' where the fit gives every site one `theta`. Its statistic
counts the samples with each number of positive replicates over all the
sites together, so which site a sample came from is not in it. That was
measured on surveys with the same number of samples at every site and of
replicates in every sample, which failed the check no more often than
surveys the model fits (see
[`pk_diag_gof()`](https://newgraphenvironment.github.io/peek/reference/pk_diag_gof.md)
and the multi-scale occupancy article).

## Was it here?

The fit sums out two things nobody saw: whether each site holds the
species, and whether each sample holds its DNA. `fit$states` gives each
back, given what the survey showed.

`fit$states$site` has one row per site, with `detected` and the
probability (`estimate`) that the site holds the species. At a site with
a positive that is 1. At a site with none it is lower than `psi`, and
lower still with each empty sample. `site` is the row of `y`, so a site
with no sample, which is left out, is a gap in it.

`fit$states$sample` has one row per sample taken, by `site` and `sample`
(the row and column of `y`), with `detected` and the probability that
the sample held the DNA. In a sample with a positive that is 1. In an
empty sample at a site with a positive elsewhere it is

`theta * prod(1 - p) / (theta * prod(1 - p) + 1 - theta)`

over the replicates run, from the fitted `theta` and `p`: lower than
`theta`, and lower still with each empty replicate. In an empty sample
at a site with no positive it is that times the probability that the
site holds the species at all.

Each interval is a Wald interval on the logit scale, from the
uncertainty in every coefficient. At a boundary the tables follow the
estimates. A state that is estimated has no standard error or interval
where the `boundary` row of a parameter it is computed from fails in
`fit$diagnostics`, where its probability or a fitted value it is
computed from is itself stuck at 0 or 1 (see
[`pk_diag_boundary()`](https://newgraphenvironment.github.io/peek/reference/pk_diag_boundary.md)),
or where the fit has no covariance to take one from. An empty sample at
a site with a positive is computed from `theta` and `p` alone, so it
keeps its interval when only occupancy is at a boundary. A site or a
sample with a positive always keeps its 1.

## Covariates

Each formula is read against the data the fit keeps: the sites with a
sample for `psi`, the samples with a replicate that was run for `theta`,
the replicates that were run for `p`. A value where there is no data
changes nothing, whatever it is, missing included. A function of a
covariate, such as [`scale()`](https://rdrr.io/r/base/scale.html) or
[`poly()`](https://rdrr.io/r/stats/poly.html), is worked out from those
data alone, and
[predict()](https://newgraphenvironment.github.io/peek/reference/pk_fit.md)
carries it to new values.

Wherever a formula gives two or more columns, an intercept included, the
search is made on columns built from them that are on one scale and do
not move together, and the coefficients and their intervals are then
given for the formula as written. So with an intercept in the formula
the units of a covariate do not change the fit, and `~ x + I(x^2)` with
`x` far from zero is the fit `~ poly(x, 2)` gives:
[predict()](https://newgraphenvironment.github.io/peek/reference/pk_fit.md)
says the same from either. Its coefficients are still those of `x` and
of its square, which move together: each has a wide interval and none
can be read alone. Where a coefficient is what is wanted, centre the
covariate before squaring it, or write `poly(x, 2)`.

Four kinds of formula are searched as written. An intercept alone,
`~ 1`, which such columns would leave as it is. One with a single column
and no intercept, such as `~ 0 + x`: there the units of `x` do matter,
so keep its values near 1. One whose columns repeat one another, such as
a covariate beside a multiple of it: no search can tell them apart, and
the fit fails its `hessian` check. And one with a covariate whose spread
is a tiny share of its distance from zero, beside its square: the two
are then the same column to within R's tolerance, and the fit fails the
same check. Centre such a covariate.

An offset and a random-effect term (`(1 | g)`) are refused.

## Starting values

The model is fitted twice, once from a start of zero for every
coefficient and once from values taken from the data (the share of sites
with a positive, of their samples with one, and of those samples'
replicates that were positive). The fit from zero is kept unless the
other has a log-likelihood more than 0.001 higher.
`fit$convergence$start` says which start the kept fit came from.

## References

Nichols, J. D., Bailey, L. L., O'Connell, A. F., Jr., Talancy, N. W.,
Campbell Grant, E. H., Gilbert, A. T., Annand, E. M., Husband, T. P. and
Hines, J. E. (2008). Multi-scale occupancy estimation and modelling
using multiple detection methods. *Journal of Applied Ecology* 45,
1321-1329.
[doi:10.1111/j.1365-2664.2008.01509.x](https://doi.org/10.1111/j.1365-2664.2008.01509.x)

Schmidt, B. R., Kery, M., Ursenbacher, S., Hyman, O. J. and Collins, J.
P. (2013). Site occupancy models in the analysis of environmental DNA
presence/absence surveys: a case study of an emerging amphibian
pathogen. *Methods in Ecology and Evolution* 4, 646-653.
[doi:10.1111/2041-210X.12052](https://doi.org/10.1111/2041-210X.12052)

## See also

[`pk_sim_multiscale()`](https://newgraphenvironment.github.io/peek/reference/pk_sim_multiscale.md)
to draw a survey from known values;
[pk_fit](https://newgraphenvironment.github.io/peek/reference/pk_fit.md)
for the object returned.

## Examples

``` r
# 80 sites, 3 water samples each, 3 PCR replicates a sample; the species is at half the sites
set.seed(5)
y <- pk_sim_multiscale(n_site = 80, n_sample = 3, n_replicate = 3, psi = 0.5, theta = 0.5, p = 0.6)
mean(apply(y, 1, sum) > 0) # the share of sites with a positive: fewer than hold the species
#> [1] 0.3875

fit <- pk_fit_multiscale(y, nsim = 0)
fit$estimates
#>   parameter  estimate         se     lower     upper
#> 1       psi 0.4874776 0.08080590 0.3353682 0.6419423
#> 2     theta 0.4461587 0.07399461 0.3093594 0.5916303
#> 3         p 0.5683469 0.04892415 0.4710943 0.6606005

# was it here? Sites with no positive, and the samples of the first site with one
head(fit$states$site[!fit$states$site$detected, ], 3)
#>   site detected  estimate         se      lower     upper
#> 1    1    FALSE 0.1632287 0.07932785 0.05881547 0.3784665
#> 2    2    FALSE 0.1632287 0.07932785 0.05881547 0.3784665
#> 4    4    FALSE 0.1632287 0.07932785 0.05881547 0.3784665
found <- fit$states$site$site[fit$states$site$detected][1]
fit$states$sample[fit$states$sample$site == found, ]
#>   site sample detected   estimate         se      lower    upper
#> 7    3      1    FALSE 0.06084777 0.02810034 0.02411796 0.145192
#> 8    3      2    FALSE 0.06084777 0.02810034 0.02411796 0.145192
#> 9    3      3     TRUE 1.00000000 0.00000000 1.00000000 1.000000

# a site with no sample is left out: put the fitted values back beside the sites passed in
sites <- data.frame(depth = runif(80, 0.2, 2))
y[3, , ] <- NA
fit <- suppressWarnings(pk_fit_multiscale(y, psi = ~depth, site = sites, nsim = 0))
psi <- rep(NA_real_, nrow(y))
psi[fit$states$site$site] <- fit$fitted$psi
head(cbind(sites, psi), 4)
#>       depth       psi
#> 1 0.7491628 0.3972918
#> 2 0.7326046 0.3942337
#> 3 0.6031877        NA
#> 4 1.0160265 0.4475294

# DNA that is likelier in a sample the more water was filtered
litres <- matrix(runif(300, 0.5, 2), 60, 5)
y <- pk_sim_multiscale(60, 5, 3, psi = 0.5, theta = plogis(-1 + 1.2 * litres), p = 0.7)
fit <- pk_fit_multiscale(y, theta = ~litres, sample = list(litres = litres), nsim = 0)
predict(fit, data.frame(litres = c(0.5, 2)), parameter = "theta")
#>   litres  estimate         se     lower     upper
#> 1    0.5 0.3362350 0.08068371 0.1996189 0.5071101
#> 2    2.0 0.9222128 0.04113781 0.7939401 0.9733189

# two methods on each sample: a replicate covariate says which
method <- array(rep(c("pcr", "seine"), each = 300), c(60, 5, 2))
y <- pk_sim_multiscale(60, 5, 2, psi = 0.5, theta = 0.6, p = c(0.8, 0.3))
fit <- pk_fit_multiscale(y, p = ~method, replicate = list(method = method), nsim = 0)
predict(fit, data.frame(method = c("pcr", "seine")), parameter = "p")
#>   method  estimate         se     lower     upper
#> 1    pcr 0.7272727 0.06714079 0.5786852 0.8381164
#> 2  seine 0.3106796 0.04559826 0.2289486 0.4062161
```
