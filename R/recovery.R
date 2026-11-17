# The recovery harness: does a fit recover the values a survey was simulated from?
#
# A design is a list of
#   kind         "standard" (inside the range we run, held to the bar) or "hard"
#   facts        its numbers, written once: sites, visits and true values. The simulator, the
#                truths and the description are built from them, and the bundle carries them
#                to the model's article
#   description  one line saying what survey this is, built from `facts`
#   simulate     function() returning one simulated survey
#   fit          function(sim) returning a pk_fit
#   targets      function(fit, sim) returning a data frame with one row per quantity held to
#                account: parameter, truth, estimate, lower, upper
# A model's designs are the list `recovery_designs_<model>()` returns, in
# `R/recovery-<model>.R`. The tests and `data-raw/recovery_run.R` both read them from there,
# so a design exists once.
#
# Internal: nothing here is exported, and nothing is documented with roxygen, so the pkgdown
# site has no page for it.

# The bar, set at peek#3's plan gate (owner, 2026-11-15): on a standard design the mean
# estimate is within `bias` of the truth and the interval covers the truth in at least
# `coverage` of fits.
recovery_bar <- c(bias = 0.02, coverage = 0.90)

# One TRUE or FALSE per row of a run's summary. A row with no number does not meet the bar.
recovery_meets_bar <- function(summary, bar = recovery_bar) {
  ok <- abs(summary$bias) <= bar[["bias"]] & summary$coverage >= bar[["coverage"]]
  !is.na(ok) & ok
}

# One TRUE or FALSE per row of the logged run's summary: TRUE where the row stops the run. A
# standard design stops it if it misses the bar or any of its fits raised an error, since bias
# and coverage leave such a fit out; a row with no count of errors stops it too. A hard design
# never does: it is logged for what it shows.
recovery_refused <- function(summary, bar = recovery_bar) {
  if (!"errors" %in% names(summary)) chk::abort_chk("The summary has no `errors` column to refuse on.")
  no_errors <- !is.na(summary[["errors"]]) & summary[["errors"]] == 0
  summary[["kind"]] == "standard" & !(recovery_meets_bar(summary, bar) & no_errors)
}

recovery_designs <- function(model) {
  f <- get0(paste0("recovery_designs_", model), envir = topenv(), mode = "function")
  if (is.null(f)) chk::abort_chk("No recovery designs are defined for the model ", model, ".")
  f()
}

# Simulate `reps` surveys of one design, fit each, and summarise.
#
# Who is counted: every fit returned counts toward `bias` and `coverage`; a fit whose
# interval is missing counts as not covering; a fit that raised an error is counted in
# `errors` and nowhere else, and on a standard design it stops the logged run
# (`recovery_refused()`). The `_rest` columns are the same quantities among fits with no
# failed check. `flags` is the share of returned fits each check failed, and `any` the share
# with at least one. `ran` is how many returned fits ran the check (its `pass` is not NA), or
# for `any` ran at least one; a check no fit ran has no share, NA, and not a share of 0, which
# would read as a check that ran and never failed.
recovery_run <- function(model, design, reps = 1000, seed = 1) {
  if (is.list(design)) {
    d <- design
    design <- NA_character_
  } else {
    designs <- recovery_designs(model)
    if (!design %in% names(designs)) {
      chk::abort_chk(
        "The model ", model, " has no design ", design, ". It has: ", paste(names(designs), collapse = ", "), "."
      )
    }
    d <- designs[[design]]
  }
  set.seed(seed)
  rows <- vector("list", reps)
  checks <- vector("list", reps)
  errors <- 0L
  for (r in seq_len(reps)) {
    sim <- d$simulate()
    fit <- tryCatch(suppressWarnings(d$fit(sim)), error = function(e) NULL)
    if (is.null(fit)) {
      errors <- errors + 1L
      next
    }
    diag <- fit$diagnostics
    failed <- !is.na(diag$pass) & !diag$pass
    rows[[r]] <- cbind(d$targets(fit, sim), flagged = any(failed))
    key <- ifelse(is.na(diag$parameter), diag$check, paste0(diag$check, ": ", diag$parameter))
    ran <- !is.na(diag$pass)
    checks[[r]] <- data.frame(check = c("any", key), failed = c(any(failed), failed), ran = c(any(ran), ran))
  }
  est <- do.call(rbind, rows)
  n_fit <- reps - errors
  summary <- do.call(rbind, lapply(split(est, factor(est$parameter, unique(est$parameter))), function(x) {
    err <- x$estimate - x$truth
    covered <- !is.na(x$lower) & !is.na(x$upper) & x$lower <= x$truth & x$truth <= x$upper
    rest <- !x$flagged
    data.frame(
      parameter = x$parameter[1], truth = mean(x$truth), mean = mean(x$estimate), bias = mean(err),
      mcse = stats::sd(err) / sqrt(nrow(x)), coverage = mean(covered), n = nrow(x),
      bias_rest = if (any(rest)) mean(err[rest]) else NA_real_,
      coverage_rest = if (any(rest)) mean(covered[rest]) else NA_real_,
      n_rest = sum(rest)
    )
  }))
  rownames(summary) <- NULL
  all_checks <- do.call(rbind, checks)
  keys <- unique(all_checks$check)
  count <- function(col) {
    vapply(keys, function(k) sum(all_checks[[col]][all_checks$check == k]), integer(1), USE.NAMES = FALSE)
  }
  ran <- count("ran")
  failed <- count("failed")
  flags <- data.frame(check = keys, share = ifelse(ran > 0, failed / n_fit, NA_real_), ran = ran)
  list(
    model = model, design = design, kind = d$kind, description = d$description,
    reps = as.integer(reps), seed = seed, errors = errors, summary = summary, flags = flags
  )
}

# Two things hold a bundle to the code it was built from.
#
# `recovery_code_digest()` is exact: a digest of the model's source files and the logged-run
# script, with comments left out. Any change to that code changes it, a hard design's fit and
# a check that only a flagged fit meets included. It needs the source tree, so it is compared
# where tests run from one (`devtools::test()`, the mutation script) and not under
# `R CMD check`, which tests the installed package.
#
# `recovery_fingerprint()` is behaviour, and runs everywhere: a short run of each standard
# design, one fit's diagnostics, and for a model with a goodness-of-fit check its statistic on
# that fit and one bootstrap run. It catches a change to a standard design's fit or to a check
# a standard fit meets, and a dependency that fits differently. It does not see a change that
# only a hard design or a flagged fit exercises; the digest does.
#
# Two things here are deliberate. The statistic is kept as a number: a p-value from a few
# simulated surveys is a rank, and a changed statistic can leave it where it was. And the hard
# designs are left out: their fits sit at psi = 1, where the sign of a Hessian eigenvalue near
# -1e-7 decides whether a standard error is finite, so the same code gives different flag
# shares on another platform, and the test would fail with nothing changed (peek#3, round 3).
recovery_fingerprint <- function(model, reps = 20, seed = 1) {
  designs <- recovery_designs(model)
  designs <- designs[vapply(designs, function(d) d$kind == "standard", logical(1))]
  runs <- lapply(names(designs), function(d) recovery_run(model, d, reps = reps, seed = seed))
  first <- designs[[1]]
  set.seed(seed)
  fit <- first$fit(first$simulate())
  statistic <- tryCatch(gof_statistic(fit, fit$data$y, fit$fitted), error = function(e) NULL)
  gof <- if (is.null(statistic)) NULL else pk_diag_gof(fit, nsim = 19)
  list(
    summary = do.call(rbind, lapply(runs, function(r) cbind(design = r$design, r$summary))),
    flags = do.call(rbind, lapply(runs, function(r) cbind(design = r$design, r$flags))),
    diagnostics = fit$diagnostics[c("check", "parameter", "value", "limit", "pass")],
    statistic = statistic, gof = gof
  )
}

# The source files a model's recovery results depend on, by model, relative to the package
# root. A file under R/ belongs to some model's list or to `recovery_sources_none`, and
# `tests/testthat/test-recovery-bundle.R` fails on one that is in neither, so a new file is a
# decision and not an oversight.
recovery_sources <- list(
  occupancy = c(
    "R/utils.R", "R/fit-object.R", "R/pk_sim_occupancy.R", "R/pk_fit_occupancy.R", "R/pk_diag_convergence.R",
    "R/pk_diag_boundary.R", "R/pk_diag_sample.R", "R/pk_diag_gof.R", "R/recovery.R", "R/recovery-occupancy.R",
    "data-raw/recovery_run.R"
  )
)
recovery_sources_none <- c(
  "R/peek-package.R", "R/records-columns.R", "R/pk_records_check.R", "R/pk_events_group.R",
  "R/pk_effort_tally.R", "R/pk_history_build.R"
)

# A digest of those files as R reads them: parsed and deparsed, so a comment or a blank line
# changes nothing and any change to the code does. `root` is the package's source directory.
# `script` is the logged-run script that is actually running, where that is a copy of the one
# in `root`: the digest is then of the code that ran, and a copy that differs gives a digest
# the tests will not accept. deparse() writes numbers by the session's options, so they are
# set here: the digest is the same in every session.
recovery_code_digest <- function(model, root = ".", script = NULL) {
  listed <- recovery_sources[[model]]
  files <- file.path(root, listed)
  if (!is.null(script)) files[listed == "data-raw/recovery_run.R"] <- script
  absent <- files[!file.exists(files)]
  if (length(absent)) chk::abort_chk("No source file at ", paste(absent, collapse = ", "), ".")
  old <- options(scipen = 0, digits = 7, OutDec = ".", width = 80, keep.source = FALSE)
  on.exit(options(old), add = TRUE)
  code <- unlist(lapply(seq_along(files), function(i) c(listed[i], deparse(parse(files[i], keep.source = FALSE)))))
  tmp <- tempfile()
  on.exit(unlink(tmp), add = TRUE)
  writeLines(code, tmp)
  unname(tools::md5sum(tmp))
}
