# How the pattern stands against Bayesian practice

**Verified:** 2026-11-16 · **Issues:** #18 (this review); #3 built what it reads; its verdicts
go to #11, #12, #13 and #14 before any of them starts, and its rows outside the two books go
to #8 · **Produced by:** the code at this file's commit, read line by line; knowledge's
`statistics` store (McElreath 2020 and Gelman et al. 2013; md5
`75f15d9af1d6de482b73dc8330343135`, 4 documents, 6,579 chunks), searched to find each passage;
every passage then read on its printed page, and every quote, page and row held by
`data-raw/bayesian_alignment_check.R` (log
`data-raw/logs/bayesian_alignment/*_bayesian_alignment_check.txt`) · **Status:** review
complete; what should change is filed as issues (below).

The two books are McElreath, *Statistical Rethinking*, 2nd ed. (2020; Rethinking) and Gelman
et al., *Bayesian Data Analysis*, 3rd ed. (2013; BDA3). Pages are the printed ones. Quotes are
one sentence or less, and only where a passage decides a row; each carries its citekey, the
form the check reads. The numbers are from `research/recovery*.csv`, the logged run of
`research/recovery.md`.

## In brief

**What was read.** peek fits single-season occupancy by maximum likelihood, wrapped from
`unmarked`, and around it sets a pattern the next four models copy: a Wald interval on the
logit scale, two starts, nine checks returned with every fit, a goodness-of-fit test by
simulation, and a bar every model must clear on surveys simulated from known values. Fifty
choices in that pattern were each tied to the line of code that makes them and read against
the two books.

**What stands.** The core of the pattern is what both books ask for. A fit is shown to
recover the values its data were simulated from, with bias and interval coverage measured,
before it is trusted. The optimiser is checked, not believed: more than one start, a crude
estimate as one of them, the curvature at the answer examined. The interval is taken on a
scale where the approximation behind it is better. A check that fails comes back with the
fit and does not end the analysis. Where an assumption is broken on purpose, what the
estimate then means is measured and said.

**Where it differs, by design.** peek has no prior, so an estimate can sit at 0 or 1; it
reads goodness of fit from one statistic, simulated from one set of fitted values, against a
cut; it does not pool across sites, species or surveys; its bar is a floor on coverage, with
no ceiling. Each follows from choosing maximum likelihood with frequentist recovery tests,
and the recovery tests are what measure the cost: +0.122 on occupancy where detection is low
and visits are few, with 0.2815 of fits at the boundary.

**What should change.** Five things, each its own issue, and four of them change what a fit
carries or reports. A fit sums the unseen state out and never gives it back: no probability
that a site with no detection holds the species. With covariates, the headline estimate is a
value at the mean of the design's columns, which for a factor is a value no visit has. At a
boundary the fit prints a standard error near zero beside an interval from nearly 0 to
nearly 1. The goodness-of-fit row says pass, where both the book and peek's own measurement
say a pass is weak evidence. The books name a remedy for an estimate at the boundary, a
penalty that keeps a mode off it, and it has not been measured here. The fifth is a defect
in the evidence, not the fit: a check that was not run is logged as never having failed.

**What this is not.** A refit of anything, or a judgement that maximum likelihood is the
wrong choice. Neither book teaches occupancy models, closure, the parametric bootstrap or
c-hat; those rows say so and stop, and wait on the detection literature (#8).

## The questions, one at a time

Each part gives the principle first, then what peek does and where the books stand.

### Is the interval a fair summary? (Rethinking ch. 2, 3; BDA3 ch. 4)

*The principle.* A maximum likelihood estimate with its standard error is one case of an
approximation both books use, a normal curve fitted at the peak:

> "The quadratic approximation, either with a uniform prior or with a lot of data, is often equivalent to a maximum likelihood estimate (MLE) and its standard error." (mcelreath2020StatisticalRethinking, p. 44)

It gets better with data, at a rate that depends on the model, and the book is plain that it
can stay poor:

> "In some models, the quadratic approximation can remain terrible even with thousands of samples." (mcelreath2020StatisticalRethinking, p. 44)

Taken on the probability scale it can put weight on values that cannot happen (Rethinking
ch. 2, p. 43, where the curve reaches past a proportion of one). BDA3 builds its normal
approximation on a transformed scale for that reason (BDA3 ch. 4, p. 84), and says where the
approximation stops holding: at a parameter on the edge of its space,

> "the normal distribution will not necessarily be appropriate, even in the limit" (gelman_etal2013Bayesiandata, p. 90)

and in the tails for any finite sample (BDA3 ch. 4, p. 91).

*What peek does.* The interval is the logit-scale interval with its ends carried back to
probabilities (`R/utils.R:13`), so it stays inside 0 and 1. The `se` column is moved across by
the delta method (`R/utils.R:12`). A coefficient gets the plain interval on the logit scale
(`R/utils.R:22`). The level defaults to 0.95 (`R/pk_fit_occupancy.R:97`).

*Where it stands.* Taking the interval on the logit scale is **aligned**: it is the book's
approximation on the scale where it is better, and on the six standard designs it covers the
truth in 0.942 to 0.966 of fits. Two things do not stand. At a boundary the two columns of
one row disagree: a fit with occupancy at 1 prints a standard error under 0.001 beside an
interval from nearly 0 to 1 (measured on the example in `?pk_diag_boundary`), because the
delta method multiplies by a slope that goes to zero there. That is the approximation
failing where BDA3 says it fails, shown as a small number: **should change**. And one
interval at 95% is a habit the book declines to defend:

> "It is not easy to defend the choice of 95% (5%), outside of pleas to convention." (mcelreath2020StatisticalRethinking, p. 56)

`level` is an argument, so this **differs** only in its default.

### What does the headline estimate describe? (BDA3 ch. 8)

*The principle.* An estimand can be a parameter of the model or a statement about units,
and BDA3 prefers the second where it can be had:

> "Estimands defined from predictive distributions are of special interest because they are not tied to any particular parametric model" (gelman_etal2013Bayesiandata, p. 202)

*What peek does.* With covariates, the `estimates` row is the model's value at the mean of
each column of the design matrix (`R/pk_fit_occupancy.R:224`). For a numeric covariate that is
the value at its mean. For a factor it is a blend of the levels in the proportions they
occur: with a detection for each of three passes, the row reported 0.306 where the three
passes were 0.529, 0.253 and 0.184 and the mean over visits was 0.322 (one seeded survey,
measured for this review). The boundary check reads the same row. The truth a fit is held to
in recovery is the parameter a survey was simulated from (`R/recovery-occupancy.R:36`), not
the share of the surveyed sites that held the species.

*Where it stands.* The row is tied to how the design matrix happens to be coded, which is
the dependence the passage warns of: **should change**, as a question of what the row should
be (the mean of the fitted values, or no row at all when a formula has covariates). Holding
recovery to the parameter **differs**: it is the superpopulation reading, and BDA3 notes
that where most units are observed, inference about the units themselves leans less on the
model (BDA3 ch. 8, p. 202). peek cannot make that second kind of statement today, because
of the next question.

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
(`R/pk_fit_occupancy.R:396`). The fit carries occupancy for every site
(`R/pk_fit_occupancy.R:357`) and nothing that says how likely a site with no detection is to
hold the species.

*Where it stands.* The mixture is **aligned**. Not giving the state back **should change**:
it is the one quantity a reader of a survey most often wants (was the species at this site),
it follows from the fitted values by one line of arithmetic, and it is what a statement about
the surveyed sites themselves is built from. Neither book teaches occupancy models beyond
naming them, and neither treats a detection where the species is absent; that assumption
(`R/pk_sim_occupancy.R:96`) is **outside the books**.

### Can an estimate sit at 0 or 1? (Rethinking ch. 3, 7, 11; BDA3 ch. 13)

*The principle.* With no prior, the answer to a small survey can be the edge of the scale.
Rethinking's own example is three successes in three trials:

> "It is highly skewed, having its maximum value at the boundary, p = 1." (mcelreath2020StatisticalRethinking, p. 56)

A flat prior is not a neutral one on this scale either:

> "A flat Normal(0,10) prior on the intercept produces a very non-flat prior distribution on the outcome scale." (mcelreath2020StatisticalRethinking, p. 328)

and a prior that slows learning from the sample is the book's standing advice (Rethinking
ch. 7, p. 214). BDA3 takes up the case peek is in, a mode used as the estimate:

> "If the posterior is asymmetric, however, the mode can be a poor point estimate." (gelman_etal2013Bayesiandata, p. 313)

Its example mode lands on the boundary (BDA3 ch. 13, p. 314), in a simulation of its own it
does so over one time in ten (BDA3 ch. 13, p. 317), and its remedy is made for exactly this
use:

> "All these priors are intended for use in constructing penalized likelihood (posterior mode) estimates" (gelman_etal2013Bayesiandata, p. 315)

with the purpose restated a page on (BDA3 ch. 13, p. 316).

*What peek does.* Maximum likelihood with no penalty (`R/pk_fit_occupancy.R:295`). An
estimate within 0.01 of 0 or 1 fails the boundary check (`R/pk_diag_boundary.R:31`). On the
hard design with low detection and few visits, 0.2815 of fits fail it, occupancy is biased
+0.122 over all fits, and among the fits with no failed check it is biased -0.027.

*Where it stands.* No prior **differs by design**: peek is maximum likelihood on purpose
(owner, 2026-11-16, #18). The boundary check is the right flag. What the books add is that a
flag need not be the end: a weak penalty that keeps a mode off the edge is a named method,
intended for point estimates, and whether it brings the hard designs nearer the bar is a
measurement nobody has made. **Should change**, as that measurement, with the owner deciding
what follows from it.

### Is the optimiser believed? (Rethinking ch. 2; BDA3 ch. 4, 13)

*The principle.* A mode is found by climbing, and a climb can stop in the wrong place:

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
(`R/pk_fit_occupancy.R:318`, `:286`). Then three checks: the optimiser's own code, the smallest
eigenvalue of the Hessian against `1e-6`, and no standard error missing
(`R/pk_diag_convergence.R:44`, `:35`, `:46`). Three counts say whether the data can inform
the estimates at all (`R/pk_fit_occupancy.R:368`).

*Where it stands.* **Aligned**, and the pattern's own history is the book's point made by
measurement: from the default start alone, 0.049 of fits on one standard design stopped at a
false answer with the optimiser reporting success. Neither book says anything about an
optimiser's convergence code, so that one row is **outside the books**. The eigenvalue's
limit is a number neither book sets, and at occupancy of 1 the flag turns on a value so near
zero that it differs between platforms (`R/recovery.R:114`).

### Is goodness of fit a test? (BDA3 ch. 4, 6)

*The principle.* A model is checked by asking whether data simulated from it look like the
data in hand, on a measure of the distance between the two (BDA3 ch. 6, p. 146). The same
page names what the classical version does differently: it puts one estimate in where the
Bayesian version averages over what the parameters might be. And the result is not a verdict:

> "we use the checks not to accept or reject a model but rather to understand the limits of its applicability in realistic replications" (gelman_etal2013Bayesiandata, p. 150)

BDA3's own reading of the number is in tails, with a major failure near 0.01 or 0.99 (BDA3
ch. 6, p. 150) and a range from 0.05 to 0.95 offered as reasonable, with the reminder that
the number measures statistical and not practical importance (BDA3 ch. 6, p. 151). It looks
at more than one measure, each chosen for an aspect of the data that matters (BDA3 ch. 6,
p. 146).

*What peek does.* One statistic, a chi-square over detection histories
(`R/pk_fit_occupancy.R:398`); surveys simulated from the fitted values, one set of them
(`R/pk_fit_occupancy.R:414`); each simulated survey refitted (`R/pk_diag_gof.R:55`); the
p-value as the share at least as far from their own fit, counting the data
(`R/pk_diag_gof.R:62`), from 199 surveys by default; read against 0.05 as pass or fail
(`R/pk_diag_gof.R:42`); and c-hat printed in the note and used for nothing
(`R/pk_diag_gof.R:64`). Measured: it rejects 0.040 of surveys where the model holds, 0.545
and 1.000 where detection differs among sites, and 0.130 where closure is broken, on 200
surveys a scenario at 99 simulated surveys each.

*Where it stands.* Simulating from one set of fitted values **differs by design** (maximum
likelihood has one). Refitting each simulated survey is the parametric bootstrap, which
neither book teaches (BDA3 ch. 4, p. 96 names the bootstrap and sets it aside):
**outside the books**, with c-hat. One statistic where the book would choose a measure for
each failure that matters **differs**, and the cost is measured: broken closure passes in
0.87 of surveys. The cut is where the row **should change**. The value and its limit are
both kept, which is right; what misleads is the word pass printed beside them, when the book
says the check is not there to accept a model and peek's own numbers say a pass is weak
evidence.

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
covers in at least 0.90 of fits (`R/recovery.R:23`); 1,000 seeded surveys live in the tests
and 2,000 logged; a rule written before the results says which designs are standard
(`R/recovery-occupancy.R:18`); a hard case is held to what it is measured to do; and the
logged run refuses to write if a standard design misses (`data-raw/recovery_run.R:88`).

*Where it stands.* **Aligned**, and it is the strongest part of the pattern. Four details
are worth carrying to the next models. The coverage bar is a floor with no ceiling, by
design (owner, 2026-11-15, #3's gate): an interval from nearly 0 to 1 counts as covering, so
a hard design can show coverage of 0.9945 beside a bias of +0.057. Monte Carlo error is
reported for bias and not for coverage. The live and the logged runs share a seed, so the
live surveys are the logged run's first thousand and not a second sample. And every recovery
fit runs with the goodness-of-fit check off, which is sound (its power is measured apart),
but the log then prints that check's share of failed fits as 0, the same as a check that
ran and never failed: **should change**.

### What happens to the fits that fail a check? (Rethinking ch. 6; BDA3 ch. 6)

*The principle.* Choosing cases by a criterion changes what the chosen cases show:

> "Strong selection induces a negative correlation among the criteria used in selection." (mcelreath2020StatisticalRethinking, p. 161)

*What peek does.* Nothing is dropped: a failed check is a row on the fit
(`R/pk_fit_occupancy.R:115`), with the value it found and the limit beside the verdict
(`R/fit-object.R:42`). Recovery reports every quantity twice, over all fits and among the
fits with no failed check (`R/recovery.R:79`), and the bar is on all fits.

*Where it stands.* **Aligned**, and the second column is the selection effect measured: on
the low-detection design the bias is +0.122 over all fits and -0.027 among the rest, because
the boundary check selects on the estimate itself. A reader who discards flagged fits and
averages what is left has a biased answer of the other sign. Pass or fail against a fixed
limit **differs** from reporting a quantity whole, and is harmless where the limit is a
matter of arithmetic (a missing standard error); the one place it carries a judgement is
goodness of fit, above.

### Which covariate belongs where? (Rethinking ch. 6, 11, 15; BDA3 ch. 18)

*The principle.* What goes in a model is a causal question a formula cannot answer. The book
warns against the habit of adding terms:

> "when in doubt, just add everything to the model and let the oracle of regression sort it out" (mcelreath2020StatisticalRethinking, p. 161)

and gives the four patterns that decide whether adding a variable helps or harms (Rethinking
ch. 6, p. 185). Effort is a covariate with a meaning of its own:

> "You can also put a parameter in front of log τi , which is one way to model the hypothesis that the rate is not constant with time." (mcelreath2020StatisticalRethinking, p. 357)

Data that are missing are missing for a reason, and dropping the cases is not safe:

> "Complete case analysis is at best inefficient." (mcelreath2020StatisticalRethinking, p. 499)

Leaving missing values out of a likelihood is sound when whether a value is missing does not
depend on the value itself (BDA3 ch. 18, p. 450).

*What peek does.* Occupancy may use site covariates only, detection may use site and visit
covariates (`R/pk_fit_occupancy.R:169`); an offset is refused (`R/pk_fit_occupancy.R:130`); a
visit not made is left out of the likelihood (`R/pk_fit_occupancy.R:212`); a covariate
missing where there is data is refused, never dropped or filled
(`R/pk_fit_occupancy.R:196`).

*Where it stands.* Nothing in peek says which covariate belongs on occupancy and which on
detection when one could drive both, as elevation can: **differs**, and it is a sentence for
each article more than a change to code. Refusing an offset **differs by design** (the offset
was refused when the fit took over its own design, #3): effort enters with a free
coefficient, which is the hypothesis the book names. Leaving out visits not made is
**aligned** under the condition BDA3 states, and only that condition is tested here (visits
missing at random); a protocol that stops visiting once the species is found breaks it.
Refusing a missing covariate is **aligned**: it is neither of the two treatments the book
calls unsafe.

### What does the estimate mean when the model is wrong? (Rethinking ch. 2; BDA3 ch. 6)

*The principle.*

> "All statistical modeling has these two frames: the small world of the model itself and the large world we hope to deploy the model in." (mcelreath2020StatisticalRethinking, p. 19)

> "A demonstrably wrong model can still work for some purposes" (gelman_etal2013Bayesiandata, p. 151)

and the response to a failure the model can be made to fit is to make the model larger
(BDA3 ch. 6, p. 150).

*What peek does.* Three hard cases break an assumption on purpose. With closure broken
(`R/recovery-occupancy.R:44`) occupancy is +0.273 above occupancy at a visit, with the
interval holding it in 0.0525 of fits, and 0.1175 of fits fail a check; among the rest the
bias is +0.243 and coverage 0.033, so no check finds it. With detection falling by pass and
one detection fitted (`R/recovery-occupancy.R:45`) occupancy is +0.057 high, and a detection
for each pass brings every quantity inside the bar.

*Where it stands.* **Aligned**: the pattern measures what the estimate means in the large
world and says it, and the falling-detection pair is the book's remedy shown working.
Closure itself is **outside the books**.

### Does anything borrow strength? (Rethinking ch. 7, 13; BDA3 ch. 5, 7)

*The principle.* Fitting each unit alone is one end of a range:

> "This means we assume that each pond tells us nothing about any other pond." (mcelreath2020StatisticalRethinking, p. 408)

> "But we are not forced to choose between complete pooling and none at all." (gelman_etal2013Bayesiandata, p. 115)

*What peek does.* A random-effect term is refused by name (`R/pk_fit_occupancy.R:133`).
Within a fit, sites with the same covariates share one occupancy and one detection; across
species and surveys each fit stands alone. AIC is on every fit
(`R/pk_fit_occupancy.R:352`) and nothing in peek compares two fits.

*Where it stands.* No pooling **differs by design** (covariates and no random effects were
set at #3's gate, owner, 2026-11-15). The cost within a fit is the heterogeneity the
goodness-of-fit scenarios measure. AIC is **aligned** for what peek fits:

> "AIC is of mainly historical interest now." (mcelreath2020StatisticalRethinking, p. 219)

but the conditions the same page gives for trusting it (flat priors, a posterior near normal,
many more observations than parameters) are the ones a maximum likelihood fit meets, and
BDA3 defines it for exactly a point estimate (BDA3 ch. 7, p. 172). The second condition fails
for a fit at a boundary, so an AIC from a fit with a failed check should not be compared.

## The choices

One row per choice, with the line of code that makes it. A verdict about the books cites a
page; `differs by design` names where the decision is recorded.

| choice | where | what it does, against the books | verdict |
|---|---|---|---|
| `interval_wald_logit` | `R/utils.R:13` | The interval is the logit-scale normal interval with its ends carried back, so it stays inside 0 and 1: the quadratic approximation (Rethinking ch. 2, p. 44) on the scale where it is better (BDA3 ch. 4, p. 84), where on the probability scale it reaches impossible values (Rethinking ch. 2, p. 43). Coverage 0.942 to 0.966 on standard designs. | aligned |
| `se_delta` | `R/utils.R:12` | The `se` column is the logit standard error times a slope that goes to zero at 0 and 1, so at a boundary it prints a value near zero beside an interval of nearly the whole scale: the approximation failing where BDA3 ch. 4, pp. 90-91 says it does. To change with `estimate_at_mean`; issue to be filed. | should change |
| `interval_coefficient` | `R/utils.R:22` | A coefficient gets the plain normal interval on the logit scale, the scale it was estimated on (Rethinking ch. 2, p. 42). | aligned |
| `interval_level` | `R/pk_fit_occupancy.R:97` | Intervals default to 0.95. One interval at that level is a convention the book declines to defend, and it suggests several nested ones (Rethinking ch. 3, p. 56). `level` is an argument. | differs |
| `interval_missing` | `R/utils.R:9` | A standard error that is not finite gives an estimate with no interval, not a made one: the curvature could not be computed (Rethinking ch. 2, p. 44), and recovery counts it as not covering. | aligned |
| `estimate_at_mean` | `R/pk_fit_occupancy.R:224` | With covariates the `estimates` row is the value at the mean of the design's columns: for a factor, a value no visit has, and not the mean over sites. The boundary check reads it. An estimand tied to the coding of the model, where BDA3 ch. 8, p. 202 prefers one defined on units. Issue to be filed. | should change |
| `likelihood_no_prior` | `R/pk_fit_occupancy.R:295` | Maximum likelihood with no penalty, so an estimate can be 0 or 1: the mode under a flat prior (Rethinking ch. 2, p. 44), which is not flat on the probability scale (Rethinking ch. 11, p. 328) and is the opposite of a prior that slows learning (Rethinking ch. 7, p. 214). Decided: owner, 2026-11-16, #18. | differs by design |
| `boundary_limit` | `R/pk_diag_boundary.R:31` | `boundary` fails an estimate within 0.01 of 0 or 1. The right flag: a mode at the edge is a poor summary (BDA3 ch. 13, pp. 313-314; Rethinking ch. 3, pp. 55-56). The books go further, to a penalty that keeps a mode off the edge (BDA3 ch. 13, pp. 315-317), which is not measured here; 0.2815 of low-detection fits are at the boundary. Issue to be filed. | should change |
| `two_starts` | `R/pk_fit_occupancy.R:318` | Fitted from two starts; the default's fit kept unless the other is better by more than `0.001` in log-likelihood; a start that errors is dropped. Running a mode-finder from more than one start is the book's practice (BDA3 ch. 13, p. 311), and a failed run heading for the edge is its description of what was found (BDA3 ch. 13, p. 313). Recorded in `research/recovery.md`. | aligned |
| `start_from_data` | `R/pk_fit_occupancy.R:286` | The second start is a crude estimate from the data: the share of sites with a detection and the detection rate there (BDA3 ch. 13, p. 312). | aligned |
| `optimiser_code` | `R/pk_diag_convergence.R:44` | `optimiser` fails unless the optimiser's own code is 0. Neither book treats a convergence code; peek measured that a code of 0 does not show a fit is right. | outside the books |
| `hessian_limit` | `R/pk_diag_convergence.R:35` | `hessian` fails unless the smallest eigenvalue is above `1e-6`: at an interior mode the matrix is positive definite (BDA3 ch. 4, p. 84), and the standard error comes from it (Rethinking ch. 2, p. 44). The limit is a number neither book sets, and near an occupancy of 1 the flag differs by platform. | aligned |
| `se_finite` | `R/pk_diag_convergence.R:46` | `standard_errors` counts coefficients with no standard error and must be 0: the computation the book says can go wrong (Rethinking ch. 2, p. 44). | aligned |
| `sample_checks` | `R/pk_fit_occupancy.R:368` | `sites_with_detection`, `sites_revisited` and `visits_without_detection` must each be at least 1: the three surveys whose likelihood is flat in some direction, so no estimate exists (BDA3 ch. 4, p. 89). | aligned |
| `gof_statistic` | `R/pk_fit_occupancy.R:398` | One statistic, a chi-square over detection histories, where the book picks a measure for each aspect of the data that matters (BDA3 ch. 6, p. 146). It sees detection that differs among sites and not broken closure. The statistic itself is the occupancy literature's. | differs |
| `gof_simulate_plugin` | `R/pk_fit_occupancy.R:414` | Surveys are simulated from one set of fitted values, where a predictive check averages over what the parameters might be (BDA3 ch. 6, p. 146). Follows from maximum likelihood: owner, 2026-11-16, #18. | differs by design |
| `gof_refit` | `R/pk_diag_gof.R:55` | Each simulated survey is refitted before its statistic is taken: the parametric bootstrap, which neither book teaches (BDA3 ch. 4, p. 96 names the bootstrap only). | outside the books |
| `gof_p_value` | `R/pk_diag_gof.R:62` | The p-value is the share of simulated surveys at least as far from their fit as the data, the data counted among them, from 199 by default: the book's estimate (BDA3 ch. 6, p. 146). It cannot be smaller than 1 in 200; at the 39 the tests use, 1 in 40. | aligned |
| `gof_alpha` | `R/pk_diag_gof.R:42` | `gof` passes at 0.05 or above. The book reads these numbers in tails and not as a verdict (BDA3 ch. 6, pp. 150-151), and peek measures that broken closure passes in most surveys. The value and limit are kept; the word pass is what misleads. Issue to be filed. | should change |
| `gof_chat` | `R/pk_diag_gof.R:64` | c-hat, the statistic over its simulated mean, is printed in the note and used for nothing. Neither book has it. | outside the books |
| `diag_pass_fail` | `R/fit-object.R:42` | Every check is a pass or a fail against a fixed limit, with the value and the limit kept beside it. A cut invites a reader to test without meaning to (Rethinking ch. 3, p. 56). | differs |
| `diag_with_every_fit` | `R/pk_fit_occupancy.R:115` | Every fit comes back with its checks; a failed one is a row and stops nothing. Checking a fit after it is made is the practice (Rethinking ch. 3, p. 61), and a failed check is not the end of an analysis (BDA3 ch. 6, p. 151). | aligned |
| `bar` | `R/recovery.R:23` | A standard design must show a mean error within 0.02 and a 95% interval covering in at least 0.90 of fits: recovery of known values (Rethinking ch. 3, p. 61), by errors and coverage (BDA3 ch. 10, p. 270), a frequency evaluation both books use (BDA3 ch. 4, p. 91). | aligned |
| `bar_mean_error` | `R/recovery.R:81` | Bias is the mean error on the probability scale: the book's zero-mean check (BDA3 ch. 10, p. 270). Spread is not held; BDA3 ch. 4, p. 92 would add mean squared error. | aligned |
| `bar_coverage` | `R/recovery.R:78` | Coverage is the share of intervals holding the truth; a missing interval is a miss and an interval of nearly 0 to 1 a hit; the bar is a floor with no ceiling and no width. At least as often as claimed is the definition (BDA3 ch. 4, p. 92). A floor, not a claim of 95%: owner, 2026-11-15, #3's gate. | differs by design |
| `bar_mc_error` | `R/recovery.R:82` | The Monte Carlo error of each bias is reported, and none for coverage: saying how accurate a simulated quantity is (BDA3 ch. 10, p. 267). | aligned |
| `bar_errors_left_out` | `R/recovery.R:63` | A fit that raises an error is counted apart and left out of bias and coverage. There are none in the logged run, and the tests assert none on a standard design, so nothing turns on it today. | no bearing |
| `bar_among_the_rest` | `R/recovery.R:79` | Bias and coverage are reported again among fits with no failed check, and the bar is on all fits. Selecting on a check selects on the estimate (Rethinking ch. 6, p. 161): +0.122 over all low-detection fits, -0.027 among the rest. | aligned |
| `bar_refuses` | `data-raw/recovery_run.R:88` | The logged run writes nothing if a standard design misses, and a limit is never loosened to pass. Neither book sets such a rule; BDA3 ch. 6, p. 150 names the worry it answers, a test chosen after seeing the data. | outside the books |
| `recovery_gof_off` | `R/recovery-occupancy.R:94` | Every recovery fit runs with the goodness-of-fit check off, so no recovery number counts it; the log then prints its share of failed fits as 0, as for a check that ran and never failed. Issue to be filed. | should change |
| `recovery_live` | `tests/testthat/test-recovery-occupancy.R:10` | 1,000 surveys a design, live, from one seed: many simulated data sets (BDA3 ch. 10, p. 270). The seed is the logged run's, so these are its first thousand. | aligned |
| `recovery_logged` | `data-raw/recovery_run.R:27` | 2,000 surveys a design in the logged run, the size set by the accuracy wanted (BDA3 ch. 10, p. 267). | aligned |
| `recovery_false_alarm` | `tests/testthat/test-recovery-occupancy.R:82` | On a standard design at most 0.05 of fits may fail a check: the checks' own operating characteristic, measured (BDA3 ch. 4, p. 91). | aligned |
| `standard_rule` | `R/recovery-occupancy.R:18` | A design is standard with at least 60 sites, occupancy from 0.3 to 0.7, and a chance of at least 0.8 that the visits made detect the species once: where the design can work, found by simulation (Rethinking ch. 3, p. 61), and written before the results. | aligned |
| `hard_case_measured` | `tests/testthat/test-recovery-occupancy.R:93` | A hard case asserts the direction and rough size it was measured to have. Its limits were set from the first run, so they guard against change and are not a bar (Rethinking ch. 3, p. 61). | aligned |
| `estimand_parameter` | `R/recovery-occupancy.R:36` | The truth a fit is held to is the parameter a survey was simulated from, not the share of its sites that held the species: the superpopulation reading, where BDA3 ch. 8, p. 202 notes the other leans less on the model. | differs |
| `sim_truth` | `R/pk_sim_occupancy.R:102` | A simulated survey carries the values it was drawn from; missing visits and turnover default to 0. Dummy data from a known model (Rethinking ch. 3, p. 61). | aligned |
| `aic` | `R/pk_fit_occupancy.R:352` | AIC is on every fit and nothing compares two fits. For a point estimate with flat priors it is the criterion that applies (BDA3 ch. 7, p. 172); its conditions fail for a fit at a boundary (Rethinking ch. 7, p. 219). | aligned |
| `covariate_place` | `R/pk_fit_occupancy.R:169` | Occupancy takes site covariates only; detection takes site and visit covariates. Nothing says which a covariate belongs to when it could drive both, a causal question no formula settles (Rethinking ch. 6, pp. 161, 185). | differs |
| `design_from_kept_data` | `R/pk_fit_occupancy.R:235` | A function of a covariate is worked out from the data the fit keeps. It changes coefficients, not the model. | no bearing |
| `offset_refused` | `R/pk_fit_occupancy.R:130` | An offset is refused, so effort enters with a free coefficient: the hypothesis the book names beside the offset (Rethinking ch. 11, p. 357). Refused when the fit took over its own design, #3. | differs by design |
| `missing_visit` | `R/pk_fit_occupancy.R:212` | A visit not made is left out of the likelihood: sound when missingness does not depend on what the visit would have found (BDA3 ch. 18, p. 450). Only visits missing at random are tested. | aligned |
| `missing_covariate` | `R/pk_fit_occupancy.R:196` | A covariate missing where there is data is refused: neither dropped nor filled, the two treatments the book calls unsafe (Rethinking ch. 15, p. 499). | aligned |
| `state_summed_out` | `R/pk_fit_occupancy.R:396` | A history with no detection is absent or missed, the state summed out: a mixture (Rethinking ch. 12, p. 376), named for this case (Rethinking ch. 15, p. 499), with one unobserved indicator a unit (BDA3 ch. 22, p. 520). | aligned |
| `no_site_state` | `R/pk_fit_occupancy.R:357` | The fit carries occupancy for every site and no probability that a site with no detection holds the species. A state summed out can be computed afterwards, so nothing need be given up (Rethinking ch. 15, p. 517). Issue to be filed. | should change |
| `no_false_positive` | `R/pk_sim_occupancy.R:96` | Nothing is detected where the species is absent. The model's assumption; neither book treats a false detection. | outside the books |
| `closure_case` | `R/recovery-occupancy.R:44` | Closure broken on purpose: occupancy +0.273 against occupancy at a visit, 0.1175 of fits flagged, +0.243 among the rest. What an estimate means outside the model's world, measured (Rethinking ch. 2, p. 19; BDA3 ch. 6, p. 151). | aligned |
| `heterogeneity_case` | `R/recovery-occupancy.R:165` | The goodness-of-fit check's power is measured on four scenarios: 0.040 rejected where the model holds, 0.545 and 1.000 where detection differs, 0.130 with closure broken. A check's operating characteristic (BDA3 ch. 4, p. 91), at 99 simulated surveys, not the default. | aligned |
| `falling_p_case` | `R/recovery-occupancy.R:45` | Detection that falls by pass, fitted with one value, biases occupancy +0.057; a value for each pass brings it inside the bar: a failure met by making the model larger (BDA3 ch. 6, p. 150). | aligned |
| `no_pooling` | `R/pk_fit_occupancy.R:133` | A random-effect term is refused, and each fit stands alone: no pooling, one end of a range (Rethinking ch. 13, p. 408; BDA3 ch. 5, p. 115). Set at #3's gate: owner, 2026-11-15. | differs by design |

## What should change

Each is an issue, so it is planned and reviewed on its own. Four change what a `pk_fit`
carries or reports, so each of those is filed as a question for the owner, with options.

- **What the `estimates` table reports** (`estimate_at_mean`, `se_delta`): the row a formula
  with covariates gets, and the standard error at a boundary. Issue to be filed.
- **The probability that a site holds the species** (`no_site_state`): carried on the fit, and
  with it the share of the surveyed sites occupied. Issue to be filed.
- **Whether the goodness-of-fit row says pass** (`gof_alpha`). Issue to be filed.
- **A penalty that keeps an estimate off the boundary, measured on the hard designs**
  (`boundary_limit`). Issue to be filed.
- **A check that was not run is logged as not run** (`recovery_gof_off`). Issue to be filed.

## The starting list

The issue's twelve rows were predictions. Each was read against the code before a book was
opened.

| # | the starting row | what the code does | the row |
|---|---|---|---|
| 1 | a Wald interval on the logit scale, standard error by the delta method | The interval's ends are carried back from the logit scale; the delta method gives only the `se` column; with covariates the row is a value at the mean of the design's columns. | sharpened |
| 2 | maximum likelihood with no prior, so an estimate can sit at 0 or 1 | As written: +0.122, with 0.2835 of fits failing a check. | stood |
| 3 | a fit run from two starts, the higher likelihood kept | The default's fit is kept unless the other is better by more than `0.001`; a start that errors is dropped uncompared. | wrong as written |
| 4 | goodness of fit as a bootstrap chi-square p-value read against 0.05 | As written, and each simulated survey is refitted, from one set of fitted values; c-hat is printed and unused. | sharpened |
| 5 | the bar: mean within 0.02 and 95% intervals covering in at least 90% of 1,000 fits | As written; also a floor with no ceiling, errored fits left out, the goodness-of-fit check off, and a limit on the share of flagged fits. | sharpened |
| 6 | diagnostics as pass or fail against fixed limits | Nine rows, each keeping its value and limit beside the verdict; the boundary check reads the estimate at the mean of the design's columns. | sharpened |
| 7 | AIC on every fit | As written, and nothing compares two fits. | stood |
| 8 | covariates by formula, with nothing said about which covariate belongs where | One thing is said: occupancy takes site covariates only. An offset and a random effect are refused. | wrong in part |
| 9 | not detected as a mixture of absent and missed | As written, and the state is never given back. | stood, with a gap |
| 10 | closure broken: occupancy biased +0.273 and no check catches it | The bias is as written; 0.1175 of fits fail a check and the bias among the rest is +0.243. | sharpened |
| 11 | no pooling across sites, species or surveys | As written; a random effect is refused by name. | stood |
| 12 | the rule for a standard design: detection of 0.8 or more | The 0.8 is the chance that the visits made detect the species at least once, not a detection at one visit. | wrong as written |

## What this means for each model

One paragraph each, written into the issue's body before it starts.

**#11, multi-scale occupancy.** It has peek's own likelihood and its own optimiser, so the
optimiser rows apply in full: fit from more than one start, one of them a crude estimate from
the data, and check the curvature (`two_starts`, `start_from_data`, `hessian_limit`). It has
two unseen states where occupancy has one, so decide at its gate what the fit gives back for
each (a site with no detection, a sample with no positive replicate) in step with
`no_site_state`. With one sample a site the likelihood is flat between occupancy and DNA in a
sample, which its planned sample check is right to flag (`sample_checks`). Choose its
goodness-of-fit statistic for the failure that matters to it, and settle what its row says
with `gof_alpha`. Replicates not run are ignorable only if they were not skipped because of
what earlier ones showed (`missing_visit`). A false positive from contamination is outside
the model and outside both books (`no_false_positive`).

**#12, removal.** Abundance is an unseen count, so the fit is a mixture over it, and
abundance at a site is a statement about that site, the kind of estimand `estimand_parameter`
and `no_site_state` point to. Catches that do not decline are this model's boundary: the
likelihood has no maximum, and the choice between leaving the site out and reporting a bound
is the choice `boundary_limit` raises for occupancy, with the same remedy to measure. Decide
the scale its interval is taken on by where the normal approximation is better
(`interval_wald_logit`), and what its `se` shows near the edge (`se_delta`). A pass count
that depends on the catches is missingness that is not ignorable (`missing_visit`).

**#13, activity overlap.** It has no likelihood, so `aic` and the log-likelihood have nothing
to hold, the two-start rows do not apply, and its interval is a bootstrap, which is outside
both books (`gof_refit`). What carries over whole is the bar: the estimator is judged by
recovery of a known overlap, with bias and coverage (`bar`, `bar_coverage`). An overlap near
1 is an estimate at the edge of its scale and biased low for that reason, so treat it as
occupancy treats a boundary, flagged and measured (`boundary_limit`), and report its bias
among all fits, not only the unflagged (`bar_among_the_rest`).

**#14, richness.** This is the model where no pooling (`no_pooling`) differs most from the
books: species are the textbook case for sharing strength, and the estimators it wraps do
not. That stays a difference by design, but its article should say so. Species never seen
are an unseen state (`state_summed_out`), and a lower bound is this model's boundary
(`boundary_limit`). Its truth can be the species at these sites or in the wider pool, and
the gate should say which (`estimand_parameter`).

## Limits of this review

- It reads the pattern; it fits nothing new. The two numbers measured for it (the standard
  error at a boundary; the estimate with a factor covariate) are one fit each, to show a
  behaviour, not to size it.
- Occupancy models, closure, the parametric bootstrap, c-hat and false detections are not in
  the two books. Those rows are `outside the books` and wait on the detection literature (#8).
- A page cited without a quote is checked to exist and to be listed below; its meaning rests
  on the review that re-read it.
- Statements about the code hold at this file's commit. The check fails when a cited line
  moves, when the code gains a setting no row owns, or when a row about what the code does
  not do stops being true; it does not see a function's meaning change around a line that
  stands.

## The pages read

Every page cited above, as the check enumerates them.

- Rethinking: 19, 42, 43, 44, 55, 56, 61, 161, 185, 214, 219, 328, 357, 376, 408, 499, 517
- BDA3: 84, 89, 90, 91, 92, 96, 115, 146, 150, 151, 172, 202, 267, 270, 311, 312, 313, 314, 315, 316, 317, 450, 520
