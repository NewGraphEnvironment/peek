# A penalised fit measured on every occupancy design, beside the unpenalised fit on the same
# surveys (peek#23). A measurement, not a change: nothing under R/ is touched, and peek stays
# maximum likelihood unless the owner decides otherwise from these numbers.
#
# The penalised fit is unmarked::occuPEN(pen.type = "Bayes"), which subtracts
# lambda / 2 * sum(beta^2) from the log-likelihood, every logit coefficient included: the mode
# under a Normal(0, sd) prior on each, with lambda = 1 / sd^2. It is run through the package's
# own fit, pk_fit_occupancy(), by standing a wrapper in for unmarked::occu() there, so the
# designs' surveys, the quantities held to account, predict() and every check are the package's
# own and nothing is built twice. occuPEN computes no Hessian, so the wrapper supplies the
# interval: with `interval = "hessian"`, the inverse Hessian of occuPEN's own objective, which
# carries the penalty (the normal approximation at the penalised mode); with
# `interval = "bootstrap"`, unmarked's nonparametric bootstrap (nonparboot()).
#
# Usage, from the package root, with the code committed:
#   Rscript data-raw/recovery_run-penalised.R [reps] [interval] [resamples] [designs] 2>&1 |
#     tee data-raw/logs/recovery_run/<yyyymmdd>_recovery_run-penalised_occupancy.txt
#   reps      surveys a design, default 2000, the count research/recovery.csv was logged at
#   interval  "hessian" (default) or "bootstrap"
#   resamples bootstrap resamples a fit, default 100; read only with "bootstrap"
#   designs   comma-separated names, default every design
#
# Writes research/recovery_penalised.csv only from a full run: every design, 2,000 surveys
# each, the "hessian" interval, and an unpenalised run that reproduces research/recovery.csv on
# every design that file holds. Any other run prints and writes nothing.
#
# It loads the source tree, not the installed package, and refuses to run with uncommitted or
# untracked changes under R/ or data/, to DESCRIPTION, NAMESPACE or this script, or to the two
# files of the logged run it is held to, so the commit it records is the code that ran.

args <- commandArgs(trailingOnly = TRUE)
reps <- if (length(args) >= 1) as.integer(args[[1]]) else 2000L
interval <- if (length(args) >= 2) args[[2]] else "hessian"
resamples <- if (length(args) >= 3) as.integer(args[[3]]) else 100L
only <- if (length(args) >= 4) strsplit(args[[4]], ",", fixed = TRUE)[[1]] else NULL
if (is.na(reps) || reps < 1) stop("reps must be a positive whole number")
if (!interval %in% c("hessian", "bootstrap")) stop("interval must be \"hessian\" or \"bootstrap\"")
if (is.na(resamples) || resamples < 2) stop("resamples must be a whole number of at least 2")
model <- "occupancy"
seed <- 20261115L # recovery_run.R's, so the unpenalised run draws the surveys research/recovery.csv was made from
logged_reps <- 2000L

# The penalties, fixed before any result (owner, 2026-11-16, peek#23's gate): one for each
# book's prior on a logit coefficient, as a Normal with that scale. occuPEN can only penalise
# as a Normal; BDA3 p. 419 finds a normal at scale 2.5 does about what its Cauchy does.
penalties <- data.frame(
  prior_sd = c(10, 2.5, 1.5),
  source = c(
    "BDA3 p. 418: scale 10 for the constant term",
    "BDA3 pp. 418-419: scale 2.5 for a coefficient",
    "Rethinking p. 328: Normal(0, 1.5) for a logit intercept"
  )
)
penalties$lambda <- 1 / penalties$prior_sd^2

# What the run's numbers depend on: the package's code and this script, and the two files the
# unpenalised run is held to before anything is written.
depends <- c("R", "DESCRIPTION", "NAMESPACE", "data", file.path("data-raw", "recovery_run-penalised.R"),
             file.path("research", c("recovery.csv", "recovery_flags.csv")))
dirty <- system2("git", c("status", "--porcelain", "--untracked-files=all", "--", depends), stdout = TRUE)
if (length(attr(dirty, "status")) || length(dirty)) {
  stop("commit the changes to ", paste(depends, collapse = ", "), " first: the run records the commit it was made at")
}
commit <- system2("git", c("rev-parse", "HEAD"), stdout = TRUE)
if (length(attr(commit, "status")) || length(commit) != 1) stop("git rev-parse HEAD failed")
pkgload::load_all(quiet = TRUE, helpers = FALSE)
ns <- asNamespace("peek")
recovery_run <- get("recovery_run", ns)
stamp <- function() format(Sys.time(), "%Y-%m-%dT%H:%M:%SZ", tz = "UTC")

# Two hard designs this measurement adds: low detection, as `low_p`, with occupancy away from
# the one half every penalty here pulls toward. Written once, here: they are this
# measurement's, not the package's.
low_p_at <- function(psi) {
  facts <- list(sites = 100, visits = 3, psi = psi, p = 0.1)
  list(
    kind = "hard", facts = facts,
    description = paste0(
      "Low detection, few visits, occupancy ", psi, ": ", facts$sites, " sites, ", facts$visits, " visits, psi ",
      psi, ", p ", facts$p
    ),
    simulate = function() pk_sim_occupancy(facts$sites, facts$visits, psi = facts$psi, p = facts$p),
    fit = function(sim) pk_fit_occupancy(sim, nsim = 0),
    targets = function(fit, sim) {
      cbind(data.frame(parameter = c("psi", "p"), truth = c(facts$psi, facts$p)),
            fit$estimates[c("estimate", "lower", "upper")])
    }
  )
}
designs <- c(
  get("recovery_designs", ns)(model),
  list(low_p_psi_0.2 = low_p_at(0.2), low_p_psi_0.8 = low_p_at(0.8))
)
if (!is.null(only)) {
  if (length(absent <- setdiff(only, names(designs)))) stop("no design ", paste(absent, collapse = ", "))
  designs <- designs[only]
}

# The stand-in for unmarked::occu(): the same call, penalised. `calls` counts it, so a run
# whose fits never reached it cannot pass as penalised.
calls <- 0L
penalised_occu <- function(lambda) {
  force(lambda)
  # occu()'s own argument names, so the package's call reaches it unchanged; `se` is occu()'s
  # and occuPEN() has none, so it is taken here and dropped.
  function(formula, data,
           knownOcc = numeric(0), # nolint: object_name_linter.
           starts, method = "BFGS", se = TRUE, ...) {
    calls <<- calls + 1L
    # Called with values, not names: nonparboot() refits by update(), which evaluates the
    # stored call where these names mean nothing (`formula` is stats::formula there), and it
    # retries a refit that errors without end. The rest of the call goes on to occuPEN(), which
    # hands it to optim(): `control`, which the package's fit sets for a design searched on a
    # form (peek#85), reached nothing until #70.
    a <- c(list(formula = formula, data = data, knownOcc = knownOcc, method = method, lambda = lambda,
                pen.type = "Bayes"), list(...))
    if (!missing(starts)) a$starts <- starts
    m <- do.call(unmarked::occuPEN, a)
    # unmarked::vcov() inverts m@opt$hessian, and pk_diag_convergence() reads it.
    if (interval == "hessian") {
      m@opt$hessian <- stats::optimHess(m@opt$par, m@nllFun)
      # occu() inverts its Hessian and warns when it cannot, and the package's fit records the
      # warning in the optimiser check's note; do the same, with unmarked's own function.
      invisible(unmarked:::invertHessian(m@opt, length(m@opt$par), se))
    } else {
      # The bootstrap draws random numbers; put the generator back, so every fit sees the
      # surveys the unpenalised run saw. On exit, so an error here (which the package's fit
      # catches for one start and carries on) cannot leave it advanced.
      old <- get(".Random.seed", envir = globalenv())
      on.exit(assign(".Random.seed", old, envir = globalenv()), add = TRUE) # nolint: object_name_linter.
      m <- unmarked::nonparboot(m, B = resamples)
      m@opt$hessian <- solve(m@covMatBS)
    }
    m
  }
}
with_penalty <- function(lambda, expr) {
  testthat::with_mocked_bindings(expr, occu = penalised_occu(lambda), .package = "unmarked")
}

cat("recovery_run-penalised", model, "\nstarted", stamp(), "\ncommit", commit, "\nreps", reps, "seed", seed,
    "interval", interval, if (interval == "bootstrap") paste("resamples", resamples), "\n")
cat(R.version.string, "\n")
for (p in c("peek", "unmarked")) cat(p, as.character(utils::packageVersion(p)), "\n")
cat("penalties (lambda = 1 / prior_sd^2):\n")
print(penalties[c("prior_sd", "lambda", "source")], row.names = FALSE)
# The machine: near the boundary, the sign of a Hessian eigenvalue close to zero can differ
# between platforms (R/recovery.R), and a fit with no optimum stops where the search does
# (`split`, peek#35), so a hard design's flags are a fact about this one.
machine <- get("recovery_machine", ns)()
for (k in names(machine)) cat(k, machine[[k]], "\n")
cat("designs:", paste(names(designs), collapse = ", "), "\n")

package_designs <- names(get("recovery_designs", ns)(model))
boundary_share <- function(r, parameter) {
  s <- r$flags$share[r$flags$check == paste0("boundary: ", parameter)]
  if (length(s)) s else 0
}
report <- function(name, label, r, secs) {
  cat(sprintf("   %-26s %5.0f s, %d errors, boundary: psi %.3f, p %.3f\n", label, secs, r$errors,
              boundary_share(r, "psi"), boundary_share(r, "p")))
  s <- r$summary[c("parameter", "truth", "mean", "bias", "mcse", "coverage", "n")]
  s[-1] <- lapply(s[-1], round, 4)
  print(s, row.names = FALSE)
}
timed <- function(expr) {
  t0 <- Sys.time()
  value <- expr
  list(value = value, secs = as.numeric(difftime(Sys.time(), t0, units = "secs")))
}

# One design: the unpenalised fit, the stand-in at lambda 0, and each penalty, every one on
# the same surveys (recovery_run() seeds itself, and no fit here draws a random number).
runs <- lapply(names(designs), function(name) {
  d <- designs[[name]]
  arg <- if (name %in% package_designs) name else d
  cat(sprintf("\n== %s [%s] %s\n", name, d$kind, d$description))
  ml <- timed(recovery_run(model, arg, reps = reps, seed = seed))
  report(name, "maximum likelihood", ml$value, ml$secs)
  out <- list(ml = ml$value)
  # Guard: the stand-in, unpenalised, is the package's fit on every survey. Only for the
  # Hessian interval, which is what the package's fit computes.
  # Survey by survey, the quantities held to account (intervals included) and every check's
  # value: a run's summary holds no interval, so comparing summaries would pass an interval
  # that is wrong without moving coverage.
  if (interval == "hessian") {
    calls <<- 0L
    zero <- timed({
      set.seed(seed)
      for (r in seq_len(reps)) {
        sim <- d$simulate()
        f0 <- tryCatch(suppressWarnings(d$fit(sim)), error = function(e) NULL)
        f1 <- tryCatch(suppressWarnings(with_penalty(0, d$fit(sim))), error = function(e) NULL)
        if (is.null(f0) != is.null(f1) ||
              (!is.null(f0) && (!identical(d$targets(f0, sim), d$targets(f1, sim)) ||
                                  !identical(f0$diagnostics, f1$diagnostics)))) {
          stop(name, ", survey ", r, ": the stand-in at lambda 0 does not give the package's fit; nothing was written")
        }
      }
    })
    if (calls != 2L * reps) stop(name, ": the stand-in was called ", calls, " times, not ", 2L * reps)
    cat(sprintf("   stand-in at lambda 0 gives the package's fit on every survey (%.0f s)\n", zero$secs))
  }
  for (i in seq_len(nrow(penalties))) {
    calls <<- 0L
    pen <- timed(with_penalty(penalties$lambda[i], recovery_run(model, arg, reps = reps, seed = seed)))
    if (calls != 2L * reps) stop(name, ": the stand-in was called ", calls, " times, not ", 2L * reps)
    if (isTRUE(all.equal(pen$value$summary$mean, ml$value$summary$mean, tolerance = 0))) {
      stop(name, ": the penalty at lambda ", penalties$lambda[i], " moved no estimate; was it applied?")
    }
    report(name, sprintf("penalised, sd %g (lambda %.4g)", penalties$prior_sd[i], penalties$lambda[i]), pen$value,
           pen$secs)
    out[[paste0("sd_", penalties$prior_sd[i])]] <- pen$value
  }
  out
})
names(runs) <- names(designs)

rows <- do.call(rbind, lapply(names(runs), function(name) {
  do.call(rbind, lapply(names(runs[[name]]), function(k) {
    r <- runs[[name]][[k]]
    pen <- k != "ml"
    i <- if (pen) match(sub("^sd_", "", k), as.character(penalties$prior_sd)) else NA_integer_
    cbind(
      data.frame(model = model, design = name, kind = r$kind, fit = if (pen) "penalised" else "ml",
                 prior_sd = if (pen) penalties$prior_sd[i] else NA_real_,
                 lambda = if (pen) penalties$lambda[i] else 0, interval = interval),
      r$summary[c("parameter", "truth", "mean", "bias", "mcse", "coverage", "n")],
      errors = r$errors, boundary_psi = boundary_share(r, "psi"), boundary_p = boundary_share(r, "p"),
      reps = r$reps, seed = r$seed
    )
  }))
}))
rownames(rows) <- NULL

full <- is.null(only) && reps == logged_reps && interval == "hessian"
if (!full) {
  cat("\na short run (designs, surveys or interval differ from the logged run's): research/ is not",
      "compared and nothing is written\nfinished", stamp(), "\n")
  quit(save = "no", status = 0)
}

# Guard: the unpenalised run is the one research/recovery.csv records, on every column and
# every flag share, as recovery_run.R writes them (rounded to 5 places).
round_cols <- function(x, digits = 5) {
  num <- vapply(x, is.double, logical(1))
  x[num] <- lapply(x[num], round, digits)
  x
}
read <- function(file) {
  x <- utils::read.csv(file.path("research", file), check.names = FALSE, stringsAsFactors = FALSE)
  x[x$model == model, , drop = FALSE]
}
same <- function(a, b) {
  if (!identical(dim(a), dim(b)) || !identical(names(a), names(b))) return(FALSE)
  all(vapply(names(a), function(k) {
    x <- a[[k]]
    y <- b[[k]]
    if (is.numeric(x) && is.numeric(y)) all((is.na(x) & is.na(y)) | (!is.na(x) & !is.na(y) & abs(x - y) < 1e-9))
    else identical(as.character(x), as.character(y))
  }, logical(1)))
}
recorded <- read("recovery.csv")
recorded_flags <- read("recovery_flags.csv")
recorded_designs <- unique(recorded$design)
if (length(absent <- setdiff(recorded_designs, names(runs)))) stop("no run of ", paste(absent, collapse = ", "))
now <- do.call(rbind, lapply(recorded_designs, function(name) {
  r <- runs[[name]]$ml
  cbind(model = model, design = name, kind = r$kind, r$summary, errors = r$errors, reps = r$reps, seed = r$seed)
}))
now$meets_bar <- get("recovery_meets_bar", ns)(now)
now <- round_cols(now)
now_flags <- round_cols(do.call(rbind, lapply(recorded_designs, function(name) {
  cbind(model = model, design = name, runs[[name]]$ml$flags)
})))
rownames(recorded) <- rownames(recorded_flags) <- rownames(now) <- rownames(now_flags) <- NULL
if (!same(now[names(recorded)], recorded) || !same(now_flags[names(recorded_flags)], recorded_flags)) {
  cat("\nthe unpenalised run differs from research/recovery.csv or recovery_flags.csv:\n")
  print(now[names(recorded)][!vapply(seq_len(nrow(now)), function(i) same(now[i, names(recorded)], recorded[i, ]),
                                     logical(1)), ], row.names = FALSE)
  # One reason with no change in the code: another machine than the logged run's (peek#35).
  bundle_path <- file.path("inst", "vignette-data", paste0("recovery_", model, ".rds"))
  logged_on <- if (file.exists(bundle_path)) readRDS(bundle_path)$built$machine
  cat("the logged run was made on:",
      if (is.null(logged_on)) "a machine its bundle does not name" else paste(logged_on, collapse = " | "),
      "\nthis run on:", paste(machine, collapse = " | "),
      "\non another machine, the third decimals of a design whose fits have no optimum differ",
      "with no change in the code\n")
  stop("the unpenalised run does not reproduce the logged one; nothing was written")
}
cat("\nthe unpenalised run reproduces research/recovery.csv and recovery_flags.csv on", length(recorded_designs),
    "designs\n")

path <- file.path("research", "recovery_penalised.csv")
new <- round_cols(rows)
if (file.exists(path)) {
  old <- utils::read.csv(path, check.names = FALSE, stringsAsFactors = FALSE)
  others <- old[old$model != model, , drop = FALSE]
  if (nrow(others)) new <- rbind(others[names(new)], new)
}
utils::write.csv(new, path, row.names = FALSE, na = "")
cat("wrote", path, "\nfinished", stamp(), "\n")
