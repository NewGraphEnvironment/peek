# Backlog move 3: multi-scale occupancy and the shared fit code (#68)

## Outcome

One branch settled four of multi-scale occupancy's open questions and paid for the long runs
once. **#44:** the refusal of an offset and of a `|` in a formula is one helper in
`R/utils.R`, called by both fits that take a formula. **#40:** `pk_fit_multiscale()` searches
each design of two or more columns on an orthogonal form of its columns (`design_search()`)
and carries the coefficients and covariance back, so a polynomial of a covariate far from zero
is the fit `poly()` gives; the rule that keeps one of two searches is `multiscale_keep()`.
**#49:** the floor on site detection in the rule for a standard design went from 0.8 to 0.96,
by a rule written at the gate before its grid was run (`recovery_floor_choose()`), which made
`long_weak` a hard case. **#50:** `data-raw/multiscale_shared.R` measures sites in dependent
pairs and DNA carried downstream, for the article and `research/recovery.md`, with no change
under `R/`. The parked plan was rewritten by a review before Phase 1 (`review-plan.md`), with
no gate decision changed, and the code and then the write-up were reviewed in five rounds
(`review-round*.md`, `review-verdict.md`).

What the owner is told, none of it asked as a question since each was foreseen at the gate:

- **The floor is 0.96 by the gate's fallback.** With two samples a site no value of the grid
  qualifies, and at 0.96 a survey of 35 sites still misses the bars, on coverage. Read on
  three samples a site the same rule gives 0.93 with room. A rule asking for three samples at
  a site and 0.93 would name only kinds measured to meet with room; that is a change of the
  rule's form, which the gate kept, and is not made.
- **A survey of three samples a site at a site detection under 0.96 is outside the rule now**
  (theta 0.6 with three replicates of p 0.6 gives 0.916), though the grid has it meeting from
  0.93.
- **The second start earns its place near theta's ceiling** (46 of 600 surveys in a reviewer's
  scan), and no longer on an uncentred polynomial.
- **Occupancy has the polynomial defect, quietly** (#85), and the rule's range of psi has not
  been measured away from 0.5 (#86).

## Measurement

- **#40, on the issue's 120 surveys** (150 sites, 3 samples, 3 replicates, `x ~ N(30, 1)`):
  the search on the form is never more than 8.8e-9 short of a search on `poly(x, 2)`'s own
  columns and up to 3.6e-7 above it, against the gate's 1e-6; the search on the design as
  written was short by more than 0.001 in 26, by up to 1.81, and failed the Hessian check in
  all 120. Every goccu test passes. So the gate's rule shipped the search. The plan review's
  probe had said so before the prototype.
- **#40, what the logged run showed:** a design of one column is searched as written, so the
  seven multi-scale designs with no covariate came back identical in every number, and
  `theta_covariate` moved by at most 1.3e-8.
- **#40, a wrong turn kept:** the prototype's scans found no survey on which the two searches
  end apart, and that sentence went into a test comment and these notes. The first review
  round found 46 in 600 with theta near 1; one is now a test.
- **#49, the grid** (10,000 surveys a kind; psi 0.5, p 0.6, 3 replicates): with two samples a
  site, inside the rule's margin only at 60 sites from 0.90; at 0.96, 35 sites miss by 3.0
  Monte Carlo errors on the sample state's coverage (0.891) and 40 meet by 0.8. With three
  samples a site, every kind from 0.93 is inside by 3.3 errors or more. The rule's answer:
  0.96, by the fallback. A probe at 2,000 surveys had the three-sample reading at 0.96 too;
  at 10,000 it is 0.93.
- **#49, the margin:** it read bias and calibration and left coverage out. On the grid's top
  row the verdict turned on coverage with the old margin at +3.6, so it now reads every number
  the verdict reads.
- **#50** (40 pairs, 5 samples, 3 replicates, psi 0.5, theta 0.6, p 0.6; 10,000 surveys a
  kind): with a pair's states correlated at 0, 0.25, 0.5, 0.75 and 1, occupancy averages 0.500
  to 0.503 and its interval's coverage is 0.953, 0.928, 0.899, 0.870 and 0.851, the estimates
  spreading 1.41 times the reported standard error at 1. With 0.25, 0.5 and all of theta
  carried downstream, occupancy averages 0.573, 0.607 and 0.623 where the species is at 0.5,
  and 11.8%, 16.9% and 19.9% of the sites with a positive did not hold it. No fit of the
  80,000 failed a check.
- **#44 and the cost of `R/utils.R`:** every digest moved, and occupancy's, removal's,
  activity overlap's and richness's bundles, with both overlap choices and the richness range,
  came back identical in every number.
- **Times, on the Apple M4 Max:** the ten runs side by side, 41 minutes; the whole mutation
  table, 586 rows less the two added after it, 1 hour 31 minutes at 4 workers, 584 of 584
  noticed and 452 of 468 tests red; `R CMD check`, 20 minutes 17 seconds, 0 errors, warnings
  and notes; the whole suite at the branch's head, 468 tests and 4,286 expectations with 0 failed and 1 skipped, in 18 minutes.
- **The reviews:** five rounds, six reviewer agents. Rounds 1 to 3 on the code (no bug; 15
  fragile points), round 4 on the write-up (12 findings, 4 of them wrong statements), round 5
  on the fixes (8). A round found a defect inside an earlier fix three times, so the loop
  ended on an enumeration: 31 places for the code, 207 claims for the prose, the 6 classes of
  site of the one guard found short.

## Evidence

- `data-raw/logs/recovery_run/20261125_i68_*` (the five logged runs, the mutation table and
  the two rows added after it)
- `data-raw/logs/multiscale_samples/20261125_i68_*` (the evidence run for the floor, then the
  bundle's)
- `data-raw/logs/multiscale_shared/20261125_i68_*`
- `data-raw/logs/overlap_smoothing/20261125_i68_*`, `data-raw/logs/overlap_interval/20261125_i68_*`,
  `data-raw/logs/richness_range/20261125_i68_*`
- `data-raw/logs/bayesian_alignment/20261125_i68_*`
- `scripts/` here: the drivers kept from the session's scratch directory, as run but for the
  checkout's path. `launch.sh` and `collect.sh` make and bring back the ten runs side by side,
  `compare.R` holds each rebuilt bundle against the one before, and `red.R` and `red2.R` show
  the article's guards red on wrong bundles.
- `findings.md` here: the plan review's probes, the prototype for #40 and each review round's
  fixes, with their code.
- `research/recovery.md`, "Multi-scale occupancy": the verdicts that outlive this issue ("The
  two starts", "The floor on site detection", "Sites that share water").

## Owed

- Mark #44, #40, #49 and #50 done by hand once the PR merges (the PR body uses `Relates to`, so the merge cannot close them before the work has landed).
  Done at the merge, 2026-11-25: each body was given its outcome and the PR body was changed to
  name each as fixed, so the merge closed all four with #68.

Closed by: PR #87.
