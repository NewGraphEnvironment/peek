# Findings — Models that show they recover the truth: occupancy, removal, activity, diversity (#3)

## Issue context

The body as filed, read 2026-11-15 before the plan gate. Phase 0 narrows it to occupancy and the pattern.

**If we do it:** every estimate the package returns has been shown to recover known values on simulated surveys, and says when it cannot be trusted. That is the bar for the package going public. **If we never do:** we publish numbers we cannot vouch for.

## Problem

`wi_models.R`, `goby_occupancy.R` and `pike_occupancy.R` fit models with standard packages, but nothing shows those fits recover the truth on the designs we run, or flags the fits that should not be read.

## Proposed Solution

- **The models:**
  - single-season occupancy, with passes or cameras as visits;
  - multi-scale occupancy for eDNA (sample and PCR);
  - removal estimates for electrofishing passes (the first-user repo's issue 6);
  - activity overlap;
  - richness and coverage.

  #7's survey gives each model a provisional choice (`research/dependencies.md`), and this issue's recovery test confirms or replaces it:
  - occupancy and multi-scale occupancy: **unmarked, wrapped** (`occu()`, `goccu()`), with spOccupancy second if a spatial or multi-species model is needed. The first-user repo's `goccu_check.R` holds a product form of the multi-scale likelihood that matches `goccu()` to 1e-10, as our own alternative where many primary periods make `goccu()` slow;
  - removal: **our own**, tested against `FSA::removal()` and `unmarked::multinomPois()`;
  - activity overlap: **our own**, tested against overlap and activity. activity is unmaintained by the survey's rule, and overlap was last published in January 2024 with no repository to measure;
  - richness and coverage: **iNEXT, wrapped**. It has 2 test files, so the simulation here is the test it does not carry.

  Poisson Consulting's model-builder family (embr, jmbr, smbr, smbr2, tmbr) is a way to write our own models, not a package to wrap. It is not taken now and comes back if a model here fits nothing above.
- **A simulation for each model.** Data are drawn from known ψ and p over the designs we run. The tests assert bias and interval coverage, including the hard cases: low p, few visits, closure broken.
- **Diagnostics are returned with every fit**, never dropped: convergence, goodness of fit, a boundary estimate. A failed check is part of the result.
- **Methods are cited from the statistics store** (knowledge's `statistics` ragnar store, extended with the detection and occupancy literature).

**Names (settled in #7):** `pk_fit_<model>()`, `pk_sim_<model>()` and `pk_diag_<check>()`. A wrapped package sits in `Suggests`, and a fit object carries peek's diagnostics whatever fitted it.

**To decide at this issue's plan gate:** tables made from a fit (estimates, intervals, predictions) have no family. They can be methods on the fit object, which need no name, or functions under a new stem (`research/boundary.md`, question 5).

Works on simulated data, so it does not wait on #2. Was waiting on #7; its decisions are above and land with its pull request. Filed in the first-user repo as the first-user repo's issue 45; transferred here in #1.

Relates to the first-user repo's issue 43, the first-user repo's issue 6, the first-user repo's issue 48


## Plan review (2026-11-15)

The review is `review-plan.md`, unedited. Its claims were checked before anything was done
about them. What each came to:

| finding | checked how | what was done |
|---|---|---|
| B1: standard designs had no numbers | read the plan | Phase 3 rewritten with a rule for "the range we run" and every design's numbers, before any recovery result of this code existed |
| B2: `occu()` returns false boundary fits | reproduced: 60 x 12, psi 0.5, p 0.15, 1,000 surveys, 46 at psi > 0.99 with convergence code 0, log-likelihood a median 4.54 below a fit started from the data; 1 of those 46 was a true boundary | the fit runs from two starts and keeps the default's unless the other is better by more than 0.001; three such surveys are a test; a fourth turned up in the existing tests (`p ~ effort`, logit psi 14.6) |
| B3: bootstrap inside every fit breaks CI time | read the code as built | already an argument (`nsim`, 0 in recovery runs); the fit's documentation says it draws random numbers |
| B4: 300 replicates leave the seed deciding | arithmetic: SE of a coverage at 300 is 0.013 | 1,000 live replicates (a fit is about 10 ms); the 2,000-replicate script stops if a standard design misses the bar |
| G1, G3: what the fit object and convergence check need | read the code as built | already there: data, designs, formulas, optimiser code and Hessian; a singular covariance is caught and becomes a failed check |
| G2: "probability scale" undefined with covariates and for three models | agreed | the estimates row is the value at the mean of the covariates; the four issues are told each model supplies its own scale and interval (Phase 6) |
| G4: what makes the goodness-of-fit check workable | read the code as built | built as observed histories plus remainder, per-site probabilities, the data's own missing visits, refit failures counted; the loop is shared and the statistic is per model. No second package is used as an oracle: three hand calculations are |
| G5: boundary with slopes; more sample checks | considered | boundary is defined at the mean of the covariates and says so; no further sample check added, since the ones named do not make an estimate undefined |
| G6: no site-by-visit covariate | read `wi_models.R` | the covariate design has `p ~ log(days)` with missing visits |
| G7, G9, A1 to A3: hard cases without stated expectations | agreed | Phase 3 states each, and who is counted in each denominator |
| G8: AIC comparison rows; `fdis_catch_per_length` | read the reference scripts | the fit carries `loglik` and `aic`; `boundary.md` names both in Phase 6 |
| O1, O5 and the notes on the four drafts | agreed | Phase 6 re-reads #11 to #14 against the pattern as built |
| O2: Phase 1 errors on degenerate data | checked: it does not | the covariance error was caught in Phase 1 |
| O3: the bundle can go stale | agreed | a test holds the bundle's designs to the package's; the run is repeated at the last code commit |
| O4, A5, AC4, AC5: the site | to check in Phase 5 | Phase 5 lists what the build writes and guards `noindex` in the workflow |
| A4: skipped tests leave CI green | to check on the PR | the test count is read from the CI log |
| AC1, AC2: guards with no mutation | agreed | Phase 4's list widened |
| S1: the harness is fixed from one logit-scale model | agreed in part | the harness takes each design's own targets, so a count or an overlap coefficient fits it; relative bias for counts arrives with #12 |
| S2: `caffeinate` for a two-minute run | agreed | dropped unless the run proves long |

## Errors Encountered

| Error | Resolution |
|---|---|
| `devtools::install(upgrade = "never")`: "`upgrade` must be a single TRUE, FALSE, or NA" | `upgrade = FALSE` (devtools 2.5.2) |
| lintr `object_usage_linter`: "no visible global function definition" for functions added on the branch | install the branch first; lintr reads the installed package |
| unmarked: "obsCovs contains characters. Converting them to factors." | pass visit covariates as a data frame with text already made a factor |
| A test's oracle (`occu()` from its default start) was itself a false boundary fit | the oracle is `occu()` started at the fit, which stays there with a higher likelihood |

## Recovery, first measurement (1,000 replicates, seed 20261115, 2026-11-15)

Run before the tests' assertions were written; the logged 2,000-replicate run is Phase 4's.

| design | kind | psi bias | psi coverage | fits flagged | note |
|---|---|---|---|---|---|
| camera_weeks | standard | +0.000 | 0.953 | 0 | p -0.002, 0.943 |
| pcr_visits | standard | -0.001 | 0.960 | 0 | p +0.001, 0.936 |
| drops | standard | +0.001 | 0.950 | 0 | p -0.000, 0.939 |
| long_weak | standard | +0.009 | 0.962 | 0 | the design where `occu()` alone stops at psi = 1 |
| covariates | standard | -0.003, +0.006, +0.011 at elev -1, 0, 1 | 0.957 to 0.966 | 0 | p at 2 and 7 days: -0.002, -0.002 |
| low_p | hard | +0.125 (rest -0.026) | 0.916 (rest 0.882) | 0.288 | boundary on psi in 0.285 |
| small | hard | +0.043 | 0.983 | 0.019 | no check flags it |
| rare | hard | +0.027 (MCSE 0.004) | 0.978 | 0.014 | no check flags it |
| closure | hard | +0.274 against occupancy at a visit; -0.067 against sites ever used | 0.054; 0.568 | 0.112 | |
| falling_p | hard | +0.058 | 0.993 | 0.004 | one p for three passes at 0.6, 0.4, 0.2 |
| falling_p_by_pass | hard | +0.003 | 0.954 | 0.001 | meets the bar |

Goodness of fit, 40 surveys each with 39 simulated surveys: rejected at 0.05 in 0 where the
model holds, 15 where half the sites have p 0.6 and half 0.1, 4 under broken closure.

## Code-check round 1 (2026-11-16)

`review-round1.md`: 1 bug, 9 fragile. Each was reproduced or read against the code before it was
acted on.

| finding | checked | done |
|---|---|---|
| a site covariate named `row` is shadowed by a helper column, so peek's own design (estimates at the mean, fitted values) is wrong while the coefficients are right | reproduced: `x_mean` 50.5 against a true mean of 0.01, fitted psi off by up to 0.95 | the design data carry no column of peek's; two tests (the name `row`, and sites dropped with covariates); two mutations |
| a text column in `site`, used or not, makes unmarked warn on every fit and refit | reproduced | only the covariates the model uses reach unmarked, text made a factor first; held by the same test |
| the bundle's fingerprint held estimates only, so a changed check left it stale | read | `recovery_fingerprint()` in the package: every design's summary and flags, one fit's diagnostics, one goodness-of-fit run; three mutations |
| the workflow's grep did not check where `noindex: true` sits | read | an awk guard on the `template:` then `params:` path; tested seven ways (one accepted, six refused) |
| "All 32 were noticed" rests on a run at an older commit | true | both runs are repeated at the last code commit |
| the research file's log prefix and "three hand calculations" | true (four) | fixed |
| the article's survey descriptions and its detection arithmetic were typed | true | every number in a description must be in the design's own; a test holds each standard design to the rule; the goodness-of-fit sentence is held to 2% to 8% |
| the scripts' dirty check missed the script itself and untracked files | true | both covered |
| `m$issue` partial-matches `issued` | true of a record with no issue | `[[` throughout |
| the README's output was printed under `digits = 3` | true | the README prints the fit, whose format does not depend on the option |

## Code-check round 2 (2026-11-16)

`review-round2.md`: 2 bugs, 5 fragile; **5 of the 7 inside round 1's fixes**. So from here a quiet
round does not end the review: the mutation table does, run in full at the last code commit.

The mechanism the five share: a guard written beside a fix was checked for being green, not for
going red. Three were a proxy for the property (a p-value for a statistic, number membership
for a description, a line's text for its place in a file), one a fixture that could not reach
the defect (a test with only an unused text column), one a guard missing its own precondition.

| finding | checked | done |
|---|---|---|
| the bundle fingerprint kept a p-value from 19 surveys, which a changed statistic leaves where it was (inside fix 3) | the reviewer restored the defect: test green | the statistic is kept as a number and compared |
| the text-covariate test only covered a column the model does not use, and its mutation row changed nothing (inside fix 2) | the reviewer removed each conversion: 0 failed | a test with a text site covariate and a text visit covariate the model uses; the empty row replaced by one row per conversion |
| the article's description check was number membership with no role, and nothing tied a description to its design's arguments (inside fix 7) | true by reading | each design's numbers are written once, in its `facts`; the simulator, the truths, the description and the article's tables all read them; the rule for a standard design is data in the package |
| the new rule test fitted a model with no `skip_if_not_installed()` (inside fix 7) | true | added |
| the awk guard kept its second-level key across a new top-level key (inside fix 4) | reproduced with the reviewer's file | reset at each top-level key; eight variants tested, one accepted |
| the simulator's documentation said a closure-assuming fit "estimates the larger number" (elsewhere) | the package's own table says 0.066 below it | the sentence now says it lands between the two |
| a factor level found only at a site with no visit, or at a visit not made, cost every standard error (elsewhere) | true by reading; flagged, not silent | levels come from the data the fit keeps; a test for each case; a mutation row for each |

## Code-check round 3 (2026-11-16)

`review-round3.md`: 2 bugs, 4 fragile; three inside round 2's fixes. It carries the mechanism and
two enumerations (every guard against the mutation rows; every prose claim against its source).

The mechanism, in the reviewer's words: each guard was written from the case in front of its
author, and agreement on that case was taken for the property the sentence beside it names; the
second form is a fact kept twice, where the copies agree because they were typed alike.

| finding | checked | done |
|---|---|---|
| the bundle test fails on x86-64 Linux with nothing changed: four `closure` fits sit at psi = 1 with a Hessian eigenvalue near -1e-7, whose sign decides a flag (inside fixes 3 and a) | measured by the reviewer in an emulated container, and reproduced on this machine by moving the start 1e-12; not seen on a real runner | the fingerprint is the standard designs only; a hard design's change shows in its `facts`. The pull request's check is the first run on a real x86-64 runner |
| a dead factor level still reachable through `factor()` in the formula, for a numeric code at a visit not made (inside fix g) | reproduced by reading: `as_factor()` only saw text and factor columns | a visit covariate is NA wherever the visit was not made, whatever its type; a test through the formula |
| nothing tested the goodness-of-fit bootstrap with visits missing | the reviewer deleted the line that restores them: every test green, and every survey rejected | a test of the simulated survey's missing visits and of the rejection rate with a quarter missing; a mutation row |
| the article prints the rule from the bundle, and nothing held the bundle's rule to the package's (inside fix c) | true | identity checks for the rule and for the goodness-of-fit scenarios; two mutation rows |
| "a row per guard" was false: 28 of 88 test blocks had no row, and the article's guards, the scripts' refusals and the workflow job cannot have one | the reviewer's table, read | 18 rows added (60 in all); CLAUDE.md and the research file say what a row can and cannot reach |
| five typed copies that agreed only by typing: the research file's design list, the goodness-of-fit scenarios in three files, a header contract without `facts`, a wrong file name in a comment, a comment claiming a build stops on a missing reference | each true | the design list is a generated table; the scenarios live once in the package; the contract and the comment are corrected; the article now stops when it cites a key its `.bib` lacks |

A side effect to report: the reviewer pulled the amd64 `rocker/r-ver:4.5.2` image (about 1.35 GB)
for its emulated run, and round 2's pulled the arm64 one. Neither was removed.

## Code-check round 4 (2026-11-16)

`review-round4.md`: 1 bug, 5 fragile, **every one inside round 3's fixes**. Four rounds, and the
last three each found the previous round's fixes wanting. What changes from here: each guard
added or changed is shown red by me, in a copy, before it is committed, and the mutation script
measures its own claim (it ends by listing the tests no row turned red).

| finding | checked | done |
|---|---|---|
| setting a visit covariate to NA where the visit was not made broke `p = ~ poly(x, 2)` (inside fix 2) | true: `poly()` refuses NA | the cell takes the covariate's value at the first visit that was made: a value the data hold, so no level is added and nothing is missing. A test against `unmarked` on likelihood and fitted values; a row |
| the new goodness-of-fit test could not fail: at 19 simulated surveys the smallest p is exactly 0.05 (inside fix 3) | true by arithmetic | 39 simulated surveys, a line asserting a p below 0.05 is possible, threshold 6 of 20 (0 to 2 measured by the reviewer over six seeds; 20 with the defect) |
| with the hard designs out, the bundle test no longer saw a change only a hard design or a flagged fit meets, while four sentences said it did (inside fix 1) | the reviewer ran eight mutation rows: all green | a digest of the model's source files, exact, compared wherever tests run from the source tree; the short run stays for `R CMD check`; the four sentences now say which catches what |
| the scenario check compared three of seven fields (inside fix 4) | true | the bundle keeps the scenarios whole and the test compares them whole |
| the article's citation check saw only `[@key]`, while the script that writes the `.bib` read four forms (inside fix 6) | true | one reader, `cited_keys()`, in the package, used by both; a test of the four forms; skipped outside knitr |
| "each test is shown red" was still wider than the rows: nine tests of `R/` reddened by none (inside fix 5) | the reviewer ran all 60 rows per block | a row for each of the nine (73 rows), and the script lists the tests no row turned red |

## Code-check round 5 (2026-11-16)

`review-round5.md`: 1 bug, 4 fragile, **all inside round 4's fixes**; four of the seven items it
was asked about were clean. The bug was the fifth in one lineage, and that lineage is the
finding: peek built a design matrix of its own beside the one unmarked builds from the same
formulas and covariates, and every fix to keep the two in step broke another case.

| round | what broke | the patch |
|---|---|---|
| 1 | a covariate named `row` was shadowed by a helper column | no helper column |
| 2 | a text column made unmarked warn; a factor level only where data are left out | convert text; take levels from kept data |
| 3 | the same dead level through `factor()` in a formula | NA at visits not made |
| 4 | NA broke `poly()` | fill with a made value |
| 5 | the fill changed what `scale()`, a median split and a spline mean | **the second design removed** |

`pk_fit_occupancy()` now builds each design once, from the data the fit keeps (sites with a
visit; visits that were made), and hands unmarked its columns as plain numeric covariates. So a
function of a covariate is worked out from those data alone, a value where there is no data
cannot change anything, and unmarked reads no formula of the caller's. The tests: seven formula
shapes fitted with the covariate as it is, with 1,000 at visits not made and with NA there,
identical; `scale()`, a median split and `poly()` each against a basis computed by hand over
the visits made and fitted by unmarked as plain numbers; the same for a site covariate with a
site dropped.

| other finding | done |
|---|---|
| the digest was read from disk when the run ended, half an hour after the code was loaded, and of the repo's script, not the copy running | taken at the start, of the script that is running |
| `deparse()` follows the session's `scipen`, so the digest was not the same in every session | the options are set inside the function; a test under `scipen = 999` |
| the mutation script's ending counted only the tests of files some row names (92 of 95) | with every row, the whole suite is the base |
| no test told a fill from the first made visit from one from the first cell | the fill is gone |

Shown red by me before the commit, with the script's chosen-rows mode: see progress.

## Code-check round 6 (2026-11-16)

`review-round6.md`, on the redesign alone: its core held (14 formula pairs agree with
`unmarked::occu()` to the last digit, with and without an intercept, with factors, interactions
and 121 columns; `predict()`, the two starts, the refit and the hand-off all checked). 2 bugs
and 3 fragile points at its edges.

| finding | done |
|---|---|
| a formula with `offset()` was accepted and the offset dropped, since a design matrix has none | refused, by name of the part |
| two sentences of the new documentation were false for a split at the median: `predict()` does not carry it to new values, and the model is not the one `occu()` fits | the section now says which functions `predict()` carries and for which the model differs |
| `(1 | g)` was evaluated as a logical or, and a fit came back | refused |
| a site covariate missing only at a site with no visit stopped the fit, against "changes nothing" | the check runs after those sites are dropped |
| the logged run could not read its own path if it held a space | the path is unescaped |

This is the last reviewer round (the owner was told so before it ran): from here each fix is
shown red by hand, and the review ends on the mutation run.
