# Simulate two species' detection times from known activity patterns

Draws the times of day at which two species were detected, such as by
camera traps, where the truth is known: each species' pattern of
activity through the day, and how much the two patterns overlap. Fit the
result with
[`pk_fit_overlap()`](https://newgraphenvironment.github.io/peek/reference/pk_fit_overlap.md)
to see how close an estimate comes to the overlap you put in, for a
number of detections like your own.

## Usage

``` r
pk_sim_overlap(n_a, n_b, a, b)
```

## Arguments

- n_a, n_b:

  Number of detections of each species.

- a, b:

  The activity pattern of each species: a list with `mu`, the time of
  day of each peak in radians, `kappa`, the concentration of each peak
  (0 or more), and, for more than one peak, `weight`, the share of
  detections in each peak, summing to 1.

## Value

A list of two numeric vectors, `a` and `b`: the detection times of each
species in radians, from 0 up to but not including `2 * pi`. Its `truth`
attribute is a list of the values the survey was drawn from: `overlap`,
and the patterns `a` and `b` as given, each with its `weight`.

## Details

A time of day is an angle in radians: 0 is midnight, `pi` is noon, and
`2 * pi` is midnight again, so 23:00 and 01:00 are two hours apart. A
pattern is one or more peaks of activity. Each peak is a von Mises
distribution, the circle's counterpart of the normal: `mu` is the time
of day of the peak and `kappa` its concentration, where 0 is activity
spread evenly over the day and a larger value is a sharper peak. With
several peaks, `weight` is the share of detections that belongs to each.

The true overlap is the coefficient of overlapping (Ridout and Linkie
2009): the area under the lower of the two patterns' densities at every
time of day. It is 1 where the patterns are the same and 0 where the
species are never active at the same time. It is computed from the
patterns, not from the detections drawn, by the trapezoidal rule on
65,536 equally spaced times of day, as 1 less half the area between the
two densities, which is the same area.

## References

Best, D. J. and Fisher, N. I. (1979). Efficient simulation of the von
Mises distribution. *Applied Statistics* 28, 152-157.
[doi:10.2307/2346732](https://doi.org/10.2307/2346732)

Ridout, M. S. and Linkie, M. (2009). Estimating overlap of daily
activity patterns from camera trap data. *Journal of Agricultural,
Biological, and Environmental Statistics* 14, 322-337.
[doi:10.1198/jabes.2009.08038](https://doi.org/10.1198/jabes.2009.08038)

## See also

[`pk_fit_overlap()`](https://newgraphenvironment.github.io/peek/reference/pk_fit_overlap.md)

## Examples

``` r
set.seed(1)
# one species active around midnight, the other at dawn and dusk (05:00 and 19:00)
night <- list(mu = 0, kappa = 2)
dusk <- list(mu = 2 * pi * c(5, 19) / 24, kappa = c(3, 3), weight = c(0.5, 0.5))
y <- pk_sim_overlap(n_a = 100, n_b = 100, a = night, b = dusk)

# the first detections of each species, as hours of the day
round(head(y$a) * 24 / (2 * pi), 1)
#> [1] 22.8 22.3  3.2  4.3 23.1  8.7
round(head(y$b) * 24 / (2 * pi), 1)
#> [1] 14.7 21.3  7.8  7.2 15.1  4.3

# the overlap the two patterns have
attr(y, "truth")$overlap
#> [1] 0.5154898
```
