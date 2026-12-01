# Check that a fit converged

Three checks on the optimiser behind a fit. A fit that fails one has
estimates that should not be read as they stand: the optimiser stopped
early, or the data do not hold enough to pin an estimate down.

## Usage

``` r
pk_diag_convergence(fit)
```

## Arguments

- fit:

  A fit returned by a `pk_fit_*()` function.

## Value

A data frame with one row per check and the columns of
`fit$diagnostics`: `check`, `parameter`, `value`, `limit`, `pass` and
`note`. Anything the optimiser warned of is in the first row's `note`.

## Details

- `optimiser`: the optimiser's own convergence code, which is 0 when it
  converged.

- `hessian`: the smallest eigenvalue of the Hessian of the negative
  log-likelihood at the estimates. It must be above `1e-6`. At or below
  that, the likelihood is flat in some direction, and a standard error
  on the logit scale would be in the hundreds or more. For
  [`pk_fit_occupancy()`](https://newgraphenvironment.github.io/peek/reference/pk_fit_occupancy.md)
  and
  [`pk_fit_multiscale()`](https://newgraphenvironment.github.io/peek/reference/pk_fit_multiscale.md)
  it is the Hessian of the coefficients the fit searched on. Where a
  formula gives two or more columns those are of columns on one scale
  that do not move together, so there the check does not turn on the
  units of a covariate; see "Covariates" on either page for the formulas
  searched as written.

- `standard_errors`: the number of coefficients whose standard error is
  missing or not finite, which must be 0.

A fit that searched for nothing has no optimiser to check:
[`pk_fit_overlap()`](https://newgraphenvironment.github.io/peek/reference/pk_fit_overlap.md)
computes its estimate from the data directly. Its three rows are there,
not run, and each `note` says why. A fit whose optimiser cannot answer a
check has that row not run, and its `note` says why:
[`pk_fit_removal()`](https://newgraphenvironment.github.io/peek/reference/pk_fit_removal.md)
searches with
[`stats::optimize()`](https://rdrr.io/r/stats/optimize.html), which
returns no convergence code, so its `optimiser` row is not run, and its
other two rows read the fit as for any other.

## See also

[`pk_diag_boundary()`](https://newgraphenvironment.github.io/peek/reference/pk_diag_boundary.md),
[`pk_diag_sample()`](https://newgraphenvironment.github.io/peek/reference/pk_diag_sample.md),
[`pk_diag_gof()`](https://newgraphenvironment.github.io/peek/reference/pk_diag_gof.md)

## Examples

``` r
set.seed(1)
fit <- pk_fit_occupancy(pk_sim_occupancy(100, 5, psi = 0.6, p = 0.3), nsim = 0)
pk_diag_convergence(fit)
#>             check parameter    value limit pass note
#> 1       optimiser      <NA>  0.00000 0e+00 TRUE     
#> 2         hessian      <NA> 12.95046 1e-06 TRUE     
#> 3 standard_errors      <NA>  0.00000 0e+00 TRUE     

# every visit a detection: nothing in the data separates psi from p
pk_diag_convergence(pk_fit_occupancy(matrix(1L, 20, 4), nsim = 0))
#>             check parameter value limit  pass
#> 1       optimiser      <NA>     0 0e+00  TRUE
#> 2         hessian      <NA>     0 1e-06 FALSE
#> 3 standard_errors      <NA>     2 0e+00 FALSE
#>                                                                            note
#> 1 Hessian is singular. Try providing starting values or using fewer covariates.
#> 2                                                                              
#> 3                                                                              
```
