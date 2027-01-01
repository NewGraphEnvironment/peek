# A penalised fit on simulated surveys

**Verified:** 2026-11-28 · **Issues:** #23 (the measurement); #31 (the bootstrap interval); #33 (how far a penalty moves one survey; #107 builds it, if at all); #70 (the designs searched on a form) · **Produced by:** `data-raw/recovery_run-penalised.R`, which writes `recovery_penalised.csv`, `recovery_penalised_bootstrap.csv` and `recovery_sensitivity.csv`; the tables here are written from those by `data-raw/recovery_tables.R` · **Log:** `data-raw/logs/recovery_run/*_recovery_run-penalised_*`

peek fits by maximum likelihood on purpose (owner, 2026-11-16, #18). Both books it was read
against propose a weak prior for the case `low_p` shows, an estimate that runs to the edge
(`research/bayesian_alignment.md`, row `likelihood_no_prior`). This measures one, as a
measurement and not a change (#23). `data-raw/recovery_run-penalised.R` fits every design with
`unmarked::occuPEN(pen.type = "Bayes")` standing in for `unmarked::occu()` inside
`pk_fit_occupancy()`, on the same 2,000 surveys as the tables above. Everything else is the
package's own: the two starts, the checks, and `predict()`. Its tables are from the run logged
in `data-raw/logs/recovery_run/20261128_i70_recovery_run-penalised_occupancy.txt`, made on the
Apple M4 Max (its header reads `cpu Apple M4 Max`); the run before it,
`20261116_04_recovery_run-penalised_occupancy.txt`, gave the same rows on every design but the
three searched on a form. The script writes only where its unpenalised fits reproduce
`recovery.csv`, so on another machine `split` stops it (#35).

- **The penalty.** It is a Normal(0, sd) prior on every logit coefficient, intercepts
  included, and the estimate is its mode. It pulls each coefficient toward 0, a probability of
  one half. The fitted probabilities need not follow, since the mode is joint: on `rare`,
  detection moves away from one half at every scale.
- **The three scales,** fixed before any result: sd 10 (BDA3 p. 418, for a constant term),
  2.5 (BDA3 pp. 418-419, for a coefficient) and 1.5 (Rethinking p. 328, for a logit intercept).
  occuPEN puts one scale on every coefficient. So on an intercept-only design sd 10 and 1.5 are
  a book's prior for an intercept, and sd 2.5 is BDA3's coefficient scale put on intercepts,
  a point between them.
- **The interval** is the normal approximation at the penalised mode, from the Hessian of
  occuPEN's own objective. occuPEN computes none itself. Its bootstrap is measured below, under
  "The bootstrap interval" (#31).
- **A fit flagged at a boundary has no interval** (#19, above) and counts as not covering. That
  is why, on the designs with fits at the edge, coverage of occupancy under maximum likelihood
  is below coverage under a penalty that takes those fits off the edge: on `low_p`, 0.635
  against 0.916 at sd 10. The first run of this table, before #19, counted an interval of
  nearly 0 to 1 as covering (0.916 for both).
- **On `covariates`, `split` and `falling_p_by_pass` the penalty acts on the form's
  coefficients** (owner, 2026-11-28, #70), since #85 `pk_fit_occupancy()` searches each design of
  two or more independent columns on its form and occuPEN stands in for `occu()` there. The form's
  covariate columns are centred with a mean square of 1, so an sd of 1, and its intercept is the
  logit at the covariates' means; for a factor such as the passes, at the mean of its dummy
  columns, which is no one pass. BDA3 sets its scale of 2.5 on inputs centred and scaled to an sd
  of 0.5 (p. 415), so sd 2.5 on the form's columns is BDA3's scale on an input of sd 1, the same as
  sd 5 on BDA3's inputs: about half as strong. A rescaling or a shift of a covariate leaves the
  form, and so the penalised fit, where it was (`tests/testthat/test-penalty-units.R`); on the
  columns as written it would not. Measured on the form, 34 of these three designs' 40 rows
  moved, ML rows among them (now `recovery.csv`'s since #93); none of the other designs' 84 rows
  did.
- **Two designs were added for this.** Their surveys are `low_p`'s, with occupancy 0.2 and
  0.8, because `low_p`'s truth is one half, the probability every coefficient is pulled toward.
- **Checked first.** At a penalty of zero, the stand-in gives the package's fit on every
  survey, intervals and checks included. The unpenalised rows of the twelve package designs below
  are `research/recovery.csv`'s, reproduced; the two added designs' rows are new.

<!-- table: occupancy penalised -->
| design | kind | quantity | truth | bias, ML | bias, sd 10 | bias, sd 2.5 | bias, sd 1.5 | coverage, ML | coverage, sd 10 | coverage, sd 2.5 | coverage, sd 1.5 |
|---|---|---|---|---|---|---|---|---|---|---|---|
| `camera_weeks` | standard | psi | 0.500 | +0.000 | +0.000 | +0.000 | +0.000 | 0.952 | 0.952 | 0.953 | 0.954 |
| `camera_weeks` | standard | p | 0.300 | -0.000 | -0.000 | +0.000 | +0.001 | 0.944 | 0.944 | 0.946 | 0.946 |
| `pcr_visits` | standard | psi | 0.400 | +0.000 | +0.000 | +0.001 | +0.002 | 0.951 | 0.951 | 0.950 | 0.952 |
| `pcr_visits` | standard | p | 0.700 | -0.001 | -0.001 | -0.001 | -0.003 | 0.948 | 0.949 | 0.949 | 0.950 |
| `drops` | standard | psi | 0.600 | +0.001 | +0.001 | -0.000 | -0.001 | 0.948 | 0.948 | 0.948 | 0.948 |
| `drops` | standard | p | 0.400 | -0.001 | -0.001 | -0.001 | +0.000 | 0.945 | 0.945 | 0.945 | 0.944 |
| `long_weak` | standard | psi | 0.500 | +0.007 | +0.007 | +0.005 | +0.002 | 0.966 | 0.966 | 0.966 | 0.965 |
| `long_weak` | standard | p | 0.150 | -0.001 | -0.001 | +0.000 | +0.002 | 0.953 | 0.954 | 0.953 | 0.950 |
| `covariates` | standard | psi at elev -1 | 0.269 | -0.002 | -0.001 | +0.000 | +0.003 | 0.960 | 0.960 | 0.959 | 0.960 |
| `covariates` | standard | psi at elev 0 | 0.500 | +0.005 | +0.005 | +0.004 | +0.002 | 0.958 | 0.958 | 0.958 | 0.958 |
| `covariates` | standard | psi at elev 1 | 0.731 | +0.007 | +0.007 | +0.004 | -0.001 | 0.956 | 0.957 | 0.956 | 0.955 |
| `covariates` | standard | p at 2 days | 0.200 | -0.001 | -0.001 | -0.000 | +0.001 | 0.942 | 0.942 | 0.943 | 0.946 |
| `covariates` | standard | p at 7 days | 0.347 | -0.001 | -0.001 | -0.001 | +0.000 | 0.955 | 0.955 | 0.954 | 0.954 |
| `low_p` | hard | psi | 0.500 | +0.122 | +0.095 | -0.025 | -0.095 | 0.635 | 0.916 | 0.916 | 0.891 |
| `low_p` | hard | p | 0.100 | +0.007 | +0.009 | +0.024 | +0.042 | 0.722 | 0.760 | 0.962 | 0.951 |
| `small` | hard | psi | 0.500 | +0.039 | +0.036 | +0.021 | +0.009 | 0.969 | 0.986 | 0.984 | 0.981 |
| `small` | hard | p | 0.300 | -0.006 | -0.006 | +0.001 | +0.010 | 0.963 | 0.963 | 0.964 | 0.966 |
| `rare` | hard | psi | 0.100 | +0.030 | +0.027 | +0.021 | +0.024 | 0.964 | 0.978 | 0.978 | 0.980 |
| `rare` | hard | p | 0.300 | -0.006 | -0.006 | -0.007 | -0.009 | 0.945 | 0.949 | 0.953 | 0.962 |
| `closure` | hard | psi, against occupancy at a visit | 0.500 | +0.273 | +0.256 | +0.250 | +0.241 | 0.029 | 0.035 | 0.029 | 0.030 |
| `closure` | hard | psi, against sites ever used | 0.840 | -0.066 | -0.083 | -0.089 | -0.099 | 0.528 | 0.643 | 0.612 | 0.537 |
| `falling_p` | hard | psi | 0.700 | +0.057 | +0.056 | +0.049 | +0.039 | 0.991 | 0.994 | 0.993 | 0.986 |
| `split` | hard | p | 0.900 | +0.000 | -0.000 | -0.002 | -0.006 | 0.951 | 0.949 | 0.954 | 0.950 |
| `falling_p_by_pass` | standard | psi | 0.700 | +0.002 | +0.002 | -0.001 | -0.007 | 0.954 | 0.954 | 0.951 | 0.946 |
| `falling_p_by_pass` | standard | p at pass 1 | 0.600 | +0.002 | +0.002 | +0.004 | +0.006 | 0.950 | 0.950 | 0.949 | 0.952 |
| `falling_p_by_pass` | standard | p at pass 2 | 0.400 | +0.001 | +0.001 | +0.003 | +0.005 | 0.950 | 0.952 | 0.951 | 0.953 |
| `falling_p_by_pass` | standard | p at pass 3 | 0.200 | +0.000 | +0.000 | +0.001 | +0.004 | 0.956 | 0.956 | 0.955 | 0.954 |
| `low_p_psi_0.2` | hard | psi | 0.200 | +0.410 | +0.270 | +0.041 | -0.002 | 0.663 | 0.961 | 0.961 | 0.966 |
| `low_p_psi_0.2` | hard | p | 0.100 | +0.002 | +0.005 | +0.025 | +0.042 | 0.410 | 0.929 | 0.964 | 0.964 |
| `low_p_psi_0.8` | hard | psi | 0.800 | -0.014 | -0.039 | -0.145 | -0.222 | 0.525 | 0.892 | 0.855 | 0.739 |
| `low_p_psi_0.8` | hard | p | 0.100 | +0.012 | +0.014 | +0.030 | +0.047 | 0.917 | 0.943 | 0.954 | 0.906 |
<!-- end table -->

The share of fits each fit puts within 0.01 of 0 or 1, which the boundary check flags:

<!-- table: occupancy penalised_boundary -->
| design | psi, ML | psi, sd 10 | psi, sd 2.5 | psi, sd 1.5 | p, ML | p, sd 10 | p, sd 2.5 | p, sd 1.5 |
|---|---|---|---|---|---|---|---|---|
| `camera_weeks` | 0.000 | 0.000 | 0.000 | 0.000 | 0.000 | 0.000 | 0.000 | 0.000 |
| `pcr_visits` | 0.000 | 0.000 | 0.000 | 0.000 | 0.000 | 0.000 | 0.000 | 0.000 |
| `drops` | 0.000 | 0.000 | 0.000 | 0.000 | 0.000 | 0.000 | 0.000 | 0.000 |
| `long_weak` | 0.000 | 0.000 | 0.000 | 0.000 | 0.000 | 0.000 | 0.000 | 0.000 |
| `covariates` | 0.000 | 0.000 | 0.000 | 0.000 | 0.000 | 0.000 | 0.000 | 0.000 |
| `low_p` | 0.281 | 0.000 | 0.000 | 0.000 | 0.000 | 0.000 | 0.000 | 0.000 |
| `small` | 0.018 | 0.000 | 0.000 | 0.000 | 0.000 | 0.000 | 0.000 | 0.000 |
| `rare` | 0.015 | 0.000 | 0.000 | 0.000 | 0.004 | 0.000 | 0.000 | 0.000 |
| `closure` | 0.117 | 0.000 | 0.000 | 0.000 | 0.000 | 0.000 | 0.000 | 0.000 |
| `falling_p` | 0.004 | 0.002 | 0.000 | 0.000 | 0.000 | 0.000 | 0.000 | 0.000 |
| `split` | 0.766 | 0.029 | 0.000 | 0.000 | 0.000 | 0.000 | 0.000 | 0.000 |
| `falling_p_by_pass` | 0.001 | 0.000 | 0.000 | 0.000 | 0.000 | 0.000 | 0.000 | 0.000 |
| `low_p_psi_0.2` | 0.297 | 0.000 | 0.000 | 0.000 | 0.067 | 0.000 | 0.000 | 0.000 |
| `low_p_psi_0.8` | 0.368 | 0.002 | 0.000 | 0.000 | 0.000 | 0.000 | 0.000 | 0.000 |
<!-- end table -->

What it shows:

- **Inside the range, every design stays inside the bar.** Every standard design meets the bar
  at every penalty.
  The largest bias under a penalty is +0.007 (occupancy on `long_weak` at sd 10; on
  `falling_p_by_pass` at sd 1.5 it is -0.007), and the lowest coverage under a penalty 0.942.
- **The boundary check stops firing.** At sd 2.5 and 1.5 no fit on any design is at the
  boundary. At sd 10 the share is at most 0.002, apart from `split`, where it is 0.029.
- **On the three low-detection designs, every penalty lowers mean occupancy and raises mean
  detection, whatever the truth.** It removes the fits at occupancy 1 (all of them at sd 2.5
  and 1.5), and detection rises with it:
  - At occupancy 0.2, the fits that ran to 1 go, and the bias falls from +0.410 to +0.041 at
    sd 2.5.
  - At 0.5, it falls from +0.122 to -0.025 at sd 2.5 and overshoots to -0.095 at sd 1.5.
  - At 0.8, where a fit at 1 was near the truth, maximum likelihood was within -0.014. The
    penalty drags it to -0.145 at sd 2.5 and -0.222 at sd 1.5, with coverage 0.739.

  No penalty brings all three within the bar, and the scale that brings occupancy nearest at
  0.2 is the one furthest off at 0.8. Detection rises on all three, to between +0.042 and +0.047
  at sd 1.5, outside the bar. On `low_p` its coverage rises from 0.722 to 0.962 at sd 2.5.
- **Where the model is wrong, it does not fix it.** On `closure`, occupancy against occupancy
  at a visit falls from +0.273 to +0.241 at sd 1.5, with coverage 0.030, and against the sites
  ever used it worsens from -0.066 to -0.099. `falling_p` falls by a third, from +0.057 to
  +0.039, and stays outside the bar.
- **One hard design comes inside the bar.** `small` falls from +0.039 to +0.009 at sd 1.5, the
  one hard design a penalty brings within the bar (at sd 2.5 it is just outside, +0.021).
  `rare` comes nearest at sd 2.5, just outside at +0.021, and is +0.024 at sd 1.5.

So at low detection a penalty trades a flagged failure for an unflagged bias whose sign and
size depend on the truth and the scale (at sd 1.5 all three are negative). With maximum
likelihood, 0.281 of `low_p`'s fits are at the edge and say so. With a penalty, none is, and
mean occupancy is lowered whatever the truth.

Two limits on the reading:

- On `covariates`, `split` and `falling_p_by_pass` the scale is not the books' even on the
  form: its covariate columns have an sd of 1 where BDA3's inputs have 0.5 (pp. 415, 418), and
  occuPEN puts the coefficients' scale on the intercept as well, where BDA3 puts 10.
- occuPEN's penalty is the occupancy literature's, so the method is read against it with #8.

If a penalty were ever adopted, the cost would be:

- every fit would move, so an ordinary fit would stop being `occu()`'s own to the last digit;
- the tests that hold the fit to `occu()` would go;
- every standard design would have to meet the bar again in the package's own logged run.

**Decided (owner, 2026-11-16): peek stays maximum likelihood.** A penalty swaps a failure the
boundary check flags for a bias nothing flags, whose sign depends on a truth the survey cannot
tell, and on the standard designs it changes nothing worth the cost above. This is revisited only
if the method's own paper, Hutchinson et al. 2015 (read with the detection literature for #8),
gives a reason. Using a weak penalty as a check instead, flagging a survey whose estimate it
moves, was measured for #33 (below) and is built, if at all, at #107.

## The bootstrap interval

Measured for #31: the same penalised fits, with unmarked's nonparametric bootstrap (`nonparboot()`, 100 resamples a
fit) in place of the Hessian's interval: every design at 2,000 surveys, the run logged in
`data-raw/logs/recovery_run/20261128_i70_recovery_run-penalised_occupancy_bootstrap.txt` (M4 Max,
`data-raw/recovery_run-penalised.R 2000 bootstrap 100`), written to
`research/recovery_penalised_bootstrap.csv` after its unpenalised fits reproduced `recovery.csv`.
Its estimates are the Hessian run's, survey for survey, wherever no bootstrap covariance failed to
invert (`data-raw/recovery_tables.R` holds the two runs' means equal there); only the interval
differs. How it is read:

- **Both of the package's starts are bootstrapped,** so a fit costs two bootstraps.
- **A resample is refitted from the start its fit was given,** without the package's two-start
  rule: the default start's resamples refit from the default, where a fit can stop at psi = 1.
- **The package reads the interval through `unmarked::vcov()`,** so the script stores the inverse
  of the bootstrap covariance as the fit's Hessian, and the Hessian check then reads a bootstrap
  precision.
- **A covariance `solve()` cannot invert drops that start's fit.** The run counts them: 6 at each
  penalty on `low_p_psi_0.2`, from 3 surveys where both starts failed, which then count as fits
  that raised an error (1,997 surveys), and none on any other design. A fit whose search did not
  converge is not bootstrapped, since unmarked 1.5.2's `nonparboot()` would never return on it
  (the conventions repo's issue 1360); the run had none.

<!-- table: occupancy penalised_bootstrap -->
| design | kind | quantity | truth | coverage, ML | Hessian, sd 10 | bootstrap, sd 10 | Hessian, sd 2.5 | bootstrap, sd 2.5 | Hessian, sd 1.5 | bootstrap, sd 1.5 |
|---|---|---|---|---|---|---|---|---|---|---|
| `camera_weeks` | standard | psi | 0.500 | 0.952 | 0.952 | 0.950 | 0.953 | 0.950 | 0.954 | 0.950 |
| `camera_weeks` | standard | p | 0.300 | 0.944 | 0.944 | 0.944 | 0.946 | 0.943 | 0.946 | 0.943 |
| `pcr_visits` | standard | psi | 0.400 | 0.951 | 0.951 | 0.948 | 0.950 | 0.948 | 0.952 | 0.949 |
| `pcr_visits` | standard | p | 0.700 | 0.948 | 0.949 | 0.950 | 0.949 | 0.951 | 0.950 | 0.948 |
| `drops` | standard | psi | 0.600 | 0.948 | 0.948 | 0.950 | 0.948 | 0.949 | 0.948 | 0.947 |
| `drops` | standard | p | 0.400 | 0.945 | 0.945 | 0.942 | 0.945 | 0.942 | 0.944 | 0.942 |
| `long_weak` | standard | psi | 0.500 | 0.966 | 0.966 | 0.974 | 0.966 | 0.967 | 0.965 | 0.961 |
| `long_weak` | standard | p | 0.150 | 0.953 | 0.954 | 0.944 | 0.953 | 0.939 | 0.950 | 0.934 |
| `covariates` | standard | psi at elev -1 | 0.269 | 0.960 | 0.960 | 0.968 | 0.959 | 0.962 | 0.960 | 0.958 |
| `covariates` | standard | psi at elev 0 | 0.500 | 0.958 | 0.958 | 0.967 | 0.958 | 0.962 | 0.958 | 0.958 |
| `covariates` | standard | psi at elev 1 | 0.731 | 0.956 | 0.957 | 0.967 | 0.956 | 0.962 | 0.955 | 0.953 |
| `covariates` | standard | p at 2 days | 0.200 | 0.942 | 0.942 | 0.942 | 0.943 | 0.940 | 0.946 | 0.938 |
| `covariates` | standard | p at 7 days | 0.347 | 0.955 | 0.955 | 0.949 | 0.954 | 0.947 | 0.954 | 0.947 |
| `low_p` | hard | psi | 0.500 | 0.635 | 0.916 | 0.726 | 0.916 | 0.838 | 0.891 | 0.838 |
| `low_p` | hard | p | 0.100 | 0.722 | 0.760 | 0.737 | 0.962 | 0.725 | 0.951 | 0.703 |
| `small` | hard | psi | 0.500 | 0.969 | 0.986 | 0.982 | 0.984 | 0.961 | 0.981 | 0.947 |
| `small` | hard | p | 0.300 | 0.963 | 0.963 | 0.916 | 0.964 | 0.911 | 0.966 | 0.904 |
| `rare` | hard | psi | 0.100 | 0.964 | 0.978 | 0.980 | 0.978 | 0.970 | 0.980 | 0.949 |
| `rare` | hard | p | 0.300 | 0.945 | 0.949 | 0.947 | 0.953 | 0.928 | 0.962 | 0.906 |
| `closure` | hard | psi, against occupancy at a visit | 0.500 | 0.029 | 0.035 | 0.174 | 0.029 | 0.047 | 0.030 | 0.036 |
| `closure` | hard | psi, against sites ever used | 0.840 | 0.528 | 0.643 | 0.714 | 0.612 | 0.647 | 0.537 | 0.539 |
| `falling_p` | hard | psi | 0.700 | 0.991 | 0.994 | 0.992 | 0.993 | 0.959 | 0.986 | 0.938 |
| `split` | hard | p | 0.900 | 0.951 | 0.949 | 0.949 | 0.954 | 0.945 | 0.950 | 0.925 |
| `falling_p_by_pass` | standard | psi | 0.700 | 0.954 | 0.954 | 0.955 | 0.951 | 0.948 | 0.946 | 0.941 |
| `falling_p_by_pass` | standard | p at pass 1 | 0.600 | 0.950 | 0.950 | 0.948 | 0.949 | 0.946 | 0.952 | 0.946 |
| `falling_p_by_pass` | standard | p at pass 2 | 0.400 | 0.950 | 0.952 | 0.947 | 0.951 | 0.945 | 0.953 | 0.945 |
| `falling_p_by_pass` | standard | p at pass 3 | 0.200 | 0.956 | 0.956 | 0.965 | 0.955 | 0.962 | 0.954 | 0.958 |
| `low_p_psi_0.2` | hard | psi | 0.200 | 0.663 | 0.961 | 0.636 | 0.961 | 0.873 | 0.966 | 0.891 |
| `low_p_psi_0.2` | hard | p | 0.100 | 0.410 | 0.929 | 0.443 | 0.964 | 0.432 | 0.964 | 0.473 |
| `low_p_psi_0.8` | hard | psi | 0.800 | 0.525 | 0.892 | 0.776 | 0.855 | 0.796 | 0.739 | 0.465 |
| `low_p_psi_0.8` | hard | p | 0.100 | 0.917 | 0.943 | 0.912 | 0.954 | 0.880 | 0.906 | 0.733 |
<!-- end table -->

What it shows:

- **On the standard designs the two intervals agree closely.** The bootstrap covers the truth in
  0.934 to 0.974 of fits, the Hessian in 0.942 to 0.966, both at or above the bar's 0.90 on
  every quantity and penalty.
- **On the low-detection designs the bootstrap covers far less.** On `low_p` occupancy's coverage
  is 0.726 to 0.838 against the Hessian's 0.891 to 0.916, and detection's 0.703 to 0.737 against
  0.760 to 0.962; at occupancy 0.2 detection's is 0.432 to 0.473 against 0.929 to 0.964. Why is
  not measured here.
- **Where the Hessian's interval covers less than 0.90, the bootstrap's covers less again,** on
  every such row but `closure`'s. On `closure`, whose model does not hold, it covers more and
  still far from 0.90 (0.174 against 0.035 for occupancy at a visit, at sd 10).

So the bootstrap gives a penalised fit no better interval than the normal approximation #23
measured: about as good on the standard designs, and short of it at low detection. The Hessian's
interval stays the one these tables hold the penalty to. On a shared M4 Max a bootstrapped penalty
took 2,328 to 9,146 s for a design's 2,000 surveys on twelve designs, about 14,600 s on
`falling_p_by_pass` and 16,600 s on `covariates`: 1.2 to 8.3 s a survey.

## How far a weak penalty moves one survey

Measured for #33. The design means above say a weak penalty barely moves an estimate where the data decide it and
moves it a lot where they do not. This measures it survey by survey, as a possible check. The
Hessian run above also refits each survey at sd 2.5 and compares, for each quantity a design is
held to, the package's estimate with the refit's and the truth, noting whether the package's fit
failed a boundary row; `research/recovery_sensitivity.csv` keeps one summary row a design. A survey's **move** is the largest
difference between the two fits, on the probability scale, over its quantities.

The rule was fixed at #70's gate (owner, 2026-11-28), before any result. A survey is flagged when
its move is above 0.02. The check adds signal only if (a) every standard design flags at most 2%
of its surveys, and (b) on `small` or `rare`, at least 5% of the surveys the boundary check does
not flag are flagged, and their mean absolute error in occupancy is at least twice that of the
unflagged ones. Each part carries its margin in Monte Carlo errors: for a share, the standard error
a share on the line would have over those surveys; for the ratio, the delta method's.

<!-- table: occupancy sensitivity -->
| design | kind | median move | 90% | 99% | flagged | flagged surveys also at the boundary | flagged, of those not at the boundary | mean error in psi, flagged | not flagged | ratio | rule's part | margin (MC errors) |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| `camera_weeks` | standard | 0.0005 | 0.0008 | 0.0013 | 0.000 |   0 | 0.000 |  | 0.043 |  | a: yes | 6.4 |
| `pcr_visits` | standard | 0.0008 | 0.0010 | 0.0012 | 0.000 |   0 | 0.000 |  | 0.030 |  | a: yes | 6.4 |
| `drops` | standard | 0.0007 | 0.0013 | 0.0020 | 0.000 |   0 | 0.000 |  | 0.040 |  | a: yes | 6.4 |
| `long_weak` | standard | 0.0016 | 0.0047 | 0.0113 | 0.003 |   0 | 0.003 | 0.249 | 0.064 | 3.87 | a: yes | 5.6 |
| `covariates` | standard | 0.0027 | 0.0050 | 0.0092 | 0.001 |   0 | 0.001 |  |  |  | a: yes | 6.2 |
| `low_p` | hard | 0.0872 | 0.3547 | 0.5447 | 0.705 | 563 | 0.589 | 0.164 | 0.222 | 0.74 |  |  |
| `small` | hard | 0.0074 | 0.0436 | 0.2250 | 0.238 |  35 | 0.225 | 0.210 | 0.095 | 2.21 | b: yes | 35.6, 3.0 |
| `rare` | hard | 0.0039 | 0.0079 | 0.6283 | 0.041 |  29 | 0.027 | 0.270 | 0.033 | 8.15 | b: no | -4.7, 8.1 |
| `closure` | hard | 0.0051 | 0.1167 | 0.2159 | 0.117 | 235 | 0.000 |  |  |  |  |  |
| `falling_p` | hard | 0.0055 | 0.0144 | 0.0403 | 0.044 |   9 | 0.040 | 0.207 | 0.066 | 3.12 |  |  |
| `split` | hard | 0.0022 | 0.0027 | 0.0034 | 0.001 |   0 | 0.002 |  |  |  |  |  |
| `falling_p_by_pass` | standard | 0.0027 | 0.0065 | 0.0162 | 0.008 |   1 | 0.007 | 0.206 | 0.048 | 4.26 | a: yes | 3.8 |
| `low_p_psi_0.2` | hard | 0.4914 | 0.7834 | 0.8518 | 0.601 | 725 | 0.374 | 0.656 | 0.077 | 8.48 |  |  |
| `low_p_psi_0.8` | hard | 0.1416 | 0.2478 | 0.3200 | 0.875 | 737 | 0.801 | 0.152 | 0.394 | 0.38 |  |  |
<!-- end table -->

What it shows:

- **The check adds signal, by the rule.** Every standard design flags at most 0.008 of its
  surveys (`falling_p_by_pass`; none on three of the six), margins 3.8 to 6.4. On `small` it flags
  0.225 of the surveys the boundary check passes, and their occupancy is off by 0.210 against the
  rest's 0.095, a ratio of 2.21: margins 35.6 and 3.0. `rare` falls short, 0.027 of those surveys
  flagged (margin -4.7), though they are off by 8.15 times as much.
- **On the low-detection designs a move does not reliably mark a worse fit.** The rule did not
  read them. On `low_p` and at occupancy 0.8 the flagged surveys the boundary check passes are
  off by less than the rest (ratios 0.74 and 0.38); there the penalty drags estimates toward one
  half. At occupancy 0.2 the ratio is 8.48.
- **Where the model is wrong it adds nothing.** Every survey `closure` flags, 0.117 of them, the
  boundary check flags too.

Building it, a diagnostics row every later model would carry, is #107, with the questions above
for its gate. peek stays maximum likelihood either way: the check would refit with a penalty and
report the move, not report the penalised estimate.
