# Simulate a multi-scale occupancy survey from known values

Draws a survey with two levels of repeats, such as water samples at a
site and PCR replicates of each sample, where the truth is known: which
sites hold the species, which samples hold its DNA, and how likely one
replicate is to show it. Fit the result with
[`pk_fit_multiscale()`](https://newgraphenvironment.github.io/peek/reference/pk_fit_multiscale.md)
to see how close a fit comes to the values you put in, for a design like
your own.

## Usage

``` r
pk_sim_multiscale(n_site, n_sample, n_replicate, psi, theta, p, missing = 0)
```

## Arguments

- n_site:

  Number of sites.

- n_sample:

  Number of samples at each site. One value, or one per site: a site
  with fewer than the most has `NA` in the samples it did not take.

- n_replicate:

  Number of replicates of each sample.

- psi:

  Probability that a site holds the species. One value, or one per site.

- theta:

  Probability that a sample holds the species' DNA at a site that holds
  the species. One value, one per site, or a sites x samples matrix. A
  vector is read as one value per site.

- p:

  Probability that a replicate is positive in a sample that holds the
  DNA. One value, one per replicate, or a sites x samples x replicates
  array. A vector is read as one value per replicate.

- missing:

  Probability that a replicate was not run, so its cell is `NA`. Default
  0.

## Value

An integer array with one row per site, one column per sample and one
slice per replicate: 1 for a positive, 0 for none, `NA` for a replicate
not run or a sample not taken. Its `truth` attribute is a list of the
values the survey was drawn from: `psi` (one per site), `theta` (sites x
samples), `p` (sites x samples x replicates), `z` (one per site, 1 where
the species was present) and `a` (sites x samples, 1 where the sample
held its DNA; a sample a site did not take has a draw too, which nothing
in the survey shows).

## Details

A site holds the species with probability `psi`. At a site that holds
it, each sample holds its DNA with probability `theta`; at a site that
does not, no sample does. Each replicate of a sample that holds the DNA
is positive with probability `p`; a replicate of a sample that does not
is never positive. A "sample" is whatever was repeated at the site, and
a "replicate" whatever was repeated within it.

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

[`pk_fit_multiscale()`](https://newgraphenvironment.github.io/peek/reference/pk_fit_multiscale.md)

## Examples

``` r
set.seed(1)
y <- pk_sim_multiscale(6, n_sample = 3, n_replicate = 2, psi = 0.6, theta = 0.7, p = 0.8)
y[, , 1] # the first replicate of every sample
#>      [,1] [,2] [,3]
#> [1,]    0    1    1
#> [2,]    1    1    0
#> [3,]    1    0    0
#> [4,]    0    0    0
#> [5,]    0    0    0
#> [6,]    0    0    0

# the sites that held the species, and the samples that held its DNA
attr(y, "truth")$z
#> [1] 1 1 1 0 1 0
attr(y, "truth")$a
#>      [,1] [,2] [,3]
#> [1,]    0    1    1
#> [2,]    1    1    0
#> [3,]    1    0    0
#> [4,]    0    0    0
#> [5,]    1    0    1
#> [6,]    0    0    0

# sites sampled once, three times and five times
y <- pk_sim_multiscale(3, n_sample = c(1, 3, 5), n_replicate = 2, psi = 0.6, theta = 0.7, p = 0.8)
apply(!is.na(y), c(1, 2), all)
#>      [,1]  [,2]  [,3]  [,4]  [,5]
#> [1,] TRUE FALSE FALSE FALSE FALSE
#> [2,] TRUE  TRUE  TRUE FALSE FALSE
#> [3,] TRUE  TRUE  TRUE  TRUE  TRUE
```
