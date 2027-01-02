# Check goodness of fit by simulation

Asks whether the data look like data the fitted model could have
produced. A statistic that measures the distance between the data and
the fit is computed, then computed again for `nsim` surveys simulated
from the fit and refitted. The p-value is the share of simulated surveys
at least as far from their own fit as the data are from theirs. A small
p-value says the model is missing something: detection that differs
among sites, visits that are not independent, a state that changed
during the survey.

## Usage

``` r
pk_diag_gof(fit, nsim = 199, alpha = 0.05)
```

## Arguments

- fit:

  A fit returned by a `pk_fit_*()` function.

- nsim:

  Number of simulated surveys. Default 199. 0 returns a row that says
  the check was not run.

- alpha:

  The p-value below which the check fails. Default 0.05.

## Value

A data frame with one row for each statistic (one, `gof`, for every
model but removal, which has `gof` and `gof_sites`) and the columns of
`fit$diagnostics`: `check`, `parameter`, `value` (the p-value), `limit`
(`alpha`), `pass` and `note` (the statistic, c-hat and the number of
simulated surveys). Where a check was not run, `value` and `pass` are
`NA` and `note` says why.

## Details

For an occupancy fit the statistic is the chi-square of MacKenzie and
Bailey (2004): the observed and expected number of sites with each
detection history, among sites visited on the same occasions. The `note`
also gives c-hat, the statistic divided by its mean over the simulated
surveys. A value well above 1 can be overdispersion. With many visits
most of the distinct histories are seen at one site, and one the model
gives a tiny chance can carry the whole statistic: c-hat can then be
near 0 or in the hundreds where the model holds, and in the billions
where it does not, and is no measure to widen a standard error by. Read
the p-value.

For a multi-scale fit the statistic is a chi-square of the same kind,
one level down: the observed and expected number of samples with none,
one, two and so on of their replicates positive, among samples with the
same number of replicates run. With many replicates a sample, one count
the model gives a tiny chance can carry it in the same way, so read the
p-value there too.

A removal fit has two statistics, each a row, both read on the same
simulated surveys. `gof` is a chi-square of the catch on each pass,
summed over the sites, against the fit: it sees a capture probability
that falls from pass to pass, but seldom one that differs among sites,
since catches summed over sites of high and low capture still fall much
as one probability's would. `gof_sites` is the same chi-square taken
site by site and summed, which sees capture that differs among sites.
See
[`pk_fit_removal()`](https://newgraphenvironment.github.io/peek/reference/pk_fit_removal.md)
for where each is not run.

An overlap fit
([`pk_fit_overlap()`](https://newgraphenvironment.github.io/peek/reference/pk_fit_overlap.md))
has no model of the detections behind it, so there is no survey to
simulate from it: its row is not run at any `nsim`, and says why, or at
`nsim = 0` that none was asked for.

The check has little power to see some failures. Simulation shows that a
state that changes between visits can pass it (see the occupancy
article), so passing is not proof that the model's assumptions hold. Nor
does a multi-scale fit's check see DNA that is likelier in some sites'
samples than in others' where the fit gives every site one value. Its
statistic counts the samples with each number of positive replicates
over all the sites together, so which site a sample came from is not in
it. That was measured on surveys with the same number of samples at
every site and of replicates in every sample, which failed the check no
more often than surveys the model fits (see the multi-scale occupancy
article).

A simulated survey is given the data's own visits that were not made. So
the check takes those as fixed before the survey began, or lost for
reasons that have nothing to do with what was seen. A protocol that
stops visiting a site once the species is found there breaks that: the
real sites stopped because of a detection, and the simulated ones stop
where the real ones did, whatever they detected. The check then fails
surveys the model fits. Where no site was visited after its first
detection, and some site had an occasion left, an occupancy fit's check
is therefore not run, and its `note` says so. A multi-scale fit's check
reads the same pattern in each sample's replicates: it is not run where
no sample had a replicate run after its first positive, and some sample
had one left.

That pattern is read from the history, and it is not the protocol. A
survey that planned fewer visits at some sites and has few detections
can show it with no stopping rule, and then has no check either. And one
site visited again after a detection is enough for the check to run, and
to fail a survey that otherwise stopped. Nor is every protocol that
decides on what was seen read: replicates run in batches, with a second
batch only where the first showed nothing, keep a check that runs and
fails surveys the model fits. The estimates are fitted the same way in
every case: see
[`pk_fit_occupancy()`](https://newgraphenvironment.github.io/peek/reference/pk_fit_occupancy.md)
and
[`pk_fit_multiscale()`](https://newgraphenvironment.github.io/peek/reference/pk_fit_multiscale.md).

The simulated surveys use R's random number generator, so call
[`set.seed()`](https://rdrr.io/r/base/Random.html) first for a p-value
that can be reproduced.

## References

MacKenzie, D. I. and Bailey, L. L. (2004). Assessing the fit of
site-occupancy models. *Journal of Agricultural, Biological, and
Environmental Statistics* 9, 300-318.
[doi:10.1198/108571104X3361](https://doi.org/10.1198/108571104X3361)

## See also

[`pk_diag_convergence()`](https://newgraphenvironment.github.io/peek/reference/pk_diag_convergence.md),
[`pk_diag_boundary()`](https://newgraphenvironment.github.io/peek/reference/pk_diag_boundary.md),
[`pk_diag_sample()`](https://newgraphenvironment.github.io/peek/reference/pk_diag_sample.md)

## Examples

``` r
set.seed(1)
fit <- pk_fit_occupancy(pk_sim_occupancy(100, 5, psi = 0.6, p = 0.3), nsim = 0)
pk_diag_gof(fit, nsim = 39)
#>   check parameter value limit pass
#> 1   gof      <NA> 0.225  0.05 TRUE
#>                                                note
#> 1 chi-square 33.3, c-hat 1.19, 39 simulated surveys
```
