# Task: Backlog move 5: The penalised fit, measured further (#70)

**If we do it:** a penalised occupancy fit's interval is measured with the bootstrap as well as the Hessian, and we know whether a weak penalty's pull on a survey's estimate flags shaky surveys the boundary check misses. **If we never do:** #23's coverage rests on one interval method, and the boundary check stays the only signal of a shaky fit.

## Context

Move 5 batches #31 (occuPEN's bootstrap interval) and #33 (a sensitivity check: how far a weak
penalty moves each survey's estimate). It also carries what #93 left owed: the penalised-fit
table measured again now that `pk_fit_occupancy()` searches on an orthogonal form
(`design_search()`, `R/utils.R:153`), a test that the penalty is free of units, and a sentence in
`research/recovery.md` with its BDA3 page. All three run `data-raw/recovery_run-penalised.R`. No
code under `R/` changes, so no model's digest moves and no logged recovery run is owed.

**Found while exploring:** since #93 the script's stand-in for `occu()` takes `control` into `...`
and drops it (`data-raw/recovery_run-penalised.R:106-116`). `occuPEN()` passes `...` to `optim()`,
so the fit's `reltol = 1e-12` for a design on a form (`R/pk_fit_occupancy.R:369`) never reaches
it. The lambda-0 guard (`:184-201`) should then stop on `covariates`, `split` and
`falling_p_by_pass`, the three designs on a form. Phase 1 shows this red before fixing it.

## Decided at the gate (owner, 2026-11-28)

- **#31's survey count:** every design at 2,000 surveys, run side by side on the M4 Max, one
  worker per design (estimated 4 to 5 h wall; 15 to 18 h if run one after another, as measured at
  #23). Written only where the unpenalised fits reproduce `research/recovery.csv`.
- **#33's scale:** sd 2.5.
- **#33's statistic:** the probability scale.
- **#33's rule, fixed before the run:** a survey is flagged when the sd 2.5 refit moves any
  probability the design checks by more than 0.02. The check adds signal only if (a) every
  standard design flags at most 2% of its surveys, and (b) on `small` or `rare`, at least 5% of
  the surveys the boundary check does not flag are flagged, and those surveys' mean absolute error
  in psi is at least twice that of the unflagged ones. Each verdict is stored with its margin in
  Monte Carlo errors ("narrowly" under 2). Shares at 0.01 and 0.05 are reported and decide nothing.
- From the issue body (owner, 2026-11-28): the penalty acts on the form's coefficients.
- Decided in the plan (mechanism): if #33's rule says the check adds signal, building it (a
  `pk_diag_*` row every model would carry) is filed as its own issue naming move 5 and placed
  nowhere in `planning/backlog.md`. Nothing is built in this move. The bootstrap gets its own CSV
  (`research/recovery_penalised_bootstrap.csv`) and the sensitivity run gets one too
  (`research/recovery_sensitivity.csv`), so the two runs never write the same file. Designs run on
  PSOCK workers (`parallel::makeCluster()`, never forks, per `code-check-r.md`) with a
  `--workers=N` flag. Both unmarked behaviours #31 found go into an `upstream-draft` stub in our
  own repos, and nothing is posted upstream.

## Phase 1: the stand-in on the form, and the units test

- [x] Show the defect: on HEAD, a short hessian run on `covariates`
      (`Rscript data-raw/recovery_run-penalised.R 20 hessian 100 covariates`) stops at the lambda-0
      guard. Log the output in `findings.md`.
- [x] Forward the stand-in's `...` to `occuPEN()`. Run the same short run again (it passes), and
      again on `split` and `falling_p_by_pass`.
- [x] Test (in `tests/testthat/test-pk_fit_occupancy-penalty.R`, its own file so a mutation row can name it): with `occu()` stood in by
      `occuPEN(lambda = 0.16)`, rescaling a covariate from °C to tenths, and shifting it from °C
      to °F, leaves the penalised fit's fitted psi and p and its log-likelihood unchanged, at a
      tolerance set from measurement. The control is `occuPEN()` called directly on the raw
      columns (no form): there the same rescaling moves the fit by more than that tolerance, so
      the test can see a dependence on units. Check that testthat's `.package` mocking floor
      (>= 3.2.0) is met in DESCRIPTION.
- [x] Add a mutation row to `data-raw/recovery_mutate.R` (`design_search()` returning the design
      as written) that names the new test, and run it by id.

## Phase 2: the script measures #33 and writes #31

- [x] #33: in the lambda-0 loop, which already fits each survey, also refit at sd 2.5
      (`sensitivity_sd`, citing the gate). Record per survey and quantity the ML estimate, the
      penalised estimate and truth, and whether the ML fit failed a boundary row. Then compute the
      per-design summary and the verdict, by a rule function written in the script, with margins.
      This costs one extra fit per survey. Show the rule red by hand on planted summaries: a
      standard design at 3% flagged, and a `small` with a ratio of 1.5.
- [x] Write `research/recovery_sensitivity.csv` only from a full hessian run.
- [x] #31: count each bootstrap covariance whose `solve()` fails. That case drops a start
      silently, so the count is printed and stored as a column. A full bootstrap run (every
      design, 2,000 surveys, unpenalised fits reproducing `recovery.csv`) writes
      `research/recovery_penalised_bootstrap.csv`.
- [x] `--workers=N`: designs on PSOCK workers, each running `pkgload::load_all()` and reading
      `R_PARALLEL_PORT`. Each worker returns its design's results and stand-in call counts.
      Show that a short run with workers gives the same rows and log lines as a serial one.
- [x] Add `pen` and `penboot` rows to `data-raw/runs_list.tsv` (logs under `recovery_run/`, csv
      columns as above), and run `data-raw/runs_collect-check.sh`.
- [x] Short runs on the M1 Max of both modes on two designs, to check the paths end to end.

## Phase 3: review, then the logged runs on the M4 Max

- [x] `/code-check branch` (three-round floor). Fetch and merge `main`.
- [x] Set the worker counts in the two `runs_list.tsv` rows against the M4's cores and load
      (fixed at the commit, review-plan O1). Push. On the M4 Max: `data-raw/runs_launch.sh
      <commit> <dir> pen penboot`; collect with `runs_collect.sh`. `runs_compare.R` reads bundles
      only, so compare `recovery_penalised.csv` with `origin/main`'s row by row. What may move:
      every row (ML rows included, which are now `recovery.csv`'s, review-plan Acc1) of
      `covariates`, `split` and `falling_p_by_pass`. Every other row should come back identical.
      Anything else that moves is a finding to explain before writing.
- [x] Commit the logs (`i70`) and CSVs.

## Phase 4: the write-up

- [x] Add `penalised_bootstrap` and `sensitivity` tables to `data-raw/recovery_tables.R` (its
      list of known sources and its header too, review-plan G10), and regenerate the tables in
      "A penalised fit".
- [x] Revise `research/recovery.md` ("A penalised fit"). Drop the "predate #85" bullet, and
      restate the "Two limits on the reading" bullet that says the penalty falls on the raw columns
      (review-plan G11; for a factor the form's intercept is at the mean of its dummies).
      Add the i70 logs to `data-raw/logs/recovery_run/README.md` (G13). Say the
      penalty acts on the form's columns: an intercept at the covariates' means, and covariate
      columns centred with mean square 1. Read BDA3 pp. 418-419 on its page (cred, by page) for
      the input scale sd 2.5 assumes, and write a sentence with its page. Update the prose numbers
      from the new rows. Add the bootstrap coverage beside #23's interval, with the four facts
      #31 lists about how to read it, and #33's distribution, shares and verdict with margins.
- [x] Update `research/bayesian_alignment.md` ("What was measured") where its numbers moved, then
      run `data-raw/bayesian_alignment_check.R`. Add the new CSVs to `research/README.md`. Add rows
      to `research/references.csv` if any new citation needs one.
- [x] If #33's verdict is yes, file the build issue (draft shown in the PR report). Either way,
      #33 closes on the measurement.
- [x] Write the `upstream-draft` stub for unmarked 1.5.2's `nonparboot_internal()`, led by the sure
      hang (a fit whose convergence code is not 0 never returns, since the test reads the original
      fit), then the unbounded retry; with a reprex, versions, the exact lines on upstream's
      default branch, whether it blocks us (no: the script skips such fits), and that Claude Code
      helped. No fork exists (review-plan G12), so in the conventions repo.
- [x] Second review, of the write-up. It ends on a list of every number and quantified claim the
      diff wrote, each with its source and value.

## Phase 5: close

- [ ] `/planning-archive`, then `/gh-pr-push`, closing #31, #33 and #70. No NEWS entry: nothing
      the package does changes.

## Validation

- [x] Tests pass (`devtools::test()`, and the new test under `options(matprod = "internal")`)
- [x] `/code-check` clean (once over the branch with `/code-check branch`)
- [x] PWF checkboxes match landed work
- [x] `/planning-archive` on completion

How each change is proved: the stand-in fix by the lambda-0 guard, red on HEAD and green after.
The units test by its control and its mutation row. The workers by a serial-against-workers
comparison. The rule by planted cases shown red. The logged runs by the reproduction guard
against `recovery.csv`, and by `runs_compare.R`, which says what moved against the list above.
