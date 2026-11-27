# Findings — Read removal against Statistical Rethinking and BDA3 (#52)

## Issue context

**If we do it:** every choice in `pk_fit_removal()` and `pk_sim_removal()` has a row and a verdict in `research/bayesian_alignment_removal.md`, and `data-raw/bayesian_alignment_check.R` holds them. **If we never do:** the review covers the pattern through occupancy only, and removal's own choices (a conditional likelihood, an interval on another scale, a check with one degree of freedom) are unread against the two books.

## Problem

#18 read the pattern against *Statistical Rethinking* and *Bayesian Data Analysis* on single-season occupancy, and wrote a paragraph for removal that #12 was built to. #12 put the review of the model itself in its own issue, as #39 does for multi-scale occupancy. The check's `models` vector is still `"occupancy"`, so it asks nothing of the new functions.

Four things #12 measured that the review should read (`research/recovery.md`, "Removal"):

- **The likelihood conditions on each site's total catch.** Abundance at each site as a parameter beside p, the plan the gate first approved, measured p 0.447 where the truth is 0.4 at any number of sites: one parameter per site. The conditional likelihood is the part of the multinomial removal model that carries p, and abundance is the catch over the chance of being caught. The review should say how that sits against the books' treatment of a parameter per unit.
- **Abundance's interval is on log(N − T), with Chao's (1987) spread, widened to whole fish.** Its coverage runs above 95% (0.966, 1.000, 0.973 on the standard designs), and at four passes and p 0.7 it holds the truth at nearly every site, since it cannot be narrower than a fish. `interval_wald_logit`'s row is for a probability; this one has none yet.
- **The goodness-of-fit check has one degree of freedom at three passes and none at two.** It is not run at two passes, and at three it rejects 0.115 of surveys where p falls by pass and 0.180 where p differs among sites. The review's row for occupancy's statistic says one statistic is chosen where the book picks a measure for each aspect of the data that matters.
- **Every fit counts.** At two passes and p 0.2, 0.130 of fits have a catch that did not fall, put abundance without bound and are flagged; their mean dominates the design's bias (`bar_among_the_rest`).

## Proposed Solution

Add `removal` to `models` in `data-raw/bayesian_alignment_check.R`, write the rows it then demands (every default of both exported functions, each line of the model's files a row's word matches), and re-run the check with its planted defects.

## Decisions

- The review of this model is its own issue, not part of #12's pull request (#12's plan gate, 2026-11-21, decision 16).

- **Its own pull request, after #69's** (owner, 2026-11-25, #69's gate): split from backlog move 4, which carries #64 and #39. It follows the shape #39 sets.
- **One research file per model** (owner, 2026-11-25, #69's gate): this read is `research/bayesian_alignment_removal.md`, beside the pattern file, and the check runs once per model's file.

Relates to #12, #18, #39, #69

## Phase 1: the denominator, shown red (2026-11-26)

`removal` was added to `models` with an entry that owns nothing, and
`research/bayesian_alignment_removal.md` written as a stub of the headings the check reads.
`Rscript data-raw/bayesian_alignment_check.R removal` at `8720cc9` with those two changes in the
working tree: exit 1, 27 problems.

- **The settings: 20, as expected**, each "and no row owns it": the 10 of removal's own files
  (`pk_fit_removal(level)`, `pk_fit_removal(nsim)`, six of `recovery_rule_removal`,
  `sites_with_catch`, `catch_declines`) and the 10 of shared files (`pk_diag_boundary(distance)`,
  `pk_diag_gof(nsim)`, `pk_diag_gof(alpha)`, two of `recovery_bar`, `optimiser`, `hessian`,
  `standard_errors`, `boundary`, `gof`).
- **One tripwire:** the pattern's `aic` counts 2 lines of removal's own file, so removal's entry
  must carry `aic` under the pattern's name, in the pattern's words (4 lines over all its files).
- **Six from the stub itself:** no page of either book cited (2), no line of pages read for
  either (2), "- BDA3:" read as a stray line under the pages (its 3 is a number), and no number
  to three or more decimals.

The run, whole:

```
bayesian_alignment_check 2026-11-26T22:35:52Z
commit 8720cc91488d10215bf4ea91fb9fd490dcd65cfb; models removal of occupancy, multiscale, removal
the working tree is NOT as committed:  M data-raw/bayesian_alignment_check.R ?? research/bayesian_alignment_removal.md 
R version 4.5.2 (2025-10-31); pdftotext version 26.04.0
== removal: research/bayesian_alignment_removal.md md5 076551c4d684e4f91a828f1d47c442ad
quotes: 0 checked in research/bayesian_alignment_removal.md
FAIL under "## The pages read" a line is neither a list of pages nor free of numbers and headings, so no check would read it: - BDA3:
FAIL no page of Rethinking is cited: the page check read nothing
FAIL The pages read: 0 lines for Rethinking, not one
pages: Rethinking 0 cited, 0 listed
FAIL no page of BDA3 is cited: the page check read nothing
FAIL The pages read: 0 lines for BDA3, not one
pages: BDA3 0 cited, 0 listed
pages: 0 citations read; the chapter of 0 pages held to the running head
FAIL no number to three or more decimals was found: the number check read nothing
numbers: 0 written to three or more decimals
The choices: 0 rows for 0; 
FAIL the pattern's choice aic: 2 lines of this model's own files match /aic/, and its row was written against none of them: R/pk_fit_removal.R: loglik = core$loglik, aic = core$aic, ;; R/pk_fit_removal.R: vcov = v, loglik = loglik, aic = -2 * loglik + 2,
FAIL the code has the setting pk_diag_boundary(distance) (0.01) and no row owns it
FAIL the code has the setting pk_diag_gof(nsim) (199) and no row owns it
FAIL the code has the setting pk_diag_gof(alpha) (0.05) and no row owns it
FAIL the code has the setting pk_fit_removal(level) (0.95) and no row owns it
FAIL the code has the setting pk_fit_removal(nsim) (199) and no row owns it
FAIL the code has the setting recovery_bar[bias] (0.02) and no row owns it
FAIL the code has the setting recovery_bar[coverage] (0.9) and no row owns it
FAIL the code has the setting recovery_rule_removal[sites] (30) and no row owns it
FAIL the code has the setting recovery_rule_removal[catch] (30) and no row owns it
FAIL the code has the setting recovery_rule_removal[passes_low] (3) and no row owns it
FAIL the code has the setting recovery_rule_removal[passes_high] (4) and no row owns it
FAIL the code has the setting recovery_rule_removal[p_low] (0.4) and no row owns it
FAIL the code has the setting recovery_rule_removal[p_high] (0.7) and no row owns it
FAIL the code has the setting check: optimiser (`optimiser`) and no row owns it
FAIL the code has the setting check: hessian (`hessian`) and no row owns it
FAIL the code has the setting check: standard_errors (`standard_errors`) and no row owns it
FAIL the code has the setting check: boundary (`boundary`) and no row owns it
FAIL the code has the setting check: sites_with_catch (`sites_with_catch`) and no row owns it
FAIL the code has the setting check: catch_declines (`catch_declines`) and no row owns it
FAIL the code has the setting check: gof (`gof`) and no row owns it
settings: 20 asked of the package, each owned by a row
What should change: 0 rows, 0 named
FAILED: 27 problems
no log written: not every model in `models` was run
```

## Phase 2: the passages, each on its page (2026-11-26)

How they were found: `cred::crd_pdf_ext_txt()` on each PDF, one row a PDF page, ligatures
spelled out, the printed page the PDF's less 16 (Rethinking) and less 10 (BDA3); BDA3 p. 146
checked against the page the multi-scale file quotes. A word family is a regular expression
searched over every page of both books, case ignored, with a page's lines joined so that a
phrase split by a line break is found. Each page below was read, not only matched.

### A parameter per site, and conditioning it away

Searched: `incidental` (10 pages of BDA3, each the adverb "incidentally" or "incidental" in
another sense; none of Rethinking); `nuisance` (BDA3 pp. 63, 64, 66, 146, 428, 523 and the
contents, references and index; none of Rethinking); `conditional likelihood|marginal
likelihood|profile likelihood` (BDA3: a marginal likelihood over group-level parameters, pp.
116 to 132, 314 to 317, and others; "conditional likelihood" only at p. 539, of predictors
given a class; none in the sense of conditioning on a statistic); `Neyman|Scott` (no Neyman
and Scott 1948 in either book); `parameters? (increas|grow)|number of parameters
increas|increasing with (the )?sample` (BDA3 pp. 89, 174; Rethinking pp. 40, 268, on
computation).

- **BDA3 ch. 4, p. 89**, "Number of parameters increasing with sample size", among the
  counterexamples to the large-sample theorems: where the number of parameters grows with the
  data the results for a fixed model "do not apply"; "sometimes a parameter is assigned for
  each sampling unit in a study", and those parameters "generally cannot be estimated
  consistently unless the amount of data collected from each sampling unit increases along
  with the number of units". It says this of the unit's own parameter, and says nothing of a
  shared parameter estimated beside them. The same page, above it: an underidentified model,
  where the likelihood is equal for a range of values (the page the pattern cites for it).
- **BDA3 ch. 3, p. 63**: the book's way with a parameter that is needed and not of interest, a
  nuisance parameter, is to integrate the joint posterior over it; **p. 64** gives the integral
  (3.1) and says it is rarely evaluated explicitly.
- **BDA3 ch. 7, p. 174**: hierarchical and mixture structures "in which the number of
  parameters increases with sample size and where point estimates often do not make sense",
  said of information criteria.
- Neither book has a likelihood conditioned on a statistic to remove a parameter: the family
  above found none.

### One p for every site, N for each, and a population size as a parameter

Searched: `capture|recapture` (BDA3 p. 233 is the one page in the sampling sense);
`population size|size of the population|unknown N\b|number of (fish|animals)` (Rethinking's
are the islands of ch. 9 and the tools data of ch. 11; BDA3's below);
`removal|depletion|electrofish|catchab` (no page of either book);
`binomial.{0,40}unknown|unknown.{0,30}binomial` (BDA3 pp. 80, 81, 136).

- **BDA3 ch. 3, p. 80**, exercise 6, "Binomial with unknown probability and sample size":
  counts modelled as binomial with both N and the probability unknown; "Defining a convenient
  family of prior distributions on (N, theta) is difficult, partly because of the discreteness
  of N"; Raftery (1988) gives N a Poisson distribution with unknown mean. This is the
  structure of `unmarked::multinomPois()`, whose p is peek's by construction
  (`research/recovery.md`).
- **BDA3 ch. 8, p. 233**, exercise 11, capture-recapture: N the number of fish in a pond, to
  be given a posterior distribution from a noninformative prior.
- No removal or depletion model in either book.

Searched for pooling: `complete pooling|no pooling|partial pooling` (Rethinking pp. 408 to 419
and others; BDA3 pp. 115 to 129, 178 to 184, 381).

- **Rethinking ch. 13, p. 408**: complete pooling is "the same as estimating a common
  intercept for all ponds", "equivalent to assuming that the variation among ponds is zero";
  no pooling assumes "each pond tells us nothing about any other pond" (the sentence the
  pattern quotes). **p. 409**: partial pooling gives estimates less underfit than the grand mean
  and less overfit than no pooling, most where a cluster has little data.
- **BDA3 ch. 5, p. 115**: "we are not forced to choose between complete pooling and none at
  all" (the pattern's quote); no pooling is an infinite prior variance and complete pooling a
  zero one.

### Abundance: computed from p, its standard error, its interval

Searched: `delta method` (BDA3 p. 99 and the index); `conservative` (25 pages, none on an
interval's coverage); `discrete parameter|integer.valued|whole number` (Rethinking pp. 278,
324, 516, 517, 536; BDA3 pp. 8, 347, 587, 588: none gives an interval for a whole number, and
no sentence in the file says the books lack one).

- **BDA3 ch. 8, p. 201**: two kinds of estimand, finite-population quantities and
  superpopulation quantities; "It is usually convenient to divide our analysis and computation
  into two steps": inference for the parameters, then for the unobserved values given them.
  **p. 202**: where a large fraction of the potential observations are observed,
  finite-population inferences are more robust to model assumptions than superpopulation
  inferences. A site's abundance is its catch plus the fish missed, a finite-population
  quantity, and peek's two steps are these.
- **BDA3 ch. 4, p. 99**, exercise 3: the posterior of "any estimand", there a ratio of two
  coefficients, approximated by a normal fitted at its mode and curvature, "sometimes called
  the 'delta method'".
- **BDA3 ch. 4, p. 84**: the normal approximation at the mode with the observed information;
  its example approximates on (mu, log sigma), "which has the virtue of restricting sigma to
  positive values". **p. 90**: where the true value is on the boundary the normal distribution
  "will not necessarily be appropriate, even in the limit". **p. 91**: for a parameter
  constrained to be positive the approximation admits negative values at any finite sample;
  and frequency evaluation, a method's "operating characteristics" over repeated samples.
  **p. 92**: a confidence region includes the truth "at least" its level of the time.
- **Rethinking ch. 2, p. 44**: the quadratic approximation with a uniform prior "is often
  equivalent to a maximum likelihood estimate (MLE) and its standard error". **ch. 3, p. 56**:
  95% is hard to defend "outside of pleas to convention".

### The search, and a catch that did not fall

- **BDA3 ch. 13, p. 311**: to make sure a mode found is the only important one, "sometimes one
  must run a mode-finding algorithm several times from different starting points" (the page
  ends mid-sentence; the pattern quotes its other clause). **p. 312**: "A variety of numerical
  methods exist for solving optimization problems and any of these, in principle, can be
  applied"; reasonable bounds on the parameters; "The derivatives can be determined
  analytically or numerically". **p. 313**: a mode on the boundary; "If the posterior is
  asymmetric, however, the mode can be a poor point estimate".
- **BDA3 ch. 10, p. 261**: compute with logarithms of densities to avoid overflow and underflow.
- **BDA3 ch. 16, p. 412**: under complete separation the software gave a finite coefficient,
  "but that number and its standard error are essentially meaningless, being a function of how
  long the iterative fitting procedure goes before giving up. The maximum likelihood estimate
  ... is" minus infinity. Not confirmed on this page for this read: that it advises a weak
  prior there (the multi-scale file says so); no sentence of removal's file says it.
- **BDA3 ch. 4, p. 89**: underidentified, where the likelihood is equal over a range of values.
- **From the code and the logged run, not a book:** `removal_core()` writes `code = 0L` as a
  literal (`stats::optimize()` returns no code), and `pk_diag_convergence()` passes
  `optimiser` when the code is 0. In `research/recovery_flags.csv` the share of fits failing
  `optimiser` at `two_pass_low_p` is 0 of 2,000, where 0.1295 ended at the lower edge of the
  interval searched and fail `catch_declines`, `boundary: p` and `hessian`. A model with no
  optimiser says so in `convergence$none` and its rows are not run (`R/pk_diag_convergence.R`).

### Goodness of fit, what the data may hold, AIC, the rule

- **BDA3 ch. 6, p. 146**: "A point estimate for theta must be substituted to compute a p-value
  in classical statistics"; the sample variance "does not make a good test statistic because it
  is a sufficient statistic of the model" (the multi-scale file's quote).
- **BDA3 ch. 18, p. 450**: missing at random, where the mechanism "is permitted to depend on"
  observed values; ignorable with distinct parameters. **ch. 8, p. 202**: predicting data as
  observed "depends also on the data collection mechanism".
- **BDA3 ch. 7, p. 172**: AIC is minus twice the log density at the maximum likelihood
  estimate plus twice k, the parameters fitted. **Rethinking ch. 7, p. 219**: "AIC is of mainly
  historical interest now", reliable under three conditions (flat priors, a posterior near
  Gaussian, a sample much greater than the number of parameters).
- **Rethinking ch. 3, p. 61**: simulating a model's implied observations, for model design
  among four reasons. **BDA3 ch. 10, p. 270**: pick a true value, simulate fake data, compare
  the inference with the truth, by the coverage of intervals. **Rethinking ch. 6, p. 161**:
  selection alone induces a correlation among what was selected on.
- `closed population|closure assumption|\bclosure\b`: no page of either book. With
  `removal|depletion|electrofish|catchab` above, the model's own assumptions are in neither.

### What the read found to file (drafts in Phase 5)

1. The `optimiser` row passes on a removal fit without reading anything: a `should change`.
2. p that differs among sites: complete pooling of p is measured only by the check's power
   (0.180 rejected); no recovery design measures what abundance does there; and the statistic
   sums the sites away. A question, as #81 is for multi-scale.
3. A site with fewer passes than the others is refused (`anyNA`), where data missing at random
   leave a likelihood; and no design stops on what earlier passes caught. A question, beside #38.

## The Plan review, folded (2026-11-26)

The review (`review-plan.md`) returned while Phase 3 was being written: no blocker. Each
finding was probed before it was taken.

| finding | probe | what was done |
|---|---|---|
| Acceptance 1: the runner will print 118 defects from 123 runs, not 119 | the last log has 120 `as expected` lines, 4 of them clean, and ends "116 defects" | taken: Phase 4 expects 118 defects, 123 runs |
| Acceptance 2: 0.447 passes the number check on a cell of occupancy's | `research/recovery_states.csv`, occupancy `falling_p`, mean 0.44699 | taken: the entry names it in `numbers_other` all the same, with its producer, and its comment says the pool would pass it unnamed; the sentence list of Phase 6 holds each number to its own cell |
| Acceptance 3: a `pattern:` owner is not checked to be a shared-file setting | the body's own comment | read by hand: the 10 so owned are the three defaults of `pk_diag_gof()` and `pk_diag_boundary()`, the two of `recovery_bar`, and five checks made in `R/pk_diag_convergence.R`, `R/pk_diag_boundary.R` and `R/pk_diag_gof.R` |
| Acceptance 4: the "nothing moved" diff leaves out `data-raw/recovery_run.R` | `recovery_sources$removal` lists it | taken: Phase 6's pathspec has it |
| Acceptance 5: predict Phase 1's FAIL lines | the run had 27; the review predicted 26 and missed the stub's "- BDA3:" line | already run and recorded |
| Ordering 1: a `should change` row needs its issue before Phase 3's check | the body requires "Issue #N" | the three issues were filed before the rows were written (#95, #96, #97) |
| Ordering 2: fold the review before Phase 3 | | folded during Phase 3, before its commit |
| Ordering 3: between Phase 1 and Phase 4 the runner stops part-way | its two `models` strings | neither it nor the full check is run or logged in between |
| Gap 1: the runner beyond the two strings | read at Phase 4 | Phase 4 passes the model as a parameter and names each case for its model |
| Gap 2: what else holds the pattern's count | grep for 53 and fifty | "Fifty-three" in the pattern file and the README's 53 changed; the two new rows are `aligned`, so the sentences that count `differs`, decisions and `outside the books` stand; the header says two rows were added |
| Gap 3: what `bar_count` must get right | `R/recovery.R` lines 34, 56, 57; `R/recovery-richness.R` | the row says mean error over mean truth, the same coverage floor, and that richness is held to it too; lines 56 and 57 are second anchors. The line of `R/fit-object.R` that takes an interval from an estimate computed from a flagged parameter gets a row of its own, `interval_follows_parameter`: the pattern file gains two rows, not one |
| Gap 4: choices the list would not cover | each read in the code | rows added: `whole_fish` (whole numbers to `1e-8`, one site taken), `recovery_false_alarm`, `hard_case_measured`. Said in rows already there: the warnings kept (`optimiser_code_fixed`), the variance only from a finite positive Hessian (`hessian_from_score`, `abundance_no_catch`), the note's per-site count beside the pooled check (`sample_checks`), the third reason the check is not run (`gof_not_run`), the simulation drawing totals anew (`gof_simulate_plugin`), the simulator taking one pass (`passes_needed`) and p by pass only (`heterogeneity_case`), N's truth as the site's own draw with both lines anchored (`estimand_parameter`) |
| Gap 5: the word family missed BDA3 p. 80 | | found in Phase 2 by `binomial.{0,40}unknown` |
| Gap 6: "p 0.447" is read as a page | | the file writes "a p of" throughout; the check read 67 citations and none in another form |
| Gap 7: the stub entry omitted `numbers_other` | | it had it |
| Gap 8: lines that repeat cannot be anchors | | every anchor was asserted to be one line, once, when the entry was built |
| Assumption 1: `missing_visit` differs from the pattern's | | its row says so, and its verdict is `differs` |
| Assumption 2: `falling_p_case` is in two places | | both lines are anchors |
| Scope: removal's `every`, `mentions` and `tiny_fit` are never shown red on removal | | the pull request says so |

## Phase 3: the file, the entry, the pattern's rows (2026-11-26)

- `research/bayesian_alignment_removal.md`: 34 rows, 17 under the pattern's names and 17 its
  own: aligned 21, differs 3, differs by design 4, no bearing 4, outside the books 1, should
  change 1. Four quotes, 67 page citations over 6 pages of Rethinking and 21 of BDA3, 11
  numbers to three or more decimals. The plan expected about 30 rows.
- The entry: 34 choices, each anchor pulled from the code's own lines by a script that
  asserted it is one whole line, once; 20 owners; the two tripwires in the pattern's words;
  `every` for `recovery_gof_off`.
- The pattern file: 55 rows from 53 (`bar_count`, `interval_follows_parameter`, both
  aligned), 120 page citations from 118, the same 15 and 24 pages.
- `Rscript data-raw/bayesian_alignment_check.R <model>`, each of the three: PASS; removal's
  run says `settings: 20`.
- Three issues filed before the rows named them: #95 (the `optimiser` row, `should change`),
  #96 (p that differs among sites), #97 (a site with fewer passes), each on the track.

## Phase 4: the planted defects (2026-11-26)

What changed in `data-raw/bayesian_alignment_mutate.py`: the two cases that edit `models` read
the vector from the script, where it was typed in each; the run of a model's own file and of
its two pins is made for every model beside the pattern, the model passed to each helper; the
cases that plant in multi-scale's entry and code stay on multi-scale, behind an assertion that
it is the first model beside the pattern.

**Expected, written before the run:** 123 runs, 5 of them clean (the fixture, the fixture in
the worktree, another model's export in the worktree, multi-scale's own file, removal's own
file) and 118 defects, each failing as expected: 116 as before and removal's two pins. 68
failures the check can report (64 `bad()` calls and 4 reasons a quote fails), 66 seen red and
2 excused, since neither file of the check's code gained or lost a `bad()` call. The three
cases that named "the second model" are named for their model now, and the case of an entry
`models` does not name prints two FAIL lines, one for each of the two entries left out.

**The run** (2026-11-26, 22:52:48Z to 22:59:14Z, from the tree as committed at `7824d7d`, to a
scratch file; the logged run is Phase 6's): 123 `as expected` lines and no other, "118 defects,
118 failed as expected; ALL AS EXPECTED", "failures the check can report: 68 (64 `bad()` calls
and 4 reasons a quote fails); 66 seen red in a case", the two not seen red the two excused.
Each count as written above. 6 minutes 26 seconds on the M1 Max, against 3 minutes 20 seconds
for 120 runs at #69: the machine's load was not read, so the difference is not attributed.

## Phase 5: the places that name the read (2026-11-26)

- `research/README.md`: a row for the new file; the pattern file's row says 55 choices.
- `CLAUDE.md`: the check covers occupancy, multi-scale occupancy and removal.
- `research_check.sh`: the removal file has 2,826 prose words, under its line of 3,000 (OK);
  the pattern file 4,676, flagged for words as it was before this branch (4,660; its floor was
  recorded when #64 closed), 16 more for the two rows' mentions in its header; the multi-scale
  file 2,512.
- `lintr::lint()` on `data-raw/bayesian_alignment_check.R`: 0 lints on the branch and 0 on
  `origin/main`, in a worktree.

## The branch review, round 1 (2026-11-26)

Two reviewers, spawned 23:01:44Z at `8265083`: `review-round1.md` (the scripts, and each row
against the code) and `review-round1b.md` (each sentence against its page, the numbers, the
counts, the three issues). Nine findings, every one a sentence of a research file; the scripts
clean, and the runner run again in a clone with the Phase 4 counts. Each was reproduced or read
before it was fixed.

| round | finding | probe | fix |
|---|---|---|---|
| 1 | "three checks fail" where the catch did not fall is one design's result: `hessian` passes once the catch is large | 50 sites of (20, 25, 30): `boundary` and `catch_declines` fail and `hessian` passes; 48 sites: all three; ten sites of (5, 5, 5) end at a logit of -16.3, not the edge | the row and both prose counts name the two checks that fail on every such fit, say `hessian` failed too on each such fit of the two-pass design, and give the large survey; "runs toward" the edge; the `optimiser_code_fixed` prose says all three convergence rows pass on such a survey, and #95's body gains it |
| 1 | the note of `catch_declines` counts sites that caught as many on the last pass as on the first, not sites whose catch did not fall | a site of (5, 9, 0, 5) is counted and one of (5, 0, 9, 4) is not | the row says what the code counts |
| 1 | `interval_follows_parameter` reads as true of every fit with no design | overlap and richness fits have `designs = list()` | scoped to a fit that has a parameter with a design, with the other case said |
| 1b | BDA3 p. 80: "a model for the sites together", and "says why it is awkward" | the exercise has one N; what is called difficult is the prior | the first cut, the second reworded |
| 1b | BDA3 p. 312's bounds are for starting points, not for a search | the page, read again | cut from the principle and the row; the row says the bounds are the fit's own |
| 1b | the pattern file's quote from Rethinking p. 408 is the no-pooling sentence, not the ground between | the pattern file, line 332 | the sentence says which page says which |
| 1b | "its closed population" rests on one word | both exercises sample one population more than once | the bullet claims the removal model only, and says each book has a population of unknown size sampled more than once |
| 1b | "three failed checks" is short where `standard_errors` fails too (0.0115) | the flags | as the first row |
| 1b | two headings name chapters their sections do not cite, or omit one | the headings | each heading names the chapters its section cites |

Also taken from round 1b's note: Rethinking ch. 11, p. 365 derives the multinomial as Poisson
counts given their total ("a conditional probability"), which is the identity behind the
sentence on `unmarked::multinomPois()`. The page was read and is cited. So the note under Phase
2 above, that neither book has a likelihood conditioned on a statistic, was wrong as written:
Rethinking has this conditioning, though not as a way to remove a parameter, and the research
file never said it. And from my own read while the reviewers ran: BDA3 p. 90 is of a true value
on the boundary, so `abundance_no_catch` says "where the true value may be at the edge".
Removal's page citations are 67 still (one sentence lost a citation of Rethinking p. 408 and one
gained p. 365), over 7 pages of Rethinking now and 21 of BDA3.

## The branch review, round 2 (2026-11-26)

One reviewer, spawned 23:19:00Z at `0262b2e`, set on round 1's fixes first
(`review-round2.md`). Three findings, two inside round 1's fixes, so from here only an
enumeration ends the loop.

| finding | inside a fix? | probe | fix |
|---|---|---|---|
| "`hessian` fails while the catch is small and passes on a large one", "the curvature at the edge grows with the catch", "on a large survey ... all three convergence rows pass", and the same in #95 | yes | the reviewer's table: 1,000 sites of (50, 50, 50) fail `hessian`; what it reads is not the size of the catch. My own run had tried one survey, whose catch rises at every site | cut back to what was run, with no account of why: the same share of the two-pass design's fits fails `hessian` (the CSV's cell), and the survey of 50 sites that each caught 20, 25 and 30 passes it and all three convergence rows; #95's body the same |
| "0.130 of the two-pass design's ended at the edge of the interval searched", and #95 | no (a third copy of a clause the fix changed in two places) | ten sites of (5, 5, 5) end at a logit of -16.3 (my run in round 1); the reviewer counts 43 of the 259 such fits short of the edge | the row says the share is of fits whose catch did not fall; #95's body the same, and its option 2 says such a row would not see every such fit |
| "Each book has a population of unknown size sampled more than once" | yes | Rethinking pp. 545 to 546, which I opened while round 2 ran: pelts trapped from a hare population, a new size each year, one count a year | the sentence is cut. The page says something the read can use, and `passes_needed` cites it for that: no better than relative estimates "unless we have a good way to know p" (Rethinking ch. 16, p. 546) |

Two statements in these notes were wrong and are corrected here, not above: under Phase 2,
"0.1295 ended at the lower edge of the interval searched" (0.1295 is the share whose catch did
not fall; not all of them reach the edge); and under round 1, the fix's own words "`hessian`
passes once the catch is large".

What round 2 held: `catch_declines` and `boundary` fail on every one of 3,600 surveys whose
pooled catch did not fall, 224 of them ties, with no standard error or interval for p or any
abundance; the reworded page sentences; the pattern's `interval_follows_parameter`; the check
on each model and the runner, in clones. Removal's file now makes 68 page citations, over 8
pages of Rethinking and 21 of BDA3.

**The mechanism, as round 2's findings show it:** a sentence written from another sentence
about the fact, and not from the thing. Round 1's finding said the curvature "grows with the
fish" and gave one example; the fix repeated the account and the example, and ran nothing
else. Round 1b said "sampled more than once" of BDA3's exercises; the fix said it of each
book without opening Rethinking. The clause "ended at the edge" was changed where the finding
pointed and left in its third copy. It is the mechanism #69's review named.

## The enumeration (2026-11-26)

`planning/active/review-enumeration.md`, written by `planning/active/enumeration/sentences_list.py`
(every unit of every line the branch adds to the two research files, the research README and
`CLAUDE.md`: 166, of them 108 sentences, 14 headings and 34 rows of the removal file) and
`enumeration_write.py` (what each rests on; it stops unless every unit has an entry and every
entry is used, and counts what can be counted). Five sentences were tightened while it was
made, committed before it: the standard error "is the delta method" (it has two parts), "one
maximum" (at most one), BDA3 p. 90 said of a value and not the true value, "says less than its
level claims", and "the book's case exactly".

Two stops of the script on its first runs, each its own fault and not the file's: it read
the units from the commit while five edits were uncommitted, and its count of the chapters a
section cites did not read a quotation's page.

## The branch review, round 3 (2026-11-26)

One reviewer, spawned 23:37:53Z at `b76d17d`, asked for the mechanism and to break the
enumeration (`review-round3.md`). Six findings. Its mechanism: an entry of the enumeration that
rests on prose about the code (a comment, a reason a function returns, the help page,
`research/recovery.md`) rests on what the research file was written from. It listed every
such unit and ran each; two failed.

| finding | where | probe | fix |
|---|---|---|---|
| "the fit reproduces the mean pass of capture" and "with two passes the fit matches the catch exactly" hold only where the likelihood has a maximum inside 0 and 1; the `gof` row gives that reason to every two-pass fit | outside round 2's fixes; the code's own reason is false there | 50 sites of (4, 6): observed 200 and 300, expected 250 and 250, the row "not run: with two passes the model fits the catch on each pass exactly" | the sentences scoped; a 35th row, `gof_reason_two_passes`, `should change`, #98 filed for the code, the help page, the article and `research/recovery.md`; `gof_not_run` anchored on the test of the catch |
| "never narrower than a fish" | a clause older than the sentence round 2's commit changed | 20 passes at a p of 0.95, 40 fish: 30 of 30 intervals of width 0 | cut; #99 filed for the article's and `research/recovery.md`'s sentence |
| "It fits nothing new" | made untrue by round 1's fix | the file reports a fit of 50 sites | the bullet gives the two fits made for the read as the lines that make them, and the header's Produced by names them |
| the enumeration credited one reading to every page a row cites, Rethinking p. 546 among them | the enumeration | p. 546 was cited after Phase 2 and round 1b | pages are credited page by page from two sets the script holds to the file's lists |
| the splitter merged two sentences that open with "peek" | the enumeration | two units | the splitter ends a sentence before that word; each has an entry |
| "each named below" was true of three of the five tightened sentences | the enumeration's head | the entries | each of the five says so in the same words, and the script counts five |

After the fixes: 35 rows (17 and 18; aligned 21, differs 3, differs by design 4, no bearing 4,
outside the books 1, should change 2), 68 page citations, the check passing; the enumeration
177 units. One more sentence was found false by the regenerated list and fixed: the prototype's
p was "the one number here from outside the logged run", and the file now has the two fits'
catches too.

Two of my own scripted edits in this round did not land at first and were caught by their
assertions or by reading the result: the units were read from the commit before the edits were
committed, and a replacement in the enumeration's head matched text wrapped another way.

## The branch review, round 4, and how the loop ended (2026-11-27)

One reviewer, spawned 00:08:09Z at `1321759`, on round 3's fixes and the repaired enumeration
(`review-round4.md`). Four findings, all small; no verdict wrong.

| finding | where | probe | fix |
|---|---|---|---|
| "every two-pass fit is told" the two-pass reason: only a fit whose check is asked for, since `pk_diag_gof()` reads `nsim` first | inside round 3's fix; in the row, In brief, What should change, and #98 | my own run of eight cases while round 4 worked (two passes with a catch that fell, rose, tied, with none, and with `nsim = 0`; three passes that rose, fell, and with `nsim = 0`): the two-pass reason at `nsim = 19` whatever the catch did, "not run (nsim = 0)" with the check off | each sentence scoped to a fit whose check is asked for; #98's body the same |
| the enumeration's one string credited round 1's reader and round 3's with every row | the enumeration | three rows were rewritten after both | the script reads from git which rows stand as round 1 read them (26), and stops on a changed row (9) with no note of who tested it as it stands |
| the enumeration's head said round 3 "ran each" and that one class was left on prose; six entries still named prose; #98 and #99 were not listed as outside the set | the enumeration | the entries | each of the six names what was run or read; the head says the three things that cannot be run; the five issues are listed |
| "Each page listed was read for this file's rows": Rethinking p. 365 is cited by no row | outside the fixes | the file | "for this file" |

Also taken: the file's date is UTC's, 2026-11-27.

**How the loop ended: by the enumeration, after round 4.** Round 2 found defects inside
round 1's fixes, so only an enumeration could end it. Round 3 broke its first form and named
what it had accepted (prose about the code as evidence); round 4 found one more sentence of
the research file, the kind the mechanism predicts, and otherwise only faults in the list's
account of itself. As it stands: 177 units, every one with an entry; the rows credited from
git; the entries that can be run, run by a reader or by me; three things said to rest on what
cannot be run. No fifth reader was spawned on round 4's fixes: they are four sentences scoped
by one clause that I ran across eight cases before the finding arrived, and the list's own
text. That is a decision, said in the pull request, and the owner can ask for the reader.

The spend: seven agents for this issue, the Plan review and six readers over four rounds
(two in round 1), past the usual five. What the extra ones found: round 1b, six sentences
past their page; round 2, two defects inside round 1's fixes; round 3, a defect in the
package (#98) and a false statement in the article (#99); round 4, the `nsim` scope.

| round | findings | fixed | accepted | inside the previous fix? |
|---|---|---|---|---|
| 1 and 1b | 9 | 9 | 0 | - |
| 2 | 3 | 3 | 0 | yes, 2 |
| 3 | 6 | 6 | 0 | yes, 3 in the enumeration and 1 in a sentence a fix made untrue |
| 4 | 4 | 4 | 0 | yes, 1 in the research file and 2 in the enumeration |

## Phase 6: the logged runs (2026-11-27)

- `origin/main` did not move while the branch was built (0 commits ahead at each fetch).
- `git diff --stat origin/main...HEAD -- R tests data-raw/recovery_run.R`: nothing. The diff
  outside `planning/` is `CLAUDE.md`, the two scripts, the two logs, `research/README.md` and
  the two research files. So no logged recovery run and no mutation table are owed.
- **The check**, all three models, from the tree as committed at `d2b003a`, 00:28:35Z: PASS.
  Occupancy 55 rows, 25 quotes, 120 citations, 24 settings; multi-scale 37, 4, 59, 29; removal
  35 rows (aligned 21, differs 3, differs by design 4, no bearing 4, outside the books 1,
  should change 2), 4 quotes, 68 citations, 11 numbers, 20 settings.
  `data-raw/logs/bayesian_alignment/20261127_i52_bayesian_alignment_check.txt`.
- **The planted defects**, from the tree as committed at `793758d`, 00:29:00Z to 00:32:51Z (3
  minutes 51 seconds on the M1 Max): 123 runs, "118 defects, 118 failed as expected; ALL AS
  EXPECTED", 66 of the 68 failures the check can report seen red and the two excused. The
  counts written before Phase 4's run. The runner was also run in clones by the readers of
  rounds 1, 2 and 4, with the same counts.
  `data-raw/logs/bayesian_alignment/20261127_i52_bayesian_alignment_check_planted-defects.txt`.
- **Each log's md5 held to its file as committed** at `ef944f8`: the three research files in
  the check's log, and the check's two scripts and the page reader in the runner's.
- The verdict: `review-verdict.md`, ended by enumeration after four rounds, reviewed at `ef944f8`.

## Errors Encountered

| Error | Resolution |
|-------|------------|
