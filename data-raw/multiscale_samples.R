# What a multi-scale fit estimates as the samples taken at a site go from two to five, and
# where some sites have three samples and the rest one, each held to the rule and the bar of
# the recovery designs (peek#11).
#
# Usage, from the package root, with the code committed:
#   Rscript data-raw/multiscale_samples.R 2>&1 |
#     tee data-raw/logs/multiscale_samples/<yyyymmdd>_multiscale_samples_occupancy.txt
#
# Three questions. How much do a second, a third and a fifth sample at a site buy, where DNA
# is in most samples and where it is in few? Does a survey at the floors the rule for a
# standard design first had (35 sites, a site detection of 0.8) meet what the standard designs
# are held to? It does not (peek#49), so: where does the floor on site detection belong? The
# last is answered by a rule written before its run, at peek#68's gate
# (`recovery_floor_multiscale` and `recovery_floor_choose()` in R/recovery-multiscale.R): a
# grid of site detections and numbers of sites with two samples a site, theta solved for each
# detection, and the floor the lowest value at which every kind at it and above meets with a
# margin of 2 Monte Carlo errors. The same values with three samples a site are measured
# beside it as context: the rule is read on them too, and that reading sets nothing.
#
# Every survey has 3 replicates of each sample, occupancy 0.5 and detection in a replicate 0.6.
# Each kind of survey is a recovery design built here and run by the package's own harness
# (`recovery_run()`), `reps` surveys from one seed, so its bias, coverage, flags and unseen
# states are the harness's, and so are the two verdicts: `recovery_meets_bar()` on psi, theta
# and p, and `recovery_states_meet()` on the site and the sample state. A kind is a line of the
# table:
#   line                                 "table" for the kinds of the article's table, "grid"
#                                        for the grid the floor's rule reads, "context" for
#                                        the same grid with three samples a site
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
#   margin, nearest                      how far the nearest number the verdict reads is from
#                                        its line, in that number's Monte Carlo standard
#                                        errors, and which number it is: over the bias and the
#                                        coverage of psi, theta and p, and the bias, the
#                                        calibration and the coverage of both states (the
#                                        columns named for each). Not negative where the kind
#                                        meets: a number on its line meets, with a margin of
#                                        0. A verdict with a margin under 2 could read
#                                        the other way from another seed. Coverage is in it
#                                        since the grid (peek#68): with two samples a site and
#                                        theta near its ceiling, coverage is what decides.
#
# Then the floor: the grid's table as `recovery_floor_choose()` reads it, with its answer, and
# the same reading of the context line.
#
# Writes inst/vignette-data/samples_multiscale.rds for the model's article: the table, the
# floor's facts, table and answer, the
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
kinds <- lapply(kinds, function(k) c(k, list(line = "table")))
# The grid the floor's rule reads, and its context line: every site detection at every number
# of sites, in the order of `cells`, with the theta at which that many samples give a site
# holding the species a positive that often.
floor_facts <- get("recovery_floor_multiscale", ns)
cells <- expand.grid(sites = sort(floor_facts$sites), detection = sort(floor_facts$detection))
theta_for <- function(detection, samples) (1 - (1 - detection)^(1 / samples)) / (1 - (1 - p)^replicates)
on_line <- function(line, samples) {
  lapply(seq_len(nrow(cells)), function(i) {
    list(sites = as.integer(cells$sites[i]), samples = as.integer(samples),
         theta = theta_for(cells$detection[i], samples), line = line)
  })
}
kinds <- c(kinds, on_line("grid", floor_facts$samples), on_line("context", floor_facts$context))

# One kind of survey, on a worker: a design as `recovery_designs_multiscale()` builds one, with
# the estimate of occupancy from each fit kept beside what the harness summarises.
run_kind <- function(kind, shared) {
  ns <- asNamespace("peek")
  sites <- kind$sites
  samples <- rep_len(kind$samples, sites)
  kept <- new.env()
  kept$psi <- numeric()
  kept$blank <- logical()
  kept$covered <- NULL
  states_of <- get("states_multiscale", ns)
  states_survey <- get("states_survey", ns)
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
    # each survey's share of units covered, by state, kept as the harness takes it: the
    # coverage of a state is their mean, and its Monte Carlo error is theirs
    states = function(fit, sim) {
      units <- states_of(fit, sim)
      kept$covered <- rbind(kept$covered, states_survey(units)[c("state", "covered")])
      units
    }
  )
  run <- get("recovery_run", ns)("multiscale", design, reps = shared$reps, seed = shared$seed)
  s <- run$summary
  occupancy <- s[s$parameter == "psi", ]
  st <- run$states
  shows <- 1 - (1 - shared$p)^shared$replicates
  rule <- shared$rule
  # the coverage of each state, and its error over surveys
  state_cover <- function(k) kept$covered$covered[kept$covered$state == k]
  cover_mcse <- function(x) stats::sd(x) / sqrt(length(x))
  by_name <- function(k) s[s$parameter == k, ]
  state <- function(k) st[st$state == k, ]
  stopifnot(
    isTRUE(all.equal(mean(state_cover("site")), state("site")$coverage)),
    isTRUE(all.equal(mean(state_cover("sample")), state("sample")$coverage))
  )
  out <- data.frame(
    line = kind$line,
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
    sample_bias = st$bias[st$state == "sample"], states_meet = all(get("recovery_states_meet", ns)(st)),
    # the rest of what the verdict reads, so the margin can be worked out again from the table
    theta_bias = by_name("theta")$bias, theta_mcse = by_name("theta")$mcse, theta_coverage = by_name("theta")$coverage,
    p_bias = by_name("p")$bias, p_mcse = by_name("p")$mcse, p_coverage = by_name("p")$coverage,
    site_coverage = state("site")$coverage, site_coverage_mcse = cover_mcse(state_cover("site")),
    sample_mcse = state("sample")$mcse, sample_calibration = state("sample")$calibration,
    sample_calibration_mcse = state("sample")$calibration_mcse, sample_coverage = state("sample")$coverage,
    sample_coverage_mcse = cover_mcse(state_cover("sample"))
  )
  # How far each number the verdict reads is from its line, in its own Monte Carlo errors. A
  # coverage of an estimate is a share of fits, so its error is a share's.
  line <- shared$bar[["bias"]]
  least <- shared$bar[["coverage"]]
  share_mcse <- function(x) sqrt(x * (1 - x) / shared$reps)
  distances <- c(
    psi_bias = (line - abs(out$bias)) / out$mcse,
    theta_bias = (line - abs(out$theta_bias)) / out$theta_mcse,
    p_bias = (line - abs(out$p_bias)) / out$p_mcse,
    psi_coverage = (out$coverage - least) / share_mcse(out$coverage),
    theta_coverage = (out$theta_coverage - least) / share_mcse(out$theta_coverage),
    p_coverage = (out$p_coverage - least) / share_mcse(out$p_coverage),
    site_bias = (line - abs(out$site_bias)) / out$site_mcse,
    site_calibration = (line - abs(out$site_calibration)) / out$site_calibration_mcse,
    site_coverage = (out$site_coverage - least) / out$site_coverage_mcse,
    sample_bias = (line - abs(out$sample_bias)) / out$sample_mcse,
    sample_calibration = (line - abs(out$sample_calibration)) / out$sample_calibration_mcse,
    sample_coverage = (out$sample_coverage - least) / out$sample_coverage_mcse
  )
  out$margin <- min(distances)
  out$nearest <- names(distances)[which.min(distances)]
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

options(width = 200)
print(format(out, digits = 3), row.names = FALSE)
stopifnot(
  nrow(out) == length(kinds), !anyNA(out), all(out$n == reps), all(out$errors == 0), all(is.finite(out$margin)),
  # a kind meets exactly where no number is outside its line: one on its line meets, as the
  # bar reads it, with a margin of 0 (a coverage of 9,000 fits of 10,000 is such a number)
  identical(out$meets, out$margin >= 0),
  !anyDuplicated(out[c("sites", "samples", "several", "theta")])
)

# The floor. Each line's kinds are in the order of `cells`, and each is at the site detection
# it was built for.
choose <- get("recovery_floor_choose", ns)
read_line <- function(line) {
  k <- out[out$line == line, ]
  stopifnot(nrow(k) == nrow(cells), all(k$sites == cells$sites), all(abs(k$site_detection - cells$detection) < 1e-9))
  choose(cbind(cells[c("detection", "sites")], k[c("meets", "margin")]), floor_facts)
}
floor <- list(facts = floor_facts, choice = read_line("grid"), context = read_line("context"))
show_choice <- function(label, choice) {
  cat("\n", label, "\n", sep = "")
  print(format(choice$cells, digits = 3), row.names = FALSE)
  cat(
    "floor ", choice$floor, if (choice$qualified) "" else ", by the fallback: no value of the grid qualifies",
    "\n", sep = ""
  )
}
show_choice(
  paste0("the floor on site detection, by the rule: ", floor_facts$samples, " samples a site, a margin of ",
         floor_facts$margin, " Monte Carlo errors"),
  floor$choice
)
show_choice(
  paste0("the same rule read on ", floor_facts$context, " samples a site, which sets nothing"), floor$context
)
cat("the rule's floor in the package as it ran: ", rule[["detected"]], "\n", sep = "")

bundle <- list(
  kinds = out, floor = floor, facts = list(psi = psi, p = p, replicates = replicates), rule = rule, bar = bar,
  built = list(commit = commit, date = started, reps = reps, seed = seed, r = R.version.string, machine = machine),
  digest = digest
)
bundle_path <- file.path("inst", "vignette-data", "samples_multiscale.rds")
saveRDS(bundle, bundle_path, version = 2)
cat("\nwrote", bundle_path, "\nfinished", stamp(), "\n")
