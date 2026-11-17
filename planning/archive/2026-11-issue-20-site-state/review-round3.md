# Code-check round 3: peek#20, `fit$states$site`

Reviewed `git diff f3ccce626ae6142405dd84c96634b56dbb6d4d44...HEAD` at 0997230 (rounds 1 and 2
fixed), in a detached worktree of HEAD under a temporary directory, removed afterwards with
`git worktree remove --force`. Nothing in the checkout was touched except this file. No subagent
was spawned. Everything marked "run" was run in the copy with `pkgload::load_all()`.

## Checklist read

- `INDEX.md`: every heading and first sentence, read as the same lines the repo's `CLAUDE.md`
  carries (all 338 `##`/`###` headings of `INDEX.md` are in `CLAUDE.md`, compared with `comm`).
- `code-check-python.md`: in full.
- `code-check.md`: the prose of all 14 H3s under `## Mechanisms`, table rows and evidence
  blocks skipped. The other 24 H3s: index line only.
- `code-check-r.md`, sections read: "`ifelse()` with an all-NA test returns a logical vector…",
  "A `for` loop that builds `aes()` captures the loop variable lazily", "`tolerance` in testthat
  is RELATIVE…", "`data.frame()` recycles a scalar against a zero-length column", "A duplicate
  knitr chunk label fails the build…", "testthat counts an uncaught error under `error`, not
  `failed`", "`unlist()` prefixes a `split()` group's name…", "`expect_gt()` and friends take no
  `info` argument". 8 read, 114 not (index line only).
- `code-check-shell.md`: 0 read, 72 not (the diff adds no shell).
- `code-check-spatial.md`: 0 read, 94 not (no spatial code).

## Mechanism

One mechanism produced every finding of rounds 1 and 2, and the four below: **a rule with
several independent arms, written and tested from the one fit where the arms coincide.**

`state_checked()` blanks a row for any of five reasons, and each is its own arm:
(1) `psi`'s `boundary` row fails, (2) `p`'s `boundary` row fails, (3) the state's own logit is
stuck, (4) the fitted `psi` behind it is stuck, (5) a fitted `p` behind it is stuck; a sixth
route, no covariance, blanks a row before the rule runs. The best-known boundary fit, one
occupancy at 1 from low detection (seed 65), takes arms 1, 3 and 4 at once, sits at a value of
1, and has model-holds truth. So:

- a **sentence** written from it names the set "fits the boundary row fails" by that member
  ("occupancy at 1", "every site is 1", "no interval only where stuck");
- a **fixture** built from it cannot show which arm acted (round 2: `flagged` masked by
  `stuck`). Round 2's fix gave arm 1 a fixture of its own and stopped there: arms 2 and 5, and
  the level the rule is taken at, still have none;
- a **recovery sentence** written from the designs where the model holds ("calibration has the
  bias's expectation") names every design by those.

Measured, the arms acting on the sites with no detection in each fit (run; "only" = that arm
and no other):

| fit | undetected | blank | flag | own stuck | psi behind stuck | p behind stuck |
|---|---|---|---|---|---|---|
| one psi at 1 (seed 65; psi 0.9992) | 83 | 83 | psi | 83 | 83 | 0 |
| flagged, nothing stuck (`set.seed(5)`, 5000 x 5, psi 0.995, p 0.8; psi 0.9949) | 27 | 27 | psi | 0 | 0 | 0 |
| p at 1 (seed 66) | 59 | 59 | p | 59 | 0 | 59 |
| p flagged, nothing stuck (`set.seed(7); pk_sim_occupancy(1000, 5, psi = 0.5, p = 0.995)`; p 0.9919) | 506 | 506 | p | 0 | 0 | 0 |
| `steep(81)` (`boundary_fitted: psi` only) | 189 | 6 | none | 4 (2 only) | 4 (2 only) | 0 |
| `steep(72)` (no check fails) | 167 | 1 | none | 1 (only) | 0 | 0 |
| runaway slope (`?pk_diag_boundary`, second example) | 37 | 37 | psi | 34 | 36 | 0 |
| p a factor with a level that never detects (`set.seed(3)`, 200 x 4, psi 0.6, p 0.5/0.5/0.5/0) | 86 | 86 | none | 0 | 0 | 86 (only) |
| every site detected (`?pk_diag_boundary`, first example) | 0 | 0 | psi | - | - | - |
| no detection anywhere (30 x 3 zeros) | 30 | 30 | psi, p | (no covariance) | | |

Rows 4 and 8 are the two fits no test holds.

## Enumeration A (sentences)

Line numbers are HEAD's. "Decided by" is the code path or the run that settles it.

### R/fit-object.R

| line | claim | decided by | verdict |
|---|---|---|---|
| 17-18 | `states`: per unseen state a table, one row per unit; an empty list for a model with none | `new_pk_fit(states = list())` | TRUE |
| 79-84 | a model builds the table with four attributes: `link`, `known`, `parameters`, `inputs` | `occupancy_states()` `structure(...)`; the loop at :106 | TRUE (four) |
| 85-87 | if the `boundary` row of any of those parameters fails (not `boundary_fitted`), no estimated row has a se or interval | `flagged`, `boundary_flagged()`; rows 2 and 4 above | TRUE |
| 87-90 | in any other fit an estimated row has none if it is itself stuck, or a fitted value it is computed from is | `stuck`, `inputs`; `steep(81)`, `steep(72)`, the factor fit | TRUE ("if", not "only if") |
| 89-90 | "the rule of the `boundary_fitted` check, at the fit's distance and level, which is the rule `predict()` holds that fitted value to" | `predict.pk_fit(level = object$level)` | TRUE ONLY WHEN `predict()` is called at the fit's level (its default); and the level is held by no test (finding 1) |
| 127-131 | `fit$states`: one table per state summed out; one row per unit; "a unit whose data settle its state has 1, with no uncertainty" | detected rows 1, 0, 1, 1 in every fit above | TRUE |
| 143-144 | where the `boundary` row of a parameter a state is computed from fails, every unit whose state is estimated has no interval | rows 2, 4 | TRUE |
| 144-146 | "In any other fit such a unit has none **only** where its probability, or a fitted value it is computed from, is itself stuck" | `wald_logit()` with `se` `NA`; run below | TRUE ONLY WHEN the fit has a covariance (finding 3) |
| 146 | a unit whose data settle its state keeps what it has | `!known` | TRUE |

### R/pk_fit_occupancy.R (man/pk_fit_occupancy.Rd follows it; checked against the roxygen)

| line | claim | decided by | verdict |
|---|---|---|---|
| 29-31 | one row per site, `detected`, the probability; at a site with a detection that is 1 | first state test; every fit above | TRUE (one row per *fitted* site; :38-39 says so) |
| 33-36 | the formula over the visits made; "lower than `psi`, and lower still with each empty visit" | by-hand test (4, 3, 1 visits) | TRUE for any finite fitted logit; the gap closes to nothing where psi is at 1 (0.99917 against 0.99900 at seed 65), which :51 says |
| 36-37 | `fit$fitted$psi` is occupancy before the visits; this is after | code | TRUE |
| 37-38 | a Wald interval on the logit, from the uncertainty in every coefficient | numerical-gradient test | TRUE |
| 38-39 | `site` is the row of `y`; a site with no visit is a gap | `d$rows`; by-hand test | TRUE |
| 41-42 | with one `psi` for every site the mean of `estimate` is the estimate of `psi` again | run: 0.57116 against 0.57119 with `p ~ effort` and 15% missing; 0.9948966 against 0.994897 at seed 5 | TRUE to the optimiser's tolerance |
| 44-46 | if the `boundary` row of `psi` or of `p` fails, every site with no detection keeps its probability and has no se or interval | rows 2, 4 | TRUE (the `p` half is held by no test: finding 1) |
| 46-49 | "In any other fit, one flagged by a `boundary_fitted` row alone included, a site with no detection has none **only** where its probability is itself stuck…, or where the fitted `psi` or a fitted `p` it is computed from is" | as :144-146 | TRUE ONLY WHEN the fit has a covariance (finding 3); the "fitted `p`" arm is held by no test (finding 1) |
| 49-50 | "with no covariates that is rare, and the row's `NA` is the only sign of it" | no `boundary_fitted` row without a covariate; standard designs assert `blank <= 0.01` | TRUE. (With covariates the `NA` can also be the only sign: `steep(72)` fails no check and has one blank state. The sentence does not say otherwise.) |
| 50 | a site with a detection always keeps its 1 | `!known` | TRUE |
| 51-52 | "With one `psi` for every site, a fit with occupancy at 1 gives every site a probability of 1, which says the survey could not tell a missed species from an absent one" | rows 1 and 2 | TRUE ONLY WHEN the estimate is at 1 as where the search stopped (0.9992: every site 0.999). In a fit the `boundary` row flags at 0.9949 every site with no detection has 0.055 (finding 2) |
| 99 | `fit$states$site` has, for each site, the probability that it holds the species | code | TRUE |
| 124 | example comment: "after its five empty visits" | `pk_sim_occupancy(n_site = 100, n_visit = 5, …)`, no missing | TRUE |
| 223 | "the rows of `y` as it was passed that the fit keeps" | `which(visited)` | TRUE |
| 398-406 | the logit is exactly `logit(psi) + sum(log(1 - p))`; the gradients; a detected site is known | numerical-gradient test, to 1e-6 | TRUE |
| 408-410 | each table carries its own logit and the fitted occupancy and detection it was computed from, and loses them in `fit_checked()` | attributes test | TRUE |
| 421, 424 | `log(1 - p)` taken on the logit; a design row with no visit is all zero | `plogis(lower.tail = FALSE, log.p = TRUE)`; `rowsum` | TRUE |

### R/recovery.R

| line | claim | decided by | verdict |
|---|---|---|---|
| 13-16 | a design's `states`: one row per unit, its seven columns | `states_occupancy()`, design test's `expect_named` | TRUE |
| 45-47 | the rule: the bar's two numbers, calibration held to the bias's distance; a row with no number does not meet it | `recovery_states_meet()`; the rule test | TRUE |
| 71 | "`states` is there when the design has a `states` function" | `out$states <- states_summary(NULL)` assigns nothing | TRUE ONLY WHEN some returned fit had a unit with no detection (round 2 read this path; `recovery_run.R` and the fingerprint take the `NULL`; not raised) |
| 71-75 | a unit with a detection is left out; each survey gives four means over its units with no detection; a survey with no such unit gives nothing | `states_survey()`; stub tests (0.2 against 0.3; `n` 320 of 400) | TRUE |
| 75-78 | `bias`, `coverage` (a unit with no interval is not covered), `calibration` | `states_summary()`; stub tests | TRUE |
| 78-80 | "It has the bias's expectation and more noise" | run, `closure` at seed 20261115: bias +0.352, calibration -0.167 | TRUE ONLY WHEN `truth` is the probability of the state the design calls `occupied`: eleven designs, not `closure` (finding 4) |
| 80-81 | each has its Monte Carlo standard error; `n` is the surveys counted; `blank` the mean share of a survey's units with no interval | code | TRUE (units with no detection) |
| 146, 155 | one survey's units with no detection, one row per state; those rows over every survey | code | TRUE |

### R/recovery-occupancy.R

| line | claim | decided by | verdict |
|---|---|---|---|
| 178-180 | every design holds the unseen state; where closure is broken "holds the species" is read as ever used | the loop over `names(designs)`; the design test's `ever(fit, y2)` | TRUE (12 designs, each with a test block that asserts on `r$states`) |
| 189-193 | `truth` is the formula of `occupancy_states()` written again from the simulator's values; `occupied` the state drawn; sites matched by the row of `y` | design test, by hand to 1e-12 | TRUE; for `closure` the formula is "the truth of a model that does not hold here", as its test comment says |
| 195 | "made in a loop: without this each design would read the loop's last choice" | row `design-state-lazy` | TRUE |
| 204 | a site sure to hold the species and sure to be detected cannot come back empty: no truth | `held + 1 - psi == 0` only at psi 1 with a made visit at p 1, always detected and overwritten with 1 | TRUE |

### tests/testthat/test-pk_fit_occupancy.R

| line | claim | decided by | verdict |
|---|---|---|---|
| 644 (title) | one row per fitted site; a detected site is known | its assertions | TRUE |
| 652 | what the fit function handed the boundary rule is not left on the table | `expect_setequal` | TRUE |
| 664 | "five empty visits leave a site less likely…than occupancy says" | `sim_survey()` default 5 visits, none missing | TRUE |
| 672 | sites with four, three and one visits made, and one with no visit | the three `NA` assignments on 4 visits | TRUE |
| 687 | `site` is the row of `y`: a gap, not a shift | assertion | TRUE |
| 708, 717 | a site whose visits are all missing is in neither fit; with covariates the sites with no detection differ | `expect_false(all(kept))`; `sd > 0.05` | TRUE |
| 750 | an interval from occupancy's coefficients alone is narrower | assertion | TRUE |
| 785 (title) | "where the boundary check flags psi, a site with no detection keeps its probability and no interval" | row 1; true of the class too (row 2) | TRUE |
| 787, 803 | "in some surveys nothing says any site is empty"; "one occupancy for every site, fitted at 1: so is every site" | run: 0.999 at all 83 (asserted only `> 0.9`) | TRUE of this fit |
| 806 | a site with a detection is known, whatever the fit | assertion on this fit; `!known` | TRUE |
| 814-818 | occupancy within 0.01 of 1 and well measured, the boundary row fails and nothing is stuck | run, row 2; the test asserts it | TRUE |
| 817-818 | "In the two fits above every state is stuck as well" | one of the two (seed 66) is the test *below*, at :841 | FALSE as placed; true of the two fits it means. Part of finding 1 |
| 841 (title), 843 | a fit flagged by detection alone also reports no interval; detection at 1, occupancy sound | run, row 3 | TRUE of this fit, where the flag is not what acts (finding 1) |
| 853 (title), 855-856 | flagged by its fitted values alone: the stuck states blank, the rest kept | run, `steep(81)`: 6 of 189 | TRUE |
| 873 | a state that kept its interval near 0 has one that stays below one half | assertion | TRUE |
| 877-878 | a state is blank wherever the occupancy it is computed from is, as `predict()` reports it, though the state may sit well inside 0 and 1 | run: 2 of the 6 are blank by occupancy alone | TRUE |
| 882-883 | a state near 1 can be stuck in a fit no boundary check flags | run, `steep(72)`: 1, own arm only | TRUE |
| 892 (title), 894 | a sound fit keeps every state's interval, near 0 included | assertion | TRUE |

### tests/testthat/test-fit-object.R, test-recovery.R, test-recovery-occupancy.R, test-recovery-bundle.R

| line | claim | decided by | verdict |
|---|---|---|---|
| fit-object 148 (title) | a fit carries its unseen states as a named list of tables | assertions | TRUE |
| recovery 162-165 | every survey has ten such sites, three occupied, truth 0.3, five detected | `stub_states()` | TRUE |
| recovery 197 | "the survey's error is the only noise in either, so the two standard errors are one number" | `occupied` is constant in the stub | TRUE |
| recovery 212 | "with the five known units counted in, both would read 0.2" | (10 x 0.3) / 15 | TRUE |
| recovery 224 | every unit occupied: the probability is right and the states are not; calibration -0.7 | 0.3 - 1 | TRUE |
| recovery 231 (title) | a state with no interval counts as not covering; a survey with every unit detected is left out | 0.75, 0.25, 320 | TRUE |
| recovery 250 (title) | the rule is the bar's two numbers and can fail three ways | five cases | TRUE |
| recovery-occupancy 74 (title), 84, 91, 98-103 | each fitted site its own truth and state, by the row of `y`; two sites in no fit; a list is read the same; closure reads ever used | assertions | TRUE |
| 131-133 | the rule: within 0.02, covering in 90% "of a survey's sites", within 0.02 of the share occupied | `coverage` is the mean over surveys of each survey's share | TRUE |
| 136 | every survey had a site with no detection, so none is left out | `expect_identical(st$n, 1000L)` | TRUE |
| 143 | almost no site loses its interval where the model holds | `blank <= 0.01` | TRUE |
| 164-166 | `low_p`: +0.147 (0.011) against 0.42; states +0.148; 0.285 blank, "which is the share of fits flagged" | re-run at seed 20261115: bias 0.1471, mcse 0.0108, truth 0.4216, calibration 0.1476, blank 0.285, `boundary: psi` 0.285 | TRUE |
| 185, 199 | `small` +0.079 (0.007); `rare` 0.037 in truth, +0.029 (0.004) | not re-run | not checked (accepted as measured) |
| 220-225 | `closure`: formula 0.054, fit 0.41, +0.352, covered in none of 1,000; 0.57 used, -0.167 (0.008) | re-run: truth 0.0545, mean 0.4068, bias 0.3523, coverage 0, calibration -0.1666, mcse 0.0078; 0.4068 + 0.1666 = 0.573 | TRUE |
| 241-243 | `falling_p`: +0.139 (0.004) against 0.31, +0.139 against the states, covers in 0.994 | not re-run | not checked |
| 264-267 | `split`: value right, 0.985 blank "since the occupancy behind it is where the search stopped"; an interval on the logit cannot hold a truth of exactly 0 | not re-run; the second half is arithmetic | not checked / TRUE |
| bundle 92, 118 | the unseen state on the same short runs; every design's state is in the bundle, each standard one meeting its rule | red until the logged run (accepted) | not checkable yet |

### CLAUDE.md, NEWS.md, research/bayesian_alignment.md, vignettes/occupancy.Rmd, data-raw

| file:line | claim | decided by | verdict |
|---|---|---|---|
| CLAUDE.md:75-77 | one row per unit, the probability of the state, se, lower, upper, "a unit the data settle at 1" | code | TRUE |
| CLAUDE.md:77-80 | four attributes; `state_checked()` "blanks the interval of a row a boundary reaches, and removes them" | code | TRUE (does not say which rows) |
| CLAUDE.md:80-82 | bias and coverage against the same formula at the simulated values, calibration against the states drawn, by the bar's two numbers | code | TRUE |
| NEWS.md:8 | 1 at a site with a detection, lower than occupancy at a site with none, with an interval | as roxygen :33-36 | TRUE as a summary (no interval at a boundary is the line above it in NEWS) |
| alignment :11-13, :48-54, :506-507 | one row should change, five more settled, #20 done; "a fit carries the probability…with an interval" | the row's verdict; counts 1 + 5 match the paragraph's own list (1 + 2 + 2) | TRUE |
| alignment :165-168 | `fit$states$site` has, for each fitted site, the probability…, 1 at a site with a detection | code | TRUE |
| alignment :170-173 | the interval is on the logit of the value, linear in the fitted logits and logs, so takes every coefficient | gradient test | TRUE |
| alignment :174-175 | where the boundary check flags the *estimate* of occupancy or of detection, a site with no detection reports no interval | rows 2, 4 | TRUE (round 2's wording holds) |
| alignment :175-176 | "with one occupancy for all sites fitted at 1, the value is 1 at every site" | rows 1, 2 | TRUE ONLY WHEN the estimate is at 1 itself, not flagged near it (finding 2) |
| alignment :176-177 | "In any other fit a site has no interval **only** where its value, or a fitted value behind it, is itself stuck" | as fit-object :144 | TRUE ONLY WHEN the fit has a covariance, and of a site with no detection (finding 3) |
| alignment :177-179 | with one occupancy the mean over sites is the estimate again | run | TRUE |
| alignment :491 (row) | 1 at a site with a detection; none "where the boundary check flags the estimate of occupancy or detection, or where its value or a fitted value behind it is stuck"; recovery holds it on every design | code; 12 designs | TRUE ("where", not "only where") |
| alignment :549 | "the state was never given back; since #20 it is" | code | TRUE |
| alignment :569-572 | #11: a table of `fit$states` named for the state, a Wald interval on the logit, the rule applied in `fit_checked()` | code | TRUE |
| occupancy.Rmd:370 | eight empty visits lower every site's probability, most by a great deal | `stopifnot`: `all(empty$estimate < before)`, median ratio < 0.5, 8 columns, no `NA` | TRUE, guarded |
| occupancy.Rmd:377-379 | one row per site | `nrow(st) == nrow(y2)` | TRUE, guarded |
| occupancy.Rmd:385-387 | a detected site has 1; eight empty visits leave every site less likely than its elevation alone suggests; `n_likely` still above 1 in 10 | guards | TRUE, guarded |
| occupancy.Rmd:394-397 (caption) | the line is fitted occupancy at that elevation before any visit; each point after eight empty visits; the bar its 95% interval; points differ at one elevation because cameras worked different days | `psi ~ elev`, `p ~ log(days)`; `fit2$level == 0.95`; `!anyNA(empty[c("lower","upper")])` so every bar is drawn | TRUE; every mark named |
| recovery_run.R:9-10, 16-17, 108 | writes only if every standard design's state meets its rule; the CSV's contents; logged on a hard one | the `stop()` before any write | TRUE |
| recovery_mutate.R `what` strings | see Enumeration B | | all describe their edit, except the scope of `state-boundary-kept` and `state-inputs-ignored` (finding 1) |
| bayesian_alignment_check.R:41, :165, :508 | five files; "a state given back was held here at no line until peek#20" | `csvs` has five | TRUE |

## Enumeration B (mutation rows)

"Fixture" is the fit or stub whose assertion turns red. "Mask" asks whether a second condition
in that fixture produces the same output with the mutation in.

| row | red assertion, fixture | mask? | verdict |
|---|---|---|---|
| `state-all-visits` | by-hand test, `at(empty[1])` and `at(empty[2])` (a visit not made adds `log(0.5)`); also the `ranef` comparisons with missing visits | none | noticed (read) |
| `state-detected-estimated` | first state test, detected rows identical to 1, 0, 1, 1 | none | NOTICED (round 2 ran it) |
| `state-gradient-sign` | gradient test, `s$se[u]` against the numerical Jacobian | none: psi and p covary | noticed (read) |
| `state-gradient-psi-only` | the same test | none | noticed (read) |
| `state-site-shifted` | by-hand test, `s$site` against `setdiff(1:80, empty[3])`; `ranef` test's `which(kept)` | none | noticed (read) |
| `state-boundary-kept` | "the flag alone…", `all(is.na(s[u, interval]))` on the `set.seed(5)` fit | none there: 0 of 27 stuck (run). **But the edit removes the flag of both parameters and only psi's is exercised** | noticed for psi; p's half unheld (finding 1). Run: `parameters = "psi"` leaves all 54 tests of the two fit test files green; `parameters = "p"` turns this one test red |
| `state-stuck-kept` | "…blanks the states that are stuck…", `expect_identical(sum(blank), 1L)` on `steep(72)` | none: that state's occupancy is not stuck and no flag fails (run: own arm only) | noticed |
| `state-inputs-ignored` | the same test, `all(blank[psi_blank & u])` on `steep(81)` | none for occupancy: 2 sites are blank by occupancy alone (run). **The line also carries every fitted `p`, which no fixture reaches** | noticed for psi; p's rows unheld (finding 1). Run: zeroing the `p` rows' `eta` leaves all 54 green |
| `state-known-blanked` | seed 65 test, detected rows 1, 0, 1, 1 | none: `flagged` blanks them | noticed (read) |
| `state-attributes-left` | first state test, `expect_setequal(names(attributes(s)), …)` | none | noticed (read) |
| `state-unchecked` | the same assertion, then every boundary test | none | noticed (read) |
| `states-detected-counted` | "a shifted state…undiluted": bias 0.2 against 0.3; and `n` 400 against 320 | none | NOTICED (round 2 ran it) |
| `states-calibration-truth` | "calibration is read against the true state": 0 against -0.7 | none | noticed (read) |
| `states-na-covers` | "a state with no interval counts as not covering": 1 against 0.75 | none | noticed (read) |
| `states-rule-no-calibration` | the rule test, calibration 0.021 and `NA` expected `FALSE` | none; reachable through `recovery$` without the bundle | noticed (read) |
| `states-rule-no-coverage` | the rule test, coverage 0.899 expected `FALSE` | none | noticed (read) |
| `states-not-returned` | `expect_named(s, …)` on `NULL` | none | noticed (read) |
| `design-state-first-visit` | design test, `ever(fit, y2)$occupied[1]` is `TRUE` (site 1 is fitted; its `z` set to 0, 1, 0, 0) | none | noticed (read) |
| `design-state-lazy` | the same test: every design then reads the choice for the last name, `falling_p_by_pass`, so `closure` reads the first visit and `ever(...)` is `FALSE` | none | noticed (read) |
| `design-truth-all-visits` | design test, `s$truth` against `by_hand` at sites 5 to 10 (three visits, psi 0.2) | only if all six were detected, which seed 71 does not give (the test's "more than two truths" line needs a three-visit undetected site and passes) | noticed (read) |
| `design-truth-by-position` | the same comparison, shifted from site 3 on | none: detected and undetected neighbours differ | noticed (read) |
| `design-detected-truth` | `all(s$truth[s$detected] == 1)` | none | noticed (read) |

**Branches of `state_checked()` and `occupancy_states()` with no row and no test** (each run as
a mutation against `test-pk_fit_occupancy.R` and `test-fit-object.R`, 54 tests, 0 skipped; the
recovery designs do not reach them either, by reading: no design flags `p`, and none asserts a
blank share that a stuck `p` or the level would move):

1. `p` in `parameters = c("psi", "p")`: removed, 0 failed, 0 errors.
2. the `p` rows of `inputs` (the second `data.frame` of the `rbind`): disabled, 0 failed, 0 errors.
3. `limit <- stats::qnorm(1 - (1 - fit$level) / 2)` in `state_checked()`: fixed at 0.975,
   0 failed, 0 errors. The only test at another level (`level = 0.8`) is a sound fit.

Not behaviour, so no row is owed: `block()`'s `is.null()` guard (`NULL[i, i, drop = FALSE]` is
`NULL`) and `visits` restricting `inputs` to visits made (a visit not made has a fitted value
of one half, never read).

## Findings

- **[severity: fragile]** R/pk_fit_occupancy.R:434-441 (`inputs`, `parameters`), R/fit-object.R:96
  (`limit`), tests/testthat/test-pk_fit_occupancy.R:841-851, data-raw/recovery_mutate.R:642-660 —
  round 2's masking, fixed for one arm of three. Detection's half of the rule has no fixture
  that reaches it: the one test of a `p` flag (seed 66) has every state stuck as well (59 of
  59), which the comment at :817 says of it, and no test has a fitted `p` stuck behind a sound
  state. Three mutations go unnoticed (listed under Enumeration B): `p` dropped from
  `parameters`, the `p` rows of `inputs` disabled, the level fixed at 95%. Rows
  `state-boundary-kept` and `state-inputs-ignored` are NOTICED, so the mutation run stays
  green: each edit removes both parameters' halves and is caught by occupancy's. Two fits where
  detection's half is the only thing acting, both run: `set.seed(7); pk_sim_occupancy(1000, 5,
  psi = 0.5, p = 0.995)` (p 0.9919, `boundary: p` fails, 506 sites blank, none stuck), and
  `p ~ obs` with a level of `obs` at which nothing is ever detected (`set.seed(3)`, 200 x 4:
  `boundary_fitted: p` only, 86 states of 0.155 blank by the fitted `p` alone). The comment at
  :817-818 also says "the two fits above" of one fit above and one below. The roxygen's "or of
  `p`" (:44) and "a fitted `p` it is computed from" (:48) are true; nothing holds them.
  (inside an earlier fix: yes, round 2's fixture and its comment)
  - **Rule:** code-check.md "A fixture that cannot reach the failure mode"

- **[severity: fragile]** R/pk_fit_occupancy.R:51-52 (and man/), research/bayesian_alignment.md:175-176
  — "With one `psi` for every site, a fit with occupancy at 1 gives every site a probability of
  1, which says the survey could not tell a missed species from an absent one." Round 2's fix
  added the first clause and left "at 1", which this page uses for a flagged estimate ("An
  estimate the boundary check flags at 0 or 1", :24; "At a boundary…", :44). The branch's own
  round-2 fixture is the counter-case: one psi, `boundary: psi` fails at 0.9949, and all 27
  sites with no detection have 0.055, in a survey that tells missed from absent well. The
  sentence is true of an estimate at 1 because the search stopped there (seed 65: 0.9992, every
  site 0.999), which is a narrower set than the paragraph it closes describes. The alignment
  review carries the same clause for peek#11 to read. (inside an earlier fix: yes, round 2's
  rewording of both)
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** R/fit-object.R:144-146, R/pk_fit_occupancy.R:46-49 (and man/ of both),
  research/bayesian_alignment.md:176-177 — "In any other fit … has none **only** where its
  probability, or a fitted value it is computed from, is itself stuck." A fit with no covariance
  is a third way, and it is not "stuck" by the rule the sentence names: `wald_logit()` returns
  `NA` for a standard error that is `NA`, and `fitted_ratio()` reads only values within the
  distance of 0 or 1. Run: the table of `sim_survey()` built with `vcov` `NULL` and passed
  through `state_checked()` against an unflagged fit has 44 of 44 sites with no detection
  blank, none stuck, no boundary row failed. The branch's own test "with no covariance, a site
  with no detection has its probability and no interval" asserts the case. The code comment
  (fit-object.R:87) says "if", which is right; the three public sentences say "only".
  (inside an earlier fix: yes for the roxygen and the alignment sentence, both reworded in
  round 2; the pk_fit page's sentence predates it)
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** R/recovery.R:78-80 — "It has the bias's expectation and more noise" is
  said of `calibration` on every design and holds only where a design's `truth` is the
  probability of the state it calls `occupied`. On `closure` the two are not the same quantity
  and have opposite signs: bias +0.352, calibration -0.167 (re-run, 1,000 surveys, seed
  20261115; the test's comment at test-recovery-occupancy.R:220-225 gives both and explains
  them). The header is the harness's contract, which peek#11 to peek#14 copy with their own
  hard designs. (inside an earlier fix: no; the sentence came from the plan review)
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

No bug was found in `occupancy_states()`, `state_checked()`, `states_survey()`,
`states_summary()` or `states_occupancy()`: on all ten fits of the table under Mechanism the
table comes back, a detected site is 1, 0, 1, 1, and every blank row is one the stated rule
blanks. The vignette's three chunk labels are unique in the file.
