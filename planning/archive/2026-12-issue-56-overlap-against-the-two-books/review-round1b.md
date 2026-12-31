# Review round 1b: the research file's claims (#56)

One reviewer, 2026-12-31, on the branch at `b4050e3`, in a clone of its own named `peek`. This
part of the round reads `research/bayesian_alignment_overlap.md` sentence by sentence against the
code run, the printed pages, the CSV cells, the order of the commits and the four issues. The
check's machinery is another reviewer's.

## Checklist read

- `code-check-python.md`: in full (11 headings).
- `code-check.md`: the prose of all 14 headings under "Mechanisms", table rows skipped; and in
  full "Documentation Staleness", "An assertion that matches an interpolated value cannot see the
  claim around it", "Extracted PDF text carries corrupted glyphs, and a tolerant parser turns them
  into wrong numbers". 22 of 39 headings not read past the index.
- `code-check-r.md`: "Numeric routines that err at their edge, and `round()`", "A test from n
  random resamples cannot report a p below 1/n, so a 0 is not "< 0.001"", "A `data-raw/` script
  must load the source tree, not the installed package". 139 of 142 not read past the index.
- `code-check-shell.md`: "Git plumbing calls whose default answers a different question", "`git
  diff a..b` compares TIPS; a change on `a` shows up as the branch's". 77 of 79 not read past the
  index.
- `code-check-spatial.md`: none of 103 read past the index (the diff has no spatial code).
- index, diff and changed files read from file.

## How each kind of sentence was checked

- **The code:** R scripts kept outside the repository, run on the clone's source
  (`pkgload::load_all(".")`): fits at 2, 49, 50, 51, 400, 1,000 and 5,000 detections, equal and
  unequal either side of 50; levels 0.5, 0.8, 0.9, 0.95, 0.975, 0.99 and 0.999 at one resample
  under the floor and at it; the same data twice at 10, 49, 50 and 400 detections; the simulator
  at one detection, three and four peaks and seven concentrations; the nine designs against the
  rule; and the design `identical` made again from the logged run's seed, all 2,000 surveys
  (106 s), which gave the logged row to the last digit (mean 0.93277, 7 intervals holding 1).
  `devtools::test(filter = "pk_fit_overlap")` in the clone: 23 tests, 175 expectations, none
  failed, errored or skipped. The check on overlap in the clone: PASS, 18 settings.
- **The books:** both PDFs' text by page (`pdftotext -layout`, the printed page the PDF's page
  less 16 and 10), each of the 23 cited pages read whole. The search was shown first on two known
  hits (`frequency properties`: BDA3 pp. 92, 96, 98, 176, 535; `pre-plan`: Rethinking p. 555).
- **The numbers:** each traced to its cell, below.
- **Before and after:** `git log --reverse -S`, the run logs' own first lines, and the baseline
  commit of issue 13's plan (`728c7324`).
- Private text: the diff's 1,642 added lines were searched for home paths, host names, ports,
  env files, credential words and mail addresses: none. Private repository names were not
  searched: this reviewer has no list of them.
- Not done: the planted-defects runner, the live recovery tests of the other eight designs, and
  cred's own extraction of the PDFs.

## Findings

- **[bug]** `research/bayesian_alignment_overlap.md:191` (`estimate_inside`) — "An estimate or an
  end of an interval that the arithmetic puts a rounding past 0 or 1 is held there ... A matter of
  floating point." True of the estimate; not of an interval's end. `overlap_inside()` also holds
  the moved interval's ends, and the move carries them past 0 or 1 by far more than a rounding.
  Measured, the same data given as both species, 200 resamples: the upper end before it is held
  is 1.196 at 10 detections, 1.079 at 49, 1.093 at 50 and 1.026 at 400, each reported as 1. In
  the logged run's design `identical`, made again from its seed, the 7 intervals of 2,000 that
  hold 1 are exactly the 7 whose upper end was held: before the hold they were 1.0004 to 1.0054,
  with no resample above 0.975 and no estimate above 0.976. So the 0.0035 that rows `edge_truth`
  and line 126 quote is a count of ends held at 1, and the hold is not floating point there. The
  package's own test says so ("the interval's ends are held at 0 and at 1 in a fit",
  `tests/testthat/test-pk_fit_overlap.R:294`, which asserts the moved end is below 0 and above 1
  before it is held). The row reads as written from the comment at `R/pk_fit_overlap.R:382`,
  which is about the estimate. The verdict `no bearing` rests on that sentence.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" ; code-check.md "A guard that fails toward pass"

- **[fragile]** `research/bayesian_alignment_overlap.md:58` and `:180` (`kernel_rule`) — "Neither
  book has data on a circle." The limit at line 227 bounds this to four words searched; the two
  flat sentences do not. A fifth word finds a passage: `periodic` is on BDA3 pp. 502 and 505 to
  509 (ch. 21, the birthdays example), where the number of births by date is modelled with a
  "weekly quasi-periodic pattern" and a "yearly smooth seasonal pattern", each a Gaussian process
  with a periodic covariance function, exp(-2 sin^2(pi (t - t') / period) / l^2), which is the von
  Mises shape in the difference of two times. It is counts by day of the week and of the year,
  not times of events on a circle, so the sentence may stand reworded; as written it says more
  than the search behind it, and the nearest thing either book has to a pattern over a cycle, a
  model of one, is not named in the row that sets a kernel estimate against BDA3's models.
  Searched besides, with no further passage: `directional|angular|radians|on a circle|unit
  circle`, `diel|circadian|nocturnal|diurnal|activity pattern`, `trigonometric|fourier|cosine`
  (Rethinking pp. 71 and 191, epicycles as a Fourier series), `hour of day|clock time`. The first
  family's five pages reproduce (Rethinking pp. 264, 435, 441; BDA3 pp. 256, 397), and neither
  book has "parametric bootstrap".
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[fragile]** `research/bayesian_alignment_overlap.md:174` (`peek_own_code`) — "A second
  implementation as a check on the first is not a question of the books'." It is one BDA3 takes
  up: "we recommend also programming the gradient numerically (using finite differences of the
  log-posterior density) as a check on the programming of the analytic gradients. If the two
  subroutines do not return identical results to several decimal places, there is likely a
  mistake somewhere" (BDA3 p. 301, ch. 12), again in a worked example (BDA3 p. 306) and an
  exercise, "check that the two programs give the same result" (BDA3 p. 309). The read's findings
  list no word family searched for this sentence. The verdict `no bearing` rests on it.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[fragile]** `research/bayesian_alignment_overlap.md:190` (`resamples_in_designs`) — "How many
  resamples a recovery run can afford is not the books' question", verdict `no bearing`. The row
  four above it (`nboot_floor`) cites BDA3 p. 267 as "the book's rule for simulation", and that
  page's section is headed "How many simulation draws are needed?": it sets a 95% interval from
  200 draws beside one from 10,000 and finds them "no different" in practice, which is the
  comparison this row makes (200 against 999), there of draws from a posterior. The file's own
  citation argues against the verdict.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[fragile]** `research/bayesian_alignment_overlap.md:34`, `:71` and `:173`
  (`estimator_no_model`) — "the frequency properties of any estimate can be evaluated", "that can
  be asked of any estimate whatever its derivation", "which is what the bar does". The page's
  sentence is of large samples: "the large-sample frequency properties of any estimate can be
  evaluated, without consideration of whether the estimate was derived from a Bayesian analysis"
  (BDA3 p. 92), and what follows it defines consistency, asymptotic unbiasedness and asymptotic
  efficiency. The bar is a mean error and a coverage at 400 detections. The same book, on a page
  this file cites for another sentence, says of the bar's first half: "the principle of
  unbiasedness is reasonable in the limit of large samples (see page 92) but otherwise is
  potentially misleading" (BDA3 p. 94). The three sentences drop "large-sample", and "That
  evaluation is the bar" (line 72) then says more than the page. The read's own notes quote the
  page with the words in.
  - **Rule:** code-check.md "A proxy is not the property"

- **[fragile]** `research/bayesian_alignment_overlap.md:85` and `:181` (`smoothing_constant`) —
  "A constant set on simulated bias to reach a result is an adjustment in light of results
  (Rethinking ch. 4, p. 97)." The page's warning is of a model "adjusted in light of the observed
  data" and of priors chosen "conditional on the observed sample", and its box is headed "Prior
  predictive simulation and p-hacking": the procedure it sets against p-hacking is to choose
  "conditional on pre-data knowledge", "judging our priors against general facts, not the
  sample". The constant was set on surveys simulated from known patterns and on no observed
  sample, which is nearer the side of the page the book recommends than the side it warns of.
  Neither sentence says the page is about the observed data. The row's verdict `differs` has BDA3
  p. 94 beside it; this citation is the one that reads past its page.
  - **Rule:** code-check.md "A proxy is not the property"

- **[fragile]** `research/bayesian_alignment_overlap.md:111` and `:185` (`bootstrap`) —
  "Rethinking calls resampling a device, an assumption about what other data would look like
  (Rethinking ch. 1, p. 11)." The page's resampling is the frequentist's imagined repetition of
  the measurement ("premised on imaginary resampling of data ... This resampling is never done"),
  the sampling distribution, not a redraw of the data in hand; Rethinking has the word bootstrap
  once, as an idiom (p. 478). In a row about the bootstrap the sentence reads as the book's view
  of it, and does not say it is of something else.
  - **Rule:** code-check.md "A proxy is not the property"

- **[fragile]** `research/bayesian_alignment_overlap.md:110` and `:185` (`bootstrap`) — BDA3
  "reads it elsewhere as weights on the observed points", "with a Bayesian reading as weights on
  the observed points (BDA3 ch. 23, p. 548)". The page defines another procedure, the Bayesian
  bootstrap, as the limit of a Dirichlet process posterior ("discrete distributions supported at
  the observed data points with Dirichlet distributed weights"), and has one clause on the one
  this fit uses: "Compared with the classical bootstrap, the Bayesian bootstrap leads to
  smoothing of the weights." It gives no reading of the classical bootstrap. #182's bullet for
  the same page has it right.
  - **Rule:** code-check.md "A proxy is not the property"

- **[fragile]** `research/bayesian_alignment_overlap.md:129` and `:192` (`edge_truth`) — "the
  usual approximations need not hold even in the limit (BDA3 ch. 4, p. 90)". The page: "If θ0 is
  on the boundary of the parameter space, then the Taylor series expansion must be truncated in
  some directions, and the normal distribution will not necessarily be appropriate, even in the
  limit", of the normal approximation to a posterior under a model. The sentence widens one
  approximation to "the usual approximations" and does not say it is a posterior's; the pattern
  file cites the same page for the normal approximation by name.
  - **Rule:** code-check.md "A proxy is not the property"

- **[fragile]** `research/bayesian_alignment_overlap.md:122` and `:186` (`nboot_floor`, verdict
  `aligned`) — the floor "is the book's rule of enough draws for the quantity read from them (BDA3
  ch. 10, p. 267)". The principle is on the page ("enough draws S so that quantities of interest
  can be estimated with reasonable accuracy"); the floor's value is not what the page calls
  enough. The page has 100 draws for most summaries, says "more simulation draws are needed" for
  the probability of rare events, and gives the error of an estimated share as the square root of
  p(1 - p) / S. At the floor, 40 resamples and a tail of 0.025, that error is 0.025: as large as
  the tail, and each end is read between the first and second of 40 ordered resamples. Run: the
  floor is 4, 10, 20, 40, 80, 200 and 2,000 at levels 0.5 to 0.999, one resample a tail at each.
  The default of 999 and the designs' 200 are what the page would call enough; the row is about
  the floor.
  - **Rule:** code-check.md "A proxy is not the property"

- **[fragile]** `research/bayesian_alignment_overlap.md:193` (`hard_designs`) — "these judge
  sample size only", of the five hard designs the row's first sentence says "change the number
  of detections, the sharpness of a peak and how alike the patterns are". The members: `few` (25
  and 25), `hundred` (100 and 100), `two_hundred` (200 and 200) change the number; `sharp_peaks`
  (400 and 400, concentration 30) and `identical` (400 and 400, one pattern twice) do not. "Only"
  is false of two of five by the row's own words.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[fragile]** `research/bayesian_alignment_overlap.md:201` (`arithmetic`) — "a trigonometric
  series with the terms under 1e-12 left out". Measured over kernel concentrations from 1e-4 to
  1e5 with the package's own `overlap_terms()` and `overlap_a()`: the first term left out is
  above 1e-12 for concentrations from 0.004 to about 16 (up to 9e-10 near 0.07, and 2e-12 to
  3e-12 from 6 to 16) and again from about 1,400 up (to 1.7e-12 at 1e5); it is under 1e-12
  between about 17 and 1,000. The fits run here had concentrations of 5 to 60, on both sides of
  that. The sentence is the comment's at
  `R/pk_fit_overlap.R:275`, which states an approximation as a bound. Nothing an estimate shows
  moves; the sentence is not what the code does at every concentration.
  - **Rule:** code-check.md "A guard that fails toward pass"

- **[fragile]** issue #180, "## Problem", first bullet — "The surveys are new (another seed, the
  package's own code, 2,000 a design)". The smoothing run is the package's own code too:
  `data-raw/overlap_smoothing.R` loads the source tree and calls its `pk_sim_overlap()`,
  `overlap_basis()` and `overlap_estimate()` (lines 41, 52, 53, 77 to 79). What differs is the
  seed, the number of surveys and that a design's fit goes through `pk_fit_overlap()` with its
  bootstrap. Second bullet: "Occupancy has a design with closure broken and one with detection
  that differs among sites": occupancy's 12 designs in `research/recovery_designs.csv` have
  `closure` and none with detection that differs among sites; that is a scenario of the
  goodness-of-fit run (`research/recovery_gof.csv`, `differs`), which measures how often the
  check rejects and not what the estimate does. The research file's row words it as the pattern
  does and is not affected. An issue's earlier revisions are public, so both are worth one edit.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

## What held

**The code.** The estimator is the small-sample one wherever the scarcer species has fewer than
50 detections and the other from 50, at every pair of sizes tried; each species' count has its
own row; no other row can fail (four are `NA`, and `pk_diag_boundary()` gives none). `se` is the
resamples' standard deviation. With no resamples there is no `se` and no interval. The
goodness-of-fit row gives the estimator's reason, and `pk_diag_gof(fit, nsim = 0)` says none was
asked for. `predict()` refuses. `loglik` and `aic` are `NA`. The same data twice gave 1 less about
1e-14 at most, and exactly 1 at 50. A time of 2π is kept; a missing one, an infinite one and one
outside 0 to 2π are refused; a vector wholly below 1 is warned of, and one holding exactly 1 is
not. The simulator takes one detection (and the fit refuses it), three and four peaks, a
concentration of 1e5, and refuses 2e5 and 1e6; no argument has a default. All nine designs draw
200 resamples; `sharp_peaks` is outside the rule on overlap and on concentration, `identical` on
overlap, the three small ones on detections. The live seed (20261123) is not the logged run's
(20261115), and one generator serves the surveys and the resamples. The pattern file's two new
rows and two new sentences hold of the code they anchor (`R/pk_diag_convergence.R`,
`R/pk_diag_boundary.R`, `R/fit-object.R`, `R/recovery.R`; `research/recovery_gof.csv` has no row
of overlap or richness).

**The numbers.** All from the files at `b4050e3`.

| in the file | from | expression, evaluated |
|---|---|---|
| 0.933, 0.0035 | `recovery.csv`, `identical` | mean 0.93277; coverage 0.0035 (7 of 2,000, made again here) |
| 0.043, 0.024 | `recovery.csv`, `hundred`, `two_hundred` | bias -0.04287, -0.02361; `recovery_flags.csv` `any` 0 for both |
| 0.018, 0.9145, every fit flagged | `recovery.csv`, `recovery_flags.csv`, `few` | bias 0.01833; coverage 0.9145; `any` 1 |
| 0.908; 0.908 to 0.930 | `recovery_interval.csv`, `moved`, 200 resamples | 0.9155, 0.93, 0.908, 0.9185 |
| 0.8865, 0.8885 | `recovery_interval.csv`, `basic` | `unequal`, `one_two_peaks` |
| 1.2 above; 1.9 and 1.6 below | same rows | (0.908 - 0.90) / 0.00646 = 1.24; (0.90 - 0.8865) / 0.00709 = 1.90; (0.90 - 0.8885) / 0.00704 = 1.63 |
| 0.934 against 0.9155 | `recovery_interval.csv`, `one_two_peaks`, `moved` | 999 resamples, 1,000 surveys, drawn after the others from the one seed; 200 resamples |
| 0.59, and 0.58 from the rounded cells | the smoothing bundle; `recovery_smoothing.csv` | (0.0154500 - (0.0130761 + 2 x 0.00091528)) / 0.00091528 = 0.594; from the CSV 0.576 |
| another reading of a tie | `recovery_smoothing.csv` | the gap over the standard error of the difference is 1.85, under 2 |
| about 2.8 points, the same at every value | `recovery_smoothing.csv`, 25 pairs in range, 400 detections | mean of mcse x sqrt(1000): 0.02770, 0.02778, 0.02788, 0.02797 at c of 1, 1.25, 1.5, 2 |
| the paper's constant misses at every size | same, c = 1 | worst pair 0.0292, 0.0253, 0.0206 at 100, 200, 400 |
| four of the 45 pairs; the furthest pairs | same | 45 pairs, 25 in range; at 400 the furthest is `night_2` with `dusk_uneven` at 1.25 and `dusk_even` with `dusk_wide` at 1.5, both designs |
| 40 at a level of 0.95 | `R/pk_fit_overlap.R:109`, run | refused at 39, fitted at 40 |
| 12 numbers of three or more decimals | the check's pool | each is a cell of overlap's own rows or of the interval file; none rests on occupancy's rows alone |

"Did not grow" (line 38) is to two decimals of a point: the mean spread rises by 0.0001 of
overlap at each step of c, at every size.

**Before and after.** The smoothing rule and the run's patterns, sizes and four values are first
in `061330fe` (17:35:51Z); the first smoothing log names that commit and starts at 17:35:57Z; its
CSV is `f6ccbd15`. The fit's code takes the percentile interval at `061330fe` and the moved one
at `a40b262f`; the coded rule and `overlap_interval <- "moved"` are first in `391d72a5`, and the
interval log names that commit; its CSV is `b0acc341`. The interval's rule in words, with its
three candidates, and the range of overlap and the limits on peaks are in the plan's baseline
commit `728c7324`, before the commit that holds the prototype's numbers (`d683bad4`): those two
sentences rest on `planning/archive/2026-11-issue-13-activity-overlap/task_plan.md` as committed
then, and the file's limit says so of the interval. `recovery_smoothing_choose()` run here on the
CSV's table of worst pairs gives 1.5 and 400.

**The pages.** The six quotes are on their pages. Read whole and found to carry their sentences:
BDA3 pp. 89, 94, 95, 96, 115, 145, 261, 270, 535; Rethinking pp. 54, 56, 61, 213, 319, 408, 499,
555. The other six pages are the findings above.

**The pattern's 58 rows.** Each is placed once: 11, 14, 5 and 28, the union equal to the table's
ids, and the 11 equal to the names the two tables share. The verdict counts are the check's
(aligned 10, differs 11, differs by design 1, no bearing 10, should change 1).

**The issues.** #179: each sentence holds (the help of the occupancy and multi-scale fits has "It
assumes", removal's says what its probability is shared across, overlap's two functions have no
such sentence, the article has three, `?pk_history_times` has a section on events, and no
user-facing text says detection is taken as even through the day). #181: the table's six
numbers and three counts are the CSVs', and 24 of 25 pairs in range are within 0.02 at 200
detections and c = 1.5 (also at 1.25), the one outside being this pair. #182: the five pages and
their words are as the issue says. One more page of text has the word and is not in its list:
BDA3 p. 571, the bibliographic note of ch. 23 ("The Bayesian bootstrap was introduced by Rubin
(1981b)"); the issue says its list may not be whole, and its title counts four more. Pages 617
and 635 are the reference list and p. 655 the index, whose entry for bootstrap gives p. 96 alone. #180: as above.
