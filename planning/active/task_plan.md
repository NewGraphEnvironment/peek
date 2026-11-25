# Task: Backlog move 3: Multi-scale occupancy and the shared fit code (#68)

**If we do it:** multi-scale occupancy's open questions are settled in one branch that pays its logged run and the mutation table once: the remedy for a polynomial far from zero, where the rule's floor on site detection sits, what sites that share water cost, and one check of a formula's terms shared with occupancy. **If we never do:** each is paid for separately, and `check_terms()` stays copied inline in occupancy.

Parked 2026-11-25 at the owner's word, baseline only. Resumed the same day: the phases below were rewritten by the plan review (`planning/active/review-plan.md`), which changed no gate decision.

Branch `68-backlog-move-3-multi-scale-occupancy-and`, from `origin/main` `d13a138`. One PR covering #44, #40, #49 and #50, so that every logged run, the samples run and the mutation table are paid for once.

## Context

Move 3 of `planning/backlog.md` (it waited on moves 1 and 2, both now merged). It settles multi-scale occupancy's open questions in one branch: one check of a formula's terms shared by both fits (#44), a remedy for a polynomial of a covariate far from zero (#40), where the rule's floor on site detection sits (#49), and what sites that share water do to a fit (#50). All four members read FREE (no claim, PR or branch). #69 (move 4) is in flight on another session; its plan put the alignment-check duty on whichever of the two PRs merges second.

## Decided at the gate (owner, 2026-11-25)

- **#40: QR search plus docs, measured first.** The fit searches on the orthonormal QR form of each design and carries the coefficients and covariance back exactly (beta = R⁻¹γ, V = R⁻¹ V_γ R⁻ᵀ). The Hessian check reads the Hessian on the search's scale: whether the point is a maximum does not change under an invertible reparametrisation, but its smallest eigenvalue does. **Rule, written before the prototype:** ship it if, on the issue's 120 surveys (150 sites, 3×3, x ~ N(30, 1), seeds 1–120), the fit of `~ x + I(x^2)` reaches the log-likelihood of `poly(x, 2)` (the same column space) within 1e-6 on every survey where poly's fit fails no check, and every goccu oracle test passes. Otherwise ship docs only. Either way, `?pk_fit_multiscale` "Covariates" names centring and `poly()`. The issue's option 2 (centre and scale each column) was set aside: correlation between columns does not change under centring, and x and x² correlate at about 0.9997 here.
- **#49: measure, then raise, by a rule written now.** A grid of site detection {0.84, 0.87, 0.90, 0.93, 0.96} × sites {35, 40, 60}, with 2 samples a site, 3 replicates, psi 0.5, p 0.6, and theta solved for each target. Each kind is 10,000 surveys through `data-raw/multiscale_samples.R`. **The new floor is the lowest grid value d at which every kind at d and at every larger grid value meets what a standard design is held to, with margin ≥ 2 Monte Carlo errors, at every site count.** It stays one number. A standard design that falls below it (likely `long_weak` at 0.836) becomes a hard case asserting what it is measured to do. If no grid value qualifies, the floor goes to 0.96 and the owner is told. If the rule's answer differs from what was expected, the rule is followed and the owner is told, with the alternative not taken.
- **#50: paragraph plus bundle, no change under `R/`.** No hard case and no sample-check row.
- **#44: `check_terms()` moves to `R/utils.R`.** That file is in all five models' `recovery_sources`, so every digest moves. All five logged runs, the samples run, `overlap_smoothing`, `overlap_interval` and `richness_range` run again. Only multi-scale's numbers may move. Each of the other four must come back identical to its bundle. This was #14's cost too: about 42 minutes, side by side, on the M4 Max.
- **Alignment check:** at the end, after merging `main`, run `Rscript data-raw/bayesian_alignment_check.R`, renumber what moved, and reread each row whose anchor or number changed. If #69 has merged by then, that includes `research/bayesian_alignment_multiscale.md`.

## Decided in the plan review (mechanism, 2026-11-25)

Each is a detail a gate decision left open, settled here with one line of why. The evidence is in `review-plan.md` and the probes in `findings.md`.

- **#40, the scale of the search.** A design of two or more columns and full rank is searched on `Q * sqrt(n)` of its rows with data (each column a mean square of 1, signs set so R's diagonal is positive), and the coefficients come back as R⁻¹γ. Why: the Hessian check's limit is an absolute 1e-6, and on orthonormal columns every eigenvalue is divided by the rows with data, an intercept-only fit's included.
- **#40, a design of one column, or of deficient rank, is searched as it is.** Why: a fit with no covariate is then the same fit bit for bit, which the logged run can check exactly, and a deficient R has no inverse.
- **#40, the rule is read one-sided.** A search that ends above `poly`'s log-likelihood has reached it. Why: "reaches" is about falling short.
- **#40, `fit$convergence$hessian` is on the scale searched and `fit$vcov` on the coefficients'.** Why: the gate put the check on the search's scale, and `predict()` and the states read the covariance of the coefficients.
- **#40, the two starts.** The choice between two ends is a function, `multiscale_keep()`, tested on its own and on a survey where the data's start ends higher. Why: the uncentred quadratic that showed it stops being such a survey (0 of 120 in the probe). The first review round found others, with theta near 1 (46 of 600), after the prototype's scan, all away from a boundary, had found none. Whether to keep a second start is #11's gate decision and is not reopened.
- **#40, occupancy is measured, not changed.** A failure there is a sentence in `?pk_fit_occupancy` and a new issue. Why: #40 is about the multi-scale fit, and the gate's remedy is its search.
- **#49, the rule is a function with its grid as facts** (`recovery_floor_multiscale`, `recovery_floor_choose()` in `R/recovery-multiscale.R`); the bundle carries the choice and a test holds the rule's `detected` to it. Why: a choice made on results has a producer (#13's pattern).
- **#49, the margin reads every number the verdict reads, each coverage included.** Why: at the grid's top row the probe's verdict turns on coverage, which the script's margin leaves out, and its own test says the script must then keep that number.
- **#49, three samples a site are measured at the grid's values as context the rule does not read.** Why: the grid's line raises site detection by raising theta into its ceiling, so without it the article has no survey at the floor that meets with room at 35 and 40 sites.
- **#49, the rule's tests go in a new `tests/testthat/test-recovery-multiscale-designs.R`.** Why: a mutation row on the rule then costs seconds, not the live file's five minutes.
- **#50, the draw.** The script draws each pair's states and hands them to `pk_sim_multiscale()` as a psi of 0 or 1; carried DNA is a second independent source at the lower site, `1 - (1 - theta * z_lower) * (1 - carry * theta * z_upper)`. Why: the samples and replicates stay the package's simulator's.
- **#50, three things the table needs.** Each margin reads coverage; each kind counts the sites with a positive that did not hold the species; the kind with no dependence must meet what a standard design is held to, or the script stops. Why: coverage is what dependence moves, a site with a positive is left out of the states the harness summarises, and a control tells a fault in the draw from an effect.
- **Two reviews.** `/code-check branch` on the code before the long runs, and a second pass on what is written after them. Why: the parked plan left the article and `research/recovery.md` outside any review.
- **The runs are made on this Mac, in clones.** Why: it is the machine the bundles name (Apple M4 Max, macOS Tahoe 26.6.2, R 4.5.2, read from the occupancy bundle on 2026-11-25).

**Measured since (`findings.md`):** the search ships; the floor is 0.96 by the fallback, with two samples a site and 35 sites still short of the bars there on coverage; read on three samples a site the rule gives 0.93, which is not taken and goes to the owner. **Expected, and told to the owner before the run:** #40's rule ships the QR search (the probe is within 8.8e-9 of `poly` on all 120 surveys). #49's floor comes out at 0.96, most likely by the gate's fallback, and `long_weak` becomes a hard case.

## Phase 1: #44, one check of a formula's terms
- [x] Test first: `test-utils.R` tests `check_terms()` (an offset refused, `|` and `||` refused, each naming the argument; a plain formula returned invisibly). Occupancy and multi-scale keep their own refusal tests.
- [x] Move `check_terms()` from `R/pk_fit_multiscale.R` to `R/utils.R`, and replace occupancy's inline loop (`R/pk_fit_occupancy.R:178-188`) with `check_terms(psi, "psi"); check_terms(p, "p")`.
- [x] Mutation rows: `offset-accepted` and `bar-accepted` re-pointed at the helper in `R/utils.R` (tests `utils|pk_fit_occupancy|pk_fit_multiscale`); two rows that drop each fit's call. Run the four by id.
- [x] The three files' tests and lint. From this commit to Phase 6, nine tests of `test-recovery-bundle.R` fail on the digest (five models, the samples bundle, both overlap bundles, the richness range): expected, and not repaired before the runs.

## Phase 2: #40, prototype, then the QR search or docs
- [x] Prototype in a scratch clone named `peek` (not committed), with the search as "Decided in the plan review" has it. On the issue's 120 surveys: failed checks and the gap to `poly(x, 2)` under today's fit and under the QR search, both starts. The whole of `test-pk_fit_multiscale.R` on the QR build, with what fails and why. A scan for a survey whose two QR searches end more than 0.001 apart (the 120, and the six settings of #11's scan). Occupancy on surveys of its own with the same covariate. The tolerance at which `predict()` of the raw polynomial agrees with `poly()`'s. Apply the gate's rule; numbers and code in `findings.md`.
- [x] Tests first: `~ x + I(x^2)` reaches `poly(x, 2)`'s log-likelihood on seeded far-from-zero surveys, with every check passing and the two giving the same `predict()`; coefficients and covariance agree with a search on the design as it is, where that design is well conditioned; a fit with no covariate is identical to one from the search as it is; a design of deficient rank is searched as it is and fails its checks as before; `fit$convergence$hessian` is on the scale searched; the goodness-of-fit refit takes the same search. The two-starts test rewritten on what the scan found, or on the function.
- [x] If it ships: `multiscale_core()` searches on the QR form, with the data's start mapped through R and the coefficients, covariance and fitted values back on the coefficients' scale. Otherwise: the `hessian` row's note names the remedy where a design's columns, scaled, have a reciprocal condition number under 1e-4.
- [x] Help: `?pk_fit_multiscale` "Covariates" (centring and `poly()` named either way) and "Starting values"; `?pk_diag_convergence` on which scale the Hessian is read; the comment on `convergence$hessian` in `R/fit-object.R`; `?pk_fit_occupancy` if the prototype says so.
- [x] Mutation rows for the new code (the transform skipped, the start not mapped, the coefficients not carried back, the covariance not carried back, the scale left at norm 1, a deficient design transformed, the choice between ends), and every row whose source text moved, run by id.

## Phase 3: #49, the floor's rule as code, its run, its answer
- [x] Tests first, in a new `tests/testthat/test-recovery-multiscale-designs.R`: the grid's facts as the gate wrote them, and `recovery_floor_choose()` on tables made by hand, one for each clause (the lowest value that qualifies; a miss at a larger value takes the smaller ones with it; one site count short of the margin; nothing qualifies and the fallback is returned, marked as such; a table with a cell missing is refused).
- [x] `R/recovery-multiscale.R`: `recovery_floor_multiscale` (site detection 0.84, 0.87, 0.90, 0.93, 0.96; sites 35, 40, 60; 2 samples; margin 2; fallback 0.96; context 3 samples) and `recovery_floor_choose()`.
- [x] `data-raw/multiscale_samples.R`: the grid's kinds and the context line built from those facts, theta solved from the target; the margin over every number the verdict reads, each in its own Monte Carlo error; the rule's table and its choice printed and bundled. `test-recovery-bundle.R`: the margin recomputed from the numbers kept, the grid held to the facts, the choice to the rule's function and the package's `detected` to the choice; the assertion that some kind inside the rule misses (line 251) replaced by what the section is now about.
- [x] Mutation rows for the rule and the facts, by id. Commit.
- [x] The evidence run, in a clone on this Mac, logged to `data-raw/logs/multiscale_samples/` by the directory's naming (`<yyyymmdd>_i68_…`, UTC at the start), with a line in its README. About 15 minutes alone.
- [x] Apply the choice: `recovery_rule_multiscale[["detected"]]`; any standard design now outside the rule becomes a hard case that asserts what its live run measures, well inside it; the designs test's rule and lists; the file's header comment. The floor, its margin, whether it came by the fallback and what was not taken go in the final report.

## Phase 4: #50, sites that share water
- [x] `data-raw/multiscale_shared.R`: 40 pairs, 5 samples, 3 replicates, psi 0.5, theta 0.6, p 0.6. Five kinds with the pair's states correlated at 0, 0.25, 0.5, 0.75 and 1; three with carried DNA at 0.25, 0.5 and 1 of theta and independent states. 10,000 surveys a kind through `recovery_run()`, fitted as the package fits today. A line a kind: bias and coverage of psi, theta and p, both states, the share of sites with a positive that did not hold the species, the verdict and its margin with coverage in it. Guards as in `multiscale_samples.R` (a dirty tree refused, the digest of the sources and of the script as it runs), and the control kind must meet. No change under `R/`.
- [x] Bundle `inst/vignette-data/shared_multiscale.rds`, held in `test-recovery-bundle.R` to the code by the digest and to itself (its facts, bar, verdicts and margins recomputed from its numbers). Log directory `data-raw/logs/multiscale_shared/` with a README. The script's refusals shown red by hand in a clone.
- [x] A short run of the script's kinds in a scratch copy (a few hundred surveys) to see the table whole before the long run.

## Phase 5: review the code, before the long runs
- [x] `/code-check branch`, asked to read by issue (#44, #40, #49, #50); fix to convergence, with each row a fix adds run by id. Merge `origin/main`.

## Phase 6: the logged runs (this Mac, each in its own clone, after the code is committed)
- [x] Side by side: `recovery_run.R` for the five models, `multiscale_samples.R`, `multiscale_shared.R`, `overlap_smoothing.R`, `overlap_interval.R`, `richness_range.R`; then `recovery_run-merge.R` and `recovery_tables.R`. Logs named `i68`.
- [x] Hold what must not move: occupancy, removal, overlap and richness and the two overlap bundles and the richness range equal their bundles in every number; the seven multi-scale designs with no covariate equal theirs; only `theta_covariate`, the samples kinds added and a reclassified design's `kind` differ. The samples bundle's choice is the floor applied in Phase 3, or the rule is followed again and the owner told.
- [x] Each log directory's README gets a line for its new log, and any sentence there saying which run a bundle is from is made true again (round 2 found two in `multiscale_samples`; `overlap_smoothing`, `overlap_interval` and `richness_range` each name #14's run).
- [x] `research/public.md`'s row of counts for multi-scale (5 standard designs, 17 quantities, 3 hard) made true of the rebuilt bundle (round 3), and the shared-water README's cutover date read from its first log.
- [x] Commit the bundles, CSVs and logs. The whole suite passes.

## Phase 7: the mutation table
- [ ] `recovery_mutate.R --workers=4` (about 2 h 10 m; `uptime` first). Read the list of tests no row turned red; a test left on it gets a row or a reason in `research/recovery.md`. It runs in worktrees of HEAD, so Phase 8 is written beside it; `data-raw/recovery_mutate.R` is not edited while it runs.

## Phase 8: article, research, NEWS, the alignment check
- [x] `vignettes/multiscale.Rmd`: the rule and the range as the bundle gives them (the guard that the two detection floors are equal, twice; the count of standard kinds in words; the worked bound taken from `long_weak`; which table rows are inside the rule; the answer's bullet on the floor). "How many samples does a site need?" with the grid and the context line, and what the floor's rule gave. A subsection under "Where does it break?" on sites that share water, from its bundle, saying which truth each number is held against, and "What was not tried?" without it. The polynomial: what the fit does now, in "Where does it break?" or nowhere if it ships and needs no caveat. Every number held by a `stopifnot()` well inside the bundle and shown red by hand. Rendered from an install of the branch in a scratch library; a phone copy offered.
- [x] `research/recovery.md`, multi-scale: the rule, inside and outside it, the two starts and the search, "What this does not show" (the floor measured; psi away from 0.5 still not), sites that share water, the mutation table's list. Siblings searched with line breaks folded for phrases that went stale (`CLAUDE.md`'s model paragraph and the help pages included).
- [x] `NEWS.md` under the development heading; `research/references.csv` rows for any citation added (`test-references.R`).
- [ ] `Rscript data-raw/bayesian_alignment_check.R` after merging `main`: renumber what moved, reread each row whose anchor or number changed, and run its planted cases if a row they plant changed.

## Phase 9: the second review, and the pull request
- [ ] `/code-check` over what Phase 6 to Phase 8 added (the article, `research/recovery.md`, NEWS, bundle tests), to convergence.
- [ ] Time the whole suite and read the workflow's limit (`.github/workflows/R-CMD-check.yaml`); `lintr` against an install of the branch; `pkgdown::check_pkgdown()`; `devtools::check()`.
- [x] File the issue for the rule's range of psi (and occupancy's search, if Phase 2 measured a failure), each naming move 3. Filed: #86 and #85.
- [ ] `/planning-archive`, `/gh-pr-push` (`Relates to` each of #44, #40, #49, #50; `Bump: minor`).

## Owed at the end (reported, done after merge)
- [ ] Mark #44, #40, #49 and #50 done by hand once the PR merges (the PR body uses `Relates to`, so the merge cannot close them before the work has landed).

## Validation
- [ ] Tests pass (whole suite, bundles included)
- [ ] `/code-check` clean, twice: over the code before the runs, and over what was written after them
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

Verification: #44, the occupancy logged run's numbers equal to its bundle, and its four rows noticed. #40, the prototype's counts under the gate's rule in `findings.md`, the goccu oracle tests, the far-from-zero test, and seven designs' rows unmoved. #49, the evidence log and the rule's function applied as written, the bundle's choice equal to the package's floor, and the designs test holding each standard design to the new rule. #50, the control kind meeting and the bundle test. Every guard shown red by its mutation row or by hand.
