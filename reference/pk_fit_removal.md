# Fit a removal model to catches from repeated passes

Estimates how many fish were at each site (`N`) and the probability that
one pass catches a fish that is still there (`p`), from the number
caught on each of two or more passes. Electrofishing passes through a
reach closed by stop nets are the case it was written for: each pass
takes fish out, so the catch falls from pass to pass, and how fast it
falls says how many were missed.

## Usage

``` r
pk_fit_removal(y, level = 0.95, nsim = 199)
```

## Arguments

- y:

  A sites x passes matrix of whole numbers: the fish caught on each pass
  at each site. Every site needs a catch, 0 included, for every pass.
  Row names, if any, name the sites in `fit$estimates`.

- level:

  The level of the intervals. Default 0.95.

- nsim:

  Number of simulated surveys for the goodness-of-fit check.
  Default 199. 0 skips it, and its row says so.

## Value

A fit of class `pk_fit` (see
[pk_fit](https://newgraphenvironment.github.io/peek/reference/pk_fit.md)).
`fit$estimates` has a row for `p` and one for `N` at each site, with a
`site` column; `fit$coefficients` the logit of `p`; `fit$fitted$N` the
abundance at each site and `fit$fitted$pi` the probability that a fish
is caught on each pass; `fit$n` the sites, the passes and the fish
caught.

## Details

The model is the multinomial removal model across sites (Royle 2004;
Dorazio et al. 2005): one capture probability shared by every site and
every pass, and the fish at each site closed to coming and going during
the passes. It is fitted by maximum likelihood, from the likelihood of
each site's catches given its total catch, which is the part of the
model that carries `p`. Abundance at a site is then its total catch
divided by the probability that a fish is caught on one of the passes,
`1 - (1 - p)^K` for `K` passes. On one site with two or three passes
this is the estimate the FSA package calls Seber's; Hedger et al. (2013,
Table 1) give its closed form for three passes and credit the method to
Seber and Le Cren (1967), who give the variance of the two-catch
estimate.

Sharing one `p` is what lets a site whose catch did not fall still be
fitted: its abundance is read with the `p` the other sites show. A
capture probability that falls from pass to pass breaks the model, and
the abundance then comes out low (Peterson et al. 2004).

## Abundance and its interval

`fit$estimates` has a row for `p`, then one row for `N` at each site, in
the order of the rows of `y`, with the site named in its `site` column.
The interval for `p` is a Wald interval on the logit scale. The interval
for `N` takes the log of the fish not caught (`N` less the catch) as
normal, as Chao (1987) does, then is carried back and widened to whole
fish, so it never falls below the fish caught and can hold "every fish
was caught". Its standard error takes in both the chance that some fish
were missed and the uncertainty in `p`, moved to the chance of being
caught by the delta method. A site where no fish were caught has an
abundance of 0 and no interval.

## Diagnostics

`fit$diagnostics` has one row per check. `pass` is `FALSE` where a check
failed and `NA` where it was not run. Nothing is dropped and nothing
stops the fit: a failed check is part of the result.

Two rows say whether the catches can inform the estimates.
`sites_with_catch` needs a fish caught somewhere. `catch_declines` reads
the mean pass on which the fish were caught, over every site: where it
is not below the middle pass, the catch did not fall, the likelihood has
its maximum at `p` = 0, and every abundance is where the search stopped.
Its note counts the sites whose catch did not fall and the sites that
caught none.

An estimate the boundary check flags at 0 or 1 is returned with no
standard error and no interval: see
[`pk_diag_boundary()`](https://newgraphenvironment.github.io/peek/reference/pk_diag_boundary.md).
Every abundance is computed from `p`, so when `p` is flagged the `N`
rows lose their intervals too.

Two rows check the fit by simulation
([`pk_diag_gof()`](https://newgraphenvironment.github.io/peek/reference/pk_diag_gof.md)),
both from the same simulated surveys. `gof` compares the catch on each
pass, summed over the sites, with what the fit expects: it sees a
capture probability that falls from pass to pass, now and then.
`gof_sites` makes the same comparison site by site, each site's catch
shared among its passes as the fit expects, and sums it: it sees a
capture probability that differs among sites, which the summed catch
hides. Neither is run where the catch did not fall, at any number of
passes, since there is then no fitted abundance to simulate from. With
two passes where the catch fell, `gof` is not run, since the model then
fits the summed catch exactly, and `gof_sites` is. Each row says why it
was not run.

## References

Royle, J. A. (2004). Generalized estimators of avian abundance from
count survey data. *Animal Biodiversity and Conservation* 27, 375-386.
[doi:10.32800/abc.2004.27.0375](https://doi.org/10.32800/abc.2004.27.0375)

Chao, A. (1987). Estimating the population size for capture-recapture
data with unequal catchability. *Biometrics* 43, 783-791.
[doi:10.2307/2531532](https://doi.org/10.2307/2531532)

Dorazio, R. M., Jelks, H. L. and Jordan, F. (2005). Improving
removal-based estimates of abundance by sampling a population of
spatially distinct subpopulations. *Biometrics* 61, 1093-1101.
[doi:10.1111/j.1541-0420.2005.00360.x](https://doi.org/10.1111/j.1541-0420.2005.00360.x)

Hedger, R. D., de Eyto, E., Dillane, M., Diserud, O. H., Hindar, K.,
McGinnity, P., Poole, R. and Rogan, G. (2013). Improving abundance
estimates from electrofishing removal sampling. *Fisheries Research*
137, 104-115.
[doi:10.1016/j.fishres.2012.09.015](https://doi.org/10.1016/j.fishres.2012.09.015)

Peterson, J. T., Thurow, R. F. and Guzevich, J. W. (2004). An evaluation
of multipass electrofishing for estimating the abundance of
stream-dwelling salmonids. *Transactions of the American Fisheries
Society* 133, 462-475.
[doi:10.1577/03-044](https://doi.org/10.1577/03-044)

## See also

[`pk_sim_removal()`](https://newgraphenvironment.github.io/peek/reference/pk_sim_removal.md)
to draw a survey from known values;
[pk_fit](https://newgraphenvironment.github.io/peek/reference/pk_fit.md)
for the object returned;
[`pk_history_build()`](https://newgraphenvironment.github.io/peek/reference/pk_history_build.md)
with `count = TRUE` to build `y` from records.

## Examples

``` r
set.seed(1)
y <- pk_sim_removal(20, n_pass = 3, n_fish = 40, p = 0.5)
fit <- pk_fit_removal(y, nsim = 0)
fit
#> <pk_fit> removal, fitted with peek 0.10.0
#> 20 sites, 3 passes, 702 fish
#> 
#> Estimates (95% interval):
#>  parameter site estimate    se  lower  upper
#>          p <NA>    0.518 0.025  0.468  0.567
#>          N    1   42.808 2.478 39.000 51.000
#>          N    2   39.428 2.367 36.000 47.000
#>          N    3   41.681 2.441 38.000 50.000
#>          N    4   39.428 2.367 36.000 47.000
#>          N    5   38.302 2.329 35.000 46.000
#>          N    6   41.681 2.441 38.000 50.000
#>          N    7   34.922 2.214 32.000 42.000
#>          N    8   39.428 2.367 36.000 47.000
#>          N    9   41.681 2.441 38.000 50.000
#>          N   10   38.302 2.329 35.000 46.000
#>          N   11   38.302 2.329 35.000 46.000
#>          N   12   40.555 2.405 37.000 49.000
#>          N   13   39.428 2.367 36.000 47.000
#>          N   14   36.049 2.253 33.000 44.000
#>          N   15   39.428 2.367 36.000 47.000
#>          N   16   38.302 2.329 35.000 46.000
#>          N   17   40.555 2.405 37.000 49.000
#>          N   18   40.555 2.405 37.000 49.000
#>          N   19   40.555 2.405 37.000 49.000
#>          N   20   39.428 2.367 36.000 47.000
#> 
#> Diagnostics:
#>  check            parameter value limit pass   
#>  optimiser                           0  not run
#>  hessian                    97.5  1e-06 yes    
#>  standard_errors               0     0  yes    
#>  boundary         p         0.482 0.01  yes    
#>  sites_with_catch             20     1  yes    
#>  catch_declines             1.55     2  yes    
#>  gof                              0.05  not run
#>  gof_sites                        0.05  not run
#>   optimiser: not run: stats::optimize() returns no convergence code
#>   catch_declines: 0 of 20 sites with a catch caught as many on the last pass as on the first; 0 caught none
#>   gof: not run (nsim = 0)
#>   gof_sites: not run (nsim = 0)
#> 3 checks not run.

# the capture probability, and abundance at the first sites
head(fit$estimates)
#>   parameter site   estimate         se      lower      upper
#> 1         p <NA>  0.5175279 0.02528533  0.4679598  0.5667535
#> 2         N    1 42.8077135 2.47811725 39.0000000 51.0000000
#> 3         N    2 39.4281571 2.36717549 36.0000000 47.0000000
#> 4         N    3 41.6811947 2.44149115 38.0000000 50.0000000
#> 5         N    4 39.4281571 2.36717549 36.0000000 47.0000000
#> 6         N    5 38.3016384 2.32945199 35.0000000 46.0000000

# catches that rise from the first pass to the last cannot be read
y_flat <- matrix(c(5, 6, 7), 10, 3, byrow = TRUE)
fit_flat <- pk_fit_removal(y_flat, nsim = 0)
fit_flat$diagnostics
#>              check parameter        value limit  pass
#> 1        optimiser      <NA>           NA 0e+00    NA
#> 2          hessian      <NA> 4.122327e-08 1e-06 FALSE
#> 3  standard_errors      <NA> 0.000000e+00 0e+00  TRUE
#> 4         boundary         p 2.061182e-09 1e-02 FALSE
#> 5 sites_with_catch      <NA> 1.000000e+01 1e+00  TRUE
#> 6   catch_declines      <NA> 2.111111e+00 2e+00 FALSE
#> 7              gof      <NA>           NA 5e-02    NA
#> 8        gof_sites      <NA>           NA 5e-02    NA
#>                                                                                         note
#> 1                                     not run: stats::optimize() returns no convergence code
#> 2                                                                                           
#> 3                                                                                           
#> 4                                                                                           
#> 5                                                                                           
#> 6 10 of 10 sites with a catch caught as many on the last pass as on the first; 0 caught none
#> 7                                                                         not run (nsim = 0)
#> 8                                                                         not run (nsim = 0)
```
