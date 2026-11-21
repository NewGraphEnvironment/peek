# What a multi-scale fit estimates as the samples taken at a site go from two to five, and
# where some sites have three samples and the rest one, each held to the rule and the bar of
# the recovery designs (peek#11).
#
# Usage, from the package root, with the code committed:
#   Rscript data-raw/multiscale_samples.R 2>&1 |
#     tee data-raw/logs/multiscale_samples/<yyyymmdd>_multiscale_samples_occupancy.txt
#
# Two questions. Does a survey at the floors of the rule for a standard design
# (`recovery_rule_multiscale`: 35 sites, a site detection of 0.8) meet what the standard designs
# are held to? No recovery design is near both floors at once. And how much do a second, a
# third and a fifth sample at a site buy, where DNA is in most samples and where it is in few?
#
# Every survey has 3 replicates of each sample, occupancy 0.5 and detection in a replicate 0.6.
# Each kind of survey is a recovery design built here and run by the package's own harness
# (`recovery_run()`), `reps` surveys from one seed, so its bias, coverage, flags and unseen
# states are the harness's, and so are the two verdicts: `recovery_meets_bar()` on psi, theta
# and p, and `recovery_states_meet()` on the site and the sample state. A kind is a line of the
# table:
#   sites, samples ("3/1" is three at `several` sites and one at the rest; elsewhere `several`
#   is every site), total (samples in all), theta
#   resampled, site_detection, in_rule   the share of sites sampled twice or more, the chance
#                                        that a site holding the species gives a positive, and
#                                        whether the survey meets every floor of the rule
#   mean, bias, mcse, coverage           of the estimate of occupancy
#   q05, q95                             the 5% and 95% points of those estimates
#   flagged, no_interval                 the share of fits with a failed check, and with no
#                                        interval for occupancy
#   estimates_meet                       psi, theta and p all meet the bar
#   site_truth, site_mean, site_bias, site_calibration   at the sites with no positive: the
#                                        probability the true values give, the one the fit
#                                        gives, their difference, and the fit's less the share
#                                        of those sites that held the species
#   sample_bias, states_meet             the sample state, and whether both states meet their rule
#   meets                                estimates_meet and states_meet, with no fit in error:
#                                        what a standard design is held to
#   margin                               how far the nearest of those numbers is from its line,
#                                        in its own Monte Carlo standard errors: over the bias
#                                        of psi, theta and p and the bias and calibration of
#                                        both states, positive where every one is inside. A
#                                        verdict with a margin under 2 could read the other way
#                                        from another seed. Coverage, far from its line in every
#                                        kind here, is not in it.
#
# Writes inst/vignette-data/samples_multiscale.rds for the model's article: the table, the
# values every survey shares, the rule and the bar, the commit, date and machine, and a digest
# of the model's sources and of this script as it is running (`recovery_code_digest()`), which
# tests/testthat/test-recovery-bundle.R holds it to. Run it again after a change to either.
#
# It loads the source tree, not the installed package, and refuses to run with uncommitted or
# untracked changes under R/ or data/, to DESCRIPTION, NAMESPACE or this script, so the commit
# it records is the code that ran. The kinds are run on parallel workers, each loading the same
# source tree; a kind's numbers depend on its seed and not on the worker.

reps <- 10000L
seed <- 20261120L
psi <- 0.5
p <- 0.6
replicates <- 3L

this <- file.path("data-raw", "multiscale_samples.R")
depends <- c("R", "DESCRIPTION", "NAMESPACE", "data", this)
dirty <- system2("git", c("status", "--porcelain", "--untracked-files=all", "--", depends), stdout = TRUE)
if (length(attr(dirty, "status")) || length(dirty)) {
  stop("commit the changes to ", paste(depends, collapse = ", "), " first: the run records the commit it was made at")
}
commit <- system2("git", c("rev-parse", "HEAD"), stdout = TRUE)
if (length(attr(commit, "status")) || length(commit) != 1) stop("git rev-parse HEAD failed")
pkgload::load_all(quiet = TRUE, helpers = FALSE)
ns <- asNamespace("peek")
# The digest of the code that is about to run, taken now: of the model's sources as just
# loaded, with this script, as it is running, in the place of the logged-run script. A copy
# that differs from the one in the tree gives a digest the tests will not accept.
# (Rscript writes a space in the path as "~+~")
running <- gsub("~+~", " ", sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)), fixed = TRUE)
if (length(running) != 1) stop("run this script with Rscript, so it can read its own code")
digest <- get("recovery_code_digest", ns)("multiscale", script = running)
stamp <- function() format(Sys.time(), "%Y-%m-%dT%H:%M:%SZ", tz = "UTC")
started <- stamp()
cat("multiscale_samples\nstarted", started, "\ncommit", commit, "\ncode digest", digest, "\n")
cat("reps", reps, "seed", seed, "\n")
cat(R.version.string, "\n")
machine <- get("recovery_machine", ns)()
for (k in names(machine)) cat(k, machine[[k]], "\n")
rule <- get("recovery_rule_multiscale", ns)
cat("rule:", paste(names(rule), rule, collapse = ", "), "\n")
bar <- get("recovery_bar", ns)
cat("bar:", paste(names(bar), bar, collapse = ", "), "\n\n")

some <- function(several, sites) c(rep(3L, several), rep(1L, sites - several))
kinds <- list(
  list(sites = 40L, samples = 2L, theta = 0.6), list(sites = 40L, samples = 3L, theta = 0.6),
  list(sites = 40L, samples = 5L, theta = 0.6), list(sites = 40L, samples = some(12L, 40L), theta = 0.6),
  list(sites = 35L, samples = 2L, theta = 0.6), list(sites = 60L, samples = 2L, theta = 0.6),
  list(sites = 100L, samples = some(30L, 100L), theta = 0.6),
  list(sites = 40L, samples = 2L, theta = 0.3), list(sites = 40L, samples = 3L, theta = 0.3),
  list(sites = 40L, samples = 5L, theta = 0.3), list(sites = 40L, samples = some(12L, 40L), theta = 0.3),
  list(sites = 100L, samples = some(30L, 100L), theta = 0.3)
)

# One kind of survey, on a worker: a design as `recovery_designs_multiscale()` builds one, with
# the estimate of occupancy from each fit kept beside what the harness summarises.
run_kind <- function(kind, shared) {
  ns <- asNamespace("peek")
  sites <- kind$sites
  samples <- rep_len(kind$samples, sites)
  kept <- new.env()
  kept$psi <- numeric()
  kept$blank <- logical()
  design <- list(
    kind = "hard", facts = c(kind, shared[c("psi", "p", "replicates")]), description = "",
    simulate = function() {
      peek::pk_sim_multiscale(sites, samples, shared$replicates, psi = shared$psi, theta = kind$theta, p = shared$p)
    },
    fit = function(sim) peek::pk_fit_multiscale(sim, nsim = 0),
    targets = function(fit, sim) {
      est <- fit$estimates
      kept$psi <- c(kept$psi, est$estimate[est$parameter == "psi"])
      kept$blank <- c(kept$blank, is.na(est$lower[est$parameter == "psi"]))
      cbind(
        data.frame(parameter = c("psi", "theta", "p"), truth = c(shared$psi, kind$theta, shared$p)),
        est[c("estimate", "lower", "upper")]
      )
    },
    states = get("states_multiscale", ns)
  )
  run <- get("recovery_run", ns)("multiscale", design, reps = shared$reps, seed = shared$seed)
  s <- run$summary
  occupancy <- s[s$parameter == "psi", ]
  st <- run$states
  shows <- 1 - (1 - shared$p)^shared$replicates
  rule <- shared$rule
  out <- data.frame(
    sites = sites, samples = paste(unique(samples), collapse = "/"), several = sum(samples == max(samples)),
    total = sum(samples), theta = kind$theta, resampled = mean(samples > 1),
    site_detection = mean(1 - (1 - kind$theta * shows)^samples), n = occupancy$n, errors = run$errors,
    mean = occupancy$mean, bias = occupancy$bias, mcse = occupancy$mcse, coverage = occupancy$coverage,
    q05 = unname(stats::quantile(kept$psi, 0.05)), q95 = unname(stats::quantile(kept$psi, 0.95)),
    flagged = run$flags$share[run$flags$check == "any"], no_interval = mean(kept$blank),
    estimates_meet = all(get("recovery_meets_bar", ns)(s)),
    site_truth = st$truth[st$state == "site"], site_mean = st$mean[st$state == "site"],
    site_bias = st$bias[st$state == "site"], site_mcse = st$mcse[st$state == "site"],
    site_calibration = st$calibration[st$state == "site"],
    site_calibration_mcse = st$calibration_mcse[st$state == "site"],
    sample_bias = st$bias[st$state == "sample"], states_meet = all(get("recovery_states_meet", ns)(st))
  )
  line <- shared$bar[["bias"]]
  out$margin <- min(
    (line - abs(s$bias)) / s$mcse, (line - abs(st$bias)) / st$mcse,
    (line - abs(st$calibration)) / st$calibration_mcse
  )
  out$in_rule <- sites >= rule[["sites"]] && shared$psi >= rule[["psi_low"]] && shared$psi <= rule[["psi_high"]] &&
    kind$theta >= rule[["theta_low"]] && kind$theta <= rule[["theta_high"]] &&
    out$site_detection >= rule[["detected"]] && shows >= rule[["sample_detected"]] &&
    out$resampled >= rule[["resampled"]]
  out$meets <- out$estimates_meet && out$states_meet && out$errors == 0
  stopifnot(length(kept$psi) == occupancy$n, nrow(st) == 2)
  out
}

shared <- list(psi = psi, p = p, replicates = replicates, reps = reps, seed = seed, rule = rule, bar = bar)
workers <- parallel::makeCluster(min(length(kinds), max(1L, parallel::detectCores() - 2L)))
out <- tryCatch({
  root <- getwd()
  parallel::clusterCall(workers, function(root) {
    setwd(root)
    pkgload::load_all(quiet = TRUE, helpers = FALSE)
    NULL
  }, root)
  do.call(rbind, parallel::parLapply(workers, kinds, run_kind, shared = shared))
}, finally = parallel::stopCluster(workers))

print(format(out, digits = 3), row.names = FALSE)
stopifnot(
  nrow(out) == length(kinds), !anyNA(out), all(out$n == reps), all(out$errors == 0), all(is.finite(out$margin)),
  # a kind that meets has every number inside its line, and one outside does not meet
  all(out$margin[out$meets] > 0), !any(out$meets[out$margin < 0]),
  !anyDuplicated(out[c("sites", "samples", "several", "theta")])
)
bundle <- list(
  kinds = out, facts = list(psi = psi, p = p, replicates = replicates), rule = rule, bar = bar,
  built = list(commit = commit, date = started, reps = reps, seed = seed, r = R.version.string, machine = machine),
  digest = digest
)
bundle_path <- file.path("inst", "vignette-data", "samples_multiscale.rds")
saveRDS(bundle, bundle_path, version = 2)
cat("\nwrote", bundle_path, "\nfinished", stamp(), "\n")
