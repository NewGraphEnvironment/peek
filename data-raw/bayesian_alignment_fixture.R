# data-raw/bayesian_alignment_fixture.R
# ---------------------------------------------------------------------------
# Write a small research file that data-raw/bayesian_alignment_check.R passes, for
# data-raw/bayesian_alignment_mutate.py to plant defects in: every choice a row with its true line, the rows that
# own a setting stating its value, one "should change" row that names an issue and is listed with it, two quotes
# that are on their pages, and the pages read listed last. The item under "What should change" wraps onto a
# second line, as a real one would.
#
# RUN: Rscript data-raw/bayesian_alignment_fixture.R <the check script> <the file to write>   (from the package root)
# ---------------------------------------------------------------------------
a <- commandArgs(TRUE)
script <- readLines(a[1], warn = FALSE)
# the pattern's entry, between its marker lines: its `choices` are the rows the fixture writes
entry <- seq(which(script == "# entry: occupancy"), which(script == "# end entry: occupancy"))
from <- entry[grep("^  choices <- list\\($", script[entry])]
to <- entry[grep("^  # nolint end$", script[entry])] - 1L
stopifnot(length(from) == 1L, length(to) == 1L)
eval(parse(text = script[from:to]))
says <- c(
  interval_level = "The default is 0.95.", gof_p_value = "199 simulated surveys by default.",
  gof_alpha = "`gof` fails below 0.05.", boundary_limit = "`boundary` fails within 0.01.",
  boundary_reads_headline = "`boundary_fitted` reads every fitted value.",
  sim_truth = "Missing 0 and turnover 0 by default.", bar = "Bias within 0.02, coverage of at least 0.90.",
  standard_rule = "At least 60 sites, psi from 0.3 to 0.7, detected at 0.8.",
  optimiser_code = "`optimiser` must be 0.", hessian_limit = "`hessian` above a limit.",
  se_finite = "`standard_errors` must be 0.",
  sample_checks = "`sites_with_detection`, `sites_revisited`, `visits_without_detection`.",
  covariate_place = "Each formula defaults to `~1`.",
  likelihood_no_prior = "No prior; low detection biases psi +0.122.",
  aic = "Reported and compared with nothing (BDA3 ch. 13, p. 311). Issue #99.",
  offset_refused = "A free coefficient is a hypothesis (Rethinking ch. 11, p. 357)."
)
rows <- vapply(names(choices), function(k) {
  src <- trimws(readLines(choices[[k]][1], warn = FALSE))
  at <- which(src == choices[[k]][2])
  verdict <- if (k == "aic") "should change" else if (k == "offset_refused") "aligned" else "no bearing"
  text <- if (k %in% names(says)) says[[k]] else "What it does."
  sprintf("| `%s` | `%s:%d` | %s | %s |", k, choices[[k]][1], at, text, verdict)
}, character(1))
filler <- paste(rep("Filler text that keeps the two citations apart, so neither quote sits near the other one.", 4),
                collapse = " ")
md <- c(
  "# Fixture", "",
  "A parameter in front of the exposure is a hypothesis of its own:", "",
  paste0("> \"You can also put a parameter in front of log τi , which is one way to model the hypothesis that ",
         "the rate is not constant with time.\" (mcelreath2020StatisticalRethinking, p. 357)"),
  "", filler, "",
  paste0("A penalised fit is a mode: \"the posterior mode is often used in statistical practice as a point ",
         "estimate ... in the guise of a penalized likelihood estimate\" (gelman_etal2013Bayesiandata, p. 311)."),
  "", filler, "",
  "Numbers the check must read without a sign of their own: a bias of 0.066 in size, in <0.2815 of fits.", "",
  "## The choices", "",
  "| choice | where | what it does, against the books | verdict |", "|---|---|---|---|", rows, "",
  "## What should change", "", "- `aic`: compare fits or drop", "  it (#99).", "",
  "## The pages read", "", "- Rethinking: 357", "- BDA3: 311", ""
)
writeLines(md, a[2])
