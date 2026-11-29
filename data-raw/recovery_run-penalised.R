# A penalised fit measured on every occupancy design, beside the unpenalised fit on the same
# surveys (peek#23). A measurement, not a change: nothing under R/ is touched, and peek stays
# maximum likelihood unless the owner decides otherwise from these numbers.
#
# The penalised fit is unmarked::occuPEN(pen.type = "Bayes"), which subtracts
# lambda / 2 * sum(beta^2) from the log-likelihood, every logit coefficient included: the mode
# under a Normal(0, sd) prior on each, with lambda = 1 / sd^2. It is run through the package's
# own fit, pk_fit_occupancy(), by standing a wrapper in for unmarked::occu() there, so the
# designs' surveys, the quantities held to account, predict() and every check are the package's
# own and nothing is built twice. So a design the fit searches on a form (`design_search()`,
# peek#85) is penalised on the form's coefficients (owner, 2026-11-28, peek#70). occuPEN
# computes no Hessian, so the wrapper supplies the interval: with `interval = "hessian"`, the
# inverse Hessian of occuPEN's own objective, which carries the penalty (the normal
# approximation at the penalised mode); with `interval = "bootstrap"`, unmarked's
# nonparametric bootstrap (nonparboot(), peek#31).
#
# A hessian run also measures, survey by survey, how far a penalised refit at one scale moves
# each probability the design holds to account from the package's fit (peek#33), and reads the
# result against a rule fixed before the run (`sensitivity`, below).
#
# Usage, from the package root, with the code committed:
#   Rscript data-raw/recovery_run-penalised.R [--workers=N] [reps] [interval] [resamples] [designs] 2>&1 |
#     tee data-raw/logs/recovery_run/<yyyymmdd>_recovery_run-penalised_occupancy.txt
#   --workers N designs at once, each on a socket worker of its own; default 1, one after
#             another. Each design's fits draw the same numbers either way. A design's lines
#             are printed once it and every design before it are done, so the log reads in the
#             designs' order; a design that stops prints what it had and ends the run at once.
#   reps      surveys a design, default 2000, the count research/recovery.csv was logged at
#   interval  "hessian" (default) or "bootstrap"
#   resamples bootstrap resamples a fit, default 100; read only with "bootstrap"
#   designs   comma-separated names, default every design
#
# Writes only from a full run: every design, 2,000 surveys each, and an unpenalised run that
# reproduces research/recovery.csv on every design that file holds. A full hessian run writes
# research/recovery_penalised.csv and research/recovery_sensitivity.csv, a full bootstrap run
# research/recovery_penalised_bootstrap.csv. Any other run prints and writes nothing.
#
# It loads the source tree, not the installed package, and refuses to run with uncommitted or
# untracked changes under R/ or data/, to DESCRIPTION, NAMESPACE or this script, or to the two
# files of the logged run it is held to, so the commit it records is the code that ran.

args <- commandArgs(trailingOnly = TRUE)
flag <- grepl("^--workers=", args)
workers <- if (any(flag)) suppressWarnings(as.integer(sub("^--workers=", "", args[flag][sum(flag)]))) else 1L
args <- args[!flag]
reps <- if (length(args) >= 1) as.integer(args[[1]]) else 2000L
interval <- if (length(args) >= 2) args[[2]] else "hessian"
resamples <- if (length(args) >= 3) as.integer(args[[3]]) else 100L
only <- if (length(args) >= 4) strsplit(args[[4]], ",", fixed = TRUE)[[1]] else NULL
if (is.na(workers) || workers < 1) stop("--workers must be a positive whole number")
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

# peek#33's measurement and the rule it is read against, fixed before any result (owner,
# 2026-11-28, peek#70's gate). A survey's move is the largest difference, on the probability
# scale, between the package's fit and a penalised refit at `prior_sd`, over the probabilities
# the design holds to account. A survey is flagged when its move is above `cut`, the bar's own
# number; `also` are reported and decide nothing. The check adds signal only if (a) every
# standard design flags at most `standard_most` of its surveys, and (b) on a design of `hard`,
# at least `free_least` of the surveys the boundary check does not flag are flagged, and their
# mean absolute error in psi is at least `ratio_least` times that of the surveys it does not
# flag. Each part is stored with its margin in Monte Carlo standard errors: for a share, the
# standard error a share on the line would have over those surveys, so a share of 0 has a
# finite margin; for the ratio, the delta method's at the estimate.
sensitivity <- list(
  prior_sd = 2.5, cut = 0.02, also = c(0.01, 0.05),
  standard_most = 0.02, hard = c("small", "rare"), free_least = 0.05, ratio_least = 2
)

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
# The designs, built where they are fitted: here, and on each worker.
make_designs <- function() {
  designs <- c(
    get("recovery_designs", asNamespace("peek"))(model),
    list(low_p_psi_0.2 = low_p_at(0.2), low_p_psi_0.8 = low_p_at(0.8))
  )
  if (!is.null(only)) {
    if (length(absent <- setdiff(only, names(designs)))) stop("no design ", paste(absent, collapse = ", "))
    # a design's parts are found by its name, so a name given twice would run as one design of twice the parts
    if (anyDuplicated(only)) stop("a design named twice: ", paste(unique(only[duplicated(only)]), collapse = ", "))
    designs <- designs[only]
  }
  designs
}
designs <- make_designs()
if (!is.null(sensitivity$hard) && interval == "hessian" && is.null(only) &&
      length(absent <- setdiff(sensitivity$hard, names(designs)))) {
  stop("the rule names ", paste(absent, collapse = ", "), ", which no design is called")
}

# The stand-in for unmarked::occu(): the same call, penalised. `calls` counts it, so a run
# whose fits never reached it cannot pass as penalised. `dropped` counts the bootstrap
# covariances solve() could not invert: the package's fit then drops that start's fit and keeps
# the other with no record (peek#31). `unconverged` counts the fits not bootstrapped because
# their search did not converge: unmarked 1.5.2's nonparboot() retries a resample until the
# original fit's convergence code is 0, so on such a fit it never returns. Their Hessian is
# left out, which the package's fit reads as a failed check and no interval.
calls <- 0L
dropped <- 0L
unconverged <- 0L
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
      # occu()'s optim(hessian = TRUE) takes its step sizes from `control`; so does this.
      step <- list(...)$control
      step <- if (is.null(step)) list() else step[intersect(names(step), c("fnscale", "parscale", "ndeps"))]
      m@opt$hessian <- stats::optimHess(m@opt$par, m@nllFun, control = step)
      # occu() inverts its Hessian and warns when it cannot, and the package's fit records the
      # warning in the optimiser check's note; do the same, with unmarked's own function.
      invisible(unmarked:::invertHessian(m@opt, length(m@opt$par), se))
    } else {
      # The bootstrap draws random numbers; put the generator back, so every fit sees the
      # surveys the unpenalised run saw. On exit, so an error here (which the package's fit
      # catches for one start and carries on) cannot leave it advanced.
      old <- get(".Random.seed", envir = globalenv())
      on.exit(assign(".Random.seed", old, envir = globalenv()), add = TRUE) # nolint: object_name_linter.
      if (m@opt$convergence != 0) {
        unconverged <<- unconverged + 1L
        m@opt$hessian <- NULL
        return(m)
      }
      m <- unmarked::nonparboot(m, B = resamples)
      m@opt$hessian <- tryCatch(solve(m@covMatBS), error = function(e) {
        dropped <<- dropped + 1L
        stop(e)
      })
    }
    m
  }
}
with_penalty <- function(lambda, expr) {
  testthat::with_mocked_bindings(expr, occu = penalised_occu(lambda), .package = "unmarked")
}

cat("recovery_run-penalised", model, "\nstarted", stamp(), "\ncommit", commit, "\nreps", reps, "seed", seed,
    "interval", interval, if (interval == "bootstrap") paste("resamples", resamples), "workers", workers, "\n")
cat(R.version.string, "\n")
for (p in c("peek", "unmarked")) cat(p, as.character(utils::packageVersion(p)), "\n")
cat("penalties (lambda = 1 / prior_sd^2):\n")
print(penalties[c("prior_sd", "lambda", "source")], row.names = FALSE)
if (interval == "hessian") {
  cat("sensitivity (peek#33): refit at sd", sensitivity$prior_sd, "; flagged above", sensitivity$cut,
      "on the probability scale; adds signal if every standard design flags at most", sensitivity$standard_most,
      "and on", paste(sensitivity$hard, collapse = " or "), "at least", sensitivity$free_least,
      "of the surveys the boundary check does not flag are flagged, with a mean absolute error in psi at least",
      sensitivity$ratio_least, "times the rest's\n")
}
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

# One survey's quantities under the package's fit and the penalised refit, and whether the
# package's fit failed a boundary row (peek#33).
survey_moves <- function(d, sim, f0, f2, r) {
  t0 <- d$targets(f0, sim)
  t2 <- d$targets(f2, sim)
  if (!identical(t0$parameter, t2$parameter)) stop("the refit's quantities are not the fit's")
  if ("scale" %in% names(t0) && any(t0$scale != "probability")) stop("a quantity not on the probability scale")
  diag <- f0$diagnostics
  boundary <- any(diag$check == "boundary" & !is.na(diag$pass) & !diag$pass)
  data.frame(survey = r, parameter = t0$parameter, truth = t0$truth, ml = t0$estimate, pen = t2$estimate,
             boundary = boundary)
}

# A design's moves, summarised survey by survey. The share flagged among the surveys the
# boundary check does not flag is `share_free`; `mae_flagged` and `mae_rest` are the mean
# absolute error of the package's psi among those surveys, flagged and not, and `ratio` their
# ratio, with its standard error by the delta method (the two groups are independent).
sensitivity_summary <- function(x, name, kind, errors) {
  move <- as.vector(tapply(abs(x$pen - x$ml), x$survey, max))
  boundary <- as.vector(tapply(x$boundary, x$survey, any))
  n <- length(move)
  flagged <- move > sensitivity$cut
  share <- function(f) mean(f)
  se <- function(f) sqrt(mean(f) * (1 - mean(f)) / length(f))
  free <- !boundary
  q <- stats::quantile(move, c(0.5, 0.9, 0.99), names = FALSE)
  out <- data.frame(
    model = model, design = name, kind = kind, prior_sd = sensitivity$prior_sd, cut = sensitivity$cut,
    surveys = n, errors = errors, move_median = q[1], move_q90 = q[2], move_q99 = q[3], move_max = max(move),
    share = share(flagged), share_mcse = se(flagged),
    share_low = share(move > sensitivity$also[1]), share_high = share(move > sensitivity$also[2]),
    boundary = share(boundary), flagged_boundary = sum(flagged & boundary), surveys_free = sum(free),
    share_free = if (any(free)) share(flagged[free]) else NA_real_,
    share_free_mcse = if (any(free)) se(flagged[free]) else NA_real_,
    mae_flagged = NA_real_, mae_rest = NA_real_, ratio = NA_real_, ratio_se = NA_real_
  )
  psi <- x[x$parameter == "psi", , drop = FALSE]
  if (nrow(psi) == n && identical(psi$survey, sort(unique(x$survey)))) {
    err <- abs(psi$ml - psi$truth)
    a <- err[free & flagged]
    b <- err[free & !flagged]
    if (length(a) >= 2 && length(b) >= 2 && mean(b) > 0) {
      out$mae_flagged <- mean(a)
      out$mae_rest <- mean(b)
      out$ratio <- mean(a) / mean(b)
      out$ratio_se <- out$ratio * sqrt(stats::var(a) / length(a) / mean(a)^2 + stats::var(b) / length(b) / mean(b)^2)
    } else {
      out$mae_flagged <- if (length(a)) mean(a) else NA_real_
      out$mae_rest <- if (length(b)) mean(b) else NA_real_
    }
  }
  out
}

# The rule, read on every design's summary: a part's margin is its distance from its line in
# Monte Carlo standard errors, positive on the side that holds.
sensitivity_verdict <- function(s) {
  margin <- function(value, line, se, above) (if (above) value - line else line - value) / se
  at_line <- function(line, n) sqrt(line * (1 - line) / n)
  s$rule <- ifelse(s$kind == "standard", "a", ifelse(s$design %in% sensitivity$hard, "b", ""))
  s$holds_a <- ifelse(s$rule == "a", s$share <= sensitivity$standard_most, NA)
  s$margin_a <- ifelse(s$rule == "a",
                       margin(s$share, sensitivity$standard_most, at_line(sensitivity$standard_most, s$surveys), FALSE),
                       NA_real_)
  b <- s$rule == "b"
  s$holds_b_share <- ifelse(b, !is.na(s$share_free) & s$share_free >= sensitivity$free_least, NA)
  free_se <- at_line(sensitivity$free_least, s$surveys_free)
  s$margin_b_share <- ifelse(b, margin(s$share_free, sensitivity$free_least, free_se, TRUE), NA_real_)
  s$holds_b_ratio <- ifelse(b, !is.na(s$ratio) & s$ratio >= sensitivity$ratio_least, NA)
  s$margin_b_ratio <- ifelse(b, margin(s$ratio, sensitivity$ratio_least, s$ratio_se, TRUE), NA_real_)
  s$holds_b <- ifelse(b, s$holds_b_share & s$holds_b_ratio, NA)
  part_a <- s$holds_a[s$rule == "a"]
  part_b <- s$holds_b[b]
  s$adds_signal <- length(part_a) > 0 && all(part_a) && length(part_b) > 0 && any(part_b)
  s
}

full <- is.null(only) && reps == logged_reps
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
# The same, for one design, run as soon as its unpenalised part is in (a full run only), so a run
# that cannot reproduce the logged one (another machine, peek#35) stops then, not hours later.
ml_rows <- function(name, r) {
  now <- cbind(model = model, design = name, kind = r$kind, r$summary, errors = r$errors, reps = r$reps, seed = r$seed)
  now$meets_bar <- get("recovery_meets_bar", ns)(now)
  round_cols(now)
}
ml_reproduces <- function(name, r) {
  if (!full || !name %in% recorded_designs) return(TRUE)
  b <- recorded[recorded$design == name, , drop = FALSE]
  bf <- recorded_flags[recorded_flags$design == name, , drop = FALSE]
  a <- ml_rows(name, r)
  af <- round_cols(cbind(model = model, design = name, r$flags))
  rownames(a) <- rownames(b) <- rownames(af) <- rownames(bf) <- NULL
  same(a[names(b)], b) && same(af[names(bf)], bf)
}

# A design is run in parts, each a task of its own: "ml", the unpenalised fit (with, for the
# Hessian interval, the stand-in held to it at lambda 0 and peek#33's refits), and one part for
# each penalty. Every part is on the same surveys: recovery_run() seeds itself, and no fit here
# draws a random number but the bootstrap, which puts the generator back. So a part's numbers do
# not depend on where or after what it runs, and a bootstrapped design's three penalties, hours
# each on the slowest design, run side by side.
parts <- c("ml", paste0("sd_", penalties$prior_sd))
design_part <- function(name, part) {
  d <- designs[[name]]
  arg <- if (name %in% package_designs) name else d
  if (part == "ml") {
    cat(sprintf("\n== %s [%s] %s\n", name, d$kind, d$description))
    ml <- timed(recovery_run(model, arg, reps = reps, seed = seed))
    report(name, "maximum likelihood", ml$value, ml$secs)
    out <- list(ml = ml$value, sens = NULL, refits = NULL)
    # Guard: the stand-in, unpenalised, is the package's fit on every survey. Only for the
    # Hessian interval, which is what the package's fit computes.
    # Survey by survey, the quantities held to account (intervals included) and every check's
    # value: a run's summary holds no interval, so comparing summaries would pass an interval
    # that is wrong without moving coverage. The same loop refits each survey at peek#33's scale.
    if (interval == "hessian") {
      calls <<- 0L
      moves <- vector("list", reps)
      refits <- vector("list", reps)
      refit_errors <- 0L
      zero <- timed({
        set.seed(seed)
        for (r in seq_len(reps)) {
          sim <- d$simulate()
          f0 <- tryCatch(suppressWarnings(d$fit(sim)), error = function(e) NULL)
          f1 <- tryCatch(suppressWarnings(with_penalty(0, d$fit(sim))), error = function(e) NULL)
          if (is.null(f0) != is.null(f1) ||
                (!is.null(f0) && (!identical(d$targets(f0, sim), d$targets(f1, sim)) ||
                                    !identical(f0$diagnostics, f1$diagnostics)))) {
            stop(name, ", survey ", r, ": the stand-in at lambda 0 does not give the package's fit; ",
                 "nothing was written")
          }
          f2 <- tryCatch(suppressWarnings(with_penalty(1 / sensitivity$prior_sd^2, d$fit(sim))),
                         error = function(e) NULL)
          if (!is.null(f2)) refits[[r]] <- d$targets(f2, sim)
          if (!is.null(f0) && !is.null(f2)) moves[[r]] <- survey_moves(d, sim, f0, f2, r)
          if (!is.null(f0) && is.null(f2)) refit_errors <- refit_errors + 1L
        }
      })
      if (calls != 4L * reps) stop(name, ": the stand-in was called ", calls, " times, not ", 4L * reps)
      cat(sprintf("   stand-in at lambda 0 gives the package's fit on every survey (%.0f s, with the refit at sd %g)\n",
                  zero$secs, sensitivity$prior_sd))
      sens <- sensitivity_summary(do.call(rbind, moves), name, d$kind, refit_errors)
      cat(sprintf(paste0("   sensitivity at sd %g: move median %.4f, 90%% %.4f, 99%% %.4f, max %.4f; flagged %.3f",
                         " (mcse %.3f; above %g: %.3f, above %g: %.3f); boundary %.3f; flagged without a boundary flag",
                         " %.3f of %d; mean |error| in psi there %.4f flagged, %.4f not; %d refit errors\n"),
                  sens$prior_sd, sens$move_median, sens$move_q90, sens$move_q99, sens$move_max, sens$share,
                  sens$share_mcse, sensitivity$also[1], sens$share_low, sensitivity$also[2], sens$share_high,
                  sens$boundary, sens$share_free, sens$surveys_free, sens$mae_flagged, sens$mae_rest, sens$errors))
      out$sens <- sens
      out$refits <- do.call(rbind, refits)
    }
    return(out)
  }
  i <- match(part, paste0("sd_", penalties$prior_sd))
  calls <<- 0L
  dropped <<- 0L
  unconverged <<- 0L
  pen <- timed(with_penalty(penalties$lambda[i], recovery_run(model, arg, reps = reps, seed = seed)))
  if (calls != 2L * reps) stop(name, ": the stand-in was called ", calls, " times, not ", 2L * reps)
  report(name, sprintf("penalised, sd %g (lambda %.4g)", penalties$prior_sd[i], penalties$lambda[i]), pen$value,
         pen$secs)
  if (interval == "bootstrap") {
    cat(sprintf("   bootstrap covariances not inverted: %d; fits not bootstrapped, search not converged: %d\n",
                dropped, unconverged))
  }
  list(pen = pen$value, dropped = dropped, unconverged = unconverged)
}

# One part, its printed lines collected rather than printed, and an error returned as a value.
run_part <- function(task) {
  lines <- character()
  con <- textConnection("lines", "w", local = TRUE)
  sink(con)
  value <- tryCatch(design_part(task$name, task$part), error = function(e) e)
  sink()
  close(con)
  list(name = task$name, part = task$part, value = value, log = lines)
}
failed <- function(res) inherits(res, "try-error") || inherits(res$value, "error")
stop_on <- function(res) {
  if (inherits(res, "try-error")) stop("a worker failed: ", as.character(res))
  cat(sprintf("\n== %s, part %s, stopped:\n", res$name, res$part))
  cat(res$log, sep = "\n")
  stop(conditionMessage(res$value))
}

# The checks on a design's parts, each run as soon as the parts it reads are in: the unpenalised
# run against the logged one when the "ml" part arrives (a full run only), and each penalty's two
# checks when it and "ml" are both in. A design is put together once every part is in; its lines
# are printed later, in the designs' order (`flush_designs()`), unless a check stops the run, when
# its parts' lines are printed at once.
check_ml <- function(name, ml) {
  if (!ml_reproduces(name, ml$ml)) {
    stop(name, ": the unpenalised run differs from research/recovery.csv or recovery_flags.csv; on another machine ",
         "than the logged run's, the third decimals of a design whose fits have no optimum differ with no change ",
         "in the code (peek#35); nothing was written")
  }
}
check_pair <- function(name, ml, res) {
  pen <- res$value$pen
  if (isTRUE(all.equal(pen$summary$mean, ml$ml$summary$mean, tolerance = 0))) {
    stop(name, ": the penalty of part ", res$part, " moved no estimate; was it applied?")
  }
  # Guard: the refits at peek#33's scale are this run's fits at that scale, survey for survey, so
  # their mean is its mean.
  if (interval == "hessian" && res$part == paste0("sd_", sensitivity$prior_sd)) {
    loop_mean <- vapply(pen$summary$parameter, function(q) mean(ml$refits$estimate[ml$refits$parameter == q]),
                        numeric(1))
    if (!isTRUE(all(abs(loop_mean - pen$summary$mean) < 1e-12))) {
      stop(name, ": the refits at sd ", sensitivity$prior_sd, " are not the run's fits at that scale")
    }
  }
}
assemble_design <- function(got) {
  ml <- got[[1]]$value
  out <- list(ml = ml$ml)
  drops <- skips <- integer()
  for (res in got[-1]) {
    out[[res$part]] <- res$value$pen
    drops[[res$part]] <- res$value$dropped
    skips[[res$part]] <- res$value$unconverged
  }
  list(value = list(out = out, sens = ml$sens, dropped = drops, unconverged = skips))
}
part_arrived <- function(j) {
  name <- task_design[j]
  k <- which(task_design == name) # "ml" first
  m <- k[1]
  checked <- tryCatch({
    if (j == m) check_ml(name, done[[m]]$value)
    if (!is.null(done[[m]])) {
      for (q in k[-1]) {
        if (!paired[q] && !is.null(done[[q]])) {
          check_pair(name, done[[m]]$value, done[[q]])
          paired[q] <<- TRUE
        }
      }
    }
    NULL
  }, error = function(e) e)
  if (!is.null(checked)) {
    flush_designs()
    for (res in done[k]) if (!is.null(res)) cat(res$log, sep = "\n")
    stop(conditionMessage(checked))
  }
  if (!any(vapply(done[k], is.null, logical(1)))) assembled[[match(name, names(designs))]] <<- assemble_design(done[k])
}

# The tasks in the order a design's lines are printed; on workers they are handed out with the
# three designs searched on a form first, the slowest to fit (a bootstrapped survey of
# `covariates` took about four times `low_p`'s, findings of #70), so the run is not left waiting
# on one of them at its end.
tasks <- do.call(c, lapply(names(designs), function(name) lapply(parts, function(part) list(name = name, part = part))))
task_design <- vapply(tasks, function(t) t$name, "")
slow <- c("covariates", "split", "falling_p_by_pass")
hand_out <- order(!task_design %in% slow, seq_along(tasks))
done <- vector("list", length(tasks))
printed <- 0L # designs printed
assembled <- vector("list", length(designs))
paired <- rep(FALSE, length(tasks))
# Print every design, in order, that is checked and put together, as is every earlier one.
flush_designs <- function() {
  while (printed < length(designs) && !is.null(assembled[[printed + 1L]])) {
    printed <<- printed + 1L
    for (res in done[task_design == names(designs)[printed]]) cat(res$log, sep = "\n")
  }
}

if (workers > 1) {
  # Socket workers, not forks: forked workers segfault in glm.fit under macOS Accelerate. Each
  # loads the source tree, takes this script's objects and builds the designs itself. The port
  # is R_PARALLEL_PORT where set (data-raw/runs_launch.sh sets one a run). Tasks are handed out
  # one at a time as workers come free, with parallel's own calls for that. A worker busy on a
  # task does not read the message stopCluster() sends until the task is done, so a run that
  # stops kills its workers by process id rather than leave them running.
  cl <- parallel::makeCluster(min(workers, length(tasks)))
  pids <- unlist(parallel::clusterCall(cl, Sys.getpid))
  finished <- FALSE
  tryCatch({
    parallel::clusterCall(cl, setwd, getwd())
    parallel::clusterEvalQ(cl, pkgload::load_all(quiet = TRUE, helpers = FALSE))
    parallel::clusterExport(cl, setdiff(ls(globalenv()), c("cl", "pids", "finished")), envir = globalenv())
    parallel::clusterEvalQ(cl, {
      ns <- asNamespace("peek")
      recovery_run <- get("recovery_run", ns)
      designs <- make_designs()
      NULL
    })
    sent <- 0L
    send <- function(node) {
      sent <<- sent + 1L
      j <- hand_out[sent]
      parallel:::sendCall(cl[[node]], run_part, list(tasks[[j]]), tag = j)
    }
    for (node in seq_len(min(length(cl), length(tasks)))) send(node)
    for (k in seq_along(tasks)) {
      got <- parallel:::recvOneResult(cl)
      if (failed(got$value)) {
        flush_designs()
        stop_on(got$value)
      }
      done[[got$tag]] <- got$value
      if (sent < length(tasks)) send(got$node)
      part_arrived(got$tag)
      flush_designs()
    }
    finished <- TRUE
  }, finally = {
    if (!finished) tools::pskill(pids)
    try(parallel::stopCluster(cl), silent = TRUE)
  })
} else {
  for (j in seq_along(tasks)) {
    got <- run_part(tasks[[j]])
    if (failed(got)) {
      flush_designs()
      stop_on(got)
    }
    done[[j]] <- got
    part_arrived(j)
    flush_designs()
  }
}
if (printed != length(designs)) stop("only ", printed, " of ", length(designs), " designs were put together")
results <- assembled
runs <- lapply(results, function(res) res$value$out)
names(runs) <- names(designs)

rows <- do.call(rbind, lapply(names(runs), function(name) {
  do.call(rbind, lapply(names(runs[[name]]), function(k) {
    r <- runs[[name]][[k]]
    pen <- k != "ml"
    i <- if (pen) match(sub("^sd_", "", k), as.character(penalties$prior_sd)) else NA_integer_
    row <- cbind(
      data.frame(model = model, design = name, kind = r$kind, fit = if (pen) "penalised" else "ml",
                 prior_sd = if (pen) penalties$prior_sd[i] else NA_real_,
                 lambda = if (pen) penalties$lambda[i] else 0, interval = if (pen) interval else "hessian"),
      r$summary[c("parameter", "truth", "mean", "bias", "mcse", "coverage", "n")],
      errors = r$errors, boundary_psi = boundary_share(r, "psi"), boundary_p = boundary_share(r, "p"),
      reps = r$reps, seed = r$seed
    )
    if (interval == "bootstrap") {
      row$resamples <- if (pen) resamples else NA_integer_
      row$not_inverted <- if (pen) results[[match(name, names(designs))]]$value$dropped[[k]] else NA_integer_
      row$not_converged <- if (pen) results[[match(name, names(designs))]]$value$unconverged[[k]] else NA_integer_
    }
    row
  }))
}))
rownames(rows) <- NULL

sens <- NULL
if (interval == "hessian") {
  sens <- do.call(rbind, lapply(results, function(res) res$value$sens))
  if (is.null(only)) {
    sens <- sensitivity_verdict(sens)
    cat("\nsensitivity (peek#33), read against its rule:\n")
    v <- sens[sens$rule != "", c("design", "rule", "share", "margin_a", "share_free", "margin_b_share", "ratio",
                                 "margin_b_ratio", "holds_a", "holds_b")]
    v[vapply(v, is.double, logical(1))] <- lapply(v[vapply(v, is.double, logical(1))], round, 3)
    print(v, row.names = FALSE)
    cat("adds signal:", sens$adds_signal[1], "\n")
  }
}

if (!full) {
  cat("\na short run (designs or surveys differ from the logged run's): research/ is not",
      "compared and nothing is written\nfinished", stamp(), "\n")
  quit(save = "no", status = 0)
}

if (length(absent <- setdiff(recorded_designs, names(runs)))) stop("no run of ", paste(absent, collapse = ", "))
now <- do.call(rbind, lapply(recorded_designs, function(name) ml_rows(name, runs[[name]]$ml)))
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

# Each file's rows for this model are replaced; another model's are kept.
write_rows <- function(x, file) {
  path <- file.path("research", file)
  new <- round_cols(x)
  if (file.exists(path)) {
    old <- utils::read.csv(path, check.names = FALSE, stringsAsFactors = FALSE)
    others <- old[old$model != model, , drop = FALSE]
    if (nrow(others)) new <- rbind(others[names(new)], new)
  }
  utils::write.csv(new, path, row.names = FALSE, na = "")
  cat("wrote", path, "\n")
}
if (interval == "hessian") {
  write_rows(rows, "recovery_penalised.csv")
  write_rows(sens, "recovery_sensitivity.csv")
} else {
  write_rows(rows, "recovery_penalised_bootstrap.csv")
}
cat("finished", stamp(), "\n")
