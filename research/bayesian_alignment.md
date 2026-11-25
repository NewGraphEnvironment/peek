# How the pattern stands against Bayesian practice

**Verified:** 2026-11-16; the goodness-of-fit rows, and every line the table cites, again on
2026-11-18 after #21 · **Issues:** #18 (this review); #3 built what it reads; its verdicts
go to #11, #12, #13 and #14 before any of them starts, and its rows outside the two books go
to #8 · **Produced by:** the code at this file's commit, read line by line; knowledge's
`statistics` store (McElreath 2020 and Gelman et al. 2013; md5
`75f15d9af1d6de482b73dc8330343135`, 4 documents, 6,579 chunks), searched to find each passage;
every passage then read on its printed page, and every quote, page and row held by
`data-raw/bayesian_alignment_check.R` (log
`data-raw/logs/bayesian_alignment/*_bayesian_alignment_check.txt`) · **Status:** review
complete; one measurement is filed as #23; #22, about the recovery log, #19, about what a
fit reports at a boundary, #20, about the state of a site with no detection, and #21, about
the goodness-of-fit check and visits that were not made, are done; what #21 left open is #38.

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
Fifty-three choices in that pattern were each tied to the line of code that makes them and
read against the two books.

**What stands.** The core of the pattern is what both books ask for. A fit is shown to
recover the values its data were simulated from, with bias and interval coverage measured,
before it is trusted. The optimiser is checked, not believed: more than one start, a crude
estimate as one of them, the curvature at the answer examined. The interval is taken on a
scale where the approximation behind it is better. A check that fails comes back with the
fit and does not end the analysis. Where an assumption is broken on purpose, what the
estimate then means is measured and said.

**Where it differs.** Four differences are decisions on the record: no prior, so an
estimate can sit at 0 or 1; goodness of fit simulated from one set of fitted values; a
bar on coverage that is a floor below the level the interval claims; and a headline estimate
with covariates that is a convention. The recovery tests
measure what the first costs: +0.122 on occupancy where detection is low and visits are few,
with 0.2815 of fits at the boundary. Nine more rows differ, among them one statistic for
goodness of fit, a cut on it, simulated surveys that keep the data's missing visits, and no
pooling; none of those nine differences is itself a decision on the record, and the one
about missing visits is open as #38.

**What should change.** Nothing now. Six rows were here and are
settled. One was changed by #21: the goodness-of-fit check simulates surveys with the data's
missing visits and not the rule that made them, so under a protocol that stops after a
detection it rejected sound surveys. It now says it was not run where no site was visited
after its first detection and some site had an occasion left, and its documentation says what
it assumes
(`gof_keeps_missing`); whether a fit should be told the rule is #38. The other five
were settled before it. One was changed by #20: a fit summed the unseen state out and never gave it back, and
now carries the probability that each site holds the species, with an interval
(`no_site_state`). Two about the recovery log were changed by #22: a check that was not run is logged as
not run, not as never having failed (`recovery_gof_off`), and the logged run refuses on a
standard design with a fit that raised an error (`bar_errors_left_out`). Two were changed by
#19: an estimate flagged at a boundary now reports no standard error and no interval, and with
covariates the boundary check reads every fitted value.

**What to measure.** One thing, as a question and not a change: for an estimate that runs to
the edge, BDA3 proposes a weak prior that keeps it finite. peek is maximum likelihood on
purpose (`likelihood_no_prior`), and what a penalty does to the hard designs has not been
measured. The section below says what a fair measurement needs.

**What this is not.** A refit of anything, or a judgement that maximum likelihood is the
wrong choice. Neither book teaches occupancy models, closure, the parametric bootstrap or
c-hat; those rows say so and stop, and what the detection literature says of each is in
`research/references.md` (#60).

## The questions, one at a time

Each part gives the principle first, then what peek does and where the books stand.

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

*What peek does.* The interval is the logit-scale interval with its ends carried back to
probabilities (`R/utils.R:13`), so it stays inside 0 and 1. The `se` column is moved across by
the delta method (`R/utils.R:12`). A coefficient gets the plain interval on the logit scale
(`R/utils.R:46`). The level defaults to 0.95 (`R/pk_fit_occupancy.R:146`).

*Where it stands.* Taking the interval on the logit scale is **aligned**: it is the book's
approximation on the scale where it is better, and on the six standard designs it covers the
truth in 0.942 to 0.966 of fits. At a boundary the row did not stand. A fit with occupancy
at 1 printed a standard error of 0.0009 beside an interval from nearly 0 to 1 (measured on the
example in `?pk_diag_boundary`): the delta method multiplies by a slope that goes to zero
there, and the logit estimate behind both is 10.7 with a standard error of 38, which is
where the optimiser stopped. By the passage above neither column is a measurement, so an
estimate the boundary check flags now keeps its value and reports neither (#19):
**aligned**. And one interval at 95% is a habit the book declines to defend:

> "It is not easy to defend the choice of 95% (5%), outside of pleas to convention." (mcelreath2020StatisticalRethinking, p. 56)

`level` is an argument, so this **differs** only in its default.

### What does the headline estimate describe? (Rethinking ch. 3; BDA3 ch. 8, 10, 16)

*The principle.* An estimand can be a parameter of the model or a statement about units,
and BDA3 gives the case for the second:

> "Estimands defined from predictive distributions are of special interest because they are not tied to any particular parametric model" (gelman_etal2013Bayesiandata, p. 202)

*What peek does.* With covariates, the `estimates` row is the model's value at the mean of
each column of the design matrix (`R/pk_fit_occupancy.R:275`), which is the mean of the
fitted logits carried back to a probability. It does not depend on how the design is coded.
For a factor it is a value no visit has: with a detection for each of three passes, the row
reported 0.306 where the passes were 0.529, 0.253 and 0.184 and the mean of the fitted values
was 0.322 (one seeded survey, measured for this review). The boundary check's first rows
read that row (`R/pk_diag_boundary.R:88`), and a row added by #19 reads every fitted value.
The truth a fit is held to in recovery is the
parameter a survey was simulated from (`R/recovery-occupancy.R:39`).

*Where it stands.* The headline row **differs by design**: it is a convention, documented,
the wrapped package's, and kept (owner, 2026-11-16, #19). The passage's kind of estimand is a statement about the surveyed sites
themselves, which the fit cannot make today (next question). No recovery target holds the
headline row when a formula has covariates, since slopes are held to the bar through
`predict()`. What the boundary check reads is now **aligned**. Where a covariate splits the
sites, occupied on one side and empty on the other, the slope runs away, which is the
separation of BDA3's logistic example (BDA3 ch. 16, p. 412), and the headline row did not see
it: on 200 such surveys it passed 81. In 77 of the 81 the optimiser's own check
failed, having reached its iteration limit, and no other check failed in any; 4 came back
with every check passed (one construction, measured for this review). The check now reads
every fitted value too, and flags a fit where one near 0 or 1 has an interval that reaches
past one half (#19; measured in `research/recovery.md`). Holding recovery to the parameter
is **aligned**: it is what both books' recovery checks compare with (Rethinking ch. 3, p. 61
and BDA3 ch. 10, p. 270).

### Is not detected the same as absent? (Rethinking ch. 12, 15; BDA3 ch. 22)

*The principle.* A zero that can arise two ways is a mixture:

> "Whenever there are different causes for the same observation, then a mixture model may be useful." (mcelreath2020StatisticalRethinking, p. 376)

Rethinking names this model as the case in point:

> "In ecology, the absence of an observation of a species is a subtle kind of observation." (mcelreath2020StatisticalRethinking, p. 499)

The unseen state is summed out of the likelihood to fit the model, and the book is explicit
that summing it out loses nothing, because it can be computed afterwards:

> "After sampling the other parameters, we can then use their samples to compute the posterior distribution of any discrete parameter that we removed." (mcelreath2020StatisticalRethinking, p. 517)

BDA3 writes the same structure as unobserved indicators, one per unit (BDA3 ch. 22, p. 520).

*What peek does.* The likelihood is unmarked's, with the state summed out; in peek's own
code the mixture is in the expected counts of the goodness-of-fit statistic
(`R/pk_fit_occupancy.R:494`). The fit carries occupancy for every site, and since #20 the
state given back: `fit$states$site` has, for each fitted site, the probability that it holds
the species given what its visits showed (`R/pk_fit_occupancy.R:436`), which is 1 at a site
with a detection.

*Where it stands.* The mixture is **aligned**, and so is giving the state back (#20): it is
what a survey is most often asked (was the species at this site). Its value is one line of
arithmetic on the fitted values; its interval is a Wald interval on the logit of that value,
which is linear in the fitted logits and logs, so it takes the uncertainty of every
coefficient. Where the boundary check flags the estimate of occupancy or of detection, a site
with no detection reports no interval, as that estimate reports none; with one occupancy for
all sites that the search ran to 1, the value is nearly 1 at every site. In any other fit a
site has no interval where its value, or a fitted value behind it, is itself stuck, or where
the fit has no covariance. With one occupancy for all sites its mean over sites is the
estimate again, so the share of surveyed sites occupied would be a new number only with
covariates or with an interval of its own, and is not reported. Neither book teaches
occupancy models beyond naming them. The model's other two assumptions, no detection where
the species is absent (`R/pk_sim_occupancy.R:96`) and visits independent given the state
(`R/pk_fit_occupancy.R:10`), are **outside the books**.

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

*What peek does.* Maximum likelihood with no penalty (`R/pk_fit_occupancy.R:346`). An
estimate within 0.01 of 0 or 1 fails the boundary check (`R/pk_diag_boundary.R:82`). On the
hard design with low detection and few visits, 0.2815 of fits fail it, occupancy is biased
+0.122 over all fits, and among the fits with no failed check it is biased -0.027.

*Where it stands.* No prior **differs by design**: peek is maximum likelihood on purpose
(owner, 2026-11-16, #18). The boundary check is **aligned**: it is the right flag for an
estimate the book calls meaningless. What the books add is that a flag need not be the end.
What a weak penalty does to the hard designs is a measurement nobody has made, and it is
filed as that (below), not as a change: a penalty moves every fit, so it
would end an ordinary fit being unmarked's own to the last digit.

### Is the optimiser believed? (Rethinking ch. 2; BDA3 ch. 4, 13)

*The principle.* A mode is found by climbing, and a climb can stop in the wrong place. To be
sure a mode that has been found is the one that matters,

> "sometimes one must run a mode-finding algorithm several times from different starting points" (gelman_etal2013Bayesiandata, p. 311)

> "Starting values may be obtained from crude parameter estimates" (gelman_etal2013Bayesiandata, p. 312)

A run that fails tends to head for the edge of the parameter space, and the answer is
another start (BDA3 ch. 13, p. 313). The curvature at the answer is what the standard error
comes from, and its computation can fail (Rethinking ch. 2, p. 44); at an interior mode the
matrix of second derivatives is positive definite (BDA3 ch. 4, p. 84), and a likelihood that
is flat in some direction means the data cannot settle the parameter (BDA3 ch. 4, p. 89).

*What peek does.* Two starts, unmarked's default and one from the share of sites with a
detection and the detection rate at those sites; the default's fit is kept unless the other's
log-likelihood is more than `0.001` higher, and a start that errors is dropped
(`R/pk_fit_occupancy.R:369`, `:337`). Then three checks: the optimiser's own code, the smallest
eigenvalue of the Hessian against `1e-6`, and no standard error missing
(`R/pk_diag_convergence.R:44`, `:35`, `:46`). Three counts say whether the data can inform
the estimates at all (`R/pk_fit_occupancy.R:466`).

*Where it stands.* **Aligned**, and the pattern's own history is the book's point made by
measurement: on one standard design 0.049 of fits are kept from the second start, because
the default start had stopped at a worse answer. Neither book says anything about an
optimiser's convergence code, so that one row is **outside the books**. The eigenvalue's
limit is a number neither book sets. At an occupancy of 1 it is the missing-standard-error
check that turns on the sign of an eigenvalue near zero and so differs between platforms
(`R/recovery.R:216`); the estimate there has no interval on any platform (#19).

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

*What peek does.* One statistic, a chi-square over detection histories
(`R/pk_fit_occupancy.R:496`); surveys simulated from the fitted values, one set of them
(`R/pk_fit_occupancy.R:539`), each given the data's own missing visits
(`R/pk_fit_occupancy.R:541`), and none simulated where no site was visited after its first
detection and some site had an occasion left, where the row says the check was not run; each
simulated survey refitted (`R/pk_diag_gof.R:82`); the
p-value as the share at least as far from their own fit, counting the data
(`R/pk_diag_gof.R:89`), from 199 surveys by default; read against 0.05 as pass or fail, in
one tail (`R/pk_diag_gof.R:65`); and c-hat printed in the note and used for nothing
(`R/pk_diag_gof.R:91`). Measured: it rejects 0.040 of surveys where the model holds, 0.545
and 1.000 where detection differs among sites, and 0.130 where closure is broken, on 200
surveys a scenario at 99 simulated surveys each.

*Where it stands.* Simulating from one set of fitted values **differs by design** (maximum
likelihood has one). Refitting each simulated survey is the parametric bootstrap, which
neither book teaches (BDA3 ch. 4, p. 96 names the bootstrap and sets it aside):
**outside the books**, with c-hat. One statistic where the book would choose a measure for
each failure that matters **differs**, and the cost is measured: broken closure passes in
0.87 of surveys. The cut **differs**, and less than it first reads: peek's number is a
calibrated classical test, rejecting 0.040 of sound surveys at 0.05, not the posterior
quantity the book's caution is written for, and the book's own reasonable range starts at
0.05. What differs is one tail where the book reads two, and a word, pass, in a table where
no check's pass says an estimate is sound. One thing was changed by #21, and still
**differs**. A simulated survey is given the data's missing visits, not the rule that made
them. Under a protocol that stops visiting a site after its first detection the fit is sound,
because visits skipped for what earlier visits showed are ignorable: on 200 such surveys mean
occupancy was 0.505 against a truth of 0.5, with coverage 0.945. The check rejected 12 of 12
such surveys (both measured for this review). The check now reads the history: where no site
was visited after its first detection, and some site had an occasion left, it is not run, its
row says why, and the documentation says the check takes the visits not made as fixed in
advance. That reading is a pattern and not the protocol, and `research/recovery.md` has what
was measured at its edges. The simulation still does not apply a rule; whether a fit should
name one is #38.

### Is the bar a fair test of a fit? (Rethinking ch. 3; BDA3 ch. 4, 10)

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
reported (BDA3 ch. 10, p. 267).

*What peek does.* On a standard design the mean error is within 0.02 and the 95% interval
covers in at least 0.90 of fits (`R/recovery.R:29`); 1,000 seeded surveys live in the tests
and 2,000 logged; a rule written before the results says which designs are standard
(`R/recovery-occupancy.R:21`); a hard case is held to what it is measured to do; and the
logged run refuses to write if a standard design misses or has a fit that raised an error
(`data-raw/recovery_run.R:118`).

*Where it stands.* **Aligned**, and it is the strongest part of the pattern. Five details
are worth carrying to the next models. The coverage bar is a floor of 0.90 for an interval
that claims 0.95, with no ceiling, by design (owner, 2026-11-15, #3's gate); a fit
flagged at a boundary has no interval and counts as a miss (#19), so on the low-detection
design coverage is 0.635 over all fits and 0.883 among the fits with no failed check. The bar
reads the bias and not its Monte Carlo error, and no error is reported for coverage. The
live and the logged runs share a seed and a fit draws no random numbers, so the live surveys
are the logged run's first thousand and not a second sample. A fit that raises an error is
left out of bias and coverage, which is selection; the tests assert there are none on a
standard design, and the logged run refuses to write if a standard design has one, so the
selection never reaches a design held to the bar, and a hard design reports its count. And
every recovery fit runs with the goodness-of-fit check off, which is sound (its power is
measured apart); the log says so, with no share for that check, and says that every share of
fits with a failed check is over the checks that ran.

### What happens to the fits that fail a check? (Rethinking ch. 6; BDA3 ch. 6)

*The principle.* Choosing cases by a criterion changes what the chosen cases show; the book
calls it the selection-distortion effect (Rethinking ch. 6, p. 161).

*What peek does.* Nothing is dropped: a failed check is a row on the fit
(`R/fit-object.R:76`), with the value it found and the limit beside the verdict
(`R/fit-object.R:45`). Recovery reports every quantity twice, over all fits and among the
fits with no failed check (`R/recovery.R:143`), and the bar is on all fits.

*Where it stands.* **Aligned**, and the second column is selection measured: on the
low-detection design the bias is +0.122 over all fits and -0.027 among the rest, because the
boundary check selects on the estimate itself. A reader who discards flagged fits and
averages what is left has a biased answer of the other sign. Pass or fail against a fixed
limit **differs** from the book's way of reading the one check that is a test, by its size
(BDA3 ch. 6, p. 150), and a pass is not a statement that an estimate is sound: the small design is biased +0.039
with almost no fit flagged.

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

*What peek does.* Occupancy may use site covariates only, detection may use site and visit
covariates (`R/pk_fit_occupancy.R:218`); an offset is refused (`R/pk_fit_occupancy.R:179`); a
visit not made is left out of the likelihood (`R/pk_fit_occupancy.R:263`); a covariate
missing where there is data is refused, never dropped or filled
(`R/pk_fit_occupancy.R:247`).

*Where it stands.* Nothing in peek says which covariate belongs on occupancy and which on
detection when one could drive both, as elevation can: **differs**, and it is a sentence for
each article more than a change to code. Refusing an offset **differs**: effort enters with a
free coefficient, the hypothesis the book names for a rate, and on a logit an offset has no
such exact meaning; it was refused in #3's last review round because the fit's own design had
dropped it silently, and no decision about effort is recorded. Leaving out visits not made
is **aligned** under the condition BDA3 states; what is tested here is visits missing
completely at random and by design. Refusing a missing covariate **differs**: it avoids the
two treatments the book calls unsafe and does not offer the book's own, which is to fill the
value within the model.

### What does the estimate mean when the model is wrong? (Rethinking ch. 2; BDA3 ch. 6)

*The principle.*

> "All statistical modeling has these two frames: the small world of the model itself and the large world we hope to deploy the model in." (mcelreath2020StatisticalRethinking, p. 19)

> "A demonstrably wrong model can still work for some purposes" (gelman_etal2013Bayesiandata, p. 151)

and the response to a failure the model can be made to fit is to make the model larger
(BDA3 ch. 6, p. 150).

*What peek does.* Three hard cases break an assumption on purpose. With closure broken
(`R/recovery-occupancy.R:47`) occupancy is +0.273 above occupancy at a visit, with the
interval holding it in 0.029 of fits, and 0.1175 of fits fail a check; among the rest the
bias is +0.243 and coverage 0.033, so none of the eight checks that ran finds it. With
detection falling by pass and one detection fitted (`R/recovery-occupancy.R:48`) occupancy is
+0.057 high, and a detection for each pass brings every quantity inside the bar.

*Where it stands.* **Aligned**: the pattern measures what the estimate means in the large
world and says it, and the falling-detection pair is the book's remedy shown working.
Closure itself is **outside the books**.

### Does anything borrow strength? (Rethinking ch. 7, 13; BDA3 ch. 5, 7)

*The principle.* Fitting each unit alone is one end of a range:

> "This means we assume that each pond tells us nothing about any other pond." (mcelreath2020StatisticalRethinking, p. 408)

> "But we are not forced to choose between complete pooling and none at all." (gelman_etal2013Bayesiandata, p. 115)

*What peek does.* A random-effect term is refused by name (`R/pk_fit_occupancy.R:182`).
Within a fit, sites with the same covariates share one occupancy and one detection; across
species and surveys each fit stands alone. AIC is on every fit
(`R/pk_fit_occupancy.R:403`) and nothing in peek compares two fits.

*Where it stands.* No pooling **differs**, and no decision not to pool is on record: the term was refused in
#3's last review round because the fit's own design read it as something else, and the gate's
decision on covariates says nothing of pooling. The cost within a fit is the heterogeneity
the goodness-of-fit scenarios measure. AIC is **aligned** for what peek fits, on BDA3's
page, which defines it for a point estimate (BDA3 ch. 7, p. 172). Rethinking is cooler:

> "AIC is of mainly historical interest now." (mcelreath2020StatisticalRethinking, p. 219)

The same page says newer criteria do better in every context, and gives three conditions for
trusting AIC. A maximum likelihood fit meets the first (flat priors) by construction; the
other two depend on the survey, and a fit at a boundary fails the second, so an AIC from a
fit at a boundary should not be compared.

## The choices

One row per choice, with the line of code that makes it. A verdict of aligned, differs by
design or differs cites a page; `differs by design` names where the decision is recorded.

| choice | where | what it does, against the books | verdict |
|---|---|---|---|
| `interval_wald_logit` | `R/utils.R:13` | The interval is the logit-scale normal interval with its ends carried back, so it stays inside 0 and 1: the quadratic approximation (Rethinking ch. 2, p. 44) on the scale where it is better (BDA3 ch. 4, p. 84), where on the probability scale it gives weight to a value the data rule out (Rethinking ch. 2, p. 43). Coverage 0.942 to 0.966 on standard designs. | aligned |
| `se_delta` | `R/utils.R:12` | The `se` column is the logit standard error times a slope that goes to zero at 0 and 1, so at a boundary it would print a value near zero beside an interval of nearly the whole scale. Neither is a measurement there: both are where the optimiser stopped (BDA3 ch. 16, p. 412). So an estimate the boundary check flags keeps its value and reports no standard error and no interval, from the fit and from `predict()`, as does a prediction that is itself stuck at 0 or 1; the coefficient table keeps both (owner, 2026-11-16, #19). | aligned |
| `interval_coefficient` | `R/utils.R:46` | A coefficient gets the plain normal interval on the logit scale, the scale it was estimated on (Rethinking ch. 2, p. 42). | aligned |
| `interval_level` | `R/pk_fit_occupancy.R:146` | Intervals default to 0.95. One interval at that level is a convention the book declines to defend, and it suggests several nested ones (Rethinking ch. 3, p. 56). `level` is an argument. | differs |
| `interval_missing` | `R/utils.R:9` | A standard error that is not finite gives an estimate with no interval, not a made one: the curvature could not be computed (Rethinking ch. 2, p. 44), and recovery counts it as not covering. | aligned |
| `estimate_at_mean` | `R/pk_fit_occupancy.R:275` | With covariates the `estimates` row is the mean of the fitted logits carried back to a probability: for a factor a value no visit has, and not the mean of the fitted values (0.306 against 0.322 in one fit). It does not depend on how the design is coded. A convention, documented, and the wrapped package's; BDA3 ch. 8, p. 202 gives the case for an estimand defined on units. No recovery target holds this row when a formula has covariates. Kept, with what it is said where the fit is documented: owner, 2026-11-16, #19. | differs by design |
| `likelihood_no_prior` | `R/pk_fit_occupancy.R:346` | Maximum likelihood with no penalty, so an estimate can be 0 or 1: the mode under a flat prior (Rethinking ch. 2, p. 44), where Rethinking's standing advice is a prior that slows learning (Rethinking ch. 7, p. 214) and BDA3's for a logistic coefficient is a weak prior that keeps the estimate finite (BDA3 ch. 16, p. 412). Decided: owner, 2026-11-16, #18. | differs by design |
| `boundary_limit` | `R/pk_diag_boundary.R:85` | `boundary` fails an estimate within 0.01 of 0 or 1. The right flag: an estimate there and its standard error are where the optimiser stopped (BDA3 ch. 16, p. 412), and a mode at the edge is a poor summary of a skewed likelihood (BDA3 ch. 13, p. 313). 0.2815 of low-detection fits fail it. | aligned |
| `boundary_reads_headline` | `R/pk_diag_boundary.R:93` | The `boundary` rows read the `estimates` row of each probability (an abundance row has no 0 and 1 to sit on, and loses its interval when a probability it is computed from is flagged; #12), which with covariates is one value a parameter and does not see a slope or a factor level that has run away, as under separation (BDA3 ch. 16, p. 412). So a parameter with a covariate has a second row, `boundary_fitted`, which reads every fitted value: one within the same distance of 0 or 1 whose interval, at the fit's level, reaches past one half fails. It reads fitted values and not coefficients, so it does not depend on how a design is coded (owner, 2026-11-16, #19; the rule and what it was measured to catch are in `research/recovery.md`). | aligned |
| `two_starts` | `R/pk_fit_occupancy.R:369` | Fitted from two starts; the default's fit kept unless the other is better by more than `0.001` in log-likelihood; a start that errors is dropped. Running a mode-finder from more than one start, to be sure of the mode found, is the book's practice (BDA3 ch. 13, p. 311), and a failed run heading for the edge is its description of what was found (BDA3 ch. 13, p. 313). Recorded in `research/recovery.md`. | aligned |
| `start_from_data` | `R/pk_fit_occupancy.R:337` | The second start is a crude estimate from the data: the share of sites with a detection and the detection rate there (BDA3 ch. 13, p. 312). | aligned |
| `optimiser_code` | `R/pk_diag_convergence.R:57` | `optimiser` fails unless the optimiser's own code is 0. Neither book treats a convergence code; peek measured that a code of 0 does not show a fit is right. | outside the books |
| `hessian_limit` | `R/pk_diag_convergence.R:35` | `hessian` fails unless the smallest eigenvalue is above `1e-6`: at an interior mode the matrix is positive definite (BDA3 ch. 4, p. 84), and the standard error comes from it (Rethinking ch. 2, p. 44). The limit is a number neither book sets. | aligned |
| `se_finite` | `R/pk_diag_convergence.R:59` | `standard_errors` counts coefficients with no standard error and must be 0: the computation the book says can go wrong (Rethinking ch. 2, p. 44). At an occupancy of 1 this check turns on the sign of an eigenvalue near zero, so it differs by platform; the row for occupancy has no interval there on any platform, since the boundary check flags it. | aligned |
| `sample_checks` | `R/pk_fit_occupancy.R:466` | `sites_with_detection`, `sites_revisited` and `visits_without_detection` must each be at least 1. With none of the first or the second the likelihood is flat in some direction, so no estimate exists (BDA3 ch. 4, p. 89); with none of the third the estimate is at the edge of its space, where the approximation behind its interval does not hold (BDA3 ch. 4, p. 91). | aligned |
| `gof_statistic` | `R/pk_fit_occupancy.R:496` | One statistic, a chi-square over detection histories, where the book picks a measure for each aspect of the data that matters (BDA3 ch. 6, p. 146). It sees detection that differs among sites and not broken closure. The statistic itself is the occupancy literature's. | differs |
| `gof_simulate_plugin` | `R/pk_fit_occupancy.R:539` | Surveys are simulated from one set of fitted values, where a predictive check averages over what the parameters might be (BDA3 ch. 6, p. 146). Follows from maximum likelihood: owner, 2026-11-16, #18. | differs by design |
| `gof_keeps_missing` | `R/pk_fit_occupancy.R:541` | A simulated survey is given the data's missing visits, not the rule that made them, where simulating data as observed depends on how they were collected (BDA3 ch. 8, p. 202). Under a protocol that stops after a first detection the fit is sound (BDA3 ch. 18, p. 450) and the check rejected 12 of 12 sound surveys (measured for this review). Since #21 the check is not run where no site was visited after its first detection and some site had an occasion left, and its row and its documentation say what it assumes. The simulation does not apply the rule; whether a fit should name one is #38. | differs |
| `gof_refit` | `R/pk_diag_gof.R:86` | Each simulated survey is refitted before its statistic is taken: the parametric bootstrap, which neither book teaches (BDA3 ch. 4, p. 96 names the bootstrap only). A simulated survey that cannot be refitted is left out, and the note counts them. | outside the books |
| `gof_p_value` | `R/pk_diag_gof.R:93` | The p-value is the share of simulated surveys at least as far from their fit as the data, from 199 by default: the book's estimate (BDA3 ch. 6, p. 146). Counting the data among them is the simulation test's convention and is not on that page. It cannot be smaller than 1 in 200; at the 39 the tests use, 1 in 40. | aligned |
| `gof_alpha` | `R/pk_diag_gof.R:69` | `gof` passes at 0.05 or above, and only a large statistic fails. The book reads both tails, and offers 0.05 to 0.95 as a reasonable range (BDA3 ch. 6, p. 150 and BDA3 ch. 6, p. 151). peek's number is a calibrated classical test, 0.040 rejected where the model holds, not the posterior quantity the book's caution about accepting a model is written for. | differs |
| `gof_chat` | `R/pk_diag_gof.R:95` | c-hat, the statistic over its simulated mean, is printed in the note and used for nothing. Neither book has it. | outside the books |
| `diag_pass_fail` | `R/fit-object.R:46` | Every check is a pass or a fail against a fixed limit, with the value and the limit kept beside it. Five of the nine are exact conditions (a code and four counts); three are cuts on a continuous value (the eigenvalue, and each estimate's distance from 0 or 1), at limits neither book sets; for the one that is a test, the book reads its size and what it says of the model (BDA3 ch. 6, p. 150). A fit with covariates has one more cut for each parameter that has them. A pass does not say an estimate is sound, and the column keeps its name with that said where the fit is documented (owner, 2026-11-16, #19). | differs |
| `diag_with_every_fit` | `R/fit-object.R:77` | Every fit comes back with its checks; a failed one is a row and stops nothing. Checking a fit after it is made is the practice (Rethinking ch. 3, p. 61), and a failed check is not the end of an analysis (BDA3 ch. 6, p. 151). | aligned |
| `bar` | `R/recovery.R:30` | A standard design must show a mean error within 0.02 and a 95% interval covering in at least 0.90 of fits: recovery of known values (Rethinking ch. 3, p. 61), by errors and coverage (BDA3 ch. 10, p. 270), a frequency evaluation both books use (BDA3 ch. 4, p. 91). | aligned |
| `bar_mean_error` | `R/recovery.R:170` | Bias is the mean error on the probability scale, and for a count (removal's abundance, #12) the mean error over the truth: the book's zero-mean check (BDA3 ch. 10, p. 270). Spread is not held; BDA3 ch. 4, p. 92 defines efficiency by mean squared error. | aligned |
| `bar_coverage` | `R/recovery.R:165` | Coverage is the share of intervals holding the truth; a missing interval is a miss, and a fit flagged at a boundary has none. The bar is a floor below the level the interval claims, with no ceiling, where the classical definition is at least the claimed level (BDA3 ch. 4, p. 92) and the book's check is the correct coverage (BDA3 ch. 10, p. 270). On the low-detection design 0.635 over all fits, 0.883 among the rest. A floor, not a claim of 95%: owner, 2026-11-15, #3's gate. | differs by design |
| `bar_mc_error` | `R/recovery.R:171` | The Monte Carlo error of each bias is reported, taken from each survey's mean error where a survey has a row for each site (#12), and none for coverage: saying how accurate a simulated quantity is (BDA3 ch. 10, p. 267). The bar reads the bias and not its error. | aligned |
| `bar_errors_left_out` | `R/recovery.R:147` | A fit that raises an error is counted apart and left out of bias and coverage, which is selection on whether a fit could be made (Rethinking ch. 6, p. 161). The logged run writes nothing if a standard design has one, and the tests assert none there, so the selection never reaches a design held to the bar; a hard design reports its count. Changed by #22. | aligned |
| `bar_among_the_rest` | `R/recovery.R:166` | Bias and coverage are reported again among fits with no failed check, and the bar is on all fits. Selecting on a check selects on the estimate, and selection distorts what the selected show (Rethinking ch. 6, p. 161): +0.122 over all low-detection fits, -0.027 among the rest. | aligned |
| `bar_refuses` | `data-raw/recovery_run.R:119` | The logged run writes nothing if a standard design misses the bar or has a fit that raised an error, and a limit is never loosened to pass. Neither book sets such a rule; BDA3 ch. 6, p. 150 raises the worry of a test chosen after seeing the data, and does not adjust for it. | outside the books |
| `recovery_gof_off` | `R/recovery-occupancy.R:98` | Every recovery fit runs with the goodness-of-fit check off, so no recovery number counts it; its power is measured apart, on surveys of its own. The log gives it no share and a count of 0 fits run, and says a share of fits with a failed check is over the checks that ran. How a log records a check not run is not a question either book takes up. Changed by #22. | no bearing |
| `recovery_live` | `tests/testthat/test-recovery-occupancy.R:10` | 1,000 surveys a design, live, from one seed: many simulated data sets (BDA3 ch. 10, p. 270). The seed is the logged run's and a fit draws no random numbers, so these are its first thousand. | aligned |
| `recovery_logged` | `data-raw/recovery_run.R:32` | 2,000 surveys a design in the logged run, kept as the evidence: many simulated data sets (BDA3 ch. 10, p. 270). | aligned |
| `recovery_false_alarm` | `tests/testthat/test-recovery-occupancy.R:124` | On a standard design at most 0.05 of fits may fail one of the checks that run (eight, and one more for each parameter with a covariate): the checks' own operating characteristic, measured (BDA3 ch. 4, p. 91). | aligned |
| `standard_rule` | `R/recovery-occupancy.R:21` | A design is standard with at least 60 sites, occupancy from 0.3 to 0.7, and a chance of at least 0.8 that the visits made detect the species once: where the design can work, found by simulation (Rethinking ch. 3, p. 61), and written before the results. The tests hold the rule to the mean over a survey's sites, so the covariate design is standard while held to the bar at occupancies of 0.269 and 0.731. | aligned |
| `hard_case_measured` | `tests/testthat/test-recovery-occupancy.R:155` | A hard case asserts the direction and rough size it was measured to have. Its limits were set from the first run, so they guard against change and are not a bar. | no bearing |
| `estimand_parameter` | `R/recovery-occupancy.R:39` | The truth a fit is held to is the parameter a survey was simulated from, which is what both books' recovery checks compare with (Rethinking ch. 3, p. 61 and BDA3 ch. 10, p. 270). The one exception is broken closure, also held to the share of its sites ever used. | aligned |
| `sim_truth` | `R/pk_sim_occupancy.R:102` | A simulated survey carries the values it was drawn from; missing visits and turnover default to 0. Dummy data from a known model (Rethinking ch. 3, p. 61). | aligned |
| `aic` | `R/pk_fit_occupancy.R:403` | AIC is on every fit and nothing compares two fits. It is defined for a point estimate such as this one (BDA3 ch. 7, p. 172). Rethinking gives three conditions for trusting it, of which a fit at a boundary fails one, and says newer criteria do better in every context (Rethinking ch. 7, p. 219). | aligned |
| `covariate_place` | `R/pk_fit_occupancy.R:218` | Occupancy takes site covariates only; detection takes site and visit covariates; each formula defaults to `~1`, one value for every site and visit. Nothing says which a covariate belongs to when it could drive both, a causal question no formula settles (Rethinking ch. 6, p. 161 and Rethinking ch. 6, p. 185). | differs |
| `design_from_kept_data` | `R/pk_fit_occupancy.R:286` | A function of a covariate is worked out from the data the fit keeps. For a rescaling that changes coefficients, not the model; for a split at the median or a spline's knots the model is the one the kept data define, as the documentation says. | no bearing |
| `offset_refused` | `R/pk_fit_occupancy.R:179` | An offset is refused, so effort enters with a free coefficient: the hypothesis the book names beside the offset, for a rate (Rethinking ch. 11, p. 357); on a logit an offset has no such exact meaning. Refused in #3's last review round, because the fit's own design had dropped it silently; no decision about effort is recorded. | differs |
| `missing_visit` | `R/pk_fit_occupancy.R:263` | A visit not made is left out of the likelihood, and a site with no visit out of the fit: sound when whether a visit was made does not depend on what it would have found, and it may depend on what earlier visits found (BDA3 ch. 18, p. 450). Tested here: visits missing completely at random and by design. | aligned |
| `missing_covariate` | `R/pk_fit_occupancy.R:247` | A covariate missing where there is data is refused: neither dropped nor filled, the two treatments the book calls unsafe. The book's own answer, to fill it within the model (Rethinking ch. 15, p. 499), is not offered. | differs |
| `state_summed_out` | `R/pk_fit_occupancy.R:494` | A history with no detection is absent or missed, the state summed out: a mixture (Rethinking ch. 12, p. 376), named for this case (Rethinking ch. 15, p. 499), with one unobserved indicator a unit (BDA3 ch. 22, p. 520). | aligned |
| `no_site_state` | `R/pk_fit_occupancy.R:436` | The fit carries, for every fitted site, the probability that it holds the species given what its visits showed (`fit$states$site`): 1 at a site with a detection, and at a site with none the state that was summed out, computed afterwards, so nothing is given up (Rethinking ch. 15, p. 517). Its interval is a Wald interval on the logit, from every coefficient; a site with no detection has none where the boundary check flags the estimate of occupancy or detection, or where its value or a fitted value behind it is stuck. Recovery holds it on every design against the same formula at the simulated values and against the states the simulator drew. Changed by #20. | aligned |
| `no_false_positive` | `R/pk_sim_occupancy.R:96` | Nothing is detected where the species is absent. The model's assumption; neither book treats a false detection. | outside the books |
| `visits_independent` | `R/pk_fit_occupancy.R:10` | Visits are independent given the site's state. The third of the model's assumptions, stated in the documentation and not tested in recovery; neither book treats it for this model. | outside the books |
| `closure_case` | `R/recovery-occupancy.R:47` | Closure broken on purpose: occupancy +0.273 against occupancy at a visit, 0.1175 of fits flagged, +0.243 among the rest. What an estimate means outside the model's world, measured (Rethinking ch. 2, p. 19 and BDA3 ch. 6, p. 151). Closure by name is in neither book. | aligned |
| `heterogeneity_case` | `R/recovery-occupancy.R:224` | The goodness-of-fit check's power is measured on four scenarios: 0.040 rejected where the model holds, 0.545 and 1.000 where detection differs, 0.130 with closure broken. A fifth, where visits stop at a detection, is one the check is not run on (#21). A check's operating characteristic (BDA3 ch. 4, p. 91), at 99 simulated surveys, not the default. | aligned |
| `falling_p_case` | `R/recovery-occupancy.R:48` | Detection that falls by pass, fitted with one value, biases occupancy +0.057; a value for each pass brings it inside the bar: a failure met by making the model larger (BDA3 ch. 6, p. 150). | aligned |
| `no_pooling` | `R/pk_fit_occupancy.R:182` | A random-effect term is refused, and each fit stands alone: no pooling, one end of a range (Rethinking ch. 13, p. 408 and BDA3 ch. 5, p. 115). No decision not to pool is recorded: the term was refused in #3's last review round because the fit's own design read it as something else. | differs |

## What should change

Each is an issue, so it is planned and reviewed on its own. What a `pk_fit` carries or
reports is the owner's to decide, so those are filed as questions, with options. The first of
them is settled (#19, 2026-11-16): what a fit reports at a boundary, and what the boundary
check reads with covariates. Its two rows are now aligned, and the two questions it carried
about the headline row and the word pass were answered by keeping both and saying what each
is. The second is settled too (#20, 2026-11-17): a fit carries the probability that each
site holds the species, at `fit$states$site`, with an interval.

The third is settled as well (#21, 2026-11-18): the goodness-of-fit check says it was not run
where no site was visited after its first detection and some site had an occasion left, and
its documentation says it takes the visits not made as fixed in advance. Whether a fit should be told a stopping rule, so that
the check can simulate it, is #38.

## What to measure

Not a change: peek is maximum likelihood on purpose (`likelihood_no_prior`).

- **A penalised fit on the hard designs.** What a weak penalty does to the hard designs and
  to every standard design, measured with the wrapped package's own penalised fit
  (`unmarked::occuPEN()`), so that no code under `R/` changes. Of its three penalties only one
  runs for a model with no covariates, and its weight is zero unless set. That one pulls
  every coefficient toward zero on the logit scale, which is a probability of one half, for
  detection as well as occupancy: on one low-detection survey occupancy went from 0.999 to
  0.492 to 0.348 as the weight went from 0 to 0.5 to 2 (measured for this review). True
  occupancy is one half in three of the five hard designs, so the measurement needs designs
  whose truth is elsewhere and a weight fixed by a rule before any result. It is read against
  the detection literature (#8), since the form of the penalty is not the two books'. #23.
  Measured at #23 (`research/recovery.md`, "A penalised fit"): at the three scales (sd 10,
  2.5, 1.5) every standard design still meets the bar, and at sd 2.5 and 1.5 the boundary check
  stops firing (at sd 10 it flags at most 0.002 of fits). On the three low-detection designs
  every penalty lowers mean occupancy and raises mean detection whatever the truth, so the bias falls
  where occupancy is 0.2 and grows where it is 0.8, and no scale brings all three within the
  bar. Decided (owner, 2026-11-16): peek stays maximum likelihood; a weak penalty used as a check
  rather than an estimator is #33.

## The starting list

The issue's twelve rows were predictions. Each was read against the code before a book was
opened.

| # | the starting row | what the code does | the row |
|---|---|---|---|
| 1 | a Wald interval on the logit scale, standard error by the delta method | The interval's ends are carried back from the logit scale; the delta method gives only the `se` column; with covariates the row is the mean fitted logit carried back. | sharpened |
| 2 | maximum likelihood with no prior, so an estimate can sit at 0 or 1 | As written: +0.122, with 0.2835 of fits failing a check. | stood |
| 3 | a fit run from two starts, the higher likelihood kept | The default's fit is kept unless the other is better by more than `0.001`; a start that errors is dropped uncompared. | wrong as written |
| 4 | goodness of fit as a bootstrap chi-square p-value read against 0.05 | As written, in one tail, and each simulated survey is refitted, from one set of fitted values, with the data's missing visits; c-hat is printed and unused. | sharpened |
| 5 | the bar: mean within 0.02 and 95% intervals covering in at least 90% of 1,000 fits | As written; also a floor with no ceiling, errored fits left out, the goodness-of-fit check off, and a limit on the share of flagged fits. | sharpened |
| 6 | diagnostics as pass or fail against fixed limits | Nine rows, each keeping its value and limit beside the verdict; the boundary check read the headline row only, until #19. | sharpened |
| 7 | AIC on every fit | As written, and nothing compares two fits. | stood |
| 8 | covariates by formula, with nothing said about which covariate belongs where | One thing is said: occupancy takes site covariates only. An offset and a random effect are refused. | wrong in part |
| 9 | not detected as a mixture of absent and missed | As written, and the state was never given back; since #20 it is. | stood, with a gap |
| 10 | closure broken: occupancy biased +0.273 and no check catches it | The bias is as written; 0.1175 of fits fail a check and the bias among the rest is +0.243. | sharpened |
| 11 | no pooling across sites, species or surveys | As written; a random effect is refused by name, and no decision not to pool is recorded. | stood |
| 12 | the rule for a standard design: detection of 0.8 or more | The 0.8 is the chance that the visits made detect the species at least once, not a detection at one visit. | wrong as written |

## What this means for each model

One paragraph each, written into the issue's body before it starts.

**#11, multi-scale occupancy.** Its recommendation is peek's own likelihood and optimiser,
with wrapping `goccu()` still a question at its gate; if it keeps its own, the optimiser rows
apply in full: fit from more than one start, one of them a crude estimate from the data, and
check the curvature (`two_starts`, `start_from_data`, `hessian_limit`). It is the only other
model with covariates, on three parameters, and what it copies there is settled (#19): the
headline row stays the value at the mean of the design, the boundary check reads every fitted
value of each parameter, an estimate it flags reports no standard error and no interval, and
`predict()` gives none for a value that is itself stuck at 0 or 1
(`estimate_at_mean`, `boundary_reads_headline`, `se_delta`); its hard case with DNA in nearly
every sample is a boundary, so those rows will have no interval. Each of its fit functions ends
in `fit_checked()`, which is where that happens. It
has two unseen states where occupancy has one, and the place for each is settled (#20): a table
of `fit$states` named for the state, one row per unit, with a Wald interval on the logit and
the boundary rule applied in `fit_checked()` (`no_site_state`); its gate decides only what its
second table is called and what its rows are. With one sample a site the likelihood is flat between occupancy
and DNA in a sample, which its planned sample check is right to flag (`sample_checks`).
Choose its goodness-of-fit statistic for the failure that matters to it (`gof_statistic`). A
protocol that skips replicates because of what earlier ones showed leaves the likelihood as it
was; whether the estimate stays sound is measured for occupancy and not for this model, so
its recovery designs should include such a rule, and the check's simulation has to reproduce
it, or the model says with `gof_skip` that its check does not apply, as occupancy's does
since #21 (`gof_keeps_missing`). Its optimiser can raise,
which its logged run refuses on a standard design, as occupancy's does (`bar_errors_left_out`). A false positive
from contamination is outside the model and outside both books (`no_false_positive`).

**#12, removal.** It plans peek's own likelihood with abundance as a parameter, so abundance
at a site is already a statement about that site, the kind of estimand `estimate_at_mean`'s
page favours. Catches that do not decline put the
estimate at infinity, which is like the case on BDA3's separation page in a model that is not
a logistic regression (`boundary_limit`, `se_delta`): whatever the optimiser returns there is
not a measurement. Leaving such a site out of a mean is selection on the estimate
(`bar_among_the_rest`); the issue leaves the rule to its gate, and what this review adds is
that a rule which drops them should say how many. Decide the scale its interval is taken on by where the
normal approximation is better (`interval_wald_logit`). The issue plans a fixed number of
passes. If a protocol ever stops on what earlier passes caught, that leaves the likelihood as
it was; for occupancy it was measured to leave the estimate sound, and for removal nothing is
measured, so a recovery design should then include the rule, and a goodness-of-fit
simulation has to reproduce it, or the model says with `gof_skip` that its check does not
apply, as occupancy's does since #21 (`gof_keeps_missing`). Its optimiser can raise, and its logged
run then refuses on a standard design (`bar_errors_left_out`).

**#13, activity overlap.** It has no likelihood, so the log-likelihood, AIC, the two starts
and the goodness-of-fit bootstrap have nothing to hold (`aic`, `two_starts`, `gof_refit`). It is an estimator with a resampling
interval, judged by its frequency properties, which BDA3 finds the less satisfactory way:
"we find it more satisfactory to construct a joint probability distribution and check it against the data (as in Chapter 6) than to construct an estimator and evaluate its frequency properties" (gelman_etal2013Bayesiandata, p. 96).
That is a difference for its article to state, not one to remove: the bar is how peek judges
every model (`bar`). Its hard case is a true overlap of 1, where the truth and not the
estimate is at the edge, and the issue expects the estimator to be biased low there, so a
flag on the estimate's distance from 1, as `boundary_limit` is, would not fire. The nearest thing in the books is an analogy, since #13 has no
model: for a true value on the boundary,
"the normal distribution will not necessarily be appropriate, even in the limit" (gelman_etal2013Bayesiandata, p. 90).
Its interval there has to be measured and not assumed (`bar_coverage`).

**#14, richness.** Like #13 it has no likelihood, so the same parts of the fit are empty, and
its interval is the wrapped package's (`aic`, `gof_refit`). It wraps estimators, not a model
of the species. The nearest thing the books offer is to treat the species'
detection probabilities as draws from one distribution, the pooling of `no_pooling`'s pages;
those pages pool units that were observed, and counting species never seen is outside both
books (#8). That is a difference for its gate to choose and its article to state.
An estimator that is a lower bound may not meet a two-sided coverage bar (`bar_coverage`);
the issue plans to measure it, and its gate should say what the bar is for a bound before any
result exists. Its truth can be the
species at these sites or in a wider pool, and the gate should say which
(`estimand_parameter`).

## Limits of this review

- It reads the pattern; it fits nothing new. The numbers measured for it (a standard error at
  a boundary; the headline row with a factor covariate; a boundary check with a covariate;
  the fit and the goodness-of-fit check under a stop-after-detection protocol) are small
  probes to show a behaviour, not to size it. Their code is in the review's findings, archived
  under `planning/archive/` with issue 18.
- Occupancy models, closure, independence of visits, the parametric bootstrap, c-hat and
  false detections are not in the two books. Those rows are `outside the books`. What the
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
  function's meaning changing around a line that stands. A line cited in the prose above the
  table is held by nothing: two had gone stale and were corrected on 2026-11-18, when each
  was read against the code. It covers occupancy: another model's
  functions ask for no row here until its issue adds the model to the check.

## The pages read

Every page cited above, as the check enumerates them.

- Rethinking: 19, 42, 43, 44, 56, 61, 161, 185, 214, 219, 357, 376, 408, 499, 517
- BDA3: 84, 89, 90, 91, 92, 96, 115, 146, 150, 151, 172, 202, 267, 270, 311, 312, 313, 314, 315, 316, 317, 412, 450, 520
