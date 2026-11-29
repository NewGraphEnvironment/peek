# Findings — Read the pattern against Statistical Rethinking and BDA3 before it is copied: research/bayesian_alignment.md (#18)

## Issue context

**If we do it:** every inferential choice in the pattern peek#3 set (intervals, no priors, the goodness-of-fit test, the bar, the diagnostics' limits) is marked aligned, differs by design, or should change against Bayesian practice as *Statistical Rethinking* and *Bayesian Data Analysis* teach it, with chapter and page, before four more models copy the pattern. **If we never do:** #11 to #14 inherit those choices unexamined, and a change to the fit object found later is made five times.

## Problem

#3 built single-season occupancy and the pattern every later model follows. The model is a textbook one, wrapped from `unmarked`. What is ours, and what #11 to #14 repeat, are the choices around it, and none has been read against a statistics text. knowledge did this for its tuning method (NewGraphEnvironment/knowledge#185, `research/bayesian_alignment.md` there): one row per step and setting, each with a verdict and a page, and it found three places where the written description was wrong about the code.

## Proposed Solution

`research/bayesian_alignment.md`: the pattern walked against McElreath's *Statistical Rethinking* (2nd ed., 2020) and Gelman et al.'s *Bayesian Data Analysis* (3rd ed., 2013), searched through knowledge's `statistics` store, which already holds both. One row per choice: **aligned**, **differs by design** (peek is maximum likelihood with frequentist recovery tests on purpose, so many rows will read this way), or **should change**, with the chapter and page, and a short passage quoted where it decides the row. No code changes here: what should change becomes its own issue, and the findings go into `CLAUDE.md`'s pattern and the bodies of #11 to #14 before any of them starts.

The starting list. It is a list of predictions, not findings: each row is first read against the code, since knowledge's review found three of its own starting rows wrong that way. Chapters are given only where knowledge's review already cites them; the rest are found in the store.

| what peek does | the frame to read it against |
|---|---|
| a Wald interval on the logit scale, standard error by the delta method (`wald_logit()`) | the quadratic approximation and where it fails; intervals near a boundary |
| maximum likelihood with no prior, so an estimate can sit at 0 or 1 (low detection with few visits: psi biased +0.122, 28% of fits flagged) | regularising priors (ch. 7) |
| a fit run from two starts, the higher likelihood kept | checking a fit instead of trusting the optimiser |
| goodness of fit as a bootstrap chi-square p-value read against 0.05 | predictive checks; model checking without a significance test |
| the bar: mean within 0.02 of the truth and 95% intervals covering it in at least 90% of 1,000 simulated fits | checking a model's inference by simulation |
| diagnostics as pass or fail against fixed limits (within 0.01 of a boundary; smallest eigenvalue above 1e-6) | reporting uncertainty whole, not through a cut |
| AIC on every fit | information criteria and out-of-sample prediction (ch. 7) |
| covariates on psi and p by formula, with nothing said about which covariate belongs where | DAGs and confounds (ch. 5 and 6) |
| "not detected" as a mixture of absent and missed | mixtures and unobserved discrete states (ch. 12 and 15) |
| closure broken: psi biased +0.273 and no check catches it | what an estimate means when the model is wrong |
| no pooling across sites, species or surveys | multilevel models and partial pooling (ch. 13), which bears on #11 (samples within sites) and #14 (species) |
| the rule for a standard design (at least 60 sites, psi 0.3 to 0.7, detection of 0.8 or more) | design and power by simulation |

## Plan

- [ ] Read each row above against the code as it stands (`R/fit-object.R`, `R/pk_fit_occupancy.R`, the four `pk_diag_*()` files, `R/recovery.R`, `R/recovery-occupancy.R`) and correct the list before any book is opened.
- [ ] Search the `statistics` store for each row; write the verdict, the chapter and page, and a quote where a passage decides it.
- [ ] A check script that holds every page-cited quote to its page, as knowledge's `data-raw/bayesian_alignment_check.R` does, with its log committed.
- [ ] `research/bayesian_alignment.md` with the provenance header, and its row in `research/README.md`.
- [ ] One paragraph for each of #11 to #14 on what the verdicts mean for it, written into that issue's body.
- [ ] An issue for each "should change", and `CLAUDE.md`'s pattern revised where a verdict changes how a model is built.

## To settle at this issue's gate

- **Where the store is read from:** knowledge's checkout on this machine (`data/rag/statistics.duckdb`), through the search knowledge's review used. Recommended: read it in place; peek gains no dependency.
- **How far the review reaches:** the built pattern only, or also the designs #11 to #14 propose. Recommended: the built pattern, plus the paragraph per model issue above.
- **The quote check:** reuse knowledge's script from its checkout, or keep a copy here. Recommended: a copy in `data-raw/`, since the research file must be checkable from this repo alone.

## Out of scope

- The occupancy and detection literature (MacKenzie and others): that read waits on NewGraphEnvironment/knowledge#216 and is carried in #8.
- Any change to code or tests.

Relates to #3, #8, #9, #11, #12, #13, #14


## Errors Encountered

| Error | Resolution |
|-------|------------|

## Phase 1: the starting list, read against the code (2026-11-16)

Read at `e329e17`. Each of the issue's twelve rows, what the code does, and whether the row
stood. Line numbers are from the files as they stand; the check script holds the anchors.

| # | the starting row | what the code does | the row |
|---|---|---|---|
| 1 | a Wald interval on the logit scale, standard error by the delta method | The interval's ends are the logit interval's, carried back through `plogis()` (`R/utils.R:13`); the delta method gives only the `se` column (`R/utils.R:12`). A coefficient gets a plain Wald interval on the logit scale (`R/utils.R:22`). With covariates, the `estimates` row is the value at the mean of the design's columns (`R/pk_fit_occupancy.R:224`, `:340`), not a mean of fitted probabilities. A standard error that is not finite gives no interval (`R/utils.R:9`). | sharpened |
| 2 | maximum likelihood with no prior; psi +0.122, 28% flagged | Right. `unmarked::occu()` with no penalty (`R/pk_fit_occupancy.R:295`). `low_p`: bias +0.122, 0.2835 of fits with a failed check, 0.2815 at psi's boundary; among the rest -0.027 (`research/recovery.csv`, `recovery_flags.csv`). "At the boundary" is within 0.01 of 0 or 1 (`R/pk_diag_boundary.R:31`). | stood |
| 3 | a fit run from two starts, the higher likelihood kept | Not quite. The default's fit is kept unless the fit from the data's start has a log-likelihood more than 0.001 higher (`R/pk_fit_occupancy.R:315-318`). A start that errors is dropped and the other kept; both erroring is an error (`:311-314`). The data's start is the share of sites with a detection and the detection rate at those sites, held inside 0.02 and 0.98 (`:283-289`). The goodness-of-fit refits use the same two starts (`:423`). | wrong as written |
| 4 | goodness of fit as a bootstrap chi-square p-value read against 0.05 | Right, with parts the row lacks. Surveys are simulated from the fitted probabilities, one set of values (`R/pk_fit_occupancy.R:414`); each is refitted (`R/pk_diag_gof.R:55`); p = (1 + the number at least as large) / (n + 1) (`:62`); the limit is `alpha`, default 0.05 (`:42`); c-hat goes in the note and nothing uses it (`:64`). 199 simulated surveys by default; `nsim = 0` skips it and the row says so. | sharpened |
| 5 | the bar: mean within 0.02, 95% intervals covering in at least 90% of 1,000 fits | Right, with parts the row lacks. The bar is on the mean error on the probability scale (`R/recovery.R:23`, `:81`). A fit with no interval counts as a miss (`:78`). A fit that raised an error is left out of both (`:63`), and the tests assert there are none on a standard design (`tests/testthat/test-recovery-occupancy.R:75`). 1,000 surveys live from one seed (`:10`), 2,000 logged (`data-raw/recovery_run.R:27`). The tests hold a third limit: at most 0.05 of fits on a standard design with a failed check (`test-recovery-occupancy.R:82`). Every recovery fit runs with the goodness-of-fit check off (`nsim = 0`), so no recovery number counts it. | sharpened |
| 6 | diagnostics as pass or fail against fixed limits (0.01; 1e-6) | Nine rows, each with its `value` and `limit` kept beside `pass` (`R/fit-object.R:39-44`): the optimiser's code is 0; the Hessian's smallest eigenvalue is above 1e-6 (`R/pk_diag_convergence.R:35`); no standard error is missing; psi and p are each at least 0.01 from 0 and 1, read on the `estimates` row, so at the mean of the covariates; three counts are at least 1 (`R/pk_fit_occupancy.R:368-370`); the goodness-of-fit p-value is at least 0.05. A failed check never stops the fit (`:115`). | sharpened |
| 7 | AIC on every fit | Right (`R/pk_fit_occupancy.R:352`). Nothing in peek compares two fits or reads `aic`: it is reported only. | stood |
| 8 | covariates by formula, with nothing said about which covariate belongs where | The code says one thing: psi may use site covariates only (`R/pk_fit_occupancy.R:169-171`), p may use site and visit covariates. An offset and a random effect are refused (`:130-138`). A function of a covariate is worked out from the data the fit keeps (`:235`). A covariate missing at a visited site, or at a visit made, is refused (`:180`, `:196`). Nothing is said about which covariate causes what. | wrong in part |
| 9 | "not detected" as a mixture of absent and missed | Right. The likelihood is unmarked's; in peek's own code the mixture is in the chi-square's expected counts (`R/pk_fit_occupancy.R:396`) and the simulator (`R/pk_sim_occupancy.R:96`). The fit carries psi for every site (`:357`) and no probability that a site with no detection holds the species. | stood, with a gap |
| 10 | closure broken: psi biased +0.273 and no check catches it | The bias is right (+0.273, coverage 0.0525). 0.1175 of fits do fail a check (the Hessian and psi's boundary) and the goodness-of-fit check rejects 0.130 of surveys, so no check catches it reliably: about 0.88 of fits come back with every check passed. | sharpened |
| 11 | no pooling across sites, species or surveys | Right. `(1 \| g)` is refused by name (`R/pk_fit_occupancy.R:133`). | stood |
| 12 | the rule for a standard design (at least 60 sites, psi 0.3 to 0.7, detection of 0.8 or more) | The 0.8 is the chance that the visits made detect the species at least once at a site that holds it, `1 - prod(1 - p)` (`R/recovery-occupancy.R:4-6`, `:18`; measured in `test-recovery-occupancy.R:37-43`), not a per-visit detection: `long_weak` is standard with p 0.15. The tests hold every design to the rule. | wrong as written |

Three of twelve were wrong as written or in part (3, 8, 12), five were sharpened, four stood.

### Choices the starting list lacks

- Recovery fits run with the goodness-of-fit check off (`recovery_gof_off`), and its power is
  measured apart, on four scenarios.
- The estimate at the mean of the covariates (`estimate_at_mean`), which is also what the
  boundary check reads.
- Who is counted: errored fits left out, a missing interval a miss, "among the rest"
  conditioning on every check passing (`bar_errors_left_out`, `bar_coverage`, `bar_among_the_rest`).
- The Monte Carlo error reported beside each bias (`bar_mc_error`), and one fixed seed.
- The share of fits with a failed check on a standard design, at most 0.05 (`recovery_false_alarm`).
- What the truth is: the value a survey was simulated from, not the share of its sites that
  held the species (`estimand_parameter`); under broken closure both are reported.
- The logged run refuses to write when a standard design misses the bar (`bar_refuses`).
- Visits not made are left out of the likelihood (`missing_visit`); a missing covariate is
  refused, never filled (`missing_covariate`).
- No detection where the species is absent (`no_false_positive`).
- An offset is refused (`offset_refused`), so effort enters as a covariate or not at all.
- c-hat reported and used for nothing (`gof_chat`); the 0.95 default (`interval_level`).

### The choices, each with the line that makes it

50 ids. Each anchor occurs once in its file (checked 2026-11-16; the check script holds it).

| id | where | the line |
|---|---|---|
| `interval_wald_logit` | `R/utils.R:13` | `lower = stats::plogis(eta - z * se_eta),` |
| `se_delta` | `R/utils.R:12` | `se = se_eta * est * (1 - est),` |
| `interval_coefficient` | `R/utils.R:22` | `data.frame(estimate = eta, se = se_eta, lower = eta - z * se_eta, upper = eta + z * se_eta)` |
| `interval_level` | `R/pk_fit_occupancy.R:97` | `site = NULL, visit = NULL, level = 0.95, nsim = 199) {` |
| `interval_missing` | `R/utils.R:9` | `se_eta[!ok] <- NA_real_` |
| `estimate_at_mean` | `R/pk_fit_occupancy.R:224` | `d_psi$x_mean <- colMeans(d_psi$x)` |
| `likelihood_no_prior` | `R/pk_fit_occupancy.R:295` | `unmarked::occu(d$frame$formula, data = umf, se = TRUE)` |
| `boundary_limit` | `R/pk_diag_boundary.R:31` | `pk_diag_boundary <- function(fit, distance = 0.01) {` |
| `two_starts` | `R/pk_fit_occupancy.R:318` | `if (length(fits) == 2 && nll[["data"]] < nll[["default"]] - margin) start <- "data"` |
| `start_from_data` | `R/pk_fit_occupancy.R:286` | `if (!is.na(i_psi0)) from_data[i_psi0] <- stats::qlogis(clamp(mean(detected)))` |
| `optimiser_code` | `R/pk_diag_convergence.R:44` | `diagnostics_row("optimiser", code, 0, !is.na(code) && code == 0, note),` |
| `hessian_limit` | `R/pk_diag_convergence.R:35` | `limit_hessian <- 1e-6` |
| `se_finite` | `R/pk_diag_convergence.R:46` | `diagnostics_row("standard_errors", se_bad, 0, se_bad == 0)` |
| `sample_checks` | `R/pk_fit_occupancy.R:368` | `diagnostics_row("sites_with_detection", detected, 1, detected >= 1),` |
| `gof_statistic` | `R/pk_fit_occupancy.R:398` | `total <- total + sum((observed - expected)^2 / expected) + (length(i) - sum(expected))` |
| `gof_simulate_plugin` | `R/pk_fit_occupancy.R:414` | `sim <- pk_sim_occupancy(nrow(y), ncol(y), psi = fit$fitted$psi, p = p)` |
| `gof_refit` | `R/pk_diag_gof.R:55` | `fitted_sim <- tryCatch(gof_refit(fit, y_sim), error = function(e) NULL)` |
| `gof_p_value` | `R/pk_diag_gof.R:62` | `p_value <- (1 + sum(simulated[ok] >= observed)) / (sum(ok) + 1)` |
| `gof_alpha` | `R/pk_diag_gof.R:42` | `pk_diag_gof <- function(fit, nsim = 199, alpha = 0.05) {` |
| `gof_chat` | `R/pk_diag_gof.R:64` | `"chi-square %.1f, c-hat %.2f, %d simulated surveys", observed, observed / mean(simulated[ok]), sum(ok)` |
| `diag_pass_fail` | `R/fit-object.R:42` | `pass = as.logical(pass), note = note` |
| `diag_with_every_fit` | `R/pk_fit_occupancy.R:115` | `fit$diagnostics <- diagnostics_all(fit, nsim)` |
| `bar` | `R/recovery.R:23` | `recovery_bar <- c(bias = 0.02, coverage = 0.90)` |
| `bar_mean_error` | `R/recovery.R:81` | `parameter = x$parameter[1], truth = mean(x$truth), mean = mean(x$estimate), bias = mean(err),` |
| `bar_coverage` | `R/recovery.R:78` | `covered <- !is.na(x$lower) & !is.na(x$upper) & x$lower <= x$truth & x$truth <= x$upper` |
| `bar_mc_error` | `R/recovery.R:82` | `mcse = stats::sd(err) / sqrt(nrow(x)), coverage = mean(covered), n = nrow(x),` |
| `bar_errors_left_out` | `R/recovery.R:63` | `fit <- tryCatch(suppressWarnings(d$fit(sim)), error = function(e) NULL)` |
| `bar_among_the_rest` | `R/recovery.R:79` | `rest <- !x$flagged` |
| `bar_refuses` | `data-raw/recovery_run.R:88` | `stop("a standard design misses the bar at ", reps, " replicates; nothing was written")` |
| `recovery_gof_off` | `R/recovery-occupancy.R:94` | `pk_fit_occupancy(sim$y, psi = ~elev, p = ~ log(days), site = sim$site, visit = sim$visit, nsim = 0)` |
| `recovery_live` | `tests/testthat/test-recovery-occupancy.R:10` | `peek:::recovery_run("occupancy", design, reps = 1000, seed = 20261115)` |
| `recovery_logged` | `data-raw/recovery_run.R:27` | `reps <- if (length(args) >= 2) as.integer(args[[2]]) else 2000L` |
| `recovery_false_alarm` | `tests/testthat/test-recovery-occupancy.R:82` | `expect_lte(flag_share(r, "any"), 0.05)` |
| `standard_rule` | `R/recovery-occupancy.R:18` | `recovery_rule_occupancy <- c(sites = 60, psi_low = 0.3, psi_high = 0.7, detected = 0.8)` |
| `hard_case_measured` | `tests/testthat/test-recovery-occupancy.R:93` | `expect_gt(psi$bias, 0.05)` |
| `estimand_parameter` | `R/recovery-occupancy.R:36` | `cbind(data.frame(parameter = c("psi", "p"), truth = c(psi, p)), pick(fit$estimates))` |
| `sim_truth` | `R/pk_sim_occupancy.R:102` | `attr(y, "truth") <- list(psi = psi, p = p_mat, z = z, turnover = turnover)` |
| `aic` | `R/pk_fit_occupancy.R:352` | `aic = 2 * m@negLogLike + 2 * length(key),` |
| `covariate_place` | `R/pk_fit_occupancy.R:169` | `if (length(bad <- intersect(vars_psi, names(visit)))) {` |
| `design_from_kept_data` | `R/pk_fit_occupancy.R:235` | `d_p <- design_build(p, drop_unused(long[rows_p, , drop = FALSE]))` |
| `offset_refused` | `R/pk_fit_occupancy.R:130` | `if (!is.null(attr(stats::terms(part[[2]]), "offset"))) {` |
| `missing_visit` | `R/pk_fit_occupancy.R:212` | `made <- as.vector(t(!is.na(y)))` |
| `missing_covariate` | `R/pk_fit_occupancy.R:196` | `if (length(site_used) && anyNA(site[site_used])) {` |
| `state_summed_out` | `R/pk_fit_occupancy.R:396` | `sum(psi[i] * lik + (1 - psi[i]) * all(h == 0))` |
| `no_site_state` | `R/pk_fit_occupancy.R:357` | `fitted = list(psi = unname(stats::plogis(drop(d$psi$x %*% b_psi))), p = p_fitted)` |
| `no_false_positive` | `R/pk_sim_occupancy.R:96` | `y <- matrix(stats::rbinom(n_site * n_visit, 1L, p_mat), n_site, n_visit) * z` |
| `closure_case` | `R/recovery-occupancy.R:44` | `closure <- list(sites = 100, visits = 8, psi = 0.5, p = 0.3, turnover = 0.3)` |
| `heterogeneity_case` | `R/recovery-occupancy.R:165` | `differs = list(what = "detection differs among sites", sites = 100, visits = 8, psi = 0.5, p = c(0.6, 0.1),` |
| `falling_p_case` | `R/recovery-occupancy.R:45` | `falling <- list(sites = 150, visits = 3, psi = 0.7, p = c(0.6, 0.4, 0.2))` |
| `no_pooling` | `R/pk_fit_occupancy.R:133` | `if (any(c("\|", "\|\|") %in% all.names(part[[2]]))) {` |

### The pattern's bullets (`CLAUDE.md`, "The pattern every model follows")

| bullet | its rows |
|---|---|
| A fit is a `pk_fit` | `interval_wald_logit`, `se_delta`, `interval_coefficient`, `interval_level`, `estimate_at_mean`, `aic`, `no_site_state` |
| Fits take plain arrays and simulations return them, with the truth | `sim_truth`, `estimand_parameter` |
| Diagnostics come back with every fit | `diag_with_every_fit`, `diag_pass_fail`, `optimiser_code`, `hessian_limit`, `se_finite`, `boundary_limit`, `sample_checks`, the six `gof_*` |
| A fact is written once | no statistical choice |
| Recovery is tested live | `bar`, `bar_mean_error`, `bar_coverage`, `bar_mc_error`, `bar_errors_left_out`, `bar_among_the_rest`, `recovery_live`, `recovery_gof_off`, `recovery_false_alarm`, `standard_rule`, `hard_case_measured`, the three `*_case` |
| A threshold is never loosened to pass | `bar_refuses` |
| Tests are shown red; the evidence is logged | `recovery_logged`; showing a test red is software testing, no statistical choice |
| One article per model | no statistical choice |
| One design | `design_from_kept_data`, `covariate_place`, `offset_refused`, `no_pooling`, `missing_visit`, `missing_covariate` |
| A wrapped package is checked, not trusted | `two_starts`, `start_from_data`, `likelihood_no_prior` |

`state_summed_out` and `no_false_positive` are the model's own (MacKenzie et al. 2002), not the
pattern's; they are rows because the issue's list names the mixture.

## Phase 2: the instrument (2026-11-16)

### Where the script came from

knowledge's checkout on this machine sits on a branch behind its `main`, and the script there is
an older one. The copy is from knowledge's `origin/main` at `86088f67` (the file last changed at
`b2b94fc1`, 2026-11-13), which blanks inline code with letters so an apostrophe after it still
follows a word. The quote half is kept as written apart from two lines rewrapped; its handling
of an `.Rmd` article is left out. The coverage half is new: one table, `## The choices`, four
cells a row.

Three things the coverage half holds that the plan did not list, added because each is a count
the plan otherwise left to reading:

- a `should change` row names an issue (`#N`) and is listed by its id under
  `## What should change`, and nothing with another verdict is listed there (this is Phase 5's
  "count the rows and the issues; they must match", made a check);
- a row has four cells, so a `|` inside a cell fails instead of shifting the verdict;
- `## The starting list` has twelve rows.

So the `should change` issues are filed before the check's passing run, not after it: Phase 5's
first item moves ahead of Phase 4's second.

### The check shown red

`data-raw/logs/bayesian_alignment/20261116_bayesian_alignment_check_planted-defects.txt`. A
fixture the check passes (all 50 choices, two quotes known to be on their pages), then one
defect a run, on copies in the scratchpad; the repo's script and tree were not touched.

| defect | exit | what it said |
|---|---|---|
| none (the fixture) | 0 | PASS |
| a wrong page | 1 | passage not on the page |
| a made-up word in a quote | 1 | passage not on the page |
| a one-word fragment after an ellipsis | 1 | a fragment under 4 words |
| a quote outside the checked form | 1 | a quote mark within 200 characters of a page citation |
| a wrong page offset | 1 | the page's head or foot does not carry its number |
| an anchor cited on the wrong line | 1 | cites `R/utils.R:14` but its anchor is at `R/utils.R:12` |
| an anchor gone from the code | 1 | its anchor occurs 0 times |
| a missing row | 1 | no row |
| a duplicate row | 1 | more than one row |
| a verdict only in a row's prose | 1 | last cell is not one verdict |
| a `should change` with no issue | 1 | names no issue |
| a `should change` not listed | 1 | no mention under What should change |
| listed there with another verdict | 1 | whose verdict is not should change |
| a `\|` inside a cell | 1 | 5 cells, not 4 |
| eleven starting rows | 1 | 11 rows, not 12 |
| a checked quote dropped, the count unchanged | 1 | 1 quotes checked where 2 are expected |
| knowledge's verdict word `differs` | 1 | last cell is not one verdict |

### What the check cannot see

- Whether a row's words are true of the line it cites, or of the page it cites: the review
  rounds re-read those.
- A page cited without a quote.
- A change to what a function means around an anchor that still stands on its line.
- The enumeration reads `p 0.3` as a page citation, so a quote mark near a detection
  probability written that way fails falsely; the file writes `p = 0.3`.

### Pre-flight for the reading

- cred 0.7.0, ragnar 0.3.0.9000, duckdb 1.5.6; the embedding service answers with
  `nomic-embed-text`.
- The store: `statistics.duckdb` in the `knowledge-stats` worktree, md5
  `75f15d9af1d6de482b73dc8330343135`, equal to the bucket manifest's entry (4 documents, 6,579
  chunks, 768-wide `nomic-embed-text`, pushed 2026-11-10T16:51:46Z). Opened by full path,
  read-only, verification off.
- A test query ("quadratic approximation fails near a boundary of the parameter space") returned
  seven `hybrid` rows, four from BDA3 and three from Rethinking.
- The store's other two documents (a river temperature paper and an introduction to coding
  Bayesian models) are not read against: the issue names two books.
- Both PDFs are at the attachment keys the script names; `pdftotext` 26.08.0.

## The plan review, folded in (2026-11-16)

`review-plan.md` has every finding and what was done. What it changed here:

- **The check grew**, before any row was written: several anchors a choice; patterns that must
  match no code (`absent`) and counts that must agree (`every`); a denominator read from the
  code (21 settings: every numeric default of an exported function, `recovery_bar`,
  `recovery_rule_occupancy`, every check name in `recovery_flags.csv`), each owned by a row
  that states its value; numbers to three or four decimals held to the CSVs; every page
  citation naming its book and chapter, on a page the PDF has, and equal to the list of pages
  read. Six verdicts.
- **The runner asserts what each defect says**, not only that the check exits 1: 36 defects,
  each with the FAIL text expected of it and no other. Asserting that found two defects in the
  check itself that the exit code had hidden (rows below).
- **`gof, 0` in `research/recovery_flags.csv`** (finding 6, confirmed): a check that was not run
  is printed as a share of 0, the same as a check that never failed.
- **The live and the logged runs share a seed**, so the live 1,000 surveys of a design are the
  logged run's first 1,000 (from the code: `set.seed(seed)` at the head of each design's run).
- **Test suite, once, at `08cd863`:** `[ FAIL 0 | WARN 0 | SKIP 0 | PASS 595 ]`. Nothing under
  `R/` or `tests/` is changed by this branch.

| Error | Resolution |
|-------|------------|
| A Phase 1 commit that held only the progress note: a quoting error stopped the table step and the later commands, joined with `;`, still ran and committed. | Each step after a generator now ends `\|\| exit 1`; the unpushed commit was amended with the findings and the ticks. |
| The clean fixture failed the new pages check: `regmatches(line, gregexpr(..., sub(..., line)))` took matches from one string at positions found in another. | Match and extract on the same string. Found because the runner now requires the clean fixture to exit 0 with no FAIL line. |
| A setting no row owns crashed the check instead of failing it: `owners[[k]]` on a named character vector with an absent name is an error. | Test `k %in% names(owners)` first. Found because the runner requires a FAIL line with the expected text, and a crash prints none. |

## Phase 3: the reading (2026-11-16)

Each topic was searched through the store (`crd_search`, every row `hybrid`), which gave the
page; the page was then read from the PDF. The store's text drops most word spaces and reads
tables as pipes, so it locates and is never quoted from. 17 pages of Rethinking and 23 of BDA3
are cited, each read; 28 passages are quoted and all 28 are on their pages by the check.

What the books do not reach, found by reading and not assumed: occupancy models beyond a
mention (Rethinking p. 499), closure, the parametric bootstrap (BDA3 p. 96 names the bootstrap
among nonparametric methods and sets it aside), c-hat, an optimiser's convergence code, a false
detection. The plan review predicted Rethinking would not reach the Hessian; it does (p. 44).

A sentence not used, kept as a wrong turn: BDA3 p. 96, "we find it more satisfactory to
construct a joint probability distribution and check it against the data ... than to construct
an estimator and evaluate its frequency properties", reads as a verdict on the bar. It is said
of nonparametric methods with no probability model, and peek has one; quoting it against the
bar would have misread it. The bar's row rests on pp. 91-92 and 270.

### Two behaviours measured for the review (one fit each)

```r
pkgload::load_all()
# a boundary: one detection in three visits at each of 30 sites (the example in ?pk_diag_boundary)
y <- matrix(0L, 30, 3); y[cbind(1:30, rep(1:3, 10))] <- 1L
pk_fit_occupancy(y, nsim = 0)$estimates
#>   psi 0.9999769  se 0.0008772067  lower 1.951309e-28  upper 1.0000000
# a factor covariate: a detection for each of three passes
pass <- matrix(as.character(rep(1:3, each = 50)), 50, 3)
set.seed(1); yy <- pk_sim_occupancy(50, 3, 0.7, c(0.6, 0.4, 0.2))
g <- pk_fit_occupancy(yy, p = ~pass, visit = list(pass = pass), nsim = 0)
g$estimates                     #> p 0.3059013
predict(g, data.frame(pass = c("1", "2", "3")), parameter = "p")   #> 0.5287708 0.2528902 0.1839204
mean(g$fitted$p)                #> 0.3218605
```

### Verdicts, first draft (before the review rounds)

50 rows: aligned 27, differs by design 5, differs 5, should change 6, outside the books 5, no
bearing 2. The six `should change` rows make five issues, filed after the last review round.

## Review round 1 (2026-11-16): two reviewers, both acted on in full

`review-round1-code.md` (the check) and `review-round1-meaning.md` (every row against its line
and its pages). Each claim that would become a filed issue was reproduced here before it was
acted on.

### The check (11 findings: 1 bug, 10 guards narrower than their claim; all taken)

| # | finding | what changed |
|---|---|---|
| 1 | bug: `[+-−]` in the number pattern is a range from `+` to the minus sign, so every number read as signed and `<0.2815` stopped the run with an error | the hyphen leads the class; a number that cannot be read is a FAIL, not a stop; the fixture now holds an unsigned number and one after `<` |
| 2 | the pages check read only `p.` or `pp.` and one number or range: a list, `page 44`, `p 44`, `P. 44`, an em dash and the chapter were unread | any other form fails; a list fails; the chapter is held to the page's running head where it gives one (97 citations held) |
| 3 | text below `## The pages read` was read by no page or number check, and neither had a floor | that section must be last; each check fails when it read nothing |
| 4 | an anchor matched as part of any line, comments included, so a changed value kept in a comment still passed | an anchor is one whole line, there once |
| 5 | an `absent` pattern was narrower than its row's sentence, with no positive control | `mentions`: the count of lines of code that mention the thing at all, held to the count the row was written against; planted in the code |
| 6 | the denominator saw literal numeric defaults only, and check names from the last logged run only | any default holding a number; check names from the code and the log |
| 7 | "names an issue" was any `#N` in the row | `Issue #N` in the row and the same number on its line under What should change |
| 8 | the numbers check held less than its header said | three or more decimals, any size, after a code span; the header now says what it does not hold |
| 9 | a log named a commit with no word on whether the tree was that commit's | the log says whether the file and the code it read were as committed |
| 10 | the planted-defect runner was in no commit and its log named a stale script | `data-raw/bayesian_alignment_mutate.py` and `bayesian_alignment_fixture.R` are committed; 55 defects, six of them planted in the package's code in a worktree |
| 11 | four statements the code did not bear out | each corrected |

### The meaning audit (all 50 rows judged; acted on in full)

Reproduced here before acting:

```r
pkgload::load_all()
stop_after <- function(y) {   # no visit to a site after its first detection
  for (r in seq_len(nrow(y))) {
    f <- which(y[r, ] == 1)[1]
    if (!is.na(f) && f < ncol(y)) y[r, (f + 1):ncol(y)] <- NA
  }
  y
}
set.seed(11)   # 200 surveys of 200 sites, 6 visits, psi 0.5, p 0.4: the fit
#> mean psi 0.5054, coverage 0.945
set.seed(12)   # 12 surveys of 100 sites, 5 visits, nsim = 39: the goodness-of-fit p-value
#> 0.025 twelve times, the smallest value 39 simulated surveys allow: 12 of 12 rejected
set.seed(3); elev <- rnorm(80)   # occupancy that switches at elev = 0, p 0.9
y <- pk_sim_occupancy(80, 4, psi = as.numeric(elev > 0), p = 0.9)
f <- pk_fit_occupancy(y, psi = ~elev, site = data.frame(elev = elev), nsim = 0)
#> boundary passes for psi (0.377) and p; 0.9625 of sites fitted within 0.01 of 0 or 1
"occuPEN" %in% getNamespaceExports("unmarked")   #> TRUE (unmarked 1.5.2)
```

What the audit changed:

- **Two of my arguments were wrong.** A protocol that stops after a detection does not break
  the fit: a visit skipped for what earlier visits showed is ignorable (BDA3 p. 450). What it
  breaks is the goodness-of-fit check, which had no row; it has one now, `gof_keeps_missing`,
  and it should change. And the headline row with covariates is not tied to how the design is
  coded: it is the mean fitted logit carried back, the same under any coding. It is a
  convention (`differs`); the defect inside it is that the boundary check reads only that row,
  now its own row, `boundary_reads_headline`.
- **A page I had not read is the direct one for the boundary.** BDA3 ch. 16, p. 412, on
  separation in logistic regression: an estimate that ran to the edge "and its standard error
  are essentially meaningless". It replaces ch. 13 as the support for `se_delta` and
  `boundary_limit`; ch. 13's priors are for a hierarchical variance and are an analogy.
- **Verdicts moved:** `estimate_at_mean` to differs; `boundary_limit` to aligned (the limit is
  the right flag; the remedy is a measurement, filed apart and not as a change); `gof_alpha`,
  `no_pooling`, `offset_refused`, `missing_covariate` to differs (no decision is on record for
  the middle two); `estimand_parameter` to aligned; `hard_case_measured` to no bearing.
- **Three rows added:** `boundary_reads_headline`, `gof_keeps_missing`, `visits_independent`.
  The other five missing choices are folded into the rows they belong to.
- **Quotes dropped or reframed** where the passage did not make the point: Rethinking p. 328
  (a proper prior, applied to no prior), p. 161's sentence on two criteria, BDA3 p. 315's
  caption; BDA3 p. 90 and p. 96 moved to #13's paragraph, where each is the case in hand.
- **The four model paragraphs rewritten** against what each issue plans.

Verdicts after round 1, 53 rows: aligned 27, differs 9, differs by design 3, should change 5,
outside the books 6, no bearing 3. Five should-change rows in four issues, and one
measurement.

## Review round 2 (2026-11-16)

### The meaning audit (`review-round2-meaning.md`)

It re-read all 39 pages and every cited line, and re-ran the probes. Round 1's two substantive
errors are gone with no twin left, and no verdict is wrong on a reading of its page. One
verdict moved and several sentences were stronger than their sources; all taken.

- **`boundary_reads_headline` left out half of what its fit showed** (inside round 1's fix): the
  fit that passed `boundary` also failed `optimiser`, which round 1 had said and the rewrite
  dropped. Reproduced here on 200 surveys (code below): `boundary` passed 81, `optimiser` failed
  190, every check passed 4. The row, the prose and "In brief" now say a check that misses, not
  a fit that arrives unwarned, and the row cites BDA3 p. 412 (the slope has run away, which is
  separation).
- **`bar_errors_left_out` was `no bearing` while its change was listed under What should
  change** (inside round 1's fix): now `should change`. Six rows, four issues.
- **"What to measure" would have flattered the penalty**: `unmarked::occuPEN()`'s penalty for
  an intercept-only model pulls each logit toward 0, a probability of one half, which is the
  true occupancy in two of the three hard designs. The file and the issue now say the
  measurement needs designs whose truth is elsewhere and a penalty fixed before results.
- **Two sentences taken whole from round 1's reviewer were too strong** (a reviewer can be wrong
  too): a lower bound "cannot meet" a coverage bar "by construction" (now "may not", and #14
  plans to measure it); BDA3 p. 90 as "the case" for #13 (now an analogy: #13 has no model).
- Smaller: "nobody decided" is "no decision on record"; #12's separation is "like the case";
  "can print" at a boundary; `sample_checks` cites p. 91 for an estimate at the edge;
  `diag_pass_fail` no longer carries a page about one check to all nine; the AIC caution is for
  a fit at a boundary; the Limits bullet names the four rows held by a count of mentions.

```r
pkgload::load_all()
set.seed(21)   # 200 surveys a covariate splits: occupied where elev > 0, empty elsewhere
res <- t(sapply(1:200, function(i) {
  elev <- rnorm(80)
  y <- pk_sim_occupancy(80, 4, psi = as.numeric(elev > 0), p = 0.9)
  f <- suppressWarnings(pk_fit_occupancy(y, psi = ~elev, site = data.frame(elev = elev), nsim = 0))
  d <- f$diagnostics; fl <- !is.na(d$pass) & !d$pass
  c(boundary_pass = !any(fl[d$check == "boundary"]), optimiser_fail = fl[d$check == "optimiser"],
    all_pass = !any(fl))
}))
colSums(res)   #> boundary_pass 81, optimiser_fail 190, all_pass 4

# the two stop-after-detection runs of round 1, in full (stop_after() as above)
set.seed(11)
est <- t(sapply(1:200, function(i) {
  e <- pk_fit_occupancy(stop_after(pk_sim_occupancy(200, 6, 0.5, 0.4)), nsim = 0)$estimates
  c(e$estimate[1], e$lower[1] <= 0.5 & 0.5 <= e$upper[1])
}))
c(mean(est[, 1]), mean(est[, 2]))   #> 0.5054 0.945
set.seed(12)
sapply(1:12, function(i) {
  pk_fit_occupancy(stop_after(pk_sim_occupancy(100, 5, 0.5, 0.4)), nsim = 39)$diagnostics$value[9]
})   #> 0.025 twelve times
```

### The check, round 2 (`review-round2-code.md`: 1 bug, 9 guards narrower than their claim; 8 inside round 1's fixes)

Eight of ten findings sat inside a fix from the round before, so the fixes this time change the
design, not the instances. The mechanism the two rounds share: **a guard that recognises a thing
by a list of the ways it can be written is as wide as the list.** Each round-1 fix lengthened a
list (page forms, default forms, call forms, word lists, the lines a status asks about), and
round 2 found the next form off each. Three answers, by what the guard is for:

- **Ask the thing itself, not its source.** The settings are now read from the loaded package:
  `formals()` of every export, the recovery objects, and the `check` column of a small fit. No
  form of writing a default or a check can be missed, since none is parsed.
- **Read one form, and fail everything that looks like the thing and is not in it.** Page
  citations: one form is read; any other `p`-word before a number, anything numeric following a
  citation, a code span left open, a fenced block, and any line under the last section that is
  not a list all fail. The git state is the whole tree's.
- **Where neither can be done, say the guard is a tripwire.** The count of lines that mention a
  word (`mentions`), the number pool, and "a row holds its value" are stated in the header as
  what they are, with what they cannot see.

| # | finding | what changed |
|---|---|---|
| 1 | bug: the issue number was looked for on the one line naming the id, and the file's list items wrap, so a correct file would have failed once the issues were filed | an item is its lines together; the fixture's item wraps; a copy of the real file with numbers written in passes |
| 2 | text under the last section, with no `##` heading, was read by nothing | every line there is a list of pages or free of numbers and headings |
| 3 | dashes, separators, narrow spaces, a wrapped blockquote and a long number were unread, and one stopped the run | any Unicode space; a blockquote's marker dropped; anything numeric after a citation fails; four digits at most |
| 4 | one stray backtick hid the rest of the file from two checks | code is blanked a line at a time, and an odd count on a line fails |
| 5 | the git state asked about fewer files than the check reads, and stopped the run with git missing | the whole tree, untracked files included; a failure to ask is reported, not raised |
| 6 | a planted case passed on any one of several messages, so four guards could be deleted with the runner still green | one cause a case; a case two guards see must show both; the runner holds every `bad()` in the check to a case (49: 48 seen red, 1 unreachable, with its reason) |
| 7 | the denominator missed defaults and check names written other ways | asked of the loaded package |
| 8 | the word lists missed `occuPEN` and `bup` | added, and the header calls the guard a tripwire |
| 9 | the runner's log had two lines typed by hand, and a temp directory survived a failure | the runner prints its own header and cleans up in a `finally` |
| 10 | "1,000" satisfied a setting of 0 | a number is read with its thousands separator |

Planted defects: 89, each as expected, eleven of them in the package's code.

## Review round 3 (2026-11-16)

### The meaning audit (`review-round3-meaning.md`)

No verdict among the 53 rows is wrong. One changed sentence was wrong, and several were stronger
than their sources; the audit named the mechanism, and the fix this time follows it.

**The mechanism.** The file says a fact up to five times (its row, "Where it stands", "In
brief", "What should change", a model paragraph), and the check holds only the row. Three habits
act on that: a copy is written from the neighbouring copy and loses a qualifier each time; a fix
is made where the reviewer pointed, in the reviewer's words, so twins survive and the reviewer's
sentence enters as if it were a source; and a count from a probe gets a sizing word, which the
next reviewer pushes the other way.

What was done, by the mechanism and not by the list:

- **Every flagged phrase was grepped for its twins** before it was changed (`nobody decided`,
  `nearer the bar`, `it prints`, `does not harm`), and each copy changed.
- **Each of the reviewer's proposed sentences was re-derived before use.** Re-run here:
  of 200 fits to surveys a covariate splits, `boundary` passed 81; in 77 of the 81 `optimiser`
  failed (code 1, the iteration limit, in 190 of the 200) and no other check failed in any fit;
  4 came back with every check passed. `unmarked::occuPEN()`: `lambda` defaults to 0;
  `pen.type` is Bayes, Ridge or MPLE; Ridge stops with "Ridge requires covariates"; under Bayes
  one low-detection survey gave occupancy 0.999, 0.492, 0.348 and detection 0.040, 0.089, 0.153
  at `lambda` 0, 0.5, 2. Five designs are hard, with true occupancy 0.5, 0.5, 0.1, 0.5, 0.7.
- **Sizing words came out, counts went in.** "Most often", "nearly all" and "a check that
  misses, more than a fit that arrives unwarned" are gone; the row and its prose give 81, 77
  and 4, and say they are one construction.
- **"In brief" now names the row behind each sentence about a change**, and carries no number
  that is not in a row.

**The enumeration that ends it.** Every sentence of "In brief" and of the four model
paragraphs, with the row it rests on. A sentence with no row states only what the review did,
or what an issue plans (read from the issue's body on 2026-11-16).

| where | sentence, in short | rests on |
|---|---|---|
| In brief, read | what peek fits and the five parts of the pattern | `interval_wald_logit`, `two_starts`, `diag_with_every_fit`, `gof_refit`, `bar` |
| | fifty-three choices, each tied to a line | the table's count, held by the check |
| In brief, stands | recovery of known values before a fit is trusted | `bar` |
| | the optimiser checked: starts, a crude estimate, the curvature | `two_starts`, `start_from_data`, `hessian_limit`, `se_finite` |
| | the interval on the better scale | `interval_wald_logit` |
| | a failed check comes back with the fit | `diag_with_every_fit` |
| | a broken assumption is measured and said | `closure_case`, `falling_p_case` |
| In brief, differs | three decisions on the record | `likelihood_no_prior`, `gof_simulate_plugin`, `bar_coverage` |
| | +0.122, and 0.2815 at the boundary | `boundary_limit`, `bar_among_the_rest` |
| | nine more rows differ; four named; none names a decision | the nine `differs` rows: `interval_level`, `estimate_at_mean`, `gof_statistic`, `gof_alpha`, `diag_pass_fail`, `covariate_place`, `offset_refused`, `missing_covariate`, `no_pooling` |
| In brief, change | six rows in four issues | the six `should change` rows; the four items of "What should change" |
| | six sentences, one a row | each names its row |
| In brief, measure | BDA3 proposes a weak prior; not measured here | `likelihood_no_prior` |
| In brief, is not | what neither book teaches | `gof_refit`, `gof_chat`, `closure_case`, `no_false_positive`, `visits_independent` |
| #11 | own likelihood and optimiser, `goccu()` a gate question | the issue; `two_starts`, `start_from_data`, `hessian_limit` |
| | covariates on three parameters; a hard case at a boundary | the issue; `estimate_at_mean`, `boundary_reads_headline`, `se_delta` |
| | two unseen states | `no_site_state` |
| | one sample a site is a flat likelihood | `sample_checks` |
| | a statistic for its own failure | `gof_statistic` |
| | a skipping protocol: the likelihood stands, the estimate is unmeasured here | `gof_keeps_missing` |
| | its optimiser can raise | `bar_errors_left_out` |
| | contamination | `no_false_positive` |
| #12 | abundance as a parameter is a statement about a site | the issue; `estimate_at_mean` |
| | catches that do not decline are like separation | `boundary_limit`, `se_delta` |
| | leaving such sites out is selection; a rule should say how many | `bar_among_the_rest`; the issue leaves the rule to its gate |
| | the interval's scale | `interval_wald_logit` |
| | a fixed number of passes; a stopping rule if one ever comes | the issue; `gof_keeps_missing` |
| | its optimiser can raise | `bar_errors_left_out` |
| #13 | no likelihood: four parts of the pattern hold nothing | `aic`, `two_starts`, `gof_refit` |
| | an estimator judged by frequency properties (BDA3 p. 96) | the quote, checked on its page; `bar` |
| | a true overlap of 1; a flag on the estimate would not fire | the issue; `boundary_limit` |
| | the analogy of a true value on the boundary (BDA3 p. 90) | the quote, checked on its page |
| | its interval there is measured, not assumed | `bar_coverage` |
| #14 | no likelihood; the wrapped package's interval | the issue; `aic`, `gof_refit` |
| | estimators, not a model; the books' nearest offer is pooling | `no_pooling`; what is outside the books goes to #8 |
| | a lower bound may not meet a two-sided bar; the issue measures it | `bar_coverage`; the issue |
| | which truth | `estimand_parameter` |

Four sentences changed in making this table, each because it held a fact no row or issue
carried: "for most of the nine no decision is on record" (now a statement about the rows);
"Removal is the protocol most likely to stop early" (the issue plans a fixed number of
passes); "the estimators it wraps are built from counts taken over all species together" (a
fact about the wrapped package that this review did not read); and "closure" as outside the
books, which was only in the prose and is now in its row.

### The check, round 3 (`review-round3-code.md`: nine findings, none a bug; seven inside round 2's fixes)

Nothing it found makes the real file pass or fail wrongly. It named the mechanism one level
deeper than round 2's fix had: **a guard leaks when its denominator comes from its own
recogniser, so nothing counts what the recogniser missed.** The two guards that never leaked
(the pinned count of quotes; the settings, once asked of the package) each compare with a count
from somewhere else, both ways. "Read one form and fail the rest" had only moved the list to
the recogniser of "the rest".

| # | finding | what changed |
|---|---|---|
| 1 | nine more ways to write a page that nothing read | the count of page citations read is pinned (`n_pages`, 123), so a citation that is not read shows as a count that is short; the header says the list of failing forms cannot be complete |
| 2 | a quotation that itself mentions a page failed the page check | the words of a checked quotation are not read for pages or numbers |
| 3 | an unnamed `recovery_rule_*` gave no setting and no failure | it fails |
| 4 | an ignored file under `R/` is loaded and the log said the tree was as committed | the state line asks about ignored files under `R/` |
| 5 | the runner's "seen red" was a longest fragment, so three failures could lose their only case with the runner green; arms of a condition are held by nothing | a call is seen red when one FAIL line holds every piece of text it writes; the four reasons a quote fails are held by name; cases added for the arms it named; the docstring says arms and `stop()` calls are outside it |
| 6 | the runner's log named a commit without the tree's state | the runner prints it, and the final logs are made from a clean tree |
| 7 | a list item ran on past a blank line, and `the conventions repo's issue 99` counted as `#99` | an item ends at a blank line; the number stands alone |
| 8 | the chapter check had no floor | it has one |
| 9 | five statements in the header and "Limits" wider than their guard | each restated |

**The enumeration that ends it.** Every guard in the check, and what it is held to. A guard is
closed when it compares with a count from somewhere other than its own recogniser, both ways;
otherwise it is a tripwire, and the header and "Limits" say what it cannot see. No guard claims
more than its row here.

| guard | held to | kind | what it cannot see, as stated |
|---|---|---|---|
| quotes on their pages | the PDF's page; the count `n_quotes` | closed | a paraphrase with no quote marks |
| no quote mark outside the checked form | every page citation, enumerated | copied half, as written | (knowledge's three rounds on it) |
| page citations | the count `n_pages`; the PDF's folio; the chapter in the running head; the list of pages read, both ways | closed by the count | a page written in a way nothing recognises when the count was not raised for it |
| the other forms of a page fail | a list of forms | tripwire | forms not on the list (the count catches a citation that stops being read) |
| numbers | every numeric cell of four CSVs | tripwire | the design a number is said of; fewer than three decimals; code spans |
| rows | `choices`, both ways; four cells; one verdict of six | closed | - |
| anchors | the file's whole lines, once each | closed for the lines anchored | a function's meaning around the line |
| a verdict about the books cites a page | the row's text, code spans out | closed | whether the page says it |
| what the code does not do (`mentions`) | a count of lines with one of the row's words | tripwire | the thing done in other words |
| every one of several lines (`every`) | a text match in one file | tripwire | the same call elsewhere |
| settings | the loaded package: `formals()` of every export, the recovery objects, a fit's checks, and the log's | closed for those | constants in a function body; methods registered for a generic; `NULL` defaults |
| a row holds its setting's value | the row's text | tripwire | whether the value is said of the right thing |
| should change | `Issue #N` in the row; the same number in its list item; the list both ways | closed | whether the issue is about the row |
| the starting list | twelve rows | closed | - |
| the last section | every line below it | closed | - |
| the log's state line | `git status`, untracked and ignored | closed | - |
| the runner | every `bad()` call and the four quote reasons: 56, of which 54 are seen red by one of 101 planted defects and 2 cannot be planted, with the reason | closed for failures | arms of a condition; `stop()` calls |

This is where the code rounds stop. A fourth reviewer would find the next form off a list that
the file now calls a list.

## The issues filed (2026-11-16, after the last review round)

Each opens with what changes if we do it and what happens if we never do; each was written from
its row, not from "In brief". All five are attached to the umbrella (peek#9, `track:detection`).

| issue | rows | what it is |
|---|---|---|
| #19 | `se_delta`, `boundary_reads_headline` | what a fit reports at a boundary, and what the boundary check reads with covariates; its gate also asks what the covariate headline row should be and what `pass` should mean |
| #20 | `no_site_state` | the probability that a site holds the species, carried on the fit |
| #21 | `gof_keeps_missing` | the goodness-of-fit check assumes the visits not made were fixed in advance |
| #22 | `recovery_gof_off`, `bar_errors_left_out` | the recovery log says what ran |
| #23 | (`likelihood_no_prior`, a `differs by design`) | a penalised fit measured on the hard designs: a measurement, not a change |

Six `should change` rows, four issues; the check holds each row to its number and to its item
under "What should change". #23 is not a `should change`: peek is maximum likelihood on purpose.
