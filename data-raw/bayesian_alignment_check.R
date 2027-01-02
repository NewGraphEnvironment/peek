# data-raw/bayesian_alignment_check.R
# ---------------------------------------------------------------------------
# Does each model's research file quote its books truly, and does it give every choice one verdict, tied to the
# line of code that makes the choice? Issue #18 wrote it for research/bayesian_alignment.md, the pattern read on
# occupancy; since #69 each model in `models` has a file of its own, and its settings one entry of `reviews`.
# This file holds the settings and runs the models; data-raw/bayesian_alignment_check-model.R is the check of
# one model's file, sourced here once a model. What follows describes that check.
#
# The quote half (everything under "text" and "quotes" below) is NewGraphEnvironment/knowledge's
# data-raw/bayesian_alignment_check.R as it stood on that repo's main at 86088f67 (the file last changed at
# b2b94fc1, 2026-11-13), without its handling of an .Rmd article and with two lines rewrapped. The coverage half is
# peek's own.
#
# QUOTES. A quoted passage is checked when it is written
#   "<passage>" (<citekey>, p. N)       or  (<citekey>, pp. N-M) for one that runs onto the next page
# (pandoc's form, "<passage>" [@<citekey>, p. N], is read too; the research file does not use it)
# on a blockquote line of its own (`> ` before it) or inline in a sentence (it may wrap across lines), and is looked
# for on printed page N (to M) of that book's PDF. A printed page is the PDF page less the book's front matter
# (`offset`), and the page's running head or foot must carry N, so a wrong offset fails rather than reading a
# neighbouring page. Passage and page are compared as token sequences: ligatures spelled out, words and numbers as
# written ("2" is not "25"), symbols dropped (the PDFs set formulae as glyphs pdftotext cannot keep), a line-end
# hyphen joined in one reading and kept in the other. An ellipsis splits a passage into fragments that must appear
# in order, each of at least `frag_min` tokens, and a passage with no word in it fails. Then every checked passage
# is blanked out (its quote marks and words, not its citation) and every page citation in the file is enumerated
# ("p.", "pp", "pg", "page", a pandoc `[@`, with any space after it): a quote mark left within `near` characters of
# a citation, before or after it, fails. So a quote with no checked form of its own fails, and no pairing of quote
# marks is trusted. The enumeration reads "p 0.3" as a page citation too, so the research file writes a detection
# probability as `p = 0.3` or in backticks. The number of checked quotes must be the model's `n_quotes`, so a
# quote that slips out of the form, or a reflow that breaks one, fails. A page cited without a quote is not
# checked here: the review
# re-reads it, and the file lists the pages re-read.
# A GUARD AND ITS COUNT. A guard that finds things by how they are written sees only what it recognises. The
# guards here that can be closed are held to a count from somewhere else, both ways: the quotes and the page
# citations to numbers pinned below (`n_quotes`, `n_pages`), the pages to the file's own list of pages read, the
# rows to `choices`, the settings to the package itself, a constant's lines to the parse of the file that sets it.
# The rest are tripwires, and say so.
# PAGES. One form of page citation is read: one page after "p." or one range after "pp.", naming its book and
# chapter ("Rethinking ch. 2, p. 44"; "BDA3 ch. 4, pp. 90-91") or standing in a checked quote's citation. The
# common other ways of writing a page fail (a list, "page 44", no dot, a capital, another dash, more numbers after
# the citation), so that they are rewritten; those are a list and cannot be complete. What closes it is the count:
# the citations read must number `n_pages`, so one that is not read shows as a count that is short. A page must be
# one the PDF has, in the chapter named where the page's running head gives one; and the pages cited must be the
# pages listed under "## The pages read", both ways. That section is last and holds only its two lists. The words
# of a checked quotation, and inline code, are not read for pages or numbers.
# NUMBERS. A tripwire. A number written to three or more decimals must be a value some cell of
# research/recovery.csv, recovery_flags.csv, recovery_gof.csv, recovery_starts.csv or recovery_states.csv rounds
# to, at that precision
# and with that sign (or be in `numbers_other`). That catches a mistyped number; it does not hold a number to the
# design its sentence names, and it does not read a number of fewer decimals or one inside a code span. A model
# whose own run is logged in a file with no `model` column names the file in its entry's `csvs_own` (#56): the
# file is read whole into that model's pool alone, and one that has a `model` column is refused there. A file
# added this way widens what a mistyped number can pass as, so only a small one belongs: overlap's interval
# run does, and its smoothing run, which would take the pool from 0.18 to 0.52 of the three-decimal values
# between 0 and 1, does not. Richness's two files of its range run take its pool from 0.19 to 0.28 (#80), and
# each holds a number of its file that no other cell does. What a mistyped number can pass as, by model, is the
# share of those values its pool covers, its own files and the pattern's rows included: 0.13 (occupancy), 0.20
# (multi-scale), 0.16 (removal), 0.18 (overlap), 0.28 (richness).
# COVERAGE. The table under "## The choices": four cells a row (the id in backticks, `file:line`, what the choice
# is against the books, one verdict). Every id of `choices` below has one row and every row an id, both ways; each
# anchor must be one whole line of its file, there once, and the row's `file:line` names the first. A verdict of
# aligned, differs by design or differs cites a page. A row whose verdict is "should change" names its issue
# ("Issue #N") and is listed, by its id and with that number, under "## What should change"; an id listed there
# with another verdict fails.
# Two tripwires on what the code does: a row about what the code does not do is held by a count of the lines of
# code in the model's source files under R/ holding one of its words (`mentions`), and a row about every one of
# several lines by a text match in one file (`every`). Code that does the thing in other words, or elsewhere, is
# not seen. A `mentions` of the pattern's that a model beside it does not carry is also counted over the files
# that are that model's and not the pattern's, where there must be no such line.
# THE DENOMINATOR. The ids are the author's, so the check also asks the package, loaded, for what a review of it
# must not miss, for each model in `models`: every default but `NULL` of every exported function
# defined in one of the model's source files (`export()`; a method registered for a generic is not one), every
# named element of `recovery_bar` and of the model's `recovery_rule_*`, and the name of every check one small fit
# of the model comes back with or the logged run recorded for it. Another model's functions, or a reader's, ask
# for no row here; a model whose issue decides to be reviewed the same way adds itself to `models`. An export is a
# model's by the file that defines it, so one made by a function defined in another file is missed, and another
# model's export put in a file occupancy lists is asked for a row. Each setting must be owned by a row (`owners`)
# whose text holds its value. A constant inside a function body is not a setting.
# THE CONSTANTS. What a model's files set at their top level is walked (#198): a `name <- value` whose value is
# not a `function`, in each of the model's files under R/. The pattern's run walks the files every model shares
# too, and a model beside it only the files that are its own, as a setting of a shared file is said once. Each
# line of such a constant that holds a value must be an anchor of a row of the entry; or, where it is a whole line
# of its file more than once and so can be no anchor, be held by an item of the entry's `constants`, one item to
# one line; or be a line of a constant the entry's `constants_excused` names with a reason, which the log prints.
# So a value changed, a line added and a new constant each fail until a row is read against them. A line that
# only opens a constant or a call (at most one name, an assignment, one call to `c`, `list`, `local` or
# `data.frame`, and opening brackets) is passed, and the log counts those no row cites. A top-level expression
# that is not `name <- value`, a bare `NULL` or a bare string fails, so a constant made with `=`, with `assign()`
# or by setting an element again is not passed unread. The logged run's script is not walked: every line of
# data-raw/recovery_run.R is at top level, and it is held by anchors.
# A MODEL BESIDE THE PATTERN. The first model in `models` is the pattern's, and the others are read beside it. A
# setting made in a file every model shares (the bar, the goodness-of-fit bootstrap's defaults, a check every
# model's fit comes back with) is said once, in the pattern's file: such a model's entry names its owner
# `pattern:<row>`, and the value is held to that row of the pattern's file. Whether a setting owned that way is
# one a shared file makes is not checked: an entry could hand the pattern a setting of the model's own, and the
# review reads that. A model's row may take a pattern row's name where it makes the same choice in its own code;
# the entry lists those names (`pattern`), each must be a choice of both, and every name the two share must be
# listed. The numbers pool for such a model is its rows of the CSVs and the pattern's, and its `csvs_own`.
# WHAT IT CANNOT SEE. Whether a row's words are true of its line or its page; whether a value a row holds is said
# of the right thing; a page cited without a quote, beyond its existing in its chapter; a page written in a way
# nothing here recognises, when `n_pages` was not raised for it; a function's meaning changing around a line that
# stands; whether a file an entry names in `csvs_own` is that model's own run, or small (any CSV under research/
# with no `model` column is read whole: the review reads which is named). Of constants: one set inside a function
# body; one in the logged run's script, or in a file under R/ that no model lists (a reader's, R/peek-package.R);
# what an excused constant holds; a line that only opens, so a constant given a new name with its values as they
# were; and whether the row a line is anchored to says anything of it.
# data-raw/bayesian_alignment_mutate.py plants a defect for each failure this check reports that a defect
# can produce, and lists the others with the reason no defect can.
#
# INPUT:  each model's file, named in its entry (MD=<path> stands in for one model's, and that one model must then
#         be named); the files the anchors name; the two PDFs under ZOTERO_DIR/storage (default ~/Zotero), by
#         the attachment keys below
# OUTPUT: data-raw/logs/bayesian_alignment/<yyyymmdd>_bayesian_alignment_check.txt on the default branch, and
#         <yyyymmdd>_i<N>_bayesian_alignment_check.txt on a branch named <N>-..., so a branch's run never writes
#         over the default branch's log of the same day (#54). One log a run, a block a model, and its second
#         line names the models run. No log with MD= set, from a run of fewer models than `models` holds (it
#         would stand as the day's log of them all), or where data-raw/log_name.R finds no safe name; exits 1
#         on any failure
# RUN:    Rscript data-raw/bayesian_alignment_check.R [model ...]   (from the package root; every model in
#         `models` with no argument; needs pdftotext, and pkgload, unmarked and iNEXT, 3.0.0 or later, to load
#         the package and fit one small survey a model)
# ---------------------------------------------------------------------------
options(warn = 1)
if (!file.exists("DESCRIPTION") || !dir.exists("research")) stop("run this from the package root", call. = FALSE)

books <- list(
  mcelreath2020StatisticalRethinking = list(
    file = "PVGNFJC9/McElreath - 2020 - Statistical Rethinking - A Bayesian Course with Ex.pdf", offset = 16L
  ),
  gelman_etal2013Bayesiandata = list(file = "JP3BM8T9/BDA3.pdf", offset = 10L)
)
verdicts <- c("aligned", "differs by design", "differs", "should change", "no bearing", "outside the books")
# a verdict about the books cites a page; a `should change` may come from the code alone
needs_page <- c("aligned", "differs by design", "differs")
book_names <- c(mcelreath2020StatisticalRethinking = "Rethinking", gelman_etal2013Bayesiandata = "BDA3")
frag_min <- 4L
near <- 200L      # characters either side of a page citation in which a quote mark makes the page a quote's
# the models this file reviews. The denominator and the tripwires below ask about these models' functions and
# source files only (the package's `recovery_sources` says which files are a model's), so another model's or a
# reader's functions ask for no row here. A model whose issue decides to add its rows is added to this vector.
models <- c("occupancy", "multiscale", "removal", "overlap", "richness")
# Each model's settings are one entry of `reviews`, between its two marker lines, written as plain assignments so
# that a setting reads as it always did. `models` says which entries a run with no argument reads, in order, and
# the first is the pattern's: the file the others' rows may name a choice of.
reviews <- list()
# entry: occupancy
# The pattern, read on single-season occupancy: research/bayesian_alignment.md.
reviews$occupancy <- local({
  file <- "research/bayesian_alignment.md"
  n_quotes <- 25L   # the quotes its file checks; change it with the file
  n_pages <- 131L    # the page citations its file makes; change it with the file
  # numbers written to three or more decimals that are in no CSV: small probes made for the review to show a
  # behaviour (a standard error at a boundary; the `estimates` row with a detection for each of three passes; the fit
  # under a stop-after-detection protocol). Their code is in the review's findings (planning/archive, issue 18).
  numbers_other <- c("0.0009", "0.306", "0.529", "0.253", "0.184", "0.322", "0.505", "0.945")
  # the pattern's choices, each with its file and the lines of code that make it: the row cites the first, and every one
  # must be one whole line of the file (its indent aside), there once. So these lines are as long as the code's.
  # nolint start: line_length_linter.
  choices <- list(
    interval_wald_logit   = c("R/utils.R", "lower = stats::plogis(eta - z * se_eta),"),
    se_delta              = c("R/utils.R", "se = se_eta * est * (1 - est),"),
    interval_coefficient  = c("R/utils.R", "data.frame(estimate = eta, se = se_eta, lower = eta - z * se_eta, upper = eta + z * se_eta)"),
    interval_level        = c("R/pk_fit_occupancy.R", "pk_fit_occupancy <- function(y, psi = ~1, p = ~1, site = NULL, visit = NULL, level = 0.95, nsim = 199) {"),
    interval_missing      = c("R/utils.R", "se_eta[!ok] <- NA_real_", "interval_cols <- c(\"se\", \"lower\", \"upper\")"),
    estimate_at_mean      = c("R/pk_fit_occupancy.R", "d_psi$x_mean <- colMeans(d_psi$x)"),
    likelihood_no_prior   = c("R/pk_fit_occupancy.R", "unmarked::occu(d$frame$formula, data = umf, se = TRUE, control = control)"),
    boundary_limit        = c("R/pk_diag_boundary.R", "pk_diag_boundary <- function(fit, distance = 0.01) {"),
    boundary_reads_headline = c("R/pk_diag_boundary.R", "est <- probability$estimate", "if (!nrow(probability)) return(diagnostics_empty())"),
    interval_follows_parameter = c("R/fit-object.R", "derived <- !fit$estimates$parameter %in% names(fit$designs)", "if (!length(parameters)) {"),
    two_starts            = c("R/pk_fit_occupancy.R", "if (length(fits) == 2 && nll[[\"data\"]] < nll[[\"default\"]] - margin) start <- \"data\"", "margin <- 1e-3", "fits <- fits[!vapply(fits, is.null, logical(1))]"),
    start_from_data       = c("R/pk_fit_occupancy.R", "if (!is.na(i_psi0)) from_data[i_psi0] <- stats::qlogis(clamp(mean(detected)))"),
    search_form           = c("R/utils.R", "q <- qr(x[rows, , drop = FALSE])", "form[rows, ] <- t(t(qr.Q(q)) * flip) * sqrt(n)"),
    optimiser_code        = c("R/pk_diag_convergence.R", "diagnostics_row(\"optimiser\", code, 0, !is.na(code) && code == 0, note)"),
    hessian_limit         = c("R/pk_diag_convergence.R", "limit_hessian <- 1e-6"),
    se_finite             = c("R/pk_diag_convergence.R", "diagnostics_row(\"standard_errors\", se_bad, 0, se_bad == 0)"),
    checks_no_optimiser   = c("R/pk_diag_convergence.R", "if (!is.null(conv$none)) {", "not_run <- function(check) check %in% names(conv$not_run)"),
    backend_version       = c("R/utils.R", "if (!is.null(version) && utils::packageVersion(package) < version) {"),
    sample_checks         = c("R/pk_fit_occupancy.R", "diagnostics_row(\"sites_with_detection\", detected, 1, detected >= 1),"),
    gof_statistic         = c("R/pk_fit_occupancy.R", "total <- total + sum((observed - expected)^2 / expected) + (length(i) - sum(expected))"),
    gof_simulate_plugin   = c("R/pk_fit_occupancy.R", "sim <- pk_sim_occupancy(nrow(y), ncol(y), psi = fit$fitted$psi, p = p)"),
    gof_keeps_missing     = c("R/pk_fit_occupancy.R", "sim[is.na(y)] <- NA_integer_", "if (!occupancy_stopped(fit$data$y)) return(NULL)"),
    gof_refit             = c("R/pk_diag_gof.R", "fitted_sim <- tryCatch(gof_refit(fit, y_sim), error = function(e) NULL)"),
    gof_p_value           = c("R/pk_diag_gof.R", "p_value <- (1 + sum(sims >= observed[[k]])) / (sum(ok) + 1)"),
    gof_alpha             = c("R/pk_diag_gof.R", "pk_diag_gof <- function(fit, nsim = 199, alpha = 0.05) {", "diagnostics_row(k, p_value, alpha, p_value >= alpha, note)"),
    gof_chat              = c("R/pk_diag_gof.R", "\"chi-square %.1f, c-hat %.2f, %d simulated surveys\", observed[[k]], observed[[k]] / mean(sims), sum(ok)"),
    diag_pass_fail        = c("R/fit-object.R", "pass = as.logical(pass), note = note"),
    diag_with_every_fit   = c("R/fit-object.R", "fit$diagnostics <- diagnostics_all(fit, nsim)"),
    bar                   = c("R/recovery.R", "recovery_bar <- c(bias = 0.02, coverage = 0.90)"),
    bar_count             = c("R/recovery.R", "recovery_bar_count <- 0.05", "off[counted] <- abs(summary$bias[counted]) / summary$truth[counted]", "limit[counted] <- count"),
    bar_point             = c("R/recovery.R", "recovery_scales <- c(\"probability\", \"count\", \"point\")", "ok[point] <- (off <= limit)[point]", "chk::abort_chk(\"The summary has a scale the bar does not know: \", paste(unknown, collapse = \", \"), \".\")"),
    bar_mean_error        = c("R/recovery.R", "truth = mean(x$truth), mean = mean(x$estimate), bias = mean(err),"),
    bar_coverage          = c("R/recovery.R", "covered <- !is.na(x$lower) & !is.na(x$upper) & x$lower <= x$truth & x$truth <= x$upper"),
    bar_mc_error          = c("R/recovery.R", "mcse = stats::sd(by_survey) / sqrt(length(by_survey)), coverage = mean(covered), n = nrow(x),"),
    bar_errors_left_out   = c("R/recovery.R", "fit <- tryCatch(suppressWarnings(d$fit(sim)), error = function(e) NULL)", "errors <- errors + 1L", "summary[[\"kind\"]] == \"standard\" & !(recovery_meets_bar(summary, bar) & no_errors)"),
    bar_among_the_rest    = c("R/recovery.R", "rest <- !x$flagged"),
    bar_refuses           = c("data-raw/recovery_run.R", "stop(\"a standard design misses the bar or has a fit that raised an error at \", reps, \" replicates; \","),
    recovery_gof_off      = c("R/recovery-occupancy.R", "pk_fit_occupancy(sim$y, psi = ~elev, p = ~ log(days), site = sim$site, visit = sim$visit, nsim = 0)"),
    recovery_no_gof       = c("R/recovery.R", "recovery_no_gof <- c(\"overlap\", \"richness\")", "statistic <- if (model %in% recovery_no_gof) {"),
    recovery_live         = c("tests/testthat/helper-recovery.R", "peek:::recovery_run(\"occupancy\", design, reps = 1000, seed = 20261115)"),
    recovery_logged       = c("data-raw/recovery_run.R", "reps <- if (length(args) >= 2) as.integer(args[[2]]) else 2000L", "for (p in c(\"peek\", \"unmarked\", \"iNEXT\")) cat(p, as.character(utils::packageVersion(p)), \"\\n\")", "\"; a count: |bias| / truth <=\", recovery_bar_count, \"; an estimate with no interval: |bias| alone\\n\")", "unmarked = as.character(utils::packageVersion(\"unmarked\")),", "inext = as.character(utils::packageVersion(\"iNEXT\")), r = R.version.string,"),
    recovery_false_alarm  = c("tests/testthat/test-recovery-occupancy.R", "expect_lte(flag_share(r, \"any\"), 0.05)"),
    standard_rule         = c("R/recovery-occupancy.R", "recovery_rule_occupancy <- c(sites = 60, psi_low = 0.3, psi_high = 0.7, detected = 0.8)"),
    hard_case_measured    = c("tests/testthat/test-recovery-occupancy-hard.R", "expect_gt(psi$bias, 0.05)"),
    estimand_parameter    = c("R/recovery-occupancy.R", "cbind(data.frame(parameter = c(\"psi\", \"p\"), truth = c(psi, p)), pick(fit$estimates))"),
    sim_truth             = c("R/pk_sim_occupancy.R", "attr(y, \"truth\") <- list(psi = psi, p = p_mat, z = z, turnover = turnover)"),
    aic                   = c("R/pk_fit_occupancy.R", "aic = 2 * m@negLogLike + 2 * length(key),"),
    covariate_place       = c("R/pk_fit_occupancy.R", "if (length(bad <- intersect(vars_psi, names(visit)))) {"),
    design_from_kept_data = c("R/pk_fit_occupancy.R", "d_p <- design_build(p, drop_unused(long[rows_p, , drop = FALSE]))"),
    offset_refused        = c("R/utils.R", "if (!is.null(attr(stats::terms(formula), \"offset\"))) {"),
    missing_visit         = c("R/pk_fit_occupancy.R", "made <- as.vector(t(!is.na(y)))", "visited <- rowSums(!is.na(y)) > 0"),
    missing_covariate     = c("R/pk_fit_occupancy.R", "if (length(site_used) && anyNA(site[site_used])) {"),
    state_summed_out      = c("R/pk_fit_occupancy.R", "sum(psi[i] * lik + (1 - psi[i]) * all(h == 0))"),
    no_site_state         = c("R/pk_fit_occupancy.R", "eta <- drop(d$psi$x %*% b_psi) + rowSums(log_miss * made)"),
    no_false_positive     = c("R/pk_sim_occupancy.R", "y <- matrix(stats::rbinom(n_site * n_visit, 1L, p_mat), n_site, n_visit) * z"),
    visits_independent    = c("R/pk_fit_occupancy.R", "#' between visits, that visits are independent, and that nothing is detected where the species"),
    closure_case          = c("R/recovery-occupancy.R", "closure <- list(sites = 100, visits = 8, psi = 0.5, p = 0.3, turnover = 0.3)"),
    heterogeneity_case    = c("R/recovery-occupancy.R", "differs = list(what = \"detection differs among sites\", sites = 100, visits = 8, psi = 0.5, p = c(0.6, 0.1),"),
    falling_p_case        = c("R/recovery-occupancy.R", "falling <- list(sites = 150, visits = 3, psi = 0.7, p = c(0.6, 0.4, 0.2))"),
    no_pooling            = c("R/utils.R", "if (any(c(\"|\", \"||\") %in% all.names(formula))) {")
  )
  # nolint end
  # a constant the walk of constants asks no row for, by name, each `c(<file>, <constant>, <reason>)`: it holds no
  # choice a row could give a verdict to, and the reason says what it is. The log prints each
  constants_excused <- list(
    c("R/recovery.R", "recovery_sources",
      "which files are each model's, for its run's digest; test-recovery-bundle.R holds every file under R/ to a list"),
    c("R/recovery.R", "recovery_sources_none",
      "the files under R/ that are no model's; test-recovery-bundle.R holds every file under R/ to a list"),
    c("R/recovery-occupancy.R", "recovery_gof_sim_occupancy",
      "a second name for the function recovery_gof_simulate, by which data-raw/recovery_run.R finds the simulator")
  )
  # what the code does not do, by choice. A row that says nothing compares two fits cannot be held by a pattern for
  # every way of comparing them, so the check is a tripwire: it counts the lines of this model's files under R/ that
  # hold one of the row's words (any case) and holds the count the row was written against. aic is made on one line
  # and passed on three; c-hat is on the one line that prints it; no line names a prior, a penalty or a penalised
  # fit. (A state given back was held here at no line until peek#20, which gives it back.)
  mentions <- list(
    likelihood_no_prior = c("penal|prior|occuPEN", 0),
    aic = c("aic", 4),
    gof_chat = c("c.?hat", 1)
  )
  # one small survey fitted a model, so the fit itself says which checks it comes back with. A model named in
  # `models` with no entry here fails, so a model added to the review adds its own.
  tiny_fit <- list(
    occupancy = function(ns) {
      set.seed(1)
      get("pk_fit_occupancy", envir = ns)(get("pk_sim_occupancy", envir = ns)(30, 3, psi = 0.5, p = 0.5), nsim = 0)
    }
  )
  # what every one of several lines does: in the file, each line of code holding the first text holds the second
  every <- list(
    recovery_gof_off = c("R/recovery-occupancy.R", "pk_fit_occupancy(", "nsim = 0")
  )
  # the settings the code holds (read from it below), each with the choice whose row states its value
  owners <- c(
    "pk_fit_occupancy(psi)" = "covariate_place", "pk_fit_occupancy(p)" = "covariate_place",
    "pk_fit_occupancy(level)" = "interval_level", "pk_fit_occupancy(nsim)" = "gof_p_value",
    "pk_diag_gof(nsim)" = "gof_p_value", "pk_diag_gof(alpha)" = "gof_alpha",
    "pk_diag_boundary(distance)" = "boundary_limit",
    "pk_sim_occupancy(missing)" = "sim_truth", "pk_sim_occupancy(turnover)" = "sim_truth",
    "recovery_bar[bias]" = "bar", "recovery_bar[coverage]" = "bar",
    "recovery_rule_occupancy[sites]" = "standard_rule", "recovery_rule_occupancy[psi_low]" = "standard_rule",
    "recovery_rule_occupancy[psi_high]" = "standard_rule", "recovery_rule_occupancy[detected]" = "standard_rule",
    "check: optimiser" = "optimiser_code", "check: hessian" = "hessian_limit", "check: standard_errors" = "se_finite",
    "check: boundary" = "boundary_limit", "check: boundary_fitted" = "boundary_reads_headline",
    "check: sites_with_detection" = "sample_checks",
    "check: sites_revisited" = "sample_checks", "check: visits_without_detection" = "sample_checks",
    "check: gof" = "gof_alpha"
  )
  environment()
})
# end entry: occupancy
# entry: multiscale
# Multi-scale occupancy (#39): research/bayesian_alignment_multiscale.md.
reviews$multiscale <- local({
  file <- "research/bayesian_alignment_multiscale.md"
  n_quotes <- 4L   # the quotes its file checks; change it with the file
  n_pages <- 58L    # the page citations its file makes; change it with the file
  # numbers to three or more decimals that are in no recovery CSV: none since #68 moved the rule's floor, when
  # the two this file took from data-raw/multiscale_samples.R at the first floor went with their sentence
  numbers_other <- character()
  # the choices this file makes again from the pattern's, under the pattern's names: each is one of the pattern's
  # `choices`, and every name this file shares with the pattern is listed
  pattern <- c(
    "interval_level", "estimate_at_mean", "likelihood_no_prior", "two_starts", "start_from_data", "sample_checks",
    "state_summed_out", "no_site_state", "gof_statistic", "gof_simulate_plugin", "gof_keeps_missing", "aic",
    "covariate_place", "design_from_kept_data", "missing_visit",
    "missing_covariate", "visits_independent", "no_false_positive", "sim_truth", "standard_rule",
    "recovery_gof_off", "recovery_live", "estimand_parameter", "heterogeneity_case"
  )
  # each choice with its file and the lines of code that make it, as the pattern's are written
  # nolint start: line_length_linter.
  choices <- list(
    interval_level          = c("R/pk_fit_multiscale.R", "level = 0.95, nsim = 199) {"),
    estimate_at_mean        = c("R/pk_fit_multiscale.R", "x <- matrix(d[[k]]$x_mean, nrow = 1)"),
    likelihood_no_prior     = c("R/pk_fit_multiscale.R", "starts[[start]], multiscale_nll, multiscale_gradient, d = searched, layout = layout, method = \"BFGS\","),
    likelihood_product      = c("R/pk_fit_multiscale.R", "log_sample <- ifelse(layout$positive, with_dna, log_add(with_dna, without))"),
    log_scale               = c("R/pk_fit_multiscale.R", "log_add <- function(a, b) pmax(a, b) + log1p(exp(-abs(a - b)))"),
    gradient_analytic       = c("R/pk_fit_multiscale.R", "multiscale_gradient <- function(par, d, layout) {"),
    optimiser_limits        = c("R/pk_fit_multiscale.R", "hessian = TRUE, control = list(maxit = 1000, reltol = 1e-12)"),
    two_starts              = c("R/pk_fit_multiscale.R", "multiscale_keep <- function(nll, margin = 1e-3) {", "if (length(nll) == 2 && nll[[\"data\"]] < nll[[\"default\"]] - margin) \"data\" else names(nll)[1]", "fits <- fits[!vapply(fits, is.null, logical(1))]"),
    start_from_data         = c("R/pk_fit_multiscale.R", "set(\"psi\", mean(layout$detected))"),
    covariance_from_hessian = c("R/pk_fit_multiscale.R", "v <- tryCatch(solve((m$hessian + t(m$hessian)) / 2), error = function(e) NULL)", "if (!is.null(v)) v <- back %*% v %*% t(back)"),
    sample_checks           = c("R/pk_fit_multiscale.R", "diagnostics_row(\"sites_resampled\", resampled, 1, resampled >= 1),"),
    state_summed_out        = c("R/pk_fit_multiscale.R", "held <- stats::plogis(eta_psi, log.p = TRUE) + rowSums(log_sample)"),
    no_site_state           = c("R/pk_fit_multiscale.R", "site <- wald_logit(terms$logit_site, se_linear(grad_w, core$vcov), level)"),
    sample_state            = c("R/pk_fit_multiscale.R", "sample <- wald_logit(eta, se_eta, level)"),
    state_reads_by_row      = c("R/pk_fit_multiscale.R", "reads <- ifelse(both, list(parameters), list(setdiff(parameters, \"psi\")))"),
    gof_statistic           = c("R/pk_fit_multiscale.R", "total <- total + sum(((observed - expected)^2 / expected)[expected > 0])"),
    gof_simulate_plugin     = c("R/pk_fit_multiscale.R", "sim <- pk_sim_multiscale(dim(y)[1], dim(y)[2], dim(y)[3], psi = fit$fitted$psi, theta = theta, p = p)"),
    gof_keeps_missing       = c("R/pk_fit_multiscale.R", "sim[is.na(y)] <- NA_integer_", "if (!multiscale_stopped(fit$data$y)) return(NULL)"),
    aic                     = c("R/pk_fit_multiscale.R", "aic = 2 * m$value + 2 * length(key),"),
    covariate_place         = c("R/pk_fit_multiscale.R", "if (length(bad <- intersect(vars$psi, c(names(sample), names(replicate))))) {"),
    design_from_kept_data   = c("R/pk_fit_multiscale.R", "design <- design_build(formula, kept)"),
    missing_visit           = c("R/pk_fit_multiscale.R", "cell[!layout$run] <- 0", "sampled <- rowSums(layout$taken) > 0"),
    missing_covariate       = c("R/pk_fit_multiscale.R", "if (anyNA(sample[[k]][layout$taken])) {"),
    visits_independent      = c("R/pk_fit_multiscale.R", "#' site's state does not change between samples, that samples are independent given the"),
    no_false_positive       = c("R/pk_sim_multiscale.R", "y <- array(stats::rbinom(prod(shape), 1L, p_arr), shape) * rep(a, n_replicate)"),
    sim_truth               = c("R/pk_sim_multiscale.R", "attr(y, \"truth\") <- list(psi = psi, theta = theta_mat, p = p_arr, z = z, a = a)"),
    standard_rule           = c("R/recovery-multiscale.R", "sites = 35, psi_low = 0.3, psi_high = 0.5, theta_low = 0.1, theta_high = 0.9, detected = 0.93,", "sample_detected = 0.8, samples = 3, resampled = 0.5", "recovery_rule_multiscale_high <- data.frame(psi = c(0.6, 0.7), detected = c(0.96, 0.98))"),
    rule_grids              = c("R/recovery-multiscale.R", "detection = c(0.84, 0.87, 0.90, 0.93, 0.96), sites = c(35, 40, 60), samples = 3, margin = 2,", "fallback = 0.96, context = 2", "samples = 3, share = 0.5, detection = c(0.93, 0.96), sites = c(35, 40, 60), rest = c(2, 1), p = c(0.6, 0.9),", "psi = c(0.3, 0.4, 0.5, 0.6, 0.7), centre = 0.5, samples = c(3, 5), sites = c(35, 40, 60), detection = 0.93,", "psi = c(0.6, 0.7), detection = c(0.93, 0.96, 0.98), samples = c(3, 5), sites = c(35, 40, 60), margin = 2"),
    recovery_gof_off        = c("R/recovery-multiscale.R", "fit = function(sim) pk_fit_multiscale(sim, nsim = 0),"),
    recovery_live           = c("tests/testthat/helper-recovery.R", "peek:::recovery_run(\"multiscale\", design, reps = 1000, seed = 20261115)"),
    estimand_parameter      = c("R/recovery-multiscale.R", "cbind(data.frame(parameter = three, truth = c(psi, theta, p)), pick(fit$estimates))"),
    heterogeneity_case      = c("R/recovery-multiscale.R", "theta_differs = with(\"theta differs among sites\", theta = c(0.9, 0.2)),"),
    stop_case               = c("R/recovery-multiscale.R", "stops <- list(sites = 40, samples = 5, replicates = 6, psi = 0.5, theta = 0.6, p = 0.4)"),
    one_sample_case         = c("R/recovery-multiscale.R", "one_sample = plain(\"hard\", \"One sample a site\", 40, 1, 6, 0.5, 0.6, 0.6),"),
    theta_high_case         = c("R/recovery-multiscale.R", "theta_high = plain(\"hard\", \"DNA in nearly every sample\", 40, 5, 3, 0.5, 0.97, 0.6),"),
    low_p_case              = c("R/recovery-multiscale.R", "low_p = plain(\"hard\", \"Few replicates, low detection\", 40, 5, 3, 0.5, 0.6, 0.15)"),
    long_weak_case          = c("R/recovery-multiscale.R", "long_weak = plain(\"hard\", \"Many samples, DNA in few\", 60, 12, 3, 0.5, 0.15, 0.6),")
  )
  # nolint end
  # a line of a constant that is a whole line of its file more than once, so that no anchor can hold it: held by
  # its constant's name, one item to one line, each `c(<row>, <file>, <constant>, <line>)`
  constants <- list(
    c("rule_grids", "R/recovery-multiscale.R", "recovery_form_multiscale", "margin = 2"),
    c("rule_grids", "R/recovery-multiscale.R", "recovery_psi_range_multiscale", "margin = 2")
  )
  # the words of a tripwire carried under one of the pattern's names are the pattern's, and the check holds the
  # two copies equal. Counted over this model's files under R/, the ones every model shares among them: aic is
  # made on one line of the fit and passed on one, and passed on two of R/fit-object.R; no line names a prior,
  # a penalty or a penalised fit
  mentions <- list(
    likelihood_no_prior = c("penal|prior|occuPEN", 0),
    aic = c("aic", 4)
  )
  tiny_fit <- list(
    multiscale = function(ns) {
      set.seed(1)
      sim <- get("pk_sim_multiscale", envir = ns)(30, 3, 3, psi = 0.5, theta = 0.5, p = 0.5)
      get("pk_fit_multiscale", envir = ns)(sim, nsim = 0)
    }
  )
  every <- list(
    recovery_gof_off = c("R/recovery-multiscale.R", "pk_fit_multiscale(", "nsim = 0")
  )
  # A setting made in this model's own files is owned by a row of its file. One made in a file every model shares
  # is owned by the pattern's row, written `pattern:<its name>` and held to the pattern's file
  owners <- c(
    "pk_fit_multiscale(psi)" = "covariate_place", "pk_fit_multiscale(theta)" = "covariate_place",
    "pk_fit_multiscale(p)" = "covariate_place", "pk_fit_multiscale(level)" = "interval_level",
    "pk_fit_multiscale(nsim)" = "gof_simulate_plugin", "pk_sim_multiscale(missing)" = "sim_truth",
    "pk_diag_gof(nsim)" = "pattern:gof_p_value", "pk_diag_gof(alpha)" = "pattern:gof_alpha",
    "pk_diag_boundary(distance)" = "pattern:boundary_limit",
    "recovery_bar[bias]" = "pattern:bar", "recovery_bar[coverage]" = "pattern:bar",
    "recovery_rule_multiscale[sites]" = "standard_rule", "recovery_rule_multiscale[psi_low]" = "standard_rule",
    "recovery_rule_multiscale[psi_high]" = "standard_rule", "recovery_rule_multiscale[theta_low]" = "standard_rule",
    "recovery_rule_multiscale[theta_high]" = "standard_rule", "recovery_rule_multiscale[detected]" = "standard_rule",
    "recovery_rule_multiscale[sample_detected]" = "standard_rule",
    "recovery_rule_multiscale[samples]" = "standard_rule", "recovery_rule_multiscale[resampled]" = "standard_rule",
    "check: optimiser" = "pattern:optimiser_code", "check: hessian" = "pattern:hessian_limit",
    "check: standard_errors" = "pattern:se_finite", "check: boundary" = "pattern:boundary_limit",
    "check: boundary_fitted" = "pattern:boundary_reads_headline", "check: gof" = "pattern:gof_alpha",
    "check: sites_with_detection" = "sample_checks", "check: sites_resampled" = "sample_checks",
    "check: samples_replicated" = "sample_checks", "check: replicates_without_detection" = "sample_checks"
  )
  environment()
})
# end entry: multiscale
# entry: removal
# Removal (#52): research/bayesian_alignment_removal.md.
reviews$removal <- local({
  file <- "research/bayesian_alignment_removal.md"
  n_quotes <- 4L   # the quotes its file checks; change it with the file
  n_pages <- 72L   # the page citations its file makes; change it with the file
  # numbers to three or more decimals that are in no recovery CSV of removal's: the p a prototype of peek#12 measured
  # with abundance at each site a parameter (planning/archive, issue 12, findings.md). The pool also takes the
  # pattern's rows, and a cell of occupancy's rounds to the same digits, so the check would pass it unnamed: it is
  # named here so that its producer is on record
  numbers_other <- c("0.447")
  # the choices this file makes again from the pattern's, under the pattern's names: each is one of the pattern's
  # `choices`, and every name this file shares with the pattern is listed
  pattern <- c(
    "interval_level", "likelihood_no_prior", "sample_checks", "gof_statistic", "gof_simulate_plugin", "aic",
    "missing_visit", "visits_independent", "sim_truth", "standard_rule", "recovery_gof_off", "recovery_live",
    "recovery_false_alarm", "hard_case_measured", "estimand_parameter", "heterogeneity_case", "falling_p_case"
  )
  # each choice with its file and the lines of code that make it, as the pattern's are written
  # nolint start: line_length_linter.
  choices <- list(
    interval_level         = c("R/pk_fit_removal.R", "pk_fit_removal <- function(y, level = 0.95, nsim = 199) {"),
    likelihood_no_prior    = c("R/pk_fit_removal.R", "stats::optimize(removal_nll, c(-20, 20), y = y, tol = 1e-10),"),
    likelihood_conditional = c("R/pk_fit_removal.R", "-(sum(y) * (log_p - log_caught) + sum(y %*% (seq_len(k) - 1)) * log_q)"),
    log_scale              = c("R/pk_fit_removal.R", "log_caught <- log(-expm1(k * log_q))"),
    one_start              = c("R/pk_fit_removal.R", "b <- o$minimum"),
    hessian_from_score     = c("R/pk_fit_removal.R", "stats::optimHess(b, removal_nll, removal_score, y = y),", "v <- if (all(is.finite(hessian)) && hessian[1, 1] > 0) matrix(1 / hessian[1, 1], 1, 1, dimnames = list(key, key))"),
    optimiser_not_run      = c("R/pk_fit_removal.R", "not_run = c(optimiser = \"stats::optimize() returns no convergence code\"),"),
    abundance_from_p       = c("R/pk_fit_removal.R", "n_hat <- total / caught"),
    abundance_se           = c("R/pk_fit_removal.R", "var_n <- total * missed_share / caught^2 + (total / caught^2)^2 * d_caught^2 * se_b^2"),
    abundance_interval     = c("R/pk_fit_removal.R", "spread <- exp(z * sqrt(log(1 + se_n^2 / missed^2)))", "lower <- floor(total + missed / spread)", "upper <- ceiling(total + missed * spread)"),
    abundance_no_catch     = c("R/pk_fit_removal.R", "abundance <- no_interval(abundance, !is.finite(spread))"),
    catch_did_not_fall     = c("R/pk_fit_removal.R", "sum(y %*% seq_len(ncol(y))) / sum(y)"),
    sample_checks          = c("R/pk_fit_removal.R", "diagnostics_row(\"sites_with_catch\", caught, 1, caught >= 1),", "diagnostics_row(\"catch_declines\", mean_pass, middle, !is.na(mean_pass) && mean_pass < middle, note)"),
    passes_needed          = c("R/pk_fit_removal.R", "if (ncol(y) < 2) chk::abort_chk(\"`y` must have two or more passes: one pass cannot say how many were missed.\")"),
    whole_fish             = c("R/pk_fit_removal.R", "if (!all(is.finite(y)) || any(y < 0) || any(abs(y - round(y)) > 1e-8)) {"),
    gof_statistic          = c("R/pk_fit_removal.R", "sum(((observed - expected)^2 / expected)[expected > 0])", "observed <- colSums(y)"),
    gof_not_run            = c("R/pk_fit_removal.R", "if (!sum(y) || removal_mean_pass(y) >= (ncol(y) + 1) / 2) {"),
    gof_reason_two_passes  = c("R/pk_fit_removal.R", "return(c(gof = \"with two passes, where the catch fell, the model fits the catch on each pass exactly\"))"),
    gof_sites_statistic    = c("R/pk_fit_removal.R", "expected <- outer(rowSums(y), pi / sum(pi))", "sum(((y - expected)^2 / expected)[expected > 0])"),
    gof_sites_rule         = c("R/recovery-removal.R", "candidates = c(\"chisq_sites\", \"mean_pass\"), level = 0.05, margin = 2, prefer = \"chisq_sites\""),
    gof_simulate_plugin    = c("R/pk_fit_removal.R", "sim <- pk_sim_removal(nrow(y), ncol(y), n_fish = round(fit$fitted$N), p = fit$fitted$p)"),
    aic                    = c("R/pk_fit_removal.R", "vcov = v, loglik = loglik, aic = -2 * loglik + 2,"),
    missing_visit          = c("R/pk_fit_removal.R", "if (anyNA(y)) {"),
    visits_independent     = c("R/pk_fit_removal.R", "#' one capture probability shared by every site and every pass, and the fish at each site"),
    shared_p               = c("R/pk_fit_removal.R", "design <- design_build(~1, data.frame(row = 1))"),
    sim_truth              = c("R/pk_sim_removal.R", "attr(y, \"truth\") <- list(N = n_fish, p = p)", "y[, j] <- stats::rbinom(n_site, left, p[j])"),
    standard_rule          = c("R/recovery-removal.R", "recovery_rule_removal <- c(sites = 30, catch = 30, passes_low = 3, passes_high = 4, p_low = 0.4, p_high = 0.7)"),
    recovery_gof_off       = c("R/recovery-removal.R", "fit_removal <- function(sim) pk_fit_removal(sim, nsim = 0)"),
    recovery_live          = c("tests/testthat/test-recovery-removal.R", "peek:::recovery_run(\"removal\", design, reps = 1000, seed = 20261115)"),
    recovery_false_alarm   = c("tests/testthat/test-recovery-removal.R", "expect_lte(flag_share(r, \"any\"), 0.05)"),
    hard_case_measured     = c("tests/testthat/test-recovery-removal.R", "expect_lt(abundance$coverage, 0.9)"),
    estimand_parameter     = c("R/recovery-removal.R", "parameter = \"N\", truth = attr(sim, \"truth\")$N, est[-1, c(\"estimate\", \"lower\", \"upper\")], scale = \"count\"", "parameter = \"p\", truth = mean(p), est[1, c(\"estimate\", \"lower\", \"upper\")], scale = \"probability\""),
    heterogeneity_case     = c("R/recovery-removal.R", "p_differs = with(\"p differs among sites\", p_sites = c(0.7, 0.3)),", "differs_two = with(\"p differs among sites, two passes\", passes = 2, p_sites = c(0.7, 0.3))"),
    falling_p_case         = c("R/recovery-removal.R", "falling_p = plain(\"hard\", \"Capture that falls by pass\", 30, 3, 40, c(0.6, 0.45, 0.3)),", "p_falls = with(\"p falls by pass\", p = c(0.6, 0.45, 0.3)),"),
    two_pass_case          = c("R/recovery-removal.R", "two_pass_low_p = plain(\"hard\", \"Two passes, low capture, few fish\", 30, 2, 10, 0.2),"),
    varied_n_case          = c("R/recovery-removal.R", "varied_n = plain(\"standard\", \"Abundance that differs by site\", 40, 3, 40, 0.55, poisson = TRUE),"),
    passes_fixed           = c("R/recovery-removal.R", "base <- list(sites = 30, passes = 3, N = 40, p = 0.5, p_sites = 0.5, stop = FALSE)")
  )
  # nolint end
  # the words of a tripwire carried under one of the pattern's names are the pattern's. Counted over this model's
  # files under R/, the ones every model shares among them: aic is made on one line of the fit and passed on one,
  # and passed on two of R/fit-object.R; no line names a prior, a penalty or a penalised fit
  mentions <- list(
    likelihood_no_prior = c("penal|prior|occuPEN", 0),
    aic = c("aic", 4)
  )
  tiny_fit <- list(
    removal = function(ns) {
      set.seed(1)
      sim <- get("pk_sim_removal", envir = ns)(30, 3, n_fish = 40, p = 0.5)
      get("pk_fit_removal", envir = ns)(sim, nsim = 0)
    }
  )
  every <- list(
    recovery_gof_off = c("R/recovery-removal.R", "pk_fit_removal(", "nsim = 0")
  )
  # A setting made in this model's own files is owned by a row of its file. One made in a file every model shares
  # is owned by the pattern's row, written `pattern:<its name>` and held to the pattern's file
  owners <- c(
    "pk_fit_removal(level)" = "interval_level", "pk_fit_removal(nsim)" = "gof_simulate_plugin",
    "pk_diag_gof(nsim)" = "pattern:gof_p_value", "pk_diag_gof(alpha)" = "pattern:gof_alpha",
    "pk_diag_boundary(distance)" = "pattern:boundary_limit",
    "recovery_bar[bias]" = "pattern:bar", "recovery_bar[coverage]" = "pattern:bar",
    "recovery_rule_removal[sites]" = "standard_rule", "recovery_rule_removal[catch]" = "standard_rule",
    "recovery_rule_removal[passes_low]" = "standard_rule", "recovery_rule_removal[passes_high]" = "standard_rule",
    "recovery_rule_removal[p_low]" = "standard_rule", "recovery_rule_removal[p_high]" = "standard_rule",
    "check: optimiser" = "optimiser_not_run", "check: hessian" = "pattern:hessian_limit",
    "check: standard_errors" = "pattern:se_finite", "check: boundary" = "pattern:boundary_limit",
    "check: gof" = "pattern:gof_alpha", "check: gof_sites" = "gof_sites_statistic",
    "check: sites_with_catch" = "sample_checks", "check: catch_declines" = "sample_checks"
  )
  environment()
})
# end entry: removal
# entry: overlap
# Activity overlap (#56): research/bayesian_alignment_overlap.md.
reviews$overlap <- local({
  file <- "research/bayesian_alignment_overlap.md"
  n_quotes <- 6L   # the quotes its file checks; change it with the file
  n_pages <- 64L   # the page citations its file makes; change it with the file
  # the run that chose the interval, logged in a file with no `model` column and read whole into this pool
  csvs_own <- "recovery_interval.csv"
  # numbers to three or more decimals that are in no recovery CSV of overlap's and not in `csvs_own`: none. The
  # smoothing run's numbers are written in points or to two decimals, which the check does not read
  numbers_other <- character()
  # the choices this file makes again from the pattern's, under the pattern's names: each is one of the pattern's
  # `choices`, and every name this file shares with the pattern is listed
  pattern <- c(
    "interval_level", "aic", "sample_checks", "sim_truth", "estimand_parameter", "standard_rule", "recovery_live",
    "recovery_false_alarm", "hard_case_measured", "missing_visit", "visits_independent"
  )
  # each choice with its file and the lines of code that make it, as the pattern's are written
  # nolint start: line_length_linter.
  choices <- list(
    estimator_no_model   = c("R/pk_fit_overlap.R", "overlap_estimate <- function(basis, weight_a, weight_b, estimator, smooth = overlap_smooth[[estimator]]) {"),
    peek_own_code        = c("R/pk_fit_overlap.R", "backend = c(package = \"peek\", version = as.character(utils::packageVersion(\"peek\"))),"),
    aic                  = c("R/pk_fit_overlap.R", "vcov = NULL, loglik = NA_real_, aic = NA_real_,"),
    convergence_none     = c("R/pk_fit_overlap.R", "convergence = list(none = \"the estimate is computed from the data, with no likelihood to maximise\"),"),
    gof_none             = c("R/pk_fit_overlap.R", "\"the estimate has no model of the detections behind it, so there is no survey to simulate\"", "fit_checked(fit, nsim = 1)"),
    sample_checks        = c("R/pk_fit_overlap.R", "diagnostics_row(\"detections_a\", n[[\"a\"]], overlap_switch, n[[\"a\"]] >= overlap_switch, note(\"a\")),", "diagnostics_row(\"detections_b\", n[[\"b\"]], overlap_switch, n[[\"b\"]] >= overlap_switch, note(\"b\"))"),
    two_estimators       = c("R/pk_fit_overlap.R", "estimator <- if (min(n_a, n_b) >= overlap_switch) \"delta4\" else \"delta1\"", "overlap_switch <- 50"),
    kernel_rule          = c("R/pk_fit_overlap.R", "overlap_nu <- function(n, kappa, smooth) {", "a = overlap_nu(length(basis$at$a), max(kappa[first]), smooth),"),
    smoothing_constant   = c("R/pk_fit_overlap.R", "overlap_smooth <- c(delta1 = 1.25, delta4 = 1.5)"),
    smoothing_rule       = c("R/recovery-overlap.R", "recovery_smoothing_choose <- function(table, bar = recovery_bar[[\"bias\"]]) {", "smooth = c(1, 1.25, 1.5, 2),", "reps = 1000L,", "seed = 20261122L"),
    tuned_on_patterns    = c("R/recovery-overlap.R", "pattern <- recovery_smoothing_overlap$patterns", "recovery_smoothing_overlap <- list(", "patterns = list(", "night_1 = list(mu = overlap_hour(0), kappa = 1, weight = 1),", "night_2 = list(mu = overlap_hour(0), kappa = 2, weight = 1),", "night_4 = list(mu = overlap_hour(0), kappa = 4, weight = 1),", "late = list(mu = overlap_hour(3), kappa = 1.5, weight = 1),", "morning = list(mu = overlap_hour(7), kappa = 3, weight = 1),", "day = list(mu = overlap_hour(12), kappa = 2, weight = 1),", "evening = list(mu = overlap_hour(20), kappa = 2, weight = 1),", "dusk_even = list(mu = overlap_hour(c(5, 19)), kappa = c(3, 3), weight = c(0.5, 0.5)),", "dusk_uneven = list(mu = overlap_hour(c(6, 19)), kappa = c(4, 2), weight = c(0.35, 0.65)),", "dusk_wide = list(mu = overlap_hour(c(4, 20)), kappa = c(2, 2), weight = c(0.3, 0.7))", "range = c(0.4, 0.8),"),
    standard_rule        = c("R/recovery-overlap.R", "recovery_rule_overlap <- c(detections = 400, overlap_low = 0.4, overlap_high = 0.8, peaks = 2, kappa = 5)", "sizes = c(100, 200, 400),"),
    bootstrap            = c("R/pk_fit_overlap.R", "basis, tabulate(sample.int(n_a, n_a, replace = TRUE), n_a) / n_a,"),
    nboot_floor          = c("R/pk_fit_overlap.R", "needed <- ceiling(2 / (1 - level) - 1e-9)"),
    interval_level       = c("R/pk_fit_overlap.R", "pk_fit_overlap <- function(a, b, level = 0.95, nboot = 999) {"),
    interval_moved       = c("R/pk_fit_overlap.R", "overlap_interval <- \"moved\"", "moved = overlap_inside(c(lower = q[1], upper = q[2]) - (mean(resamples) - estimate))"),
    interval_rule        = c("R/recovery-overlap.R", "recovery_interval_choose <- function(table, bar = recovery_bar[[\"coverage\"]],", "order = c(\"percentile\", \"basic\", \"moved\")) {", "reps = 2000L, seed = 20261124L,"),
    resamples_in_designs = c("R/recovery-overlap.R", "plain <- function(kind, label, n, a, b, resamples = 200) {", "recovery_interval_overlap <- list(", "check = list(design = \"one_two_peaks\", resamples = 999L, reps = 1000L)"),
    estimate_inside      = c("R/pk_fit_overlap.R", "pmin(1, pmax(0, x))"),
    edge_truth           = c("R/recovery-overlap.R", "identical = plain(\"hard\", \"The same pattern twice\", c(400, 400), pattern$night_2, pattern$night_2)"),
    hard_designs         = c("R/recovery-overlap.R", "few = plain(\"hard\", \"Few detections\", c(25, 25), pattern$night_2, pattern$dusk_even),", "sharp_peaks = plain(\"hard\", \"Sharp peaks\", c(400, 400), pattern$night_2, sharp),"),
    hard_case_measured   = c("tests/testthat/test-recovery-overlap-hard.R", "expect_lt(s$bias, -0.02 - 2 * s$mcse)"),
    recovery_live        = c("tests/testthat/helper-recovery.R", "peek:::recovery_run(\"overlap\", design, reps = 1000, seed = 20261123)"),
    recovery_false_alarm = c("tests/testthat/test-recovery-overlap.R", "expect_identical(flag_share(r, \"any\"), 0)"),
    estimand_parameter   = c("R/recovery-overlap.R", "parameter = \"overlap\", truth = attr(sim, \"truth\")$overlap,"),
    sim_truth            = c("R/pk_sim_overlap.R", "attr(y, \"truth\") <- list(overlap = truth, a = a, b = b)"),
    truth_by_sum         = c("R/pk_sim_overlap.R", "overlap_true <- function(a, b, n_grid = 2^16) {", "max(0, 1 - sum(abs(f - g)) * step / 2)"),
    sim_limits           = c("R/pk_sim_overlap.R", "chk::abort_chk(\"A peak is too sharp for the true overlap to be computed: lower its `kappa`.\")"),
    arithmetic           = c("R/pk_fit_overlap.R", "max(3L, as.integer(ceiling(sqrt(2 * nu * 27.7))) + 2L)", "overlap_kappa_max <- 500", "overlap_nu_max <- 1e5", "overlap_kappa_table <- local({", "kappa <- c(0, exp(seq(log(1e-4), log(overlap_kappa_max), length.out = 600)))", "list(kappa = kappa, a = lapply(1:3, function(k) overlap_a(kappa, k)), top = overlap_a(overlap_kappa_max, 1:3))", "overlap_basis <- function(a, b, terms, n_grid = 512) {"),
    missing_visit        = c("R/pk_fit_overlap.R", "overlap_times <- function(x, x_name) {"),
    visits_independent   = c("vignettes/overlap.Rmd", "- each detection is its own event, so a burst of pictures of one animal has been counted once;"),
    detection_even       = c("R/pk_fit_overlap.R", "#' Estimates the overlap of two species' activity through the day from the times of day each"),
    pooled_pattern       = c("R/pk_fit_overlap.R", "even_a <- rep(1 / n_a, n_a)")
  )
  # nolint end
  # the words of a tripwire carried under one of the pattern's names are the pattern's. Counted over this model's
  # files under R/, the ones every model shares among them: aic is set to NA on one line of the fit and passed on
  # two of R/fit-object.R. The pattern's other two tripwires are not carried, so the check counts them over the
  # three files that are overlap's alone, where no line names a prior or a penalty, or c-hat
  mentions <- list(
    aic = c("aic", 3)
  )
  tiny_fit <- list(
    overlap = function(ns) {
      set.seed(1)
      sim <- get("pk_sim_overlap", envir = ns)(60, 60, a = list(mu = 0, kappa = 2), b = list(mu = pi, kappa = 2))
      get("pk_fit_overlap", envir = ns)(sim$a, sim$b, nboot = 0)
    }
  )
  every <- list()
  # A setting made in this model's own files is owned by a row of its file. One made in a file every model shares
  # is owned by the pattern's row, written `pattern:<its name>` and held to the pattern's file. The four checks an
  # overlap fit comes back with and does not run are owned here, by the rows that say why: the setting that stops
  # each is made in overlap's file (the fit says it has no optimiser, and gives its own reason for no
  # goodness-of-fit check). The shared code that reads the first, for the three convergence rows, is the
  # pattern's row `checks_no_optimiser`; `pk_diag_gof()` reads the second, on lines no row of the pattern's
  # anchors. The check cannot tell which owner is right: the review reads that
  owners <- c(
    "pk_fit_overlap(level)" = "interval_level", "pk_fit_overlap(nboot)" = "bootstrap",
    "pk_diag_gof(nsim)" = "pattern:gof_p_value", "pk_diag_gof(alpha)" = "pattern:gof_alpha",
    "pk_diag_boundary(distance)" = "pattern:boundary_limit",
    "recovery_bar[bias]" = "pattern:bar", "recovery_bar[coverage]" = "pattern:bar",
    "recovery_rule_overlap[detections]" = "standard_rule", "recovery_rule_overlap[overlap_low]" = "standard_rule",
    "recovery_rule_overlap[overlap_high]" = "standard_rule", "recovery_rule_overlap[peaks]" = "standard_rule",
    "recovery_rule_overlap[kappa]" = "standard_rule",
    "check: optimiser" = "convergence_none", "check: hessian" = "convergence_none",
    "check: standard_errors" = "convergence_none", "check: gof" = "gof_none",
    "check: detections_a" = "sample_checks", "check: detections_b" = "sample_checks"
  )
  environment()
})
# end entry: overlap
# entry: richness
# Richness and sample coverage (#80): research/bayesian_alignment_richness.md.
reviews$richness <- local({
  file <- "research/bayesian_alignment_richness.md"
  n_quotes <- 5L   # the quotes its file checks; change it with the file
  n_pages <- 77L   # the page citations its file makes; change it with the file
  # the run that chose the range, logged in two files with no `model` column and read whole into this pool: its
  # table, and the smaller run of iNEXT's interval for sample coverage
  csvs_own <- c("recovery_range.csv", "recovery_range_theirs.csv")
  # numbers to three or more decimals that are in no recovery CSV of richness's and not in `csvs_own`: two of the
  # four shares of intervals that hold the truth with a visit and with a site as the unit, from the bundle
  # data-raw/richness_units.R writes (inst/vignette-data/units_richness.rds, its `cells$cover`), which is in no
  # CSV. The other two, 0.956 and 0.905, are each some other cell of the pool by chance, which holds neither to
  # the bundle: the review's list does (#80)
  numbers_other <- c("0.9215", "0.775")
  # the choices this file makes again from the pattern's, under the pattern's names: each is one of the pattern's
  # `choices`, and every name this file shares with the pattern is listed
  pattern <- c(
    "interval_level", "interval_missing", "aic", "sample_checks", "sim_truth", "estimand_parameter", "standard_rule",
    "recovery_live", "recovery_false_alarm", "hard_case_measured", "missing_visit", "visits_independent"
  )
  # each choice with its file and the lines of code that make it, as the pattern's are written
  # nolint start: line_length_linter.
  choices <- list(
    estimator_no_model      = c("R/pk_fit_richness.R", "richness_core <- function(y, level) {"),
    unseen_counted          = c("R/pk_fit_richness.R", "#' `(T - 1) / T * Q1^2 / (2 * Q2)`, or plus `(T - 1) / T * Q1 * (Q1 - 1) / 2` where no species"),
    undetected_species      = c("R/pk_fit_richness.R", "incidences <- seen[seen > 0]"),
    wrapped_package         = c("R/pk_fit_richness.R", "backend = c(package = \"iNEXT\", version = as.character(utils::packageVersion(\"iNEXT\"))),", "chao <- suppressWarnings(iNEXT::ChaoRichness(freq, datatype = \"incidence_freq\", conf = level))", "info <- iNEXT::DataInfo(freq, datatype = \"incidence_freq\")", "at <- iNEXT::estimateD(freq, q = 0, datatype = \"incidence_freq\", base = \"size\", level = ncol(y), nboot = 0)"),
    inext_version           = c("R/pk_fit_richness.R", "richness_inext <- \"3.0.0\"", "check_backend(\"iNEXT\", richness_inext)"),
    aic                     = c("R/pk_fit_richness.R", "vcov = NULL, loglik = NA_real_, aic = NA_real_,"),
    convergence_none        = c("R/pk_fit_richness.R", "convergence = list(none = \"the estimate is computed from the data, with no likelihood to maximise\"),"),
    gof_none                = c("R/pk_fit_richness.R", "\"the estimate fits no detection probability to any species, so there is no survey to simulate\"", "fit_checked(fit, nsim = 1)"),
    interval_level          = c("R/pk_fit_richness.R", "pk_fit_richness <- function(y, level = 0.95) {"),
    interval_from_observed  = c("R/pk_fit_richness.R", "parameter = \"richness\", estimate = chao[[2]], se = chao[[3]], lower = as.numeric(chao[[1]]), upper = chao[[5]]"),
    interval_none_added     = c("R/pk_fit_richness.R", "#' kind, which none of the papers above gives: a normal interval about a count a little above"),
    interval_missing        = c("R/pk_fit_richness.R", "if (!is.finite(richness$se) || !is.finite(richness$upper)) richness <- no_interval(richness)"),
    coverage_no_interval    = c("R/pk_fit_richness.R", "data.frame(parameter = \"coverage\", estimate = at$SC[1], se = NA_real_, lower = NA_real_, upper = NA_real_)"),
    sample_checks           = c("R/pk_fit_richness.R", "richness_floor <- c(coverage = 0.9, seen_twice = 1)", "complete <- coverage >= floor[[\"coverage\"]]"),
    check_changed           = c("R/pk_fit_richness.R", "rests <- twice >= floor[[\"seen_twice\"]] || once < 2"),
    lower_bound             = c("tests/testthat/test-recovery-richness.R", "expect_gt(s$bias[1], 0)"),
    standard_rule           = c("R/recovery-richness.R", "recovery_rule_richness <- c(units_low = 600, units_high = 2000, visits = 1)"),
    range_rule              = c("R/recovery-richness.R", "recovery_range_choose <- function(table, chooses = recovery_range_richness$chooses,", "recovery_range_richness <- list(", "spreads = recovery_spread_richness,", "chooses = \"camera\",", "sizes = c(60, 100, 150, 250, 400, 600, 1000, 2000),", "reps = 2000L,", "seed = 20261127L,", "theirs = list(sizes = c(60, 150, 600), reps = 500L, resamples = 50L, seed = 20261128L)", "ok <- table$off + 2 * table$off_mcse <= count &", "held <- rev(cumprod(rev(rows$inside))) == 1"),
    designs_on_chosen_cells = c("R/recovery-richness.R", "six_hundred = plain(\"standard\", \"At the range's floor\", \"camera\", 600),", "thousand = plain(\"standard\", \"A thousand units\", \"camera\", 1000),", "two_thousand = plain(\"standard\", \"At the range's ceiling\", \"camera\", 2000),"),
    spread_published        = c("R/recovery-richness.R", "recovery_spread_richness <- local({", "camera <- c(", "0.504, 0.308, 0.281, 0.280, 0.271, 0.267, 0.083, 0.074, 0.071, 0.062,", "0.028, 0.019, 0.012, 0.012, 0.009, 0.007, 0.007, 0.007, 0.007, 0.005,", "0.005, 0.004, 0.004, 0.004, 0.002, 0.002, 0.002, 0.002, 0.002, 0.002", "camera = camera,"),
    spreads_reported        = c("R/recovery-richness.R", "camera_62 = c(", "0.718, 0.388, 0.319, 0.276, 0.273, 0.143, 0.096, 0.090, 0.065, 0.057,", "0.057, 0.057, 0.048, 0.038, 0.022, 0.016, 0.014, 0.012, 0.011, 0.010,", "0.009, 0.008, 0.006, 0.006, 0.006, 0.006, 0.004, 0.003, 0.003, 0.003,", "0.003, 0.003, rep(0.002, 10), rep(0.001, 20)", "many_rare = c(camera[1:10], rep(min(camera), 20)),", "even = rep(0.03, 30)"),
    share_split             = c("R/recovery-richness.R", "pk_sim_richness(length(shares), n_site, n_visit, psi = sqrt(shares), p = sqrt(shares))"),
    estimand_parameter      = c("R/recovery-richness.R", "parameter = \"richness\", truth = truth$richness,", "parameter = \"coverage\", truth = truth$coverage,"),
    second_truth            = c("R/recovery-richness.R", "at_sites = sum(1 - (1 - half)^n_site)"),
    units_not_independent   = c("R/recovery-richness.R", "repeat_visits = plain(\"hard\", \"The same sites visited again\", \"camera\", 60, visits = 10),", "repeat_few = plain(\"hard\", \"Few sites visited again\", \"camera\", 15, visits = 10),"),
    unit_is_visit           = c("R/pk_sim_richness.R", "at_unit <- held[, rep(seq_len(n_site), each = n_visit), drop = FALSE]"),
    hard_designs            = c("R/recovery-richness.R", "few_units = plain(\"hard\", \"Fifteen units\", \"camera\", 15),", "even = plain(\"hard\", \"Every species detected alike\", \"even\", 60)"),
    hard_case_measured      = c("tests/testthat/test-recovery-richness.R", "expect_gt(rich$mean, at_sites)"),
    recovery_live           = c("tests/testthat/test-recovery-richness.R", "peek:::recovery_run(\"richness\", design, reps = 1000, seed = 20261129)"),
    recovery_false_alarm    = c("tests/testthat/test-recovery-richness.R", "expect_lt(flag_share(r, \"seen_twice\"), 0.1)"),
    unflagged_worse         = c("tests/testthat/test-recovery-richness.R", "expect_lt(rich$bias_rest, rich$bias)"),
    sim_truth               = c("R/pk_sim_richness.R", "attr(y, \"truth\") <- list(", "pk_sim_richness <- function(n_species, n_site, n_visit = 1, psi = 1, p) {", "richness = sum(expected > 0),", "richness_sites = sum(expected > 0 & rowSums(held) > 0),", "coverage = if (sum(expected) > 0) sum(expected[detected]) / sum(expected) else NA_real_,"),
    sim_limits              = c("R/pk_sim_richness.R", "held <- matrix(stats::rbinom(n_species * n_site, 1L, psi), n_species, n_site)", "if (n_species * n_site * n_visit > .Machine$integer.max) {"),
    incidence_only          = c("R/pk_fit_richness.R", "if (!all(y %in% c(0, 1))) chk::abort_chk(\"`y` must hold only 0 and 1.\")", "if (ncol(y) < 2) chk::abort_chk(\"`y` must have at least two units (columns), not \", ncol(y), \".\")"),
    missing_visit           = c("R/pk_fit_richness.R", "if (anyNA(y)) {"),
    visits_independent      = c("R/pk_fit_richness.R", "#' drawn at random and on its own, with one probability of detecting each species. Repeat")
  )
  # nolint end
  # the words of a tripwire carried under one of the pattern's names are the pattern's. Counted over this model's
  # files under R/, the ones every model shares among them: aic is set to NA on one line of the fit and passed on
  # two of R/fit-object.R. The pattern's other two tripwires are not carried, so the check counts them over the
  # three files that are richness's alone, where no line names a prior or a penalty, or c-hat
  mentions <- list(
    aic = c("aic", 3)
  )
  tiny_fit <- list(
    richness = function(ns) {
      set.seed(1)
      sim <- get("pk_sim_richness", envir = ns)(20, 40, p = c(rep(0.4, 5), rep(0.03, 15)))
      get("pk_fit_richness", envir = ns)(sim)
    }
  )
  every <- list()
  # A setting made in this model's own files is owned by a row of its file. One made in a file every model shares
  # is owned by the pattern's row, written `pattern:<its name>` and held to the pattern's file. The four checks a
  # richness fit comes back with and does not run are owned here, by the rows that say why: the setting that stops
  # each is made in richness's file (the fit says it has no optimiser, and gives its own reason for no
  # goodness-of-fit check). The shared code that reads the first, for the three convergence rows, is the
  # pattern's row `checks_no_optimiser`; `pk_diag_gof()` reads the second, on lines no row of the pattern's
  # anchors. The check cannot tell which owner is right: the review reads that
  owners <- c(
    "pk_fit_richness(level)" = "interval_level",
    "pk_sim_richness(n_visit)" = "sim_truth", "pk_sim_richness(psi)" = "sim_truth",
    "pk_diag_gof(nsim)" = "pattern:gof_p_value", "pk_diag_gof(alpha)" = "pattern:gof_alpha",
    "pk_diag_boundary(distance)" = "pattern:boundary_limit",
    "recovery_bar[bias]" = "pattern:bar", "recovery_bar[coverage]" = "pattern:bar",
    "recovery_rule_richness[units_low]" = "standard_rule", "recovery_rule_richness[units_high]" = "standard_rule",
    "recovery_rule_richness[visits]" = "standard_rule",
    "check: optimiser" = "convergence_none", "check: hessian" = "convergence_none",
    "check: standard_errors" = "convergence_none", "check: gof" = "gof_none",
    "check: coverage" = "sample_checks", "check: seen_twice" = "sample_checks"
  )
  environment()
})
# end entry: richness

# ---- which models, and which file each is read from
args <- commandArgs(trailingOnly = TRUE)
for (m in setdiff(args, models)) stop("`", m, "` is not a model in `models`", call. = FALSE)
run_models <- if (length(args)) intersect(models, args) else models
md_env <- Sys.getenv("MD")
if (nzchar(md_env) && length(args) != 1L) {
  stop("MD= stands in for one model's file, so name that one model: MD=<file> Rscript ... <model>", call. = FALSE)
}
pattern_model <- models[1]
models_all <- models

zot <- path.expand(Sys.getenv("ZOTERO_DIR", "~/Zotero"))
if (!nzchar(Sys.which("pdftotext"))) stop("pdftotext is needed", call. = FALSE)
log <- character()
say <- function(...) {
  x <- paste0(...)
  cat(x, "\n", sep = "")
  log <<- c(log, x)
}
fail <- 0L
bad <- function(...) {
  say("FAIL ", ...)
  fail <<- fail + 1L
}
git <- function(...) {
  out <- tryCatch(suppressWarnings(system2("git", c(...), stdout = TRUE, stderr = FALSE)), error = function(e) NULL)
  if (is.null(out) || length(attr(out, "status"))) NA_character_ else paste(out, collapse = " ")
}
say("bayesian_alignment_check ", format(Sys.time(), "%Y-%m-%dT%H:%M:%SZ", tz = "UTC"))
say("commit ", git("rev-parse", "HEAD"), "; models ", paste(run_models, collapse = ", "),
    if (!identical(run_models, models)) paste0(" of ", paste(models, collapse = ", ")))
# the log names a commit, so say whether the tree is that commit's: the whole tree, untracked files included,
# since the check reads this script, the research file, the CSVs and every file under R/
dirty <- git("status", "--porcelain", "--untracked-files=all")
ignored <- git("status", "--porcelain", "--ignored", "--", "R")   # an ignored file under R/ is still loaded
state <- "as committed"
if (is.na(dirty) || is.na(ignored)) {
  state <- "of unknown state (git status failed)"
} else if (nzchar(dirty) || grepl("!!", ignored, fixed = TRUE)) {
  state <- paste0("NOT as committed: ", dirty, " ", ignored)
}
say("the working tree is ", state)
say(R.version.string, "; ", suppressWarnings(system2("pdftotext", "-v", stdout = TRUE, stderr = TRUE))[1])


# written once, for this check and the references check (#67): a printed page of a PDF as text
source(file.path("data-raw", "pages_read.R"))

# ---- one model at a time: its settings put where the body reads them, and the body run
for (m in setdiff(models_all, names(reviews))) bad("the model ", m, " is in `models` and has no entry in `reviews`")
# and the other way: an entry `models` does not name is read by no run, and cannot be named as an argument
for (m in setdiff(names(reviews), models_all)) {
  bad("the entry ", m, " of `reviews` is not in `models`, so no run reads it")
}
for (this in intersect(run_models, names(reviews))) {
  entry <- reviews[[this]]
  # a setting one model's entry has and this one lacks does not stay behind from the model before
  rm(list = intersect(unique(unlist(lapply(reviews, ls))), ls()))
  for (v in ls(entry)) assign(v, get(v, envir = entry))
  models <- this   # the body asks the package about the models in `models`: one, here
  md_path <- if (nzchar(md_env)) md_env else file
  say("== ", this, ": ", md_path, if (file.exists(md_path)) paste0(" md5 ", unname(tools::md5sum(md_path))))
  if (!file.exists(md_path)) {
    bad("the model ", this, " has no file at ", md_path)
    next
  }
  source(file.path("data-raw", "bayesian_alignment_check-model.R"))
}

say(if (fail) paste0("FAILED: ", fail, " problems") else "PASS")

# A log is the record that every model's file was held, on a branch, on a day. With MD= set the run was of a
# stand-in file, and says nothing more (the planted-defects runner reads the verdict as the last line). A run of
# fewer models than `models` holds would stand as the day's log of them all, so it writes none and says so.
if (!nzchar(md_env) && !identical(run_models, models_all)) {
  cat("no log written: not every model in `models` was run\n")
} else if (!nzchar(md_env)) {
  # the log's name says which branch made it (#54), by the rule both checks share
  source(file.path("data-raw", "log_name.R"))
  out <- log_path("bayesian_alignment", "bayesian_alignment_check")
  if (is.na(out)) {
    cat("no log written: ", attr(out, "why"), "\n", sep = "")
  } else {
    dir.create(dirname(out), recursive = TRUE, showWarnings = FALSE)
    writeLines(log, out)
    cat("log: ", out, "\n", sep = "")
  }
}
if (fail) quit(status = 1L)
