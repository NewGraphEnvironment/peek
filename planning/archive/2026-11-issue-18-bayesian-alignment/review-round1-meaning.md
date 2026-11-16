# Review round 1, meaning: `research/bayesian_alignment.md` at `715cd8d`

Read 2026-11-16 (finished 16:40Z). Every cited line was read in its function; all 40 cited pages
(17 of Rethinking, 23 of BDA3) were read whole from the PDFs, each with its printed number in
the running head or foot; the two measured numbers were re-run; eight probes were run in a
detached worktree of `715cd8d`, since removed. Nothing in the checkout was changed but this file.
The probes' code is at the end, so each number below can be re-made.

The largest findings, in the order they matter:

1. **A stop-after-detection protocol does not break the fit.** The file says it does, in the
   prose and in the paragraphs for #11 and #12. By BDA3 p. 450's own definition a visit skipped
   because of what earlier visits *showed* is missing at random, and measured it is unbiased
   (psi 0.5008 against 0.5, coverage 0.958). What it breaks is the goodness-of-fit check, which
   rejected 60 of 60 such surveys with the model true. That choice has no row.
2. **The `estimates` row with covariates is not tied to how the design is coded.** It is
   `plogis()` of the mean linear predictor, the same under treatment contrasts, sum contrasts,
   no intercept and another reference level (0.3059 each time). The stated reason for
   `estimate_at_mean`'s `should change` is false. What is real in that row is narrower: with
   covariates the boundary check reads only that one value (a fit with 0.96 of sites fitted
   within 0.01 of 0 or 1 passed `boundary` on both rows).
3. **BDA3 treats peek's boundary case directly, on a page the review did not read** (ch. 16,
   p. 412, separation in logistic regression). It says the finite estimate "and its standard
   error are essentially meaningless, being a function of how long the iterative fitting
   procedure goes before giving up". That bears on `se_delta`, `boundary_limit` and
   `likelihood_no_prior` more closely than ch. 13, whose priors are for variance and
   correlation parameters of hierarchical models.
4. **Three verdicts should move:** `no_pooling` to `differs` (no decision is recorded where the
   row says), `estimand_parameter` to `aligned` (both books' recovery checks compare with the
   parameter), and `gof_alpha` at most `differs`.
5. **"In brief" claims more than the rows hold** under "Where it differs, by design", and its
   count of four changes to the fit counts a measurement as a change.

## Every row

`code`: does the row say what the cited line does in its function, with the CSVs' numbers used
for what they measure. `books`: does each cited page say what the row uses it for, in context.
`n/a`: the row cites no page.

| id | code | books | verdict | why, when not ok |
|---|---|---|---|---|
| `interval_wald_logit` | ok | ok | ok | |
| `se_delta` | ok | overstated | ok, reframed | pp. 90-91 are about a true value at the edge, in the limit, and about tails; the page that fits is p. 412 (not read), and by it the interval beside the `se` is an artefact too. See the should-change section |
| `interval_coefficient` | ok | ok | ok | |
| `interval_level` | ok | ok | ok | |
| `interval_missing` | ok | ok | ok | |
| `estimate_at_mean` | wrong | overstated | should be `differs`, with the boundary check's blindness split out as the `should change` | not "tied to the coding": invariant to it, measured. p. 202 calls predictive estimands "of special interest"; it does not warn against this one, and the mean of the fitted values is no more a predictive estimand than this is |
| `likelihood_no_prior` | ok | overstated | ok | p. 328 is about a Normal(0,10) prior on a logit intercept. A maximum likelihood estimate is the mode under a prior flat on either scale; p. 56's own boundary example is flat on the probability scale. The page does not make "no prior" non-flat |
| `boundary_limit` | ok | overstated | should be `aligned` for the limit; the measurement belongs with `likelihood_no_prior` | Rethinking pp. 55-56 say a percentile interval misleads because it leaves the mode out, which is the opposite of "a mode at the edge is a poor summary". BDA3 pp. 313-317 are an analogy (hierarchical variance and correlation parameters); p. 412 is the direct page |
| `two_starts` | ok | ok | ok | p. 311's sentence is said of finding every mode, beside "we have no special interest in finding the absolute maximum"; pp. 312-313 carry the row, so cite it there |
| `start_from_data` | ok | ok | ok | |
| `optimiser_code` | ok | n/a | ok | |
| `hessian_limit` | wrong in part | ok | ok | "the flag differs by platform" is the wrong flag. `R/recovery.R:114-118` says the sign of the eigenvalue "decides whether a standard error is finite". Measured on 75 boundary fits of `closure`: `hessian` failed all 75 whatever the sign; `standard_errors` failed the 55 with a negative eigenvalue and passed the 20 with a positive one |
| `se_finite` | ok | ok | ok | the platform note belongs here, and with it whether a boundary fit has an interval and counts as covering |
| `sample_checks` | ok | overstated | ok | two of the three are a flat likelihood in p. 89's sense. Every visit a detection is not: the likelihood has one maximum, at psi = 1 and p = 1 (the fit returns 1 and 1). That is p. 90's edge of the parameter space |
| `gof_statistic` | ok | ok | ok | |
| `gof_simulate_plugin` | ok | ok | ok | |
| `gof_refit` | ok | ok | ok | |
| `gof_p_value` | ok | overstated, slightly | ok | "the book's estimate" is the plain proportion; counting the data in is not on p. 146. By p. 151 peek's number is a u-value (near uniform when the model holds: 0.040 rejected), which the book says "is fundamentally not Bayesian" |
| `gof_alpha` | ok | overstated | at most `differs` | "not to accept or reject" is said of posterior predictive p-values, which p. 151 says are not uniform; the same page offers "between 0.05 and 0.95, say" as a reasonable range. peek's cut is also one-tailed, where the book reads both tails. See the should-change section |
| `gof_chat` | ok | n/a | ok | |
| `diag_pass_fail` | ok | overstated | ok, weakly held | p. 56 is about the mass of an interval, and readers testing whether it holds a value. It says nothing of a diagnostic's limit, which is a test made openly |
| `diag_with_every_fit` | ok | ok | ok | |
| `bar` | ok | ok | ok | |
| `bar_mean_error` | ok | ok | ok | p. 92 defines efficiency by mean squared error; "would add" is the file's inference |
| `bar_coverage` | ok | overstated | ok | p. 92's "at least" is no ceiling, so the cited page sides with peek there. Against that page the difference is the floor's height: 0.90 for an interval that claims 0.95. The ceiling is p. 270's "correct interval coverage", which the row does not cite |
| `bar_mc_error` | ok | ok | ok | |
| `bar_errors_left_out` | ok | n/a | ok today | not `no bearing` for a model whose fit can raise: leaving errored fits out is the selection `bar_among_the_rest` names, and only the test's `expect_identical(r$errors, 0L)` guards it; the logged run's refusal does not read `errors` |
| `bar_among_the_rest` | ok | overstated | ok | p. 161's sentence is about two criteria used together to select. Here one check truncates on the estimate itself. Same family, not the same claim |
| `bar_refuses` | ok | ok | ok | p. 150 raises that worry in order to say it does not make the adjustment |
| `recovery_gof_off` | ok | n/a | ok | |
| `recovery_live` | ok | ok | ok | a fit draws no random numbers, checked, so the live surveys are the logged run's first thousand |
| `recovery_logged` | ok | overstated | ok | nothing records that 2,000 was set by an accuracy: the gate says "A 2,000-replicate run is logged as evidence", and the plan review said it "holds nothing". The size that was set by accuracy is the live 1,000 (from 300, `research/recovery.md`) |
| `recovery_false_alarm` | ok | ok | ok | "a check" is eight of the nine: goodness of fit is off, and run it rejects 0.040 of surveys where the model holds |
| `standard_rule` | ok | ok | ok | the tests hold the rule to the mean over a survey's sites (`test-recovery-occupancy.R:42`), so `covariates` is standard while held to the bar at occupancy 0.269 and 0.731, outside 0.3 to 0.7 |
| `hard_case_measured` | ok | overstated | ok, or `no bearing` | p. 61 says nothing about a limit set from a first run |
| `estimand_parameter` | ok, one exception | ok | should be `aligned` | Rethinking p. 61 ("recover the values of the parameters") and BDA3 p. 270 ("Compare the posterior inferences to the 'true' θ") both test against the parameter, and `bar` is `aligned` on those pages. p. 202 is about an analysis, not a recovery test. Exception: `closure`'s second target is the realised share of sites ever used (`R/recovery-occupancy.R:126`) |
| `sim_truth` | ok | ok | ok | |
| `aic` | ok | overstated | ok on BDA3 | Rethinking p. 219 also says newer criteria "dominate AIC in every context", which the row passes over. See the prose |
| `covariate_place` | ok | ok | ok | |
| `design_from_kept_data` | wrong in part | n/a | ok | "It changes coefficients, not the model" holds for `scale()` and `poly()`. For a split at the median or a spline's knots the function's own documentation says "the model is the one the kept data define" |
| `offset_refused` | ok | overstated, slightly | ok | p. 357 is a Poisson rate on a log link, where an offset has an exact meaning; on a logit it does not. The record in #3 is review round 6's fix for an offset that was silently dropped, not a choice about effort |
| `missing_visit` | wrong in part | ok | ok | the row's own sentence is right. What is tested is narrower than it says: visits missing completely at random (`runif() < missing`) and by design (`drops`). The prose then draws a wrong consequence |
| `missing_covariate` | ok | ok | arguably `differs` | p. 499's answer is to impute within the model, "dropping nothing". A refusal avoids the two unsafe treatments and leaves the user only those two |
| `state_summed_out` | ok | ok | ok | |
| `no_site_state` | ok | ok | ok | |
| `no_false_positive` | ok | n/a | ok | |
| `closure_case` | ok | ok | ok | |
| `heterogeneity_case` | ok | ok | ok | |
| `falling_p_case` | ok | ok | ok | |
| `no_pooling` | ok | ok | should be `differs` | #3's gate decision 3 is "Covariates on occupancy and multi-scale only". It says nothing of random effects or pooling. The refusal of `(1 \| g)` is review round 6's fix for a term read as a logical or. No file named in the brief records a decision not to pool |

Counts hold: 50 rows; 27 aligned, 5 differs by design, 5 differs, 6 should change, 5 outside the
books, 2 no bearing. Every chapter named beside a page is the page's chapter.

## The prose

### Errors

- **"a protocol that stops visiting once the species is found breaks it"** (Which covariate
  belongs where). Wrong by the page it rests on. BDA3 p. 450: missing at random means the
  mechanism "does not depend on the missing values" and "is permitted to depend on other
  observed values". Stopping after a detection depends on an observed value. BDA3 p. 217 says
  the same of sequential designs: ignorable "conditional on ... the outcomes of any previous
  units that are used in the design". Measured, 1,000 surveys of 200 sites and 6 visits at psi
  0.5 and p 0.4, visits after the first detection set to `NA`: mean psi 0.5008 (Monte Carlo
  error 0.0012), mean p 0.398, coverage 0.958. What does break is the goodness-of-fit check:
  with the model true it rejected 60 of 60 such surveys at 39 simulated surveys each, because
  `gof_simulate.pk_occupancy()` gives each simulated survey the data's missing visits and not
  the rule that made them. "only that condition is tested here (visits missing at random)" is
  also loose: what is simulated is missing completely at random, and by design.
- **"tied to how the design matrix happens to be coded, which is the dependence the passage
  warns of"** (What does the headline estimate describe). The value at the mean of the design's
  columns is unchanged by an invertible recoding of those columns, so it does not depend on the
  coding. Measured on the review's own survey: 0.3059 with treatment contrasts, 0.3059 with
  `~ 0 + pass`, 0.3059 with sum contrasts, 0.3058 with another reference level. It is
  `plogis(mean(qlogis(c(0.529, 0.253, 0.184))))`, the mean of the fitted logits carried back.
  And p. 202 does not warn: it says predictive estimands are "of special interest" because they
  suit "sensitivity analysis across different models with different parameterizations".
  "BDA3 prefers the second where it can be had" is stronger than the page.
- **"For a numeric covariate that is the value at its mean"** (same part). Only for a covariate
  that enters as itself. For `log(days)` it is the value at the mean of `log(days)`, and for
  `poly(x, 2)` a point no value of `x` has.
- **"at occupancy of 1 the flag turns on a value so near zero that it differs between
  platforms"** (Is the optimiser believed). The flag that turns on it is `standard_errors`, not
  `hessian`; see the row.
- **"no random effects were set at #3's gate, owner, 2026-11-15"** (Does anything borrow
  strength). Not in the gate's decisions; see the row.
- **"Holding recovery to the parameter differs"** (What does the headline estimate describe).
  It is what both books' recovery checks do; see the row.

### Quotes and pages used for a point the passage does not make

- **Rethinking p. 328**, "A flat Normal(0,10) prior on the intercept produces a very non-flat
  prior distribution on the outcome scale", under "A flat prior is not a neutral one on this
  scale either". It is a figure caption, and the body says the same ("A flat prior in the logit
  space is not a flat prior in the outcome probability space"), so the caption is the author's
  claim. The misuse is the application: the sentence is about a proper prior in a Bayesian
  logistic regression, whose whole distribution matters. peek has no prior, and its estimate is
  the mode under a flat prior on the probability scale just as much as on the logit scale.
- **BDA3 p. 315**, "All these priors are intended for use in constructing penalized likelihood
  (posterior mode) estimates", under "its remedy is made for exactly this use". Also a caption
  (Figure 13.3), and "these priors" are zero-avoiding priors for "the group-level standard
  deviation parameter in the 8 schools example". True that they are for modal estimates; not
  true that the page takes up "the case peek is in". p. 317's `Beta(2, 2)` on a correlation is
  the nearest thing on these pages to a penalty on a probability, and it is an analogy. The
  direct page is p. 412.
- **Rethinking pp. 55-56** in `boundary_limit`; see the row.
- **Rethinking p. 161**, "Strong selection induces a negative correlation among the criteria
  used in selection". The sentence is about two criteria. The file's use is one check
  truncating on the estimate. The page's wider point (selection distorts) carries it; the
  quoted sentence does not.
- **Rethinking p. 56**, "conventional 95% intervals encourage many readers to conduct
  unconscious hypothesis tests", carried to diagnostics in `diag_pass_fail`.
- **BDA3 p. 90**, "the normal distribution will not necessarily be appropriate, even in the
  limit". The sentence is about a *true value* on the boundary as data grow. In peek's case the
  true value is inside (0.5) and the estimate is at the edge in a small sample. The page's next
  sentence, on "parameter values near the edge of parameter space", is the one that fits.
- **BDA3 p. 311**; see `two_starts`.
- **Rethinking p. 43**, "where the curve reaches past a proportion of one". The page says the
  curve "assigns positive probability to p = 1", impossible there because a land sample was
  seen. At one, not past it.
- **BDA3 p. 96 for #13**; see below.

### Overstatements

- **"the conditions the same page gives for trusting it ... are the ones a maximum likelihood
  fit meets"** (AIC). Only the first is met by construction. A posterior near normal and many
  more observations than parameters depend on the survey, and the file's own next sentence says
  the second fails at a boundary. The quote also stops one sentence short: the page goes on
  "Newer and more general approximations exist that dominate AIC in every context."
- **"so a hard design can show coverage of 0.9945 beside a bias of +0.057"** (the bar), given as
  what follows from "an interval from nearly 0 to 1 counts as covering". That is not how
  `falling_p` gets there: re-run on 600 surveys its median interval width was 0.279 and 0.01 of
  its intervals were wider than 0.9. The design the mechanism does describe is `low_p`: 0.53 of
  intervals wider than 0.9, every fit above 0.99 covering, and coverage 0.9165 over all fits
  against 0.883 among the rest, so the artefact intervals are what lift it over 0.90.
- **"0.049 of fits on one standard design stopped at a false answer with the optimiser reporting
  success"**. 0.049 is the share kept from the data's start. Re-run on 2,000 `long_weak`
  surveys from another seed: 79 kept from the data's start, the default at psi above 0.99 in
  all 79 and reporting code 0 in 74.
- **"so no check finds it"** (closure). True of the eight checks that ran. Goodness of fit was
  off in that run, and run apart it rejects 0.130 of those surveys.
- **"it follows from the fitted values by one line of arithmetic"** (`no_site_state`). The value
  does, and matches `unmarked::ranef()` to the last digit. Its uncertainty does not, and at a
  boundary fit it is 1 at every site. With one occupancy for all sites its mean over sites is
  the estimate of psi again, so "the share of the surveyed sites occupied" is a new number only
  with covariates, or with an interval of its own.

### "In brief"

- **"Where it differs, by design"** lists five things; the rows mark three of them that way
  (no prior, simulating from one set of fitted values, the floor). "One statistic" is `differs`
  and the cut is `should change` or `differs`. No pooling is `differs by design` on a record
  that is not there.
- **"Each follows from choosing maximum likelihood with frequentist recovery tests."** No prior
  and the plug-in simulation follow. One statistic does not (a maximum likelihood fit can be
  checked on several). No pooling does not (`unmarked::occu()` fits `(1 | g)` by maximum
  likelihood; peek refuses it because its design matrix cannot hold it). A floor at 0.90 with
  no ceiling does not: the classical definition on p. 92 would put the floor at 0.95.
- **"four of them change what a fit carries or reports"**, and "Four change what a `pk_fit`
  carries or reports" under What should change. Three do: the `estimates` table, the site
  state, the word on the goodness-of-fit row. The fourth is a measurement ("Should change, as
  that measurement, with the owner deciding what follows from it"), and changes nothing until
  the owner decides. Fifty, five issues and six rows are right.
- **"The books name a remedy ..., a penalty that keeps a mode off it."** One book does, for
  hierarchical variance parameters on the pages cited, and for logistic coefficients on a page
  not cited.

### "The starting list" and "Limits of this review"

No errors found. Both measured numbers reproduce exactly: `se` 0.0008772067 beside an interval
of 1.95e-28 to 1; 0.3059013 against 0.5287708, 0.2528902, 0.1839204 and a mean of 0.3218605.

### "What this means for each model", against the issues

- **#11.** "Replicates not run are ignorable only if they were not skipped because of what
  earlier ones showed" repeats the error above: that is missing at random, and ignorable for the
  likelihood. What #11 inherits is the other half: its goodness-of-fit simulation must reproduce
  a stopping rule if a protocol has one. The paragraph also leaves out the row that reaches #11
  hardest. #11 is the only other model with covariates (decision 3), on three parameters, so
  `estimate_at_mean` and the boundary check that reads it apply in full, and its hard case
  "theta near 1" is a boundary. "It has peek's own likelihood" is the issue's recommendation;
  wrapping `goccu()` is still a question at its gate.
- **#12.** "Abundance is an unseen count, so the fit is a mixture over it" is not what the issue
  plans. It plans "our own multinomial likelihood for constant p; one site is one row", in which
  abundance is a parameter. The mixture over abundance is `unmarked::multinomPois()`, the
  oracle. "A pass count that depends on the catches is missingness that is not ignorable" is the
  same error: it depends on observed catches. And the issue plans no varying pass count. The
  consequence the verdicts do support, and the paragraph does not draw: leaving a site whose
  catches do not decline "out of a mean" is selection on the estimate (`bar_among_the_rest`).
- **#13.** "its interval is a bootstrap, which is outside both books (`gof_refit`)" is wrong for
  this model. BDA3 p. 96 is silent on the *parametric* bootstrap of a fitted model. #13 is an
  estimator with no probability model, with a resampling interval, judged by its frequency
  properties, which is what p. 96 is about: "there is generally no clear method for
  constructing ... an estimator to jackknife/bootstrap", and "we find it more satisfactory to
  construct a joint probability distribution and check it against the data ... than to
  construct an estimator and evaluate its frequency properties". `findings.md` set that
  sentence aside for occupancy because "peek has one"; #13 does not, so for #13 it is a
  `differs`. "treat it as occupancy treats a boundary" also runs the wrong way. In occupancy
  the estimate sits at the edge and the truth is inside. In overlap the truth is at the edge
  (1) and the estimate never is, so a flag on the estimate's distance from 1 would not fire and
  a penalty that keeps a mode off the edge has nothing to move. The page for it is BDA3 p. 90,
  which is about exactly a true value on the boundary.
- **#14.** "That stays a difference by design" rests on `no_pooling`'s record, which is not
  there. "species are the textbook case for sharing strength" is not on either cited page
  (ponds on p. 408, schools on p. 115). "Species never seen are an unseen state
  (`state_summed_out`)" and "a lower bound is this model's boundary (`boundary_limit`)" are
  loose: the estimators the issue wraps have no likelihood to sum a state out of, and an
  estimator whose expectation is below the truth is not an estimate at the edge of a scale.
  What a lower bound does meet is the bar's two-sided coverage, which it cannot hold by
  construction (`bar_coverage`). Like #13 it has no likelihood, so `aic` and the
  goodness-of-fit bootstrap have nothing to hold, and its interval is a bootstrap; the
  paragraph says neither.

## The should-change rows

**`no_site_state`: real, and the best supported of the six.** Rethinking p. 517 says outright
that the state can be computed afterwards "So no information is given up", and BDA3 p. 202 is
about exactly this estimand. It is the package's own subject ("what was there"). The point value
is one line and equals `unmarked::ranef()`'s. The simulator already carries the state
(`attr(y, "truth")$z`), so a recovery target for it costs little. The issue should say three
things the row does not: its interval is not one line; at a boundary fit it is 1 everywhere;
and with constant occupancy its mean is psi again.

**`recovery_gof_off`: real, small, unambiguous.** `R/recovery.R:69` counts `NA` as not failed,
so `recovery_flags.csv` has `gof` at 0 for all eleven designs, against the pattern's own rule
that a check not run is a row that says so. It needs no book. One consequence the row leaves
out: `recovery_false_alarm`'s 0.05 and `research/recovery.md`'s "at most 0.001 of the fits on a
standard design have a failed check" are about eight checks. The ninth rejects about 0.04 of
sound surveys by construction, so a user's fits at the default `nsim` carry a failed check
about one time in twenty-five.

**`se_delta`: real, minor, and half the story.** The two columns do disagree, and the `se` is
the one a reader would trust wrongly. But the row treats the interval as the sound column. By
BDA3 p. 412 neither is a measurement: logit psi of 10.68 with a standard error of 38.0 is where
the optimiser stopped. On 75 boundary fits of `closure`, 55 had no interval at all and 20 had
one, by the sign of an eigenvalue near 1e-7. Those artefact intervals count as covering in
recovery. So the question for the owner is what a row shows when its own boundary check fails
(both columns, and a likelihood-based bound as an option), not how to repair `se`. Worth
asking inside the `estimates` issue; not worth an issue alone.

**`estimate_at_mean`: wrong as argued; one real defect inside it.** The reason given (tied to
coding) is false. What is left of the headline row is a convention: the mean fitted logit
carried back, documented ("each at the mean of its covariates"), and what the wrapped package
reports. Against the mean of the fitted values it differed by 0.016 here. That is a `differs`,
and a fair question, with a third option the file does not list: keep it and say what it is.
The real defect is that `pk_diag_boundary()` reads only this row. With `psi ~ elev` and occupancy
that switches at zero, 0.96 of sites were fitted within 0.01 of 0 or 1, the slope was 69.8, and
`boundary` passed for psi (0.377) and p. In that fit `optimiser` failed; nothing guarantees it.
#11 copies this on three parameters. Two more facts for the issue: the headline rows of a fit
with covariates are held to no recovery target (the `covariates` design tests `predict()` at
chosen values, never the `estimates` rows), and `se` there can be 0.50 on a probability.

**`boundary_limit`: a fair measurement, filed under the wrong row and on the weaker page.** The
row's own words make the limit `aligned` ("The right flag"). What would change is
`likelihood_no_prior`, which the owner settled as by design on the same day, so this is a
question that reopens it by measurement and should say so. The book supports it better than
the file shows: BDA3 pp. 412 and on give a weakly informative prior for logistic coefficients
for exactly an estimate at infinity, with a point-estimate form, where pp. 313-317 are an
analogy. The cost is not in the row: a penalty moves every fit, so "an ordinary fit is
`occu()`'s own to the last digit" and the oracle tests go, and every standard design must meet
the bar again. The measurement itself is cheap: the installed unmarked (1.5.2) exports
`occuPEN()`, a penalised occupancy fit, which the recovery harness could run on the hard
designs with no new code in `R/`. That method is the occupancy literature's, so its reading is
#8's. File it as a measurement with that scope, not as a change.

**`gof_alpha`: defensible as it stands; the weakest of the six.** Three reasons. The book's
sentence is about posterior predictive p-values, which p. 151 says are not uniform; peek's is a
calibrated classical test (0.040 rejected at 0.05), and the same page offers "between 0.05 and
0.95, say". The function already says "passing is not proof that the model's assumptions
hold". And the complaint is not special to this row: `pass` on `boundary` or
`sites_with_detection` does not mean the estimate is sound either (`small`: biased +0.039 and
"no check says so"). If the word misleads, it misleads in the column, for nine rows and five
models, and that is one question about the diagnostics table's vocabulary (`pass` against
"not flagged"), which fits in the `estimates` issue. p. 151 does support "a pass is weak
evidence" on its own terms ("the data do not allow rejection of the model that all the θj's are
equal, but that assumption is clearly unrealistic"). A point the row misses: the cut is
one-tailed, so a p-value of 0.99 passes, where p. 150 reads "near 0 or 1".

**Rows not marked `should change` that carry something to change or to say:**

- `missing_visit`, with the missing row below: nothing in `?pk_fit_occupancy` or
  `?pk_diag_gof` says the goodness-of-fit check assumes the visits not made were fixed in
  advance. It rejected 60 of 60 sound surveys under a stop-after-detection protocol, which is a
  protocol #12's subject (removal) makes likely to arrive. This is the one I would add.
- `boundary_limit` with covariates, as above, if it is not made the core of the `estimates`
  issue.
- `bar_errors_left_out`: one line in the pattern before #11 and #12, whose own optimisers can
  raise: the logged run's refusal should read `errors` as the test does.

## Missing

Choices in the code with no row:

1. **Simulated surveys carry the data's missing visits** (`R/pk_fit_occupancy.R:416`). The
   reference distribution is conditional on which visits were made. BDA3 p. 202, a page already
   cited, draws this line: predicting "future observed data ... depends also on the data
   collection mechanism". Measured consequence above. Verdict as it stands: `differs`, or
   `should change` as documentation.
2. **Visits are independent given the site's state.** The function's documentation names three
   assumptions; closure and no false detection have rows, this one has none.
   `research/recovery.md` says it is untested. `outside the books`, like its two siblings.
3. **The boundary check reads `fit$estimates` only** (`R/pk_diag_boundary.R:35`), so with
   covariates it sees one value per parameter. The file says so in passing, in three places; it
   is a choice of its own with a measured failure.
4. **The cut on goodness of fit is one-tailed** (`R/pk_diag_gof.R:62`, `:67`): only a large
   statistic fails. BDA3 p. 150 reads both tails.
5. **A simulated survey that cannot be refitted is left out of the p-value**
   (`R/pk_diag_gof.R:55-62`), with the count in the note. Selection of the same kind as
   `bar_errors_left_out`.
6. **A site with no visit is left out of the fit** (`R/pk_fit_occupancy.R:186-194`), so the
   fit says nothing about it and the mean of the design's columns is over visited sites. It is
   the unit BDA3 p. 202's finite-population statement would be about.
7. **A slope is held to the bar through the probabilities it predicts at chosen values**
   (`R/recovery-occupancy.R:96-109`; gate decision 4), never as a coefficient, and the
   `estimates` rows of a fit with covariates are held to nothing.
8. **The bar reads the bias and not its Monte Carlo error** (`R/recovery.R:27`). `bar_mc_error`
   says the error is reported; that the bar ignores it is the choice, and
   `research/recovery.md` discusses it.

A page that should be in "The pages read": **BDA3 ch. 16, pp. 412 and on** (16.3, weakly
informative priors for logistic regression; the problem of separation). It was found by
searching the PDF's text for "separation" and its head reads "412 ... 16. GENERALIZED LINEAR
MODELS".

## How the numbers here were made

In a worktree of `715cd8d`, after `pkgload::load_all()`, R 4.5.2 with unmarked 1.5.2.

```r
# coding: the p row of fit$estimates under four codings of `pass` (the review's own survey)
pass <- matrix(as.character(rep(1:3, each = 50)), 50, 3)
set.seed(1); yy <- pk_sim_occupancy(50, 3, 0.7, c(0.6, 0.4, 0.2))
pk_fit_occupancy(yy, p = ~pass, visit = list(pass = pass), nsim = 0)$estimates       # 0.3059013
pk_fit_occupancy(yy, p = ~ 0 + pass, visit = list(pass = pass), nsim = 0)$estimates  # 0.3059358
# and with options(contrasts = c("contr.sum", "contr.poly")): 0.3059001

# stop after the first detection: the fit (seed 42, 1,000 surveys) and the check (seed 7, 60)
stop_after <- function(y) {
  for (r in seq_len(nrow(y))) {
    f <- which(y[r, ] == 1)[1]
    if (!is.na(f) && f < ncol(y)) y[r, (f + 1):ncol(y)] <- NA
  }
  y
}
pk_fit_occupancy(stop_after(pk_sim_occupancy(200, 6, 0.5, 0.4)), nsim = 0)$estimates
pk_fit_occupancy(stop_after(pk_sim_occupancy(100, 5, 0.5, 0.4)), nsim = 39)$diagnostics

# boundary with a covariate (seed 3)
set.seed(3); elev <- rnorm(80)
y <- pk_sim_occupancy(80, 4, psi = as.numeric(elev > 0), p = 0.9)
f <- pk_fit_occupancy(y, psi = ~elev, site = data.frame(elev = elev), nsim = 0)
f$diagnostics[1:5, ]; mean(pmin(f$fitted$psi, 1 - f$fitted$psi) < 0.01)              # 0.9625

# which flag turns on the eigenvalue's sign: 600 surveys of `closure`, seed 20261115,
# tabulating sign(diagnostics$value[2]) against pass[2] and pass[3] among boundary fits

# interval widths: 600 surveys each of `falling_p` and `low_p`, seed 20261115

# the default start: 2,000 surveys of `long_weak`, seed 20261115; where convergence$start is
# "data", unmarked::occu(~1 ~1, ...) from its default: @opt$convergence and psi

# the site state against unmarked: psi * q / (1 - psi + psi * q) at sites with no detection,
# q <- apply(1 - fit$fitted$p, 1, prod, na.rm = TRUE), against bup(ranef(u), stat = "mean")
```
