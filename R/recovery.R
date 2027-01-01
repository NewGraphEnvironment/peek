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
#                account: parameter, truth, estimate, lower, upper, and optionally `scale`,
#                "probability" (taken where it is left out), "count", or "point" for an
#                estimate reported with no interval. A count may have several rows a survey,
#                one per site
#   states       optional. function(fit, sim) returning a data frame with one row per unit whose
#                state the model sums out: state, detected, truth (the probability of the state
#                given the unit's data, at the values the survey was simulated from), estimate,
#                lower, upper, occupied (the state the simulator drew)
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

# A count is held to its bias as a share of the truth, 5% (peek#3's gate, decision 4; peek#12),
# with the same coverage.
recovery_bar_count <- 0.05

# The scales a row of a run's summary can be on. A "point" is an estimate reported with no
# interval, such as the sample coverage of a richness fit (peek#14, decision 20): it is held
# to its bias alone, since an interval that is never there covers nothing.
recovery_scales <- c("probability", "count", "point")

# One TRUE or FALSE per row of a run's summary. A row with no number does not meet the bar. A
# row whose `scale` is "count" is held to its bias over its truth, and one whose `scale` is
# "point" to its bias and not to a coverage. A scale that is none of `recovery_scales` is
# refused: read as a probability, a row on a scale nobody wrote a bar for would pass or fail
# by the wrong one.
recovery_meets_bar <- function(summary, bar = recovery_bar, count = recovery_bar_count) {
  off <- abs(summary$bias)
  limit <- rep(bar[["bias"]], nrow(summary))
  point <- rep(FALSE, nrow(summary))
  if ("scale" %in% names(summary)) {
    unknown <- setdiff(summary[["scale"]], c(recovery_scales, NA))
    if (length(unknown)) {
      chk::abort_chk("The summary has a scale the bar does not know: ", paste(unknown, collapse = ", "), ".")
    }
    counted <- !is.na(summary[["scale"]]) & summary[["scale"]] == "count"
    off[counted] <- abs(summary$bias[counted]) / summary$truth[counted]
    limit[counted] <- count
    point <- !is.na(summary[["scale"]]) & summary[["scale"]] == "point"
  }
  ok <- off <= limit & summary$coverage >= bar[["coverage"]]
  ok[point] <- (off <= limit)[point]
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

# The rule for an unseen state (peek#20, fixed in its plan before any result): the bar's two
# numbers, with the calibration held to the same distance as the bias. One TRUE or FALSE per
# row of a run's `states`; a row with no number does not meet it.
recovery_states_meet <- function(states, bar = recovery_bar) {
  ok <- abs(states$bias) <= bar[["bias"]] & states$coverage >= bar[["coverage"]] &
    abs(states$calibration) <= bar[["bias"]]
  !is.na(ok) & ok
}

# The models with no goodness-of-fit check, written once. An estimator with no model behind it
# has nothing to simulate a survey from, so the logged run writes it no table and its
# fingerprint holds no statistic. Every model not named here is held to both
# (`tests/testthat/test-recovery-bundle.R`), so a table that went missing is not read as one
# that was never due.
recovery_no_gof <- c("overlap", "richness")

recovery_designs <- function(model) {
  f <- get0(paste0("recovery_designs_", model), envir = topenv(), mode = "function")
  if (is.null(f)) chk::abort_chk("No recovery designs are defined for the model ", model, ".")
  f()
}

# Simulate `reps` surveys of one design, fit each, and summarise.
#
# A quantity with several rows a survey, such as abundance at each site, is pooled over them:
# `bias` and `coverage` are over every row, `truth` and `mean` are means over rows, and `mcse`
# is taken from each survey's mean error, since the rows of one survey share its fit. `scale`
# says which bar the row is held to (`recovery_meets_bar()`).
#
# Who is counted: every fit returned counts toward `bias` and `coverage`; a fit whose
# interval is missing counts as not covering; a fit that raised an error is counted in
# `errors` and nowhere else, and on a standard design it stops the logged run
# (`recovery_refused()`). The `_rest` columns are the same quantities among fits with no
# failed check. `flags` is the share of returned fits each check failed, and `any` the share
# with at least one. `ran` is how many returned fits ran the check (its `pass` is not NA), or
# for `any` ran at least one; a check no fit ran has no share, NA, and not a share of 0, which
# would read as a check that ran and never failed.
#
# `states` is there when the design has a `states` function, one row per unseen state. A unit
# with a detection is known and is left out. Each returned fit's survey gives, over its units
# with no detection, the mean probability, the mean of what it should have been, the share of
# intervals that cover that, and the share of those units the simulator had occupied; a survey
# with no such unit gives nothing. Then, over surveys: `bias` is the mean of the first less the
# second, `coverage` the mean share covered (a unit with no interval is not covered), and
# `calibration` the mean of the first less the share occupied, which is zero when the units
# given a probability hold the species that often. Where a design's `truth` is the probability
# of the state it calls `occupied`, it has the bias's expectation and more noise, and what it
# adds is a check against the states the simulator drew, with no formula in between. Where it
# is not (closure broken: the formula of a model that does not hold, against whether a site was
# ever used), the two are different questions and can differ in sign. Each has its Monte Carlo
# standard error. `n` is the surveys counted, and `blank` the mean share of a survey's units
# with no interval.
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
  units <- vector("list", reps)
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
    rows[[r]] <- cbind(d$targets(fit, sim), flagged = any(failed), survey = r)
    key <- ifelse(is.na(diag$parameter), diag$check, paste0(diag$check, ": ", diag$parameter))
    ran <- !is.na(diag$pass)
    checks[[r]] <- data.frame(check = c("any", key), failed = c(any(failed), failed), ran = c(any(ran), ran))
    if (is.function(d$states)) units[[r]] <- states_survey(d$states(fit, sim))
  }
  est <- do.call(rbind, rows)
  if (!"scale" %in% names(est)) est$scale <- "probability"
  n_fit <- reps - errors
  summary <- do.call(rbind, lapply(split(est, factor(est$parameter, unique(est$parameter))), function(x) {
    err <- x$estimate - x$truth
    covered <- !is.na(x$lower) & !is.na(x$upper) & x$lower <= x$truth & x$truth <= x$upper
    rest <- !x$flagged
    by_survey <- as.vector(tapply(err, x$survey, mean))
    data.frame(
      parameter = x$parameter[1], scale = x$scale[1],
      truth = mean(x$truth), mean = mean(x$estimate), bias = mean(err),
      mcse = stats::sd(by_survey) / sqrt(length(by_survey)), coverage = mean(covered), n = nrow(x),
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
  out <- list(
    model = model, design = design, kind = d$kind, description = d$description,
    reps = as.integer(reps), seed = seed, errors = errors, summary = summary, flags = flags
  )
  if (is.function(d$states)) out$states <- states_summary(do.call(rbind, units))
  out
}

# One survey's units with no detection, as one row per state.
states_survey <- function(x) {
  x <- x[!x$detected, , drop = FALSE]
  if (!nrow(x)) return(NULL)
  do.call(rbind, lapply(split(x, factor(x$state, unique(x$state))), function(u) {
    covered <- !is.na(u$lower) & !is.na(u$upper) & u$lower <= u$truth & u$truth <= u$upper
    data.frame(
      state = u$state[1], truth = mean(u$truth), estimate = mean(u$estimate), covered = mean(covered),
      occupied = mean(u$occupied), blank = mean(is.na(u$lower) | is.na(u$upper))
    )
  }))
}

# Those rows over every survey of a run.
states_summary <- function(x) {
  if (is.null(x)) return(NULL)
  out <- do.call(rbind, lapply(split(x, factor(x$state, unique(x$state))), function(u) {
    err <- u$estimate - u$truth
    off <- u$estimate - u$occupied
    data.frame(
      state = u$state[1], truth = mean(u$truth), mean = mean(u$estimate), bias = mean(err),
      mcse = stats::sd(err) / sqrt(nrow(u)), coverage = mean(u$covered), calibration = mean(off),
      calibration_mcse = stats::sd(off) / sqrt(nrow(u)), blank = mean(u$blank), n = nrow(u)
    )
  }))
  rownames(out) <- NULL
  out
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
# Measured since on two machines with one R and one BLAS (peek#35): `low_p`, whose flagged fits
# sit at psi = 1, came out the same fit for fit, and `split`, whose fits have no optimum and
# stop where the search does, differed in 579 fits of 2,000 (research/recovery_occupancy.md).
recovery_fingerprint <- function(model, reps = 20, seed = 1) {
  designs <- recovery_designs(model)
  designs <- designs[vapply(designs, function(d) d$kind == "standard", logical(1))]
  runs <- lapply(names(designs), function(d) recovery_run(model, d, reps = reps, seed = seed))
  first <- designs[[1]]
  set.seed(seed)
  fit <- first$fit(first$simulate())
  statistic <- if (model %in% recovery_no_gof) {
    NULL
  } else {
    tryCatch(gof_statistic(fit, fit$data$y, fit$fitted), error = function(e) NULL)
  }
  gof <- if (is.null(statistic)) NULL else pk_diag_gof(fit, nsim = 19)
  list(
    summary = do.call(rbind, lapply(runs, function(r) cbind(design = r$design, r$summary))),
    flags = do.call(rbind, lapply(runs, function(r) cbind(design = r$design, r$flags))),
    states = do.call(rbind, lapply(runs, function(r) if (!is.null(r$states)) cbind(design = r$design, r$states))),
    diagnostics = fit$diagnostics[c("check", "parameter", "value", "limit", "pass")],
    statistic = statistic, gof = gof
  )
}

# The source files a model's recovery results depend on, by model, relative to the package
# root. A file under R/ belongs to some model's list, to `recovery_sources_none`, or, for a
# reader, to `records_readers`, or, for a later step after the read, to `records_steps`
# (both in R/records-columns.R, which no digest reads), and
# `tests/testthat/test-recovery-bundle.R` fails on one that is in none of them, so a new file
# is a decision and not an oversight.
recovery_sources <- list(
  occupancy = c(
    "R/utils.R", "R/fit-object.R", "R/pk_sim_occupancy.R", "R/pk_fit_occupancy.R", "R/pk_diag_convergence.R",
    "R/pk_diag_boundary.R", "R/pk_diag_sample.R", "R/pk_diag_gof.R", "R/recovery.R", "R/recovery-occupancy.R",
    "data-raw/recovery_run.R"
  ),
  multiscale = c(
    "R/utils.R", "R/fit-object.R", "R/pk_sim_multiscale.R", "R/pk_fit_multiscale.R", "R/pk_diag_convergence.R",
    "R/pk_diag_boundary.R", "R/pk_diag_sample.R", "R/pk_diag_gof.R", "R/recovery.R", "R/recovery-multiscale.R",
    "data-raw/recovery_run.R"
  ),
  removal = c(
    "R/utils.R", "R/fit-object.R", "R/pk_sim_removal.R", "R/pk_fit_removal.R", "R/pk_diag_convergence.R",
    "R/pk_diag_boundary.R", "R/pk_diag_sample.R", "R/pk_diag_gof.R", "R/recovery.R", "R/recovery-removal.R",
    "data-raw/recovery_run.R"
  ),
  overlap = c(
    "R/utils.R", "R/fit-object.R", "R/pk_sim_overlap.R", "R/pk_fit_overlap.R", "R/pk_diag_convergence.R",
    "R/pk_diag_boundary.R", "R/pk_diag_sample.R", "R/pk_diag_gof.R", "R/recovery.R", "R/recovery-overlap.R",
    "data-raw/recovery_run.R"
  ),
  richness = c(
    "R/utils.R", "R/fit-object.R", "R/pk_sim_richness.R", "R/pk_fit_richness.R", "R/pk_diag_convergence.R",
    "R/pk_diag_boundary.R", "R/pk_diag_sample.R", "R/pk_diag_gof.R", "R/recovery.R", "R/recovery-richness.R",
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

# The machine a logged run was made on, by what can move its numbers (peek#35): R's platform,
# the OS and its version, the CPU, and the BLAS and LAPACK libraries. Two machines with one R,
# one unmarked and one BLAS gave different third decimals on `split`, whose fits have no
# optimum to stop at (research/recovery_occupancy.md); the two differed in OS and in CPU. Never the
# host's name: it moves no number, and the bundle that carries this ships with the package. A
# field with nothing to say is NA. `home` is the directory a library path is written from as
# "~" (`home_tilde()`).
recovery_machine <- function(home = path.expand("~")) {
  said <- function(x) if (length(x) == 1 && !is.na(x) && nzchar(x)) x else NA_character_
  lapack <- said(La_library())
  c(
    platform = R.version$platform,
    os = said(utils::osVersion),
    cpu = machine_cpu(),
    blas = home_tilde(said(extSoftVersion()[["BLAS"]]), home),
    lapack = if (is.na(lapack)) NA_character_ else paste(home_tilde(lapack, home), La_version())
  )
}

# The CPU's model, as the OS names it, or NA. system2() errors where the command is absent and
# returns a status where it fails, so both are read.
machine_cpu <- function() {
  out <- tryCatch(
    if (Sys.info()[["sysname"]] == "Darwin") {
      suppressWarnings(
        system2("/usr/sbin/sysctl", c("-n", "machdep.cpu.brand_string"), stdout = TRUE, stderr = FALSE)
      )
    } else if (file.exists("/proc/cpuinfo")) {
      model <- grep("^model name", readLines("/proc/cpuinfo", warn = FALSE), value = TRUE)
      sub("^[^:]*:", "", model)[1]
    } else {
      NA_character_
    },
    error = function(e) NA_character_
  )
  if (length(out) != 1 || !is.null(attr(out, "status")) || is.na(out) || !nzchar(trimws(out))) return(NA_character_)
  trimws(out)
}

# A path under the home directory, written from "~": the record names a library, not a user.
home_tilde <- function(path, home = path.expand("~")) {
  under <- !is.na(path) & nzchar(home) & startsWith(path, paste0(home, "/"))
  path[under] <- paste0("~", substring(path[under], nchar(home) + 1L))
  path
}
