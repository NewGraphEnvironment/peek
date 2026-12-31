# Findings — Read activity overlap against Statistical Rethinking and BDA3 (#56)

## Issue context

**If we do it:** every choice in `pk_fit_overlap()` and `pk_sim_overlap()` has a row and a verdict in `research/bayesian_alignment_overlap.md`, and `data-raw/bayesian_alignment_check.R` holds them. **If we never do:** the review covers the pattern through occupancy only, and the one estimate in peek with no model behind it (a kernel estimate judged by how it behaves over repeated surveys, with a smoothing, a detections floor and an interval each chosen from simulation) is unread against the two books.

## Problem

#18 read the pattern against *Statistical Rethinking* and *Bayesian Data Analysis* on single-season occupancy, and wrote a paragraph for activity overlap that #13 was built to. #13 put the review of the estimator itself in its own issue, as #39 does for multi-scale occupancy and #52 for removal. The check's `models` vector is still `"occupancy"`, so it asks nothing of the new functions.

Five things #13 measured that the review should read (`research/recovery.md`, "Activity overlap"):

- **There is no model.** No likelihood, no design, no goodness-of-fit check: the convergence and goodness-of-fit rows are not run and say why. #18's paragraph cites BDA3 (p. 96) on an estimator judged by its frequency properties; the article says so. The review should say which rows of the pattern have nothing to hold here, and whether any should.
- **The smoothing was tuned to the bar.** The published estimator (c = 1) runs up to 2.9 points from the truth; c = 1.5 was chosen by a rule written before its run, narrowly over 1.25 (0.59 of a Monte Carlo error past the rule's tie line). The review should read a tuning constant chosen on simulated bias against the books' treatment of a choice made after seeing results.
- **The interval was chosen among three by coverage,** also narrowly: the kept one's lowest coverage is 0.908, and the next misses 0.90 by 1.6 and 1.9 Monte Carlo errors. It is a percentile bootstrap moved by the bootstrap's own bias.
- **A truth at the edge.** Two species with one pattern give an estimate of 0.933 at 400 detections of each, and 7 of 2,000 intervals hold 1. No check can see it. #18 expected this; the numbers are now in.
- **The standard range starts at 400 detections of each species,** set by the same rule as the smoothing. At 100 and 200 detections near the top of the range the estimate runs 4.3 and 2.4 points low with no check failing.

## Proposed Solution

Add `overlap` to `models` in `data-raw/bayesian_alignment_check.R`, write the rows it then demands (every default of both exported functions, each line of the estimator's files a row's word matches), and re-run the check with its planted defects.

## Decisions

- The review of this estimator is its own issue, not part of #13's pull request (#13's plan gate, 2026-11-22, decision 14).

- **Its own pull request, after #69's** (owner, 2026-11-25, #69's gate): split from backlog move 4, which carries #64 and #39. It follows the shape #39 sets.
- **One research file per model** (owner, 2026-11-25, #69's gate): this read is `research/bayesian_alignment_overlap.md`, beside the pattern file, and the check runs once per model's file.
- **After #52's read** (pull request #100, 2026-11-27): the planted-defects runner now reads `models` from the check, so a new model needs an entry and no edit to its cases; and #52's archive README (`planning/archive/2026-11-issue-52-removal-against-the-two-books/`) says what its review found four rounds running, which is where this read should start.

Relates to #13, #18, #39, #52, #69

The check's `models` now holds occupancy, multi-scale occupancy and removal; the sentence above that says it holds occupancy alone is from before #39 and #52.

Move 28 of `planning/backlog.md`: read batch 33 there before planning.

## Exploration (2026-12-31, at `1f97127`)

Each line is a measurement made while the plan was drafted, with what produced it.

- **The check as it stands.** `Rscript data-raw/bayesian_alignment_check.R <model>` for
  occupancy, multi-scale occupancy and removal, one at a time: PASS each, with 24, 30 and 21
  settings, 17 seconds for the three, the tree as committed.
- **The settings the check will ask of overlap: 18.** Counted by the check's own rule (the
  body's loop over exports, `recovery_bar`, `recovery_rule_overlap`, a small fit's checks and
  the logged run's flags), run on the loaded package in a script outside the repo:
  `pk_diag_boundary(distance)` 0.01, `pk_diag_gof(nsim)` 199, `pk_diag_gof(alpha)` 0.05,
  `pk_fit_overlap(level)` 0.95, `pk_fit_overlap(nboot)` 999, `recovery_bar[bias]` 0.02,
  `recovery_bar[coverage]` 0.9, `recovery_rule_overlap` `[detections]` 400, `[overlap_low]` 0.4,
  `[overlap_high]` 0.8, `[peaks]` 2, `[kappa]` 5, and the checks `optimiser`, `hessian`,
  `standard_errors`, `detections_a`, `detections_b`, `gof`. The small fit was 60 detections of
  each species, one peak each, `nboot = 0`: six rows, four of them not run.
- **Tripwires over overlap's files** (code lines, comments left out): `aic` on 3 lines, two of
  `R/fit-object.R` and `vcov = NULL, loglik = NA_real_, aic = NA_real_,` in `R/pk_fit_overlap.R`;
  `penal|prior|occuPEN` on none; `c.?hat` on the one shared line of `R/pk_diag_gof.R`. Over the
  three files that are overlap's and not the pattern's (`R/pk_fit_overlap.R`,
  `R/pk_sim_overlap.R`, `R/recovery-overlap.R`): `aic` 1, the others 0.
- **The number pool.** Share of the 1,001 values from 0.000 to 1.000 at three decimals that
  some cell rounds to: overlap's rows and the pattern's of the five CSVs 0.157 (941 values);
  with `recovery_interval.csv` whole 0.175; with that and `recovery_smoothing.csv` whole 0.515
  (4,256 values). For comparison, multi-scale's pool 0.195 and removal's 0.164.
- **Where the issue's numbers are.** 0.933 is `identical`'s mean in `recovery.csv` (0.93277);
  7 of 2,000 is its coverage, 0.0035; 4.3 and 2.4 points are `hundred` and `two_hundred`
  (-0.04287, -0.02361). 0.908 is the moved interval on `unequal` in `recovery_interval.csv`
  (the logged run has that design at 0.9095); the basic interval's misses there are 0.8865 and
  0.8885. The smoothing run's worst pairs (0.0131 at c = 1.5, 0.0155 at c = 1.25, both at 400
  detections) are in `recovery_smoothing.csv` and `research/recovery.md`'s table.
- **The books and the tools.** Both PDFs are under the Zotero storage folder at the keys the
  check names; `pdftotext` is on the path; cred 0.17.0, unmarked 1.5.2, pkgload 1.5.0, lintr
  3.3.0.1, overlap 0.3.9 and activity 1.3.4 are installed.
- **Other work on the same files.** #177 (move 25) and #65 (move 26) are each parked on a branch
  on origin, with no open pull request. Move 25 re-reads two pattern rows against the pages #83
  lists and edits the pattern file and the check's settings; move 26 moves "Activity overlap"
  out of `research/recovery.md`. A first listing of origin's branches here printed none, because
  its filter failed silently; `git ls-remote --heads origin` unfiltered shows both.
- **The help.** No line of `R/pk_fit_overlap.R` or `R/pk_sim_overlap.R` holds "independen" or
  "assum".
- **The planted defects.** The runner takes `models` from the check's own line and runs, for
  each model beside the pattern, its own file and its two pins. The fixture is written from the
  pattern's `choices`, so a pattern row added here reaches it. The check's two files hold 65
  lines with `bad(` today (3 and 62), one of them a comment, so 64 calls, as the runner counts.

## The Plan review (2026-12-31)

One reviewer, read-only, before the baseline: no blocker, 26 findings, each with its verdict in
`review-plan.md`. Probes made here before folding:

- `git show --stat f113d7db`: #13's commit to shared code changed `R/fit-object.R`,
  `R/pk_diag_boundary.R`, `R/pk_diag_convergence.R`, `R/recovery.R` and `data-raw/recovery_run.R`
  among files under `R/` and `data-raw/`, and not `R/pk_diag_gof.R`'s code.
- The smoothing run's margin from `research/recovery_smoothing.csv`: at 400 detections the
  worst pairs in range are 0.01545 at c = 1.25 and 0.01308 at c = 1.5, Monte Carlo errors
  0.00092 and 0.00089, so 1.25 is 0.576 of the larger past the tie line. `research/recovery.md`
  says 0.59, which the review traced to the bundle's unrounded values.
- `round(0.2205, 3)` is 0.22 in R, so 0.221, as the designs table prints `sharp_peaks`'s truth,
  is in no pool.
- `tests/testthat/test-recovery-bundle.R` digests `data-raw/overlap_smoothing.R` and
  `data-raw/overlap_interval.R` with their bundles.
- `vignettes/overlap.Rmd` states three things the estimate takes as given;
  `R/pk_history_times.R` has a section on events.
- `research/README.md` says 55, 37 and 35 choices; the last log has 56, 36 and 36 rows.

## Phase 1 (2026-12-31): the denominator, shown red

**The planted defects at the baseline.** `python3 data-raw/bayesian_alignment_mutate.py` at
`919d370`, the tree as committed, before any edit: 123 runs, `118 defects, 118 failed as expected;
ALL AS EXPECTED`, and `failures the check can report: 68 (64 bad() calls and 4 reasons a quote
fails); 66 seen red in a case`, the two not seen red being the two the runner excuses. 4 minutes
56 seconds, from 18:12:09Z to 18:17:05Z, with the machine's load not read. The check's settings
file was at md5 `4209c3e4`, its body at `711f04e6`, the page reader at `ae124521`. The counts are
the log of 2026-11-28's, so the three commits to these files since moved none.

**The three current models, with overlap's empty entry in the settings file**, one at a time:

| model | file's md5 | rows | settings | result |
|---|---|---|---|---|
| occupancy | `1f352ee6638ac0fc070ff64ce88c297e` | 56 | 24 | PASS |
| multiscale | `9f925d1387c4c1b0f8bb37b7dd97860c` | 36 | 30 | PASS |
| removal | `63ffb97effd4859e914fe91fb09d80c3` | 36 | 21 | PASS |

**The stub.** `Rscript data-raw/bayesian_alignment_check.R overlap` on a file with the three
headings and nothing under them, and an entry with no choice and no owner: exit 1, `FAILED: 24
problems`, `settings: 18 asked of the package`. The 24 lines are the 24 predicted (18 settings no
row owns, 2 and 2 for the pages, 1 for the numbers, 1 for the pattern's `aic` tripwire):

    FAIL no page of Rethinking is cited: the page check read nothing
    FAIL The pages read: 0 lines for Rethinking, not one
    FAIL no page of BDA3 is cited: the page check read nothing
    FAIL The pages read: 0 lines for BDA3, not one
    FAIL no number to three or more decimals was found: the number check read nothing
    FAIL the pattern's choice aic: 1 lines of this model's own files match /aic/, and its row was written against none of them: R/pk_fit_overlap.R: vcov = NULL, loglik = NA_real_, aic = NA_real_,
    FAIL the code has the setting pk_diag_boundary(distance) (0.01) and no row owns it
    FAIL the code has the setting pk_diag_gof(nsim) (199) and no row owns it
    FAIL the code has the setting pk_diag_gof(alpha) (0.05) and no row owns it
    FAIL the code has the setting pk_fit_overlap(level) (0.95) and no row owns it
    FAIL the code has the setting pk_fit_overlap(nboot) (999) and no row owns it
    FAIL the code has the setting recovery_bar[bias] (0.02) and no row owns it
    FAIL the code has the setting recovery_bar[coverage] (0.9) and no row owns it
    FAIL the code has the setting recovery_rule_overlap[detections] (400) and no row owns it
    FAIL the code has the setting recovery_rule_overlap[overlap_low] (0.4) and no row owns it
    FAIL the code has the setting recovery_rule_overlap[overlap_high] (0.8) and no row owns it
    FAIL the code has the setting recovery_rule_overlap[peaks] (2) and no row owns it
    FAIL the code has the setting recovery_rule_overlap[kappa] (5) and no row owns it
    FAIL the code has the setting check: optimiser (`optimiser`) and no row owns it
    FAIL the code has the setting check: hessian (`hessian`) and no row owns it
    FAIL the code has the setting check: standard_errors (`standard_errors`) and no row owns it
    FAIL the code has the setting check: detections_a (`detections_a`) and no row owns it
    FAIL the code has the setting check: detections_b (`detections_b`) and no row owns it
    FAIL the code has the setting check: gof (`gof`) and no row owns it

## Phase 2 (2026-12-31): the passages, each on its page

**How the pages were found.** `cred::crd_pdf_ext_txt()` on each PDF, one table of 1,286 pages
(609 of Rethinking, 677 of BDA3) kept outside the repository; each page passed through `clean()`
of `data-raw/pages_read.R`, its lines joined, with line-end hyphens both joined and kept; a
regular expression over every page. Shown first on two known passages: `frequency properties`
finds BDA3 p. 96 (and pp. 92, 98, 176, 535), and `pre-plan|overfit the data in ways` finds
Rethinking p. 555 twice. Each page below was then read in the extracted text of its printed
page. The printed page is the PDF's page less 16 (Rethinking) and 10 (BDA3), and each chapter
is from the page's running head.

### What each page says

BDA3:

- ch. 4, p. 89: a likelihood equal over a range of values is flat, and the model underidentified
  (the pattern's page for `sample_checks`).
- ch. 4, p. 90: where the true value is on the boundary of the parameter space, "the normal
  distribution will not necessarily be appropriate, even in the limit".
- ch. 4, p. 91: the methods of frequentist statistics as a way to evaluate inferences, "embedded
  in a sequence of repeated samples"; a 95% interval covers 95% of the time in the limit.
- ch. 4, p. 92: "the large-sample frequency properties of any estimate can be evaluated, without
  consideration of whether the estimate was derived from a Bayesian analysis"; consistency,
  asymptotic unbiasedness, efficiency by mean squared error; a confidence region covers at least
  its level.
- ch. 4, p. 93: lists nonparametric methods, the jackknife and the bootstrap among the methods
  the section sets beside Bayesian ones.
- ch. 4, p. 94: unbiasedness "is reasonable in the limit of large samples" and "otherwise is
  potentially misleading"; "In sampling theory terms, minimizing bias will often lead to
  counterproductive increases in variance."
- ch. 4, p. 95: "coverage alone is not a sufficient basis on which to form reasonable
  inferences" (the interval that is empty 5% of the time and the whole line otherwise).
- ch. 4, p. 96: methods "that avoid complete probability models"; "there is often a degree of
  arbitrariness in the procedures used"; "Without a specified probability model, it is
  difficult to see how to test the assumptions underlying a particular nonparametric method.";
  "we find it more satisfactory to construct a joint probability distribution and check it
  against the data (as in Chapter 6) than to construct an estimator and evaluate its frequency
  properties"; such methods are "useful to us as tools for data summary and description".
- ch. 4, p. 100: an exercise asks for 95% intervals by the jackknife or bootstrap, to compare
  with posterior intervals.
- ch. 5, p. 115: "we are not forced to choose between complete pooling and none at all".
- ch. 6, p. 145: a posterior predictive check compares the data with replicated data drawn
  from the model.
- ch. 6, p. 150: test quantities made from patterns noticed; the worry of many tests.
- ch. 6, p. 151: the goal is to quantify discrepancies between data and model, not to ask
  whether the data come from it.
- ch. 10, p. 261: numerical integration evaluates the function at a finite number of points,
  with accuracy from more points; compute with logarithms to avoid overflow.
- ch. 10, p. 267: the Monte Carlo error of a quantity estimated from simulation draws.
- ch. 10, p. 270: debugging with fake data: pick a true value, simulate, infer, compare;
  "Formally, this procedure requires ... that the frequency evaluations be averaged over many
  values of the 'true'" parameter, and in practice one reasonable value is useful.
- ch. 14, p. 379: an exercise gets the uncertainty of an estimate "by bootstrapping the data
  100 times".
- ch. 22, p. 535: a Bayes density estimate by a finite mixture "has excellent frequency
  properties with lower mean integrated squared error than typical kernel density estimators";
  its bandwidths are chosen "without relying on cross-validation".
- ch. 23, p. 548: the limit of a Dirichlet process posterior "is sometimes known as the
  Bayesian bootstrap": discrete distributions at the observed points with Dirichlet weights;
  "Compared with the classical bootstrap, the Bayesian bootstrap leads to smoothing of the
  weights."

Rethinking:

- ch. 1, p. 11: frequentist uncertainty is "premised on imaginary resampling of data", a
  device that is "just part of the model, an assumption about what the data would look like
  under resampling".
- ch. 3, p. 54: an interval of defined mass, read off the samples' percentiles.
- ch. 3, p. 56: the percentile interval puts equal mass in each tail and "can be misleading" on
  a skewed distribution with its maximum at a boundary; "It is not easy to defend the choice of
  95%".
- ch. 3, p. 61: simulating from a known model to check that the software recovers the values,
  and to judge a research design.
- ch. 4, p. 97: p-hacking is "the practice of adjusting the model and the data to achieve a
  desired result"; "when the model is adjusted in light of the observed data, then p-values no
  longer retain their original meaning".
- ch. 7, p. 201: the bias-variance trade-off, named.
- ch. 7, pp. 211 to 213: a training sample and a test sample; "it is always true on average
  that deviance out-of-sample is worse than deviance in-sample".
- ch. 7, p. 214: how sceptical a prior should be "is really one of tuning".
- ch. 7, p. 226: minimising a criterion "can help in designing models, especially in tuning
  parameters".
- ch. 10, p. 319: "In p-hacking, many justifiable analyses are tried, and the one that attains
  statistical significance is reported. In sensitivity analysis, many justifiable analyses are
  tried, and all of them are described."
- ch. 13, p. 408: complete pooling "means we assume that the population of ponds is invariant".
- ch. 15, p. 499: "the absence of an observation of a species is a subtle kind of observation".
- ch. 17, p. 555: "Pre-plan your research together with the statistical analysis."; "Then
  analyze the data as planned. If you must change the plan, that's fine. But document the
  changes and justify them."

### Word families searched over both books whole, each hit read

| family | Rethinking | BDA3 | what the hits are |
|---|---|---|---|
| `von mises\|circular\|time of day\|wrapped` | pp. 264, 435, 441 | pp. 256, 397 | a ring of islands; morning or afternoon as an indicator; circular reasoning; hour as a factor. No circular data |
| `bootstrap` | p. 478, an idiom | pp. 93, 96, 100, 379, 548, and the references | above |
| `parametric bootstrap` | none | none | |
| `jackknife` | none | pp. 93, 96, 100, 176 | |
| `bandwidth` | none | pp. 535, 562, 564, 569, 570 | bandwidths of mixture components |
| `kernel` | pp. 482 to 485 | 33 pages, from p. 230 | covariance kernels of a Gaussian process; kernels of mixtures and of samplers |
| `nonparametric` | none | 55 pages | ch. 4 as above; chs. 21 to 23 are models |
| `pre-?regist\|pre-?plan\|forking\|garden` | 20 pages; p. 555 for a plan | none | the garden of forking data is ch. 2's counting of paths |
| `p-hack` | pp. 97, 319, and the references | none | above |
| `detection probab\|imperfect detection\|detectab` | p. 513, "detectable increase" | none | no detection that varies |

### Which of the pattern's 56 rows hold here

- **Made again in overlap's own code (11):** `interval_level`, `sample_checks`, `aic` (set to
  `NA`), `sim_truth`, `estimand_parameter`, `standard_rule`, `recovery_live`,
  `recovery_false_alarm`, `hard_case_measured`, `missing_visit` (a missing time refused),
  `visits_independent` (stated in the article, not in the fit's help).
- **Made in shared code, and holding of an overlap fit as the pattern reads them (12):**
  `diag_pass_fail`, `diag_with_every_fit`, `bar`, `bar_mean_error`, `bar_coverage`,
  `bar_mc_error`, `bar_errors_left_out`, `bar_among_the_rest`, `bar_refuses`,
  `recovery_logged`, `boundary_reads_headline` and `interval_follows_parameter` (the two that
  say what a fit with no design gets).
- **Made in shared code, with nothing to read on an overlap fit (5):** `optimiser_code`,
  `hessian_limit`, `se_finite` (their rows are there and not run), `boundary_limit` (no row),
  `bar_count` (no count).
- **Nothing to hold, since there is no likelihood, search or design (28):**
  `interval_wald_logit`, `se_delta`, `interval_coefficient`, `interval_missing`,
  `estimate_at_mean`, `likelihood_no_prior`, `two_starts`, `start_from_data`, `search_form`,
  the seven goodness-of-fit rows (`gof_statistic`, `gof_simulate_plugin`, `gof_keeps_missing`,
  `gof_refit`, `gof_p_value`, `gof_alpha`, `gof_chat`), `recovery_gof_off`, `covariate_place`,
  `design_from_kept_data`, `offset_refused`, `missing_covariate`, `state_summed_out`,
  `no_site_state`, `no_false_positive`, `closure_case`, `heterogeneity_case`,
  `falling_p_case`, `no_pooling`.
- **Whether any should.** Three, each an issue's question and no change here: nothing reads a
  detection that is likelier at some hours than others (`state_summed_out`'s question); no hard
  design breaks what the estimate takes as given (`closure_case`, `heterogeneity_case`); and
  every detection of a species is pooled into one pattern, the other end from `no_pooling`.

### The claims about the code, run (a script outside the repository, on the loaded source)

    == sizes: estimator, detections rows
    2 2 delta1 | a: FALSE b: FALSE | est 0.1275 | checks: optimiser,hessian,standard_errors,detections_a,detections_b,gof
    49 49 delta1 | a: FALSE b: FALSE | est 0.6694 | checks: optimiser,hessian,standard_errors,detections_a,detections_b,gof
    50 50 delta4 | a: TRUE b: TRUE | est 0.5881 | checks: optimiser,hessian,standard_errors,detections_a,detections_b,gof
    400 400 delta4 | a: TRUE b: TRUE | est 0.5411 | checks: optimiser,hessian,standard_errors,detections_a,detections_b,gof
    49 400 delta1 | a: FALSE b: TRUE | est 0.6883 | checks: optimiser,hessian,standard_errors,detections_a,detections_b,gof
    50 400 delta4 | a: TRUE b: TRUE | est 0.5164 | checks: optimiser,hessian,standard_errors,detections_a,detections_b,gof
    400 49 delta1 | a: TRUE b: FALSE | est 0.4916 | checks: optimiser,hessian,standard_errors,detections_a,detections_b,gof
    == a fit's parts
    loglik NA aic NA vcov null TRUE coef rows 0 states 0 designs 0
                check value limit pass
    1       optimiser    NA 0e+00   NA
    2         hessian    NA 1e-06   NA
    3 standard_errors    NA 0e+00   NA
    4    detections_a    60 5e+01 TRUE
    5    detections_b    60 5e+01 TRUE
    6             gof    NA 5e-02   NA
                                                                                                   note
    1                   not run: the estimate is computed from the data, with no likelihood to maximise
    2                   not run: the estimate is computed from the data, with no likelihood to maximise
    3                   not run: the estimate is computed from the data, with no likelihood to maximise
    4
    5
    6 not run: the estimate has no model of the detections behind it, so there is no survey to simulate
    == nboot and level
    level 0.9 nboot 0 -> ok se NA lower NA upper NA
    level 0.9 nboot 19 -> ERROR: `nboot` must be 0, or at least 20 for an interval at the level 0.9, not 19.
    level 0.9 nboot 20 -> ok se 0.0804 lower 0.3934 upper 0.6404
    level 0.9 nboot 39 -> ok se 0.0766 lower 0.4202 upper 0.6365
    level 0.9 nboot 40 -> ok se 0.0761 lower 0.4194 upper 0.6343
    level 0.9 nboot 199 -> ok se 0.0731 lower 0.432 upper 0.6674
    level 0.9 nboot 200 -> ok se 0.0729 lower 0.4321 upper 0.6672
    level 0.95 nboot 0 -> ok se NA lower NA upper NA
    level 0.95 nboot 19 -> ERROR: `nboot` must be 0, or at least 40 for an interval at the level 0.95, not 19.
    level 0.95 nboot 20 -> ERROR: `nboot` must be 0, or at least 40 for an interval at the level 0.95, not 20.
    level 0.95 nboot 39 -> ERROR: `nboot` must be 0, or at least 40 for an interval at the level 0.95, not 39.
    level 0.95 nboot 40 -> ok se 0.0761 lower 0.4076 upper 0.6526
    level 0.95 nboot 199 -> ok se 0.0731 lower 0.4174 upper 0.6827
    level 0.95 nboot 200 -> ok se 0.0729 lower 0.4176 upper 0.6826
    level 0.99 nboot 0 -> ok se NA lower NA upper NA
    level 0.99 nboot 19 -> ERROR: `nboot` must be 0, or at least 200 for an interval at the level 0.99, not 19.
    level 0.99 nboot 20 -> ERROR: `nboot` must be 0, or at least 200 for an interval at the level 0.99, not 20.
    level 0.99 nboot 39 -> ERROR: `nboot` must be 0, or at least 200 for an interval at the level 0.99, not 39.
    level 0.99 nboot 40 -> ERROR: `nboot` must be 0, or at least 200 for an interval at the level 0.99, not 40.
    level 0.99 nboot 199 -> ERROR: `nboot` must be 0, or at least 200 for an interval at the level 0.99, not 199.
    level 0.99 nboot 200 -> ok se 0.0729 lower 0.3525 upper 0.7087
    == se and interval from the resamples
    se == sd(resamples): TRUE | moved: TRUE | mean(resamples) - estimate: -0.0059 | share of resamples below the estimate: 0.576
    truth 0.5155 estimate 0.5411 interval 0.4834 0.5976
    same seed, same interval: TRUE
    another seed for the bootstrap, same data: estimate equal TRUE | lower 0.4834 upper 0.5992
    == the same pattern twice, and the same data twice
    pattern twice: truth 1 estimate 0.917 interval 0.8775 0.9538 | any check failed: FALSE
    data twice: estimate 0.99999999999998967 interval 0.9591 1 se 0.0181
    data twice, n 10 delta1 0.99999999999999933
    data twice, n 49 delta1 0.99999999999999944
    == inputs
    2*pi kept as: 0 1 2 0
    `a` has a detection time that is missing or not finite.
    `a` must hold at least two detection times.
    `a` has a time outside 0 to 2 * pi. Times of day are in radians: an hour of the day is 2 * pi * hour / 24, and a share of the day is 2 * pi times the share.
    all below 1: Every time in `a` is below 1. Times of day are in radians, where a whole day is 2 * pi: if these are shares of a day, multiply them by 2 * pi.
    == gof and predict
      check pass               note
    1   gof   NA not run (nsim = 0)
      check pass
    1   gof   NA
                                                                                                   note
    1 not run: the estimate has no model of the detections behind it, so there is no survey to simulate
    A fit of model overlap has no parameter with a design, so there is nothing to predict: its estimates are in `fit$estimates`.
    [1] check     parameter value     limit     pass      note
    <0 rows> (or 0-length row.names)
                check pass
    1       optimiser   NA
    2         hessian   NA
    3 standard_errors   NA
                                                                                 note
    1 not run: the estimate is computed from the data, with no likelihood to maximise
    2 not run: the estimate is computed from the data, with no likelihood to maximise
    3 not run: the estimate is computed from the data, with no likelihood to maximise
    == simulator
    one detection allowed: 1
    `a` must hold at least two detection times.
    three peaks allowed; truth 0.3542
    kappa 100 -> ok
    kappa 1000 -> ok
    kappa 10000 -> ok
    kappa 1e+05 -> ok
    kappa 1e+06 -> A peak is too sharp for the true overlap to be computed: lower its `kappa`.
    kappa 0 ok, range 1.27 5.71
    == memory refusal
    fitted, est 1

A further run of 60,000 detections of each species within 1e-4 of one time gave the refusal for
memory ("The detections are too many and too tightly bunched ..."); 30,000 fitted.

What the runs settle: the estimator is the small-sample one below 50 detections of the scarcer
species and the other from 50, and each species' count has its own row; the floor on `nboot` is
20, 40 and 200 at levels 0.9, 0.95 and 0.99; `se` is the resamples' standard deviation and the
interval the moved one; the same seed gives the same interval, and another seed the same
estimate with other ends; the same pattern twice gave 0.917 on that survey with no check failed;
the same data twice gave 1 less 1e-14 at 400 detections, not exactly 1; a time of 2π is kept as
0; `pk_diag_gof(fit, nsim = 0)` says so in place of the model's reason; the simulator takes one
detection and three peaks and refuses a concentration of 1e6.

### When each rule and its run were committed (`git log --reverse -S`, commit times)

- `recovery_smoothing_choose()` and `data-raw/overlap_smoothing.R`: `061330fe`,
  2026-11-22T10:35:51-07:00. `research/recovery_smoothing.csv` and its bundle: `f6ccbd15`,
  10:49:01. `delta4 = 1.5` and `detections = 400`: `a40b262f`, 11:05:58. The rule's body at
  `061330fe` differs from today's in one line: today's also returns `scores`, what it chose
  among.
- The interval: the rule is in words in #13's plan (decision 10, at its gate), before any was
  measured. It was applied three times: in a prototype at the paper's c, which kept the
  percentile interval; on the standard designs at c = 1.5 on the live tests' seed, which kept
  the moved one (`a40b262f`, where the fit's code takes it); and in the logged run on a seed
  of its own. `recovery_interval_choose()` and `overlap_interval <- "moved"` are both first in
  `391d72a5`, 11:21:46, and `research/recovery_interval.csv` in `b0acc341`, 11:39:55. So the
  coded rule and the logged run came after the code already held "moved": the logged run could
  have overturned it and did not.

### The spread the smoothing rule did not read (`research/recovery_smoothing.csv`, pairs in range)

The standard deviation of a pair's estimates is its Monte Carlo error times the square root of
1,000. Mean over the 25 pairs in range, at 400 detections: 0.0277 at c = 1, 0.0278 at 1.25,
0.0279 at 1.5, 0.0280 at 2. Root mean squared error, mean over pairs: 0.0301, 0.0291, 0.0288,
0.0288; the largest of any pair: 0.0356, 0.0329, 0.0319, 0.0331. So the sharper kernel moved the
spread by 0.0003 of overlap, and c = 1.5 has the lowest worst-pair error by this measure too.

### The designs against the patterns the smoothing was chosen on

`recovery_designs_overlap()` takes its patterns from `recovery_smoothing_overlap$patterns`. The
four standard designs are four of the smoothing run's 45 pairs: `night_2` with `dusk_even`,
`night_2` with `late`, `night_2` with `dusk_uneven` (the pair furthest from its truth at c = 1
and 1.25) and `dusk_even` with `dusk_wide` (the furthest at c = 1.5 and 2). Of the hard designs
only `sharp_peaks` has a pattern the run did not hold. The seeds differ.

## Phase 3 (2026-12-31): the file, the entry and the pattern's rows

**Other moves.** `origin/main` had not moved at the start of the phase, and #177's body held no
answer to its question on `bar_refuses`, so this read's verdict on its own two rules was reached
first, with the pages #83 lists open (decision 6).

**Issues filed**, each after the claims it makes were run or read on the code and its draft read
against the public rules:

- #179, the fit's help does not say what the estimate takes as given. Claims run: no line of
  `R/pk_fit_overlap.R` or `R/pk_sim_overlap.R` holds an assumption; the article has three; the
  help of the occupancy and multi-scale fits has the sentence, and removal's says what its
  capture probability is shared across. A first draft said each other fit's help has it, which
  a grep of richness's did not bear out, and the sentence was narrowed before filing.
- #180, the estimate is measured only on the patterns its smoothing was chosen on, and on no
  survey that breaks what it takes as given. Claims run: `recovery_designs_overlap()` takes its
  patterns from the smoothing run's list; at 400 detections the pair furthest from its truth is
  `night_2` with `dusk_uneven` at c = 1.25 and `dusk_even` with `dusk_wide` at c = 1.5.
- #181, between 50 and 400 detections a fit passes every check while it runs low at high
  overlap. Claims run: the logged run's rows for `hundred`, `two_hundred` and `high_end` (means
  0.751, 0.770, 0.779 at a truth of 0.794; coverage 0.8645, 0.8985, 0.9145; no fit flagged), and
  at 200 detections and c = 1.5, 24 of the 25 pairs in range inside the bar. A first draft said
  most real surveys have fewer than 400 detections, which nothing here measures, and it was
  cut.
- #182, the pattern's row `gof_refit` says BDA3 names the bootstrap on one page. The pages are
  those of Phase 2's table of word families.

**The pattern file.** Two rows added, both `no bearing` and citing no page, so its count of
citations (124) and its pages read are as they were: `checks_no_optimiser`
(`R/pk_diag_convergence.R:45`, with the branch for `convergence$not_run` beside it as a second
anchor) and `recovery_no_gof` (`R/recovery.R:89`). Two rows gained a sentence and a second
anchor: `boundary_reads_headline` (the line that gives a fit with no design no row) and
`interval_follows_parameter` (the line where `predict()` refuses one). 58 rows from 56. A
clause that every other model is held to a goodness-of-fit table was left out of
`recovery_no_gof`: it rests on a comment and on tests not read here.

**`csvs_own`, red first.** With the sentence "The kept interval's lowest coverage is 0.908." in
the stub: `FAIL the number 0.908 is in no recovery CSV` (24 problems). With the body reading an
entry's `csvs_own` and overlap's entry naming `recovery_interval.csv`: that line gone (23
problems, the settings and pages of the stub). Occupancy and removal pass with the body
changed.

**The file.** 33 rows: 11 under the pattern's names and 22 its own; aligned 10, differs 11,
differs by design 1, no bearing 10, should change 1. Six quotes, 54 page citations over 10
pages of Rethinking and 13 of BDA3 (counted apart from the check, by another expression, with
line ends joined: a first count that did not join them was one short), 12 numbers to three or
more decimals. 2,663 prose words. The check on overlap: PASS, `settings: 18`, as predicted,
13 owned by its own rows and 5 by the pattern's. The other three models: PASS, with 24, 30 and
21 settings.

**Sentences corrected before they stood**, each by a run or a read:

- "a design for each assumption it names" of the pattern: it has none for a false detection or
  for independent visits. Now "breaks closure and equal detection on purpose".
- "the two it did worst on": at c = 1.5 the second worst pair is `evening` with `dusk_uneven`,
  which is no design. Now the pair furthest at the chosen value and the pair furthest at the
  next value down.
- "a series of more than 5e7 terms in all": the limit is on the cosines for one set of times.
- The same data twice is 1 less 1e-14 at 400 detections, so no row says exactly 1.
- The overlap package's help does give the count of 50 ("recommended if both samples are larger
  then 50"), read from the installed package's help page.
- The oracle tests were run from the source tree (23 tests, 175 expectations, none failed or
  skipped); a first run of the test file alone errored for want of the package's helpers and
  was not used.

## Phase 4 (2026-12-31): the planted defects

**Expected, written before the run.** From Phase 1's baseline (123 runs, 118 defects, 68
failures the check can report, 66 seen red, 2 excused) and what this branch adds:

- overlap's run of its own file (a clean run) and its two pins: 3 runs, 2 defects;
- three cases of `csvs_own`: a file named that is not there, a file named that has a `model`
  column, and the file taken out of overlap's entry: 3 runs, 3 defects;
- two failures the check can now report (the two `csvs_own` messages), each seen red in its case;
- the pattern's two new rows reach the fixture through its `choices`, and add no case.

So: **129 runs; 123 defects, 123 failed as expected; 70 failures the check can report (66 calls
and 4 reasons a quote fails), 68 seen red, 2 excused.**

**The run.** A first run, at `df94a98`, came back `NOT AS EXPECTED`: 123 defects of 123 as
expected, and one failure with no case, "has a detection time that is missing or not finite.".
It is not the check's: the row `missing_visit` was anchored at a line of `R/pk_fit_overlap.R`
that holds a failure call of the package's own, and the runner's scan of the settings file reads
any such call, an anchor's text included, as one the check can report. The row was anchored
instead at the function that checks a species' times (`c03962f`), and the run made again from
that tree as committed: 129 runs, `123 defects, 123 failed as expected; ALL AS EXPECTED`, and
`failures the check can report: 70 (66 bad() calls and 4 reasons a quote fails); 68 seen red in a
case`, the two excused as before. The counts written before the run. 3 minutes, from 18:41:23Z
to 18:44:23Z, with the machine's load not read. The three cases of `csvs_own` gave 7, 7 and 6
failures: the setting's own line in the first two, and the six numbers of the interval run that
are in no other pool.

## Phase 5 (2026-12-31): the places that name it

- `research/README.md`: a row for the new file; the three counts beside it taken from the
  tables (58, 36 and 36, where it said 55, 37 and 35: the last two were stale before this
  branch).
- `CLAUDE.md`, above the marker: the check covers activity overlap, and an entry may name a
  file in `csvs_own`.
- `research/references.md` says six of the pattern's rows are `outside the books`: still six,
  since the two rows added are `no bearing`. No other file counts the reads' verdicts (a grep
  for the counts in digits and in words over `research/`, `CLAUDE.md`, `README.md`,
  `vignettes/` and the logs' README).
- `research/lessons.md`: four lessons under the reads against the two books.
- The logs' README: no log of this branch is of a new kind, so no line.
- Word counts, prose only: the new file 2,663 (under the 3,000 line); the pattern file 4,865
  (4,838 on `main`, over the line before this branch); `research/lessons.md` 3,106 (2,999 on
  `main`: this branch's four lessons take it over the line).
- `lintr` on the check's two files: none on `main` and none on the branch.

## Phase 6 (2026-12-31): the branch review, round 1

Two readers, each in a clone of its own: one on the check and what it holds
(`review-round1.md`, 6 findings), one on the research file's sentences against the code, the
printed pages, the CSV cells, the order of the commits and the four issues
(`review-round1b.md`, 13 findings). Each finding was reproduced before its fix: a page read
again, a search made again, the code run.

**Round 1, the check** (no bug in its logic; six weak points, all fixed):

1. The arm of the `csvs_own` guard that refuses a path was shown red by no case. The guard now
   asks for the name alone of a CSV file that is there, in one message true of each way it can
   fail, and two cases are planted beside the first: the file itself named by a path, and a
   name that is no CSV's.
2. The header's "from 0.16 to 0.52" paired two pools. Measured again with the check's own
   rounding (the share of the 1,001 three-decimal values from 0 to 1 that some cell of the pool
   rounds to, by magnitude): 0.158 with neither file, 0.176 as the entry stands, 0.500 with the
   smoothing file alone, 0.517 with both. The header says 0.18 to 0.52, and the research file
   "about half" where it said "most". Phase 2's 0.157, 0.175 and 0.515 were by another
   expression (signed values).
3. The pattern's new row `recovery_no_gof` gave richness the reason an overlap fit gives. Run: a
   richness fit's row says it "fits no detection probability to any species". The row now says
   each fit's own row gives a reason of its own.
4. Any CSV under `research/` with no `model` column passes as a model's own run. The header's
   list of what the check cannot see now says so, and that the review reads which is named.
5. The denominator asks for no row for a constant a model's file sets at its top level. Three of
   the nine in overlap's own files were on no cited line (`recovery_interval_overlap`,
   `recovery_smoothing_overlap`, `overlap_kappa_table`), and one default of a function that is
   not exported (the order a tie between intervals is broken in). Each is now a second anchor
   of the row that reads it, the header says a top-level constant is not a setting, and the
   file's limits say a new one would ask for no row. Asking the package for every model's
   top-level constants is a change to the check for all four models, and is not made here.
6. A comment in overlap's entry said one pattern row reads all four checks not run; it reads
   three. Corrected.

**Round 1b, the claims** (13 findings; 12 in the research file, 1 in an issue body):

1. `estimate_inside` called the hold of an interval's end a rounding. Run here: the same data
   given as both species, 200 resamples, the upper end before it is held was 1.21, 1.08, 1.08
   and 1.03 at 10, 49, 50 and 400 detections. The row now keeps "a rounding" for the estimate
   and sends the interval's hold to the rows that read the interval; `edge_truth` and the
   section say an interval holds a true overlap of 1 only where its upper end was held there
   (by the code: the end is the smaller of 1 and the moved quantile).
2. "Neither book has data on a circle" was wider than its search. Searches made again here: the
   first family finds pages on other things; `periodic` finds BDA3's births by date (p. 505,
   a weekly and a yearly pattern each with a periodic covariance function). The sentence is now
   of times of events on a circle, and names that model as the nearest thing.
3. `peek_own_code`: BDA3 p. 301 advises a second program as a check on the first, of a gradient.
   The row cites it and is `aligned`, where it was `no bearing`.
4. `resamples_in_designs`: BDA3 p. 267 sets a 95% interval from 200 draws beside one from
   10,000. The row cites it and is `aligned`, where it was `no bearing`.
5. BDA3 p. 92 is of large-sample frequency properties. The three sentences now say so, and the
   section adds the same book's sentence on unbiasedness outside the limit (p. 94).
6. Rethinking p. 97 is of a model adjusted to the observed data. The row and the section now
   say the constant was set on simulated surveys, the side of that line the book recommends,
   and that what differs is the rule reading bias alone (BDA3 p. 94).
7. Rethinking p. 11 is the imagined repeat of a measurement, not a bootstrap. The citation is
   cut; a search of Rethinking for the word finds it once, as a figure of speech (p. 478).
8. BDA3 p. 548 defines another procedure, the Bayesian bootstrap. Said so.
9. BDA3 p. 90 is of the normal approximation to a posterior. Said so.
10. `nboot_floor` was `aligned`: the page's own measure of a share's error, at 40 resamples and
    a tail of 0.025, is 0.025. The row is `differs`, and says the default is what the page
    would call enough. Run: a fit at 40 resamples warns of nothing and passes its checks.
11. `hard_designs` said its five designs judge sample size only; two of them do not.
12. `arithmetic` said terms under 1e-12 are left out, the comment's words. Measured over kernel
    concentrations from 1e-4 to 1e5: the first term left out is above 1e-12 from 0.0044 to 11,
    4.9e-10 at most. The row says the series is cut where its terms have fallen to about 1e-12,
    with that bound.
13. #180's body: the smoothing run is the package's code too, and occupancy's design that breaks
    an assumption besides closure is detection falling by pass under a fit with one p (detection
    that differs among sites is a goodness-of-fit scenario). Both sentences edited in the body.

Also from 1b's note on "did not grow": the spread, a pair's Monte Carlo error times the square
root of 1,000 surveys, averaged over the 25 pairs in range at 400 detections, is 0.02770,
0.02778, 0.02788 and 0.02797 at c of 1, 1.25, 1.5 and 2. The file now gives 2.77 and 2.79
points, and says the spread grew by 0.02 of a point.

**After the fixes.** 33 rows: aligned 11, differs 12, differs by design 1, no bearing 8, should
change 1. 57 page citations over 9 pages of Rethinking and 15 of BDA3. 2,906 prose words. The
check passes on each of the four models.

**The planted defects, expected before the run:** two cases more than Phase 4's run and no new
failure the check can report: 131 runs; 125 defects, 125 failed as expected; 70 failures the
check can report (66 calls and 4 reasons a quote fails), 68 seen red, 2 excused.

**Sentences reworded and guards patched in round 1** (the list the next round is given):
the `csvs_own` guard and its message; the header's pool shares, its sentence on constants and
its list of what it cannot see; the entry's comment on the four checks not run; the pattern's
row `recovery_no_gof`; the rows `estimate_inside`, `edge_truth`, `kernel_rule`, `peek_own_code`,
`resamples_in_designs`, `nboot_floor`, `estimator_no_model`, `smoothing_constant`, `bootstrap`,
`hard_designs`, `arithmetic`; in the prose, the sentences on what BDA3 grants any estimate, on
the spread, on times on a circle (twice), on Rethinking's warning, on the bootstrap in the two
books, on the floor of resamples, on a true overlap of 1 and the book's boundary, and the two
limits on the number pool and on top-level constants.

## Phase 6 (2026-12-31): the branch review, round 2

One reader, in clones of its own, given round 1's fixes as a diff of their own and asked to
review them first (`review-round2.md`). It ran the check on the four models, the planted
defects (the counts above, again) and each arm of the rebuilt guard taken out. Six findings,
all inside round 1's fixes, each reproduced here before its fix. So a quiet round cannot end
the loop: an enumeration does.

1. **The second anchors round 1 added held a constant's name and not its values.** A constant
   written over several lines was cited at its first line only, and the reader changed six
   values on other lines with the check passing. Rebuilt from the set, not widened: a script
   parses the estimator's three own files, takes every top-level assignment that is not a
   function with the lines it runs over, and asks that every line holding a value is a line a
   row cites. 9 constants, 29 such lines; 19 were not cited at round 1's commit (the script
   red, exit 1), none now (19 anchors more on six rows; this line first said 17 on four, which
   round 3's reader counted again). The header and the file's limit now
   say what is held: the lines cited, so a line added to a constant asks for no row, and the
   rule for a standard design, which is a setting, is named apart.
2. **"The rule read bias alone."** It reads the worst pair's Monte Carlo error at both of its
   steps (the code, read again). The three sentences now say it chose on bias and read the
   spread only as the Monte Carlo error of a mean.
3. **"What it has elsewhere under the name is another procedure"** was true of BDA3 p. 548 and
   written of the book: pp. 100 and 379 are exercises with the classical bootstrap (searched
   again here). The clause was reworded once in round 1 and is short of its source again, so it
   is cut with its citation, not reworded a third time. Its passages are the subject of #182,
   whose list gains p. 571.
4. **`kernel_rule` cited p. 505 for a yearly pattern that is on p. 506.** Both pages are cited,
   each for its own pattern.
5. **"Neither book has times of events on a circle"** was wider than its search a second time:
   a search for a day of the year finds Rethinking pp. 114 to 122, the day of first blossom
   over a thousand years, treated as a number on a line. The sentence is cut from "In brief"
   and from the row. The limit now gives the searches made and what they found, and says no
   passage that treats a time as circular was found. The passages, for the owner: BDA3 pp. 502
   and 505 to 510 (births by date: a weekly and a yearly pattern with a periodic covariance
   function); Rethinking pp. 114 to 122 (the day of first blossom); Rethinking pp. 435 and 441
   and BDA3 p. 397 (a time of day as a factor of two levels or of hours); Rethinking pp. 71 and
   174 (a circle on a circle, and "directional" of a graph).
6. **`hard_designs`: "one sharp peak"** of a design with two. The clause was reworded once in
   round 1, so it is cut.

**After the fixes.** 33 rows with the verdicts as after round 1; 57 page citations (two cut, two
added) over 10 pages of Rethinking and 15 of BDA3; 2,963 prose words. The check passes on each
of the four models. The planted defects are expected as before: 131 runs, 125 of 125.

**The mechanism**, as round 2's findings show it: a fix written from the finding's account of
one case and stated of the whole. One page of a book written as the book; one line of a
constant as the constant; a design's name as the design; a rule's aim as everything the rule
reads.

## Phase 6 (2026-12-31): the enumeration

Made after round 2's fixes, from the branch as committed: `planning/active/enumeration/` holds
the three scripts and `review-enumeration.md` the list, 172 units, each with what it rests on
and the round whose readers read it as it stands (read from git). The script computes every
number of a form the check does not read from its CSV and holds it to the file's words.

Making it found three things, each fixed before the list was written:

- The limit's sentence on BDA3's births by date cited p. 505 for the weekly and the yearly
  pattern, the defect round 2 found in the row and the fix left in its second copy. Each
  pattern is now cited at its page there too (58 page citations).
- "Treated as a number on a line", of Rethinking's day of first blossom, rested on later pages
  than the one cited. Page 114, read on the page, gives the record and its range, and the
  sentence now says that.
- The file's builder wrapped a line inside a page citation, which the check refuses; a
  citation is now kept on one line.

The margin of the smoothing's choice from the CSV's rounded cells is 0.576, by the rule's own
tie line (the best value's worst pair plus two of the larger of the two Monte Carlo errors); a
first expression here used the smaller error and gave 0.663.

## Phase 6 (2026-12-31): the branch review, round 3, the enumeration round

One reader, given the list and asked to break it (`review-round3.md`). It ran the check on the
four models and the planted defects at the list's commit (131 runs, 125 of 125, the same
counts), made the list again from its three scripts byte for byte, recomputed its last column
for every unit by another route, and found 11 of the 12 units written after round 2's read to
hold. Six findings, each reproduced here; three are inside round 2's fixes.

1. **"No passage that treats a time as circular was found in either book"**, the third wording
   of one sentence, is contradicted by BDA3 p. 506, which its own bullet cites: the yearly
   pattern takes the date modulo 365.25. By decision 5 the sentence is cut. The limit now
   gives the searches made (a time taken modulo its cycle among them) and what BDA3's model
   does, and the passages are #183, filed for it. That issue's sentence on BDA3 p. 508 was
   written from the reader's account and read here afterwards in a search's output: it holds
   (a day-of-year effect "using a periodic covariance function").
2. **"Four of the 45 pairs ... among them the pair furthest from its truth"** took its number
   and its superlative from two sets: the run made 45 pairs, and the rule chose on the 25 in
   range. Over the 45 the furthest pair at 400 detections is another, outside the range and
   no design. It stood from the first commit and no round had found it. The sentence, the row
   and #180's first bullet now say the designs are among the 25, and which two are furthest
   of those.
3. **#182's title and lead** still said four pages after round 2 added a fifth to its list.
4. **The list's holds read one copy of a number.** Rebuilt, not widened: every copy of a
   computed number must sit inside a phrase the script names, and the file may hold no
   other. Shown red in a scratch clone on the four changes the reader made (a row's 2.77, a
   copy of "low", 0.59, a row's 45). 0.59 is now computed from the bundle's unrounded values,
   and the run's surveys a pair are read from the code.
5. **Entries of the list** (thirteen, by round 4's reader's count, under seven heads) credited a reader with what its file does not say, or typed
   a number: corrected, and the credit for a page now says whether round 1b's reader read it
   against the sentence that stands or the one before. The pool share with both files is
   0.516 by the three readers (517 of 1,001) where these notes have 0.517, by another
   rounding; the header's 0.52 is either.
6. **Three of round 2's 19 anchors sat on rows that said nothing of their lines.** The rows now
   do (the run's 1,000 surveys a pair and its one seed; its range of 0.4 to 0.8). No anchor
   and no file of the check changed in round 3's fixes: only the research file.

The reader also gave the mechanism its fuller form (the list's head has it), and named three
things round 2's fixes wrote outside the list's five files; the list now has a section on them.

**After the fixes.** 171 units. 33 rows with the verdicts as before, 58 page citations, 2,996
prose words. The check passes on overlap; no file it reads but the research file changed.

## Phase 6 (2026-12-31): the branch review, round 4

One reader, on round 3's fixes alone (`review-round4.md`): the five units they rewrote, the
three issue bodies and the list's rebuilt holds. It ran the check on the four models, the
planted defects again (125 of 125) and 25 changes to the research file against the list's
script, 22 of which stopped it. Five findings, none of a wrong number, one inside round 3's fix:

1. The section's sentence on the two designs furthest from their truth named no number of
   detections and is true at 400 alone (at 100 and 200 one pair is furthest at both values).
   The row and the issue had the size; the section did not. The same of three sentences on
   the spread, which stood from rounds 1 and 2. Each now names 400 detections, and the list's
   phrase for each holds the size with the number.
2. #183's lead said the file says nothing of a time that wraps, where its limit says what
   BDA3's model does; its list was short of four pages, now named there as the reader's.
   #180's title said "only" where its body names the one design that is not.
3. The research file's header did not name #183. It does.
4. The list's head counted seven entries where the reader counts thirteen. The count is out.
5. Two entries called a number computed that was typed or read from code. Corrected.

Three sentences that only opened a paragraph were cut to keep the file under its 3,000 words
(2,995). 168 units. The check passes on overlap. Round 4's fixes changed the research file,
the list and three issue bodies, and no reader read them: said in the pull request.

**The review in all:** seven agents (a Plan review and six readers over four rounds), 19, 6, 6
and 5 findings, 36, each reproduced before its fix. Rounds 2 and 3 each found defects inside
the round before's fixes, so the loop ends on the enumeration: the 168 units of every line the
branch adds to the research files, the research README, the lessons file and `CLAUDE.md`.

## Phase 6 (2026-12-31): the logged runs, the diff and the scan

- **The planted defects**, from the tree as committed at `c565626`: 131 runs, `125 defects, 125
  failed as expected; ALL AS EXPECTED`, 70 failures the check can report, 68 seen red, the 2
  excused as before. 3 minutes on the M4 Max, load not read. Log
  `20261231_i56_bayesian_alignment_check_planted-defects.txt`.
- **The check**, the four models in one run, from the same tree: PASS. Log
  `20261231_i56_bayesian_alignment_check.txt`.
- Each log's md5 lines are the files' as committed (the check's two scripts and the page
  reader in the first, the four research files in the second).
- **Nothing a bundle or the suite reads moved:** the diff against `origin/main` over `R`,
  `tests`, `vignettes`, `inst`, `man`, `NAMESPACE`, `DESCRIPTION` and the three run scripts is
  empty, so no logged run, bundle or mutation table is owed, and the suite was not run.
- **`origin/main`** had not moved at the last fetch of the review; no merge was made.
- **The public scan** of the committed tree, with its terms from outside the repository, run
  on the branch and on `origin/main` side by side: 36 hits each, none added by the branch,
  with the plan's files and the first three rounds' files in the tree.
