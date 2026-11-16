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
# PAGES. Every page citation names its book and chapter ("Rethinking ch. 2, p. 44"; "BDA3 ch. 4, pp. 90-91") or
# stands in a checked quote's citation; the page must be one the PDF has; and the pages the file cites must be the
# pages it lists under "## The pages read", both ways, so that list is the check's own count, not the author's.
# NUMBERS. A number written to three or four decimals must be in research/recovery*.csv, at that precision and
# with that sign.
# COVERAGE. The table under "## The choices": four cells a row (the id in backticks, `file:line`, what the choice
# is against the books, one verdict). Every id of `choices` below has one row; its `file:line` must name the
# anchor's file and the line its first anchor stands on, and every anchor must occur once in that file. A row
# about what the code does not do is held by a pattern that matches no code under R/ (`absent`); a row about
# every one of several lines by a count (`every`). A verdict about the books cites a page. A row whose verdict is
# "should change" names an issue (#N) and is listed, by its id, under "## What should change"; an id listed there
# with another verdict fails. The table under "## The starting list" has `n_starting` rows.
# THE DENOMINATOR. The ids are the author's, so the check also reads the code for what a review of it must not
# miss: every numeric default of an exported function, every element of `recovery_bar` and of a
# `recovery_rule_*`, every check name in research/recovery_flags.csv. Each must be owned by a row (`owners`) that
# states its value, and a setting the code gains later fails here until a row owns it.
#
# INPUT:  research/bayesian_alignment.md (or MD=<path>); the files the anchors name; the two PDFs under
#         ZOTERO_DIR/storage (default ~/Zotero), by the attachment keys below
# OUTPUT: data-raw/logs/bayesian_alignment/<yyyymmdd>_bayesian_alignment_check.txt (not with MD= set);
#         exits 1 on any failure
# RUN:    Rscript data-raw/bayesian_alignment_check.R   (from the package root; needs pdftotext)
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
n_quotes <- 28L   # the quotes research/bayesian_alignment.md checks; change it with the file
n_starting <- 12L # the rows of the issue's starting list
# numbers written to three or four decimals that are in no CSV: one seeded fit with a detection for each of three
# passes, measured for the review to show what the `estimates` row reports (its code is in the review's findings,
# planning/archive, issue 18)
numbers_other <- c("0.306", "0.529", "0.253", "0.184", "0.322")
# the pattern's choices, each with its file and the lines of code that make it: the row cites the first, and every one
# must occur once in the file. An anchor is a line of code as written, so these lines are as long as the code's.
# nolint start: line_length_linter.
choices <- list(
  interval_wald_logit   = c("R/utils.R", "lower = stats::plogis(eta - z * se_eta),"),
  se_delta              = c("R/utils.R", "se = se_eta * est * (1 - est),"),
  interval_coefficient  = c("R/utils.R", "data.frame(estimate = eta, se = se_eta, lower = eta - z * se_eta, upper = eta + z * se_eta)"),
  interval_level        = c("R/pk_fit_occupancy.R", "site = NULL, visit = NULL, level = 0.95, nsim = 199) {"),
  interval_missing      = c("R/utils.R", "se_eta[!ok] <- NA_real_"),
  estimate_at_mean      = c("R/pk_fit_occupancy.R", "d_psi$x_mean <- colMeans(d_psi$x)"),
  likelihood_no_prior   = c("R/pk_fit_occupancy.R", "unmarked::occu(d$frame$formula, data = umf, se = TRUE)"),
  boundary_limit        = c("R/pk_diag_boundary.R", "pk_diag_boundary <- function(fit, distance = 0.01) {"),
  two_starts            = c("R/pk_fit_occupancy.R", "if (length(fits) == 2 && nll[[\"data\"]] < nll[[\"default\"]] - margin) start <- \"data\"", "margin <- 1e-3", "fits <- fits[!vapply(fits, is.null, logical(1))]"),
  start_from_data       = c("R/pk_fit_occupancy.R", "if (!is.na(i_psi0)) from_data[i_psi0] <- stats::qlogis(clamp(mean(detected)))"),
  optimiser_code        = c("R/pk_diag_convergence.R", "diagnostics_row(\"optimiser\", code, 0, !is.na(code) && code == 0, note),"),
  hessian_limit         = c("R/pk_diag_convergence.R", "limit_hessian <- 1e-6"),
  se_finite             = c("R/pk_diag_convergence.R", "diagnostics_row(\"standard_errors\", se_bad, 0, se_bad == 0)"),
  sample_checks         = c("R/pk_fit_occupancy.R", "diagnostics_row(\"sites_with_detection\", detected, 1, detected >= 1),"),
  gof_statistic         = c("R/pk_fit_occupancy.R", "total <- total + sum((observed - expected)^2 / expected) + (length(i) - sum(expected))"),
  gof_simulate_plugin   = c("R/pk_fit_occupancy.R", "sim <- pk_sim_occupancy(nrow(y), ncol(y), psi = fit$fitted$psi, p = p)"),
  gof_refit             = c("R/pk_diag_gof.R", "fitted_sim <- tryCatch(gof_refit(fit, y_sim), error = function(e) NULL)"),
  gof_p_value           = c("R/pk_diag_gof.R", "p_value <- (1 + sum(simulated[ok] >= observed)) / (sum(ok) + 1)"),
  gof_alpha             = c("R/pk_diag_gof.R", "pk_diag_gof <- function(fit, nsim = 199, alpha = 0.05) {"),
  gof_chat              = c("R/pk_diag_gof.R", "\"chi-square %.1f, c-hat %.2f, %d simulated surveys\", observed, observed / mean(simulated[ok]), sum(ok)"),
  diag_pass_fail        = c("R/fit-object.R", "pass = as.logical(pass), note = note"),
  diag_with_every_fit   = c("R/pk_fit_occupancy.R", "fit$diagnostics <- diagnostics_all(fit, nsim)"),
  bar                   = c("R/recovery.R", "recovery_bar <- c(bias = 0.02, coverage = 0.90)"),
  bar_mean_error        = c("R/recovery.R", "parameter = x$parameter[1], truth = mean(x$truth), mean = mean(x$estimate), bias = mean(err),"),
  bar_coverage          = c("R/recovery.R", "covered <- !is.na(x$lower) & !is.na(x$upper) & x$lower <= x$truth & x$truth <= x$upper"),
  bar_mc_error          = c("R/recovery.R", "mcse = stats::sd(err) / sqrt(nrow(x)), coverage = mean(covered), n = nrow(x),"),
  bar_errors_left_out   = c("R/recovery.R", "fit <- tryCatch(suppressWarnings(d$fit(sim)), error = function(e) NULL)", "errors <- errors + 1L"),
  bar_among_the_rest    = c("R/recovery.R", "rest <- !x$flagged"),
  bar_refuses           = c("data-raw/recovery_run.R", "stop(\"a standard design misses the bar at \", reps, \" replicates; nothing was written\")"),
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
  missing_visit         = c("R/pk_fit_occupancy.R", "made <- as.vector(t(!is.na(y)))"),
  missing_covariate     = c("R/pk_fit_occupancy.R", "if (length(site_used) && anyNA(site[site_used])) {"),
  state_summed_out      = c("R/pk_fit_occupancy.R", "sum(psi[i] * lik + (1 - psi[i]) * all(h == 0))"),
  no_site_state         = c("R/pk_fit_occupancy.R", "fitted = list(psi = unname(stats::plogis(drop(d$psi$x %*% b_psi))), p = p_fitted)"),
  no_false_positive     = c("R/pk_sim_occupancy.R", "y <- matrix(stats::rbinom(n_site * n_visit, 1L, p_mat), n_site, n_visit) * z"),
  closure_case          = c("R/recovery-occupancy.R", "closure <- list(sites = 100, visits = 8, psi = 0.5, p = 0.3, turnover = 0.3)"),
  heterogeneity_case    = c("R/recovery-occupancy.R", "differs = list(what = \"detection differs among sites\", sites = 100, visits = 8, psi = 0.5, p = c(0.6, 0.1),"),
  falling_p_case        = c("R/recovery-occupancy.R", "falling <- list(sites = 150, visits = 3, psi = 0.7, p = c(0.6, 0.4, 0.2))"),
  no_pooling            = c("R/pk_fit_occupancy.R", "if (any(c(\"|\", \"||\") %in% all.names(part[[2]]))) {")
)
# nolint end
# what the code does not do, by choice: a pattern that must match no line of code under R/
absent <- list(
  likelihood_no_prior = "penal|prior",
  aic = "(fit|x|object)\\$aic",
  gof_chat = "c_hat|chat",
  no_site_state = "ranef|conditional"
)
# what every one of several lines does: in the file, each line of code holding the first text holds the second
every <- list(
  recovery_gof_off = c("R/recovery-occupancy.R", "pk_fit_occupancy(", "nsim = 0")
)
# the settings the code holds (read from it below), each with the choice whose row states its value
owners <- c(
  "pk_fit_occupancy(level)" = "interval_level", "pk_fit_occupancy(nsim)" = "gof_p_value",
  "pk_diag_gof(nsim)" = "gof_p_value", "pk_diag_gof(alpha)" = "gof_alpha",
  "pk_diag_boundary(distance)" = "boundary_limit",
  "pk_sim_occupancy(missing)" = "sim_truth", "pk_sim_occupancy(turnover)" = "sim_truth",
  "recovery_bar[bias]" = "bar", "recovery_bar[coverage]" = "bar",
  "recovery_rule_occupancy[sites]" = "standard_rule", "recovery_rule_occupancy[psi_low]" = "standard_rule",
  "recovery_rule_occupancy[psi_high]" = "standard_rule", "recovery_rule_occupancy[detected]" = "standard_rule",
  "check: optimiser" = "optimiser_code", "check: hessian" = "hessian_limit", "check: standard_errors" = "se_finite",
  "check: boundary" = "boundary_limit", "check: sites_with_detection" = "sample_checks",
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
  out <- suppressWarnings(system2("git", c(...), stdout = TRUE, stderr = FALSE))
  if (length(attr(out, "status"))) NA_character_ else paste(out, collapse = " ")
}
say("bayesian_alignment_check ", format(Sys.time(), "%Y-%m-%dT%H:%M:%SZ", tz = "UTC"))
say("commit ", git("rev-parse", "HEAD"), "; ", md_path, " md5 ", unname(tools::md5sum(md_path)))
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

# ---- pages
# Every page citation names its book: the checked form's citekey, or "Rethinking ch. 2, p. 44" / "BDA3 ch. 4,
# pp. 90-91". The page must be one the PDF has, and the pages the file cites must be the pages it lists as read.
cite_rx <- paste0("(?:\\(([A-Za-z0-9_]+),", sp_rx, "*|(Rethinking|BDA3) ch\\. [0-9]+, )?\\bpp?\\.", sp_rx,
                  "*([0-9]+)(?:", sp_rx, "*[-–]", sp_rx, "*([0-9]+))?")
read_at <- which(md == "## The pages read")
body <- if (length(read_at) == 1L) paste(md[seq_len(read_at - 1L)], collapse = " ") else txt
cm2 <- gregexpr("`[^`]*`", body)[[1]]
for (k in seq_along(cm2)) {
  n_code <- attr(cm2, "match.length")[k]
  if (cm2[k] > 0) substr(body, cm2[k], cm2[k] + n_code - 1L) <- strrep("x", n_code)
}
cited <- list()
for (m in regmatches(body, gregexpr(cite_rx, body, perl = TRUE))[[1]]) {
  g <- regmatches(m, regexec(cite_rx, m, perl = TRUE))[[1]]
  key <- if (nzchar(g[2])) g[2] else if (nzchar(g[3])) names(books)[match(g[3], book_names)] else NA_character_
  if (is.na(key) || !key %in% names(books)) {
    bad("a page citation names no book and chapter this check holds: ", m)
    next
  }
  p1 <- as.integer(g[4])
  p2 <- if (nzchar(g[5])) as.integer(g[5]) else p1
  if (p2 < p1 || p2 > p1 + 20L) {
    bad("pages ", p1, "-", p2, " are not a range")
    next
  }
  cited[[key]] <- union(cited[[key]], seq(p1, p2))
}
for (key in names(books)) {
  name <- book_names[[key]]
  for (p in sort(cited[[key]])) {
    ok <- tryCatch(page_text(key, p)$folio, error = function(e) FALSE)
    if (!ok) bad(name, " p. ", p, " is cited and the PDF has no page carrying that number")
  }
  after <- if (length(read_at) == 1L) md[-seq_len(read_at)] else character()
  line <- grep(paste0("^- ", name, ": "), after, value = TRUE)
  rest <- if (length(line) == 1L) sub("^[^:]*:", "", line) else ""
  listed <- as.integer(regmatches(rest, gregexpr("[0-9]+", rest))[[1]])
  if (length(line) != 1L) bad("The pages read: ", length(line), " lines for ", name, ", not one")
  for (p in setdiff(cited[[key]], listed)) bad("The pages read: ", name, " p. ", p, " is cited and not listed")
  for (p in setdiff(listed, cited[[key]])) bad("The pages read: ", name, " p. ", p, " is listed and cited nowhere")
  say("pages: ", name, " ", length(cited[[key]]), " cited, ", length(listed), " listed")
}

# ---- numbers
# A number written to three or four decimals is a measurement: it must be in the CSVs the logged run wrote, at the
# precision written and with the sign written, or be one of `numbers_other`.
csvs <- c("recovery.csv", "recovery_flags.csv", "recovery_gof.csv", "recovery_starts.csv")
csv_values <- unlist(lapply(csvs, function(f) {
  d <- utils::read.csv(file.path("research", f), stringsAsFactors = FALSE)
  unlist(d[vapply(d, is.numeric, logical(1))], use.names = FALSE)
}))
csv_values <- csv_values[is.finite(csv_values)]
num_rx <- "(?<![0-9A-Za-z.#])[+-−]?[01]\\.[0-9]{3,4}(?![0-9])"
nums <- unique(regmatches(body, gregexpr(num_rx, body, perl = TRUE))[[1]])
for (n in nums) {
  digits <- nchar(sub("^[^.]*\\.", "", n))
  v <- as.numeric(sub("−", "-", n))
  signed <- grepl("^[+-−]", n)
  have <- round(if (signed) csv_values else abs(csv_values), digits)
  if (!any(abs(have - v) < 1e-9) && !n %in% numbers_other) bad("the number ", n, " is in no recovery CSV")
}
say("numbers: ", length(nums), " written to three or four decimals")

# ---- coverage
# the lines under one `##` heading, up to the next
section <- function(heading) {
  h <- which(md == paste("##", heading))
  if (length(h) != 1L) {
    bad("the heading \"## ", heading, "\" appears ", length(h), " times")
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
page_rx <- paste0("(Rethinking|BDA3) ch\\. [0-9]+, pp?\\. [0-9]+|\\((", paste(names(books), collapse = "|"),
                  "), pp?\\. [0-9]+")
for (j in which(vd %in% needs_page & !grepl(page_rx, text))) {
  bad("The choices: ", ids[j], " is ", vd[j], " and cites no page")
}
say("The choices: ", length(rows), " rows for ", length(choices), "; ",
    paste(names(table(vd)), table(vd), sep = " ", collapse = ", "))
# every anchor of a choice occurs once in its file; the row cites the line of the first
for (k in names(choices)) {
  src <- readLines(choices[[k]][1], warn = FALSE)
  at <- vapply(choices[[k]][-1], function(a) {
    hit <- which(grepl(a, src, fixed = TRUE))
    if (length(hit) != 1L) {
      bad("choice ", k, ": an anchor occurs ", length(hit), " times in ", choices[[k]][1], ", not once: ", a)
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
r_files <- list.files("R", pattern = "\\.R$", full.names = TRUE)
# a row about something the code does not do: its pattern matches no line of code under R/
for (k in names(absent)) {
  hit <- unlist(lapply(r_files, function(f) {
    x <- code_lines(f)
    paste0(f, ": ", trimws(x[grepl(absent[[k]], x, perl = TRUE)]))[any(grepl(absent[[k]], x, perl = TRUE))]
  }))
  hit <- hit[!grepl(": $", hit)]
  if (length(hit)) bad("choice ", k, ": says the code has none of /", absent[[k]], "/ and it does: ", hit[1])
  if (!k %in% names(choices)) bad("`absent` names ", k, ", which is not a choice")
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

# ---- the denominator: settings read from the code, each owned by a row that states its value
exported <- sub("^export\\((.*)\\)$", "\\1", grep("^export\\(", readLines("NAMESPACE", warn = FALSE), value = TRUE))
settings <- list()
for (f in r_files) {
  for (e in as.list(parse(f, keep.source = FALSE))) {
    if (!is.call(e) || !identical(e[[1]], as.name("<-")) || !is.name(e[[2]])) next
    nm <- as.character(e[[2]])
    rhs <- e[[3]]
    if (is.call(rhs) && identical(rhs[[1]], as.name("function")) && nm %in% exported) {
      fm <- rhs[[2]]
      for (a in names(fm)) if (is.numeric(fm[[a]])) settings[[paste0(nm, "(", a, ")")]] <- fm[[a]]
    } else if (grepl("^recovery_(bar|rule_)", nm)) {
      v <- eval(rhs, baseenv())
      for (a in names(v)) settings[[paste0(nm, "[", a, "]")]] <- v[[a]]
    }
  }
}
flag_checks <- unique(sub(": .*$", "", utils::read.csv(file.path("research", "recovery_flags.csv"))$check))
for (k in setdiff(flag_checks, "any")) settings[[paste0("check: ", k)]] <- paste0("`", k, "`")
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
    found <- grepl(want, text[j], fixed = TRUE)   # a check's name, in backticks
  } else {
    said <- regmatches(text[j], gregexpr("[0-9]+(?:\\.[0-9]+)?(?:e-?[0-9]+)?", text[j], perl = TRUE))[[1]]
    found <- any(abs(suppressWarnings(as.numeric(said)) - want) < 1e-12, na.rm = TRUE)
  }
  if (!found) bad("the setting ", k, " is ", format(want), " in the code, and its row ", own, " does not say so")
}
for (k in setdiff(names(owners), names(settings))) {
  bad("`owners` names the setting ", k, ", which the code no longer has")
}
say("settings: ", length(settings), " read from the code, each owned by a row")

# a "should change" names its issue and is listed under "What should change", and nothing else is listed there
change <- unique(ids[vd == "should change"])
for (k in change) {
  if (!grepl("#[0-9]+", paste(rows[[match(k, ids)]], collapse = " "))) {
    bad("The choices: ", k, " should change and names no issue (#N)")
  }
}
listed <- unlist(regmatches(section("What should change"), gregexpr("`[a-z_]+`", section("What should change"))))
listed <- intersect(unbacktick(unique(listed)), names(choices))
for (k in setdiff(change, listed)) bad("What should change: no mention of ", k, ", whose verdict is should change")
for (k in setdiff(listed, change)) bad("What should change: names ", k, ", whose verdict is not should change")
say("What should change: ", length(change), " rows, ", length(listed), " named")

n_start <- length(table_rows("The starting list"))
if (n_start != n_starting) bad("The starting list: ", n_start, " rows, not ", n_starting)
say("The starting list: ", n_start, " rows")

say(if (fail) paste0("FAILED: ", fail, " problems") else "PASS")

if (!nzchar(Sys.getenv("MD"))) {
  day <- format(Sys.time(), "%Y%m%d", tz = "UTC")
  out <- file.path("data-raw", "logs", "bayesian_alignment", paste0(day, "_bayesian_alignment_check.txt"))
  dir.create(dirname(out), recursive = TRUE, showWarnings = FALSE)
  writeLines(log, out)
}
if (fail) quit(status = 1L)
