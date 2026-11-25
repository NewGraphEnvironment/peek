# Plan review for #68 (backlog move 3: multi-scale occupancy and the shared fit code)

Written 2026-11-25 by the session that resumed the parked baseline, before Phase 1. It is the
review of the plan another model wrote: the plan read against #68, #44, #40, #49 and #50 and
against the code each phase names, with three probes run on this checkout at `e5b37b9`. The
probes' code and output are in `findings.md`, "Probes for the plan review".

Each finding has a kind (Blocker, Gap, Ordering, Assumption, Scope, Acceptance), a verdict and
what the rewritten plan does with it. None of the four gate decisions is changed. Where a
decision left a detail open, the detail is settled as mechanism and recorded in
`task_plan.md`, "Decided in the plan review".

## What the probes measured

**#40, the QR search on the issue's 120 surveys** (150 sites, 3 samples, 3 replicates,
`x ~ N(30, 1)`, seeds 1 to 120). Each design of two or more columns was searched on `Q * sqrt(n)`
of its rows with data, from both starts.

| | |
|---|---|
| `poly(x, 2)` fits that fail no check | 101 of 120 |
| QR search short of `poly`'s log-likelihood by more than 1e-6 | 0 of 120 (largest shortfall 8.8e-9; largest lead 3.6e-7) |
| the two QR starts more than 1e-6 apart | 0 of 120 (largest gap 8.0e-9) |
| QR search with optimiser code not 0, or smallest eigenvalue at or below 1e-6 | 0 and 0 (smallest eigenvalue 0.55) |
| today's fit (the better of its two ends) short of `poly` by more than 0.001 | 26 of 120, by up to 1.81 |

**#49, the gate's grid at a fifth of its size** (2,000 surveys a kind, seed 20261125, psi 0.5,
p 0.6, 3 replicates), and the same grid with three samples a site. `margin` is the script's
own, which reads bias and calibration and not coverage.

| site detection | 2 samples: 35, 40, 60 sites | 3 samples: 35, 40, 60 sites |
|---|---|---|
| 0.84 | no, no, no | no, no, no |
| 0.87 | no, no, no | no, no, yes (margin 1.5) |
| 0.90 | no, no, no | no, no (margin -0.3), yes |
| 0.93 | no, no, yes (2.3) | yes (0.7), yes (3.5), yes (7.2) |
| 0.96 | no, no, yes (9.3) | yes (6.5), yes (9.1), yes (12.9) |

Up to 0.93 a miss is the site state: its bias or its calibration, the bias from just over
0.02 to 0.055 against 0.02. At 0.96 with two
samples the bias is inside with room (margin 3.6 and 5.3 at 35 and 40 sites) and the miss is
**coverage**: theta is 0.855 there, its estimate is flagged at the boundary in 6.9% and 5.5%
of fits, those fits report no interval, and the coverage of theta is 0.897 and 0.908 and of
the sample state 0.888 and 0.900, against the bar's 0.90.

**#49, off the grid's line**, 35 sites, 2,000 surveys: two samples at 0.96 with psi 0.7 miss on
the site state (bias 0.026, margin -2.7). With psi 0.3 the verdict is no with the margin at
+3.7, so on a number the margin does not read; that probe did not print which. Twelve samples a
site meet at 0.90 (margin 0.5) and at 0.93 (3.5). Half the sites with one sample and half with
three, theta 0.9 (site detection 0.919): a verdict of no with the margin at +8.3, the same
way.

## Findings

### 1. The order of the phases, and what each costs

- **Ordering, sound.** #44, then #40, then #49, then #50 is right. #49's grid has to be measured
  on the fit #40 leaves, and #44 goes first because it is the only member that touches
  occupancy. Kept.
- **Cost, confirmed.** `R/utils.R` is in all five lists of `recovery_sources`
  (`R/recovery.R:272-298`), so Phase 1's commit moves every digest. From that commit until the
  logged runs, nine tests of `test-recovery-bundle.R` fail on the digest (five models, the
  samples bundle, the two overlap bundles, the richness range). That is expected and the plan
  now says so, so that nobody repairs it early. Mutation rows run by id are not stopped by it:
  chosen rows run only the files they name. A new file listed in two models' sources would
  have moved two digests, not five. The owner chose `R/utils.R` with the cost stated, and
  `check_formula()` already lives there. Not a defect, not taken.
- **Cost, corrected.** The plan budgeted the samples run by #14's 36 minutes. That was 12
  kinds beside eight other clones. Alone on this Mac the probe ran 30 kinds of 2,000 surveys
  in under 2 minutes on 12 workers, so 10,000 surveys of the 42 kinds planned below is
  about 15 minutes alone. The evidence run in Phase 3 is cheap; the runs that set the wall
  clock are still the multi-scale and occupancy logged runs (42 and 40 minutes at #14).
- **Gap, fixed: the article was outside the review.** The plan put `/code-check branch` before
  the long runs and wrote the article, `research/recovery.md` and NEWS after them, so nothing
  reviewed those. The code review stays before the runs, since a fix under `R/` after them
  costs them again. A second review now covers what is written after the runs.
- **Assumption, checked: the machine.** This session is on the Mac the bundles name: Apple M4
  Max, macOS Tahoe 26.6.2, R 4.5.2, unmarked 1.5.2, each equal to `built$machine` and `built$r`
  of the occupancy bundle. The runs are made here, in clones, with no second host.

### 2. #44, one check of a formula's terms

- **Sound as planned.** `check_terms()` (`R/pk_fit_multiscale.R:182`) and occupancy's inline
  loop (`R/pk_fit_occupancy.R:178-188`, the loop to its closing brace) raise the same two errors with the same words. The
  other three fits take no formula (`grep` of `R/pk_fit_removal.R`, `_overlap.R`,
  `_richness.R`), so "every fit function calls it" is these two.
- **Acceptance, tightened.** Occupancy's logged run must come back with every number equal to
  its bundle, and so must removal's, overlap's and richness's and the three other bundles.
  With the machine unchanged that includes `split`, whose third decimals are the machine's.

### 3. #40, the QR search

- **The oracle is right, and the search reaches it.** `poly(x, 2)` spans the columns of
  `x + I(x^2)`, so the two maxima are equal. The probe's QR search is within 8.8e-9 of
  `poly`'s log-likelihood on all 120 surveys, against the rule's 1e-6, and today's fit is
  short by more than 0.001 on 26. The rule stands as written and is expected to ship the
  search. It is read one-sided: a search that ends above `poly`'s has reached it (the largest
  lead was 3.6e-7).
- **Blocker, settled as mechanism: the scale of Q.** The Hessian check's limit is an absolute
  1e-6 on the smallest eigenvalue (`R/pk_diag_convergence.R:35`). On orthonormal columns, as
  the decision words it, every eigenvalue is divided by the number of rows with data, an
  intercept-only fit's included, so the check would loosen by that factor for every fit. The
  search is made on `Q * sqrt(n)`: each column has a mean square of 1, an intercept is the
  column of ones it was, and the limit reads what it read before for a fit with no covariate.
  A design of one column is searched as it is, so a fit with no covariate is the same fit bit
  for bit. That gives the logged run an exact check: seven of the eight multi-scale designs
  have no covariate and must come back with every number equal to the bundle's, and only
  `theta_covariate` may move.
- **Gap, fixed: a design of deficient rank.** `R` has no inverse there. Such a design is
  searched as it is, as today, and the fit fails its checks as today. It gets a test and a
  mutation row.
- **Gap, fixed: the two-starts test loses its survey.** "Where the two starts stop at
  different places, the better one is kept" (`tests/testthat/test-pk_fit_multiscale.R:539`)
  uses seeds 30 and 71 of this design because the search stops short there. Under the QR
  search the two starts end within 8.0e-9 of each other on all 120 surveys, so that test would
  pass whichever end the fit kept, and the rows `ms-one-start` and `ms-start-always-data`
  would go unnoticed. The prototype scans for a survey on which the two QR searches end more
  than 0.001 apart (the 120, and the six weak or unscaled settings of #11's scan). If it finds
  none, the choice between two ends becomes a function tested on its own, and the owner is told
  that no survey is known on which the second start matters. Keeping the second start is
  #11's gate decision and is not reopened here.
- **Gap, fixed: what else reads the old behaviour.** `research/recovery.md`, "The two
  starts", the help page's "Starting values", and the tests at seed 81 (a quadratic on
  `x ~ N(10, 1)`, lines 944 and 977) all describe or use the search as it is. The prototype
  runs the whole of `test-pk_fit_multiscale.R` on the QR build, not the goccu tests alone, and
  lists what fails and why.
- **Gap, fixed: the help of the check.** `?pk_diag_convergence` says the Hessian is taken "at
  the estimates". For a multi-scale fit with a covariate it will be on the scale searched. One
  sentence there, and one on `convergence$hessian` in `R/fit-object.R`.
- **Scope, held: occupancy.** #40 says `pk_fit_occupancy()` was not measured. The prototype
  measures it on surveys of its own with the same covariate (150 sites, 5 visits, `x ~ N(30, 1)`,
  seeds 1 to 120, `psi ~ x + I(x^2)` against `poly(x, 2)`). If it fails as multi-scale does
  today, `?pk_fit_occupancy` gets the same sentence and a new issue naming move 3 asks for the
  search. Handing unmarked the QR columns is not this pull request.
- **Assumption, noted: precision of what is carried back.** With `x` near 30 the coefficients
  of `x + I(x^2)` are large and nearly cancel, so a standard error computed from the carried
  covariance loses digits (a relative error near 1e-7 by a rough bound). The tests hold
  `predict()` of the raw polynomial against `poly()`'s to a tolerance the prototype measures.

### 4. #49, the floor

- **The rule gives 0.96 on every reading the probe can see.** Two samples at 0.93 miss on the
  site state at 35 and 40 sites, so no value below 0.96 qualifies. At 0.96 either the two
  kinds on the coverage line fall inside and 0.96 qualifies, or they fall outside and the
  fallback sets 0.96. Read on three samples a site the same rule also gives 0.96 (0.93 has a
  margin under 2 at 35 sites). So the floor does not turn on the line the gate chose. The
  owner is told now, before the run: expect 0.96, most likely by the fallback, and `long_weak`
  (0.836, which meets the bars at 60 sites and twelve samples) as a hard case.
- **Blocker, settled as mechanism: the margin does not read coverage.** The script's margin is
  over bias and calibration, and its own comment and the bundle's test say why: coverage was
  far from its line in every kind then, and "a run where ... a coverage decides a verdict fails
  here, and the script must then keep that number". On the grid's top row coverage decides: at
  0.96, 35 sites, the probe has a margin of +3.6 and a verdict of no. As written,
  `expect_identical(k$meets, k$margin > 0)` would fail, and whether 0.96 "qualifies" would be
  decided by coverage within its noise (0.897 with a Monte Carlo error of 0.007). The margin
  now reads every number the verdict reads, each coverage included, in its own Monte Carlo
  errors. The owner's words are "meets what a standard design is held to, with margin >= 2
  Monte Carlo errors", and coverage is part of what a standard design is held to.
- **Gap, fixed: the rule had no producer.** The plan applied the floor by hand. A choice made
  on results is a rule written as code before its run (the pattern #13 set): the grid is a
  set of facts and the rule a function in `R/recovery-multiscale.R`, the bundle carries the
  choice, and a test holds `recovery_rule_multiscale[["detected"]]` to it.
- **Gap, fixed: what encodes today's floor.** `test-recovery-bundle.R:251` asserts that some
  kind inside the rule misses, which the new floor is meant to end. The article guards
  `rule[["detected"]] == rule[["sample_detected"]]` twice (lines 140 and 672), reads
  `at_floor` as four kinds that all miss, fixes which rows of its table are inside the rule,
  counts the standard kinds in words and takes its worked bound from `long_weak`. The
  designs test asserts the rule's eight numbers and the list of standard designs. Each is
  named in the plan.
- **Gap, fixed: no designs file.** The plan named `test-recovery-multiscale-designs.R`, which
  does not exist: the rule's tests sit in the live file, five minutes a run. The new rule's
  tests go in a file of that name, so a mutation row on the rule costs seconds.
- **Scope, added and small: three samples a site, as context.** The grid's line raises site
  detection by raising theta (0.64 to 0.86), which walks into theta's own ceiling: that is
  the coverage miss at 0.96. So on the gate's grid alone the article could show no survey at
  the floor that meets with room at 35 and 40 sites. The same five values and three site
  counts with three samples a site (theta 0.49 to 0.70) are measured as context the rule does
  not read. The article can then say what holds at the floor, and that the rule read on that
  line gives the same number.
- **Assumption, stated in what is written: psi.** The grid is at psi 0.5, like every design.
  The probe's two samples at 0.96 with psi 0.7 miss on the site state. The rule's range of psi
  has never been measured away from 0.5, which `research/recovery.md` already says. That is
  outside #49's question and the gate's grid; it goes in "What this does not show" and in a
  new issue filed with the pull request.
- **Decision kept: one number.** The probe shows the number is conservative for surveys with
  many samples (twelve samples meet at 0.93) and that `long_weak` leaves the rule while
  meeting the bars. Both were foreseen at the gate. Not reopened.

### 5. #50, sites that share water

- **The design measures what the issue asks, with three additions.**
  - **Coverage in the margin.** Dependence between sites leaves the estimates near their
    truths and narrows nothing in the fit, so what moves is coverage. Each verdict's margin
    reads coverage too (as in finding 4).
  - **A positive at a site without the species.** Under carried DNA a lower site can show a
    positive and not hold the species. The harness calls a unit with a positive known and
    leaves it out of the states it summarises, so the number the reader most needs is not in
    them. The script counts, per kind, the share of sites with a positive that did not hold
    the species.
  - **A control.** The kind with no dependence is the balanced design at 80 sites. The script
    stops unless it meets what a standard design is held to, so a fault in the script's own
    draw cannot read as an effect.
- **Mechanism: the draw.** The script draws each pair's two states, then hands them to
  `pk_sim_multiscale()` as a psi of 0 or 1 by site, so samples and replicates are drawn by
  the package's simulator and the truth it attaches is corrected to the psi the pair was
  drawn from. Carried DNA is a second, independent source at the lower site: a sample there
  holds DNA with probability `1 - (1 - theta * z_lower) * (1 - carry * theta * z_upper)`.
- **Which truth.** Under carried DNA the fit estimates where the DNA is, and the table holds
  it against where the species is (psi 0.5). The article says which, in those words.
- **Kept: the base.** 40 pairs, 5 samples, 3 replicates, psi 0.5, theta 0.6, p 0.6 is inside
  the rule at any floor up to 0.98, so dependence is the only thing varied.

### 6. Tests, mutation rows, and what the plan left out

- **Rows.** #44: two rows on the helper in `R/utils.R`, two that drop each fit's call. #40:
  the transform skipped, the start not mapped through R, the coefficients not carried back,
  the covariance not carried back (or carried with R and not its inverse), the scale left at
  norm 1, a deficient design transformed, and the choice between ends if it becomes a
  function. #49: each clause of the floor's rule (the margin, "every larger value", "every
  site count", the fallback), and the grid's facts. All run by id before the logged runs.
- **Left out, added.** Timing the suite before the pull request and reading the workflow's
  limit (a new hard case and new tests); the planted cases of the alignment check; a new
  issue for the psi range; the two reviews.
- **Size, noted.** Four issues in one pull request is the owner's decision at the gate, for
  the shared runs. The diff is large for one review, so the code review is asked to read by
  issue. No split is proposed.
