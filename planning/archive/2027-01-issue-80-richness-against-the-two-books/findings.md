# Findings — Read richness and sample coverage against Statistical Rethinking and BDA3 (#80)

## Issue context

**If we do it:** every choice in `pk_fit_richness()` and `pk_sim_richness()` has a row and a verdict in `research/bayesian_alignment_richness.md`, and `data-raw/bayesian_alignment_check.R` holds them. **If we never do:** the review covers the pattern through occupancy and multi-scale occupancy, and the one fit in peek that sets part of its wrapped package's output aside on a measurement is unread against the two books.

## Problem

#18 read the pattern against *Statistical Rethinking* and *Bayesian Data Analysis* on single-season occupancy, and wrote a paragraph for richness that #14 was built to. #14 put the review of the estimator itself in its own issue (its plan gate, decision 17), as #39 does for multi-scale occupancy, #52 for removal and #56 for activity overlap.

What #14 measured that the review should read (`research/recovery.md`, "Richness and coverage"):

- **There is no model.** iNEXT's estimators are wrapped, with no likelihood, no design and no goodness-of-fit check: the convergence and goodness-of-fit rows are not run and say why. #18's paragraph says the nearest thing in the books is pooling the species' detection probabilities, and that counting species never seen is outside both.
- **The estimate is no lower bound.** The gate set a bar for a lower bound; a prototype showed the estimate above the truth from about 150 units, and the bar was withdrawn for the one a count is held to.
- **The interval is not the wrapped package's.** Richness's interval starts at the species observed, where iNEXT's starts above them wherever its estimate adds species, a choice made on measured coverage.
- **Sample coverage has no interval.** iNEXT's is built for the coverage surveys have on average, and was measured against a survey's own coverage before it was set aside.
- **The range of sizes was set by a rule written before its run**, read as written where it disagreed with the exploratory runs (a floor of 600 units).

## Proposed Solution

Add `richness` to `models` in `data-raw/bayesian_alignment_check.R`, write `research/bayesian_alignment_richness.md` in the shape #39 sets, with the rows the check then demands (every default of both exported functions, each element of `recovery_rule_richness`, the name of each check a fit comes back with), and re-run the check with its planted defects.

## Where to start

From the read of activity overlap (#56, merged 2026-12-31), the last read before this one:

- **Its archive:** `planning/archive/2026-12-issue-56-overlap-against-the-two-books/`. The README has what its four review rounds found and the wrong turns; `review-enumeration.md` shows the list that ended the review.
- **What its review kept finding:** a sentence written from another account of a fact (a finding, a search's snippet) and not from the fact, and a fact written twice and corrected in one place. #185 has seven lessons that are not in `research/lessons.md` yet.
- **The check has a setting this read needs.** `research/recovery_range.csv` and `research/recovery_range_theirs.csv` have no `model` column, so the entry names them in `csvs_own` for their numbers to count. Measure first the share of three-decimal values the pool then covers; overlap left one of its two files out on that measure.
- **A constant set at the top level of the model's file asks for no row by itself** (#186): `enumeration/constants_anchored.R` in the archive counts the ones no row cites.

## Decisions

- The review of this estimator is its own issue, not part of #14's pull request (#14's plan gate, decision 17).
- Its own pull request, after #69's: split from backlog move 4 at #69's gate (owner, 2026-11-25).
- One research file per model: `research/bayesian_alignment.md` stays the pattern, read on occupancy, and this read is `research/bayesian_alignment_richness.md` (owner, 2026-11-25, #69's gate).

Relates to #14, #18, #39, #52, #56, #69

Move 29 of `planning/backlog.md`: read batch 34 there before planning. After move 28 (#56).


## Exploration (2026-12-31, at `d7df1aa`, read-only)

The check on the four current models, one model at a time (no log is written for one model):

| model | rows | settings | page citations | numbers to three decimals | verdict |
|---|---|---|---|---|---|
| occupancy | 58 | 24 | 124 | 30 | PASS |
| multiscale | 36 | 30 | 57 | 17 | PASS |
| removal | 36 | 21 | 71 | 11 | PASS |
| overlap | 33 | 18 | 58 | 12 | PASS |

The settings the check's own rule finds for richness on the loaded package (a script outside the
repository that copies the body's loop over exports, the bar, the rule and the checks): 17.

- `pk_diag_boundary(distance)` 0.01, `pk_diag_gof(nsim)` 199, `pk_diag_gof(alpha)` 0.05
- `pk_fit_richness(level)` 0.95, `pk_sim_richness(n_visit)` 1, `pk_sim_richness(psi)` 1
- `recovery_bar[bias]` 0.02, `recovery_bar[coverage]` 0.9
- `recovery_rule_richness[units_low]` 600, `[units_high]` 2000, `[visits]` 1
- checks: `optimiser`, `hessian`, `standard_errors`, `coverage`, `seen_twice`, `gof`

The small fit used (seed 1, `pk_sim_richness(20, 40, p = c(rep(0.4, 5), rep(0.03, 15)))`) comes
back with those six checks: the three convergence rows and `gof` not run, `coverage` and
`seen_twice` passing.

Tripwires, counted as the body counts them (code lines, comments left out):

- `aic`: 3 lines over richness's ten files under `R/`, two in `R/fit-object.R` and one in
  `R/pk_fit_richness.R` (`vcov = NULL, loglik = NA_real_, aic = NA_real_,`); 1 over the three
  files that are richness's alone
- `penal|prior|occuPEN`: 0 over the ten, 0 over the three
- `c.?hat`: 1 over the ten (the line of `R/pk_diag_gof.R` that prints it), 0 over the three

The number pool, as the body builds it (magnitudes rounded to three decimals, of the 1,001
values from 0.000 to 1.000):

| pool | share covered |
|---|---|
| richness's rows of the five CSVs alone | 0.083 |
| richness's rows and the pattern's | 0.189 |
| `recovery_range.csv` alone (640 numeric cells) | 0.146 |
| `recovery_range_theirs.csv` alone (27 numeric cells) | 0.017 |
| the pool with `recovery_range.csv` | 0.277 |
| the pool with `recovery_range_theirs.csv` | 0.196 |
| the pool with both | 0.280 |

Richness has rows in `recovery.csv` (26) and `recovery_flags.csv` (91) and none in the other
three. Neither range file has a `model` column.

The constants richness's own files set at their top level, by parsing each file with the last
read's rule (every line of a constant holds a value but one of brackets, braces and commas alone,
or a comment; a line that opens a call counts):

| constant | file | lines | lines that hold a value |
|---|---|---|---|
| `richness_inext` | `R/pk_fit_richness.R` | 154 | 1 |
| `richness_floor` | `R/pk_fit_richness.R` | 178 | 1 |
| `recovery_spread_richness` | `R/recovery-richness.R` | 14 to 31 | 14 |
| `recovery_range_richness` | `R/recovery-richness.R` | 69 to 76 | 7 |
| `recovery_rule_richness` | `R/recovery-richness.R` | 134 | 1 |

What #14's merge (`b899acc`) changed in code every model shares, from its diff against its first
parent: `R/recovery.R` (`recovery_scales`, the `"point"` arm and the refusal of an unknown scale
in `recovery_meets_bar()`, `recovery_no_gof` gaining richness, richness's `recovery_sources`);
`R/utils.R` (`check_backend()` gains `version`); help text only in `R/fit-object.R` and
`R/pk_diag_sample.R`; `data-raw/recovery_run.R` (iNEXT's version printed and recorded, and the
bar's words for an estimate with no interval).

The planted-defects runner's last log (`data-raw/logs/bayesian_alignment/20261231_i56_bayesian_alignment_check_planted-defects.txt`)
ends: 70 failures the check can report (66 `bad()` calls and 4 reasons a quote fails), 68 seen
red; 125 defects, 125 failed as expected. The last commits to the check's four files are #56's.

Other branches on origin that edit files this plan edits: `177-backlog-move-25-two-questions-the-reads`
and `65-consolidate-research-recovery-md-one-sec`, neither with an open pull request. #177's
body holds three decisions open at its park and no answer.

Word counts by `wc -w`, tables included: `research/lessons.md` 3,107; the overlap file 5,913.

Installed packages, by the stale-install check: peek 0.9.0 where 0.11.1 is released (the check
loads the source tree); cred 0.17.0, current; iNEXT 3.0.2.

## The Plan review (2026-12-31), and the probes of its findings

The review is in `review-plan.md`. What was run here before a finding was folded:

- `list(` is a whole line of `R/recovery-richness.R` five times (lines 20, 47, 114, 160, 187), so
  line 20, one of the 24 lines the constants' script counts, cannot be an anchor.
- `data-raw/recovery_run.R` reads iNEXT's version at lines 67 and 269 with no guard, and line 81
  prints the bar's words for an estimate with no interval.
- The pattern's rows `bar` (a 95% interval covering in at least 0.90 of fits) and `bar_coverage`
  (a missing interval is a miss) say nothing of an estimate held to its bias alone.
- `research/references.md` says the pattern left three topics to the detection literature and has
  a row "species never seen"; 12 rows of `research/references.csv` are anchored in that file; the
  pattern file's limits point there.
- BDA3, read by `pdftotext` at the printed page plus 10: p. 349, ch. 13's exercises, exercise 5,
  "Estimating the number of unseen species", which runs onto p. 350 (118 species observed only
  once, 74 twice, 496 observed in all); p. 233, ch. 8's exercises, exercise 11,
  "Capture-recapture"; p. 80, exercise 6, "Binomial with unknown probability and sample size".
  P. 59, ch. 2's exercises, exercise 10, "Discrete sample spaces": the number of cable cars
  estimated from one car's number.
- The pool's share for each model with the pattern's rows: occupancy 0.132, multi-scale 0.196,
  removal 0.164, overlap 0.158 and 0.176 with its interval file, richness 0.189. The values of
  `recovery_range_theirs.csv` from 0 to 1 that are in no other pool of richness's, the range
  file included: 0.730, 0.780, 0.902.
- The backlog has a research file over the 3,000-word line gain no net length (its batches on
  the readers), and #185 says the last read's seven lessons were kept out of the file.
- `vignettes/richness.Rmd`, lines 314 to 321: three things the estimate takes as given, the third
  that the species are told apart correctly and the community does not change while the survey
  runs; the help of `pk_fit_richness()` has the first two.
- In `tests/testthat/test-recovery-richness.R` the line holding the `coverage` flag to 0 is at
  lines 43, 72, 148 and 163.

## Phase 1 (2027-01-01 UTC): the denominator, shown red

Resumed on the M4 Max from the parked baseline `c28d306`; `origin/main` had not moved from
`d7df1aa`, so no plan file changed and the plan stands. The issue's body has no answers
subsection and the plan no open decision.

### What the last read's lessons change here

From #185's seven, the archive README of the read before this one and its closing list
(`planning/archive/2026-12-issue-56-overlap-against-the-two-books/`):

1. **A correction is written from the thing.** Each row's sentence about the code is written
   after a run of the code (Phase 3's second box), each sentence about a book with its page
   open, and a fix to a finding starts from the line, page or cell again, not from the finding.
2. **A fact with several copies is corrected at every copy.** Before a count or a page is
   changed, a grep for it in digits and in words over `research/`, `CLAUDE.md` and the check;
   the copies of the sentence on species never seen are listed before one is touched.
3. **A hold on a number covers every copy of it.** The closing list's script counts a number's
   tokens in the file and needs each inside a named phrase.
4. **A hold on a number also holds what it is of.** The phrase held carries the size, spread or
   design with the number.
5. **A superlative and a count come from one population.** A sentence with "least", "most",
   "largest" or "furthest" names the rows it was taken over (the eight sizes of one spread, the
   13 designs), and the count beside it is of the same rows.
6. **An anchor on a constant's line sits on a row that says something of that line**, and every
   value line is counted by parsing (decision 10): the anchors are placed while the rows are
   written, not added after a count.
7. **A "read by round N" cell is written by round N**, and an issue's sentences are run on
   their pages before it is filed.

From the archive README's wrong turns: a sentence that says a book has nothing of a thing is
the kind that was found wider than its search three times, so each such sentence here is
either written as what the searches found, with the families, or cut; and a comment in the
code is not evidence for the sentence written from it.

### The state the branch starts from

`Rscript data-raw/bayesian_alignment_check.R <model>`, one model at a time, at `c28d306`, the
tree as committed: each PASS.

| model | file's md5 | rows | settings | page citations | numbers |
|---|---|---|---|---|---|
| occupancy | `44819587f922242d481c6e44f247f94a` | 58 | 24 | 124 | 30 |
| multiscale | `9f925d1387c4c1b0f8bb37b7dd97860c` | 36 | 30 | 57 | 17 |
| removal | `63ffb97effd4859e914fe91fb09d80c3` | 36 | 21 | 71 | 11 |
| overlap | `de34a3ccae6daa3c4c36a7644a9a2831` | 33 | 18 | 58 | 12 |

The pool's shares, measured again (0.189, 0.277, 0.196, 0.280, with 640 and 27 numeric cells
in the two range files), by this script, run from the package root:

    csvs <- c("recovery.csv", "recovery_flags.csv", "recovery_gof.csv", "recovery_starts.csv", "recovery_states.csv")
    cells <- function(f, models = NULL) {
      d <- utils::read.csv(file.path("research", f), stringsAsFactors = FALSE)
      if (!is.null(models)) d <- d[d$model %in% models, , drop = FALSE]
      v <- unlist(d[vapply(d, is.numeric, logical(1))], use.names = FALSE)
      v[is.finite(v)]
    }
    grid <- round(seq(0, 1, by = 0.001), 3)
    share <- function(v) round(mean(grid %in% unique(round(abs(v), 3))), 3)
    base <- unlist(lapply(csvs, cells, models = c("richness", "occupancy")))
    range_v <- cells("recovery_range.csv")
    theirs_v <- cells("recovery_range_theirs.csv")
    share(base); share(c(base, range_v)); share(c(base, theirs_v)); share(c(base, range_v, theirs_v))

### The planted defects at the baseline

`python3 data-raw/bayesian_alignment_mutate.py` at `c28d306` (started 2027-01-01T01:54:55Z;
"the working tree is as committed"; the check's md5 `1763004aa98340d017c29405b7aeb37a`, its
body's `5755a99f79da767616de33750906a065`). Its last lines:

    failures the check can report: 70 (66 `bad()` calls and 4 reasons a quote fails); 68 seen red in a case
    125 defects, 125 failed as expected; ALL AS EXPECTED

131 runs (lines that begin "as expected"), as read before the run: 131 runs, 125 defects, 68
of 70.

### The failing test

`"richness"` added last to `models`, with an entry `reviews$richness` that has its `file`,
`n_quotes` and `n_pages` at 0, a `tiny_fit` and nothing else, and a stub
`research/bayesian_alignment_richness.md` holding only the three headings the check reads.
`Rscript data-raw/bayesian_alignment_check.R richness` then ends `FAILED: 23 problems`, the
23 predicted, and `settings: 17 asked of the package`:

- 17 lines "the code has the setting ... and no row owns it": `pk_diag_boundary(distance)`
  (0.01), `pk_diag_gof(nsim)` (199), `pk_diag_gof(alpha)` (0.05), `pk_fit_richness(level)`
  (0.95), `pk_sim_richness(n_visit)` (1), `pk_sim_richness(psi)` (1), `recovery_bar[bias]`
  (0.02), `recovery_bar[coverage]` (0.9), `recovery_rule_richness[units_low]` (600),
  `[units_high]` (2000), `[visits]` (1), and the checks `optimiser`, `hessian`,
  `standard_errors`, `coverage`, `seen_twice`, `gof`
- "no page of Rethinking is cited" and "no page of BDA3 is cited" (2)
- "The pages read: 0 lines for Rethinking, not one" and the same for BDA3 (2)
- "no number to three or more decimals was found" (1)
- "the pattern's choice aic: 1 lines of this model's own files match /aic/, and its row was
  written against none of them: R/pk_fit_richness.R: vcov = NULL, loglik = NA_real_, aic =
  NA_real_," (1)

## Phase 2 (2027-01-01 UTC): the passages, each on its page

**How the pages were found.** `cred::crd_pdf_ext_txt()` on each PDF, one table of 1,286 pages
(609 of Rethinking, 677 of BDA3) kept outside the repository; each page passed through `clean()`
of `data-raw/pages_read.R`, its lines joined, with line-end hyphens both joined and kept; a
regular expression over every page, case ignored. The printed page is the PDF's page less 16
(Rethinking) and 10 (BDA3). Each page below was then read in the extracted text of its printed
page, in a window round the words that found it.

**The searches shown on known hits first.** `unseen species|frequency properties` finds BDA3
pp. 349 and 350 (the exercise), 92 and 96 (and 98, 176, 535, and the references and index).
`capture|recapture` finds BDA3 p. 233; `binomial.{0,40}unknown` finds BDA3 p. 80. The plan's
fourth known hit, BDA3 p. 59, is found by none of the plan's words: its exercise says "you wish
to estimate n". A family was added for it, `estimate n\b|estimating n\b|how many|number of
(species|classes|animals|individuals|fish|words|types|taxa)`, which finds it.

### What each page says

BDA3:

- ch. 1, p. 4: two kinds of estimands, "potentially observable quantities, such as future
  observations of a process", and "quantities that are not directly observable, that is,
  parameters".
- ch. 2, p. 33: "In addition to point summaries, it is nearly always important to report
  posterior uncertainty."
- ch. 2, p. 59, exercise 10: N cable cars numbered from 1 to N, one seen, numbered 203;
  "You wish to estimate N", by a prior on N and its posterior.
- ch. 3, p. 80, exercise 6: data modelled as binomial "with both N and θ unknown"; setting a
  prior on them "is difficult, partly because of the discreteness of N"; a hierarchical
  approach gives N a Poisson distribution.
- ch. 4, p. 84: a normal approximation set up for the logarithm of a scale, "which has the
  virtue of restricting σ to positive values"; at an interior mode the information matrix is
  positive definite.
- ch. 4, p. 89: an underidentified model, a flat likelihood; the data "supply no information"
  about a nonidentified parameter, and the only solution is to recognise the problem and
  gather further information.
- ch. 4, p. 91: for "any parameter that is constrained to be positive", "the normal
  approximation will admit the possibility of the parameter being negative", a point farther
  in the tail as n grows; and the methods of frequentist statistics as a way to evaluate
  inferences, "their operating characteristics", "embedded in a sequence of repeated samples".
- ch. 4, p. 92: "the large-sample frequency properties of any estimate can be evaluated,
  without consideration of whether the estimate was derived from a Bayesian analysis";
  consistency and asymptotic unbiasedness defined.
- ch. 4, p. 94: unbiasedness "is reasonable in the limit of large samples" and "otherwise is
  potentially misleading"; "minimizing bias will often lead to counterproductive increases in
  variance".
- ch. 4, p. 95: the interval that is empty 5% of the time and the whole line otherwise covers
  in 95% of samples; "coverage alone is not a sufficient basis on which to form reasonable
  inferences".
- ch. 4, p. 96: methods "that avoid complete probability models"; "Without a specified
  probability model, it is difficult to see how to test the assumptions underlying a
  particular nonparametric method."; "we find it more satisfactory to construct a joint
  probability distribution and check it against the data (as in Chapter 6) than to construct
  an estimator and evaluate its frequency properties"; such methods are "useful to us as tools
  for data summary and description".
- ch. 5, p. 115: "we are not forced to choose between complete pooling and none at all".
- ch. 6, p. 145: replicated data, "the data we would see tomorrow if the experiment that
  produced y today were replicated with the same model and the same value of θ".
- ch. 6, p. 150: test quantities made from patterns noticed; the worry of tests "chosen by
  inspection of the data", for which the book makes no adjustment.
- ch. 6, p. 151: the goal is "to quantify the discrepancies between data and model", not to
  ask whether the data come from the model.
- ch. 8, p. 199: "a sample survey with unknown population size, one can assign parameters to
  the unknown quantities".
- ch. 8, p. 201: "we distinguish between two kinds of estimands: finite-population quantities
  and superpopulation quantities"; finite-population estimands "are unobserved but often
  observable, and so sometimes may be called predictable".
- ch. 8, p. 202: with every unit observed the finite-population quantities "would be known
  exactly, but there would still be some uncertainty in superpopulation inferences", which
  are "statements about the infinity of unobserved values".
- ch. 8, p. 210: cluster sampling: the units are divided into clusters, a sample of clusters
  is drawn, then units within each.
- ch. 8, p. 211: "The general principle of modeling for cluster sampling is to include a
  parameter for each level of clustering."
- ch. 8, p. 233, exercise 11: capture-recapture, "N, the number of fish in a certain pond",
  100 tagged, then 20 tagged of 90 caught; "assuming that all fish are sampled independently
  and with equal probability, give the posterior distribution for N"; part (d) has 5 of the 20
  tags uncertain.
- ch. 10, p. 267: a quantity estimated from S draws is known to a Monte Carlo error; a share
  near 0.5 to 5% from 100 draws.
- ch. 10, p. 270: debugging with fake data: pick a true value, simulate, infer, compare ("there
  should be a 50% probability that its 50% posterior interval contains the truth"); formally
  "averaged over many values of the 'true' θ", in practice useful "with just a single
  reasonable choice".
- ch. 13, p. 349, exercise 5, "Estimating the number of unseen species": the number of times
  an animal of species i is caught is Poisson with its own rate, the rates are given a gamma
  distribution with a hyperprior, and "The only observed data are y_k, the number of species
  observed exactly k times".
- ch. 13, p. 350, the same exercise: 118 species observed once, 74 twice, 496 in all and 3,266
  animals; the likelihood is written "ignoring unseen species"; (d) asks for "an estimate and
  approximate 95% posterior interval for the number of additional species that would be
  observed if 10,000 more animals were caught", (e) for posterior predictive checks, (f) for
  the sensitivity of (d) to each assumption. It asks for the species a further catch would
  add, with an interval, and not for the number in the community.
- ch. 16, p. 420: a group left out of an analysis for "ambiguities in classifications"; "even
  a small rate of misclassifications could cause large distortions in the estimates for that
  group", a rare one.
- ch. 18, p. 450: missing at random, missing completely at random, and when the mechanism is
  ignorable.

Rethinking:

- ch. 1, p. 2: "to measure ... the number of species in the Amazon, we must use models".
- ch. 1, p. 8: of a claimed sighting of a species thought extinct, "There are mistaken
  confirmations (false positives) and mistaken disconfirmations (false negatives)."
- ch. 3, p. 56: "It is not easy to defend the choice of 95% (5%), outside of pleas to
  convention."
- ch. 3, p. 58: "you don't have to choose a point estimate. It's hardly ever necessary and
  often harmful. It discards information."
- ch. 3, p. 61: simulating under a known model "and then attempt to recover the values of the
  parameters the data were simulated under" (software validation), and to "evaluate whether
  the research design can be effective".
- ch. 4, p. 97: p-hacking is "the practice of adjusting the model and the data to achieve a
  desired result"; "when the model is adjusted in light of the observed data, then p-values no
  longer retain their original meaning".
- ch. 4, p. 107: a prediction interval "for actual heights, not just the average height",
  which takes in the spread of an observation about the average as well.
- ch. 6, p. 161: the selection-distortion effect: selecting on two things makes them
  correlated among the selected.
- ch. 7, p. 213: training deviance always improves with a parameter; out-of-sample deviance
  gets worse past the data-generating model.
- ch. 10, p. 319: "In p-hacking, many justifiable analyses are tried, and the one that attains
  statistical significance is reported. In sensitivity analysis, many justifiable analyses are
  tried, and all of them are described."
- ch. 11, p. 346: the Poisson "allows us to model binomial events for which the number of
  trials N is unknown or uncountably large".
- ch. 12, p. 373: a beta-binomial "uses the beta distribution to estimate and anticipate that
  heterogeneity" across rows; p. 374: such models "try to account for unobserved heterogeneity
  in probabilities and rates".
- ch. 13, p. 408: complete pooling assumes "the population of ponds is invariant"; no pooling
  that "each pond tells us nothing about any other pond".
- ch. 15, p. 499: complete case analysis "throws away data. But it can also produce bias";
  "the absence of an observation of a species is a subtle kind of observation. It could mean
  the species isn't there. Or it could mean it is there but you didn't see it."
- ch. 15, p. 521: a presence recorded with error: each house given a probability that a cat
  is there, as "weights for averaging over our uncertainty".
- ch. 15, p. 524, exercise 15H7: a total the recorder does not remember, "so you will have to
  assign a prior distribution for the total number of spins and then marginalize over the
  unknown total".
- ch. 17, p. 555: "Pre-plan your research together with the statistical analysis."; "If you
  must change the plan, that's fine. But document the changes and justify them."

### Word families searched over both books whole

Pages, with the references and indexes left out of the counts' reading; a family with many
hits was read in its saved output by the words round each hit.

| family | Rethinking | BDA3 | what the hits are |
|---|---|---|---|
| `unseen\|never observed\|never seen\|not observed\|unobserved species\|undetected` | pp. 3, 34, 477, 536, 549 | pp. 4, 134, 220, 223, 349, 350, 432, 450, 459, 558 | BDA3 pp. 349 to 350 are the exercise on unseen species; the rest are a parameter or a variable not observed, none a count of things not seen |
| `species` | 41 pages | pp. 349, 350, 537 to 539 | Rethinking: p. 2 (the number of species in the Amazon needs a model), p. 8 (a sighting doubted), p. 236 (an exercise on the entropy of five species' shares), p. 499 (absence as a subtle observation), and species as the cases of regressions; BDA3 537 to 539 are a clustering example (iris species) |
| `population size\|capture\|recapture\|unknown n\b\|binomial.{0,40}unknown` | `recapture`: none; `population size` as a covariate or a state of a model | pp. 80, 199, 233 | above; Rethinking's population sizes are the tools data, the king's islands and the lynx and hare |
| `estimate n\b\|how many\|number of (species\|...)\|richness\|diversity` | pp. 2, 346, 524 bear | pp. 59, 80, 233, 349 | above; `richness` in neither book; `diversity` of languages and of applications in Rethinking |
| `truncat\|zero-truncated\|good-turing\|turing\|\brare\b` | none that bears | p. 536 (a truncated Poisson prior on a number of components) | no zero-truncated count of things seen |
| `lower bound\|upper bound\|conservative estimate\|underestimat` | none of an estimate that is a bound | pp. 536, 537, 552 (an upper bound on a number of clusters, a setting) | no estimator derived as a bound on a count |
| `superpopulation\|finite.population` | none | pp. 200 to 216 and ch. 15 | above |
| `cluster sampl\|clustered` | pp. 15, 401 (clustered data and multilevel models) | pp. 210 to 213, 233 | above |
| `point estimate\|point summar` | pp. 58 to 61 | 45 pages | Rethinking p. 58 and BDA3 p. 33 above |
| `one-sided\|constrained to be positive\|truncated normal` | none | pp. 91, 95, 130, 174 | p. 91 above |
| `misclassif\|misidentif\|mislabel` | none (p. 8 has "mistaken confirmations") | p. 420 | above |
| `predictive interval\|prediction interval\|potentially observable\|predictable` | pp. 107 to 109 | pp. 4, 58 to 60, 82, 201 | above |
| `sample coverage\|coverage of the sample\|completeness` | none | none that bears | sample coverage, the estimate's second quantity, is in neither book by these words |
| `dichotomi\|discard(s\|ed\|ing)? (information\|data)\|throw(s\|n\|ing)? away` | pp. 58, 64, 499, 505 | pp. 407, 451 | a point estimate and a dropped case discard information; nothing on a count cut to 0 and 1 |
| `unequal (catchab\|probab)\|catchab\|heterogeneity` | pp. 356, 370 to 375 | pp. 212, 233, 234 (unequal probabilities of selection) | Rethinking pp. 373 and 374 above |
| `pre-?regist\|pre-?plan\|document the changes\|garden of forking\|stopping rule` | p. 555 for a plan | none | above |

### Which of the pattern's 58 rows hold here

- **Made again in richness's own code (12):** `interval_level`, `interval_missing` (no interval
  where iNEXT's standard error or upper end is not finite), `aic` (set to `NA`),
  `sample_checks`, `sim_truth`, `standard_rule`, `estimand_parameter`, `missing_visit` (a
  missing cell refused), `visits_independent` (what the estimate takes as given), `recovery_live`,
  `recovery_false_alarm`, `hard_case_measured`.
- **Made in shared code, and read on a richness fit or its logged run (15):**
  `diag_pass_fail`, `diag_with_every_fit`, `bar`, `bar_count`, `bar_mean_error`,
  `bar_coverage`, `bar_mc_error`, `bar_errors_left_out`, `bar_among_the_rest`, `bar_refuses`,
  `recovery_logged`, `recovery_no_gof`, `checks_no_optimiser`, `boundary_reads_headline`,
  `interval_follows_parameter`. Run (the probe below): a fit has six rows, each with value,
  limit and pass; `boundary` gives no row; `predict()` refuses; the convergence rows are not
  run with the fit's reason; a run's `coverage` row has scale `point`, a coverage of 0 and
  meets the bar; the bundle has no table of the check's power and its fingerprint no
  statistic. **Two do not hold of it as worded:** `bar` has every standard design held to a
  coverage of 0.90, and `bar_coverage` has a missing interval as a miss, where a `point` row
  has a coverage of 0 that the bar does not read. Both are corrected in Phase 3.
- **Made in shared code, with nothing to read on a richness fit (4):** `optimiser_code`,
  `hessian_limit`, `se_finite` (their rows are there and not run), `boundary_limit` (no row).
- **Nothing to hold, since there is no likelihood, search, covariate or unseen state (27):**
  `interval_wald_logit`, `se_delta`, `interval_coefficient`, `estimate_at_mean`,
  `likelihood_no_prior`, `two_starts`, `start_from_data`, `search_form`, the seven
  goodness-of-fit rows (`gof_statistic`, `gof_simulate_plugin`, `gof_keeps_missing`,
  `gof_refit`, `gof_p_value`, `gof_alpha`, `gof_chat`), `recovery_gof_off`, `covariate_place`,
  `design_from_kept_data`, `offset_refused`, `missing_covariate`, `state_summed_out`,
  `no_site_state`, `no_false_positive`, `closure_case`, `heterogeneity_case`,
  `falling_p_case`, `no_pooling`.

What #14 put into shared code that no pattern row says (decision 2): the bar for an estimate
with no interval and the refusal of an unknown scale (`R/recovery.R`), and the version a
wrapped package is asked for (`R/utils.R`). Each gets a row in the pattern file. A row has
one file, so the lines of `data-raw/recovery_run.R` that print the bar's words and read the
packages' versions cannot be anchors of those rows: they go on the pattern's `recovery_logged`,
whose file that is, with a sentence that says them. That differs from the plan's words
("anchored also at the line of `data-raw/recovery_run.R`"), which a row of one file cannot do.

### The order of #14's commits, for what was written before what

`git log --reverse -S<text>` for each, author and commit dates equal:

| commit | date (-07:00) | what it first holds |
|---|---|---|
| `98996f9d` | 2026-11-22 23:32 | `richness_floor <- c(coverage = 0.9, ...)`, the fit as first planned, with iNEXT's intervals |
| `35f5d532` | 23:35 | the prototype, continued |
| `1d3f7d51` | 23:57 | the plan after the prototype: decisions 19 to 24 |
| `e3aa2292` | 2026-11-23 07:33 | the range rule in the plan, "before any run of it" |
| `8fe98559` | 07:34 | the interval from the species observed; coverage with no interval |
| `28c52eda` | 07:39 | `recovery_range_richness`, `recovery_range_choose()`, the spreads, the seed 20261127, the scale `"point"` |
| `155998ab` | 07:47 | `research/recovery_range.csv` first written: the run chose 600 to 2,000 |
| `e5f34834` | 07:49 | `recovery_rule_richness` at 600 and 2,000, twelve designs, the sample check's second row as it is now |
| `bc10cc61` | 08:03 | the range run again on the final code |
| `3b706511` | 08:08 | the designs run live; `repeat_few` added |
| `530058f0` | 08:37 | the range run with iNEXT's own two intervals measured |
| `115ab9c1` | 10:19 | richness's rows of `research/recovery.csv` |

So the rule and its seed are in code before the file of its run; the designs are in code after
that file and before their recovery run, but for `repeat_few`; the floors of the sample check
are in the first commit of the fit, before any range run, and its second row changed in the
commit after the range run's file. **What the order does not say, and #14's archived plan
does:** the range rule came after a prototype and after exploratory runs. The prototype (1,000
surveys of each design first written, plain R and iNEXT) ran before decisions 19 and 20, which
withdrew the bound's bar and set the range to be chosen by a rule; the first rule for a
standard design (one visit, at least 60 units, an expected coverage of at least 0.9) was
replaced then, after the prototype showed the mean 17% low at 60 units. That `many_rare` met
every part of the first rule was found from the designs' facts before any fit; the rule itself
was replaced after the prototype's fits. So this plan's words "a first rule replaced before
any fit" were wrong, and the row is written from the archive: the range rule was written
before its run, with exploratory results for the same sizes already seen, and read as written
where it disagreed with them.

### The fit, the simulator and the shared code, run (Phase 3's claims about the code)

A script kept outside the repository, run on the source tree at `7218b49` with iNEXT 3.0.2:

- `pk_fit_richness()` on the check's small survey (seed 1): richness 18.047, standard error
  3.577, interval 15 to 33.886; coverage 0.952446 with `NA` standard error and interval; six
  checks (`optimiser`, `hessian`, `standard_errors` not run with the fit's reason; `coverage`
  and `seen_twice` passing; `gof` not run with the estimator's reason). `loglik` and `aic`
  `NA`, `vcov` `NULL`, no row of coefficients, `states` empty; `predict()` refuses ("has no
  parameter with a design"); `pk_diag_boundary()` gives no row; `pk_diag_gof(fit, nsim = 0)`
  says "not run (nsim = 0)".
- The three forms on small surveys of 10 units, each at levels 0.5, 0.95 and 0.99:

  | survey | observed | estimate | fit's interval at 0.5, 0.95, 0.99 | iNEXT's lower end at 0.5, 0.95, 0.99 | `seen_twice` |
  |---|---|---|---|---|---|
  | none in exactly one unit | 6 | 6 | 6 to 6.794, 7.501, 7.839 | 6.052, 6.000, 6.000 | passes |
  | one in exactly one, none in exactly two | 5 | 5 | 5 to 5.951, 6.721, 7.090 | 5.142, 5.000, 5.000 | passes |
  | three in exactly one, none in exactly two | 6 | 8.7 | 6 to 11.586, 28.324, 49.355 | 7.305, 6.327, 6.168 | fails |
  | three in exactly one, two in exactly two | 7 | 9.025 | 7 to 11.242, 24.366, 41.115 | 7.967, 7.236, 7.120 | passes |

  So `level` moves the upper end alone; the lower end is the species observed at every level;
  iNEXT's own lower end is above the species observed wherever the estimate adds species, and
  at the species observed or above them where it adds none (above at 0.5, at them at 0.95 and
  0.99).
- `iNEXT::ChaoRichness()` returns `Observed`, `Estimator`, `Est_s.e.`, `95% Lower`,
  `95% Upper`; the fit reads the first, second, third and fifth by position.
- A logical matrix and a matrix with a row of zeros added give the same estimates. Refused,
  each with its message: a missing value, one unit, no detection, a value of 2, a data frame.
  Every species in every unit (5 species, 6 units): richness 5, standard error 0.107, interval
  5 to 5.223, coverage 1, `seen_twice` 0 and passing.
- A fit with no interval: of 4,000 small random surveys (from `set.seed(2)`, each with a
  number of units drawn from 3 to 8, a number of species drawn from 2 to 6, and for each species
  the number of units that detected it drawn evenly from 1 to the units, with replacement) 16 had
  richness with `NA` standard error, lower and upper, each with no species in exactly one
  unit (for one, 3 units and incidences 3, 2, 2, 3, 2, 3: estimate 6).
- `pk_sim_richness()`: defaults `n_visit = 1`, `psi = 1`; a species with `p = 0` is not in
  `truth$richness`; with 3 visits to 5 sites the matrix has 15 columns; 1e5 species over 1e5
  sites is refused as more cells than a matrix holds; with no species detectable `richness`
  is 0 and `coverage` `NA`.
- Shared code: 40 surveys of `six_hundred` give a summary with scales `count` and `point`, a
  coverage of 0 on the `point` row, both rows meeting the bar, flags with `NA` shares for the
  four checks not run; a scale of `share` is refused ("a scale the bar does not know");
  `check_backend("iNEXT", "99.0.0")` refuses with both versions named.
- In the range run's file no cell has a fit with no interval (`no_interval` is 0 in all 32);
  iNEXT's own interval held the truth in 0.6105 to 0.913 of the camera spread's surveys over
  the eight sizes and the fit's in 0.865 to 0.9735.

The issues the last read filed, read here: #179 (overlap's help), #180 (designs on patterns the
tuning saw; none breaks what is taken as given), #181 (a fit between 50 and 400 detections),
#182, #183, #186. #177's body has three decisions open at its park and no answer, and no pull
request is open on any branch, so decision 6's second arm holds: the file's limits say the
pattern's `bar_refuses` keeps its verdict until that answer.

## Phase 3 (2027-01-01 UTC): the issues, the pattern's rows, the file and the entry

`origin/main` is where it was and no pull request is open, so nothing of move 25 or move 26
was merged in; #177 holds no answer.

### Issues filed (decision 7), each sentence run or read first

Drafts kept outside the repository, then filed in this repository with the label the last
read's issues carry:

- **#187**, `visits_independent`, should change: the help of `pk_fit_richness()` states two of
  the three things the article says the estimate takes as given. Run for it: one detection
  added as a species not otherwise observed takes the check's small survey (15 observed, 5 in
  exactly one unit, 4 in exactly two) from 18.047 to 20.387 species and its upper end from
  33.886 to 40.306. A grep of both help pages for "told apart", "does not change" and
  "identif" finds nothing.
- **#188**, a question: a fit can pass both checks while its estimate is half the community.
  Its table is from `research/recovery.csv` and `research/recovery_flags.csv`: the mean among
  fits that pass both is the truth plus `bias_rest` (`many_rare` 14.3, `few_units` 12.1,
  `sixty` 23.9, `second_survey` 55.8, each below the mean over all fits: 15.1, 15.7, 24.5,
  56.0), and `coverage_rest` is 0.441, 0.290, 0.839 and 0.881. The mean error among the
  flagged fits of a standard design is `(bias - (1 - share) * bias_rest) / share`: 5.9, 1.7
  and 1.3 species above 30 at 600, 1,000 and 2,000 units, where the rest are 0.9, 0.5 and 0.02
  above.
- **#189**, a question: no design has units of two kinds, a species misnamed or a community
  that changes; two of the thirteen break the independence of units.

Not filed, each a decision of this read: the flags inside the range are not held to the
pattern's 0.05, since the fits `seen_twice` flags there are further from the truth than the
rest, so the row is not a false alarm rate (said in the row); a fit whose interval is the
normal one no paper gives says so in its help and carries the two counts that tell which form
was used (said in the row); and that any model's logged run reads iNEXT's version is said on
the pattern's `recovery_logged`, with no issue, since the logged run is made on the machine a
bundle names with every suggested package, and reads unmarked's version for richness the same
way.

### The pattern's rows (decision 2)

Two rows added to `research/bayesian_alignment.md`, neither under a name any model's entry has:
`bar_point` (`R/recovery.R`: the scales, the arm that holds a `point` to its bias alone, the
refusal of an unknown scale; `differs by design`, on the owner's decision 20 of #14) and
`backend_version` (`R/utils.R`: the version a wrapped package is asked for; `no bearing`).
`recovery_logged` gained a sentence and four anchors in `data-raw/recovery_run.R` (the versions
printed, the bar's words, the two versions the bundle records). `bar` and `bar_coverage` each
gained a sentence for an estimate with no interval. The copies of the count, found by a grep for
it in digits and in words over `research/`, `CLAUDE.md`, `README.md`, `data-raw/` and
`vignettes/`: "Fifty-eight choices" in the pattern's brief, now sixty; "Four differences are
decisions on the record", now five, with the fifth named; the header's line of rows added; the
pattern's `n_pages`, 124 to 125 for the one citation `bar_point` makes, of a page already
listed; `research/README.md`'s 58 (Phase 5); and the overlap file's "Of the pattern's 58 rows",
now 60, with both new rows among those shared with nothing to read on an overlap fit (five
became seven: no overlap row is on the scale `point`, and overlap calls `check_backend()`
nowhere). `research/references.md`'s six rows `outside the books` are still six. The check on
the pattern: 60 rows, aligned 34, differs 9, differs by design 5, no bearing 6, outside the
books 6, 125 citations, PASS.

### The copies of the sentence on species never seen

The sentence is #18's, kept in #14's body as that read's paragraph "as it stood". Where it is
pointed to: the pattern file's "The models" (the bodies of #11 to #14), which now says the
sentence does not stand and where the pages are; and `research/references.md`, whose section on
the rows and topics outside the two books now says one of the three topics is in them, with no
change to its table, so the anchors of `research/references.csv` stand. #14's body is a closed
issue's record of what was said, and is not edited. The references test, run from the source
tree after the edit (`devtools::test(filter = "references")`): 295 passes, no failure, no skip.

### The two range files, shown red (decision 3)

`planning/active/enumeration/numbers_pools.R` lists which pool holds each number the file
writes to three or more decimals. Only `recovery_range.csv` holds 0.6105, 0.865, 0.9735 and
0.1042; only `recovery_range_theirs.csv` holds 0.780; so each file stays in `csvs_own`. Red, on
a copy of the check with the setting changed: with neither file the check fails on those five;
with the range file alone, on 0.780; with the smaller file alone, on the other four. Two
numbers are in no pool, 0.9215 and 0.775, from the bundle of the run of a visit against a site:
they are in `numbers_other` with their producer. The other two of that run, 0.956 and 0.905,
are in the pool by other cells, which the entry's comment says.

Each model's pool as a share of the three-decimal values, measured here: occupancy 0.132,
multi-scale 0.196, removal 0.164, overlap 0.158 and 0.176 with its file, richness 0.189 and
0.280 with its two. The check's header gained those shares and no limit.

### The constants (decision 10)

`planning/active/enumeration/constants_anchored.R`, the last read's script changed for
richness's three files, its entry and the one line excused: 5 constants, 24 lines that hold a
value, 23 cited, and `R/recovery-richness.R:20 list(` excused. Red on a copy of the entry with
the anchor of the range run's seed taken out: 2 not cited, exit 1.

### The file as first whole

36 rows: 12 under the pattern's names, 24 its own; aligned 16, differs 8, differs by design 3,
no bearing 8, should change 1. Five quotes and 77 page citations over 12 pages of Rethinking
and 22 of BDA3. 21 numbers to three or more decimals. 2,968 prose words by the research check
(the first draft had 3,577). `settings: 17`, as predicted. The check passes on each of the
five models, one at a time.

Prose words of the other research files this branch changes, by the research check, against
`origin/main`: the pattern file 4,921 from 4,865, over its line before and after; the overlap
file 3,000 from 2,995, at its line and not over (its paragraph on the pattern's rows was
reworded to carry the new count); `research/references.md` 2,127 from 2,061.

## Phase 4 (2027-01-01 UTC): the planted defects

Expected, written before the run, from the baseline run (131 runs, 125 defects, 68 of 70
failures seen red) and what this branch adds: richness is a fifth model, named last, so the
runner adds a run of its own file, which must pass, and a defect for each of its two pins: 134
runs and 127 defects. The check's body gained no failure, so 70 it can report (66 `bad()` calls
and 4 reasons a quote fails) and 68 seen red, the same 2 excused. The fixture writes a row for
each of the pattern's `choices`, so the two new pattern rows are in it with no edit. The
runner's only change is its docstring, which said one model's entry names a file of its own
run and now says where the five cases of that setting are planted.

The run, from the tree as committed at `0407938` (started 2027-01-01T02:25:26Z, exit 0): 134
runs, "127 defects, 127 failed as expected; ALL AS EXPECTED", and "failures the check can
report: 70 (66 `bad()` calls and 4 reasons a quote fails); 68 seen red in a case". Each count
is the one written above before the run.

## Carried from the session's summary (2027-01-01 UTC)

Measured for this read and in no other committed file:

- Each of the camera spread's 30 shares is a whole number of units over 565 to 3 decimals, and
  each of the second spread's 62 a whole number over 1,255 (run on `recovery_spread_richness`).
  The research file's limit on this was cut for length; its row `spread_published` says the
  shares are a published survey's, which rests on #14's archived plan.
- A richness fit leaves `.Random.seed` as it was (row `recovery_live`).
- In each of the range run's 32 cells `cover + upper_below` is 1 and `no_interval` is 0: every
  miss of the reported interval is an upper end below the truth (rows `interval_level`,
  `interval_missing`). At round 1 of the review the research file said it nowhere, and this
  note said the row `interval_level` did; the row says it from round 1's fixes.
- The floor's margins at 600 units: 3.53 Monte Carlo errors on the mean and 9.96 on the
  interval; at 400 units `off + 2 * off_mcse` is 0.0524, 0.46 of an error past the bar's 0.05
  (row `range_rule`: "half an error short", "3.5 errors inside").
- The spread with many rare species at 600 units is 0.10417 of its truth above it, and inside
  only at 2,000 (row `designs_on_chosen_cells`).
- `tests/testthat/test-utils.R` holds `richness_inext` to DESCRIPTION's floor for iNEXT (row
  `inext_version`).

An open point, not filed: #14's commit of the range rule as code and the commit of the first
file of its run are eight minutes apart by their dates. "Before" in the row `range_rule`
rests on the order of the commits and on #14's archived plan, which says no exploratory run
used the run's seed, and not on time elapsed. The file's limits say so.

## Phase 5 (2027-01-01 UTC): the places that name it

- `research/README.md`: a row for the new file, and the pattern's count at 60. Each alignment
  file's count in the index against its table (rows that open with a backticked name): 60, 36,
  36, 33, 36.
- `CLAUDE.md`, above the marker: the check's list of models gains richness, "the five built so
  far".
- The other copies of a count this branch changes, by a grep of `research/`, `CLAUDE.md` and
  the check's files for the count in digits and words and for "four models": none left.
  `research/references.md`'s count of rows `outside the books` is the pattern's six, unchanged.
- `data-raw/logs/bayesian_alignment/README.md`: no log of this branch is named for one
  question, so no edit.
- `lintr` on `data-raw/bayesian_alignment_check.R`, `origin/main`'s copy against the branch's,
  each linted alone with the repository's `.lintr`: 1 lint on each side, the same linter on the
  same source line (a line over 120 characters), so the branch adds none. The runner is Python
  and the other files changed are Markdown.
- Word counts: under Phase 3, "The file as first whole".

## Phase 6, round 1 of the review (2027-01-01 UTC)

Two readers, each in a clone named `peek` at `16f6129`: `review-round1.md` (code, cells and
commits; 10 findings) and `review-round1b.md` (every cited page read whole; 3 findings). Each
was reproduced before its fix: the pages by reading BDA3 pp. 211, 349 and 350; the code by
running the reader's command (an estimate of 5.237 from five species observed with one in
exactly one unit and two in exactly two; iNEXT's lower end at the species observed at a level
of 0.5); the cells in `research/recovery.csv`, `research/recovery_range.csv` and the units
bundle; the order of changes in #14's archived plan and findings.

What was wrong, by kind:

- **A sentence wider than its source (8).** An iNEXT interval "wholly above the truth" for
  every survey that found every species, true only where the estimate still adds one; "nothing
  where none, or one alone, was detected in exactly one", which dropped the condition on those
  detected in exactly two; "three changes" on a record that has more; "the first designs
  missed a count's bar" where it was the bar set at the gate, a lower bound's, by its coverage;
  iNEXT's lower end "at a level of 0.5 starts above" the species observed, true of two surveys
  run and not in general; "two detections in a unit count as one" of a fit that refuses a 2;
  the book's exercise read as on "data of the kind this estimate uses", where its data count
  animals caught; and the exercise read as the book's "answer" that "ends" in a check, where it
  gives the model and asks the reader for the interval, the check and then the sensitivity.
- **A number of another quantity (1).** A root mean square error offered for "the estimates
  lie further apart"; the spread is the bundle's `sd` (6.0 and 11.3 against 4.7 and 6.7), now
  given beside it.
- **A number with its population left out (2).** The mean with many rare species is of the
  60-unit design, which the two sentences now say; "16 of 4,000" is of one way of drawing small
  surveys, now recorded above with its seed, and the row says the count moves with it.
- **A verdict its page does not carry (1).** `unit_is_visit` was `aligned` on BDA3 p. 211, whose
  principle is a parameter for each level of clustering; a site as the unit is still one
  level. The row is `differs`, so the tally is aligned 15, differs 9.
- **A note of this file that said a row says what it did not (1).** Corrected above, and the
  row `interval_level` now carries the fact.

Each fix was written from the code, the cell, the page or the archive. The copies of the
exercise's account were found by a grep for "exercise" and "answer" over the research files:
the brief, the section, the rows `unseen_counted` and `gof_none`, and `research/references.md`.
The research index's row had neither word ("where the books do count what was never seen"),
and was found by reading the index's row for this file. A closed list ("The other passages found are each") was opened, since the
pages reader found one more passage of the same kind (BDA3 pp. 227-228, a count of weighings
given a prior), which changes no verdict.

Sentences reworded and guards patched at round 1, for the next round's reader: the brief's
sentence on BDA3's exercise; the section on counting what was never seen (its account of the
exercise, and "Other passages found"); the section on the interval ("where the estimate still
adds one"); the section on the range (its first sentence and the record's changes); the
section on the checks ("and 60 units"); rows `unseen_counted`, `gof_none`, `interval_level`,
`interval_none_added`, `interval_missing`, `sample_checks`, `unit_is_visit`, `incidence_only`;
`research/references.md`'s paragraph; the research index's row. Shortened for the file's
length, with no change in what they say: "What this is not", the sentence under "The
questions, one at a time", and the first of the limits. No guard was patched.

## Phase 6, round 2 of the review (2027-01-01 UTC)

One reader, in a clone named `peek` at `f6f42de`: `review-round2.md`, 4 findings, each
reproduced before its fix. Two are inside round 1's fixes, so the review ends on the list
(`review-enumeration.md`) and not on a clean round.

- **Inside round 1's fix: the root mean square error (`unit_is_visit`).** Round 1 found it
  offered for the spread; the fix kept it as "further from the truth", which holds by that
  column alone: with 15 sites the bundle's mean is 29.06 of 30 with a site as the unit against
  24.13 with a visit. Found short twice, the clause is cut; the standard deviation stays.
- **Inside round 1's fix: iNEXT's interval "wholly above the truth".** Narrowed at round 1 to
  surveys where the estimate still adds a species, it fails where iNEXT's rounding to 3 decimals
  puts its lower end at the species observed (the reader's survey: 28 observed, an estimate of
  28.02, a lower end of 28). Found short twice, the clause is cut. The sentence before it, and
  the row `interval_from_observed`, now say the interval starts above the species observed
  "before iNEXT rounds it": by the paper's formula, which the package's tests write out, the
  lower end is the species observed plus a positive share of what the estimate adds, and
  `enumeration_facts.R` holds the reader's survey to both.
- **A copy a fix left: the brief.** `unit_is_visit` became `differs` at round 1 and the brief
  still had "measured both ways" under what stands, with nothing under where it differs. The
  first now says the assumption is measured, and the second that sites visited again are fitted
  at one level where the book would model each.
- **This file's account of round 1.** Its counts by kind came to 12 for 13 findings (one item
  folded two), it said a grep found the research index's row, which had neither word, and its
  list of reworded sentences left out three shortened for length. Corrected above.

Sentences reworded at round 2: the brief's "The one assumption a design breaks" and its new
sentence on sites visited again; the section on the interval's second sentence; rows
`interval_from_observed` and `unit_is_visit`. The mechanism both inside-a-fix findings share: a
fix that kept a number or a clause and changed only the words round it, so the new words were
again wider than the cell or the run behind them. The remedy taken: cut what was found short
twice, and hold what is left by a run or a cell in the list's scripts.

## Phase 6, round 3 of the review: the mechanism and the list (2027-01-01 UTC)

One reader, in a clone named `peek` at `295c07c`: `review-round3.md`, 12 findings, none a bug.
It named the mechanism, walked every place it reaches to its source, read round 2's five fixes
(each holds), and audited the list (`review-enumeration.md`) and its scripts. Each finding was
reproduced before its fix.

**The mechanism**, in the reader's words shortened: a sentence about what the estimate, the
wrapped package or a run does was written from a probe (a few surveys, one column, a comment)
and given the reach of the whole population; each fix then edited the words round the same
probe and did not go back to what defines the thing; and the list repeated it one level up,
pinning a number to its producer and then saying "held" of the words round it.

In the research file (4):

- Row `wrapped_package` and the section beside it said the first form's standard error and
  upper end are written out in the tests "from the papers' formulas". The tests' variance is
  iNEXT's own arrangement, and a test asserts it lies between Chao's by the units' factor and by
  its square. Rounds 1 and 2 had held the row to the test file's comments. Written again from
  the tests' code and that assertion.
- Row `interval_none_added` had the help's words, "short" and "a little above the species
  observed", which hold of some surveys: 30 species each detected in two of 200 units and five
  in twenty give an interval of 35 to 43.5 with both checks passing (run here). The row now
  gives the centre's formula from the tests' code and says what the help says.
- Row `interval_from_observed` said the estimate is not a whole number; it is wherever no
  species is added (an estimate of 5, run here). Written again.
- The limits said the list holds the numbers of fewer than three decimals. It computes those
  it names. Narrowed, and the list's head says which.

In a file the branch does not change (1): the fit's help still has two sentences on iNEXT's
interval that hold of some surveys and not of all (an interval "wholly above the truth", which
iNEXT's rounding breaks where little is added; "short"). Nothing under `R/` changes here
(decision 4), so both are in #187's body by an edit, with a run for each, and the rows
`interval_from_observed` and `interval_none_added` say what the help says. The first draft of
that sentence in the row misread the help, which has the condition "where iNEXT's estimate
adds species"; it was written again from the help's lines before it was committed.

In the list and its scripts (8; one of them, on the numbers held to no words, is the limit above seen from the list's side, so 12 findings in all):

- The splitter joined two sentences where the second opens "iNEXT" in lower case; it splits
  there now, the list has 191 units, and the script stops on a unit that may hold two.
- `stage()` read a row by its third cell, so a verdict changed alone kept its reader; it reads
  the whole row now.
- `prov()` wrote "read again by me" for every page of every unit written after round 1, from
  the unit's round and no record. It now credits a page to round 1b's reader only where the
  words that cite it are word for word those that reader read, to a read of mine only where one
  is recorded (BDA3 pp. 211, 349 and 350 at round 1; BDA3 p. 233 here, printed whole for "Other
  passages found": a fisherman's count of the fish in a pond from a tagged catch, given a prior),
  and stops the run otherwise.
- Numbers the script computed and held to no words, and counts in words it did not hold, now
  have a phrase each (19 phrases), and the phrases that hold a number carry the sizes, the
  spread, the designs and the check it is of.
- "wherever the estimate adds any, before iNEXT rounds it" rested on counts of the rounded
  lower end on draws that could not reach the case. It rests now on iNEXT's source, where both
  branches that add give the species observed plus the species added over the exponential of a
  finite number (its lines printed here), on a sweep of the papers' form in both forms of the
  estimate made here (2,716 of 2,716 above the species observed, each iNEXT's to its 3
  decimals, 329 in the second form), and on the reader's own of iNEXT with its rounding taken
  out (26,768 of 26,768).
- Three entries rested on the test file's comments and one credited round 1's reader with what
  its file does not say; each now rests on the tests' code, the rows of
  `research/references.csv`, or the article's own list, read here.
- A list of names the script never read stood under a comment that said the pattern's rows were
  sorted there. The sorting is typed in the script now, held to the pattern's 60 rows each once,
  and the 12, 17, 4 and 27 (and the overlap file's 11, 14, 7 and 28) are counted from it.
- The first script took its base from `origin/main`, which in a clone of a checkout is the
  checkout's own `main`. It takes `BASE=` now, prints the base, and the list's head names it.

Sentences reworded at round 3: the section "Can an estimate with no model be judged at all?",
its sentence on the second derivation; rows `wrapped_package`, `interval_from_observed`,
`interval_none_added`; the limit on the numbers the check does not hold; "What this is not",
shortened for length (its clause on the two rows this read added is said under "Which of the
pattern's rows hold here?").

## Phase 6, round 4 of the review (2027-01-01 UTC)

One reader, in a clone named `peek` at `2b52f48`: `review-round4.md`, 9 findings, none a bug,
all but one inside round 3's fixes. The rebuilt guard stopped on each of the ten changes round
3 had found passing, and `stage()` and `prov()` on the commits made to try them. Each finding
was reproduced before its fix. The loop ends here on the list, not on a clean round: the
units written in these fixes are marked in the list as read by no one, and rest on their
entries.

- **Row `wrapped_package` and the section beside it.** "Both forms of coverage from the
  papers' formulas" holds of one: the tests' coverage where no species is in exactly two units
  is iNEXT's arrangement, and `research/references.csv` has a row for the other form alone.
  "Their variance" reached coverage, which has none. Written again: which is a paper's is what
  has a row of the references file.
- **"between Chao's (1987) by the units' factor and by its square".** True (the reader read the
  paper), and in the repository it rests on the test's comment. The row now says what the
  test's line asserts, without the paper's name.
- **Row `interval_none_added`, "and not otherwise".** Found short a second time (99 species
  each in fifty of 200 units and one in two: 100 to 100.8). Cut.
- **#187's new section** said the article has the hedged form; it has both. It said the width
  grows with the species detected in two or three units, which iNEXT's own interval does not
  always do. Edited, and the copies of the three sentences in files this branch does not
  change are named there for the fix: the article, `research/recovery.md`, `CLAUDE.md`'s line
  on iNEXT's interval, the header of `data-raw/richness_range.R`, the comment above
  `richness_core()`, and the header comment of the tests.
- **The list's head** said every number and count the summary names is held at every copy. A
  phrase of `WORDS` is held once. The head now says what `said()` holds, what a phrase holds,
  and that other words rest on their entry and the readers. Eight more phrases are held (the
  counts of designs and spreads in words, "do run higher", "further from the truth"), and four
  entries now carry what their rows say.
- **`prov()`** credited a page in its table of reads whenever the words changed, and cut a
  clause at a colon or a semicolon. A read is now credited only where the clause is word for
  word the one in the commit written from that read, and the clause is the whole sentence up
  to the citation.
- **The summary's count of phrases** put the sorting's ten among the 19 of `WORDS`; they are
  counted apart now, the overlap entry's 11 names are held to be rows of the pattern, and the
  28 is counted from the table.
- **This file's account of round 3** had "(7)" over eight items. Corrected above.

The review in all: four rounds, five readers, 38 findings (10 and 3, 4, 12, 9), none a bug in
code, since the branch changes none: each was a sentence, an entry or a guard saying more than
its source.
