# Task: Backlog move 3: Multi-scale occupancy and the shared fit code (#68)

**If we do it:** multi-scale occupancy's open questions are settled in one branch that pays its logged run and the mutation table once: the remedy for a polynomial far from zero, where the rule's floor on site detection sits, what sites that share water cost, and one check of a formula's terms shared with occupancy. **If we never do:** each is paid for separately, and `check_terms()` stays copied inline in occupancy.

PARKED 2026-11-25 at the owner's word, baseline only.

Branch `68-backlog-move-3-multi-scale-occupancy-and`, from `origin/main` `d13a138`. One PR covering #44, #40, #49 and #50, so that every logged run, the samples run and the mutation table are paid for once.

## Context

Move 3 of `planning/backlog.md` (it waited on moves 1 and 2, both now merged). It settles multi-scale occupancy's open questions in one branch: one check of a formula's terms shared by both fits (#44), a remedy for a polynomial of a covariate far from zero (#40), where the rule's floor on site detection sits (#49), and what sites that share water do to a fit (#50). All four members read FREE (no claim, PR or branch). #69 (move 4) is in flight on another session; its plan put the alignment-check duty on whichever of the two PRs merges second.

## Decided at the gate (owner, 2026-11-25)

- **#40: QR search plus docs, measured first.** The fit searches on the orthonormal QR form of each design and carries the coefficients and covariance back exactly (beta = R⁻¹γ, V = R⁻¹ V_γ R⁻ᵀ). The Hessian check reads the Hessian on the search's scale: whether the point is a maximum does not change under an invertible reparametrisation, but its smallest eigenvalue does. **Rule, written before the prototype:** ship it if, on the issue's 120 surveys (150 sites, 3×3, x ~ N(30, 1), seeds 1–120), the fit of `~ x + I(x^2)` reaches the log-likelihood of `poly(x, 2)` (the same column space) within 1e-6 on every survey where poly's fit fails no check, and every goccu oracle test passes. Otherwise ship docs only. Either way, `?pk_fit_multiscale` "Covariates" names centring and `poly()`. The issue's option 2 (centre and scale each column) was set aside: correlation between columns does not change under centring, and x and x² correlate at about 0.9997 here.
- **#49: measure, then raise, by a rule written now.** A grid of site detection {0.84, 0.87, 0.90, 0.93, 0.96} × sites {35, 40, 60}, with 2 samples a site, 3 replicates, psi 0.5, p 0.6, and theta solved for each target. Each kind is 10,000 surveys through `data-raw/multiscale_samples.R`. **The new floor is the lowest grid value d at which every kind at d and at every larger grid value meets what a standard design is held to, with margin ≥ 2 Monte Carlo errors, at every site count.** It stays one number. A standard design that falls below it (likely `long_weak` at 0.836) becomes a hard case asserting what it is measured to do. If no grid value qualifies, the floor goes to 0.96 and the owner is told. If the rule's answer differs from what was expected, the rule is followed and the owner is told, with the alternative not taken.
- **#50: paragraph plus bundle, no change under `R/`.** No hard case and no sample-check row.
- **#44: `check_terms()` moves to `R/utils.R`.** That file is in all five models' `recovery_sources`, so every digest moves. All five logged runs, the samples run, `overlap_smoothing`, `overlap_interval` and `richness_range` run again. Only multi-scale's numbers may move. Each of the other four must come back identical to its bundle. This was #14's cost too: about 42 minutes, side by side, on the M4 Max.
- **Alignment check:** at the end, after merging `main`, run `Rscript data-raw/bayesian_alignment_check.R`, renumber what moved, and reread each row whose anchor or number changed. If #69 has merged by then, that includes `research/bayesian_alignment_multiscale.md`.

## Phase 1: #44 — one check of a formula's terms
- [ ] Test first: `test-utils.R` tests `check_terms()` (offset refused, `|` and `||` refused, a plain formula returned invisibly). Occupancy and multi-scale keep their own refusal tests.
- [ ] Move `check_terms()` from `R/pk_fit_multiscale.R` to `R/utils.R`, and replace occupancy's inline loop (`R/pk_fit_occupancy.R` ~L176–188) with `check_terms(psi, "psi"); check_terms(p, "p")`.
- [ ] Re-point mutation rows `offset-accepted`, `bar-accepted`, `ms-offset-accepted` and `ms-bar-accepted` (`data-raw/recovery_mutate.R` ~L494, ~L1226). Two rows break the helper in `R/utils.R` (tests `pk_fit_occupancy|pk_fit_multiscale|utils`) and two drop each fit's call. Run these rows by id.
- [ ] `devtools::test()` for occupancy, multi-scale and utils; lint.

## Phase 2: #40 — prototype, then the QR search or docs
- [ ] Prototype in the scratchpad (not committed): the issue's 120 surveys under the current fit and under a QR search. Count failed checks and the log-likelihood gap to `poly(x, 2)`, and run the goccu oracle tests against the QR build. Apply the rule above and record the numbers in `findings.md`.
- [ ] Tests first: `~ x + I(x^2)` reaches `poly(x, 2)`'s log-likelihood on a seeded far-from-zero survey; coefficients and covariance on the original scale agree with an unmodified fit on a well-conditioned design; `predict()` is unchanged.
- [ ] If QR ships: `multiscale_core()` (`R/pk_fit_multiscale.R` ~L464) searches on QR of each design (the data start mapped through R, the Hessian on the search's scale, vcov carried back), and the `fit_checked()` and boundary paths keep reading original-scale values. Otherwise: the note on the `hessian` row names the remedy where the design's columns are nearly collinear.
- [ ] Help page "Covariates" and "Starting values" updated. Mutation rows for the new code, plus re-pointed rows whose source text moved, all run by id.

## Phase 3: #49 — measure the floor, apply the rule
- [ ] Add the grid kinds to `data-raw/multiscale_samples.R`, with theta solved from target detection and the kinds de-duplicated against the existing table. Commit, then run on the M4 Max into `data-raw/logs/multiscale_samples/20261125_i68_*` (evidence for the decision; the bundle is rewritten in Phase 6).
- [ ] Apply the floor rule: change `recovery_rule_multiscale["detected"]`, reclassify any standard design that falls outside it as hard, with an assertion well inside what it measured, and update `test-recovery-multiscale-designs`/recovery tests. Tell the owner the floor and the margin in the final report.

## Phase 4: #50 — sites that share water
- [ ] New `data-raw/multiscale_shared.R`. Paired sites, simulated by the script: occupancy correlated within a pair from independent to identical (ρ ∈ {0, 0.25, 0.5, 0.75, 1}); separately, DNA carried from the upper site into the lower site's samples at a few strengths. Base: 40 pairs, 5 samples, 3 replicates, psi 0.5, theta 0.6, p 0.6. Fitted as the package fits today, 10,000 surveys a kind through `recovery_run()`. Bias and coverage of psi, theta and p, both states, and each verdict with its margin. The guards are the same as in `multiscale_samples.R` (refuses a dirty tree; digest of the sources and the script).
- [ ] Bundle `inst/vignette-data/shared_multiscale.rds`, added to `test-recovery-bundle.R` (digest, plus the numbers the article quotes); log dir `data-raw/logs/multiscale_shared/` with a README.

## Phase 5: review before the long runs
- [ ] `/code-check branch`; fix; merge `origin/main`.

## Phase 6: logged runs and the mutation table (M4 Max, after the code is committed)
- [ ] Side by side in clones: `recovery_run.R` for all five models, `multiscale_samples.R`, `multiscale_shared.R`, `overlap_smoothing.R`, `overlap_interval.R`, `richness_range.R`, then `recovery_run-merge.R`/`recovery_tables.R`. Confirm that only multi-scale's numbers moved, and that the four other models' bundles are identical apart from digest, commit and date.
- [ ] `recovery_mutate.R --workers=4` (about 2 h 10 m); read the list of tests no row turned red.

## Phase 7: article, research, NEWS
- [ ] `vignettes/multiscale.Rmd`: the rule and range as the bundle gives them; "How many samples does a site need?" with the grid; a new subsection under "Where does it break?" on sites that share water, from the bundle, replacing the "What was not tried?" line; the remedy for a polynomial. Every number held by a `stopifnot()` well inside the bundle. Render from an install of the branch in a scratch library; send a phone copy.
- [ ] `research/recovery.md` multi-scale sections (the rule, outside it, "What this does not show", the two starts/QR). Grep the siblings with line breaks folded for phrases that went stale.
- [ ] `NEWS.md` bullet under the development heading; references rows if a citation is added (`test-references.R`).
- [ ] Run the alignment check and renumber what moved; run `bayesian_alignment_check.R`'s planted cases if its rows changed.

## Owed at the end (reported, done after merge)
- [ ] Mark #44, #40, #49 and #50 done by hand once the PR merges (the PR body uses `Relates to`, so the merge cannot close them before the work has landed).

## Validation
- [ ] Tests pass (whole suite, bundles included)
- [ ] `/code-check` clean (once over the branch with `/code-check branch`)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

Verification: #44, the occupancy logged run's numbers are identical to its bundle, plus its four rows noticed. #40, the prototype rule's counts in `findings.md`, the goccu oracle tests, and the far-from-zero test. #49, the grid log and the rule applied as written, with the designs test holding each standard design to the new rule. #50, the bundle test. Every guard is shown red by its mutation row or by hand.
