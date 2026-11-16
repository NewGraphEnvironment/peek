# Plan review, peek#3

Plan agent, spawned 2026-11-15 23:03 UTC against the baseline commit `b240979`; reported the same evening. Its reply, taken from the transcript by script and unedited below. What was checked and done about each finding is in `findings.md`, "Plan review".

## Review of `planning/active/task_plan.md` (peek#3)

Four blockers, all in Phases 2-3: the standard designs have no numbers, plain `occu()` returns a false boundary fit on one plausible camera design, the bootstrap GOF inside every fit breaks the CI time budget, and the 300-replicate threshold is partly decided by the seed.

**How I checked.** Everything listed was read. The R probe took three stdin `Rscript` calls rather than one: the first died on a `vcov()` error (itself a finding), the second completed it, and a 10-second third settled whether boundary fits were true optima. Nothing was written. "Checked" means run here on unmarked 1.5.2 with 1,800 replicates per design, or read in installed pkgdown 2.2.0 or in the shared workflows at `@v1` (fetched read-only with `gh api`). "Memory" means not verified.

### Probe numbers (constant psi and p; Wald interval back-transformed from the logit)

| design | bias psi | spread of 300-rep block means | coverage psi | psi > .99 |
|---|---|---|---|---|
| 175 x 3, psi .3, p .6 | +0.001 | 0.000 to +0.005 | 0.961 | 0 |
| 175 x 3, psi .3, p .3 | +0.014 | +0.008 to +0.018 | 0.965 | 0 |
| 175 x 3, psi .1, p .3 | +0.037 | +0.025 to +0.048 | 0.977 | 0.018 |
| 138 x 4-6, psi .4, p .3 | +0.003 | -0.001 to +0.010 | 0.963 | 0 |
| 138 x 4-6, psi .15, p .2 | +0.025 | +0.015 to +0.036 | 0.957 | 0.010 |
| 60 x 12, psi .5, p .15, default starts | +0.030 | +0.019 to +0.050 | 0.913 (blocks 0.887 to 0.950) | 0.049 |
| same, starts from the data (third run) | +0.006 | not run | 0.953 | 0.001 |
| 60 x 12, psi .2, p .1 | +0.035 | +0.021 to +0.047 | 0.983 | 0.013 |
| 20 x 5, psi .5, p .3 | +0.038 | +0.030 to +0.050 | 0.981 | 0.018 |
| 20 x 5, psi .5, p .5 | +0.005 | 0.000 to +0.009 | 0.964 | 0 |
| 100 x 3, psi .5, p .1 | +0.126 (rest: -0.021) | +0.088 to +0.143 | 0.932 (rest: 0.905) | 0.284 |
| 100 x 2, psi .5, p .1 | +0.216 (rest: -0.150) | +0.200 to +0.240 | 0.917 (rest: 0.809) | 0.566 |

"Rest" means fits not at the boundary. A fit takes 3 to 5 ms on this machine.

## Blockers

**B1. Phase 3, L149-151: the standard designs have no numbers, and the bar passes or fails on that choice.**
- "Camera weeks, 3 PCRs as visits, 4 to 6 drops" names sources, not sites, visits, psi and p.
- Checked: common-species versions pass easily. Rare-species versions of the same three designs miss 0.02 through real small-sample bias (+0.025 to +0.037), whatever the starting values.
- Phase 3 is also the only build phase with no "tests first, red". The implementer would pick psi and p with the results in view.
- The values and the stated range ("standard down to psi x, p y, n sites") need fixing before the tests are written.

**B2. L79-80 and L124-126: plainly wrapped `occu()` returns a false boundary fit on one plausible camera design.**
- Checked at 60 sites x 12 weeks, psi .5, p .15: 5% of fits return psi > .99 with NA standard error, convergence code 0 and no warning.
- Every one had a negative log-likelihood worse than a refit started from the naive estimates, by a median of 4.95.
- That alone gives bias +0.030 and coverage 0.913. With data-based starts it is +0.006 and 0.953.
- It depends on the design: it is absent at 100 x 12.
- The plan's three responses to a miss (replace, narrow, report as a bound, L76-78) do not include fixing the wrapper's starts. The signature has no `starts` and no restart.

**B3. L137-140 with L145-146: bootstrap GOF inside every fit multiplies the live recovery cost by the bootstrap count.**
- `pk_fit_occupancy()` "calls all four" diagnostics, and `recovery_run()` reports the share each one flagged.
- Checked timing: about 3,600 fits is roughly 18 s. With 200 bootstrap refits per fit it is about an hour locally, against the shared R-CMD-check's 45-minute timeout (read in the workflow).
- The signature has no simulation count, no off switch and no seed. A fit that draws random numbers also changes the caller's RNG state.

**B4. L56-58: 300 replicates cannot resolve the bar where the estimator is noisy, so the seed decides.**
- Checked: the Monte Carlo SE of the mean is sd/sqrt(300), which is 0.003 at 138+ sites and 0.008 to 0.010 at 20-60 sites.
- A design with true bias +0.025 gave 300-rep block means from +0.015 to +0.036.
- Coverage has SE 0.013 at 0.95. Blocks ran 0.937 to 0.987 around a true 0.963.
- So the test tells 95% from about 87% or lower, not from 90%. A 90% interval passes a "≥ 90%" bar about half the time.
- Because the run is seeded, CI will not flake; the pass is fixed by the seed and the RNG call order. Any refactor of `pk_sim_occupancy()` can flip a near-margin design.
- The 2,000-replicate run is "logged as evidence" (L60-61) but holds nothing.

## Gaps

**G1. L119-123: the fit object lacks what its own methods and Phase 2 need.**
- Missing: `y` with its NA mask, `site` and `visit`, the formulas with factor levels and scaling, the optimiser result (code, message, Hessian), and logLik.
- `predict()` cannot build a design matrix without the formulas.
- `pk_diag_gof()` cannot resimulate or refit without the data and formulas.
- An exported `pk_diag_convergence(fit)` has no code or Hessian to read.

**G2. L119-121: "estimates on the probability scale" is undefined for a covariate fit, and for three of the five models.**
- peeking's `ci()` is explicitly for intercept-only or means parameterisations; `plogis()` of a slope means nothing.
- Removal's abundance, overlap's coefficient with a bootstrap interval, and iNEXT's richness have no logit and no `vcov`.
- "The Wald interval written once" therefore serves two models, yet the drafts call this object the pattern (L251).

**G3. L132-133: `pk_diag_convergence()` has its inputs, but only if the wrapper reads them itself.**
- Checked: `fit@opt` holds `par, value, counts, convergence, message, hessian`.
- unmarked does not warn on a non-zero code: 7% of fits at 40 x 8, psi .3, p .1 and 14% at 100 x 2 had one, with no warning.
- `vcov()` throws an error on an exactly singular Hessian (all-detections data, and about 0.6% of fits on a rare-species design). The interval code must catch it, or the fit errors instead of returning a failed check.
- All-zero data returns code 0 with finite standard errors near 20,000, so "every standard error finite" passes there.
- If the function is written against unmarked's slots, the multi-scale issue's `optim()` fit cannot reuse it.

**G4. L137-138: the GOF is well defined with missing visits and covariates, but the plan omits what makes it workable.**
- Memory: the MacKenzie-Bailey chi-square groups sites by missingness pattern, and with covariates sums each site's history probability.
- Unstated: 2^K histories (4,096 at 12 weeks) need the "observed histories plus remainder" form.
- Unstated: ragged designs (4-6 drops, unequal camera weeks) split into many small cohorts.
- `pk_sim_occupancy()` must accept a per-site psi vector, a sites x visits p matrix and the exact NA mask. L115-118 offers p by visit and one covariate.
- Refit failures inside the bootstrap need counting.
- "The later models reuse it" conflicts with L276, where multi-scale uses a different statistic. The reusable part is the bootstrap loop, with a statistic per model.
- No oracle is planned. AICcmodavg is not installed (checked); `unmarked::parboot()` is.

**G5. L134-136: the boundary and sample checks miss the common cases.**
- Boundary is undefined once psi has a slope: is it fitted probabilities or separation?
- Sample misses "no site with more than one detection", one usable visit per site, and a single visit.

**G6. L149-151: no design carries a site-by-visit covariate.**
- Every camera fit in `wi_models.R` is `p ~ log(effort)` with NA where there is no effort, and psi with five or more terms.
- One covariate on psi is not "what peeking runs".

**G7. L152: "20 sites" has no stated expectation and no diagnostic that could flag it.**
- Checked: it passes at p .5 (+0.005) and misses at p .3 (+0.038).

**G8. L205, question 5 "settled": two things filed under it are left without a home.**
- `fdis_catch_per_length` is not a table from a fit.
- `fit_row()` and `mm_row()` are AICc comparison rows. L30 describes `fit_row()` only as a standard-error stop.
- Every reference script that fits a covariate compares by AIC (`bruv` dAIC, goby screen and cut tables, `modSel`). The fit object has no logLik, AIC or parameter count.

**G9. `findings.md` "passes or cameras as visits": pass-as-visit occupancy is not placed.**
- It appears only as the falling-p hard case.
- The plan never says whether 2-3 passes at realistic p is inside the range we run; 2-3 visits is otherwise hard-case territory.

## Ordering

- **O1. L102 against L196-214.** The four issues are filed in Phase 0 describing a pattern that does not exist yet. Phase 6 re-reads peek#3, #2 and #8, not the four.
- **O2. L113-127 against L131-140.** Phase 1's fit, print and tests land before any diagnostic exists, and before the singular-`vcov()` handling from G3. Phase 1 commits a fit that errors on degenerate data.
- **O3. L166-170 against L179-183.** The bundle and the 2,000-replicate run are built before the article that reads them, at a commit that can never be the merged one. Nothing reruns them or detects staleness after Phase 5-6 or review fixes.
- **O4. L218-219.** The step turns Pages on and then fetches. The `gh-pages` tree can be read before Pages is on.
- **O5. L72 against L83-84 and L222.** The four issues are called independent, but each edits `data-raw/recovery_mutate.R`, `research/recovery.md`, `research/recovery.csv`, the `articles:` index, DESCRIPTION and NEWS.

## Assumption

**A1. L153, "closure broken biases psi high": true only for some mechanisms and one definition of truth (checked).**
- Random in-and-out: +0.31 against occupancy at a visit, +0.010 against ever-used.
- Markov, stationary .4: mean estimate 0.75 against 0.754 ever-occupied.
- Emigration only: -0.036 against initial occupancy, coverage 0.887.
- The plan fixes neither the mechanism nor the truth. "No diagnostic catches it" was not checked and is doubtful for Markov change at high p.

**A2. L154-155, p falling by pass: the direction is high, but only a steep fall shows.**
- Derived and checked: p .6/.4/.2 gives +0.041; p .5/.4/.3 gives +0.011, inside the bar.
- `p ~ visit` meeting the bar is the generating model refitted.
- It does not answer peeking#6: depletion makes passes dependent within a site and ties p to abundance, and the simulation has neither.

**A3. L152, low p: the overall bias and the bias "among the rest" have opposite signs (checked, table above).**
- Coverage passes 90% only because 45-62% of intervals span nearly 0 to 1.
- The harness needs a stated rule for failed and vacuous fits in each denominator.

**A4. L82, `NOT_CRAN` in CI.** Memory: `setup-r` sets it. Checked: the shared workflow's skip step only prints, so skipped recovery tests leave the run green.

**A5. L187, favicons.** `pkgdown/favicon/` is committed (checked), so "delete" would remove tracked files; restore is meant.

## Scope

- **S1. L145-148.** `recovery_run()` is fixed as the pattern from one logit-scale model. "5% relative for counts", estimators that can be infinite and bootstrap intervals first meet it in later issues.
- **S2. L166-167.** 2,000 replicates of about 12 designs is roughly two minutes at the measured speed. "A copy under `caffeinate`" only makes sense if B3 stands.

## Acceptance

**AC1. Phase 4 guards with no mutation.**
- The singular-`vcov()` path.
- The "not run" row (L139-140).
- Argument checks and the missing-unmarked message.
- Harness denominators (dropping failed or boundary fits).
- Any diagnostic made to always flag: nothing bounds the false-flag share on standard designs.
- Sub-checks: convergence has three and sample has two, with one mutation per function.
- Covariate alignment (visit matrix flattened the wrong way, site rows permuted).
- The hard-case direction assertions.

**AC2. Listed mutations the tests may not notice.**
- "Diagnostic always passes" for convergence: no design asserts a convergence flag, and the fit function has no way to force one. It needs a hand-built input (see G3).
- "psi and p swapped": invisible if the attached truth is swapped too, or wherever psi equals p.
- The interval mutation is 80% because the bar cannot see 90% (B4).

**AC3. L183 and L237-238.** A `stopifnot()` holds the chunk's literal, not the sentence's. The match between the prose and the number is a person reading.

**AC4. L185-187 and L240: the noindex check is one manual grep.**
- Checked: the shared workflow has no noindex step.
- The four later PRs each edit `_pkgdown.yml`.

**AC5. L62-67: placement of `noindex` is right, but the deploy publishes more than the plan lists.**
- Checked: `template: params: noindex: true` is read at `BS5/templates/head.html` line 65 and puts the tag on every HTML page.
- Checked in pkgdown 2.2.0, not covered by that tag: a `.md` twin of every page and `llms.txt` (unless `llm-docs: false`), `sitemap.xml`, and `search.json` with full text.
- Also published: `authors.html` with the owner's name, email and ORCID.
- Also published: a README that states the repo is private and links to its issues, a changelog linking private issue numbers, "source" links, and the bundle's commit hash.
- Memory: a page is built for any `@keywords internal` topic, so the harness needs `@noRd` to stay off the site.
- Checked: deploys also fire on `release` and `workflow_dispatch`.

## The four issue drafts (L250-354)

**All four.**
- The Decisions section carries gate decisions 1-5 but not "a threshold is never loosened" (L76-78). Only richness has a missed-bar clause.
- None says whether an oracle package goes in `Suggests`. If it does not, the oracle tests skip silently in CI.
- All depend on G1-G3 being built in a backend-neutral way.

**Multi-scale.**
- It names `gocc_fit()` without a path or commit.
- It omits that an upstream unmarked issue on the enumeration is open (the header of `goccu_check.R`), which bears on "our own".
- The shapes of `sample` and `replicate` covariates are unstated.
- It needs a per-model GOF statistic (G4) and a new sample check for one sample a site.

**Removal.**
- The estimand is unstated: abundance per site, a shared p, or a mean.
- No abundance is given for the standard designs.
- Memory: the estimate is undefined when catches do not decline, so a "mean estimate" needs a rule.
- The interval scale is unstated.
- The falling-p direction (abundance low) is correct, from memory.
- FSA in CI means the 63 packages the plan avoids.

**Overlap.**
- "The rule in the cited paper" cites no paper.
- The interval type is unstated.
- A bootstrap inside each of 300 live fits repeats B3.
- Memory: kernel overlap is biased low near 1 and percentile intervals under-cover, so the standard design may miss the bar with no clause for it.
- `pk_fit_overlap(x, y)` breaks the "`y` is the data" convention.

**Richness.**
- "Detection spread as in our camera sets" gives no numbers or pointer.
- Which iNEXT function is wrapped is unstated; `iNEXT()` bootstraps on every call.

## Original issue items not done, declined or moved

- G8 and G9 above.
- The model-builder family's "comes back if a model fits nothing" is carried into no issue.
- `research/dependencies.md`'s status line and its "#3" pointers for removal, overlap, richness and spOccupancy's "second (provisional)" are not named in Phase 6.
- The `diag` row for `mcmc_check` and `occ_ppc` in the function map gets no "declined" note.

### Critical Files for Implementation
- /Users/airvine/Projects/repo/peek/planning/active/task_plan.md
- /Users/airvine/Projects/repo/peek/planning/active/findings.md
- /Users/airvine/Projects/repo/peek/research/boundary.md
- /Users/airvine/Projects/repo/peek/_pkgdown.yml
- /Users/airvine/Projects/repo/peek/.github/workflows/pkgdown.yaml
