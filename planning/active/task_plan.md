# Task: Occupancy that shows it recovers the truth, and the pattern every model follows (#3)

`wi_models.R`, `goby_occupancy.R` and `pike_occupancy.R` fit models with standard packages, but
nothing shows those fits recover the truth on the designs we run, or flags the fits that should
not be read.

Branch `3-models-that-show-they-recover-the-truth`, off `origin/main` at `ffdc876`. The issue is
retitled as above in Phase 0, when its other four models move to their own issues.

## Context

peek has no functions. peeking's `wi_models.R`, `goby_occupancy.R` and `pike_occupancy.R` fit
models with standard packages, but nothing shows those fits recover the truth on the designs we
run, or flags the fits that should not be read. peek#3 as filed covers five models. At the gate
the owner asked whether that is one piece of work: it is not, so **this issue becomes
single-season occupancy plus the pattern every model follows** (the fit object, the diagnostics,
the recovery harness, the proof each guard can fail, the first article and the site), and the
other four models become four issues that each repeat the pattern. The owner reads the pattern
on one model before four more are built on it. The issue has no comments and is not a backlog
move.

What exploration found (peeking read at `origin/main` `9f3efd3`, all seven model scripts in full):

- **`goccu()` cannot fit the eDNA design we run.** `goby_occupancy.R` has 23 samples a site;
  `goccu()` enumerates 2^T patterns and held 6.2 GB after five minutes with no result. peeking
  already fits with its own product-form likelihood (`gocc_fit()`), which matches `goccu()` to
  1e-10 at T = 8 (`goccu_check.R`). So the provisional "wrap `goccu()`" is replaced by a
  measurement that already exists (carried into the multi-scale issue).
- peeking's fits all use the same pieces peek needs once: a Wald interval on the logit scale
  (`ci()`, written three times), a finite-standard-error stop (`fit_row()`), a convergence stop.
- **The statistics store holds none of this literature.** knowledge#216 (open, public) is the
  issue that adds it; the store has four general texts today.
- Installed here: unmarked 1.5.2, iNEXT 3.0.2, activity 1.3.4, chk 0.11.0. Not installed: FSA
  and overlap, which the removal and overlap issues need as oracles (their gates, not this one).
- No stale first-party package is used by this work.
- The shared pkgdown workflow already removes `CLAUDE.md` before the build, refuses undeclared
  root pages and deploys with `clean: true`. pkgdown marks a site no-index with
  `template: params: noindex: true`.
- `pkgdown::check_pkgdown()` fails on a documented topic no section selects, so the fit object's
  methods need their own `reference:` section.
- `research/dependencies.md`'s tables are written by `data-raw/dependencies_tables.py`, so a
  verdict changes at its source, not in the table.

## Decided at the gate (owner, 2026-11-15)

1. **Tables made from a fit live on the fit.** Every fit carries a tidy `estimates` table and a
   tidy `diagnostics` table, and `predict()` returns a tidy table. No eighth stem. This closes
   `research/boundary.md` question 5.
2. **Fits take plain arrays, and simulations return them.** Sites x visits matrix (occupancy),
   sites x samples x replicates array (multi-scale), sites x passes counts (removal), detection
   times in radians (overlap), species x units incidence (richness). peek#2's
   `pk_history_build()` later returns these. No column name of peek#2's table is fixed here.
3. **Covariates on occupancy and multi-scale only.** Formulas for psi, theta and p with site,
   sample and replicate covariates. Removal, overlap and richness are constant-only. Reading
   covariates from our tools stays peek#4's.
4. **The bar.** On designs inside the range we run, with about 300 seeded replicates run live in
   the tests: the mean estimate is within 0.02 of truth on the probability scale (5% relative
   for counts), and the 95% interval covers truth in at least 90% of fits. A covariate slope is
   held to the same bar through the probability it predicts one SD either side of the mean. Hard
   cases assert the measured direction of bias and that a diagnostic flags the fit where one
   can. A 2,000-replicate run is logged as evidence.
5. **The pkgdown site deploys while the repo stays private, with one article per model.** The
   articles teach and let the owner check the models, and that outweighs a page at a URL nobody
   is given. This reverses "builds in CI and never deploys". The site is marked no-index until
   peek#8's flip. Its URL follows our usual pattern, so it is unlisted, not secret. It publishes
   the README, reference, NEWS and articles. Articles use simulated data only and follow the
   public-text rules.
6. **knowledge#216 is edited first, so the statistics store can inform this work.** Building
   the store is #216's own run, in another session.
7. **One PR per model.** peek#3 keeps occupancy and the pattern; multi-scale, removal, overlap
   and richness are four new issues under the umbrella (peek#9), each ending in merge,
   `/compact-prep` and `/clear`. They wait on this issue's merge and are then independent.

Mine, not asked (mechanism or convention):

- **A threshold is never loosened to pass.** A model that misses the bar on a standard design is
  reported with its numbers, and the choice (replace it, narrow the stated range, or report it as
  a bound) comes to the owner as one phone-answerable question while later phases run.
- Single-season occupancy stays `unmarked::occu()`, wrapped, as #7's survey has it; its recovery
  test confirms or replaces it. unmarked goes in `Suggests`, and the fit says to install it when
  it is missing. `chk` goes in `Imports` for argument checks (#7).
- The recovery tests run live and are `skip_on_cran()`; they run in CI, where `NOT_CRAN` is set.
- Each model's designs, tests and article are its own files, so the four later issues do not
  edit one another's.
- Nothing from peeking's comments that names the camera-trap course is carried into peek, and no
  upstream item is named in a commit message.

Declined here, with the reason:

- **Building the statistics store** is knowledge#216's. Here its body is edited (Phase 0), and
  methods are cited to the primary literature in each function's `@references`, each DOI
  resolved before it is written. The article is written from the store if #216 has landed by
  Phase 5; if not, checking it against the store is owed in peek#8 and knowledge#216.
- **spOccupancy, Hmsc, lme4 and the Bayesian checks** (`mcmc_check()`, `occ_ppc()`): the issue
  takes spOccupancy only "if a spatial or multi-species model is needed", and none is listed.
- **Activity level** (`fitact()`'s share of the day active): the issue lists activity overlap.

## Phase 0: Split the issue, and ready the store

- [x] Edit peek#3: the title above; the body narrowed to occupancy and the pattern, with the
      gate decisions and this plan's phases, and the four new issues named.
- [x] File the four issues drafted at the end of this plan, and attach each to peek#9 with
      `umbrella.sh attach` (label `track:detection`, a row in the umbrella's table). Filed as
      #11 (multi-scale), #12 (removal), #13 (overlap), #14 (richness).
- [x] Edit peek#9's table (peek#3's row narrowed) and peek#8's bar (it names all five issues).
- [x] Edit knowledge#216's body so the store holds what the five models rest on: add the sources
      for occupancy goodness of fit, multi-scale occupancy, closure, survey design at low p,
      unequal catchability in removal, the multinomial removal model, and incidence-based
      richness and coverage, each resolved by DOI first. knowledge is public, so the edit names
      no private repo.

## Phase 1: Simulate and fit

- [ ] Tests first, red: `test-pk_sim_occupancy.R`, `test-pk_fit_occupancy.R`,
      `test-fit-object.R`.
- [ ] `pk_sim_occupancy()`: a sites x visits 0/1 matrix from known psi and p, base R only, with
      the truth attached. Arguments for the hard cases: p by visit, site-level psi and p from a
      covariate, visits with no effort (`NA`), and closure broken (a site's state changes
      between visits).
- [ ] The fit object (`R/fit-object.R`, internal constructor, class `pk_fit`): `model`,
      `backend` and its version, `estimates` (parameter, estimate, se, lower, upper, on the
      probability scale, with the link-scale coefficients and `vcov` kept), `diagnostics`
      (check, value, limit, pass, note), `n`. Methods `print()` and `predict()`; the Wald
      interval written once. A `reference:` section for the methods in `_pkgdown.yml`.
- [ ] `pk_fit_occupancy(y, psi = ~1, p = ~1, site = NULL, visit = NULL)`: wraps
      `unmarked::occu()`; `site` is one row per site, `visit` a named list of sites x visits
      matrices.
- [ ] `devtools::document()`, lintr, `check_pkgdown()`, `devtools::test()`; commit.

## Phase 2: Diagnostics returned with every fit

- [ ] Tests first, red: one file per diagnostic.
- [ ] `pk_diag_convergence()`: optimiser code, Hessian positive definite, every standard error
      finite.
- [ ] `pk_diag_boundary()`: an estimate within the stated distance of 0 or 1.
- [ ] `pk_diag_sample()`: data that cannot inform the estimate (no site with a detection, or
      every visit at every site a detection).
- [ ] `pk_diag_gof()`: a parametric bootstrap of a chi-square on detection-history frequencies,
      simulated through the model's own `pk_sim_*()` so the later models reuse it.
- [ ] Each returns rows of the diagnostics table, and `pk_fit_occupancy()` calls all four. A
      check that was not run is a row that says so, never a missing row.
- [ ] document, lint, pkgdown, test; commit.

## Phase 3: The recovery harness, and the tests that hold the bar

- [ ] The harness (`R/recovery.R`, internal): `recovery_run(model, design, reps, seed)` returning
      bias, interval coverage and the share of fits each diagnostic flagged; the designs for a
      model in `R/recovery-<model>.R`, each marked standard or hard. Tests and `data-raw/` both
      read them, so a design exists once.
- [ ] `test-recovery-occupancy.R`. Standard designs taken from what peeking runs (camera weeks,
      3 PCRs as visits, 4 to 6 drops a site): the bar. One covariate design: the bar on
      predicted psi.
- [ ] Hard cases: p 0.1 with 2 or 3 visits (boundary flagged; bias among the rest stated), 20
      sites, closure broken (psi biased high; no diagnostic catches it, and the test says so), p
      falling by pass as in electrofishing (constant-p biased; `p ~ visit` meets the bar, which
      is peeking#6's question).
- [ ] GOF checked by simulation at small size: it rejects rarely under the model it was fitted
      with and mostly under strong unmodelled heterogeneity in p.
- [ ] Time the recovery tests with `date -u`; commit.

## Phase 4: Show each guard red, and log the evidence

- [ ] `data-raw/recovery_mutate.R`: in a `git worktree`, restore one defect at a time (psi and
      p swapped in the simulation, an 80% interval labelled 95%, estimates left on the logit
      scale, each diagnostic made to always pass, the bar's comparison reversed) and report any
      the tests do not notice. Every mutation is noticed, or the test is fixed until it is.
- [ ] `data-raw/recovery_run.R`: 2,000 replicates of every design, run from a copy under
      `caffeinate`, writing `research/recovery.csv` and
      `data-raw/logs/recovery_run/<yyyymmdd>_recovery_run_occupancy.txt`, with a README in that
      directory. It also writes the bundle the article reads
      (`inst/vignette-data/recovery_occupancy.rds`), carrying the commit and date it was built at.
- [ ] `research/recovery.md`: the designs, bias and coverage, where occupancy fails and what
      flags it; its header names the script, the log prefix and this issue. Row in
      `research/README.md`.
- [ ] Commit the logs and the research file.

## Phase 5: The occupancy article, and the site

- [ ] Read soul's `conventions/writing.md`, `readme.md` and `pkgdown-publishing.md` in full.
- [ ] `vignettes/occupancy.Rmd` (`bookdown::html_vignette2`), in the order every model's article
      will follow: what the survey is and what the model estimates; one simulated survey fitted
      live, with its estimates and diagnostics; the recovery results for the designs we run;
      where it breaks and what flags it, last. Every number the prose quotes is held by a
      `stopifnot()` in the chunk that computes it. No footnotes, no `\@ref()`.
- [ ] `knitr`, `rmarkdown`, `bookdown` and `ggplot2` in `Suggests`; `VignetteBuilder: knitr`.
- [ ] `_pkgdown.yml`: `template: params: noindex: true` and an `articles:` index. Build the site
      locally from the installed branch; confirm the no-index tag is in the built pages and that
      no root page beyond the allowed ones is built; delete any `pkgdown/favicon/` churn before
      `git add`.
- [ ] `.github/workflows/pkgdown.yaml`: `deploy: true`, with the comment rewritten to the
      owner's decision and its date.
- [ ] Hand the owner the rendered article as a private page that opens on a phone, before the
      merge.

## Phase 6: Say what is now true

- [ ] `CLAUDE.md` above the marker: "No functions yet" replaced; the "never deploys" bullet
      becomes "deploys while private, no-index, until peek#8's flip" with the decision, its date
      and what an article may carry; the names table's last column shows the real names; two
      questions open in place of three; the fit object, the harness and the article's order
      named as the pattern the four model issues follow.
- [ ] `research/dependencies.md`: occupancy's verdict moves from provisional to confirmed or
      replaced, and multi-scale's to "our own, `goccu()` as oracle", changed in
      `data-raw/dependencies_candidates.csv` and rewritten by
      `python3 data-raw/dependencies_tables.py`; prose read against the tables.
- [ ] `research/boundary.md`: question 5 settled; the function map's fit rows point at what was
      built and at the four issues.
- [ ] `README.md`: the opening no longer says there are no functions; one short example
      (simulate, fit, read estimates and diagnostics) with its real output. Tagline unchanged.
- [ ] `NEWS.md`: one entry.
- [ ] peek#8's body: flip step 3 becomes "remove `noindex`"; and, if knowledge#216 has not
      landed, the check of `@references` and the articles against the statistics store, with
      the same owed check in knowledge#216's body in words its visibility allows.
- [ ] peek#2's body: `pk_history_build()` returns the arrays these fits take (gate decision 2).
- [ ] peek#3's body re-read against what was built, so it reads correctly when it closes.

## Owed at the end (reported, done after merge)

- [ ] After the merge's deploy: turn Pages on for the `gh-pages` branch, then fetch the site and
      the article and confirm the bytes are the build's and carry the no-index tag.
- [ ] Check every `@references` entry and the article against the statistics store once
      knowledge#216 lands, if it has not by Phase 5 (carried in peek#8 and knowledge#216).
- [ ] The four model issues, in order: multi-scale, removal, overlap, richness.

## Validation

- [ ] Tests pass
- [ ] `/code-check` clean (once over the branch with `/code-check branch`)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

How each change is proved:

- **The fit recovers the truth:** `test-recovery-occupancy.R` runs live and holds the gate's
  bar; `NOT_CRAN=true Rscript -e 'devtools::test()'`, reading the skip count as well as the
  failures.
- **A guard can fail:** Phase 4's mutation table, every row noticed.
- **The article says what the data say:** each quoted number has its `stopifnot()`, the bundle
  prints its commit and date, and the built page is read at phone width before it is handed over.
- **The site publishes only what was meant:** the built `docs/` root is listed against the
  allowed pages, and the no-index tag is grepped from the built HTML.
- **Names:** `tests/testthat/test-names.R` passes with the six exports.
- **Package:** `lintr::lint_package()` clean, `pkgdown::check_pkgdown()` clean,
  `devtools::check()` with no error or warning, and the R-CMD-check run on the PR green inside
  the shared workflow's timeout (measured from the run, not assumed).
- **The Plan review** runs in the background from the baseline commit; its findings are folded
  in as they land, and reported.

## Issue drafts (filed in Phase 0, in this order)

Each body ends with the same `## Decisions` section: gate decisions 1 to 5 above, word for word,
dated and attributed, plus "follows the pattern peek#3 set: the fit object, the diagnostics
table, `recovery_run()`, a row per guard in `data-raw/recovery_mutate.R`, a section in
`research/recovery.md`, and an article in the order of `vignettes/occupancy.Rmd`". Each waits on
peek#3's merge and relates to peek#3, peek#8 and peek#9.

### Multi-scale occupancy for eDNA that shows it recovers the truth

**If we do it:** site occupancy, DNA in a sample and detection in a PCR are estimated by a fit
shown to recover known values at the sample counts we run, and the eDNA reports can move onto
peek. **If we never do:** those reports keep a likelihood that lives in one script, checked
once.

**Problem.** `unmarked::goccu()` cannot fit our design: it enumerates every on-off pattern across
samples, and at 23 samples a site it held 6.2 GB with no result. peeking's `gocc_fit()` is a
product form of the same likelihood, equal to `goccu()` to 1e-10 at 8 samples, with no test of
whether it recovers the truth.

**Plan.**
- [ ] `pk_sim_multiscale()`: a sites x samples x replicates array from known psi, theta and p,
      with unequal samples per site and missing replicates.
- [ ] `pk_fit_multiscale(y, psi, theta, p, site, sample, replicate)`: the product-form
      likelihood, optimised with `stats::optim()`. A replicate covariate covers the two-method
      model (`p ~ method`).
- [ ] Oracle test against `goccu()` at 8 samples: constant, site, sample and replicate
      covariates, missing replicates and whole missing samples; tolerance stated in the test.
- [ ] GOF: samples with 1, 2, ... k positive replicates against expectation.
- [ ] Recovery. Standard: 39 sites with 1 to 23 samples and 6 replicates, and a balanced
      40 x 5 x 3; one covariate design on theta. Hard: one sample a site (psi and theta cannot
      be told apart: flagged), theta near 1, 3 replicates with low p.
- [ ] Fit time at 23 samples logged beside `goccu()`'s at 8, 12 and 16.
- [ ] Mutation rows, the logged 2,000-replicate run, the research section, the article.

### Removal estimates for electrofishing passes that show they recover the truth

**If we do it:** abundance and capture probability from multi-pass electrofishing come from an
estimator shown to recover known values at 2 to 4 passes, and flagged when catches do not
decline. **If we never do:** pass data keeps going to occupancy models whose independence
assumption it breaks (peeking#6).

**Problem.** peeking has no removal code. `FSA::removal()` installs 63 packages for one function,
and nothing shows any removal estimator recovers the truth at the pass counts and capture
probabilities we see.

**Plan.**
- [ ] Machine change, for this issue's gate: install FSA from CRAN as a test oracle
      (`pak::pak("FSA")`, undo `remove.packages("FSA")`).
- [ ] `pk_sim_removal()`: sites x passes catches from known abundance and capture probability,
      with p falling across passes for the hard case.
- [ ] `pk_fit_removal(y)`: our own multinomial likelihood for constant p; one site is one row.
- [ ] Oracle tests against `FSA::removal()` on single catch vectors and
      `unmarked::multinomPois()` across sites; where the estimators differ by definition, the
      test says by how much and why.
- [ ] Diagnostics: convergence, boundary, a chi-square of catch by pass, and a sample check that
      flags catches that do not decline.
- [ ] Recovery. Standard: 3 and 4 passes, p 0.4 to 0.7. Hard: 2 passes, p 0.2, small abundance,
      p falling by pass (abundance biased low; direction asserted).
- [ ] Mutation rows, the logged run, the research section, the article.

### Activity overlap that shows it recovers the truth

**If we do it:** how much two species' daily activity overlaps comes from an estimator shown to
recover a known overlap, with an interval that covers it, at the detection counts our cameras
give. **If we never do:** overlap stays on two packages, one unmaintained and one last published
in January 2024.

**Problem.** peeking uses `overlap::overlapEst()` and `activity::fitact()`. The estimator is a
kernel density on a circle and an integral, small enough to hold and test ourselves.

**Plan.**
- [ ] Machine change, for this issue's gate: install overlap from CRAN as a test oracle
      (`pak::pak("overlap")`, undo `remove.packages("overlap")`).
- [ ] `pk_sim_overlap()`: detection times for two species from known circular densities, with
      the true overlap computed by numerical integration.
- [ ] `pk_fit_overlap(x, y)`: von Mises kernel densities and the overlap coefficient, with a
      bootstrap interval; the estimator for small and for large samples chosen by the rule in
      the cited paper.
- [ ] Oracle tests: the density against `activity::fitact()`, the coefficient against
      `overlap::overlapEst()`; tolerances stated.
- [ ] Diagnostics: a sample check on detections per species.
- [ ] Recovery. Standard: 100 and 200 detections each, moderate overlap. Hard: 25 detections,
      sharp two-peaked activity, identical distributions (true overlap 1: biased low, asserted).
- [ ] Mutation rows, the logged run, the research section, the article.

### Richness and coverage that show they recover the truth

**If we do it:** the number of species at a set of sites, and how complete the sample is, come
from a wrapped estimator tested on communities of known size, and flagged where it is only a
lower bound. **If we never do:** richness rests on a package with 2 test files.

**Problem.** peeking calls `iNEXT::iNEXT()` on incidence frequencies. Nothing shows what it
returns on a community like ours when many species are rare.

**Plan.**
- [ ] `pk_sim_richness()`: a species x units incidence matrix from a known number of species and
      known per-species detection, with true sample coverage.
- [ ] `pk_fit_richness(y)`: wraps iNEXT's incidence estimators; observed and estimated richness
      and sample coverage, with intervals.
- [ ] Diagnostics: a sample check on coverage and on the species seen once and twice.
- [ ] Recovery. Standard: 30 species over 60 and 150 units, detection spread as in our camera
      sets. Hard: many rare species (a lower bound: bias at or below zero, low coverage
      flagged), 15 units.
- [ ] If iNEXT misses the bar on a standard design: the numbers and the choice (our own
      estimator, a narrower stated range, or reported as a bound) go to the owner.
- [ ] Mutation rows, the logged run, the research section, the article.
