# Simulate a removal survey from known values

Draws a removal survey, such as electrofishing passes through a reach
closed by stop nets, where the truth is known: how many fish each site
held, and how likely one pass is to catch a fish still there. Fit the
result with
[`pk_fit_removal()`](https://newgraphenvironment.github.io/peek/reference/pk_fit_removal.md)
to see how close a fit comes to the values you put in, for a design like
your own.

## Usage

``` r
pk_sim_removal(n_site, n_pass, n_fish, p)
```

## Arguments

- n_site:

  Number of sites.

- n_pass:

  Number of passes at each site.

- n_fish:

  Number of fish at each site: one whole number, or one per site.

- p:

  Probability that a pass catches a fish that is still there. One value,
  or one per pass.

## Value

An integer matrix with one row per site and one column per pass: the
number of fish each pass caught. Its `truth` attribute is a list of the
values the survey was drawn from: `N` (one per site) and `p` (one per
pass).

## Details

Each site holds `n_fish` fish. Each pass catches each fish still there
with probability `p`, and a fish caught is removed, so a pass can only
catch what the passes before it left. `p` is one value for every pass,
as the removal model assumes, or one per pass. Peterson et al. (2004)
measured capture falling with each pass in electrofishing surveys of
salmonids, which breaks that assumption.

## References

Royle, J. A. (2004). Generalized estimators of avian abundance from
count survey data. *Animal Biodiversity and Conservation* 27, 375-386.
[doi:10.32800/abc.2004.27.0375](https://doi.org/10.32800/abc.2004.27.0375)

Peterson, J. T., Thurow, R. F. and Guzevich, J. W. (2004). An evaluation
of multipass electrofishing for estimating the abundance of
stream-dwelling salmonids. *Transactions of the American Fisheries
Society* 133, 462-475.
[doi:10.1577/03-044](https://doi.org/10.1577/03-044)

## See also

[`pk_fit_removal()`](https://newgraphenvironment.github.io/peek/reference/pk_fit_removal.md)

## Examples

``` r
set.seed(1)
y <- pk_sim_removal(5, n_pass = 3, n_fish = 40, p = 0.5)
y
#>      [,1] [,2] [,3]
#> [1,]   18   14    3
#> [2,]   19   14    2
#> [3,]   21   10    5
#> [4,]   24    9    3
#> [5,]   17    8    9
#> attr(,"truth")
#> attr(,"truth")$N
#> [1] 40 40 40 40 40
#> 
#> attr(,"truth")$p
#> [1] 0.5 0.5 0.5
#> 

# the fish each site held, and the catch each pass was drawn with
attr(y, "truth")
#> $N
#> [1] 40 40 40 40 40
#> 
#> $p
#> [1] 0.5 0.5 0.5
#> 

# a capture probability that falls from pass to pass
pk_sim_removal(5, n_pass = 3, n_fish = 40, p = c(0.6, 0.45, 0.3))
#>      [,1] [,2] [,3]
#> [1,]   24   10    1
#> [2,]   22    6    0
#> [3,]   16   12    3
#> [4,]   25    5    5
#> [5,]   22    7    3
#> attr(,"truth")
#> attr(,"truth")$N
#> [1] 40 40 40 40 40
#> 
#> attr(,"truth")$p
#> [1] 0.60 0.45 0.30
#> 
```
