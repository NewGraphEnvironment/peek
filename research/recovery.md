# What each model is measured to do on simulated surveys

**Verified:** 2026-11-15; "Each guard shown red" and "A penalised fit" 2026-11-16 · **Issues:** #3
(single-season occupancy, and the method); #2 (its mutation rows); #23 (a penalised fit); #11 to
#14 add their models; #31 the bootstrap interval · **Produced by:** `data-raw/recovery_run.R <model>`, which writes
`recovery_designs.csv`, `recovery.csv`, `recovery_flags.csv`, `recovery_gof.csv` and
`recovery_starts.csv`, and `data-raw/recovery_run-penalised.R`, which writes
`recovery_penalised.csv`; the tables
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

### A penalised fit

peek fits by maximum likelihood on purpose (owner, 2026-11-16, #18). Both books it was read
against propose a weak prior for the case `low_p` shows, an estimate that runs to the edge
(`research/bayesian_alignment.md`, row `likelihood_no_prior`). This measures one, as a
measurement and not a change (#23). `data-raw/recovery_run-penalised.R` fits every design with
`unmarked::occuPEN(pen.type = "Bayes")` standing in for `unmarked::occu()` inside
`pk_fit_occupancy()`, on the same 2,000 surveys as the tables above. Everything else is the
package's own: the two starts, the checks, and `predict()`.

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
  occuPEN's own objective. occuPEN computes none itself; its bootstrap is #31.
- **Two designs were added for this.** Their surveys are `low_p`'s, with occupancy 0.2 and
  0.8, because `low_p`'s truth is one half, the probability every coefficient is pulled toward.
- **Checked first.** At a penalty of zero, the stand-in gives the package's fit on every
  survey, intervals and checks included. The unpenalised rows of the eleven package designs below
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
| `covariates` | standard | psi at elev 0 | 0.500 | +0.005 | +0.005 | +0.004 | +0.002 | 0.958 | 0.958 | 0.957 | 0.959 |
| `covariates` | standard | psi at elev 1 | 0.731 | +0.007 | +0.007 | +0.004 | -0.002 | 0.956 | 0.957 | 0.956 | 0.955 |
| `covariates` | standard | p at 2 days | 0.200 | -0.001 | -0.001 | +0.001 | +0.005 | 0.942 | 0.943 | 0.948 | 0.944 |
| `covariates` | standard | p at 7 days | 0.347 | -0.001 | -0.001 | -0.002 | -0.004 | 0.955 | 0.954 | 0.956 | 0.956 |
| `low_p` | hard | psi | 0.500 | +0.122 | +0.095 | -0.025 | -0.095 | 0.916 | 0.916 | 0.916 | 0.891 |
| `low_p` | hard | p | 0.100 | +0.007 | +0.009 | +0.024 | +0.042 | 0.722 | 0.760 | 0.962 | 0.951 |
| `small` | hard | psi | 0.500 | +0.039 | +0.036 | +0.021 | +0.009 | 0.986 | 0.986 | 0.984 | 0.981 |
| `small` | hard | p | 0.300 | -0.006 | -0.006 | +0.001 | +0.010 | 0.963 | 0.963 | 0.964 | 0.966 |
| `rare` | hard | psi | 0.100 | +0.030 | +0.027 | +0.021 | +0.024 | 0.978 | 0.978 | 0.978 | 0.980 |
| `rare` | hard | p | 0.300 | -0.006 | -0.006 | -0.007 | -0.009 | 0.945 | 0.949 | 0.953 | 0.962 |
| `closure` | hard | psi, against occupancy at a visit | 0.500 | +0.273 | +0.256 | +0.250 | +0.241 | 0.052 | 0.035 | 0.029 | 0.030 |
| `closure` | hard | psi, against sites ever used | 0.840 | -0.066 | -0.083 | -0.089 | -0.099 | 0.551 | 0.643 | 0.612 | 0.537 |
| `falling_p` | hard | psi | 0.700 | +0.057 | +0.056 | +0.049 | +0.039 | 0.995 | 0.995 | 0.993 | 0.986 |
| `falling_p_by_pass` | standard | psi | 0.700 | +0.002 | +0.002 | +0.001 | -0.000 | 0.954 | 0.955 | 0.955 | 0.957 |
| `falling_p_by_pass` | standard | p at pass 1 | 0.600 | +0.002 | +0.002 | -0.003 | -0.011 | 0.950 | 0.950 | 0.953 | 0.953 |
| `falling_p_by_pass` | standard | p at pass 2 | 0.400 | +0.001 | +0.001 | +0.002 | +0.004 | 0.950 | 0.951 | 0.952 | 0.952 |
| `falling_p_by_pass` | standard | p at pass 3 | 0.200 | +0.000 | +0.000 | +0.003 | +0.007 | 0.956 | 0.956 | 0.956 | 0.951 |
| `low_p_psi_0.2` | hard | psi | 0.200 | +0.410 | +0.270 | +0.041 | -0.002 | 0.960 | 0.961 | 0.961 | 0.966 |
| `low_p_psi_0.2` | hard | p | 0.100 | +0.002 | +0.005 | +0.025 | +0.042 | 0.475 | 0.929 | 0.964 | 0.964 |
| `low_p_psi_0.8` | hard | psi | 0.800 | -0.014 | -0.039 | -0.145 | -0.222 | 0.894 | 0.894 | 0.855 | 0.739 |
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
| `falling_p_by_pass` | 0.001 | 0.000 | 0.000 | 0.000 | 0.000 | 0.000 | 0.000 | 0.000 |
| `low_p_psi_0.2` | 0.297 | 0.000 | 0.000 | 0.000 | 0.067 | 0.000 | 0.000 | 0.000 |
| `low_p_psi_0.8` | 0.368 | 0.002 | 0.000 | 0.000 | 0.000 | 0.000 | 0.000 | 0.000 |
<!-- end table -->

What it shows:

- **Inside the range, every design stays inside the bar.** Every standard design meets the bar
  at every penalty.
  The largest bias is -0.011 (detection at pass 1 of `falling_p_by_pass`, at sd 1.5), and the
  lowest coverage under a penalty 0.943.
- **The boundary check stops firing.** At sd 2.5 and 1.5 no fit on any design is at the
  boundary. At sd 10 the share is at most 0.002.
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

- On `covariates` and `falling_p_by_pass` the slopes are not on the books' scale either. The
  penalty falls on the raw design columns: `elev` at sd 1, `log(days)` unscaled, and two
  treatment contrasts for the passes. BDA3 sets its scales after rescaling an input to sd 0.5
  (p. 418).
- occuPEN's penalty is the occupancy literature's, so the method is read against it with #8.

If a penalty were ever adopted, the cost would be:

- every fit would move, so an ordinary fit would stop being `occu()`'s own to the last digit;
- the tests that hold the fit to `occu()` would go;
- every standard design would have to meet the bar again in the package's own logged run.

The owner decides from these numbers whether peek stays as it is or offers one.

## What this does not show

- **Real data.** Every survey here is simulated from the model that is then fitted, apart from
  the hard cases that break one assumption on purpose. Heterogeneity among sites, observers
  who differ, and detections that are not independent are not here.
- **Depletion.** `falling_p` is detection that differs by pass. It has no abundance and no
  dependence between passes, so it does not answer whether occupancy can be fitted to
  electrofishing passes; #12's simulator has abundance.
- **Bayesian fits.** None is taken. The convergence checks here are for an optimiser.
