# Multi-scale occupancy on simulated surveys

**Verified:** 2026-12-02 (fit times 2026-11-18) · **Issues:** #11 (the model); #21 and #38 (the goodness-of-fit check that does not apply); #109 (the floor above occupancy 0.5) · **Produced by:** `data-raw/recovery_run.R multiscale`, whose CSVs `data-raw/recovery_tables.R` writes the tables from; `data-raw/multiscale_time.R` for fit times · **Log:** `data-raw/logs/recovery_run/*_recovery_run_multiscale.txt`, `data-raw/logs/multiscale_time/`

`pk_fit_multiscale()` (#11) is for a survey with two levels of repeats, such as water samples at
a site each run as several PCR replicates. It estimates occupancy (psi), the probability that a
sample taken at a site that holds the species carries its DNA (theta), and the probability that
one replicate of such a sample shows it (p).

Decided at #11's gate (owner, 2026-11-18): the fitter is peek's own likelihood, with
`unmarked::goccu()` as its test oracle; the arguments are `site`, `sample` and `replicate`, and
the two state tables `fit$states$site` and `fit$states$sample`; the review of the model against
the two books is its own issue (#39).

## The likelihood, and what it is held to

`goccu()` of unmarked 1.5.2 sums over every on-off pattern of a site's samples, 2^samples of
them. A sample holds or lacks the DNA apart from the site's other samples, so that sum is a
product over the samples and needs no pattern. peek's likelihood is that product, kept on the
log scale, with its gradient written out: on the logit of each probability the slope is what
the data say less what the model expects. It began as `gocc_fit()` in the first-user repo's
`fish-detection/scripts/goby_occupancy.R`, read at the first-user repo `9f3efd3`.

It is held three ways in `tests/testthat/test-pk_fit_multiscale.R`:

- **A loop over sites and samples**, written from the model's definition, at ten random
  parameter vectors with covariates on all three parts and missing data, to 1e-10; and the
  gradient against a central difference, to 1e-6.
- **`goccu()` 1.5.2 at 8 samples**, on a constant fit, a fit with a site, a sample and a
  replicate covariate, and one with replicates not run and whole samples not taken: the
  log-likelihood at the estimates and at ten random parameter vectors to 1e-9 of its size, the
  coefficients to 1e-3 and the standard errors to 1e-2. Two optimisers stop at slightly
  different places; the likelihood is one function.
- **A test at 23 samples that skips** unless the installed unmarked is newer than 1.5.2, since
  1.5.2 cannot run it. unmarked's development version has the product form (read 2026-11-16);
  no release did on 2026-11-18. The test has not run, and cannot be shown red until one does.
  The mutation script names it in `expected_skips`, and it is on the list of tests no row
  turned red for that reason.

The code-check reviewers also held the likelihood and both state tables to a full enumeration
of every site state and sample pattern, and the gradient to `numDeriv` (2e-9); their reports are
in #11's archive under `planning/archive/`.

Fit time, on surveys of 39 sites and 6 replicates drawn from the `goby_like` design's values
(`data-raw/logs/multiscale_time/20261118_multiscale_time_goccu.txt`, at `445f2ec`; peek's time
is the median of 20 fits, both starts and the checks included):

| samples a site | patterns `goccu()` sums | `pk_fit_multiscale()` | `goccu()` 1.5.2 |
|---|---|---|---|
| 8 | 256 | 0.015 s | 0.4 s |
| 12 | 4,096 | 0.023 s | 1.7 s |
| 16 | 65,536 | 0.026 s | 35.8 s |
| 23 | 8,388,608 | 0.035 s | not run: it enumerates the patterns |
| 1 to 23 (`goby_like`) | 8,388,608 | 0.029 s | not run |

Where both ran, the coefficients agreed to 4.8e-4 or better and the log-likelihood to 1.4e-6.

## The designs, and the rule

The rule for a standard design (`recovery_rule_multiscale`), read on a survey's mean over its
sites and on the replicates the protocol planned: at least 35 sites; psi from 0.3 to 0.7; theta
from 0.1 to 0.9; a probability that the samples and replicates taken at a site detect the
species where it is of at least 0.93 up to psi 0.5, 0.96 up to 0.6 and 0.98 up to 0.7
(`recovery_rule_multiscale_high`, #109); at least 0.8 that a sample's replicates show DNA that
is in it; and at least half the sites with three or more samples.

#11's plan wrote it before any result, but for four parts chosen later on measurements, each by
a rule of its own written before its grid was run: the floor on site detection, 0.8 in #11's
plan, 0.96 from #68 and 0.93 from #92, read on three samples a site, a line chosen after both
lines' results had been seen ("The floor on site detection", below), so two samples until #92;
the half of the sites that need the three samples ("How much of a survey needs three
samples"); the range of occupancy at that floor, 0.3 to 0.7 until #92 and 0.3 to 0.5 since ("The
range of occupancy"); and the floor above 0.5, which since #109 reaches 0.7 again ("Above 0.5, a
floor that rises with occupancy"). The floor put `long_weak`, at 0.84, outside the rule: it is a hard case from #68
on, with every number it had as a standard design. The rest of the designs kept their place
through each change.

The logged run every table in this section is from, as its bundle records it:

<!-- table: multiscale built -->
| the logged run | value |
|---|---|
| commit | `e23e9dd` |
| date | 2026-12-02T18:26:13Z |
| surveys a design | 2000 |
| seed | 20261115 |
| R | R version 4.5.2 (2025-10-31) |
| unmarked | 1.5.2 |
| iNEXT | 3.0.2 |
| platform | aarch64-apple-darwin20 |
| os | macOS Tahoe 26.6.2 |
| cpu | Apple M4 Max |
| blas | /System/Library/Frameworks/Accelerate.framework/Versions/A/Frameworks/vecLib.framework/Versions/A/libBLAS.dylib |
| lapack | /Library/Frameworks/R.framework/Versions/4.5-arm64/Resources/lib/libRlapack.dylib 3.12.1 |
<!-- end table -->

<!-- table: multiscale list -->
| design | kind | what survey it is |
|---|---|---|
| `goby_like` | standard | Samples that differ in number: 39 sites, 1, 2, 3, 4, 6, 8, 10, 12, 14, 16, 18, 20, 23 samples in turn, 6 replicates, psi 0.5, theta 0.75, p 0.75 |
| `balanced` | standard | A balanced survey: 40 sites, 5 samples, 3 replicates, psi 0.5, theta 0.6, p 0.6 |
| `theta_covariate` | standard | A covariate on theta: 60 sites, 6 samples, 3 replicates, 0.1 of replicates not run, psi 0.5, logit theta = 0.3 + 0.8 * x, x standard normal by sample, p 0.6 |
| `long_weak` | hard | Many samples, DNA in few: 60 sites, 12 samples, 3 replicates, psi 0.5, theta 0.15, p 0.6 |
| `stop_after_positive` | standard | Replicates stopped at a sample's first positive: 40 sites, 5 samples, 6 replicates planned, psi 0.5, theta 0.6, p 0.4 |
| `one_sample` | hard | One sample a site: 40 sites, 1 sample, 6 replicates, psi 0.5, theta 0.6, p 0.6 |
| `theta_high` | hard | DNA in nearly every sample: 40 sites, 5 samples, 3 replicates, psi 0.5, theta 0.97, p 0.6 |
| `low_p` | hard | Few replicates, low detection: 40 sites, 5 samples, 3 replicates, psi 0.5, theta 0.6, p 0.15 |
<!-- end table -->

<!-- table: multiscale designs -->
| design | kind | quantity | truth | bias | MC error | coverage | meets the bar | fits with a failed check | checks run | bias among the rest | coverage among the rest |
|---|---|---|---|---|---|---|---|---|---|---|---|
| `goby_like` | standard | psi | 0.500 | +0.001 | 0.002 | 0.953 | yes | 0.000 | 10 of 11 | +0.001 | 0.953 |
| `goby_like` | standard | theta | 0.750 | +0.000 | 0.001 | 0.953 | yes | 0.000 | 10 of 11 | +0.000 | 0.953 |
| `goby_like` | standard | p | 0.750 | +0.000 | 0.000 | 0.955 | yes | 0.000 | 10 of 11 | +0.000 | 0.955 |
| `balanced` | standard | psi | 0.500 | +0.003 | 0.002 | 0.960 | yes | 0.000 | 10 of 11 | +0.003 | 0.960 |
| `balanced` | standard | theta | 0.600 | +0.002 | 0.001 | 0.962 | yes | 0.000 | 10 of 11 | +0.002 | 0.962 |
| `balanced` | standard | p | 0.600 | -0.002 | 0.001 | 0.951 | yes | 0.000 | 10 of 11 | -0.002 | 0.951 |
| `theta_covariate` | standard | psi | 0.500 | -0.001 | 0.001 | 0.956 | yes | 0.000 | 11 of 12 | -0.001 | 0.956 |
| `theta_covariate` | standard | theta at x -1 | 0.378 | -0.003 | 0.001 | 0.945 | yes | 0.000 | 11 of 12 | -0.003 | 0.945 |
| `theta_covariate` | standard | theta at x 0 | 0.574 | +0.002 | 0.001 | 0.948 | yes | 0.000 | 11 of 12 | +0.002 | 0.948 |
| `theta_covariate` | standard | theta at x 1 | 0.750 | +0.003 | 0.001 | 0.953 | yes | 0.000 | 11 of 12 | +0.003 | 0.953 |
| `theta_covariate` | standard | p | 0.600 | +0.003 | 0.001 | 0.943 | yes | 0.000 | 11 of 12 | +0.003 | 0.943 |
| `long_weak` | hard | psi | 0.500 | +0.008 | 0.002 | 0.966 | yes | 0.000 | 10 of 11 | +0.008 | 0.966 |
| `long_weak` | hard | theta | 0.150 | +0.000 | 0.001 | 0.959 | yes | 0.000 | 10 of 11 | +0.000 | 0.959 |
| `long_weak` | hard | p | 0.600 | -0.001 | 0.001 | 0.959 | yes | 0.000 | 10 of 11 | -0.001 | 0.959 |
| `stop_after_positive` | standard | psi | 0.500 | +0.000 | 0.002 | 0.958 | yes | 0.000 | 10 of 11 | +0.000 | 0.958 |
| `stop_after_positive` | standard | theta | 0.600 | +0.004 | 0.001 | 0.960 | yes | 0.000 | 10 of 11 | +0.004 | 0.960 |
| `stop_after_positive` | standard | p | 0.400 | +0.003 | 0.001 | 0.949 | yes | 0.000 | 10 of 11 | +0.003 | 0.949 |
| `one_sample` | hard | psi | 0.500 | +0.043 | 0.002 | 0.156 | no | 1.000 | 10 of 11 |  |  |
| `one_sample` | hard | theta | 0.600 | -0.057 | 0.002 | 0.156 | no | 1.000 | 10 of 11 |  |  |
| `one_sample` | hard | p | 0.600 | -0.001 | 0.001 | 0.961 | yes | 1.000 | 10 of 11 |  |  |
| `one_sample` | hard | psi x theta | 0.300 | -0.000 | 0.002 | 0.000 | no | 1.000 | 10 of 11 |  |  |
| `theta_high` | hard | psi | 0.500 | +0.001 | 0.002 | 0.965 | yes | 0.316 | 10 of 11 | +0.005 | 0.965 |
| `theta_high` | hard | theta | 0.970 | -0.002 | 0.001 | 0.617 | no | 0.316 | 10 of 11 | -0.015 | 0.902 |
| `theta_high` | hard | p | 0.600 | +0.002 | 0.001 | 0.954 | yes | 0.316 | 10 of 11 | +0.009 | 0.963 |
| `low_p` | hard | psi | 0.500 | +0.039 | 0.003 | 0.954 | no | 0.224 | 10 of 11 | +0.037 | 0.978 |
| `low_p` | hard | theta | 0.600 | +0.060 | 0.005 | 0.739 | no | 0.224 | 10 of 11 | -0.024 | 0.942 |
| `low_p` | hard | p | 0.150 | +0.001 | 0.001 | 0.859 | no | 0.224 | 10 of 11 | +0.018 | 0.959 |
<!-- end table -->

The checks a fit failed, by design:

<!-- table: multiscale flags -->
| design | check | share of fits |
|---|---|---|
| `one_sample` | hessian | 0.994 |
| `one_sample` | standard_errors | 0.844 |
| `one_sample` | sites_resampled | 1.000 |
| `theta_high` | optimiser | 0.049 |
| `theta_high` | boundary: theta | 0.316 |
| `low_p` | optimiser | 0.066 |
| `low_p` | hessian | 0.001 |
| `low_p` | boundary: psi | 0.019 |
| `low_p` | boundary: theta | 0.207 |
| every design | gof | not run |
<!-- end table -->

## Inside the range

Every quantity on every standard design meets the bar. The largest bias is +0.004 (theta on
`stop_after_positive`) and the lowest coverage 0.943, and no fit on a standard design failed a
check among the ten run (eleven with the covariate).

`stop_after_positive` runs a sample's replicates only to its first positive. What is skipped
depends only on what earlier replicates showed, so the likelihood of what was run is the
model's own, and the estimates are as sound as with every replicate run: biases of +0.000,
+0.004 and +0.003, coverage 0.949 or more. Measured for this model here; for occupancy it was
measured in #18's review.

## Outside it

- **`long_weak`.** Twelve samples a site with theta 0.15 give a site detection of 0.837, under
  the rule's 0.93 (0.96 when #68 made it a hard case). It meets the bar all the same: psi +0.008, theta +0.000, p -0.001,
  coverage 0.958 or more, and no fit with a failed check. What sits near its line is its site
  state, below. Its test asserts that the estimates meet the bar and that the site state runs
  high and under 0.03, as its 1,000 live surveys measure (+0.015, Monte Carlo error 0.002),
  not that the state meets its rule.
- **`one_sample`.** With one sample a site the data hold how often a site shows a positive,
  which is psi times theta, and nothing that separates the two. The product is recovered
  (-0.000, Monte Carlo error 0.002). The split is where the search happened to stop: the
  start of zeros treats psi and theta alike and ends with the two equal, the start from the
  data ends elsewhere at the same likelihood, and a tie keeps the first. So psi reads +0.043
  and theta -0.057. `sites_resampled` fails on every fit, the Hessian check on
  0.994 and `standard_errors` on 0.844. p is told apart by the replicates and meets the bar.
- **`theta_high`.** theta is flagged at its boundary in 0.316 of fits, which then report no
  interval for it: coverage 0.617 over all fits and 0.902 among the rest, with a bias of -0.002
  and -0.015. psi and p meet the bar. The optimiser's own check fails in 0.049 of fits, all of
  them fits the boundary check also flags: the share with any failed check is the boundary's
  own.
- **`low_p`.** Three replicates at p 0.15 show a sample's DNA with probability 0.39. psi runs
  high, +0.039 over all fits and +0.037 among those with no failed check, so no check says so
  for most of them. theta is flagged at its boundary in 0.207 of fits; it reads +0.060 over all
  fits and -0.024 among the rest.

## The two unseen states

A fit carries the probability that each site holds the species (`fit$states$site`) and that
each sample taken held its DNA (`fit$states$sample`), given what the survey showed. With q the
probability that a sample's replicates are all empty when it holds the DNA: an empty sample at
a site with a positive elsewhere has `theta * q / (theta * q + 1 - theta)`; a site with no
positive has `psi * F / (psi * F + 1 - psi)`, F the product over its samples of
`theta * q + 1 - theta`; and an empty sample at such a site has the product of the two. Each
interval is a Wald interval on the state's own logit, from every coefficient.

Both are held on every design by #20's rule: bias and calibration within 0.02 and coverage at
least 0.90, over a survey's units with no positive.

<!-- table: multiscale states -->
| design | kind | state | truth | bias | MC error | coverage | calibration | its MC error | with no interval | meets the rule |
|---|---|---|---|---|---|---|---|---|---|---|
| `goby_like` | standard | site | 0.025 | +0.001 | 0.000 | 0.949 | +0.001 | 0.001 | 0.000 | yes |
| `goby_like` | standard | sample | 0.000 | +0.000 | 0.000 | 0.952 | +0.000 | 0.000 | 0.000 | yes |
| `balanced` | standard | site | 0.016 | +0.004 | 0.000 | 0.954 | +0.004 | 0.001 | 0.000 | yes |
| `balanced` | standard | sample | 0.027 | +0.002 | 0.000 | 0.953 | +0.002 | 0.000 | 0.000 | yes |
| `theta_covariate` | standard | site | 0.014 | +0.002 | 0.000 | 0.946 | +0.002 | 0.001 | 0.000 | yes |
| `theta_covariate` | standard | sample | 0.037 | +0.000 | 0.000 | 0.950 | +0.001 | 0.000 | 0.000 | yes |
| `long_weak` | hard | site | 0.140 | +0.018 | 0.002 | 0.969 | +0.017 | 0.002 | 0.000 | yes |
| `long_weak` | hard | sample | 0.005 | +0.000 | 0.000 | 0.959 | +0.000 | 0.000 | 0.000 | yes |
| `stop_after_positive` | standard | site | 0.014 | +0.003 | 0.000 | 0.951 | +0.003 | 0.001 | 0.000 | yes |
| `stop_after_positive` | standard | sample | 0.020 | +0.003 | 0.000 | 0.956 | +0.003 | 0.000 | 0.000 | yes |
| `one_sample` | hard | site | 0.287 | +0.065 | 0.001 | 0.156 | +0.065 | 0.002 | 0.844 | no |
| `one_sample` | hard | sample | 0.002 | +0.001 | 0.000 | 0.950 | +0.001 | 0.000 | 0.000 | yes |
| `theta_high` | hard | site | 0.000 | +0.000 | 0.000 | 0.649 | +0.000 | 0.000 | 0.316 | no |
| `theta_high` | hard | sample | 0.059 | -0.001 | 0.000 | 0.650 | -0.001 | 0.001 | 0.316 | no |
| `low_p` | hard | site | 0.211 | +0.068 | 0.004 | 0.762 | +0.067 | 0.005 | 0.224 | no |
| `low_p` | hard | sample | 0.209 | +0.050 | 0.003 | 0.753 | +0.050 | 0.003 | 0.218 | no |
<!-- end table -->

Every standard design meets the rule for both states, none nearer than +0.004 (the site state
of `balanced`). `long_weak`'s site state is the narrow one, as it was while the design was
standard: +0.0175 (Monte Carlo error 0.0017), with a calibration of +0.0171 (0.0021), against
0.02. #11's plan review had put it at about +0.019 and a miss at three or four seeds in ten.
It is inside the states' rule at the logged seed by about one and a half standard errors, and
occupancy's `long_weak` sits in the same place (+0.017). A run at another seed may read it
over, and since #68 that would refuse nothing: the design is outside the rule on site
detection, and a hard case is logged for what it shows.

**A state table names its parameters row by row.** An empty sample beside a positive one is
computed from theta and p only, so it keeps its interval when occupancy alone is at a
boundary; a sample at a site with no positive reads all three. `state_checked()` took one set
of parameters for a whole table until #11. On a covariate that splits the sites, 99 empty
samples beside a positive kept their interval and 236 at sites with no positive lost it (one
survey, in the tests).

## Goodness of fit

The statistic counts the samples with 0, 1, ... k positive replicates against what the fitted
values expect, grouped by the replicates run. It is held to a version that writes out every
pattern of a sample's replicates. How often it rejects at 0.05:

<!-- table: multiscale gof -->
| scenario | surveys | the check ran on | simulated surveys each | rejected at 0.05 | median p |
|---|---|---|---|---|---|
| model holds: 40 sites, 5 samples, 6 replicates, psi 0.5, theta 0.6, p 0.4 | 200 | 200 | 99 | 0.045 | 0.47 |
| p differs among samples: 40 sites, 5 samples, 6 replicates, psi 0.5, theta 0.6, p 0.9, 0.2 | 200 | 200 | 99 | 1.000 | 0.01 |
| theta differs among sites: 40 sites, 5 samples, 6 replicates, psi 0.5, theta 0.9, 0.2, p 0.4 | 200 | 200 | 99 | 0.020 | 0.51 |
| model holds, replicates stopped at a sample's first positive: 40 sites, 5 samples, 6 replicates, psi 0.5, theta 0.6, p 0.4 | 200 |   0 | 99 | not run |  |
<!-- end table -->

- **It sees replicates of a sample that agree more than one p allows**, as when samples differ
  in how much DNA they hold: every such survey rejected.
- **It does not see theta that differs among sites**, and that is algebra, not power: with
  equal samples and replicates the fitted number of samples with a positive equals the
  observed number at the maximum, so the zero class adds nothing and what is left compares
  counts of positive replicates among positive samples with one p. It rejects such surveys at
  the rate it rejects sound ones. Found in #11's plan review; #39 reads the choice of
  statistic against the two books.
- **It is not run on a survey whose replicates stop at a positive.** A simulated survey keeps
  the data's replicates not run, not the rule that left them out, so it shows counts the data
  could not have: before the check said so it rejected every such survey, 200 of 200 in #11's
  logged runs of 2026-11-18 and 2026-11-20. `gof_skip.pk_multiscale()` reads the pattern (no
  sample had a replicate run after its first positive, and some sample had one left), and the
  row is then not run and says why, as #21 did for occupancy; the table's last row is the
  check running on none of 200. The fit under that rule is sound (above). The pattern is not
  the protocol: a survey that planned fewer replicates of some samples and has few positives
  can show it too. How often was measured for occupancy (above) and not for this model, and
  what the check could do under a named rule is #38.
- **A rule that stops after a batch is not read, and the check rejected every sound survey
  measured under one.** On
  the scenario where the model holds, with replicates 4 to 6 not run in a sample whose first
  three showed a positive, the pattern showed in none of 20 surveys and the check rejected 20
  of 20 (`tests/testthat/test-recovery-multiscale-hard.R`, seed 61, 39 simulated surveys each;
  round 9's reviewer had 40 of 40). A positive sample there has replicates run after its
  first positive, which is what the pattern rules out. `?pk_diag_gof`, `?pk_fit_multiscale`
  and the article say so; #38 holds it.
- **A count the fit expects almost never is not guarded.** One sample in a class expecting
  0.008 adds over 100 to the statistic. The simulated surveys are drawn from the same fitted
  values, so the test's size holds (0.045); its power is what the table measures.

At the size the tests run it (40 surveys, 39 simulated surveys each) the counts were 0, 40 and
2 of 40, and the check ran on none of the 40 whose replicates stop.

## What this does not show

- **A stuck fitted value for theta or p**, and **a replicate covariate held to the bar.** The
  tests have surveys of each; no recovery design does.
- **A species that arrives or leaves between samples, and a positive from contamination.**
  Neither is simulated. Sites that are not independent are measured ("Sites that share
  water", above), for pairs and for DNA carried downstream, and no further.
