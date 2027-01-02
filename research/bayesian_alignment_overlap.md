# Activity overlap against the two books

**Verified:** 2026-12-31; `visits_independent`, `sample_checks` and `detection_even` on 2027-01-02 (#196) · **Issues:** #56 (this read); #13 built what it reads; #18 read the
pattern it copies, in `research/bayesian_alignment.md`, the pattern file below; #179 is the row it
said should change, which #196 changed, #180 and #181 are the questions it files, #181 answered by
#196, #182 is a sentence of the pattern file
that its search found short of pages, #183 keeps the passages of a sentence cut from this file, and
#83 asked of the pattern's rows the question this read answers for its own two rules · **Produced
by:** the code at this file's commit, read line by line and run on the cases its sentences name; the
logged run behind `research/recovery.md`'s section on this estimate, and the two runs that chose its
smoothing and its interval; the order of #13's commits, for what was written before what; each
passage found by a search of the two books' text by page (`cred::crd_pdf_ext_txt()` on each PDF) and
then read on its printed page; every quote, page and row held by
`data-raw/bayesian_alignment_check.R`, and each number written to three or more decimals outside a
code span held to a cell of the recovery CSVs or of `research/recovery_interval.csv` · **Status:**
read complete; the one row it said should change was changed by #196 (#179), and read again then.

The two books are McElreath, *Statistical Rethinking*, 2nd ed. (2020; Rethinking) and Gelman et al.,
*Bayesian Data Analysis*, 3rd ed. (2013; BDA3). Pages are the printed ones, and each quote carries
its citekey, the form the check reads. A principle the pattern file quotes is cited here by its page
and not quoted again. A measured number is from this estimate's rows of `research/recovery*.csv` or
from `research/recovery_interval.csv`, unless its sentence says where else it is from.

## In brief

**What was read.** `pk_fit_overlap()` estimates how much two species' activity through the day
overlaps, from the times of day each was detected: 1 where they are active at the same times, 0
where they never are. It keeps the pattern's shell, a fit with its checks held to the bar, around
something the pattern does not have: an estimate with no model behind it. Each species' detections
are smoothed into a pattern by a kernel, the overlap is read from the two patterns, and its standard
error and interval come from a bootstrap. Thirty-three choices were each tied to the line that makes
them: eleven are choices of the pattern made again here, under the pattern's names, and twenty-two
are its own.

**What stands.** The estimate is judged as every model in peek is, by how it behaves over surveys
simulated from known values, and BDA3 grants that the frequency properties of any estimate can be
evaluated, whatever its derivation, in large samples. Its two tuned choices, the smoothing and the
interval, were each made by a rule written before the run it reads, with every candidate tried in
the table and the margin said; where the plan changed, the change is on the record. The spread of
the estimates, which the smoothing's rule read only as the Monte Carlo error of a mean, grew by 0.02
of a point at 400 detections. The case no check can see, a true overlap of 1, is measured and
asserted.

**Where it differs.** By design, in having no model: BDA3 would build one and check it against the
data. Nothing in a fit tests what the estimate takes as given, since the goodness-of-fit check has
no model to simulate from, and the only checks that can fail are two counts of detections, which
pass from 50 where the estimate is held to the bar from 400. The smoothing is a constant set on
simulated bias to reach the bar, and the standard designs that then meet the bar are pairs of the
patterns it was set on. The interval is a bootstrap's, kept on coverage alone. And the times a
species was detected are read as the times it is active, with every detection pooled into one
pattern.

**What should change.** Nothing now. This read named one row: the fit's help said nothing of what
the estimate takes as given, where the article stated three things and a fourth was stated nowhere.
Both state the four since #196 (#179). Of the two questions filed, one is open: designs on patterns
the smoothing did not see and on surveys that break what the estimate takes as given (#180). The
other, whether a check should say anything between 50 and 400 detections, was answered: the checks
stay as they are and the help says what was measured (owner, 2027-01-02, #181).

**What this is not.** A refit of anything, or a second read of the choices made in code every model
shares: the bar, the checks' rows and what a fit with no design gets are the pattern file's rows.

## The questions, one at a time

Each part gives the principle first, then where this estimate stands against it. What the code does,
and the line that does it, is in the table of choices below.

### Can an estimate with no model be judged at all? (BDA3 ch. 4, 6)

BDA3 sets methods that avoid a probability model beside its own and says which it prefers: "we find
it more satisfactory to construct a joint probability distribution and check it against the data (as
in Chapter 6) than to construct an estimator and evaluate its frequency properties"
(gelman_etal2013Bayesiandata, p. 96). It grants such methods a use, as tools for summary and
description, and it says elsewhere that the large-sample frequency properties of any estimate can be
evaluated, without asking where the estimate came from (BDA3 ch. 4, p. 92). The bar is an evaluation
of that kind, made at the sizes a survey has and not in the limit; of its first half the book says
unbiasedness is reasonable in the limit of large samples and potentially misleading otherwise
(BDA3 ch. 4, p. 94). It is the same bar a model with a likelihood meets, so the estimate is not
judged by a weaker test than the others. It is judged by one fewer. The book's own check compares
the data with data replicated from the fitted model (BDA3 ch. 6, p. 145), and here there is nothing
to replicate from, which is the cost the book names: "Without a specified probability model, it is
difficult to see how to test the assumptions underlying a particular nonparametric method."
(gelman_etal2013Bayesiandata, p. 96). A fit comes back with its goodness-of-fit row not run and
saying why, and with three convergence rows not run, since nothing was searched for.

### Was the smoothing tuned to pass? (Rethinking ch. 4, 7, 10, 17; BDA3 ch. 4, 10)

The paper's constant missed the bar at every number of detections tried, so a sharper kernel was
chosen on simulated bias. Rethinking's warning is of a model adjusted in light of the observed data
to reach a result (Rethinking ch. 4, p. 97). This constant was set to reach a result, the bar, but
on simulated surveys and on no observed sample, which is the side of that line the book recommends.
Its remedy for the rest is a plan made first and kept, with one allowance: "But document the changes
and justify them." (mcelreath2020StatisticalRethinking, p. 555). The rule that chose the constant
was committed before the run it reads, with the patterns, the sizes and the four values it would
try; the run's table has all four, as the same book asks of analyses tried: "In sensitivity
analysis, many justifiable analyses are tried, and all of them are described."
(mcelreath2020StatisticalRethinking, p. 319). The margin is narrow and is said: 1.5 stands over 1.25
by 0.59 of a Monte Carlo error past the rule's tie line, and by another reading of a tie 1.25 would
have been kept. The rule as committed was followed.

Two things the rule did not do. It did not weigh the spread of the estimates: it chose on bias, and
read the spread only as the Monte Carlo error of a mean, where BDA3 warns: "In sampling theory
terms, minimizing bias will often lead to counterproductive increases in variance."
(gelman_etal2013Bayesiandata, p. 94). Computed for this read from the run's own table, the spread at
400 detections was 2.77 points of overlap at the paper's value and 2.79 at the one chosen, so that
cost was close to nothing. And the designs that then test the estimate are four of the run's 45
pairs of patterns, each among the 25 with a true overlap in the run's range, on which alone the rule
chose; of those 25, at 400 detections, two of the four are the pair furthest from its truth at the
chosen value and the pair furthest at the next value down. The surveys are new; the patterns are
not. Rethinking measures a fit on a sample other than the one it was tuned on because the first
score flatters (Rethinking ch. 7, p. 213), and BDA3's check on fake data is formally over many true
values (BDA3 ch. 10, p. 270). One hard design holds a pattern the tuning did not, and it meets the
bar's numbers; that is one pattern.

### Is the interval a fair summary? (Rethinking ch. 3; BDA3 ch. 4, 10)

The interval is a bootstrap's: each species' detections drawn again, the overlap estimated from each
draw, and the draws' quantiles moved by how far their mean sits from the estimate. BDA3 puts the
bootstrap among the methods with no probability model (BDA3 ch. 4, p. 96). Rethinking has no
bootstrap. A percentile interval is how Rethinking summarises samples (Rethinking ch. 3, p. 54),
there samples of a posterior.

Three intervals were candidates, and the one kept was chosen by a rule written before any was
measured: the highest lowest coverage over the standard designs. BDA3 is plain that this is a thin
basis: "coverage alone is not a sufficient basis on which to form reasonable inferences"
(gelman_etal2013Bayesiandata, p. 95). The rule was applied three times and its answer changed once,
when the smoothing and the designs changed; the logged run, on a seed of its own, agreed with the
second, after the code already held that answer. Its margin is narrow both ways: the kept interval's
lowest coverage is 0.908, and on other surveys the rule could keep another. A fit refuses fewer
resamples than put one in each tail of its interval. That floor is where an interval can be read at
all: by the book's measure of enough draws (BDA3 ch. 10, p. 267) the share in a tail is known there
to an error as large as the tail, and it is the default of 999, and the designs' 200, that the page
would call enough.

### What happens at the edge, and below the floor? (BDA3 ch. 4)

Where two species have one pattern the true overlap is 1, the estimate averages 0.933, and 0.0035 of
intervals hold the truth, each because its upper end, moved past 1, was held there. An estimate that
cannot pass 1 can only fall short of it. The book's nearest case is a model's posterior: with the
true value on a boundary its normal approximation need not hold even in the limit
(BDA3 ch. 4, p. 90). No check fires, because the truth is at the edge and the estimate is not. That
is measured, asserted in a test and said in the article, which is all the pattern asks of a hard
case.

The standard range starts at 400 detections of each species, and the only checks that can fail pass
from 50. Between them, near the top of the range, the estimate ran 0.043 and 0.024 low with no fit
flagged. The pattern's sample checks mark where no estimate exists (BDA3 ch. 4, p. 89); nothing here
marks where one exists and was measured to run low. Whether a row should was #181: the owner kept the
two checks as they are (2027-01-02), and the help of the fit and of the check says what was measured.

### Is detected the same as active? (Rethinking ch. 13, 15; BDA3 ch. 5)

Every other model in peek separates what was there from what was seen, on the principle the pattern
file quotes: the absence of an observation has two causes (Rethinking ch. 15, p. 499). This estimate
does not. The times a species was detected are read as the times it is active, so an hour with no
detection is an hour with no activity, and anything that makes a detection likelier at some hours
than at others moves the pattern unseen. The fit's help and the article say so since #179.

Every detection of a species also carries the same weight in one pattern, wherever and whenever it
was made. That is complete pooling, which takes the places as the same (Rethinking ch. 13, p. 408),
where the pattern pools nothing and the books' answer lies between (BDA3 ch. 5, p. 115). The article
says what pooling places with different patterns does; no design measures it (#180).

### Which of the pattern's rows hold here?

Of the pattern's 60 rows, 11 are made again in this estimate's own code and are in the table below
under their names. Fourteen are made in code every model shares and hold of an overlap fit as the
pattern reads them: the bar and what it measures, the logged run, the rows a fit comes back with,
and the four that say what a fit with no optimiser, no design or no check gets. Seven are shared
with nothing to read: the three convergence rows, not run; the boundary check, with no row; the
bars for a count and for an estimate with no interval; and a wrapped package's version. The other
28 have nothing to hold, since there is no likelihood, no search, no covariate and no unseen state:
the Wald interval and its delta-method
standard error, the two starts, the seven goodness-of-fit rows, the designs' covariates, and the
rows on a site's state.

Should any of them hold? Three, and none is a change here: nothing reads a detection that is
likelier at some hours, which the help now says (`detection_even`, #179), no design breaks what the
estimate takes as given (`hard_designs`, #180), and nothing between pooling every detection and
pooling none is offered (`pooled_pattern`).

## The choices

| choice | where | what it does, against the books | verdict |
|---|---|---|---|
| `estimator_no_model` | `R/pk_fit_overlap.R:381` | The overlap is arithmetic on two kernel densities, with no probability model of the detections: no likelihood, no parameter, nothing to maximise. BDA3 would build a model and check it against the data, and finds an estimator judged by its frequency properties the less satisfactory way (BDA3 ch. 4, p. 96); it also says the large-sample frequency properties of any estimate can be evaluated, whatever its derivation (BDA3 ch. 4, p. 92), and the bar is such an evaluation, made at the sizes a survey has and not in the limit. The estimator is the published one with its smoothing changed (`smoothing_constant`), taken at #13's gate (plan approved 2026-11-22). | differs by design |
| `peek_own_code` | `R/pk_fit_overlap.R:140` | The estimate is peek's own code and wraps no package. Its tests hold it to two: the density and the kernel's concentration to activity's, and both to overlap's with each estimator, at tolerances the tests state; past 140 detections overlap reads its densities off a coarser grid, and the two numbers differ by less than 5e-4 on the test's survey of smooth patterns. A second program as a check on the first is the book's advice for a gradient programmed by hand, where two that do not agree to several decimals mean a mistake (BDA3 ch. 12, p. 301). | aligned |
| `aic` | `R/pk_fit_overlap.R:146` | `loglik` and `aic` are `NA`. The pattern's row is about a criterion on every fit that nothing compares; here there is no likelihood to make one from, and the field says so in place of a number. | no bearing |
| `convergence_none` | `R/pk_fit_overlap.R:149` | The fit says it has no optimiser, so `optimiser`, `hessian` and `standard_errors` come back as rows that are not run, each with that reason (the shared code that reads it is the pattern's `checks_no_optimiser`). Nothing was searched for, so there is no answer of a search to doubt. | no bearing |
| `gof_none` | `R/pk_fit_overlap.R:460` | `gof` comes back not run, with the estimator's own reason: a check by simulation compares the data with replicated data drawn from the model (BDA3 ch. 6, p. 145), and there is no model to draw from. The fit asks for 1 simulated survey so that the row gives this reason; asked for none, the row says none was asked for. So nothing in a fit tests what the estimate takes as given, which is the book's complaint of such methods (BDA3 ch. 4, p. 96). | differs |
| `sample_checks` | `R/pk_fit_overlap.R:452` | `detections_a` and `detections_b` fail below 50 detections of that species, and are the only checks a fit can fail. The pattern's sample checks say where no estimate exists (BDA3 ch. 4, p. 89); these say where one rests on few detections. They pass from 50, where the estimate is held to the bar from 400: at 100 and 200 detections near the top of the range it ran 0.043 and 0.024 low with no fit flagged. No row says so: asked in #181, the owner kept the two checks as they are (2027-01-02), and the help of the fit and of the check gives what was measured. | differs |
| `two_estimators` | `R/pk_fit_overlap.R:414` | The paper's estimator 1, the area under the lower density, below 50 detections of the scarcer species, and its estimator 4, read at the detections, from 50. The paper gives the direction and no count; 50 is the overlap package's. Which of two published estimators a sample size gets is a convention of the field's. | no bearing |
| `kernel_rule` | `R/pk_fit_overlap.R:289` | Each pattern is a von Mises kernel at every detection, its concentration set from the detections by Taylor's rule on the largest of the three concentrations their first three moments give: a plug-in bandwidth, treated as known in the estimate and set again in each resample. BDA3's own pattern over a cycle is a model of counts: births by date, with a weekly pattern (BDA3 ch. 21, p. 505) and a yearly one (BDA3 ch. 21, p. 506), each given a covariance function with a periodic part. BDA3 estimates a density with a mixture model, whose bandwidths are chosen with their uncertainty, and sets it against kernel estimates (BDA3 ch. 22, p. 535). | differs |
| `smoothing_constant` | `R/pk_fit_overlap.R:193` | For the estimator read at the detections the kernel is 1.5 times Taylor's rule, where the paper has 1 and misses the bar at every size run; 1.25 for the other is the paper's, and only the design `few` measures it. It was set to reach the bar, on simulated surveys and no observed sample: Rethinking's warning of a model adjusted to reach a result is of one adjusted in light of the observed data (Rethinking ch. 4, p. 97), so this is on the side of that line the book recommends. What differs is what the rule chose on. BDA3 warns that lowering bias often costs variance (BDA3 ch. 4, p. 94), and the rule chose on bias, reading the spread only as the Monte Carlo error of a pair's mean; the spread itself was 2.77 points of overlap at the paper's value and 2.79 at the one chosen, at 400 detections. | differs |
| `smoothing_rule` | `R/recovery-overlap.R:50` | The constant was chosen among four values by a rule committed before the run it reads, of 1,000 surveys a pair and size from one seed: the smallest number of detections at which some value puts the worst pair of patterns inside the bar by two Monte Carlo errors, then the value whose worst pair is nearest its truth, a tie going to the paper's side. Every value tried is in the table with its margin, and the margin is narrow. The plan changed once, from the paper's constant to a tuned one, after a prototype missed the bar, and the change is on the record: an analysis designed before its results, changed in the open (Rethinking ch. 17, p. 555), with every analysis tried described (Rethinking ch. 10, p. 319). | aligned |
| `tuned_on_patterns` | `R/recovery-overlap.R:102` | The four standard designs are four of the smoothing run's 45 pairs of patterns, each among the 25 with a true overlap in the run's range of 0.4 to 0.8, on which alone the rule chose; of those 25, at 400 detections, two of the four are the pair furthest from its truth at 1.25 and the pair furthest at 1.5. The surveys are new and the patterns are not, where the book separates a score on the sample a fit was tuned on from a score on another, which is worse on average (Rethinking ch. 7, p. 213), and a check on fake data is formally over many true values (BDA3 ch. 10, p. 270). Only `sharp_peaks` holds a pattern the run did not. Issue #180 asks for the measurement. | differs |
| `standard_rule` | `R/recovery-overlap.R:83` | A design is standard with at least 400 detections of each species, a true overlap from 0.4 to 0.8, and at most 2 peaks a species, none above a concentration of 5: where the estimate can work, found by simulation (Rethinking ch. 3, p. 61). The range of overlap and the limits on peaks were written at #13's gate, before the results; the 400 is the smoothing run's, by its rule (`smoothing_rule`), and is the largest number that run held. | aligned |
| `bootstrap` | `R/pk_fit_overlap.R:423` | The standard error and the interval are from 999 resamples by default: each species' detections drawn again with replacement, apart, from R's generator, the kernel set again on each; the standard error is the standard deviation of their estimates. The bootstrap is among the methods BDA3 says avoid a probability model (BDA3 ch. 4, p. 96). Rethinking has no bootstrap. | differs |
| `nboot_floor` | `R/pk_fit_overlap.R:129` | A fit refuses fewer resamples than put one in each tail of the interval asked for (40 at a level of 0.95), and with none gives the estimate with no standard error and no interval. That is where an interval can be read at all, not where it is read well: the book asks for enough draws that a quantity is estimated with reasonable accuracy, and by its measure of a share's error (BDA3 ch. 10, p. 267), said of draws from a posterior, the share in a tail is known at the floor to an error as large as the tail. A fit at the floor warns of nothing; the default of 999 is what the page would call enough. | differs |
| `interval_level` | `R/pk_fit_overlap.R:120` | Intervals default to 0.95 and `level` is an argument: one interval at a conventional level, which the book declines to defend (Rethinking ch. 3, p. 56). As the pattern has it. | differs |
| `interval_moved` | `R/pk_fit_overlap.R:216` | The interval is the resamples' quantiles, moved by how far their mean sits from the estimate and kept inside 0 and 1. A percentile interval is the book's summary of samples (Rethinking ch. 3, p. 54), there of a posterior and here of resampled estimates, shifted. Of three candidates it was kept on coverage alone, 0.908 to 0.930 on the standard designs, and BDA3 holds that coverage alone is not enough to judge an interval by (BDA3 ch. 4, p. 95). | differs |
| `interval_rule` | `R/recovery-overlap.R:164` | The interval was chosen among three by a rule written at #13's gate, before any was measured: the highest lowest coverage over the standard designs, a tie to the simplest. It was applied three times and its answer changed once: a prototype at the paper's constant kept the percentile interval, the standard designs at 1.5 the moved one, and the logged run, on a seed of its own, agreed, after the code already held it. All three are in the table with the margin: the kept one is 1.2 Monte Carlo errors above 0.90 at its lowest, and the basic interval's two misses, 0.8865 and 0.8885, are 1.9 and 1.6 below. A plan made first and a change of answer documented (Rethinking ch. 17, p. 555), every candidate described (Rethinking ch. 10, p. 319). | aligned |
| `resamples_in_designs` | `R/recovery-overlap.R:112` | A design's fits draw 200 resamples where a user's draw 999, so the bar is measured on a coarser interval than a user gets. The interval run made one design again at 999: coverage 0.934 against 0.9155 at 200, on other surveys, which shows the interval holds at 999 and not that more resamples help. The book's own example reads a 95% interval from 200 draws and finds one from 10,000 no different in practice (BDA3 ch. 10, p. 267), there of draws from a posterior. | aligned |
| `estimate_inside` | `R/pk_fit_overlap.R:405` | An estimate that the arithmetic puts a rounding past 0 or 1 is held there: the same data given as both species came to 1 less a rounding. A matter of floating point. The same line holds an end of the interval, which the move can carry well past the edge (to 1.03 in one fit of the same 400 detections given twice): that hold is the interval's, read in `interval_moved` and `edge_truth`. | no bearing |
| `edge_truth` | `R/recovery-overlap.R:143` | A true overlap of 1 is estimated at 0.933 on average, 0.0035 of intervals hold it, and no check fails: the truth is at the edge and the estimate is not, so a check on the estimate's distance from 1, as the pattern's `boundary_limit` is, cannot fire. An interval holds 1 only where its upper end, moved past 1, was held there, which is what the 0.0035 counts. An estimate that cannot pass 1 can only fall short of it; the book's nearest case is a model's posterior, whose normal approximation need not hold even in the limit where the true value is on the boundary (BDA3 ch. 4, p. 90). Measured and asserted, as #18's read asked. | aligned |
| `hard_designs` | `R/recovery-overlap.R:139` | Five hard designs change the number of detections, the sharpness of a peak and how alike the patterns are. With 25 detections the mean is 0.018 high and coverage 0.9145, every fit flagged; peaks of concentration 30 meet the bar's numbers. None breaks what the estimate takes as given, a burst counted as many detections or places with different patterns pooled, where the pattern breaks closure and equal detection on purpose. Simulation is how a design is judged before it is used (Rethinking ch. 3, p. 61). Issue #180. | differs |
| `hard_case_measured` | `tests/testthat/test-recovery-overlap-hard.R:38` | A hard case asserts the direction and rough size it was measured to have. One limit is made differently from the pattern's: at 100 and 200 detections the mean must sit below the truth by more than the bar's 0.02 and two Monte Carlo errors, a limit taken from the bar and not from a first run, so the test fails if either design comes inside the bar. | no bearing |
| `recovery_live` | `tests/testthat/helper-recovery.R:11` | 1,000 surveys a design, live, from one seed: many simulated data sets (BDA3 ch. 10, p. 270). Made differently from the pattern's: the seed is not the logged run's, so these are other surveys than its first thousand, and a fit draws its resamples from the same generator as the surveys. | aligned |
| `recovery_false_alarm` | `tests/testthat/test-recovery-overlap.R:31` | On a standard design no fit may fail a check: exactly 0, where the pattern allows 0.05. The only checks that run are the two counts of detections, which a design fixes, so the assertion is of the design and measures no error rate. | no bearing |
| `estimand_parameter` | `R/recovery-overlap.R:125` | The truth a fit is held to is the overlap of the two patterns its survey was drawn from, not of the detections drawn: the value the data were simulated under, which is what both books' recovery checks compare with (Rethinking ch. 3, p. 61 and BDA3 ch. 10, p. 270). | aligned |
| `sim_truth` | `R/pk_sim_overlap.R:69` | A simulated survey carries the overlap of its two patterns and the patterns themselves; no argument has a default. Dummy data from a known model (Rethinking ch. 3, p. 61). | aligned |
| `truth_by_sum` | `R/pk_sim_overlap.R:125` | The true overlap is 1 less half the area between the two densities, summed on 65,536 equally spaced times of day: an integral evaluated at a finite number of points, made accurate by taking more of them (BDA3 ch. 10, p. 261). | aligned |
| `sim_limits` | `R/pk_sim_overlap.R:132` | The simulator takes any number of peaks where the rule allows two, takes one detection where a fit needs two, and refuses a peak too sharp for the grid its truth is summed on. What a simulator accepts beyond what the designs use is not a question of the books'. | no bearing |
| `arithmetic` | `R/pk_fit_overlap.R:298` | A density is computed as a trigonometric series cut where its terms have fallen to about 1e-12 (the first left out is under 1e-9 at every kernel concentration tried, from 1e-4 to 1e5), on 512 times of day for the first estimator; a concentration is read up to 500 and a kernel given up to 1e5; the roots are Newton's method, started from a table of concentrations, with a bracketing search behind any that does not settle; and a fit whose series would need more than 5e7 cosines for one species is refused. The Bessel functions are taken scaled so that a sharp kernel does not overflow, the end the book reaches with logarithms (BDA3 ch. 10, p. 261). | aligned |
| `missing_visit` | `R/pk_fit_overlap.R:159` | A time that is missing is refused, as one outside 0 to 2π is, and a vector wholly below 1 is warned of as shares of a day. A detection with no time has nothing this estimate uses. What is missing in a survey of times is the hours a camera could not see, which no argument takes: `detection_even`. | no bearing |
| `visits_independent` | `R/pk_fit_overlap.R:38` | Each detection is its own event, and the times of day are the ones that matter to the animals: assumptions stated in the fit's help and in the article, and broken by no design (#180). Neither book treats them for an estimate of this kind. The help states two more beside them since #179, one pattern over the places and dates pooled and a detection as likely at one hour as at another, which the books do bear on: `pooled_pattern` and `detection_even`. | outside the books |
| `detection_even` | `R/pk_fit_overlap.R:3` | The times a species was detected are read as the times it is active. Nothing accounts for a detection that is likelier at some hours than at others, where every other model in the package separates what was there from what was seen: the absence of an observation has two causes (Rethinking ch. 15, p. 499), and the pattern's `state_summed_out` is that mixture. Here an hour with no detection is an hour with no activity. The fit's help and the article say since #179 that a species is taken to be as likely to be detected at one hour as at another while it is active. | differs |
| `pooled_pattern` | `R/pk_fit_overlap.R:416` | Every detection of a species carries the same weight in one pattern, wherever and whenever it was made: complete pooling, which takes the places as the same (Rethinking ch. 13, p. 408), the other end from the pattern's `no_pooling`, where the books' answer lies between (BDA3 ch. 5, p. 115). The article says what pooling places with different patterns does to the estimate. | differs |

## What should change

Nothing now. The one row this read named, on what the estimate takes as given, was changed by #196
(#179): the help of `pk_fit_overlap()` states the three things the article stated and a fourth that
neither did, that a species is as likely to be detected at one hour as at another while it is
active. Nothing a fit computes changed.

## Limits of this read

- It reads the estimate; it fits nothing new. The runs made for it are small: fits of single
  simulated surveys at 2, 49, 50 and 400 detections, at three levels and several numbers of resamples,
  of one pattern twice and of the same data twice, and one fit refused for memory. Their output is in
  the read's findings, archived under `planning/archive/` with issue 56.
- A sentence that says a rule was written before its run rests on the order of #13's commits and,
  for the interval, on #13's archived plan, where the rule is in words before the prototype that first
  applied it. The rule's first two applications are that plan's record and were not run again.
- The spread by smoothing constant is computed from `research/recovery_smoothing.csv` (at 400
  detections, a pair's Monte Carlo error times the square root of its 1,000 surveys), and 0.59 of a
  Monte Carlo error is from that run's unrounded values, where the file's rounded cells give 0.58. The
  check does not hold a number of fewer than three decimals, or one from that file: it is not in the
  check's pool, since with the whole file about half of the three-decimal values between 0 and 1 would
  pass.
- For times on a circle, both whole texts were searched by word for a von Mises distribution,
  circular or directional data, a time of day, a wrapped distribution, an activity pattern, a periodic
  pattern, a day of the year and a time taken modulo its cycle. The searches found BDA3's births by
  date, a model of counts whose covariance wraps the date round the week (BDA3 ch. 21, p. 505) and
  round the year (BDA3 ch. 21, p. 506), and Rethinking's record of the day of the year of first
  blossom, a number from 86 to 124 (Rethinking ch. 4, p. 114). Neither has the words parametric
  bootstrap, and Rethinking has the word bootstrap once, as a figure of speech. What a search of words
  does not find it cannot rule out.
- The verdict on a rule written before its results is this read's, reached with the pages #83 lists
  open, and before the owner's answer to the same question for the pattern's rows (2027-01-01:
  the same).
- A page cited without a quote is checked to exist, to be in the chapter named where the page's
  running head gives one, and to be listed below; its meaning rests on this read.
- Statements about the code hold at this file's commit. The check fails when a line a row cites
  moves or changes, when `pk_fit_overlap()` or `pk_sim_overlap()` gains or changes a default, when the
  rule for a standard design changes, or when a fit comes back with a check no row owns. It asks for
  no row for a constant the estimator's files set at their top level, the rule for a standard design
  apart (the smoothing, the interval kept, the count at which the estimator changes, the limits of its
  arithmetic, what the two runs that chose them were given): for this read every line of each that
  holds a value is a line a row cites, counted by a script kept with the review, and a new constant,
  or a line added to one, would ask for none.

## The pages read

Every page cited above, as the check enumerates them.

- Rethinking: 54, 56, 61, 97, 114, 213, 319, 408, 499, 555
- BDA3: 89, 90, 92, 94, 95, 96, 115, 145, 261, 267, 270, 301, 505, 506, 535
