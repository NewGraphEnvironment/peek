# The enumeration that ends the branch review of #69

Round 2 found defects inside round 1's fixes (four of the reader's eight findings, four of the
code reviewer's five), so a quiet round cannot end the loop: an enumeration does. This is it.

## The mechanism

Both rounds' findings in the research files are one thing: **a sentence that counts, or says
every, each, only, the one, never or always, written from a neighbouring sentence and not run
over what it names.** Round 1 cut seven back; round 2 found that three of the cuts had written
a new one beside the old ("the one exception" where the same commit made two; "every number is
the logged run's or one script's" where the fix beside it brought in a third source; "sets it
aside", restored from deleted prose without opening the page), and that a fourth sentence of
the same family had been marked yes in the claim table while its sibling was cut back.

In the scripts the same thing appears as **one fact written twice with nothing holding the
copies equal**: a tripwire's words in two entries; a comment's list of names against the code's;
a failure's words against what it counts.

## The candidate set, and how it was made

`planning/active/enumeration/quantified_list.py` lists them, run from the package's root, and
`enumeration_write.py` beside it holds what each rests on and fails on a sentence with no
entry: every sentence of
`research/bayesian_alignment_multiscale.md`, and every sentence of
`research/bayesian_alignment.md`, `research/README.md`, `CLAUDE.md` above the conventions and
`data-raw/logs/bayesian_alignment/README.md` that is not in that file word for word at the
base (`d13a138`), that holds one of: every, each, all, only, never, none, always, almost never,
the one, both, any, nothing, neither, no more, whatever, alone, "no <word>", a number word
from one to twelve, or a count of rows, choices, quotes, pages, settings, surveys, fits, sites,
samples, replicates, designs, scenarios, cases, models, books, starts, states, checks, times or
lines. A table row is split into its sentences and keeps its row's name.

**159 sentences: 100 in the multi-scale file, 52 in the pattern file, 2 in `CLAUDE.md`, 5 in
the logs' README.** Each was read against what the last column names. Where the reading
changed the sentence, the column says at which round; three were changed by this enumeration
itself and are named under the table.

What the set does not hold: a sentence with none of those words (a plain claim about the code
is held by its row's anchor and the check, and both rounds' readers read all 37 rows against
their lines); the planning notes, which are the record of the work and not what is known; and
the two scripts' comments, which the code reviewers read against the code.

| # | where | sentence | rests on |
|---|---|---|---|
| 1 | multiscale | **Verified:** 2026-11-25 · **Issues:** #39 (this read), on #69's branch; #11 built what it reads; #18 read the pattern it copies, in `research/baye... | the check (quotes, pages, rows; numbers to three decimals against the CSVs and the entry's two named exceptions); the issues named, each read |
| 2 | multiscale | The two books are McElreath, *Statistical Rethinking*, 2nd ed. (2020; Rethinking) and Gelman et al., *Bayesian Data Analysis*, 3rd ed. (2013; BDA3). | the two PDFs the check opens |
| 3 | multiscale | Pages are the printed ones, and each quote carries its citekey, the form the check reads. | the four quotes, each in the check's form and passed by it |
| 4 | multiscale | It copies the pattern occupancy set, with one difference in kind: the likelihood and the optimiser are peek's own, where occupancy's are a wrapped ... | `likelihood_product`, `optimiser_limits`; the pattern's `likelihood_no_prior` is anchored on `unmarked::occu(` |
| 5 | multiscale | Thirty-seven choices were each tied to the line of code that makes them: twenty-six are choices of the pattern made again in this model's code, und... | written by the script that writes the table; 37 rows and the entry's `pattern` of 26, which the check holds both ways |
| 6 | multiscale | The likelihood is computed on the log scale, as both books compute; its gradient is written out, where BDA3 takes a written or a numerical one; the... | BDA3 p. 261 and Rethinking p. 211; BDA3 pp. 312, 313, 311 (reworded at round 2) |
| 7 | multiscale | Both states the likelihood sums out are given back, each with an interval, and where one parameter is stuck at a boundary only the states computed ... | `no_site_state`, `sample_state`, `state_reads_by_row`; `?pk_fit_multiscale`; 99 kept and 236 lost in `research/recovery.md` (reworded at round 1) |
| 8 | multiscale | The three hard designs each say what the estimate means where the model cannot work, and the fit under a protocol that stops at a positive is held ... | `one_sample_case`, `theta_high_case`, `low_p_case`; `stop_case` is a standard design of the logged run |
| 9 | multiscale | **Where it differs.** As the pattern does, in the same rows and for the same reasons: no prior, a goodness-of-fit check simulated from one set of f... | a script over both tables: each row here that differs or differs by design has a pattern's name and the pattern's verdict |
| 10 | multiscale | One of those is sharper here. | the next sentence |
| 11 | multiscale | With equal samples and replicates the statistic cannot see theta that differs among sites, a misfit only a model with a second level can have and t... | `research/recovery.md`, Goodness of fit; of four scenarios one holds, one is seen, one is not run, this one is rejected at 0.020 (reworded at rounds 1 and 2) |
| 12 | multiscale | **What should change.** One row: the rule that calls a design standard has a floor on site detection below where the bar is measured to hold (`stan... | the table's one `should change`, which the check counts and holds to #49 |
| 13 | multiscale | **What this is not.** A refit of anything, or a second read of the choices made in code every model shares: the interval's arithmetic, the boundary... | `recovery_sources`: the files named are in every model's list, and the diff changes no file under `R/` |
| 14 | multiscale | Neither book teaches occupancy at two scales. | both books' text searched: Rethinking names occupancy models on p. 499 and in its index; BDA3's one multiscale is of Gaussian processes |
| 15 | multiscale | Each part gives the principle first, then where this model stands against it. | the five parts, each with both paragraphs |
| 16 | multiscale | A quantity the fit reproduces will sit near its observed value whatever else is wrong. | BDA3 p. 146: the posterior will automatically be centered near the observed value |
| 17 | multiscale | With equal samples and replicates the number of samples with a positive is reproduced by the fit, so the statistic's zero class adds nothing, and w... | `research/recovery.md`, Goodness of fit: algebra, found in #11's plan review |
| 18 | multiscale | It sees replicates of a sample that agree more than one detection allows: in the one such scenario measured it rejected each of 200 surveys. | 1.000 of 200 in `research/recovery_gof.csv`, one scenario (cut back at round 2) |
| 19 | multiscale | It cannot see theta that differs among sites, and in the scenario measured it rejected such surveys no more often than sound ones. | 0.020 against 0.045 in `research/recovery_gof.csv` (cut back at round 2) |
| 20 | multiscale | A measure for that aspect would be one the fit does not reproduce, such as the spread among sites of the share of their samples with a positive; wh... | #81, read: it asks that question and builds nothing |
| 21 | multiscale | *The principle.* Both books compute on the log scale: | BDA3 p. 261, quoted; Rethinking p. 211 |
| 22 | multiscale | BFGS is among the methods it names for a search that uses the gradient alone (BDA3 ch. 13, p. 313). | BDA3 p. 313 |
| 23 | multiscale | And more than one start is a practice for when it is needed: the pattern file quotes the clause, which opens with the word sometimes (BDA3 ch. 13, ... | BDA3 p. 311, the clause the pattern file quotes (reworded at round 2) |
| 24 | multiscale | There the default start stops at a worse answer on about one survey in twenty of one design, and the second start is the remedy. | 0.049 in occupancy's rows of `research/recovery_starts.csv` |
| 25 | multiscale | Here it almost never ends elsewhere, on any standard design, and it is kept because it costs one more search. | 0.000 on each of the five standard designs; round 1's reader measured both directions on 300 surveys of each: at most 7.5e-09 apart in log-likelihood |
| 26 | multiscale | Where it does matter the rule keeps the better of two ends and does not find the top: with an uncentred quadratic of a covariate drawn around 30 bo... | `research/recovery.md`, The two starts: 120 surveys, by hand (cut back at round 1) |
| 27 | multiscale | The limits on the search are numbers neither book sets. | both books' text searched for a tolerance or an iteration limit of an optimiser: no page |
| 28 | multiscale | *The principle.* A discrete state summed out of the likelihood loses nothing, because it can be computed afterwards (Rethinking ch. 15, p. 517), an... | Rethinking p. 517, BDA3 p. 520, as the pattern file uses them |
| 29 | multiscale | The model has two unseen states where occupancy has one, and both are given back. | `fit$states$site` and `fit$states$sample`; occupancy's fit has the first |
| 30 | multiscale | An empty sample beside a positive one is computed from theta and detection alone, so it keeps its interval when only occupancy is stuck; a sample a... | `state_reads_by_row`'s line; `?pk_fit_multiscale` |
| 31 | multiscale | That follows the passage more closely than blanking a whole table would: only the number that is where the search stopped, and what is computed fro... | BDA3 p. 412, the passage the pattern file quotes; a reading |
| 32 | multiscale | *The principle.* A model is underidentified where the likelihood is equal over a range of values (BDA3 ch. 4, p. 89), and no amount of care in fitt... | BDA3 p. 89; Rethinking p. 169, quoted |
| 33 | multiscale | With one sample a site only the product of occupancy and theta is in the data. | the likelihood's two factors; `research/recovery.md`, `one_sample` |
| 34 | multiscale | The fit recovers the product, reports a split that is where the search stopped, and fails the sample check on every such fit. | `one_sample`: the product at -0.000; `sites_resampled` fails by construction, a count of zero, and 1.000 in the flags |
| 35 | multiscale | The check asks for one site sampled twice, which says the two can be told apart and not that they are told apart well: sites with one sample beside... | `diag_sample.pk_multiscale()`: `resampled >= 1`; `research/recovery.md`: +0.028 and +0.008 with theta 0.6, +0.118 and +0.070 with theta 0.3 (reworded twice at round 1) |
| 36 | multiscale | *Where it stands.* The rule was written before any result, which is the pattern's practice, and every standard design meets the bar: the largest bi... | `R/recovery-multiscale.R`'s header; `research/recovery.csv`, multi-scale's standard rows: the largest bias and the lowest coverage, by a script |
| 37 | multiscale | But the rule also says where a design is standard, and `data-raw/multiscale_samples.R` then put surveys at its floor outside the bar: with 3 replic... | `research/recovery.md`: +0.0354, +0.0318, +0.0203 at 0.808 against 0.8 (reworded at round 1) |
| 38 | multiscale | The article claims the kinds of survey tested and not the range, so nothing published says otherwise. | `research/recovery.md` says so, and round 2's reader opened `vignettes/multiscale.Rmd` for it |
| 39 | multiscale | The hard designs are **aligned** (`theta_high_case`, `low_p_case`): each measures what the estimate means outside the range and says it. | the two rows named |
| 40 | multiscale | One row per choice, with the line of code that makes it, which the check holds: no other part of this file cites a line. | a script over each file: no line outside the table has a `file:line` |
| 41 | multiscale | A row whose name is one of the pattern file's makes that choice again in this model's own code. | the entry's `pattern`, held both ways; each of the 26 anchors is in a file of this model's own |
| 42 | multiscale `interval_level` | One interval at that level is a convention the book declines to defend (Rethinking ch. 3, p. 56). | Rethinking p. 56, as the pattern's row |
| 43 | multiscale `estimate_at_mean` | With covariates each of the three `estimates` rows is the model's value at the mean of that part's design over the rows with data: the mean fitted ... | `at_mean()` and `design_kept()`'s `x_mean`; BDA3 p. 202; the theta target of `theta_covariate` |
| 44 | multiscale `likelihood_no_prior` | Maximum likelihood with no penalty, searched by `optim()`: the mode under a flat prior (Rethinking ch. 2, p. 44), where BDA3's advice for a logisti... | the anchor; the tripwire counts no line with a prior's or a penalty's words; Rethinking p. 44, BDA3 p. 412 |
| 45 | multiscale `likelihood_product` | With the site's state and each sample's summed out, the sum over every pattern of a site's samples is a product over its samples, since a sample ho... | `multiscale_terms()`'s comment and code; held to an enumeration in the tests (`research/recovery.md`) |
| 46 | multiscale `log_scale` | Every term of the likelihood is kept on the log scale, and two are added there without leaving it, so a site with many samples cannot underflow (BD... | `multiscale_terms()`: `log.p = TRUE` on each term, `log_add()` called twice; BDA3 p. 261 |
| 47 | multiscale `gradient_analytic` | The gradient is written out and not differenced: on the logit of each probability, what the data say less what the model expects. | `multiscale_gradient()`'s comment and code |
| 48 | multiscale `gradient_analytic` | Either way is the book's (BDA3 ch. 13, p. 312), and the tests hold this one to a central difference. | BDA3 p. 312, quoted; `research/recovery.md`: a central difference, to 1e-6 |
| 49 | multiscale `optimiser_limits` | The search is BFGS, which the book names among the methods that find a mode from gradients alone (BDA3 ch. 13, p. 313), stopped at 1000 iterations ... | the anchor and the line above it; BDA3 p. 313; no page of either book sets such a limit |
| 50 | multiscale `two_starts` | Fitted from two starts, every coefficient at zero and a crude estimate from the data; the first is kept unless the other's log-likelihood is more t... | `multiscale_core()`: `starts`, `margin`, and the line that drops a start that errored |
| 51 | multiscale `two_starts` | The book asks for more than one start sometimes, not always (BDA3 ch. 13, p. 311). | BDA3 p. 311 |
| 52 | multiscale `two_starts` | With this likelihood the second almost never ends elsewhere: it is the kept fit in 0.000 of fits on every standard design, where occupancy's is in ... | `research/recovery_starts.csv`: multi-scale's five standard rows, and occupancy's 0.049 |
| 53 | multiscale `start_from_data` | The second start is a crude estimate from the data, each on its intercept: the share of sites with a positive, of their samples with one, and of th... | `multiscale_start()`; BDA3 p. 312 |
| 54 | multiscale `covariance_from_hessian` | The covariance is the inverse of the Hessian `optim()` returns at the kept fit, made symmetric first; where it cannot be inverted the fit has no st... | the anchor and the three lines after it; the pattern's `se_finite` and `hessian_limit` |
| 55 | multiscale `sample_checks` | `sites_with_detection`, `sites_resampled`, `samples_replicated` and `replicates_without_detection` must each be at least 1. | `diag_sample.pk_multiscale()`, four rows with a limit of 1; the check holds the four names |
| 56 | multiscale `sample_checks` | With no site sampled twice only the product of psi and theta is in the likelihood, and with no sample replicated only that of theta and p: the like... | `?pk_fit_multiscale`, Diagnostics; BDA3 p. 89 |
| 57 | multiscale `sample_checks` | One such site or sample passes the check, which says the split exists and not that it is well estimated. | the same four lines: `>= 1` |
| 58 | multiscale `state_summed_out` | A site with no positive is empty or missed, and so is a sample: two mixtures, one inside the other (Rethinking ch. 12, p. 376 and BDA3 ch. 22, p. 5... | `multiscale_terms()`; Rethinking p. 376, BDA3 p. 520 |
| 59 | multiscale `no_site_state` | `fit$states$site` gives each fitted site the probability that it holds the species given its samples: 1 with a positive, and with none the state th... | `multiscale_states()`; Rethinking p. 517 |
| 60 | multiscale `no_site_state` | Recovery holds it on every design. | `recovery_designs_multiscale()`: the loop that gives every design `states_multiscale` |
| 61 | multiscale `sample_state` | `fit$states$sample` has, for each sample taken, the probability that it held the DNA, 1 with a positive (Rethinking ch. 15, p. 517). | `multiscale_states()`; `?pk_fit_multiscale` |
| 62 | multiscale `sample_state` | At a site with no positive it is the site's state times the sample's. | `u <- w[...] * v[taken]` |
| 63 | multiscale `state_reads_by_row` | A state names the parameters it was computed from, row by row: an empty sample beside a positive one reads theta and p only, and one at a site with... | the anchor: `reads` |
| 64 | multiscale `state_reads_by_row` | So where one parameter is flagged at a boundary, only the states that read it lose their interval for that, since only that number is where the sea... | `state_checked()` reads `parameters` by row; BDA3 p. 412 (reworded at round 1) |
| 65 | multiscale `gof_statistic` | One statistic: the samples with 0, 1, up to k positive replicates against what the fitted values expect. | `multiscale_chisq()` |
| 66 | multiscale `gof_statistic` | With equal samples and replicates the fitted number of samples with a positive equals the observed number at the maximum, so the statistic cannot s... | `research/recovery.md`, Goodness of fit; BDA3 p. 146, quoted in the first question |
| 67 | multiscale `gof_statistic` | It rejects 0.020 of such surveys, 0.045 where the model holds and 1.000 where detection differs among samples. | `research/recovery_gof.csv`, multi-scale's three scenarios that ran |
| 68 | multiscale `gof_simulate_plugin` | Surveys are simulated from one set of fitted values, 199 of them by default, where a predictive check averages over what the parameters might be (B... | `gof_simulate.pk_multiscale()`; the default the check holds; BDA3 p. 146 |
| 69 | multiscale `aic` | AIC is on every fit and nothing compares two fits: it is defined for a point estimate such as this one (BDA3 ch. 7, p. 172), and Rethinking gives t... | the anchor; the tripwire counts four lines with aic in this model's files and none compares; BDA3 p. 172, Rethinking p. 219 |
| 70 | multiscale `covariate_place` | Each formula defaults to `~1`. | the three defaults, which the check holds |
| 71 | multiscale `covariate_place` | Occupancy takes site covariates, theta those and sample covariates, detection those and replicate covariates; nothing says which part a covariate b... | `multiscale_data()`: the five refusals after `vars`; Rethinking pp. 161 and 185 |
| 72 | multiscale `design_from_kept_data` | Each design is built from the rows that hold data: the sites with a sample, the samples taken, the replicates run. | `design_kept()` and its three calls |
| 73 | multiscale `design_from_kept_data` | A function of a covariate is worked out from those rows alone, as the documentation says. | `?pk_fit_multiscale`, Covariates |
| 74 | multiscale `offset_refused` | An offset is refused in each of the three formulas, as the pattern refuses it, so effort enters with a free coefficient (Rethinking ch. 11, p. 357). | `check_terms()`, called for each of `psi`, `theta`, `p`; Rethinking p. 357 |
| 75 | multiscale `no_pooling` | A random-effect term is refused and each fit stands alone (Rethinking ch. 13, p. 408 and BDA3 ch. 5, p. 115). | `check_terms()`; Rethinking p. 408, BDA3 p. 115 |
| 76 | multiscale `missing_visit` | A replicate not run adds nothing to the likelihood, a sample with none was not taken, and a site with no sample is left out with a warning: sound w... | the two anchors and the warning; BDA3 p. 450 |
| 77 | multiscale `missing_covariate` | A covariate missing where there is data is refused, at each of the three levels: neither dropped nor filled within the model, which is the book's o... | `multiscale_data()`: the three `anyNA` refusals; Rethinking p. 499 |
| 78 | multiscale `visits_independent` | Neither book treats them for this model. | as occupancy's row; neither book teaches the model |
| 79 | multiscale `no_false_positive` | Nothing is detected where the species or its DNA is absent, at either scale. | `pk_sim_multiscale()`: `* z` and `* rep(a, n_replicate)` |
| 80 | multiscale `no_false_positive` | A positive from contamination is outside the model and outside both books. | `?pk_fit_multiscale`; the pattern's row |
| 81 | multiscale `sim_truth` | A simulated survey carries the values it was drawn from and both states the simulator drew; replicates not run default to 0. | the anchor: `z` and `a`; `missing = 0`, which the check holds |
| 82 | multiscale `standard_rule` | A design is standard with at least 35 sites, psi from 0.3 to 0.7, theta from 0.1 to 0.9, a chance of at least 0.8 that a site holding the species g... | the eight values, each held by the check to this row; the file's header comment |
| 83 | multiscale `standard_rule` | Simulation is how a design is shown to work (Rethinking ch. 3, p. 61), and `data-raw/multiscale_samples.R` then put four surveys at the rule's floo... | Rethinking p. 61; `research/recovery.md`: none of the four meets what a standard design is held to, the largest bias +0.0354 |
| 84 | multiscale `standard_rule` | No recovery design is such a survey. | `research/recovery.md`: the lowest site detection of a standard design is 0.84 |
| 85 | multiscale `recovery_gof_off` | Every recovery fit runs with the goodness-of-fit check off, as the pattern's do, and the check's power is measured apart. | the `every` tripwire: each line of `R/recovery-multiscale.R` that calls the fit has `nsim = 0` |
| 86 | multiscale `recovery_live` | 1,000 surveys a design, live, from the logged run's seed: many simulated data sets (BDA3 ch. 10, p. 270). | the anchor, and the seed in the logged run's table |
| 87 | multiscale `estimand_parameter` | With one sample a site the product of psi and theta is held too. | `designs$one_sample$targets` |
| 88 | multiscale `heterogeneity_case` | The goodness-of-fit check's power is measured on three scenarios, with a fourth it is not run on: its operating characteristic (BDA3 ch. 4, p. 91),... | `recovery_gof_multiscale()`: four; `research/recovery_gof.csv`: 99 simulated surveys, three ran |
| 89 | multiscale `stop_case` | What is skipped depends only on what earlier replicates showed (BDA3 ch. 18, p. 450). | `recovery_stop_multiscale()`; BDA3 p. 450 |
| 90 | multiscale `one_sample_case` | One sample a site: only the product of psi and theta is in the data. | as the question above |
| 91 | multiscale `one_sample_case` | It is recovered, and the split is where the search stopped (psi +0.043, theta -0.057), with `sites_resampled` failing on every fit. | `research/recovery.csv` and the flags: +0.043, -0.057, 1.000 |
| 92 | multiscale `theta_high_case` | DNA in nearly every sample: theta is flagged at its boundary in 0.316 of fits, which report no interval for it, so its coverage is 0.617 over all f... | `research/recovery.csv` and the flags, `theta_high` |
| 93 | multiscale `theta_high_case` | The flag is the right one for an estimate at the edge (BDA3 ch. 16, p. 412). | BDA3 p. 412, as the pattern's `boundary_limit` |
| 94 | multiscale `low_p_case` | Few replicates at low detection: psi runs +0.039 high over all fits and +0.037 among the fits with no failed check, so for most of them no check sa... | `research/recovery.csv`, `low_p`; 0.224 of its fits fail a check, so 0.776 do not |
| 95 | multiscale | One row. | the check: 1 row, 1 named |
| 96 | multiscale | A choice made in a file every model shares is read once, in the pattern file, and the check holds a setting made there to the pattern file's row. -... | the entry's eleven `pattern:` owners, held to the pattern file's rows |
| 97 | multiscale | A measured number is the logged run's unless its sentence says where else it is from: `data-raw/multiscale_samples.R`, or a measurement by hand tha... | every number of the file listed below this table with its source (reworded at round 2 and here) |
| 98 | multiscale | Each page listed was read for this file's rows, the ones the pattern file also cites among them. - Statements about the code hold at this file's co... | 30 lookups by the page's words and one by eye before the rows were written; rounds 1 and 2 opened 28 and 12 of them |
| 99 | multiscale | Move 3 of the backlog (#68) edits what several rows are anchored to, and whichever of the two pull requests merges second runs the check and reads ... | #44 moves `check_terms()`, where `offset_refused` and `no_pooling` are anchored; #49 the rule, `standard_rule`'s anchor |
| 100 | multiscale | Every page cited above, as the check enumerates them. | the check: 13 and 15 cited, 13 and 15 listed |
| 101 | pattern | **Verified:** 2026-11-25 by the check, every quote on its page and every row on its line, when the file was consolidated (#64); the verdicts are as... | the check's log |
| 102 | pattern | Six rows did, and each was changed by its issue: what a fit reports at a boundary and what the boundary check reads with covariates (#19), the stat... | the six rows the file before named: two by #19, one by #20, one by #21, two by #22 |
| 103 | pattern | **What was measured.** For an estimate that runs to the edge, BDA3 proposes a weak prior that keeps it finite. peek is maximum likelihood on purpos... | the file before: no scale brings all three within the bar; `research/recovery.md`, A penalised fit |
| 104 | pattern | Each part gives the principle first, then where the pattern stands against it. | the eleven parts |
| 105 | pattern | What the code does, and the line that does it, is in the table of choices below, by the name each part gives in backticks. | each bold verdict names its row in backticks; round 1's reader matched them |
| 106 | pattern | At a boundary neither the interval nor the standard error is a measurement, by the passage above. | the file before, same passage (BDA3 p. 412) |
| 107 | pattern | A fit with occupancy at 1 would print a standard error of 0.0009 beside an interval from nearly 0 to 1 (measured on the example in `?pk_diag_bounda... | the file before, word for word but the tense: #19 took both columns from a flagged estimate |
| 108 | pattern | So an estimate the boundary check flags keeps its value and reports neither (`se_delta`, #19): **aligned**. | `se_delta` |
| 109 | pattern | `level` is an argument, so `interval_level` **differs** only in its default. | the file before; `interval_level` |
| 110 | pattern | So the check reads every fitted value too (#19; what that was measured to catch is in `research/recovery.md`). | `boundary_reads_headline` |
| 111 | pattern | Its value is one line of arithmetic on the fitted values, and the logit of that value is linear in the fitted logits and logs, which is why a Wald ... | the file before, the same two clauses in another order |
| 112 | pattern | With one occupancy for all sites that the search ran to 1, the value is nearly 1 at every site. | the file before, word for word |
| 113 | pattern | With one occupancy for all sites the mean of the states over sites is the estimate again, so the share of surveyed sites occupied would be a new nu... | the file before |
| 114 | pattern | Neither book teaches occupancy models beyond naming them, and the model's other two assumptions, nothing detected where the species is absent and v... | the file before; the two rows named |
| 115 | pattern | *Where it stands.* No prior **differs by design** (`likelihood_no_prior`): peek is maximum likelihood on purpose (owner, 2026-11-16, #18). | `likelihood_no_prior` |
| 116 | pattern | What a weak penalty does to the hard designs was measured as that, and not made a change (below): a penalty moves every fit, so it would end an ord... | #23; the file before said nobody had measured it, which its own later section contradicted |
| 117 | pattern | *Where it stands.* **Aligned** (`two_starts`, `start_from_data`, `hessian_limit`, `se_finite`, `sample_checks`), and the pattern's own history is t... | the five rows named, each aligned; 0.049 as before |
| 118 | pattern | Neither book says anything about an optimiser's convergence code, so that one row is **outside the books** (`optimiser_code`). | `optimiser_code`, as before |
| 119 | pattern | *Where it stands.* Simulating from one set of fitted values **differs by design** (`gof_simulate_plugin`): maximum likelihood has one. | `gof_simulate_plugin` |
| 120 | pattern | Refitting each simulated survey is the parametric bootstrap, which neither book teaches: **outside the books**, with c-hat (`gof_refit`, `gof_chat`). | `gof_refit`, `gof_chat`; BDA3 p. 96, read again at round 2 |
| 121 | pattern | One statistic where the book would choose a measure for each failure that matters **differs** (`gof_statistic`), and the cost is measured: broken c... | `gof_statistic`; 0.130 rejected with closure broken, so 0.87 pass, as before |
| 122 | pattern | The cut **differs** (`gof_alpha`), and less than it first reads: what differs is one tail where the book reads two, and a word, pass, in a table wh... | the file before, word for word from 'what differs' |
| 123 | pattern | The check rejected such surveys all the same, so it reads the history and is not run where the visits look stopped (#21). | `gof_keeps_missing`: 12 of 12 |
| 124 | pattern | Five rows hold a detail worth carrying to a model that copies it: the coverage bar is a floor below the level the interval claims, by design (`bar_... | the five rows named in the sentence, each read |
| 125 | pattern | *Where it stands.* **Aligned** (`diag_with_every_fit`, `bar_among_the_rest`): nothing is dropped, and recovery reports every quantity twice, over a... | the two rows; the file before |
| 126 | pattern | The boundary check selects on the estimate itself, so on the low-detection design the bias is +0.122 over all fits and -0.027 among the rest: a rea... | `bar_among_the_rest`: +0.122 and -0.027 |
| 127 | pattern | Pass or fail against a fixed limit **differs** (`diag_pass_fail`) from the book's way of reading the one check that is a test, by its size (BDA3 ch... | the file before, word for word from 'by its size' |
| 128 | pattern | *Where it stands.* Nothing in peek says which covariate belongs on occupancy and which on detection when one could drive both, as elevation can: **... | the file before; `covariate_place` |
| 129 | pattern | Refusing an offset **differs** (`offset_refused`), and no decision about effort is recorded. | `offset_refused` |
| 130 | pattern | Refusing a missing covariate **differs** (`missing_covariate`): it avoids the two treatments the book calls unsafe and does not offer the book's ow... | the file before; `missing_covariate` |
| 131 | pattern | *Where it stands.* No pooling **differs** (`no_pooling`), and no decision not to pool is on record. | `no_pooling` |
| 132 | pattern | Within a fit, sites with the same covariates share one occupancy and one detection, and the cost of that is the heterogeneity the goodness-of-fit s... | the file before, two sentences joined |
| 133 | pattern | One row per choice, with the line of code that makes it, which the check holds: no other part of this file cites a line. | a script over each file: no line outside the table has a `file:line` |
| 134 | pattern `interval_wald_logit` | Coverage 0.942 to 0.966 on the six standard designs. | `research/recovery_designs.csv`: six standard designs of occupancy; the range is the file before's |
| 135 | pattern `estimate_at_mean` | With covariates the `estimates` row is the mean of the fitted logits carried back to a probability: for a factor a value no visit has, and not the ... | the file before: the row and the deleted sentence joined |
| 136 | pattern `gof_keeps_missing` | The check is not run where no site was visited after its first detection and some site had an occasion left, and its row and its documentation say ... | the file before, 'Since #21' moved to the end |
| 137 | pattern `bar_errors_left_out` | The logged run writes nothing if a standard design has one, and the tests assert none there, so the selection never reaches a design held to the ba... | the file before, 'Changed by #22' shortened |
| 138 | pattern `state_summed_out` | A history with no detection is absent or missed: a mixture (Rethinking ch. 12, p. 376), named for this case (Rethinking ch. 15, p. 499), with one u... | the file before; its new first clause is of line 494, read at rounds 1 and 2 |
| 139 | pattern `no_site_state` | Its interval is a Wald interval on the logit, from every coefficient; a site with no detection has none where the boundary check flags the estimate... | the file before, and 'where the fit has no covariance' from its prose |
| 140 | pattern `no_site_state` | Recovery holds it on every design against the same formula at the simulated values and against the states the simulator drew (#20). | the file before, 'Changed by #20' shortened |
| 141 | pattern `closure_case` | Closure broken on purpose: occupancy +0.273 against occupancy at a visit, with the interval holding it in 0.029 of fits; 0.1175 of fits flagged, an... | the file before: the row and the deleted sentence joined; each number a cell of the CSVs |
| 142 | pattern `heterogeneity_case` | The goodness-of-fit check's power is measured on four scenarios, 200 surveys each: 0.040 rejected where the model holds, 0.545 and 1.000 where dete... | the file before; `research/recovery_gof.csv`: 200 in each of occupancy's rows |
| 143 | pattern `falling_p_case` | Detection that falls by pass, fitted with one value, biases occupancy +0.057; a value for each pass brings every quantity inside the bar: a failure... | the file before's prose; all four rows of `falling_p_by_pass` meet the bar (round 1's reader) |
| 144 | pattern `no_pooling` | No decision not to pool is recorded: the term was refused in #3's last review round because the fit's own design read it as something else, and the... | the file before; #3's plan, decision 3 (round 2's reader) |
| 145 | pattern | Six rows were, after #18, and each was changed by its issue: what a fit reports at a boundary and what the boundary check reads with covariates (#1... | as above; the dates are the file before's |
| 146 | pattern | What a weak penalty does to the hard designs and to every standard design was measured at #23 with the wrapped package's own penalised fit (`unmark... | the file before; `research/recovery.md`, A penalised fit |
| 147 | pattern | At the three scales (sd 10, 2.5, 1.5) every standard design still meets the bar, and at sd 2.5 and 1.5 the boundary check stops firing (at sd 10 it... | `research/recovery.md`: at most 0.002, apart from `split`, 0.027 (the exception written in at round 2; the sentence stood without it on `main`) |
| 148 | pattern | Each other model's own read is a file beside this one, held by the same check. | one such file, which the check reads |
| 149 | pattern | A row there that makes one of these choices in the model's own code carries the name it has here, and a setting made in a file every model shares i... | the entry's `pattern` and its `pattern:` owners (reworded here: for each model the check reads) |
| 150 | pattern | The bodies of #11, #12, #13 and #14 hold what this review said to each model before it was built. | each body read 2026-11-25; round 1's reader read them again |
| 151 | pattern | The prose above the table cites no line of code: a row's is the only one, and the check holds it. | the same script |
| 152 | pattern | It covers occupancy: each other model's read is its own file ("The models", above). | `models` |
| 153 | CLAUDE.md | **Read against two books before it is copied** (peek#18): `research/bayesian_alignment.md` holds every choice in this pattern against *Statistical ... | the pattern file's 53 rows, each with one verdict (the check) |
| 154 | CLAUDE.md | The check (`data-raw/bayesian_alignment_check.R`, with the body it sources once a model, `data-raw/bayesian_alignment_check-model.R`) covers occupa... | `models`; the entry's `owners` and `pattern`; both reviewers of round 2 read it against the code |
| 155 | README.md | From 2026-11-25 (#69) the check reads a file for each model in its `models`, and a log has a block a model, headed `== <model>: <file> md5 <md5>`, ... | the driver's loop and its `say()` lines; the log |
| 156 | README.md | A run with `MD=` set, or of fewer models than `models` holds, writes no log, so a day's file is always of every model. | the driver's last block; shown by hand and by both code reviewers |
| 157 | README.md | The check is two files from that date, `data-raw/bayesian_alignment_check.R` (each model's settings, and the loop) and `data-raw/bayesian_alignment... | the runner prints both md5s |
| 158 | README.md | `20261125_i69_bayesian_alignment_check.txt` and `20261125_i69_bayesian_alignment_check_planted-defects.txt` were each written more than once that d... | `git log --follow` on each; true of 'through that branch's review' once the last logs are committed |
| 159 | README.md | `git log --follow` on each file has every one; the file is the last, and names the commit it ran at. - **Why they are kept.** Each is the record th... | the same |

## What the enumeration itself changed

- **The row `likelihood_no_prior`, multi-scale:** "Decided for every model: owner, 2026-11-16,
  #18" became "Decided for peek", and so left the set, which had 160 sentences before it. The
  decision is that peek is maximum likelihood; two of its models have no likelihood.
- **#97, limits, multi-scale:** "A number is the logged run's unless ..." became "A measured
  number". The file also gives the code's own values (a level of 0.95, 199 simulated surveys,
  the rule's eight), which are no run's.
- **#149, the pattern file's "The models":** "held to its row here, for every model" became
  "for each model the check reads". Three models are not read yet.

Two universal negatives were run for the first time here, and hold: no page of either book
names a tolerance or an iteration limit for an optimiser (#27 and the row `optimiser_limits`),
and no line outside either file's table cites a `file:line` (#40, #133, #151).

## Every measured number of the multi-scale file, with its source

| numbers | source | held by |
|---|---|---|
| 0.000, 0.020, 0.045, 1.000, 0.316, 0.617, 0.902, 0.943, +0.000, +0.003, +0.004, +0.008, +0.037, +0.039, +0.043, -0.057 | the logged run, multi-scale's rows of `research/recovery*.csv` | the check, to a cell at that precision; both rounds' readers, to the design and quantity its sentence names |
| 200 surveys, 99 simulated surveys each | the logged run, `research/recovery_gof.csv` | read |
| 0.049, "about one survey in twenty" | the logged run, occupancy's rows of `research/recovery_starts.csv`; each sentence says it is occupancy's | the check, by the pattern's rows in the pool |
| 0.808, +0.035, 35, 40 and 60 sites, 40 and 100 sites, 3 replicates | `data-raw/multiscale_samples.R`, named in each sentence; `research/recovery.md` has them | the first two by the entry's `numbers_other`; the rest read |
| 120 fits, a covariate around 30 | by hand, `research/recovery.md`, "The two starts", which the sentence cites | read |

Everything else that is a number in the file is the code's own value and is held by the check
as a setting (0.95, 199, 0, the rule's 35, 0.3, 0.7, 0.1, 0.9, 0.8 and 0.5, the sample checks'
1) or by its row's anchor (1000 iterations, `1e-12`, `0.001`, 1,000 live surveys); or is a
count of this file's own rows, written by the script that writes the table (37, 26, 11); or is
a page, a chapter, an issue or a date.

## The scripts: one fact written twice

The candidate set there is every pair of places that must agree and that nothing held equal
when round 2 began. Found by reading both entries and both files for a name or a value that
appears twice:

| the fact | its copies | held by |
|---|---|---|
| a tripwire's words | each entry's `mentions` | the check, since round 2: a name two entries share must hold the same words; planted |
| a tripwire's count | each entry's `mentions`, against that model's files | the check; the two counts differ by design and each is its model's |
| a setting's value | the code, and the row that owns it (its own file's, or the pattern's) | the check; planted for both kinds of owner |
| a row's name shared with the pattern | the model's `choices` and its `pattern` list | the check, both ways; planted three ways |
| which models are read | `models` and the entries of `reviews` | the check, both ways since round 1; planted both ways |
| a pinned count | the entry, and the file | the check, for any file name since Phase 2; planted on both files |
| the books' files and offsets | the check's `books`, and `data-raw/references_check.R`, which reads them from the check's text | that script's own guard, which fails if the line is not there |
| what the body reads from the driver | the body's header comment | nothing, so the comment no longer lists names (round 2) |
| what a failure counts | the failure's words, and five expectations of the runner | the runner: a case fails if the words change (round 2 changed both together) |
| how often each log was written | the logs' README | nothing, so the README no longer counts (round 1) |
