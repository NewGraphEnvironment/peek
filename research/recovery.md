# What each model is measured to do on simulated surveys

**Verified:** 2026-11-15; "Each guard shown red" 2026-11-16 · **Issues:** #3 (single-season
occupancy, and the method); #2 (its mutation rows); #11 to #14 add their models · **Produced by:** `data-raw/recovery_run.R <model>`, which writes
`recovery_designs.csv`, `recovery.csv`, `recovery_flags.csv`, `recovery_gof.csv` and
`recovery_starts.csv`; the tables
below are written from those by `data-raw/recovery_tables.R` · **Log:**
`data-raw/logs/recovery_run/*_occupancy.txt` · **Status:** occupancy measured and inside the bar on
every standard design; four models to come.

## What was decided

A model is in peek once it has been shown to recover the values a survey was simulated from,
and to say when it cannot. The bar was set at #3's plan gate (owner, 2026-11-15): on a design
inside the range we run, the mean estimate is within 0.02 of the truth on the probability scale
and the 95% interval holds the truth in at least 90% of fits. A design outside that range is
held to what it is measured to do, and a threshold is never loosened to pass.

Single-season occupancy, fitted by `unmarked::occu()` behind `pk_fit_occupancy()`, meets the
bar on all six standard designs, after one change to how it is fitted (below, "The default
start").

## How a model is measured

- **A design** is a kind of survey: its sites, visits and true values, a simulator, a fit, and
  the quantities held to account. A model's designs are in `R/recovery-<model>.R`.
- **Standard or hard is a rule about the design, written before its results exist.** For
  occupancy: at least 60 sites, psi between 0.3 and 0.7, and a probability of at least 0.8 that
  the visits made detect the species at a site that holds it. That describes the fits peeking
  runs, which are of its most-detected species.
- **Live, on every check:** `tests/testthat/test-recovery-<model>.R` runs 1,000 seeded surveys
  of each design and holds the standard ones to the bar. The gate said about 300. It became
  1,000 because a fit takes about 10 ms, and at 300 the seed decides a design near the margin:
  the plan review measured block means of +0.015 to +0.036 around a true bias of +0.025.
- **Logged:** `data-raw/recovery_run.R` runs 2,000 of each and refuses to write if a standard
  design misses the bar or has a fit that raised an error (`recovery_refused()`). The tables
  here are that run.
- **Who is counted.** Every fit returned counts toward bias and coverage. A fit with no
  interval counts as not covering. A fit that raised an error is counted apart and left out,
  which on a standard design stops the logged run. "Among the rest" is the fits with no failed
  check. A share of fits with a failed check is over the checks the fits ran: the
  goodness-of-fit check is not run in recovery, since its power is measured apart (below), so
  it has no share, and the flags table lists it as not run, not as a check that never failed.
- **What the tests cannot see.** At 1,000 surveys the Monte Carlo error of a coverage is
  0.007, so the tests tell a 95% interval from an 80% one and not from a 91% one. The bar's
  0.90 is a floor, not a claim that coverage is 95%.

## Occupancy

<!-- table: occupancy designs -->
| design | kind | quantity | truth | bias | MC error | coverage | meets the bar | fits with a failed check | checks run | bias among the rest | coverage among the rest |
|---|---|---|---|---|---|---|---|---|---|---|---|
| `camera_weeks` | standard | psi | 0.500 | +0.000 | 0.001 | 0.952 | yes | 0.000 | 8 of 9 | +0.000 | 0.952 |
| `camera_weeks` | standard | p | 0.300 | -0.000 | 0.001 | 0.944 | yes | 0.000 | 8 of 9 | -0.000 | 0.944 |
| `pcr_visits` | standard | psi | 0.400 | +0.000 | 0.001 | 0.951 | yes | 0.000 | 8 of 9 | +0.000 | 0.951 |
| `pcr_visits` | standard | p | 0.700 | -0.001 | 0.001 | 0.948 | yes | 0.000 | 8 of 9 | -0.001 | 0.948 |
| `drops` | standard | psi | 0.600 | +0.001 | 0.001 | 0.948 | yes | 0.000 | 8 of 9 | +0.001 | 0.948 |
| `drops` | standard | p | 0.400 | -0.001 | 0.001 | 0.945 | yes | 0.000 | 8 of 9 | -0.001 | 0.945 |
| `long_weak` | standard | psi | 0.500 | +0.007 | 0.002 | 0.966 | yes | 0.000 | 8 of 9 | +0.007 | 0.966 |
| `long_weak` | standard | p | 0.150 | -0.001 | 0.001 | 0.953 | yes | 0.000 | 8 of 9 | -0.001 | 0.953 |
| `covariates` | standard | psi at elev -1 | 0.269 | -0.002 | 0.001 | 0.960 | yes | 0.000 | 8 of 9 | -0.002 | 0.960 |
| `covariates` | standard | psi at elev 0 | 0.500 | +0.005 | 0.001 | 0.958 | yes | 0.000 | 8 of 9 | +0.005 | 0.958 |
| `covariates` | standard | psi at elev 1 | 0.731 | +0.007 | 0.002 | 0.956 | yes | 0.000 | 8 of 9 | +0.007 | 0.956 |
| `covariates` | standard | p at 2 days | 0.200 | -0.001 | 0.001 | 0.942 | yes | 0.000 | 8 of 9 | -0.001 | 0.942 |
| `covariates` | standard | p at 7 days | 0.347 | -0.001 | 0.001 | 0.955 | yes | 0.000 | 8 of 9 | -0.001 | 0.955 |
| `low_p` | hard | psi | 0.500 | +0.122 | 0.007 | 0.916 | no | 0.283 | 8 of 9 | -0.027 | 0.883 |
| `low_p` | hard | p | 0.100 | +0.007 | 0.001 | 0.722 | no | 0.283 | 8 of 9 | +0.032 | 0.947 |
| `small` | hard | psi | 0.500 | +0.039 | 0.004 | 0.986 | no | 0.018 | 8 of 9 | +0.031 | 0.986 |
| `small` | hard | p | 0.300 | -0.006 | 0.002 | 0.963 | yes | 0.018 | 8 of 9 | -0.003 | 0.979 |
| `rare` | hard | psi | 0.100 | +0.030 | 0.003 | 0.978 | no | 0.016 | 8 of 9 | +0.016 | 0.978 |
| `rare` | hard | p | 0.300 | -0.006 | 0.003 | 0.945 | yes | 0.016 | 8 of 9 | -0.001 | 0.960 |
| `closure` | hard | psi, against occupancy at a visit | 0.500 | +0.273 | 0.002 | 0.052 | no | 0.117 | 8 of 9 | +0.243 | 0.033 |
| `closure` | hard | psi, against sites ever used | 0.840 | -0.066 | 0.002 | 0.551 | no | 0.117 | 8 of 9 | -0.095 | 0.598 |
| `falling_p` | hard | psi | 0.700 | +0.057 | 0.002 | 0.995 | no | 0.004 | 8 of 9 | +0.056 | 0.995 |
| `falling_p_by_pass` | standard | psi | 0.700 | +0.002 | 0.001 | 0.954 | yes | 0.001 | 8 of 9 | +0.002 | 0.954 |
| `falling_p_by_pass` | standard | p at pass 1 | 0.600 | +0.002 | 0.001 | 0.950 | yes | 0.001 | 8 of 9 | +0.002 | 0.950 |
| `falling_p_by_pass` | standard | p at pass 2 | 0.400 | +0.001 | 0.001 | 0.950 | yes | 0.001 | 8 of 9 | +0.001 | 0.950 |
| `falling_p_by_pass` | standard | p at pass 3 | 0.200 | +0.000 | 0.001 | 0.956 | yes | 0.001 | 8 of 9 | +0.000 | 0.955 |
<!-- end table -->

What each design is, from the designs themselves (`R/recovery-occupancy.R`):

<!-- table: occupancy list -->
| design | kind | what survey it is |
|---|---|---|
| `camera_weeks` | standard | Camera weeks: 100 sites, 8 visits, psi 0.5, p 0.3 |
| `pcr_visits` | standard | PCR replicates as visits: 175 sites, 3 visits, psi 0.4, p 0.7 |
| `drops` | standard | Drops in groups: 138 sites with 4, 5, 6 visits (a third each), psi 0.6, p 0.4 |
| `long_weak` | standard | A long survey with weak detection: 60 sites, 12 visits, psi 0.5, p 0.15 |
| `covariates` | standard | Covariates: 150 sites, 8 visits, 0.1 of visits missing, logit psi = 1 * elev, logit p = -1.8 + 0.6 * log(days), days 1 to 7 |
| `low_p` | hard | Low detection, few visits: 100 sites, 3 visits, psi 0.5, p 0.1 |
| `small` | hard | A small survey: 20 sites, 5 visits, psi 0.5, p 0.3 |
| `rare` | hard | A rare species: 175 sites, 3 visits, psi 0.1, p 0.3 |
| `closure` | hard | Closure broken: 100 sites, 8 visits, psi 0.5, p 0.3, each site's state redrawn before a visit with probability 0.3 |
| `falling_p` | hard | Detection falling by pass, fitted with one p: 150 sites, psi 0.7, p 0.6, 0.4, 0.2 |
| `falling_p_by_pass` | standard | Detection falling by pass, fitted with a p for each pass: 150 sites, psi 0.7, p 0.6, 0.4, 0.2 |
<!-- end table -->

A design is hard when it is outside the rule above or breaks an assumption of the model on
purpose. `falling_p` and `falling_p_by_pass` are the same surveys, fitted with one p and with a
p for each pass.

### Inside the range

Every quantity on every standard design meets the bar. The largest bias is +0.007 and the
lowest coverage 0.942, and at most 0.001 of the fits on a standard design have a failed check
among the eight checks run, so those checks do not flag surveys the model fits well.

### Outside it

- **`low_p`.** Occupancy is biased +0.122 over all fits. In 0.281 of them the fit puts psi at 1
  and the boundary check flags it. Among the fits with no failed check the bias has the other
  sign, -0.027, and coverage is 0.883: with detection this low, the surveys that do not hit the
  boundary are the ones that happened to show few detections.
- **`small` and `rare`.** Occupancy is biased +0.039 and +0.030, outside the bar, and fewer than
  0.02 of fits have a failed check among the eight run. Coverage is above 0.97: the intervals
  are wide enough to hold the truth. None of the checks run says the estimate runs high.
- **`closure`.** The estimate is neither of the two things it might be read as: it is 0.273
  above occupancy at a visit, with the interval holding that in 0.052 of fits, and 0.066 below
  the share of sites the species used at some point. The plan expected it to be close to the
  second; it is not. 0.117 of fits fail one of the checks run, all at the boundary.
- **`falling_p`.** One p fitted to passes whose detection falls from 0.6 to 0.2 biases
  occupancy +0.057. A p for each pass (`falling_p_by_pass`, a standard design: it meets the
  rule, and the model fitted is the one the surveys were drawn from) brings every quantity
  inside the bar.

Which checks failed, where any did, and which were not run:

<!-- table: occupancy flags -->
| design | check | share of fits |
|---|---|---|
| `low_p` | optimiser | 0.076 |
| `low_p` | boundary: psi | 0.281 |
| `small` | optimiser | 0.004 |
| `small` | boundary: psi | 0.018 |
| `rare` | optimiser | 0.005 |
| `rare` | hessian | 0.004 |
| `rare` | standard_errors | 0.001 |
| `rare` | boundary: psi | 0.015 |
| `rare` | boundary: p | 0.004 |
| `closure` | hessian | 0.117 |
| `closure` | standard_errors | 0.094 |
| `closure` | boundary: psi | 0.117 |
| `falling_p` | hessian | 0.001 |
| `falling_p` | standard_errors | 0.001 |
| `falling_p` | boundary: psi | 0.004 |
| `falling_p_by_pass` | boundary: psi | 0.001 |
| every design | gof | not run |
<!-- end table -->

### Goodness of fit

The check is the parametric bootstrap of MacKenzie and Bailey's chi-square
(doi:10.1198/108571104X3361). Its statistic is held to four hand calculations in
`tests/testthat/test-pk_diag_gof.R`. How often it rejects at 0.05:

<!-- table: occupancy gof -->
| scenario | surveys | simulated surveys each | rejected at 0.05 | median p |
|---|---|---|---|---|
| model holds: 100 sites, 8 visits, psi 0.5, p 0.3 | 200 | 99 | 0.040 | 0.50 |
| detection differs among sites: 100 sites, 8 visits, psi 0.5, p 0.6, 0.1 | 200 | 99 | 0.545 | 0.04 |
| detection differs strongly among sites: 200 sites, 5 visits, psi 0.9, p 0.95, 0.05 | 200 | 99 | 1.000 | 0.01 |
| closure broken: 100 sites, 8 visits, psi 0.5, p 0.3, state redrawn with probability 0.3 | 200 | 99 | 0.130 | 0.27 |
<!-- end table -->

Where the model holds, the check rejects at about its level. It rejects every survey with a
large departure and about half of those with a moderate one, and it passes broken closure in
0.87 of surveys. So a pass is weak evidence that the assumptions hold, and a rejection is strong
evidence that they do not. At the size the tests run it (40 surveys, 39 simulated surveys each)
the counts were 0, 15 and 4 of 40 for the first, second and last scenario.

### The default start

The plan review's probe found that `unmarked::occu()`, from its default starting values (every
coefficient 0), can stop with psi at 1, convergence code 0 and no warning, at a likelihood well
below the maximum. Reproduced on 1,000 surveys of the `long_weak` design: 46 fits with psi above
0.99, their log-likelihood a median of 4.54 below a fit started from the data; one of the 46
was a true boundary. A fourth case was already in the package's own tests, where `occu()` had
been used as the oracle for a fit with `p ~ effort` and returned a logit psi of 14.6.

`pk_fit_occupancy()` therefore fits twice, from the default and from the share of sites with a
detection and the detection rate at those sites, and keeps the default's fit unless the other's
log-likelihood is more than 0.001 higher. Two fits to the same optimum differ by about 1e-5, so
an ordinary fit is `occu()`'s own to the last digit. How often the kept fit came from the data:

<!-- table: occupancy starts -->
| design | surveys | kept from the data's start |
|---|---|---|
| `camera_weeks` | 2000 | 0.000 |
| `pcr_visits` | 2000 | 0.000 |
| `drops` | 2000 | 0.000 |
| `long_weak` | 2000 | 0.049 |
| `covariates` | 2000 | 0.001 |
| `falling_p_by_pass` | 2000 | 0.001 |
<!-- end table -->

unmarked 1.5.2 was the version on CRAN on the day. Nothing has been reported to its maintainers. The
general problem is known to them: an open pull request there (2026-07) shows by simulation that
another start often reaches a better likelihood, and a helper for trying several starts is
their chosen direction. The owner decided on 2026-11-16 to send nothing (peek#17).

### Each guard shown red

`data-raw/recovery_mutate.R` restores one defect at a time in a worktree of the commit and
runs the tests named for it, after showing that those tests pass with no defect.
At `c87d6e4` on 2026-11-16 all 83 defects were noticed, in 33 minutes
(`data-raw/logs/recovery_run/20261116_02_recovery_mutate_occupancy.txt`), and 98 of the suite's
105 tests turned red under at least one of them. The 7 that did not test something no defect
in the model's code reaches: how a fit prints (1), a seed giving the same result twice (3), the
naming scheme (2) and DESCRIPTION's tagline (1). Three rows came with #22: a check no fit ran
logged as a share of 0, a share taken over the fits that ran the check, and the logged run's
refusal blind to fits that raised an error. The run before it, at `7175d6a` (80 defects, 102
tests, `20261116_recovery_mutate_occupancy.txt`), left an eighth test, the bundle's own record
of which designs meet the bar, with no such reason; the reversed-bar row now runs the bundle's
tests as well, and run that way the test goes red
(`20261116_recovery_mutate_occupancy_bar-reversed.txt`, at `7e4d0d1`).

The table was run again at `4d80da9` on 2026-11-16, after #2 added 101 rows for the
detection-record table and the steps after the read (the table's check, events, effort and
the occupancy history): all 181 defects were noticed, in 54 minutes
(`data-raw/logs/recovery_run/20261116_03_recovery_mutate_occupancy.txt`), and 145 of the
suite's 152 tests turned red. The 7 that did not are the seven above. So every test of the
four new functions is shown red, and none is on the list.

Six of the new rows restore a guard whose input a later line then refuses in other words
(a table that is not a data frame, a missing column, a visit of zero days, units with no
dates, two strings for `visit`). Their tests go red on the wording, and the input is refused
either way. How #2's review got from "a row per guard" to "every documented behaviour tied
to an expectation that was seen to fail" is in its archive
(`planning/archive/2026-11-issue-2-detection-record-table/review-close.md`).

What it reaches is a defect in the package's code that a test exists to catch: in the
simulator, the fit, the checks, the harness and the designs. It cannot reach a guard that is
not a test of `R/`: the article's `stopifnot()`s, the scripts' refusals and the workflow's
`noindex` job were each shown red by hand when they were written. One limit shows in its rows:
a 90% interval returned as a 95% one is noticed by the tests that compare an interval with
`unmarked`'s, and not by the recovery tests, whose floor is 0.90.

Six review rounds went over this branch, and each of the last five found something inside the
fixes of the round before. Two lessons came out of that, and both are now how the work is done.

- **A guard is not finished until it has been seen red.** Guards written beside a fix kept
  passing with the defect put back: a p-value standing in for a statistic, a test whose data
  could not reach the defect, a description checked by which numbers it held, a tolerance wider
  than the number it compared, an error pattern that another error also matched. Each row above
  is that check made repeatable, and the script counts the tests no row reaches.
- **One design, not two.** `pk_fit_occupancy()` used to give unmarked the caller's formulas and
  build a design matrix of its own beside unmarked's. Five rounds each found a case where the
  two disagreed, and each patch made another. The fit now builds each design once, from the
  data it keeps, and hands unmarked the columns. The logged run after that change reproduced
  every number in `recovery.csv`.

## What this does not show

- **Real data.** Every survey here is simulated from the model that is then fitted, apart from
  the hard cases that break one assumption on purpose. Heterogeneity among sites, observers
  who differ, and detections that are not independent are not here.
- **Depletion.** `falling_p` is detection that differs by pass. It has no abundance and no
  dependence between passes, so it does not answer whether occupancy can be fitted to
  electrofishing passes; #12's simulator has abundance.
- **Bayesian fits.** None is taken. The convergence checks here are for an optimiser.
