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
#   research/recovery_gof.csv    how often the goodness-of-fit check rejects, per scenario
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
stamp <- function() format(Sys.time(), "%Y-%m-%dT%H:%M:%SZ", tz = "UTC")

cat("recovery_run", model, "\nstarted", stamp(), "\ncommit", commit, "\ncode digest", digest,
    "\nreps", reps, "seed", seed, "\n")
cat(R.version.string, "\n")
for (p in c("peek", "unmarked")) cat(p, as.character(utils::packageVersion(p)), "\n")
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
cat("bar: |bias| <=", recovery_bar[["bias"]], "and coverage >=", recovery_bar[["coverage"]], "\n")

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
  print(missed[c("design", "parameter", "bias", "coverage", "errors")], row.names = FALSE)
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
# should be near 0.05), under detection that differs among sites, and under broken closure.
# The scenarios are the package's (`recovery_gof_occupancy()`), which the tests use too.
# A fit whose check was not run has no p-value (visits that stop at a detection, peek#21). The
# rates are over the surveys the check ran on, counted in `ran`, and a scenario it ran on none
# of has no rate: not a rate of 0, which would read as a check that ran and never rejected.
gof_scenarios <- if (model == "occupancy") get("recovery_gof_occupancy", ns)() else list()
gof_simulate <- get("recovery_gof_simulate", ns)
gof <- NULL
if (model == "occupancy") {
  set.seed(seed)
  gof <- do.call(rbind, lapply(names(gof_scenarios), function(k) {
    s <- gof_scenarios[[k]]
    t0 <- Sys.time()
    p_values <- vapply(seq_len(gof_datasets), function(i) {
      d <- pk_fit_occupancy(gof_simulate(s), nsim = gof_nsim)$diagnostics
      d$value[d$check == "gof"]
    }, numeric(1))
    run <- p_values[!is.na(p_values)]
    out <- data.frame(
      model = model, scenario = k, what = s$what, sites = s$sites, visits = s$visits, psi = s$psi,
      p = paste(format(s$p, trim = TRUE), collapse = ", "), turnover = s$turnover, stop = s$stop,
      datasets = gof_datasets, nsim = gof_nsim, ran = length(run),
      rejected = if (length(run)) mean(run < 0.05) else NA_real_,
      median_p = if (length(run)) stats::median(run) else NA_real_
    )
    cat(sprintf("\ngof: %s (%d sites, %d visits, psi %s, p %s, turnover %s)\n", s$what, s$sites, s$visits,
                format(s$psi), out$p, format(s$turnover)))
    seconds <- as.numeric(difftime(Sys.time(), t0, units = "secs"))
    if (length(run) == gof_datasets) {
      cat(sprintf("   rejected at 0.05 in %.3f of %d surveys, median p %.2f, %.0f s\n", out$rejected, gof_datasets,
                  out$median_p, seconds))
    } else if (length(run)) {
      cat(sprintf("   the check ran on %d of %d surveys: rejected at 0.05 in %.3f of those, median p %.2f, %.0f s\n",
                  length(run), gof_datasets, out$rejected, out$median_p, seconds))
    } else {
      cat(sprintf("   the check was not run on any of %d surveys, %.0f s\n", gof_datasets, seconds))
    }
    out
  }))
}

# How often the fit kept is the one started from the data, on each standard design: the share
# of surveys where unmarked's default start alone would have stopped at a worse likelihood.
starts <- NULL
if (model == "occupancy") {
  set.seed(seed)
  standard <- names(designs)[vapply(designs, function(d) d$kind == "standard", logical(1))]
  starts <- do.call(rbind, lapply(standard, function(d) {
    from_data <- vapply(seq_len(reps), function(i) {
      designs[[d]]$fit(designs[[d]]$simulate())$convergence$start == "data"
    }, logical(1))
    data.frame(model = model, design = d, surveys = reps, kept_from_data = mean(from_data))
  }))
  cat("\nfits kept from the start taken from the data, not unmarked's default:\n")
  print(starts, row.names = FALSE)
}

# Two things the tests hold the bundle to (R/recovery.R): this short run of the standard
# designs and the checks, and, below, a digest of the code that made every number here.
fingerprint <- get("recovery_fingerprint", ns)(model)

keep_others <- function(path, new) {
  if (file.exists(path)) {
    old <- utils::read.csv(path, check.names = FALSE, stringsAsFactors = FALSE)
    others <- old[old$model != model, , drop = FALSE]
    if (nrow(others)) new <- rbind(others[names(new)], new)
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
  bar = recovery_bar,
  built = list(commit = commit, date = stamp(), reps = reps, seed = seed,
               unmarked = as.character(utils::packageVersion("unmarked")), r = R.version.string,
               machine = machine)
)
saveRDS(bundle, bundle_path, version = 2)
cat("wrote", bundle_path, "\nfinished", stamp(), "\n")
