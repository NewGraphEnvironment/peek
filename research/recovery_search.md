# How the likelihood fits search

**Verified:** 2026-12-02 (the starts tables; the two searches counted 2026-11-27, the form measured 2026-11-25 for multi-scale occupancy and 2026-11-27 for occupancy) · **Issues:** #17 (the default start, nothing sent); #40 and #85 (the search on a design's form); #89 (the count of the two starts) · **Produced by:** `data-raw/recovery_run.R` for the two starts tables, written by `data-raw/recovery_tables.R` from `recovery_starts.csv`; `data-raw/multiscale_starts.R` for the count near a theta of 1 · **Log:** `data-raw/logs/recovery_run/*_recovery_run_occupancy.txt`, `data-raw/logs/multiscale_starts/`

## Occupancy: the default start

The plan review's probe found that `unmarked::occu()`, from its default starting values (every
coefficient 0), can stop with psi at 1, convergence code 0 and no warning, at a likelihood well
below the maximum. Reproduced on 1,000 surveys of the `long_weak` design: 46 fits with psi above
0.99, their log-likelihood a median of 4.54 below a fit started from the data; one of the 46
was a true boundary. A fourth case was already in the package's own tests, where `occu()` had
been used as the oracle for a fit with `p ~ effort` and returned a logit psi of 14.6.

`pk_fit_occupancy()` therefore fits twice, from the default and from the share of sites with a
detection and the detection rate at those sites, and keeps the default's fit unless the other's
log-likelihood is more than 0.001 higher. Two fits to the same optimum differ by about 1e-5, so
an ordinary fit whose formulas each give one column is `occu()`'s own to the last digit (a fit
searched on a design's form, below, is not). How often the kept fit came from the data:

<!-- table: occupancy starts -->
| design | surveys | kept from the data's start |
|---|---|---|
| `camera_weeks` | 2000 | 0.000 |
| `pcr_visits` | 2000 | 0.000 |
| `drops` | 2000 | 0.000 |
| `long_weak` | 2000 | 0.049 |
| `covariates` | 2000 | 0.000 |
| `falling_p_by_pass` | 2000 | 0.000 |
<!-- end table -->

unmarked 1.5.2 was the version on CRAN on the day. Nothing has been reported to its maintainers. The
general problem is known to them: an open pull request there (2026-07) shows by simulation that
another start often reaches a better likelihood, and a helper for trying several starts is
their chosen direction. The owner decided on 2026-11-16 to send nothing (peek#17).

## Occupancy: the search on each design's form

Until #85 `pk_fit_occupancy()` handed unmarked the columns of each design as written, and a
covariate far from zero beside its square left the search short of the top, mostly with every
check passing: on 120 surveys (150 sites, 5 visits, p 0.4, x drawn around 30 with a standard
deviation of 1, occupancy `plogis(1.5 * (x - 30))`), `psi ~ x + I(x^2)` ended lower in
log-likelihood than `poly(x, 2)` by more than 0.001 in 119, by up to 5.96, and in the 89 where
neither fit failed a check it was short in all 89. The fit now searches each design of two or
more columns that are not linearly dependent on the orthogonal form multi-scale occupancy
searches on (`design_search()`, below), over its rows with data: every kept site for psi, the
visits made for p. The coefficients and their covariance are carried back to the formula as
written, the Hessian a fit keeps is the search's, and the map lives in the frame a
goodness-of-fit refit is handed, so a refit searches on the form too.

At unmarked's default stopping rule the search on the form still ended short of the top: by
more than 1e-6 in 31 of the 103 surveys where the fit of `poly(x, 2)` before #85 (unmarked on
`poly`'s columns as written, two starts) fails no check, by up to 8.8e-4, where that fit was short by up to 9.7e-4 and unmarked called once on `poly`'s columns, from its default start, by up to 1.3e-3. So wherever a design is
searched on its form, the whole fit hands `optim()` a relative tolerance of `1e-12` and a limit
of 1,000 steps (owner, 2026-11-27); a fit whose formulas each give one column keeps unmarked's
default and is `occu()`'s own. Measured on the fit as shipped (`planning/archive/`, issue 93,
findings), on those 103 surveys:

- `x + I(x^2)` is never more than 2.0e-10 below the top, found by a tight search of the
  likelihood written apart; the rule #40 was held to, 1e-6, is met;
- it fails a check in 16 of the 120, `boundary_fitted` alone, the same 16 as the shipped fit of
  `poly(x, 2)` (the fit before #85 failed one in 17);
- `predict()` from the two formulas agrees to 1.0e-7 in the estimate and 8.8e-8 in a bound.

The logged run moved only the three designs with a design of two or more columns. On
`covariates` and `falling_p_by_pass` every number of the summary moved by under 1e-5, a
search's noise; the coverage of a site's state moved by at most 5e-4 (0.958 to 0.957 on
`falling_p_by_pass`), and the share of fits kept from the data's start went from 0.0005 and
0.001 to none. On `split`, which has no optimum, the tighter search climbs farther along the
split before it stops: the optimiser's code fails in 0.992 of fits where it failed in 0.949,
the headline `boundary` row in 0.766 where it failed in 0.658, and the Hessian check in 0.008
where it failed in none; a site's state has no interval at 0.995 of sites where it had none at
0.986, and detection's estimate moved by 2.4e-5. Every other design came back identical in
every number.

Four kinds of formula are searched as written, which `?pk_fit_occupancy` names: an intercept
alone; one column with no intercept, where with x around 30 the fits measured came within 1.4e-4
in log-likelihood of the same model with x divided by 30; columns that repeat one another, which
fail the Hessian check; and a covariate whose spread is a tiny share of its distance from zero
beside its square, one column to `qr()`'s tolerance (at a spread of 1e-4 of the mean, all 120
fits measured failed the Hessian check, where at 1e-3 the form reaches the top). None was found
short of its best fit with every check passing.

## Multi-scale occupancy: the two starts

The fit runs from every coefficient at zero and from a crude estimate from the data, and
keeps the first unless the second's log-likelihood is more than 0.001 higher, as occupancy
does. How often the kept fit came from the data:

<!-- table: multiscale starts -->
| design | surveys | kept from the data's start |
|---|---|---|
| `goby_like` | 2000 | 0.000 |
| `balanced` | 2000 | 0.000 |
| `theta_covariate` | 2000 | 0.000 |
| `stop_after_positive` | 2000 | 0.000 |
<!-- end table -->

On the designs the second start never ends anywhere else: 0 of 2,000 on every standard design,
0 of 400 `theta_high` surveys and 0 of 150 on each of five weak or unscaled designs tried by
hand for #11. It is kept because the gate chose it, and because of what follows.

**It matters where theta is near 1.** One of the two searches can end with theta at 1, short
of where the other ends, and it can be either. `data-raw/multiscale_starts.R` (#89) counts how
often, on the 24 settings of a scan first made by hand for #68's first review: 80 sites, 4
samples and 3 replicates; theta 0.9, 0.99, 0.997 and 1; psi 0.5 and 0.95; p 0.2, 0.5 and 0.9;
25 surveys each from one seed, both searches of every survey held to the fit's own
(`data-raw/logs/multiscale_starts/20261127_i92_*`). Of the 600 surveys, the data's start ended
more than 0.001 ahead, and was kept, in 53, 16 of them fits with no failed check; the start of
zeros was more than 0.001 ahead in 72. The optimiser's code does not mark the search that
stopped short: from zero it was 0 in 49 of the 53 surveys where the data's start was ahead.
(The scan by hand, unseeded, read 46, 11 and 86.) A survey of this kind is a test: there the
search from zero stops at a theta of 1 without converging, 6.2 lower in log-likelihood than the
search from the data ends, at 0.98, with no check failed. `theta_high`, at 0.97 with 40 sites
and 5 samples, is not such a design.

**It used to matter on an uncentred polynomial, and no longer does (#40).** With
`psi ~ x + I(x^2)` and x drawn around 30, the search on the design as written stopped short of
the top from either start, at a different place from each. Of 120 surveys the data's start
ended more than 0.001 ahead in 21 and the start of zeros in 25, by up to 0.24 and 0.35 in
log-likelihood, and the kept fit failed the Hessian check, with a standard error it could not
compute, in all 120. An earlier draft of this paragraph, and #40 as first filed, said these
fits passed every check. That was assumed, not measured; #11's fourth review round ran the
checks and found it false.

The fit now searches each design of two or more columns on an orthogonal form of its columns
(`design_search()`, in `R/utils.R` since #85): Q of the design's QR decomposition over its
rows with data, scaled so that each column has a mean square of 1. The coefficients and their
covariance are carried back to the design as written, so `fit$coefficients`, `fit$vcov`,
`predict()` and the states are of the formula the reader wrote. The scale is not 1 because
the Hessian check's limit is an absolute 1e-6: on this form an intercept is the column of ones
it was, and the Hessian a fit keeps, the search's, has its eigenvalues on the scale they have
for a fit with no covariate. Measured on the same 120 surveys (2026-11-25, #68's archive,
`findings.md`, "Phase 2"):

- the fit of `x + I(x^2)` is never more than 8.8e-9 short of the log-likelihood a search on
  `poly(x, 2)`'s own columns reaches, and is above it by up to 3.6e-7, over all 120; the
  gate's rule asked for 1e-6 wherever `poly`'s fit fails no check, which is 101 of them;
- the two starts end within 1e-6 of each other in all 120, and in all 900 surveys of #11's
  six weak or unscaled settings they end within 0.001;
- 19 fits fail a check, the same 19 as with `poly(x, 2)`, none of them on the Hessian, a
  standard error or the optimiser;
- `predict()` from the two formulas agrees to 2.5e-8 in the estimate and 3.7e-8 in a bound of
  its interval, where `poly`'s fit fails no check.

A design of one column is searched as written, so a fit with no covariate is the fit it was,
to the last bit. The logged run shows it: seven of the eight designs have no covariate and
came back identical in every number, and `theta_covariate` moved by at most 1.3e-8.

Four kinds of formula are still searched as written, and `?pk_fit_multiscale` names them: an
intercept alone; one column with no intercept, where the covariate's units do matter; columns
that repeat one another; and a covariate whose spread is a tiny share of its distance from
zero, beside its square, which are one column to `qr()`'s tolerance of 1e-7 (x around 10,000
with a standard deviation of 1 is such; around 3,000 it is not). The last two fail the Hessian
check.

Occupancy searches on the same form since #85 ("Occupancy", "The search on each design's
form").
