# The logged recovery run for one model: every design at 2,000 replicates, and the
# goodness-of-fit check's rejection rates (peek#3).
#
# Usage, from the package root, with the code committed:
#   Rscript data-raw/recovery_run.R occupancy 2>&1 |
#     tee data-raw/logs/recovery_run/<yyyymmdd>_recovery_run_occupancy.txt
#
# Writes, only if every standard design meets the bar:
#   research/recovery.csv        one row per model, design and quantity: bias, coverage, counts
#   research/recovery_flags.csv  the share of fits each check failed, per design
#   research/recovery_gof.csv    how often the goodness-of-fit check rejects, per scenario
#   research/recovery_starts.csv how often the fit kept came from the start taken from the data
#   inst/vignette-data/recovery_<model>.rds  the same, for the model's article, with the commit
#                                            and date it was built at and a fingerprint that
#                                            tests/testthat/test-recovery-<model>.R holds the
#                                            package's designs to
# Rows of other models already in the CSVs are kept.
#
# It loads the source tree, not the installed package, and refuses to run with uncommitted or
# untracked changes under R/, to DESCRIPTION or to this script, so the commit it records is
# the code that ran. Run from a copy, copy it after committing.

args <- commandArgs(trailingOnly = TRUE)
model <- if (length(args) >= 1) args[[1]] else "occupancy"
reps <- if (length(args) >= 2) as.integer(args[[2]]) else 2000L
seed <- 20261115L
gof_datasets <- 200L
gof_nsim <- 99L

# What the run's numbers depend on: the package's code and this script. Untracked files count,
# whatever `status.showUntrackedFiles` says.
depends <- c("R", "DESCRIPTION", file.path("data-raw", "recovery_run.R"))
dirty <- system2("git", c("status", "--porcelain", "--untracked-files=all", "--", depends), stdout = TRUE)
if (length(attr(dirty, "status")) || length(dirty)) {
  stop("commit the changes to ", paste(depends, collapse = ", "), " first: the run records the commit it was made at")
}
commit <- system2("git", c("rev-parse", "HEAD"), stdout = TRUE)
if (length(attr(commit, "status")) || length(commit) != 1) stop("git rev-parse HEAD failed")
pkgload::load_all(quiet = TRUE)
ns <- asNamespace("peek")
recovery_run <- get("recovery_run", ns)
recovery_designs <- get("recovery_designs", ns)
recovery_meets_bar <- get("recovery_meets_bar", ns)
recovery_bar <- get("recovery_bar", ns)
stamp <- function() format(Sys.time(), "%Y-%m-%dT%H:%M:%SZ", tz = "UTC")

cat("recovery_run", model, "\nstarted", stamp(), "\ncommit", commit, "\nreps", reps, "seed", seed, "\n")
cat(R.version.string, "\n")
for (p in c("peek", "unmarked")) cat(p, as.character(utils::packageVersion(p)), "\n")
cat("bar: |bias| <=", recovery_bar[["bias"]], "and coverage >=", recovery_bar[["coverage"]], "\n")

designs <- recovery_designs(model)
runs <- lapply(names(designs), function(d) {
  t0 <- Sys.time()
  r <- recovery_run(model, d, reps = reps, seed = seed)
  cat(sprintf("\n== %s [%s] %s\n   %.0f s, %d errors, %.3f of fits with a failed check\n", d, r$kind, r$description,
              as.numeric(difftime(Sys.time(), t0, units = "secs")), r$errors, r$flags$share[r$flags$check == "any"]))
  s <- r$summary
  num <- vapply(s, is.numeric, logical(1))
  s[num] <- lapply(s[num], round, 4)
  print(s, row.names = FALSE)
  f <- r$flags[r$flags$share > 0 & r$flags$check != "any", ]
  if (nrow(f)) print(f, row.names = FALSE)
  r
})
names(runs) <- names(designs)

summary <- do.call(rbind, lapply(runs, function(r) {
  cbind(model = model, design = r$design, kind = r$kind, r$summary, errors = r$errors, reps = r$reps, seed = r$seed)
}))
summary$meets_bar <- recovery_meets_bar(summary)
flags <- do.call(rbind, lapply(runs, function(r) cbind(model = model, design = r$design, r$flags)))
rownames(summary) <- rownames(flags) <- NULL

missed <- summary[summary$kind == "standard" & !summary$meets_bar, ]
if (nrow(missed)) {
  print(missed[c("design", "parameter", "bias", "coverage")], row.names = FALSE)
  stop("a standard design misses the bar at ", reps, " replicates; nothing was written")
}
cat("\nevery standard design meets the bar at", reps, "replicates\n")

# How often the goodness-of-fit check rejects at 0.05: under the model that was fitted (it
# should be near 0.05), under detection that differs among sites, and under broken closure.
# Each scenario's numbers are written once here; the simulator and the table both read them.
gof_scenarios <- list(
  holds = list(what = "model holds", sites = 100, visits = 8, psi = 0.5, p = 0.3, turnover = 0),
  differs = list(what = "detection differs among sites", sites = 100, visits = 8, psi = 0.5, p = c(0.6, 0.1),
                 turnover = 0),
  differs_strongly = list(what = "detection differs strongly among sites", sites = 200, visits = 5, psi = 0.9,
                          p = c(0.95, 0.05), turnover = 0),
  closure = list(what = "closure broken", sites = 100, visits = 8, psi = 0.5, p = 0.3, turnover = 0.3)
)
gof_simulate <- function(s) {
  # one p for every site, or the sites in equal groups with a p each
  p <- matrix(rep(s$p, each = s$sites / length(s$p)), s$sites, s$visits)
  pk_sim_occupancy(s$sites, s$visits, psi = s$psi, p = p, turnover = s$turnover)
}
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
    out <- data.frame(
      model = model, scenario = k, what = s$what, sites = s$sites, visits = s$visits, psi = s$psi,
      p = paste(format(s$p, trim = TRUE), collapse = ", "), turnover = s$turnover,
      datasets = gof_datasets, nsim = gof_nsim, rejected = mean(p_values < 0.05), median_p = stats::median(p_values)
    )
    cat(sprintf("\ngof: %s (%d sites, %d visits, psi %s, p %s, turnover %s)\n", s$what, s$sites, s$visits,
                format(s$psi), out$p, format(s$turnover)))
    cat(sprintf("   rejected at 0.05 in %.3f of %d surveys, median p %.2f, %.0f s\n", out$rejected, gof_datasets,
                out$median_p, as.numeric(difftime(Sys.time(), t0, units = "secs"))))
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

# A short run of every design and every check, which the tests repeat: if a design, the fit
# behind it or a check has changed since this run, the two differ and the bundle is stale.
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
keep_others(file.path("research", "recovery.csv"), round_cols(summary))
keep_others(file.path("research", "recovery_flags.csv"), round_cols(flags))
if (!is.null(gof)) keep_others(file.path("research", "recovery_gof.csv"), round_cols(gof))
if (!is.null(starts)) keep_others(file.path("research", "recovery_starts.csv"), round_cols(starts))

dir.create(file.path("inst", "vignette-data"), recursive = TRUE, showWarnings = FALSE)
bundle <- list(
  summary = summary, flags = flags, gof = gof, starts = starts, fingerprint = fingerprint,
  descriptions = vapply(designs, function(d) d$description, character(1)),
  facts = lapply(designs, function(d) d$facts), rule = get0(paste0("recovery_rule_", model), ns),
  bar = recovery_bar,
  built = list(commit = commit, date = stamp(), reps = reps, seed = seed,
               unmarked = as.character(utils::packageVersion("unmarked")), r = R.version.string)
)
saveRDS(bundle, file.path("inst", "vignette-data", paste0("recovery_", model, ".rds")), version = 2)
cat("wrote", file.path("inst", "vignette-data", paste0("recovery_", model, ".rds")), "\nfinished", stamp(), "\n")
