# Removal against the two books

**Verified:** 2026-11-27; the goodness-of-fit rows, `gof_sites_statistic`, `heterogeneity_case` and the counts on 2026-12-02 (#109); `gof_sites_rule` on 2027-01-02 (#198) · **Issues:** #52 (this read); #12 built what it reads; #18 read the
pattern it copies, in `research/bayesian_alignment.md`, the pattern file below; #95 and #98 are the
rows it said should change, which #93 changed, #96 and #97 are the questions this read files,
#96 measured by #93 and #105 what it filed, #99 is what its review found in a sentence of the
article, and #38 is open beside them ·
**Produced by:** the code at this file's commit, read line by line; the logged run behind
`research/recovery.md`'s section on this model; each passage found by a search of the two
books' text by page (`cred::crd_pdf_ext_txt()` on each PDF) and read on its printed page;
every quote, page and row held by `data-raw/bayesian_alignment_check.R`, and each number
written to three or more decimals outside a code span held to a cell of the recovery CSVs or
to an exception its entry names; and two fits made for this read, of surveys typed by hand,
which "Limits of this read" gives ·
**Status:** read complete; the two rows it said should change were changed by #93 (#95, #98),
and its rows read again then.

The two books are McElreath, *Statistical Rethinking*, 2nd ed. (2020; Rethinking) and Gelman et
al., *Bayesian Data Analysis*, 3rd ed. (2013; BDA3). Pages are the printed ones, and each quote
carries its citekey, the form the check reads. A principle the pattern file quotes is cited
here by its page. A measured number is from removal's rows of
`research/recovery*.csv`, the logged run of `research/recovery.md`, unless its sentence says
where else it is from.

## In brief

**What was read.** `pk_fit_removal()` estimates the probability that one pass catches a fish
still there, one value for every site and pass, and from it the fish each site held. It copies
the pattern occupancy set, with three differences in kind: the likelihood is of each site's
catches given its total catch, so it has one parameter however many sites there are; an
abundance is computed from that parameter and a site's catch, and is not itself fitted; and
its interval is taken on another scale than a probability's. Thirty-seven choices were each tied
to the line of code that makes them: seventeen are choices of the pattern made again in this
model's code, under the pattern's names, and twenty are its own.

**What stands.** The abundance is the kind of estimand BDA3 separates from a parameter, a
quantity of the units at hand, reached in the two steps that book describes. Its standard error
carries the uncertainty in p by the delta method, which BDA3 names for an estimand computed
from fitted values, and its
interval is taken on the log of the fish missed, the scale on which it cannot fall below the
catch. The search has one parameter and at most one maximum, so it has no second start, and where the
catch did not fall the fit reports what the search returned with no interval, and two checks
fail on every such fit. The three hard designs each say what the estimate means where the model cannot work.

**Where it differs.** As the pattern does where it makes the pattern's choices: no prior, one
level for an interval, a goodness-of-fit check simulated from one set of fitted values, and one
statistic. Three differences are this model's own. A parameter for every site is conditioned
away, where the books would give the sites a distribution or average over them. One capture
probability is shared by every site, which is complete pooling, with nothing pooled in
abundance. And a missing catch is refused, where the pattern's fits take a visit that was not
made.

**What should change.** Nothing now. This read named two rows, each a check's row that said
something it had not read, and #93 changed both: the `optimiser` row passed on every removal fit,
because the fit wrote the code that check reads, and is now not run, saying why
(`optimiser_not_run`, #95); and at two passes the goodness-of-fit row said the fit matched the
catch exactly also where the catch rose and it did not, and now reads the catch first
(`gof_reason_two_passes`, #98).

**What this is not.** A refit of anything, or a second read of the choices made in code every
model shares: the interval for a probability, the boundary and convergence checks, the
goodness-of-fit bootstrap and the bar, the bar for a count among them, are the pattern file's
rows. Neither book has a removal model.

## The questions, one at a time

Each part gives the principle first, then where this model stands against it. What the code
does, and the line that does it, is in the table of choices below.

### What becomes of a parameter for every site? (Rethinking ch. 11; BDA3 ch. 3, 4, 8)

*The principle.* BDA3 lists, among the cases where its large-sample results fail, a model
whose parameters grow in number with the data:

> "sometimes a parameter is assigned for each sampling unit in a study" (gelman_etal2013Bayesiandata, p. 89)

Such parameters cannot in general be estimated consistently unless the data from each unit
grow too, the page goes on. The book's way with a parameter that the model needs and the
question does not is to average over it (BDA3 ch. 3, p. 63). And it separates a parameter from
a quantity of the units in hand, taking them in turn:

> "It is usually convenient to divide our analysis and computation into two steps" (gelman_etal2013Bayesiandata, p. 201)

The first step is inference for the parameters and the second for the values not observed,
given them. Where most of what could be observed was, the second is the more robust to the
model's assumptions (BDA3 ch. 8, p. 202).

*Where it stands.* The fish at a site are a parameter for every site. Fitted beside p they
gave a p of 0.447 where the truth is 0.4, in a prototype made for #12 on 30 sites of three
passes, since each site brings its own parameter. peek removes them by
conditioning: the catches of a site given its total do not depend on how many fish it held, so
the likelihood has p alone. That **differs by design** from the book's averaging
(`likelihood_conditional`). It is not far from it: with the fish at each site given a Poisson
distribution, the model of `unmarked::multinomPois()`, the catches given the totals are the
same multinomial, since Poisson counts given their total are multinomial (Rethinking ch. 11,
p. 365), and the tests hold peek's p to that package's. What follows is **aligned**
(`abundance_from_p`, `abundance_se`). An abundance is the catch plus the fish missed, a
quantity of the site and not of a population of sites, computed in a second step from the
fitted p, with a standard error that carries both the chance of missing fish and the
uncertainty in p.

### Is one p for every site a choice about pooling? (Rethinking ch. 13; BDA3 ch. 3, 5, 8)

*The principle.* Estimating one value for every cluster is one end of a range:

> "the same as estimating a common intercept for all ponds" (mcelreath2020StatisticalRethinking, p. 408)

That is complete pooling, and the same page says it assumes the clusters do not vary. The
other end, no pooling, learns nothing about one cluster from another, in the sentence of that
page the pattern file quotes, and one is not forced to choose between the two ends (BDA3 ch.
5, p. 115).
BDA3 sets the problem of a binomial count whose size is unknown as an exercise, and says why
a prior for it is hard to choose:

> "partly because of the discreteness of N" (gelman_etal2013Bayesiandata, p. 80)

The approach it then describes gives N a Poisson distribution with an unknown mean. A second
exercise asks for the number of fish in a pond from a
capture and a recapture (BDA3 ch. 8, p. 233).

*Where it stands.* The model sits at both ends at once, and that **differs by design**
(`shared_p`). Capture probability is pooled completely: every site and pass has one p, which
is what lets a site whose own catch did not fall be read at all. Abundance is not pooled: each
site's is computed from its own catch, with no distribution across sites. The cost of the first is measured by
a hard design with two capture probabilities among its sites, 0.7 at half and 0.3 at the other
(#96): abundance averages 28.9 fish where the truth is 40 at the sites at 0.3, and 42.8 at those
at 0.7, with no check the recovery fits run failing; the goodness-of-fit check rejects 0.180 of
such surveys.

### Is abundance's interval a fair summary? (BDA3 ch. 4)

*The principle.* A normal curve at the peak is better on a scale the quantity can range over
freely. BDA3's own example takes it on the log of a standard deviation, which keeps the
standard deviation positive (BDA3 ch. 4, p. 84), and says that for a quantity that must be
positive the curve taken on its own scale gives weight to negative values at any finite sample
(BDA3 ch. 4, p. 91). Where the true value is at the edge of its range the curve need not hold
even in the limit (BDA3 ch. 4, p. 90). An estimand computed from fitted values can be given a
normal approximation from its own mode and curvature, which the book says is sometimes called
the delta method (BDA3 ch. 4, p. 99). And a confidence region is one that holds the truth at
least as often as its level (BDA3 ch. 4, p. 92).

*Where it stands.* **Aligned** (`abundance_interval`, `abundance_no_catch`). The fish missed
must be positive, so their log is taken as normal and the ends carried back: the interval
cannot fall below the catch. It is then widened to whole fish, so it can hold a site where
every fish was caught. Its coverage on the three standard designs is 0.966, 1.000 and 0.973,
above its level, which the definition allows and the bar, a floor with no ceiling, does not
count against it. At four passes and a p of 0.7 nearly every fish is caught and the interval,
widened to whole fish, holds the truth at nearly every site: it is wider there than its level
needs. A site with no catch is at the edge, with no fish missed to take a log of, and
reports 0 with no interval. The level **differs** only in its default, as the pattern's does
(`interval_level`).

### Is the search believed? (BDA3 ch. 10, 13, 16)

*The principle.* Compute with logarithms (BDA3 ch. 10, p. 261). Any numerical method may find
a mode, with derivatives written out or differenced (BDA3 ch. 13, p. 312), and more than one start is for when a mode found may not be
the only one (BDA3 ch. 13, p. 311). A mode at the edge is a poor summary (BDA3 ch. 13, p. 313),
and where the maximum is at infinity the number the software returns, and its standard error,
are where the search stopped (BDA3 ch. 16, p. 412).

*Where it stands.* **Aligned** (`log_scale`, `one_start`, `hessian_from_score`,
`catch_did_not_fall`, `passes_needed`). The likelihood has one parameter and at most one
maximum, so one search of an interval is the whole of it, with no start to choose. Where the
catch summed over the sites did not fall, that maximum is at a p of 0 and an abundance without
bound: the book's case, in a model that is not a logistic regression. The search runs
toward the lower edge of its interval, the fit keeps the value and reports no standard error
and no interval for p or for any abundance, and `catch_declines` and the boundary check fail.
On the design with two passes and a p of 0.2 that is 0.130 of fits, and the same share of its
fits fails `hessian`. That check does not fail on every such fit: a survey of 50 sites that
each caught 20, 25 and 30 passes it. The `optimiser` check has nothing to read, since the
search returns no convergence code, so since #95 its row is not run and says why, as peek's rule
has a check not run say so (`optimiser_not_run`); until then the fit wrote a code of 0 and the
row passed on every fit, those 0.130 among them.

### Can the check see what breaks the model? (BDA3 ch. 6)

*The principle.* A test statistic is chosen for an aspect of the data that matters, and one
the fit reproduces is no test of the model (BDA3 ch. 6, p. 146, the page whose sentence on a
sufficient statistic the multi-scale file quotes). The same page says a classical p-value
substitutes a point estimate for the parameter.

*Where it stands.* The pooled statistic **differs** (`gof_statistic`), as occupancy's does:
the catch on each pass summed over the sites against what the fit expects. Where the
likelihood has a maximum inside 0 and 1 the fit reproduces the mean pass on which fish were
caught, so with two passes it then matches the summed catch on each pass and nothing is left
to compare. Not running that row at two passes is **aligned** with the page (`gof_not_run`),
and so is the reason it gives (`gof_reason_two_passes`): since #98 the catch is read first, so
a fit whose catch did not fall is told so at any number of passes, and only a two-pass fit
whose catch fell is told the model fits the catch on each pass exactly, which it does. With
three passes one comparison is left. It holds its level, rejecting 0.045
of surveys where the model holds, and seldom sees either way the model breaks: 0.115 where p
falls by pass, 0.180 where it differs among sites. Summed over sites, the statistic cannot tell
sites apart, and a measure for that aspect keeps them apart: by the rule #96 fixed before its
run one was worth having (#105), and since #109 a second row, `gof_sites`, takes the same
chi-square site by site, which is **aligned** with choosing a measure for the aspect that
matters (`gof_sites_statistic`). The fit does not reproduce each site's catch, so it also runs
at two passes. The simulation is from the fitted values, the abundance rounded to whole fish,
which **differs by design** as the pattern's does (`gof_simulate_plugin`).

### What may the data hold? (BDA3 ch. 8, 18)

*The principle.* Data that are missing for reasons that depend only on what was observed can
be left out of the likelihood, and the mechanism ignored, when its parameters are distinct from
the model's (BDA3 ch. 18, p. 450). Simulating data as observed depends on how they were
collected (BDA3 ch. 8, p. 202).

*Where it stands.* **Differs** (`missing_visit`). Every site needs a catch for every pass, and
a survey with a missing catch is refused, where the pattern's fits take a visit that was not
made. So a site that got fewer passes than the others cannot be fitted with them, whatever the
reason. And no design or scenario stops its passes on what earlier passes caught, so nothing
is measured under such a protocol, which the pattern's read asked for if one is ever used
(#97, and #38 for the rule's name).

### Does the rule name where the model works? (Rethinking ch. 3, 6; BDA3 ch. 10)

*The principle.* Whether a design can work is found by simulating it, as the pattern file
quotes (Rethinking ch. 3, p. 61), from true values picked first and compared with what the
fit returns (BDA3 ch. 10, p. 270). Selecting on a result distorts what the selected show
(Rethinking ch. 6, p. 161).

*Where it stands.* **Aligned** (`standard_rule`, `two_pass_case`, `falling_p_case`,
`varied_n_case`). The rule was written before any result of this code, its floor on the catch
from a paper and its floor on sites peek's own, and each of the three standard designs meets
the bar; the rule is held at those three points and not across its range. Every fit counts:
on the two-pass design the fits whose catch did not fall are in the mean, which they dominate,
and the fits with no failed check are reported beside it, where abundance still runs +4.474
fish high of a truth of 10. Where p falls by pass no check the recovery fits run flags
anything, p is read as 0.680, above even the first pass's 0.6, and abundance's interval holds
the truth at 0.586 of sites.

## The choices

One row per choice, with the line of code that makes it, which the check holds: no other part
of this file cites a line. A row whose name is one of the pattern file's makes that choice
again in this model's own code. A verdict of aligned, differs by design or differs cites a
page; `differs by design` names where the decision is recorded.

| choice | where | what it does, against the books | verdict |
|---|---|---|---|
| `interval_level` | `R/pk_fit_removal.R:107` | Intervals default to 0.95, as occupancy's do, and `level` is an argument. One interval at that level is a convention the book declines to defend (Rethinking ch. 3, p. 56). | differs |
| `likelihood_no_prior` | `R/pk_fit_removal.R:188` | Maximum likelihood with no penalty: the mode under a flat prior (Rethinking ch. 2, p. 44). Where the catch did not fall that maximum is at a p of 0, and the number returned is where the search stopped (BDA3 ch. 16, p. 412). The tests compare the fit with an estimator that weighs the likelihood by a prior on p, Carle and Strub's in FSA, and fit nothing with it. Decided for peek: owner, 2026-11-16, #18. | differs by design |
| `likelihood_conditional` | `R/pk_fit_removal.R:164` | The likelihood is of each site's catches given its total catch: a fish caught is caught on a given pass with a probability that depends on p and the number of passes alone. So the fish at a site, a parameter for every site, are not in it, where the book averages over a parameter the question does not ask about (BDA3 ch. 3, p. 63) and warns that one parameter a unit is not estimated consistently (BDA3 ch. 4, p. 89). Decided by question after the prototype with a parameter a site measured p high: owner, 2026-11-21, #12. | differs by design |
| `log_scale` | `R/pk_fit_removal.R:163` | The logs of p, of its complement and of the chance of being caught on some pass are each taken from the logit directly, so a p near 0 or 1 stays finite (BDA3 ch. 10, p. 261). | aligned |
| `one_start` | `R/pk_fit_removal.R:194` | One parameter, searched over the logit of p from -20 to 20 by `stats::optimize()`, which takes an interval and no start, to a tolerance of `1e-10`; its one answer is kept. The likelihood has at most one maximum, so the case the book runs several starts for does not arise (BDA3 ch. 13, p. 311), and any numerical method is the book's (BDA3 ch. 13, p. 312). The bounds are the fit's own. `research/recovery.md` has what a search by gradient from one start did on the floor design. | aligned |
| `hessian_from_score` | `R/pk_fit_removal.R:196` | The curvature at the estimate is `stats::optimHess()`'s, differenced from a score that is written out, and the variance of the logit of p is its inverse where it is finite and positive; otherwise the fit has no standard error. Derivatives written out or differenced are both the book's (BDA3 ch. 13, p. 312), and the curvature at the mode is where a standard error comes from (BDA3 ch. 4, p. 84). | aligned |
| `optimiser_not_run` | `R/pk_fit_removal.R:245` | `stats::optimize()` returns no convergence code, so the fit names the `optimiser` check as one it cannot answer, with that reason, and the row is not run: a check not run is a row that says so, by peek's own rule, and neither book treats a convergence code (the pattern's row `optimiser_code`). The search's warnings are kept and follow the reason in the row's note. Until #95 the fit wrote a code of 0 and the row passed on every fit, where on 0.130 of the two-pass design's the catch did not fall and the likelihood has no maximum inside the interval searched. | outside the books |
| `abundance_from_p` | `R/pk_fit_removal.R:209` | Abundance at a site is its total catch over the chance that a fish is caught on some pass: the catch plus the fish missed. A quantity of the units in hand, computed in a second step from the fitted parameter (BDA3 ch. 8, p. 201), and the more robust of the two kinds where most of what could be observed was (BDA3 ch. 8, p. 202). | aligned |
| `abundance_se` | `R/pk_fit_removal.R:216` | Its variance has two parts: the fish missed given the catch, and the uncertainty in p carried to the chance of being caught by the delta method, which the book names for an estimand computed from fitted values (BDA3 ch. 4, p. 99). | aligned |
| `abundance_interval` | `R/pk_fit_removal.R:222` | The log of the fish missed is taken as normal, with a spread from Chao (1987), and the ends are carried back and widened to whole fish, so the interval never falls below the catch and can hold a site where every fish was caught. The approximation on a scale the quantity ranges over freely (BDA3 ch. 4, p. 84), where on its own scale a positive quantity is given negative values (BDA3 ch. 4, p. 91). Coverage 0.966, 1.000 and 0.973 on the standard designs: at least its level, as a confidence region is defined (BDA3 ch. 4, p. 92), and more than it at four passes. Decided by question: owner, 2026-11-21, #12. | aligned |
| `abundance_no_catch` | `R/pk_fit_removal.R:230` | A site with no catch has an abundance of 0 and no interval, having no fish missed to take a log of, and every abundance loses its interval where the fit has no standard error. Where the true value may be at the edge of its range the normal approximation need not hold (BDA3 ch. 4, p. 90), and no interval is made up. | aligned |
| `catch_did_not_fall` | `R/pk_fit_removal.R:256` | The likelihood has a maximum inside 0 and 1 only where the mean pass on which fish were caught is below the middle pass. Where it is not, the maximum is at a p of 0 with abundance without bound, the search runs toward the lower edge of its interval, and `catch_declines` and the boundary check fail, so p and every abundance keep their value and report no interval; `hessian` fails on the same share of the two-pass design's fits, and not on every such fit, since a survey of 50 sites that each caught 20, 25 and 30 passes it: the number is where the search stopped (BDA3 ch. 16, p. 412), and a mode at the edge is a poor summary (BDA3 ch. 13, p. 313). | aligned |
| `sample_checks` | `R/pk_fit_removal.R:273` | `sites_with_catch` must be at least 1, and `catch_declines` passes where the mean pass of capture, over every site, is below the middle pass; its note counts the sites that caught as many on the last pass as on the first, and the sites that caught none. With no catch nothing is in the likelihood, which is then equal for every p (BDA3 ch. 4, p. 89). The check reads the pooled catch, so a site whose catch rose is fitted with the p the others show. | aligned |
| `passes_needed` | `R/pk_fit_removal.R:133` | A survey of one pass is refused: one catch a site cannot separate how many fish there were from how likely one was to be caught, a likelihood equal over a range of values (BDA3 ch. 4, p. 89). Rethinking says the same of pelts trapped from a population of hares: nothing better than a relative estimate can be had unless the chance of trapping is known (Rethinking ch. 16, p. 546). The simulator draws a survey of one pass all the same. | aligned |
| `whole_fish` | `R/pk_fit_removal.R:137` | A catch must be a whole number, 0 or more, to within `1e-8`, and is rounded to one; a survey of one site is taken, where the fit is the estimator for a single site that the help page names. | no bearing |
| `gof_statistic` | `R/pk_fit_removal.R:285` | The `gof` row's statistic: a chi-square of the catch on each pass, summed over the sites, against the total catch shared among the passes as the fit expects. Where the likelihood has a maximum inside 0 and 1 the fit reproduces the mean pass of capture, and a quantity the fit reproduces is no test of the model (BDA3 ch. 6, p. 146), so one comparison is left at three passes and none at two. It rejects 0.045 of surveys where the model holds, 0.115 where p falls by pass and 0.180 where p differs among sites, which a statistic summed over sites cannot tell apart. By the rule #96 fixed before its run, a second statistic that keeps the sites apart was worth having, and since #109 the fit has one beside it (`gof_sites_statistic`). | differs |
| `gof_sites_statistic` | `R/pk_fit_removal.R:295` | The `gof_sites` row's statistic: the same chi-square taken site by site, each site's catch shared among its passes as the fit expects, and summed. A measure chosen for the aspect the pooled one cannot see, capture that differs among sites, which the fit does not reproduce site by site (BDA3 ch. 6, p. 146). Chosen over a statistic on each site's mean pass by a rule written at #109's gate before its run (data-raw/removal_gof_choose.R, 1,000 surveys a scenario): the two rejected about 4% of surveys where the model holds and every one where p differs among sites, so the rule's last step took this one, which reads every pass of a site. It runs at two passes, where the catch fell, and is read on the same simulated surveys as `gof`. It gives up some of what `gof` sees where p falls by pass (BDA3 ch. 6, p. 146: a measure for each aspect, so the two are kept side by side). | aligned |
| `gof_sites_rule` | `R/recovery-removal.R:165` | The rule that chose the statistic `gof_sites` runs, read on the share of surveys each of two candidates rejects: the chi-square taken site by site, and a statistic on each site's mean pass. A candidate is eligible where, with the model holding, it rejects at most 0.05 of surveys and 2 Monte Carlo errors of such a share, at three passes and at two. Of those, the one that rejects most where p differs among sites wins, at three passes and then at two, and one within 2 errors of the best ties with it, the error of the difference taken as if the two were measured on different surveys. A tie left goes to the chi-square, and with no candidate eligible there is no second row. The error is the one the book gives a probability estimated from simulation draws (BDA3 ch. 10, p. 267). What the rule chose, and when it was written, are `gof_sites_statistic`'s to say. | aligned |
| `gof_not_run` | `R/pk_fit_removal.R:320` | Neither row is run where the catch did not fall or a fitted abundance is beyond the whole numbers a survey can be drawn with; at two passes `gof` is not run and `gof_sites` is. At two passes a fit whose likelihood has a maximum inside 0 and 1 matches the summed catch on each pass, and not running a statistic the fit reproduces is the book's point (BDA3 ch. 6, p. 146); it does not match each site's, so a two-pass survey keeps a check of the model since #109. | aligned |
| `gof_reason_two_passes` | `R/pk_fit_removal.R:327` | The row of a check not run gives its reason, and since #98 the catch is read before the passes: a fit whose catch did not fall is told so at any number of passes, and a two-pass fit is told the model fits the catch on each pass exactly only where the catch fell, where a statistic the fit reproduces is no test (BDA3 ch. 6, p. 146). Until #98 the passes were read first, and 50 sites that each caught 4 and then 6 were told the fit was exact where it expected 250 and 250 against 200 and 300. Since #109 the two-pass reason is the `gof` row's alone, and the reason a catch did not fall is the fit's, stopping both rows. | aligned |
| `gof_simulate_plugin` | `R/pk_fit_removal.R:336` | Surveys are simulated from one set of fitted values, the abundance at each site rounded to whole fish and the fitted p, 199 of them by default, each drawing its sites' totals anew where the likelihood conditions on them, where the classical test substitutes a point estimate and a predictive check averages over what the parameters might be (BDA3 ch. 6, p. 146). Follows from maximum likelihood: owner, 2026-11-16, #18. | differs by design |
| `aic` | `R/pk_fit_removal.R:241` | AIC is on every fit and nothing compares two fits. It is minus twice the log-likelihood of the catches given each site's total, the likelihood that was maximised, plus twice its one parameter: the book's definition for a point estimate (BDA3 ch. 7, p. 172), with Rethinking's three conditions for trusting it (Rethinking ch. 7, p. 219). The abundances are not counted, being computed and not fitted, so it compares only with another model of the catches given the totals. | aligned |
| `missing_visit` | `R/pk_fit_removal.R:134` | A missing catch is refused: every site needs a catch, 0 included, for every pass, where the pattern's fits leave out a visit that was not made, which is sound when whether it was made does not depend on what it would have shown (BDA3 ch. 18, p. 450). So sites with different numbers of passes cannot be fitted together, and every design and scenario has fixed passes, none stopping on what earlier passes caught. Whether to take such a survey is #97. | differs |
| `visits_independent` | `R/pk_fit_removal.R:10` | One capture probability for every site and pass, and the fish at each site closed to coming and going during the passes: the model's assumptions, stated in the documentation. Neither book has a removal model. | outside the books |
| `shared_p` | `R/pk_fit_removal.R:150` | The design of p is one column of ones, and the fit takes no formula: one p for every site, which is complete pooling (Rethinking ch. 13, p. 408), beside an abundance for each site with nothing pooled, the two ends the book says one is not forced to choose between (BDA3 ch. 5, p. 115). BDA3 sets a count of unknown size as an exercise, with an approach that gives the size a distribution (BDA3 ch. 3, p. 80), and asks for the fish in a pond in another (BDA3 ch. 8, p. 233). Decided at #12's gate: owner, 2026-11-21. What it costs where p differs among sites is measured by the hard design `p_differs` (#96): abundance 27.8% low at the sites where p is 0.3 and 7.0% high where it is 0.7, with no check the recovery fits run failing. | differs by design |
| `sim_truth` | `R/pk_sim_removal.R:76` | A simulated survey carries the fish each site held and the p of each pass, and is drawn as the model says: each pass catches from the fish the passes before it left. p may be given pass by pass, the way the hard design breaks the model. Dummy data from a known model (Rethinking ch. 3, p. 61). | aligned |
| `standard_rule` | `R/recovery-removal.R:18` | A design is standard with at least 30 sites, an expected catch a site of at least 30 fish, 3 or 4 passes, and one p from 0.4 to 0.7. Written before any result of this code; the catch floor is from a paper's restatement of another, which was not read, and the 30 sites are peek's own. Simulation is how a design is shown to work (Rethinking ch. 3, p. 61), and the three standard designs meet the bar. The rule is held at those three and not across its range. | aligned |
| `recovery_gof_off` | `R/recovery-removal.R:40` | Every recovery fit runs with the goodness-of-fit check off, as the pattern's do, and the check's power is measured apart. | no bearing |
| `recovery_live` | `tests/testthat/test-recovery-removal.R:10` | 1,000 surveys a design, live, from the logged run's seed: many simulated data sets (BDA3 ch. 10, p. 270). | aligned |
| `recovery_false_alarm` | `tests/testthat/test-recovery-removal.R:245` | On a standard design at most 0.05 of fits may fail one of the checks that run, five of the eight a fit has, its two goodness-of-fit rows being off and the `optimiser` row not run since #95: the checks' own operating characteristic, measured (BDA3 ch. 4, p. 91). | aligned |
| `hard_case_measured` | `tests/testthat/test-recovery-removal.R:282` | A hard case asserts the direction and rough size it was measured to have. Its limits were set from the first run, so they guard against change and are not a bar. | no bearing |
| `estimand_parameter` | `R/recovery-removal.R:65` | The truth an abundance is held to is the fish its own site held in that survey, and p's the value the survey was drawn from, the mean over passes where it falls (Rethinking ch. 3, p. 61 and BDA3 ch. 10, p. 270). A count is held to a bar of its own, the pattern's row `bar_count`. | aligned |
| `heterogeneity_case` | `R/recovery-removal.R:215` | The goodness-of-fit check's power is measured on five scenarios, each of 200 surveys with 99 simulated, the last two at two passes (#109): its operating characteristic (BDA3 ch. 4, p. 91). The two with two capture probabilities among the sites bind two simulated surveys, since the simulator takes p by pass and not by site; the hard design `p_differs` simulates its sites from the same facts the same way. | aligned |
| `falling_p_case` | `R/recovery-removal.R:109` | Capture that falls by pass, 0.6 then 0.45 then 0.3: p is read as 0.680 and abundance low, with intervals holding the truth at 0.586 of sites, and none of the checks the recovery fits run flags it. Found by simulating the design (Rethinking ch. 3, p. 61); a pass is not a statement that an estimate is sound. | aligned |
| `two_pass_case` | `R/recovery-removal.R:108` | Two passes at a p of 0.2 with 10 fish a site: the catch did not fall in 0.130 of surveys, which put abundance without bound and dominate the design's mean. Every fit counts in the bar, and the fits with no failed check are reported beside it, where abundance runs +4.474 fish high: selecting on a check selects on the estimate (Rethinking ch. 6, p. 161). | aligned |
| `varied_n_case` | `R/recovery-removal.R:107` | A standard design draws each site's fish from a Poisson distribution, and each abundance is held to its own site's draw. The fit has no distribution for abundance, so this measures it where sites differ (Rethinking ch. 3, p. 61). | aligned |
| `passes_fixed` | `R/recovery-removal.R:210` | No scenario of the goodness-of-fit runs stops its passes on what earlier passes caught, and no design does. How the data were collected matters to a simulation of them (BDA3 ch. 8, p. 202); here there is one way, and the fit refuses any other (`missing_visit`). | no bearing |

## What should change

Nothing now. The two rows this read named were changed by #93: the optimiser's (#95, the owner
chose a row not run, with its reason) and the goodness-of-fit row's reason at two passes (#98,
the catch read before the passes).

## Limits of this read

- It reads the choices this model makes in its own code. A choice made in a file every model
  shares is read once, in the pattern file, and the check holds a setting made there to the
  pattern file's row.
- It refits no design. Two fits were made for it, each of a survey typed by hand to show what
  a row says: `pk_fit_removal(matrix(c(20, 25, 30), 50, 3, byrow = TRUE), nsim = 0)`, whose
  `hessian` row passes, and `pk_fit_removal(matrix(c(4, 6), 50, 2, byrow = TRUE), nsim = 19)`,
  whose `gof` row gave the two-pass reason until #98 and since gives the reason that its catch
  did not fall. The prototype with a parameter for every site is #12's, in that
  issue's archive: its p is the one measured number here that is from neither the logged run
  nor those two fits.
- A page cited without a quote is checked to exist, to be in the chapter named where the page's
  running head gives one, and to be listed below; its meaning rests on the read. Each page
  listed was read for this file, the ones the pattern file also cites among them.
- Statements about the code hold at this file's commit.
- The papers the help page cites for the model were not read for this file: what it says of
  them is what the help page and `research/recovery.md` say.
- No page of either book matches `removal`, `depletion`, `electrofish`, `catchab` or `closure`,
  searched over the whole text of both in any case, so a removal model is in neither.

## The pages read

Every page cited above, as the check enumerates them.

- Rethinking: 44, 56, 61, 161, 219, 365, 408, 546
- BDA3: 63, 80, 84, 89, 90, 91, 92, 99, 115, 146, 172, 201, 202, 233, 261, 267, 270, 311, 312, 313, 412, 450
