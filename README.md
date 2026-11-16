# peek <img src="man/figures/logo.png" align="right" height="139" alt="peek hex sticker" />

<!-- badges: start -->
[![Lifecycle: experimental](https://img.shields.io/badge/lifecycle-experimental-orange.svg)](https://lifecycle.r-lib.org/articles/stages.html#experimental)
<!-- badges: end -->

> Turns detection records from any survey into what was there and how often it was missed

Camera traps, electrofishing passes and environmental DNA samples all miss some of what is
present, so a species that was not detected is not a species that was absent. Monitoring that
informs a conservation or restoration decision has to say where a species occurs and how sure
that is. peek fits single-season occupancy: from repeat visits to each site it estimates the
share of sites a species occupies and how often one visit misses it, and returns the checks
that say whether the estimate can be read. The fit is tested on every build against surveys
simulated from known values.

## Installation

```r
pak::pak("NewGraphEnvironment/peek")
```

The repository is private until a well-tested release, so installing needs a GitHub token with
access to it (`GITHUB_PAT`). peek is under active development and its functions change
between releases (see [NEWS](https://github.com/NewGraphEnvironment/peek/blob/main/NEWS.md)). Pin a release for reproducible work:
`pak::pak("NewGraphEnvironment/peek@vX.Y.Z")`.

## Example

Simulate a survey where the truth is known, then fit it. Here the species is at 6 sites in 10
and one visit finds it 3 times in 10, so fewer than half the sites show a detection.

```r
library(peek)
set.seed(1)
y <- pk_sim_occupancy(n_site = 100, n_visit = 5, psi = 0.6, p = 0.3)
mean(rowSums(y) > 0)
#> [1] 0.45

fit <- pk_fit_occupancy(y)
fit$estimates
#>   parameter estimate     se lower upper
#> 1       psi    0.537 0.0654 0.409 0.660
#> 2         p    0.306 0.0370 0.238 0.383
```

`psi` is occupancy and `p` is detection, each with a 95% interval. The checks come back with
the fit, and a check that fails is a row in the table, not an error:

```r
fit$diagnostics[c("check", "parameter", "value", "limit", "pass")]
#>                      check parameter   value limit pass
#> 1                optimiser      <NA>   0.000 0e+00 TRUE
#> 2                  hessian      <NA>  12.950 1e-06 TRUE
#> 3          standard_errors      <NA>   0.000 0e+00 TRUE
#> 4                 boundary       psi   0.463 1e-02 TRUE
#> 5                 boundary         p   0.306 1e-02 TRUE
#> 6     sites_with_detection      <NA>  45.000 1e+00 TRUE
#> 7          sites_revisited      <NA> 100.000 1e+00 TRUE
#> 8 visits_without_detection      <NA> 418.000 1e+00 TRUE
#> 9                      gof      <NA>   0.230 5e-02 TRUE
```

Fitting needs the [unmarked](https://ecoverseR.github.io/unmarked/) package, which
`pak::pak("unmarked")` installs.

## Learn more

- [Occupancy from Repeat Visits](https://newgraphenvironment.github.io/peek/articles/occupancy.html):
  what the model estimates, one survey fitted, how close the estimates come on simulated
  surveys, and where they break.
- The [function reference](https://newgraphenvironment.github.io/peek/reference/index.html).

## Data and methods it builds on

- The single-season occupancy model of MacKenzie et al. (2002),
  [doi:10.1890/0012-9658(2002)083[2248:ESORWD]2.0.CO;2](https://doi.org/10.1890/0012-9658(2002)083[2248:ESORWD]2.0.CO;2),
  fitted by [unmarked](https://ecoverseR.github.io/unmarked/).
- The goodness-of-fit test of MacKenzie and Bailey (2004),
  [doi:10.1198/108571104X3361](https://doi.org/10.1198/108571104X3361).

## Citation

```r
citation("peek")
```

The same entry is in [CITATION.cff](https://github.com/NewGraphEnvironment/peek/blob/main/CITATION.cff), which GitHub renders as "Cite this repository".

## License

MIT © New Graph Environment Ltd. See [LICENSE.md](https://github.com/NewGraphEnvironment/peek/blob/main/LICENSE.md).
