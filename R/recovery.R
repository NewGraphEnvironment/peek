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

recovery_designs <- function(model) {
  f <- get0(paste0("recovery_designs_", model), envir = topenv(), mode = "function")
  if (is.null(f)) chk::abort_chk("No recovery designs are defined for the model ", model, ".")
  f()
}

# Simulate `reps` surveys of one design, fit each, and summarise.
#
# Who is counted: every fit returned counts toward `bias` and `coverage`; a fit whose
# interval is missing counts as not covering; a fit that raised an error is counted in
# `errors` and nowhere else. The `_rest` columns are the same quantities among fits with no
# failed check. `flags` is the share of returned fits each check failed, and `any` the share
# with at least one.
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
    checks[[r]] <- data.frame(check = c("any", key), failed = c(any(failed), failed))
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
  flags <- stats::aggregate(failed ~ check, all_checks, function(v) sum(v) / n_fit)
  names(flags)[2] <- "share"
  flags <- flags[match(unique(all_checks$check), flags$check), ]
  rownames(flags) <- NULL
  list(
    model = model, design = design, kind = d$kind, description = d$description,
    reps = as.integer(reps), seed = seed, errors = errors, summary = summary, flags = flags
  )
}

# A short run of what a bundle's numbers rest on: each standard design's summary and the share
# of fits each check flagged, one fit's diagnostics, and for a model with a goodness-of-fit
# check its statistic on that fit and one bootstrap run. The logged run stores this and
# `tests/testthat/test-recovery-bundle.R` repeats it, so a fit or a check that has changed
# since the bundle was built shows as a difference; a changed design shows in its `facts`.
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
