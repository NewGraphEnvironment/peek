# peek

> Turns detection records from any survey into what was there and how
> often it was missed

Camera traps, electrofishing passes and environmental DNA samples all
miss some of what is present, so a species that was not detected is not
a species that was absent. Monitoring that informs a conservation or
restoration decision has to say where a species occurs and how sure that
is. peek fits three models. Single-season occupancy takes repeat visits
to each site and estimates the share of sites a species occupies and how
often one visit misses it. Multi-scale occupancy takes several samples
at each site, each tested several times, as water samples are for
environmental DNA, and also estimates how often a sample misses a
species that is there. Removal takes the catch on repeated passes
through a closed site, as in electrofishing, and estimates how many fish
each site held and how likely one pass is to catch a fish. peek also
estimates how much two species’ daily activity overlaps, from the times
of day each was detected, as camera traps record them, and how many
species a community holds, from which species each camera station or
other unit of a survey detected. Each fit returns the checks that say
whether its estimates can be read, and each is tested on every build
against surveys simulated from known values.

## Installation

``` r

pak::pak("NewGraphEnvironment/peek")
```

peek is under active development and its functions change between
releases (see
[NEWS](https://github.com/NewGraphEnvironment/peek/blob/main/NEWS.md)).
Pin a release for reproducible work:
`pak::pak("NewGraphEnvironment/peek@vX.Y.Z")`.

## Example

Simulate a survey where the truth is known, then fit it. Here each site
has a 60% chance of holding the species and one visit finds it 30% of
the time, so fewer than half the sites show a detection.

``` r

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

`psi` is occupancy and `p` is detection, each with a 95% interval. The
checks come back with the fit, and a check that fails is a row in that
table, not an error. The two tables are data frames, `fit$estimates` and
`fit$diagnostics`.

Fitting single-season occupancy needs the
[unmarked](https://ecoverseR.github.io/unmarked/) package, which
`pak::pak("unmarked")` installs.
[`pk_sim_multiscale()`](https://newgraphenvironment.github.io/peek/reference/pk_sim_multiscale.md)
and
[`pk_fit_multiscale()`](https://newgraphenvironment.github.io/peek/reference/pk_fit_multiscale.md)
do the same for multi-scale occupancy,
[`pk_sim_removal()`](https://newgraphenvironment.github.io/peek/reference/pk_sim_removal.md)
and
[`pk_fit_removal()`](https://newgraphenvironment.github.io/peek/reference/pk_fit_removal.md)
for removal, and
[`pk_sim_overlap()`](https://newgraphenvironment.github.io/peek/reference/pk_sim_overlap.md)
and
[`pk_fit_overlap()`](https://newgraphenvironment.github.io/peek/reference/pk_fit_overlap.md)
for activity overlap; none of the three needs another package.
[`pk_sim_richness()`](https://newgraphenvironment.github.io/peek/reference/pk_sim_richness.md)
and
[`pk_fit_richness()`](https://newgraphenvironment.github.io/peek/reference/pk_fit_richness.md)
do the same for species richness, which needs the
[iNEXT](https://cran.r-project.org/package=iNEXT) package, installed by
`pak::pak("iNEXT")`.

## Learn more

- [Occupancy from Repeat
  Visits](https://newgraphenvironment.github.io/peek/articles/occupancy.html):
  what the model estimates, one survey fitted, how close the estimates
  come on simulated surveys, and where they break.
- [Occupancy from Samples and
  Replicates](https://newgraphenvironment.github.io/peek/articles/multiscale.html):
  the same for multi-scale occupancy, where a sample can miss the
  species and a replicate can miss what is in the sample.
- [Abundance from Removal
  Passes](https://newgraphenvironment.github.io/peek/articles/removal.html):
  the same for removal, where each pass misses some of the fish still
  there.
- [Activity Overlap from Detection
  Times](https://newgraphenvironment.github.io/peek/articles/overlap.html):
  the same for the overlap of two species’ daily activity, an estimate
  with no model behind it.
- [Species Richness from Detections Across
  Sites](https://newgraphenvironment.github.io/peek/articles/richness.html):
  the same for the number of species in a community, and where the
  estimate runs low.
- The [function
  reference](https://newgraphenvironment.github.io/peek/reference/index.html).

## Ecosystem

| Package | Role |
|----|----|
| [link](https://www.newgraphenvironment.com/link/) | Build, compare and test fish habitat and access models, every fish habitat definition editable |
| [fresh](https://www.newgraphenvironment.com/fresh/) | Splits streams at barriers, classifies habitat by species, traces what’s upstream |
| [wet](https://www.newgraphenvironment.com/wet/) | Typical flow in nearly every stream, tested against gauges; station flow and temperature |
| [flooded](https://www.newgraphenvironment.com/flooded/) | Maps floodplains from terrain: the valley floor a river can spread across |
| [drift](https://www.newgraphenvironment.com/drift/) | Maps what changed in land cover, where and when, in a floodplain or any area, from free satellite maps or your own |
| [fly](https://www.newgraphenvironment.com/fly/) | Puts BC’s historic airphotos back on the map from free thumbnails |
| [cd](https://www.newgraphenvironment.com/cd/) | How far any BC watershed’s climate has shifted from your chosen baseline |
| [knowledge](https://www.newgraphenvironment.com/knowledge/) | Starts from each species’ life history and tunes its fish habitat definitions from where sampling did and did not catch it |
| [floodplains](https://www.newgraphenvironment.com/floodplains/) | Maps BC’s floodplains and how the land in them changed, one watershed group at a time |
| [crate](https://www.newgraphenvironment.com/crate/) | Canonical schemas for data that changes shape, and provenance receipts for outputs |
| **peek** | Turns detection records from any survey into what was there and how often it was missed (this package) |
| [stac_floodplains_bc](https://www.newgraphenvironment.com/stac_floodplains_bc/) | Floodplains and land-cover change, a screen for where to look; by watershed group |

## Data and methods it builds on

- The single-season occupancy model of MacKenzie et al. (2002),
  [doi:10.1890/0012-9658(2002)083\[2248:ESORWD\]2.0.CO;2](https://doi.org/10.1890/0012-9658(2002)083%5B2248:ESORWD%5D2.0.CO;2),
  fitted by [unmarked](https://ecoverseR.github.io/unmarked/).
- The multi-scale occupancy model of Nichols et al. (2008),
  [doi:10.1111/j.1365-2664.2008.01509.x](https://doi.org/10.1111/j.1365-2664.2008.01509.x),
  as Schmidt et al. (2013),
  [doi:10.1111/2041-210X.12052](https://doi.org/10.1111/2041-210X.12052),
  used it for environmental DNA.
- The multinomial removal model across sites of Royle (2004),
  [doi:10.32800/abc.2004.27.0375](https://doi.org/10.32800/abc.2004.27.0375),
  and Dorazio et al. (2005),
  [doi:10.1111/j.1541-0420.2005.00360.x](https://doi.org/10.1111/j.1541-0420.2005.00360.x),
  with abundance’s interval as Chao (1987),
  [doi:10.2307/2531532](https://doi.org/10.2307/2531532), takes it.
- The overlap of two activity patterns as Ridout and Linkie (2009),
  [doi:10.1198/jabes.2009.08038](https://doi.org/10.1198/jabes.2009.08038),
  estimate it, with the smoothing of each pattern by Taylor’s (2008)
  rule,
  [doi:10.1016/j.csda.2007.11.003](https://doi.org/10.1016/j.csda.2007.11.003),
  made sharper than theirs by a measurement the article reports.
- The richness estimator of Chao (1987),
  [doi:10.2307/2531532](https://doi.org/10.2307/2531532), in the form
  Colwell et al. (2012),
  [doi:10.1093/jpe/rtr044](https://doi.org/10.1093/jpe/rtr044), give for
  sampling units, and the sample coverage of Chao et al. (2014),
  [doi:10.1890/13-0133.1](https://doi.org/10.1890/13-0133.1), both
  computed by [iNEXT](https://cran.r-project.org/package=iNEXT) (Hsieh
  et al. 2016,
  [doi:10.1111/2041-210X.12613](https://doi.org/10.1111/2041-210X.12613)),
  with an interval for richness that starts at the species observed.
- The goodness-of-fit test of MacKenzie and Bailey (2004),
  [doi:10.1198/108571104X3361](https://doi.org/10.1198/108571104X3361).

## Citation

``` r

citation("peek")
```

The same entry is in
[CITATION.cff](https://github.com/NewGraphEnvironment/peek/blob/main/CITATION.cff),
which GitHub renders as “Cite this repository”.

## License

MIT © New Graph Environment Ltd. See
[LICENSE.md](https://github.com/NewGraphEnvironment/peek/blob/main/LICENSE.md).
