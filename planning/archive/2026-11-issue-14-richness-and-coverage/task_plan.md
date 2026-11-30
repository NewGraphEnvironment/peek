# Task: Richness and coverage that show they recover the truth (#14)

The first-user repo calls `iNEXT::iNEXT()` on incidence frequencies (`wi_models.R`). Nothing shows what it returns on a community like ours when many species are rare.

## Context

The first-user repo counts species with `iNEXT::iNEXT()` on incidence frequencies (`wi_models.R`), and
nothing shows what that returns on a community like ours, where many species are rare. This
issue adds peek's fifth estimate and the second with no likelihood: the number of species in
the community a set of units samples, and how complete the sample is, from a wrapped iNEXT
estimator tested on communities of known size. `research/dependencies.md` holds iNEXT's verdict
as provisional until this test.

The issue body carries decisions 1 to 5 and a plan; the phases below are that plan, checked
against `origin/main` `eac8ed0` (2026-11-23 UTC). The issue has no comments. It waited on #3,
which is merged. Branch `14-richness-and-coverage-that-show-they-rec`, in the worktree
`peek-23` on the M1 Max; the long runs are made on the M4 Max, which the bundles name.

What was read and measured before this plan (nothing simulated for recovery):

- **`iNEXT::ChaoRichness()` is closed-form**: 45 µs a call, a log-normal interval that starts
  above the observed count. It rounds what it returns to 3 decimals.
- **`iNEXT::iNEXT()` bootstraps**, and its richness interval is symmetric: on one test survey
  with 26 species observed it ran 18.4 to 38.0. The first-user repo calls this one.
- **Sample coverage's estimate is closed-form** (`DataInfo()`, 85 µs). Its interval exists
  only in `iNEXT::iNEXT()`'s output: 0.12 s a fit at 50 resamples, 0.27 s at 200.
  `estimateD()` returns no coverage interval.
- **iNEXT 3.0.2 is installed on both Macs** (R 4.5.2 on both). No machine change.
- **The two camera sets** (the first-user repo's saved model outputs, read on the M4 Max): 30 species
  observed over 565 units and 62 over roughly 1,250, with 6 and about 13 species seen in one
  unit only; a species is detected in about 8% of units on average. Their units are
  site-years: the same places in several years.
- **Overlap (#13) is the precedent** for a fit with no likelihood: `convergence$none`, no
  boundary row, no `predict()`, `gof_skip`, its name in `recovery_no_gof`. All of that exists.
- `R/recovery.R` is in every model's `recovery_sources`, and this issue edits it, so **the
  occupancy, multi-scale, removal and overlap bundles, the samples bundle and overlap's
  smoothing and interval bundles are rebuilt**, and their rows must come back identical in
  every column they had.

## Decided at the gate

Decisions 1 to 5 are in the issue body and are not re-asked. By the owner on 2026-11-23 (UTC),
by question:

6. **The truth is the community the units sample, and both counts are recorded.** The bar
   holds richness against every species with any chance of detection in a unit, which is what
   the estimator estimates. The simulator draws presence at each site and then detection on
   each visit, so it also records the species present at the sampled sites, and the article
   shows the estimate against both. One hard case has repeat visits to the same sites, as our
   site-year units are. (The owner asked whether species at the sampled units was the better
   truth; told it would judge the estimator on a count it is not built for, with the same
   data.)
7. **Richness is held to a bound's bar**, written before any result: on a standard design the
   95% interval covers the truth in at least 90% of fits, as decision 4, and the mean estimate
   is not above the truth. Decision 4's 5% two-sided limit is not applied to richness. Sample
   coverage, a share, keeps decision 4's bar in full: mean within 0.02, covered in at least
   90%. A miss goes to the owner with its numbers; no limit moves.
8. **Records to the species x units matrix is split out** of decision 2, as #55 was from #13:
   its own issue under #9. This pull request is the estimator on a matrix of 0 and 1. The
   draft is at the end of this plan and is filed on approval.

Decided in this plan (mechanism; each is named in the report):

9. **What is wrapped.** Richness and its interval from `iNEXT::ChaoRichness()`; the coverage
   estimate and the counts of species seen once and twice from `iNEXT::DataInfo()`; coverage's
   standard error and interval from `iNEXT::iNEXT()` at the units surveyed. peek computes none
   of them itself. Phase 1 reads each function's source and the papers and says which
   published estimator and interval each is, before a test names one.
10. **`pk_fit_richness(y, level = 0.95, nboot = 50)`.** `y` is a species x units matrix of 0
    and 1 with no `NA` (an unknown cell is the split issue's question, and is refused here
    with a message). A row with no detection is a species not observed, and is left out.
    `nboot` is iNEXT's own default; `nboot = 0` gives coverage with no interval.
11. **What the fit carries.** `fit$estimates` has two rows: `richness`, a count with iNEXT's
    standard error and interval, and `coverage`, a share. The species observed, the units and
    the incidences are data, so they are in `fit$n`; the incidence frequencies and the counts
    seen once and twice are in `fit$fitted`. `loglik` and `aic` are `NA`, `coefficients` has no
    rows, there is no design, so no boundary row and no `predict()`.
12. **"Not above the truth", exactly:** the mean estimate less the truth is at or below 2
    Monte Carlo standard errors. A third `scale`, `"bound"`, in `recovery_meets_bar()` holds a
    row to that and to the coverage; `"probability"` and `"count"` are unchanged.
13. **`pk_sim_richness(n_species, n_site, n_visit = 1, psi = 1, p)`**: `psi` is the share of
    sites each species is present at and `p` its detection probability on one visit, each one
    number or one per species. It returns the species x units matrix (units are every visit of
    every site, a row of zeros for a species never detected) with the truth as an attribute:
    `richness` (the species with `psi * p` above 0), `richness_sites` (those present at one or
    more sampled sites), `coverage` (the detected species' share of all expected incidences,
    for this draw), `psi` and `p`.
14. **Checks.** `diag_sample.pk_richness` has a row for estimated sample coverage against a
    floor and rows for the species seen once and twice. Phase 1 reads for a published floor on
    coverage and a published condition on those two counts; where one is found it is used and
    the designs move with it before any fit. Where none is, the floor is ours and written now:
    coverage of at least 0.9, and at least one species seen twice. Convergence and
    goodness-of-fit rows are not run and say why, as overlap's.
15. **iNEXT goes in `Suggests`**, as unmarked is: the fit asks for it and says how to install
    it. It brings reshape2 and Rcpp to CI beside ggplot2, which is already there. No second
    oracle package is added: the tests hold iNEXT's number to the paper's formula worked in
    the test, and vegan stays out.
16. **Standard designs fit with 50 resamples; hard designs with 0**, unless a hard case
    asserts coverage's interval. The live recovery file then adds about 5 minutes on the M1
    Max (2 designs x 1,000 fits x 0.13 s, the rest in seconds), about 10 on a GitHub runner,
    where `R-CMD-check` takes 35 to 58 minutes of a 90-minute limit. Phase 5 times it and
    reads that limit again.
17. **The review against the two books is a follow-up issue**, as #39, #52 and #56 are; the
    alignment check's `models` stays as it is and the check still runs before the long runs.
18. **The camera set's name stays out of the repo.** The designs' numbers are a published
    camera-trap survey's, read on the M4 Max from the first-user repo's saved tables; the facts, the
    research section and the article give the numbers and say what kind of survey, no more.

By the owner on 2026-11-23, by question, after Phase 1's prototype and the plan review
(`findings.md`, `review-14.md`):

19. **Richness's interval runs from the species observed to iNEXT's upper end, and decision 4's
    bar is back in place of decision 7's.** iNEXT's interval starts above the observed count,
    so once a survey has found every species it cannot hold the truth: it held it in 85 to 92%
    of surveys up to 250 units and 61% at 1,000. And the estimate is no lower bound from about
    150 units, where it runs 2 to 4% high. So richness is a count held to a mean within 5% of
    the truth and an interval that holds it in at least 90% of fits, on a standard range
    **chosen by a rule shown to the owner before a logged run**, as overlap's floor was. Sixty
    units, many rare species and repeat visits are reported hard cases. Decisions 7 and 12 are
    overtaken.
20. **Sample coverage is an estimate with no interval**, held to a mean within 0.02 of the
    survey's own coverage. iNEXT's bootstrap interval held that in 74 to 78% of surveys. The
    bootstrap and `nboot` go, so decisions 10 and 16 lose them: `pk_fit_richness(y, level)`,
    and a fit takes under a millisecond.

Decided here, as mechanism, from the two answers and the review:

21. **The coverage estimate comes from `iNEXT::estimateD()`** at the units surveyed with no
    resamples: unrounded, where `DataInfo()` rounds to 4 decimals (0.45 ms a call).
22. **A fourth `scale`, `"point"`, in `recovery_meets_bar()`**: an estimate reported with no
    interval, held to the bias alone. Richness is a `"count"`, as removal's abundance is, so
    no `"bound"` scale is written.
23. **The second truth has no harness row** (review, Gap): the species expected at the
    sampled sites are computed from a design's facts in closed form, and the article reads
    them there.
24. **iNEXT's version goes in the bundle's `built`**, the bundle test skips without iNEXT,
    `recovery_run-merge.R` gains richness, and the four mutation rows that quote the edited
    lines of `R/recovery.R` run by id with the new ones (review, Gap).

## The rule and the designs, as first written (overtaken by decisions 19 and 20)

**Standard is a rule on a design's facts:** one visit to each site, so every unit is its own
site; at least 60 units; and an expected sample coverage, computed from the facts, at or above
the sample check's floor (decision 14). `recovery_rule_richness` holds it and
`recovery_in_rule_richness()` reads a design's facts against it.

**The detection spread, by a rule written now:** Phase 1 reads, for the camera set with 30
species observed, each species' share of units with a detection. Those 30 shares, sorted and
rounded to 3 decimals, are the spread, used as they are and never tuned. A share is split
evenly between presence and detection: `psi` and `p` are each its square root.

| design | kind | survey |
|---|---|---|
| `sixty` | standard | 30 species, the camera spread, 60 sites, one visit |
| `one_fifty` | standard | the same over 150 sites |
| `few_units` | hard | the same over 15 sites: below the rule's units |
| `many_rare` | standard (by the rule; see below) | 60 sites; 10 species at the spread's ten largest shares and 20 at its smallest |
| `repeat_visits` | hard | the spread at 15 sites visited 10 times each: 150 units that are not independent |
| `even` | hard | 30 species each detected in 3% of units, 60 sites: equal detection, where the bound should be tight |

**Written 2026-11-23, before any fit** (`findings.md`, "The camera spread, and the designs'
facts"). The 30 shares run from 0.504 to 0.002 and sum to 2.343. Expected sample coverage,
from the facts: `sixty` 0.9671, `one_fifty` 0.9839, `few_units` 0.9056, `many_rare` 0.9827,
`repeat_visits` 0.9758, `even` 0.8392. No floor on coverage or on the species seen once and
twice is published in the five papers read, so decision 14's own stand: 0.9, and one species
seen twice. **`many_rare` meets every part of the rule** (60 units, one visit, coverage
0.98), so it is standard and held to the bar: the rule decides, not the table's first label.
`few_units` breaks the units, `repeat_visits` the one visit, `even` the coverage.

Phase 1 writes each design's numbers and expected coverage into `task_plan.md` once the spread
is read, and before any fit. If `sixty` or `one_fifty` falls outside the rule on those
numbers, that goes to the owner before anything is run. Each hard case asserts what its first
run measures, well inside its margin.

## Phase 1: Read and prototype, before any test

- [x] Write the gate's decisions and these phases into #14's body (`## Decisions`, `## Plan`).
- [x] File the split issue from the draft below and attach it to the detection track: #59.
- [x] Read the primary papers in full, each DOI resolved first: Chao (1987), Chao and Jost
      (2012), Chao et al. (2014), Colwell et al. (2012), Chao et al. (2009) on sufficient
      sampling, Hsieh, Ma and Chao (2016). Into `findings.md`: the estimator and its variance,
      the form used with no species seen twice, the interval, the coverage estimator, what
      each paper claims a lower bound of and under which assumptions, and any floor on
      coverage or on the species seen once and twice. (Five read; Chao et al. 2009 is not in
      the library and its publisher refused the read: nothing is taken from it.)
- [x] Read iNEXT 3.0.2's source for `ChaoRichness()`, `DataInfo()` and the bootstrap behind
      `iNEXT()`'s coverage interval; say which paper's formula each is and where it differs.
- [x] On the M4 Max, read the camera spread by the rule above; write the 30 numbers and each
      design's facts and expected coverage into `task_plan.md` and `findings.md`.
- [x] Prototype recovery in a scratch script, plain R and iNEXT: 1,000 seeded surveys of each
      design, with bias, Monte Carlo error, interval coverage and time a fit, for richness and
      for sample coverage. If a standard design misses decision 7's bar or coverage's, the
      numbers go to the owner by question, with the issue's choices (our own estimator, a
      range narrowed by a rule written before a run, reported as measured); commit, and carry
      on with the phases that do not depend on the answer.

## Phase 2: Tests, the simulator and the fit

- [x] `tests/testthat/test-pk_sim_richness.R`, red first: the matrix's shape and values; the
      truth's five parts; `psi = 1` and one visit give independent units; a species absent
      from every sampled site is in `richness` and not in `richness_sites`; a seed gives the
      same survey; each bad argument is refused by name.
- [x] `R/pk_sim_richness.R`, with a runnable example.
- [x] `tests/testthat/test-pk_fit_richness.R`, red first: richness equals the paper's formula
      worked in the test, in each of its forms (species seen twice, none seen twice, none seen
      once); it equals `iNEXT::ChaoRichness()` and coverage `iNEXT::DataInfo()`; the interval
      at another `level`; `nboot = 0`; a seed gives the same coverage interval; rows of zeros
      change nothing; `NA`, values other than 0 and 1, one unit and no detection are each
      refused; the message when iNEXT is not installed; the diagnostics rows and their notes.
- [x] `R/pk_fit_richness.R` with `diag_sample.pk_richness` and `gof_skip.pk_richness`;
      `?pk_diag_sample` and `?pk_fit` say what a richness fit has; iNEXT in `Suggests`;
      `devtools::document()`. (As first planned, with iNEXT's intervals: `98996f9`.)
- [x] The fit after the prototype (decisions 19 to 21), tests red first: richness's interval
      from the species observed to iNEXT's upper end; coverage from `estimateD()` with no
      interval; `nboot` gone.

## The range rule, approved before its run (owner, 2026-11-23, by question)

`data-raw/richness_range.R`, logged under `data-raw/logs/richness_range/`, written to
`research/recovery_range.csv` and bundled as `inst/vignette-data/range_richness.rds`. Nothing
below changes once the run is read.

- **The spread that chooses** is the camera spread: the 30 shares (`findings.md`). **Run and
  reported, choosing nothing:** the second camera survey's 62 shares (0.718 down to 0.001, 20
  of them 0.001), `many_rare` (the camera spread's ten largest shares and 20 at its smallest)
  and equal detection (30 species at 0.03). The owner was offered both camera spreads
  choosing, told the second was expected to run low and might leave no floor, and kept one.
- **Sizes:** 60, 100, 150, 250, 400, 600, 1,000 and 2,000 units, one visit a site, each share
  split evenly between presence and detection.
- **2,000 surveys** a spread and size, seed 20261127, which no exploratory run used, fitted
  with `pk_fit_richness()` as committed.
- **A size is inside** where three things hold, each with 2 Monte Carlo standard errors to
  spare: richness's mean is within 5% of the truth; its interval holds the truth in at least
  90% of surveys; the coverage estimate's mean is within 0.02 of the surveys' own coverage.
- **The floor** is the smallest size that is inside at that size and at every larger size run.
  With none, the table goes to the owner.
- **Standard is then:** the camera spread, one visit a site, from the floor to 2,000 units.
  The designs are fixed again once the floor is known, before any recovery run, and written
  here then.
- The run is made again on the M4 Max with the final code (Phase 5). A floor that differs
  there goes to the owner.

## What the range run chose (2026-11-23, `data-raw/logs/richness_range/20261123_i14_*`)

25. **A standard range of 600 to 2,000 units**, by the rule above, read as written, on the M1
    Max at `28c52ed`. The camera spread's cells (richness's distance from the truth as a share
    of it, with its Monte Carlo error; the interval's coverage):

    | units | off | error | interval | inside |
    |---|---|---|---|---|
    | 60 | 0.1688 | 0.0070 | 0.8650 | no |
    | 100 | 0.0393 | 0.0077 | 0.9090 | no |
    | 150 | 0.0268 | 0.0083 | 0.9265 | yes |
    | 250 | 0.0237 | 0.0064 | 0.9495 | yes |
    | 400 | 0.0420 | 0.0052 | 0.9560 | no |
    | 600 | 0.0377 | 0.0035 | 0.9490 | yes |
    | 1,000 | 0.0219 | 0.0019 | 0.9735 | yes |
    | 2,000 | 0.0018 | 0.0004 | 0.9660 | yes |

    At 400 units the mean is 4.2% above the truth: inside the bar's 5% and 0.5 of a Monte
    Carlo error short of the two to spare, so 400 is outside and the sizes below it do not
    count. The floor's cell is 3.5 errors inside on the mean and 10 on the interval. The
    coverage estimate is within 0.0002 of the surveys' own at every size. The exploratory
    runs had pointed to about 150 units, and the owner is told so with the result. **Not
    taken, and the owner's alone to take:** a floor of 150, which the rule gives only if 400
    units is let in, by dropping the two errors to spare (then the floor is 100) or by
    reading "every larger size" as "that size". Either changes a rule written before the run.
26. **The second camera spread would have chosen the same floor.** Its own cells are inside
    from 400 units (0.0329 off at 400, interval 0.927), so with both spreads choosing, as the
    owner was offered, the floor is still 600. `many_rare` is inside only at 2,000 units: 50%
    low at 60, 17% high at 400. Equal detection is inside from 100.
27. **The sample check loses `seen_once` and reads `seen_twice` with it** (mechanism, changing
    decision 14's rows). The run showed both rows failing on the best surveys: with nothing
    left to find, no species is seen once or twice. At 2,000 units of the camera spread
    `seen_once` failed in 62% of surveys and `seen_twice` in 36%; with equal detection both
    failed in every survey from 600 units, where every estimate was exactly right. So the
    check is one row, `seen_twice`, which fails where no species was detected in exactly two
    units and two or more in exactly one: the case in which the estimate uses its other form
    and rests on the species seen once alone. The count seen once stays in `fit$fitted`.

## The designs, fixed with the range (decision 25), before any recovery run

Standard: the camera spread, one visit a site, 600 to 2,000 units
(`recovery_rule_richness`). Every share is split evenly between presence and detection.

| design | kind | survey |
|---|---|---|
| `six_hundred` | standard | the camera spread over 600 sites: the floor |
| `thousand` | standard | the same over 1,000 |
| `two_thousand` | standard | the same over 2,000: the ceiling |
| `sixty` | hard | the camera spread over 60 sites: the issue's first size, 17% low in the range run |
| `one_fifty` | hard | over 150: the issue's second size, below the floor and inside the bar in the range run |
| `four_hundred` | hard | over 400: the size that keeps 150 and 250 out of the range |
| `few_units` | hard | over 15 sites |
| `repeat_visits` | hard | 60 sites visited 10 times each: 600 units, standard but for the visits |
| `repeat_few` | hard | 15 sites visited 10 times each: the gate's own design, restored after the first run (below) |
| `many_rare` | hard | `many_rare` over 60 sites: half the community found |
| `many_rare_400` | hard | `many_rare` over 400: the estimate runs high |
| `second_survey` | hard | the second camera spread over 250 sites: a longer tail, below where it holds |
| `even` | hard | equal detection over 60 sites: the coverage check fails and the estimate holds |

**Added after the first recovery run, and said as that:** `repeat_few`, the 15 sites by 10
visits the gate's table had. `repeat_visits` met the bar on its first run (the mean 0.7% high,
the interval 0.928): with 60 sites, 29.5 of the 30 species are at one or more of them, so
visiting again costs nothing. What repeat visits cost shows with few sites, where 23.3 of the
30 are at the sites. A hard case asserts what it measures and moves no bar, so adding one on
a result chooses nothing.

`repeat_visits` is 60 sites by 10 visits, not the 15 by 10 first written: at 600 units it
breaks one part of the rule, the visits, and sits beside `six_hundred`. Each hard case
asserts what its first run measures, well inside its margin. A standard design that misses
the bar goes to the owner with its numbers; no limit moves.

## Phase 3: The range run, by a rule the owner sees first

- [x] The rule and the run's facts, shown to the owner and written here before any run of it.
- [x] `tests/testthat/test-recovery.R`, red first, then `recovery_meets_bar()`'s `"point"`
      scale; `"richness"` in `recovery_no_gof` and `recovery_sources`.
- [x] `R/recovery-richness.R`: the spreads, the run's facts and `recovery_range_choose()`,
      with tests on made-up tables in `tests/testthat/test-recovery-richness-designs.R`, red
      first.
- [x] `data-raw/richness_range.R` with its log directory and README; the run, on this
      machine; `research/recovery_range.csv` and `inst/vignette-data/range_richness.rds`. The
      owner is told the choice with its margins, and what was not taken.
- [x] The designs, fixed with the floor and written here before any recovery run;
      `recovery_rule_richness` and `recovery_in_rule_richness()`; the designs' tests.
- [x] `tests/testthat/test-recovery-richness.R`, live at 1,000 surveys.
- [x] `tests/testthat/test-recovery-bundle.R` holds the richness bundle, and the range bundle
      as it holds overlap's smoothing; iNEXT's version in `built`; `recovery_tables.R`;
      `recovery_run-merge.R`.
- [x] `data-raw/recovery_run.R richness` at 20 surveys in a throwaway clone, to show it finds
      richness's functions by name; a branch it needs is named here. (Run at 200, where the
      bar is not a coin toss: 17 s, every standard design inside, no branch needed.)

## Phase 4: Mutation rows, run by id

- [x] Rows in `data-raw/recovery_mutate.R` for the simulator, the fit's wrapping and its
      interval, the sample check, the `"point"` scale, the range rule, the rule and the
      designs, each naming the tests that must notice.
- [x] Run the new rows by id, with the four rows that quote lines this issue edits; a row no
      test notices gets a test, before any long run. Rows that name the bundle tests wait for
      the rebuilt bundles.

## Phase 5: Review, then the long runs

- [x] `lintr::lint_package()` against `origin/main`, `devtools::document()`,
      `pkgdown::check_pkgdown()`, the whole suite timed, and the 90-minute limit read again.
- [x] `/code-check branch`, with its fixes, then `git merge origin/main`.
- [x] `data-raw/bayesian_alignment_check.R`, its log renamed with `i14`.
- [x] Logged runs on the M4 Max, side by side in clones: the five models, the samples run,
      overlap's smoothing and interval runs and the range run again; a range choice that
      differs there goes to the owner. Rows merged with `recovery_run-merge.R` and held by
      `recovery_tables.R`; the other models' CSV rows compared with `origin/main`'s column by
      column, by a command the progress log quotes; bundles and logs committed.
- [x] The whole mutation table on the M4 Max, after the bundles are committed; the list of
      tests no row turned red is read, and each test on it has a reason or gets a row.

## Phase 6: The research section and the article

- [x] `research/recovery.md`, "Richness and coverage": the machine table, the estimator and
      what it is held to, the range run and its choice, the designs and the rule, inside the
      range and outside it, each guard shown red; "What this does not show".
      `research/dependencies.md` and its CSV take iNEXT's verdict from provisional to what
      was found: wrapped for its estimates, with its richness interval replaced.
- [x] `vignettes/richness.Rmd` in the shape of `multiscale.Rmd`: the answer first, figure 1
      with each survey as a row as a percent of the truth, then the worked survey, the fit
      against the truth and against the species at the sampled sites, how close it comes,
      where it breaks. Every number from a bundle, the fit or a design's facts, held by a
      `stopifnot()`; `richness.bib` from `data-raw/vignette_bib.R`; rendered from an install of
      the branch in a scratch library and read at a phone's width.
- [x] `NEWS.md`, and `CLAUDE.md`'s list of what is built and what #14 added to the order.
- [x] A second `/code-check branch` over what Phase 6 added, as #13 ran.

## Phase 7: Archive and pull request

- [x] `/planning-archive`, its README carrying `Measurement`, `Evidence` and `Owed`.
- [ ] `/gh-pr-push`, and one report.

## Owed at the end (reported, done after merge)

- [ ] An issue in the first-user repo, drafted and shown: `wi_models.R` moves from `iNEXT::iNEXT()` to
      `pk_fit_richness()`.
- [ ] The follow-up issue for the review against the two books (decision 17), drafted and
      shown.

## Validation

- [x] Tests pass
- [x] `/code-check` clean (once over the branch with `/code-check branch`)
- [x] PWF checkboxes match landed work
- [x] `/planning-archive` on completion

How each change is proved:

- **The wrapper:** its numbers equal the papers' formulas worked in the tests, and iNEXT's own.
- **Recovery:** every design live at 1,000 surveys on each check, and logged at 2,000 on the
  M4 Max; the logged-run script refuses to write if a standard design misses its bar.
- **Each guard shown red:** the new mutation rows by id, then the whole table, with the count
  of tests no row reached.
- **Nothing else moved:** the other four models' logged rows identical in every column they
  had; `lintr` compared per file against `origin/main`; `R CMD check` and pkgdown green in CI.
- **The article:** rendered from an install of the branch; every number in its prose held by
  a `stopifnot()`.

## The split issue (decision 8)

Filed as #59 on 2026-11-23 and attached to #9's track. Its draft, as approved at the gate, is
in `findings.md` ("Draft of the split issue").
