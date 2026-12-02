# The logged recovery run for one model: every design at 2,000 replicates, and the
# goodness-of-fit check's rejection rates (peek#3).
#
# Usage, from the package root, with the code committed:
#   Rscript data-raw/recovery_run.R occupancy 2>&1 |
#     tee data-raw/logs/recovery_run/<yyyymmdd>_recovery_run_occupancy.txt
#
# Writes, only if every standard design meets the bar and none of its fits raised an error
# (`recovery_refused()`), and every standard design's unseen state meets its rule
# (`recovery_states_meet()`):
#   research/recovery.csv        one row per model, design and quantity: bias, coverage, counts
#   research/recovery_flags.csv  the share of fits each check failed, per design
#   research/recovery_designs.csv  each design: standard or hard, and what survey it is
#   research/recovery_gof.csv    how often the goodness-of-fit check rejects, per scenario, for
#                                a model that has the check
#   research/recovery_starts.csv how often the fit kept came from the start taken from the data
#   research/recovery_states.csv the probability that a site with no detection holds the
#                                species: its bias, coverage and calibration, per design
#   inst/vignette-data/recovery_<model>.rds  the same, for the model's article, with the commit,
#                                            date and machine it was built at, each design's facts,
#                                            and a fingerprint that
#                                            tests/testthat/test-recovery-bundle.R holds the
#                                            package's fit and checks to
# Rows of other models already in the CSVs are kept.
#
# It loads the source tree, not the installed package, and refuses to run with uncommitted or
# untracked changes under R/ or data/, to DESCRIPTION, NAMESPACE or this script, so the commit
# it records is the code that ran. Run from a copy, copy it after committing.

args <- commandArgs(trailingOnly = TRUE)
model <- if (length(args) >= 1) args[[1]] else "occupancy"
reps <- if (length(args) >= 2) as.integer(args[[2]]) else 2000L
seed <- 20261115L
gof_datasets <- 200L
gof_nsim <- 99L

# What the run's numbers depend on: the package's code as load_all() reads it with no test
# helpers (R/, DESCRIPTION, NAMESPACE, and data/ if there is one) and this script. Untracked
# files count, whatever `status.showUntrackedFiles` says.
depends <- c("R", "DESCRIPTION", "NAMESPACE", "data", file.path("data-raw", "recovery_run.R"))
dirty <- system2("git", c("status", "--porcelain", "--untracked-files=all", "--", depends), stdout = TRUE)
if (length(attr(dirty, "status")) || length(dirty)) {
  stop("commit the changes to ", paste(depends, collapse = ", "), " first: the run records the commit it was made at")
}
commit <- system2("git", c("rev-parse", "HEAD"), stdout = TRUE)
if (length(attr(commit, "status")) || length(commit) != 1) stop("git rev-parse HEAD failed")
pkgload::load_all(quiet = TRUE, helpers = FALSE)
ns <- asNamespace("peek")
# The digest of the code that is about to run, taken now: of the package's sources as just
# loaded, and of this script as it is running, which may be a copy. Taken at the end, it would
# describe whatever was on disk half an hour later.
# (Rscript writes a space in the path as "~+~")
running <- gsub("~+~", " ", sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)), fixed = TRUE)
if (length(running) != 1) stop("run this script with Rscript, so it can read its own code")
digest <- get("recovery_code_digest", ns)(model, script = running)
recovery_run <- get("recovery_run", ns)
recovery_designs <- get("recovery_designs", ns)
recovery_meets_bar <- get("recovery_meets_bar", ns)
recovery_refused <- get("recovery_refused", ns)
recovery_bar <- get("recovery_bar", ns)
recovery_bar_count <- get("recovery_bar_count", ns)
stamp <- function() format(Sys.time(), "%Y-%m-%dT%H:%M:%SZ", tz = "UTC")

cat("recovery_run", model, "\nstarted", stamp(), "\ncommit", commit, "\ncode digest", digest,
    "\nreps", reps, "seed", seed, "\n")
cat(R.version.string, "\n")
for (p in c("peek", "unmarked", "iNEXT")) cat(p, as.character(utils::packageVersion(p)), "\n")
# The machine, by what can move a number (`recovery_machine()`, peek#35): a hard design's third
# decimals are this machine's.
machine <- get("recovery_machine", ns)()
for (k in names(machine)) cat(k, machine[[k]], "\n")
# Said here, where the difference is made: a run on another machine than the bundle it replaces.
bundle_path <- file.path("inst", "vignette-data", paste0("recovery_", model, ".rds"))
replaced <- if (file.exists(bundle_path)) readRDS(bundle_path)$built$machine
if (!is.null(replaced) && !identical(replaced, machine)) {
  cat("NOTE the bundle this run replaces was made on another machine, so the third decimals of a design\n",
      "     whose fits have no optimum can move with no change in the code (research/recovery.md, `split`):\n",
      paste0("     ", names(replaced), " ", replaced, "\n"), sep = "")
}
cat("bar: |bias| <=", recovery_bar[["bias"]], "and coverage >=", recovery_bar[["coverage"]],
    "; a count: |bias| / truth <=", recovery_bar_count, "; an estimate with no interval: |bias| alone\n")

designs <- recovery_designs(model)
runs <- lapply(names(designs), function(d) {
  t0 <- Sys.time()
  r <- recovery_run(model, d, reps = reps, seed = seed)
  each <- r$flags[r$flags$check != "any", ]
  cat(sprintf("\n== %s [%s] %s\n   %.0f s, %d errors, %.3f of fits with a failed check, of the %d of %d checks run\n",
              d, r$kind, r$description, as.numeric(difftime(Sys.time(), t0, units = "secs")), r$errors,
              r$flags$share[r$flags$check == "any"], sum(each$ran > 0), nrow(each)))
  s <- r$summary
  num <- vapply(s, is.numeric, logical(1))
  s[num] <- lapply(s[num], round, 4)
  print(s, row.names = FALSE)
  f <- each[each$ran > 0 & each$share > 0, ]
  if (nrow(f)) print(f, row.names = FALSE)
  if (any(each$ran == 0)) cat("   not run on any fit:", paste(each$check[each$ran == 0], collapse = ", "), "\n")
  if (!is.null(r$states)) {
    cat("   the state of a unit with no detection:\n")
    st <- r$states
    num <- vapply(st, is.double, logical(1))
    st[num] <- lapply(st[num], round, 4)
    print(st, row.names = FALSE)
  }
  r
})
names(runs) <- names(designs)

summary <- do.call(rbind, lapply(runs, function(r) {
  cbind(model = model, design = r$design, kind = r$kind, r$summary, errors = r$errors, reps = r$reps, seed = r$seed)
}))
summary$meets_bar <- recovery_meets_bar(summary)
flags <- do.call(rbind, lapply(runs, function(r) cbind(model = model, design = r$design, r$flags)))
rownames(summary) <- rownames(flags) <- NULL

missed <- summary[recovery_refused(summary), ]
if (nrow(missed)) {
  print(missed[c("design", "parameter", "scale", "truth", "bias", "coverage", "errors")], row.names = FALSE)
  stop("a standard design misses the bar or has a fit that raised an error at ", reps, " replicates; ",
       "nothing was written")
}
cat("\nevery standard design meets the bar at", reps, "replicates, with no fit that raised an error\n")

# The unseen state, per design: held to its own rule on a standard design, logged on a hard one.
states <- do.call(rbind, lapply(runs, function(r) {
  if (is.null(r$states)) return(NULL)
  cbind(model = model, design = r$design, kind = r$kind, r$states, reps = r$reps, seed = r$seed)
}))
if (!is.null(states)) {
  rownames(states) <- NULL
  states$meets_rule <- get("recovery_states_meet", ns)(states)
  off <- states[states$kind == "standard" & !states$meets_rule, ]
  if (nrow(off)) {
    print(off[c("design", "state", "bias", "coverage", "calibration")], row.names = FALSE)
    stop("the unseen state of a standard design misses its rule at ", reps, " replicates; nothing was written")
  }
  cat("the unseen state of every standard design meets its rule\n")
}

# How often the goodness-of-fit check rejects at 0.05: under the model that was fitted (it
# should be near 0.05), and under each way the model's scenarios break it. The scenarios and
# their simulator are the package's (`recovery_gof_<model>()` and
# `recovery_gof_sim_<model>()`), which the tests use too. A scenario is a list of plain
# numbers, and those are the columns that describe it; one with several values is written as
# text.
# A fit whose check was not run has no p-value (a survey that stops at a detection, peek#21).
# The rates are over the surveys the check ran on, counted in `ran`, and a scenario it ran on
# none of has no rate: not a rate of 0, which would read as a check that ran and never rejected.
# A model with several statistics has a row for each (`gof_checks()`; removal's `gof` and
# `gof_sites`, #109), each named in `check` and read from the same fits.
# A model with no check (`recovery_no_gof`, R/recovery.R) has no scenarios, and no table.
has_gof <- !model %in% get("recovery_no_gof", ns)
gof_scenarios <- if (has_gof) get(paste0("recovery_gof_", model), ns)()
gof_simulate <- if (has_gof) get(paste0("recovery_gof_sim_", model), ns)
fit_model <- get(paste0("pk_fit_", model), ns)
set.seed(seed)
if (!has_gof) cat("\nthe model has no goodness-of-fit check: there is no model to simulate a survey from\n")
gof <- do.call(rbind, lapply(names(gof_scenarios), function(k) {
  s <- gof_scenarios[[k]]
  t0 <- Sys.time()
  checks <- NULL
  p_values <- do.call(rbind, lapply(seq_len(gof_datasets), function(i) {
    d <- fit_model(gof_simulate(s), nsim = gof_nsim)$diagnostics
    rows <- d[grepl("^gof", d$check), ]
    if (is.null(checks)) checks <<- rows$check
    if (!identical(rows$check, checks)) stop("the fits of scenario ", k, " do not have the same goodness-of-fit rows")
    rows$value
  }))
  numbers <- lapply(s[names(s) != "what"], function(v) {
    if (length(v) > 1) paste(format(v, trim = TRUE), collapse = ", ") else v
  })
  cat(sprintf("\ngof: %s (%s)\n", s$what, paste(names(numbers), vapply(numbers, format, ""), collapse = ", ")))
  seconds <- as.numeric(difftime(Sys.time(), t0, units = "secs"))
  rows <- do.call(rbind, lapply(seq_along(checks), function(j) {
    run <- p_values[!is.na(p_values[, j]), j]
    out <- data.frame(
      c(list(model = model, scenario = k, check = checks[j], what = s$what), numbers,
        list(datasets = gof_datasets, nsim = gof_nsim, ran = length(run),
             rejected = if (length(run)) mean(run < 0.05) else NA_real_,
             median_p = if (length(run)) stats::median(run) else NA_real_))
    )
    if (length(run) == gof_datasets) {
      cat(sprintf("   %s: rejected at 0.05 in %.3f of %d surveys, median p %.2f\n", checks[j], out$rejected,
                  gof_datasets, out$median_p))
    } else if (length(run)) {
      cat(sprintf("   %s: the check ran on %d of %d surveys: rejected at 0.05 in %.3f of those, median p %.2f\n",
                  checks[j], length(run), gof_datasets, out$rejected, out$median_p))
    } else {
      cat(sprintf("   %s: the check was not run on any of %d surveys\n", checks[j], gof_datasets))
    }
    out
  }))
  cat(sprintf("   %.0f s\n", seconds))
  rows
}))

# How often the fit kept is the one started from the data, on each standard design: the share
# of surveys where the default start alone would have stopped at a worse likelihood. A model
# whose fit has no starts (removal searches one parameter over an interval) has no table.
set.seed(seed)
standard <- names(designs)[vapply(designs, function(d) d$kind == "standard", logical(1))]
has_starts <- !is.null(designs[[standard[1]]]$fit(designs[[standard[1]]]$simulate())$convergence$start)
starts <- if (has_starts) {
  set.seed(seed)
  do.call(rbind, lapply(standard, function(d) {
    from_data <- vapply(seq_len(reps), function(i) {
      designs[[d]]$fit(designs[[d]]$simulate())$convergence$start == "data"
    }, logical(1))
    data.frame(model = model, design = d, surveys = reps, kept_from_data = mean(from_data))
  }))
}
if (has_starts) {
  cat("\nfits kept from the start taken from the data, not the default:\n")
  print(starts, row.names = FALSE)
} else {
  cat("\nthe fit has no starts to compare\n")
}

# Two things the tests hold the bundle to (R/recovery.R): this short run of the standard
# designs and the checks, and, below, a digest of the code that made every number here.
fingerprint <- get("recovery_fingerprint", ns)(model)

# Models need not share every column: a goodness-of-fit scenario is described by its own
# numbers. The file keeps its columns in the order it has them, a new one goes last, and a
# column a model has no value for is left empty. An empty field is read back as missing in
# a column of text too, where read.csv() would otherwise return "". A model's rows stay where
# the file has them and a model new to the file goes last, so a model run again with nothing
# changed leaves the file as it was, whichever model ran before it.
keep_others <- function(path, new) {
  if (file.exists(path)) {
    old <- utils::read.csv(path, check.names = FALSE, stringsAsFactors = FALSE, na.strings = c("NA", ""))
    others <- old[old$model != model, , drop = FALSE]
    cols <- union(names(old), names(new))
    for (k in setdiff(cols, names(others))) others[[k]] <- rep(NA, nrow(others))
    for (k in setdiff(cols, names(new))) new[[k]] <- rep(NA, nrow(new))
    new <- rbind(others[cols], new[cols])
    new <- new[order(match(new$model, unique(c(old$model, model)))), , drop = FALSE]
    rownames(new) <- NULL
    # a column of text that holds only numbers is written as read.csv() will read it back
    new[] <- lapply(new, function(v) if (is.character(v)) utils::type.convert(v, as.is = TRUE) else v)
  }
  utils::write.csv(new, path, row.names = FALSE, na = "")
  cat("wrote", path, "\n")
}
round_cols <- function(x, digits = 5) {
  num <- vapply(x, is.double, logical(1))
  x[num] <- lapply(x[num], round, digits)
  x
}
keep_others(file.path("research", "recovery_designs.csv"), data.frame(
  model = model, design = names(designs), kind = vapply(designs, function(d) d$kind, ""),
  description = vapply(designs, function(d) d$description, ""), row.names = NULL
))
keep_others(file.path("research", "recovery.csv"), round_cols(summary))
keep_others(file.path("research", "recovery_flags.csv"), round_cols(flags))
if (!is.null(gof)) keep_others(file.path("research", "recovery_gof.csv"), round_cols(gof))
if (!is.null(starts)) keep_others(file.path("research", "recovery_starts.csv"), round_cols(starts))
if (!is.null(states)) keep_others(file.path("research", "recovery_states.csv"), round_cols(states))

dir.create(dirname(bundle_path), recursive = TRUE, showWarnings = FALSE)
bundle <- list(
  summary = summary, flags = flags, states = states, gof = gof, gof_scenarios = gof_scenarios, starts = starts,
  fingerprint = fingerprint, digest = digest,
  descriptions = vapply(designs, function(d) d$description, character(1)),
  facts = lapply(designs, function(d) d$facts), rule = get0(paste0("recovery_rule_", model), ns),
  bar = recovery_bar, bar_count = recovery_bar_count,
  built = list(commit = commit, date = stamp(), reps = reps, seed = seed,
               unmarked = as.character(utils::packageVersion("unmarked")),
               inext = as.character(utils::packageVersion("iNEXT")), r = R.version.string,
               machine = machine)
)
saveRDS(bundle, bundle_path, version = 2)
cat("wrote", bundle_path, "\nfinished", stamp(), "\n")
