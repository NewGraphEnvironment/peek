# How the pattern stands against Bayesian practice

**Verified:** 2026-11-25 by the check, every quote on its page and every row on its line, when
the file was consolidated (#64); the verdicts are as read on 2026-11-16, and the
goodness-of-fit rows as read again on 2026-11-18 after #21; two rows were added on 2026-11-26
for what removal put into code every model shares (`bar_count`, `interval_follows_parameter`,
#52), and one on 2026-11-28 for the search on a form, which occupancy came to share with
multi-scale occupancy (`search_form`, #93), and two on 2026-12-31 for what activity overlap put
into code every model shares (`checks_no_optimiser`, `recovery_no_gof`, #56), when two rows gained
a sentence on a fit with no design, and two on 2027-01-01 for what richness put into it
(`bar_point`, `backend_version`, #80), when `bar`, `bar_coverage` and `recovery_logged` each
gained a sentence; the rows `no_false_positive`, `bar_refuses` and `standard_rule` were read
again on 2027-01-01, each page open (#83); on 2027-01-02 `interval_missing` gained a sentence and
`gof_refit` was read again on every page found (#198) · **Issues:** #18 (the review); #3
built what it reads; #19, #20, #21 and #22 changed the six rows it found should change, and #23
made the measurement it asked for; #83 asked two verdicts again, and the owner answered both on
2027-01-01 · **Produced by:** the code at
this file's commit, read line by line; knowledge's `statistics` store as it was on 2026-11-16
(McElreath 2020 and Gelman et al. 2013; md5 `75f15d9af1d6de482b73dc8330343135`, 4 documents,
6,579 chunks), searched to find each passage; every passage then read on its printed page, and every quote,
page and row held by `data-raw/bayesian_alignment_check.R` (log
`data-raw/logs/bayesian_alignment/*_bayesian_alignment_check.txt`) · **Status:** review
complete; nothing in it should change now.

The two books are McElreath, *Statistical Rethinking*, 2nd ed. (2020; Rethinking) and Gelman
et al., *Bayesian Data Analysis*, 3rd ed. (2013; BDA3). Pages are the printed ones. Quotes are
one sentence or less, and only where a passage decides a row; each carries its citekey, the
form the check reads. The numbers are from `research/recovery*.csv`, the logged run of
`research/recovery.md`, unless a sentence says a number was measured for this review.

## In brief

**What was read.** peek fits single-season occupancy by maximum likelihood, wrapped from
`unmarked`, and around it sets a pattern the next four models copy: a Wald interval on the
logit scale, two starts, nine checks returned with every fit and one more for each parameter
with a covariate, a goodness-of-fit test by
simulation, and a bar every model must clear on surveys simulated from known values.
Sixty choices in that pattern were each tied to the line of code that makes them and
read against the two books.

**What stands.** The core of the pattern is what both books ask for. A fit is shown to
recover the values its data were simulated from, with bias and interval coverage measured,
before it is trusted. The optimiser is checked, not believed: more than one start, a crude
estimate as one of them, the curvature at the answer examined. The interval is taken on a
scale where the approximation behind it is better. A check that fails comes back with the
fit and does not end the analysis. Where an assumption is broken on purpose, what the
estimate then means is measured and said.

**Where it differs.** Five differences are decisions on the record: no prior, so an
estimate can sit at 0 or 1; goodness of fit simulated from one set of fitted values; a
bar on coverage that is a floor below the level the interval claims; a headline estimate
with covariates that is a convention; and an estimate reported with no interval held to its
mean error alone. The recovery tests
measure what the first costs: +0.122 on occupancy where detection is low and visits are few,
with 0.2815 of fits at the boundary. Ten more rows differ, among them one statistic for
goodness of fit, a cut on it, simulated surveys that keep the data's missing visits, no false
detection, and no pooling; none of those ten differences is itself a decision on the record, and
the one about missing visits is open as #38.

**What should change.** Nothing now. Six rows did, and each was changed by its issue: what a
fit reports at a boundary and what the boundary check reads with covariates (#19), the state of
a site given back (#20), a goodness-of-fit check that says when it does not apply (#21), and a
recovery log that says what ran (#22). What #21 left open is #38.

**What was measured.** For an estimate that runs to the edge, BDA3 proposes a weak prior that
keeps it finite. peek is maximum likelihood on purpose (`likelihood_no_prior`), so what a
penalty does was measured and not adopted (#23, below): no scale of it brings the three
low-detection designs within the bar.

**What this is not.** A refit of anything, or a judgement that maximum likelihood is the
wrong choice. Neither book teaches occupancy models, closure, the parametric bootstrap or
c-hat; those rows say so and stop, and what the detection literature says of each is in
`research/references.md` (#60).

## The questions, one at a time

Each part gives the principle first, then where the pattern stands against it. What the code
does, and the line that does it, is in the table of choices below, by the name each part gives
in backticks.

### Is the interval a fair summary? (Rethinking ch. 2, 3; BDA3 ch. 4, 16)

*The principle.* A maximum likelihood estimate with its standard error is one case of an
approximation both books use, a normal curve fitted at the peak:

> "The quadratic approximation, either with a uniform prior or with a lot of data, is often equivalent to a maximum likelihood estimate (MLE) and its standard error." (mcelreath2020StatisticalRethinking, p. 44)

It gets better with data, at a rate that depends on the model, and the book is plain that it
can stay poor:

> "In some models, the quadratic approximation can remain terrible even with thousands of samples." (mcelreath2020StatisticalRethinking, p. 44)

Taken on the probability scale it can put weight on a value that cannot happen (Rethinking
ch. 2, p. 43, where the curve gives weight to a proportion of one that the data rule out).
BDA3 builds its normal approximation on a transformed scale (BDA3 ch. 4, p. 84), and says
where it stops holding: when the true value is on the edge of its space (BDA3 ch. 4, p. 90),
and in the tails and near the edge for any finite sample (BDA3 ch. 4, p. 91). For an estimate
that has run to the edge it is blunter. Its example is a logistic regression whose
coefficient has no finite maximum, fitted by software that returned one anyway:

> "that number and its standard error are essentially meaningless, being a function of how long the iterative fitting procedure goes before giving up" (gelman_etal2013Bayesiandata, p. 412)

*Where it stands.* Taking the interval on the logit scale is **aligned**
(`interval_wald_logit`, `interval_coefficient`): it is the book's approximation on the scale
where it is better. At a boundary neither the interval nor the standard error is a measurement,
by the passage above. A fit with occupancy at 1 would print a standard error of 0.0009 beside
an interval from nearly 0 to 1 (measured on the example in `?pk_diag_boundary`): the delta
method multiplies by a slope that goes to zero there, and the logit estimate behind both is
10.7 with a standard error of 38, which is where the optimiser stopped. So an estimate the
boundary check flags keeps its value and reports neither (`se_delta`, #19): **aligned**. And
one interval at 95% is a habit the book declines to defend:

> "It is not easy to defend the choice of 95% (5%), outside of pleas to convention." (mcelreath2020StatisticalRethinking, p. 56)

`level` is an argument, so `interval_level` **differs** only in its default.

### What does the headline estimate describe? (Rethinking ch. 3; BDA3 ch. 8, 10, 16)

*The principle.* An estimand can be a parameter of the model or a statement about units,
and BDA3 gives the case for the second:

> "Estimands defined from predictive distributions are of special interest because they are not tied to any particular parametric model" (gelman_etal2013Bayesiandata, p. 202)

*Where it stands.* The headline row **differs by design** (`estimate_at_mean`): it is a
convention, documented, the wrapped package's, and kept (owner, 2026-11-16, #19). The passage's
kind of estimand is a statement about the surveyed sites themselves, which the fit cannot make
today (next question). No recovery target holds the headline row when a formula has covariates,
since slopes are held to the bar through `predict()`. What the boundary check reads is
**aligned** (`boundary_reads_headline`). Where a covariate splits the sites, occupied on one
side and empty on the other, the slope runs away, which is the separation of BDA3's logistic
example (BDA3 ch. 16, p. 412), and the headline row did not see it: on 200 such surveys it
passed 81. In 77 of the 81 the optimiser's own check failed, having reached its iteration
limit, and no other check failed in any; 4 came back with every check passed (one construction,
measured for this review). So the check reads every fitted value too (#19; what that was
measured to catch is in `research/recovery.md`). Holding recovery to the parameter a survey was
simulated from is **aligned** (`estimand_parameter`).

### Is not detected the same as absent? (Rethinking ch. 1, 3, 8, 12, 15; BDA3 ch. 1, 9, 22)

*The principle.* A zero that can arise two ways is a mixture:

> "Whenever there are different causes for the same observation, then a mixture model may be useful." (mcelreath2020StatisticalRethinking, p. 376)

Rethinking names this model as the case in point:

> "In ecology, the absence of an observation of a species is a subtle kind of observation." (mcelreath2020StatisticalRethinking, p. 499)

The unseen state is summed out of the likelihood to fit the model, and the book is explicit
that summing it out loses nothing, because it can be computed afterwards:

> "After sampling the other parameters, we can then use their samples to compute the posterior distribution of any discrete parameter that we removed." (mcelreath2020StatisticalRethinking, p. 517)

BDA3 writes the same structure as unobserved indicators, one per unit (BDA3 ch. 22, p. 520).

A detection can be wrong too. Of a claimed sighting of a bird thought extinct, and of a
measurement in physics, Rethinking says:

> "Measurement is complicated in both cases, but in quite different ways, rendering both true-detection and false-detection plausible." (mcelreath2020StatisticalRethinking, p. 9)

Those pages are about falsification and fit no model (Rethinking ch. 1, p. 8). Where a presence
is recorded with error, the book gives each record a probability of presence and averages over
it (Rethinking ch. 15, p. 521), in a section that does not use the words false positive. Where
it first names occupancy models, what cannot be trusted is a value of the outcome, usually zero
(Rethinking ch. 8, p. 249). Elsewhere Rethinking has the false positives of a blood test and of
a significance test (Rethinking ch. 3, p. 49 and Rethinking ch. 3, p. 51), and BDA3 a test that
can falsely find a cancer (BDA3 ch. 9, p. 245) and a rate of false matches between two sets of
records, estimated with a mixture model (BDA3 ch. 1, pp. 16-19).

*Where it stands.* The mixture is **aligned** (`state_summed_out`), and so is giving the state
back (`no_site_state`, #20): it is what a survey is most often asked, whether the species was
at this site. Its value is one line of arithmetic on the fitted values, and the logit of that
value is linear in the fitted logits and logs, which is why a Wald interval on it takes the
uncertainty of every coefficient. With one occupancy for all sites that the search ran to 1,
the value is nearly 1 at every site. With one occupancy for all sites the mean of the states
over sites is the estimate again, so the share of surveyed sites occupied would be a new number
only with covariates or with an interval of its own, and is not reported. Neither book teaches
occupancy models beyond naming them, and visits independent given the state are **outside the
books** (`visits_independent`). That nothing is detected where the species is absent
**differs** (`no_false_positive`): the book calls a false detection of a species plausible and
shows an error in a recorded presence entering a model, and peek's models assume none. Neither
passage is about a model of detection, which is the verdict's weak point; it is the owner's, of
2027-01-01 (#83), and until then the row was outside the books by #18's read.

### Can an estimate sit at 0 or 1? (Rethinking ch. 3, 7; BDA3 ch. 13, 16)

*The principle.* With no prior, the answer to a small survey can be the edge of the scale.
Rethinking's own example is three successes in three trials:

> "It is highly skewed, having its maximum value at the boundary, p = 1." (mcelreath2020StatisticalRethinking, p. 56)

A prior that slows learning from the sample is the book's standing advice (Rethinking ch. 7,
p. 214). BDA3 has two passages. For a logistic coefficient that runs to infinity, which is
peek's case, it proposes a weak prior that keeps the estimate finite (BDA3 ch. 16, p. 412).
For a mode used as the estimate, it says why the edge is a poor answer:

> "If the posterior is asymmetric, however, the mode can be a poor point estimate." (gelman_etal2013Bayesiandata, p. 313)

and gives priors that keep a mode off the edge, made for penalised likelihood, in a different
setting: the variance and the correlation of a hierarchical model (BDA3 ch. 13, pp. 314-317).
That second passage is an analogy here, not the case.

*Where it stands.* No prior **differs by design** (`likelihood_no_prior`): peek is maximum
likelihood on purpose (owner, 2026-11-16, #18). The boundary check is **aligned**
(`boundary_limit`): it is the right flag for an estimate the book calls meaningless. What the
books add is that a flag need not be the end. What a weak penalty does to the hard designs was
measured as that, and not made a change (below): a penalty moves every fit, so it would end an
ordinary fit being unmarked's own to the last digit.

### Is the optimiser believed? (Rethinking ch. 2; BDA3 ch. 4, 13)

*The principle.* A mode is found by climbing, and a climb can stop in the wrong place. To be
sure a mode that has been found is the one that matters,

> "sometimes one must run a mode-finding algorithm several times from different starting points" (gelman_etal2013Bayesiandata, p. 311)

> "Starting values may be obtained from crude parameter estimates" (gelman_etal2013Bayesiandata, p. 312)

A run that fails tends to head for the edge of the parameter space, and the answer is
another start (BDA3 ch. 13, p. 313). The curvature at the answer is what the standard error
comes from, and its computation can fail (Rethinking ch. 2, p. 44); at an interior mode the
matrix of second derivatives is positive definite (BDA3 ch. 4, p. 84), and a likelihood that
is flat in some direction means the data cannot settle the parameter (BDA3 ch. 4, p. 89). A
climb is surer on predictors that do not move together: Rethinking standardises a predictor
before taking a polynomial of it, since large values and their squares can give mistaken
estimates (Rethinking ch. 4, p. 111), and BDA3 computes a regression through the QR
factorisation of its predictors (BDA3 ch. 14, p. 356).

*Where it stands.* **Aligned** (`two_starts`, `start_from_data`, `search_form`, `hessian_limit`,
`se_finite`, `sample_checks`). Since #85 occupancy, as multi-scale occupancy since #40, searches
each design of two or more columns that are not linearly dependent on columns built from it
that are orthogonal and on one scale: the book's standardising, done inside the fit. And the pattern's own history is the book's point made by measurement: on one
standard design 0.049 of fits are kept from the second start, because the default start had
stopped at a worse answer. Neither book says anything about an optimiser's convergence code, so
that one row is **outside the books** (`optimiser_code`).

### Is goodness of fit a test? (BDA3 ch. 4, 6, 8)

*The principle.* A model is checked by asking whether data simulated from it look like the
data in hand, on a measure of the distance between the two (BDA3 ch. 6, p. 146). The same
page names what the classical version does differently: it puts one estimate in where the
Bayesian version averages over what the parameters might be. BDA3 says of its own checks:

> "we use the checks not to accept or reject a model but rather to understand the limits of its applicability in realistic replications" (gelman_etal2013Bayesiandata, p. 150)

It reads the number in both tails, with a major failure near 0.01 or 0.99 (BDA3 ch. 6,
p. 150) and a range from 0.05 to 0.95 offered as reasonable, with the reminder that the
number measures statistical and not practical importance (BDA3 ch. 6, p. 151). It looks at
more than one measure, each chosen for an aspect of the data that matters (BDA3 ch. 6,
p. 146). And simulating data as they would be observed, not as they would be if complete,
depends on how the data were collected (BDA3 ch. 8, p. 202).

*Where it stands.* Simulating from one set of fitted values **differs by design**
(`gof_simulate_plugin`): maximum likelihood has one. Refitting each simulated survey is the
parametric bootstrap, which neither book teaches: **outside the books**, with c-hat
(`gof_refit`, `gof_chat`). One statistic where the book would choose a measure for each failure
that matters **differs** (`gof_statistic`), and the cost is measured: broken closure passes in
0.87 of surveys. The cut **differs** (`gof_alpha`), and less than it first reads: what differs
is one tail where the book reads two, and a word, pass, in a table where no check's pass says
an estimate is sound. And a simulated survey is given the data's missing visits, not the rule
that made them, which **differs** (`gof_keeps_missing`). Under a protocol that stops visiting a
site after its first detection the fit is sound, because visits skipped for what earlier visits
showed are ignorable: on 200 such surveys mean occupancy was 0.505 against a truth of 0.5, with
coverage 0.945 (measured for this review). The check rejected such surveys all the same, so it
reads the history and is not run where the visits look stopped (#21). That reading is a pattern
and not the protocol, and `research/recovery.md` has what was measured at its edges. Whether a
fit should name a stopping rule is #38.

### Is the bar a fair test of a fit? (Rethinking ch. 3, 4, 10, 17; BDA3 ch. 4, 10)

*The principle.* Both books test a fitting procedure the way peek does:

> "it helps to simulate observations under a known model and then attempt to recover the values of the parameters the data were simulated under" (mcelreath2020StatisticalRethinking, p. 61)

BDA3 gives the two things to look at, over many simulated data sets:

> "checking that the errors have zero mean and the correct interval coverage, on average" (gelman_etal2013Bayesiandata, p. 270)

and it treats this kind of evaluation as a proper tool, not a rival one:

> "the methods of frequentist statistics provide a useful approach for evaluating the properties of Bayesian inferences" (gelman_etal2013Bayesiandata, p. 91)

An interval that covers the truth at least as often as it claims is the classical
definition (BDA3 ch. 4, p. 92). The same simulation answers whether a design can work at
all:

> "If you can simulate observations from your hypothesis, then you can evaluate whether the research design can be effective." (mcelreath2020StatisticalRethinking, p. 61)

How many simulations are enough is a question of the accuracy wanted in the quantity
reported (BDA3 ch. 10, p. 267). And a test is set before its results are seen:

> "If you are not designing your analysis before you see the data, then your analysis may overfit the data in ways that regularization cannot reliably address." (mcelreath2020StatisticalRethinking, p. 555)

The same page asks that the data be analysed as planned, and allows a change to the plan that
is documented and justified. What the book warns against is a model adjusted in the light of
the data until it gives the result wanted (Rethinking ch. 4, p. 97), and many analyses tried
with one reported (Rethinking ch. 10, p. 319).

*Where it stands.* **Aligned** (`bar`, `bar_mean_error`, `recovery_live`, `recovery_logged`,
`standard_rule`, `bar_refuses`), and it is the strongest part of the pattern. Occupancy's bar and
the rule that calls its designs standard were written before the results, and the logged run
writes nothing where a standard design misses: what the page asks of a study, held by a stop in
the code. Richness's bar was changed after a prototype, with the reason on the record
(`research/bayesian_alignment_richness.md`, row `lower_bound`): the change the page allows.
The page is about a study and not a simulation, and it allows a documented change where the run
allows none; the verdict on that row (`bar_refuses`) is the owner's, of 2027-01-01 (#83), and
until then it was outside the books by #18's read. Five rows hold a detail worth
carrying to a model that copies it: the coverage bar is a floor below the level the interval
claims, by design (`bar_coverage`); the bar reads the bias and not its Monte Carlo error
(`bar_mc_error`); the live surveys are the logged run's first thousand and not a second sample
(`recovery_live`); a fit that raises an error is left out, a selection that never reaches a
design held to the bar (`bar_errors_left_out`); and every recovery fit runs with the
goodness-of-fit check off, whose power is measured apart (`recovery_gof_off`).

### What happens to the fits that fail a check? (Rethinking ch. 6; BDA3 ch. 6)

*The principle.* Choosing cases by a criterion changes what the chosen cases show; the book
calls it the selection-distortion effect (Rethinking ch. 6, p. 161).

*Where it stands.* **Aligned** (`diag_with_every_fit`, `bar_among_the_rest`): nothing is
dropped, and recovery reports every quantity twice, over all fits and among the fits with no
failed check. The second is selection measured. The boundary check selects on the estimate
itself, so on the low-detection design the bias is +0.122 over all fits and -0.027 among the
rest: a reader who discards flagged fits and averages what is left has a biased answer of the
other sign. Pass or fail against a fixed limit **differs** (`diag_pass_fail`) from the book's
way of reading the one check that is a test, by its size (BDA3 ch. 6, p. 150), and a pass is
not a statement that an estimate is sound: the small design is biased +0.039 with almost no fit
flagged.

### Which covariate belongs where? (Rethinking ch. 6, 11, 15; BDA3 ch. 18)

*The principle.* What goes in a model is a causal question a formula cannot answer. The book
warns against the habit of adding terms:

> "when in doubt, just add everything to the model and let the oracle of regression sort it out" (mcelreath2020StatisticalRethinking, p. 161)

and gives the four patterns that decide whether adding a variable helps or harms (Rethinking
ch. 6, p. 185). For a rate, effort has a meaning of its own, and a free coefficient on it is
a hypothesis:

> "You can also put a parameter in front of log τi , which is one way to model the hypothesis that the rate is not constant with time." (mcelreath2020StatisticalRethinking, p. 357)

Data that are missing are missing for a reason, and dropping the cases is not safe:

> "Complete case analysis is at best inefficient." (mcelreath2020StatisticalRethinking, p. 499)

Leaving missing values out of a likelihood is sound when whether a value is missing does not
depend on the missing value itself; it may depend on values that were observed (BDA3 ch. 18,
p. 450).

*Where it stands.* Nothing in peek says which covariate belongs on occupancy and which on
detection when one could drive both, as elevation can: **differs** (`covariate_place`), and it
is a sentence for each article more than a change to code. Refusing an offset **differs**
(`offset_refused`), and no decision about effort is recorded. Leaving out visits not made is
**aligned** under the condition BDA3 states (`missing_visit`). Refusing a missing covariate
**differs** (`missing_covariate`): it avoids the two treatments the book calls unsafe and does
not offer the book's own, which is to fill the value within the model.

### What does the estimate mean when the model is wrong? (Rethinking ch. 2; BDA3 ch. 6)

*The principle.*

> "All statistical modeling has these two frames: the small world of the model itself and the large world we hope to deploy the model in." (mcelreath2020StatisticalRethinking, p. 19)

> "A demonstrably wrong model can still work for some purposes" (gelman_etal2013Bayesiandata, p. 151)

and the response to a failure the model can be made to fit is to make the model larger
(BDA3 ch. 6, p. 150).

*Where it stands.* **Aligned** (`closure_case`, `falling_p_case`): where a hard case breaks an
assumption on purpose, the pattern measures what the estimate then means in the large world and
says it, and the falling-detection pair is the book's remedy shown working. Closure itself is
**outside the books**.

### Does anything borrow strength? (Rethinking ch. 7, 13; BDA3 ch. 5, 7)

*The principle.* Fitting each unit alone is one end of a range:

> "This means we assume that each pond tells us nothing about any other pond." (mcelreath2020StatisticalRethinking, p. 408)

> "But we are not forced to choose between complete pooling and none at all." (gelman_etal2013Bayesiandata, p. 115)

*Where it stands.* No pooling **differs** (`no_pooling`), and no decision not to pool is on
record. Within a fit, sites with the same covariates share one occupancy and one detection, and
the cost of that is the heterogeneity the goodness-of-fit scenarios measure. AIC is **aligned**
for what peek fits (`aic`), on BDA3's page, which defines it for a point estimate (BDA3 ch. 7,
p. 172). Rethinking is cooler:

> "AIC is of mainly historical interest now." (mcelreath2020StatisticalRethinking, p. 219)

The same page says newer criteria do better in every context, and gives three conditions for
trusting AIC. A maximum likelihood fit meets the first (flat priors) by construction; the other
two depend on the survey, and a fit at a boundary fails the second, so an AIC from a fit at a
boundary should not be compared.

## The choices

One row per choice, with the line of code that makes it, which the check holds: no other part of this file cites a line. A verdict of aligned, differs by
design or differs cites a page; `differs by design` names where the decision is recorded.

| choice | where | what it does, against the books | verdict |
|---|---|---|---|
| `interval_wald_logit` | `R/utils.R:13` | The interval is the logit-scale normal interval with its ends carried back, so it stays inside 0 and 1: the quadratic approximation (Rethinking ch. 2, p. 44) on the scale where it is better (BDA3 ch. 4, p. 84), where on the probability scale it gives weight to a value the data rule out (Rethinking ch. 2, p. 43). Coverage 0.942 to 0.966 on the six standard designs. | aligned |
| `se_delta` | `R/utils.R:12` | The `se` column is the logit standard error times a slope that goes to zero at 0 and 1, so at a boundary it would print a value near zero beside an interval of nearly the whole scale. Neither is a measurement there: both are where the optimiser stopped (BDA3 ch. 16, p. 412). So an estimate the boundary check flags keeps its value and reports no standard error and no interval, from the fit and from `predict()`, as does a prediction that is itself stuck at 0 or 1; the coefficient table keeps both (owner, 2026-11-16, #19). | aligned |
| `interval_coefficient` | `R/utils.R:46` | A coefficient gets the plain normal interval on the logit scale, the scale it was estimated on (Rethinking ch. 2, p. 42). | aligned |
| `interval_level` | `R/pk_fit_occupancy.R:179` | Intervals default to 0.95. One interval at that level is a convention the book declines to defend, and it suggests several nested ones (Rethinking ch. 3, p. 56). `level` is an argument. | differs |
| `interval_missing` | `R/utils.R:9` | A standard error that is not finite gives an estimate with no interval, not a made one: the curvature could not be computed (Rethinking ch. 2, p. 44), and recovery counts it as not covering. `no_interval()` and `fit_checked()` empty `se`, `lower` and `upper` together, by the one list `interval_cols`. | aligned |
| `estimate_at_mean` | `R/pk_fit_occupancy.R:297` | With covariates the `estimates` row is the mean of the fitted logits carried back to a probability: for a factor a value no visit has, and not the mean of the fitted values: with a detection for each of three passes, 0.306 where the passes were 0.529, 0.253 and 0.184 and the mean of the fitted values 0.322 (one seeded survey, measured for this review). It does not depend on how the design is coded. A convention, documented, and the wrapped package's; BDA3 ch. 8, p. 202 gives the case for an estimand defined on units. No recovery target holds this row when a formula has covariates. Kept, with what it is said where the fit is documented: owner, 2026-11-16, #19. | differs by design |
| `likelihood_no_prior` | `R/pk_fit_occupancy.R:387` | Maximum likelihood with no penalty, so an estimate can be 0 or 1: the mode under a flat prior (Rethinking ch. 2, p. 44), where Rethinking's standing advice is a prior that slows learning (Rethinking ch. 7, p. 214) and BDA3's for a logistic coefficient is a weak prior that keeps the estimate finite (BDA3 ch. 16, p. 412). Decided: owner, 2026-11-16, #18. | differs by design |
| `boundary_limit` | `R/pk_diag_boundary.R:85` | `boundary` fails an estimate within 0.01 of 0 or 1. The right flag: an estimate there and its standard error are where the optimiser stopped (BDA3 ch. 16, p. 412), and a mode at the edge is a poor summary of a skewed likelihood (BDA3 ch. 13, p. 313). 0.2815 of low-detection fits fail it. | aligned |
| `boundary_reads_headline` | `R/pk_diag_boundary.R:93` | The `boundary` rows read the `estimates` row of each probability (an abundance row has no 0 and 1 to sit on, and loses its interval when a probability it is computed from is flagged; #12), which with covariates is one value a parameter and does not see a slope or a factor level that has run away, as under separation (BDA3 ch. 16, p. 412). So a parameter with a covariate has a second row, `boundary_fitted`, which reads every fitted value: one within the same distance of 0 or 1 whose interval, at the fit's level, reaches past one half fails. It reads fitted values and not coefficients, so it does not depend on how a design is coded (owner, 2026-11-16, #19; the rule and what it was measured to catch are in `research/recovery.md`). A fit none of whose estimates has a design, as an overlap or a richness fit is, searched for nothing and gets no row (#13). | aligned |
| `interval_follows_parameter` | `R/fit-object.R:84` | In a fit with a parameter that has a design, an estimate with none is computed from those that have one, as the abundance a removal fit gives at each site is from p (#12), and it loses its standard error and interval where any of them is flagged at a boundary; a fit with no design, as an overlap or a richness fit is, has no boundary row and nothing is taken: what is computed from a number that is where the optimiser stopped is no measurement either (BDA3 ch. 16, p. 412). `predict()` refuses a fit with no design, which has nothing to predict (#13). | aligned |
| `two_starts` | `R/pk_fit_occupancy.R:410` | Fitted from two starts; the default's fit kept unless the other is better by more than `0.001` in log-likelihood; a start that errors is dropped. Running a mode-finder from more than one start, to be sure of the mode found, is the book's practice (BDA3 ch. 13, p. 311), and a failed run heading for the edge is its description of what was found (BDA3 ch. 13, p. 313). Recorded in `research/recovery.md`. | aligned |
| `start_from_data` | `R/pk_fit_occupancy.R:372` | The second start is a crude estimate from the data: the share of sites with a detection and the detection rate there (BDA3 ch. 13, p. 312). | aligned |
| `search_form` | `R/utils.R:156` | A design of two or more columns that are not linearly dependent is searched on the Q of its QR decomposition over the rows with data, scaled so that each column has a mean square of 1, and the coefficients and their covariance are carried back to the formula as written; any other design is searched as written. Occupancy (#85) and multi-scale occupancy (#40) both search this way, occupancy with unmarked's `optim()` held to a relative tolerance of `1e-12` wherever a design is on a form. Rethinking standardises a predictor before a polynomial of it, since large values and their squares can give mistaken estimates (Rethinking ch. 4, p. 111), and BDA3 computes a linear regression through the same factorisation, for efficiency (BDA3 ch. 14, p. 356). The Hessian the fit keeps is the search's, so the `hessian` check reads the columns searched, whose scale was chosen for that check's one limit. | aligned |
| `optimiser_code` | `R/pk_diag_convergence.R:74` | `optimiser` fails unless the optimiser's own code is 0. Neither book treats a convergence code; peek measured that a code of 0 does not show a fit is right. | outside the books |
| `hessian_limit` | `R/pk_diag_convergence.R:42` | `hessian` fails unless the smallest eigenvalue is above `1e-6`: at an interior mode the matrix is positive definite (BDA3 ch. 4, p. 84), and the standard error comes from it (Rethinking ch. 2, p. 44). The limit is a number neither book sets. | aligned |
| `se_finite` | `R/pk_diag_convergence.R:84` | `standard_errors` counts coefficients with no standard error and must be 0: the computation the book says can go wrong (Rethinking ch. 2, p. 44). At an occupancy of 1 this check turns on the sign of an eigenvalue near zero, so it differs by platform; the row for occupancy has no interval there on any platform, since the boundary check flags it. | aligned |
| `checks_no_optimiser` | `R/pk_diag_convergence.R:45` | A fit that says it has no optimiser (`convergence$none`, as an overlap or a richness fit does, #13) comes back with `optimiser`, `hessian` and `standard_errors` as rows that are not run, each with the fit's reason; a fit whose optimiser cannot answer one of them names that check alone (`convergence$not_run`, as removal names `optimiser`, #95). A row not run has no verdict: it is not a pass and not a failure. What a row says when its check does not apply is peek's bookkeeping, and nothing about the books is read from it. | no bearing |
| `backend_version` | `R/utils.R:97` | A fit that wraps a package may name the oldest version its calls work with, and is refused on an older one with both versions in the message; a fit that names none asks only that the package is installed. Richness names a version of iNEXT (#14) and occupancy none of unmarked. Which version of a package a fit asks for is peek's bookkeeping, and nothing about the books is read from it. | no bearing |
| `sample_checks` | `R/pk_fit_occupancy.R:522` | `sites_with_detection`, `sites_revisited` and `visits_without_detection` must each be at least 1. With none of the first or the second the likelihood is flat in some direction, so no estimate exists (BDA3 ch. 4, p. 89); with none of the third the estimate is at the edge of its space, where the approximation behind its interval does not hold (BDA3 ch. 4, p. 91). | aligned |
| `gof_statistic` | `R/pk_fit_occupancy.R:552` | One statistic, a chi-square over detection histories, where the book picks a measure for each aspect of the data that matters (BDA3 ch. 6, p. 146). It sees detection that differs among sites and not broken closure. The statistic itself is the occupancy literature's. | differs |
| `gof_simulate_plugin` | `R/pk_fit_occupancy.R:595` | Surveys are simulated from one set of fitted values, where a predictive check averages over what the parameters might be (BDA3 ch. 6, p. 146). Follows from maximum likelihood: owner, 2026-11-16, #18. | differs by design |
| `gof_keeps_missing` | `R/pk_fit_occupancy.R:597` | A simulated survey is given the data's missing visits, not the rule that made them, where simulating data as observed depends on how they were collected (BDA3 ch. 8, p. 202). Under a protocol that stops after a first detection the fit is sound (BDA3 ch. 18, p. 450) and the check rejected 12 of 12 sound surveys (measured for this review). The check is not run where no site was visited after its first detection and some site had an occasion left, and its row and its documentation say what it assumes (#21). The simulation does not apply the rule; whether a fit should name one is #38. | differs |
| `gof_refit` | `R/pk_diag_gof.R:119` | Each simulated survey is refitted before its statistic is taken: the parametric bootstrap, a name the text of neither book holds. BDA3 names the jackknife and bootstrap among the statistical concepts whose relation to Bayesian methods it discusses (BDA3 ch. 4, p. 93); says of methods that avoid a complete probability model that there is generally no clear method for constructing an estimator to bootstrap in hypothetical replications, and that it would sooner build a probability model and check it against the data (BDA3 ch. 4, p. 96); asks for the jackknife or the bootstrap in one exercise (BDA3 ch. 4, p. 100) and for a bootstrap of the data in another (BDA3 ch. 14, p. 379); and gives the name Bayesian bootstrap to the limit of a Dirichlet process posterior (BDA3 ch. 23, p. 548), saying who introduced it (BDA3 ch. 23, p. 571). Rethinking has the word once, as an idiom (Rethinking ch. 14, p. 478). A simulated survey that cannot be refitted is left out, and the note counts them. | outside the books |
| `gof_p_value` | `R/pk_diag_gof.R:128` | The p-value is the share of simulated surveys at least as far from their fit as the data, one for each statistic a model has (removal has two since #109, read on the same simulated surveys), from 199 by default: the book's estimate (BDA3 ch. 6, p. 146). Counting the data among them is the simulation test's convention and is not on that page. It cannot be smaller than 1 in 200; at the 39 the tests use, 1 in 40. | aligned |
| `gof_alpha` | `R/pk_diag_gof.R:87` | `gof` passes at 0.05 or above, and only a large statistic fails. The book reads both tails, and offers 0.05 to 0.95 as a reasonable range (BDA3 ch. 6, p. 150 and BDA3 ch. 6, p. 151). peek's number is a calibrated classical test, 0.040 rejected where the model holds, not the posterior quantity the book's caution about accepting a model is written for. | differs |
| `gof_chat` | `R/pk_diag_gof.R:130` | c-hat, the statistic over its simulated mean, is printed in the note and used for nothing. Neither book has it. | outside the books |
| `diag_pass_fail` | `R/fit-object.R:51` | Every check is a pass or a fail against a fixed limit, with the value and the limit kept beside it. Five of the nine are exact conditions (a code and four counts); three are cuts on a continuous value (the eigenvalue, and each estimate's distance from 0 or 1), at limits neither book sets; for the one that is a test, the book reads its size and what it says of the model (BDA3 ch. 6, p. 150). A fit with covariates has one more cut for each parameter that has them. A pass does not say an estimate is sound, and the column keeps its name with that said where the fit is documented (owner, 2026-11-16, #19). | differs |
| `diag_with_every_fit` | `R/fit-object.R:82` | Every fit comes back with its checks; a failed one is a row and stops nothing. Checking a fit after it is made is the practice (Rethinking ch. 3, p. 61), and a failed check is not the end of an analysis (BDA3 ch. 6, p. 151). | aligned |
| `bar` | `R/recovery.R:30` | A standard design must show a mean error within 0.02 and a 95% interval covering in at least 0.90 of fits: recovery of known values (Rethinking ch. 3, p. 61), by errors and coverage (BDA3 ch. 10, p. 270), a frequency evaluation both books use (BDA3 ch. 4, p. 91). A count is held as `bar_count` has it, and an estimate reported with no interval to the first of the two alone (`bar_point`). | aligned |
| `bar_count` | `R/recovery.R:34` | A count is held to its bias as a share of its truth, the mean error over the mean truth, within 0.05, with the same floor on coverage: the abundance a removal fit gives at each site (#12) and the species a richness fit estimates (#14). The check is the book's, a truth picked first and compared with what the fit returns (BDA3 ch. 10, p. 270); the limit is peek's own, set at #3's gate (owner, 2026-11-15). | aligned |
| `bar_point` | `R/recovery.R:39` | An estimate reported with no interval, as the sample coverage a richness fit gives (#14), is held to its mean error alone, within the same 0.02: no interval is there to hold the truth, so its coverage is 0 and the bar does not read it. A scale the bar does not know is refused, so that a row on one is not judged by another's limits. The book's check on fake data compares the truth with intervals as well as with estimates (BDA3 ch. 10, p. 270), and for such an estimate that half is not made. That sample coverage has no interval and is held to its mean alone: owner, 2026-11-23, #14. | differs by design |
| `bar_mean_error` | `R/recovery.R:170` | Bias is the mean error on the probability scale, and for a count (removal's abundance, #12) the mean error over the truth: the book's zero-mean check (BDA3 ch. 10, p. 270). Spread is not held; BDA3 ch. 4, p. 92 defines efficiency by mean squared error. | aligned |
| `bar_coverage` | `R/recovery.R:165` | Coverage is the share of intervals holding the truth; a missing interval is a miss, and a fit flagged at a boundary has none. An estimate reported with no interval has a coverage of 0 by the same count, which the bar does not read (`bar_point`). The bar is a floor below the level the interval claims, with no ceiling, where the classical definition is at least the claimed level (BDA3 ch. 4, p. 92) and the book's check is the correct coverage (BDA3 ch. 10, p. 270). On the low-detection design 0.635 over all fits, 0.883 among the rest. A floor, not a claim of 95%: owner, 2026-11-15, #3's gate. | differs by design |
| `bar_mc_error` | `R/recovery.R:171` | The Monte Carlo error of each bias is reported, taken from each survey's mean error where a survey has a row for each site (#12), and none for coverage: saying how accurate a simulated quantity is (BDA3 ch. 10, p. 267). The bar reads the bias and not its error. | aligned |
| `bar_errors_left_out` | `R/recovery.R:147` | A fit that raises an error is counted apart and left out of bias and coverage, which is selection on whether a fit could be made (Rethinking ch. 6, p. 161). The logged run writes nothing if a standard design has one, and the tests assert none there, so the selection never reaches a design held to the bar; a hard design reports its count (#22). | aligned |
| `bar_among_the_rest` | `R/recovery.R:166` | Bias and coverage are reported again among fits with no failed check, and the bar is on all fits. Selecting on a check selects on the estimate, and selection distorts what the selected show (Rethinking ch. 6, p. 161): +0.122 over all low-detection fits, -0.027 among the rest. | aligned |
| `bar_refuses` | `data-raw/recovery_run.R:119` | The logged run writes nothing if a standard design misses the bar or has a fit that raised an error, and a limit is never loosened to pass. A bar set before the results and held to them is the analysis designed before the data are seen that the book asks of a study (Rethinking ch. 17, p. 555), where what it warns against is a model adjusted until it gives the result wanted (Rethinking ch. 4, p. 97). The book allows a change to the plan that is documented and justified, and the run allows none: it stops. The page is about a study and its data, not a simulation of a method. The verdict: owner, 2027-01-01, #83. | aligned |
| `recovery_gof_off` | `R/recovery-occupancy.R:98` | Every recovery fit runs with the goodness-of-fit check off, so no recovery number counts it; its power is measured apart, on surveys of its own. The log gives it no share and a count of 0 fits run, and says a share of fits with a failed check is over the checks that ran. How a log records a check not run is not a question either book takes up (#22). | no bearing |
| `recovery_no_gof` | `R/recovery.R:89` | Two models have no goodness-of-fit check, activity overlap and richness: each fit's own row says there is no survey to simulate, for a reason of its own (#13, #14). The logged run writes them no table of the check's power, and their fingerprint holds no statistic. Which model owes a table is the run's bookkeeping; why each has no check is read in its own file. | no bearing |
| `recovery_live` | `tests/testthat/helper-recovery.R:5` | 1,000 surveys a design, live, from one seed: many simulated data sets (BDA3 ch. 10, p. 270). The seed is the logged run's and a fit draws no random numbers, so these are its first thousand. | aligned |
| `recovery_logged` | `data-raw/recovery_run.R:32` | 2,000 surveys a design in the logged run, kept as the evidence: many simulated data sets (BDA3 ch. 10, p. 270). Its log opens with the versions of peek, unmarked and iNEXT whichever model is run, and the bundle records unmarked's and iNEXT's, so a logged run of any model needs both wrapped packages installed (#14); the log gives the bar in words, a count's and that of an estimate with no interval with it. | aligned |
| `recovery_false_alarm` | `tests/testthat/test-recovery-occupancy.R:121` | On a standard design at most 0.05 of fits may fail one of the checks that run (eight, and one more for each parameter with a covariate): the checks' own operating characteristic, measured (BDA3 ch. 4, p. 91). | aligned |
| `standard_rule` | `R/recovery-occupancy.R:21` | A design is standard with at least 60 sites, occupancy from 0.3 to 0.7, and a chance of at least 0.8 that the visits made detect the species once: where the design can work, found by simulation (Rethinking ch. 3, p. 61), and written before the results, as the book asks of an analysis (Rethinking ch. 17, p. 555). The tests hold the rule to the mean over a survey's sites, so the covariate design is standard while held to the bar at occupancies of 0.269 and 0.731. | aligned |
| `hard_case_measured` | `tests/testthat/test-recovery-occupancy-hard.R:18` | A hard case asserts the direction and rough size it was measured to have. Its limits were set from the first run, so they guard against change and are not a bar. | no bearing |
| `estimand_parameter` | `R/recovery-occupancy.R:39` | The truth a fit is held to is the parameter a survey was simulated from, which is what both books' recovery checks compare with (Rethinking ch. 3, p. 61 and BDA3 ch. 10, p. 270). The one exception is broken closure, also held to the share of its sites ever used. | aligned |
| `sim_truth` | `R/pk_sim_occupancy.R:102` | A simulated survey carries the values it was drawn from; missing visits and turnover default to 0. Dummy data from a known model (Rethinking ch. 3, p. 61). | aligned |
| `aic` | `R/pk_fit_occupancy.R:459` | AIC is on every fit and nothing compares two fits. It is defined for a point estimate such as this one (BDA3 ch. 7, p. 172). Rethinking gives three conditions for trusting it, of which a fit at a boundary fails one, and says newer criteria do better in every context (Rethinking ch. 7, p. 219). | aligned |
| `covariate_place` | `R/pk_fit_occupancy.R:240` | Occupancy takes site covariates only; detection takes site and visit covariates; each formula defaults to `~1`, one value for every site and visit. Nothing says which a covariate belongs to when it could drive both, a causal question no formula settles (Rethinking ch. 6, p. 161 and Rethinking ch. 6, p. 185). | differs |
| `design_from_kept_data` | `R/pk_fit_occupancy.R:308` | A function of a covariate is worked out from the data the fit keeps. For a rescaling that changes coefficients, not the model; for a split at the median or a spline's knots the model is the one the kept data define, as the documentation says. | no bearing |
| `offset_refused` | `R/utils.R:61` | An offset is refused, so effort enters with a free coefficient: the hypothesis the book names beside the offset, for a rate (Rethinking ch. 11, p. 357); on a logit an offset has no such exact meaning. Refused in #3's last review round, because the fit's own design had dropped it silently; no decision about effort is recorded. | differs |
| `missing_visit` | `R/pk_fit_occupancy.R:285` | A visit not made is left out of the likelihood, and a site with no visit out of the fit: sound when whether a visit was made does not depend on what it would have found, and it may depend on what earlier visits found (BDA3 ch. 18, p. 450). Tested here: visits missing completely at random and by design. | aligned |
| `missing_covariate` | `R/pk_fit_occupancy.R:269` | A covariate missing where there is data is refused: neither dropped nor filled, the two treatments the book calls unsafe. The book's own answer, to fill it within the model (Rethinking ch. 15, p. 499), is not offered. | differs |
| `state_summed_out` | `R/pk_fit_occupancy.R:550` | The likelihood is the wrapped package's, with the state summed out; in peek's own code the mixture is in the expected counts of the goodness-of-fit statistic, which is the line cited. A history with no detection is absent or missed: a mixture (Rethinking ch. 12, p. 376), named for this case (Rethinking ch. 15, p. 499), with one unobserved indicator a unit (BDA3 ch. 22, p. 520). | aligned |
| `no_site_state` | `R/pk_fit_occupancy.R:492` | The fit carries, for every fitted site, the probability that it holds the species given what its visits showed (`fit$states$site`): 1 at a site with a detection, and at a site with none the state that was summed out, computed afterwards, so nothing is given up (Rethinking ch. 15, p. 517). Its interval is a Wald interval on the logit, from every coefficient; a site with no detection has none where the boundary check flags the estimate of occupancy or detection, where its value or a fitted value behind it is stuck, or where the fit has no covariance. Recovery holds it on every design against the same formula at the simulated values and against the states the simulator drew (#20). | aligned |
| `no_false_positive` | `R/pk_sim_occupancy.R:96` | Nothing is detected where the species is absent. The model's assumption. Rethinking calls a false detection of a species plausible, on pages about falsification that fit no model (Rethinking ch. 1, p. 9), and shows an error in a recorded presence entering a model as a probability for each record, without the words false positive (Rethinking ch. 15, p. 521). peek's models assume none. Neither page is about a model of detection, which is the weak point of this verdict. The verdict: owner, 2027-01-01, #83. | differs |
| `visits_independent` | `R/pk_fit_occupancy.R:10` | Visits are independent given the site's state. The third of the model's assumptions, stated in the documentation and not tested in recovery; neither book treats it for this model. | outside the books |
| `closure_case` | `R/recovery-occupancy.R:47` | Closure broken on purpose: occupancy +0.273 against occupancy at a visit, with the interval holding it in 0.029 of fits; 0.1175 of fits flagged, and among the rest +0.243 with coverage 0.033, so none of the eight checks that ran finds it. What an estimate means outside the model's world, measured (Rethinking ch. 2, p. 19 and BDA3 ch. 6, p. 151). Closure by name is in neither book. | aligned |
| `heterogeneity_case` | `R/recovery-occupancy.R:224` | The goodness-of-fit check's power is measured on four scenarios, 200 surveys each: 0.040 rejected where the model holds, 0.545 and 1.000 where detection differs, 0.130 with closure broken. A fifth, where visits stop at a detection, is one the check is not run on (#21). A check's operating characteristic (BDA3 ch. 4, p. 91), at 99 simulated surveys, not the default. | aligned |
| `falling_p_case` | `R/recovery-occupancy.R:48` | Detection that falls by pass, fitted with one value, biases occupancy +0.057; a value for each pass brings every quantity inside the bar: a failure met by making the model larger (BDA3 ch. 6, p. 150). | aligned |
| `no_pooling` | `R/utils.R:64` | A random-effect term is refused, and each fit stands alone: no pooling, one end of a range (Rethinking ch. 13, p. 408 and BDA3 ch. 5, p. 115). No decision not to pool is recorded: the term was refused in #3's last review round because the fit's own design read it as something else, and the gate's decision on covariates says nothing of pooling. | differs |

## What should change

Nothing now. A row whose verdict is should change names its issue and is listed here by its
name. Six rows were, after #18, and each was changed by its issue: what a fit reports at a
boundary and what the boundary check reads with covariates (#19, 2026-11-16), the probability
that each site holds the species, on the fit with an interval (#20, 2026-11-17), a
goodness-of-fit check that says it was not run where the visits look stopped at a detection
(#21, 2026-11-18), and a recovery log that says what ran (#22). Whether a fit should be told a
stopping rule, so that the check can simulate it, is #38.

## What was measured

Not a change: peek is maximum likelihood on purpose (`likelihood_no_prior`). What a weak
penalty does to the hard designs and to every standard design was measured at #23 with the
wrapped package's own penalised fit (`unmarked::occuPEN()`), so that no code under `R/`
changed; how the measurement was made, and its tables, are in `research/recovery.md`, "A
penalised fit". At the three scales (sd 10, 2.5, 1.5) every standard design still meets the
bar, and at sd 2.5 and 1.5 the boundary check stops firing (at sd 10 it flags at most 0.002 of fits,
apart from the design `split`, where it flags 0.029). On the three low-detection designs every penalty lowers mean occupancy and raises mean
detection whatever the truth, so the bias falls where occupancy is 0.2 and grows where it is
0.8, and no scale brings all three within the bar. Decided (owner, 2026-11-16): peek stays
maximum likelihood. A weak penalty used as a check rather than an estimator was measured for #33
at #70: by the rule fixed before its run it adds signal on the design `small`, and building it is
#107. The penalty's bootstrap interval (#31) covered about as well as the normal approximation on
the standard designs, and less on the low-detection ones.

## The models

The pattern is read here on single-season occupancy. Each other model's own read is a file
beside this one, held by the same check. A row there that makes one of these choices in the
model's own code carries the name it has here, and a setting made in a file every model shares
is held to its row here, for each model the check reads.

- Multi-scale occupancy: `research/bayesian_alignment_multiscale.md` (#39).
- Removal: `research/bayesian_alignment_removal.md` (#52).
- Activity overlap: `research/bayesian_alignment_overlap.md` (#56).
- Richness and sample coverage: `research/bayesian_alignment_richness.md` (#80).

The bodies of #11, #12, #13 and #14 hold what this review said to each model before it was
built. One sentence of #14's, that counting species never seen is outside both books, does not
stand: the richness file's row `unseen_counted` has the pages.

## Limits of this review

- It reads the pattern; it fits nothing new. The numbers measured for it (a standard error at
  a boundary; the headline row with a factor covariate; a boundary check with a covariate;
  the fit and the goodness-of-fit check under a stop-after-detection protocol) are small
  probes to show a behaviour, not to size it. Their code is in the review's findings, archived
  under `planning/archive/` with issue 18.
- Occupancy models beyond their name, closure, independence of visits, the parametric
  bootstrap and c-hat are not in the two books. Those rows are `outside the books`.
  The rows `no_false_positive` and `bar_refuses` had that verdict from #18 until 2027-01-01,
  when each was read again with the passages a later search of both books found (#83): the
  first now differs and the second is aligned, each on a page that is about something else, a
  claim falsified and a study planned. What the
  detection literature says of each, and of closure, species never seen and a penalty's form,
  is in `research/references.md`, with its source where the store has one (#60).
- A page cited without a quote is checked to exist, to be in the chapter named where the
  page's running head gives one, and to be listed below; its meaning rests on the review that
  re-read it.
- Statements about the code hold at this file's commit. The check fails when the line a
  table row cites moves, or a line a row is anchored to changes, when one of occupancy's exported functions gains or changes a default, when
  an occupancy fit comes back with a check no row owns, or when the count of page citations it reads is not the
  count pinned. Three of its guards are tripwires and its header says what each cannot see: a
  number is held to the pool of every value in the CSVs, not to the design its sentence names;
  a row that says the code does not do a thing is held by a count of the lines of code with
  one of three sets of words; and a row holds a setting's value when the value is somewhere in
  its text. It does not see a constant inside a function body that no row anchors, or a
  function's meaning changing around a line that stands. The prose above the table cites no
  line of code: a row's is the only one, and the check holds it. It covers occupancy: each
  other model's read is its own file ("The models", above).

## The pages read

Every page cited above, as the check enumerates them.

- Rethinking: 8, 9, 19, 42, 43, 44, 49, 51, 56, 61, 97, 111, 161, 185, 214, 219, 249, 319, 357, 376, 408, 478, 499, 517, 521, 555
- BDA3: 16, 17, 18, 19, 84, 89, 90, 91, 92, 93, 96, 100, 115, 146, 150, 151, 172, 202, 245, 267, 270, 311, 312, 313, 314, 315, 316, 317, 356, 379, 412, 450, 520, 548, 571
