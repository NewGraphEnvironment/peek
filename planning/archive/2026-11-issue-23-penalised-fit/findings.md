# Findings — Measure a penalised fit on the hard designs: a measurement, not a change (#23)

## Issue context

**If we do it:** we know by measurement whether a weak penalty brings low-detection surveys nearer the bar, and the owner decides with numbers whether peek ever offers one. **If we never do:** nothing breaks. A fit at the boundary stays flagged with nothing offered in its place (0.28 of fits on the low-detection design), which is the current, deliberate behaviour.

## Problem

This is a measurement, not a change. peek is maximum likelihood on purpose (owner, 2026-11-16), and #18's review marked that `differs by design` (`research/bayesian_alignment.md`, row `likelihood_no_prior`). What the review found is that the books name a remedy for the case peek flags and stops at: on the `low_p` design occupancy is biased +0.122 over all fits, 0.2815 of fits fail the boundary check, and among the rest the bias is -0.027. BDA3 proposes a weak prior for a logistic coefficient that runs to infinity (ch. 16, p. 412), and priors that keep a mode off a boundary for penalised likelihood (ch. 13, pp. 313-317, for a hierarchical variance: an analogy). Nobody has measured either here.

What it would cost if it were ever adopted, so the measurement is read with it: a penalty moves every fit, so an ordinary fit would stop being `unmarked::occu()`'s own to the last digit, the oracle tests would go, and every standard design would have to meet the bar again.

## To settle at this issue's gate

- **Which penalised fit is measured.** Recommended: `unmarked::occuPEN()`, which the installed unmarked (1.5.2) exports, so no code under `R/` changes. For a model with no covariates only its `pen.type = "Bayes"` runs ("Ridge requires covariates"), its `lambda` defaults to 0 (no penalty), and it penalises every coefficient, intercepts included, toward 0 on the logit scale: a probability of one half, for detection as well as occupancy. On one low-detection survey occupancy went 0.999, 0.492, 0.348 and detection 0.040, 0.089, 0.153 at `lambda` 0, 0.5, 2. So `lambda` is fixed by a rule before any result. Its method is the occupancy literature's, so its reading waits on knowledge#216 with #8.
- **Designs that cannot flatter it.** A pull toward one half is a pull toward the truth where the truth is one half, which it is for occupancy in three of the five hard designs (`low_p`, `small`, `closure`; `rare` is 0.1 and `falling_p` 0.7). Recommended: every existing design, hard and standard, since a penalty moves them all, and new hard designs at low detection with occupancy 0.2 and 0.8.
- **What would count.** Bias and coverage over all fits against today's, on every design. The owner then decides: leave peek as it is and record why, or open an issue to offer a penalty.

## Run beside other issues

Started 2026-11-16 on the M1 Max, in the worktree `../peek-23`, beside #19 (the M4 Max), #22 (the M4 Max), #2 (the M1 Max): one session and one worktree each, all cut from `main` after #18 merged. The pull requests share `data-raw/recovery_mutate.R`, `research/recovery.md`, `research/bayesian_alignment.md`, `_pkgdown.yml`, `DESCRIPTION` and `NEWS.md`, so before this issue's pull request is opened:

- `git fetch origin && git merge origin/main` (a merge, not a rebase), keeping both sides' rows in the shared files.
- If `main` changed a file listed in `recovery_sources` (`R/recovery.R`), re-run `data-raw/recovery_run.R` and the mutation table `data-raw/recovery_mutate.R` after the merge (the table took 48 minutes on 2026-11-16).
- If this branch or the merge changed any file under `R/`, re-run `Rscript data-raw/bayesian_alignment_check.R` and correct the `file:line` of each row of `research/bayesian_alignment.md` whose line moved. The check reads the two books' PDFs from Zotero's storage and needs `pdftotext`; both machines have them.
- `/gh-pr-merge` is run for one pull request at a time, each after the one before has settled on `main`.

## Plan

- [ ] A script under `data-raw/` that runs the recovery harness's designs through `occuPEN()`, logged.
- [ ] `research/recovery.md` gains the table; the owner decides.

Relates to #18, #8


## Plan-mode exploration (2026-11-16)

- `occuPEN(pen.type = "Bayes")` penalises `lambda/2 * sum(beta^2)` on every logit coefficient,
  intercepts included: a Normal(0, 1/sqrt(lambda)) prior, MAP. Ridge and MPLE refuse a model with no
  covariates (read from unmarked 1.5.2's source).
- **occuPEN returns no Hessian** (`vcov()`: "Hessian was not computed"), so no interval as it stands.
  Its `nllFun` carries the penalty (measured: penalised minus unpenalised = 0.693 = the penalty, and
  Hessians differ by exactly `lambda * I`), so `optimHess(coef(m), m@nllFun)` is the curvature of the
  penalised objective.
- At `lambda = 0` occuPEN gives `occu()`'s coefficients exactly (max abs diff 0 on a camera survey);
  it costs about what `occu()` does (~4 ms a fit).
- `pk_fit_occupancy()` calls `unmarked::occu()` in one place (`R/pk_fit_occupancy.R:295,297`, two
  starts). Standing a wrapper in for it, the designs' simulators, targets, `predict()` and every
  diagnostic stay the package's own: one design, nothing re-implemented.
- Book pages, read from the PDFs: Rethinking p. 328 (Normal(0, 1.5) for a logit intercept); BDA3
  p. 418 (Cauchy scale 10 for the constant, 2.5 for coefficients), p. 419 (a normal at scale 2.5
  does about the same).
- The plain logged run took ~5 min of design time for 11 designs; four fits per design plus two new
  designs is about 25 min.

## Draft: the bootstrap issue (filed in Phase 4)

**Title:** Measure occuPEN's bootstrap interval for a penalised occupancy fit

**If we do it:** we know whether unmarked's own nonparametric bootstrap gives a penalised fit a better
interval than the normal approximation at the penalised mode that #23 measured, at a measured cost per
survey. **If we never do:** #23's coverage numbers rest on one interval method, the one occuPEN does not
supply itself.

## Problem
`unmarked::occuPEN()` computes no Hessian, so #23 measured coverage with the inverse Hessian of its
penalised objective. unmarked offers a nonparametric bootstrap (`nonparboot()`) instead. #23's script
takes `interval = "bootstrap"`; it was run only on `low_p` at a small count (time per survey in its log).

## Proposed Solution
Run `data-raw/recovery_run-penalised.R` with `interval = "bootstrap"` on the hard designs at a count the
measured cost allows, and set its coverage beside #23's table.

Relates to #23, #18

## Errors Encountered

| Error | Resolution |
|-------|------------|

## Guards shown red by hand (2026-11-16, script at 420b7d5)

Each run is a copy of `data-raw/recovery_run-penalised.R` with one defect put in by `perl`, run
from the package root; the copy was checked to differ from the committed script before each run.

| guard | defect put in | args | result |
|---|---|---|---|
| none | — | `10 hessian 100 low_p` | passes: "stand-in at lambda 0 gives the package's fit on every survey" |
| (a) stand-in = package's fit | Hessian multiplied by 1.01 | `10 hessian 100 low_p` | red: "low_p, survey 1: the stand-in at lambda 0 does not give the package's fit" |
| (b) call count | counter stops at 3 | `10 hessian 100 low_p` | red: "the stand-in was called 3 times, not 20" |
| (b) penalty applied | wrapper always given lambda 0 | `10 hessian 100 low_p` | red: "the penalty at lambda 0.01 moved no estimate" |
| (c) reproduces recovery.csv | `logged_reps` set to 30, so a 30-survey run is compared | `30` | red: "the unpenalised run does not reproduce the logged one; nothing was written" |
| (d) dirty tree | script uncommitted | `20 hessian 100 low_p` | red: "commit the changes to R, DESCRIPTION, data-raw/recovery_run-penalised.R first" |

**The first version of guard (a) did not fire.** It compared the lambda-0 run's summary and
flags with the package's: the 1.01 Hessian defect passed, because a summary holds no interval
endpoint and at 10 surveys coverage did not move. Fixed at 420b7d5 by comparing each survey's
targets (estimate, lower, upper) and every diagnostic row, which goes red at survey 1.
Guard (c) is shown green only by the full logged run.

## Book pages (read from the PDFs, 2026-11-16)

- Rethinking p. 328 (pdf 344), Figure 11.3: "A flat Normal(0,10) prior on the intercept produces a
  very non-flat prior distribution on the outcome scale. ... A more concentrated Normal(0,1.5) prior
  produces something more reasonable."
- BDA3 p. 418 (pdf 428): "our default Cauchy prior distributions with center 0 and scale 10 (for
  the constant term) and 2.5 (for the coefficient of dose) ... after rescaling x to have mean 0 and
  standard deviation 0.5." So on the covariate designs, whose columns are not rescaled, sd 2.5 is not
  the book's prior.
- BDA3 p. 419 (pdf 429): "independent Cauchy, t7, and normal prior distributions, each with center
  0 and scale 2.5. All three prior distributions do a reasonable job at stabilizing the estimates".

## Errors Encountered (continued)

| Error | Resolution |
|-------|------------|
| A first probe that included `nonparboot()` ran past 2 min with output held by `tail` | Stopped it; split the probe. The bootstrap alone took 0.03 s for B = 10 on one fit, so the slow part was elsewhere in that probe; not chased further, since the split probe answered the question |

## The first full run stopped at guard (a) (2026-11-16)

`data-raw/logs/recovery_run/20261116_01_recovery_run-penalised_occupancy.txt`, at 43d3283: on
`closure`, survey 45, the stand-in at lambda 0 differed from the package's fit. Reproduced: every
number agreed (estimates, the NA intervals, the Hessian, the coefficients, every check's value and
pass). Only the optimiser check's `note` differed: `occu()` inverts its Hessian with
`unmarked:::invertHessian()`, which warns "Hessian is singular" when it cannot, and the package's
fit records that warning; `occuPEN()` computes no Hessian, so it never warns. Fixed at b7a1372:
the stand-in calls `invertHessian()` itself. Survey 45 then matched exactly, and 300 surveys each
of `closure`, `rare`, `low_p` and `small` passed. The guard did its job: the summary-only version
would not have seen it. Nothing was written by the stopped run.

## /code-check branch (2026-11-16): four rounds, ended by an enumeration

| Round | Findings | Fixed | Accepted | Inside previous fix? |
|-------|----------|-------|----------|----------------------|
| 1 | 5 fragile | 5 (9956a1d) | 0 | — |
| 2 | 1 fragile | 1 (c765c3c) | 0 | n (next to round 1's fix) |
| 3 | 5 fragile | 5 (87b70d8) | 0 | y: #31's bullet count (round 2's edit), "stays" kept through round 1's rewrite |
| 4 | 4 fragile | 4 (4a19e4a) | 0 | y: three sentences of round 3's rewrite |

No bug-severity finding in any round; every finding was a claim wider than its numbers, or a
guard's scope. Round 3 named the mechanism: a sentence summarising a measurement set, written
from the expected effect (the penalty's form, the gate's decision, the plan's list) and checked
only against the case that prompted it. Its remedy was round 4, which walked about 70 quantified
or graded claims (recovery.md's section, the alignment paragraph, both READMEs, the plan's ticked
boxes, issues 23 and 31) against the unrounded CSV, the code and the logs. Three failed and were
rewritten; each rewrite was then checked by script against the CSV (all hold: means lowered and
raised at every scale on the three low-detection designs, no psi boundary at sd 2.5 and 1.5,
detection +0.042 to +0.047 at sd 1.5, `rare` nearest at sd 2.5 and outside, all three negative at
sd 1.5, `small` inside at sd 1.5), and the bootstrap cost read from the log (15.2 to 15.9 times
`low_p`'s time, so 15 to 18 hours).

The headline changed in round 3: the penalty pulls each logit coefficient toward 0, not the
fitted probabilities toward one half. On the low-detection designs it lowers mean occupancy and
raises mean detection whatever the truth (`low_p_psi_0.2`'s mean occupancy goes 0.610 to 0.198,
past one half), and on `rare` detection moves away from one half.

The bootstrap branch's `on.exit` restore (round 4) shown by a planted error that draws a random
number in the default start's bootstrap: with `on.exit`, the penalised means on 8 `low_p` surveys
match the Hessian run's to 1e-4 (the data start's fit is kept instead); with the old restore-after,
they move by about 0.01, because the surveys change.
