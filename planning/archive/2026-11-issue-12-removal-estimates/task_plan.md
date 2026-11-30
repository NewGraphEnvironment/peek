# Task: Removal estimates for electrofishing passes that show they recover the truth (#12)

The first-user repo has no removal code. `FSA::removal()` installs 63 packages for one function (`research/dependencies.md`), and nothing shows any removal estimator recovers the truth at the pass counts and capture probabilities we see.

## Context

peek has two models (occupancy #3, multi-scale #11). This issue adds the third, removal:
abundance at each site and one capture probability shared across sites, from catches over
2 to 4 electrofishing passes, with peek's own multinomial likelihood. `FSA::removal()` and
`unmarked::multinomPois()` serve as oracles, and the model is shown to recover known values
before any real pass data reaches it. Today pass data goes to occupancy models, whose
independence assumption it breaks (the first-user repo's issue 6).

The issue body already carries the plan and decisions 1–12. The phases below are that plan,
checked against `origin/main` `eb5eb73`. The issue has no comments. Both prerequisites are
closed: #21 and knowledge#223 (the `statistics` store with Hedger 2013). The work runs in
worktree `../peek-23` (this Mac, the M1 Max), on branch
`12-removal-estimates-for-electrofishing-pas`.

What the code moved, or lacks, since the issue was written:

- **`pk_diag_boundary()` reads every `estimates` row as a probability** (`pmin(est, 1 - est)`,
  `R/pk_diag_boundary.R`), and `fit_checked()` blanks only rows whose own parameter is flagged
  (`R/fit-object.R`). An abundance row would fail the boundary check on every fit. Both files
  are in every model's `recovery_sources`.
- **The recovery bar is absolute only** (`recovery_bar`, `recovery_meets_bar()`,
  `recovery_refused()` in `R/recovery.R`). Decision 4 holds a count to 5% of the truth.
- So **the occupancy and multi-scale bundles are rebuilt** (their digests change), and their
  CSV rows must come back identical. Both were built on the M4 Max on 2026-11-21, so all
  three logged runs are made there, driven from the M1 Max over ssh (memory: long-runs-on-the-other-mac).
- `pk_history_build()` returns 0/1 only. Decision 2 adds counts. Its file is in
  `recovery_sources_none`, so this change moves no digest.
- `data-raw/bayesian_alignment_check.R` reviews `models <- "occupancy"`. #11 left multi-scale
  out and filed #39. Removal follows that precedent with a follow-up issue (decision 16).
- FSA is not installed here (unmarked 1.5.2 is). It goes in `Suggests`.

## Decided at the gate

Decisions 1–12 are in the issue body and are not re-asked. Added by the owner on 2026-11-21,
by question:

13. **Abundance lives in `fit$estimates`.** The table holds `p`, then one `N` row per site,
    with a `site` column (removal's table only). `pk_diag_boundary()` reads only the rows of
    parameters that have a design (the probability rows). An `N` row loses its interval when
    `p`'s boundary row fails, because every N is computed from p.
14. **A site with no catch** has abundance 0 and `NA` se, lower and upper. The sample check
    counts these sites. Hedger et al. 2013 found no catch at about a fifth of 404 open sites.
15. **The abundance floor (decision 10).** Phase 1 reads Hedger 2013, Peterson 2004, Royle 2004
    and Dorazio 2005 in full. A first read of each found no stated floor. If the full read
    finds none, the rule is our own: **at least 30 sites and a mean of at least 20 fish a site**,
    with 3 or 4 passes and p from 0.4 to 0.7, the papers cited for passes and p only. If a
    paper states a floor, the rule uses it and the designs below move with it, before any fit.

Taken from the pattern and from precedent (not asked):

16. **The review against the two books is a follow-up issue**, as #39 is for multi-scale.
    `models` in the alignment check stays as it is; the check still runs before the logged runs.
17. **The likelihood, corrected in Phase 3 by measurement (owner, 2026-11-21, by question):** the likelihood of each site's catches
    given its total catch T (the multinomial removal model of decision 7, whose p is
    `multinomPois()`'s), one parameter, logit(p). Abundance is then N = T / (1 - (1 - p)^K).
    The gate's plan, N at each site as a free parameter beside p, gave p biased high (0.447 where
    the truth is 0.4 at the floor design; 0.498 at N 20): one N per site is the incidental-parameter
    problem. Searched with `stats::optimize()` over logit(p) in [-20, 20], its Hessian from
    `stats::optimHess()`: BFGS from zero ran off towards p = 0 on 10 of 1,000 floor surveys, so
    there are no two starts, and the logged run's starts table skips a model with none.
18. **Intervals (the whole-fish widening: owner, 2026-11-21, by question, amending decision 8):** p by `wald_logit()`. N: its standard error from the binomial spread of the catch
    and from p's (Huggins's form), and a Wald interval on log(N - T) carried back, never below T
    (decision 8), then widened to whole fish (lower down, upper up). The spread on the log scale is
    Chao's (1987, eq. 12), log(1 + se^2 / (N - T)^2) (owner, 2026-11-21, by question, after code-check
    round 1): the first-order se / (N - T) put the upper end at 4,260 where 30 sites caught 40, 4, 0,
    and at a median 4.6 billion at p 0.95; Chao's keeps coverage 0.965 / 1.000 / 0.972 on the standard
    designs and a median width of 1 fish at p 0.95. Without the widening the
    interval never holds "every fish was caught", and covered 0.33 at `four_pass`; with it, 1.00
    there, 0.958 at `floor` and 0.976 at `varied_n` (1,000 surveys each, Phase 3 prototype).
19. **The count bar:** for an `N` target, bias is the mean over surveys and sites of
    (estimate − truth), divided by the mean truth, held to 0.05. A target carries its `scale`
    (`probability` or `count`), and the harness reads the bar from it. Probability rows are
    computed exactly as before.
20. **`pk_history_build(x, taxon, visit = "replicate", count = TRUE)`** returns the sites x passes
    counts: rows are `site / visit`, columns are passes, each cell the sum of `count` over its
    units. 0 where the unit was surveyed and caught none, `NA` where unknown. `count = TRUE` with
    any other `visit` is refused, and so is a detected row with no `count`.
21. **Fixed passes.** No design stops passes on what earlier passes caught. `gof_skip.pk_removal`
    skips only where the catch did not fall (the mean pass of capture not below the middle pass), since
    the fit then has no finite abundance to simulate from.

## The designs, fixed here

Phase 1's full read found the floor in Hedger et al. 2013 (restating Riley & Fausch 1992: at least 30
fish caught), so by decision 15 the rule is: at least 30 sites; an expected catch a site of at least
30, averaged over sites; 3 or 4 passes; one p from 0.4 to 0.7 for every pass. `floor` moved from N 20
to N 40 with it, before any fit (`findings.md`).

| design | kind | survey |
|---|---|---|
| `floor` | standard | 30 sites, 3 passes, N 40 at each site, p 0.4: the rule's corner (expected catch 31.4 a site) |
| `four_pass` | standard | 30 sites, 4 passes, N 50, p 0.7 |
| `varied_n` | standard | 40 sites, 3 passes, N drawn Poisson(40) by site (the truth is the drawn N), p 0.55 |
| `two_pass_low_p` | hard | 30 sites, 2 passes, N 10, p 0.2: asserts the sample check flags catches that do not decline, counts sites with no catch, and the measured direction of bias |
| `falling_p` | hard | 30 sites, 3 passes, N 40, p 0.6, 0.45, 0.3 by pass: abundance biased low (Peterson et al. 2004), direction asserted |

Goodness-of-fit scenarios (`recovery_gof_removal()`, 200 surveys, 99 simulations each, as for the
other models): the model holds (30 x 3, N 40, p 0.5); p falls by pass (0.6, 0.45, 0.3); p differs
among sites (0.7 and 0.3, half each). A standard design that misses the bar goes to the owner
with its numbers; no limit moves.

## Phase 1: Setup and the rule

- [x] Write decisions 13–21 and the designs table into #12's body (`## Decisions`), so the body is the spec.
- [x] Spawn the Plan review in the background (`planning/active/review-12.md`), and fold in its findings as each is verified. (Returned 2026-11-21; its two blockers on the likelihood and N's interval matched Phase 3's measurement and went to the owner; the rest folded into Phases 3, 4, 6, 7 and 8.)
- [x] Machine change (decision 11): `pak::pak("FSA")` into the user library on the M1 Max (FSA 0.10.1, 2026-11-21). It replaces nothing; undo with `remove.packages("FSA")`. Add FSA to `Suggests`. (the M4 Max's install is in Phase 8, before the long runs there.)
- [x] Read Hedger 2013, Peterson 2004, Royle 2004 and Dorazio 2005 (the same PDFs the `statistics` store is built from, read from the Zotero copies). Write the floor with its source, or decision 15's fallback, into `findings.md` and #12's body, and commit before any fit runs.

## Phase 2: The simulator

- [x] `tests/testthat/test-pk_sim_removal.R`, red first: shape and storage; catches sum to at most N; p comes out at the value put in; p one value or one per pass; N one value or one per site; the `truth` attribute (`N`, `p`); same seed, same survey; bad input refused.
- [x] `R/pk_sim_removal.R`: `pk_sim_removal(n_site, n_pass, N, p)`, with a runnable example and references.

## Phase 3: The fit

- [x] `tests/testthat/test-pk_fit_removal.R`, red first: the likelihood by hand on a small survey; one site per row; the `estimates` shape (decision 13); N never below T; a site with no catch (decision 14); the level; `loglik`, `aic`, `n` (sites, passes, fish); `predict()` for p; the kept fit never worse than either start; bad input refused (negative counts, non-whole counts, fewer than 2 passes).
- [x] Oracles in the same file. On one site, `FSA::removal()`'s `Seber2` (2 passes) and `Seber3` (3 passes) equal ours exactly; `Zippin`, `CarleStrub` and `Moran` differ by definition, and the test says by how much and why (Zippin's N is a whole number from the full likelihood). `unmarked::multinomPois()` across sites: p equal; the mean N equal to its lambda. Each guarded by `skip_if_not_installed()` only.
- [x] `R/pk_fit_removal.R`: `removal_data()`, `removal_core()` (decisions 17–18), and `pk_fit_removal(y, level = 0.95, nsim = 199)` ending in `fit_checked()`. Backend peek. Roxygen in the order of multi-scale's, with a runnable example.

## Phase 4: The shared pieces, model-neutral

- [x] Tests, red first. `pk_diag_boundary()` reads only the rows of parameters with a design. `fit_checked()` blanks an `N` row when p is flagged. The recovery harness reads the bar by `scale` (decision 19). Occupancy and multi-scale fits give the same diagnostics and estimates as before (`helper-fits.R` fits compared).
- [x] From the review (`review-12.md`): N's Monte Carlo error from per-survey means (sites share p); the starts block of `data-raw/recovery_run.R` skips a model whose fits have no `convergence$start`; `tests/testthat/test-recovery-bundle.R` and `data-raw/recovery_tables.R` take a model with no states (`one_run(NULL)`) and removal's scenarios carry `stop = FALSE`; the mutation rows and `data-raw/bayesian_alignment_check.R` rows that cite a line this phase rewrites are re-pointed, run by id, and `research/bayesian_alignment.md` follows. "Identical" for the old CSV rows means the old columns.
- [x] Changes in `R/pk_diag_boundary.R`, `R/fit-object.R` (which rows a flagged parameter reaches), `R/recovery.R` (`recovery_meets_bar()`, `recovery_refused()`, the summary's relative bias) and `data-raw/recovery_run.R` (the bar printed for both scales). Each paragraph of roxygen that says "every row is a probability" is reworded.

## Phase 5: The checks

- [x] Tests, red first: each sample-check row on a survey built to fail it; the statistic by hand; the simulated survey from the fitted N and p; the refit; same seed, same p-value.
- [x] `diag_sample.pk_removal`: `sites_with_catch` (≥ 1); `catch_declines`, the mean pass of capture over every site against the middle pass, (K + 1) / 2: the exact condition for p's maximum to lie inside (0, 1), since the model is an exponential family in log q. Its note counts the sites whose last pass caught as many as the first and the sites that caught none (decision 14). One pass is refused by the fit, so no `passes` row. `gof_statistic` (chi-square of catch by pass, against the fitted expectation), `gof_simulate`, `gof_refit`, beside the fit function.

## Phase 6: The history counts

- [x] Tests in `tests/testthat/test-pk_history_build.R`, red first. A simulated removal survey written out as records is built back cell for cell. Counts summed within a cell; the three states of a cell; pass order by label. The matrix built is the one `pk_fit_removal()` takes, with the same estimates. Refusals (decision 20).
- [x] `count = FALSE` (the default; `TRUE` asks for counts) in `R/pk_history_build.R`, with its documentation and example. `research/records.md` says the pass is the `replicate` and the catch is the `count`.

## Phase 7: The designs, and recovery run live

- [x] `R/recovery-removal.R`: `recovery_rule_removal`, the five designs from their `facts`, `recovery_gof_removal()`, `recovery_gof_sim_removal()`; `recovery_sources$removal` in `R/recovery.R`.
- [x] `tests/testthat/test-recovery-removal.R`: the designs are the ones fixed here; every standard design meets the rule and every hard one breaks it; 1,000 seeded surveys a design, standard ones held to the bar (p absolute, N relative) with no error and at most 0.05 of fits flagged; each hard case asserts what its first run measures; the goodness-of-fit rejection rates. `test-recovery-bundle.R` holds three bundles.
- [x] Removal's rows in `data-raw/recovery_mutate.R` (rows naming `recovery-bundle` run after the logged run, which makes the bundle they need) (simulator, each likelihood term, the starts, the N interval's scale, the zero-catch rule, the boundary reach, the count bar, each sample-check row, the statistic, the designs, the history counts), run by id before the logged runs.
- [x] `/code-check` on the diff so far, and its fixes (done: three rounds, ended on an enumeration, `review-verdict.md`); `lintr` per file against `origin/main`; `devtools::check()`; `data-raw/bayesian_alignment_check.R`; `git merge origin/main` if it moved.

## Phase 8: The logged runs (on the M4 Max)

- [x] Commit and push. Then on the M4 Max, from a fresh clone under `/tmp` with a copy of the script under `caffeinate -i`, run `Rscript data-raw/recovery_run.R occupancy` and `multiscale`. Their rows in `research/recovery*.csv` must come back identical, or the difference is `split`'s and is read against #35.
- [x] `Rscript data-raw/multiscale_samples.R` on the M4 Max: its bundle digests multi-scale's sources and the bar, both changed in Phase 4 (review, Ordering 1).
- [x] Install FSA on the M4 Max (decision 11) before the mutation table runs there, so its oracle tests run rather than skip.
- [x] `Rscript data-raw/recovery_run.R removal` on the M4 Max: 2,000 surveys a design, refusing on a standard design that misses the bar; `inst/vignette-data/recovery_removal.rds`; logs under `data-raw/logs/recovery_run/` with the `i12` segment. Copy back and check the checksums at both ends.
- [x] `data-raw/recovery_tables.R` and `research/recovery.md`: the removal section (machine table, inside the range, outside it, catches that do not decline, goodness of fit, the starts, the oracles), each verdict with its margin in Monte Carlo standard errors. `research/dependencies.md`: removal's verdict is no longer provisional.

## Phase 9: Each guard shown red

- [x] The full mutation run on the M4 Max after the bundles are committed, logged. Every row must be noticed. Read the list of tests no row turned red, and give each a reason in `research/recovery.md`.

## Phase 10: The article

- [x] `vignettes/removal.Rmd`, started from `multiscale.Rmd` in the shape `CLAUDE.md` sets: answer first; figure 1 with p on 0–100% and N as a percent of the truth (decision 12); the worked survey as bars of catch by pass; the fit against the truth. Every number from the bundle or the fit under a `stopifnot()`. It says the classic estimators were checked against their restatements, not the originals (decision 6). Title in the "what you get from what you collected" form, with a one-line `description:`. Simulated data only.
- [x] `data-raw/vignette_bib.R` writes `vignettes/removal.bib`, each DOI resolved first. Install the branch into a scratch library, build the site, read the page at phone width, and send it for review before the pull request.

## Phase 11: To the pull request

- [x] `NEWS.md`; `CLAUDE.md` (three models built, the names that now exist); `README.md` if it lists models; `_pkgdown.yml` reference sections for the new exports.
- [x] Draft the follow-up issue (decision 16), show it, file it, and attach it to the `track:detection` umbrella. Filed as #52 (owner, by question), attached to #9.
- [x] `devtools::document()`, `pkgdown::check_pkgdown()`, `devtools::check()`, the alignment check, `/code-check branch`. An `R/` fix after the logged runs re-runs them and the mutation table.
- [x] `git merge origin/main` if it moved (it had not, 2026-11-22); `/planning-archive` (with Measurement and Evidence in its README); `/gh-pr-push`.

## Owed at the end (reported, done after merge)

None known at the gate.

## Validation

- [x] Tests pass
- [x] `/code-check` clean (Phase 7's, then once over the branch with `/code-check branch`)
- [x] PWF checkboxes match landed work
- [x] `/planning-archive` on completion

How each change is proved:

- **The likelihood:** by hand on a small survey; against `FSA::removal()` on single sites and `multinomPois()` across sites, to stated tolerances; each planted wrong term turns a test red.
- **The fit recovers:** 1,000 surveys a design live and 2,000 logged, with standard designs held to the bar (p within 0.02, N within 5% of the truth, coverage ≥ 0.90). The logged run refuses otherwise.
- **Occupancy and multi-scale did not move:** both logged runs re-run on the M4 Max, their CSV rows compared.
- **Every test is shown red:** the mutation run ends by listing the tests no row turned red.
- **The article:** built under pkgdown against the installed branch, every quoted number under a `stopifnot()`, the built page read at its published width.
- **The package:** `devtools::check()`, `pkgdown::check_pkgdown()`, and lintr per file against `origin/main`.

