# Review round 2, meaning: `research/bayesian_alignment.md` at `9c7c472`

Read 2026-11-16 (finished 17:05Z). Round 1's file and the author's account of it were read whole,
and the diff `715cd8d..9c7c472` row by row: 35 rows of "## The choices" changed and 3 are new.
Every cited line was read in its function. All 39 listed pages were read again from the PDFs,
with BDA3 pp. 203, 413-416 and 449 beside them. The probes in `findings.md` were re-run, and four
new ones, in a detached worktree of `9c7c472` that has been removed (R 4.5.2, unmarked 1.5.2).
Nothing in the checkout was changed but this file. Probe code is at the end.

The rewrite holds. Round 1's two errors of substance are gone and no twin of either is left.
What follows is smaller than round 1's list. In the order it matters:

1. **`boundary_reads_headline` reproduces, and leaves out half of what the fit showed.** The fit
   that passed `boundary` failed `optimiser` (code 1). On 200 surveys of the same construction
   `boundary` passed in 82, and every check passed in 3. The row and "In brief" read as a fit
   that comes back unwarned; mostly it does not.
2. **Two sentences taken from round 1 are stronger than their sources.** "#14: a lower bound
   cannot meet a two-sided coverage bar by construction" is not so, and the issue plans to
   measure it. "#13: that is the case in which ..." carries BDA3 p. 90, which is about a
   posterior under a model, to an estimator with none.
3. **The measurement in "What to measure" would flatter the penalty as scoped.** For the three
   designs named (all intercept-only) `occuPEN()` runs only its "Bayes" penalty, which pulls
   every logit toward 0, a probability of 0.5. Two of the three have a true occupancy of 0.5.
   And BDA3 p. 416 sets the constant term apart from the coefficients p. 412's remedy is for.
4. **`bar_errors_left_out` is `no bearing` while a change to it is listed under "What should
   change".** The verdict and the list disagree.
5. Smaller overstatements: "nobody decided", "sets itself against", "the case of BDA3's
   separation page", "at a boundary the fit prints", and the last bullet of "Limits".

No verdict among the 53 is wrong on a reading of its page. One should move (item 4).

## Round 1's findings

`fixed` means the text now says what round 1 asked, and I checked the new text against the code
and the page myself.

### "Every row" lines that were not ok

| round 1 on | now |
|---|---|
| `se_delta` (pp. 90-91 the wrong page; the interval an artefact too) | fixed. p. 412 carries it, and logit 10.68 with standard error 38.0 reproduces |
| `estimate_at_mean` (not tied to the coding; p. 202 overstated; verdict) | fixed in the row. One twin left in the prose: "the passage would favour the mean of the fitted values" is still the file's inference, not p. 202's (see New claims) |
| `likelihood_no_prior` (Rethinking p. 328) | fixed. The page is gone from the file and from the list |
| `boundary_limit` (Rethinking pp. 55-56; ch. 13 an analogy; verdict) | fixed, verdict `aligned`. Slightly overstated the other way: see the row below |
| `two_starts` (p. 311 said of finding every mode) | fixed. "to be sure of the mode found" is close to the page's "the only important mode" |
| `hessian_limit` (the wrong flag) | fixed. The platform note moved to `se_finite` and matches `R/recovery.R:116-118` |
| `se_finite` (the note belongs here) | fixed |
| `sample_checks` (every visit a detection is an edge, not a flat likelihood) | fixed as round 1 asked. Round 1's page for it is loose: see the row below |
| `gof_p_value` (counting the data in is not on p. 146) | fixed |
| `gof_alpha` (at most `differs`; one tail) | fixed |
| `diag_pass_fail` (Rethinking p. 56 carried to diagnostics) | fixed by a new page, BDA3 p. 150, which has the same weakness in smaller measure: see the row below |
| `bar_coverage` (p. 92's "at least" is no ceiling; p. 270 uncited) | fixed |
| `bar_errors_left_out` (selection for a model that can raise; the refusal does not read `errors`) | fixed in the row's words. The verdict now disagrees with "What should change": see the should-change section |
| `bar_among_the_rest` (p. 161's sentence is about two criteria) | fixed. The quote is gone and the page's wider point is cited |
| `bar_refuses` (p. 150 raises the worry to decline the adjustment) | fixed |
| `recovery_live` (a fit draws no random numbers) | fixed, and true: see New claims |
| `recovery_logged` (2,000 not set by an accuracy) | fixed |
| `recovery_false_alarm` (eight of nine checks) | fixed |
| `standard_rule` (the rule held to the mean over sites) | fixed. 0.269 and 0.731 are the CSV's 0.26894 and 0.73106 |
| `hard_case_measured` (p. 61 says nothing of it) | fixed, `no bearing` |
| `estimand_parameter` (should be `aligned`) | fixed. The finding was right: Rethinking p. 61 and BDA3 p. 270 both compare with the parameter |
| `aic` (Rethinking p. 219's next sentence passed over) | fixed |
| `design_from_kept_data` (a split or a spline changes the model) | fixed. Matches the roxygen at `R/pk_fit_occupancy.R:33-35` |
| `offset_refused` (a log-link rate; no decision on effort) | fixed, and moved to `differs`, which round 1 did not ask and the record supports (`review-round6.md`, finding 1) |
| `missing_visit` (what is tested is narrower) | fixed |
| `missing_covariate` (arguably `differs`) | fixed |
| `no_pooling` (no decision at the gate) | fixed. The finding was right: gate decision 3 is about covariates, and the refusal is round 6's finding 2 |

### "The prose"

| round 1 on | now |
|---|---|
| a stop-after-detection protocol "breaks it" | fixed, in the prose, the row, #11 and #12. No twin left (`grep -i 'at random\|breaks'`). The finding was right: BDA3 p. 450, and the fit reproduces |
| "tied to how the design matrix happens to be coded" | fixed. The new sentence, "It does not depend on how the design is coded", is true: the row is `plogis()` of the mean fitted logit |
| "For a numeric covariate that is the value at its mean" | fixed: removed |
| the flag that turns on the eigenvalue's sign | fixed |
| "no random effects were set at #3's gate" | fixed |
| "Holding recovery to the parameter differs" | fixed |
| Rethinking p. 328 | fixed: removed |
| BDA3 p. 315's caption | fixed: removed, and the passage is called an analogy |
| Rethinking pp. 55-56 | fixed: removed |
| Rethinking p. 161's sentence | fixed |
| Rethinking p. 56 in `diag_pass_fail` | fixed (see above) |
| BDA3 p. 90's sentence | fixed where it stood. Moved to #13, where it is now slightly overstated the other way (New claims) |
| BDA3 p. 311 | fixed |
| Rethinking p. 43, "past a proportion of one" | fixed |
| AIC's three conditions | fixed |
| "coverage of 0.9945 beside a bias of +0.057" | fixed. The low-detection design is used: 0.9165 and 0.883 are the CSV's, and they imply every flagged fit covers ((0.9165 - 0.7165 x 0.8835) / 0.2835 = 1.00) |
| "0.049 of fits ... stopped at a false answer" | fixed. Now "kept from the second start, because the default start had stopped at a worse answer", which is what `recovery_starts.csv` holds |
| "so no check finds it" | fixed ("none of the eight checks that ran") |
| "one line of arithmetic" | fixed, with the three caveats. The third is exact: at an interior fit with one occupancy the mean of the site probabilities is the estimate (the score equation) |

### "In brief"

| round 1 on | now |
|---|---|
| five things called by design, three so marked | fixed: three, and they are the three `differs by design` rows |
| "Each follows from choosing maximum likelihood" | fixed: removed. Overstated the other way by "nobody decided" (New claims) |
| "four of them change what a fit carries" | fixed: three. The line between the three and the other two is arguable (New claims) |
| "The books name a remedy" | fixed: "BDA3 gives a remedy" |

### "What this means for each model"

| round 1 on | now |
|---|---|
| #11 | fixed. Every sentence has its row, and the issue plans what the paragraph says |
| #12 (a mixture; missingness not ignorable; selection not drawn) | fixed. One phrase overstated: "the case of BDA3's separation page" (New claims) |
| #13 (the bootstrap; the boundary runs the wrong way) | fixed, and now overstated in two phrases (New claims) |
| #14 (the record; "the textbook case"; `state_summed_out`; `boundary_limit`) | fixed, but "cannot meet a two-sided coverage bar by construction" is round 1's own sentence and it is wrong as worded (New claims) |

### The should-change judgements

| round 1 on | now |
|---|---|
| `no_site_state`: three things the issue should say | fixed: all three are in the prose, two in the row |
| `recovery_gof_off`: the consequence for the shares | fixed in the row. The issue's line does not carry it (should-change section) |
| `se_delta`: neither column a measurement; inside the `estimates` issue | fixed |
| `estimate_at_mean`: wrong as argued, one defect inside it | fixed: `differs`, and `boundary_reads_headline` split out. Round 1's "in that fit `optimiser` failed" was dropped: not fully fixed |
| `boundary_limit`: file it as a measurement | fixed |
| `gof_alpha`: defensible as it stands | fixed: `differs`, and the word pass is a question in the first issue |
| the goodness-of-fit check and visits not made | fixed: a row and an issue |
| `bar_errors_left_out`: one line before #11 and #12 | fixed in the issue list; the verdict was not moved |

### "Missing"

| round 1's missing choice | now |
|---|---|
| 1. simulated surveys carry the data's missing visits | fixed: `gof_keeps_missing` |
| 2. visits independent given the state | fixed: `visits_independent` |
| 3. the boundary check reads `fit$estimates` only | fixed: `boundary_reads_headline` |
| 4. the cut is one-tailed | fixed: folded into `gof_alpha` |
| 5. a simulated survey that cannot be refitted is left out | fixed: folded into `gof_refit` |
| 6. a site with no visit is left out | fixed in part: `missing_visit` says it; that the headline row's mean is then over visited sites is not said anywhere |
| 7. a slope held through predictions; the headline rows held to nothing | fixed: `estimate_at_mean` |
| 8. the bar reads the bias and not its Monte Carlo error | fixed: `bar_mc_error` |
| BDA3 ch. 16, p. 412 in the pages read | fixed. Round 1 said "pp. 412 and on"; only p. 412 was added, and two things the file leans on are on later pages (New claims) |

## Every changed row

`code`: the row says what the cited line does in its function, and its numbers are the CSVs'.
`books`: each cited page, read again, says what the row uses it for. 35 changed rows, then the
3 new ones.

| id | code | books | verdict | why, when not ok |
|---|---|---|---|---|
| `interval_wald_logit` | ok | ok | ok | |
| `se_delta` | wrong in part | ok | ok | "at a boundary it prints a value near zero beside an interval of nearly the whole scale" is one of two things a boundary fit prints. On the closure design 0.094 of fits have a missing standard error against 0.1175 at the boundary (`recovery_flags.csv`), so most boundary fits there print no `se` and no interval. "can print" |
| `estimate_at_mean` | ok | ok | ok | |
| `likelihood_no_prior` | ok | ok | ok | "keeps the estimate finite" is p. 414's wording ("well defined and has finite variance"); p. 412 says "stable" and "stabilizing (regularizing)". Fair as a paraphrase |
| `boundary_limit` | ok | overstated, slightly | ok | "an estimate there and its standard error are where the optimiser stopped". On the probability scale the estimate (0.99998) is the maximum likelihood estimate. What is where the optimiser stopped is the logit (10.68) and its standard error, which is what p. 412 calls meaningless. Of the limit itself the book's words are "unreasonable" and "makes no sense in this application" (p. 413) |
| `two_starts` | ok | ok | ok | |
| `hessian_limit` | ok | ok | ok | |
| `se_finite` | ok | ok | ok | |
| `sample_checks` | ok | overstated, slightly | ok | p. 90's paragraph is about a true value on the boundary, which is how the #13 paragraph now uses it. For an estimate at the edge the sentence is the one that ends on p. 91 ("parameter values near the edge of parameter space"). The file reads one page two ways. Cite p. 91 here |
| `gof_refit` | ok | ok | ok | |
| `gof_p_value` | ok | ok | ok | |
| `gof_alpha` | ok | ok | ok | see New claims: fair, and a little generous to peek |
| `diag_pass_fail` | ok | overstated, slightly | ok | p. 150 reads a posterior predictive p-value by its size. The row is about all nine checks, eight of which are counts, a code and an eigenvalue. The page bears on the ninth; for the rest it is an analogy |
| `bar_mean_error` | ok | ok | ok | |
| `bar_coverage` | ok | ok | ok | |
| `bar_mc_error` | ok | ok | ok | |
| `bar_errors_left_out` | ok | n/a | should be `should change`, or leave the change out of the list | "What should change" lists "the refusal reading the count of errored fits", which is this row's, under `recovery_gof_off` |
| `bar_among_the_rest` | ok | ok | ok | |
| `bar_refuses` | ok | ok | ok | |
| `recovery_gof_off` | ok | n/a | ok | |
| `recovery_live` | ok | ok | ok | |
| `recovery_logged` | ok | ok | ok | |
| `recovery_false_alarm` | ok | ok | ok | |
| `standard_rule` | ok | ok | ok | |
| `hard_case_measured` | ok | n/a | ok | |
| `estimand_parameter` | ok | ok | ok | |
| `aic` | ok | ok | ok | |
| `covariate_place` | ok | ok | ok | |
| `design_from_kept_data` | ok | n/a | ok | |
| `offset_refused` | ok | ok | ok | |
| `missing_visit` | ok | ok | ok | |
| `missing_covariate` | ok | ok | ok | |
| `no_site_state` | ok | ok | ok | "at a boundary fit it is 1 at every site" is the boundary at 1 |
| `closure_case` | ok | ok | ok | only its punctuation changed |
| `no_pooling` | ok | ok | ok | |
| `boundary_reads_headline` (new) | ok, and incomplete | n/a | ok | the fit reproduces: `boundary` passes for psi (0.377) and p, 0.9625 of sites within 0.01 of 0 or 1. The same fit fails `optimiser`. See New claims |
| `gof_keeps_missing` (new) | ok | ok | ok | 12 of 12 reproduces. The row gives p. 450 as the reason the fit is sound; the page gives ignorability, and soundness is the measurement the prose has (0.505, 0.945) |
| `visits_independent` (new) | ok | n/a | ok | the anchor is the roxygen sentence that states it |

The 15 unchanged rows were spot-checked against their lines and pages again (`interval_coefficient`,
`interval_level`, `interval_missing`, `start_from_data`, `optimiser_code`, `gof_statistic`,
`gof_simulate_plugin`, `gof_chat`, `diag_with_every_fit`, `bar`, `sim_truth`, `state_summed_out`,
`no_false_positive`, `heterogeneity_case`, `falling_p_case`). Nothing found. The check script, run
on the file in the worktree, fails only on the five rows that name no issue yet.

## New claims

### "BDA3 ch. 16, p. 412"

- **The quote is on the page and used for what it says.** The sentence is about a coefficient in
  a logistic regression with complete separation, whose maximum likelihood estimate is minus
  infinity and for which R "actually yielded a finite estimate".
- **Carrying it to an occupancy estimate at 1 is fair.** psi is `plogis()` of a logit intercept,
  so psi at 1 is that coefficient at infinity, and unmarked returns 10.68 with a standard error
  of 38.0, which is the page's situation. The cause differs (a small survey, not a predictor
  that splits the outcome); the arithmetic does not.
- **"neither column is a measurement" is fair** of the two columns it names. `se` and both ends
  of the interval are made from the logit and its standard error. It should not be read to
  include the `estimate` column: see `boundary_limit` above. The prose's "an estimate the book
  calls meaningless" has the same slip.
- **"it proposes a weak prior that keeps the estimate finite" is on the page in substance:**
  "Here we propose a class of weakly informative priors based on the t distribution" and "the
  prior distribution has the purpose of stabilizing (regularizing) the estimates". "Finite" is
  p. 414; "will take the estimate down to a reasonable value" is p. 413.
- **"which is peek's case" is fair for the coefficient, and passes over which coefficient.**
  BDA3 p. 416 (not read by the file) gives the default prior "to each of the coefficients in the
  logistic regression except the constant term", and for the constant term "a weaker prior
  distribution", because a prior that says "the success probability is probably between 1% and
  99% for units that are average in all the inputs ... might not make sense". In the measured
  case (the low-detection design, intercept-only) the coefficient at infinity is the constant
  term. So the book's remedy is at its weakest exactly where peek's boundary fits are. The case
  the page fits without that reserve is the one in `boundary_reads_headline`: a covariate that
  splits the sites, slope 69.8 with a standard error of 57.0. That row cites no page; p. 412 is
  its page.

### "BDA3 ch. 13, pp. 314-317 ... an analogy here, not the case"

Fair, and accurate about the pages: a group-level standard deviation (pp. 314-316) and a
group-level correlation (pp. 316-317), each given a prior that is zero at the boundary, "for
use in constructing penalized likelihood (posterior mode) estimates". The quote from p. 313
is used for what it says.

### The stop-after-detection passage

- **"visits skipped for what earlier visits showed are ignorable", BDA3 p. 450: right.** Missing
  at random is that the mechanism "does not depend on the missing values", and it "is permitted
  to depend on other observed values"; with distinct parameters the mechanism is ignorable. The
  page's claim is for inference from the likelihood. That the Wald interval also covers is the
  measurement, which the prose gives: mean 0.5054 (Monte Carlo error 0.0028), coverage 0.945,
  reproduced exactly.
- **"the check rejected 12 of 12 such surveys": reproduced**, p = 0.025 twelve times. The cause
  is as the file says. Every site with one visit in the data has a detection, and a simulated
  survey with the same visits missing does not.
- **"simulating data as observed ... depends on how they were collected (BDA3 ch. 8, p. 202)":
  right.** The page separates "predicting future complete data" from "predicting future observed
  data", and says the second "depends also on the data collection mechanism". Two pages say it
  more directly and are not cited. p. 203: the irrelevance of an ignorable design holds
  "excluding both sensitivity analyses and posterior predictive checks". p. 449: "this process
  does need to be modeled when simulating replicated datasets for model checking". p. 449 is
  the row's sentence.
- **Is `should change` right?** Yes, for what is certain: the documentation. Nothing in
  `?pk_diag_gof` or `?pk_fit_occupancy` says the visits not made are taken as fixed, and the
  check is otherwise sound for what recovery tests (4 of 60 rejected with 0.1 of visits missing
  completely at random). Whether the check "should take a stopping rule" is rightly a question.
  The design is not exotic: stopping at the first detection is the removal design of the paper
  `R/recovery-occupancy.R` cites for its 0.8 rule. So the question belongs to #8's reading as
  much as to an issue here.

### "peek's number is a calibrated classical test ..." (`gof_alpha`)

Fair to pp. 150-151, with two reserves.

- p. 151 itself draws the line the row draws: a u-value "is fundamentally not Bayesian", and a
  posterior predictive p-value is "more likely to be near 0.5 than near 0 or 1". "Calibrated"
  holds as far as it was measured: at 99 simulated surveys a p-value below 0.05 is a p-value of
  0.04 or less, so an exactly calibrated test rejects 0.040, which is what one scenario showed.
- The book's objection to accepting or rejecting is not about calibration. p. 151: "The relevant
  goal is not to answer the question, 'Do the data come from the assumed model?' (to which the
  answer is almost always no)". That reaches a classical test too. So "not the posterior quantity
  the book's caution ... is written for" is true of where the sentence stands and generous about
  what it means.
- "the book's own reasonable range starts at 0.05" borrows the range from the posterior quantity
  the same sentence says peek's number is not. For a number that piles up near 0.5, 0.05 is
  further out than it is for a uniform one. The prose makes both points side by side.

`differs` is the right verdict.

### `boundary_reads_headline`

Reproduced: psi 0.3773, `boundary` passes for both parameters, 0.9625 of sites within 0.01 of
0 or 1. Three things the row does not say.

- **The fit was flagged, by another check.** `optimiser` failed (code 1), and the kept fit came
  from the data's start. Round 1 said so and the rewrite dropped it.
- **On more than one fit it is mostly so.** Same construction, 200 surveys: `boundary` passed in
  82, `optimiser` failed in 190, and every check passed in 3. Three other constructions gave
  17 of 176, 12 of 200 and 1 of 146 with every check passed. So the boundary check misses about
  two fits in five of this kind, and about one in twenty comes back with nothing flagged.
- **The share of sites near 0 or 1 is not the defect.** A real, steep effect gives it with a
  sound fit. What marks this fit is the slope, 69.8 with a standard error of 57.0.

**Is one fit enough for `should change`?** For the mechanism, yes: `R/pk_diag_boundary.R:35` reads
one value a parameter, and no fit is needed to show that. For the consequence the row implies,
no. The row and "In brief" ("a fit with nearly every site at 0 or 1 can pass it") should say that
`optimiser` failed in the fit shown, and the issue should carry the count above, so the owner
is asked about a check that misses, not about fits that arrive unwarned. The verdict stands.

### "a fit draws no random numbers, so the live surveys are the logged run's first thousand"

True. `.Random.seed` is identical before and after a fit, for a plain fit and for the fit of each
of the eleven designs. Both runs call `set.seed(20261115)` at the head of each design
(`R/recovery.R:57`) and then alternate simulate and fit.

### "In brief", counted against the rows

| sentence | rows | holds |
|---|---|---|
| Fifty-three choices | 53 rows | yes |
| nine checks returned with every fit | 3 + 2 + 3 + 1 | yes |
| Three differences are decisions on the record | `likelihood_no_prior`, `gof_simulate_plugin`, `bar_coverage` | yes |
| +0.122, with 0.2815 of fits at the boundary | `recovery.csv`, `recovery_flags.csv` | yes |
| Nine more are differences nobody decided | the 9 `differs` rows | the count holds; "nobody decided" does not for all nine |
| among them one statistic, a cut, no pooling, a headline estimate that is a convention | `gof_statistic`, `gof_alpha`, `no_pooling`, `estimate_at_mean` | yes |
| Five rows, in four issues | 5 `should change`, 4 bullets | yes |
| Three change what a fit carries or reports | `no_site_state`, `se_delta`, `boundary_reads_headline` | arguable |
| One thing to measure | "What to measure" | yes |

- **"differences nobody decided"** is stronger than the file's own rule, which is that `differs
  by design` "names where the decision is recorded". For `interval_level` a record exists: gate
  decision 4 writes the bar on "the 95% interval". For `gof_statistic` and `diag_pass_fail` the
  owner approved a plan that named the check and the table. "With no decision on record" is
  what the rows support.
- **"Three change what a fit carries or reports. ... The other two are about the checks' own
  evidence."** `gof_keeps_missing` is put with the second group. It is a row of
  `fit$diagnostics` that says fail on a sound survey, which is what a fit reports as much as a
  boundary row that says pass. By the file's own test the count is three or four.
- **"At a boundary the fit prints a standard error near zero beside an interval from nearly 0
  to nearly 1"**: see `se_delta` above. It can.
- Every other sentence there has a row behind it.

### "What to measure"

- **Honest that it is not a change:** yes. It says so twice, names the cost (an ordinary fit
  stops being unmarked's own), and sends the form of the penalty to #8.
- **`unmarked::occuPEN()` is real** (exported in 1.5.2, with `occuPEN_CV()`), and running it
  needs no code under `R/`.
- **What the paragraph does not say, and the issue must.** For the three designs it names, all
  intercept-only, only `pen.type = "Bayes"` runs ("Ridge requires covariates"; "MPLE requires
  occupancy covariates"), and its `lambda` defaults to 0, which is no penalty. That penalty is
  `0.5 * lambda * sum(params^2)` over every coefficient, intercepts included, so it pulls both
  probabilities toward 0.5. On one low-detection survey: psi 0.999 at `lambda` 0, 0.492 at 0.5,
  0.348 at 2. The true occupancy is 0.5 in the low-detection and the small designs, so a penalty
  of this form is drawn toward the truth there by construction. A fair measurement needs
  designs whose truth is away from 0.5 (the rare species is one; the standard designs at 0.4,
  0.6 and 0.7 are others), `lambda` fixed by a rule before results, and every standard design
  run again, since a penalty moves those too.
- "BDA3 gives a remedy for an estimate at the boundary, a weak prior used as a penalty" is
  fair to p. 412, with p. 416's reserve about the constant term (above).

### "What this means for each model", against the issues

- **#11.** Holds. The issue's recommendation is its own likelihood with `stats::optim()`,
  wrapping `goccu()` is a gate question, it is the only other model with covariates (decision
  3), its hard cases are one sample a site and theta near 1, and its planned sample check is
  the one named. Each backticked row supports its sentence. `se_delta` beside "is a boundary"
  is the row for what is printed there; `boundary_limit` is the row for the boundary.
- **#12.** Holds against the issue ("our own multinomial likelihood for constant p"; "Catches
  that do not decline: the estimate does not exist there"; the interval's scale is a gate
  question). Two phrases:
  - "the case of BDA3's separation page". It is that page's situation (an estimate at infinity,
    a returned number set by where the optimiser stops), in a model that is not a logistic
    regression. By the file's own care with ch. 13 this is "like the case on", not "the case of".
  - "passes that stop because of what earlier passes caught do not harm the likelihood" is
    right, and worded with care: the likelihood. For occupancy the same claim was then measured
    (bias, coverage). For removal nothing is measured, and a stopping rule can bias a maximum
    likelihood estimate while leaving the likelihood as it was. The paragraph should say that
    #12's recovery designs measure it.
  - "so the bar's rule should count those sites and not drop them" follows from
    `bar_among_the_rest`, and settles in a clause what the issue leaves to its gate ("left out
    of a mean or reported as a bound"). As advice it is sound; it is advice.
- **#13.** Holds against the issue (a kernel estimator, a bootstrap interval, "identical
  distributions (true overlap 1: biased low, asserted)"). Two phrases:
  - "which is the case BDA3 sets itself against". The quote from p. 96 is used for what its
    passage says: methods with no probability model, judged by frequency properties. The
    passage's own level is "we find it more satisfactory", and its next paragraph says "Our
    purpose here is not to dismiss or disparage classical nonparametric methods". "Finds less
    satisfactory" is the page.
  - "That is the case in which, for a true value on the boundary, 'the normal distribution will
    not necessarily be appropriate, even in the limit'". The quote is about a true value on the
    boundary, as said. The passage is about a posterior under a model whose Taylor expansion is
    cut off at the edge. #13 has no model and its interval is a bootstrap, which uses no normal
    approximation. The point carries as an analogy (an estimator's distribution piles against
    an edge the truth sits on); "that is the case" is round 1's wording and is too strong. "so
    a flag on the estimate's distance from 1 will not fire" follows from the estimator being
    biased low, which the issue says, not from the quote.
- **#14.** Holds against the issue in the main (it wraps iNEXT's incidence estimators; a lower
  bound in the hard case). Two sentences do not hold as worded:
  - "An estimator that is a lower bound cannot meet a two-sided coverage bar by construction
    (`bar_coverage`)". Not by construction. A lower bound's expectation is at or below the
    truth; where detection is even among species it is close to it, and its interval is not
    symmetric. The bar is a floor of 0.90 and a bias within 5%. The issue plans to find out:
    "If iNEXT misses the bar on a standard design: the numbers and the choice ... go to the
    owner". This sentence is round 1's, taken whole. "may not meet", and the gate states the
    bar for a bound before results.
  - "It wraps estimators that do not share strength across species ... (`no_pooling`)". The row
    is about a random-effect term refused in an occupancy formula and says nothing of richness
    estimators. And the premise is doubtful: these estimators are built from the counts of
    species seen once and twice, taken over all species together. They are not a fit of each
    species alone, which is what the books' "no pooling" means. What the books offer here is a
    model of the species' detection probabilities as draws from one distribution; say that.
  - `estimand_parameter` beside "its truth can be the species at these sites or in a wider pool"
    fits.

### "Limits of this review", the last bullet

Against the check's header:

- "fails when a cited line moves or changes": yes.
- "when an exported function gains a default that holds a number or the code a check name that
  no row owns": yes; the header adds the elements of `recovery_bar` and `recovery_rule_*`.
- "when the code gains a line mentioning something a row says it does not do": for four rows
  only, by a pattern each, under `R/` only (`mentions`: a prior or penalty, the word AIC, c-hat,
  a state given back). Rows that also say what the code does not do and are held by nothing:
  `covariate_place` ("Nothing says which"), `bar_mean_error` ("Spread is not held"),
  `bar_mc_error` ("none for coverage"), `bar_errors_left_out` ("does not read the count", a line
  in `data-raw/`), `visits_independent` ("not tested in recovery"). The bullet reads as every
  such row.
- "It does not see a constant inside a function body that no row anchors, or a function's
  meaning changing around a line that stands": as the header says.

The first bullet's "Their code is in the review's findings (`planning/archive/`, issue 18)" names a
path that does not exist at this commit (the findings are in `planning/active/`), and the two
stop-after-detection runs are there as a function and two comments, not as the loops. The loops
are the obvious ones and reproduce to the digit.

## The should-change rows

**`no_site_state`: real and well supported.** As round 1 found, and the row now carries the
caveats.

**`recovery_gof_off`: real and well supported.** `R/recovery.R:69` counts `NA` as not failed, and
`recovery_flags.csv` prints `gof` at 0 for every design. The issue's line should also name what
rests on it: `research/recovery.md`'s "at most 0.001 of the fits on a standard design have a
failed check", and the article's `stopifnot(std_flagged <= 0.001)`, are both over eight checks.

**`se_delta`: real, minor, defensible as it stands.** With "can print" for "prints".

**`gof_keeps_missing`: real and well supported**, as documentation; a question beyond that.

**`boundary_reads_headline`: defensible as it stands, and overstated in what it implies.** The
check does read one value a parameter. The fit shown was flagged by `optimiser`, and on 200
fits of its kind about one in twenty came back with every check passed.

**The grouping into four issues.** It counts right (5 rows, 4 bullets) and each bullet is one
piece of code. Two remarks.

- The first issue holds four questions: the standard error and interval at a boundary, what the
  boundary check reads, what the headline row is with covariates, and what the word pass means.
  The first three turn on one table and one check. The fourth is about nine checks and five
  models, and inside an issue titled for a boundary it is the one most likely to be closed
  unanswered.
- The fourth issue lists "the refusal reading the count of errored fits", which is
  `bar_errors_left_out`'s, a row marked `no bearing` and not named in the bullet. Either that
  row is `should change` (five rows become six, in the same four issues), or the item leaves
  the list.

**Marked `differs` or `aligned`, and should be `should change`:** only `bar_errors_left_out`, as
above. `estimate_at_mean`, `gof_alpha` and `diag_pass_fail` are rightly `differs` with their
questions carried in the first issue. `aic` carries a sentence for the documentation ("an AIC
from a fit with a failed check should not be compared"; the page supports it for a boundary
fit, not for any failed check) and no change to code.

## Anything else

- **"the passage would favour the mean of the fitted values"** (What does the headline estimate
  describe). p. 202's predictive estimand is about the units themselves given the data. For
  occupancy that is the share of the surveyed sites that hold the species, which is
  `no_site_state`'s quantity. The mean of the fitted values is a function of the parameters and
  the covariates. The page favours neither headline row over the other. The row's own wording
  ("gives the case for an estimand defined on units") is right.
- **"so an AIC from a fit with a failed check should not be compared."** Rethinking p. 219's
  second condition fails at a boundary; a failed `gof` or `sites_revisited` does not touch it.
  "from a fit at a boundary".
- **The header.** "every quote, page and row held by `data-raw/bayesian_alignment_check.R` (log
  `.../*_bayesian_alignment_check.txt`)" names a log that is not in the repo: the only log is
  the planted-defects one. At this commit the check fails, on the five rows with no issue
  number and nothing else. That is the known order of work; the header should not go out
  before the passing log exists.
- **"(Rethinking ch. 2, 3, 7; BDA3 ch. 13, 16)"** on "Can an estimate sit at 0 or 1?": the
  section cites no page of Rethinking ch. 2.

## How the numbers here were made

In a worktree of `9c7c472`, after `pkgload::load_all()`.

```r
# boundary_reads_headline, as in findings.md (seed 3), then 200 of the same construction
set.seed(3); elev <- rnorm(80)
y <- pk_sim_occupancy(80, 4, psi = as.numeric(elev > 0), p = 0.9)
f <- pk_fit_occupancy(y, psi = ~elev, site = data.frame(elev = elev), nsim = 0)
f$diagnostics[1:5, ]   # optimiser FALSE (code 1); boundary TRUE, TRUE
f$coefficients         # psi elev 69.84, se 57.00
run <- function(n, k, psi_fun, p, reps = 200, seed = 101) {
  set.seed(seed)
  out <- t(vapply(seq_len(reps), function(i) {
    e <- rnorm(n)
    y <- pk_sim_occupancy(n, k, psi = psi_fun(e), p = p)
    g <- tryCatch(suppressWarnings(pk_fit_occupancy(y, psi = ~e, site = data.frame(e = e), nsim = 0)),
                  error = function(e) NULL)
    if (is.null(g)) return(rep(NA_real_, 4))
    d <- g$diagnostics; failed <- !is.na(d$pass) & !d$pass
    c(mean(pmin(g$fitted$psi, 1 - g$fitted$psi) < 0.01), all(d$pass[d$check == "boundary"]),
      any(failed), any(failed & d$check == "optimiser"))
  }, numeric(4)))
  out[!is.na(out[, 1]) & out[, 1] > 0.9, , drop = FALSE]   # then count columns 2 to 4
}
run(80, 4, function(e) as.numeric(e > 0), 0.9)    # 200: boundary passed 82, none failed 3, optimiser 190
run(80, 3, function(e) as.numeric(e > 0), 0.5)    # 176: 67, 17, 139
run(200, 4, function(e) as.numeric(e > 0), 0.9)   # 200: 69, 12, 172
run(30, 4, function(e) as.numeric(e > 0), 0.9)    # 146: 52, 1, 142

# stop after the first detection (stop_after() as in findings.md)
set.seed(11)   # 200 surveys: pk_fit_occupancy(stop_after(pk_sim_occupancy(200, 6, 0.5, 0.4)), nsim = 0)
#> mean psi 0.5054, mcse 0.0028, coverage 0.945
set.seed(12)   # 12 surveys: pk_fit_occupancy(stop_after(pk_sim_occupancy(100, 5, 0.5, 0.4)), nsim = 39)
#> gof p-value 0.025 twelve times
set.seed(13)   # 60 surveys: pk_fit_occupancy(pk_sim_occupancy(100, 5, 0.5, 0.4, missing = 0.1), nsim = 39)
#> 4 of 60 rejected

# a fit draws no random numbers: for each design d of recovery_designs("occupancy")
set.seed(5); sim <- d$simulate(); s0 <- .Random.seed; d$fit(sim); identical(s0, .Random.seed)   # TRUE, all 11

# occuPEN on an intercept-only survey
set.seed(2); u <- unmarked::unmarkedFrameOccu(pk_sim_occupancy(100, 3, 0.5, 0.1))
plogis(unmarked::coef(unmarked::occuPEN(~1 ~1, u, lambda = 0.5, pen.type = "Bayes"))[1])
#> 0.999 at lambda 0, 0.492 at 0.5, 0.348 at 2; pen.type "Ridge" stops: "Ridge requires covariates."

# the check, on the file as committed
# MD=research/bayesian_alignment.md Rscript data-raw/bayesian_alignment_check.R
#> 27 quotes, 15 and 24 pages, 53 rows; FAILED: 5 problems, each "names no issue (Issue #N)"
```
