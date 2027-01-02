# Richness and sample coverage against the two books

**Verified:** 2027-01-01; `visits_independent`, `interval_from_observed`, `interval_none_added`, `sample_checks` and `unflagged_worse` on 2027-01-02 (#196) · **Issues:** #80 (this read); #14 built what it reads; #18 read the
pattern it copies, in `research/bayesian_alignment.md`, the pattern file below; #187 is the row it
said should change, which #196 changed, #188 and #189 are the questions it files, #188 answered by
#196, and #83 asked of the pattern's rows the
question this read answers for its own rule · **Produced by:** the code at this file's commit, read
line by line and run on the cases its sentences name; the logged run, the run that chose the range,
and the later run of a visit against a site as the unit; the order of #14's commits and its archived
plan, for what was written before what; each passage found by a search of the two books' text by
page and then read on its printed page; every quote, page and row held by
`data-raw/bayesian_alignment_check.R` · **Status:** read complete; the one row it said should change was changed by #196 (#187), and read again then.

The two books are McElreath, *Statistical Rethinking*, 2nd ed. (2020; Rethinking) and Gelman et al.,
*Bayesian Data Analysis*, 3rd ed. (2013; BDA3). Pages are the printed ones, and each quote carries
its citekey. A principle the pattern file or the overlap file quotes is cited here by its page and
not quoted again. A number written to three or more decimals is a cell of this estimate's rows of
`research/recovery*.csv` or of the range run's two files, unless its sentence says otherwise.

## In brief

**What was read.** `pk_fit_richness()` estimates how many species the community a survey sampled
holds, from which species each unit detected, and the survey's sample coverage: the share of a
unit's expected detections that belongs to species the survey detected. Both are computed by the
iNEXT package, which the fit wraps. It keeps the pattern's shell around an estimate with no model
behind it, as activity overlap does, and sets two things its package reports aside on a
measurement. Thirty-six choices were each tied to the line that makes them: twelve are the
pattern's made again here, under its names, and twenty-four are its own.

**What stands.** The estimate is judged as every model in peek is, over surveys simulated from known
values, which BDA3 grants can be done for any estimate. The package is checked and not trusted: the
formulas the papers give are written out again in the tests. The truth is stated, the community and
not the species at the sites drawn. The range was set by a rule in code before its run, and read as
written where that put the floor at four times the size earlier runs had pointed to. Where the plan
changed, the change and its reason are on the record. The one assumption a design breaks, units
drawn on their own, is measured.

**Where it differs.** By design, in having no model, in an interval that is not its package's, and in
a sample coverage with no interval. BDA3 sets the same problem as an exercise, with a model of the
species' rates, and asks of it an interval, a check and the sensitivity to each assumption; here
nothing in a fit tests what the estimate takes as given. The interval was kept on coverage. The standard
designs are the cells of the range run that set the range, on one community's spread. Sites
visited again are fitted at one level, where the book would model each. And a fit can pass both
checks while its estimate is half the community.

**What should change.** Nothing now. This read named one row: the fit's help stated two of the three
things the estimate takes as given. It states the three since #196 (#187). Of the two questions
filed, one is open: designs that break what no design breaks (#189). The other, whether anything a
fit holds could mark a survey whose estimate is far off, was answered without a measurement: the
checks stay as they are and the help says what was measured (owner, 2027-01-02, #188).

**What this is not.** A refit, or a second read of the choices made in code every model shares:
those are the pattern file's rows.

## The questions, one at a time

Each part gives the principle, then where this estimate stands. What the code does, and the line
that does it, is in the table of choices below.

### Can an estimate with no model be judged at all? (BDA3 ch. 4, 6, 12)

BDA3 sets methods that avoid a probability model beside its own, and prefers to build a model and
check it against the data (BDA3 ch. 4, p. 96); it also says the large-sample frequency properties of
any estimate can be evaluated, whatever its derivation (BDA3 ch. 4, p. 92). The bar is such an
evaluation, at the sizes a survey has. It is the bar a count from a model meets, with one test
fewer: the book's check compares the data with data replicated from the fitted model
(BDA3 ch. 6, p. 145), and with no probability fitted to any species there is nothing to replicate
from. A fit comes back with its goodness-of-fit row and three convergence rows not run, each saying
why.

What stands in for trust in the package is a second derivation in the tests: the papers' formulas
where a paper read gives one, iNEXT's own arrangement where none does. The book asks the same of a gradient
programmed by hand, two routines that must agree to several decimals (BDA3 ch. 12, p. 301).

### Is counting what was never seen in the books? (Rethinking ch. 1, 15; BDA3 ch. 2, 3, 5, 8, 13)

The first read (#18) said it was outside both. It is not. Rethinking names the number of species in
a place as a thing that takes a model to measure (Rethinking ch. 1, p. 2), and says what a species
with no detection is: not there, or there and not seen (Rethinking ch. 15, p. 499). BDA3 sets the
problem as an exercise. Its data are the number of species observed exactly once, twice and so on,
counted by the times an animal of each was caught where this estimate counts the units that
detected each. It gives a model, a rate for each species with the rates drawn from one
distribution, and asks for "an estimate and approximate 95% posterior interval for the number of
additional species that would be observed if 10,000 more animals were caught"
(gelman_etal2013Bayesiandata, p. 350), for a check of the model's fit, and for the sensitivity of
that inference to each assumption (BDA3 ch. 13, pp. 349-350). Rates drawn from one distribution are the partial pooling the pattern's
`no_pooling` stands at one end of (BDA3 ch. 5, p. 115).

The estimate here gives no rate to any species, and asks for the whole community, where the
exercise asks for the species a further catch would add. So the verdict is a difference, not an
absence. Other passages found are of one unknown count given a prior, among them a population from a capture and a recapture
(BDA3 ch. 8, p. 233), a binomial of unknown size (BDA3 ch. 3, p. 80), and the number of cable cars
from one car's number (BDA3 ch. 2, p. 59).

### What is the estimate of? (BDA3 ch. 8)

BDA3 separates two kinds of estimand: a quantity of the units at hand, unobserved but observable, and
a quantity of the process behind them (BDA3 ch. 8, p. 201), a statement about the infinity of values
not observed (BDA3 ch. 8, p. 202). Richness is of the second kind, by decision: the community every
unit like these could detect, and not the species present at the sites drawn, which the simulator
records beside it. Sample coverage is of the first kind, a property of the survey that was made.

The estimate takes each unit as drawn on its own. Sites visited again are the book's cluster sample:
"The general principle of modeling for cluster sampling is to include a parameter for each level of
clustering." (gelman_etal2013Bayesiandata, p. 211). The estimate has one level. Two designs break
this on purpose, and a later run fits their surveys with a site as the unit: the interval then holds
the truth more often, and the estimates lie further apart.

### Is the interval a fair summary? (Rethinking ch. 3, 4; BDA3 ch. 2, 4)

Richness's interval is its package's above and peek's below. iNEXT takes the species not observed as
log-normal, a normal approximation set on a logarithm so that their number stays positive
(BDA3 ch. 4, p. 84), so its interval starts above the species observed wherever the estimate adds
any, before iNEXT rounds it. Over the
eight sizes of the range run it held the truth in 0.6105 to 0.913 of the camera spread's surveys.
The fit starts the interval at the species observed, which the community cannot be below, and keeps
iNEXT's upper end: that interval held the truth in 0.865 to 0.9735. The choice was made on coverage,
which BDA3 holds is not enough alone to judge an interval by (BDA3 ch. 4, p. 95).

Sample coverage has no interval. The one iNEXT offers held a survey's own coverage in 0.700 to 0.780
of surveys and the coverage expected in 0.884 to 0.962: an interval for an average, where one for a
single case takes in the case's own spread as well (Rethinking ch. 4, p. 107). Given that, the fit
reports none, and both books would report the uncertainty: "In addition to point summaries, it is
nearly always important to report posterior uncertainty." (gelman_etal2013Bayesiandata, p. 33), and
a point alone discards information (Rethinking ch. 3, p. 58). The decision is on the record; over the
thirteen designs the estimate's mean was within 0.013 of the surveys' own.

### Was the range set to pass? (Rethinking ch. 4, 7, 10, 17; BDA3 ch. 10)

The first standard designs missed the bar set at the gate, a lower bound's, by its coverage, so the
bar, the interval and the range were each set again. Rethinking's warning is of a model adjusted in
light of the observed data to reach a result (Rethinking ch. 4, p. 97); this was a range moved to
where the estimate meets the bar, on simulated surveys. The book's remedy is a plan made first and
kept, with any change documented and justified (Rethinking ch. 17, p. 555). The record has changes
made after results, each with its reason. After the prototype: a count's bar in place of a lower
bound's, iNEXT's interval set aside, sample coverage's interval dropped, and the first rule for a
standard design replaced. After the range run: the second row of the sample check. After the first
recovery run: a hard design added, which chose nothing.

The rule that then chose the range was in code before the file of its run, with its spreads, sizes,
seed and the one spread that would choose. It was read as written where that was costly: earlier
runs had pointed to a floor of about 150 units, the rule's own table has 150 and 250 inside, and 400
units, half a Monte Carlo error short of its margin, put the floor at 600. Every cell is in the
table, as the book asks of analyses tried (Rethinking ch. 10, p. 319).

What the rule leaves is what activity overlap's left. The three standard designs are the cells the
rule found inside from the floor up: new surveys, of a spread and sizes already chosen on, where the
book scores a choice on a sample other than the one it was made on (Rethinking ch. 7, p. 213), and a
check on fake data is formally over many true values (BDA3 ch. 10, p. 270). The run itself shows the
range is one community's: at 600 units the spread with many rare species is 0.1042 of its truth
above it.

### What do the checks see? (Rethinking ch. 6; BDA3 ch. 4)

Two checks can fail: estimated coverage under its floor, and an estimate resting on the species
detected once alone. The pattern's sample checks mark where no estimate exists (BDA3 ch. 4, p. 89).
These mark a survey short of detections, or of species detected twice, and neither is where the
estimate is far off. With many rare species and 60 units the mean is half the community and no fit
is under the coverage floor. With 15 units the fits that pass both checks are further from the truth than all
fits are, the reverse of what a second reading among the unflagged fits is for
(Rethinking ch. 6, p. 161). Inside the range the fits the second check flags do run higher than the
rest. Whether anything a fit holds could mark the misses was not measured: the owner chose to have the
help say what the two checks do not see (2027-01-02, #188).

### What does the estimate take as given? (Rethinking ch. 1, 15; BDA3 ch. 16, 18)

Three things, by the article: units drawn on their own, one chance of detecting a species in any
unit, and species told apart correctly in a community that does not change. The help has all three
since #187. The third is the one a single record breaks, since a detection recorded as a species not
otherwise observed is a species detected in exactly one unit, the count the estimate is built on.
Rethinking has the case in a sighting of a species thought extinct: "There are mistaken
confirmations (false positives) and mistaken disconfirmations (false negatives)."
(mcelreath2020StatisticalRethinking, p. 8). BDA3 leaves a rare group out of an analysis because "even
a small rate of misclassifications could cause large distortions in the estimates for that group"
(gelman_etal2013Bayesiandata, p. 420). No design has such a record (#189). A cell that could not be
assessed is refused, where the pattern leaves a missing visit out of a likelihood
(BDA3 ch. 18, p. 450) and the book warns of dropping whole cases (Rethinking ch. 15, p. 499).

### Which of the pattern's rows hold here?

Of the pattern's 60 rows, 12 are made again in this estimate's own code and are in the table below
under their names. Seventeen are made in code every model shares and hold of a richness fit as the
pattern reads them: the bar, for a count and for an estimate with no interval, the logged run, the
rows a fit comes back with, what a fit with no optimiser, no design or no check gets, and the
version asked of a wrapped package. Two of the seventeen were added by this read, and two more,
which had every estimate held to a coverage and a missing interval only a miss, now say what the bar
does with an estimate that has none. Four are shared and have nothing to read here: the three
convergence checks, rows not run, and the boundary check, which gives no row. The other 27 have
nothing to hold, since there is no likelihood, no search, no covariate and no unseen state.

Should any of them hold? One is filed as a question: no design has a false detection or a community
that changes, which the pattern's `no_false_positive` and `closure_case` are about (#189).

## The choices

| choice | where | what it does, against the books | verdict |
|---|---|---|---|
| `estimator_no_model` | `R/pk_fit_richness.R:211` | Richness and sample coverage are arithmetic on the number of units each species was detected in, with no probability model of the detections: no detection probability is fitted to any species, so there is no likelihood, no parameter and nothing to maximise. BDA3 would build a model and check it against the data, and finds an estimator judged by its frequency properties the less satisfactory way (BDA3 ch. 4, p. 96); it also says the large-sample frequency properties of any estimate can be evaluated, whatever its derivation (BDA3 ch. 4, p. 92), and the bar is such an evaluation, made at the sizes a survey has and not in the limit. Wrapping iNEXT's estimators, with the simulation as the test they do not carry, is what #14 set out to do (plan approved 2026-11-23). | differs by design |
| `unseen_counted` | `R/pk_fit_richness.R:14` | The estimate adds to the species observed those it judges were missed: the species detected in exactly one unit, squared, over twice those detected in exactly two, by a factor for the units; a second form where none was detected in exactly two; and nothing where none was detected in exactly one, or one was and none in exactly two. BDA3 sets the problem as an exercise, on the number of species observed exactly once, twice and so on by the times an animal of each was caught, and gives it a model: each species caught at a rate of its own, the rates drawn from one distribution. It asks for a posterior interval for the species a further catch would add, a check of the model's fit to the data, and the sensitivity of that inference to each assumption (BDA3 ch. 13, pp. 349-350). Here no rate is given to any species, where rates drawn from one distribution are the book's middle between pooling all and none (BDA3 ch. 5, p. 115). #18's sentence that counting species never seen is outside both books does not stand. | differs |
| `undetected_species` | `R/pk_fit_richness.R:213` | A species no unit detected is left out before anything is computed, so a row of zeros changes nothing: the matrix cannot say which of two things its absence is, a species that is not there or one that is there and was not seen (Rethinking ch. 15, p. 499). The estimate is of the number of the second kind, and a simulated survey's truth leaves out a species with no chance of detection. | aligned |
| `wrapped_package` | `R/pk_fit_richness.R:151` | Both estimates are iNEXT's, from three of its functions: richness, its standard error and its upper end from one, the two counts from a second, and coverage from a third at the units surveyed, which does not round it where the second rounds it to 4 decimals. The tests do not take them on trust. Both forms of the estimate, the log-normal form of its interval, and coverage where a species was detected in exactly two units are written out again from the papers' formulas. Coverage where none was, and the variance under that interval, are written out as iNEXT has them: a test holds the first form's variance between the same expression with no factor for the units, by that factor and by its square, and the second form's, with the standard error and upper end where no species is added, is from iNEXT's source, so a change to any is seen. The fit's numbers are held to iNEXT's own. A second derivation as a check on the first is the book's advice for a gradient programmed by hand, where two that do not agree to several decimals mean a mistake (BDA3 ch. 12, p. 301). | aligned |
| `inext_version` | `R/pk_fit_richness.R:171` | The fit is refused on an iNEXT older than `3.0.0`, the oldest its calls work with; the package's own requirement says the same, and a test holds the two together. The shared code that refuses is the pattern's `backend_version`. Bookkeeping. | no bearing |
| `aic` | `R/pk_fit_richness.R:157` | `loglik` and `aic` are `NA`. The pattern's row is about a criterion on every fit that nothing compares; here there is no likelihood to make one from, and the field says so in place of a number. | no bearing |
| `convergence_none` | `R/pk_fit_richness.R:160` | The fit says it has no optimiser, so `optimiser`, `hessian` and `standard_errors` come back as rows that are not run, each with that reason (the shared code that reads it is the pattern's `checks_no_optimiser`). Nothing was searched for, so there is no answer of a search to doubt. | no bearing |
| `gof_none` | `R/pk_fit_richness.R:278` | `gof` comes back not run, with the estimator's own reason: a check by simulation compares the data with replicated data drawn from the model (BDA3 ch. 6, p. 145), and no detection probability was fitted to draw from. The fit asks for 1 simulated survey so that the row gives this reason; asked for none, the row says none was asked for. So nothing in a fit tests what the estimate takes as given, which is the book's complaint of such methods (BDA3 ch. 4, p. 96), and the exercise it sets on this problem asks for a check of the model's fit to the data (BDA3 ch. 13, p. 350). | differs |
| `interval_level` | `R/pk_fit_richness.R:143` | The interval defaults to 0.95 and `level` is an argument: one interval at a conventional level, which the book declines to defend (Rethinking ch. 3, p. 56). As the pattern has it, with one thing of its own: the lower end is the species observed at every level, so `level` moves the upper end alone; in the range run every interval that missed the truth ended below it. | differs |
| `interval_from_observed` | `R/pk_fit_richness.R:221` | Richness's interval runs from the species observed to iNEXT's upper end: the fit takes the first, second, third and fifth of what iNEXT returns, by position, and leaves the fourth, iNEXT's lower end. Its lower end is a whole number; the estimate and the upper end are iNEXT's, rounded to 3 decimals. iNEXT takes the species not observed as log-normal, a normal approximation on a logarithm, which keeps their number positive (BDA3 ch. 4, p. 84), so its interval starts above the species observed wherever its estimate adds any, before that rounding. That rounding hides it where little is added, about 0.02 of a species at the default level: a survey of 28 species with an estimate of 28.02 gets a lower end of 28. The fit's help says so since #187, and that a survey which has found every species can get an iNEXT interval wholly above the truth. Over the range run's eight sizes of the camera spread it held the truth in 0.6105 to 0.913 of surveys, and the interval reported in 0.865 to 0.9735. The interval was chosen on that coverage, a prototype's and then the kept run's, and BDA3 holds that coverage alone is not enough to judge an interval by (BDA3 ch. 4, p. 95); beside coverage it has a lower end the community cannot be under. Decided: owner, 2026-11-23, #14. | differs by design |
| `interval_none_added` | `R/pk_fit_richness.R:59` | Where no species was detected in exactly one unit, or one was and none in exactly two, the estimate is the species observed, and iNEXT's standard error and upper end are of another kind that none of the papers read gives: a normal interval about the species observed over 1 less the mean of exp(-k), k the units that detected a species, written out in the tests from iNEXT's source. Its centre is close to the species observed and it is short where nearly every species was detected in many units, and neither holds of every survey: with 30 species each detected in two of 200 units and five in twenty, it runs from 35 to 43.5 with both checks passing. The fit's help says both since #187. A normal approximation for a quantity that cannot pass a limit gives weight to values past it (BDA3 ch. 4, p. 91); iNEXT's own lower end is at the species observed or above them. The fit carries the two counts that say which form was used, and no row or field names the form. | differs |
| `interval_missing` | `R/pk_fit_richness.R:223` | Where iNEXT's standard error or upper end is not a finite number, richness keeps its estimate and has no standard error and no interval: the species observed alone would read as one. It happens where iNEXT's variance for a survey with no species added comes out below zero, in 16 of 4,000 small surveys drawn for this read, a count that moves with how they are drawn, each with no species detected in exactly one unit, and in no survey of the range run. As the pattern has it, an estimate with no interval and not a made one; what a fit reports where a wrapped package's variance is not a number is peek's own rule. | no bearing |
| `coverage_no_interval` | `R/pk_fit_richness.R:226` | Sample coverage is reported with no standard error and no interval. iNEXT offers one by bootstrap, built for the coverage such surveys have on average: over 500 surveys at each of three sizes it held a survey's own coverage in 0.700 to 0.780 of them and the coverage expected in 0.884 to 0.962. That is the book's difference between an interval for an average and one for a single case, which takes in the case's own spread (Rethinking ch. 4, p. 107), and a survey's own coverage is a quantity of the units at hand, of the kind BDA3 calls predictable (BDA3 ch. 8, p. 201). Given an interval that held too seldom, the fit reports none, where both books would report the uncertainty (BDA3 ch. 2, p. 33), since a point alone discards information (Rethinking ch. 3, p. 58). Decided: owner, 2026-11-23, #14. | differs by design |
| `sample_checks` | `R/pk_fit_richness.R:195` | `coverage` fails where estimated sample coverage is under 0.9, and `seen_twice` where the estimate rests on the species detected once alone, against a floor of one species detected in exactly two units; they are the only checks a fit can fail. Both floors are peek's own, written at #14's gate before any fit, since no paper read gives one. The pattern's sample checks say where no estimate exists (BDA3 ch. 4, p. 89); these say where one rests on little, and not where it is far off: on the design with many rare species at 60 units the mean is 15.1 of 30 species, no fit is under the coverage floor, and the fits that pass both checks average lower than all fits do. Whether anything a fit holds could say so was #188: the owner kept the two checks as they are, with the help giving those two averages (2027-01-02). | differs |
| `check_changed` | `R/pk_fit_richness.R:247` | The second row was two at first, one for the species detected in exactly one unit and one for those in exactly two, each failing at none. The range run showed both failing on the best surveys, where nothing is left to find, so the row now fails only where none was detected in exactly two and two or more in exactly one, the case in which the estimate uses its second form. A check changed on what a run showed, with the change and its reason on the record (Rethinking ch. 17, p. 555). It passes a survey with nothing left to find, which a survey that missed every rare species also looks like. | aligned |
| `lower_bound` | `tests/testthat/test-recovery-richness.R:39` | Chao (1987) derives the estimate as a lower bound, and #14's gate first gave richness a bound's bar: an interval holding the truth in 0.90 of fits and a mean not above the truth. A prototype showed the mean above the truth from about 150 units, and the owner withdrew that bar for the one a count is held to (2026-11-23, #14). The live test asserts the mean is above the truth on each standard design; in the logged run it is 0.2 to 3.5% above. A bar set before the results and changed after them with the reason written down is the plan the book asks for and the allowance it makes (Rethinking ch. 17, p. 555), and the change was made on simulated surveys and no observed data, which is not the adjustment the book warns of (Rethinking ch. 4, p. 97). | aligned |
| `standard_rule` | `R/recovery-richness.R:134` | A design is standard on the camera spread with 1 visit to each site and from 600 to 2,000 units: where the estimate can work, found by simulation (Rethinking ch. 3, p. 61). The two sizes are the range run's, by its rule (`range_rule`), and the spread was fixed at #14's gate. | aligned |
| `range_rule` | `R/recovery-richness.R:102` | The range was set by a run of 2,000 surveys at each of eight sizes, 60 to 2,000 units, of four spreads from one seed, and a rule in code before the file of that run: a size is inside where richness's mean, its interval's coverage and the coverage estimate's mean each clear their bar with 2 Monte Carlo errors to spare, and the floor is the smallest size inside with every larger one. One spread chooses, the camera spread, named before the run. The rule came after a prototype and after exploratory runs that pointed to a floor of about 150 units, and was read as written against them: 400 units is inside the bar and half an error short of the two to spare, so the floor is 600, 3.5 errors inside on the mean. A floor of 150 was named and left to the owner. A second, smaller run in the same script chooses nothing: 500 surveys at each of three sizes with iNEXT's interval for coverage at 50 resamples, from a seed of its own. A plan made first and kept against the earlier runs (Rethinking ch. 17, p. 555), every cell described (Rethinking ch. 10, p. 319), and an accuracy given for each simulated quantity (BDA3 ch. 10, p. 267). | aligned |
| `designs_on_chosen_cells` | `R/recovery-richness.R:188` | The three standard designs are the choosing spread at 600, 1,000 and 2,000 units: the three cells of the range run that the rule found inside from the floor up. The surveys are new, from another seed, and the spread and the sizes are not, where the book separates a score on the sample a choice was made on from a score on another (Rethinking ch. 7, p. 213), and a check on fake data is formally over many true values (BDA3 ch. 10, p. 270). The range run holds three other spreads, which chose nothing: at 600 units the second camera survey's is inside, and the one with many rare species is 0.1042 of its truth above it and inside only at 2,000. So the range is one community's. | differs |
| `spread_published` | `R/recovery-richness.R:14` | The spread the designs use is one published camera-trap survey's: the share of its units that detected each of its 30 species, to 3 decimals, from `0.504` down to `0.002` for the last six, fixed at #14's gate before any fit and used as read. One reasonable value of the truth is what the book's check on fake data takes in practice (BDA3 ch. 10, p. 270); it is one community. | aligned |
| `spreads_reported` | `R/recovery-richness.R:22` | Three more spreads are run and choose nothing: a second camera survey's 62 species, from `0.718` of units down to `0.001` for the last 20; the first spread's ten largest shares with twenty species at its smallest; and thirty species detected alike, each in `0.03` of units. They are the range run's other rows and the spreads of four hard designs. Trying the estimate on communities unlike the one it is held to, and reporting each, is the book's sensitivity analysis (Rethinking ch. 10, p. 319). | aligned |
| `share_split` | `R/recovery-richness.R:37` | A share is split evenly between presence at a site and detection on a visit, each its square root. With one visit to each site the split changes nothing, since a species is detected in its share of the units however it is split; with the sites visited again it sets how much of a species' rarity is absence from a site, which no visit there makes up. Nothing measures another split: the two designs that visit sites again are read at this one. | no bearing |
| `estimand_parameter` | `R/recovery-richness.R:175` | Richness is held to the community: every species with some chance of being detected in a unit like these, and not the species present at the sites drawn. BDA3 separates the two kinds of estimand, a quantity of the units at hand and one of the process behind them (BDA3 ch. 8, p. 201), and a statement of the second kind is about the infinity of values not observed (BDA3 ch. 8, p. 202). The truth is the value the data were simulated under, which is what both books' recovery checks compare with (Rethinking ch. 3, p. 61 and BDA3 ch. 10, p. 270). Sample coverage is held to each survey's own coverage, a quantity of the survey at hand. Decided: owner, 2026-11-23, #14. | aligned |
| `second_truth` | `R/recovery-richness.R:50` | The species present at one or more of the sites drawn are a second count, which the simulator records for each survey and no row of a run carries. What a design expects of it, and of the species observed, is a closed form of the design's facts, which each design's description prints and a test holds to the average of surveys drawn. Keeping both counts is the book's two estimands kept apart (BDA3 ch. 8, p. 201). | aligned |
| `units_not_independent` | `R/recovery-richness.R:195` | Two hard designs visit each site ten times, so a site's units share which species it holds: the book's cluster sample, whose principle is a parameter for each level of clustering (BDA3 ch. 8, p. 211), and the estimate has one level. With 60 sites the design meets the bar's numbers, since nearly every species is at one of them; with 15 the mean is 24.2 of 30 species, the interval holds the truth in 0.7715 of fits, and 0.076 of fits are flagged. An assumption broken on purpose, and what the estimate then does measured (Rethinking ch. 3, p. 61). | aligned |
| `unit_is_visit` | `R/pk_sim_richness.R:107` | A unit of the simulator is one visit to one site, so a survey of sites visited again has a column for each visit. A run made after #14 fits the same 2,000 surveys of each of those two designs both ways. With a site as the unit the interval holds the truth in 0.956 of them at 60 sites and 0.905 at 15, against 0.9215 and 0.775 with a visit, and the estimates lie further apart, a standard deviation of 6.0 and 11.3 species against 4.7 and 6.7. Neither form is the book's model of a cluster sample, which has a parameter for each level of clustering (BDA3 ch. 8, p. 211): a site as the unit takes the visits out of the data, where the book would model both levels. The step that makes a site the unit from records is in a file that is not this estimate's. | differs |
| `hard_designs` | `R/recovery-richness.R:194` | Ten hard designs. Eight change the number of units or the spread of detection among species, which makes the estimate's work harder and breaks nothing it takes as given: with 15 units the mean is 15.7 of 30 species and the interval holds the truth in 0.5895 of fits; with every species detected alike the estimate meets the bar's numbers while 0.8845 of fits fail the coverage check. Two break the independence of units (`units_not_independent`). None has units of two kinds, a detection recorded as the wrong species, or a community that changes, where the pattern breaks closure and equal detection on purpose. Simulation is how a design is judged before it is used (Rethinking ch. 3, p. 61). Issue #189. | differs |
| `hard_case_measured` | `tests/testthat/test-recovery-richness.R:141` | A hard case asserts the direction and rough size it was measured to have, from the first run, as the pattern's do. One limit is made differently: with 15 sites visited ten times the mean must sit above the species expected at the sites, a number taken from the design's facts in closed form and not from a run, and below the community. | no bearing |
| `recovery_live` | `tests/testthat/test-recovery-richness.R:16` | 1,000 surveys a design, live, from one seed: many simulated data sets (BDA3 ch. 10, p. 270). Made differently from the pattern's: the seed is not the logged run's, so these are other surveys than its first thousand. A fit draws no random numbers. | aligned |
| `recovery_false_alarm` | `tests/testthat/test-recovery-richness.R:44` | On a standard design no fit may be under the coverage floor and fewer than 0.1 of fits may fail `seen_twice`, where the pattern has one limit of 0.05 for any check. The line that holds the first is a whole line of its file four times, so the check holds only the second. In the logged run 0.028 to 0.057 of fits fail it, and they are not false alarms: the fits it flags average 5.9, 1.7 and 1.3 species above the truth of 30 at the three sizes, where the rest average 0.9, 0.5 and 0.02 above. The check's operating characteristic, measured (BDA3 ch. 4, p. 91). | aligned |
| `unflagged_worse` | `tests/testthat/test-recovery-richness.R:112` | With 15 units half the fits fail a check, and the fits that pass both are further from the truth than all fits are: 17.9 species below it against 14.3, their interval holding it in 0.290. The pattern reads bias and coverage again among the fits with no failed check because selecting on a check selects on the estimate (Rethinking ch. 6, p. 161); here the selection runs against the reader, and a fit that passes both checks is no safer for it. Measured, and asserted in the live test. The fit's help says it of the design with many rare species at 60 units (#188). | aligned |
| `sim_truth` | `R/pk_sim_richness.R:114` | A simulated survey carries three truths: the species in the community, those of them present at one or more of the sites drawn, and the survey's own sample coverage, with each species' two probabilities. The defaults are 1 visit to each site and a presence of 1, every species at every site, which is the survey the estimate assumes. Dummy data from a known model (Rethinking ch. 3, p. 61). | aligned |
| `sim_limits` | `R/pk_sim_richness.R:106` | Presence is drawn for each species at each site and detection for each species on each visit, every species apart from every other and every unit alike. So no simulated survey holds species that keep company or avoid one another, or units of two kinds (`hard_designs`). A survey of more cells than a matrix holds is refused. What a simulator leaves out beyond what the designs use is not a question of the books'. | no bearing |
| `incidence_only` | `R/pk_fit_richness.R:185` | The fit takes a matrix of 0 and 1 and refuses any other value, so how often a unit detected a species is not used. Fewer than two units, or no detection at all, is refused too. Which of the field's two kinds of data an estimator reads, the units a species was detected in or the times it was detected, is the estimator's own and a convention of the field's. | no bearing |
| `missing_visit` | `R/pk_fit_richness.R:179` | A unit that could not assess a species is refused, with a message to leave out the unit or the species and say which, where the pattern leaves a visit not made out of the likelihood (BDA3 ch. 18, p. 450). Here one cell cannot be left out alone, since the estimate counts the units each species was detected in, and dropping a whole unit or species for it is the complete-case treatment the book calls at best inefficient (Rethinking ch. 15, p. 499). Which is dropped is left to the user. | differs |
| `visits_independent` | `R/pk_fit_richness.R:31` | What the estimate takes as given is stated in the fit's help and in the article: units drawn at random and on their own, one probability of detecting each species, and, in the help since #187, species told apart correctly in a community that does not change while the survey runs. The third is the one a single record breaks, since a detection recorded as a species not otherwise observed is a species detected in exactly one unit; the book has the case in a sighting of a species thought extinct (Rethinking ch. 1, p. 8), and in a rare group that a few misclassified records distort (BDA3 ch. 16, p. 420). The estimate takes every record as right, nothing in a fit tests it, and no design has a wrong one (#189). | differs |

## What should change

Nothing now. The one row this read named, on what the estimate takes as given, was changed by #196
(#187): the help of `pk_fit_richness()` states the third thing, that the species are told apart
correctly and the community does not change while the survey runs, beside the two it had. Nothing a
fit computes changed.

## Limits of this read

- It fits nothing new. The runs made for it are small; their output is in the read's findings,
  archived under `planning/archive/` with issue 80.
- That a thing was written before a run rests on the order of #14's commits. That a prototype and
  exploratory runs came before the range rule, what they showed, that none used the range run's
  seed, and that the spread is a published survey's, rest on #14's archived plan. What a paper says
  rests on its rows of `research/references.csv`, read for #14.
- For counting what was never seen, both whole texts were searched by word for a species or a thing
  unseen, never observed or undetected; a population's size, a capture and a recapture; a binomial
  of unknown size; how many there are of a thing; richness and diversity; a truncated count; a bound;
  and sample coverage. Neither book has the words sample coverage, or richness. What a search of
  words does not find it cannot rule out. The sentence of #18's found short here is kept where it
  was written down, in #14's body.
- The numbers of the run of a visit against a site are from its bundle, in no CSV: the check's entry
  names two with their producer, and the other two are in its pool only by chance. The check holds
  no number of fewer than three decimals; the review's list computes those it names.
- The verdict on a rule written before its results is this read's, reached without the owner's
  answer to the same question for the pattern's `bar_refuses` (#83, 2027-01-01: the same, on the
  same page).
- `pk_history_matrix()`, which makes a site the unit from records, is outside this read. The
  meaning of a page cited without a quote rests on this read.
- Statements about the code hold at this file's commit. The check fails when a line a row cites
  moves or changes, when either function's defaults or the rule change, or when a fit gains a check
  no row owns. It asks no row for a constant the estimate's files set at their top level, the rule
  apart: here each line of one that holds a value is cited by a row, but for one that is a whole
  line of its file five times, counted by a script kept with the review.

## The pages read

Every page cited above, as the check enumerates them.

- Rethinking: 2, 8, 56, 58, 61, 97, 107, 161, 213, 319, 499, 555
- BDA3: 33, 59, 80, 84, 89, 91, 92, 95, 96, 115, 145, 201, 202, 211, 233, 267, 270, 301, 349, 350, 420, 450
