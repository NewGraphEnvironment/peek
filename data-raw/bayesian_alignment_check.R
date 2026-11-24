# data-raw/bayesian_alignment_check.R
# ---------------------------------------------------------------------------
# Does research/bayesian_alignment.md quote its books truly, and does it give every choice of the pattern one
# verdict, tied to the line of code that makes the choice? Issue #18.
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
# probability as `p = 0.3` or in backticks. The number of checked quotes must be `n_quotes`, so a quote that slips
# out of the form, or a reflow that breaks one, fails. A page cited without a quote is not checked here: the review
# re-reads it, and the file lists the pages re-read.
# A GUARD AND ITS COUNT. A guard that finds things by how they are written sees only what it recognises. The
# guards here that can be closed are held to a count from somewhere else, both ways: the quotes and the page
# citations to numbers pinned below (`n_quotes`, `n_pages`), the pages to the file's own list of pages read, the
# rows to `choices`, the settings to the package itself. The rest are tripwires, and say so.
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
# design its sentence names, and it does not read a number of fewer decimals or one inside a code span.
# COVERAGE. The table under "## The choices": four cells a row (the id in backticks, `file:line`, what the choice
# is against the books, one verdict). Every id of `choices` below has one row and every row an id, both ways; each
# anchor must be one whole line of its file, there once, and the row's `file:line` names the first. A verdict of
# aligned, differs by design or differs cites a page. A row whose verdict is "should change" names its issue
# ("Issue #N") and is listed, by its id and with that number, under "## What should change"; an id listed there
# with another verdict fails. The table under "## The starting list" has `n_starting` rows.
# Two tripwires on what the code does: a row about what the code does not do is held by a count of the lines of
# code in the models' source files under R/ holding one of its words (`mentions`), and a row about every one of several
# lines by a text match in one file (`every`). Code that does the thing in other words, or elsewhere, is not seen.
# THE DENOMINATOR. The ids are the author's, so the check also asks the package, loaded, for what a review of it
# must not miss, for the models in `models` (occupancy): every default but `NULL` of every exported function
# defined in one of the model's source files (`export()`; a method registered for a generic is not one), every
# named element of `recovery_bar` and of the model's `recovery_rule_*`, and the name of every check one small fit
# of the model comes back with or the logged run recorded for it. Another model's functions, or a reader's, ask
# for no row here; a model whose issue decides to be reviewed the same way adds itself to `models`. An export is a
# model's by the file that defines it, so one made by a function defined in another file is missed, and another
# model's export put in a file occupancy lists is asked for a row. Each setting must be owned by a row (`owners`)
# whose text holds its value. A constant inside a function body is not a setting: it is
# held only where a row anchors its line.
# WHAT IT CANNOT SEE. Whether a row's words are true of its line or its page; whether a value a row holds is said
# of the right thing; a page cited without a quote, beyond its existing in its chapter; a page written in a way
# nothing here recognises, when `n_pages` was not raised for it; a function's meaning changing around a line that
# stands. data-raw/bayesian_alignment_mutate.py plants a defect for each failure this script reports.
#
# INPUT:  research/bayesian_alignment.md (or MD=<path>); the files the anchors name; the two PDFs under
#         ZOTERO_DIR/storage (default ~/Zotero), by the attachment keys below
# OUTPUT: data-raw/logs/bayesian_alignment/<yyyymmdd>_bayesian_alignment_check.txt on the default branch, and
#         <yyyymmdd>_i<N>_bayesian_alignment_check.txt on a branch named <N>-..., so a branch's run never writes
#         over the default branch's log of the same day (#54); no log with MD= set, on a detached HEAD or on a
#         branch whose name starts with no issue number; exits 1 on any failure
# RUN:    Rscript data-raw/bayesian_alignment_check.R   (from the package root; needs pdftotext, and pkgload and
#         unmarked to load the package and fit one small survey)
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
n_quotes <- 27L   # the quotes research/bayesian_alignment.md checks; change it with the file
n_pages <- 124L    # the page citations research/bayesian_alignment.md makes; change it with the file
n_starting <- 12L # the rows of the issue's starting list
# the models this file reviews. The denominator and the tripwires below ask about these models' functions and
# source files only (the package's `recovery_sources` says which files are a model's), so another model's or a
# reader's functions ask for no row here. A model whose issue decides to add its rows is added to this vector.
models <- "occupancy"
# numbers written to three or more decimals that are in no CSV: small probes made for the review to show a
# behaviour (a standard error at a boundary; the `estimates` row with a detection for each of three passes; the fit
# under a stop-after-detection protocol; one survey under a penalised fit). Their code is in the review's findings
# (planning/archive, issue 18).
numbers_other <- c("0.0009", "0.306", "0.529", "0.253", "0.184", "0.322", "0.505", "0.945", "0.999", "0.492", "0.348")
# the pattern's choices, each with its file and the lines of code that make it: the row cites the first, and every one
# must be one whole line of the file (its indent aside), there once. So these lines are as long as the code's.
# nolint start: line_length_linter.
choices <- list(
  interval_wald_logit   = c("R/utils.R", "lower = stats::plogis(eta - z * se_eta),"),
  se_delta              = c("R/utils.R", "se = se_eta * est * (1 - est),"),
  interval_coefficient  = c("R/utils.R", "data.frame(estimate = eta, se = se_eta, lower = eta - z * se_eta, upper = eta + z * se_eta)"),
  interval_level        = c("R/pk_fit_occupancy.R", "pk_fit_occupancy <- function(y, psi = ~1, p = ~1, site = NULL, visit = NULL, level = 0.95, nsim = 199) {"),
  interval_missing      = c("R/utils.R", "se_eta[!ok] <- NA_real_"),
  estimate_at_mean      = c("R/pk_fit_occupancy.R", "d_psi$x_mean <- colMeans(d_psi$x)"),
  likelihood_no_prior   = c("R/pk_fit_occupancy.R", "unmarked::occu(d$frame$formula, data = umf, se = TRUE)"),
  boundary_limit        = c("R/pk_diag_boundary.R", "pk_diag_boundary <- function(fit, distance = 0.01) {"),
  boundary_reads_headline = c("R/pk_diag_boundary.R", "est <- probability$estimate"),
  two_starts            = c("R/pk_fit_occupancy.R", "if (length(fits) == 2 && nll[[\"data\"]] < nll[[\"default\"]] - margin) start <- \"data\"", "margin <- 1e-3", "fits <- fits[!vapply(fits, is.null, logical(1))]"),
  start_from_data       = c("R/pk_fit_occupancy.R", "if (!is.na(i_psi0)) from_data[i_psi0] <- stats::qlogis(clamp(mean(detected)))"),
  optimiser_code        = c("R/pk_diag_convergence.R", "diagnostics_row(\"optimiser\", code, 0, !is.na(code) && code == 0, note),"),
  hessian_limit         = c("R/pk_diag_convergence.R", "limit_hessian <- 1e-6"),
  se_finite             = c("R/pk_diag_convergence.R", "diagnostics_row(\"standard_errors\", se_bad, 0, se_bad == 0)"),
  sample_checks         = c("R/pk_fit_occupancy.R", "diagnostics_row(\"sites_with_detection\", detected, 1, detected >= 1),"),
  gof_statistic         = c("R/pk_fit_occupancy.R", "total <- total + sum((observed - expected)^2 / expected) + (length(i) - sum(expected))"),
  gof_simulate_plugin   = c("R/pk_fit_occupancy.R", "sim <- pk_sim_occupancy(nrow(y), ncol(y), psi = fit$fitted$psi, p = p)"),
  gof_keeps_missing     = c("R/pk_fit_occupancy.R", "sim[is.na(y)] <- NA_integer_", "if (!occupancy_stopped(fit$data$y)) return(NULL)"),
  gof_refit             = c("R/pk_diag_gof.R", "fitted_sim <- tryCatch(gof_refit(fit, y_sim), error = function(e) NULL)"),
  gof_p_value           = c("R/pk_diag_gof.R", "p_value <- (1 + sum(simulated[ok] >= observed)) / (sum(ok) + 1)"),
  gof_alpha             = c("R/pk_diag_gof.R", "pk_diag_gof <- function(fit, nsim = 199, alpha = 0.05) {", "diagnostics_row(\"gof\", p_value, alpha, p_value >= alpha, note)"),
  gof_chat              = c("R/pk_diag_gof.R", "\"chi-square %.1f, c-hat %.2f, %d simulated surveys\", observed, observed / mean(simulated[ok]), sum(ok)"),
  diag_pass_fail        = c("R/fit-object.R", "pass = as.logical(pass), note = note"),
  diag_with_every_fit   = c("R/fit-object.R", "fit$diagnostics <- diagnostics_all(fit, nsim)"),
  bar                   = c("R/recovery.R", "recovery_bar <- c(bias = 0.02, coverage = 0.90)"),
  bar_mean_error        = c("R/recovery.R", "truth = mean(x$truth), mean = mean(x$estimate), bias = mean(err),"),
  bar_coverage          = c("R/recovery.R", "covered <- !is.na(x$lower) & !is.na(x$upper) & x$lower <= x$truth & x$truth <= x$upper"),
  bar_mc_error          = c("R/recovery.R", "mcse = stats::sd(by_survey) / sqrt(length(by_survey)), coverage = mean(covered), n = nrow(x),"),
  bar_errors_left_out   = c("R/recovery.R", "fit <- tryCatch(suppressWarnings(d$fit(sim)), error = function(e) NULL)", "errors <- errors + 1L", "summary[[\"kind\"]] == \"standard\" & !(recovery_meets_bar(summary, bar) & no_errors)"),
  bar_among_the_rest    = c("R/recovery.R", "rest <- !x$flagged"),
  bar_refuses           = c("data-raw/recovery_run.R", "stop(\"a standard design misses the bar or has a fit that raised an error at \", reps, \" replicates; \","),
  recovery_gof_off      = c("R/recovery-occupancy.R", "pk_fit_occupancy(sim$y, psi = ~elev, p = ~ log(days), site = sim$site, visit = sim$visit, nsim = 0)"),
  recovery_live         = c("tests/testthat/test-recovery-occupancy.R", "peek:::recovery_run(\"occupancy\", design, reps = 1000, seed = 20261115)"),
  recovery_logged       = c("data-raw/recovery_run.R", "reps <- if (length(args) >= 2) as.integer(args[[2]]) else 2000L"),
  recovery_false_alarm  = c("tests/testthat/test-recovery-occupancy.R", "expect_lte(flag_share(r, \"any\"), 0.05)"),
  standard_rule         = c("R/recovery-occupancy.R", "recovery_rule_occupancy <- c(sites = 60, psi_low = 0.3, psi_high = 0.7, detected = 0.8)"),
  hard_case_measured    = c("tests/testthat/test-recovery-occupancy.R", "expect_gt(psi$bias, 0.05)"),
  estimand_parameter    = c("R/recovery-occupancy.R", "cbind(data.frame(parameter = c(\"psi\", \"p\"), truth = c(psi, p)), pick(fit$estimates))"),
  sim_truth             = c("R/pk_sim_occupancy.R", "attr(y, \"truth\") <- list(psi = psi, p = p_mat, z = z, turnover = turnover)"),
  aic                   = c("R/pk_fit_occupancy.R", "aic = 2 * m@negLogLike + 2 * length(key),"),
  covariate_place       = c("R/pk_fit_occupancy.R", "if (length(bad <- intersect(vars_psi, names(visit)))) {"),
  design_from_kept_data = c("R/pk_fit_occupancy.R", "d_p <- design_build(p, drop_unused(long[rows_p, , drop = FALSE]))"),
  offset_refused        = c("R/pk_fit_occupancy.R", "if (!is.null(attr(stats::terms(part[[2]]), \"offset\"))) {"),
  missing_visit         = c("R/pk_fit_occupancy.R", "made <- as.vector(t(!is.na(y)))", "visited <- rowSums(!is.na(y)) > 0"),
  missing_covariate     = c("R/pk_fit_occupancy.R", "if (length(site_used) && anyNA(site[site_used])) {"),
  state_summed_out      = c("R/pk_fit_occupancy.R", "sum(psi[i] * lik + (1 - psi[i]) * all(h == 0))"),
  no_site_state         = c("R/pk_fit_occupancy.R", "eta <- drop(d$psi$x %*% b_psi) + rowSums(log_miss * made)"),
  no_false_positive     = c("R/pk_sim_occupancy.R", "y <- matrix(stats::rbinom(n_site * n_visit, 1L, p_mat), n_site, n_visit) * z"),
  visits_independent    = c("R/pk_fit_occupancy.R", "#' between visits, that visits are independent, and that nothing is detected where the species"),
  closure_case          = c("R/recovery-occupancy.R", "closure <- list(sites = 100, visits = 8, psi = 0.5, p = 0.3, turnover = 0.3)"),
  heterogeneity_case    = c("R/recovery-occupancy.R", "differs = list(what = \"detection differs among sites\", sites = 100, visits = 8, psi = 0.5, p = c(0.6, 0.1),"),
  falling_p_case        = c("R/recovery-occupancy.R", "falling <- list(sites = 150, visits = 3, psi = 0.7, p = c(0.6, 0.4, 0.2))"),
  no_pooling            = c("R/pk_fit_occupancy.R", "if (any(c(\"|\", \"||\") %in% all.names(part[[2]]))) {")
)
# nolint end
# what the code does not do, by choice. A row that says nothing compares two fits cannot be held by a pattern for
# every way of comparing them, so the check is a tripwire: it counts the lines of the models' files under R/ that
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

md_path <- Sys.getenv("MD", "research/bayesian_alignment.md")
zot <- path.expand(Sys.getenv("ZOTERO_DIR", "~/Zotero"))
if (!nzchar(Sys.which("pdftotext"))) stop("pdftotext is needed", call. = FALSE)
md <- readLines(md_path, warn = FALSE, encoding = "UTF-8")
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
say("commit ", git("rev-parse", "HEAD"), "; ", md_path, " md5 ", unname(tools::md5sum(md_path)))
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

# The copied half starts here and is kept as it was written, so a later diff against its source stays readable.
# nolint start: semicolon_linter, quotes_linter.
# ---- text, cleaned as the script this half was copied from cleans it
clean <- function(x) {
  x <- chartr("‘’‚′`“”„″", "''''\"\"\"\"\"", x)
  x <- gsub("[‐-―−]", "-", x)
  x <- gsub("[­​-‍﻿]", "", x)
  x <- gsub("ﬀ", "ff", x); x <- gsub("ﬁ", "fi", x); x <- gsub("ﬂ", "fl", x)
  x <- gsub("ﬃ", "ffi", x); x <- gsub("ﬄ", "ffl", x)
  tolower(x)
}
tokens <- function(x) regmatches(x, gregexpr("[0-9]+(?:[.,][0-9]+)*|[[:alpha:]]+", x, perl = TRUE))[[1]]
# the page's tokens in two readings: line-end hyphens between letters joined, and kept
page_tokens <- function(txt) {
  x <- clean(paste(txt, collapse = "\n"))
  list(tokens(gsub("([[:alpha:]])-[ \t]*\n[ \t]*([[:alpha:]])", "\\1\\2", x, perl = TRUE)), tokens(x))
}
# where `q` sits contiguous in `p` at or after position `from`, or NA
seq_at <- function(q, p, from = 1L) {
  n <- length(q)
  if (!n || length(p) < n) return(NA_integer_)
  for (i in which(p == q[1])) {
    if (i < from || i + n - 1L > length(p)) next
    if (identical(p[i:(i + n - 1L)], q)) return(i)
  }
  NA_integer_
}
page_text <- function(key, p) {
  b <- books[[key]]
  pdf <- file.path(zot, "storage", b$file)
  if (!file.exists(pdf)) stop("no PDF for ", key, " under ZOTERO_DIR/storage", call. = FALSE)
  pp <- p + b$offset
  txt <- system2("pdftotext", c("-layout", "-enc", "UTF-8", "-f", pp, "-l", pp, shQuote(pdf), "-"), stdout = TRUE)
  if (!is.null(attr(txt, "status"))) stop("pdftotext failed on ", key, " page ", p, call. = FALSE)
  txt <- gsub("\f", "", txt, fixed = TRUE)   # the page break pdftotext ends a page with
  # the folio, in the running head or at the foot, past BDA3's one-line notice of its free electronic edition
  lines <- grep("electronic edition", txt[nzchar(trimws(txt))], value = TRUE, invert = TRUE)
  ends <- trimws(c(utils::head(lines, 1), utils::tail(lines, 1)))
  list(txt = txt, folio = any(grepl(paste0("(^|\\s)", p, "(\\s|$)"), ends)))
}

# ---- quotes
# the file as one string, line breaks as spaces, so a quote wrapped across lines is one match; `line_at` maps a
# position back to its line
txt <- paste(md, collapse = " ")
ends <- cumsum(nchar(md) + 1L)
line_at <- function(pos) findInterval(pos - 1L, c(0L, ends))
sp_rx <- "[\\s\\x{00A0}]"   # a space, a no-break space included, which PCRE's \\s alone does not match
# the citation opens "(" or, in pandoc's form, "[@", and closes to match (checked below)
rx <- paste0('"([^"]+)"', sp_rx, '*(\\(|\\[@)([A-Za-z0-9_]+),', sp_rx, '*pp?\\.', sp_rx, '*([0-9]+)(?:', sp_rx,
             '*[-\u2013]', sp_rx, '*([0-9]+))?(\\)|\\])')
sm <- gregexpr(rx, txt, perl = TRUE)[[1]]
strict <- if (sm[1] > 0) data.frame(start = as.integer(sm), end = as.integer(sm) + attr(sm, "match.length") - 1L,
                                    p_start = attr(sm, "capture.start")[, 1] - 1L,
                                    p_end = attr(sm, "capture.start")[, 1] + attr(sm, "capture.length")[, 1]) else
  data.frame(start = integer(), end = integer(), p_start = integer(), p_end = integer())
# each checked passage blanked out with its two quote marks, character for character; its citation stays, so a quote
# that leans on that citation without being checked still meets it below
masked <- txt
for (k in seq_len(nrow(strict))) {
  substr(masked, strict$p_start[k], strict$p_end[k]) <- strrep(" ", strict$p_end[k] - strict$p_start[k] + 1L)
}
# inline code is code, not a quotation: its quote marks (`bs = "re"`) are blanked too, with letters, so an apostrophe
# after it (`link`'s) still follows a word
cm <- gregexpr("`[^`]*`", masked)[[1]]
for (k in seq_along(cm)) if (cm[k] > 0) substr(masked, cm[k], cm[k] + attr(cm, "match.length")[k] - 1L) <-
  strrep("x", attr(cm, "match.length")[k])
# a straight single quote counts where it opens a word (`'like this`), never after a letter or digit: an apostrophe
# (`BDA3's`, `folds'`, `*k*'s`) is not a quote mark. Marks are found once over the whole text, so a window's edge
# cannot cut an apostrophe from the letter before it
mark_rx <- "[\"\u201C\u201D\u2018]|(?<![[:alnum:]*_])'(?=[[:alnum:]])"
marks <- gregexpr(mark_rx, masked, perl = TRUE)[[1]]
marks <- if (marks[1] > 0) as.integer(marks) else integer()
pg <- gregexpr(paste0("\\b(pp?|pg|pages?)\\.?", sp_rx, "*[0-9]|\\[@"), masked, perl = TRUE)[[1]]
for (st in if (pg[1] > 0) as.integer(pg) else integer()) {
  hit <- marks[abs(marks - st) <= near]
  if (length(hit)) {
    bad("line ", line_at(st), ": a quote mark within ", near,
        " characters of a page citation, outside the checked form ",
        "(\"...\" (<citekey>, p. N)), at: ", substr(masked, max(1L, hit[1] - 30L), hit[1] + 30L))
  }
}
ms <- regmatches(txt, list(sm))[[1]]
for (k in seq_along(ms)) {
  i <- line_at(strict$start[k])
  m <- regmatches(ms[k], regexec(rx, ms[k], perl = TRUE))[[1]]
  if ((m[3] == "(") != (m[7] == ")")) {
    bad("line ", i, ": the citation opens with ", m[3], " and closes with ", m[7])
    next
  }
  key <- m[4]
  p1 <- as.integer(m[5])
  p2 <- if (nzchar(m[6])) as.integer(m[6]) else p1
  if (!key %in% names(books)) {
    bad("line ", i, ": ", key, " is not a book this check holds")
    next
  }
  if (p2 < p1 || p2 > p1 + 1L) {
    bad("line ", i, ": pages ", p1, "-", p2, " are not one page or two running on")
    next
  }
  pgs <- lapply(seq(p1, p2), function(p) page_text(key, p))
  folio <- all(vapply(pgs, `[[`, logical(1), "folio"))
  hay <- page_tokens(unlist(lapply(pgs, `[[`, "txt")))
  frags <- lapply(strsplit(clean(m[2]), "\u2026|\\.\\.\\.")[[1]], tokens)
  frags <- frags[lengths(frags) > 0L]
  empty <- !length(frags)
  short <- any(lengths(frags) < frag_min)
  found <- !empty && any(vapply(hay, function(h) {
    at <- 1L
    for (f in frags) {
      j <- seq_at(f, h, at)
      if (is.na(j)) return(FALSE)
      at <- j + length(f)
    }
    TRUE
  }, logical(1)))
  ok <- found && folio && !short
  why <- c(if (!folio) "the page's head or foot does not carry its number",
           if (empty) "the passage has no word in it",
           if (short) paste0("a fragment under ", frag_min, " words"),
           if (!found && !empty) "passage not on the page")
  if (ok) say("ok   line ", i, " ", key, " p. ", p1, if (p2 != p1) paste0("-", p2))
  else bad("line ", i, " ", key, " p. ", p1, if (p2 != p1) paste0("-", p2), ": ", paste(why, collapse = "; "))
}
say("quotes: ", length(ms), " checked in ", md_path)
# nolint end
if (basename(md_path) == "bayesian_alignment.md" && length(ms) != n_quotes) {
  bad(length(ms), " quotes checked where ", n_quotes, " are expected: a quote left the checked form, or one was ",
      "added without changing `n_quotes`")
}

# ---- the text the page and number checks read
# Everything above "## The pages read". That section comes last and holds only its two lists, so nothing can be
# cited or measured below it unread. A blockquote's marker is dropped, so a quote wrapped across lines reads on.
# Inline code is blanked line by line: with letters for the page check (a code span is never a citation), with
# spaces for the number check (a number standing directly after a code span is still seen). A line with an odd
# number of backticks, or a fenced block, would hide what follows it, so each is a failure.
sp2 <- "[\\s\\p{Z}]"   # any space, the narrow and no-break ones included
read_at <- which(md == "## The pages read")
if (length(read_at) != 1L) {
  bad("the heading \"## The pages read\" appears ", length(read_at), " times, not once")
  read_at <- length(md) + 1L
}
below <- if (read_at[1] <= length(md)) md[-seq_len(read_at[1])] else character()
list_rx <- paste0("^- (", paste(book_names, collapse = "|"), "): [0-9, ]+$")
stray <- below[nzchar(trimws(below)) & !grepl(list_rx, below) & grepl("[0-9]|^#", below)]
for (x in stray) {
  bad("under \"## The pages read\" a line is neither a list of pages nor free of numbers and headings, so no check ",
      "would read it: ", substr(x, 1L, 60L))
}
lines_above <- md[seq_len(read_at[1] - 1L)]
if (any(grepl("^\\s*```", lines_above))) bad("a fenced code block: the page and number checks cannot read around one")
ticks <- lengths(regmatches(lines_above, gregexpr("`", lines_above, fixed = TRUE)))
for (i in which(ticks %% 2L == 1L & !grepl("^\\s*```", lines_above))) {
  bad("line ", i, " has an odd number of backticks: a code span that runs past its line hides what follows it")
}
lines_above <- sub("^\\s*(>\\s?)+", "", lines_above)
blank_code <- function(x, with) {
  hit <- gregexpr("`[^`]*`", x)[[1]]
  for (k in seq_along(hit)) {
    n_code <- attr(hit, "match.length")[k]
    if (hit[k] > 0) substr(x, hit[k], hit[k] + n_code - 1L) <- strrep(with, n_code)
  }
  x
}
body <- paste(vapply(lines_above, blank_code, "", with = "x", USE.NAMES = FALSE), collapse = " ")
body_n <- paste(vapply(lines_above, blank_code, "", with = " ", USE.NAMES = FALSE), collapse = " ")
# the words of a checked quotation are the book's, not the file's: a page or a number inside one is not a citation
# or a measurement of ours, so each checked passage is blanked (its citation, after it, stays)
for (k in seq_len(nrow(strict))) {
  passage <- substr(txt, strict$p_start[k] + 1L, strict$p_end[k] - 1L)
  body <- gsub(passage, strrep(" ", nchar(passage)), body, fixed = TRUE)
  body_n <- gsub(passage, strrep(" ", nchar(passage)), body_n, fixed = TRUE)
}

# ---- pages
# One form is read: one page after "p." or one range after "pp.", with its book: the checked form's citekey, or
# "Rethinking ch. 2, p. 44" / "BDA3 ch. 4, pp. 90-91". Anything else that looks like a page (a list, "page 44", no
# dot, a capital, another dash, more numbers after the citation) fails, so that it is rewritten in the one form.
# That narrows what can go unread and cannot close it: a page number written in words, or apart from any "p.",
# is seen by nothing here. The page must be one the PDF has, in the chapter named where the page's running head
# gives one, and the pages cited must be the pages listed as read.
cite_rx <- paste0("(?:\\(([A-Za-z0-9_]+),", sp2, "*|(Rethinking|BDA3) ch\\. ([0-9]+), )?\\b(pp?\\.)", sp2,
                  "*([0-9]{1,4})(?:", sp2, "*[-–]", sp2, "*([0-9]{1,4}))?")
cm_all <- gregexpr(cite_rx, body, perl = TRUE)[[1]]
strict_at <- if (cm_all[1] > 0) attr(cm_all, "capture.start")[, 4] else integer()
strict_end <- if (cm_all[1] > 0) as.integer(cm_all) + attr(cm_all, "match.length") else integer()
wide <- gregexpr(paste0("(?i)\\b(pp?|pg|pages?)\\.?", sp2, "*[0-9]"), body, perl = TRUE)[[1]]
for (w in if (wide[1] > 0) as.integer(wide) else integer()) {
  if (!w %in% strict_at) {
    bad("a page is cited in a form this check does not read, at: ", substr(body, max(1L, w - 30L), w + 20L))
  }
}
more_rx <- paste0("^", sp2, "*(?:[0-9]|[\\p{Pd}\u2212/]", sp2, "*[0-9]|ff\\b|(?:,|;|and|or|to|&|also|through)", sp2,
                  "*(?:also", sp2, "+)?[0-9])")
for (e in strict_end) {
  if (grepl(more_rx, substr(body, e, e + 24L), perl = TRUE)) {
    bad("more follows a page citation than one page or range: give each page its own citation, at: ",
        substr(body, max(1L, e - 40L), e + 16L))
  }
}
# the chapter a page is in, from its running head, or NA where the head gives none (a chapter's first page)
page_chapter <- function(key, p) {
  x <- tryCatch(page_text(key, p)$txt, error = function(e) character())
  x <- trimws(grep("electronic edition", x[nzchar(trimws(x))], value = TRUE, invert = TRUE))
  # a section head ("4.4. FREQUENCY ..."), a chapter head after the folio ("84   4. ASYMPTOTICS ..."), or a
  # chapter's first page ("Chapter 13"; "2       Small Worlds ...")
  head_rx <- c("^([0-9]+)\\.[0-9]+\\.", "^[0-9]+\\s+([0-9]+)\\.\\s+[A-Z]", "^Chapter ([0-9]+)$",
               "^([0-9]+)\\s{3,}[A-Z][a-z]")
  for (rx in head_rx) {
    hit <- regmatches(utils::head(x, 2), regexec(rx, utils::head(x, 2)))
    hit <- hit[lengths(hit) > 0L]
    if (length(hit)) return(as.integer(hit[[1]][2]))
  }
  NA_integer_
}
n_read <- if (cm_all[1] > 0) length(cm_all) else 0L
if (basename(md_path) == "bayesian_alignment.md" && n_read != n_pages) {
  bad(n_read, " page citations read where ", n_pages, " are expected: a citation is written in a form the check ",
      "does not read, or one was added or removed without changing `n_pages`")
}
cited <- stats::setNames(vector("list", length(books)), names(books))
chapters_held <- 0L
chapters_named <- 0L
for (m in regmatches(body, list(cm_all))[[1]]) {
  g <- regmatches(m, regexec(cite_rx, m, perl = TRUE))[[1]]
  key <- if (nzchar(g[2])) g[2] else if (nzchar(g[3])) names(book_names)[match(g[3], book_names)] else NA_character_
  if (is.na(key) || !key %in% names(books)) {
    bad("a page citation names no book and chapter this check holds: ", m)
    next
  }
  p1 <- as.integer(g[6])
  p2 <- if (nzchar(g[7])) as.integer(g[7]) else p1
  if (p2 < p1 || p2 > p1 + 20L || (g[5] == "p." && p2 != p1) || (g[5] == "pp." && p2 == p1)) {
    bad("not one page after p. or one range after pp.: ", m)
    next
  }
  if (nzchar(g[4])) {
    chapters_named <- chapters_named + 1L
    for (p in seq(p1, p2)) {
      ch <- page_chapter(key, p)
      if (!is.na(ch)) chapters_held <- chapters_held + 1L
      if (!is.na(ch) && ch != as.integer(g[4])) {
        bad(g[3], " p. ", p, " is in chapter ", ch, ", not chapter ", g[4])
      }
    }
  }
  cited[[key]] <- union(cited[[key]], seq(p1, p2))
}
for (key in names(books)) {
  name <- book_names[[key]]
  if (!length(cited[[key]])) bad("no page of ", name, " is cited: the page check read nothing")
  for (p in sort(cited[[key]])) {
    ok <- tryCatch(page_text(key, p)$folio, error = function(e) FALSE)
    if (!ok) bad(name, " p. ", p, " is cited and the PDF has no page carrying that number")
  }
  line <- grep(paste0("^- ", name, ": "), below, value = TRUE)
  rest <- if (length(line) == 1L) sub("^[^:]*:", "", line) else ""
  listed <- as.integer(regmatches(rest, gregexpr("[0-9]+", rest))[[1]])
  if (length(line) != 1L) bad("The pages read: ", length(line), " lines for ", name, ", not one")
  for (p in setdiff(cited[[key]], listed)) bad("The pages read: ", name, " p. ", p, " is cited and not listed")
  for (p in setdiff(listed, cited[[key]])) bad("The pages read: ", name, " p. ", p, " is listed and cited nowhere")
  say("pages: ", name, " ", length(cited[[key]]), " cited, ", length(listed), " listed")
}
if (chapters_named > 0L && chapters_held == 0L) {
  bad("no page's running head gave a chapter, so no chapter named in a citation was held")
}
say("pages: ", n_read, " citations read; the chapter of ", chapters_held, " pages held to the running head")

# ---- numbers
# A number written to three or more decimals is a measurement. It must be a value some numeric cell of the logged
# run's CSVs rounds to, at the precision written, with the sign written (a number with no sign is held to
# magnitudes), or be one of `numbers_other`. This catches a mistyped or invented number. It does not hold a number
# to the design and quantity its sentence names: the pool is every cell of five files, in the rows of the models
# this file reviews, and the review re-reads those.
csvs <- c("recovery.csv", "recovery_flags.csv", "recovery_gof.csv", "recovery_starts.csv", "recovery_states.csv")
csv_values <- unlist(lapply(csvs, function(f) {
  d <- utils::read.csv(file.path("research", f), stringsAsFactors = FALSE)
  d <- d[d$model %in% models, , drop = FALSE]
  unlist(d[vapply(d, is.numeric, logical(1))], use.names = FALSE)
}))
csv_values <- csv_values[is.finite(csv_values)]
num_rx <- "(?<![0-9A-Za-z.#])[-+−]?[0-9]+\\.[0-9]{3,}(?![0-9])"
nums <- unique(regmatches(body_n, gregexpr(num_rx, body_n, perl = TRUE))[[1]])
for (n in nums) {
  digits <- nchar(sub("^[^.]*\\.", "", n))
  v <- suppressWarnings(as.numeric(sub("−", "-", n, fixed = TRUE)))
  if (is.na(v)) {
    bad("the number ", n, " could not be read")
    next
  }
  signed <- grepl("^[-+−]", n)
  have <- round(if (signed) csv_values else abs(csv_values), digits)
  if (!any(abs(have - v) < 1e-9) && !n %in% numbers_other) bad("the number ", n, " is in no recovery CSV")
}
if (!length(nums)) bad("no number to three or more decimals was found: the number check read nothing")
say("numbers: ", length(nums), " written to three or more decimals")

# ---- coverage
# the lines under one `##` heading, up to the next
section <- function(heading) {
  h <- which(md == paste("##", heading))
  if (length(h) != 1L) {
    bad("no single section \"## ", heading, "\": it is there ", length(h), " times")
    return(character())
  }
  nxt <- grep("^## ", md)
  end <- c(nxt[nxt > h], length(md) + 1L)[1] - 1L
  if (end > h) md[seq.int(h + 1L, end)] else character()
}
# the table rows of a section, as cells, the header and separator rows left out
table_rows <- function(heading) {
  r <- grep("^\\|", section(heading), value = TRUE)
  r <- r[!grepl("^\\|[\\s:|-]+\\|?\\s*$", r, perl = TRUE)]
  lapply(r[-1], function(x) trimws(strsplit(sub("^\\|", "", sub("\\|\\s*$", "", x)), "|", fixed = TRUE)[[1]]))
}
unbacktick <- function(x) sub("^`([^`]+)`$", "\\1", x)

rows <- table_rows("The choices")
cells <- lengths(rows)
ids <- vapply(rows, function(x) unbacktick(x[1]), character(1))
for (j in which(cells != 4L)) bad("The choices: ", ids[j], " has ", cells[j], " cells, not 4 (a | inside a cell?)")
vd <- vapply(rows, function(x) gsub("\\*", "", tolower(x[length(x)])), character(1))
text <- vapply(rows, function(x) if (length(x) >= 3L) x[3] else "", character(1))
for (k in setdiff(names(choices), ids)) bad("The choices: no row for ", k)
for (k in unique(ids[duplicated(ids)])) bad("The choices: ", k, " has more than one row")
for (k in setdiff(ids, names(choices))) bad("The choices: ", k, " is not a choice this check holds")
for (j in which(!vd %in% verdicts)) bad("The choices: ", ids[j], "'s last cell is not one verdict")
# a page inside a code span is no citation, so it is taken out before a row is asked whether it cites one
page_rx <- paste0("(Rethinking|BDA3) ch\\. [0-9]+, pp?\\. [0-9]+|\\((", paste(names(books), collapse = "|"),
                  "), pp?\\. [0-9]+")
for (j in which(vd %in% needs_page & !grepl(page_rx, gsub("`[^`]*`", "", text)))) {
  bad("The choices: ", ids[j], " is ", vd[j], " and cites no page")
}
say("The choices: ", length(rows), " rows for ", length(choices), "; ",
    paste(names(table(vd)), table(vd), sep = " ", collapse = ", "))
# every anchor of a choice is one whole line of its file, as written apart from its indent, and is there once; the
# row cites the line of the first. A whole line, so a line whose value changed, or one kept only in a comment, is
# no longer the anchor.
for (k in names(choices)) {
  src <- trimws(readLines(choices[[k]][1], warn = FALSE))
  at <- vapply(choices[[k]][-1], function(a) {
    hit <- which(src == a)
    if (length(hit) != 1L) {
      bad("choice ", k, ": an anchor is a whole line of ", choices[[k]][1], " ", length(hit), " times, not once: ", a)
      return(NA_integer_)
    }
    hit
  }, integer(1))
  j <- match(k, ids)
  if (is.na(j) || is.na(at[1])) next
  w <- regmatches(rows[[j]][2], regexec("^`?([^`:]+):([0-9]+)`?$", rows[[j]][2]))[[1]]
  if (!length(w)) {
    bad("choice ", k, ": its second cell is not `file:line`")
  } else if (w[2] != choices[[k]][1] || as.integer(w[3]) != at[1]) {
    bad("choice ", k, ": cites ", w[2], ":", w[3], " but its anchor is at ", choices[[k]][1], ":", at[1])
  }
}
# code under R/, comments left out
code_lines <- function(file) {
  x <- readLines(file, warn = FALSE)
  x[!grepl("^\\s*#", x)]
}
# The package is loaded here, once: what follows asks it which files are a model's and what its settings are.
pkg <- unname(read.dcf("DESCRIPTION", fields = "Package")[1, 1])
ns <- tryCatch({
  suppressMessages(pkgload::load_all(".", quiet = TRUE))
  asNamespace(pkg)
}, error = function(e) NULL)
model_files <- character()
if (!is.null(ns)) {
  listed <- get0("recovery_sources", envir = ns)
  for (m in setdiff(models, names(listed))) {
    bad("`models` names ", m, ", which the package's `recovery_sources` does not list")
  }
  model_files <- unique(unlist(listed[intersect(models, names(listed))]))
}
r_files <- intersect(list.files("R", pattern = "\\.R$", full.names = TRUE), model_files)
# a row about something the code does not do: a tripwire, not a proof. The lines of the models' source files
# under R/ (not the logged-run script, which the package also lists as a source) that hold one of the row's words
# are counted, and the count is the one the row was written against, so a new line
# with one of those words fails here until the row is read again. Code that does the thing in other words is not
# seen.
for (k in names(mentions)) {
  hit <- unlist(lapply(r_files, function(f) {
    x <- code_lines(f)
    x <- trimws(x[grepl(mentions[[k]][1], x, perl = TRUE, ignore.case = TRUE)])
    if (length(x)) paste0(f, ": ", x) else character()
  }))
  if (length(hit) != as.integer(mentions[[k]][2])) {
    bad("choice ", k, ": ", length(hit), " lines of the models' code match /", mentions[[k]][1],
        "/, where its row was written against ", mentions[[k]][2],
        if (length(hit)) paste0(": ", paste(hit, collapse = " ;; ")))
  }
  if (!k %in% names(choices)) bad("`mentions` names ", k, ", which is not a choice")
}
# a row about every one of several lines: each line holding the first text holds the second
for (k in names(every)) {
  x <- code_lines(every[[k]][1])
  has <- grepl(every[[k]][2], x, fixed = TRUE)
  if (!any(has)) bad("choice ", k, ": no line of ", every[[k]][1], " holds ", every[[k]][2])
  miss <- has & !grepl(every[[k]][3], x, fixed = TRUE)
  if (any(miss)) {
    bad("choice ", k, ": a line holds ", every[[k]][2], " without ", every[[k]][3], ": ", trimws(x[miss][1]))
  }
}

# ---- the denominator: settings asked of the package itself, each owned by a row that holds its value
# The package is loaded and asked, since no reading of its source finds every way a default or a check can be
# written. For each model in `models`, a setting is: every default, `NULL` aside, of every exported function
# defined in one of the model's files (a plain number is compared as a number, any other default as its text in
# backticks); every element of `recovery_bar` and of the model's `recovery_rule_<model>`, which must exist; and
# the name of every check a fit comes back with (`tiny_fit` fits one small survey a model) or the logged run
# recorded for the model. A row "holds" a value when the value is in its text: that the sentence around it is
# right is the review's to read.
settings <- list()
if (is.null(ns)) {
  bad("the package could not be loaded, so its settings were not read")
} else {
  exported <- getNamespaceExports(ns)
  for (nm in sort(exported)) {
    f <- get(nm, envir = ns)
    if (!is.function(f)) next
    # Out of scope only when it is defined in a file under R/ that is not one of the models'. An export whose
    # file cannot be told (no source kept, or built from text) stays in scope, so it cannot slip out unowned. One
    # made by a function defined in another file is read as that file's: a limit, stated in the header.
    src <- utils::getSrcFilename(f, full.names = TRUE)
    src <- if (length(src) == 1L) file.path("R", basename(src)) else NA_character_
    if (!is.na(src) && file.exists(src) && !src %in% model_files) next
    fm <- formals(f)
    for (a in names(fm)) {
      if (identical(fm[[a]], quote(expr = )) || is.null(fm[[a]])) next
      d <- fm[[a]]
      if (!is.numeric(d)) d <- paste0("`", paste(deparse(d), collapse = ""), "`")
      settings[[paste0(nm, "(", a, ")")]] <- d
    }
  }
  for (nm in setdiff(c("recovery_bar", paste0("recovery_rule_", models)), ls(ns, all.names = TRUE))) {
    bad("the package has no `", nm, "`, so a model's rule was not read as settings")
  }
  for (nm in intersect(c("recovery_bar", paste0("recovery_rule_", models)), ls(ns, all.names = TRUE))) {
    v <- get(nm, envir = ns)
    if (is.null(names(v)) || !all(nzchar(names(v)))) {
      bad(nm, " has an element with no name, so its values were not read as settings")
      next
    }
    for (a in names(v)) settings[[paste0(nm, "[", a, "]")]] <- v[[a]]
  }
  check_names <- character()
  for (model in models) {
    if (!model %in% names(tiny_fit)) {
      bad("the model ", model, " has no entry in `tiny_fit`, so the names of its checks were not read")
      next
    }
    got <- tryCatch(tiny_fit[[model]](ns)$diagnostics$check, error = function(e) NULL)
    if (is.null(got)) bad("the small fit of ", model, " failed, so the names of its checks were not read")
    check_names <- c(check_names, got)
  }
  flags_csv <- utils::read.csv(file.path("research", "recovery_flags.csv"), stringsAsFactors = FALSE)
  if (!all(c("model", "check") %in% names(flags_csv))) {
    bad("research/recovery_flags.csv has no `model` or no `check` column, so the logged run's checks were not read")
  }
  flag_checks <- sub(": .*$", "", flags_csv$check[flags_csv$model %in% models])
  for (k in setdiff(unique(c(check_names, flag_checks)), "any")) settings[[paste0("check: ", k)]] <- paste0("`", k, "`")
}
for (k in names(settings)) {
  own <- if (k %in% names(owners)) owners[[k]] else NA_character_
  if (is.na(own)) {
    bad("the code has the setting ", k, " (", format(settings[[k]]), ") and no row owns it")
    next
  }
  j <- match(own, ids)
  if (is.na(j)) {
    bad("the setting ", k, " is owned by ", own, ", which has no row")
    next
  }
  want <- settings[[k]]
  if (is.character(want)) {
    found <- grepl(want, text[j], fixed = TRUE)   # a check's name or a default's text, in backticks
  } else {
    # numbers as written, a thousands separator read as part of its number ("1,000" is 1000, not 1 and 0)
    said <- regmatches(text[j], gregexpr("[0-9]+(?:,[0-9]{3})*(?:\\.[0-9]+)?(?:e-?[0-9]+)?", text[j], perl = TRUE))[[1]]
    found <- any(abs(suppressWarnings(as.numeric(gsub(",", "", said))) - want) < 1e-12, na.rm = TRUE)
  }
  if (!found) bad("the setting ", k, " is ", format(want), " in the code, and its row ", own, " does not hold it")
}
for (k in setdiff(names(owners), names(settings))) {
  bad("`owners` names the setting ", k, ", which the code no longer has")
}
say("settings: ", length(settings), " asked of the package, each owned by a row")

# a "should change" names its issue as "Issue #N", is listed by its id under "What should change" in a list item
# that names the same issue, and nothing else is listed there. A list item is its lines together, since it wraps.
change <- unique(ids[vd == "should change"])
change_lines <- section("What should change")
change_items <- strsplit(paste(change_lines, collapse = "\n"), "\n(?=- )|\n\\s*\n", perl = TRUE)[[1]]
change_items <- gsub("\\s+", " ", change_items)
for (k in change) {
  n <- regmatches(text[match(k, ids)], regexec("Issue #([0-9]+)(?![0-9])", text[match(k, ids)], perl = TRUE))[[1]]
  if (!length(n)) {
    bad("The choices: ", k, " should change and names no issue (Issue #N)")
    next
  }
  on <- grep(paste0("`", k, "`"), change_items, fixed = TRUE, value = TRUE)
  if (length(on) && !any(grepl(paste0("(?<![A-Za-z0-9/])#", n[2], "(?![0-9])"), on, perl = TRUE))) {
    bad("What should change: the item naming ", k, " does not name its issue, #", n[2])
  }
}
listed <- unlist(regmatches(change_lines, gregexpr("`[a-z_]+`", change_lines)))
listed <- intersect(unbacktick(unique(listed)), names(choices))
for (k in setdiff(change, listed)) bad("What should change: no mention of ", k, ", whose verdict is should change")
for (k in setdiff(listed, change)) bad("What should change: names ", k, ", whose verdict is not should change")
say("What should change: ", length(change), " rows, ", length(listed), " named")

n_start <- length(table_rows("The starting list"))
if (n_start != n_starting) bad("The starting list: ", n_start, " rows, not ", n_starting)
say("The starting list: ", n_start, " rows")

say(if (fail) paste0("FAILED: ", fail, " problems") else "PASS")

if (!nzchar(Sys.getenv("MD"))) {
  # The log's name says which branch made it (#54): nothing after the date on the default branch, the issue as
  # `i<N>` on a branch named `<N>-...`. Anywhere else no name is safe from another run's, so no log is written.
  branch <- git("symbolic-ref", "--short", "-q", "HEAD")
  default <- sub("^origin/", "", git("symbolic-ref", "--short", "-q", "refs/remotes/origin/HEAD"))
  if (is.na(default) || !nzchar(default)) default <- "main"
  segment <- if (is.na(branch)) {
    NA_character_
  } else if (identical(branch, default)) {
    ""
  } else if (grepl("^[0-9]+-", branch)) {
    paste0("_i", sub("-.*$", "", branch))
  } else {
    NA_character_
  }
  if (is.na(segment)) {
    cat("no log written: ", if (is.na(branch)) "HEAD is detached" else paste0("the branch ", branch,
        " is not ", default, " and its name starts with no issue number"), "\n", sep = "")
  } else {
    day <- format(Sys.time(), "%Y%m%d", tz = "UTC")
    out <- file.path("data-raw", "logs", "bayesian_alignment", paste0(day, segment, "_bayesian_alignment_check.txt"))
    dir.create(dirname(out), recursive = TRUE, showWarnings = FALSE)
    writeLines(log, out)
    cat("log: ", out, "\n", sep = "")
  }
}
if (fail) quit(status = 1L)
