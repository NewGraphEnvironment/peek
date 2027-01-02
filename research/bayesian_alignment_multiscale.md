# Multi-scale occupancy against the two books

**Verified:** 2026-11-26; the rule's row, the two starts and their prose on 2026-11-27 (#92); the rule's row again on 2026-12-02, for the floor above 0.5 (#109); the rows `gof_statistic`, `no_false_positive` and `standard_rule` on 2027-01-01 (#81, #83); the row `rule_grids` on 2027-01-02 (#198) · **Issues:** #39 (this read), on #69's branch; #11 built what it
reads; #18 read the pattern it copies, in `research/bayesian_alignment.md`, the pattern file
below; #68 changed the search, the rule's floor and one design after the first read, and the
rows it moved were read again; #88 was the row that should change, read again when #92 changed
the rule's floor, form and range; #81 was the question this read filed and #83 the question its branch's review filed of two of the pattern's rows, both answered by the owner on 2027-01-01; #38 is
open ·
**Produced by:** the code at this file's commit, read line by line; the logged run behind
`research/recovery.md`'s section on this model; each passage found by a search of the two
books' text by page and then read on its printed page (knowledge's `statistics` store, md5
`a607e293b0457eb04cbb274c92a50caa` on 2026-11-25, was searched for the first of them, and gives
a chapter and no page); every quote, page and row held by
`data-raw/bayesian_alignment_check.R`, and each number written to three or more decimals
outside a code span held to a cell of the recovery CSVs or to an exception its entry names ·
**Status:** read complete, read again after #68 merged, and the rule's row read again for #92; no
row should change.

The two books are McElreath, *Statistical Rethinking*, 2nd ed. (2020; Rethinking) and Gelman et
al., *Bayesian Data Analysis*, 3rd ed. (2013; BDA3). Pages are the printed ones, and each quote
carries its citekey, the form the check reads. A principle the pattern file quotes is cited
here by its page and not quoted again. A measured number is from multi-scale's rows of
`research/recovery*.csv`, the logged run of `research/recovery.md`, unless its sentence says it
is occupancy's or says where else it is from.

## In brief

**What was read.** `pk_fit_multiscale()` estimates occupancy, the probability that a sample
from an occupied site holds the species' DNA (theta), and the probability that a replicate of
such a sample shows it. It copies the pattern occupancy set, with one difference in kind: the
likelihood and the optimiser are peek's own, where occupancy's are a wrapped package's.
Thirty-seven choices were each tied to the line of code that makes them: twenty-four are choices
of the pattern made again in this model's code, under the pattern's names, and thirteen are
its own, since #93 moved the search on a form (`search_form`) to the pattern file.

**What stands.** What is new here follows the books where they speak to a fit made by hand. The
likelihood is computed on the log scale, as both books compute; its gradient is written out,
where BDA3 takes a written or a numerical one; the search is a method BDA3 names, made on
columns put on one scale, which Rethinking asks of a polynomial's predictor; and it is run
from two starts, which BDA3 asks for sometimes. Both states the likelihood sums out are given
back, each with an interval, and where one parameter is stuck at a boundary only the states
computed from it lose theirs. Three hard designs each say what the estimate means where the
model cannot work, a fourth is outside the rule and meets the bar, and the fit under a protocol that stops at a positive is held to the bar,
where occupancy's was shown by a probe.

**Where it differs.** As the pattern does, in the same rows and for the same reasons, among
them no prior, a goodness-of-fit check simulated from one set of fitted values with the data's
missing replicates, and one statistic. One of those is sharper here.
With equal samples and replicates the statistic cannot see theta that differs among sites, a
misfit only a model with a second level can have and the one measured that the check does not
see, and that is algebra and not a lack of power. The help pages say so, and the check stays
one statistic (owner, 2027-01-01, #81).

**What changed.** One row: the rule that calls a design standard. Its floor on site detection
was below where the bar is measured to hold (#49); #68 raised it from 0.8 to 0.96, which still
admitted a kind of survey measured to miss (#88). #92 read the floor on three samples a site,
0.93, and set the share of sites that need them and the range of occupancy, each by a rule
written before its run, and every survey of independent sites measured inside the rule now meets the bar with room
(`standard_rule`). No row should change.

**What this is not.** A refit of anything, or a second read of the choices made in code every
model shares: the interval's arithmetic, the boundary and convergence checks, the
goodness-of-fit bootstrap, the refusal of an offset and of a random-effect term (one helper
both fits call, since #44), the search on a form and the bar are the pattern file's rows: since
#85 occupancy searches on the same form, and the Hessian each fit hands the convergence check is
the search's, of the columns searched (`search_form`). Neither book teaches occupancy at two
scales.

## The questions, one at a time

Each part gives the principle first, then where this model stands against it. What the code
does, and the line that does it, is in the table of choices below.

### Can the check see what the model adds? (BDA3 ch. 6)

*The principle.* A model is checked on a measure of the distance between the data and what the
model would produce, chosen for an aspect of the data that matters (BDA3 ch. 6, p. 146). The
same page says what makes a measure useless, in its example of a normal model checked on its
own variance:

> "The sample variance does not make a good test statistic because it is a sufficient statistic of the model" (gelman_etal2013Bayesiandata, p. 146)

A quantity the fit reproduces will sit near its observed value whatever else is wrong.

*Where it stands.* The statistic **differs** (`gof_statistic`), as occupancy's does, and here
the book's own example is the case. With equal samples and replicates the number of samples
with a positive is reproduced by the fit, so the statistic's zero class adds nothing, and what
is left compares positive replicates among positive samples with one detection. It sees
replicates of a sample that agree more than one detection allows: in the one such scenario
measured it rejected each of 200 surveys. It cannot see theta that differs among sites, and in
the scenario measured it rejected such surveys no more often than sound ones. The article says
so, and since #81 so do `?pk_diag_gof` and `?pk_fit_multiscale`. A measure for that aspect would
be one the fit does not reproduce, such as the spread among sites of the share of their samples
with a positive. None is added: the check stays one statistic (owner, 2027-01-01, #81), and a
second can be asked for in an issue of its own, measured first. The rest of the check
is the pattern's (`gof_simulate_plugin`, `gof_keeps_missing`, and the shared rows of the
pattern file).

### Is the optimiser believed, when it is peek's own? (Rethinking ch. 4, 7; BDA3 ch. 10, 13, 14)

*The principle.* Both books compute on the log scale:

> "To avoid computational overflows and underflows, one should compute with the logarithms of posterior densities whenever possible." (gelman_etal2013Bayesiandata, p. 261)

Rethinking adds log-probabilities with a function that does it in a way that is numerically
stable (Rethinking ch. 7, p. 211). A mode is found from the derivatives of the log density, and
BDA3 is indifferent to how they are had:

> "The derivatives can be determined analytically or numerically." (gelman_etal2013Bayesiandata, p. 312)

BFGS is among the methods it names for a search that uses the gradient alone (BDA3 ch. 13, p.
313). And more than one start is a practice for when it is needed: the pattern file quotes the
clause, which opens with the word sometimes (BDA3 ch. 13, p. 311). Rethinking
standardises a predictor before fitting a polynomial of it, because large values and their
squares sometimes give mistaken estimates, in well-known software too (Rethinking ch. 4, p.
111). BDA3 computes a linear regression through the QR factorisation of its design, a matrix
of orthonormal columns and a triangular one, there to be efficient and not for a search (BDA3
ch. 14, p. 356).

*Where it stands.* **Aligned** (`log_scale`, `gradient_analytic`, `optimiser_limits`,
`covariance_from_hessian`, `two_starts`, `start_from_data`, and the pattern file's `search_form`,
shared with occupancy since #85). Since #40 a design
of two or more columns that are not linearly dependent is searched on columns built from it that
are orthogonal and on one scale, and the coefficients and their covariance are carried back to the formula as written:
the book's standardising, done inside the fit, so a covariate squared without being centred
gets the fit `poly()` gives. Before it, with a quadratic of a covariate drawn around 30, the
search stopped short from both starts and the Hessian check failed in each of the 120 fits
measured (`research/recovery.md`, "The two starts"). The second start does different work
here than for occupancy. There the default start stops at a worse answer on about one survey
in twenty of one design, and the second start is the remedy. Here it is the kept fit in none
of the logged fits on a standard design, and it earns its place where theta is near 1, where
either search can stop at the ceiling short of the other: in a seeded scan of 600 such surveys
it was the kept fit in 53 (`data-raw/multiscale_starts.R`, #89). The rule keeps the better of two ends and does not
find the top. The limits on the search are the fit's own.

### Which state does an interval answer for? (Rethinking ch. 15; BDA3 ch. 16, 22)

*The principle.* A discrete state summed out of the likelihood loses nothing, because it can be
computed afterwards (Rethinking ch. 15, p. 517), and BDA3 writes the same structure as an
unobserved indicator a unit (BDA3 ch. 22, p. 520). An estimate that has run to the edge is
where the search stopped, and its standard error with it (BDA3 ch. 16, p. 412).

*Where it stands.* **Aligned** (`state_summed_out`, `no_site_state`, `sample_state`,
`state_reads_by_row`). The model has two unseen states where occupancy has one, and both are
given back. What this model adds to the pattern is which rows lose their interval at a
boundary. An empty sample beside a positive one is computed from theta and detection alone, so
it keeps its interval when only occupancy is stuck; a sample at a site with no positive reads
all three and loses it. That follows the passage more closely than blanking a whole table
would: only the number that is where the search stopped, and what is computed from it, is no
measurement.

### What can one sample a site say? (BDA3 ch. 4; Rethinking ch. 6)

*The principle.* A model is underidentified where the likelihood is equal over a range of
values (BDA3 ch. 4, p. 89), and no amount of care in fitting changes that:

> "Nature does not owe us easy inference, even when the model is correct." (mcelreath2020StatisticalRethinking, p. 169)

*Where it stands.* **Aligned** (`sample_checks`, `one_sample_case`). With one sample a site
only the product of occupancy and theta is in the data. The fit recovers the product, reports a
split that is where the search stopped, and fails the sample check on every such fit. The check
asks for one site sampled twice, which says the two can be told apart and not that they are
told apart well: sites with one sample beside sites with three were measured outside the rule:
with DNA in most samples occupancy missed the bar at 40 sites and met it at 100, and with DNA
in few it missed at both (`research/recovery.md`, from `data-raw/multiscale_samples.R`).

### Does the rule name where the model works? (Rethinking ch. 3, 17)

*The principle.* Whether a design can work is found by simulating it, as the pattern file
quotes (Rethinking ch. 3, p. 61), and an analysis is designed before its data are seen, with a
change to the plan documented and justified (Rethinking ch. 17, p. 555).

*Where it stands.* Most of the rule was written before any result, which is the pattern's
practice, and every standard design meets the bar: the largest bias is +0.004 and the lowest coverage 0.943.
But the rule also says where a design is standard, and `data-raw/multiscale_samples.R` put
surveys at its first floor on site detection, 0.8, outside the bar (#49). Three parts of the
rule are now chosen on measurements, each by a rule written before its grid was run: the floor,
read on three samples a site (0.93); the share of sites that need the three samples, which
stayed at half once the weakest surveys that wording admits were all measured inside the bar;
and the range of occupancy, cut from 0.3 to 0.7 to 0.3 to 0.5, since surveys at 0.6 miss on the
site state (`research/recovery.md`, "The floor on site detection" and the two sections after
it). Which line the floor is read on was chosen after both lines were seen; the rule for the
share was written to test that choice. A choice made on results and put on the record is the
change to a plan that the page allows. Every kind of survey measured inside the rule, 31 of the
78 the script measures, meets the bar by 3.33 errors or more. Nine outside it meet too, by 2
errors or more: five surveys of 60 or 100 sites a floor turns away (on site detection or on
the samples a site), since the rule's floors do not change with the number of sites, and four at
occupancy 0.6 or 0.7, past its range, three of them at 60 sites and one at 40. The rule also
admits surveys no one measured: sample detection near its floor, and the half-the-sites surveys
at an occupancy other than 0.5 (`research/recovery.md`, "What this does not
show"). Simulating a design is how the book finds where it works, and no survey of independent sites
measured inside the rule misses, so it is **aligned** (`standard_rule`). Sites that share water
break an assumption the rule does not read, and some of those surveys miss (`visits_independent`). The one standard
design the floor turned away, `long_weak`, meets the bar all the same (`long_weak_case`). The
other hard designs are **aligned** (`theta_high_case`,
`low_p_case`): each measures what the estimate means outside the range and says it.

## The choices

One row per choice, with the line of code that makes it, which the check holds: no other part
of this file cites a line. A row whose name is one of the pattern file's makes that choice
again in this model's own code. A verdict of aligned, differs by design or differs cites a
page; `differs by design` names where the decision is recorded.

| choice | where | what it does, against the books | verdict |
|---|---|---|---|
| `interval_level` | `R/pk_fit_multiscale.R:193` | Intervals default to 0.95, as occupancy's do, and `level` is an argument. One interval at that level is a convention the book declines to defend (Rethinking ch. 3, p. 56). | differs |
| `estimate_at_mean` | `R/pk_fit_multiscale.R:556` | With covariates each of the three `estimates` rows is the model's value at the mean of that part's design over the rows with data: the mean fitted logit carried back, the pattern's convention kept (owner, 2026-11-16, #19), where BDA3 ch. 8, p. 202 gives the case for an estimand defined on units. A slope is held to the bar through `predict()`, as theta's is on the design with a covariate. | differs by design |
| `likelihood_no_prior` | `R/pk_fit_multiscale.R:516` | Maximum likelihood with no penalty, searched by `optim()`: the mode under a flat prior (Rethinking ch. 2, p. 44), where BDA3's advice for a logistic coefficient is a weak prior that keeps the estimate finite (BDA3 ch. 16, p. 412). What it costs here is in the rows `theta_high_case` and `low_p_case`. Decided for peek: owner, 2026-11-16, #18. | differs by design |
| `likelihood_product` | `R/pk_fit_multiscale.R:428` | peek's own likelihood, where occupancy's is a wrapped package's. With the site's state and each sample's summed out, the sum over every pattern of a site's samples is a product over its samples, since a sample holds or lacks the DNA apart from the site's others. Summing a discrete state out is the book's way to fit such a model (Rethinking ch. 15, p. 517), with an unobserved indicator a unit (BDA3 ch. 22, p. 520). `unmarked::goccu()` is its test oracle and not its backend. | aligned |
| `log_scale` | `R/pk_fit_multiscale.R:402` | Every term of the likelihood is kept on the log scale, and two are added there without leaving it, so a site with many samples cannot underflow (BDA3 ch. 10, p. 261). Rethinking's code adds on the log scale the same way (Rethinking ch. 7, p. 211). | aligned |
| `gradient_analytic` | `R/pk_fit_multiscale.R:456` | The gradient is written out and not differenced: on the logit of each probability, what the data say less what the model expects. Either way is the book's (BDA3 ch. 13, p. 312), and the tests hold this one to a central difference. | aligned |
| `optimiser_limits` | `R/pk_fit_multiscale.R:517` | The search is BFGS, which the book names among the methods that find a mode from gradients alone (BDA3 ch. 13, p. 313), stopped at 1000 iterations or a relative change of `1e-12`, limits that are the fit's own. `optim()`'s own code is read by the check the pattern's row `optimiser_code` holds. | aligned |
| `two_starts` | `R/pk_fit_multiscale.R:487` | Fitted from two starts, every coefficient at zero and a crude estimate from the data; the first is kept unless the other's log-likelihood is more than `0.001` higher, and a start that errors is dropped. The book asks for more than one start sometimes, not always (BDA3 ch. 13, p. 311). The second is the kept fit in 0.000 of fits on every standard design, where occupancy's is in 0.049 of fits on one, and in 53 of 600 surveys with theta near 1 in a seeded scan (`data-raw/multiscale_starts.R`, `research/recovery.md`). | aligned |
| `start_from_data` | `R/pk_fit_multiscale.R:477` | The second start is a crude estimate from the data, each on its intercept: the share of sites with a positive, of their samples with one, and of those samples' replicates that were positive (BDA3 ch. 13, p. 312). | aligned |
| `covariance_from_hessian` | `R/pk_fit_multiscale.R:542` | The covariance is the inverse of the Hessian `optim()` returns at the kept fit, made symmetric first, and carried back by a linear map, with the coefficients, from the columns searched to the formula's own; where it cannot be inverted the fit has no standard errors, and the pattern's checks say so. The curvature at the mode is where a standard error comes from (Rethinking ch. 2, p. 44 and BDA3 ch. 4, p. 84). | aligned |
| `sample_checks` | `R/pk_fit_multiscale.R:700` | `sites_with_detection`, `sites_resampled`, `samples_replicated` and `replicates_without_detection` must each be at least 1. With no site sampled twice only the product of psi and theta is in the likelihood, and with no sample replicated only that of theta and p: the likelihood is flat in a direction (BDA3 ch. 4, p. 89). One such site or sample passes the check, which says the split exists and not that it is well estimated. | aligned |
| `state_summed_out` | `R/pk_fit_multiscale.R:430` | A site with no positive is empty or missed, and so is a sample: two mixtures, one inside the other (Rethinking ch. 12, p. 376 and BDA3 ch. 22, p. 520). | aligned |
| `no_site_state` | `R/pk_fit_multiscale.R:629` | `fit$states$site` gives each fitted site the probability that it holds the species given its samples: 1 with a positive, and with none the state that was summed out, computed afterwards (Rethinking ch. 15, p. 517), with a Wald interval on its own logit from every coefficient. Recovery holds it on every design. | aligned |
| `sample_state` | `R/pk_fit_multiscale.R:648` | The second unseen state is given back too: `fit$states$sample` has, for each sample taken, the probability that it held the DNA, 1 with a positive (Rethinking ch. 15, p. 517). At a site with no positive it is the site's state times the sample's. | aligned |
| `state_reads_by_row` | `R/pk_fit_multiscale.R:682` | A state names the parameters it was computed from, row by row: an empty sample beside a positive one reads theta and p only, and one at a site with no positive reads all three. So where one parameter is flagged at a boundary, only the states that read it lose their interval for that, since only that number is where the search stopped (BDA3 ch. 16, p. 412). | aligned |
| `gof_statistic` | `R/pk_fit_multiscale.R:738` | One statistic: the samples with 0, 1, up to k positive replicates against what the fitted values expect. With equal samples and replicates the fitted number of samples with a positive equals the observed number at the maximum, so the statistic cannot see theta that differs among sites: a quantity the fit reproduces is no test of the model (BDA3 ch. 6, p. 146). It rejects 0.020 of such surveys, 0.045 where the model holds and 1.000 where detection differs among samples. The help pages say what it does not see, and it stays the one statistic: owner, 2027-01-01, #81. | differs |
| `gof_simulate_plugin` | `R/pk_fit_multiscale.R:787` | Surveys are simulated from one set of fitted values, 199 of them by default, where a predictive check averages over what the parameters might be (BDA3 ch. 6, p. 146). Follows from maximum likelihood: owner, 2026-11-16, #18. | differs by design |
| `gof_keeps_missing` | `R/pk_fit_multiscale.R:789` | A simulated survey is given the data's replicates not run, not the rule that left them out, where simulating data as observed depends on how they were collected (BDA3 ch. 8, p. 202). Under a protocol that stops a sample's replicates at its first positive the fit is sound (BDA3 ch. 18, p. 450; the row `stop_case`), and the check is not run where a survey shows that pattern. A rule that stops after a batch is not read: in the one such construction measured, in `tests/testthat/test-recovery-multiscale-hard.R`, the check rejected each of 20 sound surveys. Naming a rule is #38. | differs |
| `aic` | `R/pk_fit_multiscale.R:569` | AIC is on every fit and nothing compares two fits: it is defined for a point estimate such as this one (BDA3 ch. 7, p. 172), and Rethinking gives three conditions for trusting it (Rethinking ch. 7, p. 219). | aligned |
| `covariate_place` | `R/pk_fit_multiscale.R:295` | Each formula defaults to `~1`. Occupancy takes site covariates, theta those and sample covariates, detection those and replicate covariates; nothing says which part a covariate belongs to when it could drive more than one, a causal question no formula settles (Rethinking ch. 6, p. 161 and Rethinking ch. 6, p. 185). | differs |
| `design_from_kept_data` | `R/pk_fit_multiscale.R:224` | Each design is built from the rows that hold data: the sites with a sample, the samples taken, the replicates run. A function of a covariate is worked out from those rows alone, as the documentation says. | no bearing |
| `missing_visit` | `R/pk_fit_multiscale.R:422` | A replicate not run adds nothing to the likelihood, a sample with none was not taken, and a site with no sample is left out with a warning: sound when whether a replicate was run does not depend on what it would have shown, and it may depend on what earlier ones showed (BDA3 ch. 18, p. 450). | aligned |
| `missing_covariate` | `R/pk_fit_multiscale.R:317` | A covariate missing where there is data is refused, at each of the three levels: neither dropped nor filled within the model, which is the book's own answer (Rethinking ch. 15, p. 499). | differs |
| `visits_independent` | `R/pk_fit_multiscale.R:11` | Samples are independent given the site's state and replicates given the sample's, and a site's state does not change between samples: the model's assumptions, stated in the documentation. That a site's samples share its state is the model's own structure and not pooling across sites, which the pattern's row `no_pooling` reads. Neither book treats them for this model. | outside the books |
| `no_false_positive` | `R/pk_sim_multiscale.R:125` | Nothing is detected where the species or its DNA is absent, at either scale. A positive from contamination is outside the model, where Rethinking calls a false detection plausible, on pages that fit no model (Rethinking ch. 1, p. 9), and shows an error in a recorded presence entering one (Rethinking ch. 15, p. 521). Neither page is about a model of detection. The verdict is the pattern's row's: owner, 2027-01-01, #83. | differs |
| `sim_truth` | `R/pk_sim_multiscale.R:134` | A simulated survey carries the values it was drawn from and both states the simulator drew; replicates not run default to 0. Dummy data from a known model (Rethinking ch. 3, p. 61). | aligned |
| `standard_rule` | `R/recovery-multiscale.R:24` | A design is standard with at least 35 sites, psi from 0.3 to 0.5, theta from 0.1 to 0.9, a chance of at least 0.93 that a site holding the species gives a positive, at least 0.8 that a sample's replicates show DNA that is in it, and at least half the sites with three or more samples. Three parts were chosen on measurements, each by a rule written before its grid was run: the floor, first 0.8, then 0.96 (#49), now 0.93 read on three samples a site, a line chosen after both were seen; the half of the sites with three samples, kept once every weakest survey that wording admits met the bar (#88); and the range of occupancy, first 0.3 to 0.7, cut to 0.5 where surveys at 0.6 miss on the site state (#86). Above 0.5, since #109, the floor rises with occupancy, by a rule written before its grid was run: a chance of at least 0.96 at 0.6 and 0.98 at 0.7 (#102). Simulation is how a design is shown to work (Rethinking ch. 3, p. 61), and every survey of independent sites measured inside the rule meets the bar with room (sites that share water break an assumption the rule does not read); some larger surveys outside it meet too. A rule written before its results is what the book asks of an analysis, and it allows a change to the plan that is documented and justified (Rethinking ch. 17, p. 555): the line the floor is read on was chosen after both were seen, and this row says so. | aligned |
| `rule_grids` | `R/recovery-multiscale.R:50` | What each rule that chose a part of `standard_rule` is read on: a table of simulated kinds of survey, a cell each. A cell is inside where it meets what a standard design is held to with a margin of at least 2, the margin being how far the nearest number its verdict reads is from its line, in that number's Monte Carlo errors: a simulated number is only as exact as its count of draws allows (BDA3 ch. 10, p. 267), and these rules read that error where the bar does not. The floor: site detections of 0.84, 0.87, 0.90, 0.93 and 0.96 at 35, 40 and 60 sites with three samples a site, the lowest with every cell at it and above inside, or 0.96 where none is; the same grid with two samples is measured beside it and sets nothing. The share of sites: three samples at half the sites with two or one at the rest, at those of 0.93 and 0.96 the wording admits, nine cells, and half stands only with every one inside. The range: occupancies of 0.3 to 0.7 by tenths, with three and five samples at 0.93, each end the farthest value from 0.5 with every cell between inside. The floor above 0.5: occupancies of 0.6 and 0.7 at 0.93, 0.96 and 0.98. When each was written is `standard_rule`'s to say. | aligned |
| `recovery_gof_off` | `R/recovery-multiscale.R:287` | Every recovery fit runs with the goodness-of-fit check off, as the pattern's do, and the check's power is measured apart. | no bearing |
| `recovery_live` | `tests/testthat/helper-recovery.R:8` | 1,000 surveys a design, live, from the logged run's seed: many simulated data sets (BDA3 ch. 10, p. 270). | aligned |
| `estimand_parameter` | `R/recovery-multiscale.R:289` | The truth an estimate is held to is the value a survey was simulated from (Rethinking ch. 3, p. 61 and BDA3 ch. 10, p. 270). With one sample a site the product of psi and theta is held too. | aligned |
| `heterogeneity_case` | `R/recovery-multiscale.R:433` | The goodness-of-fit check's power is measured on three scenarios, with a fourth it is not run on: its operating characteristic (BDA3 ch. 4, p. 91), at 99 simulated surveys each. | aligned |
| `stop_case` | `R/recovery-multiscale.R:296` | A standard design stops a sample's replicates at its first positive, and its estimates meet the bar (biases of +0.000, +0.004 and +0.003): measured for this model on a design held to the bar, where the pattern measured occupancy by a probe. What is skipped depends only on what earlier replicates showed (BDA3 ch. 18, p. 450). | aligned |
| `one_sample_case` | `R/recovery-multiscale.R:355` | One sample a site: only the product of psi and theta is in the data. It is recovered, and the split is where the search stopped (psi +0.043, theta -0.057), with `sites_resampled` failing on every fit. A parameter the data cannot settle, measured and said (BDA3 ch. 4, p. 89 and Rethinking ch. 6, p. 169). | aligned |
| `theta_high_case` | `R/recovery-multiscale.R:356` | DNA in nearly every sample: theta is flagged at its boundary in 0.316 of fits, which report no interval for it, so its coverage is 0.617 over all fits and 0.902 among the rest. The flag is the right one for an estimate at the edge (BDA3 ch. 16, p. 412). | aligned |
| `low_p_case` | `R/recovery-multiscale.R:357` | Few replicates at low detection: psi runs +0.039 high over all fits and +0.037 among the fits with no failed check, so for most of them no check says so. Found by simulating the design (Rethinking ch. 3, p. 61); a pass is not a statement that an estimate is sound. | aligned |
| `long_weak_case` | `R/recovery-multiscale.R:336` | Many samples with DNA in few: a site holding the species gives a positive with a chance of 0.84, so the design has been outside the rule since its floor rose to 0.96 and is under it at 0.93, and the tests name that floor as the one condition it breaks. It is measured inside the bar all the same, with psi +0.008 high. A design the rule turns away is still simulated and said (Rethinking ch. 3, p. 61). | aligned |

## What should change

None. The row that should change at the first read, the rule that calls a design standard
(#88), was read again once #92 changed the rule's floor, form and range, and it is aligned.

## Limits of this read

- It reads the choices this model makes in its own code. A choice made in a file every model
  shares is read once, in the pattern file, and the check holds a setting made there to the
  pattern file's row.
- It fits nothing new.
- A page cited without a quote is checked to exist, to be in the chapter named where the page's
  running head gives one, and to be listed below; its meaning rests on the read. Each page
  listed was read for this file's rows, the ones the pattern file also cites among them.
- Statements about the code hold at this file's commit. Move 3 of the backlog (#68) merged
  first and edited what most rows are anchored to, so on 2026-11-26 the check was run on the
  merged code, the 32 rows whose line had moved were given it again, and the rows whose code or
  rule had changed were read again (the call that makes the search, the search's form, the two
  starts, the covariance, the rule and its floor, the design made a hard case, and the two
  refusals that moved to shared code).
- Occupancy at two scales and a species that arrives or leaves between samples are in neither
  book.

## The pages read

Every page cited above, as the check enumerates them.

- Rethinking: 9, 44, 56, 61, 111, 161, 169, 185, 211, 219, 376, 499, 517, 521, 555
- BDA3: 84, 89, 91, 146, 172, 202, 261, 267, 270, 311, 312, 313, 356, 412, 450, 520
