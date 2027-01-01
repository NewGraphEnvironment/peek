# Show each guard red: restore one defect at a time in a copy of the package and report any
# the tests do not notice (peek#3, and the bar for going public, peek#8).
#
# Usage, from the package root, with the code committed:
#   Rscript data-raw/recovery_mutate.R [--workers=N] [<id> ...] 2>&1 |
#     tee data-raw/logs/recovery_run/<yyyymmdd>_recovery_mutate_occupancy.txt
#
# The copy is a git worktree of HEAD in a temporary directory, so the checkout is never edited
# and a test run here cannot meet a planted defect. Rows run side by side, `--workers` of them
# at once (4 by default, and never more than the machine's cores), each worker with a worktree
# of its own, since a row edits a file in place. Each row's tests are a separate Rscript, as
# they were when rows ran one after another, so a row's result does not depend on which ran
# beside it. The rows expected to take longest start first, by what their test files took in
# the run with no mutation. The log prints a line as each row ends, then every row in the
# table's order. Each mutation is an exact piece of source
# and what replaces it. A mutation whose source is not found exactly once stops the script: the
# list cannot go stale quietly. The tests named for a mutation are run first with no mutation,
# and must pass, or "noticed" would mean nothing.
#
# A row restores a defect in the package's code that a test exists to catch: in the simulator,
# the fit, the checks, the harness, the designs. It cannot reach the guards that are not
# tests of `R/`: the article's `stopifnot()`s, the scripts' own refusals and the workflow's job
# are each shown red by hand where they were written (planning/archive, peek#3).
#
# Run with every row, the script ends by listing the tests no row turned red, out of every
# test in the suite, so "every test is shown red" is measured and not claimed. A test left on
# that list is there for a reason said in research/recovery.md (how a fit prints, a seed
# giving the same result twice, the naming scheme, DESCRIPTION), or it needs a row.
#
# A later model adds its rows to `mutations`, as multi-scale occupancy (peek#11), removal
# (peek#12), activity overlap (peek#13) and richness (peek#14) did. The rows for the detection-record table
# and the steps after the read (peek#2) follow the models', and the electrofishing reader's (peek#26)
# follow those, then the Wildlife Insights reader's (peek#25), the times of day's (peek#55) and the
# units and short visits' (peek#79), then the cameras' clock's (peek#121), then those for what the
# Wildlife Insights reader drops, for a clock that reset and for pictures filed under the wrong
# deployment (peek#126, peek#153, peek#162), the calendar's (peek#130), the species by units
# matrix's (peek#59), the pool's of several taxa (peek#161), the Darwin Core reader's (peek#28), the Get
# started survey's, which is held to the design it was drawn from (peek#47), and the PCR readers' (peek#27).
#
# Exit status 1 if any mutation goes unnoticed.

mutations <- list(
  # ---- the simulator
  list(
    id = "sim-swap", what = "psi and p swapped in the simulator", file = "R/pk_sim_occupancy.R",
    edits = list(
      c("z <- matrix(stats::rbinom(n_site, 1L, psi), n_site, n_visit)",
        "z <- matrix(stats::rbinom(n_site, 1L, p_mat[, 1]), n_site, n_visit)"),
      c("y <- matrix(stats::rbinom(n_site * n_visit, 1L, p_mat), n_site, n_visit) * z",
        "y <- matrix(stats::rbinom(n_site * n_visit, 1L, psi), n_site, n_visit) * z")
    ),
    tests = "pk_sim_occupancy"
  ),
  list(
    id = "sim-absent", what = "detections drawn at sites without the species", file = "R/pk_sim_occupancy.R",
    edits = list(c("1L, p_mat), n_site, n_visit) * z", "1L, p_mat), n_site, n_visit)")),
    tests = "pk_sim_occupancy"
  ),
  list(
    id = "sim-closure", what = "turnover ignored, so closure always holds", file = "R/pk_sim_occupancy.R",
    edits = list(c("if (turnover > 0) {", "if (FALSE) {")),
    tests = "pk_sim_occupancy|recovery-occupancy"
  ),
  # ---- the interval and the scale
  list(
    id = "interval-80", what = "an 80% interval returned as the level asked for", file = "R/utils.R",
    edits = list(c(
      "z <- stats::qnorm(1 - (1 - level) / 2)\n  est <- stats::plogis(eta)",
      "z <- stats::qnorm(0.9)\n  est <- stats::plogis(eta)"
    )),
    tests = "fit-object|pk_fit_occupancy|recovery-occupancy"
  ),
  list(
    id = "interval-90", what = "a 90% interval returned as the level asked for", file = "R/utils.R",
    edits = list(c(
      "z <- stats::qnorm(1 - (1 - level) / 2)\n  est <- stats::plogis(eta)",
      "z <- stats::qnorm(0.95)\n  est <- stats::plogis(eta)"
    )),
    tests = "fit-object|pk_fit_occupancy"
  ),
  list(
    id = "logit-scale", what = "estimates left on the logit scale", file = "R/utils.R",
    edits = list(c("  est <- stats::plogis(eta)\n", "  est <- eta\n")),
    tests = "fit-object|pk_fit_occupancy"
  ),
  # ---- the fit
  list(
    id = "one-start", what = "the fit kept from unmarked's default start alone", file = "R/pk_fit_occupancy.R",
    edits = list(c(
      "if (length(fits) == 2 && nll[[\"data\"]] < nll[[\"default\"]] - margin) start <- \"data\"",
      "if (FALSE) start <- \"data\""
    )),
    tests = "pk_fit_occupancy|recovery-occupancy"
  ),
  list(
    id = "visit-flatten", what = "visit covariates flattened by column, not by site", file = "R/pk_fit_occupancy.R",
    edits = list(c(
      "long[[k]] <- as.vector(t(visit[[k]]))", "long[[k]] <- as.vector(visit[[k]])"
    )),
    tests = "pk_fit_occupancy"
  ),
  list(
    id = "site-order", what = "site covariates joined in reverse order", file = "R/pk_fit_occupancy.R",
    edits = list(c(
      "d_psi <- design_build(psi, if (is.null(site)) no_columns(n_site) else site)",
      paste0(
        "d_psi <- design_build(psi, if (is.null(site)) no_columns(n_site) else ",
        "site[rev(seq_len(n_site)), , drop = FALSE])"
      )
    )),
    tests = "pk_fit_occupancy"
  ),
  list(
    id = "helper-column", what = "a helper column named `row` put back in the design data",
    file = "R/pk_fit_occupancy.R",
    edits = list(c(
      "no_columns <- function(n) data.frame(row.names = seq_len(n))",
      "no_columns <- function(n) data.frame(row = seq_len(n))"
    ), c(
      "d_psi <- design_build(psi, if (is.null(site)) no_columns(n_site) else site)",
      "d_psi <- design_build(psi, if (is.null(site)) no_columns(n_site) else cbind(no_columns(n_site), site))"
    )),
    tests = "pk_fit_occupancy"
  ),
  list(
    id = "dropped-site-covariates", what = "covariates not subset when a site with no visit is dropped",
    file = "R/pk_fit_occupancy.R",
    edits = list(c(
      "if (!is.null(site)) site <- site[visited, , drop = FALSE]", "if (FALSE) site <- site[visited, , drop = FALSE]"
    )),
    tests = "pk_fit_occupancy"
  ),
  list(
    id = "vcov-uncaught", what = "a singular covariance left to raise an error", file = "R/pk_fit_occupancy.R",
    edits = list(c("v <- tryCatch(unmarked::vcov(m), error = function(e) NULL)", "v <- unmarked::vcov(m)")),
    tests = "pk_diag_convergence|pk_diag_sample"
  ),
  list(
    id = "y-unchecked", what = "a history that is not 0, 1 or NA accepted", file = "R/pk_fit_occupancy.R",
    edits = list(c("if (!all(y %in% c(0, 1, NA))) chk::abort_chk(", "if (FALSE) chk::abort_chk(")),
    tests = "pk_fit_occupancy"
  ),
  # ---- each check made to always pass
  list(
    id = "pass-optimiser", what = "the optimiser check always passes", file = "R/pk_diag_convergence.R",
    edits = list(c("!is.na(code) && code == 0, note)", "TRUE, note)")), tests = "pk_diag_convergence"
  ),
  list(
    id = "pass-hessian", what = "the Hessian check always passes", file = "R/pk_diag_convergence.R",
    edits = list(c("!is.na(eig) && eig > limit_hessian)", "TRUE)")), tests = "pk_diag_convergence"
  ),
  list(
    id = "pass-se", what = "the standard-error check always passes", file = "R/pk_diag_convergence.R",
    edits = list(c("se_bad, 0, se_bad == 0)", "se_bad, 0, TRUE)")), tests = "pk_diag_convergence"
  ),
  list(
    id = "pass-boundary", what = "the boundary check always passes", file = "R/pk_diag_boundary.R",
    edits = list(c("!is.na(value) & value >= distance,", "rep(TRUE, length(value)),")),
    tests = "pk_diag_boundary|recovery-occupancy"
  ),
  list(
    id = "pass-detected", what = "the sites-with-detection check always passes", file = "R/pk_fit_occupancy.R",
    edits = list(c("detected, 1, detected >= 1)", "detected, 1, TRUE)")), tests = "pk_diag_sample"
  ),
  list(
    id = "pass-revisited", what = "the sites-revisited check always passes", file = "R/pk_fit_occupancy.R",
    edits = list(c("revisited, 1, revisited >= 1)", "revisited, 1, TRUE)")), tests = "pk_diag_sample"
  ),
  list(
    id = "pass-missed", what = "the visits-without-detection check always passes", file = "R/pk_fit_occupancy.R",
    edits = list(c("missed, 1, missed >= 1)", "missed, 1, TRUE)")), tests = "pk_diag_sample"
  ),
  list(
    id = "pass-gof", what = "the goodness-of-fit check always passes", file = "R/pk_diag_gof.R",
    edits = list(c("p_value, alpha, p_value >= alpha, note)", "p_value, alpha, TRUE, note)")),
    tests = "pk_diag_gof"
  ),
  # ---- a check made to always flag
  list(
    id = "flag-boundary", what = "the boundary check always flags", file = "R/pk_diag_boundary.R",
    edits = list(c("!is.na(value) & value >= distance,", "rep(FALSE, length(value)),")),
    tests = "pk_diag_boundary|recovery-occupancy"
  ),
  list(
    id = "flag-gof", what = "the goodness-of-fit check always flags", file = "R/pk_diag_gof.R",
    edits = list(c("p_value, alpha, p_value >= alpha, note)", "p_value, alpha, FALSE, note)")),
    tests = "pk_diag_gof"
  ),
  # ---- goodness of fit
  list(
    id = "gof-not-run", what = "a check that was not run leaves no row", file = "R/pk_diag_gof.R",
    edits = list(c(
      "if (nsim == 0) return(rows(function(k) not_run(k, \"not run (nsim = 0)\")))",
      "if (nsim == 0) return(diagnostics_empty())"
    )),
    tests = "pk_diag_gof"
  ),
  list(
    id = "gof-remainder", what = "histories no site showed left out of the chi-square", file = "R/pk_fit_occupancy.R",
    edits = list(c(" + (length(i) - sum(expected))", "")), tests = "pk_diag_gof"
  ),
  list(
    id = "gof-no-refit", what = "simulated surveys compared with the data's fit, not refitted",
    file = "R/pk_diag_gof.R",
    edits = list(c(
      "fitted_sim <- tryCatch(gof_refit(fit, y_sim), error = function(e) NULL)", "fitted_sim <- fit$fitted"
    )),
    tests = "pk_diag_gof|recovery-occupancy"
  ),
  # ---- the harness and the bar
  list(
    id = "harness-drop-flagged", what = "flagged fits dropped from the harness's totals", file = "R/recovery.R",
    edits = list(c("  est <- do.call(rbind, rows)\n", "  est <- do.call(rbind, rows)\n  est <- est[!est$flagged, ]\n")),
    tests = "recovery$"
  ),
  list(
    id = "harness-na-covers", what = "a fit with no interval counted as covering", file = "R/recovery.R",
    edits = list(c(
      "covered <- !is.na(x$lower) & !is.na(x$upper) & x$lower <= x$truth & x$truth <= x$upper",
      "covered <- is.na(x$lower) | is.na(x$upper) | (x$lower <= x$truth & x$truth <= x$upper)"
    )),
    tests = "recovery$"
  ),
  list(
    id = "bar-reversed", what = "the bar's bias comparison reversed", file = "R/recovery.R",
    edits = list(c("ok <- off <= limit & summary$coverage", "ok <- off >= limit & summary$coverage")),
    # the bundle's tests too: its record of which designs meet the bar is held to this function
    tests = "recovery$|recovery-bundle"
  ),
  list(
    id = "bar-loosened", what = "the bar loosened to a bias of 0.2", file = "R/recovery.R",
    edits = list(c(
      "recovery_bar <- c(bias = 0.02, coverage = 0.90)", "recovery_bar <- c(bias = 0.2, coverage = 0.90)"
    )),
    tests = "recovery$"
  ),
  list(
    id = "harness-not-run-zero", what = "a check no fit ran logged as a share of 0", file = "R/recovery.R",
    edits = list(c("share = ifelse(ran > 0, failed / n_fit, NA_real_)", "share = failed / n_fit")),
    tests = "recovery$"
  ),
  list(
    id = "harness-share-over-ran", what = "a check's share taken over the fits it ran on, not every fit",
    file = "R/recovery.R",
    edits = list(c(
      "share = ifelse(ran > 0, failed / n_fit, NA_real_)", "share = ifelse(ran > 0, failed / ran, NA_real_)"
    )),
    tests = "recovery$"
  ),
  list(
    id = "refuse-ignores-errors", what = "the logged run's refusal blind to fits that raised an error",
    file = "R/recovery.R",
    edits = list(c("!(recovery_meets_bar(summary, bar) & no_errors)", "!recovery_meets_bar(summary, bar)")),
    tests = "recovery$"
  ),
  # ---- the bundle held to the code
  list(
    id = "bundle-check-moved", what = "a check's limit changed after the bundle was built",
    file = "R/pk_diag_boundary.R",
    edits = list(c(
      "pk_diag_boundary <- function(fit, distance = 0.01) {", "pk_diag_boundary <- function(fit, distance = 0.2) {"
    )),
    tests = "recovery-bundle"
  ),
  list(
    id = "bundle-gof-moved", what = "the goodness-of-fit statistic changed after the bundle was built",
    file = "R/pk_fit_occupancy.R",
    edits = list(c(" + (length(i) - sum(expected))", "")), tests = "recovery-bundle"
  ),
  list(
    id = "bundle-design-moved", what = "a design changed after the bundle was built", file = "R/recovery-occupancy.R",
    edits = list(c("\"Camera weeks\", 100, 8, 0.5, 0.3)", "\"Camera weeks\", 100, 8, 0.5, 0.35)")),
    tests = "recovery-bundle"
  ),
  # ---- rows added after review round 3 listed the tests with none
  list(
    id = "sim-missing", what = "the share of visits not made ignored", file = "R/pk_sim_occupancy.R",
    edits = list(c("if (missing > 0) {", "if (FALSE) {")), tests = "pk_sim_occupancy"
  ),
  list(
    id = "sim-p-by-site", what = "a vector p read down the sites, not across the visits",
    file = "R/pk_sim_occupancy.R",
    edits = list(c(
      "p_mat <- matrix(rep_len(p, n_visit), n_site, n_visit, byrow = TRUE)",
      "p_mat <- matrix(rep_len(p, n_visit), n_site, n_visit, byrow = FALSE)"
    )),
    tests = "pk_sim_occupancy"
  ),
  list(
    id = "sim-psi-order", what = "a psi for each site applied to the sites in reverse", file = "R/pk_sim_occupancy.R",
    edits = list(c("psi <- rep_len(as.numeric(psi), n_site)", "psi <- rev(rep_len(as.numeric(psi), n_site))")),
    tests = "pk_sim_occupancy"
  ),
  list(
    id = "sim-unchecked", what = "a psi outside 0 to 1 accepted", file = "R/pk_sim_occupancy.R",
    edits = list(c("  chk::chk_range(psi)\n", "")), tests = "pk_sim_occupancy"
  ),
  list(
    id = "interval-not-finite", what = "an interval given for a standard error that is not finite",
    file = "R/utils.R", edits = list(c("  se_eta[!ok] <- NA_real_\n", "")), tests = "fit-object"
  ),
  list(
    id = "predict-covariance", what = "predict() using the first parameter's covariance for every parameter",
    file = "R/fit-object.R",
    edits = list(c(
      "fit$vcov[key, key, drop = FALSE]", "fit$vcov[seq_along(key), seq_along(key), drop = FALSE]"
    )),
    tests = "fit-object"
  ),
  list(
    id = "predict-levels", what = "predict() forgetting the factor levels the fit saw", file = "R/fit-object.R",
    edits = list(c("xlev = design$xlev, ", "")), tests = "fit-object"
  ),
  list(
    id = "visits-counted", what = "visits not made counted as visits", file = "R/pk_fit_occupancy.R",
    edits = list(c("visits = sum(!is.na(d$y))", "visits = length(d$y)")), tests = "pk_fit_occupancy"
  ),
  list(
    id = "site-rows-unchecked", what = "site covariates with the wrong number of rows accepted",
    file = "R/pk_fit_occupancy.R",
    edits = list(c("if (nrow(site) != n_site) {", "if (FALSE) {")), tests = "pk_fit_occupancy"
  ),
  list(
    id = "aic-parameters", what = "the AIC counting one parameter whatever the model", file = "R/pk_fit_occupancy.R",
    edits = list(c("aic = 2 * m@negLogLike + 2 * length(key)", "aic = 2 * m@negLogLike + 2")),
    tests = "pk_fit_occupancy"
  ),
  list(
    id = "not-a-fit", what = "something that is not a fit accepted by a check", file = "R/pk_diag_convergence.R",
    edits = list(c("if (!inherits(fit, \"pk_fit\")) {", "if (FALSE) {")),
    tests = "pk_diag_convergence|pk_diag_boundary|pk_diag_sample|pk_diag_gof"
  ),
  list(
    id = "gof-alpha", what = "the goodness-of-fit check held to 0.05 whatever level is asked for",
    file = "R/pk_diag_gof.R",
    edits = list(c(
      "diagnostics_row(k, p_value, alpha, p_value >= alpha, note)",
      "diagnostics_row(k, p_value, 0.05, p_value >= 0.05, note)"
    )),
    tests = "pk_diag_gof"
  ),
  list(
    id = "gof-missing", what = "simulated surveys given visits the data did not have", file = "R/pk_fit_occupancy.R",
    edits = list(c("  sim[is.na(y)] <- NA_integer_\n", "")), tests = "pk_diag_gof"
  ),
  list(
    id = "harness-sign", what = "the harness's bias with its sign reversed", file = "R/recovery.R",
    edits = list(c("err <- x$estimate - x$truth", "err <- x$truth - x$estimate")), tests = "recovery$"
  ),
  list(
    id = "harness-errors", what = "fits that raised an error not counted", file = "R/recovery.R",
    edits = list(c("errors <- errors + 1L", "errors <- errors + 0L")), tests = "recovery$"
  ),
  list(
    id = "design-kind", what = "a standard design re-marked hard", file = "R/recovery-occupancy.R",
    edits = list(c("camera_weeks = plain(\"standard\",", "camera_weeks = plain(\"hard\",")),
    tests = "recovery-occupancy"
  ),
  list(
    id = "bundle-rule-moved", what = "the rule changed after the bundle was built", file = "R/recovery-occupancy.R",
    edits = list(c("recovery_rule_occupancy <- c(sites = 60,", "recovery_rule_occupancy <- c(sites = 50,")),
    tests = "recovery-bundle"
  ),
  list(
    id = "bundle-scenario-moved", what = "a goodness-of-fit scenario changed after the bundle was built",
    file = "R/recovery-occupancy.R",
    edits = list(c("psi = 0.5, p = c(0.6, 0.1),", "psi = 0.5, p = c(0.7, 0.1),")), tests = "recovery-bundle"
  ),
  # ---- rows added after review round 4
  list(
    id = "predict-newdata", what = "predict() taking new data that is not a data frame", file = "R/fit-object.R",
    edits = list(c("if (!is.data.frame(newdata)) chk::abort_chk(", "if (FALSE) chk::abort_chk(")),
    tests = "fit-object"
  ),
  list(
    id = "flag-convergence", what = "the optimiser check always flags", file = "R/pk_diag_convergence.R",
    edits = list(c("!is.na(code) && code == 0, note)", "FALSE, note)")), tests = "pk_diag_convergence"
  ),
  list(
    id = "flag-sample", what = "the sites-with-detection check always flags", file = "R/pk_fit_occupancy.R",
    edits = list(c("detected, 1, detected >= 1)", "detected, 1, FALSE)")), tests = "pk_diag_sample"
  ),
  list(
    id = "gof-statistic", what = "the chi-square replaced by an absolute difference", file = "R/pk_fit_occupancy.R",
    edits = list(c("sum((observed - expected)^2 / expected)", "sum(abs(observed - expected) / expected)")),
    tests = "pk_diag_gof"
  ),
  list(
    id = "always-data-start", what = "the fit from the data's start kept whatever its likelihood",
    file = "R/pk_fit_occupancy.R",
    edits = list(c(
      "if (length(fits) == 2 && nll[[\"data\"]] < nll[[\"default\"]] - margin) start <- \"data\"",
      "if (length(fits) == 2) start <- \"data\""
    )),
    tests = "pk_fit_occupancy"
  ),
  list(
    id = "sim-truth", what = "the simulated survey's truth missing a part", file = "R/pk_sim_occupancy.R",
    edits = list(c("list(psi = psi, p = p_mat, z = z, turnover = turnover)", "list(psi = psi, p = p_mat, z = z)")),
    tests = "pk_sim_occupancy"
  ),
  list(
    id = "harness-mcse", what = "the harness's Monte Carlo error divided by n, not its root", file = "R/recovery.R",
    edits = list(c("stats::sd(by_survey) / sqrt(length(by_survey))", "stats::sd(by_survey) / length(by_survey)")),
    tests = "recovery$"
  ),
  list(
    id = "harness-one-sided", what = "coverage counted from the interval's lower end alone", file = "R/recovery.R",
    edits = list(c("& x$lower <= x$truth & x$truth <= x$upper", "& x$lower <= x$truth")), tests = "recovery$"
  ),
  list(
    id = "designs-unknown", what = "an unknown model's designs asked for with no refusal", file = "R/recovery.R",
    edits = list(c(
      "if (is.null(f)) chk::abort_chk(\"No recovery designs are defined",
      "if (FALSE) chk::abort_chk(\"No recovery designs are defined"
    )),
    tests = "recovery$"
  ),
  list(
    id = "keys-yaml", what = "an article's YAML header read for citation keys", file = "R/utils.R",
    edits = list(c("lines[!fence & !yaml])", "lines[!fence])")), tests = "utils"
  ),
  list(
    id = "keys-first", what = "only an article's first citation key read, so the rest have no row to answer to",
    file = "R/utils.R",
    edits = list(c(
      "sort(unique(sub(\"^@\", \"\", keys)), method = \"radix\")",
      "sort(unique(sub(\"^@\", \"\", keys)), method = \"radix\")[1]"
    )),
    tests = "references"
  ),
  # a key in a string in a chunk, as a caption's is (peek#76), planted once for each file whose tests must
  # notice it
  list(
    id = "keys-captions-utils", what = "a key in a chunk's caption not read, the reader's own test",
    file = "R/utils.R",
    edits = list(c("  text <- c(prose, strings)\n", "  text <- prose\n")),
    tests = "utils"
  ),
  list(
    id = "keys-escapes", what = "a quote a backslash escapes read as the end of a string",
    file = "R/utils.R",
    edits = list(c(
      "  quoted <- \"\\\"(?:[^\\\"\\\\\\\\]|\\\\\\\\.)*\\\"?|'(?:[^'\\\\\\\\]|\\\\\\\\.)*'?\"\n",
      "  quoted <- \"\\\"[^\\\"]*\\\"?|'[^']*'?\"\n"
    )),
    tests = "utils"
  ),
  list(
    id = "keys-captions-references", what = "a key in a chunk's caption not read, so the references test reads none",
    file = "R/utils.R",
    edits = list(c("  text <- c(prose, strings)\n", "  text <- prose\n")),
    tests = "references"
  ),
  list(
    id = "refs-entry", what = "a reference entry reworded with its row left as it was",
    file = "R/pk_sim_occupancy.R",
    edits = list(c("Rota, C. T., Fletcher, R. J., Jr., Dorazio", "Rota, C. T., Fletcher, R. J., Dorazio")),
    tests = "references"
  ),
  list(
    id = "bundle-hard-moved", what = "a change only a hard design meets, after the bundle was built",
    file = "R/pk_sim_occupancy.R",
    edits = list(c("if (turnover > 0) {", "if (FALSE) {")), tests = "recovery-bundle"
  ),
  list(
    id = "bundle-scenario-size", what = "a goodness-of-fit scenario's size changed after the bundle was built",
    file = "R/recovery-occupancy.R",
    edits = list(c("sites = 200, visits = 5, psi = 0.9,", "sites = 150, visits = 5, psi = 0.9,")),
    tests = "recovery-bundle"
  ),
  # ---- rows for the design built once from the data kept (after review round 5)
  list(
    id = "basis-all-visits", what = "the design for p built from every site and visit, made or not",
    file = "R/pk_fit_occupancy.R",
    edits = list(c("rows_p <- made", "rows_p <- rep(TRUE, length(made))")), tests = "pk_fit_occupancy"
  ),
  list(
    id = "levels-kept", what = "a factor level kept though it occurs only where there is no data",
    file = "R/pk_fit_occupancy.R",
    edits = list(c("function(v) if (is.factor(v)) droplevels(v) else v)", "function(v) v)")),
    tests = "pk_fit_occupancy"
  ),
  list(
    id = "frame-intercept", what = "the intercept left out of what unmarked is given", file = "R/pk_fit_occupancy.R",
    edits = list(c("%in% colnames(x)) \"1\" else \"0\"", "%in% colnames(x)) \"0\" else \"0\"")),
    tests = "pk_fit_occupancy"
  ),
  list(
    id = "frame-order", what = "the design's columns handed to unmarked in reverse", file = "R/pk_fit_occupancy.R",
    edits = list(c(
      "x <- x[, colnames(x) != \"(Intercept)\", drop = FALSE]",
      "x <- x[, rev(which(colnames(x) != \"(Intercept)\")), drop = FALSE]"
    )),
    tests = "pk_fit_occupancy"
  ),
  list(
    id = "not-finite", what = "a design with a value that is not finite passed on", file = "R/pk_fit_occupancy.R",
    edits = list(c("if (!all(is.finite(part[[2]]$x))) {", "if (FALSE) {")), tests = "pk_fit_occupancy"
  ),
  list(
    id = "no-term", what = "a formula with nothing to estimate passed on", file = "R/pk_fit_occupancy.R",
    edits = list(c("if (!ncol(part[[2]]$x)) chk::abort_chk(", "if (FALSE) chk::abort_chk(")),
    tests = "pk_fit_occupancy"
  ),
  list(
    id = "digest-options", what = "the code digest left to the session's number format", file = "R/recovery.R",
    edits = list(c(
      "old <- options(scipen = 0, digits = 7, OutDec = \".\", width = 80, keep.source = FALSE)",
      "old <- options(keep.source = FALSE)"
    )),
    tests = "recovery-bundle"
  ),
  list(
    id = "digest-script", what = "the code digest ignoring which copy of the logged-run script ran",
    file = "R/recovery.R",
    edits = list(c("if (!is.null(script)) files[listed == \"data-raw/recovery_run.R\"] <- script", "")),
    tests = "recovery-bundle"
  ),
  # ---- rows added after review round 6
  # The two refusals are one helper's, which both fits that take a formula call (peek#44). A
  # row is noticed when any test it names goes red, so the helper is broken once for each test
  # that must notice it: its own, occupancy's and multi-scale's. Two more rows drop each fit's
  # call.
  list(
    id = "offset-accepted", what = "a formula with an offset fitted without it, in occupancy's test",
    file = "R/utils.R",
    edits = list(c("if (!is.null(attr(stats::terms(formula), \"offset\"))) {", "if (FALSE) {")),
    tests = "pk_fit_occupancy"
  ),
  list(
    id = "bar-accepted", what = "a random-effect term read as a logical or, in occupancy's test",
    file = "R/utils.R",
    edits = list(c("if (any(c(\"|\", \"||\") %in% all.names(formula))) {", "if (FALSE) {")),
    tests = "pk_fit_occupancy"
  ),
  list(
    id = "terms-offset-accepted", what = "a formula with an offset let through the check of its terms",
    file = "R/utils.R",
    edits = list(c("if (!is.null(attr(stats::terms(formula), \"offset\"))) {", "if (FALSE) {")),
    tests = "utils"
  ),
  list(
    id = "terms-bar-accepted", what = "a formula with a `|` let through the check of its terms",
    file = "R/utils.R",
    edits = list(c("if (any(c(\"|\", \"||\") %in% all.names(formula))) {", "if (FALSE) {")),
    tests = "utils"
  ),
  list(
    id = "terms-unchecked", what = "occupancy's formulas not checked for an offset or a `|`",
    file = "R/pk_fit_occupancy.R",
    edits = list(c("  check_terms(psi, \"psi\")\n  check_terms(p, \"p\")\n", "")),
    tests = "pk_fit_occupancy"
  ),
  list(
    id = "site-na-unchecked", what = "a missing site covariate at a visited site passed on",
    file = "R/pk_fit_occupancy.R",
    edits = list(c("if (length(site_used) && anyNA(site[site_used])) {", "if (FALSE) {")),
    tests = "pk_fit_occupancy"
  ),
  list(
    id = "site-na-early", what = "a missing site covariate refused though its site has no visit",
    file = "R/pk_fit_occupancy.R",
    edits = list(c(
      "  visited <- rowSums(!is.na(y)) > 0\n",
      paste0(
        "  if (length(site_used) && anyNA(site[site_used])) chk::abort_chk(\"`site` has a missing value\")\n",
        "  visited <- rowSums(!is.na(y)) > 0\n"
      )
    )),
    tests = "pk_fit_occupancy"
  ),
  # ---- the hard cases made easy, so their tests must notice the design moved
  list(
    id = "rule-loosened", what = "the rule for a standard design loosened to 10 sites",
    file = "R/recovery-occupancy.R",
    edits = list(c("recovery_rule_occupancy <- c(sites = 60,", "recovery_rule_occupancy <- c(sites = 10,")),
    tests = "recovery-occupancy"
  ),
  list(
    id = "design-low-p", what = "the low-detection design given p 0.5", file = "R/recovery-occupancy.R",
    edits = list(c(
      "\"Low detection, few visits\", 100, 3, 0.5, 0.1)", "\"Low detection, few visits\", 100, 3, 0.5, 0.5)"
    )),
    tests = "recovery-occupancy"
  ),
  list(
    id = "design-small", what = "the small design given 200 sites", file = "R/recovery-occupancy.R",
    edits = list(c("\"A small survey\", 20, 5, 0.5, 0.3)", "\"A small survey\", 200, 5, 0.5, 0.3)")),
    tests = "recovery-occupancy"
  ),
  list(
    id = "design-rare", what = "the rare-species design given psi 0.5", file = "R/recovery-occupancy.R",
    edits = list(c("\"A rare species\", 175, 3, 0.1, 0.3)", "\"A rare species\", 175, 3, 0.5, 0.3)")),
    tests = "recovery-occupancy"
  ),
  list(
    id = "design-falling", what = "detection that does not fall by pass", file = "R/recovery-occupancy.R",
    edits = list(c("psi = 0.7, p = c(0.6, 0.4, 0.2))", "psi = 0.7, p = c(0.4, 0.4, 0.4))")),
    tests = "recovery-occupancy"
  ),
  # ---- what a fit reports at a boundary, and the fitted-value rows (peek#19)
  list(
    id = "boundary-interval-kept", what = "a parameter flagged at a boundary keeping its interval",
    file = "R/fit-object.R",
    edits = list(c(
      paste0(
        "  fit$estimates[fit$estimates$parameter %in% flagged | (derived & length(flagged) > 0),",
        " interval_cols] <- NA_real_\n"
      ),
      ""
    )),
    tests = "pk_fit_occupancy|fit-object|recovery-occupancy"
  ),
  list(
    id = "predict-interval-kept", what = "predict() giving an interval for a parameter flagged at a boundary",
    file = "R/fit-object.R",
    edits = list(c("flagged <- parameter %in% boundary_flagged(object)", "flagged <- FALSE")),
    tests = "pk_fit_occupancy|fit-object"
  ),
  list(
    id = "fitted-blanks-all", what = "a parameter flagged by its fitted values alone losing every interval",
    file = "R/fit-object.R",
    edits = list(c(
      "failed <- d$check == \"boundary\" & !is.na(d$pass) & !d$pass",
      "failed <- d$check %in% c(\"boundary\", \"boundary_fitted\") & !is.na(d$pass) & !d$pass"
    )),
    tests = "pk_fit_occupancy"
  ),
  list(
    id = "predict-stuck-kept", what = "predict() giving an interval for a prediction stuck at 0 or 1",
    file = "R/fit-object.R",
    edits = list(c("out <- no_interval(out, flagged | stuck)", "out <- no_interval(out, rep(flagged, nrow(out)))")),
    tests = "pk_fit_occupancy|fit-object"
  ),
  list(
    id = "predict-stuck-level", what = "predict() judging a stuck prediction at 95% whatever level is asked for",
    file = "R/fit-object.R",
    edits = list(c("ratio < stats::qnorm(1 - (1 - level) / 2)", "ratio < stats::qnorm(0.975)")),
    tests = "fit-object"
  ),
  list(
    id = "fitted-row-dropped", what = "the boundary check reading the headline row alone",
    file = "R/pk_diag_boundary.R",
    edits = list(c("  rbind(rows, fitted)", "  rows")),
    tests = "pk_diag_boundary|pk_fit_occupancy|recovery-occupancy"
  ),
  list(
    id = "pass-fitted", what = "the fitted-value row always passes", file = "R/pk_diag_boundary.R",
    edits = list(c("is.na(value) || value >= limit, parameter = parameter)", "TRUE, parameter = parameter)")),
    tests = "pk_diag_boundary|pk_fit_occupancy|recovery-occupancy"
  ),
  list(
    id = "fitted-any-near", what = "a fitted value near 0 or 1 flagged whatever its interval",
    file = "R/pk_diag_boundary.R",
    edits = list(c("is.na(value) || value >= limit, parameter = parameter)", "is.na(value), parameter = parameter)")),
    tests = "pk_diag_boundary|pk_fit_occupancy"
  ),
  list(
    id = "fitted-level", what = "the fitted-value row held to 95% whatever the fit's level",
    file = "R/pk_diag_boundary.R",
    edits = list(c("limit <- stats::qnorm(1 - (1 - fit$level) / 2)", "limit <- stats::qnorm(0.975)")),
    tests = "pk_diag_boundary"
  ),
  list(
    id = "fitted-distance", what = "the fitted-value row reading within 0.01 whatever distance is asked for",
    file = "R/pk_diag_boundary.R",
    edits = list(c("se_linear(x, part$vcov), distance)", "se_linear(x, part$vcov), 0.01)")),
    tests = "pk_diag_boundary"
  ),
  list(
    id = "fitted-no-se", what = "a fitted value with no standard error passing", file = "R/utils.R",
    edits = list(c("z[is.na(z) | lost] <- 0", "z[is.na(z) | lost] <- Inf")),
    tests = "pk_diag_boundary"
  ),
  list(
    id = "fitted-largest", what = "the fitted-value row reading the largest ratio, not the smallest",
    file = "R/pk_diag_boundary.R",
    edits = list(c("NA_real_ else min(z, na.rm = TRUE)", "NA_real_ else max(z, na.rm = TRUE)")),
    tests = "pk_diag_boundary|pk_fit_occupancy"
  ),
  list(
    id = "design-split", what = "the split design given occupancy that changes smoothly",
    file = "R/recovery-occupancy.R",
    edits = list(c(
      "psi = as.numeric(elev > splits$elev_above), p = splits$p)",
      "psi = stats::plogis(elev - splits$elev_above), p = splits$p)"
    )),
    tests = "recovery-occupancy"
  ),
  # ---- the state of a site with no detection (peek#20)
  list(
    id = "state-all-visits", what = "a site's state counting visits that were not made",
    file = "R/pk_fit_occupancy.R",
    edits = list(c("rowSums(log_miss * made)", "rowSums(log_miss)")),
    tests = "pk_fit_occupancy"
  ),
  list(
    id = "state-detected-estimated", what = "a site with a detection given the formula's value, not 1",
    file = "R/pk_fit_occupancy.R",
    edits = list(c("  out[detected, ] <- data.frame(estimate = 1, se = 0, lower = 1, upper = 1)\n", "")),
    tests = "pk_fit_occupancy|recovery-occupancy"
  ),
  list(
    id = "state-gradient-sign", what = "detection's part of the state's gradient with the wrong sign",
    file = "R/pk_fit_occupancy.R",
    edits = list(c("grad_p <- -rowsum(", "grad_p <- rowsum(")),
    tests = "pk_fit_occupancy"
  ),
  list(
    id = "state-gradient-psi-only", what = "the state's interval from occupancy's coefficients alone",
    file = "R/pk_fit_occupancy.R",
    edits = list(c("cbind(d$psi$x, grad_p), core$vcov)", "cbind(d$psi$x, 0 * grad_p), core$vcov)")),
    tests = "pk_fit_occupancy"
  ),
  list(
    id = "state-site-shifted", what = "the state table numbering the fitted sites, not the rows of y",
    file = "R/pk_fit_occupancy.R",
    edits = list(c("data.frame(site = d$rows, detected", "data.frame(site = seq_len(n_site), detected")),
    tests = "pk_fit_occupancy|recovery-occupancy"
  ),
  list(
    id = "fitted-p-rows", what = "the rows of fitted p out of the order of the kept sites, where a site was left out",
    file = "R/pk_fit_occupancy.R",
    edits = list(c(
      "  p_fitted[is.na(y)] <- NA_real_\n",
      paste0(
        "  p_fitted[is.na(y)] <- NA_real_\n",
        "  if (!identical(unname(d$rows), seq_len(nrow(y)))) ",
        "p_fitted <- p_fitted[rev(seq_len(nrow(y))), , drop = FALSE]\n"
      )
    )),
    tests = "pk_fit_occupancy"
  ),
  list(
    id = "state-boundary-kept", what = "a site's state keeping its interval where the boundary check flags psi or p",
    file = "R/fit-object.R",
    edits = list(c(
      "  } else {\n    any(parameters %in% hit)\n  }", "  } else {\n    FALSE\n  }"
    )),
    tests = "pk_fit_occupancy|recovery-occupancy"
  ),
  list(
    id = "state-stuck-kept", what = "a state that is itself stuck keeping its interval", file = "R/fit-object.R",
    edits = list(c("stuck <- is_stuck(link$eta, link$se)", "stuck <- rep(FALSE, nrow(table))")),
    tests = "pk_fit_occupancy"
  ),
  list(
    id = "state-inputs-ignored", what = "a state keeping its interval where the occupancy behind it is stuck",
    file = "R/fit-object.R",
    edits = list(c("  stuck[inputs$row[is_stuck(inputs$eta, inputs$se)]] <- TRUE\n", "")),
    tests = "pk_fit_occupancy"
  ),
  list(
    id = "state-flag-psi-only", what = "a site's state keeping its interval where the boundary check flags p",
    file = "R/pk_fit_occupancy.R",
    edits = list(c("parameters = c(\"psi\", \"p\"), inputs = inputs", "parameters = \"psi\", inputs = inputs")),
    tests = "pk_fit_occupancy"
  ),
  list(
    id = "state-flag-p-only", what = "a site's state keeping its interval where the boundary check flags psi",
    file = "R/pk_fit_occupancy.R",
    edits = list(c("parameters = c(\"psi\", \"p\"), inputs = inputs", "parameters = \"p\", inputs = inputs")),
    tests = "pk_fit_occupancy"
  ),
  list(
    id = "state-inputs-no-psi", what = "a state keeping its interval where the fitted occupancy behind it is stuck",
    file = "R/pk_fit_occupancy.R",
    edits = list(c(
      "data.frame(row = seq_len(n_site), eta = drop(d$psi$x %*% b_psi),",
      "data.frame(row = seq_len(n_site), eta = 0 * drop(d$psi$x %*% b_psi),"
    )),
    tests = "pk_fit_occupancy"
  ),
  list(
    id = "state-inputs-no-p", what = "a state keeping its interval where a fitted detection behind it is stuck",
    file = "R/pk_fit_occupancy.R",
    edits = list(c("[visits], eta = eta_p[visits],", "[visits], eta = 0 * eta_p[visits],")),
    tests = "pk_fit_occupancy"
  ),
  list(
    id = "state-level-95", what = "the states held to the rule at 95% whatever the fit's level",
    file = "R/fit-object.R",
    edits = list(c(
      "  limit <- stats::qnorm(1 - (1 - fit$level) / 2)\n  is_stuck", "  limit <- stats::qnorm(0.975)\n  is_stuck"
    )),
    tests = "pk_fit_occupancy"
  ),
  list(
    id = "state-known-blanked", what = "a site with a detection losing its interval at a boundary",
    file = "R/fit-object.R",
    edits = list(c("no_interval(table, !known & (flagged | stuck))", "no_interval(table, flagged | stuck)")),
    tests = "pk_fit_occupancy"
  ),
  list(
    id = "state-attributes-left", what = "the state table leaving the fit with what the boundary rule read",
    file = "R/fit-object.R",
    edits = list(c("  for (a in c(\"link\", \"known\", \"parameters\", \"inputs\")) attr(table, a) <- NULL\n", "")),
    tests = "pk_fit_occupancy"
  ),
  list(
    id = "state-unchecked", what = "the states never held to the boundary rule", file = "R/fit-object.R",
    edits = list(c("  fit$states <- lapply(fit$states, state_checked, fit = fit)\n", "")),
    tests = "pk_fit_occupancy"
  ),
  list(
    id = "state-unnamed", what = "the state table put on the fit with no name", file = "R/pk_fit_occupancy.R",
    edits = list(c("list(site = structure(table,", "list(structure(table,")),
    tests = "fit-object|pk_fit_occupancy"
  ),
  list(
    id = "states-detected-counted", what = "the harness counting units with a detection among the states",
    file = "R/recovery.R",
    edits = list(c("  x <- x[!x$detected, , drop = FALSE]\n", "")),
    tests = "recovery$|recovery-occupancy"
  ),
  list(
    id = "states-calibration-truth", what = "calibration read against the true probability, not the true state",
    file = "R/recovery.R",
    edits = list(c("off <- u$estimate - u$occupied", "off <- u$estimate - u$truth")),
    tests = "recovery$"
  ),
  list(
    id = "states-na-covers", what = "a state with no interval counted as covering", file = "R/recovery.R",
    edits = list(c(
      "covered <- !is.na(u$lower) & !is.na(u$upper) & u$lower <= u$truth & u$truth <= u$upper",
      "covered <- is.na(u$lower) | is.na(u$upper) | (u$lower <= u$truth & u$truth <= u$upper)"
    )),
    tests = "recovery$|recovery-occupancy"
  ),
  list(
    id = "states-rule-no-calibration", what = "the rule for a state not holding its calibration",
    file = "R/recovery.R",
    edits = list(c(" &\n    abs(states$calibration) <= bar[[\"bias\"]]", "")),
    tests = "recovery$|recovery-bundle"
  ),
  list(
    id = "states-rule-no-coverage", what = "the rule for a state not holding its coverage", file = "R/recovery.R",
    edits = list(c("& states$coverage >= bar[[\"coverage\"]] &", "&")),
    tests = "recovery$|recovery-bundle"
  ),
  list(
    id = "states-not-returned", what = "a run never returning a design's states", file = "R/recovery.R",
    edits = list(c("  if (is.function(d$states)) out$states <- states_summary(do.call(rbind, units))\n", "")),
    tests = "recovery$|recovery-occupancy|recovery-bundle"
  ),
  list(
    id = "states-always-returned", what = "a run giving a design with no states an empty table of them",
    file = "R/recovery.R",
    edits = list(
      c("  if (is.function(d$states)) out$states <- states_summary(do.call(rbind, units))\n",
        "  out$states <- states_summary(do.call(rbind, units))\n"),
      c("  if (is.null(x)) return(NULL)\n", "  if (is.null(x)) return(data.frame())\n")
    ),
    tests = "recovery$"
  ),
  list(
    id = "design-state-first-visit", what = "closure's state read at the first visit, not as ever used",
    file = "R/recovery-occupancy.R",
    edits = list(c("(if (k == \"closure\") ever_used else at_every_visit)", "(at_every_visit)")),
    tests = "recovery-occupancy"
  ),
  list(
    id = "design-state-lazy", what = "every design's state read by the loop's last choice",
    file = "R/recovery-occupancy.R",
    edits = list(c("  force(occupied)\n", "")),
    tests = "recovery-occupancy"
  ),
  list(
    id = "design-truth-all-visits", what = "a design's true probability counting visits that were not made",
    file = "R/recovery-occupancy.R",
    edits = list(c("    missed[is.na(y)] <- 1\n", "    missed[is.na(y)] <- 0.5\n")),
    tests = "recovery-occupancy"
  ),
  list(
    id = "design-truth-by-position", what = "a design's truth matched to fitted sites by position",
    file = "R/recovery-occupancy.R",
    edits = list(c("truth = prob[s$site]", "truth = prob[seq_along(s$site)]")),
    tests = "recovery-occupancy"
  ),
  list(
    id = "design-detected-truth", what = "a design's truth for a detected site left at the formula's value",
    file = "R/recovery-occupancy.R",
    edits = list(c("    prob[rowSums(y, na.rm = TRUE) > 0] <- 1\n", "")),
    tests = "recovery-occupancy"
  ),
  # ---- multi-scale occupancy (peek#11): the simulator
  list(
    id = "ms-sim-absent-site", what = "DNA drawn in samples at sites without the species",
    file = "R/pk_sim_multiscale.R",
    edits = list(
      c(
        "1L, theta_mat), n_site, most) * z",
        "1L, theta_mat), n_site, most)"
      )
    ),
    tests = "pk_sim_multiscale"
  ),
  list(
    id = "ms-sim-absent-sample", what = "positives drawn in samples without the DNA",
    file = "R/pk_sim_multiscale.R",
    edits = list(
      c(
        "1L, p_arr), shape) * rep(a, n_replicate)",
        "1L, p_arr), shape)"
      )
    ),
    tests = "pk_sim_multiscale"
  ),
  list(
    id = "ms-sim-swap-psi-theta", what = "psi and theta swapped in the simulator",
    file = "R/pk_sim_multiscale.R",
    edits = list(
      c(
        "z <- stats::rbinom(n_site, 1L, psi)",
        "z <- stats::rbinom(n_site, 1L, theta_mat[, 1])"
      ),
      c(
        "stats::rbinom(n_site * most, 1L, theta_mat)",
        "stats::rbinom(n_site * most, 1L, rep(psi, most))"
      )
    ),
    tests = "pk_sim_multiscale"
  ),
  list(
    id = "ms-sim-swap-theta-p", what = "theta and p swapped in the simulator",
    file = "R/pk_sim_multiscale.R",
    edits = list(
      c(
        "stats::rbinom(n_site * most, 1L, theta_mat)",
        "stats::rbinom(n_site * most, 1L, p_arr[, , 1])"
      ),
      c(
        "stats::rbinom(prod(shape), 1L, p_arr)",
        "stats::rbinom(prod(shape), 1L, rep(theta_mat, n_replicate))"
      )
    ),
    tests = "pk_sim_multiscale"
  ),
  list(
    id = "ms-sim-not-taken", what = "every site given the most samples any site has",
    file = "R/pk_sim_multiscale.R",
    edits = list(
      c(
        "not_taken <- col(a) > n_sample",
        "not_taken <- col(a) > most"
      )
    ),
    tests = "pk_sim_multiscale"
  ),
  list(
    id = "ms-sim-missing", what = "no replicate left out, whatever `missing` is",
    file = "R/pk_sim_multiscale.R",
    edits = list(
      c(
        "if (missing > 0) {",
        "if (FALSE) {"
      )
    ),
    tests = "pk_sim_multiscale"
  ),
  list(
    id = "ms-sim-p-replicate", what = "a p for each replicate laid along the sites",
    file = "R/pk_sim_multiscale.R",
    edits = list(
      c(
        "p_arr <- array(rep(rep_len(p, n_replicate), each = n_site * most), shape)",
        "p_arr <- array(rep_len(p, prod(shape)), shape)"
      )
    ),
    tests = "pk_sim_multiscale"
  ),
  list(
    id = "ms-sim-theta-site", what = "a theta for each site laid along the samples",
    file = "R/pk_sim_multiscale.R",
    edits = list(
      c(
        "theta_mat <- matrix(rep_len(theta, n_site), n_site, most)",
        "theta_mat <- matrix(rep_len(theta, most), n_site, most, byrow = TRUE)"
      )
    ),
    tests = "pk_sim_multiscale"
  ),
  # ---- multi-scale occupancy: the likelihood, term by term
  list(
    id = "ms-lik-not-run", what = "a replicate not run counted as one that showed nothing",
    file = "R/pk_fit_multiscale.R",
    edits = list(
      c(
        "  cell[!layout$run] <- 0\n",
        ""
      )
    ),
    tests = "pk_fit_multiscale"
  ),
  list(
    id = "ms-lik-no-absent",
    what = "a site with no positive given no chance of being empty (the 1 - psi term left out)",
    file = "R/pk_fit_multiscale.R",
    edits = list(
      c(
        "layout$detected, held, log_add(held, stats::plogis(eta_psi, lower.tail = FALSE, log.p = TRUE))",
        "layout$detected, held, held"
      )
    ),
    tests = "pk_fit_multiscale"
  ),
  list(
    id = "ms-lik-no-dna-free",
    what = "an empty sample given no chance of lacking the DNA (the 1 - theta term left out)",
    file = "R/pk_fit_multiscale.R",
    edits = list(
      c(
        "log_sample <- ifelse(layout$positive, with_dna, log_add(with_dna, without))",
        "log_sample <- with_dna"
      )
    ),
    tests = "pk_fit_multiscale"
  ),
  list(
    id = "ms-lik-positive-sample", what = "a sample with a positive allowed to lack the DNA",
    file = "R/pk_fit_multiscale.R",
    edits = list(
      c(
        "log_sample <- ifelse(layout$positive, with_dna, log_add(with_dna, without))",
        "log_sample <- log_add(with_dna, without)"
      )
    ),
    tests = "pk_fit_multiscale"
  ),
  list(
    id = "ms-lik-positive-site", what = "a site with a positive allowed to lack the species",
    file = "R/pk_fit_multiscale.R",
    edits = list(
      c(
        "    layout$detected, held, log_add(held,",
        "    FALSE & layout$detected, held, log_add(held,"
      )
    ),
    tests = "pk_fit_multiscale"
  ),
  list(
    id = "ms-lik-hit", what = "a positive replicate read as a miss, and a miss as a positive",
    file = "R/pk_fit_multiscale.R",
    edits = list(
      c(
        "layout$hit, stats::plogis(eta_p, log.p = TRUE), stats::plogis(eta_p, lower.tail = FALSE, log.p = TRUE)",
        "!layout$hit, stats::plogis(eta_p, log.p = TRUE), stats::plogis(eta_p, lower.tail = FALSE, log.p = TRUE)"
      )
    ),
    tests = "pk_fit_multiscale"
  ),
  list(
    id = "ms-lik-theta-order", what = "theta's fitted values laid out by sample within a site",
    file = "R/pk_fit_multiscale.R",
    edits = list(
      c(
        "with_dna <- matrix(stats::plogis(eta_theta, log.p = TRUE), dims[1], dims[2]) + rowSums(cell, dims = 2)",
        paste0(
          "with_dna <- matrix(stats::plogis(eta_theta, log.p = TRUE), ",
          "dims[1], dims[2], byrow = TRUE) + rowSums(cell, dims = 2)"
        )
      )
    ),
    tests = "pk_fit_multiscale"
  ),
  list(
    id = "ms-gradient-psi", what = "the gradient in psi taking every site as holding the species",
    file = "R/pk_fit_multiscale.R",
    edits = list(
      c(
        "g_psi <- t$site - stats::plogis(t$eta$psi)",
        "g_psi <- 1 - stats::plogis(t$eta$psi)"
      )
    ),
    tests = "pk_fit_multiscale"
  ),
  list(
    id = "ms-gradient-theta", what = "the gradient in theta not weighted by the site's state",
    file = "R/pk_fit_multiscale.R",
    edits = list(
      c(
        "g_theta <- t$site * (t$sample -",
        "g_theta <- (t$sample -"
      )
    ),
    tests = "pk_fit_multiscale"
  ),
  list(
    id = "ms-gradient-p", what = "the gradient in p not weighted by the site's state",
    file = "R/pk_fit_multiscale.R",
    edits = list(
      c(
        "rep(as.vector(t$site * t$sample), dims[3])",
        "rep(as.vector(t$sample), dims[3])"
      )
    ),
    tests = "pk_fit_multiscale"
  ),
  # ---- multi-scale occupancy: the two starts
  # The rule that chooses between the two searches is a function, shown red on its own, and
  # one more row drops the fit's use of it. Both are also noticed on a survey whose search
  # from the data ends higher (theta near 1): with each design searched on its form (peek#40)
  # the uncentred quadratic that showed it before no longer does.
  list(
    id = "ms-one-start", what = "the fit kept from the start of zeros alone",
    file = "R/pk_fit_multiscale.R",
    edits = list(
      c(
        "if (length(nll) == 2 && nll[[\"data\"]] < nll[[\"default\"]] - margin) \"data\" else names(nll)[1]",
        "names(nll)[1]"
      )
    ),
    tests = "pk_fit_multiscale"
  ),
  list(
    id = "ms-start-always-data", what = "the fit from the data's start kept whether or not it is better",
    file = "R/pk_fit_multiscale.R",
    edits = list(
      c(
        "if (length(nll) == 2 && nll[[\"data\"]] < nll[[\"default\"]] - margin) \"data\" else names(nll)[1]",
        "if (length(nll) == 2) \"data\" else names(nll)[1]"
      )
    ),
    tests = "pk_fit_multiscale"
  ),
  list(
    id = "ms-start-margin", what = "the data's start kept on any gain, however small",
    file = "R/pk_fit_multiscale.R",
    edits = list(
      c(
        "if (length(nll) == 2 && nll[[\"data\"]] < nll[[\"default\"]] - margin) \"data\" else names(nll)[1]",
        "if (length(nll) == 2 && nll[[\"data\"]] < nll[[\"default\"]]) \"data\" else names(nll)[1]"
      )
    ),
    tests = "pk_fit_multiscale"
  ),
  list(
    id = "ms-keep-ignored", what = "the fit taking the first search whatever the rule says",
    file = "R/pk_fit_multiscale.R",
    edits = list(
      c(
        "start <- multiscale_keep(vapply(fits, function(f) f$value, numeric(1)))",
        "start <- names(fits)[1]"
      )
    ),
    tests = "pk_fit_multiscale"
  ),
  # ---- multi-scale occupancy: the form each design is searched on (peek#40); `design_search()`
  # is shared with occupancy since peek#85, in R/utils.R
  list(
    id = "ms-search-as-written", what = "every design searched as written, however its columns move together",
    file = "R/utils.R",
    edits = list(c("  if (ncol(x) < 2L) return(as_is)\n", "  if (TRUE) return(as_is)\n")),
    tests = "utils|pk_fit_multiscale"
  ),
  list(
    id = "ms-search-one-column", what = "a design of one column given a form of its own",
    file = "R/utils.R",
    edits = list(c("  if (ncol(x) < 2L) return(as_is)\n", "")),
    tests = "utils|pk_fit_multiscale"
  ),
  list(
    id = "ms-search-deficient", what = "a design with linearly dependent columns given a form",
    file = "R/utils.R",
    edits = list(c("  if (q$rank < ncol(x)) return(as_is)\n", "")),
    tests = "utils|pk_fit_multiscale"
  ),
  list(
    id = "ms-search-norm-one", what = "the form left with columns of length 1, not of mean square 1",
    file = "R/utils.R",
    edits = list(
      c("  r <- qr.R(q) / sqrt(n)\n", "  r <- qr.R(q)\n"),
      c("  form[rows, ] <- t(t(qr.Q(q)) * flip) * sqrt(n)\n", "  form[rows, ] <- t(t(qr.Q(q)) * flip)\n")
    ),
    tests = "utils|pk_fit_multiscale"
  ),
  list(
    id = "ms-search-rows-all", what = "the form scaled by every row of the design, those with no data included",
    file = "R/utils.R",
    edits = list(c("  n <- sum(rows)\n  r <- qr.R(q) / sqrt(n)", "  n <- length(rows)\n  r <- qr.R(q) / sqrt(n)")),
    tests = "utils|pk_fit_multiscale"
  ),
  list(
    id = "ms-search-rows-theta", what = "theta's form scaled by every sample, taken or not",
    file = "R/pk_fit_multiscale.R",
    edits = list(c(
      "theta = as.vector(layout$taken), p = as.vector(layout$run))",
      "theta = rep(TRUE, length(layout$taken)), p = as.vector(layout$run))"
    )),
    tests = "pk_fit_multiscale"
  ),
  list(
    id = "ms-search-rows-p", what = "p's form scaled by every replicate, run or not",
    file = "R/pk_fit_multiscale.R",
    edits = list(c(
      "theta = as.vector(layout$taken), p = as.vector(layout$run))",
      "theta = as.vector(layout$taken), p = rep(TRUE, length(layout$run)))"
    )),
    tests = "pk_fit_multiscale"
  ),
  list(
    id = "ms-search-sign", what = "the form's columns left pointing whichever way the decomposition gave",
    file = "R/utils.R",
    edits = list(c("flip <- ifelse(diag(r) < 0, -1, 1)", "flip <- rep(1, ncol(r))")),
    tests = "utils|pk_fit_multiscale"
  ),
  list(
    id = "ms-search-coefficients", what = "the searched coefficients returned as those of the design as written",
    file = "R/pk_fit_multiscale.R",
    edits = list(c("  par <- drop(back %*% m$par)\n", "  par <- m$par\n")),
    tests = "pk_fit_multiscale"
  ),
  list(
    id = "ms-search-covariance",
    what = "the searched coefficients' covariance returned as that of the design as written",
    file = "R/pk_fit_multiscale.R",
    edits = list(c("  if (!is.null(v)) v <- back %*% v %*% t(back)\n", "")),
    tests = "pk_fit_multiscale"
  ),
  list(
    id = "ms-search-forward", what = "coefficients carried back by r, not by its inverse",
    file = "R/pk_fit_multiscale.R",
    edits = list(c("<- backsolve(form$r, diag(ncol(form$r)))", "<- form$r")),
    tests = "pk_fit_multiscale"
  ),
  list(
    id = "ms-search-forms-unused", what = "the designs as written handed to the search, their forms unused",
    file = "R/pk_fit_multiscale.R",
    edits = list(c(
      "starts[[start]], multiscale_nll, multiscale_gradient, d = searched, layout = layout",
      "starts[[start]], multiscale_nll, multiscale_gradient, d = d, layout = layout"
    )),
    tests = "pk_fit_multiscale"
  ),
  list(
    id = "ms-start-theta", what = "the start for theta taken over every sample, not those at sites with a positive",
    file = "R/pk_fit_multiscale.R",
    edits = list(
      c(
        "set(\"theta\", sum(layout$positive) / sum(at_detected))",
        "set(\"theta\", sum(layout$positive) / sum(layout$taken))"
      )
    ),
    tests = "pk_fit_multiscale"
  ),
  list(
    id = "ms-start-p", what = "the start for p taken over every replicate, not those of samples with a positive",
    file = "R/pk_fit_multiscale.R",
    edits = list(
      c(
        "set(\"p\", sum(layout$hit) / sum(in_positive))",
        "set(\"p\", sum(layout$hit) / sum(layout$run))"
      )
    ),
    tests = "pk_fit_multiscale"
  ),
  list(
    id = "ms-start-clamp", what = "a share of 0 or 1 used as a start as it is",
    file = "R/pk_fit_multiscale.R",
    edits = list(
      c(
        "clamp <- function(x) min(max(x, 0.02), 0.98)",
        "clamp <- function(x) x"
      )
    ),
    tests = "pk_fit_multiscale"
  ),
  # ---- occupancy: the form each design is searched on (peek#85). The first two plant the
  # edits of ms-search-one-column and ms-search-deficient once more, for occupancy's tests alone
  list(
    id = "occ-search-one-column", what = "occupancy: a design of one column given a form of its own",
    file = "R/utils.R",
    edits = list(c("  if (ncol(x) < 2L) return(as_is)\n", "")),
    tests = "pk_fit_occupancy"
  ),
  list(
    id = "occ-search-deficient", what = "occupancy: a design with linearly dependent columns given a form",
    file = "R/utils.R",
    edits = list(c("  if (q$rank < ncol(x)) return(as_is)\n", "")),
    tests = "pk_fit_occupancy"
  ),
  list(
    id = "occ-search-not-handed", what = "occupancy: unmarked handed the designs as written, not their forms",
    file = "R/pk_fit_occupancy.R",
    edits = list(
      c("frame_site <- as_covariates(form_psi$x, \"s\")", "frame_site <- as_covariates(d_psi$x, \"s\")"),
      c("frame_obs <- as_covariates(form_p$x, \"v\")", "frame_obs <- as_covariates(d_p$x, \"v\")")
    ),
    tests = "pk_fit_occupancy"
  ),
  list(
    id = "occ-search-back-coefficients", what = "occupancy: the form's coefficients returned as the design's",
    file = "R/pk_fit_occupancy.R",
    edits = list(c("    b <- drop(back %*% c(b_psi, b_p))\n", "    b <- c(b_psi, b_p)\n")),
    tests = "pk_fit_occupancy"
  ),
  list(
    id = "occ-search-back-vcov", what = "occupancy: the form's covariance returned as the design's",
    file = "R/pk_fit_occupancy.R",
    edits = list(c("    if (!is.null(v)) v <- back %*% v %*% t(back)\n", "")),
    tests = "pk_fit_occupancy"
  ),
  # every design searched as written, for the test that a penalty on the form is free of a
  # covariate's units (#70): the fit is then a coherent fit on the columns as written, where the
  # penalty depends on units. Its own stem, so no other row's filter runs that file.
  list(
    id = "occ-search-penalty-units", what = "occupancy: a penalised fit searched on the designs as written",
    file = "R/utils.R",
    edits = list(c("  if (ncol(x) < 2L) return(as_is)\n", "  return(as_is)\n")),
    tests = "penalty-units"
  ),
  list(
    id = "occ-search-rows-p", what = "occupancy: p's form built over every site and visit, made or not",
    file = "R/pk_fit_occupancy.R",
    edits = list(c(
      "form_p <- design_search(d_p$x, rows_p)",
      "form_p <- design_search(d_p$x, rep(TRUE, length(rows_p)))"
    )),
    tests = "pk_fit_occupancy"
  ),
  list(
    id = "occ-search-refit-as-written",
    what = "occupancy: the goodness-of-fit refit given the designs as written, not the forms in `frame`",
    file = "R/pk_fit_occupancy.R",
    edits = list(c(
      "  d <- list(frame = fit$data$frame, psi = fit$designs$psi, p = fit$designs$p)\n",
      paste0(
        "  frame <- fit$data$frame\n",
        "  if (!is.null(frame$site)) frame$site[] <- ",
        "fit$designs$psi$x[, colnames(fit$designs$psi$x) != \"(Intercept)\", drop = FALSE]\n",
        "  frame$back <- NULL\n",
        "  d <- list(frame = frame, psi = fit$designs$psi, p = fit$designs$p)\n"
      )
    )),
    tests = "pk_fit_occupancy"
  ),
  list(
    id = "occ-search-default-tolerance", what = "occupancy: a search on a form left at unmarked's default tolerance",
    file = "R/pk_fit_occupancy.R",
    edits = list(c("control <- if (on_form) list(reltol = 1e-12, maxit = 1000) else list()", "control <- list()")),
    tests = "pk_fit_occupancy"
  ),
  list(
    id = "occ-search-tolerance-all", what = "occupancy: the tighter tolerance given to a search as written too",
    file = "R/pk_fit_occupancy.R",
    edits = list(c("control <- if (on_form) list(reltol = 1e-12, maxit = 1000) else list()",
                   "control <- list(reltol = 1e-12, maxit = 1000)")),
    tests = "pk_fit_occupancy"
  ),
  # ---- multi-scale occupancy: the data kept and the designs built from them
  list(
    id = "ms-design-theta-all", what = "theta's design built from every sample, taken or not",
    file = "R/pk_fit_multiscale.R",
    edits = list(
      c(
        "    as.vector(layout$taken), \"theta\"",
        "    rep(TRUE, n_cell), \"theta\""
      )
    ),
    tests = "pk_fit_multiscale"
  ),
  list(
    id = "ms-design-p-all", what = "p's design built from every replicate, run or not",
    file = "R/pk_fit_multiscale.R",
    edits = list(
      c(
        "    as.vector(layout$run), \"p\"",
        "    rep(TRUE, n_cell * dims[3]), \"p\""
      )
    ),
    tests = "pk_fit_multiscale"
  ),
  list(
    id = "ms-design-sample-order", what = "a sample covariate read by sample within a site",
    file = "R/pk_fit_multiscale.R",
    edits = list(
      c(
        "out[[k]] <- as.vector(sample[[k]])[index$sample]",
        "out[[k]] <- as.vector(t(sample[[k]]))[index$sample]"
      )
    ),
    tests = "pk_fit_multiscale"
  ),
  list(
    id = "ms-design-replicate-order", what = "a replicate covariate read with its last dimension first",
    file = "R/pk_fit_multiscale.R",
    edits = list(
      c(
        "out[[k]] <- as.vector(replicate[[k]])",
        "out[[k]] <- as.vector(aperm(replicate[[k]], c(3, 2, 1)))"
      )
    ),
    tests = "pk_fit_multiscale"
  ),
  list(
    id = "ms-design-levels", what = "a factor level with no data kept as a coefficient",
    file = "R/pk_fit_multiscale.R",
    edits = list(
      c(
        "  kept[] <- lapply(kept, function(v) if (is.factor(v)) droplevels(v) else v)\n",
        ""
      )
    ),
    tests = "pk_fit_multiscale"
  ),
  list(
    id = "ms-design-mean", what = "the headline row taken at the first unit, not at the mean of the design",
    file = "R/pk_fit_multiscale.R",
    edits = list(
      c(
        "design$x_mean <- colMeans(design$x)",
        "design$x_mean <- design$x[1, ]"
      )
    ),
    tests = "pk_fit_multiscale"
  ),
  list(
    id = "ms-psi-sample-covariate", what = "psi allowed a sample or replicate covariate",
    file = "R/pk_fit_multiscale.R",
    edits = list(
      c(
        "if (length(bad <- intersect(vars$psi, c(names(sample), names(replicate))))) {",
        "if (FALSE) {"
      )
    ),
    tests = "pk_fit_multiscale"
  ),
  list(
    id = "ms-theta-replicate-covariate", what = "theta allowed a replicate covariate",
    file = "R/pk_fit_multiscale.R",
    edits = list(
      c(
        "if (length(bad <- intersect(vars$theta, names(replicate)))) {",
        "if (FALSE) {"
      )
    ),
    tests = "pk_fit_multiscale"
  ),
  list(
    id = "ms-covariate-twice", what = "a covariate allowed in two of site, sample and replicate",
    file = "R/pk_fit_multiscale.R",
    edits = list(
      c(
        "if (anyDuplicated(every)) {",
        "if (FALSE) {"
      )
    ),
    tests = "pk_fit_multiscale"
  ),
  list(
    id = "ms-sample-covariate-missing", what = "a sample covariate allowed to be missing where a sample was taken",
    file = "R/pk_fit_multiscale.R",
    edits = list(
      c(
        "if (anyNA(sample[[k]][layout$taken])) {",
        "if (FALSE) {"
      )
    ),
    tests = "pk_fit_multiscale"
  ),
  list(
    id = "ms-replicate-covariate-missing",
    what = "a replicate covariate allowed to be missing where a replicate was run",
    file = "R/pk_fit_multiscale.R",
    edits = list(
      c(
        "if (anyNA(replicate[[k]][layout$run])) {",
        "if (FALSE) {"
      )
    ),
    tests = "pk_fit_multiscale"
  ),
  list(
    id = "ms-site-covariate-missing", what = "a site covariate allowed to be missing at a site that was sampled",
    file = "R/pk_fit_multiscale.R",
    edits = list(
      c(
        "if (length(site_used) && anyNA(site[site_used])) {",
        "if (FALSE) {"
      )
    ),
    tests = "pk_fit_multiscale"
  ),
  list(
    id = "ms-offset-accepted", what = "a formula with an offset fitted without it, in multi-scale's test",
    file = "R/utils.R",
    edits = list(c("if (!is.null(attr(stats::terms(formula), \"offset\"))) {", "if (FALSE) {")),
    tests = "pk_fit_multiscale"
  ),
  list(
    id = "ms-bar-accepted", what = "a formula with a `|` fitted as a logical or, in multi-scale's test",
    file = "R/utils.R",
    edits = list(c("if (any(c(\"|\", \"||\") %in% all.names(formula))) {", "if (FALSE) {")),
    tests = "pk_fit_multiscale"
  ),
  list(
    id = "ms-terms-unchecked", what = "multi-scale's formulas not checked for an offset or a `|`",
    file = "R/pk_fit_multiscale.R",
    edits = list(
      c(
        "    check_terms(formulas[[k]], k)\n",
        ""
      )
    ),
    tests = "pk_fit_multiscale"
  ),
  list(
    id = "ms-no-term", what = "a formula with no term let through",
    file = "R/pk_fit_multiscale.R",
    edits = list(
      c(
        "if (!ncol(design$x)) chk::abort_chk(",
        "if (FALSE) chk::abort_chk("
      )
    ),
    tests = "pk_fit_multiscale"
  ),
  list(
    id = "ms-not-finite", what = "a design with a value that is not finite let through",
    file = "R/pk_fit_multiscale.R",
    edits = list(
      c(
        "if (!all(is.finite(design$x))) {",
        "if (FALSE) {"
      )
    ),
    tests = "pk_fit_multiscale"
  ),
  list(
    id = "ms-no-sample-kept", what = "a site with no sample kept in the fit",
    file = "R/pk_fit_multiscale.R",
    edits = list(
      c(
        "sampled <- rowSums(layout$taken) > 0",
        "sampled <- rep(TRUE, dims[1])"
      )
    ),
    tests = "pk_fit_multiscale"
  ),
  list(
    id = "ms-not-array", what = "a matrix taken as a survey",
    file = "R/pk_fit_multiscale.R",
    edits = list(
      c(
        "if (!is.array(y) || length(dim(y)) != 3L) {",
        "if (!is.array(y)) {"
      )
    ),
    tests = "pk_fit_multiscale"
  ),
  # ---- multi-scale occupancy: what the fit returns
  list(
    id = "ms-aic-parameters", what = "the AIC counting one parameter whatever the model",
    file = "R/pk_fit_multiscale.R",
    edits = list(
      c(
        "aic = 2 * m$value + 2 * length(key),",
        "aic = 2 * m$value + 2,"
      )
    ),
    tests = "pk_fit_multiscale"
  ),
  list(
    id = "ms-se-scale", what = "standard errors from twice the Hessian",
    file = "R/pk_fit_multiscale.R",
    edits = list(
      c(
        "v <- tryCatch(solve((m$hessian + t(m$hessian)) / 2), error = function(e) NULL)",
        "v <- tryCatch(solve(m$hessian + t(m$hessian)), error = function(e) NULL)"
      )
    ),
    tests = "pk_fit_multiscale"
  ),
  list(
    id = "ms-n-samples", what = "the samples counted whether or not they were taken",
    file = "R/pk_fit_multiscale.R",
    edits = list(
      c(
        "samples = sum(taken),",
        "samples = length(taken),"
      )
    ),
    tests = "pk_fit_multiscale"
  ),
  list(
    id = "ms-fitted-not-taken", what = "a fitted theta reported for a sample that was not taken",
    file = "R/pk_fit_multiscale.R",
    edits = list(
      c(
        "  theta_fitted[!layout$taken] <- NA_real_\n",
        ""
      )
    ),
    tests = "pk_fit_multiscale"
  ),
  list(
    id = "ms-fitted-not-run", what = "a fitted p reported for a replicate that was not run",
    file = "R/pk_fit_multiscale.R",
    edits = list(
      c(
        "  p_fitted[!layout$run] <- NA_real_\n",
        ""
      )
    ),
    tests = "pk_fit_multiscale"
  ),
  list(
    id = "ms-backend", what = "the fit said to be unmarked's",
    file = "R/pk_fit_multiscale.R",
    edits = list(
      c(
        "backend = c(package = \"peek\", version = as.character(utils::packageVersion(\"peek\"))),",
        "backend = c(package = \"unmarked\", version = as.character(utils::packageVersion(\"peek\"))),"
      )
    ),
    tests = "pk_fit_multiscale"
  ),
  # ---- multi-scale occupancy: the two unseen states
  list(
    id = "ms-state-site-known", what = "a site with a positive given an estimated state",
    file = "R/pk_fit_multiscale.R",
    edits = list(
      c(
        "  site[layout$detected, ] <- known\n",
        ""
      )
    ),
    tests = "pk_fit_multiscale"
  ),
  list(
    id = "ms-state-sample-known", what = "a sample with a positive given an estimated state",
    file = "R/pk_fit_multiscale.R",
    edits = list(
      c(
        "  sample[positive, ] <- known\n",
        ""
      )
    ),
    tests = "pk_fit_multiscale"
  ),
  list(
    id = "ms-state-sample-site",
    what = "an empty sample at a site with no positive given the state it would have beside one",
    file = "R/pk_fit_multiscale.R",
    edits = list(
      c(
        "eta <- ifelse(at_detected, as.vector(terms$logit_sample)[taken], log_u - log1p(-exp(log_u)))",
        "eta <- as.vector(terms$logit_sample)[taken]"
      )
    ),
    tests = "pk_fit_multiscale|recovery-multiscale"
  ),
  list(
    id = "ms-state-site-logit", what = "a site's state left at psi, whatever its samples showed",
    file = "R/pk_fit_multiscale.R",
    edits = list(
      c(
        "logit_site = eta_psi + rowSums(log_sample), logit_sample = with_dna - without",
        "logit_site = eta_psi, logit_sample = with_dna - without"
      )
    ),
    tests = "pk_fit_multiscale|recovery-multiscale"
  ),
  list(
    id = "ms-state-sample-logit", what = "a sample's state left at theta, whatever its replicates showed",
    file = "R/pk_fit_multiscale.R",
    edits = list(
      c(
        "logit_site = eta_psi + rowSums(log_sample), logit_sample = with_dna - without",
        paste0(
          "logit_site = eta_psi + rowSums(log_sample), logit_sample ",
          "= stats::qlogis(exp(with_dna - rowSums(cell, dims = 2)))"
        )
      )
    ),
    tests = "pk_fit_multiscale|recovery-multiscale"
  ),
  list(
    id = "ms-state-grad-v-p", what = "a sample's interval taken from theta's coefficients alone",
    file = "R/pk_fit_multiscale.R",
    edits = list(
      c(
        "grad_v <- block(d$theta$x, \"theta\") - block(missed, \"p\")",
        "grad_v <- block(d$theta$x, \"theta\")"
      )
    ),
    tests = "pk_fit_multiscale"
  ),
  list(
    id = "ms-state-grad-w-theta", what = "a site's interval with theta's part of the gradient wrong",
    file = "R/pk_fit_multiscale.R",
    edits = list(
      c(
        "block(rowsum(d$theta$x * (v - theta), site_of), \"theta\")",
        "block(rowsum(d$theta$x * (1 - theta), site_of), \"theta\")"
      )
    ),
    tests = "pk_fit_multiscale"
  ),
  list(
    id = "ms-state-grad-w-p",
    what = "a site's interval with p's part of the gradient not weighted by the sample's state",
    file = "R/pk_fit_multiscale.R",
    edits = list(
      c(
        "block(rowsum(missed * v, site_of), \"p\")",
        "block(rowsum(missed, site_of), \"p\")"
      )
    ),
    tests = "pk_fit_multiscale"
  ),
  list(
    id = "ms-state-grad-w-psi", what = "a site's interval taken from theta's and p's coefficients alone",
    file = "R/pk_fit_multiscale.R",
    edits = list(
      c(
        "grad_w <- block(d$psi$x, \"psi\") + block(",
        "grad_w <- block("
      )
    ),
    tests = "pk_fit_multiscale"
  ),
  list(
    id = "ms-state-grad-both", what = "an empty sample's interval at a site with no positive left unscaled",
    file = "R/pk_fit_multiscale.R",
    edits = list(
      c(
        "* grad)[both, ] /\n    (1 - u[both])",
        "* grad)[both, ]"
      )
    ),
    tests = "pk_fit_multiscale"
  ),
  list(
    id = "ms-state-order", what = "the sample table left in the order of the designs' rows",
    file = "R/pk_fit_multiscale.R",
    edits = list(
      c(
        "  taken <- taken[order(site_of[taken], taken)]\n",
        ""
      )
    ),
    tests = "pk_fit_multiscale"
  ),
  list(
    id = "ms-state-sample-column", what = "the sample table naming a sample by its place among all samples",
    file = "R/pk_fit_multiscale.R",
    edits = list(
      c(
        "sample = (taken - 1L) %/% n_site + 1L,",
        "sample = taken,"
      )
    ),
    tests = "pk_fit_multiscale"
  ),
  list(
    id = "ms-state-site-row", what = "the tables naming a site by its place among the sites kept",
    file = "R/pk_fit_multiscale.R",
    edits = list(
      c(
        "data.frame(site = d$rows, detected = unname(layout$detected))",
        "data.frame(site = seq_len(n_site), detected = unname(layout$detected))"
      )
    ),
    tests = "pk_fit_multiscale"
  ),
  list(
    id = "ms-rows-named", what = "the sites kept carrying the names of the array's rows into the fit's tables",
    file = "R/pk_fit_multiscale.R",
    edits = list(
      c(
        "rows <- unname(which(sampled))",
        "rows <- which(sampled)"
      )
    ),
    tests = "pk_history_build"
  ),
  list(
    id = "ms-lik-log-scale",
    what = "a replicate that showed nothing scored off the log scale, so a detection near 1 is lost",
    file = "R/pk_fit_multiscale.R",
    edits = list(
      c(
        "stats::plogis(eta_p, lower.tail = FALSE, log.p = TRUE)",
        "log(1 - stats::plogis(eta_p))"
      )
    ),
    tests = "pk_fit_multiscale"
  ),
  list(
    id = "ms-gof-none", what = "a goodness-of-fit statistic that is never a number",
    file = "R/pk_fit_multiscale.R",
    edits = list(
      c(
        "multiscale_chisq(y, fitted$psi, fitted$theta, fitted$p)",
        "NA_real_"
      )
    ),
    tests = "pk_fit_multiscale"
  ),
  list(
    id = "ms-sim-truth", what = "a simulated survey that does not say which samples held the DNA",
    file = "R/pk_sim_multiscale.R",
    edits = list(
      c(
        "attr(y, \"truth\") <- list(psi = psi, theta = theta_mat, p = p_arr, z = z, a = a)",
        "attr(y, \"truth\") <- list(psi = psi, theta = theta_mat, p = p_arr, z = z)"
      )
    ),
    tests = "pk_sim_multiscale"
  ),
  list(
    id = "ms-sim-psi-length", what = "a psi of the wrong length recycled along the sites",
    file = "R/pk_sim_multiscale.R",
    edits = list(
      c(
        "if (!length(psi) %in% c(1L, n_site)) {",
        "if (FALSE) {"
      )
    ),
    tests = "pk_sim_multiscale"
  ),
  list(
    id = "ms-state-reads-psi", what = "a sample beside a positive one held to occupancy's boundary too",
    file = "R/pk_fit_multiscale.R",
    edits = list(
      c(
        "reads <- ifelse(both, list(parameters), list(setdiff(parameters, \"psi\")))",
        "reads <- parameters"
      )
    ),
    tests = "pk_fit_multiscale"
  ),
  list(
    id = "ms-state-inputs-site", what = "a site's state not held to the fitted values behind it",
    file = "R/pk_fit_multiscale.R",
    edits = list(
      c(
        "inputs_site <- data.frame(row = fitted$site, eta = fitted$eta, se = fitted$se)",
        "inputs_site <- data.frame(row = fitted$site, eta = 0 * fitted$eta, se = fitted$se)"
      )
    ),
    tests = "pk_fit_multiscale"
  ),
  list(
    id = "ms-state-inputs-own", what = "a sample's state not held to its own theta and p",
    file = "R/pk_fit_multiscale.R",
    edits = list(
      c(
        "data.frame(row = match(fitted$sample[own], taken), eta = fitted$eta[own], se = fitted$se[own]),",
        "data.frame(row = match(fitted$sample[own], taken), eta = 0 * fitted$eta[own], se = fitted$se[own]),"
      )
    ),
    tests = "pk_fit_multiscale"
  ),
  list(
    id = "ms-state-inputs-via-site", what = "a sample at a site with no positive not held to the site's occupancy",
    file = "R/pk_fit_multiscale.R",
    edits = list(
      c(
        "row = rep(which(both), lengths(via_site)), eta = fitted$eta[unlist(via_site, use.names = FALSE)],",
        "row = rep(which(both), lengths(via_site)), eta = 0 * fitted$eta[unlist(via_site, use.names = FALSE)],"
      )
    ),
    tests = "pk_fit_multiscale"
  ),
  list(
    id = "state-row-parameters",
    what = "a state table that names its parameters row by row held as if every row read them all",
    file = "R/fit-object.R",
    edits = list(
      c(
        "vapply(parameters, function(k) any(k %in% hit), logical(1))",
        "rep(any(unlist(parameters) %in% hit), length(parameters))"
      )
    ),
    tests = "pk_fit_multiscale"
  ),
  # ---- multi-scale occupancy: its checks
  list(
    id = "ms-check-detected", what = "the sites counted, not the sites with a positive",
    file = "R/pk_fit_multiscale.R",
    edits = list(
      c(
        "detected <- sum(layout$detected)",
        "detected <- length(layout$detected)"
      )
    ),
    tests = "pk_fit_multiscale"
  ),
  list(
    id = "ms-check-resampled", what = "a site with one sample counted as resampled",
    file = "R/pk_fit_multiscale.R",
    edits = list(
      c(
        "resampled <- sum(rowSums(layout$taken) >= 2)",
        "resampled <- sum(rowSums(layout$taken) >= 1)"
      )
    ),
    tests = "pk_fit_multiscale|recovery-multiscale"
  ),
  list(
    id = "ms-check-replicated", what = "a sample with one replicate counted as replicated",
    file = "R/pk_fit_multiscale.R",
    edits = list(
      c(
        "replicated <- sum(rowSums(layout$run, dims = 2) >= 2)",
        "replicated <- sum(rowSums(layout$run, dims = 2) >= 1)"
      )
    ),
    tests = "pk_fit_multiscale"
  ),
  list(
    id = "ms-check-missed", what = "the replicates counted, not those with no positive",
    file = "R/pk_fit_multiscale.R",
    edits = list(
      c(
        "missed <- sum(layout$run & !layout$hit)",
        "missed <- sum(layout$run)"
      )
    ),
    tests = "pk_fit_multiscale"
  ),
  list(
    id = "ms-gof-no-zero", what = "the statistic's zero class holding only the samples that hold the DNA",
    file = "R/pk_fit_multiscale.R",
    edits = list(
      c(
        "  prob[, 1] <- prob[, 1] + 1 - holds\n",
        ""
      )
    ),
    tests = "pk_fit_multiscale|recovery-multiscale"
  ),
  list(
    id = "ms-gof-psi", what = "the statistic taking every site as holding the species",
    file = "R/pk_fit_multiscale.R",
    edits = list(
      c(
        "holds <- psi[rep(seq_len(dims[1]), dims[2])[taken]] * as.vector(theta)[taken]",
        "holds <- as.vector(theta)[taken]"
      )
    ),
    tests = "pk_fit_multiscale"
  ),
  list(
    id = "ms-gof-not-run", what = "the statistic counting a replicate not run as one that might be positive",
    file = "R/pk_fit_multiscale.R",
    edits = list(
      c(
        "each[!run] <- 0",
        "each[!run] <- 0.5"
      )
    ),
    tests = "pk_fit_multiscale"
  ),
  list(
    id = "ms-gof-group", what = "the statistic comparing samples whatever number of replicates they ran",
    file = "R/pk_fit_multiscale.R",
    edits = list(
      c(
        "    i <- n_run == g\n",
        "    i <- n_run >= g\n"
      )
    ),
    tests = "pk_fit_multiscale"
  ),
  list(
    id = "ms-gof-sim-missing", what = "a simulated survey with every replicate run",
    file = "R/pk_fit_multiscale.R",
    edits = list(
      c(
        "  sim[is.na(y)] <- NA_integer_\n  sim\n",
        "  sim\n"
      )
    ),
    tests = "pk_fit_multiscale"
  ),
  list(
    id = "ms-gof-sim-theta",
    what = "a simulated survey drawn with DNA in every sample of a site that holds the species",
    file = "R/pk_fit_multiscale.R",
    edits = list(
      c(
        "sim <- pk_sim_multiscale(dim(y)[1], dim(y)[2], dim(y)[3], psi = fit$fitted$psi, theta = theta, p = p)",
        "sim <- pk_sim_multiscale(dim(y)[1], dim(y)[2], dim(y)[3], psi = fit$fitted$psi, theta = 1, p = p)"
      )
    ),
    tests = "pk_fit_multiscale"
  ),
  # ---- multi-scale occupancy: the designs, the rule and the truths they are held to
  list(
    id = "ms-rule-sites", what = "the rule for a standard design taking fewer sites",
    file = "R/recovery-multiscale.R",
    edits = list(
      c(
        "  sites = 35, psi_low",
        "  sites = 30, psi_low"
      )
    ),
    tests = "recovery-multiscale"
  ),
  # the rule that chose the floor on site detection, and its grid (peek#49): its own tests are
  # apart from the live runs, so each of these costs seconds
  list(
    id = "ms-floor-margin",
    what = "the floor's rule taking a kind that meets with any margin",
    file = "R/recovery-multiscale.R",
    edits = list(c(
      "cells$inside <- cells$meets & cells$margin >= facts$margin",
      "cells$inside <- cells$meets"
    )),
    tests = "recovery-multiscale-designs"
  ),
  list(
    id = "ms-floor-meets",
    what = "the floor's rule taking a margin from a kind that does not meet",
    file = "R/recovery-multiscale.R",
    edits = list(c(
      "cells$inside <- cells$meets & cells$margin >= facts$margin",
      "cells$inside <- cells$margin >= facts$margin"
    )),
    tests = "recovery-multiscale-designs"
  ),
  list(
    id = "ms-floor-strict",
    what = "the floor's rule leaving out a margin of exactly its own",
    file = "R/recovery-multiscale.R",
    edits = list(c(
      "cells$inside <- cells$meets & cells$margin >= facts$margin",
      "cells$inside <- cells$meets & cells$margin > facts$margin"
    )),
    tests = "recovery-multiscale-designs"
  ),
  list(
    id = "ms-floor-above",
    what = "the floor's rule reading a site detection without the larger values",
    file = "R/recovery-multiscale.R",
    edits = list(c(
      "if (all(cells$inside[cells$detection >= floor]))",
      "if (all(cells$inside[cells$detection == floor]))"
    )),
    tests = "recovery-multiscale-designs"
  ),
  list(
    id = "ms-floor-highest",
    what = "the floor's rule taking the highest value that qualifies",
    file = "R/recovery-multiscale.R",
    edits = list(c(
      "for (floor in sort(facts$detection)) {",
      "for (floor in rev(sort(facts$detection))) {"
    )),
    tests = "recovery-multiscale-designs"
  ),
  list(
    id = "ms-floor-fallback",
    what = "the floor's rule falling back to the grid's top value, not the fallback written",
    file = "R/recovery-multiscale.R",
    edits = list(c(
      "list(floor = facts$fallback, qualified = FALSE, cells = cells)",
      "list(floor = max(cells$detection), qualified = FALSE, cells = cells)"
    )),
    tests = "recovery-multiscale-designs"
  ),
  list(
    id = "ms-floor-fallback-unsaid",
    what = "a floor from the fallback returned as one that qualified",
    file = "R/recovery-multiscale.R",
    edits = list(c(
      "list(floor = facts$fallback, qualified = FALSE, cells = cells)",
      "list(floor = facts$fallback, qualified = TRUE, cells = cells)"
    )),
    tests = "recovery-multiscale-designs"
  ),
  list(
    id = "ms-floor-grid-unchecked",
    what = "the floor's rule read on a table that is not the whole grid",
    file = "R/recovery-multiscale.R",
    edits = list(c(
      "if (nrow(cells) != nrow(grid) || !all(cells$detection == grid$detection) || !all(cells$sites == grid$sites)) {",
      "if (FALSE) {"
    )),
    tests = "recovery-multiscale-designs"
  ),
  list(
    id = "ms-floor-missing",
    what = "the floor's rule read on a table with a verdict or a margin missing",
    file = "R/recovery-multiscale.R",
    edits = list(c(
      "if (anyNA(cells$meets) || anyNA(cells$margin)) chk::abort_chk",
      "if (FALSE) chk::abort_chk"
    )),
    tests = "recovery-multiscale-designs"
  ),
  list(
    id = "ms-floor-facts",
    what = "the floor's rule asking for a margin of one Monte Carlo error",
    file = "R/recovery-multiscale.R",
    edits = list(c(
      "sites = c(35, 40, 60), samples = 3, margin = 2,",
      "sites = c(35, 40, 60), samples = 3, margin = 1,"
    )),
    tests = "recovery-multiscale-designs"
  ),
  # The bundle's test holds the package's floor to the rule's answer on the measured grid. The
  # rows above name the rule's own tests, so the whole table left that test green (peek#68):
  # these two name the bundle's tests. Each edits a file the bundles' digests read, so each is
  # read by its `red:` lines, which must name the floor's test.
  list(
    id = "ms-floor-bundle-value",
    what = "the package's floor on site detection set apart from the rule's answer on the grid",
    file = "R/recovery-multiscale.R",
    edits = list(c(
      "theta_high = 0.9, detected = 0.93,",
      "theta_high = 0.9, detected = 0.96,"
    )),
    tests = "recovery-bundle"
  ),
  list(
    id = "ms-floor-bundle-rule",
    what = "the floor's rule changed under the bundle that carries its answer",
    file = "R/recovery-multiscale.R",
    edits = list(c(
      "cells$inside <- cells$meets & cells$margin >= facts$margin",
      "cells$inside <- cells$meets"
    )),
    tests = "recovery-bundle"
  ),
  # the floor read on three samples a site, with two as its context (peek#92)
  list(
    id = "ms-floor-swapped",
    what = "the floor's grid read on two samples a site again, with three as its context",
    file = "R/recovery-multiscale.R",
    edits = list(
      c(
        "sites = c(35, 40, 60), samples = 3, margin = 2,",
        "sites = c(35, 40, 60), samples = 2, margin = 2,"
      ),
      c(
        "fallback = 0.96, context = 2",
        "fallback = 0.96, context = 3"
      )
    ),
    tests = "recovery-multiscale-designs"
  ),
  # the rule's form, written at peek#92's gate (peek#88): its own tests, in seconds
  list(
    id = "ms-form-margin",
    what = "the form's rule taking a cell that meets with any margin",
    file = "R/recovery-multiscale.R",
    edits = list(
      c(
        "form$inside <- form$meets & !(form$margin < facts$margin)",
        "form$inside <- form$meets"
      )
    ),
    tests = "recovery-multiscale-designs"
  ),
  list(
    id = "ms-form-meets",
    what = "the form's rule taking a margin from a cell that does not meet",
    file = "R/recovery-multiscale.R",
    edits = list(
      c(
        "form$inside <- form$meets & !(form$margin < facts$margin)",
        "form$inside <- !(form$margin < facts$margin)"
      )
    ),
    tests = "recovery-multiscale-designs"
  ),
  list(
    id = "ms-form-strict",
    what = "the form's rule leaving out a margin of exactly its own",
    file = "R/recovery-multiscale.R",
    edits = list(
      c(
        "form$inside <- form$meets & !(form$margin < facts$margin)",
        "form$inside <- form$meets & form$margin > facts$margin"
      )
    ),
    tests = "recovery-multiscale-designs"
  ),
  list(
    id = "ms-form-share",
    what = "the form's rule keeping half the sites whatever its cells show",
    file = "R/recovery-multiscale.R",
    edits = list(
      c(
        "list(share = if (every) facts$share else 1, qualified = every, cells = form)",
        "list(share = facts$share, qualified = every, cells = form)"
      )
    ),
    tests = "recovery-multiscale-designs"
  ),
  list(
    id = "ms-form-unsaid",
    what = "a form whose cell is outside returned as one that qualified",
    file = "R/recovery-multiscale.R",
    edits = list(
      c(
        "list(share = if (every) facts$share else 1, qualified = every, cells = form)",
        "list(share = if (every) facts$share else 1, qualified = TRUE, cells = form)"
      )
    ),
    tests = "recovery-multiscale-designs"
  ),
  list(
    id = "ms-form-unchecked",
    what = "the form's rule read on a table that is not the admitted cells",
    file = "R/recovery-multiscale.R",
    edits = list(
      c(
        "if (nrow(table) != nrow(admitted) || anyDuplicated(key(table)) || !setequal(key(table), key(admitted))) {",
        "if (FALSE) {"
      )
    ),
    tests = "recovery-multiscale-designs"
  ),
  list(
    id = "ms-form-missing",
    what = "the form's rule read on a table with a verdict or a margin missing",
    file = "R/recovery-multiscale.R",
    edits = list(
      c(
        "if (any(is.na(table$meets) | is.na(table$margin))) chk::abort_chk(",
        "if (FALSE) chk::abort_chk("
      )
    ),
    tests = "recovery-multiscale-designs"
  ),
  list(
    id = "ms-form-ceiling",
    what = "the form measuring cells whose theta is above the rule's ceiling",
    file = "R/recovery-multiscale.R",
    edits = list(
      c(
        "out <- out[!is.na(out$theta) & out$theta <= theta_high,",
        "out <- out[!is.na(out$theta),"
      )
    ),
    tests = "recovery-multiscale-designs"
  ),
  list(
    id = "ms-form-several",
    what = "half the sites rounded down where the form says rounded up",
    file = "R/recovery-multiscale.R",
    edits = list(
      c(
        "out$several <- ceiling(facts$share * out$sites)",
        "out$several <- floor(facts$share * out$sites)"
      )
    ),
    tests = "recovery-multiscale-designs"
  ),
  list(
    id = "ms-form-rest",
    what = "the form's sites at the rest given three samples in its solve",
    file = "R/recovery-multiscale.R",
    edits = list(
      c(
        "(sites - several) * (1 - (1 - theta * shows)^rest)) / sites",
        "(sites - several) * (1 - (1 - theta * shows)^facts$samples)) / sites"
      )
    ),
    tests = "recovery-multiscale-designs"
  ),
  list(
    id = "ms-form-tolerance",
    what = "the form's theta solved to uniroot's default tolerance",
    file = "R/recovery-multiscale.R",
    edits = list(
      c(
        "c(0, 1), tol = 1e-12)$root",
        "c(0, 1))$root"
      )
    ),
    tests = "recovery-multiscale-designs"
  ),
  list(
    id = "ms-form-unreachable",
    what = "a detection no theta reaches solved for, not left out",
    file = "R/recovery-multiscale.R",
    edits = list(
      c(
        "if (mean_detection(1) < detection) return(NA_real_)",
        "if (FALSE) return(NA_real_)"
      )
    ),
    tests = "recovery-multiscale-designs"
  ),
  list(
    id = "ms-form-facts",
    what = "the form's line with one sample at the rest measured at p 0.6",
    file = "R/recovery-multiscale.R",
    edits = list(
      c(
        "rest = c(2, 1), p = c(0.6, 0.9),",
        "rest = c(2, 1), p = c(0.6, 0.6),"
      )
    ),
    tests = "recovery-multiscale-designs"
  ),
  # the range of occupancy, written at peek#92's gate (peek#86)
  list(
    id = "ms-range-margin",
    what = "the range's rule taking a cell that meets with any margin",
    file = "R/recovery-multiscale.R",
    edits = list(
      c(
        "range$inside <- range$meets & !(range$margin < facts$margin)",
        "range$inside <- range$meets"
      )
    ),
    tests = "recovery-multiscale-designs"
  ),
  list(
    id = "ms-range-meets",
    what = "the range's rule taking a margin from a cell that does not meet",
    file = "R/recovery-multiscale.R",
    edits = list(
      c(
        "range$inside <- range$meets & !(range$margin < facts$margin)",
        "range$inside <- !(range$margin < facts$margin)"
      )
    ),
    tests = "recovery-multiscale-designs"
  ),
  list(
    id = "ms-range-strict",
    what = "the range's rule leaving out a margin of exactly its own",
    file = "R/recovery-multiscale.R",
    edits = list(
      c(
        "range$inside <- range$meets & !(range$margin < facts$margin)",
        "range$inside <- range$meets & range$margin > facts$margin"
      )
    ),
    tests = "recovery-multiscale-designs"
  ),
  list(
    id = "ms-range-skip",
    what = "an end of the range walking past a value with a cell outside",
    file = "R/recovery-multiscale.R",
    edits = list(
      c(
        "if (!held(value)) break",
        "if (!held(value)) next"
      )
    ),
    tests = "recovery-multiscale-designs"
  ),
  list(
    id = "ms-range-from-the-end",
    what = "the low end walked in from 0.3, not out from 0.5",
    file = "R/recovery-multiscale.R",
    edits = list(
      c(
        "walk(sort(facts$psi[facts$psi < facts$centre], decreasing = TRUE))",
        "walk(sort(facts$psi[facts$psi < facts$centre]))"
      )
    ),
    tests = "recovery-multiscale-designs"
  ),
  list(
    id = "ms-range-centre",
    what = "the range's ends walked out from a centre with a cell outside",
    file = "R/recovery-multiscale.R",
    edits = list(
      c(
        "centre_held <- held(facts$centre)",
        "centre_held <- TRUE"
      )
    ),
    tests = "recovery-multiscale-designs"
  ),
  list(
    id = "ms-range-qualified",
    what = "a range with an end held at the centre returned as one that qualified",
    file = "R/recovery-multiscale.R",
    edits = list(
      c(
        "qualified = centre_held && low < facts$centre && high > facts$centre,",
        "qualified = centre_held,"
      )
    ),
    tests = "recovery-multiscale-designs"
  ),
  list(
    id = "ms-range-unchecked",
    what = "the range's rule read on a table that is not the whole grid",
    file = "R/recovery-multiscale.R",
    edits = list(
      c(
        paste0(
          "if (nrow(table) != nrow(whole) || anyDuplicated(key(table)) || !setequal(key(table), key(whole))) {\n",
          "    chk::abort_chk(\"The table must have one row for each occupancy, number"
        ),
        "if (FALSE) {\n    chk::abort_chk(\"The table must have one row for each occupancy, number"
      )
    ),
    tests = "recovery-multiscale-designs"
  ),
  list(
    id = "ms-range-missing",
    what = "the range's rule read on a table with a verdict or a margin missing",
    file = "R/recovery-multiscale.R",
    edits = list(
      c(
        "occupancy, number of samples and number of sites.\")\n  }\n  if (anyNA(table[c(\"meets\", \"margin\")])) chk",
        "occupancy, number of samples and number of sites.\")\n  }\n  if (FALSE) chk"
      )
    ),
    tests = "recovery-multiscale-designs"
  ),
  list(
    id = "ms-range-facts",
    what = "the range's occupancies made by seq(), whose fourth is not 0.6",
    file = "R/recovery-multiscale.R",
    edits = list(
      c(
        "psi = c(0.3, 0.4, 0.5, 0.6, 0.7), centre = 0.5,",
        "psi = seq(0.3, 0.7, by = 0.1), centre = 0.5,"
      )
    ),
    tests = "recovery-multiscale-designs"
  ),
  # the rule's own samples a site, and the two rules under the bundle that carries their answers
  list(
    id = "ms-rule-samples",
    what = "the rule for a standard design counting a site with one sample as resampled",
    file = "R/recovery-multiscale.R",
    edits = list(
      c(
        "sample_detected = 0.8, samples = 3, resampled = 0.5",
        "sample_detected = 0.8, samples = 1, resampled = 0.5"
      )
    ),
    tests = "recovery-multiscale"
  ),
  list(
    id = "ms-rule-range",
    what = "the rule for a standard design claiming occupancy to 0.7 again, past the range's answer",
    file = "R/recovery-multiscale.R",
    edits = list(
      c(
        "sites = 35, psi_low = 0.3, psi_high = 0.5,",
        "sites = 35, psi_low = 0.3, psi_high = 0.7,"
      )
    ),
    tests = "recovery-bundle"
  ),
  list(
    id = "ms-form-bundle-rule",
    what = "the form's rule changed under the bundle that carries its answer",
    file = "R/recovery-multiscale.R",
    edits = list(
      c(
        "list(share = if (every) facts$share else 1, qualified = every, cells = form)",
        "list(share = 1, qualified = every, cells = form)"
      )
    ),
    tests = "recovery-bundle"
  ),
  list(
    id = "ms-range-bundle-rule",
    what = "the range's rule changed under the bundle that carries its answer",
    file = "R/recovery-multiscale.R",
    edits = list(
      c(
        "if (!held(value)) break",
        "if (TRUE) break"
      )
    ),
    tests = "recovery-bundle"
  ),
  list(
    id = "ms-design-samples", what = "the design with samples that differ in number given eight at every site",
    file = "R/recovery-multiscale.R",
    edits = list(
      c(
        "\"standard\", \"Samples that differ in number\", 39, c(1, 2, 3, 4, 6, 8, 10, 12, 14, 16, 18, 20, 23), 6,",
        "\"standard\", \"Samples that differ in number\", 39, 8, 6,"
      )
    ),
    tests = "recovery-multiscale"
  ),
  list(
    id = "ms-design-stop", what = "the design that stops at a first positive running every replicate",
    file = "R/recovery-multiscale.R",
    edits = list(
      c(
        "list(y = recovery_stop_multiscale(y), planned = !is.na(y))",
        "list(y = y, planned = !is.na(y))"
      )
    ),
    tests = "recovery-multiscale"
  ),
  list(
    id = "ms-design-hard-theta", what = "the design with DNA in nearly every sample given a theta inside the rule",
    file = "R/recovery-multiscale.R",
    edits = list(
      c(
        "plain(\"hard\", \"DNA in nearly every sample\", 40, 5, 3, 0.5, 0.97, 0.6)",
        "plain(\"hard\", \"DNA in nearly every sample\", 40, 5, 3, 0.5, 0.7, 0.6)"
      )
    ),
    tests = "recovery-multiscale"
  ),
  list(
    id = "ms-design-hard-p", what = "the design with low detection given a p inside the rule",
    file = "R/recovery-multiscale.R",
    edits = list(
      c(
        "plain(\"hard\", \"Few replicates, low detection\", 40, 5, 3, 0.5, 0.6, 0.15)",
        "plain(\"hard\", \"Few replicates, low detection\", 40, 5, 3, 0.5, 0.6, 0.6)"
      )
    ),
    tests = "recovery-multiscale"
  ),
  list(
    id = "ms-rule-detected", what = "the rule for a standard design back at its first floor on site detection",
    file = "R/recovery-multiscale.R",
    edits = list(
      c(
        "theta_high = 0.9, detected = 0.93,",
        "theta_high = 0.9, detected = 0.8,"
      )
    ),
    tests = "recovery-multiscale"
  ),
  list(
    id = "ms-design-hard-weak", what = "the design with DNA in few samples given a theta that puts it inside the rule",
    file = "R/recovery-multiscale.R",
    edits = list(
      c(
        "plain(\"hard\", \"Many samples, DNA in few\", 60, 12, 3, 0.5, 0.15, 0.6)",
        "plain(\"hard\", \"Many samples, DNA in few\", 60, 12, 3, 0.5, 0.3, 0.6)"
      )
    ),
    tests = "recovery-multiscale"
  ),
  list(
    id = "ms-design-hard-one", what = "the design with one sample a site given two",
    file = "R/recovery-multiscale.R",
    edits = list(
      c(
        "plain(\"hard\", \"One sample a site\", 40, 1, 6, 0.5, 0.6, 0.6)",
        "plain(\"hard\", \"One sample a site\", 40, 2, 6, 0.5, 0.6, 0.6)"
      )
    ),
    tests = "recovery-multiscale"
  ),
  list(
    id = "ms-stop-rule", what = "the stopping rule leaving out the positive replicate too",
    file = "R/pk_fit_multiscale.R",
    edits = list(
      c(
        "after <- slice.index(y, 3) > rep(first, dim(y)[3])",
        "after <- slice.index(y, 3) >= rep(first, dim(y)[3])"
      )
    ),
    tests = "recovery-multiscale|pk_fit_multiscale"
  ),
  # ---- the multi-scale check that says when it does not apply (peek#21, for peek#11's model)
  list(
    id = "ms-gof-skip-never", what = "the goodness-of-fit check run where replicates stopped at a positive",
    file = "R/pk_fit_multiscale.R",
    edits = list(c("if (!multiscale_stopped(fit$data$y)) return(NULL)", "return(NULL)")),
    tests = "pk_fit_multiscale|recovery-multiscale"
  ),
  list(
    id = "ms-gof-skip-any-missing", what = "any replicate not run read as a stopping rule",
    file = "R/pk_fit_multiscale.R",
    edits = list(c("any(after) && !any(after & !is.na(y))", "anyNA(y)")),
    tests = "pk_fit_multiscale|recovery-multiscale"
  ),
  list(
    id = "ms-gof-skip-only-pure", what = "a stopping rule read only where no other replicate is missing",
    file = "R/pk_fit_multiscale.R",
    edits = list(c("any(after) && !any(after & !is.na(y))", "any(after) && identical(unname(is.na(y)), after)")),
    tests = "pk_fit_multiscale"
  ),
  list(
    id = "ms-gof-skip-none-left", what = "a stopping rule read where no sample had a replicate left to skip",
    file = "R/pk_fit_multiscale.R",
    edits = list(c("any(after) && !any(after & !is.na(y))", "!any(after & !is.na(y))")),
    tests = "pk_fit_multiscale"
  ),
  list(
    id = "ms-gof-scenario-no-stop", what = "the multi-scale stopping scenario simulated with every replicate run",
    file = "R/recovery-multiscale.R",
    edits = list(c("  if (scenario$stop) recovery_stop_multiscale(y) else y", "  y")),
    tests = "pk_fit_multiscale|recovery-multiscale"
  ),
  list(
    id = "ms-truth-site-known", what = "the truth for a site with a positive left as estimated",
    file = "R/recovery-multiscale.R",
    edits = list(
      c(
        "  at_site[rowSums(positive) > 0] <- 1\n",
        ""
      )
    ),
    tests = "recovery-multiscale"
  ),
  list(
    id = "ms-truth-sample-site", what = "the truth for an empty sample not weighted by its site's state",
    file = "R/recovery-multiscale.R",
    edits = list(
      c(
        "truth = (at_site * in_sample)[cell]",
        "truth = in_sample[cell]"
      )
    ),
    tests = "recovery-multiscale"
  ),
  list(
    id = "ms-truth-occupied", what = "a sample's drawn state read as its site's",
    file = "R/recovery-multiscale.R",
    edits = list(
      c(
        "occupied = truth$a[cell] == 1L",
        "occupied = truth$z[a$site] == 1L"
      )
    ),
    tests = "recovery-multiscale"
  ),
  list(
    id = "ms-gof-scenario-p", what = "the scenario with two values of p giving one to each site",
    file = "R/recovery-multiscale.R",
    edits = list(
      c(
        "(row(matrix(0, shape[1], shape[2])) + col(matrix(0, shape[1], shape[2]))) %% length(scenario$p) + 1",
        "row(matrix(0, shape[1], shape[2])) %% length(scenario$p) + 1"
      )
    ),
    tests = "recovery-multiscale"
  ),
  list(
    id = "ms-gof-scenario-stop", what = "the scenario that stops at a first positive running every replicate",
    file = "R/recovery-multiscale.R",
    edits = list(
      c(
        "if (scenario$stop) recovery_stop_multiscale(y) else y",
        "y"
      )
    ),
    tests = "recovery-multiscale"
  ),
  # ---- the history with replicates kept apart (peek#11), by position (peek#27)
  list(
    id = "history-array-visit", what = "replicates kept apart whatever a visit is",
    file = "R/pk_history_build.R",
    edits = list(
      c(
        "if (replicate && !identical(visit, \"visit\")) {",
        "if (FALSE) {"
      )
    ),
    tests = "pk_history_build"
  ),
  list(
    id = "history-array-no-replicate", what = "replicates kept apart where units have none",
    file = "R/pk_history_build.R",
    edits = list(
      c(
        "\n    if (anyNA(u$replicate)) {",
        "\n    if (FALSE) {"
      )
    ),
    tests = "pk_history_build"
  ),
  list(
    id = "history-array-order", what = "the array's visits and replicates ordered as text, so 10 comes before 2",
    file = "R/pk_history_build.R",
    edits = list(
      c(
        "place[i] <- match(label[i], history_order(label[i], start[i]))",
        "place[i] <- match(label[i], history_sorted(label[i]))"
      )
    ),
    tests = "pk_history_build"
  ),
  list(
    id = "history-array-sites", what = "the array's visits numbered over the survey, not within their site",
    file = "R/pk_history_build.R",
    edits = list(
      c(
        "visit <- history_places(u$visit, site, u$start)",
        "visit <- history_places(u$visit, rep(1L, nrow(u)), u$start)"
      )
    ),
    tests = "pk_history_build"
  ),
  list(
    id = "history-array-visits", what = "the array's replicates numbered within a site, not within their visit",
    file = "R/pk_history_build.R",
    edits = list(
      c(
        "replicate <- history_places(u$replicate, paste(site, visit))",
        "replicate <- history_places(u$replicate, site)"
      )
    ),
    tests = "pk_history_build"
  ),
  list(
    id = "history-array-start", what = "the array's visits placed by label, whenever they were made",
    file = "R/pk_history_build.R",
    edits = list(
      c(
        "visit <- history_places(u$visit, site, u$start)",
        "visit <- history_places(u$visit, site)"
      )
    ),
    tests = "pk_history_build"
  ),
  list(
    id = "history-array-visit-label", what = "the array's visits labelled by their place",
    file = "R/pk_history_build.R",
    edits = list(
      c(
        "visits[cell[, 1:2, drop = FALSE]] <- u$visit",
        "visits[cell[, 1:2, drop = FALSE]] <- as.character(visit)"
      )
    ),
    tests = "pk_history_build"
  ),
  list(
    id = "history-array-replicate-label", what = "the array's replicates labelled by their place",
    file = "R/pk_history_build.R",
    edits = list(
      c(
        "replicates[cell] <- u$replicate",
        "replicates[cell] <- as.character(replicate)"
      )
    ),
    tests = "pk_history_build"
  ),
  list(
    id = "history-array-unlabelled", what = "an array with no rows that lacks the two attributes of labels",
    file = "R/pk_history_build.R",
    edits = list(
      c(
        "visits = array(character(), none[1:2]), replicates = array(character(), none)",
        "visits = NULL"
      )
    ),
    tests = "pk_history_build"
  ),
  list(
    id = "history-array-empty", what = "a table with no rows giving a matrix where an array was asked for",
    file = "R/pk_history_build.R",
    edits = list(
      c(
        "return(if (replicate) history_array_empty() else matrix(integer(), 0L, 0L))",
        "return(matrix(integer(), 0L, 0L))"
      )
    ),
    tests = "pk_history_build"
  ),
  # ---- a check that says when it does not apply (peek#21)
  list(
    id = "gof-skip-never", what = "the goodness-of-fit check run where visits stopped at a detection",
    file = "R/pk_fit_occupancy.R",
    edits = list(c("if (!occupancy_stopped(fit$data$y)) return(NULL)", "return(NULL)")),
    tests = "pk_diag_gof|recovery-occupancy"
  ),
  list(
    id = "gof-skip-any-missing", what = "any missing visit read as a stopping rule", file = "R/pk_fit_occupancy.R",
    edits = list(c("any(after) && !any(after & !is.na(y))", "anyNA(y)")), tests = "pk_diag_gof|recovery-occupancy"
  ),
  list(
    id = "gof-skip-only-pure", what = "a stopping rule read only where no other visit is missing",
    file = "R/pk_fit_occupancy.R",
    edits = list(c("any(after) && !any(after & !is.na(y))", "any(after) && identical(unname(is.na(y)), after)")),
    tests = "pk_diag_gof"
  ),
  list(
    id = "gof-skip-none-left", what = "a stopping rule read where no site had an occasion left to skip",
    file = "R/pk_fit_occupancy.R",
    edits = list(c("any(after) && !any(after & !is.na(y))", "!any(after & !is.na(y))")), tests = "pk_diag_gof"
  ),
  list(
    id = "gof-skip-default", what = "a model with no reason of its own told its check does not apply",
    file = "R/pk_diag_gof.R",
    edits = list(c(
      "gof_skip.default <- function(fit) {\n  NULL\n}", "gof_skip.default <- function(fit) {\n  \"never\"\n}"
    )),
    tests = "pk_diag_gof"
  ),
  list(
    id = "gof-scenario-no-stop", what = "the stopping scenario simulated with every visit made",
    file = "R/recovery-occupancy.R",
    edits = list(c("if (scenario$stop) y[occupancy_after_detection(y)] <- NA_integer_", "if (FALSE) y <- y")),
    tests = "pk_diag_gof|recovery-occupancy"
  ),
  # ---- the machine a logged run records (peek#35). Any edit to R/recovery.R moves the code
  # digest, so the first row is read by its `red:` lines, which must name the two tests it is for.
  list(
    id = "machine-no-cpu", what = "the machine recorded without its CPU", file = "R/recovery.R",
    edits = list(c("    cpu = machine_cpu(),\n", "")),
    tests = "recovery$|recovery-bundle"
  ),
  list(
    id = "machine-host", what = "a field of the machine holding the host's name", file = "R/recovery.R",
    edits = list(c("os = said(utils::osVersion),", "os = Sys.info()[[\"nodename\"]],")),
    tests = "recovery$"
  ),
  list(
    id = "machine-blas-whole", what = "the BLAS's path recorded whole when it is under the home directory",
    file = "R/recovery.R",
    edits = list(c("blas = home_tilde(said(extSoftVersion()[[\"BLAS\"]]), home),",
                   "blas = said(extSoftVersion()[[\"BLAS\"]]),")),
    tests = "recovery$"
  ),
  list(
    id = "home-neighbour", what = "a directory whose name starts as the home directory's read as under it",
    file = "R/recovery.R",
    edits = list(c("startsWith(path, paste0(home, \"/\"))", "startsWith(path, home)")),
    tests = "recovery$"
  ),
  # ---- removal (peek#12): the simulator
  list(
    id = "rem-sim-not-removed", what = "fish caught on a pass left in for the next", file = "R/pk_sim_removal.R",
    edits = list(c("left <- left - y[, j]", "left <- left")),
    tests = "pk_sim_removal|recovery-removal"
  ),
  list(
    id = "rem-sim-first-p", what = "every pass drawn with the first pass's p", file = "R/pk_sim_removal.R",
    edits = list(c("y[, j] <- stats::rbinom(n_site, left, p[j])", "y[, j] <- stats::rbinom(n_site, left, p[1])")),
    tests = "pk_sim_removal"
  ),
  list(
    id = "rem-sim-one-n", what = "the first site's N given to every site", file = "R/pk_sim_removal.R",
    edits = list(c(
      "n_fish <- rep_len(as.integer(round(n_fish)), n_site)",
      "n_fish <- rep_len(as.integer(round(n_fish[1])), n_site)"
    )),
    tests = "pk_sim_removal"
  ),
  # ---- removal: the likelihood and the fit
  list(
    id = "rem-nll-unconditioned", what = "the catches not conditioned on each site's total",
    file = "R/pk_fit_removal.R",
    edits = list(c("-(sum(y) * (log_p - log_caught) + ", "-(sum(y) * log_p + ")),
    tests = "pk_fit_removal|recovery-removal"
  ),
  list(
    id = "rem-nll-pass-index", what = "the pass counted from 1, not 0, in the likelihood",
    file = "R/pk_fit_removal.R",
    edits = list(c("sum(y %*% (seq_len(k) - 1)) * log_q)", "sum(y %*% seq_len(k)) * log_q)")),
    tests = "pk_fit_removal|recovery-removal"
  ),
  list(
    id = "rem-score-term", what = "the score's term for the fish caught written without K",
    file = "R/pk_fit_removal.R",
    edits = list(c("-(sum(y) * (q - k * p * share)", "-(sum(y) * (q - p * share)")),
    tests = "pk_fit_removal"
  ),
  list(
    id = "rem-search-narrow", what = "p searched only between 0.12 and 0.88", file = "R/pk_fit_removal.R",
    edits = list(c("stats::optimize(removal_nll, c(-20, 20)", "stats::optimize(removal_nll, c(-2, 2)")),
    tests = "pk_fit_removal|recovery-removal"
  ),
  list(
    id = "rem-n-over-p", what = "abundance as the catch over p, not over the chance of being caught",
    file = "R/pk_fit_removal.R",
    edits = list(c("n_hat <- total / caught", "n_hat <- total / p")),
    tests = "pk_fit_removal|recovery-removal"
  ),
  list(
    id = "rem-se-without-p", what = "abundance's standard error without p's uncertainty", file = "R/pk_fit_removal.R",
    edits = list(c(" + (total / caught^2)^2 * d_caught^2 * se_b^2", "")),
    tests = "pk_fit_removal"
  ),
  list(
    id = "rem-se-without-missed", what = "abundance's standard error without the fish missed",
    file = "R/pk_fit_removal.R",
    edits = list(c("var_n <- total * missed_share / caught^2 + ", "var_n <- ")),
    tests = "pk_fit_removal|recovery-removal"
  ),
  list(
    id = "rem-interval-continuous", what = "abundance's interval not widened to whole fish",
    file = "R/pk_fit_removal.R",
    edits = list(
      c("lower <- floor(total + missed / spread)", "lower <- total + missed / spread"),
      c("upper <- ceiling(total + missed * spread)", "upper <- total + missed * spread")
    ),
    tests = "pk_fit_removal|recovery-removal"
  ),
  list(
    id = "rem-interval-on-n", what = "abundance's interval taken on N, not on the fish missed",
    file = "R/pk_fit_removal.R",
    edits = list(
      c("lower <- floor(total + missed / spread)", "lower <- floor(n_hat - z * se_n)"),
      c("upper <- ceiling(total + missed * spread)", "upper <- ceiling(n_hat + z * se_n)")
    ),
    tests = "pk_fit_removal"
  ),
  list(
    id = "rem-zero-interval", what = "a site with no catch given an interval", file = "R/pk_fit_removal.R",
    edits = list(c("abundance <- no_interval(abundance, !is.finite(spread))", "abundance$se[!is.finite(spread)] <- 0")),
    tests = "pk_fit_removal"
  ),
  list(
    id = "rem-interval-first-order", what = "the log scale's spread taken by a first-order step, unbounded",
    file = "R/pk_fit_removal.R",
    edits = list(c("spread <- exp(z * sqrt(log(1 + se_n^2 / missed^2)))", "spread <- exp(z * se_n / missed)")),
    tests = "pk_fit_removal"
  ),
  list(
    id = "rem-missed-cancelled", what = "the fish missed taken as N less the catch, which cancels at a high p",
    file = "R/pk_fit_removal.R",
    edits = list(c("missed <- total * missed_share / caught", "missed <- n_hat - total")),
    tests = "pk_fit_removal"
  ),
  list(
    id = "rem-level-fixed", what = "abundance's interval always at 95%", file = "R/pk_fit_removal.R",
    edits = list(c(
      "  z <- stats::qnorm(1 - (1 - level) / 2)\n  # log(N - T)",
      "  z <- stats::qnorm(0.975)\n  # log(N - T)"
    )),
    tests = "pk_fit_removal"
  ),
  list(
    id = "rem-loglik-kernel", what = "the log-likelihood without its multinomial coefficients",
    file = "R/pk_fit_removal.R",
    edits = list(c("loglik <- sum(lgamma(total + 1)) - sum(lgamma(y + 1)) - removal_nll(b, y)",
                   "loglik <- -removal_nll(b, y)")),
    tests = "pk_fit_removal"
  ),
  list(
    id = "rem-aic", what = "AIC counting two parameters", file = "R/pk_fit_removal.R",
    edits = list(c("aic = -2 * loglik + 2,", "aic = -2 * loglik + 4,")),
    tests = "pk_fit_removal"
  ),
  list(
    id = "rem-na-let-through", what = "a missing catch not named as missing", file = "R/pk_fit_removal.R",
    edits = list(c(
      "  if (anyNA(y)) {\n    chk::abort_chk(\"`y` has a missing catch",
      "  if (FALSE) {\n    chk::abort_chk(\"`y` has a missing catch"
    )),
    tests = "pk_fit_removal"
  ),
  list(
    id = "rem-one-pass", what = "one pass let through", file = "R/pk_fit_removal.R",
    edits = list(c("if (ncol(y) < 2)", "if (ncol(y) < 1)")),
    tests = "pk_fit_removal"
  ),
  list(
    id = "rem-not-whole", what = "a catch that is not a whole number let through", file = "R/pk_fit_removal.R",
    edits = list(c(" || any(abs(y - round(y)) > 1e-8)", "")),
    tests = "pk_fit_removal"
  ),
  list(
    id = "rem-predict-design", what = "p's design read at a mean of 0, so predict() gives one half",
    file = "R/pk_fit_removal.R",
    edits = list(c("design$x_mean <- colMeans(design$x)", "design$x_mean <- 0 * colMeans(design$x)")),
    tests = "pk_fit_removal"
  ),
  list(
    id = "rem-sim-truth-p", what = "the truth carrying only the first pass's p", file = "R/pk_sim_removal.R",
    edits = list(c("attr(y, \"truth\") <- list(N = n_fish, p = p)", "attr(y, \"truth\") <- list(N = n_fish, p = p[1])")),
    tests = "pk_sim_removal"
  ),
  # ---- removal: the checks
  list(
    id = "rem-declines-middle", what = "the mean pass held against K / 2, not the middle pass",
    file = "R/pk_fit_removal.R",
    edits = list(c("middle <- (k + 1) / 2", "middle <- k / 2")),
    tests = "pk_fit_removal|recovery-removal"
  ),
  list(
    id = "rem-declines-equal", what = "a mean pass at the middle read as a catch that fell",
    file = "R/pk_fit_removal.R",
    edits = list(c("!is.na(mean_pass) && mean_pass < middle", "!is.na(mean_pass) && mean_pass <= middle")),
    tests = "pk_fit_removal"
  ),
  list(
    id = "rem-catch-none", what = "a survey that caught nothing passing the sample check", file = "R/pk_fit_removal.R",
    edits = list(c("diagnostics_row(\"sites_with_catch\", caught, 1, caught >= 1)",
                   "diagnostics_row(\"sites_with_catch\", caught, 1, caught >= 0)")),
    tests = "pk_fit_removal"
  ),
  list(
    id = "rem-note-flat", what = "a site whose last pass caught as many as its first not counted as flat",
    file = "R/pk_fit_removal.R",
    edits = list(c("flat <- sum(total > 0 & y[, k] >= y[, 1])", "flat <- sum(total > 0 & y[, k] > y[, 1])")),
    tests = "pk_fit_removal"
  ),
  list(
    id = "rem-chisq-expected", what = "the expected catch not scaled to the catch on the passes",
    file = "R/pk_fit_removal.R",
    edits = list(c("expected <- sum(y) * pi / sum(pi)", "expected <- sum(y) * pi")),
    tests = "pk_fit_removal|recovery-removal"
  ),
  list(
    id = "rem-gof-never-skipped", what = "the check run where the catch did not fall", file = "R/pk_fit_removal.R",
    edits = list(c("if (!sum(y) || removal_mean_pass(y) >= (ncol(y) + 1) / 2) {", "if (FALSE) {")),
    tests = "pk_fit_removal"
  ),
  list(
    id = "rem-gof-two-passes", what = "the pooled check run at two passes, where the fit matches the catch exactly",
    file = "R/pk_fit_removal.R",
    edits = list(c(
      paste0(
        "  if (ncol(y) == 2) {\n",
        "    return(c(gof = \"with two passes, where the catch fell, ",
        "the model fits the catch on each pass exactly\"))\n",
        "  }\n"
      ),
      ""
    )),
    tests = "pk_fit_removal"
  ),
  list(
    id = "rem-gof-passes-first",
    what = "the passes read before the catch, so a two-pass catch that rose is told its fit is exact (#98)",
    file = "R/pk_fit_removal.R",
    edits = list(c(
      paste0(
        "  if (!sum(y) || removal_mean_pass(y) >= (ncol(y) + 1) / 2) {\n",
        "    return(\"the catch did not fall from pass to pass, so there is no fitted abundance to simulate from\")\n",
        "  }\n"
      ),
      paste0(
        "  if (ncol(y) == 2) {\n",
        "    return(c(gof = \"with two passes, where the catch fell, ",
        "the model fits the catch on each pass exactly\"))\n",
        "  }\n",
        "  if (!sum(y) || removal_mean_pass(y) >= (ncol(y) + 1) / 2) {\n",
        "    return(\"the catch did not fall from pass to pass, so there is no fitted abundance to simulate from\")\n",
        "  }\n"
      )
    )),
    tests = "pk_fit_removal"
  ),
  list(
    id = "rem-gof-past-integers", what = "the check run where a fitted abundance is past the integer range",
    file = "R/pk_fit_removal.R",
    edits = list(c("if (any(round(fit$fitted$N) > .Machine$integer.max)) {", "if (FALSE) {")),
    tests = "pk_fit_removal"
  ),
  list(
    id = "rem-gof-sim-p", what = "a simulated survey drawn at p 0.5, not the fitted p", file = "R/pk_fit_removal.R",
    edits = list(c("n_fish = round(fit$fitted$N), p = fit$fitted$p)", "n_fish = round(fit$fitted$N), p = 0.5)")),
    tests = "pk_fit_removal"
  ),
  list(
    id = "rem-gof-refit-kept", what = "the refit returning the data's fit", file = "R/pk_fit_removal.R",
    edits = list(c("  removal_core(y, fit$level)$fitted\n", "  fit$fitted\n")),
    tests = "pk_fit_removal"
  ),
  # ---- removal's optimiser row, not run (peek#95)
  list(
    id = "rem-optimiser-code",
    what = "removal's code written as 0 again, so the optimiser row passes on reading nothing",
    file = "R/pk_fit_removal.R",
    edits = list(c(
      "      not_run = c(optimiser = \"stats::optimize() returns no convergence code\"),\n",
      "      code = 0L,\n"
    )),
    tests = "pk_fit_removal"
  ),
  list(
    id = "rem-optimiser-code-diag", what = "removal's code written as 0 again, for the convergence check's tests",
    file = "R/pk_fit_removal.R",
    edits = list(c(
      "      not_run = c(optimiser = \"stats::optimize() returns no convergence code\"),\n",
      "      code = 0L,\n"
    )),
    tests = "pk_diag_convergence"
  ),
  list(
    id = "rem-optimiser-reason", what = "removal's reason dropped, so its optimiser row fails",
    file = "R/pk_fit_removal.R",
    edits = list(c(
      "      not_run = c(optimiser = \"stats::optimize() returns no convergence code\"),\n",
      "      not_run = character(),\n"
    )),
    tests = "pk_fit_removal"
  ),
  list(
    id = "conv-not-run-ignored", what = "a check named not run read as any other",
    file = "R/pk_diag_convergence.R",
    edits = list(c(
      "  not_run <- function(check) check %in% names(conv$not_run)\n",
      "  not_run <- function(check) FALSE\n"
    )),
    tests = "pk_diag_convergence"
  ),
  list(
    id = "conv-not-run-warnings", what = "the search's warnings dropped from a row not run",
    file = "R/pk_diag_convergence.R",
    edits = list(c("why(\"optimiser\", note)", "why(\"optimiser\")")),
    tests = "pk_diag_convergence"
  ),
  # ---- the pieces removal added to every model's code (peek#12)
  list(
    id = "boundary-reads-counts", what = "the boundary check reading abundance as a probability",
    file = "R/pk_diag_boundary.R",
    edits = list(c("probability <- fit$estimates[fit$estimates$parameter %in% names(fit$designs), , drop = FALSE]",
                   "probability <- fit$estimates")),
    tests = "pk_fit_removal"
  ),
  list(
    id = "boundary-derived-kept", what = "abundance keeping its interval when p is flagged", file = "R/fit-object.R",
    edits = list(c(" | (derived & length(flagged) > 0)", "")),
    tests = "pk_fit_removal"
  ),
  list(
    id = "bar-count-absolute", what = "a count held to the probability's 0.02, not its own 5%", file = "R/recovery.R",
    edits = list(c("limit[counted] <- count", "limit[counted] <- bar[[\"bias\"]]")),
    tests = "recovery$"
  ),
  list(
    id = "bar-count-in-units", what = "a count's bias held in fish, not as a share of its truth", file = "R/recovery.R",
    edits = list(c("off[counted] <- abs(summary$bias[counted]) / summary$truth[counted]",
                   "off[counted] <- abs(summary$bias[counted])")),
    tests = "recovery$|recovery-removal"
  ),
  list(
    id = "mcse-per-row", what = "Monte Carlo error over every row, not over surveys", file = "R/recovery.R",
    edits = list(c("mcse = stats::sd(by_survey) / sqrt(length(by_survey)),", "mcse = stats::sd(err) / sqrt(nrow(x)),")),
    tests = "recovery$"
  ),
  list(
    id = "scale-default-count", what = "a target with no scale read as a count", file = "R/recovery.R",
    edits = list(c("est$scale <- \"probability\"", "est$scale <- \"count\"")),
    tests = "recovery$"
  ),
  # ---- removal: the designs
  list(
    id = "rem-design-floor", what = "the floor design back at the gate's N 20, under the papers' floor",
    file = "R/recovery-removal.R",
    edits = list(c("floor = plain(\"standard\", \"At the rule's floor\", 30, 3, 40, 0.4)",
                   "floor = plain(\"standard\", \"At the rule's floor\", 30, 3, 20, 0.4)")),
    tests = "recovery-removal"
  ),
  list(
    id = "rem-rule-catch", what = "the catch floor not read", file = "R/recovery-removal.R",
    edits = list(c("catch = facts$N * mean(caught) >= rule[[\"catch\"]],", "catch = TRUE,")),
    tests = "recovery-removal"
  ),
  list(
    id = "rem-rule-one-p", what = "a p that falls by pass read as one p", file = "R/recovery-removal.R",
    edits = list(c(
      "p = length(p) == 1 && p >= rule[[\"p_low\"]] && p <= rule[[\"p_high\"]]",
      "p = all(p >= rule[[\"p_low\"]] & p <= rule[[\"p_high\"]])"
    )),
    tests = "recovery-removal"
  ),
  list(
    id = "rem-design-poisson", what = "the design with abundance by site given one N", file = "R/recovery-removal.R",
    edits = list(c("n <- if (poisson) stats::rpois(sites, n_fish) else n_fish", "n <- n_fish")),
    tests = "recovery-removal"
  ),
  list(
    id = "rem-design-p-truth", what = "a falling p held against its first pass", file = "R/recovery-removal.R",
    edits = list(c("truth = mean(p),", "truth = p[1],")),
    tests = "recovery-removal"
  ),
  list(
    id = "rem-gof-groups", what = "the sites' two p's not given to the sites", file = "R/recovery-removal.R",
    edits = list(c("pk_sim_removal(each, scenario$passes, n_fish = scenario$N, p = p)",
                   "pk_sim_removal(each, scenario$passes, n_fish = scenario$N, p = scenario$p)")),
    tests = "recovery-removal"
  ),
  # ---- removal: capture that differs among sites, and the rule that reads it (#96)
  list(
    id = "rem-differs-facts-p",
    what = "p that differs among sites given the goodness-of-fit scenario's unused p as a fact",
    file = "R/recovery-removal.R",
    edits = list(c(
      "recovery_gof_removal()$p_differs[c(\"sites\", \"passes\", \"N\", \"p_sites\")]",
      "recovery_gof_removal()$p_differs[c(\"sites\", \"passes\", \"N\", \"p\", \"p_sites\")]"
    )),
    tests = "recovery-removal"
  ),
  list(
    id = "rem-rule-groups-unread", what = "the rule reading p alone, not each group of sites' p",
    file = "R/recovery-removal.R",
    edits = list(c(
      "groups <- if (is.null(facts$p_sites)) list(facts$p) else as.list(facts$p_sites)",
      "groups <- list(facts$p)"
    )),
    tests = "recovery-removal"
  ),
  list(
    id = "rem-rule-catch-first-group",
    what = "the expected catch read from the first group of sites, not averaged over the sites",
    file = "R/recovery-removal.R",
    edits = list(c(
      "catch = facts$N * mean(caught) >= rule[[\"catch\"]]",
      "catch = facts$N * caught[1] >= rule[[\"catch\"]]"
    )),
    tests = "recovery-removal"
  ),
  list(
    id = "rem-differs-halves", what = "the sites' abundance labelled by half in turn, not half and half",
    file = "R/recovery-removal.R",
    edits = list(c(
      "rep(format(facts$p_sites, trim = TRUE), each = half)",
      "rep(format(facts$p_sites, trim = TRUE), length.out = facts$sites)"
    )),
    tests = "recovery-removal"
  ),
  list(
    id = "rem-differs-p-truth", what = "p that differs among sites held against the first half's p, not their mean",
    file = "R/recovery-removal.R",
    edits = list(c("truth = mean(facts$p_sites), est[1,", "truth = facts$p_sites[1], est[1,")),
    tests = "recovery-removal"
  ),
  list(
    id = "rem-verdict-bias-limit", what = "the rule reading a half's bias against twice the bar for a count",
    file = "R/recovery-removal.R",
    edits = list(c(
      "miss = c(off > count, h$coverage < bar[[\"coverage\"]])",
      "miss = c(off > 2 * count, h$coverage < bar[[\"coverage\"]])"
    )),
    tests = "recovery-removal"
  ),
  list(
    id = "rem-verdict-coverage-limit", what = "the rule never reading a half's coverage as a miss",
    file = "R/recovery-removal.R",
    edits = list(c("miss = c(off > count, h$coverage < bar[[\"coverage\"]])", "miss = c(off > count, FALSE)")),
    tests = "recovery-removal"
  ),
  list(
    id = "rem-verdict-margin", what = "the margin of a yes taken as the nearest miss, not the farthest",
    file = "R/recovery-removal.R",
    edits = list(c(
      "margin = if (worth) max(numbers$distance[numbers$miss])",
      "margin = if (worth) min(numbers$distance[numbers$miss])"
    )),
    tests = "recovery-removal"
  ),
  list(
    id = "rem-verdict-surveys", what = "coverage's error read on every survey asked for, not the fits that ran",
    file = "R/recovery-removal.R",
    edits = list(c("surveys <- run$reps - run$errors", "surveys <- run$reps")),
    tests = "recovery-removal"
  ),
  # ---- the history counts (peek#12)
  list(
    id = "hist-count-max", what = "a pass's rows of the taxon not summed", file = "R/pk_history_build.R",
    edits = list(c(
      "sums <- tapply(x$count[detected], ui[detected], sum)",
      "sums <- tapply(x$count[detected], ui[detected], max)"
    )),
    tests = "pk_history_build"
  ),
  list(
    id = "hist-count-no-count", what = "a detected row with no count let through", file = "R/pk_history_build.R",
    edits = list(c("if (anyNA(x$count[detected])) {", "if (FALSE) {")),
    tests = "pk_history_build"
  ),
  list(
    id = "hist-count-not-whole", what = "a count that is not a whole number rounded, not refused",
    file = "R/pk_history_build.R",
    edits = list(c(
      "if (any(n_caught < 0 | abs(n_caught - round(n_caught)) > 1e-8 | n_caught > .Machine$integer.max)) {",
      "if (FALSE) {"
    )),
    tests = "pk_history_build"
  ),
  list(
    id = "hist-count-sum-past-integers", what = "a pass's rows summed past the integer range let through",
    file = "R/pk_history_build.R",
    edits = list(c("if (any(sums > .Machine$integer.max)) {", "if (FALSE) {")),
    tests = "pk_history_build"
  ),
  list(
    id = "rem-sim-past-integers", what = "the simulator letting a number of fish past the integer range",
    file = "R/pk_sim_removal.R",
    edits = list(c("chk::chk_lte(n_fish, .Machine$integer.max)", "chk::chk_lt(n_fish, Inf)")),
    tests = "pk_sim_removal"
  ),
  list(
    id = "hist-count-zero", what = "a pass that caught none read as unknown", file = "R/pk_history_build.R",
    edits = list(c("ifelse(state == 1L, caught, 0))", "ifelse(state == 1L, caught, NA_real_))")),
    tests = "pk_history_build"
  ),
  list(
    id = "hist-count-any-visit", what = "counts given for a visit that is not the replicate",
    file = "R/pk_history_build.R",
    edits = list(c("if (count && (replicate || !identical(visit, \"replicate\"))) {", "if (count && replicate) {")),
    tests = "pk_history_build"
  ),
  # ---- activity overlap (peek#13): the simulator, the estimator, the shared pieces, the designs
  list(
    id = "ovl-sim-wrap", what = "a time drawn past midnight left outside 0 to 2 pi",
    file = "R/pk_sim_overlap.R",
    edits = list(c(
      "out <- out %% (2 * pi)",
      "out <- out + 0"
    )),
    tests = "pk_sim_overlap"
  ),
  list(
    id = "ovl-sim-one-side", what = "every draw put after its peak, none before",
    file = "R/pk_sim_overlap.R",
    edits = list(c(
      "ifelse(u3[keep] > 0.5, angle, -angle) + mu",
      "angle + mu"
    )),
    tests = "pk_sim_overlap"
  ),
  list(
    id = "ovl-sim-accept-all", what = "the sampler's envelope drawn from with nothing rejected",
    file = "R/pk_sim_overlap.R",
    edits = list(c(
      "keep <- k * (2 - k) - u2 > 0 | log(k / u2) + 1 - k >= 0",
      "keep <- rep(TRUE, m)"
    )),
    tests = "pk_sim_overlap"
  ),
  list(
    id = "ovl-sim-shares", what = "two peaks drawn in equal shares whatever their weights",
    file = "R/pk_sim_overlap.R",
    edits = list(c(
      "sample.int(peaks, n, replace = TRUE, prob = pattern$weight)",
      "sample.int(peaks, n, replace = TRUE)"
    )),
    tests = "pk_sim_overlap"
  ),
  list(
    id = "ovl-sim-first-kappa", what = "every peak drawn at the first peak's concentration",
    file = "R/pk_sim_overlap.R",
    edits = list(c(
      "overlap_rvm(sum(here), pattern$mu[j], pattern$kappa[j])",
      "overlap_rvm(sum(here), pattern$mu[j], pattern$kappa[1])"
    )),
    tests = "pk_sim_overlap"
  ),
  list(
    id = "ovl-truth-upper", what = "the true overlap less the whole area between the densities, not half",
    file = "R/pk_sim_overlap.R",
    edits = list(c(
      "max(0, 1 - sum(abs(f - g)) * step / 2)",
      "max(0, 1 - sum(abs(f - g)) * step)"
    )),
    tests = "pk_sim_overlap"
  ),
  list(
    id = "ovl-truth-first-peak", what = "the true overlap computed from each pattern's first peak alone",
    file = "R/pk_sim_overlap.R",
    edits = list(c(
      "for (j in seq_along(pattern$mu)) {\n    out <- out + pattern$weight[j] * overlap_dvm(x, pattern$mu[j], pattern$kappa[j])",
      "for (j in 1) {\n    out <- out + overlap_dvm(x, pattern$mu[j], pattern$kappa[j])"
    )),
    tests = "pk_sim_overlap"
  ),
  list(
    id = "ovl-truth-sharp", what = "a peak too sharp to integrate let through",
    file = "R/pk_sim_overlap.R",
    edits = list(c(
      "if (!sums_to_one(f) || !sums_to_one(g)) {",
      "if (FALSE) {"
    )),
    tests = "pk_sim_overlap"
  ),
  list(
    id = "ovl-sim-weight-sum", what = "shares that do not sum to 1 let through",
    file = "R/pk_sim_overlap.R",
    edits = list(c(
      "abs(sum(weight) - 1) > 1e-8) {",
      "FALSE) {"
    )),
    tests = "pk_sim_overlap"
  ),
  list(
    id = "ovl-sim-truth-swapped", what = "the truth's two patterns given to the wrong species",
    file = "R/pk_sim_overlap.R",
    edits = list(c(
      "attr(y, \"truth\") <- list(overlap = truth, a = a, b = b)",
      "attr(y, \"truth\") <- list(overlap = truth, a = b, b = a)"
    )),
    tests = "pk_sim_overlap"
  ),
  list(
    id = "ovl-sim-lengths", what = "species b drawn with species a's number of detections",
    file = "R/pk_sim_overlap.R",
    edits = list(c(
      "b = overlap_draw(as.integer(round(n_b)), b)",
      "b = overlap_draw(as.integer(round(n_a)), b)"
    )),
    tests = "pk_sim_overlap"
  ),
  list(
    id = "ovl-switch-count", what = "the estimator changed at 60 detections, not 50",
    file = "R/pk_fit_overlap.R",
    edits = list(c(
      "overlap_switch <- 50",
      "overlap_switch <- 60"
    )),
    tests = "pk_fit_overlap"
  ),
  list(
    id = "ovl-switch-larger", what = "the estimator chosen by the commoner species",
    file = "R/pk_fit_overlap.R",
    edits = list(c(
      "if (min(n_a, n_b) >= overlap_switch) \"delta4\" else \"delta1\"",
      "if (max(n_a, n_b) >= overlap_switch) \"delta4\" else \"delta1\""
    )),
    tests = "pk_fit_overlap"
  ),
  list(
    id = "ovl-smooth-paper", what = "estimator 4's kernel left at the paper's c",
    file = "R/pk_fit_overlap.R",
    edits = list(c(
      "overlap_smooth <- c(delta1 = 1.25, delta4 = 1.5)",
      "overlap_smooth <- c(delta1 = 1.25, delta4 = 1)"
    )),
    tests = "pk_fit_overlap|recovery-bundle"
  ),
  list(
    id = "ovl-smooth-delta1", what = "estimator 1's kernel at Taylor's rule with no c",
    file = "R/pk_fit_overlap.R",
    edits = list(c(
      "overlap_smooth <- c(delta1 = 1.25, delta4 = 1.5)",
      "overlap_smooth <- c(delta1 = 1, delta4 = 1.5)"
    )),
    tests = "pk_fit_overlap"
  ),
  list(
    id = "ovl-kappa-first", what = "the kernel's concentration from the first moment alone",
    file = "R/pk_fit_overlap.R",
    edits = list(c(
      "b = overlap_nu(length(basis$at$b), max(kappa[first + 3L]), smooth)",
      "b = overlap_nu(length(basis$at$b), kappa[4], smooth)"
    )),
    tests = "pk_fit_overlap"
  ),
  list(
    id = "ovl-taylor-power", what = "Taylor's rule raised to one half",
    file = "R/pk_fit_overlap.R",
    edits = list(c(
      "(4 * sqrt(pi) * besselI(kappa, 0, expon.scaled = TRUE)^2))^(2 / 5)",
      "(4 * sqrt(pi) * besselI(kappa, 0, expon.scaled = TRUE)^2))^(1 / 2)"
    )),
    tests = "pk_fit_overlap"
  ),
  list(
    id = "ovl-taylor-n", what = "Taylor's rule without the number of detections",
    file = "R/pk_fit_overlap.R",
    edits = list(c(
      "nu <- (3 * n * kappa^2 *",
      "nu <- (3 * kappa^2 *"
    )),
    tests = "pk_fit_overlap"
  ),
  list(
    id = "ovl-series-short", what = "the density's series cut at three terms",
    file = "R/pk_fit_overlap.R",
    edits = list(c(
      "max(3L, as.integer(ceiling(sqrt(2 * nu * 27.7))) + 2L)",
      "3L"
    )),
    tests = "pk_fit_overlap"
  ),
  list(
    id = "ovl-series-half", what = "the series' terms at half their size",
    file = "R/pk_fit_overlap.R",
    edits = list(c(
      "a[k] <- 2 * overlap_a(nu[[which]], k)",
      "a[k] <- overlap_a(nu[[which]], k)"
    )),
    tests = "pk_fit_overlap|recovery-overlap(-hard)?$"
  ),
  list(
    id = "ovl-series-sine", what = "the sine terms multiplied by the cosines of the times",
    file = "R/pk_fit_overlap.R",
    edits = list(c(
      "rbind(kernels$a$sin, kernels$b$sin) %*% basis$sin[[at]]",
      "rbind(kernels$a$sin, kernels$b$sin) %*% basis$cos[[at]]"
    )),
    tests = "pk_fit_overlap"
  ),
  list(
    id = "ovl-series-nu", what = "species b's concentration reported as species a's",
    file = "R/pk_fit_overlap.R",
    edits = list(c(
      "list(cos = a * moments[[which]]$cos, sin = a * moments[[which]]$sin, nu = nu[[which]])",
      "list(cos = a * moments[[which]]$cos, sin = a * moments[[which]]$sin, nu = nu[[1]])"
    )),
    tests = "pk_fit_overlap"
  ),
  list(
    id = "ovl-delta1-upper", what = "estimator 1 summed under the higher density",
    file = "R/pk_fit_overlap.R",
    edits = list(c(
      "sum(pmin(on_grid[\"a\", ], on_grid[\"b\", ]))",
      "sum(pmax(on_grid[\"a\", ], on_grid[\"b\", ]))"
    )),
    tests = "pk_fit_overlap"
  ),
  list(
    id = "ovl-delta4-uncapped", what = "estimator 4's ratio not capped at 1",
    file = "R/pk_fit_overlap.R",
    edits = list(c(
      "ratio[ratio > 1] <- 1",
      "ratio[ratio > 1e6] <- 1"
    )),
    tests = "pk_fit_overlap"
  ),
  list(
    id = "ovl-delta4-one-species", what = "estimator 4 read at species a's detections alone",
    file = "R/pk_fit_overlap.R",
    edits = list(c(
      "(share(weight_a, at_a[\"b\", ], at_a[\"a\", ]) + share(weight_b, at_b[\"a\", ], at_b[\"b\", ])) / 2",
      "share(weight_a, at_a[\"b\", ], at_a[\"a\", ])"
    )),
    tests = "pk_fit_overlap"
  ),
  list(
    id = "ovl-delta4-own", what = "estimator 4's ratio taken the wrong way up",
    file = "R/pk_fit_overlap.R",
    edits = list(c(
      "(share(weight_a, at_a[\"b\", ], at_a[\"a\", ]) + share(weight_b, at_b[\"a\", ], at_b[\"b\", ])) / 2",
      "(share(weight_a, at_a[\"a\", ], at_a[\"b\", ]) + share(weight_b, at_b[\"a\", ], at_b[\"b\", ])) / 2"
    )),
    tests = "pk_fit_overlap"
  ),
  list(
    id = "ovl-resample-b", what = "species b not drawn again in a resample",
    file = "R/pk_fit_overlap.R",
    edits = list(c(
      "tabulate(sample.int(n_b, n_b, replace = TRUE), n_b) / n_b, estimator",
      "even_b, estimator"
    )),
    tests = "pk_fit_overlap"
  ),
  list(
    id = "ovl-interval-unmoved", what = "the interval left at the resamples' quantiles",
    file = "R/pk_fit_overlap.R",
    edits = list(c(
      "moved = overlap_inside(c(lower = q[1], upper = q[2]) - (mean(resamples) - estimate))",
      "moved = overlap_inside(c(lower = q[1], upper = q[2]))"
    )),
    tests = "pk_fit_overlap|recovery-overlap(-hard)?$"
  ),
  list(
    id = "ovl-interval-unclipped", what = "an estimate or an interval let past 0 or 1",
    file = "R/pk_fit_overlap.R",
    edits = list(c(
      "overlap_inside <- function(x) {\n  pmin(1, pmax(0, x))",
      "overlap_inside <- function(x) {\n  x"
    )),
    tests = "pk_fit_overlap"
  ),
  list(
    id = "ovl-interval-none", what = "a fit with no resamples given an interval",
    file = "R/pk_fit_overlap.R",
    edits = list(c(
      "else c(NA_real_, NA_real_)",
      "else c(0, 1)"
    )),
    tests = "pk_fit_overlap"
  ),
  list(
    id = "ovl-interval-tail", what = "the whole of 1 - level put in each tail",
    file = "R/pk_fit_overlap.R",
    edits = list(c(
      "tail <- (1 - level) / 2",
      "tail <- (1 - level)"
    )),
    tests = "pk_fit_overlap"
  ),
  list(
    id = "ovl-interval-basic", what = "the basic interval's two ends the wrong way round",
    file = "R/pk_fit_overlap.R",
    edits = list(c(
      "basic = overlap_inside(c(lower = 2 * estimate - q[2], upper = 2 * estimate - q[1])),",
      "basic = overlap_inside(c(lower = 2 * estimate - q[1], upper = 2 * estimate - q[2])),"
    )),
    tests = "pk_fit_overlap"
  ),
  list(
    id = "ovl-interval-reported", what = "a fit reporting the percentile interval, not the one chosen",
    file = "R/pk_fit_overlap.R",
    edits = list(c(
      "overlap_interval <- \"moved\"",
      "overlap_interval <- \"percentile\""
    )),
    tests = "pk_fit_overlap|recovery-bundle"
  ),
  list(
    id = "ovl-se-other", what = "the standard error not the resamples' standard deviation",
    file = "R/pk_fit_overlap.R",
    edits = list(c(
      "se = if (nboot) stats::sd(resamples) else NA_real_",
      "se = if (nboot) stats::mad(resamples) else NA_real_"
    )),
    tests = "pk_fit_overlap"
  ),
  list(
    id = "ovl-nboot-few", what = "too few resamples for the interval's ends let through",
    file = "R/pk_fit_overlap.R",
    edits = list(c(
      "if (nboot > 0 && nboot < needed) {",
      "if (FALSE) {"
    )),
    tests = "pk_fit_overlap"
  ),
  list(
    id = "ovl-times-range", what = "times past 2 pi let through",
    file = "R/pk_fit_overlap.R",
    edits = list(c(
      "if (any(x < 0) || any(x > 2 * pi)) {",
      "if (any(x < 0)) {"
    )),
    tests = "pk_fit_overlap"
  ),
  list(
    id = "ovl-times-negative", what = "times below 0 let through",
    file = "R/pk_fit_overlap.R",
    edits = list(c(
      "if (any(x < 0) || any(x > 2 * pi)) {",
      "if (any(x > 2 * pi)) {"
    )),
    tests = "pk_fit_overlap"
  ),
  list(
    id = "ovl-times-shares", what = "shares of a day passed as radians not warned of",
    file = "R/pk_fit_overlap.R",
    edits = list(c(
      "if (all(x < 1)) {",
      "if (FALSE) {"
    )),
    tests = "pk_fit_overlap"
  ),
  list(
    id = "ovl-times-midnight", what = "2 pi not read as midnight",
    file = "R/pk_fit_overlap.R",
    edits = list(c(
      "x[x == 2 * pi] <- 0",
      "x[x == 4 * pi] <- 0"
    )),
    tests = "pk_fit_overlap"
  ),
  list(
    id = "ovl-times-two", what = "a single detection let through",
    file = "R/pk_fit_overlap.R",
    edits = list(c(
      "if (length(x) < 2) bad(",
      "if (length(x) < 1) bad("
    )),
    tests = "pk_fit_overlap"
  ),
  list(
    id = "ovl-kappa-cap", what = "a moment longer than the largest concentration gives read as none",
    file = "R/pk_fit_overlap.R",
    edits = list(c(
      "out[r >= top] <- overlap_kappa_max",
      "out[r >= top] <- 0"
    )),
    tests = "pk_fit_overlap"
  ),
  list(
    id = "ovl-kappa-rounding", what = "a moment that is only rounding read as a concentration",
    file = "R/pk_fit_overlap.R",
    edits = list(c(
      "open <- which(r > 1e-12 & r < top)",
      "open <- which(r > 0 & r < top)"
    )),
    tests = "pk_fit_overlap"
  ),
  list(
    id = "ovl-check-floor-a", what = "species a's detections check passing whatever the count",
    file = "R/pk_fit_overlap.R",
    edits = list(c(
      "diagnostics_row(\"detections_a\", n[[\"a\"]], overlap_switch, n[[\"a\"]] >= overlap_switch, note(\"a\")),",
      "diagnostics_row(\"detections_a\", n[[\"a\"]], overlap_switch, TRUE, note(\"a\")),"
    )),
    tests = "pk_fit_overlap"
  ),
  list(
    id = "ovl-check-floor", what = "species b's detections check passing whatever the count",
    file = "R/pk_fit_overlap.R",
    edits = list(c(
      "diagnostics_row(\"detections_b\", n[[\"b\"]], overlap_switch, n[[\"b\"]] >= overlap_switch, note(\"b\"))",
      "diagnostics_row(\"detections_b\", n[[\"b\"]], overlap_switch, TRUE, note(\"b\"))"
    )),
    tests = "pk_fit_overlap"
  ),
  list(
    id = "ovl-check-species", what = "species b's check counting species a's detections",
    file = "R/pk_fit_overlap.R",
    edits = list(c(
      "diagnostics_row(\"detections_b\", n[[\"b\"]], overlap_switch, n[[\"b\"]] >= overlap_switch, note(\"b\"))",
      "diagnostics_row(\"detections_b\", n[[\"a\"]], overlap_switch, n[[\"a\"]] >= overlap_switch, note(\"b\"))"
    )),
    tests = "pk_fit_overlap"
  ),
  list(
    id = "ovl-conv-searched", what = "the fit saying an optimiser converged",
    file = "R/pk_fit_overlap.R",
    edits = list(c(
      "convergence = list(none = \"the estimate is computed from the data, with no likelihood to maximise\"),",
      "convergence = list(code = 0L),"
    )),
    tests = "pk_fit_overlap"
  ),
  list(
    id = "ovl-gof-asked", what = "the goodness-of-fit row saying none was asked for",
    file = "R/pk_fit_overlap.R",
    edits = list(c(
      "fit_checked(fit, nsim = 1)",
      "fit_checked(fit, nsim = 0)"
    )),
    tests = "pk_fit_overlap"
  ),
  list(
    id = "ovl-data-kept", what = "the fit keeping species a's times for both",
    file = "R/pk_fit_overlap.R",
    edits = list(c(
      "data = list(a = a, b = b)",
      "data = list(a = a, b = a)"
    )),
    tests = "pk_fit_overlap"
  ),
  list(
    id = "conv-none-read", what = "a fit with no optimiser read as one that failed",
    file = "R/pk_diag_convergence.R",
    edits = list(c(
      "if (!is.null(conv$none)) {",
      "if (FALSE) {"
    )),
    tests = "pk_diag_convergence|pk_fit_overlap"
  ),
  list(
    id = "conv-none-reason", what = "the rows not run without the fit's reason",
    file = "R/pk_diag_convergence.R",
    edits = list(c(
      "why <- paste0(\"not run: \", conv$none)",
      "why <- \"not run\""
    )),
    tests = "pk_diag_convergence"
  ),
  list(
    id = "boundary-no-design", what = "the boundary check stopping on a fit with no design",
    file = "R/pk_diag_boundary.R",
    edits = list(c(
      "if (!nrow(probability)) return(diagnostics_empty())",
      "if (FALSE) return(diagnostics_empty())"
    )),
    tests = "pk_diag_boundary"
  ),
  list(
    id = "predict-no-design", what = "predict() on a fit with no design not saying so",
    file = "R/fit-object.R",
    edits = list(c(
      "if (!length(parameters)) {",
      "if (FALSE) {"
    )),
    tests = "fit-object"
  ),
  list(
    id = "no-gof-unnamed", what = "no model named as having no goodness-of-fit check",
    file = "R/recovery.R",
    edits = list(c(
      "recovery_no_gof <- c(\"overlap\", \"richness\")",
      "recovery_no_gof <- character()"
    )),
    tests = "recovery$"
  ),
  list(
    id = "ovl-rule-floor", what = "the rule's floor at 200 detections",
    file = "R/recovery-overlap.R",
    edits = list(c(
      "recovery_rule_overlap <- c(detections = 400,",
      "recovery_rule_overlap <- c(detections = 200,"
    )),
    tests = "recovery-overlap-designs|recovery-bundle"
  ),
  list(
    id = "ovl-rule-commoner", what = "the floor read on the commoner species",
    file = "R/recovery-overlap.R",
    edits = list(c(
      "detections = min(facts$n) >= rule[[\"detections\"]]",
      "detections = max(facts$n) >= rule[[\"detections\"]]"
    )),
    tests = "recovery-overlap-designs"
  ),
  list(
    id = "ovl-rule-top", what = "the rule with no top to its range",
    file = "R/recovery-overlap.R",
    edits = list(c(
      "truth >= rule[[\"overlap_low\"]] && truth <= rule[[\"overlap_high\"]]",
      "truth >= rule[[\"overlap_low\"]]"
    )),
    tests = "recovery-overlap-designs"
  ),
  list(
    id = "ovl-rule-bottom", what = "the rule with no bottom to its range",
    file = "R/recovery-overlap.R",
    edits = list(c(
      "truth >= rule[[\"overlap_low\"]] && truth <= rule[[\"overlap_high\"]]",
      "truth <= rule[[\"overlap_high\"]]"
    )),
    tests = "recovery-overlap-designs"
  ),
  list(
    id = "ovl-rule-peaks", what = "the rule not counting peaks",
    file = "R/recovery-overlap.R",
    edits = list(c(
      "peaks = max(length(facts$a$mu), length(facts$b$mu)) <= rule[[\"peaks\"]]",
      "peaks = TRUE"
    )),
    tests = "recovery-overlap-designs"
  ),
  list(
    id = "ovl-rule-sharp", what = "the rule not reading species a's concentration",
    file = "R/recovery-overlap.R",
    edits = list(c(
      "kappa = max(facts$a$kappa, facts$b$kappa) <= rule[[\"kappa\"]]",
      "kappa = max(facts$b$kappa) <= rule[[\"kappa\"]]"
    )),
    tests = "recovery-overlap-designs"
  ),
  list(
    id = "ovl-design-resamples", what = "the designs fitted with 100 resamples",
    file = "R/recovery-overlap.R",
    edits = list(c(
      "plain <- function(kind, label, n, a, b, resamples = 200) {",
      "plain <- function(kind, label, n, a, b, resamples = 100) {"
    )),
    tests = "recovery-overlap-designs"
  ),
  list(
    id = "ovl-design-pair", what = "the design at the top of the range given another pair",
    file = "R/recovery-overlap.R",
    edits = list(c(
      "c(400, 400), pattern$dusk_even, pattern$dusk_wide),",
      "c(400, 400), pattern$dusk_even, pattern$dusk_uneven),"
    )),
    tests = "recovery-overlap-designs"
  ),
  list(
    id = "ovl-design-truth", what = "the estimate held against itself, not the truth",
    file = "R/recovery-overlap.R",
    edits = list(c(
      "parameter = \"overlap\", truth = attr(sim, \"truth\")$overlap,",
      "parameter = \"overlap\", truth = fit$estimates$estimate,"
    )),
    tests = "recovery-overlap-designs"
  ),
  list(
    id = "ovl-design-order", what = "the two species' detections swapped in a design's survey",
    file = "R/recovery-overlap.R",
    edits = list(c(
      "simulate = function() pk_sim_overlap(n[1], n[2], a, b),",
      "simulate = function() pk_sim_overlap(n[2], n[1], a, b),"
    )),
    tests = "recovery-overlap-designs"
  ),
  list(
    id = "ovl-design-fit-resamples", what = "a design's fit ignoring its number of resamples",
    file = "R/recovery-overlap.R",
    edits = list(c(
      "fit = function(sim) pk_fit_overlap(sim$a, sim$b, nboot = resamples),",
      "fit = function(sim) pk_fit_overlap(sim$a, sim$b, nboot = 100),"
    )),
    tests = "recovery-overlap-designs"
  ),
  list(
    id = "ovl-choose-errors", what = "a cell inside the bar by its worst pair alone, with no Monte Carlo error",
    file = "R/recovery-overlap.R",
    edits = list(c(
      "inside <- table$worst + 2 * table$mcse <= bar",
      "inside <- table$worst <= bar"
    )),
    tests = "recovery-overlap-designs"
  ),
  list(
    id = "ovl-choose-larger", what = "the floor not needing the larger sizes inside",
    file = "R/recovery-overlap.R",
    edits = list(c(
      "at <- table$size >= floor",
      "at <- table$size == floor"
    )),
    tests = "recovery-overlap-designs"
  ),
  list(
    id = "ovl-choose-nearest", what = "a tie not going to the paper's c",
    file = "R/recovery-overlap.R",
    edits = list(c(
      "chosen <- near[which.min(abs(near$smooth - 1)), ]",
      "chosen <- near[which.min(near$worst), ]"
    )),
    tests = "recovery-overlap-designs"
  ),
  list(
    id = "ovl-choose-score", what = "a c scored by its best size, not its worst",
    file = "R/recovery-overlap.R",
    edits = list(c(
      "top <- which(rows)[which.max(table$worst[rows])]",
      "top <- which(rows)[which.min(table$worst[rows])]"
    )),
    tests = "recovery-overlap-designs"
  ),
  list(
    id = "ovl-choose-tie", what = "no tie among the values of c",
    file = "R/recovery-overlap.R",
    edits = list(c(
      "tied <- scores$worst <= scores$worst[best] + 2 * pmax(scores$mcse, scores$mcse[best])",
      "tied <- scores$worst <= scores$worst[best]"
    )),
    tests = "recovery-overlap-designs"
  ),
  list(
    id = "ovl-smoothing-pattern", what = "one of the smoothing run's patterns changed",
    file = "R/recovery-overlap.R",
    edits = list(c(
      "late = list(mu = overlap_hour(3), kappa = 1.5, weight = 1),",
      "late = list(mu = overlap_hour(3), kappa = 2, weight = 1),"
    )),
    tests = "recovery-overlap-designs|recovery-bundle"
  ),
  list(
    id = "ovl-smoothing-sizes", what = "the smoothing run without its largest size",
    file = "R/recovery-overlap.R",
    edits = list(c(
      "sizes = c(100, 200, 400),",
      "sizes = c(100, 200),"
    )),
    tests = "recovery-overlap-designs|recovery-bundle"
  ),
  list(
    id = "ovl-hour", what = "an hour of the day taken as a twelfth of the circle",
    file = "R/recovery-overlap.R",
    edits = list(c(
      "2 * pi * hour / 24",
      "2 * pi * hour / 12"
    )),
    tests = "recovery-overlap-designs"
  ),
  list(
    id = "ovl-interval-bar", what = "an interval kept that misses the bar on a design",
    file = "R/recovery-overlap.R",
    edits = list(c(
      "running <- lowest[lowest$coverage >= bar, , drop = FALSE]",
      "running <- lowest"
    )),
    tests = "recovery-overlap-designs"
  ),
  list(
    id = "ovl-interval-lowest", what = "an interval scored by its best design, not its worst",
    file = "R/recovery-overlap.R",
    edits = list(c(
      "low <- rows[which.min(rows$coverage), ]",
      "low <- rows[which.max(rows$coverage), ]"
    )),
    tests = "recovery-overlap-designs"
  ),
  list(
    id = "ovl-interval-tie", what = "no tie among the intervals",
    file = "R/recovery-overlap.R",
    edits = list(c(
      "tied <- running$coverage >= running$coverage[best] - 2 * pmax(running$mcse, running$mcse[best])",
      "tied <- running$coverage >= running$coverage[best]"
    )),
    tests = "recovery-overlap-designs"
  ),
  list(
    id = "ovl-interval-run", what = "the interval run with a tenth of its surveys",
    file = "R/recovery-overlap.R",
    edits = list(c(
      "reps = 2000L, seed = 20261124L,",
      "reps = 200L, seed = 20261124L,"
    )),
    tests = "recovery-overlap-designs|recovery-bundle"
  ),
  # ---- richness and coverage (peek#14): the simulator, the fit and its checks, the bar for an
  # estimate with no interval, the range rule, the spreads, the rule and the designs
  list(
    id = "rich-sim-absent", what = "a species detected at sites that do not hold it",
    file = "R/pk_sim_richness.R",
    edits = list(
      c(
        "n_species, n_site * n_visit) * at_unit",
        "n_species, n_site * n_visit)"
      )
    ),
    tests = "pk_sim_richness"
  ),
  list(
    id = "rich-sim-unit-order", what = "a site's visits scattered among the units, not together",
    file = "R/pk_sim_richness.R",
    edits = list(
      c(
        "held[, rep(seq_len(n_site), each = n_visit), drop = FALSE]",
        "held[, rep(seq_len(n_site), times = n_visit), drop = FALSE]"
      )
    ),
    tests = "pk_sim_richness"
  ),
  list(
    id = "rich-sim-presence-p", what = "presence drawn with the detection probability",
    file = "R/pk_sim_richness.R",
    edits = list(
      c(
        "stats::rbinom(n_species * n_site, 1L, psi)",
        "stats::rbinom(n_species * n_site, 1L, p)"
      )
    ),
    tests = "pk_sim_richness"
  ),
  list(
    id = "rich-sim-truth-sites", what = "the species at the sampled sites counted as the whole community",
    file = "R/pk_sim_richness.R",
    edits = list(
      c(
        "richness_sites = sum(expected > 0 & rowSums(held) > 0),",
        "richness_sites = sum(expected > 0),"
      )
    ),
    tests = "pk_sim_richness"
  ),
  list(
    id = "rich-sim-truth-community", what = "the community counting species that cannot be detected",
    file = "R/pk_sim_richness.R",
    edits = list(
      c(
        "richness = sum(expected > 0),",
        "richness = n_species,"
      )
    ),
    tests = "pk_sim_richness"
  ),
  list(
    id = "rich-sim-coverage-species", what = "the true coverage as the share of species detected, not of detections",
    file = "R/pk_sim_richness.R",
    edits = list(
      c(
        "sum(expected[detected]) / sum(expected)",
        "mean(detected)"
      )
    ),
    tests = "pk_sim_richness"
  ),
  list(
    id = "rich-sim-coverage-none", what = "a coverage of 1 where no species can be detected",
    file = "R/pk_sim_richness.R",
    edits = list(
      c(
        "/ sum(expected) else NA_real_",
        "/ sum(expected) else 1"
      )
    ),
    tests = "pk_sim_richness"
  ),
  list(
    id = "rich-sim-length", what = "a psi of the wrong length recycled without a word",
    file = "R/pk_sim_richness.R",
    edits = list(
      c(
        "if (!length(psi) %in% c(1, n_species)) {",
        "if (FALSE) {"
      )
    ),
    tests = "pk_sim_richness"
  ),
  list(
    id = "rich-sim-truth-p", what = "the truth without the detection probabilities it was drawn from",
    file = "R/pk_sim_richness.R",
    edits = list(
      c(
        "    psi = psi, p = p\n",
        "    psi = psi\n"
      )
    ),
    tests = "pk_sim_richness"
  ),
  list(
    id = "rich-sim-size", what = "a survey too large for a matrix asked of R anyway",
    file = "R/pk_sim_richness.R",
    edits = list(
      c(
        "if (n_species * n_site * n_visit > .Machine$integer.max) {",
        "if (FALSE) {"
      )
    ),
    tests = "pk_sim_richness"
  ),
  list(
    id = "rich-fit-lower-inext", what = "richness's interval starting where iNEXT's does, above the species observed",
    file = "R/pk_fit_richness.R",
    edits = list(
      c(
        "lower = as.numeric(chao[[1]]), upper = chao[[5]]",
        "lower = chao[[4]], upper = chao[[5]]"
      )
    ),
    tests = "pk_fit_richness"
  ),
  list(
    id = "rich-fit-level", what = "the level asked for not passed to iNEXT",
    file = "R/pk_fit_richness.R",
    edits = list(
      c(
        "conf = level))",
        "conf = 0.95))"
      )
    ),
    tests = "pk_fit_richness"
  ),
  list(
    id = "rich-fit-coverage-rounded", what = "coverage taken from DataInfo(), rounded to 4 decimals",
    file = "R/pk_fit_richness.R",
    edits = list(
      c(
        "estimate = at$SC[1]",
        "estimate = info$SC"
      )
    ),
    tests = "pk_fit_richness"
  ),
  list(
    id = "rich-fit-coverage-interval", what = "coverage given an interval it does not have",
    file = "R/pk_fit_richness.R",
    edits = list(
      c(
        "se = NA_real_, lower = NA_real_, upper = NA_real_)",
        "se = NA_real_, lower = 0, upper = 1)"
      )
    ),
    tests = "pk_fit_richness"
  ),
  list(
    id = "rich-fit-nan", what = "iNEXT's not-a-number standard error and upper end passed on",
    file = "R/pk_fit_richness.R",
    edits = list(
      c(
        "  if (!is.finite(richness$se) || !is.finite(richness$upper)) richness <- no_interval(richness)\n",
        ""
      )
    ),
    tests = "pk_fit_richness"
  ),
  list(
    id = "rich-fit-zero-rows", what = "a species never detected counted among those observed",
    file = "R/pk_fit_richness.R",
    edits = list(
      c(
        "incidences <- seen[seen > 0]",
        "incidences <- seen"
      )
    ),
    tests = "pk_fit_richness"
  ),
  list(
    id = "rich-fit-na", what = "a missing value in the survey not refused",
    file = "R/pk_fit_richness.R",
    edits = list(
      c(
        "if (anyNA(y)) {",
        "if (FALSE) {"
      )
    ),
    tests = "pk_fit_richness"
  ),
  list(
    id = "rich-fit-values", what = "a count above 1 in the survey not refused",
    file = "R/pk_fit_richness.R",
    edits = list(
      c(
        "  if (!all(y %in% c(0, 1))) chk::abort_chk(\"`y` must hold only 0 and 1.\")\n",
        ""
      )
    ),
    tests = "pk_fit_richness"
  ),
  list(
    id = "rich-fit-units", what = "a survey of one unit not refused",
    file = "R/pk_fit_richness.R",
    edits = list(
      c(
        "if (ncol(y) < 2)",
        "if (ncol(y) < 1)"
      )
    ),
    tests = "pk_fit_richness"
  ),
  list(
    id = "rich-fit-none", what = "a survey with no detection not refused",
    file = "R/pk_fit_richness.R",
    edits = list(
      c(
        "if (!any(y == 1)) chk::abort_chk(",
        "if (FALSE) chk::abort_chk("
      )
    ),
    tests = "pk_fit_richness"
  ),
  list(
    id = "rich-fit-backend", what = "the fit not asking whether iNEXT is installed",
    file = "R/pk_fit_richness.R",
    edits = list(
      c(
        "  check_backend(\"iNEXT\", richness_inext)\n",
        ""
      )
    ),
    tests = "pk_fit_richness"
  ),
  list(
    id = "rich-fit-backend-version", what = "the fit asking for iNEXT at any version",
    file = "R/pk_fit_richness.R",
    edits = list(
      c(
        "check_backend(\"iNEXT\", richness_inext)",
        "check_backend(\"iNEXT\")"
      )
    ),
    tests = "pk_fit_richness"
  ),
  list(
    id = "rich-fit-inext-floor", what = "the oldest iNEXT the fit takes not the one DESCRIPTION asks for",
    file = "R/pk_fit_richness.R",
    edits = list(
      c(
        "richness_inext <- \"3.0.0\"",
        "richness_inext <- \"2.0.0\""
      )
    ),
    tests = "utils"
  ),
  list(
    id = "backend-version-unasked", what = "a wrapped package's version not asked where one is given",
    file = "R/utils.R",
    edits = list(
      c(
        "if (!is.null(version) && utils::packageVersion(package) < version) {",
        "if (FALSE) {"
      )
    ),
    tests = "utils"
  ),
  list(
    id = "rich-fit-transposed", what = "the species counted as the units",
    file = "R/pk_fit_richness.R",
    edits = list(
      c(
        "freq <- as.numeric(c(ncol(y), unname(incidences)))",
        "freq <- as.numeric(c(nrow(y), unname(incidences)))"
      )
    ),
    tests = "pk_fit_richness"
  ),
  list(
    id = "rich-fit-n-units", what = "the fit reporting its species as its units",
    file = "R/pk_fit_richness.R",
    edits = list(
      c(
        "units = ncol(y), incidences = sum(core$fitted$incidences)",
        "units = nrow(y), incidences = sum(core$fitted$incidences)"
      )
    ),
    tests = "pk_fit_richness"
  ),
  list(
    id = "rich-fit-once-twice", what = "the species seen once and seen twice swapped",
    file = "R/pk_fit_richness.R",
    edits = list(
      c(
        "once = as.integer(info$Q1), twice = as.integer(info$Q2)",
        "once = as.integer(info$Q2), twice = as.integer(info$Q1)"
      )
    ),
    tests = "pk_fit_richness"
  ),
  list(
    id = "rich-fit-dimnames", what = "the species' names dropped from the data as fitted",
    file = "R/pk_fit_richness.R",
    edits = list(
      c(
        "matrix(as.integer(y), nrow(y), ncol(y), dimnames = dimnames(y))",
        "matrix(as.integer(y), nrow(y), ncol(y))"
      )
    ),
    tests = "pk_fit_richness"
  ),
  list(
    id = "rich-check-floor", what = "the coverage floor at 0.5",
    file = "R/pk_fit_richness.R",
    edits = list(
      c(
        "richness_floor <- c(coverage = 0.9, seen_twice = 1)",
        "richness_floor <- c(coverage = 0.5, seen_twice = 1)"
      )
    ),
    tests = "pk_fit_richness"
  ),
  list(
    id = "rich-check-coverage-flipped", what = "the coverage check failing above its floor",
    file = "R/pk_fit_richness.R",
    edits = list(
      c(
        "complete <- coverage >= floor[[\"coverage\"]]",
        "complete <- coverage <= floor[[\"coverage\"]]"
      )
    ),
    tests = "pk_fit_richness"
  ),
  list(
    id = "rich-check-finished", what = "a survey with nothing left to find flagged for no species seen twice",
    file = "R/pk_fit_richness.R",
    edits = list(
      c(
        "rests <- twice >= floor[[\"seen_twice\"]] || once < 2",
        "rests <- twice >= floor[[\"seen_twice\"]]"
      )
    ),
    tests = "pk_fit_richness"
  ),
  list(
    id = "rich-check-never", what = "the check on the species seen twice never failing",
    file = "R/pk_fit_richness.R",
    edits = list(
      c(
        "rests <- twice >= floor[[\"seen_twice\"]] || once < 2",
        "rests <- TRUE"
      )
    ),
    tests = "pk_fit_richness"
  ),
  list(
    id = "rich-check-two-once", what = "two species seen once and none twice let through",
    file = "R/pk_fit_richness.R",
    edits = list(
      c(
        "|| once < 2",
        "|| once < 3"
      )
    ),
    tests = "pk_fit_richness"
  ),
  list(
    id = "rich-gof-skip", what = "the goodness-of-fit check given no reason not to run",
    file = "R/pk_fit_richness.R",
    edits = list(
      c(
        "\"the estimate fits no detection probability to any species, so there is no survey to simulate\"",
        "NULL"
      )
    ),
    tests = "pk_fit_richness"
  ),
  list(
    id = "point-held-to-coverage", what = "an estimate with no interval held to a coverage it cannot have",
    file = "R/recovery.R",
    edits = list(
      c(
        "  ok[point] <- (off <= limit)[point]\n",
        ""
      )
    ),
    tests = "recovery$"
  ),
  list(
    id = "point-any-bias", what = "an estimate with no interval let through whatever its bias",
    file = "R/recovery.R",
    edits = list(
      c(
        "ok[point] <- (off <= limit)[point]",
        "ok[point] <- TRUE"
      )
    ),
    tests = "recovery$"
  ),
  list(
    id = "scale-unknown", what = "a scale the bar does not know read as a probability",
    file = "R/recovery.R",
    edits = list(
      c(
        "if (length(unknown)) {",
        "if (FALSE) {"
      )
    ),
    tests = "recovery$"
  ),
  list(
    id = "rich-no-gof", what = "richness not named as having no goodness-of-fit check",
    file = "R/recovery.R",
    edits = list(
      c(
        "recovery_no_gof <- c(\"overlap\", \"richness\")",
        "recovery_no_gof <- \"overlap\""
      )
    ),
    tests = "recovery$"
  ),
  list(
    id = "rich-range-off-margin", what = "a size let in with no Monte Carlo errors to spare on richness's mean",
    file = "R/recovery-richness.R",
    edits = list(
      c(
        "table$off + 2 * table$off_mcse <= count",
        "table$off <= count"
      )
    ),
    tests = "recovery-richness-designs"
  ),
  list(
    id = "rich-range-cover-margin", what = "a size let in with no errors to spare on the interval",
    file = "R/recovery-richness.R",
    edits = list(
      c(
        "table$cover - 2 * table$cover_mcse >= bar[[\"coverage\"]]",
        "table$cover >= bar[[\"coverage\"]]"
      )
    ),
    tests = "recovery-richness-designs"
  ),
  list(
    id = "rich-range-gap", what = "the range chosen without reading the coverage estimate",
    file = "R/recovery-richness.R",
    edits = list(
      c(
        " &\n    table$gap + 2 * table$gap_mcse <= bar[[\"bias\"]]",
        ""
      )
    ),
    tests = "recovery-richness-designs"
  ),
  list(
    id = "rich-range-gap-margin", what = "a size let in with no errors to spare on the coverage estimate",
    file = "R/recovery-richness.R",
    edits = list(
      c(
        "table$gap + 2 * table$gap_mcse <= bar[[\"bias\"]]",
        "table$gap <= bar[[\"bias\"]]"
      )
    ),
    tests = "recovery-richness-designs"
  ),
  list(
    id = "rich-range-na", what = "a cell with no number counted as inside",
    file = "R/recovery-richness.R",
    edits = list(
      c(
        "!is.na(ok) & ok",
        "is.na(ok) | ok"
      )
    ),
    tests = "recovery-richness-designs"
  ),
  list(
    id = "rich-range-any-size", what = "the floor at the smallest size inside, whatever the larger ones do",
    file = "R/recovery-richness.R",
    edits = list(
      c(
        "held <- rev(cumprod(rev(rows$inside))) == 1",
        "held <- rows$inside"
      )
    ),
    tests = "recovery-richness-designs"
  ),
  list(
    id = "rich-range-all-spreads", what = "every spread choosing, not the one named",
    file = "R/recovery-richness.R",
    edits = list(
      c(
        "rows <- table[table$spread == chooses, , drop = FALSE]",
        "rows <- table"
      )
    ),
    tests = "recovery-richness-designs"
  ),
  list(
    id = "rich-range-order", what = "the sizes read in the order the table has them",
    file = "R/recovery-richness.R",
    edits = list(
      c(
        "  rows <- rows[order(rows$size), , drop = FALSE]\n",
        ""
      )
    ),
    tests = "recovery-richness-designs"
  ),
  list(
    id = "rich-range-ceiling", what = "a range with no ceiling",
    file = "R/recovery-richness.R",
    edits = list(
      c(
        "ceiling = max(rows$size),",
        "ceiling = Inf,"
      )
    ),
    tests = "recovery-richness-designs"
  ),
  list(
    id = "rich-range-margin", what = "the interval's margin in the wrong quantity's errors",
    file = "R/recovery-richness.R",
    edits = list(
      c(
        "interval = (at$cover - bar[[\"coverage\"]]) / at$cover_mcse,",
        "interval = (at$cover - bar[[\"coverage\"]]) / at$off_mcse,"
      )
    ),
    tests = "recovery-richness-designs"
  ),
  list(
    id = "rich-range-chooses", what = "the second camera spread choosing",
    file = "R/recovery-richness.R",
    edits = list(
      c(
        "chooses = \"camera\",",
        "chooses = \"camera_62\","
      )
    ),
    tests = "recovery-richness-designs"
  ),
  list(
    id = "rich-range-sizes", what = "the range run without the size that set the floor",
    file = "R/recovery-richness.R",
    edits = list(
      c(
        "sizes = c(60, 100, 150, 250, 400, 600, 1000, 2000),",
        "sizes = c(60, 100, 150, 250, 600, 1000, 2000),"
      )
    ),
    tests = "recovery-richness-designs"
  ),
  list(
    id = "rich-range-theirs-resamples", what = "iNEXT's interval measured at resamples it does not draw by default",
    file = "R/recovery-richness.R",
    edits = list(c("resamples = 50L,", "resamples = 200L,")),
    tests = "recovery-richness-designs"
  ),
  list(
    id = "rich-spread-tail", what = "the camera spread's rarest share raised",
    file = "R/recovery-richness.R",
    edits = list(
      c(
        "0.005, 0.004, 0.004, 0.004, 0.002, 0.002, 0.002, 0.002, 0.002, 0.002\n  )",
        "0.005, 0.004, 0.004, 0.004, 0.002, 0.002, 0.002, 0.002, 0.002, 0.003\n  )"
      )
    ),
    tests = "recovery-richness-designs"
  ),
  list(
    id = "rich-spread-62", what = "the second spread's tail a species shorter",
    file = "R/recovery-richness.R",
    edits = list(
      c(
        "rep(0.002, 10), rep(0.001, 20)",
        "rep(0.002, 11), rep(0.001, 19)"
      )
    ),
    tests = "recovery-richness-designs"
  ),
  list(
    id = "rich-spread-many-rare", what = "many_rare with half its rare species",
    file = "R/recovery-richness.R",
    edits = list(
      c(
        "many_rare = c(camera[1:10], rep(min(camera), 20)),",
        "many_rare = c(camera[1:10], rep(min(camera), 10)),"
      )
    ),
    tests = "recovery-richness-designs"
  ),
  list(
    id = "rich-spread-split", what = "a share given whole to presence, with detection certain",
    file = "R/recovery-richness.R",
    edits = list(
      c(
        "psi = sqrt(shares), p = sqrt(shares))",
        "psi = shares, p = 1)"
      )
    ),
    tests = "recovery-richness-designs"
  ),
  list(
    id = "rich-expected-visits", what = "what a survey is expected to hold ignoring its repeat visits",
    file = "R/recovery-richness.R",
    edits = list(
      c(
        "(1 - (1 - half)^n_visit))^n_site",
        "(1 - (1 - half)))^n_site"
      )
    ),
    tests = "recovery-richness-designs"
  ),
  list(
    id = "rich-expected-sites", what = "the species expected at the sites read from the whole share",
    file = "R/recovery-richness.R",
    edits = list(
      c(
        "at_sites = sum(1 - (1 - half)^n_site)",
        "at_sites = sum(1 - (1 - shares)^n_site)"
      )
    ),
    tests = "recovery-richness-designs"
  ),
  list(
    id = "rich-expected-coverage", what = "the expected coverage as the share of species observed",
    file = "R/recovery-richness.R",
    edits = list(
      c(
        "coverage = sum(shares * found) / sum(shares),",
        "coverage = mean(found),"
      )
    ),
    tests = "recovery-richness-designs"
  ),
  list(
    id = "rich-rule-floor", what = "the rule's floor at 150 units",
    file = "R/recovery-richness.R",
    edits = list(
      c(
        "recovery_rule_richness <- c(units_low = 600,",
        "recovery_rule_richness <- c(units_low = 150,"
      )
    ),
    tests = "recovery-richness-designs"
  ),
  list(
    id = "rich-rule-ceiling", what = "the rule with no ceiling",
    file = "R/recovery-richness.R",
    edits = list(
      c(
        " && units <= rule[[\"units_high\"]]",
        ""
      )
    ),
    tests = "recovery-richness-designs"
  ),
  list(
    id = "rich-rule-units", what = "the rule counting sites, not units",
    file = "R/recovery-richness.R",
    edits = list(
      c(
        "units <- facts$sites * facts$visits",
        "units <- facts$sites"
      )
    ),
    tests = "recovery-richness-designs"
  ),
  list(
    id = "rich-rule-spread", what = "the rule letting any spread in",
    file = "R/recovery-richness.R",
    edits = list(
      c(
        "spread = identical(facts$spread, spread),",
        "spread = TRUE,"
      )
    ),
    tests = "recovery-richness-designs"
  ),
  list(
    id = "rich-rule-visits", what = "the rule letting repeat visits in",
    file = "R/recovery-richness.R",
    edits = list(
      c(
        "visits = facts$visits == rule[[\"visits\"]],",
        "visits = TRUE,"
      )
    ),
    tests = "recovery-richness-designs"
  ),
  list(
    id = "rich-design-kind", what = "a standard design re-marked hard",
    file = "R/recovery-richness.R",
    edits = list(
      c(
        "six_hundred = plain(\"standard\",",
        "six_hundred = plain(\"hard\","
      )
    ),
    tests = "recovery-richness-designs"
  ),
  list(
    id = "rich-design-spread", what = "the second survey's design given the camera spread",
    file = "R/recovery-richness.R",
    edits = list(
      c(
        "\"camera_62\", 250)",
        "\"camera\", 250)"
      )
    ),
    tests = "recovery-richness-designs"
  ),
  list(
    id = "rich-design-visits", what = "a design's survey ignoring its repeat visits",
    file = "R/recovery-richness.R",
    edits = list(
      c(
        "richness_survey(shares, n_site = sites, n_visit = visits)",
        "richness_survey(shares, n_site = sites)"
      )
    ),
    tests = "recovery-richness-designs"
  ),
  # A change to code in R/recovery-richness.R moves the richness and range bundles' code digests,
  # so with the bundle's tests this row is read by its `red:` lines, which must name "the richness
  # bundle was built from the designs, the fit and the checks as they are now".
  list(
    id = "rich-design-coverage-truth", what = "coverage held against 1, not the survey's own",
    file = "R/recovery-richness.R",
    edits = list(
      c(
        "parameter = \"coverage\", truth = truth$coverage,",
        "parameter = \"coverage\", truth = 1,"
      )
    ),
    tests = "recovery-richness-designs|recovery-bundle"
  ),
  list(
    id = "rich-design-scale-point", what = "coverage held as a probability, to an interval it does not have",
    file = "R/recovery-richness.R",
    edits = list(
      c(
        "c(\"estimate\", \"lower\", \"upper\")], scale = \"point\"",
        "c(\"estimate\", \"lower\", \"upper\")], scale = \"probability\""
      )
    ),
    tests = "recovery-richness"
  ),
  list(
    id = "rich-design-scale-count", what = "richness held as a probability, to 0.02 of a species",
    file = "R/recovery-richness.R",
    edits = list(
      c(
        "c(\"estimate\", \"lower\", \"upper\")], scale = \"count\"",
        "c(\"estimate\", \"lower\", \"upper\")], scale = \"probability\""
      )
    ),
    tests = "recovery-richness-designs"
  ),
  list(
    id = "rich-design-truth-sites", what = "richness held against the species at the sampled sites",
    file = "R/recovery-richness.R",
    edits = list(
      c(
        "parameter = \"richness\", truth = truth$richness,",
        "parameter = \"richness\", truth = truth$richness_sites,"
      )
    ),
    tests = "recovery-richness"
  ),
  list(
    id = "rich-design-fit-level", what = "a design's fit at a 50% interval",
    file = "R/recovery-richness.R",
    edits = list(
      c(
        "fit = function(sim) pk_fit_richness(sim),",
        "fit = function(sim) pk_fit_richness(sim, level = 0.5),"
      )
    ),
    tests = "recovery-richness$"
  ),
  # ---- the detection-record table's check (peek#2). Each guard is one `say()` or `units()`:
  # switched off, the defect it names is let through.
  list(
    id = "rec-not-frame", what = "something that is not a data frame let in", file = "R/pk_records_check.R",
    edits = list(c("if (!is.data.frame(x)) chk::abort_chk(", "if (FALSE) chk::abort_chk(")),
    tests = "pk_records_check"
  ),
  list(
    id = "rec-plain", what = "the table returned in the class it came in", file = "R/pk_records_check.R",
    edits = list(c("  x <- as.data.frame(x, stringsAsFactors = FALSE)\n", "")), tests = "pk_records_check"
  ),
  list(
    id = "rec-columns", what = "a missing column let through", file = "R/pk_records_check.R",
    edits = list(c("if (!all(present)) paste0(\"It lacks \",", "if (FALSE) paste0(\"It lacks \",")),
    tests = "pk_records_check"
  ),
  list(
    id = "rec-types", what = "a column of the wrong type let through", file = "R/pk_records_check.R",
    edits = list(c("if (any(wrong)) paste0(", "if (FALSE) paste0(")), tests = "pk_records_check"
  ),
  list(
    id = "rec-utc", what = "a time in another time zone taken as UTC", file = "R/pk_records_check.R",
    edits = list(c(" && identical(attr(v, \"tzone\"), \"UTC\")", "")), tests = "pk_records_check"
  ),
  list(
    id = "rec-first-only", what = "only the first problem reported", file = "R/pk_records_check.R",
    edits = list(c("paste0(\"* \", problems, collapse = \"\\n\")", "paste0(\"* \", problems[1])")),
    tests = "pk_records_check"
  ),
  list(
    id = "rec-order", what = "the columns left in the order they came", file = "R/pk_records_check.R",
    edits = list(c("x <- x[c(cols$name, setdiff(names(x), cols$name))]", "x <- x")), tests = "pk_records_check"
  ),
  list(
    id = "rec-integer", what = "`detected` left as it came", file = "R/pk_records_check.R",
    edits = list(c("x$detected <- as.integer(x$detected)", "x$detected <- x$detected")), tests = "pk_records_check"
  ),
  list(
    id = "rec-meaning", what = "a column's meaning changed in the code and not in research/records.md",
    file = "R/records-columns.R",
    edits = list(c("\"The dataset the unit belongs to.\",", "\"The dataset.\",")), tests = "pk_records_check"
  ),
  list(
    id = "rec-missing-key", what = "a row with no survey, site or visit let through", file = "R/pk_records_check.R",
    edits = list(c("for (col in cols$name[!cols$na_ok]) say(", "for (col in character()) say(")),
    tests = "pk_records_check"
  ),
  list(
    id = "rec-detected", what = "a `detected` that is not 0, 1 or NA let through", file = "R/pk_records_check.R",
    edits = list(c("say(sum(!x$detected %in% c(0, 1, NA)),", "say(0 * sum(!x$detected %in% c(0, 1, NA)),")),
    tests = "pk_records_check"
  ),
  list(
    id = "rec-start-end", what = "a start with no end let through", file = "R/pk_records_check.R",
    edits = list(c("say(sum(is_na(\"start\") != is_na(\"end\")),", "say(0 * sum(is_na(\"start\") != is_na(\"end\")),")),
    tests = "pk_records_check"
  ),
  list(
    id = "rec-end-before", what = "an end before its start let through", file = "R/pk_records_check.R",
    edits = list(c("say(sum(x$end < x$start, na.rm = TRUE),", "say(0 * sum(x$end < x$start, na.rm = TRUE),")),
    tests = "pk_records_check"
  ),
  list(
    id = "rec-instant", what = "a unit that began and ended at one instant refused", file = "R/pk_records_check.R",
    edits = list(c("say(sum(x$end < x$start, na.rm = TRUE),", "say(sum(x$end <= x$start, na.rm = TRUE),")),
    tests = "pk_records_check"
  ),
  list(
    id = "rec-time-undetected", what = "a time on a row that is not a detection let through",
    file = "R/pk_records_check.R",
    edits = list(c(
      "say(sum(!is_na(\"time\") & !x$detected %in% 1),",
      "say(0 * sum(!is_na(\"time\") & !x$detected %in% 1),"
    )),
    tests = "pk_records_check"
  ),
  list(
    id = "rec-time-before", what = "a detection before its unit began let through", file = "R/pk_records_check.R",
    edits = list(c("x$time < x$start | x$time > x$end", "x$time > x$end")), tests = "pk_records_check"
  ),
  list(
    id = "rec-time-after", what = "a detection after its unit ended let through", file = "R/pk_records_check.R",
    edits = list(c("x$time < x$start | x$time > x$end", "x$time < x$start")), tests = "pk_records_check"
  ),
  list(
    id = "rec-time-edge", what = "a detection on the instant its unit began or ended refused",
    file = "R/pk_records_check.R",
    edits = list(c("x$time < x$start | x$time > x$end", "x$time <= x$start | x$time >= x$end")),
    tests = "pk_records_check"
  ),
  list(
    id = "rec-effort-negative", what = "negative effort let through", file = "R/pk_records_check.R",
    edits = list(c("say(sum(x$effort < 0, na.rm = TRUE),", "say(0 * sum(x$effort < 0, na.rm = TRUE),")),
    tests = "pk_records_check"
  ),
  list(
    id = "rec-effort-unit", what = "effort with no unit let through", file = "R/pk_records_check.R",
    edits = list(c(
      "say(sum(is_na(\"effort\") != is_na(\"effort_unit\")),",
      "say(0 * sum(is_na(\"effort\") != is_na(\"effort_unit\")),"
    )),
    tests = "pk_records_check"
  ),
  list(
    id = "rec-count-negative", what = "a negative count let through", file = "R/pk_records_check.R",
    edits = list(c("say(sum(x$count < 0, na.rm = TRUE),", "say(0 * sum(x$count < 0, na.rm = TRUE),")),
    tests = "pk_records_check"
  ),
  list(
    id = "rec-count-undetected", what = "a count above zero where nothing was detected let through",
    file = "R/pk_records_check.R",
    edits = list(c(
      "say(sum(x$count > 0 & x$detected %in% 0, na.rm = TRUE),",
      "say(0 * sum(x$count > 0 & x$detected %in% 0, na.rm = TRUE),"
    )),
    tests = "pk_records_check"
  ),
  list(
    id = "rec-no-taxon-detected", what = "a detection that names no taxon let through", file = "R/pk_records_check.R",
    edits = list(c(
      "say(sum(is_na(\"taxon\") & x$detected %in% 1),",
      "say(0 * sum(is_na(\"taxon\") & x$detected %in% 1),"
    )),
    tests = "pk_records_check"
  ),
  list(
    id = "rec-unit-agree", what = "a unit whose rows disagree let through", file = "R/pk_records_check.R",
    edits = list(c(
      "units(unlist(lapply(c(\"start\", \"end\", \"effort\", \"effort_unit\"), differ)),",
      "units(character(),"
    )),
    tests = "pk_records_check"
  ),
  list(
    id = "rec-unit-start", what = "a unit whose rows disagree on start let through", file = "R/pk_records_check.R",
    edits = list(c("lapply(c(\"start\", \"end\", \"effort\", \"effort_unit\"), differ)",
                   "lapply(c(\"end\", \"effort\", \"effort_unit\"), differ)")),
    tests = "pk_records_check"
  ),
  list(
    id = "rec-unit-end", what = "a unit whose rows disagree on end let through", file = "R/pk_records_check.R",
    edits = list(c("lapply(c(\"start\", \"end\", \"effort\", \"effort_unit\"), differ)",
                   "lapply(c(\"start\", \"effort\", \"effort_unit\"), differ)")),
    tests = "pk_records_check"
  ),
  list(
    id = "rec-unit-effort", what = "a unit whose rows disagree on effort let through", file = "R/pk_records_check.R",
    edits = list(c("lapply(c(\"start\", \"end\", \"effort\", \"effort_unit\"), differ)",
                   "lapply(c(\"start\", \"end\", \"effort_unit\"), differ)")),
    tests = "pk_records_check"
  ),
  list(
    id = "rec-unit-effort-unit", what = "a unit whose rows disagree on the effort's unit let through",
    file = "R/pk_records_check.R",
    edits = list(c("lapply(c(\"start\", \"end\", \"effort\", \"effort_unit\"), differ)",
                   "lapply(c(\"start\", \"end\", \"effort\"), differ)")),
    tests = "pk_records_check"
  ),
  list(
    id = "rec-two-blank", what = "two no-taxon rows in one unit let through", file = "R/pk_records_check.R",
    edits = list(c("units(unit[blank][duplicated(unit[blank])],", "units(character(),")), tests = "pk_records_check"
  ),
  list(
    id = "rec-repeat", what = "a taxon repeated at one time let through", file = "R/pk_records_check.R",
    edits = list(c("units(unit[named][repeated],", "units(character(),")), tests = "pk_records_check"
  ),
  list(
    id = "rec-both", what = "a taxon both detected and not let through", file = "R/pk_records_check.R",
    edits = list(c(
      "both <- intersect(pair[named & x$detected %in% 1], pair[named & x$detected %in% 0])", "both <- character()"
    )),
    tests = "pk_records_check"
  ),
  list(
    id = "rec-replicate-mixed", what = "a replicate on some rows of a visit let through",
    file = "R/pk_records_check.R",
    edits = list(c("function(v) any(v) && !all(v))))", "function(v) FALSE)))")), tests = "pk_records_check"
  ),
  # ---- events (peek#2)
  list(
    id = "events-unchecked", what = "events grouped on a table that was not checked", file = "R/pk_events_group.R",
    edits = list(c("  x <- pk_records_check(x)\n", "")), tests = "pk_events_group"
  ),
  list(
    id = "events-window-any", what = "a negative window accepted", file = "R/pk_events_group.R",
    edits = list(c("  chk::chk_gte(window)\n", "")), tests = "pk_events_group"
  ),
  list(
    id = "events-empty", what = "the event column one value long on a table with no rows", file = "R/pk_events_group.R",
    edits = list(c("x$event <- rep(NA_integer_, nrow(x))", "x$event <- NA_integer_")), tests = "pk_events_group"
  ),
  list(
    id = "events-seconds", what = "the window read in seconds", file = "R/pk_events_group.R",
    edits = list(c("gap <- c(NA_real_, diff(seconds)) / 60", "gap <- c(NA_real_, diff(seconds))")),
    tests = "pk_events_group"
  ),
  list(
    id = "events-unsorted", what = "gaps taken in the order the rows came, not in time order",
    file = "R/pk_events_group.R",
    edits = list(c("taxon, seconds, method = \"radix\")", "taxon, method = \"radix\")")),
    tests = "pk_events_group"
  ),
  list(
    id = "events-any-taxon", what = "a gap taken to the previous detection of any taxon", file = "R/pk_events_group.R",
    edits = list(
      c(
        "o <- order(survey, site, taxon, seconds,",
        "o <- order(survey, site, seconds,"
      ),
      c("group <- paste(survey[o], site[o], taxon[o], sep = \"\\002\")",
        "group <- paste(survey[o], site[o], sep = \"\\002\")")
    ),
    tests = "pk_events_group"
  ),
  list(
    id = "events-by-visit", what = "events grouped within a visit, so a camera swap splits one",
    file = "R/pk_events_group.R",
    edits = list(c("group <- paste(survey[o], site[o], taxon[o], sep = \"\\002\")",
                   "group <- paste(survey[o], site[o], x$visit[det], taxon[o], sep = \"\\002\")")),
    tests = "pk_events_group"
  ),
  list(
    id = "events-any-site", what = "events grouped across sites and surveys", file = "R/pk_events_group.R",
    edits = list(c("group <- paste(survey[o], site[o], taxon[o], sep = \"\\002\")",
                   "group <- taxon[o]")),
    tests = "pk_events_group"
  ),
  list(
    id = "events-equal-gap", what = "a gap equal to the window joined", file = "R/pk_events_group.R",
    edits = list(c("is.na(gap) | gap >= window", "is.na(gap) | gap > window")), tests = "pk_events_group"
  ),
  list(
    id = "events-untimed", what = "a detection with no time joined to the one before it", file = "R/pk_events_group.R",
    edits = list(c("starts <- first | is.na(gap) | gap >= window", "starts <- first | (!is.na(gap) & gap >= window)")),
    tests = "pk_events_group"
  ),
  list(
    id = "events-not-detected", what = "a row of unknown given an event", file = "R/pk_events_group.R",
    edits = list(c("det <- which(x$detected %in% 1L)", "det <- which(!x$detected %in% 0L & !is.na(x$taxon))")),
    tests = "pk_events_group"
  ),
  list(
    id = "events-misplaced", what = "event numbers written to rows in the wrong order", file = "R/pk_events_group.R",
    edits = list(c("  det <- det[o]\n", "")), tests = "pk_events_group"
  ),
  # ---- effort (peek#2)
  list(
    id = "effort-unchecked", what = "effort tallied on a table that was not checked", file = "R/pk_effort_tally.R",
    edits = list(c("  x <- pk_records_check(x)\n", "")), tests = "pk_effort_tally"
  ),
  list(
    id = "effort-by-any", what = "any `by` accepted", file = "R/pk_effort_tally.R",
    edits = list(c("  chk::chk_subset(by, c(\"visit\", \"day\", \"week\"))\n", "")), tests = "pk_effort_tally"
  ),
  list(
    id = "effort-per-row", what = "one row of effort per detection, not per unit", file = "R/pk_effort_tally.R",
    edits = list(c(
      "u <- x[first_row, c(",
      "u <- x[, c("
    )),
    tests = "pk_effort_tally"
  ),
  list(
    id = "effort-days-given", what = "a unit's days taken from its effort column", file = "R/pk_effort_tally.R",
    edits = list(c("u$days <- (finish - begin) / 86400", "u$days <- u$effort")), tests = "pk_effort_tally"
  ),
  list(
    id = "effort-undated", what = "effort by day attempted on units with no dates", file = "R/pk_effort_tally.R",
    edits = list(c("if (anyNA(begin)) {", "if (FALSE) {")), tests = "pk_effort_tally"
  ),
  list(
    id = "effort-whole-days", what = "every date a unit touched counted as a whole day", file = "R/pk_effort_tally.R",
    edits = list(c(
      "out$days <- (pmin(finish[i], (day + 1) * 86400) - pmax(begin[i], day * 86400)) / 86400", "out$days <- 1"
    )),
    tests = "pk_effort_tally"
  ),
  list(
    id = "effort-midnight", what = "a unit that ended at midnight counted on the day that begins there",
    file = "R/pk_effort_tally.R",
    edits = list(c("ceiling(finish / 86400) - 1", "floor(finish / 86400)")), tests = "pk_effort_tally"
  ),
  list(
    id = "effort-instant", what = "a unit that began and ended at one instant dropped", file = "R/pk_effort_tally.R",
    edits = list(c("last <- pmax(first, ceiling(finish / 86400) - 1)", "last <- ceiling(finish / 86400) - 1")),
    tests = "pk_effort_tally"
  ),
  list(
    id = "effort-local-dates", what = "a unit's first date taken in the machine's time zone",
    file = "R/pk_effort_tally.R",
    edits = list(c("first <- floor(begin / 86400)", "first <- as.numeric(as.Date(as.POSIXlt(u$start, tz = \"\")))")),
    tests = "pk_effort_tally"
  ),
  list(
    id = "effort-sunday", what = "a week begun on Sunday", file = "R/pk_effort_tally.R",
    edits = list(c("out$day <- out$day - (out$day - 4) %% 7", "out$day <- out$day - (out$day - 3) %% 7")),
    tests = "pk_effort_tally"
  ),
  list(
    id = "effort-unit-days", what = "a unit counted once for each day it was out in a period",
    file = "R/pk_effort_tally.R",
    edits = list(c("function(v) length(unique(v))", "length")), tests = "pk_effort_tally"
  ),
  list(
    id = "effort-not-summed", what = "two units out together not added up", file = "R/pk_effort_tally.R",
    edits = list(c("tapply(out$days, key, sum)", "tapply(out$days, key, max)")), tests = "pk_effort_tally"
  ),
  list(
    id = "effort-surveys-merged", what = "two surveys' effort at a site of one name merged",
    file = "R/pk_effort_tally.R",
    edits = list(c("key <- paste(match(out$survey, unique(out$survey)), match(out$site, unique(out$site)), out$day)",
                   "key <- paste(match(out$site, unique(out$site)), out$day)")),
    tests = "pk_effort_tally"
  ),
  list(
    id = "effort-period-number", what = "a period returned as a number, not a date", file = "R/pk_effort_tally.R",
    edits = list(c("period = as.Date(out$day[keep], origin = \"1970-01-01\"),", "period = out$day[keep],")),
    tests = "pk_effort_tally"
  ),
  # ---- the occupancy history (peek#2)
  list(
    id = "history-unchecked", what = "a history built from a table that was not checked", file = "R/pk_history_build.R",
    edits = list(c("  x <- pk_records_check(x)\n", "")), tests = "pk_history_build"
  ),
  list(
    id = "history-visit-any", what = "a visit of zero days accepted", file = "R/pk_history_build.R",
    edits = list(c(
      "  chk::chk_gte(visit, 1)\n",
      ""
    )),
    tests = "pk_history_build"
  ),
  list(
    id = "rec-rownames", what = "the row names the table came with kept",
    file = "R/pk_records_check.R",
    edits = list(c(
      "  rownames(x) <- NULL\n",
      ""
    )),
    tests = "pk_records_check"
  ),
  list(
    id = "rec-differ-text", what = "rows of a unit compared as printed, so a small difference in effort is let through",
    file = "R/pk_records_check.R",
    edits = list(c(
      "v <- match(x[[col]], unique(x[[col]]))",
      "v <- match(as.character(x[[col]]), unique(as.character(x[[col]])))"
    )),
    tests = "pk_records_check"
  ),
  list(
    id = "effort-visit-unsorted", what = "units returned in the order the table came in",
    file = "R/pk_effort_tally.R",
    edits = list(c("    u <- u[o, ]\n", "")),
    tests = "pk_effort_tally"
  ),
  list(
    id = "effort-period-unsorted", what = "periods returned in the order the table came in",
    file = "R/pk_effort_tally.R",
    edits = list(c("  tally <- tally[o, ]\n", "")),
    tests = "pk_effort_tally"
  ),
  list(
    id = "history-visit-endless", what = "a visit of endless days accepted", file = "R/pk_history_build.R",
    edits = list(c(
      "  chk::chk_lt(visit, Inf)\n",
      ""
    )),
    tests = "pk_history_build"
  ),
  list(
    id = "rec-endless", what = "an infinite time, effort or count let through",
    file = "R/pk_records_check.R",
    edits = list(c(
      "say(sum(Reduce(`|`, endless)),",
      "say(0 * sum(Reduce(`|`, endless)),"
    )),
    tests = "pk_records_check"
  ),
  list(
    id = "rec-endless-start", what = "an infinite start let through",
    file = "R/pk_records_check.R",
    edits = list(c(
      "lapply(x[c(\"start\", \"end\", \"time\", \"effort\", \"count\")],",
      "lapply(x[c(\"end\", \"time\", \"effort\", \"count\")],"
    )),
    tests = "pk_records_check"
  ),
  list(
    id = "rec-endless-time", what = "an infinite time let through",
    file = "R/pk_records_check.R",
    edits = list(c(
      "lapply(x[c(\"start\", \"end\", \"time\", \"effort\", \"count\")],",
      "lapply(x[c(\"start\", \"end\", \"effort\", \"count\")],"
    )),
    tests = "pk_records_check"
  ),
  list(
    id = "events-default-window", what = "every detection its own event unless a window is given",
    file = "R/pk_events_group.R",
    edits = list(c(
      "pk_events_group <- function(x, window = 30) {",
      "pk_events_group <- function(x, window = 0) {"
    )),
    tests = "pk_events_group"
  ),
  list(
    id = "events-extra-dropped", what = "columns beyond the table dropped",
    file = "R/pk_events_group.R",
    edits = list(c(
      "  x <- pk_records_check(x)\n",
      "  x <- pk_records_check(x)[records_columns$name]\n"
    )),
    tests = "pk_events_group"
  ),
  list(
    id = "rec-end-no-start", what = "an end with no start let through",
    file = "R/pk_records_check.R",
    edits = list(c(
      "say(sum(is_na(\"start\") != is_na(\"end\")),",
      "say(sum(!is_na(\"start\") & is_na(\"end\")),"
    )),
    tests = "pk_records_check"
  ),
  list(
    id = "history-zero-row-ignored", what = "a row saying not detected outranked by a unit that cannot say",
    file = "R/pk_history_build.R",
    edits = list(c(
      "ifelse(among(mine & x$detected %in% 0L), 0L, silent))",
      "silent)"
    )),
    tests = "pk_history_build"
  ),
  list(
    id = "history-own-row-ignored", what = "with visits of days, a unit's own row for the taxon ignored",
    file = "R/pk_history_build.R",
    edits = list(c(
      "list(detected = detected, rest = rest,",
      "list(detected = detected, rest = silent,"
    )),
    tests = "pk_history_build"
  ),
  list(
    id = "history-unknown-over-detected", what = "a unit that detected the taxon read as unknown",
    file = "R/pk_history_build.R",
    edits = list(c(
      "state = ifelse(among(detected), 1L, rest))",
      "state = ifelse(is.na(rest), NA_integer_, ifelse(among(detected), 1L, rest)))"
    )),
    tests = "pk_history_build"
  ),
  list(
    id = "history-latest-start", what = "a visit placed by the latest start any site gives it",
    file = "R/pk_history_build.R",
    edits = list(c(
      "if (all(is.na(v))) Inf else min(v, na.rm = TRUE)",
      "if (all(is.na(v))) Inf else max(v, na.rm = TRUE)"
    )),
    tests = "pk_history_build"
  ),
  list(
    id = "history-visit-strings", what = "two strings accepted as a visit",
    file = "R/pk_history_build.R",
    edits = list(c(
      "    chk::chk_string(visit)\n",
      ""
    )),
    tests = "pk_history_build"
  ),
  list(
    id = "history-visit-unrounded", what = "periods cut with a number of days that is only nearly whole",
    file = "R/pk_history_build.R",
    edits = list(c(
      "  round(visit)\n}",
      "  visit\n}"
    )),
    tests = "pk_history_build"
  ),
  list(
    id = "history-visit-string", what = "any string accepted as a visit, and read as replicates",
    file = "R/pk_history_build.R",
    edits = list(c(
      "    chk::chk_subset(visit, c(\"visit\", \"replicate\"))\n",
      ""
    )),
    tests = "pk_history_build"
  ),
  list(
    id = "history-visit-fraction", what = "a visit of part of a day accepted",
    file = "R/pk_history_build.R",
    edits = list(c(
      "  chk::chk_whole_number(visit)\n",
      ""
    )),
    tests = "pk_history_build"
  ),
  list(
    id = "history-untimed-first", what = "a detection with no time placed in the first period of the survey",
    file = "R/pk_history_build.R",
    edits = list(c(
      "at[untimed] <- w$first[ui[d]][untimed]",
      "at[untimed] <- 0"
    )),
    tests = "pk_history_build"
  ),
  list(
    id = "history-replicate-start", what = "replicates ordered by when they began, not by their label",
    file = "R/pk_history_build.R",
    edits = list(c(
      "key(pair$site, pair$visit), history_order(u$replicate)",
      "key(pair$site, pair$visit), history_order(u$replicate, u$start)"
    )),
    tests = "pk_history_build"
  ),
  list(
    id = "history-row-visit-label", what = "a site's visits ordered by their names, not by when they were made",
    file = "R/pk_history_build.R",
    edits = list(c(
      "pair <- pair[order(match(pair$site, sites), match(pair$visit, visits), method = \"radix\"), ]",
      "pair <- pair[order(match(pair$site, sites), pair$visit, method = \"radix\"), ]"
    )),
    tests = "pk_history_build"
  ),
  list(
    id = "history-row-key", what = "rows keyed by their printed name, so two can join",
    file = "R/pk_history_build.R",
    edits = list(c(
      "key <- function(site, visit) paste(match(site, sites), match(visit, visits))",
      "key <- function(site, visit) paste(sites[match(site, sites)], visits[match(visit, visits)], sep = \" / \")"
    )),
    tests = "pk_history_build"
  ),
  list(
    id = "history-empty-type", what = "an empty history that is not integer", file = "R/pk_history_build.R",
    edits = list(c("else matrix(integer(), 0L, 0L))", "else matrix(NA, 0L, 0L))")), tests = "pk_history_build"
  ),
  list(
    id = "history-surveys", what = "two surveys built into one history", file = "R/pk_history_build.R",
    edits = list(c(
      "  if (n > 1L) chk::abort_chk(\"`x` holds \"",
      "  if (FALSE) chk::abort_chk(\"`x` holds \""
    )),
    tests = "pk_history_build"
  ),
  list(
    id = "history-silent-taxon", what = "a taxon the table never names built without a word",
    file = "R/pk_history_build.R",
    edits = list(c("if (!taxon %in% x$taxon) {", "if (FALSE) {")), tests = "pk_history_build"
  ),
  list(
    id = "history-any-taxon", what = "another taxon's detections counted", file = "R/pk_history_build.R",
    edits = list(c("mine <- x$taxon %in% taxon", "mine <- !is.na(x$taxon)")), tests = "pk_history_build"
  ),
  list(
    id = "history-unknown-zero", what = "a taxon a unit could not assess read as not detected",
    file = "R/pk_history_build.R",
    edits = list(c("rest <- ifelse(among(mine & is.na(x$detected)), NA_integer_,",
                   "rest <- ifelse(among(mine & is.na(x$detected)), 0L,")),
    tests = "pk_history_build"
  ),
  list(
    id = "history-silence-zero", what = "a unit that cannot say read as nothing detected",
    file = "R/pk_history_build.R",
    edits = list(c("silent[ui[blank]] <- x$detected[blank]", "silent[ui[blank]] <- 0L")), tests = "pk_history_build"
  ),
  list(
    id = "history-no-unit-zero", what = "a visit not made read as nothing detected", file = "R/pk_history_build.R",
    edits = list(c(
      paste0(
        "out <- matrix(NA_integer_, length(rows), length(cols), dimnames = list(rows, as.character(cols)))\n ",
        " cell <- (match(col, cols) - 1L) * length(rows) + match(row, rows)\n  hit"
      ),
      paste0(
        "out <- matrix(0L, length(rows), length(cols), dimnames = list(rows, as.character(cols)))\n  cell <-",
        " (match(col, cols) - 1L) * length(rows) + match(row, rows)\n  hit"
      )
    )),
    tests = "pk_history_build"
  ),
  list(
    id = "history-cell-unknown-zero", what = "a cell with an unknown unit and no detection read as 0",
    file = "R/pk_history_build.R",
    edits = list(c("ifelse(hit, 1L, ifelse(unknown, NA_integer_, 0L))", "ifelse(hit, 1L, 0L)")),
    tests = "pk_history_build"
  ),
  list(
    id = "history-cell-unknown-first", what = "a cell with a detection and an unknown unit read as NA",
    file = "R/pk_history_build.R",
    edits = list(c(
      "ifelse(hit, 1L, ifelse(unknown, NA_integer_, 0L))",
      "ifelse(unknown, NA_integer_, ifelse(hit, 1L, 0L))"
    )),
    tests = "pk_history_build"
  ),
  list(
    id = "history-no-replicate", what = "replicates as columns where units have none", file = "R/pk_history_build.R",
    edits = list(c("\n  if (anyNA(u$replicate)) {", "\n  if (FALSE) {")), tests = "pk_history_build"
  ),
  list(
    id = "history-text-order", what = "columns ordered as text, so 10 comes before 2", file = "R/pk_history_build.R",
    edits = list(c("tie <- if (anyNA(number)) seq_along(labels) else rank(number, ties.method = \"first\")",
                   "tie <- seq_along(labels)")),
    tests = "pk_history_build"
  ),
  list(
    id = "history-label-order", what = "columns ordered by label and not by when they began",
    file = "R/pk_history_build.R",
    edits = list(c("labels[order(earliest, tie)]", "labels[order(tie)]")), tests = "pk_history_build"
  ),
  list(
    id = "history-row-order", what = "rows in the order the table came in", file = "R/pk_history_build.R",
    edits = list(c("history_sorted <- function(v) text_sorted(unique(v))",
                   "history_sorted <- function(v) unique(v)")),
    tests = "pk_history_build"
  ),
  list(
    id = "history-undated", what = "visits of days attempted on units with no dates", file = "R/pk_history_build.R",
    edits = list(c("if (anyNA(begin)) {", "if (FALSE) {")), tests = "pk_history_build"
  ),
  list(
    id = "history-origin", what = "periods counted from the first unit's start, not from midnight",
    file = "R/pk_history_build.R",
    edits = list(c(
      "rep(floor(min(begin) / 86400) * 86400, length(begin))",
      "rep(min(begin), length(begin))"
    )),
    tests = "pk_history_build"
  ),
  list(
    id = "history-boundary", what = "a unit that ended as a period began counted in it", file = "R/pk_history_build.R",
    edits = list(c(
      "last <- pmax(first, ceiling(since(finish, k)) - 1)",
      "last <- floor(since(finish, k))"
    )),
    tests = "pk_history_build"
  ),
  list(
    id = "history-untimed", what = "a detection with no time placed in its unit's first period",
    file = "R/pk_history_build.R",
    edits = list(c(
      "if (any(untimed & w$n[ui[d]] > 1)) {",
      "if (FALSE) {"
    )),
    tests = "pk_history_build"
  ),
  list(
    id = "history-end-instant", what = "a detection on the instant its unit ended lost", file = "R/pk_history_build.R",
    edits = list(c(
      "  at <- pmin(at, w$last[ui[d]])\n",
      ""
    )),
    tests = "pk_history_build"
  ),
  # ---- the electrofishing reader (peek#26)
  list(
    id = "fdis-no-record-zero", what = "a pass with no catch record read as no fish caught",
    file = "R/pk_records_fdis.R",
    edits = list(c(
      "detected = as.integer(ifelse(p$pass_status[empty] == \"nfc\", 0L, NA_integer_)),",
      "detected = as.integer(ifelse(p$pass_status[empty] == \"nfc\", 0L, 0L)),"
    )),
    tests = "pk_records_fdis"
  ),
  list(
    id = "fdis-hidden-dropped", what = "a species a code hid left as an absence",
    file = "R/pk_records_fdis.R",
    edits = list(c(
      "hid <- d[d$status %in% \"blocked\", ]",
      "hid <- d[FALSE, ]"
    )),
    tests = "pk_records_fdis"
  ),
  list(
    id = "fdis-pass-order", what = "passes not numbered by method, then haul, let through",
    file = "R/pk_records_fdis.R",
    edits = list(c(
      "want <- stats::ave(seq_along(o), p$site_visit[o], FUN = seq_along)",
      "want <- p$pass_index[o]"
    )),
    tests = "pk_records_fdis"
  ),
  list(
    id = "fdis-utm-flag", what = "UTM numbers trusted over knowledge's flag that the point is unusable",
    file = "R/pk_records_fdis.R",
    edits = list(c(
      "point <- !sv$flag_no_utm & !is.na(sv$utm_zone)",
      "point <- !is.na(sv$utm_zone)"
    )),
    tests = "pk_records_fdis"
  ),
  list(
    id = "fdis-effort-unit", what = "a unit of effort written beside no effort",
    file = "R/pk_records_fdis.R",
    edits = list(c(
      "effort_unit = as.character(ifelse(is.na(p$fishing_time_s), NA_character_, \"s\")),",
      "effort_unit = \"s\","
    )),
    tests = "pk_records_fdis"
  ),
  list(
    id = "fdis-sentinel-zero", what = "a catch of unknown size written as 0",
    file = "R/pk_records_fdis.R",
    edits = list(c(
      "count = pc$n_caught,",
      "count = ifelse(is.na(pc$n_caught), 0, pc$n_caught),"
    )),
    tests = "pk_records_fdis"
  ),
  list(
    id = "fdis-junk-date", what = "a date knowledge flags as junk kept",
    file = "R/pk_records_fdis.R",
    edits = list(c(
      "day[sv$flag_junk_date] <- NA",
      "day[FALSE] <- NA"
    )),
    tests = "pk_records_fdis"
  ),
  list(
    id = "fdis-taxa-caught", what = "the default taxa narrowed to the codes caught",
    file = "R/pk_records_fdis.R",
    edits = list(c(
      "taxa <- if (is.null(taxa)) fish_codes else unique(taxa)",
      "taxa <- if (is.null(taxa)) unique(pc$species_code) else unique(taxa)"
    )),
    tests = "pk_records_fdis"
  ),
  list(
    id = "fdis-taxa-repeat", what = "a taxon named twice given two rows",
    file = "R/pk_records_fdis.R",
    edits = list(c(
      "taxa <- if (is.null(taxa)) fish_codes else unique(taxa)",
      "taxa <- if (is.null(taxa)) fish_codes else taxa"
    )),
    tests = "pk_records_fdis"
  ),
  list(
    id = "fdis-flag-case", what = "a flag written in lower case refused",
    file = "R/pk_records_fdis.R",
    edits = list(c(
      "ok <- toupper(x[[col]]) %in% c(\"TRUE\", \"FALSE\")",
      "ok <- x[[col]] %in% c(\"TRUE\", \"FALSE\")"
    )),
    tests = "pk_records_fdis"
  ),
  list(
    id = "fdis-utm-short", what = "a UTM part written as R prints it, not in full",
    file = "R/pk_records_fdis.R",
    edits = list(c(
      "fdis_number <- function(v) sprintf(\"%.15g\", v)",
      "fdis_number <- function(v) as.character(v)"
    )),
    tests = "pk_records_fdis"
  ),
  list(
    id = "fdis-negative-time", what = "a negative fishing time let through",
    file = "R/pk_records_fdis.R",
    edits = list(c(
      "negative <- p$fishing_time_s < 0 & !is.na(p$fishing_time_s)",
      "negative <- FALSE & !is.na(p$fishing_time_s)"
    )),
    tests = "pk_records_fdis"
  ),
  list(
    id = "fdis-no-knowledge", what = "the reader run without asking whether knowledge is installed",
    file = "R/pk_records_fdis.R",
    edits = list(c(
      "if (!fdis_knowledge_installed()) {",
      "if (FALSE) {"
    )),
    tests = "pk_records_fdis"
  ),
  list(
    id = "records-readers-missing", what = "a reader in no list of files outside the recovery sources",
    file = "R/records-columns.R",
    edits = list(c(
      paste0(
        "records_readers <- c(\n  \"R/pk_records_fdis.R\", \"R/pk_records_wi.R\", \"R/records-wi.R\", ",
        "\"R/records-wi-checks.R\", \"R/pk_records_pcr_long.R\",\n  \"R/pk_records_pcr_wide.R\", ",
        "\"R/records-pcr.R\", \"R/pk_records_dwca.R\", \"R/records-dwca.R\"\n)"
      ),
      "records_readers <- character()"
    )),
    tests = "recovery-bundle"
  ),
  list(
    id = "fdis-catch-first-pass", what = "each catch put on its visit's first pass",
    file = "R/pk_records_fdis.R",
    edits = list(c(
      "at <- match(pc$KEY, p$KEY)",
      "at <- match(pc$site_visit, p$site_visit)"
    )),
    tests = "pk_records_fdis"
  ),
  # ---- the Wildlife Insights reader (peek#25)
  list(
    id = "wi-midnight-end", what = "an end written at midnight read as that instant",
    file = "R/records-wi.R",
    edits = list(c(
      "dep$end <- dep$end_written + ifelse(dep$midnight_end, 86399, 0)",
      "dep$end <- dep$end_written + 0"
    )),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-real-end-widened", what = "an end with a real time widened to the end of its date",
    file = "R/records-wi.R",
    edits = list(c(
      "dep$midnight_end <- format(dep$end_written, \"%H:%M:%S\", tz = \"UTC\") == \"00:00:00\"",
      "dep$midnight_end <- !is.na(dep$end_written)"
    )),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-outside-kept", what = "a detection outside its deployment kept",
    file = "R/pk_records_wi.R",
    edits = list(c(
      "outside <- det$timestamp < dep$start[k] | det$timestamp > dep$end[k]",
      "outside <- rep(FALSE, nrow(det))"
    )),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-model-kept", what = "a detection only the model identified kept when asked to drop it",
    file = "R/pk_records_wi.R",
    edits = list(c(
      "model <- model_only == \"drop\" & det$identified_by %in% wi_model_identifier",
      "model <- rep(FALSE, nrow(det))"
    )),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-model-default", what = "a detection only the model identified dropped unasked",
    file = "R/pk_records_wi.R",
    edits = list(c("if (missing(model_only)) model_only <- \"keep\"", "if (missing(model_only)) model_only <- \"drop\"")),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-model-unrecorded", what = "an identifier not recorded read as the model",
    file = "R/pk_records_wi.R",
    edits = list(c(
      "det$identified_by %in% wi_model_identifier",
      "!det$identified_by %in% \"Person\""
    )),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-model-uncounted", what = "the detections left out not counted",
    file = "R/pk_records_wi.R",
    edits = list(c("rec$model_only <- sum(model)", "rec$model_only <- 0L")),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-model-after-merge", what = "the model's rows left out after the merge has mixed their counts in",
    file = "R/pk_records_wi.R",
    edits = list(
      c("  det <- det[!model, , drop = FALSE]\n", ""),
      c("  merged <- wi_second_merge(det)\n",
        paste0("  merged <- wi_second_merge(det)\n  at <- function(d) paste(d$deployment_id, d$taxon, d$timestamp)\n",
               "  merged <- merged[at(merged) %in% at(det[!model, ]), , drop = FALSE]\n"))
    ),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-merge-second-sum", what = "the images of one second added up",
    file = "R/pk_records_wi.R",
    edits = list(c(
      "per_second <- tapply(as.numeric(per_image), img_second, max_known)",
      "per_second <- tapply(as.numeric(per_image), img_second, sum_known)"
    )),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-merge-image-max", what = "the rows of one image given the largest, not their sum",
    file = "R/pk_records_wi.R",
    edits = list(c(
      "per_image <- tapply(det$number_of_objects, image, sum_known)",
      "per_image <- tapply(det$number_of_objects, image, max_known)"
    )),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-image-key-id", what = "pictures with no image id taken for one image",
    file = "R/pk_records_wi.R",
    edits = list(c(
      "ifelse(wi_usable(det$filename), paste0(\"file:\", det$filename), paste0(\"row:\", seq_len(nrow(det)))))",
      "\"id:NA\")"
    )),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-blank-label", what = "a model failure read as a detection",
    file = "R/records-wi.R",
    edits = list(c(
      "rule <- as.integer(img$common_name %in% wi_blank_labels)",
      "rule <- as.integer(img$common_name %in% \"Blank\")"
    )),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-no-name-kept", what = "an image that names nothing kept as a detection",
    file = "R/pk_records_wi.R",
    edits = list(c(
      "det <- det[!no_name, , drop = FALSE]",
      "det <- det"
    )),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-initial-kept", what = "an epithet's genus initial kept",
    file = "R/records-wi.R",
    edits = list(c(
      "img$species[initial] <- substring(img$species[initial], 4)",
      "img$species[initial] <- img$species[initial]"
    )),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-nameless-one-site", what = "every deployment with no place name put at one site",
    file = "R/pk_records_wi.R",
    edits = list(c(
      "dep$site <- ifelse(is.na(dep$placename), dep$deployment_id, dep$placename)",
      "dep$site <- ifelse(is.na(dep$placename), \"unnamed\", dep$placename)"
    )),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-site-clash", what = "a nameless deployment's id that is another's place name let through",
    file = "R/pk_records_wi.R",
    edits = list(c(
      "clash <- is.na(dep$placename) & dep$deployment_id %in% dep$placename",
      "clash <- FALSE & dep$deployment_id %in% dep$placename"
    )),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-time-whole", what = "a time with text after it read as a time",
    file = "R/records-wi.R",
    edits = list(c(
      "out[!whole] <- NA",
      "out[FALSE] <- NA"
    )),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-number-finite", what = "an infinite number let through",
    file = "R/records-wi.R",
    edits = list(c(
      "out[!is.finite(out)] <- NA",
      "out[FALSE] <- NA"
    )),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-flag-case", what = "a flag in upper case refused",
    file = "R/records-wi.R",
    edits = list(c(
      "v <- tolower(x)",
      "v <- x"
    )),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-blank-agree", what = "an is_blank that disagrees with the label let through",
    file = "R/records-wi.R",
    edits = list(c(
      "  off <- given != rule[filled]\n  if (any(off)) {",
      "  off <- given != rule[filled]\n  if (FALSE) {"
    )),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-class-code", what = "a class that is neither a taxon nor a known code let through",
    file = "R/records-wi.R",
    edits = list(c(
      "odd <- odd[!grepl(\"^[A-Z][a-z]+$\", odd)]",
      "odd <- character()"
    )),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-deployment-repeat", what = "a repeated deployment_id let through",
    file = "R/records-wi.R",
    edits = list(c(
      "if (anyDuplicated(dep$deployment_id)) {",
      "if (FALSE) {"
    )),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-no-start", what = "a deployment with no end let through",
    file = "R/records-wi.R",
    edits = list(c(
      "none <- is.na(dep$start) | is.na(dep$end_written)",
      "none <- rep(FALSE, nrow(dep))"
    )),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-end-before", what = "a deployment ending before it starts let through to the table's check",
    file = "R/records-wi.R",
    edits = list(c(
      "back <- dep$end < dep$start",
      "back <- FALSE & dep$end < dep$start"
    )),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-fix-from", what = "a fix applied to a bundle that moved under it",
    file = "R/records-wi.R",
    edits = list(c(
      "if (!identical(now, fx$from)) {",
      "if (FALSE) {"
    )),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-fix-unknown", what = "a fix for a deployment the bundle lacks reported as a from mismatch",
    file = "R/records-wi.R",
    edits = list(c(
      "if (is.na(k)) wi_abort(\"`fixes` names a deployment the bundle lacks: \", fx$deployment_id, \".\")",
      "if (FALSE) wi_abort(\"\")"
    )),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-fix-twice", what = "one field of one deployment fixed twice",
    file = "R/records-wi.R",
    edits = list(c(
      "if (anyDuplicated(paste(ch$deployment_id, ch$field))) wi_abort",
      "if (FALSE) wi_abort"
    )),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-split-gap", what = "split image files with a gap in their numbers read",
    file = "R/records-wi.R",
    edits = list(c(
      "if (!identical(sort(n), seq.int(0L, length(n) - 1L))) {",
      "if (FALSE) {"
    )),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-split-header", what = "split image files with different headers joined",
    file = "R/records-wi.R",
    edits = list(c(
      "if (length(unique(head)) != 1L) {",
      "if (FALSE) {"
    )),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-no-detection-row", what = "a deployment with no detection left with no row",
    file = "R/pk_records_wi.R",
    edits = list(c(
      "empty <- dep$deployment_id[!dep$deployment_id %in% found$deployment_id]",
      "empty <- character()"
    )),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-label-new", what = "a label the reader has not seen left unreported",
    file = "R/records-wi.R",
    edits = list(c(
      "unknown <- no_class & !img$wi_taxon_id %in% wi_labels$wi_taxon_id",
      "unknown <- FALSE & no_class"
    )),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-check-overlap", what = "deployments overlapping at one place not found",
    file = "R/records-wi-checks.R",
    edits = list(c(
      "ov[i] <- rowSums(hit) > 0",
      "ov[i] <- FALSE"
    )),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-check-outside-dates", what = "an image after its deployment's end date not counted",
    file = "R/records-wi-checks.R",
    edits = list(c(
      "off_date <- td < sd | td > ed",
      "off_date <- td < sd"
    )),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-csv-literal-na", what = "a literal \"NA\" in a bundle's text read as missing",
    file = "R/records-wi.R",
    edits = list(c(
      "src, colClasses = \"character\", na.strings = \"\", check.names = FALSE,",
      "src, colClasses = \"character\", na.strings = c(\"\", \"NA\"), check.names = FALSE,"
    )),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-dms-short", what = "a coordinate of few decimals judged a conversion from degrees, minutes and seconds",
    file = "R/records-wi.R",
    edits = list(c(
      "ifelse(dec < 5, NA_real_,",
      "ifelse(dec < 0, NA_real_,"
    )),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-dir-exists", what = "a directory that does not exist reported as a missing file",
    file = "R/pk_records_wi.R",
    edits = list(c(
      "if (!dir.exists(dir)) wi_abort(",
      "if (FALSE) wi_abort("
    )),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-trim-empty", what = "a label or place name of spaces alone taken as a name",
    file = "R/records-wi.R",
    edits = list(c(
      "  x[x %in% \"\"] <- NA\n",
      "  x[FALSE] <- NA\n"
    )),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-short-line", what = "a line cut short read, both guards on it (field count, fill = FALSE) removed",
    file = "R/records-wi.R",
    edits = list(
      c("stringsAsFactors = FALSE, encoding = \"UTF-8\", fill = FALSE",
        "stringsAsFactors = FALSE, encoding = \"UTF-8\", fill = TRUE"),
      c("  if (any(n_fields != fields(head_text))) {\n", "  if (FALSE) {\n")
    ),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-orphan-blank", what = "a blank image of a missing deployment left uncounted",
    file = "R/pk_records_wi.R",
    edits = list(c(
      "  orphan <- !img$deployment_id %in% dep$deployment_id\n",
      "  orphan <- !img$deployment_id %in% dep$deployment_id & img$is_blank == 0L\n"
    )),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-coord-missing", what = "a named place with no coordinates taken into the spacing",
    file = "R/records-wi-checks.R",
    edits = list(c(
      "  located <- named & !is.na(dep$longitude) & !is.na(dep$latitude)\n",
      "  located <- named\n"
    )),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-fuzzed-unrecorded", what = "a fuzzed flag not recorded left unreported",
    file = "R/records-wi-checks.R",
    edits = list(c(
      "      if (any(is.na(dep$fuzzed))) \"found\" else \"info\",",
      "      \"info\","
    )),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-blank-text", what = "a filled is_blank checked after as.integer() truncates it",
    file = "R/records-wi.R",
    edits = list(c(
      "if (any(!img$is_blank[filled] %in% c(\"0\", \"1\"))) wi_abort(",
      "if (FALSE) wi_abort("
    )),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-fixes-utf8", what = "a fixes data frame's text left in an unknown encoding",
    file = "R/records-wi.R",
    edits = list(c(
      "    v <- enc2utf8(as.character(v))\n",
      "    v <- as.character(v)\n"
    )),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-no-deployments", what = "a bundle with no deployments read to an unclear stop",
    file = "R/pk_records_wi.R",
    edits = list(c(
      "  if (!nrow(dep)) wi_abort(",
      "  if (FALSE) wi_abort("
    )),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-csv-shape", what = "a record with a stray quote read",
    file = "R/records-wi.R",
    edits = list(c(
      "  if (!all(shape)) {\n",
      "  if (FALSE) {\n"
    )),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-key-usable", what = "an image id of spaces or the text NA taken as an id",
    file = "R/records-wi.R",
    edits = list(c(
      "wi_usable <- function(x) !is.na(x) & !wi_strip(x) %in% c(\"\", \"NA\")\n",
      "wi_usable <- function(x) !is.na(x)\n"
    )),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-fix-empty-to", what = "a fix's empty to written as empty text",
    file = "R/records-wi.R",
    edits = list(c(
      "    to <- if (nzchar(wi_strip(fx$to))) fx$to else NA_character_\n",
      "    to <- fx$to\n"
    )),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-fixes-csv", what = "the fixes file read without the bundle's check",
    file = "R/records-wi.R",
    edits = list(c(
      "    fixes <- wi_csv_read(fixes)\n",
      "    fixes <- utils::read.csv(fixes, colClasses = \"character\", na.strings = character())\n"
    )),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-csv-nul", what = "a NUL byte left to an unclear error",
    file = "R/records-wi.R",
    edits = list(c(
      "  if (any(bytes == as.raw(0L))) bad(\"it holds a NUL byte\")",
      "  if (FALSE) bad(\"it holds a NUL byte\")"
    )),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-csv-utf8", what = "a file that is not UTF-8 text read",
    file = "R/records-wi.R",
    edits = list(c(
      "  if (!all(validUTF8(lines))) bad(",
      "  if (FALSE) bad("
    )),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-csv-fields", what = "a record with a field more than the header read as row names",
    file = "R/records-wi.R",
    edits = list(c(
      "  if (any(n_fields != fields(head_text))) {\n",
      "  if (FALSE) {\n"
    )),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-csv-dup-name", what = "a header that repeats a column let through",
    file = "R/records-wi.R",
    edits = list(c(
      "  if (length(twice)) bad(",
      "  if (FALSE) bad("
    )),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-time-hour", what = "an hour of 24 read as the next date's midnight",
    file = "R/records-wi.R",
    edits = list(c(
      "([01][0-9]|2[0-3]):[0-5][0-9]:[0-5][0-9]$",
      "[0-9]{2}:[0-9]{2}:[0-9]{2}$"
    )),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-count-whole", what = "a count that is not a whole number let through",
    file = "R/records-wi.R",
    edits = list(c(
      "  if (any(odd_n)) {\n",
      "  if (FALSE) {\n"
    )),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-space-shared", what = "white space taken as ASCII alone, so a no-break space is a name, an id or a reason",
    file = "R/records-wi.R",
    edits = list(c(
      "wi_space <- \"[\\\\h\\\\v]\"\n",
      "wi_space <- \"[ \\t\\r\\n]\"\n"
    )),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-cr-only", what = "a file of carriage-return line ends left to an unclear stop",
    file = "R/records-wi.R",
    edits = list(c(
      "  if (any(bytes == as.raw(13L)) && !any(bytes == as.raw(10L))) bad(",
      "  if (FALSE) bad("
    )),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-check-close", what = "places closer than 100 m not found",
    file = "R/records-wi-checks.R",
    edits = list(c(
      "close <- which(dm < 100, arr.ind = TRUE)",
      "close <- which(dm < 0, arr.ind = TRUE)"
    )),
    tests = "pk_records_wi"
  ),
  # ---- times of day from records (peek#55)
  list(
    id = "times-longitude-sign", what = "the longitude subtracted, not added, on the way to the site's clock",
    file = "R/pk_history_times.R",
    edits = list(c(
      "local <- as.numeric(d$time) + pos$longitude[i] * 240",
      "local <- as.numeric(d$time) - pos$longitude[i] * 240"
    )),
    tests = "pk_history_times"
  ),
  list(
    id = "times-utc-date", what = "a detection's day taken as its UTC date, not its site's mean-solar date",
    file = "R/pk_history_times.R",
    edits = list(c(
      "sun <- sun_times(as.Date(floor(local / 86400), origin = \"1970-01-01\")",
      "sun <- sun_times(as.Date(floor(as.numeric(d$time) / 86400), origin = \"1970-01-01\")"
    )),
    tests = "pk_history_times"
  ),
  list(
    id = "times-session-date", what = "a detection's day read in the session's time zone",
    file = "R/pk_history_times.R",
    edits = list(c(
      "sun <- sun_times(as.Date(floor(local / 86400), origin = \"1970-01-01\")",
      "sun <- sun_times(as.Date(as.POSIXlt(local, origin = \"1970-01-01\", tz = \"\"))"
    )),
    tests = "pk_history_times"
  ),
  list(
    id = "times-means-chosen", what = "the mean anchors taken over the taxa asked for, not the whole survey",
    file = "R/pk_history_times.R",
    edits = list(c(
      "clock <- if (nrow(d)) anchor_average(clock[!dark], anchor) else numeric(0)",
      paste0(
        "clock <- if (nrow(d)) anchor_average(clock[!dark], anchor, ",
        "apply(anchor[d$taxon %in% wanted, , drop = FALSE], 2, circular_mean)) else numeric(0)"
      )
    )),
    tests = "pk_history_times"
  ),
  list(
    id = "times-equinoctial", what = "sunrise laid on pi / 2 and sunset on 3 pi / 2, not on their means",
    file = "R/pk_history_times.R",
    edits = list(c(
      "base <- ifelse(flip, mean_anchor[2], mean_anchor[1])",
      "base <- ifelse(flip, 3 * pi / 2, pi / 2)"
    )),
    tests = "pk_history_times"
  ),
  list(
    id = "times-no-wrap", what = "an anchored time past midnight not wrapped back below 2 pi",
    file = "R/pk_history_times.R",
    edits = list(c(
      "  wrap(base + interval * share)\n",
      "  base + interval * share\n"
    )),
    tests = "pk_history_times"
  ),
  list(
    id = "times-one-pass", what = "the sun taken at noon alone, not again at each event",
    file = "R/pk_history_times.R",
    edits = list(c(
      "rise <- event(first_rise, -1)$time",
      "rise <- rise$time"
    )),
    tests = "pk_history_times"
  ),
  list(
    id = "times-no-refraction", what = "the horizon at 90 degrees, with no refraction or disc",
    file = "R/pk_history_times.R",
    edits = list(c(
      "cos_ha <- cos(90.833 * rad)",
      "cos_ha <- cos(90 * rad)"
    )),
    tests = "pk_history_times"
  ),
  list(
    id = "times-eot-sign", what = "the equation of time added, not taken away",
    file = "R/pk_history_times.R",
    edits = list(c(
      "list(time = 720 - s$eot + sign",
      "list(time = 720 + s$eot + sign"
    )),
    tests = "pk_history_times"
  ),
  list(
    id = "times-polar-kept", what = "a day with no sunrise kept, its time NA",
    file = "R/pk_history_times.R",
    edits = list(c(
      "dark <- is.na(sun$sunrise) | is.na(sun$sunset)",
      "dark <- rep(FALSE, nrow(sun))"
    )),
    tests = "pk_history_times"
  ),
  list(
    id = "times-untimed-uncounted", what = "detections with no time left out and not counted",
    file = "R/pk_history_times.R",
    edits = list(c(
      "n_untimed <- sum(untimed %in% wanted)",
      "n_untimed <- 0L"
    )),
    tests = "pk_history_times"
  ),
  list(
    id = "times-polar-uncounted", what = "detections on a day with no sunrise left out and not counted",
    file = "R/pk_history_times.R",
    edits = list(c(
      "n_polar <- sum(polar %in% wanted)",
      "n_polar <- 0L"
    )),
    tests = "pk_history_times"
  ),
  list(
    id = "times-not-detections", what = "rows that are not detections taken in",
    file = "R/pk_history_times.R",
    edits = list(c(
      "d <- x[x$detected %in% 1L, , drop = FALSE]",
      "d <- x[!is.na(x$taxon), , drop = FALSE]"
    )),
    tests = "pk_history_times"
  ),
  list(
    id = "times-events-ignored", what = "an `event` column ignored",
    file = "R/pk_history_times.R",
    edits = list(c(
      "event <- if (\"event\" %in% names(d)) d$event else rep(NA, nrow(d))",
      "event <- rep(NA, nrow(d))"
    )),
    tests = "pk_history_times"
  ),
  list(
    id = "times-event-first-row", what = "an event's first row taken, not its earliest detection",
    file = "R/pk_history_times.R",
    edits = list(c(
      "o <- order(group, as.numeric(d$time), na.last = TRUE, method = \"radix\")",
      "o <- order(group, method = \"radix\")"
    )),
    tests = "pk_history_times"
  ),
  list(
    id = "times-na-events-merged", what = "detections with no event made one event",
    file = "R/pk_history_times.R",
    edits = list(c(
      "event_id[is.na(event)] <- -seq_len(sum(is.na(event)))",
      "event_id[is.na(event)] <- 0L"
    )),
    tests = "pk_history_times"
  ),
  list(
    id = "times-taxa-unsorted", what = "the taxa returned in the table's order, not text order",
    file = "R/pk_history_times.R",
    edits = list(c(
      "wanted <- if (is.null(taxon)) text_sorted(unique(d$taxon)) else taxon",
      "wanted <- if (is.null(taxon)) unique(d$taxon) else taxon"
    )),
    tests = "pk_history_times"
  ),
  list(
    id = "times-unordered", what = "a taxon's times not put in the order of their instants",
    file = "R/pk_history_times.R",
    edits = list(c(
      "unname(clock[mine][order(inst[mine], method = \"radix\")])",
      "unname(clock[mine])"
    )),
    tests = "pk_history_times"
  ),
  list(
    id = "times-unseen-silent", what = "a taxon the table never names let through with no warning",
    file = "R/pk_history_times.R",
    edits = list(c(
      "  if (length(unseen)) {",
      "  if (FALSE) {"
    )),
    tests = "pk_history_times"
  ),
  list(
    id = "times-many-surveys", what = "more than one survey let through",
    file = "R/pk_history_times.R",
    edits = list(c(
      "  if (length(unique(x$survey)) > 1L) {",
      "  if (FALSE) {"
    )),
    tests = "pk_history_times"
  ),
  list(
    id = "times-site-missing", what = "a site with a detection and no row in `sites` let through",
    file = "R/pk_history_times.R",
    edits = list(c(
      "  if (length(missing)) {",
      "  if (FALSE) {"
    )),
    tests = "pk_history_times"
  ),
  list(
    id = "times-position-blank", what = "a site with no latitude or longitude let through",
    file = "R/pk_history_times.R",
    edits = list(c(
      "  if (length(blank)) {",
      "  if (FALSE) {"
    )),
    tests = "pk_history_times"
  ),
  list(
    id = "times-position-off", what = "a latitude or longitude off the globe let through",
    file = "R/pk_history_times.R",
    edits = list(c(
      "  if (length(off)) {",
      "  if (FALSE) {"
    )),
    tests = "pk_history_times"
  ),
  list(
    id = "times-position-twice", what = "a site given two positions let through",
    file = "R/pk_history_times.R",
    edits = list(c(
      "  if (length(twice)) {",
      "  if (FALSE) {"
    )),
    tests = "pk_history_times"
  ),
  list(
    id = "times-site-scientific", what = "a site code read as a number written in scientific notation",
    file = "R/pk_history_times.R",
    edits = list(c(
      "format(sites$site, scientific = FALSE, trim = TRUE, digits = 15)",
      "as.character(sites$site)"
    )),
    tests = "pk_history_times"
  ),
  list(
    id = "times-text-unmarked",
    what = "text beyond ASCII sorted as it came, which a radix sort refuses when its encoding is unknown",
    file = "R/pk_history_times.R",
    edits = list(c(
      "  if (any(u)) Encoding(k)[u] <- \"bytes\"\n",
      ""
    )),
    tests = "pk_history_times"
  ),
  list(
    id = "times-taxa-enc2utf8",
    what = "the table's taxa read through enc2utf8(), which writes text beyond ASCII as escapes in a C locale",
    file = "R/pk_history_times.R",
    edits = list(c(
      "  d <- x[x$detected %in% 1L, , drop = FALSE]\n",
      "  d <- x[x$detected %in% 1L, , drop = FALSE]\n  d$taxon <- enc2utf8(d$taxon)\n"
    )),
    tests = "pk_history_times"
  ),
  list(
    id = "history-sorted-plain", what = "the sites, visits and replicates of a history sorted as given, not as bytes",
    file = "R/pk_history_build.R",
    edits = list(c("history_sorted <- function(v) text_sorted(unique(v))",
                   "history_sorted <- function(v) sort(unique(v), method = \"radix\")")),
    tests = "pk_history_build"
  ),
  list(
    id = "history-pair-plain", what = "the rows of a history by replicate sorted by the site as given",
    file = "R/pk_history_build.R",
    edits = list(c("pair <- pair[order(match(pair$site, sites), match(", "pair <- pair[order(pair$site, match(")),
    tests = "pk_history_build"
  ),
  list(
    id = "events-survey-plain", what = "the events' surveys sorted as given, so text of unknown encoding stops it",
    file = "R/pk_events_group.R",
    edits = list(c("survey <- text_rank(x$survey[det])", "survey <- x$survey[det]")),
    tests = "pk_events_group"
  ),
  list(
    id = "effort-visit-survey-plain", what = "the units of an effort tally sorted by the survey as given",
    file = "R/pk_effort_tally.R",
    edits = list(c("o <- order(text_rank(u$survey), text_rank(u$site), ", "o <- order(u$survey, text_rank(u$site), ")),
    tests = "pk_effort_tally"
  ),
  list(
    id = "effort-period-survey-plain", what = "the periods of an effort tally sorted by the survey as given",
    file = "R/pk_effort_tally.R",
    edits = list(c("o <- order(text_rank(tally$survey), ", "o <- order(tally$survey, ")),
    tests = "pk_effort_tally"
  ),
  list(
    id = "effort-visit-site-plain", what = "the units of an effort tally sorted by the site as given, not its place",
    file = "R/pk_effort_tally.R",
    edits = list(c("o <- order(text_rank(u$survey), text_rank(u$site), ", "o <- order(text_rank(u$survey), u$site, ")),
    tests = "pk_effort_tally"
  ),
  list(
    id = "events-group-pasted", what = "the events grouped by the text of the keys, not their ranks",
    file = "R/pk_events_group.R",
    edits = list(c("group <- paste(survey[o], site[o], taxon[o], sep = \"\\002\")",
                   "group <- paste(x$survey[det], x$site[det], x$taxon[det], sep = \"\\002\")")),
    tests = "pk_events_group"
  ),
  list(
    id = "rank-latin1-bytes",
    what = "a Latin-1 spelling ranked by its own bytes, so the first spelling in the table sets the order",
    file = "R/pk_history_times.R",
    edits = list(c("  if (any(l)) k[l] <- enc2utf8(k[l])\n", "")),
    tests = "pk_history_times|pk_history_build"
  ),
  list(
    id = "rank-marks-column",
    what = "a text key ranked by a bytes-marked copy, so one name spelled two ways is two places",
    file = "R/pk_history_times.R",
    edits = list(c(
      "text_rank <- function(v) match(v, text_sorted(unique(v)))\n",
      paste0("text_rank <- function(v) {\n  k <- as.character(v)\n",
             "  u <- !is.na(k) & grepl(\"[^\\001-\\177]\", k, useBytes = TRUE)\n",
             "  if (any(u)) Encoding(k)[u] <- \"bytes\"\n  match(k, sort(unique(k), method = \"radix\"))\n}\n")
    )),
    tests = "pk_events_group|pk_effort_tally"
  ),
  list(
    id = "times-polar-labels", what = "a polar day called night and a polar night called day",
    file = "R/pk_history_times.R",
    edits = list(c(
      "day <- ifelse(rise$cos_ha < -1, \"polar day\", ifelse(rise$cos_ha > 1, \"polar night\", \"\"))",
      "day <- ifelse(rise$cos_ha < -1, \"polar night\", ifelse(rise$cos_ha > 1, \"polar day\", \"\"))"
    )),
    tests = "pk_history_times"
  ),
  list(
    id = "times-unnamed", what = "the list returned without the taxa's names",
    file = "R/pk_history_times.R",
    edits = list(c(
      "  stats::setNames(out, wanted)\n",
      "  out\n"
    )),
    tests = "pk_history_times"
  ),
  list(
    id = "times-event-text-keys", what = "a detection with no event keyed by text an event can be named",
    file = "R/pk_history_times.R",
    edits = list(c(
      "key <- paste(match(where, unique(where)), event_id)",
      paste0(
        "key <- paste(match(where, unique(where)), ",
        "ifelse(is.na(event), paste0(\"row\", seq_along(event)), as.character(event)))"
      )
    )),
    tests = "pk_history_times"
  ),
  list(
    id = "times-sites-columns", what = "a `sites` table without its columns let through",
    file = "R/pk_history_times.R",
    edits = list(c(
      "  if (!all(cols %in% names(sites))) {",
      "  if (FALSE) {"
    )),
    tests = "pk_history_times"
  ),
  list(
    id = "records-steps-missing", what = "a later step after the read in no list of files outside the recovery sources",
    file = "R/records-columns.R",
    edits = list(c(
      paste0(
        "records_steps <- c(\n  \"R/pk_history_times.R\", \"R/pk_history_units.R\", \"R/pk_history_days.R\", ",
        "\"R/pk_history_matrix.R\",\n  \"R/pk_records_pool.R\"\n)"
      ),
      "records_steps <- character()"
    )),
    tests = "recovery-bundle"
  ),
  list(
    id = "records-steps-units-missing", what = "the step that makes units in no list of files outside the recovery sources",
    file = "R/records-columns.R",
    edits = list(c(
      "\"R/pk_history_times.R\", \"R/pk_history_units.R\",", "\"R/pk_history_times.R\","
    )),
    tests = "recovery-bundle"
  ),
  # ---- units larger than a deployment, and short visits (#79)
  list(
    id = "units-one-of", what = "both `by` and `cuts`, or neither, let through",
    file = "R/pk_history_units.R",
    edits = list(c(
      "if (is.null(by) == is.null(cuts)) {",
      "if (FALSE) {"
    )),
    tests = "pk_history_units"
  ),
  list(
    id = "units-place-taken", what = "a table that already has `place` or `period` let through",
    file = "R/pk_history_units.R",
    edits = list(c(
      "  if (length(taken)) {",
      "  if (FALSE) {"
    )),
    tests = "pk_history_units"
  ),
  list(
    id = "units-by-absent", what = "a `by` column the table lacks let through",
    file = "R/pk_history_units.R",
    edits = list(c(
      "if (!by %in% names(x)) chk::abort_chk",
      "if (FALSE) chk::abort_chk"
    )),
    tests = "pk_history_units"
  ),
  list(
    id = "units-by-list", what = "a `by` column of lists let through",
    file = "R/pk_history_units.R",
    edits = list(c(
      "  if (!is.atomic(v) || !is.null(dim(v))) {\n    chk::abort_chk(\"`\", by",
      "  if (FALSE) {\n    chk::abort_chk(\"`\", by"
    )),
    tests = "pk_history_units"
  ),
  list(
    id = "units-by-digits", what = "a number in `by` written as R prints it, 1e+05",
    file = "R/pk_history_units.R",
    edits = list(c(
      "vapply(v, function(n) format(n, scientific = FALSE, trim = TRUE, digits = 15), character(1))",
      "as.character(v)"
    )),
    tests = "pk_history_units"
  ),
  list(
    id = "units-by-number-na", what = "a missing number in `by` written as the text NA, so a unit",
    file = "R/pk_history_units.R",
    edits = list(c(
      "value[is.na(v) | !grepl(",
      "value[!grepl("
    )),
    tests = "pk_history_units"
  ),
  list(
    id = "units-by-blank", what = "a blank `by` value, or white space alone, taken as a round",
    file = "R/pk_history_units.R",
    edits = list(c(
      "value[is.na(v) | !grepl(\"[^\\\\h\\\\v]\", value, perl = TRUE)]",
      "value[is.na(v)]"
    )),
    tests = "pk_history_units"
  ),
  list(
    id = "units-cuts-count-type", what = "a made row's `count` written as a double over an integer column",
    file = "R/pk_history_units.R",
    edits = list(c(
      "    blank$count[] <- NA\n",
      "    blank$count <- NA_real_\n"
    )),
    tests = "pk_history_units"
  ),
  list(
    id = "units-by-na", what = "a row with no `by` value let through",
    file = "R/pk_history_units.R",
    edits = list(c(
      "  if (anyNA(value)) {",
      "  if (FALSE) {"
    )),
    tests = "pk_history_units"
  ),
  list(
    id = "units-by-two", what = "a survey unit with two `by` values let through",
    file = "R/pk_history_units.R",
    edits = list(c(
      "  if (length(two)) {",
      "  if (FALSE) {"
    )),
    tests = "pk_history_units"
  ),
  list(
    id = "units-label-clash", what = "two places and values with one unit name let through",
    file = "R/pk_history_units.R",
    edits = list(c(
      "  if (length(clash)) {",
      "  if (FALSE) {"
    )),
    tests = "pk_history_units"
  ),
  list(
    id = "units-cuts-form", what = "a cut not written MM-DD let through",
    file = "R/pk_history_units.R",
    edits = list(c(
      "form <- !grepl(\"^[0-9]{2}-[0-9]{2}$\", cuts)",
      "form <- rep(FALSE, length(cuts))"
    )),
    tests = "pk_history_units"
  ),
  list(
    id = "units-cuts-day", what = "a cut on a day not in every year let through",
    file = "R/pk_history_units.R",
    edits = list(c(
      "  off <- is.na(day)",
      "  off <- rep(FALSE, length(cuts))"
    )),
    tests = "pk_history_units"
  ),
  list(
    id = "units-cuts-repeat", what = "a cut given twice let through",
    file = "R/pk_history_units.R",
    edits = list(c(
      "  if (anyDuplicated(cuts)) {",
      "  if (FALSE) {"
    )),
    tests = "pk_history_units"
  ),
  list(
    id = "units-cuts-unsorted", what = "the cut instants left in the order the cuts were given",
    file = "R/pk_history_units.R",
    edits = list(c(
      "at <- sort(as.numeric(as.POSIXct(",
      "at <- (as.numeric(as.POSIXct("
    )),
    tests = "pk_history_units"
  ),
  list(
    id = "units-cuts-no-start", what = "a survey unit with no `start` let through to the cuts",
    file = "R/pk_history_units.R",
    edits = list(c(
      "  if (anyNA(begin)) {",
      "  if (FALSE) {"
    )),
    tests = "pk_history_units"
  ),
  list(
    id = "units-cuts-end-on-cut", what = "a deployment that ends on a cut given a piece of no length there",
    file = "R/pk_history_units.R",
    edits = list(c(
      "last <- pmax(first, findInterval(finish, at, left.open = TRUE))",
      "last <- pmax(first, findInterval(finish, at))"
    )),
    tests = "pk_history_units"
  ),
  list(
    id = "units-cuts-detection-earlier", what = "a detection on a cut put in the earlier piece",
    file = "R/pk_history_units.R",
    edits = list(c(
      "findInterval(as.numeric(x$time) + clock, at)",
      "findInterval(as.numeric(x$time) + clock, at, left.open = TRUE)"
    )),
    tests = "pk_history_units"
  ),
  list(
    id = "units-cuts-end-clamp", what = "a detection on a deployment's end put past its last piece",
    file = "R/pk_history_units.R",
    edits = list(c(
      "piece <- pmin(pmax(piece, first[ui]), last[ui])",
      "piece <- pmax(piece, first[ui])"
    )),
    tests = "pk_history_units"
  ),
  list(
    id = "units-cuts-untimed", what = "a detection with no time in a deployment the cuts divide spread over its pieces",
    file = "R/pk_history_units.R",
    edits = list(c(
      "  if (any(untimed)) {",
      "  if (FALSE) {"
    )),
    tests = "pk_history_units"
  ),
  list(
    id = "units-cuts-spread-recycled", what = "rows spread over the pieces given the first piece of another deployment",
    file = "R/pk_history_units.R",
    edits = list(c(
      "rep(first[ui[spread]], n[ui[spread]]) + sequence(",
      "first[ui[spread]] + sequence("
    )),
    tests = "pk_history_units"
  ),
  list(
    id = "units-cuts-empty-piece", what = "a piece left with no row left out, so read as not surveyed",
    file = "R/pk_history_units.R",
    edits = list(c(
      "  if (nrow(empty)) {",
      "  if (FALSE) {"
    )),
    tests = "pk_history_units"
  ),
  list(
    id = "units-cuts-event-carried", what = "a detection's event carried onto a made row",
    file = "R/pk_history_units.R",
    edits = list(c(
      "keep <- col != \"event\" & units_agree(",
      "keep <- units_agree("
    )),
    tests = "pk_history_units"
  ),
  list(
    id = "units-cuts-all-agree", what = "a column the deployment's rows differ on carried onto a made row",
    file = "R/pk_history_units.R",
    edits = list(c(
      "tabulate(ui[pair], max(ui)) == 1L",
      "rep(TRUE, max(ui))"
    )),
    tests = "pk_history_units"
  ),
  list(
    id = "units-cuts-effort-everywhere", what = "effort rescaled on a deployment no cut divides",
    file = "R/pk_history_units.R",
    edits = list(c(
      "cut_here <- n[u] > 1L",
      "cut_here <- rep(TRUE, length(u))"
    )),
    tests = "pk_history_units"
  ),
  list(
    id = "units-cuts-effort-unshared", what = "a cut deployment's effort given whole to each piece",
    file = "R/pk_history_units.R",
    edits = list(c(
      "out$effort[cut_here] * (piece_end - piece_start)[cut_here] / length_all[cut_here]",
      "out$effort[cut_here]"
    )),
    tests = "pk_history_units"
  ),
  list(
    id = "units-cuts-piece-times", what = "a piece keeping its deployment's start and end",
    file = "R/pk_history_units.R",
    edits = list(c(
      "  out$start <- in_utc(piece_start)\n",
      ""
    )),
    tests = "pk_history_units"
  ),
  list(
    id = "units-cuts-unchecked", what = "the cut table returned without the check's order",
    file = "R/pk_history_units.R",
    edits = list(c(
      "  pk_records_check(out)\n}",
      "  out\n}"
    )),
    tests = "pk_history_units"
  ),
  list(
    id = "share-range", what = "a `min_share` outside 0 to 1 let through",
    file = "R/pk_history_build.R",
    edits = list(c(
      "  chk::chk_range(min_share, c(0, 1))\n",
      ""
    )),
    tests = "pk_history_build"
  ),
  list(
    id = "share-with-visit", what = "a `min_share` with visits that are not days let through",
    file = "R/pk_history_build.R",
    edits = list(c(
      "    if (min_share != 0) {",
      "    if (FALSE) {"
    )),
    tests = "pk_history_build"
  ),
  list(
    id = "share-overlap-summed", what = "cameras out together counted twice",
    file = "R/pk_history_build.R",
    edits = list(c(
      "pmax(0, e - pmax(b, before))",
      "pmax(0, e - b)"
    )),
    tests = "pk_history_build"
  ),
  list(
    id = "share-before-carried", what = "the reach of one cell's units carried into the next",
    file = "R/pk_history_build.R",
    edits = list(c(
      "  before[!duplicated(cell)] <- -Inf\n",
      ""
    )),
    tests = "pk_history_build"
  ),
  list(
    id = "share-end-instant", what = "an end counted as an instant, so a day ending 23:59:59 is short a second",
    file = "R/pk_history_build.R",
    edits = list(c(
      "e <- pmin(floor(w$finish[w$unit]) + 1,",
      "e <- pmin(w$finish[w$unit],"
    )),
    tests = "pk_history_build"
  ),
  list(
    id = "share-at-bar", what = "a visit exactly at the share left out",
    file = "R/pk_history_build.R",
    edits = list(c(
      "cell$seconds / (days * 86400) < min_share",
      "cell$seconds / (days * 86400) <= min_share"
    )),
    tests = "pk_history_build"
  ),
  list(
    id = "share-detections-kept", what = "a short visit that detected kept, so detection reads high",
    file = "R/pk_history_build.R",
    edits = list(c(
      "out[cbind(cell$row, cell$period + 1)[short, , drop = FALSE]] <- NA_integer_",
      "at <- cbind(cell$row, cell$period + 1)[short, , drop = FALSE]\n    out[at][out[at] %in% 0L] <- NA_integer_"
    )),
    tests = "pk_history_build"
  ),
  # ---- the cameras' clock (peek#121)
  list(
    id = "wi-offset-sign", what = "the offset added, not taken off, on the way to UTC",
    file = "R/pk_records_wi.R",
    edits = list(c(
      "shift <- function(v, h) v - ifelse(is.na(h), 0, h) * 3600",
      "shift <- function(v, h) v + ifelse(is.na(h), 0, h) * 3600"
    )),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-offset-before-checks", what = "the deployments moved to UTC before the checks read their dates",
    file = "R/pk_records_wi.R",
    edits = list(c(
      "  checks <- wi_checks(b, rec)\n",
      paste0(
        "  h <- ifelse(is.na(b$deployments$utc_offset), 0, b$deployments$utc_offset) * 3600\n",
        "  b$deployments$start <- b$deployments$start - h\n",
        "  b$deployments$end <- b$deployments$end - h\n",
        "  checks <- wi_checks(b, rec)\n"
      )
    )),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-offset-order", what = "offsets named by deployment matched by their order",
    file = "R/records-wi.R",
    edits = list(c(
      "unname(as.numeric(utc_offset[kept]))",
      "unname(as.numeric(utc_offset))[seq_along(kept)]"
    )),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-offset-attr-unmoved", what = "the deployments beside the table left on the cameras' clock",
    file = "R/pk_records_wi.R",
    edits = list(c(
      "start = shift(dep$start, dep$utc_offset), end = shift(dep$end, dep$utc_offset),",
      "start = dep$start, end = dep$end,"
    )),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-offset-unmarked", what = "a read with no offset marked as one on UTC",
    file = "R/records-wi.R",
    edits = list(c(
      "if (is.null(utc_offset)) return(rep(NA_real_, length(kept)))",
      "if (is.null(utc_offset)) return(rep(0, length(kept)))"
    )),
    tests = "pk_records_wi|pk_history_times"
  ),
  list(
    id = "wi-offset-finite", what = "an offset that is missing or not finite let through to an unclear stop",
    file = "R/records-wi.R",
    edits = list(c(
      "if (!is.numeric(utc_offset) || !length(utc_offset) || any(!is.finite(utc_offset))) {",
      "if (!is.numeric(utc_offset) || !length(utc_offset)) {"
    )),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-offset-range", what = "an offset outside -12 to 14 let through",
    file = "R/records-wi.R",
    edits = list(c(
      "if (out[1] < records_offset_range[1] || out[2] > records_offset_range[2]) {",
      "if (FALSE) {"
    )),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-offset-range-edge", what = "the offsets at -12 and 14 refused",
    file = "R/records-wi.R",
    edits = list(c(
      "if (out[1] < records_offset_range[1] || out[2] > records_offset_range[2]) {",
      "if (out[1] <= records_offset_range[1] || out[2] >= records_offset_range[2]) {"
    )),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-offset-unnamed", what = "several offsets with no names let through to an unclear stop",
    file = "R/records-wi.R",
    edits = list(c("    if (length(utc_offset) > 1L) {", "    if (FALSE) {")),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-offset-partly-named", what = "an offset with no name among named ones let through to an unclear stop",
    file = "R/records-wi.R",
    edits = list(c("if (any(is.na(nm) | !nzchar(nm))) {", "if (FALSE) {")),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-offset-twice", what = "a deployment named twice in the offsets let through",
    file = "R/records-wi.R",
    edits = list(c("if (anyDuplicated(nm)) wi_abort(", "if (FALSE) wi_abort(")),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-offset-unknown", what = "an offset for a deployment the bundle lacks let through",
    file = "R/records-wi.R",
    edits = list(c("odd <- setdiff(nm, ids)", "odd <- character()")),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-offset-dropped", what = "an offset for a deployment a fix dropped refused",
    file = "R/pk_records_wi.R",
    edits = list(c(
      "wi_offset_read(utc_offset, ids, dep$deployment_id)",
      "wi_offset_read(utc_offset, dep$deployment_id, dep$deployment_id)"
    )),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-offset-gone", what = "a deployment left with no offset read with none",
    file = "R/records-wi.R",
    edits = list(c("gone <- setdiff(kept, nm)", "gone <- character()")),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-check-offset-none", what = "a read with no offset not found",
    file = "R/records-wi-checks.R",
    edits = list(c("if (any(given)) \"info\" else \"found\", sum(given))", "\"info\", sum(given))")),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-check-offset-hours", what = "the offset's bar at 4.1 hours from the longitude's, not 4",
    file = "R/records-wi-checks.R",
    edits = list(c("%% 24 - 12) > 4", "%% 24 - 12) > 4.1")),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-check-offset-round", what = "the offset's distance from the longitude's not taken round the clock",
    file = "R/records-wi-checks.R",
    edits = list(c(
      "far <- judged & abs(((dep$utc_offset - dep$longitude / 15) + 12) %% 24 - 12) > 4",
      "far <- judged & abs(dep$utc_offset - dep$longitude / 15) > 4"
    )),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-check-offset-no-longitude", what = "a deployment with no longitude judged, so its missing distance stops the read",
    file = "R/records-wi-checks.R",
    edits = list(c("judged <- given & !is.na(dep$longitude)", "judged <- given")),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-check-offset-unjudged", what = "no offset to judge read as a pass",
    file = "R/records-wi-checks.R",
    edits = list(c("if (!any(judged)) \"info\" else seen(sum(far)), sum(far))", "seen(sum(far)), sum(far))")),
    tests = "pk_records_wi"
  ),
  list(
    id = "times-offset-stop", what = "a timed detection on a camera's clock read as UTC",
    file = "R/pk_history_times.R",
    edits = list(c("  if (\"utc_offset\" %in% names(x)) {", "  if (FALSE) {")),
    tests = "pk_history_times"
  ),
  list(
    id = "times-offset-untimed", what = "a detection with no time stopped on its missing offset",
    file = "R/pk_history_times.R",
    edits = list(c(
      "n <- sum(x$detected %in% 1L & !is.na(x$time) & is.na(x$utc_offset))",
      "n <- sum(x$detected %in% 1L & is.na(x$utc_offset))"
    )),
    tests = "pk_history_times"
  ),
  # ---- what the read drops, and a camera whose clock reset (peek#126, peek#153)
  list(
    id = "wi-dropped-orphan", what = "the pictures of a missing deployment left out of the dropped table",
    file = "R/pk_records_wi.R",
    edits = list(
      c(
        "  lost$orphan <- img[orphan, , drop = FALSE]\n",
        ""
      )
    ),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-dropped-no-timestamp", what = "the detections with no time left out of the dropped table",
    file = "R/pk_records_wi.R",
    edits = list(
      c(
        "  lost$no_timestamp <- det[no_ts, , drop = FALSE]\n",
        ""
      )
    ),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-dropped-no-name", what = "the pictures that name nothing left out of the dropped table",
    file = "R/pk_records_wi.R",
    edits = list(
      c(
        "  lost$no_name <- det[no_name, , drop = FALSE]\n",
        ""
      )
    ),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-dropped-outside", what = "the detections outside their deployment left out of the dropped table",
    file = "R/pk_records_wi.R",
    edits = list(
      c(
        "  lost$outside <- det[outside, , drop = FALSE]\n",
        "  lost$outside <- det[0, , drop = FALSE]\n"
      )
    ),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-dropped-model", what = "the detections the model alone made left out of the dropped table",
    file = "R/pk_records_wi.R",
    edits = list(
      c(
        "  lost$model_only <- det[model, , drop = FALSE]\n",
        ""
      )
    ),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-dropped-reason", what = "a picture with no time given the reason of one that names nothing",
    file = "R/pk_records_wi.R",
    edits = list(
      c(
        "  reason <- rep(names(lost), vapply(lost, nrow, 1L))\n",
        paste0(
          "  reason <- rep(names(lost), vapply(lost, nrow, 1L))\n",
          "  reason[reason == \"no_timestamp\"] <- \"no_name\"\n"
        )
      )
    ),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-dropped-reason-order", what = "a picture given the second of the reasons it was dropped for",
    file = "R/pk_records_wi.R",
    edits = list(
      c(
        "  lost$no_name <- det[no_name, , drop = FALSE]\n  det <- det[!no_name, , drop = FALSE]\n",
        paste0(
          "  no_name <- no_name & det$timestamp >= dep$start[match(det$deployment_id, dep$deployment_id)]\n",
          "  rec$no_name <- sum(no_name)\n",
          "  lost$no_name <- det[no_name, , drop = FALSE]\n",
          "  det <- det[!no_name, , drop = FALSE]\n"
        )
      )
    ),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-dropped-side", what = "a picture before its deployment said to be after it",
    file = "R/pk_records_wi.R",
    edits = list(
      c(
        "  side[which(early)] <- \"before\"\n  side[which(late)] <- \"after\"\n",
        "  side[which(early)] <- \"after\"\n  side[which(late)] <- \"before\"\n"
      )
    ),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-dropped-gap-end", what = "the days outside a deployment counted from its other end",
    file = "R/pk_records_wi.R",
    edits = list(
      c(
        "days(dep$end[k], d$timestamp)[which(late)]",
        "days(dep$start[k], d$timestamp)[which(late)]"
      )
    ),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-dropped-time-unmoved", what = "a dropped picture's time left on the camera's clock",
    file = "R/pk_records_wi.R",
    edits = list(
      c(
        "  dropped$time <- shift(dropped$time, dropped$utc_offset)\n",
        ""
      )
    ),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-dropped-orphan-moved", what = "a picture of no known deployment moved by another's offset",
    file = "R/pk_records_wi.R",
    edits = list(
      c(
        "  dropped$time <- shift(dropped$time, dropped$utc_offset)\n",
        paste0(
          "  h <- dropped$utc_offset\n",
          "  dropped$time <- shift(dropped$time, ifelse(is.na(h), dep$utc_offset[1], h))\n"
        )
      )
    ),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-dropped-merged", what = "the dropped rows of one second listed as one",
    file = "R/pk_records_wi.R",
    edits = list(
      c(
        "  dropped <- wi_dropped(lost, dep)\n",
        paste0(
          "  dropped <- wi_dropped(lost, dep)\n",
          "  dropped <- dropped[!duplicated(dropped[c(\"deployment_id\", \"taxon\", \"time\")]), ]\n",
          "  rownames(dropped) <- NULL\n"
        )
      )
    ),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-dropped-order", what = "the dropped rows left in the order of their reasons",
    file = "R/pk_records_wi.R",
    edits = list(
      c(
        "  out <- out[order(k, at, d$row, method = \"radix\", na.last = TRUE), , drop = FALSE]\n",
        ""
      )
    ),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-dropped-orphan-order", what = "the pictures of no known deployment put in the order of their times",
    file = "R/pk_records_wi.R",
    edits = list(
      c(
        "  at[is.na(k)] <- NA\n",
        ""
      )
    ),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-dropped-types", what = "a taxon of no images left a logical",
    file = "R/pk_records_wi.R",
    edits = list(
      c(
        paste0(
          "  img$taxon <- as.character(\n",
          "    ifelse(!is.na(img$genus) & !is.na(img$species), paste(img$genus, img$species), ",
          "img$common_name)\n",
          "  )\n"
        ),
        paste0(
          "  img$taxon <- ifelse(!is.na(img$genus) & !is.na(img$species), paste(img$genus, ",
          "img$species), img$common_name)\n"
        )
      )
    ),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-dropped-absent", what = "the dropped table left off the read",
    file = "R/pk_records_wi.R",
    edits = list(
      c(
        "  attr(x, \"dropped\") <- dropped\n",
        ""
      )
    ),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-shift-sign", what = "a reset camera's pictures moved the wrong way",
    file = "R/records-wi.R",
    edits = list(
      c(
        "difftime(to[i], from[i], units = \"secs\")",
        "difftime(from[i], to[i], units = \"secs\")"
      )
    ),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-shift-window-from", what = "a shift's window open at its start whatever it says",
    file = "R/records-wi.R",
    edits = list(
      c(
        "    if (!is.na(open[i])) own <- own[written[own] >= open[i]]\n",
        ""
      )
    ),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-shift-window-to", what = "a shift's window open at its end whatever it says",
    file = "R/records-wi.R",
    edits = list(
      c(
        "    if (!is.na(close[i])) own <- own[written[own] <= close[i]]\n",
        ""
      )
    ),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-shift-edge-from", what = "the first picture of a shift's window left out",
    file = "R/records-wi.R",
    edits = list(
      c(
        "written[own] >= open[i]",
        "written[own] > open[i]"
      )
    ),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-shift-edge-to", what = "the last picture of a shift's window left out",
    file = "R/records-wi.R",
    edits = list(
      c(
        "written[own] <= close[i]",
        "written[own] < close[i]"
      )
    ),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-shift-window-moved", what = "a window matched on times another shift has moved",
    file = "R/records-wi.R",
    edits = list(
      c(
        "  for (i in seq_len(nrow(sh))) {\n    id <- sh$deployment_id[i]\n",
        "  for (i in seq_len(nrow(sh))) {\n    written <- b$images$timestamp\n    id <- sh$deployment_id[i]\n"
      )
    ),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-shift-overlap", what = "a picture in two windows moved by both",
    file = "R/records-wi.R",
    edits = list(
      c(
        "    if (any(moved[own])) wi_abort(",
        "    if (FALSE) wi_abort("
      )
    ),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-shift-dates", what = "a picture moved to a date outside its deployment let through",
    file = "R/records-wi.R",
    edits = list(
      c(
        "    if (any(out)) {\n      wi_abort(\n        \"`fixes`: moving \"",
        "    if (FALSE) {\n      wi_abort(\n        \"`fixes`: moving \""
      )
    ),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-shift-dates-start", what = "a picture moved to a date before its deployment let through",
    file = "R/records-wi.R",
    edits = list(
      c(
        "    out <- day < as.Date(b$deployments$start[k], tz = \"UTC\") | day > as.Date",
        "    out <- day > as.Date"
      )
    ),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-shift-dates-by-time", what = "a picture moved to minutes before the start time refused, not dropped",
    file = "R/records-wi.R",
    edits = list(
      c(
        "    out <- day < as.Date(b$deployments$start[k], tz = \"UTC\") |",
        "    out <- now < b$deployments$start[k] |"
      )
    ),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-shift-from", what = "a shift that names no picture's time let through",
    file = "R/records-wi.R",
    edits = list(
      c(
        "    if (!from[i] %in% written[own]) {\n",
        "    if (FALSE) {\n"
      )
    ),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-shift-before-fixes", what = "a shift held to the dates the other fixes replace",
    file = "R/pk_records_wi.R",
    edits = list(
      c(
        paste0(
          "  b <- wi_fixes_apply(b, fixes)\n",
          "  b$deployments <- wi_deployments_type(b$deployments)\n",
          "  b <- wi_shift_apply(b, fixes)\n"
        ),
        paste0(
          "  typed <- b\n",
          "  typed$deployments <- wi_deployments_type(b$deployments)\n",
          "  s <- wi_shift_apply(typed, fixes)\n",
          "  b$images <- s$images\n",
          "  b <- wi_fixes_apply(b, fixes)\n",
          "  b$fixes <- c(b$fixes, s$fixes)\n",
          "  b$deployments <- wi_deployments_type(b$deployments)\n"
        )
      )
    ),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-shift-uncounted", what = "the pictures a fix moved not counted",
    file = "R/records-wi.R",
    edits = list(
      c(
        "  b$fixes$moved <- sum(moved)\n",
        "  b$fixes$moved <- 0L\n"
      )
    ),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-shift-count-rows", what = "a check of moved pictures that counts the fixes",
    file = "R/records-wi.R",
    edits = list(
      c(
        "  b$fixes$moved <- sum(moved)\n",
        "  b$fixes$moved <- nrow(sh)\n"
      )
    ),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-shift-deployments", what = "the shifts of one deployment counted as deployments",
    file = "R/records-wi.R",
    edits = list(
      c(
        "  b$fixes$moved_in <- length(unique(sh$deployment_id))\n",
        "  b$fixes$moved_in <- nrow(sh)\n"
      )
    ),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-shift-other-field", what = "a window on a field that moves no picture let through",
    file = "R/records-wi.R",
    edits = list(
      c(
        "  if (any(odd)) {\n    wi_abort(\"`fixes` has a window on \"",
        "  if (FALSE) {\n    wi_abort(\"`fixes` has a window on \""
      )
    ),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-shift-dropped", what = "a shift of a deployment another fix drops let through to an unclear stop",
    file = "R/records-wi.R",
    edits = list(
      c(
        "  if (length(both)) wi_abort(",
        "  if (FALSE) wi_abort("
      )
    ),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-shift-empty", what = "a shift with an empty from or to let through to an unclear stop",
    file = "R/records-wi.R",
    edits = list(
      c(
        "  if (any(none)) wi_abort(\"`fixes`: \", sh$deployment_id[none][1], \" timestamp needs",
        "  if (FALSE) wi_abort(\"`fixes`: \", sh$deployment_id[none][1], \" timestamp needs"
      )
    ),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-shift-window-time", what = "a window end that is no time read as open",
    file = "R/records-wi.R",
    edits = list(
      c(
        paste0(
          "  open <- wi_time(empty(sh$window_from), \"`fixes` window_from\")\n",
          "  close <- wi_time(empty(sh$window_to), \"`fixes` window_to\")\n"
        ),
        paste0(
          "  at <- function(v) as.POSIXct(empty(v), format = \"%Y-%m-%d %H:%M:%S\", tz = \"UTC\")\n",
          "  open <- at(sh$window_from)\n",
          "  close <- at(sh$window_to)\n"
        )
      )
    ),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-shift-window-absent", what = "a fixes table without the window columns refused",
    file = "R/records-wi.R",
    edits = list(
      c(
        "  for (w in setdiff(wi_fix_window, names(fixes))) fixes[[w]] <- rep(\"\", nrow(fixes))\n",
        ""
      )
    ),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-shift-window-space", what = "a window of white space alone read as a time",
    file = "R/records-wi.R",
    edits = list(
      c(
        "replace(v, !nzchar(wi_strip(v)), NA)",
        "replace(v, !nzchar(v), NA)"
      )
    ),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-shift-no-time", what = "a picture with no time counted as moved",
    file = "R/records-wi.R",
    edits = list(
      c(
        "    own <- which(b$images$deployment_id == id & !is.na(written))\n",
        "    own <- which(b$images$deployment_id == id)\n"
      ),
      c(
        "written[own] >= open[i]]\n",
        "is.na(written[own]) | written[own] >= open[i]]\n"
      ),
      c(
        "    out <- day <",
        "    day[is.na(day)] <- as.Date(b$deployments$start[k], tz = \"UTC\")\n    out <- day <"
      )
    ),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-shift-fix-counted", what = "a shift counted among the fixes that change a deployment",
    file = "R/records-wi.R",
    edits = list(
      c(
        "changed = sum(!ch$field %in% wi_fix_pictures)",
        "changed = sum(!ch$field %in% \"drop_files\")"
      )
    ),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-shift-twice", what = "two windows of one deployment refused as one field fixed twice",
    file = "R/records-wi.R",
    edits = list(
      c(
        "  ch <- f[!f$field %in% c(\"accept\", wi_fix_pictures), , drop = FALSE]\n",
        "  ch <- f[!f$field %in% c(\"accept\", \"drop_files\"), , drop = FALSE]\n"
      )
    ),
    tests = "pk_records_wi"
  ),
  # ---- a run of pictures filed under the wrong deployment, and the check that finds one (#162)
  list(
    id = "wi-files-first", what = "the first picture of a run left in",
    file = "R/records-wi.R",
    edits = list(
      c(
        "at >= ends[1] &",
        "at > ends[1] &"
      )
    ),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-files-last", what = "the last picture of a run left in",
    file = "R/records-wi.R",
    edits = list(
      c(
        "at <= ends[2]",
        "at < ends[2]"
      )
    ),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-files-text", what = "file names in the order of their text",
    file = "R/records-wi.R",
    edits = list(
      c(
        "match(name, u[do.call(order, c(key, list(u, method = \"radix\")))])",
        "match(name, sort(u, method = \"radix\"))"
      )
    ),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-files-double", what = "the numbers of a file name compared as doubles",
    file = "R/records-wi.R",
    edits = list(
      c(
        "function(j) paste0(strrep(\"0\", max(nchar(num[, j])) - nchar(num[, j])), num[, j]))",
        "function(j) as.numeric(num[, j]))"
      )
    ),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-files-ties", what = "two names of one number taken together",
    file = "R/records-wi.R",
    edits = list(
      c(
        "  match(name, u[do.call(order, c(key, list(u, method = \"radix\")))])\n",
        paste0(
          "  same <- do.call(paste, c(key, list(rep(\"\", length(u)))))\n",
          "  match(same[match(name, u)], sort(unique(same), method = \"radix\"))\n"
        )
      )
    ),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-files-number", what = "a run's file names taken as numbers, which are other names",
    file = "R/records-wi.R",
    edits = list(
      c(
        "  if (\"drop_files\" %in% fixes$field && !all(text)) {\n",
        "  if (FALSE) {\n"
      )
    ),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-files-number-empty", what = "an end left empty, read as a column of NA, taken for a number",
    file = "R/records-wi.R",
    edits = list(
      c(
        " || all(is.na(v)), NA)",
        ", NA)"
      )
    ),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-files-series", what = "a run that takes in names of another series",
    file = "R/records-wi.R",
    edits = list(
      c(
        "    own <- own[series(img$filename[own]) == series(from)]\n",
        ""
      )
    ),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-files-unnamed", what = "the pictures with no file name left out with a run",
    file = "R/records-wi.R",
    edits = list(
      c(
        "    gone[own] <- TRUE\n",
        "    gone[own] <- TRUE\n    gone[img$deployment_id %in% id & !wi_usable(img$filename)] <- TRUE\n"
      )
    ),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-files-usable", what = "the text NA taken as a run's file name",
    file = "R/records-wi.R",
    edits = list(
      c(
        "    own <- own[wi_usable(img$filename[own])]\n",
        "    own <- own[!is.na(img$filename[own])]\n"
      )
    ),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-files-one-row", what = "one row left out of a picture written as several",
    file = "R/records-wi.R",
    edits = list(
      c(
        "    gone[own] <- TRUE\n",
        "    gone[own[!duplicated(img$filename[own])]] <- TRUE\n"
      )
    ),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-files-blank", what = "the blank pictures of a run left in",
    file = "R/records-wi.R",
    edits = list(
      c(
        "    gone[own] <- TRUE\n",
        "    gone[own[img$is_blank[own] == 0L]] <- TRUE\n"
      )
    ),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-files-no-time", what = "the pictures of a run with no time left in",
    file = "R/records-wi.R",
    edits = list(
      c(
        "    gone[own] <- TRUE\n",
        "    gone[own[!is.na(img$timestamp[own])]] <- TRUE\n"
      )
    ),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-files-empty", what = "a run with an empty end let through to an unclear stop",
    file = "R/records-wi.R",
    edits = list(
      c(
        "    if (!nzchar(wi_strip(from)) || !nzchar(wi_strip(to))) {\n",
        "    if (FALSE) {\n"
      )
    ),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-files-lacks", what = "a run that ends at no picture of the deployment let through to an unclear stop",
    file = "R/records-wi.R",
    edits = list(
      c(
        "    if (length(lacks)) wi_abort(",
        "    if (FALSE) wi_abort("
      )
    ),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-files-no-order", what = "two names with no order between them let through to an unclear stop",
    file = "R/records-wi.R",
    edits = list(
      c(
        "    if (series(from) != series(to)) {\n",
        "    if (FALSE) {\n"
      )
    ),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-files-backwards", what = "a run written backwards let through",
    file = "R/records-wi.R",
    edits = list(
      c(
        "    if (ends[1] > ends[2]) wi_abort(",
        "    if (FALSE) wi_abort("
      )
    ),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-files-two-times", what = "a file name that stands at two times let through",
    file = "R/records-wi.R",
    edits = list(
      c(
        "    if (length(two)) {\n",
        "    if (FALSE) {\n"
      )
    ),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-files-back", what = "a run whose times go back let through",
    file = "R/records-wi.R",
    edits = list(
      c(
        "    if (length(back)) {\n",
        "    if (FALSE) {\n"
      )
    ),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-files-back-equal", what = "two pictures at one time read as a step back",
    file = "R/records-wi.R",
    edits = list(
      c(
        "diff(as.numeric(timed$timestamp)) < 0",
        "diff(as.numeric(timed$timestamp)) <= 0"
      )
    ),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-files-back-no-time", what = "a step back hidden by a picture with no time",
    file = "R/records-wi.R",
    edits = list(
      c(
        "unique(img[own[!is.na(img$timestamp[own])], ",
        "unique(img[own, "
      )
    ),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-files-back-rows", what = "a run's times read in the order of the file, not of the names",
    file = "R/records-wi.R",
    edits = list(
      c(
        "own[held][order(at[held])]",
        "own[held]"
      )
    ),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-files-overlap", what = "a picture in two runs let through",
    file = "R/records-wi.R",
    edits = list(
      c(
        "    if (any(gone[own])) wi_abort(",
        "    if (FALSE) wi_abort("
      )
    ),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-files-all", what = "runs that hold all a deployment has let through",
    file = "R/records-wi.R",
    edits = list(
      c(
        "  if (length(all_of)) {\n",
        "  if (FALSE) {\n"
      )
    ),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-files-dropped", what = "a run of a deployment another fix drops let through to an unclear stop",
    file = "R/records-wi.R",
    edits = list(
      c(
        "  if (length(gone)) {\n    wi_abort(\"`fixes` drops \"",
        "  if (FALSE) {\n    wi_abort(\"`fixes` drops \""
      )
    ),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-files-after-shift", what = "a run left out after a clock's fix has moved it",
    file = "R/records-wi.R",
    edits = list(
      c(
        "  wi_files_drop(b, fixes)\n}",
        "  b\n}"
      ),
      c(
        "  b$fixes$moved_in <- length(unique(sh$deployment_id))\n  b\n",
        "  b$fixes$moved_in <- length(unique(sh$deployment_id))\n  wi_files_drop(b, fixes)\n"
      )
    ),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-files-listed", what = "the pictures of a run listed as dropped",
    file = "R/records-wi.R",
    edits = list(
      c(
        "  b$images <- img[!gone, , drop = FALSE]\n",
        "  img$timestamp[gone] <- NA\n  b$images <- img\n"
      )
    ),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-files-uncounted", what = "the pictures of a run not counted",
    file = "R/records-wi.R",
    edits = list(
      c(
        "  b$fixes$files <- nrow(unique(img[gone, c(\"deployment_id\", \"filename\")]))\n",
        "  b$fixes$files <- 0L\n"
      )
    ),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-files-count-rows", what = "the rows of a run counted as its pictures",
    file = "R/records-wi.R",
    edits = list(
      c(
        "  b$fixes$files <- nrow(unique(img[gone, c(\"deployment_id\", \"filename\")]))\n",
        "  b$fixes$files <- sum(gone)\n"
      )
    ),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-files-count-names", what = "one file name in two deployments counted as one picture",
    file = "R/records-wi.R",
    edits = list(
      c(
        "  b$fixes$files <- nrow(unique(img[gone, c(\"deployment_id\", \"filename\")]))\n",
        "  b$fixes$files <- length(unique(img$filename[gone]))\n"
      )
    ),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-files-rows", what = "the pictures of a run counted as its rows",
    file = "R/records-wi.R",
    edits = list(
      c(
        "  b$fixes$files_rows <- sum(gone)\n",
        "  b$fixes$files_rows <- b$fixes$files\n"
      )
    ),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-files-deployments", what = "the runs of one deployment counted as deployments",
    file = "R/records-wi.R",
    edits = list(
      c(
        "  b$fixes$files_in <- length(unique(runs$deployment_id))\n",
        "  b$fixes$files_in <- nrow(runs)\n"
      )
    ),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-files-fix-counted", what = "a run counted among the fixes that change a deployment",
    file = "R/records-wi.R",
    edits = list(
      c(
        "changed = sum(!ch$field %in% wi_fix_pictures)",
        "changed = sum(!ch$field %in% \"timestamp\")"
      )
    ),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-files-twice", what = "two runs of one deployment refused as one field fixed twice",
    file = "R/records-wi.R",
    edits = list(
      c(
        "  ch <- f[!f$field %in% c(\"accept\", wi_fix_pictures), , drop = FALSE]\n",
        "  ch <- f[!f$field %in% c(\"accept\", \"timestamp\"), , drop = FALSE]\n"
      )
    ),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-shared-time-alone", what = "pictures of two names at one second taken for one picture",
    file = "R/records-wi.R",
    edits = list(
      c(
        "whole(img$filename[i]) * (length(i) + 1) + whole(at[i])",
        "whole(at[i])"
      )
    ),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-shared-name-alone", what = "pictures of one name at two times taken for one picture",
    file = "R/records-wi.R",
    edits = list(
      c(
        "whole(img$filename[i]) * (length(i) + 1) + whole(at[i])",
        "whole(img$filename[i])"
      )
    ),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-shared-minute", what = "pictures on a whole minute compared",
    file = "R/records-wi.R",
    edits = list(
      c(
        " & at %% 60 != 0",
        ""
      )
    ),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-shared-within", what = "a deployment's own rows of one picture taken for a pair",
    file = "R/records-wi.R",
    edits = list(
      c(
        " & !duplicated(key * (length(id) + 1) + k[i])",
        ""
      )
    ),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-shared-unnamed", what = "pictures with no file name compared",
    file = "R/records-wi.R",
    edits = list(
      c(
        "wi_usable(img$filename[i]) & ",
        ""
      )
    ),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-shared-moved", what = "pictures compared by the times a clock's fix moved them to",
    file = "R/records-wi.R",
    edits = list(
      c(
        "  at <- as.numeric(img$written)\n",
        "  at <- as.numeric(img$timestamp)\n"
      )
    ),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-shared-before-fixes", what = "the pictures of the bundle compared as if no fix were given",
    file = "R/pk_records_wi.R",
    edits = list(
      c(
        "  checks <- wi_checks(b, rec)\n",
        paste0(
          "  b$images <- wi_bundle_read(dir)$images\n  b$images$written <- b$images$timestamp\n",
          "  checks <- wi_checks(b, rec)\n"
        )
      )
    ),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-shared-orphan", what = "a deployment the bundle lacks compared",
    file = "R/records-wi.R",
    edits = list(
      c(
        "  k <- match(img$deployment_id, id)\n",
        "  id <- unique(c(id, img$deployment_id))\n  k <- match(img$deployment_id, id)\n"
      )
    ),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-shared-three", what = "a picture in three deployments counted as two pairs",
    file = "R/records-wi.R",
    edits = list(
      c(
        "    lag <- lag + 1L\n",
        "    break\n"
      )
    ),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-shared-pictures", what = "the pictures a pair shares not counted",
    file = "R/records-wi.R",
    edits = list(
      c(
        "tabulate(match(pair, u), length(u))",
        "rep(1L, length(u))"
      )
    ),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-shared-verdict", what = "pictures filed twice read as a pass",
    file = "R/records-wi-checks.R",
    edits = list(
      c(
        "seen(nrow(pairs)), nrow(pairs))",
        "\"pass\", nrow(pairs))"
      )
    ),
    tests = "pk_records_wi"
  ),
  # ---- a goodness-of-fit row for each statistic, and removal's site by site statistic (#109)
  list(
    id = "gof-rows-one-checks", what = "a removal fit named only the pooled goodness-of-fit row",
    file = "R/pk_fit_removal.R",
    edits = list(c("gof_checks.pk_removal <- function(fit) {\n  c(\"gof\", \"gof_sites\")\n}",
                   "gof_checks.pk_removal <- function(fit) {\n  \"gof\"\n}")),
    tests = "pk_diag_gof|pk_fit_removal"
  ),
  list(
    id = "gof-rows-nsim0-one", what = "a check not asked for (nsim = 0) left as one row whatever the statistics",
    file = "R/pk_diag_gof.R",
    edits = list(c(
      "if (nsim == 0) return(rows(function(k) not_run(k, \"not run (nsim = 0)\")))",
      "if (nsim == 0) return(not_run(\"gof\", \"not run (nsim = 0)\"))"
    )),
    tests = "pk_diag_gof|pk_fit_removal"
  ),
  list(
    id = "gof-rows-named-stops-all", what = "a reason given for one statistic read as the fit's, stopping every row",
    file = "R/pk_diag_gof.R",
    edits = list(c("if (!is.null(why) && is.null(names(why))) return(", "if (!is.null(why)) return(")),
    tests = "pk_diag_gof|pk_fit_removal"
  ),
  list(
    id = "gof-rows-unnamed-runs", what = "a reason for the fit read as no statistic's, so every row runs",
    file = "R/pk_diag_gof.R",
    edits = list(c("if (!is.null(why) && is.null(names(why))) return(", "if (FALSE) return(")),
    tests = "pk_diag_gof|pk_fit_removal"
  ),
  list(
    id = "gof-rows-unknown", what = "a reason for a statistic the model does not have let through",
    file = "R/pk_diag_gof.R",
    edits = list(c("if (length(setdiff(names(why), checks))) {", "if (FALSE) {")),
    tests = "pk_diag_gof"
  ),
  list(
    id = "gof-rows-first-statistic", what = "every row given the first statistic's simulated values",
    file = "R/pk_diag_gof.R",
    edits = list(c("    value[run]\n", "    stats::setNames(value[rep(run[1], length(run))], run)\n")),
    tests = "pk_diag_gof|pk_fit_removal"
  ),
  list(
    id = "gof-rows-shared-filter", what = "a survey one statistic cannot be computed on dropped for both",
    file = "R/pk_diag_gof.R",
    edits = list(c("ok <- is.finite(simulated[, k])", "ok <- stats::complete.cases(simulated)")),
    tests = "pk_diag_gof"
  ),
  list(
    id = "gof-checks-default", what = "a model with one statistic given a second row",
    file = "R/pk_diag_gof.R",
    edits = list(c("gof_checks.default <- function(fit) {\n  \"gof\"\n}",
                   "gof_checks.default <- function(fit) {\n  c(\"gof\", \"gof_other\")\n}")),
    tests = "pk_diag_gof"
  ),
  list(
    id = "rem-gof-sites-pooled", what = "the site by site statistic computed on the catch summed over the sites",
    file = "R/pk_fit_removal.R",
    edits = list(c(
      "  expected <- outer(rowSums(y), pi / sum(pi))\n  sum(((y - expected)^2 / expected)[expected > 0])\n",
      "  removal_chisq(y, pi)\n"
    )),
    tests = "pk_fit_removal|recovery-removal"
  ),
  list(
    id = "rem-gof-sites-empty-site", what = "a site that caught nothing divided by its expected 0",
    file = "R/pk_fit_removal.R",
    edits = list(c(
      "  expected <- outer(rowSums(y), pi / sum(pi))\n  sum(((y - expected)^2 / expected)[expected > 0])\n",
      "  expected <- outer(rowSums(y), pi / sum(pi))\n  sum((y - expected)^2 / expected)\n"
    )),
    tests = "pk_fit_removal"
  ),
  list(
    id = "rem-gof-two-passes-both",
    what = "the two-pass reason read as the fit's, so the site by site row is not run there",
    file = "R/pk_fit_removal.R",
    edits = list(c(
      "return(c(gof = \"with two passes, where the catch fell, the model fits the catch on each pass exactly\"))",
      "return(\"with two passes, where the catch fell, the model fits the catch on each pass exactly\")"
    )),
    tests = "pk_fit_removal|pk_diag_gof"
  ),
  list(
    id = "rem-gof-past-integers-after-two", what = "an abundance past the integer range read after the two-pass reason",
    file = "R/pk_fit_removal.R",
    edits = list(c(
      paste0(
        "  if (any(round(fit$fitted$N) > .Machine$integer.max)) {\n",
        "    return(\"a fitted abundance is beyond the whole numbers a survey can be simulated with\")\n",
        "  }\n",
        "  if (ncol(y) == 2) {\n",
        "    return(c(gof = \"with two passes, where the catch fell, ",
        "the model fits the catch on each pass exactly\"))\n",
        "  }\n"
      ),
      paste0(
        "  if (ncol(y) == 2) {\n",
        "    return(c(gof = \"with two passes, where the catch fell, ",
        "the model fits the catch on each pass exactly\"))\n",
        "  }\n",
        "  if (any(round(fit$fitted$N) > .Machine$integer.max)) {\n",
        "    return(\"a fitted abundance is beyond the whole numbers a survey can be simulated with\")\n",
        "  }\n"
      )
    )),
    tests = "pk_fit_removal"
  ),
  list(
    id = "rem-gof-choose-level-three", what = "the level of a candidate read at three passes only",
    file = "R/recovery-removal.R",
    edits = list(c("eligible <- rate(\"holds\") <= line & rate(\"holds_two\") <= line",
                   "eligible <- rate(\"holds\") <= line")),
    tests = "recovery-removal"
  ),
  list(
    id = "rem-gof-choose-no-tie", what = "two candidates within 2 Monte Carlo errors of each other told apart",
    file = "R/recovery-removal.R",
    edits = list(c("left & best - power <= facts$margin * error", "left & power == best")),
    tests = "recovery-removal"
  ),
  list(
    id = "rem-gof-choose-no-two", what = "a tie at three passes not read at two",
    file = "R/recovery-removal.R",
    edits = list(c("left <- best_of(rate(\"differs_two\"), left)", "left <- left")),
    tests = "recovery-removal"
  ),
  list(
    id = "rem-gof-choose-back", what = "a candidate that lost at three passes brought back at two",
    file = "R/recovery-removal.R",
    edits = list(c("left <- best_of(rate(\"differs_two\"), left)", "left <- best_of(rate(\"differs_two\"), eligible)")),
    tests = "recovery-removal"
  ),
  list(
    id = "rem-gof-choose-prefer", what = "a tie left given to the other candidate", file = "R/recovery-removal.R",
    edits = list(c("out(facts$prefer, \"prefer\")", "out(rev(facts$candidates)[1], \"prefer\")")),
    tests = "recovery-removal"
  ),
  list(
    id = "rem-gof-choose-none", what = "the first candidate chosen where none is eligible",
    file = "R/recovery-removal.R",
    edits = list(c("if (!any(eligible)) return(out(NA_character_, \"level\"))",
                   "if (!any(eligible)) return(out(facts$candidates[1], \"level\"))")),
    tests = "recovery-removal"
  ),
  list(
    id = "rem-gof-choose-unchecked", what = "a table without every candidate on every scenario read",
    file = "R/recovery-removal.R",
    edits = list(c("if (anyDuplicated(key(table)) || !all(key(whole) %in% key(table))) {", "if (FALSE) {")),
    tests = "recovery-removal"
  ),
  list(
    id = "rem-gof-scenario-two-passes", what = "the two-pass scenario where the model holds simulated at three passes",
    file = "R/recovery-removal.R",
    edits = list(c("holds_two = with(\"model holds, two passes\", passes = 2)",
                   "holds_two = with(\"model holds, two passes\", passes = 3)")),
    tests = "recovery-removal"
  ),
  list(
    id = "rem-gof-table-check", what = "every row of the goodness-of-fit table named the pooled check",
    file = "data-raw/recovery_run.R",
    edits = list(c("model = model, scenario = k, check = checks[j], what = s$what",
                   "model = model, scenario = k, check = \"gof\", what = s$what")),
    tests = "recovery-bundle"
  ),
  # ---- the floor on site detection above occupancy 0.5 (#102, #109)
  list(
    id = "ms-high-not-raised", what = "an occupancy's floor left below a lower occupancy's",
    file = "R/recovery-multiscale.R",
    edits = list(c("floor <- max(sort(facts$detection)[which(held)[1]], floors$detected)",
                   "floor <- sort(facts$detection)[which(held)[1]]")),
    tests = "recovery-multiscale-designs"
  ),
  list(
    id = "ms-high-skip", what = "an occupancy with no floor stepped over, and a higher one claimed",
    file = "R/recovery-multiscale.R",
    edits = list(c("    if (!any(held)) break\n", "    if (!any(held)) next\n")),
    tests = "recovery-multiscale-designs"
  ),
  list(
    id = "ms-high-at-only", what = "a floor read at its own detection, not at every detection above it too",
    file = "R/recovery-multiscale.R",
    edits = list(c("all(at$inside[at$detection >= d])", "all(at$inside[at$detection == d])")),
    tests = "recovery-multiscale-designs"
  ),
  list(
    id = "ms-high-margin", what = "a cell above 0.5 read as inside whatever its margin",
    file = "R/recovery-multiscale.R",
    edits = list(c("cells$inside <- cells$meets & !(cells$margin < facts$margin)", "cells$inside <- cells$meets")),
    tests = "recovery-multiscale-designs"
  ),
  list(
    id = "ms-high-unchecked", what = "the floor above 0.5 read on a table that is not the whole grid",
    file = "R/recovery-multiscale.R",
    edits = list(c(
      paste0(
        "  if (nrow(table) != nrow(whole) || anyDuplicated(key(table)) || !setequal(key(table), key(whole))) {\n",
        "    chk::abort_chk(\"The table must have one row for each occupancy, detection, number"
      ),
      paste0(
        "  if (FALSE) {\n",
        "    chk::abort_chk(\"The table must have one row for each occupancy, detection, number"
      )
    )),
    tests = "recovery-multiscale-designs"
  ),
  list(
    id = "ms-high-missing", what = "the floor above 0.5 read on a table with a verdict or a margin missing",
    file = "R/recovery-multiscale.R",
    edits = list(c(
      "detection, number of samples and number of sites.\")\n  }\n  if (anyNA(table[c(\"meets\", \"margin\")])) chk",
      "detection, number of samples and number of sites.\")\n  }\n  if (FALSE) chk"
    )),
    tests = "recovery-multiscale-designs"
  ),
  list(
    id = "ms-high-fallback", what = "the range's high end claimed at 0.7 where no occupancy above 0.5 has a floor",
    file = "R/recovery-multiscale.R",
    edits = list(c("if (nrow(floors)) max(floors$psi) else recovery_rule_multiscale[[\"psi_high\"]]",
                   "if (nrow(floors)) max(floors$psi) else 0.7")),
    tests = "recovery-multiscale-designs"
  ),
  list(
    id = "ms-high-theta", what = "the cells above 0.5 given theta for three samples whatever their number",
    file = "R/recovery-multiscale.R",
    edits = list(c("out$theta <- (1 - (1 - out$detection)^(1 / out$samples))",
                   "out$theta <- (1 - (1 - out$detection)^(1 / 3))")),
    tests = "recovery-multiscale-designs"
  ),
  list(
    id = "ms-inrule-between", what = "an occupancy on a grid value read against the next value's floor",
    file = "R/recovery-multiscale.R",
    edits = list(c("c(rule[[\"psi_high\"]], high$psi), left.open = TRUE)",
                   "c(rule[[\"psi_high\"]], high$psi), left.open = FALSE)")),
    tests = "recovery-multiscale-designs"
  ),
  list(
    id = "ms-inrule-above-top", what = "an occupancy above every floor's read as inside",
    file = "R/recovery-multiscale.R",
    edits = list(
      c("  floor[x$psi > top] <- Inf\n", ""),
      c("psi = x$psi >= rule[[\"psi_low\"]] & x$psi <= top,", "psi = x$psi >= rule[[\"psi_low\"]],")
    ),
    tests = "recovery-multiscale-designs"
  ),
  list(
    id = "ms-inrule-exact", what = "a kind built at a floor read as under it by its last bit",
    file = "R/recovery-multiscale.R",
    edits = list(c("detected = x$detected >= floor - 1e-9,", "detected = x$detected >= floor,")),
    tests = "recovery-multiscale-designs"
  ),
  list(
    id = "ms-inrule-unordered", what = "a table of floors out of order read as if in order",
    file = "R/recovery-multiscale.R",
    edits = list(c("if (is.unsorted(high$psi, strictly = TRUE) || any(high$psi <= rule[[\"psi_high\"]])) {",
                   "if (FALSE) {")),
    tests = "recovery-multiscale-designs"
  ),
  list(
    id = "ms-inrule-theta-high", what = "theta above the rule's ceiling read as inside",
    file = "R/recovery-multiscale.R",
    edits = list(c("theta = x$theta >= rule[[\"theta_low\"]] & x$theta <= rule[[\"theta_high\"]],",
                   "theta = x$theta >= rule[[\"theta_low\"]],")),
    tests = "recovery-multiscale-designs|recovery-multiscale(-hard)?$"
  ),
  list(
    id = "ms-high-constant", what = "the package's floor above 0.5 not the samples run's answer",
    file = "R/recovery-multiscale.R",
    edits = list(c("recovery_rule_multiscale_high <- data.frame(psi = c(0.6, 0.7), detected = c(0.96, 0.98))",
                   "recovery_rule_multiscale_high <- data.frame(psi = 0.6, detected = 0.96)")),
    tests = "recovery-bundle"
  ),
  # ---- Latin-1 names in the history steps (#140): each fix of a key or a label is planted by
  # the spelling it was written for
  list(
    id = "records-key-pasted", what = "a unit's key pasted from its text, so a name in two spellings is two units in a C locale",
    file = "R/records-columns.R",
    edits = list(c(
      "  k <- do.call(paste, c(lapply(x[cols], function(v) match(v, unique(v))), sep = \" \"))",
      "  k <- do.call(paste, c(x[cols], sep = \"\\002\"))"
    )),
    tests = "pk_records_check|pk_effort_tally|pk_history_units"
  ),
  list(
    id = "records-text-escaped", what = "a unit's name from Latin-1 text written as the escape its bytes paste to",
    file = "R/records-columns.R",
    edits = list(c("  if (any(l)) v[l] <- enc2utf8(v[l])\n  v\n}", "  v\n}")),
    tests = "pk_records_check|pk_history_units|pk_history_build"
  ),
  list(
    id = "records-label-unknown-converted", what = "a unit's name from text of unknown encoding rewritten as escapes in a C locale",
    file = "R/records-columns.R",
    edits = list(c("  l <- !is.na(v) & Encoding(v) == \"latin1\"\n  if (any(l))", "  l <- !is.na(v)\n  if (any(l))")),
    tests = "pk_records_check|pk_history_units|pk_history_build"
  ),
  list(
    id = "check-pair-pasted", what = "a unit's taxon keyed by pasted text, so a taxon in two spellings is two",
    file = "R/pk_records_check.R",
    edits = list(c(
      "  pair <- records_key(data.frame(unit = unit, taxon = x$taxon), c(\"unit\", \"taxon\"))",
      "  pair <- paste(unit, x$taxon, sep = \"\\002\")"
    )),
    tests = "pk_records_check"
  ),
  list(
    id = "check-visit-pasted", what = "a visit keyed by pasted text, so a replicate on some rows and not others goes unseen",
    file = "R/pk_records_check.R",
    edits = list(c(
      "  visit <- records_key(x, c(\"survey\", \"site\", \"visit\"))",
      "  visit <- local({\n    k <- paste(x$survey, x$site, x$visit, sep = \"\\002\")\n    match(k, unique(k))\n  })"
    )),
    tests = "pk_records_check"
  ),
  list(
    id = "history-key-pasted", what = "a history's rows keyed by pasted text, so a site in two spellings is two rows",
    file = "R/pk_history_build.R",
    edits = list(c(
      "key <- function(site, visit) paste(match(site, sites), match(visit, visits))",
      "key <- function(site, visit) paste(site, visit, sep = \"\\002\")"
    )),
    tests = "pk_history_build"
  ),
  list(
    id = "history-rownames-escaped", what = "a visit's replicates named from Latin-1 text written as the escape its bytes paste to",
    file = "R/pk_history_build.R",
    edits = list(c(
      "paste(records_text(pair$site), records_text(pair$visit), sep = \" / \")",
      "paste(pair$site, pair$visit, sep = \" / \")"
    )),
    tests = "pk_history_build"
  ),
  list(
    id = "history-short-key-pasted", what = "the share of a visit a site was out keyed by pasted text, so a site in two spellings is two",
    file = "R/pk_history_build.R",
    edits = list(c(
      "key <- paste(w$row, w$period)",
      "key <- paste(w$site[w$unit], w$period, sep = \"\\002\")"
    )),
    tests = "pk_history_build"
  ),
  list(
    id = "history-order-as-numeric", what = "a label read as a number whatever bytes it holds, so Latin-1 text stops the order",
    file = "R/pk_history_build.R",
    edits = list(c(
      "ascii <- !is.na(labels) & !grepl(\"[^\\001-\\177]\", labels, useBytes = TRUE)",
      "ascii <- !is.na(labels)"
    )),
    tests = "pk_history_build"
  ),
  list(
    id = "effort-day-key-pasted", what = "a day's effort keyed by pasted text, so a site in two spellings is two sites",
    file = "R/pk_effort_tally.R",
    edits = list(c(
      "key <- paste(match(out$survey, unique(out$survey)), match(out$site, unique(out$site)), out$day)",
      "key <- paste(out$survey, out$site, out$day, sep = \"\\002\")"
    )),
    tests = "pk_effort_tally"
  ),
  list(
    id = "units-site-pasted", what = "a unit named from its row's own site, so a site in two spellings has two names",
    file = "R/pk_history_units.R",
    edits = list(c(
      "label <- paste(records_first(site), records_first(value), sep = \" / \")",
      "label <- paste(site, records_first(value), sep = \" / \")"
    )),
    tests = "pk_history_units"
  ),
  list(
    id = "units-value-pasted", what = "a unit named from its row's own `by` value, so a value in two spellings has two names",
    file = "R/pk_history_units.R",
    edits = list(c(
      "label <- paste(records_first(site), records_first(value), sep = \" / \")",
      "label <- paste(records_first(site), value, sep = \" / \")"
    )),
    tests = "pk_history_units"
  ),
  list(
    id = "units-cut-site-pasted", what = "a piece named from its row's own site, so a site in two spellings has two names",
    file = "R/pk_history_units.R",
    edits = list(c(
      "out$site <- paste(records_first(out$site), format(period), sep = \" / \")",
      "out$site <- paste(out$site, format(period), sep = \" / \")"
    )),
    tests = "pk_history_units"
  ),
  list(
    id = "times-where-pasted", what = "a detection's place keyed by pasted text, so a site in two spellings splits an event",
    file = "R/pk_history_times.R",
    edits = list(c(
      "where <- paste(match(d$taxon, unique(d$taxon)), match(d$site, unique(d$site)))",
      "where <- paste(d$taxon, d$site, sep = \"\\002\")"
    )),
    tests = "pk_history_times"
  ),
  list(
    id = "text-order-latin1-branch-removed", what = "a Latin-1 session's text of unknown encoding sorted as bytes, not as Latin-1",
    file = "R/pk_history_times.R",
    edits = list(c(
      "  if (native_latin1 && any(beyond)) Encoding(k)[beyond & Encoding(k) == \"unknown\"] <- \"latin1\"\n", ""
    )),
    tests = "pk_history_times"
  ),
  list(
    id = "text-order-latin1-empty", what = "a Latin-1 session's text order set on an empty vector, which `Encoding<-` refuses",
    file = "R/pk_history_times.R",
    edits = list(c("if (native_latin1 && any(beyond)) Encoding", "if (native_latin1) Encoding")),
    tests = "pk_history_times"
  ),
  list(
    id = "text-order-flag-default-false", what = "a session's own Latin-1 not read: noticed only where `en_US.ISO8859-1` is installed",
    file = "R/pk_history_times.R",
    edits = list(c(
      "text_order <- function(v, native_latin1 = l10n_info()[[\"Latin-1\"]]) {",
      "text_order <- function(v, native_latin1 = FALSE) {"
    )),
    tests = "pk_history_times"
  ),
  # ---- a history's calendar and its days out (peek#130)
  list(
    id = "clock-sign", what = "the cameras' offset taken off a time in UTC, not added",
    file = "R/records-columns.R",
    edits = list(c(
      "ifelse(is.na(h), 0, h) * 3600",
      "ifelse(is.na(h), 0, h) * -3600"
    )),
    tests = "pk_history_build|pk_effort_tally|pk_history_units"
  ),
  list(
    id = "clock-history-utc", what = "a history's days left on UTC where the table gives its cameras' offset",
    file = "R/pk_history_build.R",
    edits = list(c(
      "  clock <- records_clock(x)\n",
      "  clock <- rep(0, nrow(x))\n"
    )),
    tests = "pk_history_build"
  ),
  list(
    id = "clock-effort-utc", what = "effort by day left on UTC where the table gives its cameras' offset",
    file = "R/pk_effort_tally.R",
    edits = list(c(
      "clock <- records_clock(x)[first_row]",
      "clock <- rep(0, sum(first_row))"
    )),
    tests = "pk_effort_tally"
  ),
  list(
    id = "clock-units-utc", what = "cuts left at midnight UTC where the table gives its cameras' offset",
    file = "R/pk_history_units.R",
    edits = list(c(
      "  clock <- records_clock(x)\n",
      "  clock <- rep(0, nrow(x))\n"
    )),
    tests = "pk_history_units"
  ),
  list(
    id = "clock-history-detection", what = "a detection placed by its UTC time in periods on the cameras' clock",
    file = "R/pk_history_build.R",
    edits = list(c(
      "as.numeric(x$time[d]) + w$clock[d]",
      "as.numeric(x$time[d])"
    )),
    tests = "pk_history_build"
  ),
  list(
    id = "clock-units-detection",
    what = "a detection put in a piece by its UTC time where the cut is on the cameras' clock",
    file = "R/pk_history_units.R",
    edits = list(c(
      "findInterval(as.numeric(x$time) + clock, at)",
      "findInterval(as.numeric(x$time), at)"
    )),
    tests = "pk_history_units"
  ),
  list(
    id = "clock-units-returned", what = "a cut returned on the cameras' clock, in a table of UTC times",
    file = "R/pk_history_units.R",
    edits = list(c(
      "t - clock[first_row][u]",
      "t"
    )),
    tests = "pk_history_units"
  ),
  list(
    id = "clock-missing-refused", what = "a column of missing offsets refused where it is not numeric",
    file = "R/records-columns.R",
    edits = list(c(
      "if (is.null(h) || all(is.na(h)))",
      "if (is.null(h))"
    )),
    tests = "pk_history_build|pk_effort_tally|pk_history_units"
  ),
  list(
    id = "clock-missing-two", what = "`NA` and `NaN` in one unit read as two offsets",
    file = "R/records-columns.R",
    edits = list(c(
      "  h[is.na(h)] <- NA\n",
      ""
    )),
    tests = "pk_history_build"
  ),
  list(
    id = "clock-text", what = "an offset given as text not refused as text",
    file = "R/records-columns.R",
    edits = list(c(
      "if (!is.numeric(h) || !is.null(dim(h))) {",
      "if (FALSE) {"
    )),
    tests = "pk_history_build|pk_effort_tally|pk_history_units"
  ),
  list(
    id = "clock-range", what = "an offset no clock is set to let through",
    file = "R/records-columns.R",
    edits = list(c(
      "  if (length(off)) {",
      "  if (FALSE) {"
    )),
    tests = "pk_history_build|pk_effort_tally|pk_history_units"
  ),
  list(
    id = "clock-range-edge", what = "the offsets at -12 and 14 refused by the steps after the read",
    file = "R/records-columns.R",
    edits = list(c(
      "(h < records_offset_range[1] | h > records_offset_range[2])",
      "(h <= records_offset_range[1] | h >= records_offset_range[2])"
    )),
    tests = "pk_history_build"
  ),
  list(
    id = "clock-two-offsets", what = "two offsets in one survey unit let through",
    file = "R/records-columns.R",
    edits = list(c(
      "  if (length(two)) {",
      "  if (FALSE) {"
    )),
    tests = "pk_history_build|pk_effort_tally|pk_history_units"
  ),
  list(
    id = "from-site-one-origin", what = "from = \"site\" counting every row from one start",
    file = "R/pk_history_build.R",
    edits = list(c(
      "stats::ave(begin, in_row, FUN = min)",
      "rep(min(begin), length(begin))"
    )),
    tests = "pk_history_build"
  ),
  list(
    id = "from-site-midnight", what = "from = \"site\" counting from midnight on the site's first day",
    file = "R/pk_history_build.R",
    edits = list(c(
      "stats::ave(begin, in_row, FUN = min)",
      "floor(stats::ave(begin, in_row, FUN = min) / 86400) * 86400"
    )),
    tests = "pk_history_build"
  ),
  list(
    id = "from-site-last-unit", what = "from = \"site\" counting from the site's last unit",
    file = "R/pk_history_build.R",
    edits = list(c(
      "stats::ave(begin, in_row, FUN = min)",
      "stats::ave(begin, in_row, FUN = max)"
    )),
    tests = "pk_history_build"
  ),
  list(
    id = "from-site-first-instant",
    what = "from = \"site\" counting from the unit first in UTC, not on the cameras' clock",
    file = "R/pk_history_build.R",
    edits = list(c(
      "stats::ave(begin, in_row, FUN = min)",
      "begin[stats::ave(seq_along(begin), in_row, FUN = function(j) j[which.min((begin - clock[first_row])[j])])]"
    )),
    tests = "pk_history_build"
  ),
  list(
    id = "from-site-spelling", what = "from = \"site\" giving one site in two spellings two starts",
    file = "R/pk_history_build.R",
    edits = list(c(
      "stats::ave(begin, in_row, FUN = min)",
      "stats::ave(begin, paste(site, Encoding(site)), FUN = min)"
    )),
    tests = "pk_history_build"
  ),
  list(
    id = "from-site-dates", what = "from = \"site\" naming its columns by the first site's dates",
    file = "R/pk_history_build.R",
    edits = list(c(
      "    cols + 1\n",
      "    format(as.Date(origin[1] / 86400 + cols * days, origin = \"1970-01-01\"))\n"
    )),
    tests = "pk_history_build"
  ),
  list(
    id = "from-site-labels", what = "from = \"site\" let through with visits that are not a number of days",
    file = "R/pk_history_build.R",
    edits = list(c(
      "    if (from != \"survey\") {",
      "    if (FALSE) {"
    )),
    tests = "pk_history_build"
  ),
  list(
    id = "from-unchecked", what = "a `from` that is neither the survey nor the site let through",
    file = "R/pk_history_build.R",
    edits = list(c(
      "  chk::chk_subset(from, c(\"survey\", \"site\"))\n",
      ""
    )),
    tests = "pk_history_build|pk_history_days"
  ),
  list(
    id = "share-divided-twice",
    what = "the share of a visit compared as days over days, so one exactly at a share is under it",
    file = "R/pk_history_build.R",
    edits = list(c(
      "cell$seconds / (days * 86400) < min_share",
      "cell$seconds / 86400 / days < min_share"
    )),
    tests = "pk_history_days"
  ),
  list(
    id = "days-overlap", what = "cameras out together counted twice in the days",
    file = "R/pk_history_build.R",
    edits = list(c(
      "pmax(0, e - pmax(b, before))",
      "e - b"
    )),
    tests = "pk_history_days"
  ),
  list(
    id = "days-instant", what = "a unit that began and ended at one instant out for no time",
    file = "R/pk_history_build.R",
    edits = list(c(
      "e <- pmin(floor(w$finish[w$unit]) + 1,",
      "e <- pmin(w$finish[w$unit],"
    )),
    tests = "pk_history_days"
  ),
  list(
    id = "days-not-out-zero", what = "a visit with no unit out given 0 days, not `NA`",
    file = "R/pk_history_days.R",
    edits = list(c(
      "matrix(NA_real_, length(w$rows)",
      "matrix(0, length(w$rows)"
    )),
    tests = "pk_history_days"
  ),
  list(
    id = "days-hours", what = "the days given in hours",
    file = "R/pk_history_days.R",
    edits = list(c(
      "cell$seconds / 86400",
      "cell$seconds / 3600"
    )),
    tests = "pk_history_days"
  ),
  list(
    id = "days-from-ignored", what = "the days on the survey's calendar whatever `from` says",
    file = "R/pk_history_days.R",
    edits = list(c(
      "records_unit_key(x), visit, from)",
      "records_unit_key(x), visit, \"survey\")"
    )),
    tests = "pk_history_days"
  ),
  list(
    id = "days-unknown-dropped", what = "no days for a unit that cannot say of a taxon",
    file = "R/pk_history_days.R",
    edits = list(c(
      "  history_one_survey(x)\n",
      "  history_one_survey(x)\n  x <- x[!is.na(x$detected), ]\n"
    )),
    tests = "pk_history_days"
  ),
  list(
    id = "days-surveys", what = "the days of two surveys in one matrix",
    file = "R/pk_history_days.R",
    edits = list(c(
      "  history_one_survey(x)\n",
      ""
    )),
    tests = "pk_history_days"
  ),
  list(
    id = "days-visit-unchecked", what = "a `visit` that is not a number of days let through by the days",
    file = "R/pk_history_days.R",
    edits = list(c(
      "  visit <- history_days_length(visit)\n",
      ""
    )),
    tests = "pk_history_days"
  ),
  list(
    id = "days-no-rows", what = "the days of a table with no rows stopping",
    file = "R/pk_history_days.R",
    edits = list(c(
      "  if (!nrow(x)) return(matrix(numeric(), 0L, 0L))\n",
      ""
    )),
    tests = "pk_history_days"
  ),
  list(
    id = "records-steps-days-missing",
    what = "the step that gives days out in no list of files outside the recovery sources",
    file = "R/records-columns.R",
    edits = list(c(
      "\"R/pk_history_units.R\", \"R/pk_history_days.R\",", "\"R/pk_history_units.R\","
    )),
    tests = "recovery-bundle"
  ),
  # ---- the species by units matrix (peek#59)
  list(
    id = "matrix-visit-columns",
    what = "each visit left a column of its own",
    file = "R/pk_history_matrix.R",
    edits = list(c(
      "  site <- x$site[!duplicated(ui)]",
      "  site <- paste(x$site, x$visit, sep = \" / \")[!duplicated(ui)]"
    )),
    tests = "pk_history_matrix"
  ),
  list(
    id = "matrix-empty-site",
    what = "a site that detected nothing left out",
    file = "R/pk_history_matrix.R",
    edits = list(c(
      "if (!any(gone)) return(out)",
      "if (!any(gone)) return(out[, colSums(out) > 0, drop = FALSE])"
    )),
    tests = "pk_history_matrix"
  ),
  list(
    id = "matrix-rows-swapped",
    what = "the cells filled down the columns, so rows and columns mix",
    file = "R/pk_history_matrix.R",
    edits = list(c(
      "length(sites), byrow = TRUE,",
      "length(sites),"
    )),
    tests = "pk_history_matrix"
  ),
  list(
    id = "matrix-taxa-sorted",
    what = "the taxa put in text order, not the order given",
    file = "R/pk_history_matrix.R",
    edits = list(c(
      "  unique(as.character(taxa))\n",
      "  sort(unique(as.character(taxa)))\n"
    )),
    tests = "pk_history_matrix"
  ),
  list(
    id = "matrix-unknown-zero",
    what = "an unknown cell read as 0",
    file = "R/pk_history_matrix.R",
    edits = list(c(
      "  unknown <- is.na(out)\n",
      "  out[is.na(out)] <- 0L\n  unknown <- is.na(out)\n"
    )),
    tests = "pk_history_matrix"
  ),
  list(
    id = "matrix-unknown-over-detected",
    what = "a site's unknown visit read over the visit that detected the taxon",
    file = "R/pk_history_build.R",
    edits = list(c(
      "ifelse(hit, 1L, ifelse(unknown, NA_integer_, 0L))",
      "ifelse(unknown, NA_integer_, ifelse(hit, 1L, 0L))"
    )),
    tests = "pk_history_matrix"
  ),
  list(
    id = "matrix-refusal-off",
    what = "a table with an unknown cell not refused, its sites left out",
    file = "R/pk_history_matrix.R",
    edits = list(c(
      "  if (!drop_unknown) {\n",
      "  if (FALSE) {\n"
    )),
    tests = "pk_history_matrix"
  ),
  list(
    id = "matrix-refusal-cells",
    what = "the refusal counting unknown cells, not sites",
    file = "R/pk_history_matrix.R",
    edits = list(c(
      "detected at \", sum(gone), \" of \"",
      "detected at \", sum(unknown), \" of \""
    )),
    tests = "pk_history_matrix"
  ),
  list(
    id = "matrix-refusal-names",
    what = "the refusal naming every taxon, the known ones too",
    file = "R/pk_history_matrix.R",
    edits = list(c(
      "records_text(taxa[n > 0]), \"\\\" at \", n[n > 0], collapse",
      "records_text(taxa), \"\\\" at \", n, collapse"
    )),
    tests = "pk_history_matrix"
  ),
  list(
    id = "matrix-refusal-escaped",
    what = "the refusal writing a Latin-1 name as the escape its bytes paste to",
    file = "R/pk_history_matrix.R",
    edits = list(c(
      "records_text(taxa[n > 0])",
      "taxa[n > 0]"
    )),
    tests = "pk_history_matrix"
  ),
  list(
    id = "matrix-unknown-kept",
    what = "the sites with an unknown cell kept where they were to be left out",
    file = "R/pk_history_matrix.R",
    edits = list(c(
      "  out[, !gone, drop = FALSE]\n",
      "  out\n"
    )),
    tests = "pk_history_matrix"
  ),
  list(
    id = "matrix-taxa-dropped",
    what = "the taxa with an unknown cell left out, not the sites",
    file = "R/pk_history_matrix.R",
    edits = list(c(
      "  out[, !gone, drop = FALSE]\n",
      "  out[rowSums(unknown) == 0, , drop = FALSE]\n"
    )),
    tests = "pk_history_matrix"
  ),
  list(
    id = "matrix-drop-silent",
    what = "sites left out without a word",
    file = "R/pk_history_matrix.R",
    edits = list(c(
      "  warning(\n    sum(gone),",
      "  paste(\n    sum(gone),"
    )),
    tests = "pk_history_matrix"
  ),
  list(
    id = "matrix-all-dropped",
    what = "every site left out and no survey left, let through",
    file = "R/pk_history_matrix.R",
    edits = list(c(
      "  if (all(gone)) {\n",
      "  if (FALSE) {\n"
    )),
    tests = "pk_history_matrix"
  ),
  list(
    id = "matrix-unseen-silent",
    what = "a name the table never holds given a row without a word",
    file = "R/pk_history_matrix.R",
    edits = list(c(
      "    warning(\n      \"No row",
      "    paste(\n      \"No row"
    )),
    tests = "pk_history_matrix"
  ),
  list(
    id = "matrix-unseen-unknown",
    what = "a name the table never holds unknown wherever a unit cannot say",
    file = "R/pk_history_matrix.R",
    edits = list(c(
      "    out[unseen, ] <- 0L\n",
      ""
    )),
    tests = "pk_history_matrix"
  ),
  list(
    id = "matrix-name-twice",
    what = "a name given twice made two rows",
    file = "R/pk_history_matrix.R",
    edits = list(c(
      "  unique(as.character(taxa))\n",
      "  as.character(taxa)\n"
    )),
    tests = "pk_history_matrix"
  ),
  list(
    id = "matrix-name-pasted",
    what = "a name's two spellings told apart by their bytes, so one taxon is two rows",
    file = "R/pk_history_matrix.R",
    edits = list(c(
      "  unique(as.character(taxa))\n",
      "  taxa[!duplicated(vapply(taxa, function(v) paste(charToRaw(v), collapse = \"\"), \"\"))]\n"
    )),
    tests = "pk_history_matrix"
  ),
  list(
    id = "matrix-name-type",
    what = "taxa that are not text let through",
    file = "R/pk_history_matrix.R",
    edits = list(c(
      "  chk::chk_character(taxa)\n",
      ""
    )),
    tests = "pk_history_matrix"
  ),
  list(
    id = "matrix-name-none",
    what = "no taxa let through",
    file = "R/pk_history_matrix.R",
    edits = list(c(
      "  chk::chk_not_empty(taxa)\n",
      ""
    )),
    tests = "pk_history_matrix"
  ),
  list(
    id = "matrix-name-missing",
    what = "a missing name let through",
    file = "R/pk_history_matrix.R",
    edits = list(c(
      "  chk::chk_not_any_na(taxa)\n",
      ""
    )),
    tests = "pk_history_matrix"
  ),
  list(
    id = "matrix-name-blank",
    what = "a name of nothing but white space let through",
    file = "R/pk_history_matrix.R",
    edits = list(c(
      "  if (any(suppressWarnings(grepl(",
      "  if (FALSE && any(suppressWarnings(grepl("
    )),
    tests = "pk_history_matrix"
  ),
  list(
    id = "matrix-name-bytes",
    what = "a warning where a name's bytes are not valid text here",
    file = "R/pk_history_matrix.R",
    edits = list(c(
      "any(suppressWarnings(grepl(\"^[\\\\h\\\\v]*$\", taxa, perl = TRUE)))",
      "any(grepl(\"^[\\\\h\\\\v]*$\", taxa, perl = TRUE))"
    )),
    tests = "pk_history_matrix"
  ),
  list(
    id = "matrix-drop-any",
    what = "a `drop_unknown` that is not TRUE or FALSE let through",
    file = "R/pk_history_matrix.R",
    edits = list(c(
      "  chk::chk_flag(drop_unknown)\n",
      ""
    )),
    tests = "pk_history_matrix"
  ),
  list(
    id = "matrix-unchecked",
    what = "a matrix built from a table that was not checked",
    file = "R/pk_history_matrix.R",
    edits = list(c(
      "  x <- pk_records_check(x)\n",
      ""
    )),
    tests = "pk_history_matrix"
  ),
  list(
    id = "matrix-surveys",
    what = "two surveys built into one matrix",
    file = "R/pk_history_matrix.R",
    edits = list(c(
      "  history_one_survey(x)\n",
      ""
    )),
    tests = "pk_history_matrix"
  ),
  list(
    id = "matrix-no-rows",
    what = "a table with no rows stopping",
    file = "R/pk_history_matrix.R",
    edits = list(c(
      "  if (!nrow(x)) return(matrix(integer(), length(taxa), 0L, dimnames = list(taxa, NULL)))\n",
      ""
    )),
    tests = "pk_history_matrix"
  ),
  list(
    id = "records-steps-matrix-missing",
    what = "the step that makes the matrix in no list of files outside the recovery sources",
    file = "R/records-columns.R",
    edits = list(c(
      "\"R/pk_history_days.R\", \"R/pk_history_matrix.R\"",
      "\"R/pk_history_days.R\""
    )),
    tests = "recovery-bundle"
  ),
  # ---- several taxa read as one species (peek#161)
  list(
    id = "pool-caught-miss",
    what = "a pool that was caught read as a miss",
    file = "R/pk_records_pool.R",
    edits = list(c(
      "says <- ifelse(seen[first], 1L,",
      "says <- ifelse(seen[first], 0L,"
    )),
    tests = "pk_records_pool"
  ),
  list(
    id = "pool-unknown-zero",
    what = "an unknown name read as not caught",
    file = "R/pk_records_pool.R",
    edits = list(c(
      "ifelse(unknown[ui[first]], NA_integer_, 0L)",
      "0L"
    )),
    tests = "pk_records_pool"
  ),
  list(
    id = "pool-unknown-all",
    what = "a pool unknown only where every name is",
    file = "R/pk_records_pool.R",
    edits = list(c(
      "  Reduce(`|`, says)",
      "  Reduce(`&`, says)"
    )),
    tests = "pk_records_pool"
  ),
  list(
    id = "pool-held-table",
    what = "a name another survey holds read as one this survey does",
    file = "R/pk_records_pool.R",
    edits = list(c(
      "of_unit %in% survey[x$taxon %in% taxon] &",
      "taxon %in% x$taxon &"
    )),
    tests = "pk_records_pool"
  ),
  list(
    id = "pool-held-none",
    what = "a name in no row unknown wherever a unit cannot say",
    file = "R/pk_records_pool.R",
    edits = list(c(
      "of_unit %in% survey[x$taxon %in% taxon] & is.na(",
      "is.na("
    )),
    tests = "pk_records_pool"
  ),
  list(
    id = "pool-beside-dropped",
    what = "the unknown row beside timed detections dropped",
    file = "R/pk_records_pool.R",
    edits = list(c(
      "(!among(seen)[ui] | beside)",
      "!among(seen)[ui]"
    )),
    tests = "pk_records_pool"
  ),
  list(
    id = "pool-beside-untimed",
    what = "an unknown row kept beside a detection with no time",
    file = "R/pk_records_pool.R",
    edits = list(c(
      "beside <- is.na(x$detected) & !among(seen & is.na(x$time))[ui]",
      "beside <- is.na(x$detected)"
    )),
    tests = "pk_records_pool"
  ),
  list(
    id = "pool-beside-zero",
    what = "a row of 0 kept beside detections",
    file = "R/pk_records_pool.R",
    edits = list(c(
      "beside <- is.na(x$detected) & ",
      "beside <- "
    )),
    tests = "pk_records_pool"
  ),
  list(
    id = "pool-time-two-rows",
    what = "two names at one time left as two rows",
    file = "R/pk_records_pool.R",
    edits = list(c(
      "  first <- row[",
      "  one <- seq_along(row)\n  first <- row["
    )),
    tests = "pk_records_pool"
  ),
  list(
    id = "pool-time-seconds",
    what = "two detections under a second apart made one",
    file = "R/pk_records_pool.R",
    edits = list(c(
      "time = as.numeric(x$time[row])",
      "time = format(x$time[row])"
    )),
    tests = "pk_records_pool"
  ),
  list(
    id = "pool-count-first",
    what = "the counts of two names not added",
    file = "R/pk_records_pool.R",
    edits = list(c(
      "one, sum))",
      "one, function(v) v[1]))"
    )),
    tests = "pk_records_pool"
  ),
  list(
    id = "pool-count-missing",
    what = "a missing count read as 0",
    file = "R/pk_records_pool.R",
    edits = list(c(
      "one, sum))",
      "one, sum, na.rm = TRUE))"
    )),
    tests = "pk_records_pool"
  ),
  list(
    id = "pool-count-unknown",
    what = "a count given where the pool is unknown",
    file = "R/pk_records_pool.R",
    edits = list(c(
      "ifelse(is.na(says), NA_real_, count)",
      "count"
    )),
    tests = "pk_records_pool"
  ),
  list(
    id = "pool-rows-left",
    what = "the names' own rows left in the table",
    file = "R/pk_records_pool.R",
    edits = list(c(
      "x[!mine | seq_along(mine) %in% first, ,",
      "x[, ,"
    )),
    tests = "pk_records_pool"
  ),
  list(
    id = "pool-rows-taken",
    what = "the rows of other taxa taken out",
    file = "R/pk_records_pool.R",
    edits = list(c(
      "x[!mine | seq_along(mine) %in% first, ,",
      "x[seq_along(mine) %in% first, ,"
    )),
    tests = "pk_records_pool"
  ),
  list(
    id = "pool-rows-order",
    what = "the pool's rows put after the rest",
    file = "R/pk_records_pool.R",
    edits = list(c(
      "x[!mine | seq_along(mine) %in% first, ,",
      "x[c(which(!mine), first), ,"
    )),
    tests = "pk_records_pool"
  ),
  list(
    id = "pool-columns-kept",
    what = "a column that differs among merged rows keeping the first one's value",
    file = "R/pk_records_pool.R",
    edits = list(c(
      "    if (!length(differ)) next\n",
      "    next\n"
    )),
    tests = "pk_records_pool"
  ),
  list(
    id = "pool-columns-alone",
    what = "a list column emptied on a row nothing was merged into",
    file = "R/pk_records_pool.R",
    edits = list(c(
      "first[tabulate(one) > 1L & !units_agree(",
      "first[!units_agree("
    )),
    tests = "pk_records_pool"
  ),
  list(
    id = "pool-columns-matrix",
    what = "a matrix column read as one value a row",
    file = "R/pk_records_pool.R",
    edits = list(c(
      "wide <- length(dim(v)) > 1L",
      "wide <- FALSE"
    )),
    tests = "pk_records_pool"
  ),
  list(
    id = "pool-columns-array",
    what = "a column that is an array of one dimension stopping the pool",
    file = "R/pk_records_pool.R",
    edits = list(c(
      "wide <- length(dim(v)) > 1L",
      "wide <- !is.null(dim(v))"
    )),
    tests = "pk_records_pool"
  ),
  list(
    id = "pool-columns-array-agree",
    what = "an array of one dimension emptied where the merged rows agree",
    file = "R/pk_records_pool.R",
    edits = list(c(
      "      dim(v) <- NULL\n",
      ""
    )),
    tests = "pk_records_pool"
  ),
  list(
    id = "pool-event",
    what = "a table with numbered events let through",
    file = "R/pk_records_pool.R",
    edits = list(c(
      "if (\"event\" %in% names(x)) {",
      "if (FALSE) {"
    )),
    tests = "pk_records_pool"
  ),
  list(
    id = "pool-name-used",
    what = "a name another taxon has let through",
    file = "R/pk_records_pool.R",
    edits = list(c(
      "if (name %in% setdiff(x$taxon, taxa)) {",
      "if (FALSE) {"
    )),
    tests = "pk_records_pool"
  ),
  list(
    id = "pool-name-blank",
    what = "a blank name let through",
    file = "R/pk_records_pool.R",
    edits = list(c(
      "if (suppressWarnings(grepl(",
      "if (FALSE && suppressWarnings(grepl("
    )),
    tests = "pk_records_pool"
  ),
  list(
    id = "pool-name-type",
    what = "a name that is not one string let through",
    file = "R/pk_records_pool.R",
    edits = list(c(
      "  chk::chk_string(name)\n",
      ""
    )),
    tests = "pk_records_pool"
  ),
  list(
    id = "pool-taxa-unchecked",
    what = "taxa that name nothing let through",
    file = "R/pk_records_pool.R",
    edits = list(c(
      "  taxa <- matrix_taxa(taxa)\n",
      ""
    )),
    tests = "pk_records_pool"
  ),
  list(
    id = "pool-unseen-silent",
    what = "a name in no row left out without a word",
    file = "R/pk_records_pool.R",
    edits = list(c(
      "    warning(\"No row of",
      "    paste(\"No row of"
    )),
    tests = "pk_records_pool"
  ),
  list(
    id = "pool-unchecked",
    what = "a table that was not checked pooled",
    file = "R/pk_records_pool.R",
    edits = list(c(
      "  x <- pk_records_check(x)\n",
      ""
    )),
    tests = "pk_records_pool"
  ),
  list(
    id = "pool-offsets",
    what = "two offsets in one unit let through",
    file = "R/pk_records_pool.R",
    edits = list(c(
      "  records_clock(x)\n",
      ""
    )),
    tests = "pk_records_pool"
  ),
  list(
    id = "pool-no-rows",
    what = "a table with no rows warned about",
    file = "R/pk_records_pool.R",
    edits = list(c(
      "  if (!nrow(x)) return(x)\n",
      ""
    )),
    tests = "pk_records_pool"
  ),
  list(
    id = "pool-nothing-held",
    what = "a table that holds none of the taxa not returned as it was",
    file = "R/pk_records_pool.R",
    edits = list(c(
      "  if (!any(mine)) return(x)\n",
      ""
    )),
    tests = "pk_records_pool"
  ),
  list(
    id = "records-steps-pool-missing",
    what = "the step that pools taxa in no list of files outside the recovery sources",
    file = "R/records-columns.R",
    edits = list(c(
      "\"R/pk_history_matrix.R\",\n  \"R/pk_records_pool.R\"",
      "\"R/pk_history_matrix.R\""
    )),
    tests = "recovery-bundle"
  ),
  list(
    id = "rich-units-facts",
    what = "the few sites visited again made 16, where the units bundle's are 15",
    file = "R/recovery-richness.R",
    edits = list(c(
      "\"Few sites visited again\", \"camera\", 15, visits = 10",
      "\"Few sites visited again\", \"camera\", 16, visits = 10"
    )),
    tests = "recovery-bundle"
  ),
  # ---- the Darwin Core reader (peek#28): the rules, then the archive's files, dates and checks
  list(
    id = "dwca-empty-unknown-zero", what = "an empty event read as nothing seen where the caller says unknown",
    file = "R/pk_records_dwca.R",
    edits = list(c(
      "ifelse(silent %in% none & empty == \"none\", 0L,",
      "ifelse(silent %in% none, 0L,"
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-nameless-zero", what = "an event left with records that name nothing read as empty",
    file = "R/pk_records_dwca.R",
    edits = list(c(
      "ifelse(silent %in% none & empty == \"none\", 0L,",
      "ifelse(silent %in% silent & empty == \"none\", 0L,"
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-counts-first", what = "the first count of a taxon kept, its event's others lost",
    file = "R/pk_records_dwca.R",
    edits = list(c(
      "total <- if (nrow(found)) rowsum(found$count, match(key, unique(key)))",
      "total <- found$count[!duplicated(key)]"
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-absent-kept", what = "an absence kept beside a detection of the same taxon",
    file = "R/pk_records_dwca.R",
    edits = list(c(
      "absent <- r[!seen & !duplicated(pair), , drop = FALSE]",
      "absent <- r[r$absent, , drop = FALSE]"
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-absent-timed", what = "an absent taxon as many rows as its records",
    file = "R/pk_records_dwca.R",
    edits = list(c(
      "absent <- r[!seen & !duplicated(pair), , drop = FALSE]",
      "absent <- r[!seen, , drop = FALSE]"
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-instants-added", what = "a taxon's instants in one event added into one row",
    file = "R/pk_records_dwca.R",
    edits = list(c(
      "key <- paste(pair[!r$absent], match(found$time, unique(found$time)))",
      "key <- pair[!r$absent]"
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-utc-unmoved", what = "the times left on the clock they were written on",
    file = "R/pk_records_dwca.R",
    edits = list(c(
      "as.POSIXct(secs - ifelse(is.na(off), 0, off) * 3600",
      "as.POSIXct(secs - ifelse(is.na(off), 0, off) * 0"
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-utc-sign", what = "the times moved the wrong way",
    file = "R/pk_records_dwca.R",
    edits = list(c(
      "as.POSIXct(secs - ifelse(is.na(off), 0, off) * 3600",
      "as.POSIXct(secs + ifelse(is.na(off), 0, off) * 3600"
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-drop-ignored", what = "an event named in `drop` read",
    file = "R/pk_records_dwca.R",
    edits = list(c(
      "out <- l$line$visit %in% drop",
      "out <- l$line$visit %in% character()"
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-drop-unknown", what = "a `drop` that names no event let by",
    file = "R/pk_records_dwca.R",
    edits = list(c(
      "odd <- setdiff(drop, known)",
      "odd <- character()"
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-drop-reason", what = "a record of an event left out listed as naming nothing",
    file = "R/pk_records_dwca.R",
    edits = list(c(
      "lost$reason <- rep(\"drop\", nrow(lost))",
      "lost$reason <- rep(\"no_name\", nrow(lost))"
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-nameless-unlisted", what = "a record that names nothing left out and not listed",
    file = "R/pk_records_dwca.R",
    edits = list(c(
      "dropped <- rbind(lost, nameless[names(lost)])",
      "dropped <- lost"
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-check-verdict", what = "a count that is only a measurement given as something found",
    file = "R/records-dwca.R",
    edits = list(c(
      "wi_f0(r$added), r$added,\n      \"info\")",
      "wi_f0(r$added), r$added)"
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-two-rows", what = "two rows of the event file under one name read as one event",
    file = "R/pk_records_dwca.R",
    edits = list(c(
      "  two <- dwca_one(line$event_row, k, n)$two\n",
      "  two <- integer()\n"
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-parent-read", what = "a parent with no record read, its date a year",
    file = "R/pk_records_dwca.R",
    edits = list(c(
      "    ev[alone, setdiff(names(ev), c(\"eventID\", \"parentEventID\"))] <- NA_character_\n",
      ""
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-minute-early", what = "a record to the minute timed before its event",
    file = "R/pk_records_dwca.R",
    edits = list(c(
      "pmax(own$start, start[k])",
      "own$start"
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-row-date", what = "an event dated by its record's spelling and not by its event row",
    file = "R/pk_records_dwca.R",
    edits = list(c(
      "    d <- frame\n    d[is.na(line$frame), ] <- own[is.na(line$frame), ]\n",
      "    d <- own\n    d[is.na(line$own), ] <- frame[is.na(line$own), ]\n"
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-zero-uncounted", what = "a quantity of 0 read as a detection and not counted",
    file = "R/pk_records_dwca.R",
    edits = list(c(
      "zero = sum(r$zero)",
      "zero = 0"
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-zero-status", what = "a quantity of 0 with a status counted as unexplained",
    file = "R/pk_records_dwca.R",
    edits = list(c(
      "quantity %in% 0 & is.na(count) & is.na(dwca_value(occ, \"occurrenceStatus\"))",
      "quantity %in% 0 & is.na(count)"
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-extension-held", what = "an extension the reader does not read held to what it reads",
    file = "R/records-dwca.R",
    edits = list(c(
      "if (extension && !type %in% \"Occurrence\") {",
      "if (FALSE) {"
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-term-foreign", what = "another vocabulary's term read as Darwin Core's",
    file = "R/records-dwca.R",
    edits = list(c(
      paste0(
        "terms$term <- ifelse(grepl(\"/dwc/terms/\", terms$uri, fixed = TRUE), dwca_local(terms$uri), ",
        "terms$uri)"
      ),
      "terms$term <- dwca_local(terms$uri)"
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-minute-late", what = "a record to the second refused by its event's last minute",
    file = "R/pk_records_dwca.R",
    edits = list(c(
      "late <- ifelse(unit[k] %in% 0, own$start > end[k], own$start >= end[k] + unit[k])",
      "late <- own$start > end[k]"
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-minute-short", what = "an event that ends before its last record",
    file = "R/pk_records_dwca.R",
    edits = list(c(
      "    end <- pmax(end, dwca_edge(time, k, n, max), na.rm = TRUE)\n",
      ""
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-given-instant", what = "an offset given and a date matched by the offsets it sets aside",
    file = "R/pk_records_dwca.R",
    edits = list(c(
      "  if (any(by_offset)) {",
      "  if (FALSE) {"
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-given-all", what = "an offset given for one event taken as given for all",
    file = "R/pk_records_dwca.R",
    edits = list(c(
      "    (is.null(names(utc_offset)) | visit[seq_len(n)] %in% names(utc_offset))",
      "    TRUE"
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-given-none", what = "an offset given by name not read as given",
    file = "R/pk_records_dwca.R",
    edits = list(c(
      "    (is.null(names(utc_offset)) | visit[seq_len(n)] %in% names(utc_offset))",
      "    is.null(names(utc_offset))"
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-pair-halves", what = "a half of a pair joined to another's half",
    file = "R/pk_records_dwca.R",
    edits = list(c(
      "with <- c(Filter(function(p) term %in% p, dwca_pairs), term)[[1]]",
      "with <- term"
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-own-second", what = "the event row's value read over the record's own",
    file = "R/pk_records_dwca.R",
    edits = list(c(
      "value <- function(term) settle(term, \"record\")",
      "value <- function(term) settle(term, \"row\")"
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-name-own", what = "an event row split where its records write its name differently",
    file = "R/pk_records_dwca.R",
    edits = list(c(
      "dwca_plain(settle(term, \"row\"), term)",
      "dwca_plain(settle(term, \"record\"), term)"
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-site-text", what = "one number written two ways two sites",
    file = "R/pk_records_dwca.R",
    edits = list(c(
      "if (term == \"eventID\") event_id else dwca_plain(value(term), term)",
      "if (term == \"eventID\") event_id else value(term)"
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-missing-row", what = "an event with no event row of its own not counted",
    file = "R/pk_records_dwca.R",
    edits = list(c(
      "held <- unique(k[!is.na(line$event_row)])",
      "held <- unique(k)"
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-missing-id", what = "an event whose row was read by its name counted as missing one",
    file = "R/pk_records_dwca.R",
    edits = list(c(
      "held <- unique(k[!is.na(line$event_row)])",
      "held <- unique(k[line$record & !is.na(line$event_row)])"
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-counts-disagree", what = "a record of 0 and of some read as an absence",
    file = "R/pk_records_dwca.R",
    edits = list(c(
      "  odd <- ((count == 0) != (quantity == 0)) %in% TRUE\n",
      "  odd <- FALSE\n"
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-count-second", what = "the quantity read over the count",
    file = "R/pk_records_dwca.R",
    edits = list(c(
      "  ifelse(is.na(count), quantity, count)\n",
      "  ifelse(is.na(quantity), count, quantity)\n"
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-eventid-from-id", what = "an event file's ids not read where it has no eventID",
    file = "R/pk_records_dwca.R",
    edits = list(c(
      "    ev_id[is.na(ev_id)] <- a$event$id[is.na(ev_id)]\n",
      ""
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-minute-apart", what = "a time read as of another time than one written more finely",
    file = "R/pk_records_dwca.R",
    edits = list(c(
      "unit <- pmax(d[[paste0(end, \"_unit\")]], e[[paste0(end, \"_unit\")]])",
      "unit <- rep(0, n)"
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-minute-all", what = "times to the second matched by the minute",
    file = "R/pk_records_dwca.R",
    edits = list(c(
      "unit <- pmax(d[[paste0(end, \"_unit\")]], e[[paste0(end, \"_unit\")]])",
      "unit <- rep(60, n)"
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-minute-ends", what = "an interval's end matched as finely as its start is written",
    file = "R/pk_records_dwca.R",
    edits = list(c(
      "unit <- pmax(d[[paste0(end, \"_unit\")]], e[[paste0(end, \"_unit\")]])",
      "unit <- pmax(d$start_unit, e$start_unit)"
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-minute-outside", what = "a record to the minute refused as before its event's second",
    file = "R/pk_records_dwca.R",
    edits = list(c(
      "own$end < dwca_floor(start[k], own$start_unit)",
      "own$end < start[k]"
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-minute-wide", what = "an event's end as wide as its start is written",
    file = "R/pk_records_dwca.R",
    edits = list(c(
      "unit <- dwca_one(frame$end_unit, k, n)$value",
      "unit <- dwca_one(frame$start_unit, k, n)$value"
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-moment-digits", what = "the same digits with two offsets read as two events where no row names them",
    file = "R/records-dwca.R",
    edits = list(c(
      "  label <- join(seq_len(n), none)\n",
      "  label <- seq_len(n)\n  none <- hours <- d$offset * 3600\n"
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-moment-instants", what = "one instant in two zones read as two events where no row names it",
    file = "R/records-dwca.R",
    edits = list(c(
      "    label <- join(join(label, hours), none)\n",
      "    label <- join(label, none)\n"
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-moment-alone", what = "two events of one moment given one spelling of it",
    file = "R/records-dwca.R",
    edits = list(c(
      "paste(group, d$start - s, d$end - s)",
      "paste(d$start - s, d$end - s)"
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-near-read", what = "two names that may be one event read as two",
    file = "R/records-dwca.R",
    edits = list(c(
      "      if (length(near)) {\n",
      "      if (FALSE) {\n"
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-near-exact", what = "a date read as no wider than its first second",
    file = "R/records-dwca.R",
    edits = list(c(
      "ifelse(clock, pmax(unit, 1e-6), 86400)",
      "1"
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-near-rows", what = "two rows of the event file held to be one event by their dates",
    file = "R/records-dwca.R",
    edits = list(c(
      "free[near] | free[x[i]] else",
      "TRUE else"
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-near-intervals", what = "two intervals that may be one read as two",
    file = "R/records-dwca.R",
    edits = list(c(
      "      apart(g[d$wide[g]], g[d$wide[g]], at$first",
      "      apart(integer(), g[d$wide[g]], at$first"
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-near-ends", what = "two intervals that start alike held to be one event",
    file = "R/records-dwca.R",
    edits = list(c(
      "function(y, x) at$last[y] < at$last_to[x] & at$last_to[y] > at$last[x])",
      "function(y, x) TRUE)"
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-near-record", what = "each record's own instant held to be another's",
    file = "R/records-dwca.R",
    edits = list(c(
      "else free[near] != free[x[i]]]",
      "else free[near] | free[x[i]]]"
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-near-unread", what = "a record beside its event's row read as two where each record has its own date",
    file = "R/records-dwca.R",
    edits = list(c(
      "else free[near] != free[x[i]]]",
      "else rep(FALSE, length(near))]"
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-near-offsets", what = "two names whose offsets make them one time read as two",
    file = "R/records-dwca.R",
    edits = list(c(
      "  for (s in list(none, hours)) {",
      "  for (s in list(none)) {"
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-number-text", what = "one number written two ways two names",
    file = "R/records-dwca.R",
    edits = list(c(
      "  if (!term %in% dwca_numbers) return(v)\n",
      "  return(v)\n"
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-number-not", what = "a value that is no number lost from a name",
    file = "R/records-dwca.R",
    edits = list(c(
      "sprintf(\"%.15g\", number + 0), v)",
      "sprintf(\"%.15g\", number + 0), NA)"
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-moment-given", what = "two times joined by the offsets that the caller's sets aside",
    file = "R/records-dwca.R",
    edits = list(c(
      "  hours <- ifelse(is.na(said), d$offset, said) * 3600\n",
      "  hours <- d$offset * 3600\n"
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-moment-unsaid", what = "an event whose offset is given joined with nothing by its instant",
    file = "R/records-dwca.R",
    edits = list(c(
      "  hours <- ifelse(is.na(said), d$offset, said) * 3600\n",
      "  hours <- ifelse(is.na(said), d$offset, NA) * 3600\n"
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-moment-moved", what = "two zones of one instant put on the clock given for one of them",
    file = "R/records-dwca.R",
    edits = list(c(
      "  if (length(moved)) {\n",
      "  if (FALSE) {\n"
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-moment-named", what = "an offset given by name not read where events are named",
    file = "R/pk_records_dwca.R",
    edits = list(c(
      "        unname(utc_offset[match(do.call(paste, c(unname(part), sep = \":\")), names(utc_offset))])\n",
      "        rep(NA_real_, size)\n"
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-site-joined", what = "two places whose terms join to one name read as one site",
    file = "R/pk_records_dwca.R",
    edits = list(c(
      "      dwca_abort(\"`site` gives two places one name",
      "      if (FALSE) dwca_abort(\"`site` gives two places one name"
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-none-left", what = "an archive with no event to read returned as a table",
    file = "R/pk_records_dwca.R",
    edits = list(c(
      "  if (!nrow(line)) {",
      "  if (FALSE) {"
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-events-first", what = "an event's records disagree and the first is given",
    file = "R/pk_records_dwca.R",
    edits = list(c(
      "    o$value[o$two] <- NA\n",
      ""
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-events-records", what = "an event's records counted short of those that name nothing",
    file = "R/pk_records_dwca.R",
    edits = list(c(
      "n_records = tabulate(k[line$record], n)",
      "n_records = tabulate(r$k, n)"
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-repeated-id", what = "an occurrenceID used twice not counted",
    file = "R/pk_records_dwca.R",
    edits = list(c(
      "repeated = sum(duplicated(",
      "repeated = 0 * sum(duplicated("
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-added-absent", what = "absences added into one row not counted",
    file = "R/pk_records_dwca.R",
    edits = list(c(
      " + sum(r$absent & !seen) - nrow(absent)",
      ""
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-absent-uncounted", what = "absences set aside not counted",
    file = "R/pk_records_dwca.R",
    edits = list(c(
      "absent_merged = sum(r$absent & seen)",
      "absent_merged = 0"
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-name-split", what = "an event row whose records have two names read as two events",
    file = "R/pk_records_dwca.R",
    edits = list(c(
      "    if (length(split)) {",
      "    if (FALSE) {"
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-other-id", what = "records that write another event's eventID not counted",
    file = "R/pk_records_dwca.R",
    edits = list(c(
      "other_id <- (dwca_value(occ, \"eventID\") != ev_id[used]) %in% TRUE",
      "other_id <- rep(FALSE, n)"
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-clocks-same", what = "the same digits with two offsets read on the record's clock",
    file = "R/pk_records_dwca.R",
    edits = list(c(
      ", k[line$clocks])",
      ")"
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-digits-apart", what = "the same digits with two offsets read as two events",
    file = "R/pk_records_dwca.R",
    edits = list(c(
      "same <- do.call(match_up, digits) | do.call(match_up, instants)",
      "same <- do.call(match_up, instants)"
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-digits-far", what = "a record near its event row by its digits alone read as another's",
    file = "R/pk_records_dwca.R",
    edits = list(c(
      "near <- do.call(meet, digits) | do.call(meet, instants)",
      "near <- do.call(meet, instants)"
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-site-empty", what = "a `site` of no terms let by",
    file = "R/pk_records_dwca.R",
    edits = list(c(
      "  if (!is.null(site)) chk::chk_not_empty(site)\n",
      ""
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-other-date-used", what = "another campaign's event row read for a record of another day",
    file = "R/pk_records_dwca.R",
    edits = list(c(
      "  used[other] <- NA\n",
      ""
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-zones-apart", what = "one instant written in two zones read as two",
    file = "R/pk_records_dwca.R",
    edits = list(c(
      "utc <- function(v, off) v - off * 3600\n",
      "utc <- function(v, off) v\n"
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-across-read", what = "a record dated inside its event's interval read by the event's date",
    file = "R/pk_records_dwca.R",
    edits = list(c(
      "    if (any(across)) {",
      "    if (FALSE) {"
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-parent-kept", what = "an event that is only a parent read as an empty visit",
    file = "R/pk_records_dwca.R",
    edits = list(c(
      "only_parent <- unlinked & ev_id %in% parents",
      "only_parent <- rep(FALSE, m)"
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-parent-counted", what = "a parent with records counted as left out",
    file = "R/pk_records_dwca.R",
    edits = list(c(
      "only_parent <- unlinked & ev_id %in% parents",
      "only_parent <- ev_id %in% parents"
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-parent-self", what = "an event that names itself its parent left out",
    file = "R/pk_records_dwca.R",
    edits = list(c(
      " & !(parent == ev_id) %in% TRUE]",
      "]"
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-coreid-lost", what = "an occurrence of no event row given no event",
    file = "R/pk_records_dwca.R",
    edits = list(c(
      "  event_id[bare] <- a$occurrence$id[bare]\n",
      ""
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-function-events", what = "a function for `event` given an archive with an event file",
    file = "R/pk_records_dwca.R",
    edits = list(c(
      "  if (is.function(event) && with_events) {",
      "  if (FALSE) {"
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-function-unchecked", what = "what a function for `event` returns not checked",
    file = "R/pk_records_dwca.R",
    edits = list(c(
      "if (!is.character(visit) || length(visit) != n || any(is.na(visit) | !nzchar(visit))) {",
      "if (FALSE) {"
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-term-not-in-events", what = "an event named by a term its event file lacks",
    file = "R/pk_records_dwca.R",
    edits = list(c(
      "if (with_events && !term %in% c(names(ev), \"eventID\")) {",
      "if (FALSE) {"
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-term-not-in-records", what = "an event named by a term the occurrences lack",
    file = "R/pk_records_dwca.R",
    edits = list(c(
      "if (!with_events && !term %in% names(occ)) {",
      "if (FALSE) {"
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-unnamed-event", what = "a record of no named event read",
    file = "R/pk_records_dwca.R",
    edits = list(c(
      "      if (any(gone)) {",
      "      if (FALSE) {"
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-joined-names", what = "two events whose joined names agree read as one",
    file = "R/pk_records_dwca.R",
    edits = list(c(
      "if (length(two)) dwca_abort(\"`event` gives two",
      "if (FALSE) dwca_abort(\"`event` gives two"
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-site-term", what = "a `site` term the archive lacks let by",
    file = "R/pk_records_dwca.R",
    edits = list(c(
      "if (!term %in% c(names(occ), names(ev), \"eventID\")) dwca_abort",
      "if (FALSE) dwca_abort"
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-site-part", what = "a site named by the terms that are filled, and `NA`",
    file = "R/pk_records_dwca.R",
    edits = list(c(
      "    line$place[Reduce(`|`, lapply(place, is.na))] <- NA\n",
      ""
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-row-named", what = "a record with no occurrenceID named `NA` in a message",
    file = "R/pk_records_dwca.R",
    edits = list(c(
      "if (is.na(line$occurrenceID[i])) paste(\"row\", line$row[i]) else line$occurrenceID[i]",
      "line$occurrenceID[i]"
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-quantity-type", what = "a quantity of something else read as a count",
    file = "R/pk_records_dwca.R",
    edits = list(c(
      "  quantity[!type %in% \"individuals\"] <- NA\n",
      ""
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-status-odd", what = "a status that is neither read as present",
    file = "R/pk_records_dwca.R",
    edits = list(c(
      "  if (any(odd)) {\n    dwca_abort(dwca_n(sum(odd), \"record has\", \"records have\"), \" an `occ",
      "  if (FALSE) {\n    dwca_abort(dwca_n(sum(odd), \"record has\", \"records have\"), \" an `occ"
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-absent-count", what = "an absence with a count let by",
    file = "R/pk_records_dwca.R",
    edits = list(c(
      "both <- absent & (count > 0) %in% TRUE",
      "both <- rep(FALSE, length(absent))"
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-zero-present", what = "a count of 0 read as a detection",
    file = "R/pk_records_dwca.R",
    edits = list(c(
      "  absent | count %in% 0\n",
      "  absent\n"
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-clocks-mixed", what = "an event on two clocks read on the first",
    file = "R/pk_records_dwca.R",
    edits = list(c(
      "  if (length(mixed)) {",
      "  if (FALSE) {"
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-clocks-interval", what = "an interval whose ends are on two clocks read",
    file = "R/pk_records_dwca.R",
    edits = list(c(
      ", clock$k[clock$two], k[line$clocks])",
      ", k[line$clocks])"
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-offset-archive", what = "the archive's offset read over the caller's",
    file = "R/pk_records_dwca.R",
    edits = list(c(
      "offset <- ifelse(is.na(offset), as.numeric(written), offset)",
      "offset <- ifelse(is.na(written), offset, as.numeric(written))"
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-offset-unsettled", what = "two clocks refused though the caller gives one",
    file = "R/pk_records_dwca.R",
    edits = list(c(
      ", which(!is.na(offset)))\n  if (length(mixed))",
      ", integer())\n  if (length(mixed))"
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-dates-two", what = "an event with two dates read by its first",
    file = "R/pk_records_dwca.R",
    edits = list(c(
      "      dwca_one(span, k, n)$two, text, k, visit",
      "      integer(), text, k, visit"
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-interval-instant", what = "a record dated by an interval read as an instant",
    file = "R/pk_records_dwca.R",
    edits = list(c(
      "    if (any(wide)) {",
      "    if (FALSE) {"
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-outside-read", what = "a record outside its event's dates read",
    file = "R/pk_records_dwca.R",
    edits = list(c(
      "    if (any(outside)) {",
      "    if (FALSE) {"
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-frame-ignored", what = "an event's interval taken from its records where its row gives one",
    file = "R/pk_records_dwca.R",
    edits = list(c(
      "bare <- is.na(start)",
      "bare <- rep(TRUE, n)"
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-date-timed", what = "a record dated with no clock time given midnight",
    file = "R/pk_records_dwca.R",
    edits = list(c(
      "time <- ifelse(own$instant %in% TRUE, pmax(own$start, start[k]), NA_real_)",
      "time <- pmax(own$start, start[k])"
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-place-two", what = "an event at two places read at the first",
    file = "R/pk_records_dwca.R",
    edits = list(c(
      "dwca_one_abort(p$two, place",
      "dwca_one_abort(integer(), place"
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-place-short", what = "a place's coordinates written short",
    file = "R/pk_records_dwca.R",
    edits = list(c(
      "sprintf(\"%.15g\", v + 0)",
      "sprintf(\"%.5g\", v + 0)"
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-place-clash", what = "an event with no place given another's",
    file = "R/pk_records_dwca.R",
    edits = list(c(
      "  if (any(clash)) {",
      "  if (FALSE) {"
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-effort-half", what = "a sample size with no unit kept",
    file = "R/pk_records_dwca.R",
    edits = list(c(
      "  value[half] <- NA\n",
      ""
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-effort-two", what = "an event with two sample sizes read by the first",
    file = "R/pk_records_dwca.R",
    edits = list(c(
      "dwca_one_abort(dwca_one(paste(value, unit)[!is.na(size)], k[!is.na(size)], n)$two, size",
      "dwca_one_abort(integer(), size"
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-effort-half-count", what = "events with half a sample size not counted",
    file = "R/pk_records_dwca.R",
    edits = list(c(
      "half = length(setdiff(k[half], which(!is.na(whole))))",
      "half = 0L"
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-no-meta", what = "an archive with no meta.xml not named as one",
    file = "R/records-dwca.R",
    edits = list(c(
      "if (!file.exists(f)) dwca_abort(\"The archive has no meta.xml",
      "if (FALSE) dwca_abort(\"The archive has no meta.xml"
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-no-xml2", what = "no word on what to install without xml2",
    file = "R/records-dwca.R",
    edits = list(c(
      "if (!dwca_xml2_installed()) {",
      "if (FALSE) {"
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-two-cores", what = "an archive with two cores read by the first",
    file = "R/records-dwca.R",
    edits = list(c(
      "if (length(core) != 1L) bad(",
      "if (length(core) < 1L) bad("
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-default-sep", what = "a separator meta.xml leaves out taken for a tab",
    file = "R/records-dwca.R",
    edits = list(c(
      "get(\"fieldsTerminatedBy\", \",\")",
      "get(\"fieldsTerminatedBy\", \"\\t\")"
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-default-quote", what = "a quote meta.xml leaves out taken for none",
    file = "R/records-dwca.R",
    edits = list(c(
      "get(\"fieldsEnclosedBy\", \"\\\"\")",
      "get(\"fieldsEnclosedBy\", \"\")"
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-default-header", what = "a header passed over that meta.xml does not say is there",
    file = "R/records-dwca.R",
    edits = list(c(
      "get(\"ignoreHeaderLines\", \"0\")",
      "get(\"ignoreHeaderLines\", \"1\")"
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-header-fixed", what = "one header line passed over, whatever meta.xml says",
    file = "R/records-dwca.R",
    edits = list(c(
      "passed <- seq_along(lines) <= s$header",
      "passed <- seq_along(lines) <= 1L"
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-ends-header", what = "a file all on its header line read as one with no rows",
    file = "R/records-dwca.R",
    edits = list(c(
      "  whole(lines[passed])\n",
      ""
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-ends-records", what = "a line end inside a record let by",
    file = "R/records-dwca.R",
    edits = list(c(
      "  whole(unquoted)\n",
      ""
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-no-id", what = "an event file whose ids are not placed read",
    file = "R/records-dwca.R",
    edits = list(c(
      "if (type[1] == \"Event\" && anyNA(c(meta[[1]]$id, meta[[occ]]$id))) {",
      "if (FALSE) {"
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-date-format", what = "dates written in another order read as year, month and day",
    file = "R/records-dwca.R",
    edits = list(c(
      "if (!grepl(\"^(YYYY-MM-DD.*)?$\", toupper(format))) bad(",
      "if (FALSE) bad("
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-index-text", what = "a column index that is no number let by",
    file = "R/records-dwca.R",
    edits = list(c(
      "if (any(!is.na(v) & !grepl(\"^[0-9]{1,6}$\", v))) bad(\"an index",
      "if (FALSE) bad(\"an index"
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-field-unnamed", what = "a field that names no term let by",
    file = "R/records-dwca.R",
    edits = list(c(
      "if (anyNA(terms$uri)) bad(",
      "if (FALSE) bad("
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-term-twice", what = "a term given twice let by",
    file = "R/records-dwca.R",
    edits = list(c(
      "if (anyDuplicated(terms$term)) bad(",
      "if (FALSE) bad("
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-header-text", what = "a count of header lines that is no number let by",
    file = "R/records-dwca.R",
    edits = list(c(
      "if (!grepl(\"^[0-9]{1,6}$\", header)) bad(",
      "if (FALSE) bad("
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-sep-long", what = "a separator of two characters let by",
    file = "R/records-dwca.R",
    edits = list(c(
      "if (nchar(sep, \"bytes\") != 1L) bad(",
      "if (FALSE) bad("
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-quote-long", what = "a quote of two characters let by",
    file = "R/records-dwca.R",
    edits = list(c(
      "if (nchar(quote, \"bytes\") > 1L) bad(",
      "if (FALSE) bad("
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-lines-odd", what = "a line end that is none let by",
    file = "R/records-dwca.R",
    edits = list(c(
      "if (!lines %in% c(\"\\n\", \"\\r\\n\", \"\\r\")) bad(",
      "if (FALSE) bad("
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-file-empty", what = "an empty file not named as one",
    file = "R/records-dwca.R",
    edits = list(c(
      "if (!length(bytes)) bad(\"it is empty\")",
      "if (!length(bytes)) return(list(character()))"
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-encoding-ignored", what = "a file read as UTF-8 whatever its encoding",
    file = "R/records-dwca.R",
    edits = list(c(
      "if (!toupper(s$encoding) %in% c(\"UTF-8\", \"UTF8\")) {",
      "if (FALSE) {"
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-encoding-unknown", what = "an encoding no one knows let by",
    file = "R/records-dwca.R",
    edits = list(c(
      "if (is.null(bytes)) bad(\"it is not text in \"",
      "if (FALSE) bad(\"it is not text in \""
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-not-utf8", what = "text that is not UTF-8 read",
    file = "R/records-dwca.R",
    edits = list(c(
      "if (!all(validUTF8(lines))) bad(",
      "if (FALSE) bad("
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-nul", what = "a file with a NUL byte not named as one",
    file = "R/records-dwca.R",
    edits = list(c(
      "if (any(bytes == as.raw(0L))) bad(",
      "if (FALSE) bad("
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-mark", what = "a byte-order mark read as part of the first value",
    file = "R/records-dwca.R",
    edits = list(c(
      "if (identical(bytes[1:3], as.raw(c(0xef, 0xbb, 0xbf)))) bytes <- bytes[-(1:3)]",
      ""
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-line-cr", what = "lines ended by a carriage return read as one",
    file = "R/records-dwca.R",
    edits = list(c(
      "end <- if (s$lines == \"\\r\") \"\\r\" else \"\\n\"",
      "end <- \"\\n\""
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-line-crlf", what = "the carriage return of a line end kept",
    file = "R/records-dwca.R",
    edits = list(c(
      "if (end == \"\\n\") lines <- sub(\"\\r$\", \"\", lines, useBytes = TRUE)",
      ""
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-quote-stray", what = "a stray quote let by",
    file = "R/records-dwca.R",
    edits = list(c(
      "if (!all(shape)) {",
      "if (FALSE) {"
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-fields-uneven", what = "records of uneven numbers of fields let by",
    file = "R/records-dwca.R",
    edits = list(c(
      "  if (any(off)) {\n    bad(",
      "  if (FALSE) {\n    bad("
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-column-past", what = "a column past the file's last let by",
    file = "R/records-dwca.R",
    edits = list(c(
      "if (n_fields[1] < need) bad(",
      "if (FALSE) bad("
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-quote-in-text", what = "a quote read where meta.xml says there are none",
    file = "R/records-dwca.R",
    edits = list(c(
      "src, sep = s$sep, quote = s$quote,",
      "src, sep = s$sep, quote = \"\\\"\","
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-file-outside", what = "a file outside the archive read",
    file = "R/records-dwca.R",
    edits = list(c(
      "if (grepl(\"^(/|~|",
      "if (FALSE && grepl(\"^(/|~|"
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-file-gone", what = "a file the archive lacks not named",
    file = "R/records-dwca.R",
    edits = list(c(
      "if (!file.exists(file.path(dir, f))) dwca_abort(",
      "if (FALSE) dwca_abort("
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-file-none", what = "a table with no file read",
    file = "R/records-dwca.R",
    edits = list(c(
      "if (!length(s$files)) dwca_abort(",
      "if (FALSE) dwca_abort("
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-files-first", what = "only the first of a table's files read",
    file = "R/records-dwca.R",
    edits = list(c(
      "parts <- lapply(file.path(dir, s$files), dwca_file_read, s = s)",
      "parts <- lapply(file.path(dir, s$files)[1], dwca_file_read, s = s)"
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-na-text", what = "the text NA read as a value",
    file = "R/records-dwca.R",
    edits = list(c(
      "    if (!keep_na) w[w %in% \"NA\"] <- NA\n",
      ""
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-na-status", what = "a status written NA read as none given",
    file = "R/records-dwca.R",
    edits = list(c(
      "if (!keep_na) w[w %in% \"NA\"] <- NA",
      "w[w %in% \"NA\"] <- NA"
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-untrimmed", what = "surrounding spaces kept",
    file = "R/records-dwca.R",
    edits = list(c(
      "w <- wi_trim(u)",
      "w <- replace(u, u %in% \"\", NA)"
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-constant-lost", what = "a term with a value and no column lost",
    file = "R/records-dwca.R",
    edits = list(c(
      "t <- s$terms[!is.na(s$terms$column) | !is.na(s$terms$default), , drop = FALSE]",
      "t <- s$terms[!is.na(s$terms$column), , drop = FALSE]"
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-default-lost", what = "the empty cells of a term with a default left empty",
    file = "R/records-dwca.R",
    edits = list(c(
      "if (!is.na(t$default[i])) v[is.na(v)]",
      "if (!is.na(t$default[i]) && all(is.na(v))) v[is.na(v)]"
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-core-type", what = "an archive whose core is neither read",
    file = "R/records-dwca.R",
    edits = list(c(
      "if (!type[1] %in% c(\"Event\", \"Occurrence\")) {",
      "if (FALSE) {"
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-no-occurrences", what = "an archive with no occurrences read",
    file = "R/records-dwca.R",
    edits = list(c(
      "if (length(occ) != 1L) {",
      "if (FALSE) {"
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-id-twice", what = "an event id used twice read",
    file = "R/records-dwca.R",
    edits = list(c(
      "    if (length(twice)) {",
      "    if (FALSE) {"
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-others-unnamed", what = "the files not read not named",
    file = "R/records-dwca.R",
    edits = list(c(
      "others = unlist(lapply(meta[setdiff(seq_along(meta), c(1L, occ))], `[[`, \"files\"))",
      "others = character()"
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-number-odd", what = "a number that does not parse read as missing",
    file = "R/records-dwca.R",
    edits = list(c(
      "  if (any(odd)) {\n    dwca_abort(dwca_n(sum(odd), \"value\"",
      "  if (FALSE) {\n    dwca_abort(dwca_n(sum(odd), \"value\""
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-number-below", what = "a count below 0 let by",
    file = "R/records-dwca.R",
    edits = list(c(
      "if (any(out < least, na.rm = TRUE)) {",
      "if (FALSE) {"
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-date-odd", what = "a date of another form read as missing",
    file = "R/records-dwca.R",
    edits = list(c(
      "  if (!all(ok)) {",
      "  if (FALSE) {"
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-date-day", what = "a date with no time ended as it began",
    file = "R/records-dwca.R",
    edits = list(c(
      "ifelse(clock, 0, 86399)",
      "ifelse(clock, 0, 0)"
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-date-minutes", what = "the minutes of an offset lost",
    file = "R/records-dwca.R",
    edits = list(c(
      "substr(digits, nchar(digits) - 1L, nchar(digits)), \"\")) / 60",
      "substr(digits, nchar(digits) - 1L, nchar(digits)), \"\")) * 0"
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-date-west", what = "an offset west of Greenwich read as east",
    file = "R/records-dwca.R",
    edits = list(c(
      "== \"-\", -hours, hours)",
      "== \"-\", hours, hours)"
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-date-far", what = "an offset no clock is set to read",
    file = "R/records-dwca.R",
    edits = list(c(
      "list(ok = !is.na(at) & !far,",
      "list(ok = !is.na(at),"
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-date-open", what = "an interval with no end read as a date",
    file = "R/records-dwca.R",
    edits = list(c(
      "  n_ends[grepl(\"/$\", u)] <- 0L\n",
      ""
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-date-three", what = "three dates joined read as an interval",
    file = "R/records-dwca.R",
    edits = list(c(
      "n_ends %in% 1:2",
      "n_ends > 0L"
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-date-back", what = "an interval that ends before it starts read",
    file = "R/records-dwca.R",
    edits = list(c(
      "  if (any(back)) {",
      "  if (FALSE) {"
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-offset-text", what = "an `utc_offset` that is no number let by",
    file = "R/records-dwca.R",
    edits = list(c(
      "if (!is.numeric(utc_offset) || !length(utc_offset) || any(!is.finite(utc_offset))) {",
      "if (FALSE) {"
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-offset-far", what = "an `utc_offset` no clock is set to let by",
    file = "R/records-dwca.R",
    edits = list(c(
      "  if (any(out)) {",
      "  if (FALSE) {"
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-offset-unnamed", what = "two offsets with no names let by",
    file = "R/records-dwca.R",
    edits = list(c(
      "if (length(utc_offset) > 1L) {",
      "if (FALSE) {"
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-offset-twice", what = "an event given two offsets let by",
    file = "R/records-dwca.R",
    edits = list(c(
      "if (anyDuplicated(nm)) dwca_abort(",
      "if (FALSE) dwca_abort("
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-offset-stranger", what = "an offset for no event of the archive let by",
    file = "R/records-dwca.R",
    edits = list(c(
      "if (length(odd)) dwca_abort(\"`utc_offset` names an event the",
      "if (FALSE) dwca_abort(\"`utc_offset` names an event the"
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-check-longitude", what = "a Z that cannot be true not found",
    file = "R/records-dwca.R",
    edits = list(c(
      "%% 24 - 12) > 4",
      "%% 24 - 12) > 12"
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-check-round", what = "an offset across the date line found",
    file = "R/records-dwca.R",
    edits = list(c(
      "abs(((e$utc_offset - e$longitude / 15) + 12) %% 24 - 12) > 4",
      "abs(e$utc_offset - e$longitude / 15) > 4"
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-check-clock", what = "times with no offset not found",
    file = "R/records-dwca.R",
    edits = list(c(
      "lost <- r$clock & is.na(e$utc_offset)",
      "lost <- rep(FALSE, nrow(e))"
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-check-no-zeros", what = "an archive of occurrences alone passed as if it held its empty events",
    file = "R/records-dwca.R",
    edits = list(c(
      "is not in the archive\", 0, \"found\")",
      "is not in the archive\", 0, \"pass\")"
    )),
    tests = "pk_records_dwca"
  ),
  list(
    id = "dwca-check-no-file", what = "every event of an archive of occurrences alone found to lack an event row",
    file = "R/records-dwca.R",
    edits = list(c(
      "\"no event file\", 0, \"info\")",
      "\"no event file\", sum(e$n_records > 0))"
    )),
    tests = "pk_records_dwca"
  ),
  # ---- the survey Get started is built on, held to the design it was drawn from (peek#47)
  list(
    id = "start-design-detection",
    what = "the long_weak design's detection changed after the Get started survey was drawn from it",
    file = "R/recovery-occupancy.R",
    edits = list(c(
      "\"A long survey with weak detection\", 60, 12, 0.5, 0.15)",
      "\"A long survey with weak detection\", 60, 12, 0.5, 0.2)"
    )),
    tests = "records_start"
  ),
  list(
    id = "start-design-weeks",
    what = "the long_weak design made a week longer than the Get started survey",
    file = "R/recovery-occupancy.R",
    edits = list(c(
      "\"A long survey with weak detection\", 60, 12, 0.5, 0.15)",
      "\"A long survey with weak detection\", 60, 13, 0.5, 0.15)"
    )),
    tests = "records_start"
  ),
  list(
    id = "start-load-hidden",
    what = "the chunk of Get started that loads its records hidden, so a reader does not have them",
    file = "vignettes/peek.Rmd",
    edits = list(c("```{r load}", "```{r load, echo = FALSE}")),
    tests = "records_start"
  ),
  # ---- the readers of PCR results (peek#27)
  list(
    id = "pcr-apart-not-run", what = "a species with no result in a sample taken for one run apart",
    file = "R/records-pcr.R",
    edits = list(c(
      "  d <- d[one %in% one[!is.na(d$detected)], ]\n",
      ""
    )),
    tests = "pk_records_pcr_long"
  ),
  list(
    id = "pcr-apart-run", what = "species that share their labels refused where each lost another PCR",
    file = "R/records-pcr.R",
    edits = list(c(
      "  pcr_apart(d)\n",
      "  pcr_apart(d[ran, ])\n"
    )),
    tests = "pk_records_pcr_long"
  ),
  list(
    id = "pcr-sheet-unsaid", what = "a message about one sheet said of the whole workbook",
    file = "R/records-pcr.R",
    edits = list(c(
      "what <- if (is.null(sheet)) \"The file\" else paste0(\"The sheet \\\"\", sheet, \"\\\" of\")",
      "what <- \"The file\""
    )),
    tests = "pk_records_pcr_long"
  ),
  list(
    id = "pcr-column-empty", what = "an argument with no name in it left to an unclear error",
    file = "R/records-pcr.R",
    edits = list(c(
      "  if (length(unnamed)) pcr_abort(",
      "  if (FALSE) pcr_abort("
    )),
    tests = "pk_records_pcr"
  ),
  list(
    id = "pcr-row-place", what = "a message's row counted without the file's empty lines",
    file = "R/records-pcr.R",
    edits = list(c(
      "  row <- at[row]\n",
      ""
    )),
    tests = "pk_records_pcr"
  ),
  list(
    id = "pcr-long-result-many", what = "a second column of results dropped without a word",
    file = "R/pk_records_pcr_long.R",
    edits = list(c(
      "  chk::chk_string(result, x_name = \"`result`\")\n",
      ""
    )),
    tests = "pk_records_pcr"
  ),
  list(
    id = "pcr-cell-decimal", what = "a workbook's decimals written with the session's mark",
    file = "R/records-pcr.R",
    edits = list(c(
      ", decimal.mark = \".\"))",
      "))"
    )),
    tests = "pk_records_pcr"
  ),
  list(
    id = "pcr-header-blank", what = "a column with no name given one made of its cells",
    file = "R/records-pcr.R",
    edits = list(c(
      "  names(out) <- names(cells)\n",
      ""
    )),
    tests = "pk_records_pcr"
  ),
  list(
    id = "pcr-species-name", what = "the species given by name not written",
    file = "R/records-pcr.R",
    edits = list(c(
      "out$taxon <- if (is.null(taxon)) species else",
      "out$taxon <- if (is.null(taxon)) \"species\" else"
    )),
    tests = "pk_records_pcr"
  ),
  list(
    id = "pcr-unit-pasted", what = "PCRs keyed by pasted text, so a site in two spellings is two",
    file = "R/records-pcr.R",
    edits = list(c(
      "  unit <- records_unit_key(d)\n  first",
      "  unit <- paste(d$site, d$visit, d$replicate)\n  unit <- match(unit, unique(unit))\n  first"
    )),
    tests = "pk_records_pcr"
  ),
  list(
    id = "wi-csv-empty-line", what = "an empty line of a CSV read as a record",
    file = "R/records-wi.R",
    edits = list(c(
      "empty <- by_hand & !nzchar(lines) & !open",
      "empty <- rep(FALSE, length(lines))"
    )),
    tests = "pk_records_pcr_long"
  ),
  list(
    id = "wi-csv-by-hand", what = "a bundle's file read as one kept by hand, its empty lines let through",
    file = "R/records-wi.R",
    edits = list(c("by_hand = FALSE", "by_hand = TRUE")),
    tests = "pk_records_wi"
  ),
  list(
    id = "wi-csv-unnamed", what = "columns with no name read as one column repeated",
    file = "R/records-wi.R",
    edits = list(c(
      "duplicated(names(out)) & !(by_hand & !nzchar(names(out)))",
      "duplicated(names(out))"
    )),
    tests = "pk_records_pcr_long"
  ),
  list(
    id = "pcr-blank-row", what = "a PCR with no result given an unknown row, so a sample of negatives reads unknown",
    file = "R/records-pcr.R",
    edits = list(c(
      "pcr_records(d[ran, names(d) != \"row\"], taxa, date)",
      "pcr_records(d[names(d) != \"row\"], taxa, date)"
    )),
    tests = "pk_records_pcr"
  ),
  list(
    id = "pcr-not-assayed", what = "a species not assayed in a PCR given no row, so it reads as not detected",
    file = "R/records-pcr.R",
    edits = list(c(
      "gone <- setdiff(seq_len(length(first) * length(taxa)), held)",
      "gone <- integer()"
    )),
    tests = "pk_records_pcr"
  ),
  list(
    id = "pcr-not-assayed-copied", what = "a species not assayed given another species' result",
    file = "R/records-pcr.R",
    edits = list(c(
      "add[[col]] <- add[[col]][NA_integer_][rep(1L, nrow(add))]",
      "add[[col]] <- add[[col]]"
    )),
    tests = "pk_records_pcr"
  ),
  list(
    id = "pcr-wells-apart", what = "species in wells of their own read",
    file = "R/records-pcr.R",
    edits = list(c(
      "  if (length(off)) {",
      "  if (FALSE) {"
    )),
    tests = "pk_records_pcr"
  ),
  list(
    id = "pcr-wells-apart-all", what = "species in wells of their own read where a third shares with both",
    file = "R/records-pcr.R",
    edits = list(c(
      "    if (any(none)) taxa[",
      "    if (all(none)) taxa["
    )),
    tests = "pk_records_pcr"
  ),
  list(
    id = "pcr-wells-part-silent", what = "replicate labels shared in part read without a word",
    file = "R/records-pcr.R",
    edits = list(c(
      "  warning(\n    \"In \", pcr_count(length(found$part)",
      "  list(\n    \"In \", pcr_count(length(found$part)"
    )),
    tests = "pk_records_pcr"
  ),
  list(
    id = "pcr-site-lost-silent", what = "a site left with no PCR dropped without a word",
    file = "R/records-pcr.R",
    edits = list(c(
      "  if (length(lost)) {",
      "  if (FALSE) {"
    )),
    tests = "pk_records_pcr"
  ),
  list(
    id = "pcr-none-run", what = "a file with no result read",
    file = "R/records-pcr.R",
    edits = list(c(
      "if (!any(ran)) pcr_abort(",
      "if (FALSE) pcr_abort("
    )),
    tests = "pk_records_pcr"
  ),
  list(
    id = "pcr-no-rows", what = "a file with no rows left to an unclear error",
    file = "R/records-pcr.R",
    edits = list(c(
      "if (!length(row)) pcr_abort(",
      "if (FALSE) pcr_abort("
    )),
    tests = "pk_records_pcr"
  ),
  list(
    id = "pcr-empty-row", what = "a row with nothing in it read as a PCR with no site",
    file = "R/records-pcr.R",
    edits = list(c(
      "row <- which(rowSums(!is.na(x)) > 0)",
      "row <- seq_len(nrow(x))"
    )),
    tests = "pk_records_pcr"
  ),
  list(
    id = "pcr-dead-species", what = "a species whose every PCR was not run left out of the table",
    file = "R/records-pcr.R",
    edits = list(c(
      "taxa <- unique(c(d$taxon[ran], d$taxon))",
      "taxa <- unique(d$taxon[ran])"
    )),
    tests = "pk_records_pcr"
  ),
  list(
    id = "pcr-result-any", what = "a result that is not 0 or 1 read as not run",
    file = "R/records-pcr.R",
    edits = list(c(
      "bad <- !is.na(v) & !v %in% c(\"0\", \"1\")",
      "bad <- rep(FALSE, length(v))"
    )),
    tests = "pk_records_pcr"
  ),
  list(
    id = "pcr-na-codes", what = "the codes for a missing value not read",
    file = "R/records-pcr.R",
    edits = list(c(
      "coded <- function(v) replace(v, v %in% wi_strip(na), NA)",
      "coded <- function(v) v"
    )),
    tests = "pk_records_pcr"
  ),
  list(
    id = "pcr-na-untrimmed", what = "a code for a missing value not trimmed as the cells are",
    file = "R/records-pcr.R",
    edits = list(c(
      "v %in% wi_strip(na)",
      "v %in% na"
    )),
    tests = "pk_records_pcr"
  ),
  list(
    id = "pcr-untrimmed", what = "a cell's surrounding spaces kept",
    file = "R/records-pcr.R",
    edits = list(c(
      "  x[] <- lapply(x, wi_trim)\n",
      ""
    )),
    tests = "pk_records_pcr"
  ),
  list(
    id = "pcr-id-missing", what = "a row with no site, visit, replicate or species let through",
    file = "R/records-pcr.R",
    edits = list(c(
      "    if (any(none)) {\n",
      "    if (FALSE) {\n"
    )),
    tests = "pk_records_pcr"
  ),
  list(
    id = "pcr-date-loose", what = "a date in another form read",
    file = "R/records-pcr.R",
    edits = list(c(
      "(is.na(out) | !grepl(\"^[0-9]{4}-[0-9]{2}-[0-9]{2}$\", v))",
      "is.na(out)"
    )),
    tests = "pk_records_pcr"
  ),
  list(
    id = "pcr-two-dates", what = "a PCR with two dates left to an unclear error",
    file = "R/records-pcr.R",
    edits = list(c(
      "  if (length(two)) {",
      "  if (FALSE) {"
    )),
    tests = "pk_records_pcr"
  ),
  list(
    id = "pcr-once", what = "a PCR or a sample the file repeats let through",
    file = "R/records-pcr.R",
    edits = list(c(
      "  if (any(again)) {",
      "  if (FALSE) {"
    )),
    tests = "pk_records_pcr"
  ),
  list(
    id = "pcr-species-both", what = "the species given twice, or not at all, let through",
    file = "R/records-pcr.R",
    edits = list(c(
      "if (is.null(taxon) == is.null(species)) {",
      "if (FALSE) {"
    )),
    tests = "pk_records_pcr"
  ),
  list(
    id = "pcr-species-empty", what = "a species with no name accepted",
    file = "R/records-pcr.R",
    edits = list(c(
      "if (!nzchar(species)) pcr_abort(",
      "if (FALSE) pcr_abort("
    )),
    tests = "pk_records_pcr"
  ),
  list(
    id = "pcr-result-as-id", what = "a column of results read as a site, a visit or a replicate too",
    file = "R/records-pcr.R",
    edits = list(c(
      "for (col in intersect(result, unlist(one))) {",
      "for (col in character()) {"
    )),
    tests = "pk_records_pcr"
  ),
  list(
    id = "pcr-column-absent", what = "a column the file lacks left to an unclear error",
    file = "R/records-pcr.R",
    edits = list(c(
      "  if (length(lacks)) {",
      "  if (FALSE) {"
    )),
    tests = "pk_records_pcr"
  ),
  list(
    id = "pcr-sheet-csv", what = "a sheet named for a CSV ignored",
    file = "R/records-pcr.R",
    edits = list(c(
      "  if (!is.null(sheet)) {\n    pcr_abort(",
      "  if (FALSE) {\n    pcr_abort("
    )),
    tests = "pk_records_pcr"
  ),
  list(
    id = "pcr-sheet-first", what = "a workbook of several sheets read by its first",
    file = "R/records-pcr.R",
    edits = list(c(
      "    if (length(sheets) > 1L) {",
      "    if (FALSE) {"
    ), c(
      "    sheet <- sheets\n",
      "    sheet <- sheets[1]\n"
    )),
    tests = "pk_records_pcr"
  ),
  list(
    id = "pcr-sheet-absent", what = "a sheet the workbook lacks left to an unclear error",
    file = "R/records-pcr.R",
    edits = list(c(
      "  if (!sheet %in% sheets) {",
      "  if (FALSE) {"
    )),
    tests = "pk_records_pcr"
  ),
  list(
    id = "pcr-sheet-repeats", what = "a sheet whose header names a column twice read by the first",
    file = "R/records-pcr.R",
    edits = list(c(
      "  if (length(twice)) {",
      "  if (FALSE) {"
    )),
    tests = "pk_records_pcr"
  ),
  list(
    id = "pcr-cell-column-type", what = "a workbook's cells read as text, a date as its serial number",
    file = "R/records-pcr.R",
    edits = list(c(
      "col_types = \"list\"",
      "col_types = \"text\""
    )),
    tests = "pk_records_pcr"
  ),
  list(
    id = "pcr-cell-number", what = "a number in a workbook written in short, so 100000 is 1e+05",
    file = "R/records-pcr.R",
    edits = list(c(
      "format(v, digits = 15, scientific = FALSE, trim = TRUE, decimal.mark = \".\")",
      "as.character(v)"
    )),
    tests = "pk_records_pcr"
  ),
  list(
    id = "pcr-cell-date", what = "a date cell written with its midnight",
    file = "R/records-pcr.R",
    edits = list(c(
      "if (whole) \"%Y-%m-%d\" else \"%Y-%m-%d %H:%M:%S\"",
      "\"%Y-%m-%d %H:%M:%S\""
    )),
    tests = "pk_records_pcr"
  ),
  list(
    id = "pcr-readxl", what = "a workbook without readxl left to an unclear error",
    file = "R/records-pcr.R",
    edits = list(c(
      "if (!pcr_readxl_installed()) {",
      "if (FALSE) {"
    )),
    tests = "pk_records_pcr"
  ),
  list(
    id = "pcr-workbook-error", what = "a file that is no workbook left to readxl's own error",
    file = "R/records-pcr.R",
    edits = list(c(
      "tryCatch(expr, error = function(e) {",
      "tryCatch(expr, interrupt = function(e) {"
    )),
    tests = "pk_records_pcr"
  ),
  list(
    id = "pcr-extension-case", what = "a workbook with its extension in capitals read as a CSV",
    file = "R/records-pcr.R",
    edits = list(c(
      "path, ignore.case = TRUE)",
      "path)"
    )),
    tests = "pk_records_pcr"
  ),
  list(
    id = "pcr-row-order", what = "the rows for species not assayed left at the table's end",
    file = "R/records-pcr.R",
    edits = list(c(
      "rbind(d, add)[order(c(held, gone)), , drop = FALSE]",
      "rbind(d, add)"
    )),
    tests = "pk_records_pcr"
  ),
  list(
    id = "pcr-csv-whose", what = "a message about a PCR file that calls it a bundle's",
    file = "R/records-pcr.R",
    edits = list(c(
      "wi_csv_read(path, whose = \"The file\", by_hand = TRUE)",
      "wi_csv_read(path, by_hand = TRUE)"
    )),
    tests = "pk_records_pcr"
  ),
  list(
    id = "pcr-wide-flatten", what = "a sheet's results laid out by column, not by sample",
    file = "R/pk_records_pcr_wide.R",
    edits = list(c(
      "as.vector(t(x$result))",
      "as.vector(x$result)"
    )),
    tests = "pk_records_pcr"
  ),
  list(
    id = "pcr-wide-twice", what = "a column of results named twice read as two PCRs",
    file = "R/pk_records_pcr_wide.R",
    edits = list(c(
      "if (anyDuplicated(result)) pcr_abort(",
      "if (FALSE) pcr_abort("
    )),
    tests = "pk_records_pcr"
  ),
  list(
    id = "pcr-wide-label", what = "a sheet's PCRs numbered after those not run are left out",
    file = "R/pk_records_pcr_wide.R",
    edits = list(c(
      "rep(as.character(seq_len(n)), nrow(x$id))",
      "unlist(lapply(seq_len(nrow(x$id)), function(i) as.character(order(order(is.na(x$result[i, ]))))))"
    )),
    tests = "pk_records_pcr"
  ),
  list(
    id = "wi-csv-mark", what = "a byte-order mark left before a CSV's header",
    file = "R/records-wi.R",
    edits = list(c(
      "marked <- identical(",
      "marked <- FALSE && identical("
    )),
    tests = "pk_records_wi|pk_records_pcr_long"
  )
)

# The tests that may be skipped where the unmutated suite runs, each with why. Any other skip
# stops the script, since a skipped test cannot be shown red. A test listed here is skipped on
# this machine for a reason no change to peek removes; the list the run ends with names it
# among the tests no row turned red.
expected_skips <- c(
  "test-pk_fit_multiscale.R: a constant fit is goccu()'s at 23 samples, where goccu() can run that many" =
    "goccu() of unmarked 1.5.2 and before cannot fit 23 samples a site; it runs once a later release is installed"
)

count_fixed <- function(text, piece) {
  hits <- gregexpr(piece, text, fixed = TRUE)[[1]]
  if (hits[1] == -1) 0L else length(hits)
}

# What one test run executes, as its own Rscript: the test files whose names match the filter
# (all of them when it is empty) in the package at the path given, one RESULT line of failed,
# errored, run and skipped counts, then one TEST line a test: its state, its seconds, its file
# and its name, the name last since it is free text.
tests_runner <- c(
  "a <- commandArgs(trailingOnly = TRUE)",
  "r <- as.data.frame(devtools::test(a[1], filter = if (nzchar(a[2])) a[2], reporter = 'silent',",
  "                                  stop_on_failure = FALSE))",
  "cat('RESULT', sum(r$failed), sum(r$error), nrow(r), sum(r$skipped), '\\n')",
  "bad <- r$failed > 0 | r$error",
  "state <- ifelse(bad, 'red', ifelse(r$skipped, 'skip', 'green'))",
  "cat(paste0('TEST\\t', state, '\\t', r$real, '\\t', r$file, '\\t', r$test), sep = '\\n')"
)

# Start a test run of `pkg` without waiting for it: its output goes to `out`, its process id to
# `out.pid`, and its exit status to `out.rc` once it has ended: written to another name and
# then moved, so `out.rc` exists only when the run is over, however it ended, and is never
# seen half written. The run is serial whatever DESCRIPTION says (peek#151): the rows are
# already side by side, and each would start test processes of its own.
tests_start <- function(runner, pkg, filter, out) {
  unlink(paste0(out, c("", ".pid", ".rc", ".rc.tmp")))
  sh <- paste(
    'NOT_CRAN=true TESTTHAT_PARALLEL=FALSE Rscript --vanilla "$1" "$2" "$3" > "$4" 2>&1 &',
    'echo $! > "$4.pid"; wait $!; echo $? > "$4.rc.tmp"; mv "$4.rc.tmp" "$4.rc"'
  )
  system2("sh", c("-c", shQuote(sh), "sh", shQuote(runner), shQuote(pkg), shQuote(if (is.null(filter)) "" else filter),
                  shQuote(out)), wait = FALSE)
  invisible(out)
}

# Read a finished test run's output: failed and errored expectation counts, the tests run, and
# the seconds each test file took. With no RESULT line the run itself stopped.
tests_read <- function(out) {
  out <- if (file.exists(out)) readLines(out, warn = FALSE) else character()
  line <- grep("^RESULT ", out, value = TRUE)
  if (length(line) != 1) {
    return(list(failed = NA_integer_, error = NA_integer_, tests = 0L, skipped = NA_integer_, crashed = TRUE,
                skips = character(), files = character(), seconds = numeric()))
  }
  n <- as.integer(strsplit(line, " ")[[1]][2:5])
  each <- strsplit(grep("^TEST\t", out, value = TRUE), "\t", fixed = TRUE)
  name <- vapply(each, function(x) paste0(x[4], ": ", x[5]), "")
  red <- vapply(each, function(x) x[2] == "red", logical(1))
  skip <- vapply(each, function(x) x[2] == "skip", logical(1))
  file <- vapply(each, function(x) x[4], "")
  real <- vapply(each, function(x) as.numeric(x[3]), numeric(1))
  list(failed = n[1], error = n[2], tests = n[3], skipped = n[4], crashed = FALSE,
       all = unique(name), red = unique(name[red]), skips = unique(name[skip]),
       files = unique(file), seconds = tapply(real, file, sum))
}

main <- function() {
  # with ids on the command line, only those mutations are run (a quick look; the logged run is
  # all of them); --workers=N sets how many run side by side
  args <- commandArgs(trailingOnly = TRUE)
  flags <- grepl("^--", args)
  cores <- parallel::detectCores()
  workers <- min(4L, if (is.na(cores)) 4L else cores)
  for (f in args[flags]) {
    v <- sub("^--workers=", "", f)
    if (identical(v, f)) stop("no option called ", f, "; the one option is --workers=N")
    if (!grepl("^[0-9]+$", v) || as.numeric(v) < 1 || (!is.na(cores) && as.numeric(v) > cores)) {
      stop("--workers takes a whole number from 1 to the ", cores, " cores here, not ", v)
    }
    workers <- as.integer(v)
  }
  only <- args[!flags]
  if (length(only)) {
    known <- vapply(mutations, function(m) m$id, "")
    if (!all(only %in% known)) stop("no mutation called ", paste(setdiff(only, known), collapse = ", "))
    mutations <- mutations[known %in% only]
  }
  workers <- min(workers, length(mutations))
  depends <- c("R", "tests", file.path("data-raw", "recovery_mutate.R"))
  dirty <- system2("git", c("status", "--porcelain", "--untracked-files=all", "--", depends), stdout = TRUE)
  if (length(attr(dirty, "status")) || length(dirty)) {
    stop("commit the changes to ", paste(depends, collapse = ", "), " first")
  }
  commit <- system2("git", c("rev-parse", "HEAD"), stdout = TRUE)
  # One worktree of HEAD a worker: a row plants its defect in a file of its worker's copy, so two
  # rows cannot share one. Each is removed when main() returns, however it returns.
  copies <- file.path(tempdir(), paste0("peek_mutate_", seq_len(workers)))
  made <- character()
  on.exit(for (d in made) {
    system2("git", c("worktree", "remove", "--force", shQuote(d)), stdout = FALSE, stderr = FALSE)
  }, add = TRUE)
  for (tmp in copies) {
    if (system2("git", c("worktree", "add", "--detach", shQuote(tmp), "HEAD"), stdout = FALSE, stderr = FALSE) != 0) {
      stop("could not add a worktree at ", tmp)
    }
    made <- c(made, tmp)
  }
  runner <- file.path(tempdir(), "peek_mutate_runner.R")
  writeLines(tests_runner, runner)
  outs <- file.path(tempdir(), paste0("peek_mutate_out_", seq_len(workers), ".txt"))
  # A run still going when main() stops (an error, an interrupt) is ended before its copy is
  # removed; this handler runs first. A run is going while its pid is written and its exit
  # status is not, whatever started it: the run with no mutation as much as a row.
  busy <- vector("list", workers)
  on.exit({
    for (k in seq_len(workers)) {
      pid <- paste0(outs[k], ".pid")
      if (file.exists(pid) && !file.exists(paste0(outs[k], ".rc"))) {
        p <- suppressWarnings(as.integer(readLines(pid, warn = FALSE)))
        if (length(p) == 1 && !is.na(p)) tools::pskill(p)
      }
    }
  }, add = TRUE, after = FALSE)
  stamp <- function() format(Sys.time(), "%Y-%m-%dT%H:%M:%SZ", tz = "UTC")
  cat("recovery_mutate\nstarted", stamp(), "\ncommit", commit, "\n", length(mutations), "mutations\n")
  cat(" ", workers, " workers side by side, of ", cores, " cores\n\n", sep = "")
  tmp <- copies[1]

  # every mutation applies exactly once, checked before anything runs; an edit is a source and
  # its replacement, two strings, so one that lost its replacement (to a rewrap, say) stops here
  # rather than writing the file as NA
  for (m in mutations) {
    text <- paste(readLines(file.path(tmp, m$file)), collapse = "\n")
    for (e in m$edits) {
      if (!is.character(e) || length(e) != 2 || anyNA(e)) stop("mutation ", m$id, ": an edit is not two strings")
      n <- count_fixed(text, e[1])
      if (n != 1) stop("mutation ", m$id, ": its source is found ", n, " times in ", m$file, ", not once")
    }
    # and the planted file still parses, so a row is noticed by the tests and not by a file R
    # cannot read (a parenthesis a replacement opens and never closes reads as noticed)
    if (grepl("[.][rR]$", m$file)) {
      for (e in m$edits) text <- sub(e[1], e[2], text, fixed = TRUE)
      if (inherits(tryCatch(parse(text = text, keep.source = FALSE), error = function(err) err), "error")) {
        stop("mutation ", m$id, ": ", m$file, " does not parse with the mutation applied")
      }
    }
  }

  # the tests with no mutation, in one run in the first copy: they must pass, and none may be
  # skipped but those expected to be. With every row, the whole suite: the list at the end is
  # then of every test there is, the ones no row names included. With chosen rows, only the
  # files those rows name.
  filters <- unique(vapply(mutations, function(m) m$tests, ""))
  all_filter <- if (length(only)) paste(unique(unlist(strsplit(filters, "|", fixed = TRUE))), collapse = "|")
  tests_start(runner, tmp, all_filter, outs[1])
  while (!file.exists(paste0(outs[1], ".rc"))) Sys.sleep(2)
  base <- tests_read(outs[1])
  cat(sprintf("no mutation: %d tests, %d failed, %d errors, %d skipped  (%s)\n\n", base$tests, base$failed,
              base$error, base$skipped, stamp()))
  unexpected <- setdiff(base$skips, names(expected_skips))
  if (length(unexpected)) cat(paste0("skipped, and not expected to be: ", unexpected), sep = "\n")
  # A skip at the top of a test file skips every test in it and leaves no row to count, so the
  # files that ran a test are held to the files that should have: testthat matches a filter
  # against a file's name less its "test-" and its extension.
  test_files <- list.files(file.path(tmp, "tests", "testthat"), pattern = "^test.*\\.[rR]$")
  stems <- sub("\\.[rR]$", "", sub("^test-?", "", test_files))
  wanted <- if (is.null(all_filter)) test_files else test_files[grepl(all_filter, stems)]
  silent <- setdiff(wanted, base$files)
  if (length(silent)) cat(paste0("no test ran in: ", silent), sep = "\n")
  if (base$crashed || base$tests == 0 || base$failed > 0 || base$error > 0 || length(unexpected) ||
        length(silent) || !identical(base$skipped, length(base$skips))) {
    stop("the tests do not pass clean with no mutation, so a mutation's failures would mean nothing")
  }
  for (k in base$skips) cat("skipped, as expected: ", k, "\n   ", expected_skips[[k]], "\n\n", sep = "")

  # The longest rows start first, so none is left to run alone at the end: a row is expected to
  # take what its test files took in the run above. Rows of equal cost keep the table's order.
  cost <- vapply(mutations, function(m) {
    s <- base$seconds[intersect(test_files[grepl(m$tests, stems)], names(base$seconds))]
    sum(s)
  }, numeric(1))
  queue <- order(-cost, seq_along(mutations))

  # Each worker takes the next row: plant it in its copy, start the row's tests and come back;
  # a finished row has its file restored, held to the original, and its result kept by its place
  # in the table.
  results <- vector("list", length(mutations))
  done <- 0L
  while (done < length(mutations)) {
    for (k in seq_len(workers)) {
      if (!is.null(busy[[k]]) || !length(queue)) next
      i <- queue[1]
      queue <- queue[-1]
      m <- mutations[[i]]
      path <- file.path(copies[k], m$file)
      original <- readLines(path)
      text <- paste(original, collapse = "\n")
      for (e in m$edits) text <- sub(e[1], e[2], text, fixed = TRUE)
      writeLines(text, path)
      tests_start(runner, copies[k], m$tests, outs[k])
      busy[[k]] <- list(i = i, path = path, original = original, started = Sys.time())
    }
    Sys.sleep(2)
    for (k in seq_len(workers)) {
      b <- busy[[k]]
      if (is.null(b) || !file.exists(paste0(outs[k], ".rc"))) next
      writeLines(b$original, b$path)
      if (!identical(readLines(b$path), b$original)) {
        stop("mutation ", mutations[[b$i]]$id, ": its file was not restored")
      }
      res <- tests_read(outs[k])
      res$seconds_row <- round(as.numeric(difftime(Sys.time(), b$started, units = "secs")))
      res$stamp <- stamp()
      res$noticed <- isTRUE(res$crashed) || (res$failed + res$error) > 0
      results[[b$i]] <- res
      busy[k] <- list(NULL)
      done <- done + 1L
      # with its counts, so a run stopped part-way still says what each finished row found
      cat(sprintf("done %d of %d: %s %s, %s  (%s, %d s)\n", done, length(mutations), mutations[[b$i]]$id,
                  if (res$noticed) "NOTICED" else "UNNOTICED",
                  if (isTRUE(res$crashed)) "the test run itself stopped" else
                    sprintf("%d failed, %d errors of %d", res$failed, res$error, res$tests),
                  res$stamp, res$seconds_row))
    }
  }
  cat("\n")

  # the rows in the table's order, so a log reads as the ones before it
  reddened <- character()
  unnoticed <- character()
  for (i in seq_along(mutations)) {
    m <- mutations[[i]]
    res <- results[[i]]
    outcome <- if (isTRUE(res$crashed)) {
      "the test run itself stopped"
    } else {
      sprintf("%d failed, %d errors of %d", res$failed, res$error, res$tests)
    }
    cat(sprintf("%-22s %-9s %s\n   tests: %s; %s  (%s, %d s)\n", m$id, if (res$noticed) "NOTICED" else "UNNOTICED",
                m$what, m$tests, outcome, res$stamp, res$seconds_row))
    if (length(res$red)) cat(paste0("      red: ", res$red), sep = "\n")
    reddened <- union(reddened, res$red)
    if (!res$noticed) unnoticed <- c(unnoticed, m$id)
  }
  for (tmp in copies) {
    left <- system2("git", c("-C", shQuote(tmp), "status", "--porcelain"), stdout = TRUE)
    if (length(left)) stop("the copy ", basename(tmp), " was left changed: ", paste(left, collapse = "; "))
  }
  cat(sprintf("\n%d of %d mutations noticed\n", length(mutations) - length(unnoticed), length(mutations)))
  # The claim this script supports is about tests, so it ends by measuring it: of the tests in
  # the files the rows name, which did no row turn red?
  never <- setdiff(base$all, reddened)
  cat(sprintf("\n%d of %d tests turned red under at least one mutation; %d under none:\n",
              length(base$all) - length(never), length(base$all), length(never)))
  if (length(never)) cat(paste0("   ", sort(never)), sep = "\n")
  cat(sprintf("finished %s\n", stamp()))
  if (length(unnoticed)) cat("UNNOTICED:", paste(unnoticed, collapse = ", "), "\n")
  invisible(unnoticed)
}

# quit() does not run on.exit(), so the copies are removed by main() returning before this.
unnoticed <- main()
if (length(unnoticed)) quit(status = 1)
