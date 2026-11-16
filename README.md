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

Simulate a survey where the truth is known, then fit it. Here each site has a 6 in 10 chance of
holding the species and one visit finds it 3 times in 10, so fewer than half the sites show a
detection.

```r
library(peek)
set.seed(1)
y <- pk_sim_occupancy(n_site = 100, n_visit = 5, psi = 0.6, p = 0.3)
mean(rowSums(y) > 0)
#> [1] 0.45

fit <- pk_fit_occupancy(y)
fit
#> <pk_fit> occupancy, fitted with unmarked 1.5.2
#> 100 sites, 500 visits, 82 detections
#>
#> Estimates (95% interval):
#>  parameter estimate    se lower upper
#>        psi    0.537 0.065 0.409 0.660
#>          p    0.306 0.037 0.238 0.383
#>
#> Diagnostics:
#>  check                    parameter value limit pass
#>  optimiser                             0     0  yes
#>  hessian                              13  1e-06 yes
#>  standard_errors                       0     0  yes
#>  boundary                 psi       0.463 0.01  yes
#>  boundary                 p         0.306 0.01  yes
#>  sites_with_detection                 45     1  yes
#>  sites_revisited                     100     1  yes
#>  visits_without_detection            418     1  yes
#>  gof                                0.23  0.05  yes
#>   gof: chi-square 33.3, c-hat 1.16, 199 simulated surveys
```

`psi` is occupancy and `p` is detection, each with a 95% interval. The checks come back with
the fit, and a check that fails is a row in that table, not an error. The two tables are data
frames, `fit$estimates` and `fit$diagnostics`.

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
