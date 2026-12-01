# Simulate an occupancy survey from known values

Draws a detection history for a survey where the truth is known: which
sites hold the species, and how likely one visit is to detect it there.
Fit the result with
[`pk_fit_occupancy()`](https://newgraphenvironment.github.io/peek/reference/pk_fit_occupancy.md)
to see how close a fit comes to the values you put in, for a design like
your own.

## Usage

``` r
pk_sim_occupancy(n_site, n_visit, psi, p, missing = 0, turnover = 0)
```

## Arguments

- n_site:

  Number of sites.

- n_visit:

  Number of visits to each site.

- psi:

  Probability that a site holds the species. One value, or one per site.

- p:

  Probability that a visit detects the species where it is present. One
  value, one per visit, or a sites x visits matrix. A vector is read as
  one value per visit.

- missing:

  Probability that a visit was not made, so its cell is `NA`. Default 0.

- turnover:

  Probability that a site's state is drawn again before each visit after
  the first. Default 0, which is closure.

## Value

An integer matrix with one row per site and one column per visit: 1 for
a detection, 0 for none, `NA` for a visit not made. Its `truth`
attribute is a list of the values the survey was drawn from: `psi` (one
per site), `p` and `z` (sites x visits, `z` being 1 where the species
was present at that visit) and `turnover`.

## Details

A site holds the species with probability `psi`. At a site that holds
it, each visit detects it with probability `p`; at a site that does not,
nothing is detected. A "visit" is whatever was repeated: a week of
camera days, an electrofishing pass, a PCR replicate.

The model a fit assumes is that a site's state does not change between
visits (closure). `turnover` breaks that on purpose: before each visit
after the first, a site's state is drawn again with that probability.
Occupancy at any one visit is still `psi`, but more sites are used at
some point in the survey than are occupied at once. A fit that assumes
closure then estimates neither number: in simulation it lands between
the two.

## References

MacKenzie, D. I., Nichols, J. D., Lachman, G. B., Droege, S., Royle, J.
A. and Langtimm, C. A. (2002). Estimating site occupancy rates when
detection probabilities are less than one. *Ecology* 83, 2248-2255.
[doi:10.1890/0012-9658(2002)083\[2248:ESORWD\]2.0.CO;2](https://doi.org/10.1890/0012-9658%282002%29083%5B2248%3AESORWD%5D2.0.CO%3B2)

Rota, C. T., Fletcher, R. J., Jr., Dorazio, R. M. and Betts, M. G.
(2009). Occupancy estimation and the closure assumption. *Journal of
Applied Ecology* 46, 1173-1181.
[doi:10.1111/j.1365-2664.2009.01734.x](https://doi.org/10.1111/j.1365-2664.2009.01734.x)

## See also

[`pk_fit_occupancy()`](https://newgraphenvironment.github.io/peek/reference/pk_fit_occupancy.md)

## Examples

``` r
set.seed(1)
y <- pk_sim_occupancy(n_site = 8, n_visit = 4, psi = 0.6, p = 0.4)
y
#>      [,1] [,2] [,3] [,4]
#> [1,]    1    1    0    0
#> [2,]    0    1    0    0
#> [3,]    0    0    0    1
#> [4,]    0    0    0    0
#> [5,]    1    1    1    1
#> [6,]    0    0    0    0
#> [7,]    0    0    0    0
#> [8,]    0    0    0    0
#> attr(,"truth")
#> attr(,"truth")$psi
#> [1] 0.6 0.6 0.6 0.6 0.6 0.6 0.6 0.6
#> 
#> attr(,"truth")$p
#>      [,1] [,2] [,3] [,4]
#> [1,]  0.4  0.4  0.4  0.4
#> [2,]  0.4  0.4  0.4  0.4
#> [3,]  0.4  0.4  0.4  0.4
#> [4,]  0.4  0.4  0.4  0.4
#> [5,]  0.4  0.4  0.4  0.4
#> [6,]  0.4  0.4  0.4  0.4
#> [7,]  0.4  0.4  0.4  0.4
#> [8,]  0.4  0.4  0.4  0.4
#> 
#> attr(,"truth")$z
#>      [,1] [,2] [,3] [,4]
#> [1,]    1    1    1    1
#> [2,]    1    1    1    1
#> [3,]    1    1    1    1
#> [4,]    0    0    0    0
#> [5,]    1    1    1    1
#> [6,]    0    0    0    0
#> [7,]    0    0    0    0
#> [8,]    0    0    0    0
#> 
#> attr(,"truth")$turnover
#> [1] 0
#> 

# the sites that held the species, including those where it was never detected
attr(y, "truth")$z[, 1]
#> [1] 1 1 1 0 1 0 0 0

# detection that falls from one electrofishing pass to the next
y <- pk_sim_occupancy(n_site = 100, n_visit = 3, psi = 0.7, p = c(0.6, 0.4, 0.25))
colMeans(y)
#> [1] 0.43 0.25 0.24
```
