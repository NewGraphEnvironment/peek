# Task: Measure a penalised fit on the hard designs: a measurement, not a change (#23)


This is a measurement, not a change. peek is maximum likelihood on purpose (owner, 2026-11-16), and #18's review marked that `differs by design` (`research/bayesian_alignment.md`, row `likelihood_no_prior`). What the review found is that the books name a remedy for the case peek flags and stops at: on the `low_p` design occupancy is biased +0.122 over all fits, 0.2815 of fits fail the boundary check, and among the rest the bias is -0.027. BDA3 proposes a weak prior for a logistic coefficient that runs to infinity (ch. 16, p. 412), and priors that keep a mode off a boundary for penalised likelihood (ch. 13, pp. 313-317, for a hierarchical variance: an analogy). Nobody has measured either here.

What it would cost if it were ever adopted, so the measurement is read with it: a penalty moves every fit, so an ordinary fit would stop being `unmarked::occu()`'s own to the last digit, the oracle tests would go, and every standard design would have to meet the bar again.

## Decided at the gate

- **Fit measured:** `unmarked::occuPEN(pen.type = "Bayes")`, as the issue recommends.
- **lambda, fixed now, three values from the books:** `lambda = 1/sd^2` for sd 10 (BDA3's constant
  term, 0.01), sd 2.5 (BDA3's coefficients, 0.16), sd 1.5 (Rethinking's logit intercept, 0.444).
- **Interval:** normal approximation at the penalised mode, from the inverse Hessian of occuPEN's own
  objective. The owner asked whether the bootstrap could be a parameter and explored in a separate
  issue: yes. The script takes `interval = "hessian"` (default, the logged run) or `"bootstrap"`
  (`unmarked::nonparboot()`), the bootstrap path is shown working on a small run, and a new issue
  measures its value at scale (draft below).
- **Designs:** every existing design, hard and standard, plus two new hard designs at low detection
  away from one half (100 sites, 3 visits, p 0.1, psi 0.2 and 0.8), written once in the script, as the
  issue recommends (they are this measurement's, not the package's, so `R/` stays unchanged).
- **What counts:** bias and coverage over all fits, and the boundary share, against an unpenalised run
  of the same surveys. The owner then decides.

## Phase 1: The penalised fit, through the package's own fit
- [x] `data-raw/recovery_run-penalised.R`: loads the source tree, refuses uncommitted changes to `R/`,
      `DESCRIPTION`, itself, and the two CSVs guard (c) reads (`research/recovery.csv`,
      `recovery_flags.csv`; added after code-check round 1), takes `reps` (2000), `interval`
      (`hessian` | `bootstrap`) and `resamples` (bootstrap resamples).
- [x] A wrapper stands in for `unmarked::occu()` inside `pk_fit_occupancy()`
      (`testthat::with_mocked_bindings(.package = "unmarked")`): `occuPEN(pen.type = "Bayes", lambda)`
      with the same starts; covariance from `solve(optimHess(coef(m), m@nllFun))` (or `nonparboot()`),
      put where `unmarked::vcov()` reads it, and the Hessian in `m@opt$hessian` for the convergence check.
- [x] Guards, each shown red by hand and the result logged in `findings.md`
      (revised after the plan review, `review-plan.md`):
      (a) the wrapper at `lambda = 0` gives the package's fit on every survey of every design: each
      survey's targets (estimate, lower, upper) and every diagnostic row, compared with
      `identical()` (the first version compared summaries and missed a wrong interval; findings.md);
      (b) the wrapper is called exactly 2 x reps times a design (both starts), and its run's
      errors equal the unmocked run's;
      (c) a full run's unmocked rows reproduce `research/recovery.csv` and `recovery_flags.csv` on
      every column, after rounding to 5 as the CSVs are, or nothing is written; a short run skips
      (c) and writes nothing. The log prints the machine and platform, since a near-boundary
      eigenvalue's sign can vary by platform (`R/recovery.R:114-118`): if (c) fails only there,
      that is reported, not worked around;
      (d) the dirty-tree refusal.
- [x] Wrapper traps from the review: drop `se`, pass `starts` only when supplied, never call
      `unmarked::occu` inside. Bootstrap: preserve the seed around `nonparboot()` so surveys match;
      state that it bootstraps both starts, each resample refit from the start its fit was given
      (default or the data's; round 1 of code-check, by trace), never by the two-start rule, and is read
      through `m@opt$hessian <- solve(covMatBS)` (so the hessian check reads a bootstrap precision).

## Phase 2: Designs and lambda, written once
- [x] Read every design from `recovery_designs_occupancy()`; add `low_p_psi_0.2` and `low_p_psi_0.8`
      in the script, with `facts` and a description built from them.
- [x] The three lambdas in one named vector with their sd and source page; confirm the quoted lines
      on BDA3 pp. 418-419 and Rethinking p. 328 against the PDFs.

## Phase 3: The logged run
- [x] Commit, run from a copy:
      `data-raw/logs/recovery_run/<yyyymmdd>_recovery_run-penalised_occupancy.txt` (commit, versions,
      lambdas, per design and fit: bias, MC error, coverage, boundary share, errors, seconds).
- [x] Writes `research/recovery_penalised.csv`: one row per design, fit (`ml` or lambda) and quantity,
      with `model`, `prior_sd`, `lambda`, bias, MC error, coverage, n, errors, and the boundary
      shares from the `boundary: psi` / `boundary: p` flags. Not `*_rest`: at lambda > 0 the
      hessian and standard-error checks are lifted by lambda * I (measured: none failed on 5 hard
      designs at all three scales, code-check round 4), so those columns are not comparable.
- [x] `interval = "bootstrap"` on `low_p` at a small count, logged with its time per survey, as the
      new issue's starting point.
- [x] `data-raw/logs/recovery_run/README.md` names the new file pattern.

## Phase 4: The write-up
- [x] `data-raw/recovery_tables.R` gains a `penalised` table read from the CSV; `research/recovery.md`
      gains "A penalised fit" with that table, prose quoting the tables as printed (typed, as `recovery.md`'s prose is; held by review against the CSV), the cost if ever
      adopted (every fit moves; the oracle tests against `occu()` go; every standard design must meet
      the bar again), and that reading the method waits on knowledge#216 with #8. Header line updated.
      It says which scale is a book's prior for which term (on intercept-only designs sd 10 and 1.5;
      sd 2.5 is BDA3's coefficient scale put on intercepts), and that on `covariates` and
      `falling_p_by_pass` the slopes fall on raw design columns (`elev` sd 1, unscaled `log(days)`,
      treatment contrasts).
- [x] `research/README.md` row for `recovery_penalised.csv`; the #23 paragraph in
      `research/bayesian_alignment.md` points at the result; re-run
      `Rscript data-raw/bayesian_alignment_check.R` and log it.
- [x] File the bootstrap issue (draft below) and `umbrella.sh attach` it to `track:detection`.

## Phase 5: Before the PR
- [x] `git fetch origin && git merge origin/main`, keeping both sides' rows in the shared files; if the
      merge changed a `recovery_sources` file, re-run `recovery_run.R` and `recovery_mutate.R`; if
      anything under `R/` changed, re-run the alignment check and correct moved `file:line`s.
- [x] `lintr` on the new script; `/code-check branch`.

## Owed at the end (reported, done after merge)

- [ ] The owner's decision from the numbers (leave peek as it is and record why, or open an issue to
      offer a penalty), written into `research/recovery.md`'s section and, if it changes,
      `likelihood_no_prior`'s text.

## Not in scope

No change under `R/`, no test file, no NEWS or DESCRIPTION change (nothing the package does
changes), no article change.

## Validation

- [x] Tests pass
- [x] `/code-check` clean (once over the branch with `/code-check branch`)
- [x] PWF checkboxes match landed work
- [x] `/planning-archive` on completion


- Guards (a)-(d) above, each seen red then green, with the commands and outputs in `findings.md`.
- The logged run's unpenalised rows equal `research/recovery.csv` (guard c), so the comparison is
  like for like on identical surveys.
- `Rscript data-raw/recovery_tables.R` rewrites the tables with no diff outside the new one.
- `devtools::test()` still passes (nothing under `R/` moved; the bundle digest is unchanged).
- The alignment check passes after the paragraph edit.
